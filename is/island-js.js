// ── islandJs ──
(function() {
  "use strict";
  var T = document.documentElement, P = navigator.userAgent || "";
  function v(e) {
    return document.getElementById(e);
  }
  function w(e, t) {
    try {
      return e();
    } catch {
      return t;
    }
  }
  function K(e) {
    return w(function() {
      return localStorage.getItem(e);
    }, null);
  }
  function b(e) {
    return (e < 10 ? "0" : "") + e;
  }
  function E(e) {
    return e.getFullYear() + "-" + b(e.getMonth() + 1) + "-" + b(e.getDate());
  }
  function D(e) {
    return String(e).replace(/[&<>"']/g, function(t) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[t];
    });
  }
  var O = ["\u0432\u0441", "\u043F\u043D", "\u0432\u0442", "\u0441\u0440", "\u0447\u0442", "\u043F\u0442", "\u0441\u0431"], R = ["\u044F\u043D\u0432", "\u0444\u0435\u0432", "\u043C\u0430\u0440", "\u0430\u043F\u0440", "\u043C\u0430\u044F", "\u0438\u044E\u043D", "\u0438\u044E\u043B", "\u0430\u0432\u0433", "\u0441\u0435\u043D", "\u043E\u043A\u0442", "\u043D\u043E\u044F", "\u0434\u0435\u043A"];
  function pe(e) {
    var t = e % 100, n = t % 10;
    return t > 10 && t < 20 ? "\u043F\u0430\u0440" : n === 1 ? "\u043F\u0430\u0440\u0430" : n > 1 && n < 5 ? "\u043F\u0430\u0440\u044B" : "\u043F\u0430\u0440";
  }
  var he = { "393x852": ["island", 11], "430x932": ["island", 11], "402x874": ["island", 14], "440x956": ["island", 14], "420x912": ["island", 14], "375x812": ["notch", 0, 209], "414x896": ["notch", 0, 209], "390x844": ["notch", 0, 162], "428x926": ["notch", 0, 162] }, Q = { island: "Dynamic Island", notch: "\u0447\u0451\u043B\u043A\u0430", "punch-c": "\u0432\u044B\u0440\u0435\u0437 \u043F\u043E \u0446\u0435\u043D\u0442\u0440\u0443", "punch-l": "\u0432\u044B\u0440\u0435\u0437 \u0441\u043B\u0435\u0432\u0430", "punch-r": "\u0432\u044B\u0440\u0435\u0437 \u0441\u043F\u0440\u0430\u0432\u0430", drop: "\u0432\u044B\u0440\u0435\u0437-\u043A\u0430\u043F\u043B\u044F", none: "\u0431\u0435\u0437 \u0432\u044B\u0440\u0435\u0437\u0430" }, H = "", y = null;
  function me() {
    var e = document.createElement("div");
    e.style.cssText = "position:fixed;visibility:hidden;pointer-events:none;padding-top:env(safe-area-inset-top,0px)", document.body.appendChild(e);
    var t = parseFloat(getComputedStyle(e).paddingTop) || 0;
    return e.remove(), t;
  }
  function Z() {
    return !!document.fullscreenElement || w(function() {
      return matchMedia("(display-mode: fullscreen)").matches;
    }, false);
  }
  function ge() {
    var e = Math.max(screen.width, screen.height), t = Math.max(innerWidth, innerHeight);
    return e - t <= 6;
  }
  function ye() {
    return !(w(function() {
      return matchMedia("(orientation: landscape)").matches;
    }, false) && Math.min(innerWidth, innerHeight) < 560);
  }
  function ee() {
    var e = P.match(/Android[^;]*;\s*([^;)]+?)(?:\s+Build|\))/), t = e && e[1].trim();
    return t && t !== "K" && !/^Android/i.test(t) ? t : "";
  }
  function te(e) {
    return /honor[\s_-]*([4-9])\d{2}[\s_-]*pro/i.test(e || "") || /honor/i.test(P) && /[4-9]00[\s_-]*pro/i.test(P);
  }
  function ke(e, t, n) {
    var i = null;
    return te(e) ? i = "punch-c" : /Pixel 3 XL/i.test(e) ? i = "notch" : /Pixel (4a|5a?)(?![\w])/i.test(e) ? i = "punch-l" : /Pixel (2|3|3a|4)( XL)?(?![\w])/i.test(e) ? i = "none" : /Pixel (6|7|8|9|10)|Pixel Fold/i.test(e) || /^SM-S9\d\d|^SM-G99\d|^SM-G98\d|^SM-N9[78]\d|^SM-F7\d\d/i.test(e) ? i = "punch-c" : /^SM-G97\d/i.test(e) ? i = "punch-r" : /^SM-A[0-2]\d/i.test(e) ? i = "drop" : /^SM-A\d\d/i.test(e) && (i = "punch-c"), i || (i = t && n === 0 ? "none" : "punch-c"), i;
  }
  function be() {
    var e = me(), t = T.classList.contains("tg-fs"), n = Math.min(screen.width, screen.height), i = Math.max(screen.width, screen.height), s = n < 600 && w(function() {
      return matchMedia("(pointer: coarse)").matches;
    }, true), r = { os: "other", kind: "none", it: e, hud: "", y: 11 };
    if (/iPhone/.test(P)) {
      r.os = "ios";
      var o = he[n + "x" + i], a = o ? o[0] : "none";
      r.y = o && o[1] || 11, e >= 55 && a !== "island" && (a = "island", r.y = e >= 61 ? 14 : 11), r.kind = a, r.hud = a === "island" && (e >= 40 || t) ? "ios" : "";
    } else /Android/.test(P) && s && (r.os = "android", r.kind = ke(H || window.__devModel || ee(), Z(), e), r.honor = te(H || window.__devModel || ee()), r.hud = Z() && !t && e === 0 && ge() && K("absence:nohud") !== "1" && (r.honor || K("absence:forceisl") === "1") ? "and" : "");
    return ye() || (r.hud = ""), r;
  }
  function M() {
    var e = be(), t = T.style;
    if (y = e, T.setAttribute("data-cutout", e.kind), T.classList.toggle("isl-strip", e.hud === "and"), e.hud ? T.setAttribute("data-isl", e.hud) : T.removeAttribute("data-isl"), e.hud === "ios" && (t.setProperty("--isl-y", e.y + "px"), t.setProperty("--isl-w", "126px"), t.setProperty("--isl-h", "37px")), e.hud === "and") {
      var n = 0, i = 0, s = 0;
      e.kind === "punch-c" ? n = 72 : e.kind === "drop" ? n = 64 : e.kind === "notch" ? n = 190 : e.kind === "punch-l" ? i = 54 : e.kind === "punch-r" && (s = 54), t.setProperty("--st", Math.max(e.it, 26) + "px"), t.setProperty("--cut-gap", n + "px"), t.setProperty("--cut-l", i + "px"), t.setProperty("--cut-r", s + "px");
    }
    window.__cut = { os: e.os, kind: e.kind, label: Q[e.kind], hud: e.hud, model: H || window.__devModel || "" }, A(), e.hud ? (Se(), F(true)) : S();
  }
  function A() {
    var e = v("devModel");
    if (!(!e || !y)) {
      var t = (e.textContent || "").replace(/ · вырез учтён/, "").replace(/ · (Dynamic Island|чёлка|вырез[^·]*|без выреза)$/, ""), n = t + " \xB7 " + Q[y.kind];
      e.textContent !== n && (e.textContent = n);
    }
  }
  var x = null, j = {};
  function Me(e) {
    var t = e.replace(/\s+/g, " ").trim().replace(/^\d{1,2}[.:]\d{2}\s+/, "");
    t = t.replace(/Л\/з\s*№\s*[\d-]+/gi, " ").replace(/ауд\s*\.?\s*[\d-]+/gi, " ").replace(/Преподаватель\s*[\d.]*\d/gi, " ").replace(/с\/зал|Спортгородок/gi, " ").replace(/[А-ЯЁ][а-яё-]+\s+[А-ЯЁ]\.\s?[А-ЯЁ]\.?/g, " ").replace(/(^|\s)т\.\s*\d+(?:\.\d+)?(?:\s*[-–]\s*\d+(?:\.\d+)?)?/g, " ").replace(/\s*(?:,\s*\d+)+/g, " ");
    for (var n = "", i = [[/(^|\s)Диф\.?\s?зач[её]т(?=[\s.,;]|$)/i, "\u0414\u0438\u0444. \u0437\u0430\u0447\u0451\u0442"], [/(^|\s)Лекция(?=[\s.,;]|$)/i, "\u041B\u0435\u043A\u0446\u0438\u044F"], [/(^|\s)Зач[её]т(?=[\s.,;]|$)/i, "\u0417\u0430\u0447\u0451\u0442"], [/(^|\s)Экзамен(?=[\s.,;]|$)/i, "\u042D\u043A\u0437\u0430\u043C\u0435\u043D"], [/(^|\s)[сc](?=[\s.,;]|$)/, "\u0421\u0435\u043C\u0438\u043D\u0430\u0440"], [/(^|\s)пр(?=[\s.,;]|$)/i, "\u041F\u0440\u0430\u043A\u0442\u0438\u043A\u0430"]], s = 0; s < i.length; s++) if (i[s][0].test(t)) {
      n = i[s][1], t = t.replace(i[s][0], " ");
      break;
    }
    return t = t.replace(/\s+/g, " ").replace(/^[\s.,;·-]+|[\s.,;·-]+$/g, ""), { title: t || e.split(`
`)[0], kind: n };
  }
  function ne(e) {
    return e = e.replace(/\s*\/\s*\d+\s*$/, "").replace(/\((?!факульт)[^)]*\)/g, " ").replace(/\s+/g, " ").trim(), /^информационный\s*\/?\s*(кураторский\s*)?час/i.test(e) ? "\u0418\u043D\u0444\u043E\u0440\u043C\u0430\u0446\u0438\u043E\u043D\u043D\u044B\u0439 \u0447\u0430\u0441" : /^физическая культура/i.test(e) ? "\u0424\u0438\u0437\u043A\u0443\u043B\u044C\u0442\u0443\u0440\u0430" : /^физкультура\s*\(факульт/i.test(e) ? "\u0424\u0438\u0437\u043A\u0443\u043B\u044C\u0442\u0443\u0440\u0430 (\u0444\u0430\u043A\u0443\u043B\u044C\u0442.)" : e;
  }
  function ie() {
    if (x) return x;
    var e = v("schedData");
    if (!e) return null;
    try {
      x = JSON.parse(e.textContent);
    } catch {
      return null;
    }
    return x.p = x.s.map(Me), Object.keys(x.t || {}).forEach(function(t) {
      var n = /(\d{1,2}):(\d{2})\D+(\d{1,2}):(\d{2})/.exec(x.t[t]);
      n && (j[t] = [+n[1] * 60 + +n[2], +n[3] * 60 + +n[4]]);
    }), x;
  }
  var re = { "\u0443\u0433\u043E\u043B\u043E\u0432\u043D\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 0, \u043A\u0440\u0438\u043C\u0438\u043D\u0430\u043B\u0438\u0441\u0442\u0438\u043A\u0430: 30, "\u043D\u0430\u043B\u043E\u0433\u043E\u0432\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 52, \u0444\u0438\u0437\u043A\u0443\u043B\u044C\u0442\u0443\u0440\u0430: 96, "\u0442\u0430\u043C\u043E\u0436\u0435\u043D\u043D\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 150, "\u0445\u043E\u0437\u044F\u0439\u0441\u0442\u0432\u0435\u043D\u043D\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 186, "\u0433\u0440\u0430\u0436\u0434\u0430\u043D\u0441\u043A\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 214, "\u0433\u0440\u0430\u0436\u0434\u0430\u043D\u0441\u043A\u0438\u0439 \u043F\u0440\u043E\u0446\u0435\u0441\u0441": 254, "\u0443\u0433\u043E\u043B\u043E\u0432\u043D\u044B\u0439 \u043F\u0440\u043E\u0446\u0435\u0441\u0441": 290, \u043A\u0440\u0438\u043C\u0438\u043D\u043E\u043B\u043E\u0433\u0438\u044F: 326 };
  function B(e) {
    return String(e || "").toLowerCase().replace(/\([^)]*\)/g, " ").replace(/ё/g, "\u0435").replace(/\s+/g, " ").trim();
  }
  function N(e) {
    var t = B(e), n;
    for (n in re) if (B(n) === t || t.indexOf(B(n)) === 0) return re[n];
    for (var i = 0, s = 0; s < t.length; s++) i = (i * 31 + t.charCodeAt(s)) % 360;
    return i;
  }
  function xe(e) {
    var t;
    return (t = /Л\/з\s*№\s*([\d-]+)/i.exec(e)) ? "\u041B/\u0437 " + t[1] : (t = /ауд\s*\.?\s*([\d-]+)/i.exec(e)) ? "\u0430\u0443\u0434. " + t[1] : /с\/зал/i.test(e) ? "\u0441\u043F\u043E\u0440\u0442\u0437\u0430\u043B" : /Спортгородок/i.test(e) ? "\u0441\u043F\u043E\u0440\u0442\u0433\u043E\u0440\u043E\u0434\u043E\u043A" : "";
  }
  function V(e) {
    return Math.floor(e / 60) + ":" + b(e % 60);
  }
  var G = {};
  function se(e) {
    if (G[e]) return G[e];
    var t = ie(), n = t && t.d[e] || [], i = [];
    return n.forEach(function(s) {
      var r = t.p[s[1]], o = j[s[0]];
      !r || !o || i.push({ n: s[0], s: o[0], e: o[1], title: ne(r.title), kind: r.kind, room: xe(t.s[s[1]]) });
    }), i.sort(function(s, r) {
      return s.s - r.s;
    }), t && (G[e] = i), i;
  }
  function Le(e) {
    for (var t = 1; t <= 21; t++) {
      var n = new Date(e.getFullYear(), e.getMonth(), e.getDate() + t), i = se(E(n));
      if (i.length) return { i: t, d: n, p: i[0] };
    }
    return null;
  }
  function we(e) {
    var t = se(E(e)), n = e.getHours() * 3600 + e.getMinutes() * 60 + e.getSeconds(), i = null, s = null, r;
    for (r = 0; r < t.length; r++) {
      var o = t[r];
      if (n >= o.s * 60 && n < o.e * 60) {
        i = o;
        break;
      }
    }
    if (!i) {
      for (r = 0; r < t.length; r++) if (t[r].s * 60 > n) {
        s = t[r];
        break;
      }
    }
    var a = { cur: i, nxt: s, sec: n, list: t, k: "free" };
    return i ? (a.k = "now", a.left = i.e * 60 - n, a.p = Math.max(0, Math.min(1, (n - i.s * 60) / ((i.e - i.s) * 60)))) : s ? (a.left = s.s * 60 - n, a.k = a.left <= 1200 ? "soon" : "wait") : t.length && (a.k = "done"), !i && !s && (a.nd = Le(e)), a;
  }
  var ae = { \u041B\u0435\u043A\u0446\u0438\u044F: "\u043B\u0435\u043A", \u0421\u0435\u043C\u0438\u043D\u0430\u0440: "\u0441\u0435\u043C", \u041F\u0440\u0430\u043A\u0442\u0438\u043A\u0430: "\u043F\u0440" }, _ = { k: "", v: null };
  function oe(e) {
    var t = E(e) + "|" + (e.getHours() * 60 + e.getMinutes());
    if (_.k === t && _.v) return _.v;
    var n = Ee(e);
    return _ = { k: t, v: n }, n;
  }
  function Ee(e) {
    var t = ie();
    if (!t) return { rows: [], rem: 0, by: {}, days: {}, today: 0 };
    var n = E(e), i = e.getHours() * 60 + e.getMinutes(), s = {}, r = 0, o = {}, a = {};
    Object.keys(t.d).forEach(function(c) {
      t.d[c].forEach(function(m) {
        var p = t.p[m[1]];
        if (!(!p || /зач[её]т|экзамен/i.test(p.kind))) {
          var d = c + "|" + m[0];
          if (!a[d]) {
            a[d] = 1;
            var l = ne(p.title);
            /^физкультура/i.test(l) && (l = "\u0424\u0438\u0437\u043A\u0443\u043B\u044C\u0442\u0443\u0440\u0430");
            var u = s[l] || (s[l] = { n: l, all: 0, left: 0, k: {}, ka: {} });
            u.all++;
            var f = ae[p.kind];
            if (f && (u.ka[f] = (u.ka[f] || 0) + 1), !(c < n)) {
              if (c === n) {
                var h = j[m[0]];
                if (h && i >= h[1]) return;
              }
              u.left++, r++, o[c] = (o[c] || 0) + 1;
              var k = ae[p.kind];
              k && (u.k[k] = (u.k[k] || 0) + 1);
            }
          }
        }
      });
    });
    var g = Object.keys(s).map(function(c) {
      return s[c];
    }).sort(function(c, m) {
      return (m.left > 0) - (c.left > 0) || m.left - c.left || c.n.localeCompare(m.n, "ru");
    });
    return { rows: g, rem: r, by: s, days: o, today: o[n] || 0 };
  }
  var W = "";
  function C() {
    var e = v("remMini");
    if (!e) {
      e = document.createElement("button"), e.type = "button", e.id = "remMini", e.setAttribute("aria-label", "\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C \u043F\u0430\u0440"), e.title = "\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C \u043F\u0430\u0440", e.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg><span class="rm-b">0</span>', document.body.appendChild(e);
      var t = document.createElement("div");
      t.id = "remPanel", t.className = "hidden", document.body.appendChild(t), e.addEventListener("click", function(d) {
        d.stopPropagation(), t.classList.remove("top"), t.classList.toggle("hidden"), e.setAttribute("aria-pressed", t.classList.contains("hidden") ? "false" : "true");
      }), document.addEventListener("pointerdown", function(d) {
        !t.classList.contains("hidden") && !t.contains(d.target) && !e.contains(d.target) && !(d.target.closest && d.target.closest("#dvPct")) && (t.classList.add("hidden"), e.setAttribute("aria-pressed", "false"));
      }, true);
    }
    var n = v("remCard");
    n && n.remove();
    var i = oe(/* @__PURE__ */ new Date()), s = E(/* @__PURE__ */ new Date()) + "|" + i.rem + "|" + Math.floor(((/* @__PURE__ */ new Date()).getHours() * 60 + (/* @__PURE__ */ new Date()).getMinutes()) / 10);
    if (s !== W) {
      W = s, e.querySelector(".rm-b").textContent = i.rem;
      var r = 0, o = 0;
      i.rows.forEach(function(d) {
        ["\u043B\u0435\u043A", "\u0441\u0435\u043C", "\u043F\u0440"].forEach(function(l) {
          var u = d.k[l] || 0;
          !u && !d.ka[l] || (o += u, r += Math.max(d.ka[l] || u, u));
        });
      });
      var a = r ? Math.round((r - o) / r * 100) : 100, g = document.getElementById("dvTotal");
      g && (g.innerHTML = "");
      var c = v("dvPct");
      if (!c) {
        var m = document.querySelector("#schedView .brand-wrap");
        m && (c = document.createElement("button"), c.type = "button", c.id = "dvPct", m.appendChild(c), c.addEventListener("click", function(d) {
          d.stopPropagation();
          var l = v("remPanel"), u = v("remMini");
          if (l) {
            var f = !l.classList.contains("hidden") && l.classList.contains("top");
            l.classList.add("top"), l.classList.toggle("hidden", f), u && u.setAttribute("aria-pressed", "false");
          }
        }));
      }
      c && (c.hidden = !r, c.title = "\u0414\u043E \u043A\u043E\u043D\u0446\u0430 \u043F\u0430\u0440: \u043F\u0440\u043E\u0439\u0434\u0435\u043D\u043E " + a + "%", c.setAttribute("aria-label", c.title), c.innerHTML = '<i style="--p:' + a + '"></i><span>' + a + "%</span>");
      var p = '<div class="rp-hero"><div class="rp-ring" style="--p:' + a + '"><b>' + a + '<small>%</small></b></div><div class="rp-ht"><div class="rp-t">До конца пар</div><div class="rp-s">осталось <b>' + o + '</b> пар</div></div></div>';
      var rpK = [["лек", "Лек"], ["сем", "Сем"], ["пр", "Пр"]], rpRows = i.rows.filter(function(f) { return f.left > 0; });
      p += '<div class="rp-tbl"><div class="rp-th"><span>осталось</span><span>Лек</span><span>Сем</span><span>Пр</span></div>';
      p += rpRows.length ? rpRows.map(function(f) {
        var al = 0, lf = 0, cells = rpK.map(function(d) {
          var h = f.k[d[0]] || 0, k = Math.max(f.ka[d[0]] || h, h);
          al += k, lf += h;
          return k ? '<span class="rp-c"><b>' + h + '</b></span>' : '<span class="rp-c rp-c0">–</span>';
        }).join("");
        return '<div class="rp-tr" style="--sh:' + N(f.n) + ';--d:' + (al ? Math.round((al - lf) / al * 100) : 0) + '"><span class="rp-name">' + D(f.n) + '</span>' + cells + '</div>';
      }).join("") : '<div class="rp-foot">Пар не осталось</div>';
      p += '</div><div class="rp-foot">Не считаются зачёты, экзамены и уже прошедшие сегодня пары.</div>', v("remPanel").innerHTML = p;
    }
  }
  var L = false, q = 0, X = "", $ = "", ce = true;
  function de(e) {
    var t = Math.max(1, Math.ceil(e / 60));
    return t >= 60 ? Math.floor(t / 60) + "\u0447" + (t % 60 ? b(t % 60) : "") : t + "\u043C";
  }
  function le(e) {
    e = Math.max(0, Math.ceil(e));
    var t = Math.floor(e / 3600), n = Math.floor(e % 3600 / 60), i = e % 60;
    return t > 0 ? t + " \u0447 " + b(n) + " \u043C\u0438\u043D" : n + ":" + b(i);
  }
  function Te(e) {
    return e.n + " \u043F\u0430\u0440\u0430 \xB7 " + V(e.s) + "\u2013" + V(e.e) + (e.kind ? " \xB7 " + e.kind.toLowerCase() : "") + (e.room ? " \xB7 " + e.room : "");
  }
  function Se() {
    if (!v("isl")) {
      var e = document.createElement("div");
      e.id = "isl", e.className = "s-idle", e.setAttribute("role", "button"), e.tabIndex = 0, e.setAttribute("aria-label", "\u0412\u0440\u0435\u043C\u044F \u0438 \u043F\u0430\u0440\u044B"), e.innerHTML = '<div class="isl-bar"><div class="isl-l"></div><div class="isl-gap"></div><div class="isl-r"></div></div><div class="isl-card"></div>', document.body.appendChild(e), e.addEventListener("click", function(t) {
        if (t.target.closest && t.target.closest("[data-go]")) {
          Pe();
          return;
        }
        ue();
      }), e.addEventListener("keydown", function(t) {
        t.key === "Enter" || t.key === " " ? (t.preventDefault(), ue()) : t.key === "Escape" && S();
      }), document.addEventListener("pointerdown", function(t) {
        L && !e.contains(t.target) && S();
      }, true);
    }
  }
  function U(e) {
    L = e;
    var t = v("isl");
    t && (t.classList.toggle("s-open", e), e && (X = ""), F(true));
  }
  function S() {
    clearTimeout(q), L && U(false);
  }
  function ue() {
    clearTimeout(q), U(!L);
  }
  function fe(e) {
    clearTimeout(q), L || U(true), q = setTimeout(S, e);
  }
  function Pe() {
    var e = v("diaryMini"), t = v("schedView"), n = v("app");
    n && !n.classList.contains("hidden") && e && t && t.classList.contains("hidden") && e.click(), S(), w(function() {
      scrollTo(0, 0);
    });
  }
  function Ce(e, t) {
    var n = '<div class="ic-top"><span class="ic-clock"></span><span class="ic-date"></span></div>', i = e.cur || e.nxt;
    if (i) {
      var s = N(i.title), r = t.by[i.title];
      n += '<div class="ic-lesson" style="--sh:' + s + '"><i class="ic-dot"></i><div class="ic-tx"><div class="ic-lab">' + (e.cur ? "\u0421\u0435\u0439\u0447\u0430\u0441 \u0438\u0434\u0451\u0442" : "\u0421\u043B\u0435\u0434\u0443\u044E\u0449\u0430\u044F \u043F\u0430\u0440\u0430") + '</div><div class="ic-title">' + D(i.title) + '</div><div class="ic-sub">' + D(Te(i)) + "</div></div></div>", e.cur && (n += '<div class="ic-bar" style="--sh:' + s + '"><i></i></div>'), n += '<div class="ic-foot"><span class="ic-cd"></span><span>' + (r ? "\u043F\u043E \u043F\u0440\u0435\u0434\u043C\u0435\u0442\u0443: " + r.left + " " + pe(r.left) : "") + "</span></div>";
    } else if (n += '<div class="ic-empty">' + (e.k === "done" ? "\u041D\u0430 \u0441\u0435\u0433\u043E\u0434\u043D\u044F \u043F\u0430\u0440\u044B \u0437\u0430\u043A\u043E\u043D\u0447\u0438\u043B\u0438\u0441\u044C" : "\u0421\u0435\u0433\u043E\u0434\u043D\u044F \u0437\u0430\u043D\u044F\u0442\u0438\u0439 \u043D\u0435\u0442") + "</div>", e.nd) {
      var o = e.nd.d, a = e.nd.i === 1 ? "\u0437\u0430\u0432\u0442\u0440\u0430" : O[o.getDay()] + ", " + o.getDate() + " " + R[o.getMonth()];
      n += '<div class="ic-sub" style="margin-top:4px">\u0414\u0430\u043B\u044C\u0448\u0435: ' + a + " \u0432 " + V(e.nd.p.s) + " \xB7 " + D(e.nd.p.title) + "</div>";
    }
    return n += '<div class="ic-foot ic-total"><span>\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C \u043F\u0430\u0440: <b>' + t.rem + '</b></span><button type="button" class="ic-go" data-go>\u0414\u043D\u0435\u0432\u043D\u0438\u043A \u203A</button></div>', n;
  }
  function Y(e, t) {
    e && e.textContent !== t && (e.textContent = t);
  }
  function F(e) {
    var t = v("isl");
    if (!(!t || !y || !y.hud)) {
      var n = /* @__PURE__ */ new Date(), i = we(n), s = b(n.getHours()) + ":" + b(n.getMinutes()), r = t.querySelector(".isl-l"), o = t.querySelector(".isl-r"), a = i.k === "now" || i.k === "soon", g = i.cur || i.nxt, c = g ? N(g.title) : 210;
      t.style.setProperty("--sh", c);
      var m, p;
      y.hud === "ios" ? (m = a ? '<span class="isl-n' + (i.k === "soon" ? " soon" : "") + '" style="--p:' + (i.p || 0).toFixed(3) + '"><b>' + g.n + "</b></span>" : "", p = a ? '<span class="isl-t' + (i.k === "soon" ? " soon" : "") + '">' + de(i.left) + "</span>" : "", t.classList.toggle("s-mini", a && !L)) : (m = '<span class="isl-clock">' + s + "</span>", p = a ? '<i class="isl-dot"></i><span class="isl-t' + (i.k === "soon" ? " soon" : "") + '">' + g.n + " \u043F \xB7 " + (i.k === "soon" ? "\u0447\u0435\u0440\u0435\u0437 " : "") + de(i.left) + "</span>" : '<span class="isl-t">' + O[n.getDay()] + ", " + n.getDate() + " " + R[n.getMonth()] + "</span>");
      var d = m + "|" + p;
      (t._sig !== d || e) && (t._sig = d, r.innerHTML = m, o.innerHTML = p);
      var l = i.k === "now" ? "now|" + i.cur.n + "|" + E(n) : "";
      if (l && $ && l !== $ && !L && fe(5e3), $ = l || (i.k === "now" ? $ : ""), !!L) {
        var u = oe(n), f = i.k + "|" + (g ? g.n + g.title : "") + "|" + u.rem + "|" + E(n), h = t.querySelector(".isl-card");
        (f !== X || e) && (X = f, h.innerHTML = Ce(i, u)), Y(h.querySelector(".ic-clock"), s), Y(h.querySelector(".ic-date"), O[n.getDay()] + ", " + n.getDate() + " " + R[n.getMonth()]);
        var k = h.querySelector(".ic-cd");
        k && Y(k, i.k === "now" ? "\u043E\u0441\u0442\u0430\u043B\u043E\u0441\u044C " + le(i.left) : "\u043D\u0430\u0447\u0430\u043B\u043E \u0447\u0435\u0440\u0435\u0437 " + le(i.left));
        var I = h.querySelector(".ic-bar i");
        if (I && (I.style.transform = "scaleX(" + (i.p || 0).toFixed(4) + ")"), y.hud === "ios") {
          var J = 39 + h.offsetHeight + "px";
          t._oh !== J && (t._oh = J, t.style.setProperty("--isl-oh", J));
        }
      }
    }
  }
  function ve() {
    M(), C(), setInterval(function() {
      document.hidden || F(false);
    }, 1e3), setInterval(function() {
      document.hidden || C();
    }, 3e4), [300, 1500].forEach(function(t) {
      setTimeout(function() {
        M(), A();
      }, t);
    }), [600, 2500, 6e3].forEach(function(t) {
      setTimeout(A, t);
    }), addEventListener("resize", function() {
      setTimeout(function() {
        M(), A();
      }, 60);
    }), addEventListener("orientationchange", function() {
      setTimeout(M, 350);
    }), document.addEventListener("fullscreenchange", function() {
      setTimeout(M, 250);
    }), document.addEventListener("visibilitychange", function() {
      document.hidden || (M(), C(), void 0);
    }), w(function() {
      matchMedia("(display-mode: fullscreen)").addEventListener("change", function() {
        setTimeout(M, 250);
      });
    }), ["diaryMini", "schedBtn"].forEach(function(t) {
      var n = v(t);
      n && n.addEventListener("click", function() {
        setTimeout(C, 80);
      });
    });
    var e = window._dvRefresh;
    typeof e == "function" && (window._dvRefresh = function() {
      var t = e.apply(this, arguments);
      return w(function() {
        W = "", C();
      }), t;
    }), document.addEventListener("keydown", function(t) {
      t.key === "Escape" && S();
    }), setTimeout(function() {
      y && y.hud && ce && (ce = false, fe(3800));
    }, v("hCap") ? 4600 : 1400);
  }
  function De() {
  }
  var z = navigator.userAgentData;
  z && z.getHighEntropyValues && z.getHighEntropyValues(["model"]).then(function(e) {
    e && e.model && (H = e.model, y && M());
  }).catch(function() {
  }), document.readyState === "loading" ? document.addEventListener("DOMContentLoaded", ve) : ve();
})();
