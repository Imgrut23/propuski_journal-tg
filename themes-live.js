/* Живые темы: лёгкая анимация на canvas поверх фона #tpBg.
   Работает только в режиме «Полный», когда выбрана тема (не «Классика»), и не работает при
   prefers-reduced-motion, в экономном режиме (eco / perf-low) и на скрытой вкладке. ~30 кадров/с. */
(function () {
  "use strict";
  var root = document.documentElement;
  /* вид анимации и цвета [для тёмной, для светлой] */
  var CFG = {
    ocean:     { k: "bubble",  c: [["#8fe3f5", "#bff3ff"], ["#0e7c93", "#2aa7c0"]], n: 26 },
    forest:    { k: "firefly", c: [["#d4ff7a", "#a6f07a"], ["#6aa84f", "#8cc05a"]], n: 22 },
    sakura:    { k: "petal",   c: [["#ffc2d4", "#ffa3bf"], ["#e87fa0", "#f4a6bf"]], n: 24 },
    lavender:  { k: "firefly", c: [["#d6c8ff", "#b9a4ff"], ["#8e6fd8", "#a98be8"]], n: 18, slow: 1 },
    desert:    { k: "dust",    c: [["#f0cf8a", "#d9a64f"], ["#c0902f", "#d9a64f"]], n: 36 },
    cosmos:    { k: "star",    c: [["#ffffff", "#bcd2ff"], ["#5b6fd6", "#8a9be8"]], n: 44, shoot: 1 },
    neon:      { k: "streak",  c: [["#ff4f9a", "#3cc4dd"], ["#d6226f", "#0e9ab5"]], n: 14 },
    aurora:    { k: "wave",    c: [["#5bffb0", "#6a8cff"], ["#1fae7a", "#4b6fe0"]], n: 3 },
    synthwave: { k: "grid",    c: [["#ff4fd8", "#4fd8ff"], ["#c21fa6", "#1fa6c2"]], n: 1 },
    matrix:    { k: "matrix",  c: [["#2cff6a", "#b6ffcb"], ["#0a9c3a", "#2cff6a"]], n: 1 },
    tokyo:     { k: "rain",    c: [["#9fd0ff", "#ff5fa2"], ["#3a7bd5", "#d6226f"]], n: 70 },
    candy:     { k: "bubble",  c: [["#ff8fc4", "#7fd8ff"], ["#e0559b", "#3fb6e8"]], n: 22 },
    volcano:   { k: "ember",   c: [["#ff7a2a", "#ffc04d"], ["#d9480f", "#f08c00"]], n: 34 },
    gold:      { k: "star",    c: [["#ffd86b", "#fff1b8"], ["#c9971c", "#e6b84a"]], n: 34 },
    halloween: { k: "ember",   c: [["#ff8a1f", "#b36bff"], ["#d9480f", "#8e44d6"]], n: 28 },
    gta6:      { k: "star",    c: [["#ff4f9a", "#ffd0a8"], ["#d6226f", "#f08c4a"]], n: 30 }
  };
  var cv = null, ctx = null, W = 0, H = 0, dpr = 1, parts = [], cfg = null, cols = null, raf = 0, last = 0, key = "", t0 = 0;
  var rm = null; try { rm = matchMedia("(prefers-reduced-motion: reduce)"); } catch (e) {}

  function allowed() {
    if (!window.MODE || !MODE.allows("sky")) return false;            /* только «Полный» */
    if (rm && rm.matches) return false;
    var c = root.classList;
    if (c.contains("eco") || c.contains("perf-low")) return false;
    return !!CFG[root.getAttribute("data-tp") || ""];
  }
  function R(a, b) { return a + Math.random() * (b - a); }
  function mk(first) {
    var p = { x: R(0, W), y: first ? R(0, H) : 0, r: R(1, 3), a: R(.25, .8), s: R(.4, 1.2), ph: R(0, 6.28), c: cols[(Math.random() * cols.length) | 0] };
    var k = cfg.k, sl = cfg.slow ? .5 : 1;
    if (k === "bubble") { p.r = R(3, 12); p.y = first ? R(0, H) : H + 20; p.vy = -R(.2, .7) * H / 700; p.a = R(.18, .45); }
    else if (k === "ember") { p.r = R(1, 2.6); p.y = first ? R(0, H) : H + 10; p.vy = -R(.5, 1.4) * H / 700; p.a = R(.4, .9); }
    else if (k === "firefly") { p.r = R(1.4, 3); p.vx = R(-.15, .15) * sl; p.vy = R(-.15, .15) * sl; }
    else if (k === "petal") { p.r = R(3, 6); p.y = first ? R(0, H) : -10; p.vy = R(.4, 1) * H / 800; p.vx = R(.1, .6); p.rot = R(0, 6.28); p.a = R(.4, .8); }
    else if (k === "dust") { p.r = R(.8, 2); p.vx = R(.4, 1.4) * W / 600; p.vy = R(-.1, .2); p.a = R(.15, .45); }
    else if (k === "star") { p.r = R(.8, 2.2); p.tw = R(.6, 2.2); p.vx = 0; p.vy = 0; p.y = R(0, H); }
    else if (k === "streak") { p.l = R(40, 120); p.vx = R(3, 7); p.vy = 0; p.x = first ? R(0, W) : -p.l; p.y = R(0, H); p.a = R(.2, .55); }
    else if (k === "rain") { p.l = R(10, 26); p.vy = R(7, 14) * H / 800; p.vx = -1.5; p.y = first ? R(0, H) : -p.l; p.a = R(.18, .45); }
    return p;
  }
  var cols_m = [], drops = [];
  function setup() {
    var id = root.getAttribute("data-tp");
    cfg = CFG[id]; cols = cfg.c[root.getAttribute("data-theme") === "dark" ? 0 : 1];
    var n = Math.round(cfg.n * Math.min(1.4, Math.max(.6, W * H / 400000)));
    parts = []; for (var i = 0; i < n; i++) parts.push(mk(true));
    if (cfg.k === "matrix") { var cw = 16, cnt = Math.ceil(W / cw); drops = []; for (i = 0; i < cnt; i++) drops.push({ y: R(-H, 0), v: R(.5, 1.6), l: (R(8, 22)) | 0 }); }
    key = id + "|" + root.getAttribute("data-theme");
  }
  function size() {
    if (!cv) return;
    dpr = Math.min(1.5, window.devicePixelRatio || 1);
    W = cv.clientWidth; H = cv.clientHeight; cv.width = W * dpr; cv.height = H * dpr; ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    if (cfg) setup();
  }
  function ensure() {
    if (cv && cv.isConnected) return true;
    var bg = document.getElementById("tpBg"); if (!bg) return false;
    cv = document.createElement("canvas"); cv.id = "tpLive"; cv.setAttribute("aria-hidden", "true");
    cv.style.cssText = "position:absolute;inset:0;width:100%;height:100%;pointer-events:none";
    bg.appendChild(cv); ctx = cv.getContext("2d"); size(); return !!ctx;
  }
  function glow(x, y, r, c, a) {
    ctx.globalAlpha = a; ctx.fillStyle = c; ctx.beginPath(); ctx.arc(x, y, r, 0, 6.283); ctx.fill();
  }
  function draw(t, dt) {
    ctx.clearRect(0, 0, W, H);
    var k = cfg.k, i, p;
    if (k === "wave") {
      for (i = 0; i < 3; i++) {
        var g = ctx.createLinearGradient(0, 0, 0, H * .5), c = cols[i % cols.length];
        g.addColorStop(0, "transparent"); g.addColorStop(.5, c); g.addColorStop(1, "transparent");
        ctx.globalAlpha = .13; ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(0, 0);
        for (var x = 0; x <= W; x += 24) ctx.lineTo(x, H * (.12 + i * .07) + Math.sin(x / 140 + t / 2400 + i * 1.7) * 34 + Math.sin(x / 70 - t / 1600 + i) * 12);
        ctx.lineTo(W, H * .5); ctx.lineTo(0, H * .5); ctx.closePath(); ctx.fill();
      }
      return;
    }
    if (k === "grid") {
      var hz = H * .62; ctx.globalAlpha = .28; ctx.strokeStyle = cols[0]; ctx.lineWidth = 1; ctx.beginPath();
      var off = (t / 40) % 1;
      for (i = 0; i < 12; i++) { var f = (i + off) / 12, y = hz + (H - hz) * f * f; ctx.moveTo(0, y); ctx.lineTo(W, y); }
      ctx.stroke(); ctx.strokeStyle = cols[1]; ctx.globalAlpha = .2; ctx.beginPath();
      for (i = -8; i <= 8; i++) { ctx.moveTo(W / 2 + i * 10, hz); ctx.lineTo(W / 2 + i * W / 7, H); }
      ctx.stroke(); return;
    }
    if (k === "matrix") {
      ctx.font = "14px monospace"; var ch = "01ｱｲｳｴｵｶｷｸｹｺﾊﾐﾑﾒﾓ";
      for (i = 0; i < drops.length; i++) {
        var d = drops[i]; d.y += d.v * dt * .06;
        for (var j = 0; j < d.l; j++) { var yy = d.y - j * 16; if (yy < -16 || yy > H) continue; ctx.globalAlpha = j === 0 ? .7 : .35 * (1 - j / d.l); ctx.fillStyle = j === 0 ? cols[1] : cols[0]; ctx.fillText(ch[((i * 7 + j * 3 + (d.y / 16 | 0)) % ch.length + ch.length) % ch.length], i * 16, yy); }
        if (d.y - d.l * 16 > H) { d.y = R(-200, 0); d.v = R(.5, 1.6); d.l = R(8, 22) | 0; }
      }
      return;
    }
    for (i = 0; i < parts.length; i++) {
      p = parts[i];
      if (k === "bubble") {
        p.y += p.vy * dt * .06 * 16; p.x += Math.sin(t / 900 + p.ph) * .25;
        ctx.globalAlpha = p.a; ctx.strokeStyle = p.c; ctx.lineWidth = 1.2; ctx.beginPath(); ctx.arc(p.x, p.y, p.r, 0, 6.283); ctx.stroke();
        glow(p.x - p.r * .3, p.y - p.r * .3, p.r * .22, p.c, p.a);
        if (p.y < -20) parts[i] = mk(false), parts[i].x = R(0, W);
      } else if (k === "ember") {
        p.y += p.vy * dt * .06 * 16; p.x += Math.sin(t / 600 + p.ph) * .5;
        glow(p.x, p.y, p.r * 2.6, p.c, p.a * .18); glow(p.x, p.y, p.r, p.c, p.a);
        if (p.y < -10) parts[i] = mk(false), parts[i].x = R(0, W);
      } else if (k === "firefly") {
        p.x += p.vx + Math.sin(t / 1400 + p.ph) * .25; p.y += p.vy + Math.cos(t / 1700 + p.ph) * .25;
        if (p.x < 0) p.x = W; else if (p.x > W) p.x = 0; if (p.y < 0) p.y = H; else if (p.y > H) p.y = 0;
        var b = .5 + .5 * Math.sin(t / 700 + p.ph * 3);
        glow(p.x, p.y, p.r * 4, p.c, .12 * b); glow(p.x, p.y, p.r, p.c, .35 + .55 * b);
      } else if (k === "petal") {
        p.y += p.vy * dt * .06 * 16; p.x += p.vx + Math.sin(t / 800 + p.ph) * .6; p.rot += .02;
        ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot); ctx.globalAlpha = p.a; ctx.fillStyle = p.c;
        ctx.beginPath(); ctx.ellipse(0, 0, p.r, p.r * .55, 0, 0, 6.283); ctx.fill(); ctx.restore();
        if (p.y > H + 10 || p.x > W + 10) parts[i] = mk(false), parts[i].x = R(-20, W);
      } else if (k === "dust") {
        p.x += p.vx * dt * .06; p.y += p.vy + Math.sin(t / 1000 + p.ph) * .15; glow(p.x, p.y, p.r, p.c, p.a);
        if (p.x > W + 5) { p.x = -5; p.y = R(0, H); }
      } else if (k === "star") {
        var tw = .5 + .5 * Math.sin(t / 1000 * p.tw + p.ph); glow(p.x, p.y, p.r, p.c, .15 + .75 * tw);
        if (tw > .96) glow(p.x, p.y, p.r * 3, p.c, .12);
      } else if (k === "streak") {
        p.x += p.vx * dt * .06 * 16 / 4; ctx.globalAlpha = p.a;
        var lg = ctx.createLinearGradient(p.x - p.l, p.y, p.x, p.y); lg.addColorStop(0, "transparent"); lg.addColorStop(1, p.c);
        ctx.strokeStyle = lg; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.moveTo(p.x - p.l, p.y); ctx.lineTo(p.x, p.y); ctx.stroke();
        if (p.x - p.l > W) parts[i] = mk(false);
      } else if (k === "rain") {
        p.y += p.vy * dt * .06 * 16 / 4; p.x += p.vx * dt * .06; ctx.globalAlpha = p.a; ctx.strokeStyle = p.c; ctx.lineWidth = 1;
        ctx.beginPath(); ctx.moveTo(p.x, p.y); ctx.lineTo(p.x + p.vx * 1.5, p.y - p.l); ctx.stroke();
        if (p.y - p.l > H) { parts[i] = mk(false); parts[i].x = R(0, W + 40); }
      }
    }
    if (cfg.shoot) {  /* редкая падающая звезда */
      if (!draw.s && Math.random() < .004) draw.s = { x: R(W * .3, W), y: R(0, H * .4), t: 0 };
      var s = draw.s; if (s) {
        s.t += dt; var f2 = s.t / 700, x2 = s.x - f2 * 160, y2 = s.y + f2 * 90;
        var lg2 = ctx.createLinearGradient(x2 + 60, y2 - 34, x2, y2); lg2.addColorStop(0, "transparent"); lg2.addColorStop(1, cols[0]);
        ctx.globalAlpha = 1 - f2; ctx.strokeStyle = lg2; ctx.lineWidth = 1.6; ctx.beginPath(); ctx.moveTo(x2 + 60, y2 - 34); ctx.lineTo(x2, y2); ctx.stroke();
        if (f2 >= 1) draw.s = null;
      }
    }
  }
  function frame(t) {
    raf = 0;
    if (!allowed() || document.hidden) { stop(); return; }
    raf = requestAnimationFrame(frame);
    if (t - last < 33) return;
    var dt = Math.min(100, t - last); last = t;
    var k = root.getAttribute("data-tp") + "|" + root.getAttribute("data-theme");
    if (k !== key) setup();
    draw(t, dt);
  }
  function stop() {
    if (raf) cancelAnimationFrame(raf); raf = 0;
    if (cv && ctx) ctx.clearRect(0, 0, cv.width, cv.height);
    if (cv) cv.style.display = "none";
  }
  function check() {
    if (!allowed() || document.hidden) { stop(); return; }
    if (!ensure()) return;
    cv.style.display = "";
    if (W !== cv.clientWidth || H !== cv.clientHeight) size();
    if (!cfg || key !== root.getAttribute("data-tp") + "|" + root.getAttribute("data-theme")) setup();
    if (!raf) { last = 0; raf = requestAnimationFrame(frame); }
  }
  new MutationObserver(check).observe(root, { attributes: true, attributeFilter: ["data-tp", "data-theme", "class"] });
  document.addEventListener("visibilitychange", check);
  window.addEventListener("resize", function () { if (cv) { size(); } check(); });
  window.addEventListener("tp:change", check);
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", check); else check();
  window.addEventListener("load", function () { setTimeout(check, 300); });
})();
