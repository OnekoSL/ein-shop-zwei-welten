'use strict';

window.ShopApp = (() => {
  const el = id => document.getElementById(id);
  const canvas = el('canvas');
  const zoom = el('zoom');
  const pick = el('zoom-pick');
  let prompt;
  let onEscape;

  function setStatus(state, text) {
    el('app-open').dataset.offline = state;
    el('app-open').title = text;
    el('offline').textContent = text;
  }
  function unavailable() {
    setStatus('unavailable', 'Die Offline-Kopie ist nicht verfügbar. Spiele mit Verbindung weiter und prüfe freien Speicher sowie die Browser-Einstellungen.');
  }
  async function prepare(bundle) {
    if (!navigator.serviceWorker || !window.caches) return unavailable();
    setStatus('loading', 'Die App sichert die Spieldateien. Lass die Seite bis zur Bereitschaft geöffnet.');
    const registration = await navigator.serviceWorker.register('./service-worker.js', {scope: './', updateViaCache: 'none'});
    function watch() {
      const worker = registration.installing || registration.waiting;
      if (!worker) return;
      function update() {
        if (worker.state === 'installed' && registration.active) {
          setStatus('ready', 'Eine neue Ausgabe ist vorbereitet. Schließe alle Spielfenster und öffne das Spiel erneut.');
        } else if (worker.state === 'redundant' && !registration.active) unavailable();
      }
      worker.addEventListener('statechange', update);
      update();
    }
    registration.addEventListener('updatefound', watch);
    watch();
    await navigator.serviceWorker.ready;
    if (registration.waiting) return;
    const cached = await caches.match(bundle + '.offline.html', {
      cacheName: 'onekoswork-ein-shop-zwei-welten:' + bundle, ignoreVary: true,
    });
    if (!cached) return unavailable();
    setStatus('ready', 'Offline bereit. Die Spieldateien sind auf diesem Gerät gespeichert.');
  }
  window.addEventListener('beforeinstallprompt', event => {
    event.preventDefault();
    prompt = event;
    el('install').hidden = false;
    el('install-help').textContent = 'Lege die App direkt auf deinem Gerät ab.';
  });
  function installed() {
    prompt = null;
    el('install').hidden = true;
    el('install-help').textContent = 'Die App ist auf deinem Gerät installiert.';
  }
  if (matchMedia('(display-mode: standalone)').matches || navigator.standalone) installed();
  window.addEventListener('appinstalled', installed);
  el('install').addEventListener('click', async () => {
    if (!prompt) return;
    const event = prompt;
    prompt = null;
    el('install').hidden = true;
    try {
      await event.prompt();
      if ((await event.userChoice).outcome === 'accepted') return;
    } catch { /* Browser-specific install UI can be unavailable. */ }
    el('install-help').textContent = 'Du kannst die App später über das Browsermenü installieren.';
  });
  el('app-open').addEventListener('click', () => {
    el('app-info').showModal();
    el('app-info').scrollTop = 0;
  });
  el('app-close').addEventListener('click', () => el('app-info').close());
  for (const dialog of document.querySelectorAll('dialog')) {
    dialog.addEventListener('close', () => canvas.focus({preventScroll: true}));
  }

  // Keep the 1280 × 720 Godot viewport intact. Godot maps taps through the
  // transformed canvas bounds, including when a corner has been magnified.
  function resetZoom() {
    pick.hidden = true;
    canvas.style.transform = '';
    zoom.textContent = 'Lupe';
    zoom.setAttribute('aria-pressed', 'false');
  }
  zoom.addEventListener('click', () => {
    if (!pick.hidden || canvas.style.transform) {
      resetZoom();
      canvas.focus();
      return;
    }
    pick.hidden = false;
    zoom.setAttribute('aria-pressed', 'true');
    zoom.textContent = 'Abbrechen';
  });
  pick.addEventListener('click', event => {
    const box = canvas.getBoundingClientRect();
    const scale = 1.75;
    // Center the selected point when possible. At the edges keep the
    // complete outer controls visible instead of zooming past the canvas.
    const fraction = (pos, start, span) => Math.min(100, Math.max(0,
      100 * (scale * (pos - start) / span - 0.5) / (scale - 1)));
    const x = fraction(event.clientX, box.x, box.width);
    const y = fraction(event.clientY, box.y, box.height);
    pick.hidden = true;
    canvas.style.transformOrigin = x + '% ' + y + '%';
    canvas.style.transform = 'scale(' + scale + ')';
    zoom.textContent = 'Gesamt';
    canvas.focus();
  });
  window.addEventListener('resize', resetZoom);
  el('escape').addEventListener('click', () => {
    if (!pick.hidden || canvas.style.transform) return resetZoom();
    canvas.focus();
    onEscape();
  });

  return Object.freeze({
    start(bundle) {
      zoom.disabled = false;
      prepare(bundle).catch(unavailable);
    },
    menu(slot, callback) {
      el('escape').disabled = Boolean(slot);
      onEscape = callback;
    },
  });
})();
