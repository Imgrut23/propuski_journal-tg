// ── pubJournalJs ──
(function() {
  "use strict";
  function el(i) {
    return document.getElementById(i);
  }
  try {
    if (NAVS && NAVS.guest && !NAVS.guest.some(function(x) {
      return x[0] === "stats";
    })) NAVS.guest.splice(1, 0, ["stats", "\u0416\u0443\u0440\u043D\u0430\u043B"]);
  } catch (e) {
  }
  var A = window.applyTab;
  if (typeof A === "function") window.applyTab = function() {
    var r = A.apply(this, arguments);
    try {
      if (isGuest) {
        var st = tab === "stats";
        el("head").classList.toggle("hidden", !st);
        el("user-view").classList.toggle("hidden", st);
      }
    } catch (e) {
    }
    return r;
  };
  function paint() {
    try {
      if (isGuest && tab === "stats") {
        window.__pubStat = 1;
        renderHead();
      }
    } catch (e) {
      console.error(e);
    }
  }
  var R = window.render;
  if (typeof R === "function") window.render = function() {
    var r = R.apply(this, arguments);
    paint();
    return r;
  };
  var G = window.goTab;
  if (typeof G === "function") window.goTab = function() {
    var r = G.apply(this, arguments);
    paint();
    return r;
  };
  function openJournal() {
    return Promise.resolve(startGuest()).then(function() {
      try {
        goTab("stats");
      } catch (e) {
      }
    });
  }
  var b = el("guestBtn");
  if (b) {
    b.onclick = openJournal;
    b.textContent = "\u{1F441} \u041E\u0442\u043A\u0440\u044B\u0442\u044C \u0436\u0443\u0440\u043D\u0430\u043B \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432 (\u0442\u043E\u043B\u044C\u043A\u043E \u043F\u0440\u043E\u0441\u043C\u043E\u0442\u0440)";
  }
  var t = el("guestTile");
  if (t) t.onclick = openJournal;
})();
