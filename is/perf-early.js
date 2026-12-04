// ── perfEarly ──
(function() {
  var w = window, r = document.documentElement;
  try {
    if (matchMedia("(hover:none) and (pointer:coarse)").matches) r.classList.add("touch");
  } catch (e) {
  }
  r.classList.add("lite");
  var N = w.MutationObserver;
  if (N) {
    w.MutationObserver = function(cb) {
      var q = [], on = 0, self = this, o = new N(function(rec) {
        q.push.apply(q, rec);
        if (on) return;
        on = 1;
        var run = function() {
          on = 0;
          var x = q;
          q = [];
          try {
            cb.call(self, x, self);
          } catch (e) {
            console.error(e);
          }
        };
        if (document.hidden) setTimeout(run, 0);
        else w.requestAnimationFrame(run);
      });
      this.observe = function(t, c) {
        return o.observe(t, c);
      };
      this.disconnect = function() {
        q = [];
        return o.disconnect();
      };
      this.takeRecords = function() {
        var x = q.concat(o.takeRecords());
        q = [];
        return x;
      };
    };
    w.MutationObserver.prototype = N.prototype;
  }
  var SI = w.setInterval, CI = w.clearInterval, J = /* @__PURE__ */ new Map(), id = 1e9, T = 0;
  function tick() {
    if (document.hidden) return;
    var now = Date.now();
    J.forEach(function(j) {
      if (now >= j.d) {
        j.d = now - j.d < j.ms ? j.d + j.ms : now + j.ms;
        try {
          j.f.apply(w, j.a);
        } catch (e) {
          console.error(e);
        }
      }
    });
  }
  w.setInterval = function(f, ms) {
    ms = +ms || 0;
    if (typeof f !== "function" || ms < 500 || ms > 9e4) return SI.apply(w, arguments);
    var k = ++id;
    J.set(k, { f, ms, a: Array.prototype.slice.call(arguments, 2), d: Date.now() + ms });
    if (!T) T = SI.call(w, tick, 250);
    return k;
  };
  w.clearInterval = function(k) {
    if (J.has(k)) J.delete(k);
    else CI.call(w, k);
  };
})();
