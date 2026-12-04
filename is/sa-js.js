// ── saJs ──
(function() {
  "use strict";
  var a = function(e) {
    return document.getElementById(e);
  };
  function c() {
    return !!me && !isGuest && isHead && norm(me) === norm(SUPER_ADMIN);
  }
  function o(e, n) {
    var t = a("saMsg");
    t && (t.textContent = e || "", t.style.color = n ? "var(--bad)" : "");
  }
  function d() {
    return a("saStu").value;
  }
  function l() {
    var e = d(), n = a("saInfo");
    if (!e) {
      n.textContent = "";
      return;
    }
    var t = db.base[k(e)], r = stats()[e] || { tot: 0, by: {} };
    n.innerHTML = "\u0412\u0441\u0435\u0433\u043E: <b>" + r.tot + " \u0447</b> \xB7 \u041F\u041D: <b>" + (r.by.\u041F\u041D || 0) + " \u0447</b><br>\u0421\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B: " + (t ? "\u0432\u0441\u0435\u0433\u043E " + (parseInt(t.tot) || 0) + ", \u041F\u041D " + (parseInt(t.pn) || 0) : "\u043D\u0435 \u0432\u043D\u043E\u0441\u0438\u043B\u0438\u0441\u044C");
  }
  window.renderSA = function() {
    var e = a("saCard");
    if (e) {
      var n = c();
      if (e.classList.toggle("hidden", !n), !!n) {
        var t = a("saStu"), r = db.students.join("|");
        if (t.dataset.sig !== r) {
          var s = t.value;
          t.innerHTML = db.students.map(function(u) {
            return '<option value="' + esc(u) + '">' + esc(u) + "</option>";
          }).join(""), t.dataset.sig = r, s && db.students.indexOf(s) >= 0 && (t.value = s);
        }
        l();
      }
    }
  };
  function v(e) {
    if (c()) {
      var n = d(), t = parseInt(a("saH").value, 10);
      if (!n) {
        o("\u0412\u044B\u0431\u0435\u0440\u0438 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430", 1);
        return;
      }
      if (!(t > 0)) {
        o("\u0423\u043A\u0430\u0436\u0438 \u0447\u0430\u0441\u044B (\u0431\u043E\u043B\u044C\u0448\u0435 0)", 1);
        return;
      }
      var r = k(n), s = db.base[r] || { tot: 0, pn: 0 }, u = parseInt(s.pn) || 0, g = parseInt(s.tot) || 0, i = e > 0 ? t : -Math.min(t, u);
      if (i === 0) {
        o("\u0423 " + n + " \u043D\u0435\u0442 \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0445 \u041F\u041D, \u043A\u043E\u0442\u043E\u0440\u044B\u0435 \u043C\u043E\u0436\u043D\u043E \u0443\u0431\u0440\u0430\u0442\u044C", 1);
        return;
      }
      var f = u + i, b = Math.max(0, g + i);
      db.base[r] = { tot: b, pn: f }, save(), net("/base/" + encodeURIComponent(r), { tot: b, pn: f }), logAct((i > 0 ? "\u0434\u043E\u0431\u0430\u0432\u0438\u043B " : "\u0443\u0431\u0440\u0430\u043B ") + Math.abs(i) + " \u0447 \u041F\u041D (\u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435: \u0432\u0441\u0435\u0433\u043E " + b + ", \u041F\u041D " + f + ")", n), o((i > 0 ? "\u0414\u043E\u0431\u0430\u0432\u043B\u0435\u043D\u043E " : "\u0423\u0431\u0440\u0430\u043D\u043E ") + Math.abs(i) + " \u0447 \u041F\u041D \xB7 " + n), render();
    }
  }
  function m() {
    if (c()) {
      var e = d();
      if (!e) {
        o("\u0412\u044B\u0431\u0435\u0440\u0438 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430", 1);
        return;
      }
      var n = k(e);
      if (!db.base[n]) {
        o(e + ": \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u043D\u0435 \u0432\u043D\u043E\u0441\u0438\u043B\u0438\u0441\u044C", 1);
        return;
      }
      confirm("\u0421\u0431\u0440\u043E\u0441\u0438\u0442\u044C \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u0443 \xAB" + e + "\xBB?") && (delete db.base[n], save(), net("/base/" + encodeURIComponent(n), null), logAct("\u0441\u0431\u0440\u043E\u0441\u0438\u043B \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B", e), o("\u0421\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u0441\u0431\u0440\u043E\u0448\u0435\u043D\u044B \xB7 " + e), render());
    }
  }
  function p() {
    if (c()) {
      var e = d();
      if (!e) {
        o("\u0412\u044B\u0431\u0435\u0440\u0438 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430", 1);
        return;
      }
      var n = k(e), t = 0;
      confirm("\u0421\u0431\u0440\u043E\u0441\u0438\u0442\u044C \u0412\u0421\u0415 \u0447\u0430\u0441\u044B \u0443 \xAB" + e + "\xBB? \u0411\u0443\u0434\u0443\u0442 \u0443\u0434\u0430\u043B\u0435\u043D\u044B \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u0438 \u0432\u0441\u0435 \u0435\u0433\u043E \u043E\u0442\u043C\u0435\u0442\u043A\u0438. \u042D\u0442\u043E \u043D\u0435\u043B\u044C\u0437\u044F \u043E\u0442\u043C\u0435\u043D\u0438\u0442\u044C.") && (Object.keys(db.marks).forEach(function(r) {
        var s = db.marks[r];
        s && s[n] !== void 0 && (delete s[n], t++, Object.keys(s).length || delete db.marks[r], net("/marks/" + r + "/" + encodeURIComponent(n), null));
      }), delete db.base[n], net("/base/" + encodeURIComponent(n), null), save(), logAct("\u0441\u0431\u0440\u043E\u0441\u0438\u043B \u0412\u0421\u0415 \u0447\u0430\u0441\u044B (\u043E\u0442\u043C\u0435\u0442\u043E\u043A \u0443\u0434\u0430\u043B\u0435\u043D\u043E: " + t + ")", e), o("\u0412\u0441\u0435 \u0447\u0430\u0441\u044B \u0441\u0431\u0440\u043E\u0448\u0435\u043D\u044B \xB7 " + e + " (\u043E\u0442\u043C\u0435\u0442\u043E\u043A: " + t + ")"), render());
    }
  }
  a("saAdd").onclick = function() {
    v(1);
  }, a("saSub").onclick = function() {
    v(-1);
  }, a("saResetBase").onclick = m, a("saResetAll").onclick = p, a("saStu").onchange = function() {
    o(""), l();
  };
  try {
    renderSA();
  } catch {
  }
})();
