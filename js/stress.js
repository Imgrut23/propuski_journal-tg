/* Стресс-тест производительности. Запуск: Настройки → «⚡ Стресс-тест» или адрес с ?stress.
   Меряет FPS в покое, при автопрокрутке, при переключении вкладок, время кадров, долгие задачи, тяжёлые эффекты.
   Результат — короткий текст: кнопка «Скопировать», его можно целиком отправить разработчику. */
(function () {
  "use strict";
  var root = document.documentElement, $ = function (id) { return document.getElementById(id); };
  var longTasks = [], po = null;
  try { po = new PerformanceObserver(function (l) { l.getEntries().forEach(function (e) { longTasks.push(e.duration); }); }); po.observe({ entryTypes: ["longtask"] }); } catch (e) {}

  function sleep(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  /* собирает длительности кадров за ms миллисекунд */
  function frames(ms) {
    return new Promise(function (res) {
      var d = [], last = 0, t0 = 0;
      function f(t) {
        if (!t0) t0 = t;
        if (last) d.push(t - last); last = t;
        if (t - t0 < ms) requestAnimationFrame(f); else res(d);
      }
      requestAnimationFrame(f);
    });
  }
  function stat(d) {
    if (d.length < 3) return { fps: 0, p95: 0, max: 0, jank: 0, n: d.length };
    var s = d.slice().sort(function (a, b) { return a - b; }), sum = d.reduce(function (a, b) { return a + b; }, 0);
    var med = s[s.length >> 1];
    return { fps: Math.round(1000 / (sum / d.length)), med: +med.toFixed(1), p95: +s[Math.floor(s.length * .95)].toFixed(1), max: +s[s.length - 1].toFixed(0),
      jank: d.filter(function (x) { return x > 33.4; }).length, n: d.length };
  }
  function fmt(n, st) { return st.n < 3 ? n + ": нет данных" : n + ": " + st.fps + " FPS, медиана кадра " + st.med + " мс, p95 " + st.p95 + " мс, макс " + st.max + " мс, рывков(>33 мс) " + st.jank + "/" + st.n; }

  function scroller() {
    var c = ["#stSheet .tp-scroll", "#schedule", "#schedView", "main", "body"];
    for (var i = 0; i < c.length; i++) { var e = document.querySelector(c[i]); if (e && e.scrollHeight > e.clientHeight + 40) return e; }
    return document.scrollingElement || document.body;
  }
  async function autoScroll(el, ms) {
    var t0 = performance.now(), max = Math.max(1, el.scrollHeight - el.clientHeight), dir = 1, pos = el.scrollTop;
    var p = frames(ms);
    await new Promise(function (r) {
      function s(t) {
        var k = t - t0; if (k > ms) return r();
        pos += dir * (max / 700) * 16; if (pos > max) { pos = max; dir = -1; } if (pos < 0) { pos = 0; dir = 1; }
        el.scrollTop = pos; requestAnimationFrame(s);
      }
      requestAnimationFrame(s);
    });
    return stat(await p);
  }
  async function tabSwitch() {
    var btns = [].slice.call(document.querySelectorAll("#bnav button[data-tab]")).filter(function (b) { return b.offsetParent; });
    if (btns.length < 2) return null;
    var res = [], all = [];
    for (var r = 0; r < 2; r++) for (var i = 0; i < btns.length; i++) {
      var t0 = performance.now(); btns[i].click();
      var d = await frames(450); all = all.concat(d);
      var sd = stat(d); res.push(sd.max);
    }
    btns[0].click();
    var st = stat(all); st.worst = Math.max.apply(null, res); st.cnt = res.length;
    return st;
  }
  function heavy() {
    var bd = 0, anim = 0, blur = 0, nodes = document.getElementsByTagName("*").length;
    var els = document.querySelectorAll("body *"), lim = Math.min(els.length, 4000);
    for (var i = 0; i < lim; i++) {
      var e = els[i]; if (!e.offsetParent && e.tagName !== "BODY") continue;
      var cs = getComputedStyle(e);
      if (cs.backdropFilter && cs.backdropFilter !== "none") bd++;
      if (cs.filter && cs.filter !== "none") blur++;
      if (cs.animationName && cs.animationName !== "none" && cs.animationIterationCount === "infinite") anim++;
    }
    return { nodes: nodes, backdrop: bd, filter: blur, infAnim: anim, scanned: lim };
  }

  var box = null, out = null, btnRun = null;
  function ui() {
    if (box) return;
    box = document.createElement("div");
    box.style.cssText = "position:fixed;inset:0;z-index:99999;background:#0b0d14;color:#e8ecff;font:13px/1.45 ui-monospace,Menlo,monospace;display:flex;flex-direction:column;padding:calc(12px + env(safe-area-inset-top)) 12px calc(12px + env(safe-area-inset-bottom))";
    box.innerHTML = '<div style="display:flex;gap:8px;align-items:center;margin-bottom:10px"><b style="flex:1;font-size:15px">⚡ Стресс-тест</b>' +
      '<button id="stGo" style="padding:9px 14px;border-radius:12px;border:0;background:#6d5dfc;color:#fff;font-weight:700">Запустить</button>' +
      '<button id="stCp" style="padding:9px 14px;border-radius:12px;border:0;background:#2a2f45;color:#fff">Копировать</button>' +
      '<button id="stX" style="padding:9px 12px;border-radius:12px;border:0;background:#2a2f45;color:#fff">✕</button></div>' +
      '<pre id="stOut" style="flex:1;margin:0;overflow:auto;white-space:pre-wrap;user-select:text;-webkit-user-select:text">Нажми «Запустить». Тест идёт ~40 секунд: не трогай экран. Потом «Копировать» и отправь текст.</pre>';
    document.body.appendChild(box);
    out = box.querySelector("#stOut"); btnRun = box.querySelector("#stGo");
    box.querySelector("#stX").onclick = function () { box.style.display = "none"; };
    btnRun.onclick = run;
    box.querySelector("#stCp").onclick = function () {
      var t = out.textContent;
      (navigator.clipboard && navigator.clipboard.writeText ? navigator.clipboard.writeText(t) : Promise.reject()).then(function () { box.querySelector("#stCp").textContent = "Скопировано ✓"; }, function () {
        var r = document.createRange(); r.selectNodeContents(out); var s = getSelection(); s.removeAllRanges(); s.addRange(r); box.querySelector("#stCp").textContent = "Выдели и копируй";
      });
    };
  }
  function log(s) { out.textContent = s; }

  var running = false;
  async function run() {
    if (running) return; running = true; btnRun.disabled = true;
    var L = [], step = function (s) { L.push(s); log(L.join("\n")); };
    try {
      var live = window.TPLive, tp = root.getAttribute("data-tp") || "—";
      step("Ждём 1.5 с…"); await sleep(1500); longTasks.length = 0;
      var nav = navigator, c = nav.connection || {};
      var info = ["UA: " + nav.userAgent.replace(/\s+/g, " ").slice(0, 120), "Экран: " + innerWidth + "×" + innerHeight + " @" + devicePixelRatio + "x",
        "Ядер: " + (nav.hardwareConcurrency || "?") + ", память: " + (nav.deviceMemory || "?") + " ГБ",
        "Режим: " + (root.getAttribute("data-mode") || "?") + ", тема: " + tp + "/" + (root.getAttribute("data-theme") || "?") + ", стиль карточек: " + (root.getAttribute("data-st") || "—"),
        "Классы html: " + root.className.split(/\s+/).filter(function (x) { return /perf|eco|lite|neo|oled|glass|st-lock|lb-lock/.test(x); }).join(" "),
        "Живой фон: " + (live ? ("уровень " + live.level() + ", цель " + live.target() + " FPS, факт " + live.fps() + " FPS, вид " + (live.kind && live.kind())) : "нет")];
      step(info.join("\n")); step("\n1/4 Покой (5 с)…");
      var idle = stat(await frames(5000)); step(fmt("Покой", idle));
      step("2/4 Автопрокрутка (8 с)…");
      var sc = await autoScroll(scroller(), 8000); step(fmt("Прокрутка", sc));
      step("3/4 Переключение вкладок внизу…");
      var tb = await tabSwitch(); step(tb ? fmt("Вкладки", tb) + ", худший переход: пик " + tb.worst + " мс" : "Вкладки: нижняя панель не найдена");
      step("4/4 Тяжёлые эффекты…");
      var h = heavy(); step("DOM: " + h.nodes + " узлов; backdrop-filter: " + h.backdrop + "; filter: " + h.filter + "; бесконечных анимаций: " + h.infAnim);
      var lt = longTasks.slice().sort(function (a, b) { return b - a; });
      var mem = performance.memory ? Math.round(performance.memory.usedJSHeapSize / 1048576) + " МБ" : "н/д";
      step("Долгих задач (>50 мс): " + lt.length + (lt.length ? ", топ: " + lt.slice(0, 5).map(function (x) { return Math.round(x); }).join(", ") + " мс" : "") + "; JS-память: " + mem);
      var worst = Math.min(idle.fps || 999, sc.fps || 999, tb ? tb.fps : 999);
      var verdict = worst >= 55 ? "ОК: плавно" : worst >= 40 ? "средне: заметны просадки" : "ПЛОХО: сильные лаги";
      var sus = [];
      if (h.backdrop > 3) sus.push("много backdrop-filter (" + h.backdrop + ")");
      if (h.infAnim > 4) sus.push("много бесконечных анимаций (" + h.infAnim + ")");
      if (h.nodes > 6000) sus.push("тяжёлый DOM (" + h.nodes + ")");
      if (idle.fps && idle.fps < 50) sus.push("просадки даже в покое: виноват фон/анимации");
      if (sc.fps && sc.fps < 45) sus.push("тормозит прокрутка");
      if (tb && tb.fps < 45) sus.push("тормозят переходы между вкладками");
      step("\nИТОГ: " + verdict + (sus.length ? "\nПодозрения: " + sus.join("; ") : ""));
    } catch (e) { step("Ошибка теста: " + (e && e.message)); }
    running = false; btnRun.disabled = false; btnRun.textContent = "Повторить";
  }
  window.StressTest = { open: function () { ui(); box.style.display = "flex"; }, run: function () { ui(); box.style.display = "flex"; run(); } };
  if (/[?&#]stress\b/.test(location.search + location.hash)) addEventListener("load", function () { setTimeout(window.StressTest.open, 600); });
})();
