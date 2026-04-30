/*
 * DREAM Tracker — Service Worker
 *
 * Strategia di cache:
 * - HTML/CSS/JS/icons: cache-first (veloce, raramente cambia)
 * - dream_scores_full.csv: network-first (sempre prova online, fallback cache)
 *
 * Il version bump della cache forza il refresh quando aggiorni i file.
 * Cambia CACHE_VERSION quando modifichi assets statici.
 */

const CACHE_VERSION = 'dream-tracker-v1';
const STATIC_ASSETS = [
  './',
  './index.html',
  './login.html',
  './manifest.json',
  './icon-192.png',
  './icon-512.png'
];

const DATA_FILES = [
  './data/dream_scores_full.csv',
  './data/dream_regime_history.csv'
];

// ── Install: pre-cache statici ─────────────────────────────────
self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_VERSION)
      .then(cache => cache.addAll(STATIC_ASSETS))
      .then(() => self.skipWaiting())
  );
});

// ── Activate: pulisci vecchie cache ─────────────────────────────
self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(keys =>
      Promise.all(
        keys.filter(k => k !== CACHE_VERSION)
            .map(k => caches.delete(k))
      )
    ).then(() => self.clients.claim())
  );
});

// ── Fetch: routing strategie ────────────────────────────────────
self.addEventListener('fetch', event => {
  const url = new URL(event.request.url);

  // CSV dati: network-first (sempre prova fresh, fallback cache offline)
  if (url.pathname.endsWith('.csv')) {
    event.respondWith(
      fetch(event.request)
        .then(response => {
          // Clona e salva in cache la versione fresca
          const clone = response.clone();
          caches.open(CACHE_VERSION).then(c => c.put(event.request, clone));
          return response;
        })
        .catch(() => caches.match(event.request))
    );
    return;
  }

  // Statici: cache-first
  event.respondWith(
    caches.match(event.request).then(cached => {
      return cached || fetch(event.request).then(response => {
        // Cache solo risposte ok same-origin
        if (response.ok && url.origin === self.location.origin) {
          const clone = response.clone();
          caches.open(CACHE_VERSION).then(c => c.put(event.request, clone));
        }
        return response;
      });
    })
  );
});
