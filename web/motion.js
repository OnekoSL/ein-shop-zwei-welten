'use strict';

// One local preference for the illustrated sample and the Godot workshop.
window.ShopMotion = (() => {
  const key = 'onekoswork.ein-shop-zwei-welten.effects.v1';
  const controls = document.getElementById('motion');
  const system = matchMedia('(prefers-reduced-motion: reduce)');
  const limited = navigator.deviceMemory <= 4 || navigator.hardwareConcurrency <= 4;
  let notify;
  let persistent = true;

  function apply() {
    const mode = controls.querySelector(':checked').value;
    const quiet = mode === 'still' || (mode === 'auto' && (system.matches || limited));
    document.documentElement.dataset.effects = quiet ? 'still' : 'animate';
    const text = quiet ? 'Ruhiges Licht ohne Bewegung.' : 'Licht und Funken sind animiert.';
    document.getElementById('effect-status').textContent = text +
      (mode === 'auto' ? ' Gerät und Systemeinstellung entscheiden.' : '') +
      (persistent ? '' : ' Gilt nur für diese Seite.');
    notify?.(quiet);
  }
  function select(value) {
    const options = Array.from(controls.querySelectorAll('input'));
    (options.find(input => input.value === value) || options[0]).checked = true;
    apply();
  }
  let initial;
  try { initial = localStorage.getItem(key); } catch { persistent = false; }
  select(initial);
  controls.addEventListener('change', event => {
    try { localStorage.setItem(key, event.target.value); } catch { persistent = false; }
    apply();
  });
  window.addEventListener('storage', event => {
    if (event.key === key || event.key === null) select(event.newValue);
  });
  system.addEventListener('change', apply);
  return Object.freeze({
    onMotion(callback) {
      notify = callback;
      apply();
    },
  });
})();
