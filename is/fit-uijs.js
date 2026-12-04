// ── fitUIJs ──
(function() {
  "use strict";
  var n = document.documentElement, l = function(e) {
    return document.getElementById(e);
  }, y = false, h = false;
  function w() {
    try {
      if (isHead && !n.classList.contains("sched") && !n.classList.contains("diary") && !n.classList.contains("guest")) return tab;
    } catch {
    }
    return "";
  }
  function x() {
    var e = l("head");
    e && [].forEach.call(e.children, function(t) {
      t.querySelector && t.querySelector(".datebar") && t.classList.add("ft-date"), t.querySelector && t.querySelector("#tbl") && t.classList.add("ft-marks"), t.querySelector && t.querySelector("#unm") && t.classList.add("ft-unm"), t.querySelector && t.querySelector("#stat") && t.classList.add("ft-stat");
    });
  }
  function S() {
    [].forEach.call(document.querySelectorAll("#tbl tr[data-k] .pr"), function(e) {
      if (!e.dataset.u) {
        var t = e.querySelectorAll(".pc");
        if (!(t.length < 2)) {
          var r = [].map.call(t, function(a) {
            return a.textContent.replace(/^\s*\d/, "").trim();
          });
          if (r[0] && r[0] !== "\u2713" && r.every(function(a) {
            return a === r[0];
          })) {
            for (var u = t.length - 1; u > 0; u--) t[u].remove();
            var o = t[0].querySelector("i");
            o && o.remove(), t[0].title = "\u0412\u0435\u0441\u044C \u0434\u0435\u043D\u044C \u2014 " + r[0];
          }
          e.dataset.u = "1";
        }
      }
    });
  }
  function q() {
    [].forEach.call(document.querySelectorAll("#tbl .ed"), function(e) {
      var t = e.querySelectorAll("button");
      [].forEach.call(t, function(r, u) {
        var o = r.classList.contains("hist-btn") ? "hist" : u === 0 ? /готов/i.test(r.textContent) ? "ok" : "edit" : "del";
        r.dataset.ic !== o && (r.dataset.ic = o);
        var a = { edit: "\u0418\u0437\u043C\u0435\u043D\u0438\u0442\u044C", ok: "\u0413\u043E\u0442\u043E\u0432\u043E", hist: "\u0418\u0441\u0442\u043E\u0440\u0438\u044F", del: "\u0421\u043D\u044F\u0442\u044C \u043E\u0442\u043C\u0435\u0442\u043A\u0443" }[o];
        r.getAttribute("aria-label") !== a && r.setAttribute("aria-label", a);
      });
    });
  }
  function A() {
    var e = l("unm");
    if (e) {
      [].forEach.call(document.querySelectorAll("#unmL select"), function(c) {
        var d = c.options[0];
        d && d.textContent !== "+" && (d.textContent = "+");
      });
      var t = l("unmL");
      if (t) {
        var r = t.closest(".ft-unm") || t.parentElement, u = r.getBoundingClientRect(), o = getComputedStyle(r);
        t.style.maxHeight = "none";
        var a = Math.floor(u.bottom - (parseFloat(o.paddingBottom) || 0) - t.getBoundingClientRect().top);
        a = Math.max(60, a), t.style.maxHeight = a + "px";
        var f = t.children.length, M = 3, s = 2, m = 34;
        if (f && a > 40) {
          for (s = 2; s <= 4; s++) {
            var k = Math.ceil(f / s);
            if (m = Math.floor((a + M) / k) - M, m >= 28 || s === 4) break;
          }
          m = Math.max(24, Math.min(34, m));
        }
        t.style.setProperty("--ucols", s), t.style.setProperty("--urow", m + "px"), t.classList.toggle("dense", s > 2), t.classList.toggle("dense4", s >= 4), [].forEach.call(t.querySelectorAll(".urow>span"), function(c) {
          c.dataset.full || (c.dataset.full = c.textContent);
          var d = c.dataset.full, v = d.trim().split(/\s+/), L = d;
          c.textContent !== L && (c.textContent = L);
        });
      }
    }
  }
  function E() {
    var e = l("stat"), t = l("bnav");
    if (!(!e || !t)) {
      var r = e.querySelectorAll(".srow").length;
      if (!r) {
        e.style.removeProperty("max-height");
        return;
      }
      var u = e.getBoundingClientRect().top, o = t.getBoundingClientRect().top - 10, a = Math.max(120, o - u - 8), f = Math.floor((a - 24 - r * 1) / r);
      f = Math.max(17, Math.min(34, f)), n.style.setProperty("--srow", f + "px");
    }
  }
  function b() {
    var e = 62;
    ["bulkMini", "calMini", "remMini"].forEach(function(t) {
      var r = l(t);
      if (r) {
        if (0) {
          return;
        }
        if (getComputedStyle(r).display === "none" || r.classList.contains("bk-hide") || r.classList.contains("cal-hide")) {
          r.style.removeProperty("bottom");
          return;
        }
        r.style.setProperty("bottom", "calc(" + e + "px + env(safe-area-inset-bottom,0px))", "important"), e += 38;
      }
    });
  }
  function P() {
    ["bulkMini", "calMini", "remMini"].forEach(function(e) {
      var t = l(e);
      t && t.style.removeProperty("bottom");
    });
  }
  function C() {
    if (!y) {
      y = true;
      try {
        var e = w(), t = "";
        if (t ? n.getAttribute("data-ft") !== t && n.setAttribute("data-ft", t) : n.hasAttribute("data-ft") && n.removeAttribute("data-ft"), !t) {
          b();
          return;
        }
        x(), b(), t === "today" && (S(), q(), A()), t === "stats" && E();
      } catch {
      } finally {
        y = false;
      }
    }
  }
  function i() {
    h || (h = true, requestAnimationFrame(function() {
      h = false, C();
    }));
  }
  var g = window.applyTab;
  typeof g == "function" && (window.applyTab = function() {
    var e = g.apply(this, arguments);
    return i(), e;
  });
  var p = l("head");
  p && window.MutationObserver && new MutationObserver(i).observe(p, { childList: true, subtree: true }), ["resize", "orientationchange"].forEach(function(e) {
    addEventListener(e, i);
  }), window.visualViewport && visualViewport.addEventListener("resize", i), document.addEventListener("click", function(e) {
    if (n.getAttribute("data-ft") === "today") {
      var t = e.target.closest && e.target.closest("#unm>summary");
      t && (e.preventDefault(), e.stopPropagation());
    } else n.getAttribute("data-ft") === "stats" && e.target.closest && e.target.closest("#statMode,#rngPanel,.statbar") && setTimeout(i, 60);
  }, true), document.addEventListener("change", function() {
    setTimeout(i, 60);
  }, true), new MutationObserver(i).observe(n, { attributes: true, attributeFilter: ["class"] }), ["bulkMini", "calMini", "remMini"].forEach(function(e) {
    var t = l(e);
    t && new MutationObserver(i).observe(t, { attributes: true, attributeFilter: ["class"] });
  }), i(), setTimeout(i, 400), setTimeout(i, 1500);
})();
