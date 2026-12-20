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
const files = ['.js', '.wasm', '.pck', '.audio.worklet.js', '.audio.position.worklet.js', '.icon.png', '.alltag.jpg', '.magie.jpg'];
const hash = createHash('sha256');
for (const suffix of files) hash.update(readFileSync(join(source, 'index' + suffix)));
for (const file of ['shell.html', 'shell.css', 'shell.js', 'card.css']) hash.update(read(file));
const bundle = 'spiel-' + version + '-' + hash.digest('hex').slice(0, 12);
const windows = 'EinShopZweiWelten-' + version + '-windows-x64.zip';
const config = {executable: bundle, fileSizes: {}};
const render = template => template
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
put(bundle + '.css', read('shell.css'));
put('index.html', render(read('shell.html')));
put(bundle + '.card.css', read('card.css'));
const cards = join(target, 'karten');
mkdirSync(cards, {recursive: true});
writeFileSync(join(cards, 'head.html'), '<link rel="stylesheet" href="/spiele/ein-shop-zwei-welten/' + bundle + '.card.css">\n');
for (const lang of ['de', 'en']) writeFileSync(join(cards, lang + '.html'), render(read('card-' + lang + '.html')));
const links = [];
for (const [file, description] of [
  ['GODOT_LICENSE.txt', 'Godot Engine'],
  ['GODOT_COPYRIGHT.txt', 'Bibliotheken der Godot Engine'],
  ['JOURNAL_FONT.txt', 'Handschrift im Werkstattbuch'],
]) {
  const license = join(root, 'legal', file);
  put(file, readFileSync(license));
  links.push('<p><a href="' + file + '">' + description + '</a></p>');
}
put('lizenzen.html', '<!doctype html><html lang="de"><meta charset="utf-8"><title>Lizenzen</title><h1>Ein Shop, zwei Welten · Lizenzen</h1>' + links.join('') + '</html>');
const sizes = {raw: 0, gzip: 0, brotli: 0};
for (const name of readdirSync(webroot)) {
  const bytes = readFileSync(join(webroot, name));
  const compress = /\.(?:js|pck|wasm|html|css)$/.test(name);
  const gz = compress ? gzipSync(bytes, {level: 6}) : bytes;
  const br = compress ? brotliCompressSync(bytes, {params: {[constants.BROTLI_PARAM_QUALITY]: 5}}) : bytes;
  if (compress) {
    put(name + '.gz', gz);
    put(name + '.br', br);
  }
  if (!name.endsWith('.txt') && name !== 'lizenzen.html' && !name.endsWith('.card.css')) {
    sizes.raw += bytes.length;
    sizes.gzip += gz.length;
    sizes.brotli += br.length;
  }
}
writeFileSync(join(target, 'build.json'), JSON.stringify({version, bundle, windows, bytes: sizes}, null, 2));
console.log('Web:', bundle, sizes);
