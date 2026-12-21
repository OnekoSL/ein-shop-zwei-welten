// Aus dem Projektordner mit Node.js aufrufen. Erklärung in docs/gewinnobergrenze.md.
// Diese Rechnung überschätzt den Gewinn. Sie unterstellt freie Rezeptwahl,
// alle Fertigkeitsstufen, 365 Öffnungen, immer ausreichendes Kapital und
// für alle Zutaten gleichzeitig den günstigsten Preis der gesamten Laufzeit.
const assert = require("node:assert/strict")
const fs = require("node:fs")

function constant(file, id) {
  const script = fs.readFileSync("game/scripts/" + file + ".gd", "utf8")
  const data = script.split("const " + id + " := ")[1].split(/\n(?:const |static |#)/)[0]
  return JSON.parse(data.trim().replace(/(?<=\d)_(?=\d)/g, ""))
}

const materials = constant("game_catalog", "MATERIAL_ROWS")
const exotic = constant("game_catalog", "EXOTIC_ROWS")
const recipes = constant("game_catalog", "RECIPES")
const markets = constant("game_catalog", "MARKET")
const cycles = constant("game_catalog", "PRICE_CYCLES")
const risks = constant("chaos_rules", "MATERIAL_RISK")
const threshold = 20050 // Pfennig je Platz
const minCost = row => Math.round(row[5] * Math.min(100, ...cycles[row[3]]) / 100)

// Beide Anbieter sind einzeln rabattierbar. Ein kleineres Gewicht des
// Spielers allein wäre kein Beweis, denn die größten Reste werden gerundet.
// Die Premiumgrenzen unten benötigen 2,25 <= C < 2,5 und zwei Gewichte
// (Nichtkauf und Feine Möbel) von mindestens 1 und 1,25.
const maxDiscount = constant("rival_rules", "MAX_DISCOUNT")
assert(maxDiscount >= constant("rival_rules", "BASE_DISCOUNT") + 2)
let premiumWeight = 0
for (const market of Object.values(markets)) {
  const [low, mid, high] = market.fantasy
  const base = recipes[market.recipe].fantasy_value
  for (const rival of [0, 1]) {
    for (let discount = 0; discount <= maxDiscount; discount++) {
      const reduced = price => Math.round(price * (100 - discount) / 100)
      const basic = rival === 0 ? reduced(10 * base) : 10 * base
      const fine = rival === 1 ? reduced(40 * base) : 40 * base
      assert(basic > 0 && basic <= low && fine > mid && fine <= high)
      const premiumBasic = Math.max(0, 10 * base / basic - 1)
      const premiumFine = 90 * base / fine - 1
      const other = 1 + premiumBasic + premiumFine
      assert(2 * 10 * base / basic - 1 >= 1)
      assert(premiumFine >= 1.25 && other >= 2.25 && other < 2.5)
      premiumWeight = Math.max(premiumWeight, other)
    }
  }
}

function* localSets(groups, stock = materials) {
  if (!groups.length) {
    yield []
    return
  }
  for (const item of stock) {
    if (item[2] !== "fantasy" || item[4] !== groups[0]) continue
    for (const rest of localSets(groups.slice(1), stock)) yield [item, ...rest]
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
    // Double stock still represents one choice and one quality contribution.
    // A rocking chair made from local materials cannot earn the mixed bonus.
    const cost = set.reduce((sum, item) => sum + minCost(item) * (recipe.amounts?.[item[4]] ?? 1), 0)
    const average = Math.round(set.reduce((sum, item) => sum + item[6], 0) / set.length)
    for (let level = recipe.min_skill ?? 1; level <= 10; level++) {
      variants++
      const quality = average + 2 * (level - 1)
      const limit = Math.max(1, Math.floor(recipe.basis / quality))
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
// Ein Einzelstück belegt einen Platz, wird separat beurteilt und kann
// selbst bei beliebigem Qualitäts-/Wertbonus nur ein einziges Mal zum
// höchsten Kundenbudget verkauft werden. Materialkosten hier geschenkt.
const all = materials.concat(exotic)
let uniqueSets = 0
let uniqueCeiling = 0
for (const recipe of Object.values(recipes)) {
  for (const set of localSets(recipe.groups, all)) {
    if (!set.some(item => exotic.includes(item))) continue
    uniqueSets++
    assert(set.every(item => risks[item[0]][1] === 0 && item[5] >= 0))
    uniqueCeiling = Math.max(uniqueCeiling, ...markets[recipe.category].fantasy)
  }
}
assert.equal(uniqueSets, 214)
assert(uniqueCeiling <= threshold)
assert(materials.every(item => minCost(item) >= item[5] / 2))

// Am Markttag ruht der eigene Laden. Der gesamte Auftragswert zählt hier
// bereits am Tag der Annahme. Spätere Lieferungen sind keine neue Einnahme
// in dieser Rechnung. Auch ein einbehaltener Vorschuss ist so abgedeckt.
const stallSlot = constant("weekly_market", "FANTASY_LIMIT")
const order = constant("weekly_market", "FANTASY_MAX_ORDER")
const rent = constant("weekly_market", "FANTASY_RENT")
const market = 3 * stallSlot + order - rent
assert.deepEqual([stallSlot, order, rent, market], [20000, 7200, 4000, 63200])
assert(market < daily)
const marketDays = Math.floor(days / 7)
// Höchstens ein zusätzlicher Interessent je Ereignis. Auch bei voller
// Finanzierung ist der Erlös durch das höchste Kundenbudget begrenzt.
const period = constant("town_events", "PERIOD")
const first = constant("town_events", "FIRST")
const last = constant("town_events", "LAST")
const news = constant("town_events", "NEWS")
const pools = constant("town_events", "BY_SEASON")
const surcharge = constant("town_events", "SURCHARGE")
assert(first > 0 && first <= last && last <= period)
assert(pools.length === 4 && pools.flat().every(id => [-1, 1].includes(news[id][1])))
assert(Object.values(surcharge).every(percent => percent >= 0))
const draws = Math.floor(days / period) + Number(days % period >= first)
const topBudget = Math.max(...Object.values(markets).flatMap(m => m.fantasy))
const windfall = draws * topBudget
const commissions = constant("regular_customers", "BASE_PRICES").fantasy
const premium = constant("regular_customers", "WOOD_BONUS").fantasy
const regulars = 3 * commissions.reduce((total, price) => total + price + premium, 0)
assert.deepEqual([draws, windfall, regulars], [26, 520000, 50400])
// Vier einmalige Maßanfertigungen. Gewähre trotz der drei Importwünsche
// alle vier vollen Zahlungen. Kommunikation erfordert einen eigenen Tag
// in der Fantasybibliothek, separat vom Sägewerk und vom Wochenmarkt.
const customBudgets = constant("custom_orders", "BUDGETS")
const deadlines = Object.values(constant("custom_orders", "TERMS"))
const guests = constant("spirit_guests", "IDS")
assert.deepEqual(Object.keys(customBudgets), guests)
assert(Math.max(...deadlines) === 100 && Math.min(...deadlines) > 0)
const custom = Object.values(customBudgets).reduce((sum, limit) => sum + limit, 0)
assert.equal(custom, 52000)
assert(custom < daily)
// Restoration consumes a separate lesson in the fantasy library. Private
// keepsakes and the door use one paid ingredient, without cash rewards.
// Grant every find for free, including all repairs. A subsequent sale
// still takes one of the three paid stall slots at its usual limit.
const restorations = constant("restoration_stories", "JOBS")
assert.deepEqual(Object.keys(restorations).sort(), ["borin", "door", "nela", "oskar", "tarek"])
const timber = constant("restoration_rules", "TIMBER")
const repairRoutes = [...Object.values(restorations).map(job => job.materials), ...Object.values(timber)]
for (const routes of repairRoutes) {
  assert.equal(routes.length, 2)
  for (const id of routes) {
    const row = materials.find(item => item[0] === id)
    assert(row && minCost(row) > 0)
  }
}
// A year project awards only a relationship change. All future discounts
// are included above. For the upper bound allow help on any opening day
// and waive the cost of donations, even if they require extra shopping.
const year = constant("year_events", "EVENTS")
const projects = constant("year_events", "IDS")
assert.deepEqual(Object.keys(year).sort(), Object.values(projects).flat().sort())
const donationBase = {}
for (const world of ["real", "fantasy"]) {
  assert.equal(projects[world].length, 4)
  donationBase[world] = projects[world].reduce((cost, id) => {
    const row = materials.find(item => item[0] === year[id].material && item[2] === world)
    assert(row && minCost(row) > 0)
    return cost + row[5]
  }, 0)
}
assert.deepEqual(donationBase, { real: 1700, fantasy: 1500 })
// Patrons supply one non-transferable piece of material for each of the
// four enchantments. The paired game tests cover both choices per job.
const patrons = constant("enchantment_rules", "IDS")
const enchantedJobs = constant("enchantment_rules", "JOBS")
assert.deepEqual(patrons, { real: ["lotta", "shelf"], fantasy: ["watch", "chest"] })
assert.deepEqual(Object.keys(enchantedJobs).sort(), Object.values(patrons).flat().sort())
for (const [id, job] of Object.entries(enchantedJobs)) {
  assert(patrons[job.world].includes(id) && job.material.length > 0)
  assert.equal(job.options.length, 2)
  assert(!("price" in job || "reward" in job))
}
// Grant a special lot on every possible event date. The daily production
// price never uses the special rate. A lot can only save the price of one
// physical ingredient, even if a bookshelf needs two. No subsidized ironwood.
const chancePeriod = constant("chance_rules", "PERIOD")
const chanceFirst = constant("chance_rules", "FIRST")
const lotPercent = constant("chance_rules", "PRICE_PERCENT")
const lots = constant("chance_rules", "LOTS").fantasy
const lotCount = Math.floor(days / chancePeriod) + Number(days % chancePeriod >= chanceFirst)
const saving = Math.max(...lots.map(id => {
  const row = materials.find(item => item[0] === id && item[2] === "fantasy")
  const price = Math.round(row[5] * lotPercent / 100)
  assert(price >= row[5] / 2 && id !== "ironwood")
  return minCost(row) - price
}))
const lotSaving = lotCount * saving
assert.deepEqual([lotCount, saving, lotSaving], [13, 150, 1950])
// Hilfe für die örtliche Konkurrenz. Erlaube bei jedem Gesuch den höchsten
// regulären Wochenpreis plus Bonus nach Einkauf in der günstigsten Woche.
const helpPeriod = constant("rival_rules", "PERIOD")
const firstHelp = constant("rival_rules", "FIRST_HELP")
const helpCount = Math.floor(days / helpPeriod) + Number(days % helpPeriod >= firstHelp)
const woodId = constant("rival_rules", "MATERIAL").fantasy
const wood = materials.find(row => row[0] === woodId && row[2] === "fantasy")
const amount = constant("rival_rules", "QUANTITY")
const highest = amount * Math.round(wood[5] * Math.max(100, ...cycles[wood[3]]) / 100)
const bonus = Math.min(constant("rival_rules", "MAX_BONUS"),
  Math.round(highest * constant("rival_rules", "HELP_BONUS_PERCENT") / 100))
const helpProfit = highest + bonus - amount * minCost(wood)
const help = helpCount * helpProfit
assert.deepEqual([maxDiscount, helpCount, highest, bonus, helpProfit, help], [5, 13, 7700, 770, 2170, 28210])
// Der erste Einkauf des Eisenholzes im Sägewerk verbraucht mindestens
// einen Tag. Das Erbe enthält kein Eisenholz, der Markt verkauft es nicht.
// Alle weiteren Beschaffungsbesuche bleiben auch in dieser Variante frei.
assert(woodId === "ironwood" && wood[3] === "sawmill" && !exotic.some(row => row[0] === woodId))
assert(!fs.readFileSync("game/scripts/inheritance_rules.gd", "utf8").includes('"' + woodId + '"'))
assert(marketDays < days && help < daily)
// Enchanting requires a separate lesson in the fantasy library. Patrons
// supply their own materials, and enchanted keepsakes cannot be sold.
const bound = (visits, helped, bespoke = false, repaired = false, enchanted = false) =>
  (days - visits - Number(helped) - Number(bespoke) - Number(repaired) - Number(enchanted)) * daily + visits * market
  + gift + windfall + regulars + lotSaving + (helped ? help : 0) + (bespoke ? custom : 0)
const maximum = (helped, bespoke, repaired, enchanted) => Math.max(...Array.from({length: marketDays + 1},
  (_, visits) => bound(visits, helped, bespoke, repaired, enchanted)))
const flags = [false, true]
const limits = enchanted => flags.flatMap(repaired => flags.flatMap(bespoke =>
  flags.map(helped => maximum(helped, bespoke, repaired, enchanted))))
const maxima = limits(false)
const withMagic = limits(true)
const total = Math.max(...maxima, ...withMagic)
assert.deepEqual([variants, prices], [1251, 19296000])
assert.deepEqual([topChair, topTwoSales, topTable, threshold], [27450, 22020, 21710, 20050])
assert.deepEqual([daily, gift, ...maxima.slice(0, 4)], [69210, 1440, 25835440, 25794440, 25818230, 25777230])
assert.deepEqual(maxima.slice(4), maxima.slice(0, 4).map(value => value - daily))
const withRepair = Math.max(...maxima.slice(4))
const withSale = withRepair - daily + market
assert.deepEqual([withRepair, withSale], [25766230, 25760220])
assert.deepEqual(withMagic, maxima.map(value => value - daily))
const withEnchant = Math.max(...withMagic)
const withEnchantAndRepair = Math.max(...withMagic.slice(4))
assert.deepEqual([withEnchant, withEnchantAndRepair], [25766230, 25697020])
const levels = constant("inheritance_rules", "LEVELS")
const hard = levels.hard.fantasy
const impossible = levels.impossible.fantasy
assert(total < hard && hard < impossible)
const minimumImports = Math.ceil((hard - total) / topBudget)
const minimumImpossible = Math.ceil((impossible - total) / topBudget)
assert.deepEqual([minimumImports, minimumImpossible], [9, 339])
const enchantImports = [hard, impossible].map(debt => Math.ceil((debt - withEnchant) / topBudget))
assert.deepEqual(enchantImports, [12, 342])
console.log({variants, prices, topChair, topTwoSales, topTable, threshold, daily, gift,
  uniqueSets, uniqueCeiling, stallSlot, order, rent, market, marketDays, windfall, regulars,
  donationBase, maxDiscount, premiumWeight, helpCount, helpProfit, help, lotCount, lotSaving, minimumImpossible,
  withoutSawmillDayGM: (maxima[0] + help) / 10000, withAidGM: maxima[1] / 10000,
  custom, withCustomGM: maxima[2] / 10000, withBothGM: maxima[3] / 10000,
  withRepairGM: withRepair / 10000, withFantasyStallSaleGM: withSale / 10000,
  withEnchantGM: withEnchant / 10000, withEnchantAndRepairGM: withEnchantAndRepair / 10000, enchantImports,
  everyMarketGM: bound(marketDays, false) / 10000, minimumImports,
  totalPfennig: total, totalGM: total / 10000, shortfallGM: (hard - total) / 10000})
