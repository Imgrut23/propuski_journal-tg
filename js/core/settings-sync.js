(function () {
  "use strict";
  var ROOT = "https://propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app";
  var SYNC_T_KEY = "set:_syncT";
  var SYNC_RE = /^(set:|absence:neo$)/;
  var IGNORE = { "set:_syncT": 1 };
  var applying = false;
  var pushTimer = 0;
  var lastUser = "";

  function isSyncKey(k) {
    return typeof k === "string" && SYNC_RE.test(k) && !IGNORE[k];
  }

  function userKey() {
    try {
      if (typeof isGuest !== "undefined" && isGuest) return "";
      var u = typeof me !== "undefined" && me ? String(me) : "";
      if (!u || u === "Гость") return "";
      return u.trim().toLowerCase().replace(/ё/g, "е").replace(/[.$#\[\]\/\s]+/g, "_");
    } catch (e) {
      return "";
    }
  }

  function collectLocal() {
    var out = {};
    try {
      for (var i = 0; i < localStorage.length; i++) {
        var k = localStorage.key(i);
        if (isSyncKey(k)) {
          out[k] = localStorage.getItem(k);
        }
      }
    } catch (e) {}
    return out;
  }

  function pushCloud() {
    var uk = userKey();
    if (!uk) return;
    var now = Date.now();
    try {
      localStorage.setItem(SYNC_T_KEY, String(now));
    } catch (e) {}
    var payload = { _t: now, d: collectLocal() };
    fetch(ROOT + "/prefs/" + encodeURIComponent(uk) + ".json", {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    }).catch(function () {});
  }

  function schedulePush() {
    if (applying || !userKey()) return;
    clearTimeout(pushTimer);
    pushTimer = setTimeout(pushCloud, 600);
  }

  function applyCloudData(data, remoteT) {
    if (!data || typeof data !== "object") return;
    var changed = false;
    var needReload = false;
    applying = true;
    try {
      var cur = collectLocal();
      var k;
      for (k in data) {
        if (!isSyncKey(k)) continue;
        var v = data[k] == null ? null : String(data[k]);
        if (v !== cur[k]) {
          if (v === null) localStorage.removeItem(k);
          else localStorage.setItem(k, v);
          changed = true;
          if (k === "set:diaryonly" || k === "absence:neo" || k === "set:mode") {
            needReload = true;
          }
        }
      }
      for (k in cur) {
        if (!(k in data)) {
          localStorage.removeItem(k);
          changed = true;
        }
      }
      localStorage.setItem(SYNC_T_KEY, String(remoteT));
    } catch (e) {
    } finally {
      applying = false;
    }

    if (!changed) return;
    if (needReload) {
      location.reload();
      return;
    }
    try {
      if (window.TP && typeof window.TP.apply === "function") window.TP.apply();
      if (window.STYLEPACK && typeof window.STYLEPACK.set === "function") {
        window.STYLEPACK.set(localStorage.getItem("set:style") || "auto");
      }
      if (typeof window.applyAutoTheme === "function") window.applyAutoTheme();
      window.dispatchEvent(new Event("storage"));
    } catch (e) {}
  }

  function pullCloud() {
    var uk = userKey();
    if (!uk) return;
    fetch(ROOT + "/prefs/" + encodeURIComponent(uk) + ".json", { cache: "no-store" })
      .then(function (r) { return r.ok ? r.json() : null; })
      .then(function (j) {
        var localT = Number(localStorage.getItem(SYNC_T_KEY) || "0") || 0;
        if (!j || !j.d || !j._t) {
          if (Object.keys(collectLocal()).length) pushCloud();
          return;
        }
        if (j._t > localT) {
          applyCloudData(j.d, j._t);
        } else if (localT > j._t) {
          pushCloud();
        }
      })
      .catch(function () {});
  }

  // Перехват изменений localStorage для мгновенной синхронизации
  try {
    var origSet = Storage.prototype.setItem;
    var origRem = Storage.prototype.removeItem;
    Storage.prototype.setItem = function (k, v) {
      var prev = this === localStorage ? this.getItem(k) : null;
      origSet.apply(this, arguments);
      if (this === localStorage && isSyncKey(k) && String(v) !== prev) {
        schedulePush();
      }
    };
    Storage.prototype.removeItem = function (k) {
      var had = this === localStorage ? this.getItem(k) !== null : false;
      origRem.apply(this, arguments);
      if (this === localStorage && isSyncKey(k) && had) {
        schedulePush();
      }
    };
  } catch (e) {}

  setInterval(function () {
    var uk = userKey();
    if (uk && uk !== lastUser) {
      lastUser = uk;
      pullCloud();
    }
  }, 1200);

  document.addEventListener("visibilitychange", function () {
    if (!document.hidden && userKey()) pullCloud();
  });
})();
