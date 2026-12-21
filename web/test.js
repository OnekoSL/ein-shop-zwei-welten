'use strict';

const shelf = document.getElementById('shelf');
const lights = document.getElementById('lights').querySelectorAll('button');
const effect = document.getElementById('effect');
const descriptions = {
  none: effect.textContent,
  book: 'Eine goldene Linie folgt den Zeilen. Du kannst im Bett lesen, während neben dir schon jemand schläft.',
  room: 'Das ganze Regal schimmert. Alle Kinder können sich zum Vorlesen dazusetzen.',
};
for (const light of lights) {
  light.addEventListener('click', () => {
    shelf.dataset.light = light.dataset.light;
    for (const button of lights) button.setAttribute('aria-pressed',String(button === light));
    effect.textContent = descriptions[light.dataset.light];
  });
}

const feedback = document.getElementById('feedback');
const report = document.getElementById('report');
const copy = document.getElementById('copy');
const statusText = document.getElementById('status');
function openFeedback() {
  if (location.hash !== '#feedback') return;
  feedback.open = true;
  feedback.scrollIntoView();
}
window.addEventListener('hashchange', openFeedback);
document.querySelector('nav a[href="#feedback"]').addEventListener('click', () => { feedback.open = true; });
openFeedback();

const hint = statusText.textContent;
function refresh() {
  copy.disabled = !report.value.trim();
  statusText.textContent = hint;
}
report.addEventListener('input', refresh);
refresh();
copy.addEventListener('click', async () => {
  const title = 'Ein Shop, zwei Welten · Web-Beta ' + document.getElementById('version').textContent;
  try {
    await navigator.clipboard.writeText(title + '\n' + report.value.trim());
    statusText.textContent = 'Bericht kopiert. Du kannst ihn jetzt in eine Nachricht einfügen.';
  } catch {
    report.select();
    statusText.textContent = 'Kopiere den markierten Text bitte selbst. Die Version ist ' + title + '.';
  }
});
