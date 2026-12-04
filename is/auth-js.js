// ── authJs ──
(function() {
  "use strict";
  var c = function(n) {
    return document.getElementById(n);
  }, w = /^(вход|выход)(?!\s+всех)/i;
  function b(n) {
    var i = String(n).match(/устройство\s+\w+\s*·\s*(.*)$/);
    if (!i) return "";
    var t = i[1].trim();
    if (/Mozilla|Android|iPhone|Windows|Macintosh/.test(t)) {
      var e = t.match(/Android[^;]*;\s*([^;)]+?)(?:\s+Build|\))/);
      return e && e[1].trim() !== "K" ? e[1].trim() : /iPhone/.test(t) ? "iPhone" : /iPad/.test(t) ? "iPad" : /Android/.test(t) ? "Android" : /Windows|Macintosh/.test(t) ? "\u043A\u043E\u043C\u043F\u044C\u044E\u0442\u0435\u0440" : "";
    }
    return t;
  }
  function h(n) {
    var i = String(n).match(/устройство\s+(\w+)/);
    return i ? i[1] : "";
  }
  function l() {
    var n = {};
    return Object.keys(db.log || {}).forEach(function(i) {
      var t = db.log[i], e = String(t && t.a || "").trim();
      if (w.test(e)) {
        var u = t.w || t.n;
        if (u) {
          var r = norm(u);
          (n[r] = n[r] || { name: u, ev: [] }).ev.push({ t: t.t, kind: /^вход/i.test(e) ? "in" : "out", dev: b(e), id: h(e) });
        }
      }
    }), n;
  }
  function v(n) {
    var i = l()[norm(n)];
    if (!i) return null;
    var t = null;
    return i.ev.forEach(function(e) {
      (!t || e.t > t.t) && (t = e);
    }), t;
  }
  var y = window.logAct;
  window.logAct = function(n, i, t) {
    try {
      var e = String(n);
      if (/^вход\b/i.test(e)) {
        var u = v(t || i || me), r = h(e);
        if (u && u.kind === "in" && r && u.id === r) return;
        n = e.replace(/(устройство\s+\w+)\s*·\s*.*$/, "$1 \xB7 " + (window.__devModel || "?"));
      } else if (/^выход$/i.test(e)) {
        var s = v(t || i || me);
        if (s && s.kind === "out") return;
      }
    } catch {
    }
    return y.apply(this, arguments);
  };
  function m(n) {
    var i = new Date(n);
    return logDayLabel(n) + ", " + pad(i.getHours()) + ":" + pad(i.getMinutes());
  }
  function L() {
    var n = c("infoContent");
    if (!n) return;
    var i = l(), t = "", e = Object.keys(i).map(function(r) {
      var s = i[r];
      s.ev.sort(function(a, o) {
        return o.t - a.t;
      });
      var d = [];
      return s.ev.forEach(function(a) {
        var o = d[d.length - 1];
        o && o.kind === a.kind && o.dev === a.dev ? o.n++ : d.push({ t: a.t, kind: a.kind, dev: a.dev, n: 1 });
      }), s.h = d, s;
    }).sort(function(r, s) {
      return s.h[0].t - r.h[0].t;
    });
    if (!e.length) {
      n.innerHTML = '<p class="mute">\u0412\u0445\u043E\u0434\u043E\u0432 \u043F\u043E\u043A\u0430 \u043D\u0435\u0442.</p>';
      return;
    }
    n.innerHTML = '<div class="lg-bar"><input id="authQ" type="search" placeholder="\u041F\u043E\u0438\u0441\u043A: \u0438\u043C\u044F" autocomplete="off"></div><div id="authList"></div>';
    function u() {
      var r = t.toLowerCase(), s = "";
      e.forEach(function(d) {
        if (!(r && d.name.toLowerCase().indexOf(r) < 0)) {
          var a = d.h[0];
          s += '<details class="lg-auth"><summary><b>' + esc(d.name) + '</b><span class="' + (a.kind === "in" ? "lg-in" : "lg-out") + '">' + (a.kind === "in" ? "\u0432\u043E\u0448\u0451\u043B" : "\u0432\u044B\u0448\u0435\u043B") + '</span><span class="mute">' + esc(m(a.t)) + (a.dev ? " \xB7 " + esc(a.dev) : "") + '</span></summary><div class="lg-hist">' + d.h.slice(0, 20).map(function(o) {
            return "<div>" + (o.kind === "in" ? "\u0432\u043E\u0448\u0451\u043B" : "\u0432\u044B\u0448\u0435\u043B") + " \xB7 " + esc(m(o.t)) + (o.dev ? " \xB7 " + esc(o.dev) : "") + (o.n > 1 ? " \xD7" + o.n : "") + "</div>";
          }).join("") + "</div></details>";
        }
      }), c("authList").innerHTML = s || '<p class="mute">\u041D\u0438\u0447\u0435\u0433\u043E \u043D\u0435 \u043D\u0430\u0439\u0434\u0435\u043D\u043E.</p>';
    }
    u(), c("authQ").oninput = function(r) {
      t = r.target.value.trim(), u();
    };
  }
  var g = c("tabLog");
  if (g && !c("tabAuth")) {
    var f = document.createElement("button");
    f.type = "button", f.id = "tabAuth", f.textContent = "\u0412\u0445\u043E\u0434\u044B", g.insertAdjacentElement("afterend", f), f.onclick = function() {
      infoTab = "auth", renderInfoModal();
    };
  }
  var p = window.renderInfoModal;
  typeof p == "function" && (window.renderInfoModal = function() {
    try {
      (!isHead || isJourn()) && infoTab === "auth" && (infoTab = "new");
    } catch {
    }
    var n = p.apply(this, arguments), i = c("tabAuth");
    return i && (i.classList.toggle("hidden", c("tabLog").classList.contains("hidden")), i.classList.toggle("main", infoTab === "auth")), infoTab === "auth" && isHead && L(), n;
  }), window.__authLog = { events: l, last: v };
})();
