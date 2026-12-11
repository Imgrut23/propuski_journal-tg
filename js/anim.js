/* Анимации интерфейса. Фон живёт отдельно от дневника: его слой изолирован и не зависит от переключения дней.
   Настройки (localStorage): set:anim:day — переход между днями, set:anim:card — появление карточек,
   set:anim:bg — анимация фона, set:anim:ripple — «рябь» при нажатии. В режиме «Лайт» файл ничего не делает. */
(function () {
  "use strict";
  var root = document.documentElement;
  if ((root.getAttribute("data-mode") || "full") === "lite" || !Element.prototype.animate) return;
  var reduce = window.matchMedia ? matchMedia("(prefers-reduced-motion: reduce)") : null;
  function off() { return !!(reduce && reduce.matches); }
  function weak() { return root.classList.contains("perf-low") || root.classList.contains("eco"); }
  var EASE = "cubic-bezier(.2,.8,.2,1)", SPRING = "cubic-bezier(.25,1.35,.45,1)", BOUNCE = "cubic-bezier(.34,1.56,.64,1)";
  var P = "perspective(900px) ";

  /* ── переход между днями: [id, название, эмодзи, функция(dir) → {kf, ms, ease, origin}] ── */
  var DAY = [
    ["slide", "Скольжение", "↔️", function (d) { return { kf: [{ opacity: 0, transform: "translate3d(" + d * 56 + "px,0,0)" }, { opacity: 1, transform: "none" }], ms: 260, ease: EASE }; }],
    ["fade", "Затухание", "🌫", function () { return { kf: [{ opacity: 0 }, { opacity: 1 }], ms: 240, ease: "ease-out" }; }],
    ["zoom", "Масштаб", "🔍", function () { return { kf: [{ opacity: 0, transform: "scale(.9)" }, { opacity: 1, transform: "none" }], ms: 280, ease: EASE }; }],
    ["flip", "Переворот", "🔄", function (d) { return { kf: [{ opacity: 0, transform: P + "rotateY(" + d * 70 + "deg)" }, { opacity: 1, transform: P + "rotateY(0)" }], ms: 380, ease: EASE }; }],
    ["cube", "Куб", "🧊", function (d) { return { kf: [{ opacity: .2, transform: P + "translateX(" + d * 40 + "%) rotateY(" + d * -55 + "deg)", transformOrigin: d > 0 ? "0 50%" : "100% 50%" }, { opacity: 1, transform: P + "translateX(0) rotateY(0)", transformOrigin: d > 0 ? "0 50%" : "100% 50%" }], ms: 420, ease: EASE }; }],
    ["rise", "Всплытие", "🎈", function () { return { kf: [{ opacity: 0, transform: "translate3d(0,44px,0)" }, { opacity: 1, transform: "none" }], ms: 320, ease: EASE }; }],
    ["drop", "Падение", "🪂", function () { return { kf: [{ opacity: 0, transform: "translate3d(0,-52px,0)" }, { opacity: 1, transform: "none" }], ms: 440, ease: BOUNCE }; }],
    ["blur", "Размытие", "💨", function (d) { return { kf: [{ opacity: 0, filter: "blur(14px)", transform: "translate3d(" + d * 18 + "px,0,0)" }, { opacity: 1, filter: "blur(0)", transform: "none" }], ms: 340, ease: EASE }; }],
    ["swing", "Качели", "🪁", function (d) { return { kf: [{ opacity: 0, transform: "translate3d(" + d * 30 + "px,0,0) rotate(" + d * 4 + "deg)", transformOrigin: "50% 0" }, { opacity: 1, transform: "none", transformOrigin: "50% 0" }], ms: 420, ease: SPRING }; }],
    ["skew", "Рывок", "⚡", function (d) { return { kf: [{ opacity: 0, transform: "translate3d(" + d * 70 + "px,0,0) skewX(" + d * -14 + "deg)" }, { opacity: 1, transform: "none" }], ms: 300, ease: EASE }; }],
    ["spring", "Пружина", "🌀", function (d) { return { kf: [{ opacity: 0, transform: "translate3d(" + d * 90 + "px,0,0) scale(.96)" }, { opacity: 1, transform: "none" }], ms: 520, ease: SPRING }; }],
    ["curtain", "Шторка", "🎭", function (d) { return { kf: [{ clipPath: d > 0 ? "inset(0 0 0 100%)" : "inset(0 100% 0 0)", opacity: .6 }, { clipPath: "inset(0 0 0 0)", opacity: 1 }], ms: 380, ease: EASE }; }]
  ];
  /* ── появление карточек: функция(i, n) → {kf, ms, delay, ease} ── */
  var CARD = [
    ["cascade", "Каскад", "🌊", function (i) { return { kf: [{ opacity: 0, transform: "translate3d(0,22px,0) scale(.97)" }, { opacity: 1, transform: "none" }], ms: 380, delay: i * 35, ease: SPRING }; }],
    ["fan", "Веер", "🪭", function (i) { return { kf: [{ opacity: 0, transform: "rotate(-6deg) translate3d(-24px,14px,0)", transformOrigin: "0 100%" }, { opacity: 1, transform: "none", transformOrigin: "0 100%" }], ms: 440, delay: i * 55, ease: SPRING }; }],
    ["wave", "Волна", "〰️", function (i) { var s = i % 2 ? 1 : -1; return { kf: [{ opacity: 0, transform: "translate3d(" + s * 46 + "px,0,0)" }, { opacity: 1, transform: "none" }], ms: 400, delay: i * 45, ease: EASE }; }],
    ["pop", "Хлопок", "🎉", function (i) { return { kf: [{ opacity: 0, transform: "scale(.6)" }, { opacity: 1, transform: "scale(1)" }], ms: 420, delay: i * 40, ease: BOUNCE }; }],
    ["zoom", "Приближение", "🔎", function (i) { return { kf: [{ opacity: 0, transform: "scale(1.12)", filter: "blur(6px)" }, { opacity: 1, transform: "none", filter: "blur(0)" }], ms: 360, delay: i * 40, ease: EASE }; }],
    ["flipx", "Карточки-флип", "📇", function (i) { return { kf: [{ opacity: 0, transform: P + "rotateX(-80deg)", transformOrigin: "50% 0" }, { opacity: 1, transform: P + "rotateX(0)", transformOrigin: "50% 0" }], ms: 460, delay: i * 60, ease: EASE }; }],
    ["flash", "Вспышка", "✨", function (i) { return { kf: [{ opacity: 0, filter: "brightness(1.8)", transform: "scale(.98)" }, { opacity: 1, filter: "brightness(1)", transform: "none" }], ms: 420, delay: i * 50, ease: "ease-out" }; }],
    ["drop", "Дождь", "🌧", function (i) { return { kf: [{ opacity: 0, transform: "translate3d(0,-34px,0)" }, { opacity: 1, transform: "none" }], ms: 440, delay: i * 50, ease: BOUNCE }; }]
  ];
  /* ── анимация фона ── */
  var BG = [["off", "Без анимации", "⏹"], ["breathe", "Дыхание", "🫧"], ["aurora", "Северное сияние", "🌌"], ["bubbles", "Пузыри", "🔵"],
    ["waves", "Волны", "🌊"], ["beams", "Лучи", "☀️"], ["twinkle", "Мерцание", "⭐"], ["flow", "Течение", "🎨"]];
  var DEF = { day: "slide", card: "cascade", bg: "off", ripple: "1" };

  function find(list, id) { for (var i = 0; i < list.length; i++) if (list[i][0] === id) return list[i]; return null; }
  function get(k) {
    var v = null; try { v = localStorage.getItem("set:anim:" + k); } catch (e) {}
    if (v == null) return DEF[k];
    if (k === "day") return v === "mix" || v === "none" || find(DAY, v) ? v : DEF.day;
    if (k === "card") return v === "mix" || v === "none" || find(CARD, v) ? v : DEF.card;
    if (k === "bg") return "off"; /* выбор фона убран из настроек */
    return v;
  }
  function set(k, v) {
    try { localStorage.setItem("set:anim:" + k, v); } catch (e) {}
    if (k === "bg") applyBg();
    if (k === "ripple") root.classList.toggle("anim-ripple", v === "1");
  }
  function pick(list, id) {
    if (id === "none") return null;
    if (id === "mix") return list[Math.floor(Math.random() * list.length)];
    return find(list, id);
  }

  /* ── API ── */
  function day(node, dir, name) {
    if (!node || off()) return;
    var p = pick(DAY, name || get("day")); if (!p) return;
    var r = p[3](dir || 1);
    node.animate(r.kf, { duration: r.ms, easing: r.ease });
  }
  function cards(box, name) {
    if (!box || off() || weak()) return;
    var p = pick(CARD, name || get("card")); if (!p) return;
    var c = box.querySelectorAll(".lesson-card,.card,.srow,.ios-row");
    for (var i = 0; i < c.length && i < 9; i++) {
      var r = p[3](i);
      c[i].animate(r.kf, { duration: r.ms, delay: r.delay, easing: r.ease, fill: "backwards" });
    }
  }

  /* ── фон: отдельный изолированный слой, к дневнику не привязан ── */
  var fx = null;
  function rnd(a, b) { return a + Math.random() * (b - a); }
  function fill(n, fn) { var s = ""; for (var i = 0; i < n; i++) s += fn(i); return s; }
  function buildFx(name) {
    var lite = weak();
    switch (name) {
      case "breathe": return "<i></i><i></i>";
      case "aurora": return "<i></i><i></i><i></i>";
      case "bubbles": return fill(lite ? 8 : 16, function () { var s = rnd(10, 46); return '<i style="left:' + rnd(0, 96).toFixed(1) + '%;width:' + s.toFixed(0) + 'px;height:' + s.toFixed(0) + 'px;animation-duration:' + rnd(11, 24).toFixed(1) + 's;animation-delay:-' + rnd(0, 20).toFixed(1) + 's"></i>'; });
      case "waves": return "<i></i><i></i><i></i>";
      case "beams": return "<i></i>";
      case "twinkle": return fill(lite ? 14 : 30, function () { var s = rnd(2, 5); return '<i style="left:' + rnd(0, 98).toFixed(1) + '%;top:' + rnd(0, 98).toFixed(1) + '%;width:' + s.toFixed(1) + 'px;height:' + s.toFixed(1) + 'px;animation-duration:' + rnd(2.4, 6).toFixed(1) + 's;animation-delay:-' + rnd(0, 6).toFixed(1) + 's"></i>'; });
      case "flow": return "<i></i><i></i>";
    }
    return "";
  }
  function applyBg() {
    var name = get("bg");
    if (name === "off" || off()) { if (fx) { fx.remove(); fx = null; } root.removeAttribute("data-fx"); document.body.style.removeProperty("background-color"); return; }
    /* непрозрачный фон body закрывал бы слой с z-index:-1 */
    document.body.style.setProperty("background-color", "transparent", "important");
    if (!fx) {
      fx = document.createElement("div"); fx.id = "fxBg"; fx.setAttribute("aria-hidden", "true");
      document.body.appendChild(fx);
    }
    fx.setAttribute("data-fx", name); root.setAttribute("data-fx", name);
    fx.innerHTML = buildFx(name);
  }

  /* ── «рябь» под пальцем: отдельный слой поверх, вёрстку кнопок не трогает ── */
  var RIP = "button,.lesson-card,.day-tab,.ios-row,.cv-card,.tile,.card[role=button],summary";
  document.addEventListener("pointerdown", function (e) {
    if (get("ripple") !== "1" || off() || weak() || (e.pointerType === "mouse" && e.button !== 0)) return;
    var t = e.target && e.target.closest && e.target.closest(RIP); if (!t) return;
    var d = document.createElement("i"); d.className = "anim-rip";
    d.style.left = e.clientX + "px"; d.style.top = e.clientY + "px";
    document.body.appendChild(d);
    var a = d.animate([{ transform: "translate(-50%,-50%) scale(.2)", opacity: .5 }, { transform: "translate(-50%,-50%) scale(1)", opacity: 0 }], { duration: 520, easing: "ease-out" });
    a.onfinish = a.oncancel = function () { d.remove(); };
  }, { passive: true, capture: true });

  /* ── «выскакивание» выбранной вкладки дня ── */
  var lastTab = null;
  function tabPop() {
    var t = document.querySelector("#schedView .day-tab.active");
    if (!t || t === lastTab) return; lastTab = t;
    if (!off()) t.animate([{ transform: "scale(.82)" }, { transform: "scale(1.08)", offset: .6 }, { transform: "scale(1)" }], { duration: 360, easing: EASE });
  }
  var sv = document.getElementById("schedView");
  if (sv && window.MutationObserver) new MutationObserver(function () { requestAnimationFrame(tabPop); }).observe(sv, { subtree: true, attributes: true, attributeFilter: ["class"] });

  window.ANIM = {
    DAY: DAY.map(function (x) { return { id: x[0], name: x[1], ico: x[2] }; }),
    CARD: CARD.map(function (x) { return { id: x[0], name: x[1], ico: x[2] }; }),
    BG: BG.map(function (x) { return { id: x[0], name: x[1], ico: x[2] }; }),
    get: get, set: set, day: day, cards: cards,
    label: function (k) {
      var v = get(k); if (k === "ripple") return v === "1" ? "Вкл" : "Выкл";
      if (v === "mix") return "Микс"; if (v === "none") return "Выкл";
      var l = k === "day" ? DAY : k === "card" ? CARD : BG, f = find(l, v); return f ? f[1] : "";
    }
  };
  root.classList.toggle("anim-ripple", get("ripple") === "1");
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", applyBg); else applyBg();
})();
