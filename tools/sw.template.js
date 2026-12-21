// Service Worker «Журнала пропусков». Генерируется: python3 tools/sync_sw.py (шаблон — tools/sw.template.js)
const CACHE = "__CACHE__";
const SHELL = __SHELL__;

// Статика, которая меняется только вместе с номером кэша или ?v= — отдаём из кэша без сети
const STATIC = /\/(?:js|css|themes|data|icons|vendor)\//;

self.addEventListener("install", (e) => {
  e.waitUntil(
    caches.open(CACHE)
      // cache:"reload" — не брать устаревшую копию из HTTP-кэша браузера; ошибки отдельных файлов не рушат установку
      .then((c) => Promise.all(SHELL.map((u) => c.add(new Request(u, { cache: "reload" })).catch(() => {}))))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

async function fromCache(req) {
  return (await caches.match(req)) || (await caches.match(req, { ignoreSearch: true }));
}

async function networkFirst(req, fresh) {
  const ac = new AbortController();
  const timer = setTimeout(() => ac.abort(), 4000);
  try {
    const res = await fetch(req, fresh ? { cache: "no-store", signal: ac.signal } : { signal: ac.signal });
    if (res && res.ok) {
      const copy = res.clone();
      caches.open(CACHE).then((c) => c.put(req, copy)).catch(() => {});
    }
    return res;
  } catch (err) {
    const hit = await fromCache(req);
    if (hit) return hit;
    if (req.mode === "navigate") return (await caches.match("./index.html")) || (await caches.match("./")) || Response.error();
    if (err && err.name === "AbortError") { try { return await fetch(req); } catch (e2) {} }
    return Response.error();
  } finally {
    clearTimeout(timer);
  }
}

self.addEventListener("fetch", (e) => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  if (url.origin !== location.origin) return;
  if (url.pathname.indexOf("/api/") !== -1) return;
  if (url.pathname.indexOf("/lectures/blobs/") !== -1) return; // тяжёлые зашифрованные лекции — мимо кэша SW
  if (req.headers.has("range")) return;                 // видео/аудио: не ломаем частичные ответы

  const isNav = req.mode === "navigate";
  const versioned = /[?&]v=/.test(url.search);
  const isStatic = !isNav && (versioned || STATIC.test(url.pathname));

  e.respondWith((async () => {
    if (isStatic) {
      const hit = await caches.match(req);
      if (hit) return hit;
    }
    return networkFirst(req, !isStatic);
  })());
});
