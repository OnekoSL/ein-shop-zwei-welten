'use strict';

window.ShopApp = (() => {
  const el = id => document.getElementById(id);
  const canvas = el('canvas');
  const zoom = el('zoom');
  const pick = el('zoom-pick');
  const pan = el('pan');
  const frame = el('frame');
  const check = el('check');
  const apply = el('apply');
  let prompt;
  let onEscape;
  let inMenu = false;

  function setStatus(state, text) {
    el('app-open').dataset.offline = state;
    el('app-label').textContent = state === 'update' ? 'Update' : 'App';
    el('app-open').title = text;
    el('offline').textContent = text;
  }
  function unavailable() {
    setStatus('unavailable', 'Die Offline-Kopie ist nicht verfügbar. Spiele mit Verbindung weiter und prüfe freien Speicher sowie die Browser-Einstellungen.');
  }
  function notice(message) {
    el('update-status').hidden = !message;
    el('update-status').textContent = message;
  }
  async function prepare(bundle, canRestart) {
    if (!navigator.serviceWorker || !window.caches) return unavailable();
    setStatus('loading', 'Die App sichert die Spieldateien. Lass die Seite bis zur Bereitschaft geöffnet.');
    const sw = navigator.serviceWorker;
    const registration = await sw.register('./service-worker.js', {scope: './', updateViaCache: 'none'});
    let restarting = false;
    function offer() {
      check.hidden = true;
      apply.hidden = false;
      apply.disabled = !inMenu;
      setStatus('update', 'Ein Update steht bereit. Deine Spielstände bleiben erhalten.');
      notice(inMenu ? 'Du kannst jetzt neu starten oder das Update beim nächsten Öffnen übernehmen.' :
        'Schließe deinen Tag ab und kehre zum Aktualisieren ins Hauptmenü zurück.');
    }
    function watch() {
      const worker = registration.installing;
      if (!worker && registration.waiting) return offer();
      if (!worker) return;
      function update() {
        if (worker.state === 'installed' && registration.active) {
          offer();
        } else if (worker.state === 'installing' && registration.active) {
          check.disabled = true;
          notice('Das Update wird geladen. Du kannst weiterspielen.');
        } else if (worker.state === 'redundant' && !registration.active) {
          unavailable();
        } else if (worker.state === 'redundant' && !registration.installing) {
          check.disabled = false;
          notice('Das Update wurde unterbrochen. Die bisherige Ausgabe bleibt verfügbar.');
        }
      }
      worker.addEventListener('statechange', update);
      update();
    }
    registration.addEventListener('updatefound', watch);
    watch();
    check.addEventListener('click', async () => {
      check.disabled = true;
      notice('Suche nach einer neuen Ausgabe …');
      try {
        await registration.update();
        if (registration.waiting) offer();
        else if (!registration.installing) notice('Die neueste Ausgabe ist bereits installiert.');
      } catch {
        notice('Suche fehlgeschlagen. Prüfe deine Verbindung und versuche es erneut.');
      } finally {
        check.disabled = Boolean(registration.installing);
      }
    });
    sw.addEventListener('controllerchange', () => {
      if (restarting && inMenu && canRestart()) location.reload();
    });
    apply.addEventListener('click', () => {
      if (!inMenu || !canRestart()) {
        notice('Warte, bis dein Spielstand gesichert ist. Wenn das Speichern gesperrt ist, exportiere den Spielstand und schließe alle Spielfenster.');
        return;
      }
      if (!registration.waiting) return location.reload();
      restarting = true;
      apply.disabled = true;
      notice('Die neue Ausgabe startet …');
      registration.waiting.postMessage('shop-activate');
      setTimeout(() => {
        restarting = false;
        apply.disabled = !inMenu;
        notice('Falls das Update aussteht, schließe alle Spielfenster und öffne das Spiel erneut.');
      }, 8000);
    });
    await navigator.serviceWorker.ready;
    if (registration.waiting) return;
    check.hidden = false;
    const cached = await caches.match(bundle + '.offline.html', {
      cacheName: 'onekoswork-ein-shop-zwei-welten:' + bundle, ignoreVary: true,
    });
    if (registration.waiting) return;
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

  // Only the overview takes pan gestures. A tap inside the magnified
  // workshop goes directly to Godot's unchanged 1280 × 720 viewport.
  const lens = el('lens');
  const scales = [1.5, 1.75, 2, 2.5, 3];
  const focus = {x: 0.5, y: 0.5};
  let step = 1;
  function resetZoom() {
    pick.hidden = true;
    el('escape').disabled = inMenu;
    canvas.style.transform = '';
    document.body.classList.remove('magnified');
    lens.hidden = true;
    zoom.textContent = 'Lupe';
    zoom.setAttribute('aria-pressed', 'false');
  }
  function drawLens() {
    const scale = scales[step];
    const area = canvas.parentElement;
    const width = Math.min(1, area.clientWidth / (scale * canvas.clientWidth));
    const height = Math.min(1, area.clientHeight / (scale * canvas.clientHeight));
    const clamp = (point, size) => Math.min(1 - size / 2, Math.max(size / 2, point));
    focus.x = clamp(focus.x, width);
    focus.y = clamp(focus.y, height);
    const percent = n => (n * 100) + '%';
    const dx = percent((0.5 - focus.x) * scale), dy = percent((0.5 - focus.y) * scale);
    canvas.style.transform = 'translate(' + dx + ',' + dy + ') scale(' + scale + ')';
    frame.style.width = percent(width);
    frame.style.height = percent(height);
    frame.style.left = percent(focus.x - width / 2);
    frame.style.top = percent(focus.y - height / 2);
    el('smaller').disabled = step === 0;
    el('larger').disabled = step === scales.length - 1;
    el('pan-tip').textContent = Math.round(100 * scale) + ' % · Rahmen ziehen';
  }
  function pointAt(event, element) {
    const box = element.getBoundingClientRect();
    focus.x = (event.clientX - box.x) / box.width;
    focus.y = (event.clientY - box.y) / box.height;
  }
  zoom.addEventListener('click', () => {
    if (!pick.hidden || canvas.style.transform) {
      resetZoom();
      canvas.focus();
      return;
    }
    pick.hidden = false;
    el('escape').disabled = false;
    zoom.setAttribute('aria-pressed', 'true');
    zoom.textContent = 'Abbrechen';
  });
  pick.addEventListener('click', event => {
    pointAt(event, canvas);
    if (!event.detail) focus.x = focus.y = 0.5;
    step = canvas.clientWidth < 500 ? 3 : 1;
    pick.hidden = true;
    lens.hidden = false;
    document.body.classList.add('magnified');
    zoom.textContent = 'Gesamt';
    drawLens();
    canvas.focus({preventScroll: true});
  });
  el('smaller').addEventListener('click', () => { step--; drawLens(); });
  el('larger').addEventListener('click', () => { step++; drawLens(); });
  pan.addEventListener('pointerdown', event => {
    if (!event.isPrimary) return;
    pan.setPointerCapture(event.pointerId);
    pointAt(event, pan);
    drawLens();
  });
  pan.addEventListener('pointermove', event => {
    if (!pan.hasPointerCapture(event.pointerId)) return;
    pointAt(event, pan);
    drawLens();
  });
  pan.addEventListener('keydown', event => {
    const offset = {ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1]}[event.key];
    if (!offset) return;
    event.preventDefault();
    focus.x += offset[0] * 0.15;
    focus.y += offset[1] * 0.15;
    drawLens();
  });
  window.addEventListener('resize', resetZoom);
  el('escape').addEventListener('click', () => {
    if (!pick.hidden || canvas.style.transform) return resetZoom();
    canvas.focus();
    onEscape();
  });

  return Object.freeze({
    start(bundle, canRestart) {
      zoom.disabled = false;
      prepare(bundle, canRestart).catch(unavailable);
    },
    menu(slot, callback) {
      inMenu = Boolean(slot);
      el('escape').disabled = inMenu && pick.hidden && lens.hidden;
      if (!apply.hidden) {
        apply.disabled = !inMenu;
        notice(inMenu ? 'Du kannst das Update jetzt im Hauptmenü übernehmen.' :
          'Schließe deinen Tag ab und kehre zum Aktualisieren ins Hauptmenü zurück.');
      }
      onEscape = callback;
    },
  });
})();
