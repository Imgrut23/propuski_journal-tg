// ── saTblJs ──
(function() {
  "use strict";
  var a = function(e) {
    return document.getElementById(e);
  }, u = "absence:tblSnap", c = null;
  function o() {
    return typeof isSA == "function" ? isSA() : !!me && !isGuest && isHead && norm(me) === norm(SUPER_ADMIN);
  }
  function f(e) {
    window.hzToast && hzToast(e);
  }
  function i(e) {
    return JSON.parse(JSON.stringify(e || {}));
  }
  function l(e, t) {
    var n = a("saMsg");
    n && (n.textContent = e || "", n.style.color = t ? "var(--bad)" : "");
  }
  function m() {
    var e = 0, t = 0, n = {};
    return Object.keys(db.marks || {}).forEach(function(r) {
      var d = db.marks[r] || {}, s = Object.keys(d);
      s.length && (e++, t += s.length, s.forEach(function(S) {
        n[S] = 1;
      }));
    }), { days: e, recs: t, stu: Object.keys(n).length, base: Object.keys(db.base || {}).length };
  }
  function k() {
    try {
      return JSON.parse(localStorage.getItem(u) || "null");
    } catch {
      return null;
    }
  }
  function y(e) {
    try {
      return new Date(e).toLocaleString("ru-RU", { day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit" });
    } catch {
      return "";
    }
  }
  function v() {
    var e = a("saTbl");
    if (e) {
      var t = m();
      a("saTblInfo").textContent = t.recs ? "\u041E\u0442\u043C\u0435\u0442\u043E\u043A: " + t.recs + " \xB7 \u0434\u043D\u0435\u0439: " + t.days + " \xB7 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + t.stu + " \xB7 \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0445 \u0447\u0430\u0441\u043E\u0432: " + t.base : "\u0422\u0430\u0431\u043B\u0438\u0446\u0430 \u043F\u0443\u0441\u0442\u0430" + (t.base ? " \xB7 \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0445 \u0447\u0430\u0441\u043E\u0432: " + t.base : ""), a("saTblMarks").disabled = !t.recs, a("saTblAll").disabled = !(t.recs || t.base);
      var n = k(), r = a("saTblUndo");
      r.classList.toggle("hidden", !n), n && (r.textContent = "\u21B6 \u0412\u0435\u0440\u043D\u0443\u0442\u044C \u0442\u0430\u0431\u043B\u0438\u0446\u0443 (" + y(n.t) + ")");
    }
  }
  function b() {
    c = null, a("saTblCfm").classList.add("hidden"), a("saTblWord").value = "", a("saTblGo").disabled = true;
  }
  function h(e) {
    if (o()) {
      var t = m();
      c = e, a("saTblCfmTx").innerHTML = (e === "all" ? "\u0411\u0443\u0434\u0443\u0442 \u0443\u0434\u0430\u043B\u0435\u043D\u044B <b>\u0432\u0441\u0435 \u043E\u0442\u043C\u0435\u0442\u043A\u0438</b> (" + t.recs + ") \u0438 <b>\u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B</b> (" + t.base + ") \u0443 \u0432\u0441\u0435\u0439 \u0433\u0440\u0443\u043F\u043F\u044B." : "\u0411\u0443\u0434\u0443\u0442 \u0443\u0434\u0430\u043B\u0435\u043D\u044B <b>\u0432\u0441\u0435 \u043E\u0442\u043C\u0435\u0442\u043A\u0438</b> (" + t.recs + " \u0437\u0430 " + t.days + " \u0434\u043D.) \u0443 \u0432\u0441\u0435\u0439 \u0433\u0440\u0443\u043F\u043F\u044B. \u0421\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u043E\u0441\u0442\u0430\u043D\u0443\u0442\u0441\u044F.") + " \u041F\u043E\u0441\u043B\u0435\u0434\u043D\u0438\u0439 \u0441\u0431\u0440\u043E\u0441 \u043C\u043E\u0436\u043D\u043E \u0432\u0435\u0440\u043D\u0443\u0442\u044C \u043A\u043D\u043E\u043F\u043A\u043E\u0439 \xAB\u0412\u0435\u0440\u043D\u0443\u0442\u044C \u0442\u0430\u0431\u043B\u0438\u0446\u0443\xBB.", a("saTblCfm").classList.remove("hidden");
      var n = a("saTblWord");
      n.value = "", a("saTblGo").disabled = true;
      try {
        n.focus();
      } catch {
      }
    }
  }
  function p() {
    if (o()) try {
      var e = { exported: (/* @__PURE__ */ new Date()).toISOString(), group: typeof GROUP != "undefined" ? GROUP : "", marks: i(db.marks), base: i(db.base) }, t = new Blob([JSON.stringify(e, null, 1)], { type: "application/json" }), n = document.createElement("a");
      n.href = URL.createObjectURL(t), n.download = "propuski-backup-" + (/* @__PURE__ */ new Date()).toISOString().slice(0, 10) + ".json", document.body.appendChild(n), n.click(), setTimeout(function() {
        URL.revokeObjectURL(n.href), n.remove();
      }, 500), f("\u041A\u043E\u043F\u0438\u044F \u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u0430");
    } catch {
      l("\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u043A\u0430\u0447\u0430\u0442\u044C \u043A\u043E\u043F\u0438\u044E", 1);
    }
  }
  function T() {
    if (!(!o() || !c) && a("saTblWord").value.trim().toUpperCase() === "\u0421\u0411\u0420\u041E\u0421") {
      var e = c === "all", t = m();
      try {
        localStorage.setItem(u, JSON.stringify({ t: Date.now(), all: e, marks: i(db.marks), base: i(db.base) }));
      } catch {
        l("\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C \u0440\u0435\u0437\u0435\u0440\u0432\u043D\u0443\u044E \u043A\u043E\u043F\u0438\u044E \u2014 \u0441\u043D\u0430\u0447\u0430\u043B\u0430 \u043D\u0430\u0436\u043C\u0438 \xAB\u0421\u043A\u0430\u0447\u0430\u0442\u044C \u043A\u043E\u043F\u0438\u044E\xBB.", 1), b();
        return;
      }
      db.marks = {}, net("/marks", null), e && (db.base = {}, net("/base", null)), save(), logAct("\u0441\u0431\u0440\u043E\u0441\u0438\u043B \u0442\u0430\u0431\u043B\u0438\u0446\u0443 \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432" + (e ? " \u0432\u043C\u0435\u0441\u0442\u0435 \u0441\u043E \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u043C\u0438 \u0447\u0430\u0441\u0430\u043C\u0438" : "") + " (\u043E\u0442\u043C\u0435\u0442\u043E\u043A: " + t.recs + ", \u0434\u043D\u0435\u0439: " + t.days + ")"), b(), l((e ? "\u0422\u0430\u0431\u043B\u0438\u0446\u0430 \u0441\u0431\u0440\u043E\u0448\u0435\u043D\u0430 \u043F\u043E\u043B\u043D\u043E\u0441\u0442\u044C\u044E" : "\u041E\u0442\u043C\u0435\u0442\u043A\u0438 \u043E\u0447\u0438\u0449\u0435\u043D\u044B") + " \xB7 \u0443\u0434\u0430\u043B\u0435\u043D\u043E: " + t.recs), f("\u0422\u0430\u0431\u043B\u0438\u0446\u0430 \u0441\u0431\u0440\u043E\u0448\u0435\u043D\u0430"), render();
    }
  }
  function O() {
    var e = k();
    if (!(!e || !o()) && confirm("\u0412\u0435\u0440\u043D\u0443\u0442\u044C \u0442\u0430\u0431\u043B\u0438\u0446\u0443, \u043A\u0430\u043A \u043E\u043D\u0430 \u0431\u044B\u043B\u0430 " + y(e.t) + `?
\u041E\u0442\u043C\u0435\u0442\u043A\u0438, \u043A\u043E\u0442\u043E\u0440\u044B\u0435 \u043F\u043E\u044F\u0432\u0438\u043B\u0438\u0441\u044C \u043F\u043E\u0441\u043B\u0435 \u0441\u0431\u0440\u043E\u0441\u0430, \u0441\u043E\u0445\u0440\u0430\u043D\u044F\u0442\u0441\u044F.`)) {
      var t = 0;
      db.marks = db.marks || {}, Object.keys(e.marks || {}).forEach(function(r) {
        var d = e.marks[r] || {};
        db.marks[r] = db.marks[r] || {}, Object.keys(d).forEach(function(s) {
          db.marks[r][s] === void 0 && (db.marks[r][s] = d[s], t++);
        });
      }), Object.keys(db.marks).length && net("/marks", db.marks);
      var n = 0;
      e.all && (db.base = db.base || {}, Object.keys(e.base || {}).forEach(function(r) {
        db.base[r] === void 0 && (db.base[r] = e.base[r], n++);
      }), Object.keys(db.base).length && net("/base", db.base)), save();
      try {
        localStorage.removeItem(u);
      } catch {
      }
      logAct("\u0432\u0435\u0440\u043D\u0443\u043B \u0442\u0430\u0431\u043B\u0438\u0446\u0443 \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432 (\u043E\u0442\u043C\u0435\u0442\u043E\u043A: " + t + (e.all ? ", \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0445: " + n : "") + ")"), l("\u0412\u043E\u0437\u0432\u0440\u0430\u0449\u0435\u043D\u043E \u043E\u0442\u043C\u0435\u0442\u043E\u043A: " + t), f("\u0422\u0430\u0431\u043B\u0438\u0446\u0430 \u0432\u043E\u0437\u0432\u0440\u0430\u0449\u0435\u043D\u0430"), render();
    }
  }
  a("saTblMarks").onclick = function() {
    h("marks");
  }, a("saTblAll").onclick = function() {
    h("all");
  }, a("saTblCancel").onclick = b, a("saTblGo").onclick = T, a("saTblDl").onclick = p, a("saTblUndo").onclick = O, a("saTblWord").oninput = function() {
    a("saTblGo").disabled = this.value.trim().toUpperCase() !== "\u0421\u0411\u0420\u041E\u0421";
  };
  var g = window.renderSA;
  typeof g == "function" && (window.renderSA = function() {
    var e = g.apply(this, arguments);
    try {
      v(), o() || b();
    } catch {
    }
    return e;
  });
  try {
    v();
  } catch {
  }
})();
