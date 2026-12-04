/* Движок тем оформления. Данные тем лежат в themes/registry.js, анимация фона — в themes/live.js.
   • «Небо» — 7 фаз суток (рассвет, утро, день, золотой час, закат, ночь, глубокая ночь).
   • «Сезон» — сам выбирает зиму / весну / лето / осень / Новый год / Хэллоуин по дате.
   • Остальные темы — пара палитр: день и ночь, переключаются по времени (или по выбору «Светлая/Тёмная»).
   • Фон живой: солнце днём и луна ночью ходят по дуге, ночью появляются звёзды.
   Выбор хранится в localStorage: set:tp (тема), set:tph (фаза «Неба», пусто = по часам).
   Палитры превращаются в CSS-переменные прямо здесь (стиль #tpPal в слое tp), остальные правила — в themes/base.css.
   Если тема «Классика» — файл ничего не меняет. */
(function () {
  "use strict";
  var REG = window.TP_REGISTRY;
  if (!REG) return;
  var KP = "set:tp", KH = "set:tph";
  var root = document.documentElement;

  /* ---------- реестр -> справочники ---------- */
  var MAP = {}, THEMES = REG.themes, SKY = REG.sky, PH = SKY.phases;
  var PH_ORDER = ["dawn", "morning", "day", "golden", "dusk", "night", "deep"];
  THEMES.forEach(function (t) { MAP[t.id] = t; });
  MAP.sky = SKY;
  var FXCAT = { season: "sparkle", nature: "rise", neon: "glow", calm: "rise", brand: "shimmer", gem: "shimmer", food: "bounce", place: "rise", mood: "glow" };
  var SEASON = { id: "season", name: "Сезон", ico: "🗓", sub: "меняется сама по датам", cat: "auto", auto: true };
  var CLASSIC = { id: "", name: "Классика", ico: "🎛", sub: "как раньше", cat: "auto", sw: ["#ffffff", "#175bc4", "#171717", "#3280ff"] };
  MAP.season = SEASON;

  /* какая сезонная тема сейчас: Новый год 15 дек – 10 янв, Хэллоуин 24 окт – 2 ноя, дальше по месяцам */
  function seasonId(d) {
    d = d || new Date();
    var m = d.getMonth() + 1, day = d.getDate();
    if ((m === 12 && day >= 15) || (m === 1 && day <= 10)) return "newyear";
    if ((m === 10 && day >= 24) || (m === 11 && day <= 2)) return "halloween";
    if (m === 12 || m === 1 || m === 2) return "winter";
    if (m >= 3 && m <= 5) return "spring";
    if (m >= 6 && m <= 8) return "summer";
    return "autumn";
  }
  function resolve(id) { return id === "season" ? seasonId() : id; }

  /* ---------- палитры -> CSS ---------- */
  function hexRgb(h) {
    h = h.replace("#", "");
    if (h.length === 3) h = h.replace(/./g, "$&$&");
    return [parseInt(h.substr(0, 2), 16), parseInt(h.substr(2, 2), 16), parseInt(h.substr(4, 2), 16)];
  }
  function isDark(p) { var c = hexRgb(p.page); return (c[0] * 299 + c[1] * 587 + c[2] * 114) / 1000 < 100; }
  /* Контраст (WCAG) — чтобы акцентный текст на светлых «плашках» и фоне карточек всегда читался в любой теме */
  function lin(v) { v /= 255; return v <= .03928 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4); }
  function lum(c) { return .2126 * lin(c[0]) + .7152 * lin(c[1]) + .0722 * lin(c[2]); }
  function cr(a, b) { var x = lum(a), y = lum(b); return (Math.max(x, y) + .05) / (Math.min(x, y) + .05); }
  function mix(a, b, t) { return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t]; }
  function hex(c) { return "#" + c.map(function (v) { v = Math.max(0, Math.min(255, Math.round(v))); return (v < 16 ? "0" : "") + v.toString(16); }).join(""); }
  /* акцент как цвет ТЕКСТА: подмешиваем цвет текста темы, пока контраст не станет ≥ 4.8 на карточке, плашке и подсвеченной плашке */
  function accText(p) {
    var acc = hexRgb(p.acc), ink = hexRgb(p.ink), card = hexRgb(p.card), soft = hexRgb(p.soft), page = hexRgb(p.page);
    var bgs = [card, soft, page, mix(card, acc, .2), mix(soft, acc, .2), mix(page, acc, .2)];
    for (var t = 0; t <= 1.001; t += .04) {
      var c = mix(acc, ink, t), ok = true;
      for (var i = 0; i < bgs.length; i++) if (cr(c, bgs[i]) < 4.8) { ok = false; break; }
      if (ok) return hex(c);
    }
    return p.ink;
  }
  function vars(p) {
    var c = hexRgb(p.ink), a = isDark(p) ? ".14" : ".12";
    return "--tp-page:" + p.page + ";--tp-card:" + p.card + ";--tp-soft:" + p.soft + ";--tp-ink:" + p.ink + ";--tp-mute:" + p.mute +
      ";--tp-line:rgba(" + c[0] + "," + c[1] + "," + c[2] + "," + a + ");--tp-acc:" + p.acc + ";--tp-acc-t:" + accText(p) + ";--tp-acc2:" + p.acc2 + ";--tp-acc-ink:" + p.on +
      ";--tp-bg1:" + p.bg[0] + ";--tp-bg2:" + p.bg[1] + ";--tp-bg3:" + p.bg[2] + ";--tp-orb:" + p.orb + ";";
  }
  function palCss() {
    var s = "@layer tp{";
    PH_ORDER.forEach(function (k) { s += 'html[data-tp="sky"][data-tph="' + k + '"]{' + vars(PH[k].p) + "}"; });
    THEMES.forEach(function (t) {
      s += 'html[data-tp="' + t.id + '"][data-theme="light"]{' + vars(t.light) + "}";
      s += 'html[data-tp="' + t.id + '"][data-theme="dark"]{' + vars(t.dark) + "}";
    });
    return s + "}";
  }
  (function () {
    var st = document.getElementById("tpPal");
    if (!st) { st = document.createElement("style"); st.id = "tpPal"; (document.head || root).appendChild(st); }
    st.textContent = palCss();
  })();

  /* ---------- список карточек для настроек ---------- */
  function swatch(t) { return [t.light.page, t.light.acc, t.dark.page, t.dark.acc]; }
  var PACKS = [CLASSIC, SEASON, SKY].concat(THEMES);
  function pack(t) {
      var o = { id: t.id, name: t.name, ico: t.ico, sub: t.sub, cat: t.cat, live: !!(t.live || t.auto) };
      /* pv — мини-превью: [страница, карточка, акцент, текст] для дня и для ночи */
      function pv(l, d) { return [[l.page, l.card, l.acc, l.ink], [d.page, d.card, d.acc, d.ink]]; }
      if (t.id === "sky") { o.sw = [PH.day.p.page, PH.day.p.acc, PH.night.p.page, PH.night.p.acc]; o.pv = pv(PH.day.p, PH.night.p); }
      else if (t.auto) { var r = MAP[seasonId()]; o.sw = swatch(r); o.sub = "сейчас: " + r.name; o.pv = pv(r.light, r.dark); }
      else if (t.light && t.dark) { o.sw = t.sw || swatch(t); o.pv = pv(t.light, t.dark); }
      else { o.sw = t.sw; o.pv = [["#ffffff", "#f2f2f7", "#175bc4", "#171717"], ["#171717", "#262628", "#3280ff", "#ffffff"]]; }
      return o;
    }
  function packs() { return PACKS.map(pack); }

  function ls(k, v) {
    try {
      if (v === undefined) return localStorage.getItem(k);
      if (v === null || v === "") localStorage.removeItem(k); else localStorage.setItem(k, v);
    } catch (e) {}
    return null;
  }
  /* объединённые темы: старый id -> id темы, в которую он влит (чтобы сохранённый выбор не сбросился) */
  var MERGED = {
    alps: "winter",
    amber: "gold",
    arctic: "ocean",
    bali: "spring",
    berry: "sakura",
    blizzard: "winter",
    blueberry: "amethyst",
    bubblegum: "neon",
    candy: "neon",
    caramel: "coffee",
    carnival: "neon",
    cherry: "ruby",
    chocolate: "coffee",
    cobalt: "sapphire",
    comet: "cosmos",
    copper: "desert",
    cozy: "coffee",
    dopamine: "neon",
    dusk2: "cosmos",
    egypt: "desert",
    firefly2: "forest",
    fireplace: "autumn",
    focus: "ocean",
    fog: "graphite",
    glacier: "winter",
    gruvbox: "autumn",
    gta6: "synthwave",
    ink: "midnight",
    jade: "emerald",
    kyoto: "sakura",
    lagoon: "ocean",
    lava: "volcano",
    lemon: "summer",
    london: "graphite",
    mango: "gold",
    matcha: "forest",
    meadow: "spring",
    mint: "emerald",
    mirage: "desert",
    moscow: "nord",
    moss: "forest",
    newyork: "graphite",
    noir: "gold",
    obsidian: "amethyst",
    oled: "graphite",
    onyx: "graphite",
    orchid: "amethyst",
    paper: "coffee",
    paris: "rose",
    peachmint: "peach",
    pearl: "peach",
    pistachio: "forest",
    quartz: "ruby",
    rainy: "nord",
    retro80: "synthwave",
    sage: "forest",
    santorini: "sapphire",
    savanna: "desert",
    silver: "graphite",
    solarized: "nord",
    sparkler: "newyear",
    steamy: "coffee",
    storm: "midnight",
    sunbeam: "summer",
    sunrise: "peach",
    sunset: "peach",
    terminal: "matrix",
    tokyo: "neon",
    topaz: "gold",
    tropic: "spring",
    turquoise: "ocean",
    twilight: "cosmos",
    vapor: "synthwave",
    venice: "ocean",
    watermelon: "ruby"
  };
  function curPack() {
    var v = ls(KP), M = window.MODE;
    if (v && MERGED[v] && !MAP[v]) { v = MERGED[v]; ls(KP, v); }
    if (M && (!M.allows("themes") || (v === "sky" && !M.allows("sky")))) return ""; /* режим «Лайт» / «Средний» */
    return v && MAP[v] ? v : "";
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
      root.removeAttribute("data-tp"); root.removeAttribute("data-tph"); root.removeAttribute("data-tpfx");
      root.style.removeProperty("--tp-x"); root.style.removeProperty("--tp-y");
      window.__per = null; /* пусть базовая логика заново проставит свои классы */
      try { return prev ? prev(h) : root.getAttribute("data-theme"); } catch (e) {}
    }
    return null;
  }

  var prevApply = window.__applyPeriod;
  window.__applyPeriod = function (h) {
    var t = prevApply ? prevApply(h) : (root.getAttribute("data-theme") || "light");
    var sel = curPack();
    if (!sel) { var r = clear(prevApply, h); return r || t; }
    var id = resolve(sel);
    var now = new Date(), hh = h == null ? now.getHours() : h;
    var hf = hh + (h == null || h === now.getHours() ? now.getMinutes() / 60 : 0.5);
    var c = root.classList; c.remove("oled", "p-dawn", "p-dusk");
    var theme, phase = "", pg;
    if (id === "sky") {
      var mv = manual();
      phase = curPhaseOv() || (mv ? (mv === "light" ? "day" : "night") : skyByHour(hh));
      theme = PH[phase].dk ? "dark" : "light";
      pg = PH[phase].p.page;
      if (curPhaseOv()) hf = PH[phase].h;
    } else {
      theme = t === "dark" ? "dark" : "light";
      pg = MAP[id][theme].page;
      if (manual() && ((manual() === "dark") !== (hf >= 20 || hf < 6))) hf = theme === "dark" ? 23 : 13;
    }
    if (root.getAttribute("data-tp") !== id) root.setAttribute("data-tp", id);
    /* анимация интерфейса темы: fx из реестра или по разделу */
    var fxT = MAP[id], fxV = id === "sky" ? "glow" : (fxT && fxT.fx) || FXCAT[(fxT && fxT.cat) || ""] || "rise";
    if (root.getAttribute("data-tpfx") !== fxV) root.setAttribute("data-tpfx", fxV);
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
  function animated(change, ev, col, acc) {
    var reduce = false;
    try { reduce = matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (e) {}
    /* на телефонах, в Telegram и в экономном режиме полноэкранный переход лагает: меняем сразу */
    var fast = false;
    try {
      var tg = window.Telegram && Telegram.WebApp && Telegram.WebApp.initData;
      fast = !!tg || matchMedia("(pointer: coarse)").matches || root.classList.contains("perf-low") || root.classList.contains("eco") || root.classList.contains("lite");
    } catch (e) {}
    if (reduce) { change(); return; }
    /* телефон / Telegram: круг НОВОГО цвета расходится от места нажатия (только transform — на видеокарте), под ним тема
       меняется незаметно, затем круг растворяется. Во время перехода CSS-transition отключены — лагов нет. */
    if (fast) {
      var fin = false, ov = null, ring = null;
      var cleanup = function () { if (ov && ov.parentNode) ov.parentNode.removeChild(ov); root.classList.remove("tp-sw"); };
      var applyOnce = function () { if (fin) return; fin = true; try { change(); } catch (er) {} };
      /* слабые устройства / экономный режим: простое растворение старого вида (самое дешёвое) */
      var cheap = false;
      try {
        var cl = root.classList;
        cheap = cl.contains("perf-low") || cl.contains("eco") || cl.contains("lite") ||
          (navigator.deviceMemory && navigator.deviceMemory <= 3) || (navigator.hardwareConcurrency && navigator.hardwareConcurrency <= 4);
      } catch (er) {}
      if (cheap) {
        try {
          var ov2 = document.createElement("div"), bg2 = getComputedStyle(document.body).backgroundColor;
          if (!bg2 || bg2 === "rgba(0, 0, 0, 0)") bg2 = getComputedStyle(root).backgroundColor;
          ov2.style.cssText = "position:fixed;inset:0;z-index:2147483000;pointer-events:none;background:" + bg2 + ";will-change:opacity;transform:translateZ(0)";
          root.classList.add("tp-sw"); document.body.appendChild(ov2);
          var d2 = function () { if (ov2.parentNode) ov2.parentNode.removeChild(ov2); root.classList.remove("tp-sw"); };
          requestAnimationFrame(function () {
            applyOnce();
            if (ov2.animate) { var a2 = ov2.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 380, easing: "ease-out", fill: "forwards" }); a2.onfinish = a2.oncancel = d2; setTimeout(d2, 900); } else setTimeout(d2, 60);
          });
        } catch (er2) { applyOnce(); root.classList.remove("tp-sw"); }
        return;
      }
      try {
        var W0 = innerWidth, H0 = innerHeight;
        var x0 = ev && ev.clientX != null ? ev.clientX : W0 / 2, y0 = ev && ev.clientY != null ? ev.clientY : H0 / 2;
        var r0 = Math.ceil(Math.hypot(Math.max(x0, W0 - x0), Math.max(y0, H0 - y0)));
        var c0 = col || getComputedStyle(root).backgroundColor, ac0 = acc || c0;
        ov = document.createElement("div");
        ov.style.cssText = "position:fixed;left:0;top:0;width:" + W0 + "px;height:" + H0 + "px;z-index:2147483000;pointer-events:none;overflow:hidden;contain:strict";
        ring = document.createElement("div");
        ring.style.cssText = "position:absolute;left:" + (x0 - r0) + "px;top:" + (y0 - r0) + "px;width:" + (2 * r0) + "px;height:" + (2 * r0) + "px;border-radius:50%;background:" + c0 +
          ";box-shadow:0 0 0 3px " + ac0 + ";will-change:transform;transform:scale(0);transform-origin:50% 50%";
        ov.appendChild(ring);
        root.classList.add("tp-sw");
        document.body.appendChild(ov);
        if (!ring.animate) { applyOnce(); setTimeout(cleanup, 60); return; }
        var grow = ring.animate([{ transform: "scale(0)" }, { transform: "scale(1)" }], { duration: 340, easing: "cubic-bezier(.45,.05,.25,1)", fill: "forwards" });
        grow.onfinish = function () {
          applyOnce();
          requestAnimationFrame(function () {
            var out = ov.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 300, easing: "ease-out", fill: "forwards" });
            out.onfinish = out.oncancel = cleanup;
          });
        };
        grow.oncancel = function () { applyOnce(); cleanup(); };
        setTimeout(function () { applyOnce(); }, 900); setTimeout(cleanup, 1500);
      } catch (er) { applyOnce(); cleanup(); }
      return;
    }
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
    cats: REG.cats,
    get packs() { return packs(); },
    phases: PH_ORDER.map(function (k) { return { id: k, name: PH[k].n }; }),
    get: curPack,
    resolved: function () { return resolve(curPack()); },
    season: seasonId,
    /* настройки живого фона по id темы (для themes/live.js) */
    live: function (id) { var t = MAP[id]; return t && t.live ? t.live : null; },
    phase: curPhaseOv,
    set: function (id, ev) {
      if ((id || "") === curPack()) return;
      var nt = MAP[id], md = root.getAttribute("data-theme") === "dark" ? "dark" : "light", np = nt && id !== "sky" && nt[md] ? nt[md] : (id === "sky" ? SKY.phases.day.p : null);
      animated(function () { ls(KP, MAP[id] && id ? id : null); if (id !== "sky") ls(KH, null); reapply(); }, ev, np ? np.page : "", np ? np.acc : "");
    },
    /* случайная тема (не текущая, без «Сезона» и «Неба») */
    random: function (ev) {
      var cur = curPack(), list = THEMES.filter(function (t) { return t.id !== cur; });
      var t = list[Math.floor(Math.random() * list.length)];
      if (t) window.TP.set(t.id, ev);
      return t ? t.id : "";
    },
    setPhase: function (ph, ev) { animated(function () { ls(KH, PH[ph] ? ph : null); reapply(); }, ev); },
    current: function () { return root.getAttribute("data-tph") || null; },
    name: function () {
      var id = curPack(), p = MAP[id] || CLASSIC;
      return id === "season" ? "Сезон · " + MAP[seasonId()].name : p.name;
    }
  };

  try { window.__applyPeriod(); } catch (e) {}
  paintMeta();
})();
