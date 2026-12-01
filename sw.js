// Service worker: dzięki niemu gra działa bez internetu.
// Gdy internet jest – pobiera najnowszą wersję gry (aktualizacje docierają same),
// gdy go nie ma – uruchamia wersję zapisaną w pamięci komputera.
const CACHE = 'galeria-sztuki-v1';
const FILES = ['./', './index.html', './manifest.webmanifest',
  './ikony/icon-192.png', './ikony/icon-512.png', './ikony/icon-maskable-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== location.origin) return;
  e.respondWith(
    fetch(req)
      .then(res => {
        if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
        return res;
      })
      .catch(() => caches.match(req, { ignoreSearch: true }).then(r => r || caches.match('./index.html')))
  );
});
