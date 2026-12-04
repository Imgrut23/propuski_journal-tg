// Страница — сеть первой; скрипты, стили и данные — из кэша с фоновым обновлением (версии в адресе ?v=хэш).
const CACHE = "journal-d6f429df";
const SHELL = ["./", "./index.html", "./manifest.webmanifest", "./icon-192.png", "./icon-512.png", "./apple-touch-icon.png", "./widget.html", "./modes.js", "./modes.css", "./themes/base.css", "./themes/ui.css", "./themes/shape.css", "./splash.css", "./splash-min.css", "./splash-fx.css", "./mini.css", "./flat.css", "./diary-sheet.css", "./lib.css", "./exam-ans.css", "./settings-merge.css", "./round.css", "./diary-compact.css", "./menu-fix.css", "./diary-head.css", "./js/ios-inst-js.js", "./js/perf-tier.js", "./js/perf-early.js", "./scroll-guard.js", "./themes/registry.js", "./themes/engine.js", "./themes/live.js", "./js/settings-js.js", "./splash-fx.js", "./js/splash-js.js", "./js/main.js", "./diary-data.js", "./diary.js", "./pairs-left.js", "./sched.js", "./js/extra-js.js", "./js/hz120-js.js", "./js/net-js.js", "./js/girl-js.js", "./js/parallax-js.js", "./js/cal-btn-js.js", "./exams.js", "./js/pdf-js.js", "./js/diary-exam-js.js", "./js/svc-health-js.js", "./js/mark-struct-js.js", "./js/logout-all-js.js", "./js/sa-js.js", "./js/sa-tbl-js.js", "./js/login-js.js", "./js/lec-js.js", "./js/sec-js.js", "./js/clr-js.js", "./js/feat-js.js", "./js/own-js.js", "./js/fs-js.js", "./js/auth-js.js", "./js/install-js.js", "./js/hrs-js.js", "./js/q-copy-js.js", "./js/news-js.js", "./js/island-js.js", "./js/fit-uijs.js", "./js/codes-js.js", "./js/prac-js.js", "./js/top-zone-js.js", "./js/jrn-js.js", "./js/top-row-js.js", "./js/ntf-stack-js.js", "./js/exam-next-js.js", "./js/bottom-zone-js.js", "./mini.js", "./diary-sheet.js", "./pptx-view.js", "./pdf-view.js", "./lib.js", "./exam-ans.js", "./settings-merge.js", "./js/dock-menu-js.js", "./js/pub-journal-js.js", "./js/ux-refresh-js.js"];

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

  const isPage = req.mode === "navigate" || /(\/|index\.html|widget\.html|manifest\.webmanifest)$/.test(url.pathname);

  // Страница: сеть первой (4 с), при слабой сети — сохранённая копия.
  if (isPage) {
    e.respondWith((async () => {
      try {
        const ac = new AbortController();
        const timer = setTimeout(() => ac.abort(), 4000);
        let res;
        try { res = await fetch(req, { cache: "no-cache", signal: ac.signal }); } finally { clearTimeout(timer); }
        if (res && res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)).catch(() => {}); }
        return res;
      } catch (err) {
        const hit = (await caches.match(req)) || (await caches.match("./index.html")) || (await caches.match("./"));
        if (hit) return hit;
        try { return await fetch(req); } catch (e2) { return Response.error(); }
      }
    })());
    return;
  }

  // Остальное (js/css/данные/шрифты/wasm): сразу из кэша, обновление — в фоне.
  // Адреса с ?v=<хэш> меняются вместе с файлом, поэтому старой версии не будет.
  e.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const hit = await cache.match(req);
    const net = fetch(req).then(res => { if (res && res.ok) cache.put(req, res.clone()).catch(() => {}); return res; });
    if (hit) { net.catch(() => {}); return hit; }
    try { return await net; } catch (err) { return Response.error(); }
  })());
});
