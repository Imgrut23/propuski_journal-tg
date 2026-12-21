// Service Worker «Журнала пропусков». Генерируется: python3 tools/sync_sw.py (шаблон — tools/sw.template.js)
const CACHE = "journal-v200";
const SHELL = ["./", "./index.html", "./widget.html", "./manifest.webmanifest", "./js/core/fb-auth.js?v=1", "./js/core/modes.js?v=3.5", "./css/base.css?v=1", "./js/core/stylepack.js?v=3", "./css/main.css?v=3.2", "./js/core/scroll-guard.js?v=1", "./themes/registry.js?v=5", "./themes/engine.js?v=12", "./themes/live.js?v=9", "./js/fx/neo.js?v=11", "./js/fx/neo2.js?v=9.1", "./icons/favicon.png", "./icons/apple-touch-icon.png", "./js/fx/splash-fx.js?v=1", "./js/core/app.js?v=1.1.2.1", "./data/diary-data.js?v=3", "./data/sched-groups.js?v=1", "./js/diary/diary.js?v=10", "./js/diary/pairs-left.js?v=1", "./js/diary/diary-fit.js?v=4", "./js/diary/sched.js?v=1", "./js/features/extra.js?v=1", "./js/diary/exams.js?v=1", "./js/dev/stress.js?v=2", "./js/features/report-pdf.js?v=1", "./js/diary/exam-inline.js?v=1", "./js/features/login.js?v=1.1", "./js/features/feat.js?v=1", "./js/features/hours.js?v=1", "./js/features/news.js?v=1", "./js/features/island.js?v=1", "./js/features/codes.js?v=2", "./js/features/practice.js?v=1", "./js/fx/mini.js?v=12", "./js/diary/diary-sheet.js?v=10", "./js/library/pptx-view.js?v=7", "./js/library/pdf-view.js?v=2", "./js/core/lib.js?v=25.1", "./js/library/lib-upload.js?v=4", "./js/settings/menu.js?v=40", "./js/core/desktop.js?v=1", "./css/late.css?v=5.3", "./js/fx/anim.js?v=3", "./js/core/smooth.js?v=3", "./js/settings/sync.js?v=2", "./js/features/install-choice.js?v=1", "./js/features/diary-only.js?v=1", "./icons/icon-192.png", "./icons/icon-512.png", "./icons/icon-maskable-512.png", "./data/codes.bin", "./data/prac.bin"];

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
