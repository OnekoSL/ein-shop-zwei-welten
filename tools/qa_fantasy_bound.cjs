// Aus dem Projektordner mit Node.js aufrufen. Erklärung in docs/gewinnobergrenze.md.
// Diese Rechnung überschätzt den Gewinn. Sie unterstellt freie Rezeptwahl,
// alle Fertigkeitsstufen, 365 Öffnungen, immer ausreichendes Kapital und
// für alle Zutaten gleichzeitig den günstigsten Preis der gesamten Laufzeit.
const assert = require("node:assert/strict")
const fs = require("node:fs")

function constant(file, id) {
  const script = fs.readFileSync("game/scripts/" + file + ".gd", "utf8")
  const data = script.split("const " + id + " := ")[1].split("\nconst ")[0].split("\nstatic ")[0]
  return JSON.parse(data.trim().replace(/(?<=\d)_(?=\d)/g, ""))
}

const materials = constant("game_catalog", "MATERIAL_ROWS")
const recipes = constant("game_catalog", "RECIPES")
const markets = constant("game_catalog", "MARKET")
const cycles = constant("game_catalog", "PRICE_CYCLES")
const risks = constant("chaos_rules", "MATERIAL_RISK")
const threshold = 20050 // Pfennig je Platz
const minCost = row => Math.round(row[5] * Math.min(100, ...cycles[row[3]]) / 100)

function* localSets(groups) {
  if (!groups.length) {
    yield []
    return
  }
  for (const item of materials) {
    if (item[2] !== "fantasy" || item[4] !== groups[0]) continue
    for (const rest of localSets(groups.slice(1))) yield [item, ...rest]
  }
}

// Obergrenze für einen einzelnen Platz, selbst wenn andere Angebote mit
// beliebiger Attraktivität dieselbe Kundengruppe anlocken. Der kleine
// Aufschlag rundet Zweifelsfälle zugunsten des Spielers.
function demandBound(buyers, premium, score) {
  if (score <= 0) return 0
  const otherWeights = premium ? 2.25 : 2
  const generous = Math.ceil(buyers * score / (otherWeights + score) + 1e-8)
  if (premium && buyers === 8 && score < 1 - 1e-8) return Math.min(2, generous)
  if (premium && buyers === 4 && score < 1.25 - 1e-8) return 1
  return Math.min(buyers, generous)
}

let variants = 0
let prices = 0
let topChair = 0
let topTwoSales = 0
let topTable = 0
for (const [name, recipe] of Object.entries(recipes)) {
  const market = markets[recipe.category]
  const [low, mid, high] = market.fantasy
  const [a, b, c] = market.buyers
  const rivalBase = recipes[market.recipe].fantasy_value
  assert(10 * rivalBase <= low && 40 * rivalBase > mid && 40 * rivalBase <= high)
  assert.equal(c, recipe.category === "chairs" ? 8 : 4)
  const result = {name, best: 0, upToMid: 0, maxScoreAboveThreshold: 0}
  for (const set of localSets(recipe.groups)) {
    assert(set.every(item => risks[item[0]][1] === 0))
    const cost = set.reduce((sum, item) => sum + minCost(item), 0)
    const average = Math.round(set.reduce((sum, item) => sum + item[6], 0) / set.length)
    for (let level = 1; level <= 10; level++) {
      variants++
      const quality = average + 2 * (level - 1)
      const limit = Math.floor(recipe.basis / quality)
      const value = quality * recipe.fantasy_value
      for (let price = 1; price <= high; price++) {
        prices++
        const normal = Math.max(0, 2 * value / price - 1)
        const premium = Math.max(0, 2 * value * (quality / 20) / price - 1)
        const demand = (price <= low ? demandBound(a, false, normal * normal) : 0)
          + (price <= mid ? demandBound(b, false, normal) : 0)
          + demandBound(c, true, premium)
        const possible = Math.min(limit, demand)
        const gain = possible * (price - cost)
        result.best = Math.max(result.best, gain)
        if (price <= mid) result.upToMid = Math.max(result.upToMid, gain)
        if (gain <= threshold) continue
        // Bei einer Teilmenge können weniger Kunden kaufen. Für jede
        // Stückzahl über der Schwelle dieselben Bedingungen prüfen.
        for (let count = 1; count <= possible; count++) {
          const contribution = count * (price - cost)
          if (contribution <= threshold) continue
          assert(price > mid && count >= 2 && recipe.category !== "chests")
          result.maxScoreAboveThreshold = Math.max(result.maxScoreAboveThreshold, premium)
          if (recipe.category === "chairs") {
            assert(premium < 2.22 && count <= 3)
            topChair = Math.max(topChair, contribution)
            if (count === 2) topTwoSales = Math.max(topTwoSales, contribution)
          } else {
            assert(recipe.category === "tables" && premium < 1.55 && count === 2)
            topTable = Math.max(topTable, contribution)
          }
        }
      }
    }
  }
  console.log(result)
}

// Über 200,50 S pro Platz sind entweder ein Stuhlplatz oder zwei mit
// je zwei Verkäufen möglich, daneben höchstens ein Tischplatz.
// Bei gleichem Bedarf konkurrieren auch verschiedene Materialien,
// Qualitätsstufen, Preise und beide Stuhlrezepte. Siehe Begründung.
assert(2 * topTwoSales <= topChair + threshold && topTable > threshold)
const daily = topChair + topTable + threshold
// Ein fertiger Fantasy-Küchenstuhl sowie je ein Posten Fichte und
// Eisennägel sind bei diesem Start einmalig kostenlos, beide Kassen leer.
const gift = 2 * (minCost(materials.find(t => t[0] === "spruce"))
  + minCost(materials.find(t => t[0] === "fantasy_iron_nails")))
const days = constant("inheritance_rules", "DUE_DAY") - 1
const total = days * daily + gift
assert.deepEqual([variants, prices], [540, 7560000])
assert.deepEqual([topChair, topTwoSales, topTable, threshold], [27450, 22020, 21710, 20050])
assert.deepEqual([daily, gift, total], [69210, 1440, 25263090])
const hard = constant("inheritance_rules", "LEVELS").hard.fantasy
assert(total < hard)
console.log({variants, prices, topChair, topTwoSales, topTable, threshold, daily, gift,
  totalPfennig: total, totalGM: total / 10000, shortfallGM: (hard - total) / 10000})
