'use strict';

// Both the public preview and the in-game guide use the exported Godot dates.
window.ShopYear = (() => {
  const year = __YEAR_DATA__;
  const el = id => document.getElementById(id);
  const panel = el('year');
  const opener = el('year-open');
  const worlds = {real: 'Unsere Welt', fantasy: 'Fantasywelt'};
  let days = null;
  const active = event => {
    const today = days?.[event.world];
    return today >= event.first && today <= event.last;
  };

  function timeFor(event, today) {
    const remaining = event.first - today;
    if (remaining > 1) return 'In ' + remaining + ' Tagen';
    if (remaining === 1) return 'Ab morgen';
    if (today > event.last) return 'Vorbei';
    if (today === event.last) return 'Letzter Tag';
    if (today === event.last - 1) return 'Vorletzter Tag';
    return 'Läuft gerade';
  }

  function show(index) {
    buttons.forEach((button, i) => button.setAttribute('aria-pressed', String(i === index)));
    const cards = year[index].events.map(event => {
      const card = el('highlight').content.firstElementChild.cloneNode(true);
      card.querySelector('img').src = '__BUNDLE__' + event.image;
      card.querySelector('.year-date').textContent = worlds[event.world] + ' · Tag ' + event.first + '–' + event.last;
      card.querySelector('h3').textContent = event.title;
      card.querySelector('.year-material').textContent = 'Spende · 1 × ' + event.material;
      const today = days?.[event.world];
      const time = card.querySelector('.year-time');
      time.hidden = !today;
      if (today) {
        time.textContent = 'Tag ' + today + ' · ' + timeFor(event, today);
        card.classList.toggle('today', active(event));
      }
      return card;
    });
    el('highlights').replaceChildren(...cards);
  }

  const buttons = year.map(({season}, index) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.textContent = season;
    button.addEventListener('click', () => show(index));
    el('seasons').append(button);
    return button;
  });

  // The clocks can be months apart. Prefer active weeks, then the closest
  // future start in either world. Only elapsed time is known, never choices.
  function nearest() {
    if (!days) return 0;
    let index = year.length - 1;
    let distance = Infinity;
    year.forEach(({events}, i) => {
      for (const event of events) {
        const today = days[event.world];
        if (!today || today > event.last) continue;
        const wait = Math.max(0, event.first - today);
        if (wait < distance) {
          index = i;
          distance = wait;
        }
      }
    });
    return index;
  }

  if (opener) {
    opener.addEventListener('click', () => {
      show(nearest());
      panel.showModal();
      panel.scrollTop = 0;
    });
    el('year-close').addEventListener('click', () => panel.close());
  } else {
    show(0);
    panel.hidden = false;
  }
  return Object.freeze({
    yearStatus(text) {
      days = text ? JSON.parse(text) : null;
      // Both towns may have a highlight today, even in different seasons.
      buttons.forEach((button, index) => {
        const towns = year[index].events.filter(active).map(e => worlds[e.world]);
        button.classList.toggle('today', towns.length > 0);
        const suffix = towns.length ? ' · aktuell · ' + towns.join(' und ') : '';
        button.setAttribute('aria-label', year[index].season + suffix);
      });
      opener.classList.toggle('today', buttons.some(button => button.classList.contains('today')));
      if (panel.open) show(nearest());
    },
  });
})();
