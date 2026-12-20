// Loopback only. Deliberately serves no project sources or savegame directories.
import { createServer } from 'node:http';
import { createReadStream, existsSync, readFileSync, statSync } from 'node:fs';
import { extname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = fileURLToPath(new URL('./', import.meta.url));
const project = join(here, '..');
const standalone = existsSync(join(here, 'build.json'));
function projectBuild() {
  const version = process.argv[2] ?? readFileSync(join(project, 'game/project.godot'), 'utf8').match(/^config\/version="([\d.]+)"/m)[1];
  if (!/^\d+\.\d+\.\d+$/.test(version)) throw Error('Version im Format 0.15.0 angeben.');
  return join(project, 'build/web/EinShopZweiWelten-' + version);
}
const port = Number(process.argv[standalone ? 2 : 3] ?? 8080);
if (!Number.isInteger(port) || port < 1 || port > 65535) throw Error('Port zwischen 1 und 65535 angeben.');
const root = standalone ? here : projectBuild();
const {version, bundle, windows, bytes} = JSON.parse(readFileSync(join(root, 'build.json'), 'utf8'));
if (!/^\d+\.\d+\.\d+$/.test(version) || windows !== 'EinShopZweiWelten-' + version + '-windows-x64.zip') throw Error('Ungültige build.json.');
const download = join(standalone ? root : join(project, 'build/windows'), windows);
const base = '/spiele/ein-shop-zwei-welten/';
const types = {
  '.html': 'text/html; charset=utf-8', '.txt': 'text/plain; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.wasm': 'application/wasm', '.pck': 'application/octet-stream',
  '.webmanifest': 'application/manifest+json; charset=utf-8',
  '.jpg': 'image/jpeg', '.png': 'image/png', '.zip': 'application/zip',
};
createServer((req, res) => {
  const path = new URL(req.url, 'http://localhost').pathname;
  const fail = code => { res.writeHead(code); res.end(); };
  if (!['GET', 'HEAD'].includes(req.method)) return fail(405);
  if (path === '/' || path === base.slice(0, -1)) {
    res.writeHead(302, {Location: path === '/' && standalone ? '/de.html#spiele' : base});
    return res.end();
  }
  if (path === '/de.html' || path === '/en.html') {
    const lang = path.slice(1, 3);
    const fragment = file => readFileSync(join(root, 'karten', file + '.html'), 'utf8');
    const id = lang === 'de' ? 'spiele' : 'games';
    const mb = (bytes.brotli / 1000000).toLocaleString(lang, {maximumFractionDigits: 2});
    const label = lang === 'de' ? 'Lokale Vorschau' : 'Local preview';
    const hint = existsSync(download) ? '' : lang === 'de' ? ' · Windows-ZIP separat erhältlich' : ' · Windows ZIP available separately';
    const html = '<!doctype html><html lang="' + lang + '"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">' +
      '<title>Oneko’s Work · Kartenvorschau</title>' + fragment('head') +
      '<main id="' + id + '" style="max-width:68rem;margin:5vh auto;padding:10px;font:1rem system-ui">' +
      '<p><a href="/de.html#spiele">DE</a> · <a href="/en.html#games">EN</a></p>' + fragment(lang) +
      '<p style="color:#435c54">' + label + ' · ' + version + ' · ' + mb + ' MB (Brotli)' + hint + '</p></main></html>';
    res.writeHead(200, {'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store'});
    return res.end(req.method === 'HEAD' ? undefined : html);
  }
  if (!path.startsWith(base)) return fail(404);
  const name = path.slice(base.length) || 'index.html';
  if (!/^[\w.-]+$/.test(name) || !types[extname(name)]) return fail(404);
  let file = name === windows ? download : join(root, base, name);
  if (!existsSync(file) || !statSync(file).isFile()) return fail(404);
  const headers = {
    'Content-Type': types[extname(name)],
    'X-Content-Type-Options': 'nosniff',
    'Cache-Control': name.startsWith(bundle + '.') ? 'public, max-age=31536000, immutable' : 'no-store',
    'Vary': 'Accept-Encoding',
  };
  const accept = (req.headers['accept-encoding'] ?? '').split(',').map(s => s.trim().split(/\s*;\s*q=/i));
  for (const [coding, suffix] of [['br', '.br'], ['gzip', '.gz']]) {
    if (accept.some(([key, q]) => key === coding && Number(q ?? 1) > 0) && existsSync(file + suffix)) {
      headers['Content-Encoding'] = coding;
      file += suffix;
      break;
    }
  }
  headers['Content-Length'] = statSync(file).size;
  res.writeHead(200, headers);
  if (req.method === 'HEAD') return res.end();
  createReadStream(file).on('error', () => res.destroy()).pipe(res);
}).listen(port, '127.0.0.1', () => console.log('http://127.0.0.1:' + port + (standalone ? '/de.html#spiele' : base)));
