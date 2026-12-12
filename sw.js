const CACHE = "cloud-7-deps-v3";
const PRECACHE = [
  "https://cdn.jsdelivr.net/npm/dat.gui@0.7.9/build/dat.gui.min.js",
  "https://unpkg.com/@strudel/repl@1.4.0",
  "https://cdn.jsdelivr.net/npm/@csound/browser@7.0.0/dist/csound.js"
];

function kept(url) {
  return url.hostname === "cdn.jsdelivr.net" || url.hostname === "unpkg.com";
}

async function fresh(url) {
  const response = await fetch(url, { mode: "cors", credentials: "omit", redirect: "follow" });
  if (!response.ok) return response;
  return new Response(await response.blob(), {
    status: response.status,
    statusText: response.statusText,
    headers: response.headers
  });
}

async function fromCacheOrNetwork(request) {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(request);
  if (hit) return hit;
  const copy = await fresh(request.url);
  if (copy.ok) await cache.put(request, copy.clone());
  return copy;
}

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE).then(async (cache) => {
      await Promise.all(PRECACHE.map(async (url) => {
        const copy = await fresh(url);
        if (copy.ok) await cache.put(url, copy);
      }));
      await self.skipWaiting();
    })
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter((key) => key !== CACHE).map((key) => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  if (event.request.method !== "GET" || !kept(url)) return;
  event.respondWith(fromCacheOrNetwork(event.request));
});
