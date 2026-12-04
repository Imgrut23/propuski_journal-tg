// ── perfTier ──
(function() {
  "use strict";
  var r = document.documentElement, K = "perf:auto", T = ["low", "mid", "high"], cur = null;
  function ls(k, v) {
    try {
      if (v === void 0) return localStorage.getItem(k);
      localStorage.setItem(k, v);
    } catch (e) {
    }
    return null;
  }
  function apply(t) {
    if (t === cur) return;
    cur = t;
    T.forEach(function(x) {
      r.classList.toggle("perf-" + x, x === t);
    });
    r.dataset.perf = t;
  }
  function mode() {
    var m = ls("perf:mode");
    return m === "low" || m === "high" ? m : "auto";
  }
  function base() {
    var c = navigator.hardwareConcurrency || 4, m = navigator.deviceMemory, n = navigator.connection, ios = /iP(hone|ad|od)/.test(navigator.userAgent) || navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1;
    if (n && n.saveData || m && m <= 2 || !ios && c <= 2) return "low";
    return "mid";
  }
  function fromFps(ms) {
    return ms > 28 ? "low" : ms > 18.5 ? "mid" : "high";
  }
  function rank(t) {
    return T.indexOf(t);
  }
  function decide(ms) {
    var m = mode();
    if (m !== "auto") return m;
    var t = ms ? fromFps(ms) : base();
    if (rank(base()) < rank(t) && base() === "low") t = "low";
    return t;
  }
  function measure(done) {
    var a = [], p = 0, n = 0;
    function f(t) {
      if (document.hidden) {
        return requestAnimationFrame(f);
      }
      if (p) {
        a.push(t - p);
      }
      p = t;
      if (++n < 50) return requestAnimationFrame(f);
      a.sort(function(x, y) {
        return x - y;
      });
      done(a[a.length >> 1]);
    }
    requestAnimationFrame(f);
  }
  function run() {
    measure(function(ms) {
      var t = decide(ms);
      if (cur === "low" && mode() === "auto" && t !== "low") t = "low";
      apply(t);
      ls(K, t);
    });
  }
  var saved = ls(K);
  apply(mode() !== "auto" ? mode() : T.indexOf(saved) > -1 ? saved : decide());
  function go() {
    setTimeout(run, 1200);
    setTimeout(run, 2e4);
    try {
      navigator.getBattery && navigator.getBattery().then(function(b) {
        function e() {
          r.classList.toggle("eco", !b.charging && b.level < 0.2);
        }
        e();
        b.addEventListener("levelchange", e);
        b.addEventListener("chargingchange", e);
      });
    } catch (e) {
    }
  }
  document.readyState === "complete" ? go() : addEventListener("load", go);
  window.setPerf = function(m) {
    ls("perf:mode", m === "low" || m === "high" ? m : "auto");
    cur = null;
    apply(decide());
    run();
  };
})();
