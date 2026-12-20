'use strict';

// Each release gets its own complete snapshot. A worker can take over only
// after every asset was cached and the previous game windows were closed.
const prefix = 'onekoswork-ein-shop-zwei-welten:';
const cacheName = prefix + '__BUNDLE__';
const baseURL = self.registration.scope;
const page = new URL('__BUNDLE__.offline.html', baseURL).href;
const assets = new Set(__ASSETS__.map(name => new URL(name, baseURL).href));

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    // The browser has just fetched the larger immutable files for Godot.
    // Reuse its HTTP cache when possible. Cache.addAll commits atomically.
    const requests = Array.from(assets, url => new Request(url, {cache: 'force-cache'}));
    await cache.addAll(requests);
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith(prefix) && key !== cacheName) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || request.headers.has('Range')) return;
  const url = new URL(request.url);
  url.search = '';
  const entry = request.mode === 'navigate' &&
    (url.href === baseURL || url.href === new URL('index.html', baseURL).href);
  if (!entry && !assets.has(url.href)) return;
  event.respondWith((async () => {
    const hit = await caches.match(entry ? page : url.href, {cacheName, ignoreVary: true});
    return hit || fetch(request);
  })());
});
