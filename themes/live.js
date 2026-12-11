/* Живые темы: анимация на canvas поверх фона #tpBg. Настройки анимации каждой темы лежат в themes/registry.js (поле live).
   Частота кадров зависит от режима приложения (modes.js):
     «Лайт»    — анимации нет;
     «Средний» — 60 кадров/с;
     «Полный»  — 120 кадров/с (если экран на 60 Гц, будет 60: выше частоты экрана кадры не рисуются).
   Всё движение считается от реального времени между кадрами (px/с), поэтому скорость одинакова на 60 и на 120 FPS.
   Анимация не работает при prefers-reduced-motion, в экономном режиме (eco / perf-low), на скрытой вкладке и под заставкой. */
(function () {
  "use strict";
  var root = document.documentElement;
  var cv = null, ctx = null, W = 0, H = 0, dpr = 1, sc = 1, parts = [], cfg = null, cols = null, raf = 0, last = 0, key = "";
  var fps = 60, iv = 16.7, due = 0, drops = [], shoot = null, bulbs = [], ox = 0, oy = 0, oxT = 0, spr = {};
  var statN = 0, statT = 0, statFps = 0;
  /* Автоснижение качества: если тема тянется хуже ~80% от целевых кадров (две секунды подряд), уровень растёт:
     1 — не больше 60 FPS, 2 — разрешение 1x и вдвое меньше частиц, 3 — живой фон выключен (остаётся статичный).
     Уровень помнится для каждой темы отдельно, так что тяжёлая тема не тормозит и после перезапуска. */
  var QKEY = "tp:lq", lvl = 0, slowN = 0, calmN = 0;
  function qGet(id) { try { var m = JSON.parse(localStorage.getItem(QKEY) || "{}"); return m[id] | 0; } catch (e) { return 0; } }
  function qSet(id, v) { try { var m = JSON.parse(localStorage.getItem(QKEY) || "{}"); if (v) m[id] = v; else delete m[id]; localStorage.setItem(QKEY, JSON.stringify(m)); } catch (e) {} }
  /* пока пролистывают страницу, фон рисуется реже: кадры нужны прокрутке, а не частицам */
  var scrollAt = 0;
  function onScroll() { scrollAt = performance.now(); }
  window.addEventListener("scroll", onScroll, { passive: true, capture: true });
  window.addEventListener("touchmove", onScroll, { passive: true, capture: true });
  window.addEventListener("touchstart", onScroll, { passive: true, capture: true });
  window.addEventListener("click", onScroll, { passive: true, capture: true });
  var rm = null; try { rm = matchMedia("(prefers-reduced-motion: reduce)"); } catch (e) {}
  var TAU = 6.283185307;

  function fpsCap() { try { return window.MODE && MODE.fps ? MODE.fps() : 0; } catch (e) { return 0; } }
  function themeCfg() { var id = root.getAttribute("data-tp"); return id && window.TP && TP.live ? TP.live(id) : null; }
  function allowed() {
    return false;                                                  /* живой фон отключён совсем: лагал, остаётся статичный */
    if (root.classList.contains("neo")) return false;              /* «Новый вид»: живого фона нет */
    if (!fpsCap()) return false;                                   /* «Лайт»: без анимации */
    if (rm && rm.matches) return false;
    var c = root.classList;
    if (c.contains("eco") || c.contains("perf-low")) return false;
    if (lvl >= 3) return false;                                    /* тема слишком тяжёлая для устройства */
    return !!themeCfg();
  }
  function R(a, b) { return a + Math.random() * (b - a); }
  function pick(a) { return a[(Math.random() * a.length) | 0]; }

  /* ---------- создание частиц (скорости в px/с) ---------- */
  function mk(first) {
    var k = cfg.k, sl = cfg.slow ? .5 : 1;
    var p = { x: R(0, W), y: first ? R(0, H) : 0, r: R(1, 3), a: R(.25, .8), ph: R(0, TAU), c: pick(cols), vx: 0, vy: 0, age: 0 };
    if (k === "bubble") { p.r = R(3, 12); p.y = first ? R(0, H) : H + 20; p.vy = -R(25, 80) * sc; p.a = R(.18, .45); }
    else if (k === "ember") { p.r = R(1, 2.6); p.y = first ? R(0, H) : H + 10; p.vy = -R(40, 120) * sc * sl; p.a = R(.4, .9); }
    else if (k === "firefly") { p.r = R(1.4, 3); p.vx = R(-9, 9) * sl; p.vy = R(-9, 9) * sl; }
    else if (k === "petal") { p.r = R(3, 6); p.y = first ? R(0, H) : -10; p.vy = R(25, 60) * sc; p.vx = R(6, 36); p.rot = R(0, TAU); p.spin = R(-2, 2); p.a = R(.4, .8); }
    else if (k === "leaf") { p.r = R(5, 9); p.y = first ? R(0, H) : -14; p.vy = R(30, 70) * sc; p.vx = R(-10, 24); p.rot = R(0, TAU); p.spin = R(-1.4, 1.4); p.a = R(.55, .9); }
    else if (k === "dust") { p.r = R(.8, 2); p.vx = R(20, 70) * sc; p.vy = R(-6, 12); p.a = R(.15, .45); }
    else if (k === "star") { p.r = R(.8, 2.2); p.tw = R(.6, 2.2); p.y = R(0, H); }
    else if (k === "streak") { p.l = R(40, 120); p.vx = R(300, 900) * sc; p.x = first ? R(0, W) : -p.l; p.y = R(0, H); p.a = R(.2, .55); }
    else if (k === "rain") { p.l = R(10, 26); p.vy = R(500, 1000) * sc; p.vx = -(cfg.slant ? R(160, 260) : R(60, 140)); p.y = first ? R(0, H) : -p.l; p.a = R(.18, .45); p.x = R(0, W + 120); }
    else if (k === "snow") { p.r = R(1, 3.6); p.y = first ? R(0, H) : -6; p.vy = (18 + p.r * 15) * R(.8, 1.2) * sc; p.a = R(.45, .95); }
    else if (k === "spark") { p.r = R(3, 8); p.y = R(0, H); p.life = R(2.5, 5.5); p.age = first ? R(0, p.life) : 0; p.vy = -R(6, 18) * sc; p.rot = R(0, TAU); p.spin = R(-.5, .5); }
    else if (k === "steam") { p.r = R(22, 46); p.y = first ? R(0, H) : H + p.r; p.vy = -R(14, 34) * sc; p.a = R(.07, .13); }
    return p;
  }

  function buildBulbs() {
    bulbs = [];
    var g = cfg.g || ["#ff5a5f", "#ffcf4a", "#4ade80", "#60a5fa"];
    var segs = Math.max(3, Math.round(W / 170)), sw = W / segs, sag = Math.min(34, W / 12), n = 0;
    for (var s = 0; s < segs; s++) {
      var x0 = s * sw, x1 = x0 + sw, cnt = Math.max(3, Math.round(sw / 36));
      for (var i = 1; i < cnt; i++) {
        var u = i / cnt, x = x0 + sw * u, y = 6 + Math.sin(u * Math.PI) * sag;
        bulbs.push({ x: x, y: y + 4, c: g[n++ % g.length], ph: R(0, TAU) });
      }
    }
    bulbs.segs = segs; bulbs.sw = sw; bulbs.sag = sag;
  }
  function setup() {
    cfg = themeCfg(); if (!cfg) return;
    var dark = root.getAttribute("data-theme") === "dark";
    cols = cfg.c[dark ? 0 : 1];
    fps = fpsCap() || 60; if (lvl >= 1) fps = Math.min(fps, 60); iv = 1000 / fps;
    sc = Math.max(.7, Math.min(1.5, H / 800));
    var n = Math.round(cfg.n * Math.min(1.4, Math.max(.6, W * H / 400000)) * (lvl >= 2 ? .5 : 1) * (fps >= 60 ? .6 : .5));
    parts = []; drops = []; shoot = null; bulbs = [];
    if (cfg.k !== "wave" && cfg.k !== "grid" && cfg.k !== "matrix") for (var i = 0; i < n; i++) parts.push(mk(true));
    if (cfg.k === "matrix") {
      var cnt = Math.ceil(W / 16);
      for (i = 0; i < cnt; i++) drops.push({ y: R(-H / 16, H / 16), v: R(5, 17), on: Math.random() < .8 });
    }
    if (cfg.over === "garland") buildBulbs();
    readOrb(true);
    if (ctx) ctx.clearRect(0, 0, W, H);
    key = root.getAttribute("data-tp") + "|" + root.getAttribute("data-theme");
  }
  function readOrb(force) {
    var now = performance.now();
    if (!force && now - oxT < 1500) return;
    oxT = now;
    var x = parseFloat(root.style.getPropertyValue("--tp-x")), y = parseFloat(root.style.getPropertyValue("--tp-y"));
    ox = (isNaN(x) ? 50 : x) / 100 * W; oy = (isNaN(y) ? 18 : y) / 100 * H;
  }
  function size() {
    if (!cv) return;
    var cap = 1;   /* выше 1.5x на фоне из мелких частиц разницы не видно, а нагрузка растёт вдвое */
    dpr = lvl >= 2 ? 1 : Math.min(cap, window.devicePixelRatio || 1);
    W = cv.clientWidth; H = cv.clientHeight; cv.width = Math.round(W * dpr); cv.height = Math.round(H * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    if (cfg) setup();
  }
  function ensure() {
    if (cv && cv.isConnected) return true;
    var bg = document.getElementById("tpBg"); if (!bg) return false;
    cv = document.createElement("canvas"); cv.id = "tpLive"; cv.setAttribute("aria-hidden", "true");
    cv.style.cssText = "position:absolute;inset:0;width:100%;height:100%;pointer-events:none";
    bg.appendChild(cv); ctx = cv.getContext("2d"); size(); return !!ctx;
  }

  /* ---------- рисование ---------- */
  function glow(x, y, r, c, a) {
    ctx.globalAlpha = a; ctx.fillStyle = c; ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); ctx.fill();
  }
  function sprite(c) {                      /* мягкое пятно для пара */
    var s = spr[c];
    if (s) return s;
    s = document.createElement("canvas"); s.width = s.height = 64;
    var g = s.getContext("2d"), gr = g.createRadialGradient(32, 32, 0, 32, 32, 32);
    gr.addColorStop(0, c); gr.addColorStop(1, "rgba(0,0,0,0)");
    g.fillStyle = gr; g.fillRect(0, 0, 64, 64);
    return (spr[c] = s);
  }
  function wrap(p) {
    if (p.x < 0) p.x = W; else if (p.x > W) p.x = 0;
    if (p.y < 0) p.y = H; else if (p.y > H) p.y = 0;
  }
  function respawn(i, top) { var q = mk(false); if (!top) q.x = R(0, W); parts[i] = q; return q; }

  function drawGarland(t) {
    var segs = bulbs.segs, sw = bulbs.sw, sag = bulbs.sag, s;
    ctx.globalAlpha = .5; ctx.strokeStyle = "#1b1b1b"; ctx.lineWidth = 1.3; ctx.beginPath();
    for (s = 0; s < segs; s++) { ctx.moveTo(s * sw, 4); ctx.quadraticCurveTo(s * sw + sw / 2, 4 + sag * 2, (s + 1) * sw, 4); }
    ctx.stroke();
    for (var i = 0; i < bulbs.length; i++) {
      var b = bulbs[i], l = .55 + .45 * Math.sin(t / 520 + b.ph);
      glow(b.x, b.y, 11, b.c, .1 + .16 * l);
      glow(b.x, b.y, 3.2, b.c, .55 + .45 * l);
    }
  }
  function drawRays(t) {
    readOrb(false);
    var L = Math.max(W, H) * 1.5, N = 8, rot = t / 60000, w = .09, dark = root.getAttribute("data-theme") === "dark";
    ctx.save(); ctx.translate(ox, oy); ctx.rotate(rot);
    var g = ctx.createRadialGradient(0, 0, 0, 0, 0, L);
    g.addColorStop(0, cols[1]); g.addColorStop(1, "rgba(255,255,255,0)");
    ctx.fillStyle = g; ctx.globalAlpha = dark ? .06 : .14;
    ctx.beginPath();
    for (var i = 0; i < N; i++) {
      var a = i * TAU / N;
      ctx.moveTo(0, 0); ctx.lineTo(Math.cos(a - w) * L, Math.sin(a - w) * L); ctx.lineTo(Math.cos(a + w) * L, Math.sin(a + w) * L); ctx.closePath();
    }
    ctx.fill(); ctx.restore();
  }

  function draw(t, dt) {
    var s = dt / 1000, k = cfg.k, i, p;
    if (k === "matrix") {
      /* хвосты рисуем «затуханием»: полупрозрачный стёрающий слой + новые символы только в голове */
      ctx.globalCompositeOperation = "destination-out"; ctx.globalAlpha = 1 - Math.exp(-dt / 380);
      ctx.fillStyle = "#000"; ctx.fillRect(0, 0, W, H);
      ctx.globalCompositeOperation = "source-over";
      ctx.font = "14px monospace";
      var ch = "01ｱｲｳｴｵｶｷｸｹｺﾊﾐﾑﾒﾓ";
      for (i = 0; i < drops.length; i++) {
        var d = drops[i]; if (!d.on) { if (Math.random() < .004) { d.on = true; d.y = R(-12, 0); } continue; }
        var prev = Math.floor(d.y); d.y += d.v * s;
        var cur = Math.floor(d.y);
        if (cur !== prev && cur >= 0) {
          ctx.globalAlpha = .85; ctx.fillStyle = cols[1];
          ctx.fillText(ch[(Math.random() * ch.length) | 0], i * 16, cur * 16);
          if (prev >= 0) { ctx.globalAlpha = .6; ctx.fillStyle = cols[0]; ctx.fillText(ch[(Math.random() * ch.length) | 0], i * 16, prev * 16); }
        }
        if (cur * 16 > H + 160) { d.y = R(-30, 0); d.v = R(5, 17); d.on = Math.random() < .85; }
      }
      return;
    }
    ctx.clearRect(0, 0, W, H);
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
      var off = (t / 2600) % 1;
      for (i = 0; i < 12; i++) { var f = (i + off) / 12, y = hz + (H - hz) * f * f; ctx.moveTo(0, y); ctx.lineTo(W, y); }
      ctx.stroke(); ctx.strokeStyle = cols[1]; ctx.globalAlpha = .2; ctx.beginPath();
      for (i = -8; i <= 8; i++) { ctx.moveTo(W / 2 + i * 10, hz); ctx.lineTo(W / 2 + i * W / 7, H); }
      ctx.stroke(); return;
    }
    if (cfg.over === "rays") drawRays(t);
    for (i = 0; i < parts.length; i++) {
      p = parts[i];
      if (k === "bubble") {
        p.y += p.vy * s; p.x += Math.sin(t / 900 + p.ph) * 15 * s;
        ctx.globalAlpha = p.a; ctx.strokeStyle = p.c; ctx.lineWidth = 1.2; ctx.beginPath(); ctx.arc(p.x, p.y, p.r, 0, TAU); ctx.stroke();
        glow(p.x - p.r * .3, p.y - p.r * .3, p.r * .22, p.c, p.a);
        if (p.y < -20) respawn(i);
      } else if (k === "ember") {
        p.y += p.vy * s; p.x += Math.sin(t / 600 + p.ph) * 30 * s;
        glow(p.x, p.y, p.r * 2.6, p.c, p.a * .18); glow(p.x, p.y, p.r, p.c, p.a);
        if (p.y < -10) respawn(i);
      } else if (k === "firefly") {
        p.x += (p.vx + Math.sin(t / 1400 + p.ph) * 15) * s; p.y += (p.vy + Math.cos(t / 1700 + p.ph) * 15) * s; wrap(p);
        var b = .5 + .5 * Math.sin(t / 700 + p.ph * 3);
        glow(p.x, p.y, p.r * 4, p.c, .12 * b); glow(p.x, p.y, p.r, p.c, .35 + .55 * b);
      } else if (k === "petal") {
        p.y += p.vy * s; p.x += (p.vx + Math.sin(t / 800 + p.ph) * 36) * s; p.rot += p.spin * s;
        ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot); ctx.globalAlpha = p.a; ctx.fillStyle = p.c;
        ctx.beginPath(); ctx.ellipse(0, 0, p.r, p.r * .55, 0, 0, TAU); ctx.fill(); ctx.restore();
        if (p.y > H + 10 || p.x > W + 10) respawn(i, true).x = R(-20, W);
      } else if (k === "leaf") {
        p.y += p.vy * s; p.x += (p.vx + Math.sin(t / 900 + p.ph) * 48) * s; p.rot += p.spin * s;
        ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot + Math.sin(t / 700 + p.ph) * .7); ctx.globalAlpha = p.a; ctx.fillStyle = p.c;
        ctx.beginPath(); ctx.moveTo(-p.r, 0); ctx.quadraticCurveTo(0, -p.r * .85, p.r, 0); ctx.quadraticCurveTo(0, p.r * .85, -p.r, 0); ctx.fill();
        ctx.globalAlpha = p.a * .5; ctx.strokeStyle = "rgba(0,0,0,.45)"; ctx.lineWidth = .8;
        ctx.beginPath(); ctx.moveTo(-p.r, 0); ctx.lineTo(p.r * .9, 0); ctx.stroke(); ctx.restore();
        if (p.y > H + 14) respawn(i, true).x = R(-20, W + 20);
      } else if (k === "dust") {
        p.x += p.vx * s; p.y += (p.vy + Math.sin(t / 1000 + p.ph) * 9) * s; glow(p.x, p.y, p.r, p.c, p.a);
        if (p.x > W + 5) { p.x = -5; p.y = R(0, H); }
      } else if (k === "star") {
        var tw = .5 + .5 * Math.sin(t / 1000 * p.tw + p.ph); glow(p.x, p.y, p.r, p.c, .15 + .75 * tw);
        if (tw > .96) glow(p.x, p.y, p.r * 3, p.c, .12);
      } else if (k === "streak") {
        p.x += p.vx * s; ctx.globalAlpha = p.a;
        var lg = ctx.createLinearGradient(p.x - p.l, p.y, p.x, p.y); lg.addColorStop(0, "transparent"); lg.addColorStop(1, p.c);
        ctx.strokeStyle = lg; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.moveTo(p.x - p.l, p.y); ctx.lineTo(p.x, p.y); ctx.stroke();
        if (p.x - p.l > W) parts[i] = mk(false);
      } else if (k === "rain") {
        p.y += p.vy * s; p.x += p.vx * s; ctx.globalAlpha = p.a; ctx.strokeStyle = p.c; ctx.lineWidth = 1;
        ctx.beginPath(); ctx.moveTo(p.x, p.y); ctx.lineTo(p.x + p.vx * .016, p.y - p.l); ctx.stroke();
        if (p.y - p.l > H || p.x < -20) respawn(i, true);
      } else if (k === "snow") {
        p.y += p.vy * s; p.x += (Math.sin(t / 1300 + p.ph) * 22 + Math.sin(t / 6000) * 12) * s;
        if (p.r > 2.4) glow(p.x, p.y, p.r * 1.9, p.c, p.a * .16);
        glow(p.x, p.y, p.r, p.c, p.a);
        if (p.y > H + 6) { respawn(i, true).x = R(0, W); }
        else if (p.x < -6) p.x = W + 6; else if (p.x > W + 6) p.x = -6;
      } else if (k === "spark") {
        p.age += s; p.y += p.vy * s; p.x += Math.sin(t / 1200 + p.ph) * 8 * s; p.rot += p.spin * s;
        var u = p.age / p.life;
        if (u >= 1) { respawn(i, true).x = R(0, W); continue; }
        var al = Math.sin(u * Math.PI), r = p.r * (.6 + .4 * al);
        glow(p.x, p.y, r * 2.4, p.c, al * .12);
        ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot); ctx.globalAlpha = al * .85; ctx.fillStyle = p.c;
        ctx.beginPath(); ctx.moveTo(0, -r); ctx.quadraticCurveTo(0, 0, r, 0); ctx.quadraticCurveTo(0, 0, 0, r);
        ctx.quadraticCurveTo(0, 0, -r, 0); ctx.quadraticCurveTo(0, 0, 0, -r); ctx.fill(); ctx.restore();
      } else if (k === "steam") {
        p.y += p.vy * s; p.x += Math.sin(t / 2200 + p.ph) * 10 * s;
        var pr = ((H + p.r) - p.y) / (H + p.r * 2);
        if (pr > 1) { respawn(i); continue; }
        var sz = p.r * (1 + pr * 1.1) * 2;
        ctx.globalAlpha = p.a * Math.sin(Math.max(0, pr) * Math.PI) * 2.2;
        ctx.drawImage(sprite(p.c), p.x - sz / 2, p.y - sz / 2, sz, sz);
      }
    }
    if (cfg.over === "garland") drawGarland(t);
    if (cfg.shoot) {                      /* редкая падающая звезда */
      if (!shoot && Math.random() < .14 * s) shoot = { x: R(W * .3, W), y: R(0, H * .4), t: 0 };
      if (shoot) {
        shoot.t += dt; var f2 = shoot.t / 700, x2 = shoot.x - f2 * 160, y2 = shoot.y + f2 * 90;
        var lg2 = ctx.createLinearGradient(x2 + 60, y2 - 34, x2, y2); lg2.addColorStop(0, "transparent"); lg2.addColorStop(1, cols[0]);
        ctx.globalAlpha = Math.max(0, 1 - f2); ctx.strokeStyle = lg2; ctx.lineWidth = 1.6; ctx.beginPath(); ctx.moveTo(x2 + 60, y2 - 34); ctx.lineTo(x2, y2); ctx.stroke();
        if (f2 >= 1) shoot = null;
      }
    }
  }

  var splash = null;
  function underSplash() {
    if (!splash || !splash.isConnected) splash = document.getElementById("splash");
    return !!splash && !splash.classList.contains("out");
  }
  function frame(t) {
    raf = 0;
    if (!allowed() || document.hidden) { stop(); return; }
    raf = requestAnimationFrame(frame);
    var scrolling = t - scrollAt < 160;
    var iv2 = (root.classList.contains("st-lock") || scrolling) ? Math.max(iv, 33.3) : iv;   /* настройки открыты или идёт прокрутка — не больше 30 FPS */
    if (t < due - 1.5) return;                        /* ограничение 60 / 120 FPS (без накопления ошибки) */
    due = Math.max(due + iv2, t + iv2 * .5);
    var dt = last ? Math.min(50, t - last) : iv; last = t;
    if (scrolling) { statT = t; statN = 0; last = 0; return; }   /* прокрутка/касание: фон замирает, все кадры отдаём интерфейсу */
    if (underSplash() || root.classList.contains("st-lock")) { statT = t; statN = 0; last = 0; return; }
    if (root.classList.contains("lb-lock")) { statT = t; statN = 0; last = 0; return; }   /* фон закрыт «Лекциями» — не тратим кадры */
    if (root.getAttribute("data-tp") + "|" + root.getAttribute("data-theme") !== key) setup();
    draw(t, dt);
    statN++;
    if (t - statT >= 1000) {
      statFps = Math.round(statN * 1000 / (t - statT)); statN = 0; statT = t;
      var tgt = 1000 / iv2;
      if (scrolling) { slowN = 0; }                  /* прокрутка занижает счётчик — не считаем это «тормозами» темы */
      else if (statFps < tgt * .85 && !root.classList.contains("tp-sw")) { slowN++; calmN = 0; } else { slowN = 0; calmN++; }
      if (slowN >= 2 && lvl < 3) {
        lvl++; slowN = 0; var id = root.getAttribute("data-tp"); qSet(id, lvl);
        if (lvl >= 3) { stop(); return; }
        cfg = null; size(); setup();
      }
    }
  }
  function stop() {
    if (raf) cancelAnimationFrame(raf); raf = 0; last = 0; due = 0;
    if (cv && ctx) ctx.clearRect(0, 0, cv.width, cv.height);
    if (cv) cv.style.display = "none";
    statFps = 0;
  }
  var lvlId = null;
  function check() {
    var id = root.getAttribute("data-tp");
    if (id !== lvlId) { lvlId = id; lvl = qGet(id); slowN = 0; if (cv) size(); }   /* уровень качества — у каждой темы свой */
    if (!allowed() || document.hidden) { stop(); return; }
    if (!ensure()) return;
    cv.style.display = "";
    if (W !== cv.clientWidth || H !== cv.clientHeight) size();
    if (!cfg || key !== root.getAttribute("data-tp") + "|" + root.getAttribute("data-theme")) setup();
    if (!raf) { last = 0; due = 0; statT = 0; statN = 0; raf = requestAnimationFrame(frame); }
  }
  new MutationObserver(check).observe(root, { attributes: true, attributeFilter: ["data-tp", "data-theme", "class"] });
  document.addEventListener("visibilitychange", check);
  window.addEventListener("resize", function () { if (cv) { size(); } check(); });
  window.addEventListener("tp:change", check);
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", check); else check();
  window.addEventListener("load", function () { setTimeout(check, 300); });

  /* для проверки: целевая и фактическая частота кадров */
  window.TPLive = { level: function () { return lvl; }, reset: function () { qSet(root.getAttribute("data-tp"), 0); lvl = 0; check(); }, target: function () { return raf ? fps : 0; }, fps: function () { return statFps; }, kind: function () { return cfg ? cfg.k : ""; } };
})();
