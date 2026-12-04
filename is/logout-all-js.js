// ── logoutAllJs ──
(function() {
  var c = function(t) {
    return document.getElementById(t);
  };
  function u() {
    try {
      return localStorage.getItem("absence:epoch");
    } catch {
      return null;
    }
  }
  function n(t) {
    try {
      localStorage.setItem("absence:epoch", String(t));
    } catch {
    }
  }
  function o() {
    return +(typeof db != "undefined" && db.cfg && db.cfg.epoch || 0);
  }
  var r = false, a = window.start;
  typeof a == "function" && (window.start = async function() {
    r = true;
    try {
      return await a.apply(this, arguments);
    } finally {
      try {
        n(o());
      } catch {
      }
      r = false;
    }
  });
  function i() {
    if (!(r || typeof me == "undefined" || !me || isGuest || !db || !db.cfg)) {
      var t = o(), e = u();
      if (e === null || e === "") {
        n(t);
        return;
      }
      if (t > +e) {
        n(t);
        try {
          rememberClear();
        } catch {
        }
        try {
          sessionStorage.clear();
        } catch {
        }
        location.reload();
      }
    }
  }
  setInterval(i, 3e3), setTimeout(i, 1500);
  var f = c("logoutAll");
  f && (f.onclick = function() {
    if (!(!isHead || isGuest || isTempHead || isJourn()) && confirm("Выйти всем \u0430\u043A\u043A\u0430\u0443\u043D\u0442\u0430\u043C? \u0412\u0441\u0435, \u043A\u0440\u043E\u043C\u0435 \u0432\u0430\u0441, \u0434\u043E\u043B\u0436\u043D\u044B \u0431\u0443\u0434\u0443\u0442 \u0432\u043E\u0439\u0442\u0438 \u0437\u0430\u043D\u043E\u0432\u043E.")) {
      var t = Date.now();
      db.cfg = db.cfg || {}, db.cfg.epoch = t, n(t), save(), Promise.resolve(net("/cfg/epoch", t)).then(function() {
        c("logoutAllMsg").textContent = "\u0413\u043E\u0442\u043E\u0432\u043E: \u043E\u0441\u0442\u0430\u043B\u044C\u043D\u044B\u0435 \u0432\u044B\u0439\u0434\u0443\u0442 \u043F\u0440\u0438 \u0441\u043B\u0435\u0434\u0443\u044E\u0449\u0435\u0439 \u043F\u0440\u043E\u0432\u0435\u0440\u043A\u0435 (\u0434\u043E \u043C\u0438\u043D\u0443\u0442\u044B) \u0438\u043B\u0438 \u043F\u0440\u0438 \u043E\u0442\u043A\u0440\u044B\u0442\u0438\u0438 \u0441\u0430\u0439\u0442\u0430.";
        try {
          logAct("\u0432\u044B\u0445\u043E\u0434 \u0432\u0441\u0435\u0445 \u0430\u043A\u043A\u0430\u0443\u043D\u0442\u043E\u0432");
        } catch {
        }
      });
    }
  });
})();
