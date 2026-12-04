// ── splashJs ──
(function() {
  "use strict";
  var n = document.getElementById("splash"), h = n.querySelector(".sp-bar i"), s = n.querySelector(".rs-pct"), p = Date.now(), u = true;
  try {
    u = !localStorage.getItem("absence:booted");
  } catch {
  }
  var v = u ? 2600 : 1700, i = {}, f = 4, d = false;
  function a(e) {
    if (!i[e]) {
      i[e] = 1;
      var t = n.querySelector('[data-s="' + e + '"]');
      t && t.classList.add("ok");
      var o = Math.round(Object.keys(i).length / f * 100);
      h.style.width = o + "%", s && (s.textContent = o + "%"), y();
    }
  }
  function y() {
    d || Object.keys(i).length < f || (d = true, n.classList.add("done"), setTimeout(function() {
      n.classList.add("out");
      try {
        localStorage.setItem("absence:booted", "1");
      } catch {
      }
      setTimeout(function() {
        n.remove();
      }, 450);
    }, Math.max(250, v - (Date.now() - p))));
  }
  function r(e, t) {
    return Promise.race([Promise.resolve(e).catch(function() {
    }), new Promise(function(o) {
      setTimeout(o, t);
    })]);
  }
  var g = new Promise(function(e) {
    document.readyState === "complete" ? e() : addEventListener("load", e);
  });
  Promise.all([g, r(document.fonts && document.fonts.ready, 300)]).then(function() {
    a("ui");
    var e = [];
    try {
      typeof DB_URL != "undefined" && DB_URL && (e.push(fetch(ROOT_URL() + "/registry.json")), e.push(fetch(base() + ".json")));
    } catch {
    }
    r(Promise.all(e), 900).then(function() {
      a("data");
    });
    var t = [];
    ["manifest.webmanifest", "favicon.png", "apple-touch-icon.png"].forEach(function(c) {
      t.push(fetch(c).catch(function() {
      }));
    }), "serviceWorker" in navigator && t.push(navigator.serviceWorker.ready), r(Promise.all(t), 350).then(function() {
      a("off");
    });
    var o = 0;
    (function c() {
      var l = document.getElementById("login"), m = document.getElementById("app");
      l && !l.classList.contains("hidden") || m && !m.classList.contains("hidden") || ++o > 20 ? a("in") : setTimeout(c, 100);
    })();
  }), setTimeout(function() {
    ["ui", "data", "off", "in"].forEach(a);
  }, 4500);
})();
