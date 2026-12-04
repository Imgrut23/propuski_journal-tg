// ── svcHealthJs ──
(function() {
  "use strict";
  var d = function(n) {
    return document.getElementById(n);
  }, f = d("svcModal"), l = d("svcHealth");
  if (!f || !l) return;
  var u = 0, c = false;
  function i(n, t) {
    try {
      return n();
    } catch {
      return t;
    }
  }
  function h(n, t) {
    return Promise.race([n, new Promise(function(e, r) {
      setTimeout(function() {
        r(new Error("\u0442\u0430\u0439\u043C\u0430\u0443\u0442"));
      }, t);
    })]);
  }
  function b(n) {
    var t = Math.round((Date.now() - n) / 6e4);
    return t < 1 ? "\u0442\u043E\u043B\u044C\u043A\u043E \u0447\u0442\u043E" : t < 60 ? t + " \u043C\u0438\u043D \u043D\u0430\u0437\u0430\u0434" : t < 1440 ? Math.round(t / 60) + " \u0447 \u043D\u0430\u0437\u0430\u0434" : Math.round(t / 1440) + " \u0434\u043D \u043D\u0430\u0437\u0430\u0434";
  }
  var w = [["\u0411\u0430\u0437\u0430 \u0434\u0430\u043D\u043D\u044B\u0445", function() {
    var n = i(function() {
      return ROOT_URL() + "/registry.json";
    }, "");
    if (!n) return { s: "warn", d: "\u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442 \u043B\u043E\u043A\u0430\u043B\u044C\u043D\u043E, \u0431\u0435\u0437 \u0441\u0435\u0440\u0432\u0435\u0440\u0430" };
    var t = performance.now();
    return h(fetch(n, { cache: "no-store" }), 8e3).then(function(e) {
      var r = Math.round(performance.now() - t);
      if (!e.ok) return { s: "bad", d: "\u0441\u0435\u0440\u0432\u0435\u0440 \u043E\u0442\u0432\u0435\u0442\u0438\u043B " + e.status };
      var o = e.headers.get("Date"), a = o ? Math.abs(Date.now() - new Date(o).getTime()) : null;
      return window.__hzSkew = a, { s: r > 2500 ? "warn" : "ok", d: "\u043E\u0442\u0432\u0435\u0442 " + r + " \u043C\u0441" };
    }).catch(function(e) {
      return { s: "bad", d: "\u043D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 (" + e.message + ")" };
    });
  }], ["\u0412\u0445\u043E\u0434 \u0447\u0435\u0440\u0435\u0437 Telegram", function() {
    var n = i(function() {
      return TG_API;
    }, "");
    return n ? h(fetch(n, { mode: "no-cors", cache: "no-store" }), 8e3).then(function() {
      return { s: "ok", d: "\u0441\u0435\u0440\u0432\u0435\u0440 \u0432\u0445\u043E\u0434\u0430 \u0434\u043E\u0441\u0442\u0443\u043F\u0435\u043D" };
    }).catch(function(t) {
      return { s: "bad", d: "\u0441\u0435\u0440\u0432\u0435\u0440 \u0432\u0445\u043E\u0434\u0430 \u043D\u0435\u0434\u043E\u0441\u0442\u0443\u043F\u0435\u043D" };
    }) : { s: "warn", d: "\u0430\u0434\u0440\u0435\u0441 \u0432\u0445\u043E\u0434\u0430 \u043D\u0435 \u0437\u0430\u0434\u0430\u043D" };
  }], ["\u0412\u0440\u0435\u043C\u044F \u043D\u0430 \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0435", function() {
    var n = window.__hzSkew;
    return n == null ? { s: "ok", d: "\u0441\u0432\u0435\u0440\u0438\u0442\u044C \u043D\u0435\u043B\u044C\u0437\u044F, \u0441\u0435\u0440\u0432\u0435\u0440 \u0441\u043A\u0440\u044B\u0432\u0430\u0435\u0442 \u0432\u0440\u0435\u043C\u044F" } : n > 12e4 ? { s: "warn", d: "\u0441\u0434\u0432\u0438\u0433 " + Math.round(n / 6e4) + " \u043C\u0438\u043D \u2014 \u043E\u0442\u0441\u0447\u0451\u0442 \u0434\u043E \u043F\u0430\u0440\u044B \u0431\u0443\u0434\u0435\u0442 \u043D\u0435\u0442\u043E\u0447\u043D\u044B\u043C" } : { s: "ok", d: "\u0441\u043E\u0432\u043F\u0430\u0434\u0430\u0435\u0442 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C" };
  }], ["\u0421\u043F\u0438\u0441\u043E\u043A \u0433\u0440\u0443\u043F\u043F\u044B", function() {
    var n = i(function() {
      return db.students.length;
    }, 0);
    return n ? { s: "ok", d: n + " \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432" } : { s: "bad", d: "\u0441\u043F\u0438\u0441\u043E\u043A \u043F\u0443\u0441\u0442" };
  }], ["\u041E\u0442\u043C\u0435\u0442\u043A\u0438", function() {
    var n = i(function() {
      return Object.keys(db.marks);
    }, []);
    return n.length ? (n.sort(), { s: "ok", d: n.length + " \u0434\u043D., \u043F\u043E\u0441\u043B\u0435\u0434\u043D\u0438\u0439 \u2014 " + n[n.length - 1] }) : { s: "warn", d: "\u043E\u0442\u043C\u0435\u0442\u043E\u043A \u043F\u043E\u043A\u0430 \u043D\u0435\u0442" };
  }], ["\u0420\u0430\u0441\u043F\u0438\u0441\u0430\u043D\u0438\u0435", function() {
    var n = i(function() {
      return JSON.parse(d("schedData").textContent);
    }, null), t = n && n.d ? Object.keys(n.d).sort() : [];
    if (!t.length) return { s: "bad", d: "\u0434\u0430\u043D\u043D\u044B\u0435 \u0440\u0430\u0441\u043F\u0438\u0441\u0430\u043D\u0438\u044F \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0437\u0438\u043B\u0438\u0441\u044C" };
    var e = t.reduce(function(r, o) {
      return r + n.d[o].length;
    }, 0);
    return { s: "ok", d: e + " \u043F\u0430\u0440 \u0432 " + t.length + " \u0434\u043D\u044F\u0445, \u0434\u043E " + t[t.length - 1].split("-").reverse().join(".") };
  }], ["\u0417\u0430\u0447\u0451\u0442\u044B \u0438 \u044D\u043A\u0437\u0430\u043C\u0435\u043D\u044B", function() {
    var n = i(function() {
      return window.HZ_EXAMS[GROUP];
    }, []);
    if (!n.length) return { s: "warn", d: "\u0440\u0430\u0441\u043F\u0438\u0441\u0430\u043D\u0438\u0435 \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0436\u0435\u043D\u043E" };
    var t = (/* @__PURE__ */ new Date()).toISOString().slice(0, 10), e = n.filter(function(r) {
      return r[0] >= t;
    })[0];
    return { s: "ok", d: n.length + " \u0437\u0430\u043F\u0438\u0441\u0435\u0439" + (e ? ", \u0431\u043B\u0438\u0436\u0430\u0439\u0448\u0435\u0435 \u2014 " + e[3] + " (" + e[0].split("-").reverse().slice(0, 2).join(".") + ")" : ", \u0432\u0441\u0435 \u043F\u0440\u043E\u0448\u043B\u0438") };
  }], ["\u0412\u043E\u043F\u0440\u043E\u0441\u044B \u043A \u0441\u0435\u043C\u0438\u043D\u0430\u0440\u0430\u043C", function() {
    var n = i(function() {
      return Object.keys(QUESTIONS).length;
    }, 0);
    return n ? { s: "ok", d: n + " \u043F\u0440\u0435\u0434\u043C\u0435\u0442\u043E\u0432" } : { s: "bad", d: "\u0432\u043E\u043F\u0440\u043E\u0441\u044B \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0437\u0438\u043B\u0438\u0441\u044C" };
  }], ["\u0413\u043E\u043B\u043E\u0441\u043E\u0432\u0430\u043D\u0438\u0435 \u0437\u0430 \u0432\u043E\u043F\u0440\u043E\u0441\u044B", function() {
    var n = i(function() {
      return db.picks;
    }, null);
    if (!n) return { s: "ok", d: "\u043F\u043E\u043A\u0430 \u043D\u0438\u043A\u0442\u043E \u043D\u0435 \u0432\u044B\u0431\u0438\u0440\u0430\u043B" };
    var t = {}, e = 0;
    return Object.keys(n).forEach(function(r) {
      Object.keys(n[r]).forEach(function(o) {
        var a = n[r][o];
        if (a && a.i != null) {
          var s = r + "#" + a.i;
          t[s] = (t[s] || 0) + 1;
        }
      });
    }), Object.keys(t).forEach(function(r) {
      t[r] > 2 && e++;
    }), e ? { s: "warn", d: "\u043D\u0430 " + e + " \u0432\u043E\u043F\u0440\u043E\u0441\u043E\u0432 \u0437\u0430\u043F\u0438\u0441\u0430\u043D\u043E \u0431\u043E\u043B\u044C\u0448\u0435 2 \u0447\u0435\u043B\u043E\u0432\u0435\u043A" } : { s: "ok", d: "\u043B\u0438\u043C\u0438\u0442 2 \u0447\u0435\u043B\u043E\u0432\u0435\u043A\u0430 \u0441\u043E\u0431\u043B\u044E\u0434\u0430\u0435\u0442\u0441\u044F" };
  }], ["\u041F\u0430\u043C\u044F\u0442\u044C \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0430", function() {
    try {
      var n = "hz:probe", t = String(Date.now());
      localStorage.setItem(n, t);
      var e = localStorage.getItem(n) === t;
      return localStorage.removeItem(n), e ? { s: "ok", d: "\u0441\u043E\u0445\u0440\u0430\u043D\u044F\u0435\u0442\u0441\u044F" } : { s: "bad", d: "\u043D\u0435 \u0441\u043E\u0445\u0440\u0430\u043D\u044F\u0435\u0442" };
    } catch {
      return { s: "bad", d: "\u0437\u0430\u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u0430\u043D\u0430 (\u043F\u0440\u0438\u0432\u0430\u0442\u043D\u044B\u0439 \u0440\u0435\u0436\u0438\u043C?)" };
    }
  }], ["\u0412\u0435\u0440\u0441\u0438\u044F \u0441\u0430\u0439\u0442\u0430", function() {
    var n = window.APP_VER || "?";
    return location.protocol === "file:" ? { s: "ok", d: n + " \xB7 \u043F\u0440\u043E\u0432\u0435\u0440\u043A\u0430 \u0442\u043E\u043B\u044C\u043A\u043E \u043D\u0430 \u0441\u0430\u0439\u0442\u0435" } : h(fetch(location.pathname + "?_v=" + Date.now(), { cache: "no-store" }).then(function(t) {
      return t.text();
    }), 8e3).then(function(t) {
      var e = /APP_VER\s*=\s*"(\d[\d.]*)"/.exec(t);
      return e ? e[1] === n ? { s: "ok", d: n + " \xB7 \u0430\u043A\u0442\u0443\u0430\u043B\u044C\u043D\u0430\u044F" } : { s: "warn", d: n + ", \u043D\u0430 \u0441\u0435\u0440\u0432\u0435\u0440\u0435 " + e[1] + " \u2014 \u043E\u0431\u043D\u043E\u0432\u0438\u0442\u0441\u044F \u043F\u0440\u0438 \u043F\u0435\u0440\u0435\u0437\u0430\u043F\u0443\u0441\u043A\u0435" } : { s: "warn", d: n + " \xB7 \u043D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u0432\u0435\u0440\u0438\u0442\u044C" };
    }).catch(function() {
      return { s: "warn", d: n + " \xB7 \u043D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0434\u043B\u044F \u043F\u0440\u043E\u0432\u0435\u0440\u043A\u0438" };
    });
  }], ["\u0413\u0438\u0440\u043E\u0441\u043A\u043E\u043F", function() {
    return "DeviceOrientationEvent" in window ? window.isSecureContext ? typeof DeviceOrientationEvent.requestPermission == "function" ? { s: "ok", d: "iPhone: \u0440\u0430\u0437\u0440\u0435\u0448\u0435\u043D\u0438\u0435 \u0441\u043F\u0440\u043E\u0441\u0438\u0442 \u043F\u0440\u0438 \u043F\u0435\u0440\u0432\u043E\u043C \u043A\u0430\u0441\u0430\u043D\u0438\u0438" } : new Promise(function(n) {
      var t = false, e = function(r) {
        (r.gamma != null || r.beta != null) && (t = true);
      };
      addEventListener("deviceorientation", e), setTimeout(function() {
        removeEventListener("deviceorientation", e), n(t ? { s: "ok", d: "\u0434\u0430\u0442\u0447\u0438\u043A \u043E\u0442\u0432\u0435\u0447\u0430\u0435\u0442" } : { s: "warn", d: "\u0434\u0430\u0442\u0447\u0438\u043A \u043C\u043E\u043B\u0447\u0438\u0442 (\u043A\u043E\u043C\u043F\u044C\u044E\u0442\u0435\u0440 \u0438\u043B\u0438 \u043D\u0435\u0442 \u0434\u043E\u0441\u0442\u0443\u043F\u0430)" });
      }, 1200);
    }) : { s: "bad", d: "\u043D\u0443\u0436\u0435\u043D https" } : { s: "warn", d: "\u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u043E \u043D\u0435 \u043F\u043E\u0434\u0434\u0435\u0440\u0436\u0438\u0432\u0430\u0435\u0442" };
  }], ["\u0411\u0443\u0444\u0435\u0440 \u043E\u0431\u043C\u0435\u043D\u0430", function() {
    return navigator.clipboard && window.isSecureContext ? { s: "ok", d: "\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D\u0438\u0435 \u0432\u043E\u043F\u0440\u043E\u0441\u043E\u0432 \u0434\u043E\u0441\u0442\u0443\u043F\u043D\u043E" } : { s: "warn", d: "\u0442\u043E\u043B\u044C\u043A\u043E \u0437\u0430\u043F\u0430\u0441\u043D\u043E\u0439 \u0441\u043F\u043E\u0441\u043E\u0431 \u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D\u0438\u044F" };
  }], ["\u041F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435 \u043D\u0430 \u044D\u043A\u0440\u0430\u043D\u0435", function() {
    var n = matchMedia("(display-mode: standalone)").matches || navigator.standalone;
    return navigator.serviceWorker ? navigator.serviceWorker.getRegistrations().then(function(t) {
      return { s: "ok", d: (n ? "\u0443\u0441\u0442\u0430\u043D\u043E\u0432\u043B\u0435\u043D\u043E" : "\u0432 \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0435") + (t.length ? ", \u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442 \u043E\u0444\u043B\u0430\u0439\u043D" : "") };
    }).catch(function() {
      return { s: "ok", d: n ? "\u0443\u0441\u0442\u0430\u043D\u043E\u0432\u043B\u0435\u043D\u043E" : "\u0432 \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0435" };
    }) : { s: "ok", d: n ? "\u0443\u0441\u0442\u0430\u043D\u043E\u0432\u043B\u0435\u043D\u043E" : "\u0432 \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0435" };
  }]], g = { ok: "\u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442", warn: "\u0432\u043D\u0438\u043C\u0430\u043D\u0438\u0435", bad: "\u0441\u0431\u043E\u0439", wait: "\u043F\u0440\u043E\u0432\u0435\u0440\u044F\u044E" };
  function v(n, t) {
    var e = n.filter(function(s) {
      return s.s === "bad";
    }).length, r = n.filter(function(s) {
      return s.s === "warn";
    }).length, o = t ? e ? "bad" : r ? "warn" : "ok" : "wait", a = t ? e ? "\u0421\u0431\u043E\u0435\u0432: " + e + (r ? ", \u0437\u0430\u043C\u0435\u0447\u0430\u043D\u0438\u0439: " + r : "") : r ? "\u0417\u0430\u043C\u0435\u0447\u0430\u043D\u0438\u0439: " + r : "\u0412\u0441\u0451 \u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442" : "\u041F\u0440\u043E\u0432\u0435\u0440\u044F\u044E\u2026";
    l.innerHTML = '<details class="hz-h"' + (e || r ? " open" : "") + '><summary><span class="hz-p hz-' + o + '">' + a + '</span><span class="hz-t">\u0421\u043E\u0441\u0442\u043E\u044F\u043D\u0438\u0435 \u0441\u0435\u0440\u0432\u0438\u0441\u0430' + (u ? " \xB7 " + b(u) : "") + '</span></summary><div class="hz-l">' + n.map(function(s) {
      return '<div class="hz-r"><i class="hz-d hz-' + s.s + '"></i><div><b>' + s.n + "</b><small>" + (s.d || "") + '</small></div><span class="hz-p hz-' + s.s + '">' + g[s.s] + "</span></div>";
    }).join("") + '<button type="button" class="hz-re"' + (c ? " disabled" : "") + ">\u041F\u0440\u043E\u0432\u0435\u0440\u0438\u0442\u044C \u0437\u0430\u043D\u043E\u0432\u043E</button></div></details>";
  }
  function m() {
    if (!c) {
      c = true;
      var n = w.map(function(e) {
        return { n: e[0], s: "wait", d: "" };
      });
      v(n, false);
      var t = w.map(function(e, r) {
        var o;
        try {
          o = Promise.resolve(e[1]());
        } catch (a) {
          o = Promise.reject(a);
        }
        return o.catch(function(a) {
          return { s: "bad", d: "\u043E\u0448\u0438\u0431\u043A\u0430 \u043F\u0440\u043E\u0432\u0435\u0440\u043A\u0438: " + (a && a.message || a) };
        }).then(function(a) {
          n[r].s = a.s, n[r].d = a.d, v(n, false);
        });
      });
      Promise.all(t).then(function() {
        c = false, u = Date.now(), v(n, true);
      });
    }
  }
  l.addEventListener("click", function(n) {
    n.target.closest(".hz-re") && (n.preventDefault(), m());
  }), new MutationObserver(function() {
    !f.classList.contains("hidden") && Date.now() - u > 2e4 && m();
  }).observe(f, { attributes: true, attributeFilter: ["class"] });
})();
