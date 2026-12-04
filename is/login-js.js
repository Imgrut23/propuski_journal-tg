// ── loginJs ──
(function() {
  "use strict";
  var g = function(t) {
    return document.getElementById(t);
  }, l = function(t, e) {
    try {
      if (e === void 0) return localStorage.getItem(t);
      localStorage.setItem(t, e);
    } catch {
      return null;
    }
  };
  function b(t) {
    return !!t && norm(t) === norm(SUPER_ADMIN);
  }
  function d(t) {
    var e = db.cfg && db.cfg.tgId || {};
    return Object.keys(e).filter(function(n) {
      return e[n] === t;
    });
  }
  function h() {
    return false;
  }
  function k(t) {
    var e = window.__tgU;
    return !!(e && Date.now() - e.t < 12e4 && e.u && d(t).indexOf(String(e.u.id)) >= 0);
  }
  function A() {
    var t = navigator.userAgent || "";
    return /iPhone/.test(t) ? "iPhone" : /iPad/.test(t) ? "iPad" : /Android/.test(t) ? "Android" : /Windows/.test(t) ? "Windows" : /Mac/.test(t) ? "Mac" : "\u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u043E";
  }
  var p = window.onTgAuth;
  typeof p == "function" && (window.onTgAuth = function(t) {
    return window.__tgU = { u: t, t: Date.now() }, p.apply(this, arguments);
  });
  function M(t) {
    if (!(isGuest || !t)) {
      var e = "absence:loginRec";
      try {
        if (sessionStorage.getItem(e) === norm(t)) return;
        sessionStorage.setItem(e, norm(t));
      } catch {
      }
      try {
        var n = "absence:loginRecT:" + norm(t), r = +localStorage.getItem(n) || 0;
        if (Date.now() - r < 18e5) return;
        localStorage.setItem(n, String(Date.now()));
      } catch {
      }
      var i = Date.now(), o = window.__tgU && i - window.__tgU.t < 12e4 ? window.__tgU.u : null, f = d(t), v = (o && o.username || (typeof tgOf == "function" ? tgOf(t) : "") || "").replace(/^@/, ""), a = i + "_" + Math.random().toString(36).slice(2, 6), c = { t: i, w: t, n: "", a: "\u0432\u043E\u0448\u0451\u043B", m: o ? "tg" : "ses", tg: { id: o && o.id != null ? String(o.id) : f[0] || "", u: v, b: f.length > 0 }, d: A() };
      db.log[a] = c, save(), net("/log/" + a, c);
    }
  }
  var T = window.start;
  typeof T == "function" && (window.start = async function(t, e) {
    if (b(t) && h() && d(t).length) {
      if (k(t)) l("absence:saOK", "1");
      else if (l("absence:saOK") !== "1") {
        try {
          rememberClear();
        } catch {
        }
        me = null;
        try {
          show();
        } catch {
        }
        alert("\u0412\u0445\u043E\u0434 \u0434\u043B\u044F \u044D\u0442\u043E\u0433\u043E \u0430\u043A\u043A\u0430\u0443\u043D\u0442\u0430 \u0440\u0430\u0437\u0440\u0435\u0448\u0451\u043D \u0442\u043E\u043B\u044C\u043A\u043E \u0447\u0435\u0440\u0435\u0437 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D\u043D\u044B\u0439 Telegram.");
        return;
      }
    }
    var n = await T.apply(this, arguments);
    try {
      M(t);
    } catch {
    }
    return n;
  });
  function S() {
    return Object.values(db.log || {}).filter(function(t) {
      return /^вошёл/i.test(String(t.a || "").trim());
    }).sort(function(t, e) {
      return e.t - t.t;
    });
  }
  var m = "";
  function y() {
    var t = g("infoContent");
    if (t) {
      var e = S(), n = m.toLowerCase(), r = e.filter(function(a) {
        return !n || ((a.w || "") + " " + (a.tg && a.tg.u || "")).toLowerCase().indexOf(n) >= 0;
      }).slice(0, 300), i = new Set(Object.values(db.cfg && db.cfg.tgId || {})).size, o = "", f = "";
      r.length || (o = '<p class="mute">\u0412\u0445\u043E\u0434\u043E\u0432 \u043F\u043E\u043A\u0430 \u043D\u0435\u0442.</p>'), r.forEach(function(a) {
        var c = logDayLabel(a.t);
        c !== f && (f = c, o += '<div class="lg-day">' + esc(c) + "</div>");
        var u = new Date(a.t), s = a.tg || {}, w = s.u ? '<a href="https://t.me/' + esc(s.u) + '" target="_blank" rel="noopener">@' + esc(s.u) + "</a>" : s.id ? "id " + esc(s.id) : "", O = s.b ? "Telegram \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D" + (w ? " \xB7 " + w : "") : w ? "Telegram: " + w : "Telegram \u043D\u0435 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D";
        o += '<div class="lg-row"><span class="lg-t">' + ("0" + u.getHours()).slice(-2) + ":" + ("0" + u.getMinutes()).slice(-2) + '</span><div class="lg-b"><b>' + esc(a.w || "?") + "</b> \xB7 " + (a.m === "tg" ? "\u0447\u0435\u0440\u0435\u0437 Telegram" : "\u0441\u043E\u0445\u0440\u0430\u043D\u0451\u043D\u043D\u044B\u0439 \u0432\u0445\u043E\u0434") + '<br><span class="mute">' + O + (s.id && s.u ? " \xB7 id " + esc(s.id) : "") + (a.d ? " \xB7 " + esc(a.d) : "") + "</span></div></div>";
      }), t.innerHTML = '<p class="mute" style="margin:0 0 8px">Telegram \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D: <b>' + i + "/" + db.students.length + "</b> \xB7 \u0432\u0445\u043E\u0434\u043E\u0432 \u0432 \u0436\u0443\u0440\u043D\u0430\u043B\u0435: <b>" + e.length + '</b></p><div class="lg-bar"><input id="inQ" type="search" placeholder="\u041F\u043E\u0438\u0441\u043A: \u0438\u043C\u044F \u0438\u043B\u0438 @\u043D\u0438\u043A" autocomplete="off" value="' + esc(m) + '"></div><div id="inList">' + o + "</div>";
      var v = g("inQ");
      v.oninput = function(a) {
        m = a.target.value.trim();
        var c = v.selectionStart;
        y();
        var u = g("inQ");
        u.focus();
        try {
          u.setSelectionRange(c, c);
        } catch {
        }
      };
    }
  }
  function D() {
    var t = document.querySelector("#infoModal .tabs");
    if (!t) return null;
    var e = g("tabIn");
    return e || (e = document.createElement("button"), e.type = "button", e.id = "tabIn", e.textContent = "\u0412\u0445\u043E\u0434\u044B", e.onclick = function() {
      infoTab = "in", m = "", renderInfoModal();
    }, t.appendChild(e)), e;
  }
  var I = window.renderInfoModal;
  typeof I == "function" && (window.renderInfoModal = function() {
    var t = b(me) && !isGuest;
    !t && infoTab === "in" && (infoTab = "new"), I.apply(this, arguments);
    var e = D();
    e && (e.classList.toggle("hidden", !t), e.classList.toggle("main", t && infoTab === "in"), t && infoTab === "in" && y());
  });
  function L() {
    var t = g("saLock"), e = g("saLockInfo");
    if (t) {
      var n = h(), r = d(SUPER_ADMIN);
      t.textContent = n ? "\u{1F512} \u0412\u0445\u043E\u0434 \u0430\u0434\u043C\u0438\u043D\u0430 \u0442\u043E\u043B\u044C\u043A\u043E \u0447\u0435\u0440\u0435\u0437 \u043C\u043E\u0439 Telegram: \u0412\u041A\u041B" : "\u{1F513} \u0412\u0445\u043E\u0434 \u0430\u0434\u043C\u0438\u043D\u0430 \u0442\u043E\u043B\u044C\u043A\u043E \u0447\u0435\u0440\u0435\u0437 \u043C\u043E\u0439 Telegram: \u0432\u044B\u043A\u043B", t.className = n ? "danger" : "", e.textContent = r.length ? "\u041F\u0440\u0438\u0432\u044F\u0437\u0430\u043D Telegram id: " + r.join(", ") + (n ? ". \u0414\u0440\u0443\u0433\u0438\u0435 \u0441\u043F\u043E\u0441\u043E\u0431\u044B \u0432\u0445\u043E\u0434\u0430 (QR, \u0441\u043E\u0445\u0440\u0430\u043D\u0451\u043D\u043D\u0430\u044F \u0441\u0435\u0441\u0441\u0438\u044F \u043D\u0430 \u043D\u043E\u0432\u043E\u043C \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0435) \u0437\u0430\u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u0430\u043D\u044B." : ". \u0412\u043A\u043B\u044E\u0447\u0438, \u0447\u0442\u043E\u0431\u044B \u043F\u043E\u0434 \u0442\u0432\u043E\u0438\u043C \u0438\u043C\u0435\u043D\u0435\u043C \u043D\u0435\u043B\u044C\u0437\u044F \u0431\u044B\u043B\u043E \u0432\u043E\u0439\u0442\u0438 \u0438\u043D\u0430\u0447\u0435.") : "Telegram \u043D\u0435 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D \u043A \u0442\u0432\u043E\u0435\u043C\u0443 \u0438\u043C\u0435\u043D\u0438 \u2014 \u0441\u043D\u0430\u0447\u0430\u043B\u0430 \u0432\u043E\u0439\u0434\u0438 \u0447\u0435\u0440\u0435\u0437 Telegram, \u0438\u043D\u0430\u0447\u0435 \u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u043A\u0430 \u043D\u0435 \u0432\u043A\u043B\u044E\u0447\u0438\u0442\u0441\u044F.";
    }
  }
  document.addEventListener("click", function(t) {
    var e = t.target.closest && t.target.closest("#saLock");
    if (!(!e || !b(me))) {
      var n = d(SUPER_ADMIN), r = h();
      if (!r && !n.length) {
        window.hzToast && hzToast("\u0421\u043D\u0430\u0447\u0430\u043B\u0430 \u043F\u0440\u0438\u0432\u044F\u0436\u0438 Telegram");
        return;
      }
      var i = !r;
      db.cfg = db.cfg || {}, db.cfg.adminLock = i, l("absence:adminLock", i ? "1" : "0"), i && l("absence:saOK", "1"), save(), net("/cfg/adminLock", i), logAct(i ? "\u0432\u043A\u043B\u044E\u0447\u0438\u043B \u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u043A\u0443 \u0432\u0445\u043E\u0434\u0430 \u0430\u0434\u043C\u0438\u043D\u0430 (\u0442\u043E\u043B\u044C\u043A\u043E Telegram)" : "\u0432\u044B\u043A\u043B\u044E\u0447\u0438\u043B \u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u043A\u0443 \u0432\u0445\u043E\u0434\u0430 \u0430\u0434\u043C\u0438\u043D\u0430"), L();
    }
  });
  var _ = window.renderSA;
  typeof _ == "function" && (window.renderSA = function() {
    _.apply(this, arguments), L();
  }), setInterval(function() {
    if (!(!b(me) || isGuest || !db || !db.log)) {
      var t = parseInt(l("absence:loginSeen"), 10);
      if (!t) {
        l("absence:loginSeen", String(Date.now()));
        return;
      }
      var e = S().filter(function(i) {
        return i.t > t && norm(i.w || "") !== norm(me);
      }).sort(function(i, o) {
        return i.t - o.t;
      });
      if (e.length) {
        l("absence:loginSeen", String(e[e.length - 1].t));
        e = e.filter(function(i) {
          var g = i.tg || {};
          return g.u || g.b;
        });
        if (!e.length) return;
        var n = e[e.length - 1], r = n.tg || {};
        window.hzToast && hzToast("\u{1F514} " + n.w + " \u0432\u043E\u0448\u0451\u043B" + (r.u ? " \xB7 @" + r.u : r.b ? " \xB7 TG \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D" : " \xB7 TG \u043D\u0435 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D") + (e.length > 1 ? " (+\u0435\u0449\u0451 " + (e.length - 1) + ")" : ""));
      }
    }
  }, 5e3);
  try {
    renderSA && renderSA();
  } catch {
  }
})();
