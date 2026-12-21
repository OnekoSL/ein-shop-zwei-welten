'use strict';

window.ShopWeek = (() => {
  const el = id => document.getElementById(id);
  const week = el('week');
  const key = 'onekoswork.ein-shop-zwei-welten.weekly.v1';
  const edition = document.querySelector('.brand small').textContent;
  // Each pair checks the two worlds independently. Optional third predicates
  // use the shared workshop, so two commissions in one shop also count.
  const goals = [
    ['Trödelrunde · Lerne Reparatur in der Fantasybibliothek und besuche in beiden Welten den Wochenmarkt.', s => s.market,
      r => r?.learned ? '' : 'Reparatur lernen'],
    ['Heimisches Holz · Verkaufe in jeder Welt Möbel und verwende dafür ausschließlich Rohstoffe aus der jeweiligen Welt.', s => s.sales > 0 && s.imports === 0],
    ['Ein zweites Leben · Restauriere ein Stück an der Werkbank und verkaufe in jeder Welt mindestens ein Möbelstück.', s => s.sales > 0,
      r => r?.count >= 1 ? '' : 'Eine Reparatur abschließen'],
    ['Marktbesuch · Besuche am siebten Tag in jeder Welt den Wochenmarkt.', s => s.market],
    ['Lesestunde · Kaufe in jeder Welt mindestens ein Rezept in der Bibliothek.', s => s.recipe],
    ['Doppelauftrag · Restauriere zwei Stücke an der Werkbank. Du kannst beide im selben Laden reparieren.', () => true,
      r => r?.count >= 2 ? '' : 'Reparaturen ' + (r?.count || 0) + '/2'],
    ['Stuhlwoche · Verkaufe in jeder Welt mindestens einen Küchenstuhl und keine anderen Möbel.', s => s.chairs > 0 && s.sales === s.chairs],
    ['Durch die Tür · Verkaufe in jeder Welt ein Möbelstück mit mindestens einem Rohstoff aus der anderen Welt.', s => s.imports > 0],
    ['Drei gute Tage · Verkaufe in jeder Welt an mindestens drei verschiedenen Tagen Möbel.', s => s.saleDays >= 3],
    ['Ein Licht für beide Läden · Lerne Verzauberung in der Fantasybibliothek. Schließe an der Werkbank in jeder Welt einen persönlichen Zauberauftrag ab.', s => s.enchanted === true],
    ['Mehr Auswahl · Verkaufe in jeder Welt mindestens zwei verschiedene Möbelmodelle.', s => Object.keys(s.models).length >= 2],
    ['Vom Einkauf zum Verkauf · Kaufe in jeder Welt im Sägewerk oder beim Schmied ein und verkaufe in beiden Welten Möbel.', s => s.purchase && s.sales > 0],
  ];
  let slot = 0;
  let onStart;
  let plan;
  let result;
  let entry;
  let records = [];

  function current(date = new Date()) {
    // Thursday determines the ISO year. Count full weeks from a Thursday
    // so the rotation keeps advancing across the boundary of ISO years.
    const thursday = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
    thursday.setUTCDate(thursday.getUTCDate() + 4 - (thursday.getUTCDay() || 7));
    const year = thursday.getUTCFullYear();
    const number = 1 + Math.floor((thursday - Date.UTC(year, 0, 1)) / 604800000);
    const [goal, meets, workshop] = goals[Math.floor(thursday.getTime() / 604800000) % goals.length];
    return {year, number, seed: year * 100 + number, goal, meets, workshop};
  }

  function read() {
    try {
      const saved = JSON.parse(localStorage.getItem(key));
      if (saved?.seed !== plan.seed || saved.edition !== edition || !Array.isArray(saved.records)) return [];
      return saved.records.filter(r => r && [1, 2, 3].includes(r.slot) &&
        [r.real, r.fantasy].every(n => Number.isSafeInteger(n) && n >= 0)).slice(0, 20);
    } catch { return []; }
  }
  const amount = new Intl.NumberFormat('de-DE', {minimumFractionDigits: 2, maximumFractionDigits: 2});
  const sorted = (list, world) => [...list].sort((a, b) => b[world] - a[world]).slice(0, 10);
  function draw() {
    const world = el('sort').value;
    el('ranking').hidden = !records.length;
    el('results').replaceChildren();
    let rank = 0;
    let last = -1;
    sorted(records, world).forEach((item, index) => {
      if (item[world] !== last) rank = index + 1;
      last = item[world];
      const row = el('results').insertRow();
      for (const cell of [rank, item.slot, amount.format(item.real / 100), amount.format(item.fantasy / 100)]) {
        row.insertCell().textContent = String(cell);
      }
    });
    const known = entry && records.some(r => r.slot === entry.slot && r.real === entry.real && r.fantasy === entry.fantasy);
    el('record').hidden = !entry || known;
    el('rank-status').textContent = known ? 'Ergebnis bereits eingetragen.' :
      records.length ? 'Die besten zehn je Kasse für diese Woche.' : 'Noch kein Eintrag für diese Woche.';
  }
  function evaluate() {
    entry = null;
    if (!slot) return 'Öffne das Hauptmenü und wähle den Platz deiner Wochenpartie.';
    if (result?.seed !== plan.seed || result.slot !== slot) return 'Auf diesem Platz ist keine aktuelle Wochenpartie ausgewählt.';
    if (result.days.some(n => n > 7)) return 'Die Wertung war nach je sieben Tagen möglich. Diese Partie ist schon weiter.';
    if (!result.stats) return 'Abgeschlossene Tage · Unsere Welt ' + result.days[0] + '/7 · Fantasywelt ' + result.days[1] + '/7';
    const missing = ['Unsere Welt', 'Fantasywelt'].filter((_, i) => !plan.meets(result.stats[i]));
    const task = plan.workshop?.(result.repair);
    if (task || missing.length) return ['Ziel verfehlt', missing.join(' und '), task].filter(Boolean).join(' · ');
    entry = {slot, real: result.real, fantasy: result.fantasy};
    return 'Ziel erreicht · ' + amount.format(entry.real / 100) + ' € und ' + amount.format(entry.fantasy / 100) + ' S';
  }
  function refresh() {
    plan = current();
    el('week-date').textContent = 'KW ' + plan.number + ' · ' + plan.year + ' · Wechsel montags um 0 Uhr UTC';
    el('week-goal').textContent = plan.goal;
    el('week-key').textContent = 'Startwert ' + plan.seed + ' · ' + edition;
    el('week-help').hidden = Boolean(slot);
    el('week-new').hidden = !slot;
    el('week-new').textContent = 'Auf Platz ' + slot + ' beginnen …';
    el('week-progress').textContent = evaluate();
    records = read();
    draw();
  }
  el('weekly').addEventListener('click', () => {
    refresh();
    el('best').open = Boolean(result?.stats && result.slot === slot && result.seed === plan.seed);
    week.showModal();
    week.scrollTop = 0;
  });
  el('week-close').addEventListener('click', () => week.close());
  el('week-new').addEventListener('click', () => {
    if (plan.seed !== current().seed) return refresh();
    week.close();
    if (slot) onStart(plan.seed, slot);
  });
  el('sort').addEventListener('change', draw);
  el('record').addEventListener('click', () => {
    if (!entry || plan.seed !== current().seed) return refresh();
    const list = [...records, entry];
    const next = [...new Set([...sorted(list, 'real'), ...sorted(list, 'fantasy')])];
    if (!next.includes(entry)) {
      el('rank-status').textContent = 'Dieses Ergebnis erreicht in keiner Kasse die ersten zehn Plätze.';
      return;
    }
    try {
      localStorage.setItem(key, JSON.stringify({seed: plan.seed, edition, records: next}));
      records = next;
      draw();
    } catch { el('rank-status').textContent = 'Der Browser kann die Liste nicht speichern.'; }
  });
  el('clear').addEventListener('click', () => {
    if (!confirm('Nur die lokale Bestenliste löschen? Die drei Spielstände bleiben erhalten.')) return;
    try {
      localStorage.removeItem(key);
      records = [];
      draw();
    } catch { el('rank-status').textContent = 'Die Liste konnte nicht gelöscht werden.'; }
  });
  return Object.freeze({
    currentWeek: () => current().seed,
    weekStatus: text => { result = text ? JSON.parse(text) : null; },
    setMenu(number, callback) {
      slot = number;
      onStart = callback;
      el('weekly').hidden = false;
    },
  });
})();
