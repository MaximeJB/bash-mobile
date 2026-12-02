// bash-mobile : l'app s'ouvre et marche sans réseau (métro, avion) une fois chargée une première fois.
// Les fichiers versionnés (?v=…) viennent du cache ; la page et la liste des cours, du réseau d'abord.
// tools/versionner.py met à jour VERSION et les ?v= à chaque construction.
const VERSION = 'v=56ba211377';
const CACHE = 'bash-mobile-' + VERSION;
const FICHIERS = [
  './', 'index.html', 'manifest.webmanifest', 'icon.png', 'icon-192.png', 'icon-512.png',
  'css/app.css?v=56ba211377', 'js/editeur.js?v=56ba211377', 'js/app.mjs?v=56ba211377', 'js/moteur.mjs?v=56ba211377', 'js/commandes.mjs?v=56ba211377',
  'js/erreurs.mjs?v=56ba211377', 'js/fiches.mjs?v=56ba211377', 'vendor/just-bash.mjs?v=56ba211377', 'vendor/tar.mjs?v=56ba211377',
];

self.addEventListener('install', (e) => {
  e.waitUntil((async () => {
    const c = await caches.open(CACHE);
    await c.addAll(FICHIERS);
    // tous les cours, pour pouvoir en changer hors connexion
    try {
      const r = await fetch('data/cours.json', { cache: 'no-cache' });
      const cours = await r.clone().json();
      await c.put('data/cours.json', r);
      await c.addAll(cours.map((x) => x.fichier + '?v=' + (x.version || 1)));
    } catch (err) { /* les cours seront mis en cache à leur ouverture */ }
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    for (const k of await caches.keys()) if (k.startsWith('bash-mobile-') && k !== CACHE) await caches.delete(k);
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin || !url.pathname.startsWith(new URL('./', self.location).pathname)) return;
  if (url.searchParams.has('v')) {
    e.respondWith((async () => {
      const c = await caches.open(CACHE);
      const m = await c.match(req, { ignoreVary: true });
      if (m) return m;
      const r = await fetch(req);
      if (r.ok) c.put(req, r.clone());
      return r;
    })());
    return;
  }
  e.respondWith((async () => {
    try {
      const r = await fetch(req);
      if (r.ok) { const copie = r.clone(); caches.open(CACHE).then((c) => c.put(req, copie)); }
      return r;
    } catch (err) {
      const c = await caches.open(CACHE);
      return (await c.match(req, { ignoreSearch: true })) || (req.mode === 'navigate' ? await c.match('index.html') : undefined) || Response.error();
    }
  })());
});
