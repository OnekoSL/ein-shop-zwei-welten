// Package a Godot 4.7.2 single-threaded export. No npm dependencies.
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { gzipSync, brotliCompressSync, constants } from 'node:zlib';

const root = fileURLToPath(new URL('../', import.meta.url));
const [source, target, version] = process.argv.slice(2);
const shell = join(root, 'web');
const webroot = resolve(target, 'spiele', 'ein-shop-zwei-welten');
const read = file => readFileSync(join(shell, file), 'utf8');
const year = JSON.parse(readFileSync(join(source, 'index.year.json'), 'utf8'));
const files = ['.js', '.wasm', '.pck', '.audio.worklet.js', '.audio.position.worklet.js', '.icon.png', '.192.png', '.512.png', '.alltag.jpg', '.magie.jpg'];
for (const season of year) for (const event of season.events) files.push(event.image);
const licenses = [
  ['GODOT_LICENSE.txt', 'Godot Engine'],
  ['GODOT_COPYRIGHT.txt', 'Bibliotheken der Godot Engine'],
  ['JOURNAL_FONT.txt', 'Handschrift im Werkstattbuch'],
];
const hash = createHash('sha256');
hash.update(JSON.stringify(year));
for (const suffix of files) hash.update(readFileSync(join(source, 'index' + suffix)));
for (const file of ['shell.html', 'shell.css', 'shell.js', 'app.js', 'weekly.js', 'year.html', 'year.css', 'year.js', 'motion.html', 'motion.css', 'motion.js', 'card.css', 'service-worker.js', 'manifest.webmanifest', 'test.html', 'test.css', 'test.js']) hash.update(read(file));
hash.update(readFileSync(join(source, 'index.titel.jpg')));
hash.update(readFileSync(join(source, 'index.leselicht.jpg')));
for (const [file] of licenses) hash.update(readFileSync(join(root, 'legal', file)));
hash.update(readFileSync(fileURLToPath(import.meta.url)));
const bundle = 'spiel-' + version + '-' + hash.digest('hex').slice(0, 12);
const windows = 'EinShopZweiWelten-' + version + '-windows-x64.zip';
const config = {executable: bundle, fileSizes: {}};
const render = template => template
  .replaceAll('__YEAR__', read('year.html'))
  .replaceAll('__MOTION__', read('motion.html'))
  .replaceAll('__BUNDLE__', bundle).replaceAll('__WINDOWS__', windows)
  .replaceAll('__VERSION__', version).replaceAll('__CONFIG__', JSON.stringify(config));
mkdirSync(webroot, {recursive: true});
const put = (name, data) => writeFileSync(join(webroot, name), data);
for (const suffix of files) {
  const contents = readFileSync(join(source, 'index' + suffix));
  if (!contents.length) throw Error('Empty export: ' + suffix);
  if (['.wasm', '.pck'].includes(suffix)) config.fileSizes[bundle + suffix] = contents.length;
  put(bundle + suffix, contents);
}
put(bundle + '.shell.js', read('shell.js'));
put(bundle + '.app.js', read('app.js'));
put(bundle + '.weekly.js', read('weekly.js'));
put(bundle + '.year.js', render(read('year.js')).replace('__YEAR_DATA__', JSON.stringify(year)));
put(bundle + '.year.css', read('year.css'));
put(bundle + '.motion.js', read('motion.js'));
put(bundle + '.motion.css', read('motion.css'));
put(bundle + '.webmanifest', render(read('manifest.webmanifest')));
put(bundle + '.css', read('shell.css'));
put('index.html', render(read('shell.html')));
put(bundle + '.offline.html', render(read('shell.html')));
put(bundle + '.card.css', read('card.css'));
const cards = join(target, 'karten');
mkdirSync(cards, {recursive: true});
writeFileSync(join(cards, 'head.html'), '<link rel="stylesheet" href="/spiele/ein-shop-zwei-welten/' + bundle + '.card.css">\n');
for (const lang of ['de', 'en']) writeFileSync(join(cards, lang + '.html'), render(read('card-' + lang + '.html')));
const links = [];
for (const [file, description] of licenses) {
  const license = join(root, 'legal', file);
  put(file, readFileSync(license));
  links.push('<p><a href="' + file + '">' + description + '</a></p>');
}
put('lizenzen.html', '<!doctype html><html lang="de"><meta charset="utf-8"><title>Lizenzen</title><h1>Ein Shop, zwei Welten · Lizenzen</h1>' + links.join('') + '</html>');
const offline = readdirSync(webroot).filter(name => name !== 'index.html' && !name.endsWith('.card.css')).sort();
put('service-worker.js', render(read('service-worker.js')).replace('__ASSETS__', JSON.stringify(offline)));
function compressFile(name) {
  const bytes = readFileSync(join(webroot, name));
  const compress = /\.(?:js|pck|wasm|html|css|webmanifest)$/.test(name);
  if (!compress) return {raw: bytes.length, gzip: bytes.length, brotli: bytes.length};
  const gz = gzipSync(bytes, {level: 6});
  const br = brotliCompressSync(bytes, {params: {[constants.BROTLI_PARAM_QUALITY]: 5}});
  put(name + '.gz', gz);
  put(name + '.br', br);
  return {raw: bytes.length, gzip: gz.length, brotli: br.length};
}
const sizes = {raw: 0, gzip: 0, brotli: 0};
for (const name of readdirSync(webroot)) {
  const bytes = compressFile(name);
  if (!name.endsWith('.txt') && name !== 'lizenzen.html' && !name.endsWith('.card.css') && !name.endsWith('.offline.html')) {
    for (const key of Object.keys(sizes)) sizes[key] += bytes[key];
  }
}
// The optional public test page stays lightweight and loads no game files.
const sizeMB = (sizes.brotli / 1000000).toLocaleString('de-DE', {maximumFractionDigits: 1});
put('test.html', render(read('test.html')).replace('__SIZE__', sizeMB));
put(bundle + '.test.css', read('test.css'));
put(bundle + '.test.js', read('test.js'));
put(bundle + '.titel.jpg', readFileSync(join(source, 'index.titel.jpg')));
put(bundle + '.leselicht.jpg', readFileSync(join(source, 'index.leselicht.jpg')));
for (const name of ['test.html', bundle + '.test.css', bundle + '.test.js']) compressFile(name);
writeFileSync(join(target, 'build.json'), JSON.stringify({version, bundle, windows, bytes: sizes}, null, 2));
writeFileSync(join(target, 'vorschau.mjs'), readFileSync(join(root, 'tools', 'serve_web.mjs')));
writeFileSync(join(target, 'VORSCHAU.txt'), [
  'Ein Shop, zwei Welten · Web-Beta ' + version,
  '',
  '1. ZIP vollständig entpacken. Eine aktuelle Node.js-Installation wird benötigt.',
  '2. Im entpackten Ordner ein Terminal öffnen und node vorschau.mjs ausführen.',
  '3. Im Browser http://127.0.0.1:8080/de.html#spiele öffnen und „Im Browser spielen“ wählen.',
  '4. Mit Strg+C im Terminal beenden. Spielstände bleiben im selben Browserprofil unter derselben Adresse.',
  'Für den Offline-Start im Spiel unter „App“ auf die Bereitschaft warten und die direkte Spieladresse merken.',
  'Unter „Jahreskalender“ bzw. „Jahr“ findest du die Termine der beiden Städte auch offline.',
  'Unter „App“ stellst du die Zaubereffekte auf „Automatisch“, „Ruhig“ oder „Animiert“.',
  'Diese Adresse lautet http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/ bei Verwendung des Standardports.',
  'Die Testseite mit Spieleinstieg und lokalem Bericht findest du unter http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/test.html',
  'Spätere Updates lassen sich im Hauptmenü über „App & Offline“ übernehmen.',
  '',
  'Falls Port 8080 belegt ist, mit node vorschau.mjs 8081 einen anderen wählen.',
  'Für den optionalen Windows-Download die separate Datei ' + windows + ' neben vorschau.mjs legen.',
  'Das Startskript lauscht nur auf diesem Computer. Es dient ausschließlich der lokalen Vorschau.',
  'Die Website verwendet die Inhalte aus spiele/ und die Einbindungsfragmente in karten/.',
  'Auf einem Webserver die komprimierten Varianten mit passendem Content-Encoding ausliefern.',
].join('\r\n') + '\r\n');
console.log('Web:', bundle, sizes);
