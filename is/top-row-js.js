// ── topRowJs ──
(function() {
  "use strict";
  var de = document.documentElement, $ = function(i) {
    return document.getElementById(i);
  };
  var TT = { mark: ["\u041E\u0442\u043C\u0435\u0442\u043A\u0430", "\u0415\u0441\u043B\u0438 \u0432\u0430\u0441 \u043D\u0435 \u0431\u0443\u0434\u0435\u0442 \u2014 \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u043F\u0440\u0438\u0447\u0438\u043D\u0443"], me: ["\u041C\u043E\u0438 \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u0438", "\u0427\u0430\u0441\u044B \u0438 \u043A\u0430\u043B\u0435\u043D\u0434\u0430\u0440\u044C"], grp: ["\u0413\u0440\u0443\u043F\u043F\u0430", "\u041A\u0442\u043E \u043E\u0442\u0441\u0443\u0442\u0441\u0442\u0432\u0443\u0435\u0442 \u0441\u0435\u0433\u043E\u0434\u043D\u044F"], self: ["\u041C\u043E\u044F \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0430", "\u041C\u043E\u0438 \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u0438 \u0438 \u043A\u0430\u043B\u0435\u043D\u0434\u0430\u0440\u044C"] };
  function paintU() {
    try {
      var uv = $("user-view");
      if (!uv) return;
      var h = $("uHead");
      if (!h) {
        h = document.createElement("div");
        h.id = "uHead";
        h.className = "u-head";
        h.setAttribute("data-t", "mark me grp self");
        h.innerHTML = '<h1 id="uTitle"></h1><p id="uSub"></p>';
        uv.insertBefore(h, uv.firstChild);
      }
      var t = typeof tab === "string" ? TT[tab] : null;
      if (t) {
        if ($("uTitle").textContent !== t[0]) $("uTitle").textContent = t[0];
        if ($("uSub").textContent !== t[1]) $("uSub").textContent = t[1];
      }
    } catch (e) {
    }
  }
  var dk = null, srcDone = false;
  function hrsOn() {
    try {
      return !!(me && isHead && !isGuest && !isJourn() && tab === "hrs" && !de.classList.contains("sched") && !de.classList.contains("diary"));
    } catch (e) {
      return false;
    }
  }
  function build() {
    if (dk) return dk;
    dk = document.createElement("div");
    dk.id = "hrsDock";
    dk.innerHTML = '<button type="button" id="daSave">\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C</button><button type="button" id="daNext" class="main">\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C \u0438 \u0434\u0430\u043B\u044C\u0448\u0435</button>';
    document.body.appendChild(dk);
    var fire = function(id) {
      var b = $(id);
      if (b) b.click();
      setTimeout(function() {
        var m = $("hrsMsg");
        if (m && m.textContent && window.hzToast) hzToast(m.textContent);
      }, 80);
    };
    $("daSave").onclick = function() {
      fire("hrsSave");
    };
    $("daNext").onclick = function() {
      fire("hrsSaveNext");
    };
    var s = $("hrsSum");
    if (s && window.MutationObserver) new MutationObserver(sumSync).observe(s, { childList: true, characterData: true, subtree: true });
    return dk;
  }
  function sumSync() {
    var s = $("hrsSum"), d = $("daSum");
    if (s && d) {
      var v = (s.textContent || "0") + " \u0447";
      if (d.textContent !== v) d.textContent = v;
    }
  }
  function geo() {
    var bn = $("bnav");
    if (!bn || !dk) return;
    if (bn.getAnimations && bn.getAnimations().some(function(a) {
      return a.playState === "running";
    })) return;
    var r = bn.getBoundingClientRect();
    if (!r.width) return;
    var cs = getComputedStyle(bn), st = dk.style;
    st.left = r.left + "px";
    st.width = r.width + "px";
    st.bottom = innerHeight - r.top - 1 + "px";
    var bg = cs.backgroundColor;
    if (bg && bg !== "rgba(0, 0, 0, 0)") st.setProperty("background-color", bg, "important");
    else st.removeProperty("background-color");
    var bf = cs.backdropFilter || cs.webkitBackdropFilter;
    if (bf && bf !== "none") {
      st.setProperty("-webkit-backdrop-filter", bf, "important");
      st.setProperty("backdrop-filter", bf, "important");
    } else {
      st.removeProperty("-webkit-backdrop-filter");
      st.removeProperty("backdrop-filter");
    }
    de.style.setProperty("--da-res", innerHeight - r.top + 52 + 8 + "px");
  }
  function dgeo() {
    var bn = $("bnav"), dm = $("diaryMini");
    if (!bn || !dm) return;
    if (bn.getAnimations && bn.getAnimations().some(function(a) {
      return a.playState === "running";
    })) return;
    var r = bn.getBoundingClientRect();
    if (!r.width || !r.height) return;
    var st = dm.style, h = r.height + "px";
    st.setProperty("width", h, "important");
    st.setProperty("height", h, "important");
    st.setProperty("min-width", h, "important");
    st.setProperty("min-height", h, "important");
    st.setProperty("bottom", innerHeight - r.bottom + "px", "important");
  }
  function sync() {
    try {
      dgeo();
    } catch (e) {
    }
    var on = hrsOn();
    if (on) {
      build();
      if (!srcDone) {
        var b = $("hrsSave");
        if (b && b.parentElement) {
          b.parentElement.classList.add("da-src");
          srcDone = true;
        }
      }
      sumSync();
    }
    if (de.classList.contains("dock-acts") !== on) de.classList.toggle("dock-acts", on);
    if (!on) de.style.removeProperty("--da-res");
    else geo();
  }
  function all() {
    paintU();
    sync();
  }
  ["applyTab", "syncSched"].forEach(function(n) {
    var f = window[n];
    if (typeof f !== "function") return;
    window[n] = function() {
      var r = f.apply(this, arguments);
      try {
        all();
      } catch (e) {
      }
      return r;
    };
  });
  var rn = window.render;
  if (typeof rn === "function") window.render = function() {
    var r = rn.apply(this, arguments);
    try {
      all();
    } catch (e) {
    }
    return r;
  };
  addEventListener("resize", sync);
  addEventListener("orientationchange", function() {
    setTimeout(sync, 300);
  });
  if (window.visualViewport) visualViewport.addEventListener("resize", sync);
  if (window.MutationObserver) new MutationObserver(sync).observe(de, { attributes: true, attributeFilter: ["class", "data-theme", "data-ft"] });
  setInterval(function() {
    if (!document.hidden) {
      paintU();
      dgeo();
      if (hrsOn()) geo();
    }
  }, 700);
  document.addEventListener("animationend", function(e) {
    if (e.target && e.target.id === "bnav") sync();
  }, true);
  all();
  setTimeout(all, 400);
  setTimeout(all, 1500);
})();
