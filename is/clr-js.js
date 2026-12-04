// ── clrJs ──
(function() {
  "use strict";
  var o = function(t) {
    return document.getElementById(t);
  }, d = function(t, n) {
    try {
      if (n === void 0) return localStorage.getItem(t);
      n === null ? localStorage.removeItem(t) : localStorage.setItem(t, n);
    } catch {
      return null;
    }
  }, f = "absence:lastClear";
  function b() {
    return !!me && !isGuest && isHead && norm(me) === norm(SUPER_ADMIN);
  }
  function m() {
    return { f: o("from").value, t: o("to").value };
  }
  function h(t, n) {
    return !(n.f && t < n.f || n.t && t > n.t);
  }
  function y(t) {
    return t ? t.slice(8) + "." + t.slice(5, 7) : "";
  }
  function i(t) {
    return t.f || t.t ? (t.f ? y(t.f) : "\u2026") + " \u2013 " + (t.t ? y(t.t) : "\u0441\u0435\u0433\u043E\u0434\u043D\u044F") : "\u0432\u0441\u0451 \u0432\u0440\u0435\u043C\u044F";
  }
  function w(t) {
    var n = db.students.filter(function(e) {
      return k(e) === t;
    })[0];
    return n || t;
  }
  function l(t, n) {
    var e = o("statClrMsg");
    e && (e.textContent = t || "", e.style.color = n ? "var(--bad)" : "");
  }
  function g() {
    try {
      return JSON.parse(d(f) || "null");
    } catch {
      return null;
    }
  }
  function v(t, n) {
    var e = { kind: t, r: n, marks: [], base: [], picks: [] };
    t === "abs" ? (Object.keys(db.marks).forEach(function(a) {
      if (h(a, n)) {
        var s = db.marks[a] || {};
        Object.keys(s).forEach(function(c) {
          var p = s[c];
          p && pairsOf(p).indexOf("\u041F\u041D") >= 0 && e.marks.push({ d: a, key: c, m: p });
        });
      }
    }), !n.f && !n.t && Object.keys(db.base || {}).forEach(function(a) {
      var s = db.base[a];
      s && (parseInt(s.pn) || 0) > 0 && e.base.push({ key: a, b: s });
    })) : Object.keys(db.picks || {}).forEach(function(a) {
      if (h(a.slice(0, 10), n)) {
        var s = db.picks[a] || {}, c = Object.keys(s).length;
        c && e.picks.push({ pk: a, o: s, c });
      }
    });
    var r = {};
    return e.marks.forEach(function(a) {
      r[a.key] = 1;
    }), e.base.forEach(function(a) {
      r[a.key] = 1;
    }), e.picks.forEach(function(a) {
      Object.keys(a.o).forEach(function(s) {
        r[s] = 1;
      });
    }), e.who = Object.keys(r).length, e.cnt = e.marks.length + e.base.length + e.picks.reduce(function(a, s) {
      return a + s.c;
    }, 0), e;
  }
  function O(t) {
    var n = { kind: t.kind, t: Date.now(), r: t.r, marks: [], base: [], picks: [] };
    if (t.marks.forEach(function(e) {
      n.marks.push({ d: e.d, key: e.key, m: JSON.parse(JSON.stringify(e.m)) });
      var r = pairsOf(e.m).map(function(c) {
        return c === "\u041F\u041D" ? "" : c;
      }), a = encodeURIComponent(e.key);
      if (r.every(function(c) {
        return !c;
      })) delete db.marks[e.d][e.key], Object.keys(db.marks[e.d]).length || delete db.marks[e.d], net("/marks/" + e.d + "/" + a, null);
      else {
        var s = Object.assign({}, e.m, { p: r, msg: "" });
        typeof s.c == "string" && delete s.c, db.marks[e.d][e.key] = s, net("/marks/" + e.d + "/" + a, s);
      }
    }), t.base.forEach(function(e) {
      n.base.push({ key: e.key, b: { tot: e.b.tot, pn: e.b.pn } });
      var r = { tot: Math.max(0, (parseInt(e.b.tot) || 0) - (parseInt(e.b.pn) || 0)), pn: 0 };
      db.base[e.key] = r, net("/base/" + encodeURIComponent(e.key), r);
    }), t.picks.forEach(function(e) {
      n.picks.push({ pk: e.pk, o: e.o }), delete db.picks[e.pk], net("/picks/" + e.pk, null);
    }), save(), !d(f, JSON.stringify(n))) try {
      localStorage.getItem(f);
    } catch {
    }
  }
  function C() {
    var t = g();
    if (t) {
      var n = 0;
      (t.marks || []).forEach(function(e) {
        db.marks[e.d] = db.marks[e.d] || {}, db.marks[e.d][e.key] = e.m, net("/marks/" + e.d + "/" + encodeURIComponent(e.key), e.m), n++;
      }), (t.base || []).forEach(function(e) {
        db.base[e.key] = e.b, net("/base/" + encodeURIComponent(e.key), e.b), n++;
      }), (t.picks || []).forEach(function(e) {
        db.picks = db.picks || {}, db.picks[e.pk] = e.o, net("/picks/" + e.pk, e.o), n += Object.keys(e.o).length;
      }), save(), d(f, null), logAct("\u0432\u0435\u0440\u043D\u0443\u043B \u043E\u0447\u0438\u0441\u0442\u043A\u0443 (" + (t.kind === "perf" ? "\u0432\u043E\u043F\u0440\u043E\u0441\u044B" : "\u041F\u041D") + ", \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + n + ")"), l("\u0412\u043E\u0437\u0432\u0440\u0430\u0449\u0435\u043D\u043E \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + n), render();
    }
  }
  function u() {
    var t = o("statClr");
    if (t) {
      var n = b();
      if (t.classList.toggle("hidden", !n), !!n) {
        var e = typeof statMode != "undefined" && statMode === "perf", r = m(), a = o("statClrBtn");
        a.textContent = (e ? "\u{1F9F9} \u041E\u0447\u0438\u0441\u0442\u0438\u0442\u044C \u043E\u0442\u043C\u0435\u0442\u043A\u0438 \u043D\u0430 \u0432\u043E\u043F\u0440\u043E\u0441\u044B" : "\u{1F9F9} \u041E\u0447\u0438\u0441\u0442\u0438\u0442\u044C \u041F\u041D") + " \xB7 " + i(r);
        var s = g(), c = o("statClrUndo");
        c.classList.toggle("hidden", !s), s && (c.textContent = "\u21B6 \u0412\u0435\u0440\u043D\u0443\u0442\u044C (" + (s.kind === "perf" ? "\u0432\u043E\u043F\u0440\u043E\u0441\u044B" : "\u041F\u041D") + ")");
      }
    }
  }
  function S() {
    if (b()) {
      var t = statMode === "perf", n = t ? "perf" : "abs", e = m(), r = v(n, e);
      if (!r.cnt) {
        l("\u0417\u0430 \u043F\u0435\u0440\u0438\u043E\u0434 \xAB" + i(e) + "\xBB \u043E\u0447\u0438\u0449\u0430\u0442\u044C \u043D\u0435\u0447\u0435\u0433\u043E.", 1);
        return;
      }
      var a = t ? "\u041E\u0447\u0438\u0441\u0442\u0438\u0442\u044C \u043E\u0442\u043C\u0435\u0442\u043A\u0438 \u043D\u0430 \u0432\u043E\u043F\u0440\u043E\u0441\u044B \u0437\u0430 \u043F\u0435\u0440\u0438\u043E\u0434 \xAB" + i(e) + `\xBB?
\u0411\u0443\u0434\u0435\u0442 \u0441\u043D\u044F\u0442\u043E \u0432\u044B\u0431\u043E\u0440\u043E\u0432: ` + r.picks.reduce(function(s, c) {
        return s + c.c;
      }, 0) + " \u0443 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + r.who + "." : "\u041E\u0447\u0438\u0441\u0442\u0438\u0442\u044C \u041F\u041D \u0437\u0430 \u043F\u0435\u0440\u0438\u043E\u0434 \xAB" + i(e) + `\xBB?
\u041E\u0442\u043C\u0435\u0442\u043E\u043A \u0441 \u041F\u041D: ` + r.marks.length + (r.base.length ? ", \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0445 \u041F\u041D \u0443 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + r.base.length : "") + " (\u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + r.who + `).
\u041F\u0430\u0440\u044B \u0441 \u041F\u041D \u0441\u0442\u0430\u043D\u0443\u0442 \xAB\u043D\u0430 \u043F\u0430\u0440\u0435\xBB, \u043E\u0441\u0442\u0430\u043B\u044C\u043D\u044B\u0435 \u043E\u0442\u043C\u0435\u0442\u043A\u0438 \u043D\u0435 \u0442\u0440\u043E\u043D\u0435\u043C.`;
      confirm(a + `

\u041F\u043E\u0441\u043B\u0435\u0434\u043D\u044E\u044E \u043E\u0447\u0438\u0441\u0442\u043A\u0443 \u043C\u043E\u0436\u043D\u043E \u0432\u0435\u0440\u043D\u0443\u0442\u044C \u043A\u043D\u043E\u043F\u043A\u043E\u0439 \xAB\u0412\u0435\u0440\u043D\u0443\u0442\u044C\xBB.`) && (O(r), logAct("\u043E\u0447\u0438\u0441\u0442\u0438\u043B " + (t ? "\u043E\u0442\u043C\u0435\u0442\u043A\u0438 \u043D\u0430 \u0432\u043E\u043F\u0440\u043E\u0441\u044B" : "\u041F\u041D") + " \u0437\u0430 \u043F\u0435\u0440\u0438\u043E\u0434 \xAB" + i(e) + "\xBB (\u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + r.cnt + ", \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + r.who + ")"), l("\u041E\u0447\u0438\u0449\u0435\u043D\u043E \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + r.cnt + " \xB7 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + r.who), render());
    }
  }
  o("statClrBtn").onclick = S, o("statClrUndo").onclick = function() {
    confirm("\u0412\u0435\u0440\u043D\u0443\u0442\u044C \u043F\u043E\u0441\u043B\u0435\u0434\u043D\u044E\u044E \u043E\u0447\u0438\u0441\u0442\u043A\u0443?") && C();
  }, ["from", "to"].forEach(function(t) {
    var n = o(t);
    n && n.addEventListener("change", u);
  }), document.addEventListener("click", function(t) {
    t.target.closest && t.target.closest("#stAbs,#stPerf,#rngPanel .presets") && setTimeout(u, 0);
  });
  var E = window.paintStatMode;
  typeof E == "function" && (window.paintStatMode = function() {
    var t = E.apply(this, arguments);
    try {
      u();
    } catch {
    }
    return t;
  }), window.__clrPlan = v;
  try {
    u();
  } catch {
  }
})();
