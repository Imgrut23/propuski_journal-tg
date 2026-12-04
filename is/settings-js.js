// ── settingsJs ──
(function() {
  "use strict";
  var de = document.documentElement, KO = "bio:on", KC = "bio:cred", KD = "bio:delay", KS = "bio:ok";
  function ls(k, v) {
    try {
      if (v === void 0) return localStorage.getItem(k);
      if (v === null) localStorage.removeItem(k);
      else localStorage.setItem(k, v);
    } catch (e) {
    }
    return null;
  }
  function ss(k, v) {
    try {
      if (v === void 0) return sessionStorage.getItem(k);
      sessionStorage.setItem(k, v);
    } catch (e) {
    }
    return null;
  }
  function b64(u) {
    var s = "";
    u.forEach(function(x) {
      s += String.fromCharCode(x);
    });
    return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
  }
  function unb64(t) {
    t = t.replace(/-/g, "+").replace(/_/g, "/");
    while (t.length % 4) t += "=";
    var s = atob(t), u = new Uint8Array(s.length);
    for (var i = 0; i < s.length; i++) u[i] = s.charCodeAt(i);
    return u;
  }
  function rnd(n) {
    return crypto.getRandomValues(new Uint8Array(n));
  }
  function on() {
    return ls(KO) === "1" && !!ls(KC);
  }
  function api() {
    return !!(window.PublicKeyCredential && navigator.credentials && window.isSecureContext && window.crypto);
  }
  async function platform() {
    try {
      return api() && await PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable();
    } catch (e) {
      return false;
    }
  }
  var busy = false;
  async function enable() {
    busy = true;
    try {
      var c = await navigator.credentials.create({ publicKey: { challenge: rnd(32), rp: { name: "\u041F\u0440\u043E\u043F\u0443\u0441\u043A\u0438" }, user: { id: rnd(16), name: "student", displayName: "\u0421\u0442\u0443\u0434\u0435\u043D\u0442" }, pubKeyCredParams: [{ type: "public-key", alg: -7 }, { type: "public-key", alg: -257 }], authenticatorSelection: { authenticatorAttachment: "platform", userVerification: "required", residentKey: "preferred" }, timeout: 6e4, attestation: "none" } });
      ls(KC, b64(new Uint8Array(c.rawId)));
      ls(KO, "1");
      ss(KS, "1");
    } finally {
      busy = false;
      hid = 0;
    }
  }
  async function verify() {
    busy = true;
    try {
      await navigator.credentials.get({ publicKey: { challenge: rnd(32), allowCredentials: [{ type: "public-key", id: unb64(ls(KC)), transports: ["internal"] }], userVerification: "required", timeout: 6e4 } });
    } finally {
      busy = false;
      hid = 0;
    }
  }
  function disable() {
    ls(KO, null);
    ls(KC, null);
    ss(KS, "1");
    unlock();
  }
  var ov = null;
  function build() {
    if (ov || !document.body) return;
    ov = document.createElement("div");
    ov.id = "bioLock";
    ov.setAttribute("role", "dialog");
    ov.setAttribute("aria-modal", "true");
    ov.setAttribute("aria-label", "\u0411\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u043A\u0430");
    ov.innerHTML = '<div class="bl"><div class="bl-ic" aria-hidden="true">\u{1F510}</div><h2>\u0416\u0443\u0440\u043D\u0430\u043B \u0437\u0430\u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u0430\u043D</h2><p id="blMsg">\u041F\u043E\u0434\u0442\u0432\u0435\u0440\u0434\u0438\u0442\u0435 \u0432\u0445\u043E\u0434 \u043E\u0442\u043F\u0435\u0447\u0430\u0442\u043A\u043E\u043C \u043F\u0430\u043B\u044C\u0446\u0430, \u043B\u0438\u0446\u043E\u043C \u0438\u043B\u0438 \u043A\u043E\u0434\u043E\u043C \u0442\u0435\u043B\u0435\u0444\u043E\u043D\u0430</p><button type="button" class="main bl-go">\u0420\u0430\u0437\u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u0430\u0442\u044C</button><button type="button" class="bl-pw">\u0412\u043E\u0439\u0442\u0438 \u043F\u0430\u0440\u043E\u043B\u0435\u043C</button></div>';
    document.body.appendChild(ov);
    ov.querySelector(".bl-go").onclick = try_;
    ov.querySelector(".bl-pw").onclick = function() {
      ls(KO, null);
      ls(KC, null);
      unlock();
      var l = document.getElementById("logout");
      l && l.click();
    };
  }
  function unlock() {
    ss(KS, "1");
    de.classList.remove("bio-lock");
  }
  async function try_() {
    var m = document.getElementById("blMsg");
    try {
      await verify();
      unlock();
    } catch (e) {
      if (m) m.textContent = e && e.name === "NotAllowedError" ? "\u041D\u0435 \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u043E. \u041D\u0430\u0436\u043C\u0438\u0442\u0435 \xAB\u0420\u0430\u0437\u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u0430\u0442\u044C\xBB \u0435\u0449\u0451 \u0440\u0430\u0437." : "\u0411\u0438\u043E\u043C\u0435\u0442\u0440\u0438\u044F \u043D\u0435\u0434\u043E\u0441\u0442\u0443\u043F\u043D\u0430 \u0437\u0434\u0435\u0441\u044C. \u0412\u043E\u0439\u0434\u0438\u0442\u0435 \u043F\u0430\u0440\u043E\u043B\u0435\u043C.";
    }
  }
  function lock() {
    if (!on()) return;
    ss(KS, "0");
    de.classList.add("bio-lock");
    build();
    setTimeout(try_, 250);
  }
  if (on() && ss(KS) !== "1") {
    de.classList.add("bio-lock");
    document.readyState === "loading" ? document.addEventListener("DOMContentLoaded", function() {
      build();
      try_();
    }) : (build(), try_());
  }
  var hid = 0;
  document.addEventListener("visibilitychange", function() {
    if (busy) return;
    if (document.hidden) {
      hid = Date.now();
      return;
    }
    if (!hid || !on()) return;
    var d = +(ls(KD) || "2"), wait = d ? d * 6e4 : 5e3;
    if (Date.now() - hid >= wait) lock();
    hid = 0;
  });
  var sh = null;
  function seg(id, opts, get, set) {
    var w = document.createElement("div");
    w.className = "st-seg";
    opts.forEach(function(o) {
      var b = document.createElement("button");
      b.type = "button";
      b.textContent = o[1];
      b.dataset.v = o[0];
      b.onclick = function() {
        set(o[0]);
        paint();
      };
      w.appendChild(b);
    });
    w.id = id;
    w.get = get;
    return w;
  }
  function paint() {
    if (!sh) return;
    sh.querySelectorAll(".st-seg").forEach(function(w) {
      if (!w.get) return;
      var v = w.get();
      w.querySelectorAll("button").forEach(function(b) {
        b.setAttribute("aria-pressed", String(b.dataset.v === v));
      });
    });
    var bo = on();
    sh.querySelector("#stBio").setAttribute("aria-pressed", String(bo));
  }
  function applyTheme() {
    window.__per = null;
    try {
      window.__applyPeriod && window.__applyPeriod();
    } catch (e) {
    }
  }
  function open() {
    if (!sh) {
      sh = document.createElement("div");
      sh.id = "stSheet";
      sh.setAttribute("role", "dialog");
      sh.setAttribute("aria-modal", "true");
      sh.setAttribute("aria-label", "\u041D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0438");
      sh.innerHTML = '<div class="st"><h3>\u2699\uFE0F \u041D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0438</h3><div class="st-r" id="rBio"><div class="st-t">\u{1F510} \u0412\u0445\u043E\u0434 \u043F\u043E \u0431\u0438\u043E\u043C\u0435\u0442\u0440\u0438\u0438</div><div class="st-d">\u041E\u0442\u043F\u0435\u0447\u0430\u0442\u043E\u043A, Face ID \u0438\u043B\u0438 \u043A\u043E\u0434 \u0442\u0435\u043B\u0435\u0444\u043E\u043D\u0430 \u043F\u0440\u0438 \u043E\u0442\u043A\u0440\u044B\u0442\u0438\u0438 \u0436\u0443\u0440\u043D\u0430\u043B\u0430. \u0420\u0430\u0431\u043E\u0442\u0430\u0435\u0442 \u043A\u0430\u043A \u0437\u0430\u043C\u043E\u043A \u043D\u0430 \u044D\u0442\u043E\u043C \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0435.</div><div class="st-seg"><button type="button" id="stBio" aria-pressed="false">\u0412\u043A\u043B / \u0432\u044B\u043A\u043B</button></div><div class="st-d" style="margin-top:8px">\u0411\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u0430\u0442\u044C \u043F\u043E\u0441\u043B\u0435 \u0441\u0432\u043E\u0440\u0430\u0447\u0438\u0432\u0430\u043D\u0438\u044F:</div><div id="rDelay"></div><div class="st-m" id="stMsg" role="status"></div></div><div class="st-r" id="rTheme"><div class="st-t">\u{1F3A8} \u0422\u0435\u043C\u0430</div></div><div class="st-r" id="rPerf"><div class="st-t">\u26A1 \u041F\u043B\u0430\u0432\u043D\u043E\u0441\u0442\u044C</div><div class="st-d">\xAB\u0410\u0432\u0442\u043E\xBB \u043F\u043E\u0434\u0431\u0438\u0440\u0430\u0435\u0442 \u0440\u0435\u0436\u0438\u043C \u043F\u043E\u0434 \u0432\u0430\u0448 \u0442\u0435\u043B\u0435\u0444\u043E\u043D. \xAB\u042D\u043A\u043E\u043D\u043E\u043C\u043D\u044B\u0439\xBB \u0443\u043F\u0440\u043E\u0449\u0430\u0435\u0442 \u044D\u0444\u0444\u0435\u043A\u0442\u044B, \u0435\u0441\u043B\u0438 \u0442\u043E\u0440\u043C\u043E\u0437\u0438\u0442.</div></div><div class="st-r" id="rVib"><div class="st-t">\u{1F4F3} \u0412\u0438\u0431\u0440\u0430\u0446\u0438\u044F</div></div><div class="st-r" id="rOled"><div class="st-t">\u{1F311} OLED-\u0447\u0451\u0440\u043D\u044B\u0439</div><div class="st-d">\u0427\u0438\u0441\u0442\u043E \u0447\u0451\u0440\u043D\u044B\u0439 \u0444\u043E\u043D \u0432 \u0442\u0451\u043C\u043D\u043E\u0439 \u0442\u0435\u043C\u0435 \u2014 \u044D\u043A\u043E\u043D\u043E\u043C\u0438\u0442 \u0437\u0430\u0440\u044F\u0434 \u043D\u0430 OLED-\u044D\u043A\u0440\u0430\u043D\u0430\u0445.</div></div><div class="st-r"><div class="st-t">\u{1F6E0} \u0427\u0442\u043E-\u0442\u043E \u043D\u0435 \u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442?</div><div class="st-d">\u0421\u043A\u043E\u043F\u0438\u0440\u0443\u0435\u0442 \u0442\u0435\u0445\u043D\u0438\u0447\u0435\u0441\u043A\u0438\u0439 \u043E\u0442\u0447\u0451\u0442 \u0431\u0435\u0437 \u043E\u0442\u043C\u0435\u0442\u043E\u043A \u0438 \u0438\u043C\u0451\u043D. \u041E\u0442\u043F\u0440\u0430\u0432\u044C\u0442\u0435 \u0435\u0433\u043E \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0435 \u0438\u043B\u0438 \u0440\u0430\u0437\u0440\u0430\u0431\u043E\u0442\u0447\u0438\u043A\u0443.</div><button type="button" id="stRep" style="width:100%;min-height:44px">\u0421\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C \u043E\u0442\u0447\u0451\u0442</button></div><div class="st-x"><button type="button" id="stReset">\u0421\u0431\u0440\u043E\u0441\u0438\u0442\u044C</button><button type="button" class="main" id="stOk">\u0413\u043E\u0442\u043E\u0432\u043E</button></div></div>';
      document.body.appendChild(sh);
      if (getComputedStyle(sh).position !== "fixed" && !document.getElementById("stFallbackCss")) {
        var _s = document.createElement("style");
        _s.id = "stFallbackCss";
        _s.textContent = "#stSheet{position:fixed;inset:0;z-index:2147483000;display:none;align-items:flex-end;justify-content:center;background:rgba(0,0,0,.45);-webkit-tap-highlight-color:transparent}#stSheet.show{display:flex}#stSheet .st{width:100%;max-width:520px;max-height:88dvh;overflow-y:auto;-webkit-overflow-scrolling:touch;box-sizing:border-box;padding:18px 16px calc(18px + env(safe-area-inset-bottom));border-radius:24px 24px 0 0;background:var(--card,var(--bg,#fff));color:var(--ink,#111);box-shadow:0 -8px 40px rgba(0,0,0,.25)}@media(min-width:700px){#stSheet{align-items:center}#stSheet .st{border-radius:24px}}#stSheet h3{margin:0 0 12px;font-size:20px}#stSheet .st-r{padding:12px 0;border-top:1px solid var(--line,rgba(128,128,128,.25))}#stSheet .st-r:first-of-type{border-top:0}#stSheet .st-t{font-weight:700;margin-bottom:4px}#stSheet .st-d,#stSheet .st-m{font-size:12.5px;color:var(--mute,#777);margin:2px 0 8px}#stSheet .st-seg{display:flex;gap:6px;flex-wrap:wrap}#stSheet .st-seg button{flex:1 1 0;min-height:44px;padding:0 10px;border-radius:12px;border:1px solid var(--line,rgba(128,128,128,.35));background:transparent;color:inherit;font:inherit}#stSheet .st-seg button[aria-pressed=true]{background:var(--acc,#2f7bff);border-color:var(--acc,#2f7bff);color:#fff}#stSheet .st-seg button:disabled{opacity:.45}#stSheet .st-x{display:flex;gap:8px;margin-top:14px}#stSheet .st-x button{flex:1;min-height:46px}";
        document.head.appendChild(_s);
      }
      sh.querySelector("#rDelay").appendChild(seg("sgDelay", [["0", "\u0421\u0440\u0430\u0437\u0443"], ["2", "2 \u043C\u0438\u043D"], ["10", "10 \u043C\u0438\u043D"]], function() {
        return ls(KD) || "2";
      }, function(v) {
        ls(KD, v);
      }));
      sh.querySelector("#rTheme").appendChild(seg("sgTheme", [["", "\u0410\u0432\u0442\u043E"], ["light", "\u0421\u0432\u0435\u0442\u043B\u0430\u044F"], ["dark", "\u0422\u0451\u043C\u043D\u0430\u044F"]], function() {
        return ls("set:theme") || "";
      }, function(v) {
        ls("set:theme", v || null);
        applyTheme();
      }));
      sh.querySelector("#rPerf").appendChild(seg("sgPerf", [["auto", "\u0410\u0432\u0442\u043E"], ["high", "\u041F\u043B\u0430\u0432\u043D\u044B\u0439"], ["low", "\u042D\u043A\u043E\u043D\u043E\u043C\u043D\u044B\u0439"]], function() {
        return ls("perf:mode") || "auto";
      }, function(v) {
        window.setPerf ? setPerf(v) : ls("perf:mode", v === "auto" ? null : v);
      }));
      sh.querySelector("#rOled").appendChild(seg("sgOled", [["0", "\u0412\u044B\u043A\u043B"], ["1", "\u0412\u043A\u043B"]], function() {
        return ls("set:oled") === "1" ? "1" : "0";
      }, function(v) {
        ls("set:oled", v === "1" ? "1" : null);
        document.documentElement.classList.toggle("oled-opt", v === "1");
      }));
      sh.querySelector("#rVib").appendChild(seg("sgVib", [["1", "\u0412\u043A\u043B\u044E\u0447\u0435\u043D\u0430"], ["0", "\u0412\u044B\u043A\u043B\u044E\u0447\u0435\u043D\u0430"]], function() {
        return ls("set:vib") === "0" ? "0" : "1";
      }, function(v) {
        ls("set:vib", v === "0" ? "0" : null);
      }));
      var msg = sh.querySelector("#stMsg"), bio = sh.querySelector("#stBio");
      platform().then(function(ok) {
        if (!ok) {
          bio.disabled = true;
          msg.textContent = api() ? "\u041D\u0430 \u044D\u0442\u043E\u043C \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0435 \u043D\u0435 \u043D\u0430\u0441\u0442\u0440\u043E\u0435\u043D\u0430 \u0431\u0438\u043E\u043C\u0435\u0442\u0440\u0438\u044F \u0438\u043B\u0438 \u044D\u043A\u0440\u0430\u043D-\u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u043A\u0430." : "\u041D\u0435\u0434\u043E\u0441\u0442\u0443\u043F\u043D\u043E \u0432 \u044D\u0442\u043E\u043C \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0435. \u041E\u0442\u043A\u0440\u043E\u0439\u0442\u0435 \u0441\u0430\u0439\u0442 \u0432 Chrome \u0438\u043B\u0438 Safari \u043F\u043E https.";
        }
      });
      bio.onclick = async function() {
        msg.textContent = "";
        if (on()) {
          disable();
          msg.textContent = "\u0411\u0438\u043E\u043C\u0435\u0442\u0440\u0438\u044F \u0432\u044B\u043A\u043B\u044E\u0447\u0435\u043D\u0430.";
          paint();
          return;
        }
        try {
          await enable();
          msg.textContent = "\u0412\u043A\u043B\u044E\u0447\u0435\u043D\u043E. \u041F\u0440\u0438 \u0441\u043B\u0435\u0434\u0443\u044E\u0449\u0435\u043C \u043E\u0442\u043A\u0440\u044B\u0442\u0438\u0438 \u043F\u043E\u0442\u0440\u0435\u0431\u0443\u0435\u0442\u0441\u044F \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u0435.";
        } catch (e) {
          msg.textContent = e && e.name === "NotAllowedError" ? "\u041E\u0442\u043C\u0435\u043D\u0435\u043D\u043E." : "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0432\u043A\u043B\u044E\u0447\u0438\u0442\u044C: " + (e && e.message || e);
        }
        paint();
      };
      sh.querySelector("#stRep").onclick = async function() {
        var t = window.__report ? __report() : "";
        try {
          await navigator.clipboard.writeText(t);
          msg.textContent = "\u041E\u0442\u0447\u0451\u0442 \u0441\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D.";
        } catch (e) {
          var x = document.createElement("textarea");
          x.value = t;
          x.style.cssText = "position:fixed;opacity:0";
          document.body.appendChild(x);
          x.select();
          try {
            document.execCommand("copy");
            msg.textContent = "\u041E\u0442\u0447\u0451\u0442 \u0441\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D.";
          } catch (_) {
            msg.textContent = "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C.";
          }
          x.remove();
        }
      };
      var close = function() {
        sh.classList.remove("show");
      };
      sh.querySelector("#stOk").onclick = close;
      sh.addEventListener("click", function(e) {
        if (e.target === sh) close();
      });
      document.addEventListener("keydown", function(e) {
        e.key === "Escape" && close();
      });
      sh.querySelector("#stReset").onclick = function() {
        ["set:theme", "set:tp", "set:tph", "set:vib", "perf:mode", KD].forEach(function(k) {
          ls(k, null);
        });
        window.setPerf && setPerf("auto");
        applyTheme();
        paint();
        msg.textContent = "\u041D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0438 \u0441\u0431\u0440\u043E\u0448\u0435\u043D\u044B (\u0431\u0438\u043E\u043C\u0435\u0442\u0440\u0438\u044F \u043D\u0435 \u0438\u0437\u043C\u0435\u043D\u0435\u043D\u0430).";
      };
    }
    paint();
    var f = document.getElementById("menuFab");
    if (f && f.classList.contains("open")) f.click();
    requestAnimationFrame(function() {
      sh.classList.add("show");
    });
  }
  document.addEventListener("click", function(e) {
    var t = e.target.closest && e.target.closest("#stTile");
    if (t) {
      e.preventDefault();
      open();
    }
  });
})();
