// ── secJs ──
(function() {
  "use strict";
  var r = function(t) {
    return document.getElementById(t);
  }, s = function(t, e) {
    try {
      if (e === void 0) return localStorage.getItem(t);
      localStorage.setItem(t, e);
    } catch {
      return null;
    }
  }, d = 6048e5;
  function l(t) {
    var e = db.cfg && db.cfg.tgId || {};
    return Object.keys(e).filter(function(n) {
      return e[n] === t;
    });
  }
  function f() {
    if (!me || isGuest) return null;
    var t = typeof myName == "function" && myName() || me, e = norm(me) === norm(SUPER_ADMIN), n = l(t);
    return n.length ? false ? { k: "lock", t: "\u0412\u043A\u043B\u044E\u0447\u0438 \u0431\u043B\u043E\u043A\u0438\u0440\u043E\u0432\u043A\u0443 \u0432\u0445\u043E\u0434\u0430 \u0430\u0434\u043C\u0438\u043D\u0430", s: "Telegram \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D. \u0412 \u041D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0430\u0445 \u043C\u043E\u0436\u043D\u043E \u0440\u0430\u0437\u0440\u0435\u0448\u0438\u0442\u044C \u0432\u0445\u043E\u0434 \u0442\u043E\u043B\u044C\u043A\u043E \u0447\u0435\u0440\u0435\u0437 \u043D\u0435\u0433\u043E.", b: "\u041E\u0442\u043A\u0440\u044B\u0442\u044C" } : null : { k: "bind", t: "\u0417\u0430\u0449\u0438\u0442\u0438 \u0432\u0445\u043E\u0434 \u0432 \u0430\u043A\u043A\u0430\u0443\u043D\u0442", s: isHead ? "\u041F\u0440\u0438\u0432\u044F\u0436\u0438 Telegram: \u0443 \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u044B \u0434\u043E\u0441\u0442\u0443\u043F \u043A\u043E \u0432\u0441\u0435\u0439 \u0433\u0440\u0443\u043F\u043F\u0435, \u0438 \u043F\u043E\u0434 \u0442\u0432\u043E\u0438\u043C \u0438\u043C\u0435\u043D\u0435\u043C \u043D\u0435 \u0434\u043E\u043B\u0436\u0435\u043D \u0432\u043E\u0439\u0442\u0438 \u043D\u0438\u043A\u0442\u043E \u0434\u0440\u0443\u0433\u043E\u0439." : "\u041F\u0440\u0438\u0432\u044F\u0436\u0438 Telegram \u2014 \u0438 \u043F\u043E\u0434 \u0442\u0432\u043E\u0438\u043C \u0438\u043C\u0435\u043D\u0435\u043C \u043D\u0435 \u0441\u043C\u043E\u0436\u0435\u0442 \u0432\u043E\u0439\u0442\u0438 \u043D\u0438\u043A\u0442\u043E \u0434\u0440\u0443\u0433\u043E\u0439.", b: "\u041F\u0440\u0438\u0432\u044F\u0437\u0430\u0442\u044C" };
  }
  function m() {
    var t = r("secTip");
    if (t) return t;
    var e = r("payBox");
    return !e || !e.parentNode ? null : (t = document.createElement("div"), t.id = "secTip", t.className = "card hidden", t.setAttribute("role", "note"), e.parentNode.insertBefore(t, e), t);
  }
  function a() {
    var t = m();
    if (t) {
      var e = null;
      try {
        e = f();
      } catch {
      }
      if (e) {
        var n = parseInt(s("absence:secTip:" + e.k + ":" + norm(me)), 10);
        n && Date.now() - n < d && (e = null);
      }
      if (!e) {
        t.classList.add("hidden"), t.removeAttribute("data-k");
        return;
      }
      t.dataset.k === e.k && !t.classList.contains("hidden") || (t.dataset.k = e.k, t.innerHTML = '<span class="st-ico">\u{1F510}</span><div class="st-main"><div class="st-t">' + e.t + '</div><div class="st-s">' + e.s + '</div></div><div class="st-acts"><button type="button" class="main" data-a="go">' + e.b + '</button><button type="button" data-a="later">\u041F\u043E\u0437\u0436\u0435</button></div>', t.classList.remove("hidden"));
    }
  }
  function hzAsk(t, m2, ok, go) {
    var d2 = document, o2 = d2.createElement("div");
    o2.setAttribute("role", "dialog");
    o2.setAttribute("aria-modal", "true");
    o2.style.cssText = "position:fixed;inset:0;z-index:2147483000;background:rgba(0,0,0,.45);display:flex;align-items:center;justify-content:center;padding:20px";
    o2.innerHTML = '<div style="background:var(--card,#fff);color:var(--ink,#111);border-radius:22px;padding:20px;max-width:340px;width:100%;box-shadow:0 20px 60px rgba(0,0,0,.35)"><div style="font-size:18px;font-weight:700;margin-bottom:8px"></div><div style="font-size:14.5px;line-height:1.4;color:var(--mute,#666);margin-bottom:16px"></div><div style="display:flex;gap:8px"><button type="button" data-x="0" style="flex:1;min-height:46px;border-radius:14px;border:0;background:var(--soft,#eee);color:var(--ink,#111);font-size:15px;font-weight:600">\u041E\u0442\u043C\u0435\u043D\u0430</button><button type="button" data-x="1" style="flex:1;min-height:46px;border-radius:14px;border:0;background:var(--acc,#175bc4);color:var(--acc-ink,#fff);font-size:15px;font-weight:600"></button></div></div>';
    var c = o2.firstChild;
    c.children[0].textContent = t;
    c.children[1].textContent = m2;
    c.querySelector('[data-x="1"]').textContent = ok;
    o2.addEventListener("click", function(e) {
      var b = e.target.closest && e.target.closest("button[data-x]");
      if (b || e.target === o2) {
        o2.remove();
        if (b && b.dataset.x === "1") go();
      }
    });
    d2.body.appendChild(o2);
  }
  document.addEventListener("click", function(t) {
    var e = t.target.closest && t.target.closest("#secTip button");
    if (e) {
      var n = r("secTip"), i = n.dataset.k;
      if (e.dataset.a === "later") {
        s("absence:secTip:" + i + ":" + norm(me), String(Date.now())), a();
        return;
      }
      if (i === "bind") {
        hzAsk("\u041F\u0440\u0438\u0432\u044F\u0437\u0430\u0442\u044C Telegram", "\u0427\u0442\u043E\u0431\u044B \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u0442\u044C Telegram, \u043D\u0443\u0436\u043D\u043E \u0432\u044B\u0439\u0442\u0438 \u0438 \u0432\u043E\u0439\u0442\u0438 \u0447\u0435\u0440\u0435\u0437 \u043A\u043D\u043E\u043F\u043A\u0443 Telegram. \u0412\u044B\u0439\u0442\u0438 \u0441\u0435\u0439\u0447\u0430\u0441?", "\u0412\u044B\u0439\u0442\u0438", function() {
          var u = r("logout");
          u && u.click();
        });
      } else if (i === "lock" && typeof goTab == "function") {
        try {
          setSched(false, true);
        } catch {
        }
        goTab("set"), setTimeout(function() {
          var c = r("saLock");
          c && c.scrollIntoView({ behavior: "smooth", block: "center" });
        }, 250);
      }
    }
  });
  var o = window.render;
  typeof o == "function" && (window.render = function() {
    var t = o.apply(this, arguments);
    try {
      a();
    } catch {
    }
    return t;
  }), setInterval(function() {
    try {
      a();
    } catch {
    }
  }, 15e3);
  try {
    a();
  } catch {
  }
})();
