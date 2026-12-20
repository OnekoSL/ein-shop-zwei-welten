// Loopback only. Deliberately serves no project sources or savegame directories.
import { createServer } from 'node:http';
import { createReadStream, existsSync, readFileSync, statSync } from 'node:fs';
import { extname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const project = fileURLToPath(new URL('../', import.meta.url));
const version = process.argv[2] ?? readFileSync(join(project, 'game/project.godot'), 'utf8').match(/^config\/version="([\d.]+)"/m)[1];
const port = Number(process.argv[3] ?? 8080);
if (!/^\d+\.\d+\.\d+$/.test(version)) throw Error('Version im Format 0.13.0 angeben.');
const root = join(project, 'build/web/EinShopZweiWelten-' + version);
const {bundle, windows} = JSON.parse(readFileSync(join(root, 'build.json'), 'utf8'));
const base = '/spiele/ein-shop-zwei-welten/';
const types = {
  '.html': 'text/html; charset=utf-8', '.txt': 'text/plain; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.wasm': 'application/wasm', '.pck': 'application/octet-stream',
  '.jpg': 'image/jpeg', '.png': 'image/png', '.zip': 'application/zip',
};
createServer((req, res) => {
  const path = new URL(req.url, 'http://localhost').pathname;
  const fail = code => { res.writeHead(code); res.end(); };
  if (!['GET', 'HEAD'].includes(req.method)) return fail(405);
  if (path === '/' || path === base.slice(0, -1)) {
    res.writeHead(302, {Location: base});
    return res.end();
  }
  if (path === '/de.html' || path === '/en.html') {
    const lang = path.slice(1, 3);
    const fragment = file => readFileSync(join(root, 'karten', file + '.html'), 'utf8');
    const id = lang === 'de' ? 'spiele' : 'games';
    const html = '<!doctype html><html lang="' + lang + '"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">' +
      '<title>Oneko’s Work · Kartenvorschau</title>' + fragment('head') +
      '<main id="' + id + '" style="max-width:68rem;margin:5vh auto;padding:10px;font:1rem system-ui">' +
      '<p><a href="/de.html#spiele">DE</a> · <a href="/en.html#games">EN</a></p>' + fragment(lang) + '</main></html>';
    res.writeHead(200, {'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store'});
    return res.end(req.method === 'HEAD' ? undefined : html);
  }
  if (!path.startsWith(base)) return fail(404);
  const name = path.slice(base.length) || 'index.html';
  if (!/^[\w.-]+$/.test(name) || !types[extname(name)]) return fail(404);
  let file = name === windows ? join(project, 'build/windows', windows) : join(root, base, name);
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
}).listen(port, '127.0.0.1', () => console.log('http://127.0.0.1:' + port + base));
