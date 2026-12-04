// ── hrsJs ──
(function() {
  "use strict";
  var r = function(e) {
    return document.getElementById(e);
  }, u = ["\u0411", "\u0423\u041F", "\u041F\u041D", "\u0421\u0411", "\u041E\u041C", "\u0426", "\u041F\u0420"], I = { \u0411: "\u0431\u043E\u043B\u0435\u0437\u043D\u044C", \u0423\u041F: "\u043F\u043E \u0437\u0430\u044F\u0432\u043B\u0435\u043D\u0438\u044E", \u041F\u041D: "\u043F\u0440\u043E\u0433\u0443\u043B", \u0421\u0411: "\u0441\u0431\u043E\u0440\u044B", \u041E\u041C: "\u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u044F", \u0426: "\u0426\u041A\u0412\u0420", \u041F\u0420: "\u043F\u0440\u0438\u0441\u0443\u0442\u0441\u0442\u0432\u043E\u0432\u0430\u043B" }, a = "", l = false, d = null, H = "";
  if (typeof NAVS != "undefined" && !NAVS.head.some(function(e) {
    return e[0] === "hrs";
  })) {
    var W = NAVS.head.findIndex(function(e) {
      return e[0] === "self";
    });
    NAVS.head.splice(W < 0 ? NAVS.head.length : W, 0, ["hrs", "\u0427\u0430\u0441\u044B"]);
  }
  var h = r("hrsGrid");
  h.innerHTML = u.map(function(e) {
    return '<div class="' + (e === "\u041F\u041D" ? "pn" : "") + '"><label for="hrs_' + e + '"><b>' + e + "</b> " + I[e] + '</label><input id="hrs_' + e + '" type="number" inputmode="numeric" min="0" max="999" step="1" placeholder="0"></div>';
  }).join("");
  var O = 40, f = "\u041F\u041D", j = 0, v = 0, U = 0, p = -1, m = document.createElement("div");
  m.className = "hrs-types", m.innerHTML = u.map(function(e) {
    return '<button type="button" data-c="' + e + '" class="' + (e === "\u041F\u041D" ? "pn" : "") + '"><i></i><b>' + e + "</b><small>" + I[e] + "</small></button>";
  }).join("");
  var g = document.createElement("div");
  g.className = "hw-wrap", g.innerHTML = '<div class="hw" id="hrsWheel" aria-label="\u0427\u0430\u0441\u044B"></div><span class="hw-unit">\u0447</span>';
  var w = document.createElement("p");
  w.className = "hw-cap", w.id = "hrsCap", h.insertAdjacentElement("afterend", w), h.insertAdjacentElement("afterend", g), h.insertAdjacentElement("afterend", m);
  var E = document.createElement("div");
  E.className = "hw-man", E.innerHTML = '<input id="hrsManual" type="number" inputmode="numeric" min="0" max="999" step="1" placeholder="0" aria-label="\u0412\u043F\u0438\u0441\u0430\u0442\u044C \u0447\u0430\u0441\u044B"><span>\u0438\u043B\u0438 \u0432\u043F\u0438\u0448\u0438 \u0447\u0438\u0441\u043B\u043E \u0441\u0430\u043C</span>', g.insertAdjacentElement("afterend", E);
  var i = E.firstChild, c = r("hrsWheel");
  function b(e) {
    return r("hrs_" + (e || f));
  }
  function P(e) {
    if (e !== j) {
      j = e;
      for (var n = "", t = 0; t <= e; t++) n += "<div>" + t + "</div>";
      c.innerHTML = n, p = -1;
    }
  }
  function R(e) {
    if (e !== p) {
      var n = c.children;
      n[p] && n[p].classList.remove("sel"), n[e] && n[e].classList.add("sel"), p = e;
    }
  }
  function V() {
    Array.prototype.forEach.call(m.children, function(n) {
      var t = n.dataset.c, s = parseInt(b(t).value, 10) || 0;
      n.classList.toggle("on", t === f), n.firstChild.textContent = s || "";
    }), w.textContent = f + " \u2014 " + I[f] + (f === "\u041F\u0420" ? " (\u0432 \xAB\u0412\u0441\u0435\u0433\u043E\xBB \u043D\u0435 \u0432\u0445\u043E\u0434\u0438\u0442)" : "");
    var e = parseInt(b().value, 10) || 0;
    document.activeElement !== i && (i.value = e || "");
  }
  function N() {
    if (!v) {
      var e = parseInt(b().value, 10) || 0;
      P(Math.max(99, e + 20)), c.scrollTop = e * O, R(e);
    }
  }
  function _() {
    V(), N();
  }
  window.ResizeObserver && new ResizeObserver(function() {
    c.clientHeight && N();
  }).observe(c), m.addEventListener("click", function(e) {
    var n = e.target.closest("button[data-c]");
    n && (f = n.dataset.c, v = 0, _());
  }), i.addEventListener("focus", function() {
    try {
      i.select();
    } catch {
    }
  }), i.addEventListener("keydown", function(e) {
    e.key === "Enter" && (e.preventDefault(), i.blur());
  }), i.addEventListener("input", function() {
    var e = Math.max(0, Math.min(999, parseInt(i.value, 10) || 0));
    i.value !== "" && parseInt(i.value, 10) > 999 && (i.value = e);
    var n = b();
    n.value = e || "", n.dispatchEvent(new Event("input", { bubbles: true })), v = 0, N();
  }), c.addEventListener("scroll", function() {
    var e = Math.max(0, Math.min(j, Math.round(c.scrollTop / O)));
    v = 1, R(e), clearTimeout(U), U = setTimeout(function() {
      var n = b();
      if ((parseInt(n.value, 10) || 0) !== e) {
        if (n.value = e || "", navigator.vibrate) try {
          navigator.vibrate(4);
        } catch {
        }
        n.dispatchEvent(new Event("input", { bubbles: true }));
      }
      v = 0;
    }, 120);
  }, { passive: true });
  function L(e) {
    return String(e).replace(/[&<>"]/g, function(n) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[n];
    });
  }
  function $() {
    try {
      return !!me && isHead && !isGuest;
    } catch {
      return false;
    }
  }
  function T() {
    var e = {};
    return u.forEach(function(n) {
      var t = Math.max(0, Math.min(999, parseInt(r("hrs_" + n).value, 10) || 0));
      t && (e[n] = t);
    }), e;
  }
  function M(e) {
    var n = 0;
    for (var t in e) t !== "\u041F\u0420" && (n += e[t]);
    return n;
  }
  function C(e, n) {
    var t = r("hrsMsg");
    t.textContent = e || "", t.style.color = n ? "var(--bad)" : "";
  }
  function y(e) {
    a = e, l = false;
    var n = (db.hrs || {})[k(e)] || {};
    u.forEach(function(t) {
      r("hrs_" + t).value = n[t] || "";
    }), z();
  }
  function z() {
    r("hrsSum").textContent = M(T()), _();
    var e = a;
    if (!e) {
      r("hrsNow").textContent = "";
      return;
    }
    var n = stats()[e] || { tot: 0, by: {} };
    r("hrsNow").innerHTML = "\u0412 \u0436\u0443\u0440\u043D\u0430\u043B\u0435 \u0441\u0435\u0439\u0447\u0430\u0441: \u0432\u0441\u0435\u0433\u043E <b>" + n.tot + " \u0447</b>" + u.filter(function(t) {
      return n.by[t];
    }).map(function(t, s) {
      return " \xB7 " + t + " " + n.by[t];
    }).join("");
  }
  function B() {
    var e = db.hrs || {}, n = (db.students || []).filter(function(t) {
      return e[k(t)] && Object.keys(e[k(t)]).length;
    });
    r("hrsList").innerHTML = n.length ? n.map(function(t) {
      var s = e[k(t)];
      return '<button type="button" class="hl' + (t === a ? " on" : "") + '" data-n="' + L(t) + '"><span>' + L(t) + "</span><span>" + u.filter(function(o) {
        return s[o];
      }).map(function(o) {
        return o + " " + s[o];
      }).join(" \xB7 ") + "</span></button>";
    }).join("") : '<p class="mute" style="margin:4px 0">\u041F\u043E\u043A\u0430 \u043D\u0438\u0447\u0435\u0433\u043E \u043D\u0435 \u0432\u043D\u0435\u0441\u0435\u043D\u043E.</p>';
  }
  function F() {
    if (!(!$() || !r("hrsCard"))) {
      var e = (db.students || []).slice(), n = e.join("|");
      n !== H && (H = n, r("hrsWho").innerHTML = e.map(function(t) {
        return '<option value="' + L(t) + '">' + L(t) + "</option>";
      }).join("")), (!a || e.indexOf(a) < 0) && (a = "", e.length && y(e[0])), r("hrsWho").value = a, l ? z() : y(a), B();
    }
  }
  function A(e) {
    e !== a && (y(e), r("hrsWho").value = e, B(), C(""));
  }
  function S(e) {
    var n = db.students || [], t = n.indexOf(a);
    n.length && A(n[(t + e + n.length) % n.length]);
  }
  function D(e, n) {
    var t = k(e), s = (db.hrs || {})[t] || null;
    d = { n: e, old: s }, db.hrs = db.hrs || {};
    var o = Object.keys(n).length;
    o ? db.hrs[t] = n : delete db.hrs[t], save(), net("/hrs/" + encodeURIComponent(t), o ? n : null), logAct(o ? "\u0432\u043D\u0451\u0441 \u0447\u0430\u0441\u044B: " + u.filter(function(x) {
      return n[x];
    }).map(function(x) {
      return x + " " + n[x];
    }).join(", ") + " (\u0432\u0441\u0435\u0433\u043E " + M(n) + " \u0447)" : "\u043E\u0431\u043D\u0443\u043B\u0438\u043B \u0432\u043D\u0435\u0441\u0451\u043D\u043D\u044B\u0435 \u0447\u0430\u0441\u044B", e), l = false, r("hrsUndo").classList.remove("hidden"), render();
  }
  function G(e) {
    if (a) {
      var n = T();
      D(a, n), C("\u0421\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u043E: " + a + " \xB7 " + M(n) + " \u0447"), e && S(1);
    }
  }
  r("hrsWho").onchange = function() {
    l = false, A(r("hrsWho").value);
  }, r("hrsPrev").onclick = function() {
    S(-1);
  }, r("hrsNext").onclick = function() {
    S(1);
  }, r("hrsSave").onclick = function() {
    G(false);
  }, r("hrsSaveNext").onclick = function() {
    G(true);
  }, r("hrsClear").onclick = function() {
    a && confirm("\u041E\u0431\u043D\u0443\u043B\u0438\u0442\u044C \u0432\u043D\u0435\u0441\u0451\u043D\u043D\u044B\u0435 \u0447\u0430\u0441\u044B \u0443 \xAB" + a + "\xBB? \u041E\u0442\u043C\u0435\u0442\u043A\u0438 \u0438\u0437 \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u044F \u043E\u0441\u0442\u0430\u043D\u0443\u0442\u0441\u044F.") && (D(a, {}), y(a), C("\u0412\u043D\u0435\u0441\u0451\u043D\u043D\u043E\u0435 \u043E\u0431\u043D\u0443\u043B\u0435\u043D\u043E: " + a));
  }, r("hrsUndo").onclick = function() {
    if (d) {
      var e = d.n, n = d.old, t = k(e);
      n ? (db.hrs[t] = n, net("/hrs/" + encodeURIComponent(t), n)) : (delete db.hrs[t], net("/hrs/" + encodeURIComponent(t), null)), save(), logAct("\u0432\u0435\u0440\u043D\u0443\u043B \u043F\u0440\u0435\u0436\u043D\u0438\u0435 \u0432\u043D\u0435\u0441\u0451\u043D\u043D\u044B\u0435 \u0447\u0430\u0441\u044B", e), d = null, r("hrsUndo").classList.add("hidden"), l = false, e === a && y(e), C("\u0412\u043E\u0437\u0432\u0440\u0430\u0449\u0435\u043D\u043E: " + e), render();
    }
  }, h.addEventListener("input", function() {
    l = true, r("hrsSum").textContent = M(T()), V();
  }), r("hrsList").addEventListener("click", function(e) {
    var n = e.target.closest("button.hl");
    n && (l = false, A(n.dataset.n), r("hrsCard").scrollIntoView({ block: "start", behavior: "smooth" }));
  });
  var q = window.render;
  typeof q == "function" && (window.render = function() {
    var e = q.apply(this, arguments);
    try {
      F();
    } catch {
    }
    return e;
  });
})();
