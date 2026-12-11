// Kalorie – service worker
// Při každé změně aplikace zvyš číslo verze, ať se stará mezipaměť smaže.
const VERSION = 'kalorie-v4';
const SHELL = [
  './',
  './index.html',
  './manifest.webmanifest',
  './icons/apple-touch-icon.png',
  './icons/icon-192.png',
  './icons/icon-512.png',
  './icons/icon-maskable-512.png',
  './icons/favicon-32.png',
  './vendor/zxing.min.js'
];

self.addEventListener('install', event => {
  event.waitUntil(caches.open(VERSION).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== VERSION).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

// Stránka: ukáže se hned z mezipaměti a na pozadí se stáhne novější verze
// (projeví se při dalším otevření). Ikony a manifest: rovnou z mezipaměti.
self.addEventListener('fetch', event => {
  const req = event.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== location.origin) return;

  if (req.mode === 'navigate') {
    event.respondWith(
      caches.open(VERSION).then(async cache => {
        const cached = await cache.match('./index.html');
        const fresh = fetch(req).then(res => {
          if (res && res.ok) cache.put('./index.html', res.clone());
          return res;
        }).catch(() => null);
        if (cached) { event.waitUntil(fresh); return cached; }
        return (await fresh) || new Response('Offline', { status: 503 });
      })
    );
    return;
  }

  event.respondWith(
    caches.match(req).then(cached => cached || fetch(req).then(res => {
      if (res && res.ok) { const copy = res.clone(); caches.open(VERSION).then(c => c.put(req, copy)); }
      return res;
    }))
  );
});
