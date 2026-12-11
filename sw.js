// Network-first: сайт всегда берётся свежим, кэш нужен только для офлайна.
const CACHE = "journal-v166";
const SHELL = ["./", "./index.html", "./css/smooth.css", "./js/smooth.js", "./css/mini.css", "./css/neo.css", "./css/theme-boost.css", "./js/neo.js", "./js/neo2.js", "./css/flat.css", "./themes/base.css", "./themes/ui.css", "./themes/shape.css", "./css/splash.css", "./css/splash-min.css", "./css/splash-fx.css", "./js/splash-fx.js", "./themes/registry.js", "./themes/engine.js", "./js/modes.js", "./themes/live.js", "./css/modes.css", "./css/round.css", "./css/diary-compact.css", "./css/menu-fix.css", "./css/diary-head.css", "./css/diary-fit.css", "./css/fullscreen-fx.css", "./js/pairs-left.js", "./js/diary-fit.js", "./js/diary.js", "./js/scroll-guard.js", "./js/mini.js", "./js/anim.js", "./css/anim.css", "./js/stylepack.js", "./css/stylepack.css", "./css/diary-sheet.css", "./js/diary-sheet.js", "./css/lib.css", "./js/lib.js", "./js/mat-link.js", "./js/pptx-view.js", "./js/pdf-view.js", "./css/settings-merge.css", "./css/settings-modern.css", "./js/settings-merge.js", "./widget.html", "./js/sched.js", "./manifest.webmanifest", "./icons/icon-192.png", "./icons/icon-512.png", "./icons/apple-touch-icon.png", "./css/styles.css", "./data/diary-data.js", "./data/sched-groups.js", "./js/exams.js", "./js/stress.js", "./icons/icon-maskable-512.png", "./icons/favicon.png", "./data/codes.bin", "./data/prac.bin"];

self.addEventListener("install", e => {
  e.waitUntil(
    caches.open(CACHE).then(c => Promise.all(SHELL.map(u => c.add(u).catch(() => {})))).then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", e => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", e => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  if (url.origin !== location.origin) return;      // Firebase, Telegram и Worker не трогаем
  if (url.pathname.indexOf("/api/") !== -1) return;

  // Файлы с ?v=… неизменны для своей версии: берём из кэша сразу, без сети (быстрый запуск)
  const versioned = /[?&]v=/.test(url.search) && req.mode !== "navigate";
  e.respondWith((async () => {
    if (versioned) { const fast = await caches.match(req); if (fast) return fast; }
    try {
      const ac = new AbortController();
      const timer = setTimeout(() => ac.abort(), 4000);   // слабая сеть: через 4 с берём сохранённую копию
      let res;
      try { res = await fetch(req, versioned ? { signal: ac.signal } : { cache: "no-store", signal: ac.signal }); } finally { clearTimeout(timer); }
      if (res && res.ok) {
        const copy = res.clone();
        caches.open(CACHE).then(c => c.put(req, copy)).catch(() => {});
      }
      return res;
    } catch (err) {
      const hit = (await caches.match(req)) || (await caches.match(req, { ignoreSearch: true }));
      if (hit) return hit;
      if (err && err.name === "AbortError") { try { return await fetch(req); } catch (e2) {} }   // копии нет — ждём сеть как раньше
      if (req.mode === "navigate") {
        return (await caches.match("./index.html")) || (await caches.match("./")) || Response.error();
      }
      return Response.error();
    }
  })());
});
