// ── jrnJs ──
(function() {
  "use strict";
  if (window.__jrn) return;
  window.__jrn = 1;
  var U = document.getElementById("user-view"), M = document.getElementById("mine"), R = document.documentElement;
  if (!U || !M) return;
  var CLR = { "\u041F\u041D": "#ff453a", "\u0411": "#0a84ff", "\u0426": "#14b8a6", "\u0423\u041F": "#ff9f0a", "\u0421\u0411": "#30d158", "\u041E\u041C": "#bf5af2", "\u041F\u0420": "#8e8e93", "\u041D": "#8e8e93" }, NM = { "\u041F\u041D": "\u043F\u0440\u043E\u0433\u0443\u043B", "\u0411": "\u0431\u043E\u043B\u0435\u0437\u043D\u044C", "\u0426": "\u0426\u041A\u0412\u0420", "\u0423\u041F": "\u043F\u043E \u0437\u0430\u044F\u0432\u043B\u0435\u043D\u0438\u044E", "\u0421\u0411": "\u0441\u0431\u043E\u0440\u044B", "\u041E\u041C": "\u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u0435", "\u041F\u0420": "\u0444\u0438\u0437\u0440\u0430", "\u041D": "\u043D\u0435 \u0431\u0443\u0434\u0435\u0442" }, K = "absence:jrmin";
  function ls(k, v) {
    try {
      if (v === void 0) return localStorage.getItem(k);
      localStorage.setItem(k, v);
    } catch (e2) {
    }
  }
  var C = document.createElement("div");
  C.className = "card";
  C.id = "jrCard";
  C.setAttribute("data-t", "mark me");
  if (ls(K) !== "0") C.classList.add("jr-min");
  U.insertBefore(C, document.getElementById("mark-card") || U.firstChild);
  var open = false;
  function e(s) {
    try {
      return esc(s);
    } catch (x) {
      return String(s).replace(/[&<>"]/g, function(c) {
        return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c];
      });
    }
  }
  function off() {
    C.classList.add("hidden");
    R.classList.remove("jr-on");
  }
  function tabOk() {
    try {
      return isHead && tab === "self" || tab === "mark" || tab === "me" || tab == null;
    } catch (x) {
      return true;
    }
  }
  function paint() {
    try {
      if (typeof me === "undefined" || !me || typeof db === "undefined" || typeof myName !== "function" || typeof stats !== "function") return off();
      var t = myName();
      if (!t) return off();
      var S = stats()[t];
      if (!S) return off();
      var by = S.by || {}, tot = S.tot || 0, pn = by["\u041F\u041D"] || 0, ok = Math.max(0, tot - pn);
      var parts = Object.keys(by).filter(function(c) {
        return c !== "\u041D" && c !== "\u041F\u0420" && by[c] > 0;
      }).sort(function(a, b) {
        return by[b] - by[a];
      });
      var rows = [];
      Object.keys(db.marks || {}).sort().reverse().forEach(function(d) {
        var m = getMark(d, t);
        if (m && hoursOf(m)) rows.push([d, m]);
      });
      var st = 0;
      try {
        st = calcStreak(t);
      } catch (x) {
      }
      var nm = t.split(" "), first = nm[1] || nm[0], h = (/* @__PURE__ */ new Date()).getHours();
      var hi = h < 5 ? "\u0414\u043E\u0431\u0440\u043E\u0439 \u043D\u043E\u0447\u0438" : h < 12 ? "\u0414\u043E\u0431\u0440\u043E\u0435 \u0443\u0442\u0440\u043E" : h < 18 ? "\u0414\u043E\u0431\u0440\u044B\u0439 \u0434\u0435\u043D\u044C" : "\u0414\u043E\u0431\u0440\u044B\u0439 \u0432\u0435\u0447\u0435\u0440";
      var bar = parts.length ? '<div class="jr-bar">' + parts.map(function(c) {
        return '<i style="flex:' + by[c] + ";background:" + (CLR[c] || "#8e8e93") + '"></i>';
      }).join("") + '</div><div class="jr-leg">' + parts.map(function(c) {
        return '<em style="--c:' + (CLR[c] || "#8e8e93") + '">' + (NM[c] || c) + " " + by[c] + "</em>";
      }).join("") + "</div>" : "";
      var shown = open ? rows : rows.slice(0, 2);
      var list = rows.length ? '<ul class="jr-list">' + shown.map(function(r) {
        var p = [];
        try {
          p = pairsOf(r[1]);
        } catch (x) {
        }
        var c = p.filter(function(z) {
          return z && z !== "+";
        })[0] || "";
        var d = "";
        try {
          d = descH(r[1], true);
        } catch (x) {
        }
        var f = "";
        try {
          f = fmt(r[0]);
        } catch (x) {
          f = r[0];
        }
        return '<li><i class="jr-dot" style="--c:' + (CLR[c] || "#8e8e93") + '"></i><span class="jr-d">' + e(f) + '</span><span class="jr-r">' + d + '</span><b class="jr-h">' + hoursOf(r[1]) + " \u0447</b></li>";
      }).join("") + "</ul>" + (rows.length > 2 ? '<button type="button" class="jr-more">' + (open ? "\u0421\u0432\u0435\u0440\u043D\u0443\u0442\u044C" : "\u0415\u0449\u0451 " + (rows.length - 2)) + "</button>" : '<div class="jr-pad"></div>') : '<div class="jr-empty">\u041F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432 \u043D\u0435\u0442 \u2014 \u0442\u0430\u043A \u0434\u0435\u0440\u0436\u0430\u0442\u044C \u{1F389}</div>';
      C.classList.toggle("jr-open", open);
      C.innerHTML = '<div class="jr-hero"><div class="jr-ava">' + e((first || "?").charAt(0).toUpperCase()) + '</div><div class="jr-who"><div class="jr-hi">' + hi + '</div><div class="jr-name">' + e(first) + "</div></div>" + (st > 0 ? '<span class="jr-fire" title="\u0414\u043D\u0435\u0439 \u043F\u043E\u0434\u0440\u044F\u0434 \u0431\u0435\u0437 \u043F\u0440\u043E\u0433\u0443\u043B\u043E\u0432">\u{1F525} ' + st + "</span>" : "") + '<button type="button" class="jr-min-btn" aria-label="\u0421\u0432\u0435\u0440\u043D\u0443\u0442\u044C \u0436\u0443\u0440\u043D\u0430\u043B">\u25B4</button></div><div class="jr-body"><div class="jr-stats"><div class="jr-st"><b>' + tot + '</b><span>\u0432\u0441\u0435\u0433\u043E \u0447</span></div><div class="jr-st' + (pn ? " bad" : "") + '"><b>' + pn + '</b><span>\u041F\u041D \u0447</span></div><div class="jr-st' + (ok ? "" : " ok") + '"><b>' + ok + "</b><span>\u0443\u0432\u0430\u0436\u0438\u0442. \u0447</span></div></div>" + bar + list + "</div>";
      C.classList.toggle("tabhide", !tabOk());
      C.classList.remove("hidden");
      R.classList.add("jr-on");
      var mc = document.getElementById("mineCard"), sa = document.getElementById("mineSA");
      if (mc) mc.classList.toggle("jr-gone", !sa || sa.classList.contains("hidden"));
    } catch (x) {
      try {
        off();
      } catch (y) {
      }
    }
  }
  C.addEventListener("click", function(ev) {
    var b = ev.target.closest && ev.target.closest("button");
    if (!b) return;
    if (b.classList.contains("jr-more")) {
      open = !open;
      paint();
    } else if (b.classList.contains("jr-min-btn")) {
      C.classList.toggle("jr-min");
      ls(K, C.classList.contains("jr-min") ? "1" : "0");
    }
  });
  try {
    new MutationObserver(paint).observe(M, { childList: true });
  } catch (x) {
  }
  setTimeout(paint, 0);
  setTimeout(paint, 1200);
})();
