/* Заставка загрузки: у каждой темы свой «характер».
   Берёт из реестра тем (themes/registry.js) иконку, название, вид живого фона (live.k) и цвета частиц, и собирает слой эффектов:
   дождь, снег, лепестки, светлячки, искры, пузыри, пар, сияние, сетка, матрица и т.д. Вход иконки и её «дыхание» зависят от темы.
   Всё на CSS (transform/opacity), частиц немного. В экономном режиме частиц вдвое меньше, при «Уменьшении движения» — только иконка. */
(function () {
  "use strict";
  var sp = document.getElementById("splash");
  if (!sp) return;
  var root = document.documentElement;
  var id = root.getAttribute("data-tp");
  if (!id) return;                                         /* «Классика»: свой вид (splash.css) */
  var TPo = window.TP, pack = null, cfg = null;
  try { (TPo.packs || []).forEach(function (p) { if (p.id === id) pack = p; }); cfg = TPo.live ? TPo.live(id) : null; } catch (e) {}
  var rm = false; try { rm = matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (e) {}
  var cl = root.classList, cheap = cl.contains("eco") || cl.contains("perf-low");
  var dark = root.getAttribute("data-theme") === "dark";

  function hash(s) { var h = 2166136261; for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; }
  var H = hash(id);
  function R(a, b) { return a + Math.random() * (b - a); }

  /* вид эффекта: из реестра, а если у темы нет живого фона — по разделу */
  var BYCAT = { calm: "dust", food: "steam", gem: "spark", mood: "firefly", nature: "leaf", neon: "streak", place: "dust", brand: "spark", season: "snow", auto: "star" };
  var kind = cfg && cfg.k || BYCAT[pack && pack.cat] || ["dust", "spark", "firefly", "bubble", "star"][H % 5];
  var cols = cfg && cfg.c ? cfg.c[dark ? 0 : 1] : null;
  if (!cols || !cols.length) cols = ["var(--sp-a)", "var(--sp-b)"];

  var ENTRY = ["pop", "drop", "spin", "flip", "rise", "zoom"], IDLE = ["float", "sway", "pulse", "wobble"];
  var entry = ENTRY[H % ENTRY.length], idle = IDLE[(H >> 3) % IDLE.length];
  sp.setAttribute("data-fx", kind); sp.setAttribute("data-fxin", entry); sp.setAttribute("data-fxidle", idle);
  sp.classList.add("fx-on");

  /* слой эффектов */
  var fx = document.createElement("div"); fx.className = "fx fx-" + kind; fx.setAttribute("aria-hidden", "true");
  var sky = sp.querySelector(".g6-sky");
  sp.insertBefore(fx, sky ? sky.nextSibling : sp.firstChild);

  if (cfg && cfg.over === "rays") { var r = document.createElement("div"); r.className = "fx-rays"; fx.appendChild(r); }
  if (cfg && cfg.over === "garland") {
    var gl = document.createElement("div"); gl.className = "fx-gl"; var g = cfg.g || ["#ff5a5f", "#ffcf4a", "#4ade80", "#60a5fa"];
    for (var q = 0; q < 14; q++) { var bb = document.createElement("b"); bb.style.cssText = "--c:" + g[q % g.length] + ";--dl:" + (q * .17).toFixed(2) + "s;--y:" + Math.round(Math.sin(q / 13 * Math.PI) * 14) + "px"; gl.appendChild(bb); }
    fx.appendChild(gl);
  }

  if (!rm) {
    var n = Math.max(10, Math.min(22, Math.round(((cfg && cfg.n) || 30) / 3)));
    if (cheap) n = Math.round(n / 2);
    if (kind === "wave") n = 3;
    if (kind === "grid") n = 0;
    var CH = "01ｱｲｳｴｵｶｷｸｹｺﾊﾐﾑﾒﾓ";
    for (var i = 0; i < n; i++) {
      var p = document.createElement("i"), c = cols[i % cols.length];
      var sz = R(3, 8), dur = R(4, 9), st = "--c:" + c + ";--x:" + R(2, 98).toFixed(1) + "%;--y:" + R(4, 92).toFixed(1) + "%;--dl:" + (-R(0, dur)).toFixed(2) + "s;--d:" + dur.toFixed(2) + "s;--s:" + sz.toFixed(1) + "px;--dx:" + Math.round(R(-40, 40)) + "px;--r:" + Math.round(R(-300, 300)) + "deg;--k:" + i + ";";
      if (kind === "bubble") st += "--s:" + R(6, 22).toFixed(1) + "px;";
      else if (kind === "steam") st += "--s:" + R(70, 140).toFixed(0) + "px;--d:" + R(6, 11).toFixed(1) + "s;";
      else if (kind === "rain") st += "--l:" + R(14, 32).toFixed(0) + "px;--d:" + R(.7, 1.4).toFixed(2) + "s;";
      else if (kind === "streak") st += "--l:" + R(60, 160).toFixed(0) + "px;--d:" + R(1.1, 2.6).toFixed(2) + "s;";
      else if (kind === "star" || kind === "spark") st += "--d:" + R(1.6, 4).toFixed(2) + "s;";
      else if (kind === "firefly") st += "--s:" + R(4, 8).toFixed(1) + "px;--d:" + R(3, 6).toFixed(1) + "s;";
      else if (kind === "snow") st += "--s:" + R(3, 7).toFixed(1) + "px;--d:" + R(5, 10).toFixed(1) + "s;";
      else if (kind === "matrix") { st += "--d:" + R(2, 4.5).toFixed(2) + "s;--x:" + (i * 100 / n + R(0, 3)).toFixed(1) + "%;"; var t = ""; for (var m = 0; m < 14; m++) t += CH[(Math.random() * CH.length) | 0] + "\n"; p.textContent = t; }
      p.style.cssText = st; fx.appendChild(p);
    }
  }

  /* иконка: у части тем нарисована вручную (splash-min.css), у остальных — эмодзи темы */
  var ico = sp.querySelector(".sp-ico");
  var own = ico && ico.querySelector('svg[data-i="' + id + '"]');
  if (ico && !own && pack && pack.ico) {
    var em = document.createElement("span"); em.className = "fx-emo"; em.textContent = pack.ico; ico.appendChild(em);
  }
  if (pack && pack.name) {
    var host = sp.querySelector(".rs-center");
    if (host) {
      var nm = document.createElement("div"); nm.className = "fx-nm"; nm.textContent = pack.name;
      var sb = document.createElement("div"); sb.className = "fx-sub"; sb.textContent = pack.sub || "";
      host.appendChild(nm); if (pack.sub) host.appendChild(sb);
    }
  }
})();
