'use strict';

(() => {
  const byID = id => document.getElementById(id);
  const config = JSON.parse(byID('config').textContent);
  const canvas = byID('canvas');
  const loader = byID('loader');
  const state = byID('state');
  const progress = document.querySelector('progress');
  const storage = byID('storage');
  const warning = byID('warning');
  const retry = byID('retry');
  const fullscreen = byID('fullscreen');
  const back = byID('back');
  const tips = [
    'Beide Läden teilen sich das Lager. Die Kassen bleiben getrennt.',
    'Eine Preisänderung gilt erst, wenn du „Preis setzen“ wählst.',
    'Jede Welt zählt ihre eigenen Tage. Schau vor dem Wechsel in den Kalender.',
    'Im Jahreskalender siehst du, wann die Städte deine Hilfe brauchen. Plane dafür zwei Tage ein.',
    'Ein Stadtprojekt verpasst? In unserer Welt findest du fehlende Hinweise zu Oma später in der Rathausmappe.',
    'An jedem siebten Tag öffnet der Wochenmarkt in der jeweiligen Welt.',
    'Lerne Reparatur in der Fantasybibliothek. Die Werkbank kannst du in beiden Läden nutzen.',
    'Lerne Verzauberung in der Fantasybibliothek. An der Werkbank kannst du beide Wirkungen kostenlos ansehen.',
    'Unter „App“ kannst du die Zaubereffekte auf „Ruhig“ stellen. Das Licht bleibt, die Bewegung hört auf.',
    'Beim Trödler kann auch ein Fehlkauf dabei sein. Lass etwas Geld für Material übrig.',
    'Im Geschäftsbuch kannst du die Einnahmen beider Läden nachlesen.',
    'Ein Export im Hauptmenü sichert die ausgewählte Partie als Datei.',
    'Eine neue Wochenaufgabe beginnt immer montags. Wähle dafür am besten einen freien Platz.',
  ];
  let tip = Math.floor(Math.random() * tips.length);
  function nextTip() {
    byID('tip').textContent = 'Tipp · ' + tips[tip];
    tip = (tip + 1) % tips.length;
  }
  nextTip();
  const tipTimer = setInterval(nextTip, 5500);
  let unfinished = false;
  let persistent = true;
  let saving = false;
  let leaving = false;
  let selecting = false;
  let saveTimer;
  let loadTimer;
  const query = new URLSearchParams(location.search);
  if (query.get('start') === 'test') {
    back.href = 'test.html';
    back.querySelector('span').textContent = 'Zur Testseite';
  } else if (query.get('lang') === 'en') {
    back.href = '/en.html#games';
    back.querySelector('span').textContent = 'Back to games';
  }

  function showWarning(message) {
    warning.textContent = message;
    warning.hidden = false;
  }

  function setPersistent(enabled) {
    if (enabled) return;
    persistent = false;
    saving = false;
    storage.textContent = 'Keine dauerhafte Speicherung';
    showWarning('Der Browser kann den Spielstand nicht dauerhaft sichern. Lade vor dem Schließen im Hauptmenü eine Spielstanddatei herunter.');
  }

  function saved() {
    if (!persistent) return;
    storage.textContent = 'Spielstand wird lokal gesichert …';
    saving = true;
    clearTimeout(saveTimer);
    // Godot requests an asynchronous IDBFS sync. Allow it time before leaving.
    saveTimer = setTimeout(() => {
      saving = false;
      if (persistent) storage.textContent = 'Spielstände bleiben in diesem Browser.';
    }, 1500);
  }

  function goBack() {
    if (leaving) return;
    if (!navigator.onLine) {
      byID('app-info').showModal();
      return;
    }
    if (unfinished && !confirm('Der begonnene Tag ist noch nicht gespeichert. Tag verwerfen und zur Spieleübersicht zurückkehren?')) {
      canvas.focus();
      return;
    }
    leaving = true;
    canvas.inert = true;
    const leave = () => {
      if (saving) return setTimeout(leave, 100);
      location.assign(back.href);
    };
    leave();
  }
  back.addEventListener('click', event => { event.preventDefault(); goBack(); });
  window.addEventListener('beforeunload', event => {
    if (leaving || (!unfinished && !saving)) return;
    event.preventDefault();
    event.returnValue = true;
  });
  window.addEventListener('pageshow', event => {
    if (event.persisted) location.reload();
  });

  function pickSave(callback) {
    if (selecting) return callback('', 'Es ist bereits eine Dateiauswahl geöffnet.');
    selecting = true;
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = '.json,application/json';
    input.hidden = true;
    document.body.append(input);
    let finished = false;
    function done(text = '', error = '') {
      if (finished) return;
      finished = true;
      selecting = false;
      input.remove();
      canvas.focus();
      callback(text, error);
    }
    input.oncancel = () => done();
    input.onchange = async () => {
      const file = input.files[0];
      if (!file) return done();
      if (file.size > 8 * 1024 * 1024) return done('', 'Diese Datei ist größer als 8 MiB.');
      try {
        const text = await file.text();
        if (!text.trim()) return done('', 'Die Spielstanddatei ist leer.');
        done(text);
      } catch {
        done('', 'Die Spielstanddatei konnte nicht gelesen werden.');
      }
    };
    try { input.click(); } catch { done('', 'Die Dateiauswahl ist nicht verfügbar.'); }
  }

  window.ShopWeb = Object.freeze({
    setUnfinished(value) { unfinished = Boolean(value); },
    setMenu(slot, week, escape) {
      ShopWeek.setMenu(slot, week);
      ShopApp.menu(slot, escape);
      byID('year-open').hidden = false;
    },
    currentWeek: ShopWeek.currentWeek, weekStatus: ShopWeek.weekStatus,
    yearStatus: ShopYear.yearStatus,
    onMotion: ShopMotion.onMotion,
    setPersistent, saved, back: goBack, pickSave,
  });

  const inFullscreen = () => document.fullscreenElement || document.webkitFullscreenElement;
  if (document.fullscreenEnabled || document.webkitFullscreenEnabled) {
    fullscreen.hidden = false;
    fullscreen.addEventListener('click', async () => {
      try {
        if (inFullscreen()) {
          await (document.exitFullscreen || document.webkitExitFullscreen).call(document);
        } else {
          const element = document.documentElement;
          await (element.requestFullscreen || element.webkitRequestFullscreen).call(element);
        }
        canvas.focus();
      } catch {
        if (persistent) showWarning('Vollbild ist in diesem Browserfenster nicht verfügbar.');
      }
    });
    function updateFullscreen() {
      const label = inFullscreen() ? 'Vollbild verlassen' : 'Vollbild';
      fullscreen.querySelector('span').textContent = label;
      fullscreen.setAttribute('aria-label', label);
    }
    document.addEventListener('fullscreenchange', updateFullscreen);
    document.addEventListener('webkitfullscreenchange', updateFullscreen);
  }

  function stop(message) {
    clearTimeout(loadTimer);
    clearInterval(tipTimer);
    loader.hidden = false;
    state.textContent = message;
    progress.hidden = true;
    retry.hidden = false;
    retry.focus();
  }
  retry.addEventListener('click', () => location.reload());
  function resetTimeout() {
    clearTimeout(loadTimer);
    loadTimer = setTimeout(() => stop('Der Start dauert ungewöhnlich lange. Prüfe deine Verbindung und versuche es erneut.'), 120000);
  }
  function onProgress(current, total) {
    resetTimeout();
    if (total <= 0) return progress.removeAttribute('value');
    progress.value = Math.min(100, Math.floor(current * 100 / total));
    state.textContent = progress.value === 100 ? '3 / 3 · Die Werkstätten öffnen …' : '2 / 3 · Spiel wird geladen · ' + progress.value + ' %';
  }
  function log(...args) {
    if (/IndexedDB not available|Failed to save IDB file system/i.test(args.join(' '))) setPersistent(false);
  }
  async function start() {
    resetTimeout();
    state.textContent = '1 / 3 · Spiel und Grafik werden vorbereitet …';
    // Only the tab holding the lock starts these requests. Let the browser
    // fetch both payloads while loading the engine and checking storage.
    for (const asset of Object.keys(config.fileSizes)) {
      const preload = document.createElement('link');
      Object.assign(preload, {rel: 'preload', as: 'fetch', href: asset, crossOrigin: 'anonymous'});
      document.head.append(preload);
    }
    await new Promise((resolve, reject) => {
      const script = document.createElement('script');
      script.src = config.executable + '.js';
      script.fetchPriority = 'high';
      script.onload = resolve;
      script.onerror = reject;
      document.head.append(script);
    });
    if (!window.WebAssembly || Engine.getMissingFeatures({threads: false}).length) {
      stop('Für das Spiel brauchst du eine sichere Verbindung, WebGL 2 und WebAssembly. Prüfe die Grafikeinstellungen deines Browsers.');
      return;
    }
    try {
      if (!window.indexedDB) setPersistent(false);
      else if (indexedDB.databases) await indexedDB.databases();
    } catch { setPersistent(false); }
    const engine = new Engine({
      ...config, canvas, canvasResizePolicy: 0,
      experimentalVK: navigator.maxTouchPoints > 0,
      // Keep Godot's standard /userfs mount. Scope this game's JSON within it.
      args: ['--', '--save-dir=user://ein-shop-zwei-welten'],
      ...(persistent ? {} : {persistentPaths: []}),
      onProgress,
      onPrint(...args) { log(...args); console.log(...args); },
      onPrintError(...args) { log(...args); console.error(...args); },
      onExit() { stop('Das Spiel wurde beendet. Du kannst es erneut starten.'); },
    });
    await engine.startGame();
    clearTimeout(loadTimer);
    clearInterval(tipTimer);
    loader.hidden = true;
    canvas.focus();
    ShopApp.start(config.executable, () => !unfinished && !saving && !selecting && persistent);
    // Stay inside the Web Locks callback for the entire lifetime of this page.
    await new Promise(() => {});
  }
  function failed(error) {
    console.error(error);
    stop('Das Spiel konnte nicht geladen werden. Prüfe die Verbindung und versuche es erneut.');
  }
  async function run() {
    if (!window.isSecureContext) return stop('Öffne das Spiel über HTTPS oder einen lokalen Testserver.');
    if (!navigator.locks) return stop('Dein Browser unterstützt den Schutz vor mehreren offenen Spielständen nicht. Bitte nutze einen aktuellen Browser.');
    const acquire = () => navigator.locks.request('onekoswork-ein-shop-zwei-welten', {ifAvailable: true}, lock => lock ? start() : false);
    // On a rapid reload the old document may still be releasing its lock.
    if (await acquire() === false) {
      await new Promise(resolve => setTimeout(resolve, 750));
      if (await acquire() === false) stop('Das Spiel ist in einem anderen Tab geöffnet. Schließe ihn zuerst, damit beide Tabs nicht denselben Spielstand ändern.');
    }
  }
  window.addEventListener('unhandledrejection', event => {
    if (!loader.hidden && retry.hidden) failed(event.reason);
  });
  run().catch(failed);
})();
