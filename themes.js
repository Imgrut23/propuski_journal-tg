/* Темы оформления с динамикой «день / ночь».
   • «Небо» — 7 фаз суток (рассвет, утро, день, золотой час, закат, ночь, глубокая ночь).
   • Остальные темы — пара палитр: день и ночь, переключаются по времени (или по выбору «Светлая/Тёмная»).
   • Фон живой: солнце днём и луна ночью ходят по дуге, ночью появляются звёзды.
   Выбор хранится в localStorage: set:tp (тема), set:tph (фаза «Неба», пусто = по часам).
   Всё лежит в слое @layer tp (themes.css). Если тема «Классика» — файл ничего не меняет. */
(function () {
  "use strict";
  var KP = "set:tp", KH = "set:tph";
  var PACKS = [{"id": "", "name": "Классика", "ico": "🎛", "sub": "как раньше", "sw": ["#ffffff", "#175bc4", "#171717", "#3280ff"]}, {"id": "sky", "name": "Небо", "ico": "🌤", "sub": "7 фаз за сутки", "sw": ["#f1f6fd", "#2563eb", "#0a1022", "#6ea8ff"], "ph": {"dawn": {"n": "Рассвет", "a": 4, "b": 7, "h": 5.5, "pg": "#1b1426", "dk": 1, "orb": "#ff9a7a"}, "morning": {"n": "Утро", "a": 7, "b": 11, "h": 9, "pg": "#e8f3fb", "dk": 0, "orb": "#ffe08a"}, "day": {"n": "День", "a": 11, "b": 16, "h": 13.5, "pg": "#f1f6fd", "dk": 0, "orb": "#fff3b0"}, "golden": {"n": "Золотой час", "a": 16, "b": 19, "h": 17.5, "pg": "#fbefdc", "dk": 0, "orb": "#ffb347"}, "dusk": {"n": "Закат", "a": 19, "b": 21, "h": 20, "pg": "#1e1530", "dk": 1, "orb": "#ff6f91"}, "night": {"n": "Ночь", "a": 21, "b": 24, "h": 22.5, "pg": "#0a1022", "dk": 1, "orb": "#cfd8ff"}, "deep": {"n": "Глубокая ночь", "a": 0, "b": 4, "h": 2, "pg": "#070b1a", "dk": 1, "orb": "#b8c4ff"}}}, {"id": "gta6", "name": "GTA VI", "ico": "🌴", "sub": "закат Вайс-Сити", "sw": ["#ffeede", "#d6226f", "#14072a", "#ff4f9a"], "pg": ["#ffeede", "#14072a"], "orb": ["#dbdea1", "#dfdde9"]}, {"id": "ocean", "name": "Океан", "ico": "🌊", "sub": "бирюза и глубина", "sw": ["#e6f4f7", "#0e7c93", "#06161d", "#3cc4dd"], "pg": ["#e6f4f7", "#06161d"], "orb": ["#e1e2a6", "#cce3f9"]}, {"id": "forest", "name": "Лес", "ico": "🌲", "sub": "мох и хвоя", "sw": ["#eef3e8", "#2f7d32", "#0b140d", "#6fcf6f"], "pg": ["#eef3e8", "#0b140d"], "orb": ["#efe494", "#d6e3ed"]}, {"id": "sakura", "name": "Сакура", "ico": "🌸", "sub": "нежно-розовая", "sw": ["#fcecf1", "#cc3b74", "#1a0e15", "#ff8fb8"], "pg": ["#fcecf1", "#1a0e15"], "orb": ["#ffdca3", "#dfddf9"]}, {"id": "lavender", "name": "Лаванда", "ico": "💜", "sub": "сиреневый покой", "sw": ["#f1edfb", "#6d4aff", "#110c1f", "#a98bff"], "pg": ["#f1edfb", "#110c1f"], "orb": ["#f4dbad", "#dadcff"]}, {"id": "desert", "name": "Пустыня", "ico": "🏜", "sub": "песок и закат", "sw": ["#f6ecdc", "#b85016", "#17100a", "#f08c3a"], "pg": ["#f6ecdc", "#17100a"], "orb": ["#fcdf92", "#dfdfed"]}, {"id": "cosmos", "name": "Космос", "ico": "🪐", "sub": "туманность", "sw": ["#eceaf8", "#5b3fd1", "#05030f", "#8f7bff"], "pg": ["#eceaf8", "#05030f"], "orb": ["#fbd19f", "#dfd3f6"]}, {"id": "neon", "name": "Неон", "ico": "⚡", "sub": "киберпанк", "sw": ["#f3f4f8", "#c4128f", "#07070d", "#ff3df0"], "pg": ["#f3f4f8", "#07070d"], "orb": ["#dbe0a5", "#c1e3ff"]}, {"id": "aurora", "name": "Сияние", "ico": "🌌", "sub": "северное небо", "sw": ["#e8f6f3", "#09806f", "#060d16", "#3de0b4"], "pg": ["#e8f6f3", "#060d16"], "orb": ["#edd8ac", "#d3d7ff"]}, {"id": "synthwave", "name": "Синтвейв", "ico": "🕹", "sub": "ретро-неон 80-х", "sw": ["#f5eafc", "#b114c9", "#0d0221", "#ff2bd6"], "pg": ["#f5eafc", "#0d0221"], "orb": ["#dddca3", "#c6e2ff"]}, {"id": "matrix", "name": "Матрица", "ico": "💻", "sub": "зелёный терминал", "sw": ["#eaf5ea", "#11772a", "#020a04", "#2bff6a"], "pg": ["#eaf5ea", "#020a04"], "orb": ["#e6e090", "#d4e6ef"]}, {"id": "tokyo", "name": "Токио", "ico": "🏯", "sub": "неоновые улицы", "sw": ["#eef0fb", "#d4145a", "#090a1c", "#ff3d81"], "pg": ["#eef0fb", "#090a1c"], "orb": ["#e4d5a8", "#ccd9ff"]}, {"id": "candy", "name": "Леденец", "ico": "🍭", "sub": "сладкая вата", "sw": ["#fff0f7", "#d92485", "#1d0d1c", "#ff6fb5"], "pg": ["#fff0f7", "#1d0d1c"], "orb": ["#e2e09f", "#cee3fa"]}, {"id": "volcano", "name": "Вулкан", "ico": "🌋", "sub": "лава и пепел", "sw": ["#f8ece6", "#b82d0c", "#120604", "#ff5a2b"], "pg": ["#f8ece6", "#120604"], "orb": ["#fad98c", "#dfdde8"]}, {"id": "gold", "name": "Золото", "ico": "👑", "sub": "чёрный и золотой", "sw": ["#f6f0e0", "#8f6706", "#0b0905", "#e6b422"], "pg": ["#f6f0e0", "#0b0905"], "orb": ["#f6de90", "#dfe2ef"]}, {"id": "halloween", "name": "Хэллоуин", "ico": "🎃", "sub": "тыква и тьма", "sw": ["#fbeedf", "#c24c05", "#0d0710", "#ff7a1a"], "pg": ["#fbeedf", "#0d0710"], "orb": ["#ecd1a5", "#d4d3ff"]}];
  var MAP = {}; PACKS.forEach(function (p) { MAP[p.id] = p; });
  var SKY = MAP.sky, PH = SKY.ph;
  var PH_ORDER = ["dawn", "morning", "day", "golden", "dusk", "night", "deep"];
  var root = document.documentElement;

  function ls(k, v) {
    try {
      if (v === undefined) return localStorage.getItem(k);
      if (v === null || v === "") localStorage.removeItem(k); else localStorage.setItem(k, v);
    } catch (e) {}
    return null;
  }
  function curPack() {
    var v = ls(KP), M = window.MODE;
    if (M && (!M.allows("themes") || (v === "sky" && !M.allows("sky")))) return ""; /* режим «Лайт»/«Средний» */
    return v && MAP[v] && v !== "" ? v : "";
  }
  function curPhaseOv() { var v = ls(KH); return v && PH[v] ? v : ""; }
  function manual() { var v = ls("set:theme"); return v === "light" || v === "dark" ? v : ""; }

  function skyByHour(h) {
    for (var i = 0; i < PH_ORDER.length; i++) { var p = PH[PH_ORDER[i]]; if (h >= p.a && h < p.b) return PH_ORDER[i]; }
    return "night";
  }
  /* положение солнца / луны на дуге: 06–20 солнце, 20–06 луна */
  function orbPos(hf, dark) {
    var t;
    if (!dark) { t = (hf - 6) / 14; } else { t = ((hf - 20 + 24) % 24) / 10; }
    t = Math.max(0, Math.min(1, t));
    var x = 8 + 84 * t, y = 34 - Math.sin(t * Math.PI) * 24;
    return [x, y];
  }

  var bg = null;
  function mkBg() {
    if (bg || !document.body) return;
    bg = document.getElementById("tpBg");
    if (!bg) {
      bg = document.createElement("div"); bg.id = "tpBg"; bg.setAttribute("aria-hidden", "true");
      bg.innerHTML = '<div class="a"></div><div class="s"></div><div class="o"></div>';
      document.body.insertBefore(bg, document.body.firstChild);
    }
  }
  if (document.body) mkBg(); else document.addEventListener("DOMContentLoaded", mkBg);

  function clear(prev, h) {
    if (root.hasAttribute("data-tp")) {
      root.removeAttribute("data-tp"); root.removeAttribute("data-tph");
      root.style.removeProperty("--tp-x"); root.style.removeProperty("--tp-y");
      window.__per = null; /* пусть базовая логика заново проставит свои классы */
      try { return prev ? prev(h) : root.getAttribute("data-theme"); } catch (e) {}
    }
    return null;
  }

  var prevApply = window.__applyPeriod;
  window.__applyPeriod = function (h) {
    var t = prevApply ? prevApply(h) : (root.getAttribute("data-theme") || "light");
    var id = curPack();
    if (!id) { var r = clear(prevApply, h); return r || t; }
    var now = new Date(), hh = h == null ? now.getHours() : h;
    var hf = hh + (h == null || h === now.getHours() ? now.getMinutes() / 60 : 0.5);
    var c = root.classList; c.remove("oled", "p-dawn", "p-dusk");
    var theme, phase = "", pg;
    if (id === "sky") {
      var mv = manual();
      phase = curPhaseOv() || (mv ? (mv === "light" ? "day" : "night") : skyByHour(hh));
      theme = PH[phase].dk ? "dark" : "light";
      pg = PH[phase].pg;
      if (curPhaseOv()) hf = PH[phase].h;
    } else {
      theme = t === "dark" ? "dark" : "light";
      var P = MAP[id];
      pg = P.pg[theme === "dark" ? 1 : 0];
      if (manual() && ((manual() === "dark") !== (hf >= 20 || hf < 6))) hf = theme === "dark" ? 23 : 13;
    }
    if (root.getAttribute("data-tp") !== id) root.setAttribute("data-tp", id);
    if (phase) { if (root.getAttribute("data-tph") !== phase) root.setAttribute("data-tph", phase); }
    else if (root.hasAttribute("data-tph")) root.removeAttribute("data-tph");
    if (root.getAttribute("data-theme") !== theme) root.setAttribute("data-theme", theme);
    var xy = orbPos(hf, theme === "dark");
    root.style.setProperty("--tp-x", xy[0].toFixed(1) + "%");
    root.style.setProperty("--tp-y", xy[1].toFixed(1) + "%");
    root.dataset.tpPg = pg;
    return theme;
  };

  /* цвет шапки браузера / Telegram под палитру (срабатывает после чужих обработчиков) */
  function paintMeta() {
    var pg = root.hasAttribute("data-tp") ? root.dataset.tpPg : null;
    if (!pg) return;
    var m = document.getElementById("theme-color-meta");
    if (m && m.getAttribute("content") !== pg) m.setAttribute("content", pg);
    var n = document.querySelector('meta[name="msapplication-navbutton-color"]');
    if (n && n.getAttribute("content") !== pg) n.setAttribute("content", pg);
    try {
      var w = window.Telegram && Telegram.WebApp;
      if (w && w.initData) { w.setHeaderColor && w.setHeaderColor(pg); w.setBackgroundColor && w.setBackgroundColor(pg); }
    } catch (e) {}
  }
  new MutationObserver(paintMeta).observe(root, { attributes: true, attributeFilter: ["class", "data-theme", "data-tp", "data-tph"] });

  function reapply() {
    window.__per = null;
    try { window.__applyPeriod(); } catch (e) {}
    paintMeta();
    try { window.dispatchEvent(new CustomEvent("tp:change")); } catch (e) {}
  }

  /* анимированная смена темы: круг расходится от места нажатия */
  function animated(change, ev) {
    var reduce = false;
    try { reduce = matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (e) {}
    /* на телефонах, в Telegram и в экономном режиме полноэкранный переход лагает: меняем сразу */
    var fast = false;
    try {
      var tg = window.Telegram && Telegram.WebApp && Telegram.WebApp.initData;
      fast = !!tg || matchMedia("(pointer: coarse)").matches || root.classList.contains("perf-low") || root.classList.contains("eco") || root.classList.contains("lite");
    } catch (e) {}
    if (reduce || fast) { change(); return; }
    if (document.startViewTransition) {
      var W = innerWidth, H = innerHeight;
      var x = ev && ev.clientX != null ? ev.clientX : W / 2, y = ev && ev.clientY != null ? ev.clientY : H / 2;
      var r = Math.hypot(Math.max(x, W - x), Math.max(y, H - y));
      root.classList.add("tp-vt");
      var vt;
      try { vt = document.startViewTransition(change); } catch (e) { root.classList.remove("tp-vt"); change(); return; }
      vt.ready.then(function () {
        root.animate({ clipPath: ["circle(0px at " + x + "px " + y + "px)", "circle(" + r + "px at " + x + "px " + y + "px)"] },
          { duration: 800, easing: "cubic-bezier(.22,1,.36,1)", pseudoElement: "::view-transition-new(root)" });
      }).catch(function () {});
      var done = function () { root.classList.remove("tp-vt"); };
      vt.finished.then(done, done);
      return;
    }
    root.classList.add("tp-fade"); change();
    setTimeout(function () { root.classList.remove("tp-fade"); }, 750);
  }

  window.TP = {
    packs: PACKS,
    phases: PH_ORDER.map(function (k) { return { id: k, name: PH[k].n }; }),
    get: curPack,
    phase: curPhaseOv,
    set: function (id, ev) {
      if ((id || "") === curPack()) return;
      animated(function () { ls(KP, MAP[id] && id ? id : null); if (id !== "sky") ls(KH, null); reapply(); }, ev);
    },
    setPhase: function (ph, ev) { animated(function () { ls(KH, PH[ph] ? ph : null); reapply(); }, ev); },
    current: function () { return root.getAttribute("data-tph") || null; },
    name: function () { var p = MAP[curPack()] || PACKS[0]; return p.name; }
  };

  try { window.__applyPeriod(); } catch (e) {}
  paintMeta();
})();
