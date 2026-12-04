// ── pracJs ──
(function() {
  "use strict";
  var D = null, loading = null, st = { l: "root", s: null, t: null, sec: "z", q: "" }, done = {}, tmr, ph0 = "";
  var SEC = [["q", "\u0412\u043E\u043F\u0440\u043E\u0441\u044B", "\u0412\u043E\u043F\u0440\u043E\u0441"], ["z", "\u0417\u0430\u0434\u0430\u043D\u0438\u044F", "\u0417\u0430\u0434\u0430\u043D\u0438\u0435"], ["k", "\u0417\u0430\u0434\u0430\u0447\u0438", "\u0417\u0430\u0434\u0430\u0447\u0430"]];
  function $(id) {
    return document.getElementById(id);
  }
  function esc(s) {
    return String(s).replace(/[&<>"]/g, function(c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c];
    });
  }
  function norm(s) {
    return String(s).toLowerCase().replace(/ё/g, "\u0435");
  }
  function ls(k, v) {
    try {
      if (v === void 0) return localStorage.getItem(k);
      localStorage.setItem(k, v);
    } catch (e) {
    }
    return null;
  }
  function load() {
    if (loading) return loading;
    loading = (async function() {
      try {
        D = JSON.parse(await window.__gz("prac.bin"));
      } catch (e) {
        D = [];
      }
      try {
        done = JSON.parse(ls("prac:done") || "{}") || {};
      } catch (e) {
        done = {};
      }
    })();
    return loading;
  }
  function flat(it) {
    return it.b.map(function(b) {
      return b[0] === "t" ? b[1].map(function(r) {
        return r.join(" ");
      }).join(" ") : b[1];
    }).join(" ");
  }
  function words(q) {
    return norm(q).split(/[^a-zа-я0-9\-]+/).filter(Boolean);
  }
  function hl(text, w) {
    var h = esc(text);
    w.forEach(function(x) {
      if (x.length < 2 || /^(amp|lt|gt|quot)$/.test(x)) return;
      var re = new RegExp("(" + x.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/е/g, "[\u0435\u0451]") + ")", "gi");
      h = h.replace(re, "<mark>$1</mark>");
    });
    return h;
  }
  function subj() {
    return D.filter(function(x) {
      return x.id === st.s;
    })[0];
  }
  function topic(S) {
    return S && S.topics.filter(function(x) {
      return x.n === st.t;
    })[0];
  }
  function cnt(n, a, b, c) {
    var m = n % 10, k = n % 100;
    return k > 10 && k < 20 ? c : m === 1 ? a : m > 1 && m < 5 ? b : c;
  }
  var LAW = " \u0432 \u0441\u043E\u043E\u0442\u0432\u0435\u0442\u0441\u0442\u0432\u0438\u0438 \u0441 \u0434\u0435\u0439\u0441\u0442\u0432\u0443\u044E\u0449\u0438\u043C \u043A\u043E\u0434\u0435\u043A\u0441\u043E\u043C \u0420\u0435\u0441\u043F\u0443\u0431\u043B\u0438\u043A\u0438 \u0411\u0435\u043B\u0430\u0440\u0443\u0441\u044C.";
  function intro(sec, multi) {
    return { k: ["\u0420\u0435\u0448\u0438 \u0437\u0430\u0434\u0430\u0447\u0443", "\u0420\u0435\u0448\u0438 \u0437\u0430\u0434\u0430\u0447\u0438"], z: ["\u0412\u044B\u043F\u043E\u043B\u043D\u0438 \u0437\u0430\u0434\u0430\u043D\u0438\u0435", "\u0412\u044B\u043F\u043E\u043B\u043D\u0438 \u0437\u0430\u0434\u0430\u043D\u0438\u044F"], q: ["\u041E\u0442\u0432\u0435\u0442\u044C \u043D\u0430 \u0432\u043E\u043F\u0440\u043E\u0441", "\u041E\u0442\u0432\u0435\u0442\u044C \u043D\u0430 \u0432\u043E\u043F\u0440\u043E\u0441\u044B"] }[sec][multi ? 1 : 0] + LAW + "\n\n";
  }
  function itemText(it, sec, noHead) {
    var o = noHead ? [] : [secInfo(sec)[2] + (it.n ? " " + it.n : "")];
    it.b.forEach(function(b) {
      if (b[0] === "t") o.push(b[1].map(function(r) {
        return r.join(" | ");
      }).join("\n"));
      else o.push((b[0] === "s" ? "  " : "") + b[1]);
    });
    return o.join("\n");
  }
  function copyText(t) {
    if (navigator.clipboard && navigator.clipboard.writeText && window.isSecureContext) return navigator.clipboard.writeText(t);
    return new Promise(function(res, rej) {
      var a = document.createElement("textarea");
      a.value = t;
      a.setAttribute("readonly", "");
      a.style.cssText = "position:fixed;left:-9999px;top:0;opacity:0";
      document.body.appendChild(a);
      a.select();
      a.setSelectionRange(0, t.length);
      var ok = false;
      try {
        ok = document.execCommand("copy");
      } catch (e) {
      }
      document.body.removeChild(a);
      ok ? res() : rej();
    });
  }
  function flash(btn, txt) {
    var o = btn.dataset.o || btn.textContent;
    btn.dataset.o = o;
    btn.textContent = txt;
    clearTimeout(btn._t);
    btn._t = setTimeout(function() {
      btn.textContent = o;
    }, 1400);
  }
  function secInfo(k) {
    return SEC.filter(function(s) {
      return s[0] === k;
    })[0];
  }
  function itemHtml(it, sec, T, idx, w) {
    var key = ["ugp", T.n, sec, it.n].join("|"), lab = secInfo(sec)[2] + (it.n ? " " + it.n : "");
    var h = '<div class="cv-art pr-it' + (done[key] ? " done" : "") + '" data-i="' + idx + '" data-k="' + esc(key) + '"><div class="pr-hd"><button type="button" class="pr-lb">' + esc(lab) + '<span class="pr-ck" aria-hidden="true">\u2713</span></button><button type="button" class="pr-cp" aria-label="\u041A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C">\u{1F4CB} \u041A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C</button></div></div>';
    it.b.forEach(function(b) {
      if (b[0] === "t") {
        var rows = b[1], nc = Math.max.apply(null, rows.map(function(r) {
          return r.length;
        }));
        h += '<div class="pr-tbw"><table class="pr-tb">' + rows.map(function(r) {
          var s2 = "";
          for (var i2 = 0; i2 < nc; i2++) s2 += '<td class="pr-hc">' + esc(r[i2] || "") + "</td>";
          return "<tr>" + s2 + "</tr>";
        }).join("");
        for (var j = 0; j < 4; j++) {
          var s = "";
          for (var i = 0; i < nc; i++) s += "<td></td>";
          h += "<tr>" + s + "</tr>";
        }
        h += "</table></div>";
      } else h += "<p" + (b[0] === "s" ? ' class="pr-sub"' : "") + ">" + hl(b[1], w || []) + "</p>";
    });
    return h + "</div>";
  }
  function render(keep) {
    var v = $("codesView"), L = $("cvList"), Q = $("cvQ"), M = $("cvMeta"), Bk = $("cvBk"), T = $("cvTitle");
    if (!D || !D.length) {
      v.classList.add("cv-home");
      T.textContent = "\u{1F4DD} \u041F\u0440\u0430\u043A\u0442\u0438\u043A\u0443\u043C\u044B";
      Bk.style.display = "none";
      L.innerHTML = '<div class="cv-empty">\u041F\u0440\u0430\u043A\u0442\u0438\u043A\u0443\u043C\u044B \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0436\u0435\u043D\u044B</div>';
      return;
    }
    var S = subj(), P = topic(S);
    if (st.l === "root" || !S) {
      st.l = "root";
      v.classList.add("cv-home");
      T.textContent = "\u{1F4DD} \u041F\u0440\u0430\u043A\u0442\u0438\u043A\u0443\u043C\u044B";
      Bk.style.display = "none";
      L.innerHTML = '<div class="cv-cards pr-cards">' + D.map(function(s) {
        var tt = s.topics.length;
        return '<button type="button" class="cv-card" data-s="' + esc(s.id) + '"><i class="cv-ic" aria-hidden="true">\u2696\uFE0F</i><b>' + esc(s.title) + "</b><span>" + esc(s.sub || "") + "</span><em>" + tt + " " + cnt(tt, "\u0442\u0435\u043C\u0430", "\u0442\u0435\u043C\u044B", "\u0442\u0435\u043C") + "</em></button>";
      }).join("") + "</div>";
    } else if (st.l === "sub" || !P) {
      st.l = "sub";
      v.classList.remove("cv-home");
      T.textContent = "\u{1F4DD} " + S.title;
      Bk.style.display = "";
      var w = words(st.q);
      if (!w.length) {
        M.textContent = S.topics.length + " " + cnt(S.topics.length, "\u0442\u0435\u043C\u0430", "\u0442\u0435\u043C\u044B", "\u0442\u0435\u043C");
        L.innerHTML = S.topics.map(function(t) {
          var p = [];
          SEC.forEach(function(s) {
            var n = t[s[0]].length;
            if (n) p.push(s[1] + " " + n);
          });
          return '<button type="button" class="cv-it pr-tp" data-t="' + esc(t.n) + '"><b><i>\u0422\u0435\u043C\u0430 ' + esc(t.n) + "</i>" + esc(t.t) + '</b><span class="cv-sn">' + p.join(" \xB7 ") + "</span></button>";
        }).join("");
      } else {
        var hits = [];
        S.topics.forEach(function(t) {
          SEC.forEach(function(s) {
            t[s[0]].forEach(function(it, i) {
              if (!it._n) it._n = norm(flat(it));
              for (var j = 0; j < w.length; j++) if (it._n.indexOf(w[j]) < 0) return;
              hits.push([t, s, it, i]);
            });
          });
        });
        M.textContent = hits.length ? "\u041D\u0430\u0439\u0434\u0435\u043D\u043E: " + hits.length + (hits.length > 60 ? " (\u043F\u043E\u043A\u0430\u0437\u0430\u043D\u044B \u043F\u0435\u0440\u0432\u044B\u0435 60)" : "") : "";
        L.innerHTML = hits.length ? hits.slice(0, 60).map(function(h) {
          var tx = flat(h[2]), p = -1;
          for (var j = 0; j < w.length && p < 0; j++) p = norm(tx).indexOf(w[j]);
          var a = Math.max(0, p - 50), sn = (a > 0 ? "\u2026" : "") + tx.slice(a, a + 190) + (a + 190 < tx.length ? "\u2026" : "");
          return '<button type="button" class="cv-it pr-hit" data-t="' + esc(h[0].n) + '" data-s="' + h[1][0] + '" data-i="' + h[3] + '"><b><i>\u0422\u0435\u043C\u0430 ' + esc(h[0].n) + "</i> " + esc(h[1][2] + (h[2].n ? " " + h[2].n : "")) + '</b><span class="cv-sn">' + hl(sn, w) + "</span></button>";
        }).join("") : '<div class="cv-empty">\u041D\u0438\u0447\u0435\u0433\u043E \u043D\u0435 \u043D\u0430\u0439\u0434\u0435\u043D\u043E</div>';
      }
    } else {
      v.classList.add("cv-home");
      T.textContent = "\u0422\u0435\u043C\u0430 " + P.n;
      Bk.style.display = "";
      var av = SEC.filter(function(s) {
        return P[s[0]].length;
      });
      if (!av.some(function(s) {
        return s[0] === st.sec;
      })) st.sec = av.length ? av[0][0] : "q";
      var list = P[st.sec] || [];
      L.innerHTML = '<div class="pr-th">\u0422\u0435\u043C\u0430 ' + esc(P.n) + ". " + esc(P.t) + '</div><div class="cv-nav pr-seg">' + av.map(function(s) {
        return '<button type="button" data-sec="' + s[0] + '" class="' + (s[0] === st.sec ? "on" : "") + '">' + s[1] + " <small>" + P[s[0]].length + "</small></button>";
      }).join("") + '</div><div class="pr-bar"><button type="button" class="pr-all">\u{1F4CB} \u041A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C \u0432\u0435\u0441\u044C \u0440\u0430\u0437\u0434\u0435\u043B</button></div>' + list.map(function(it, i) {
        return itemHtml(it, st.sec, P, i);
      }).join("");
    }
    v.classList.toggle("pr-deep", st.l !== "root");
    placeBack();
    if (!keep) $("cvBody").scrollTop = 0;
  }
  function placeBack() {
    var f = $("prBack");
    if (!f) return;
    var d = $("diaryMini"), r = d && d.getBoundingClientRect(), w = 56;
    if (r && r.width > 0 && r.height > 0 && r.top > 0 && r.top < innerHeight) {
      f.style.right = Math.max(8, innerWidth - r.right + (r.width - w) / 2) + "px";
      f.style.bottom = innerHeight - r.top + 12 + "px";
    } else {
      f.style.right = "52px";
      f.style.bottom = "calc(66px + env(safe-area-inset-bottom))";
    }
  }
  function go(l, o) {
    o = o || {};
    if (o.s !== void 0) st.s = o.s;
    if (o.t !== void 0) st.t = o.t;
    if (o.sec) st.sec = o.sec;
    st.l = l;
    var Q = $("cvQ");
    if (l === "sub") {
      Q.value = st.q || "";
    }
    render();
  }
  function back() {
    if (st.l === "topic") go("sub");
    else if (st.l === "sub") {
      st.q = "";
      $("cvQ").value = "";
      go("root");
    }
  }
  function onList(t) {
    var e;
    if (e = t.closest(".pr-cp")) {
      var P = topic(subj()), it0 = P && P[st.sec][+e.closest(".pr-it").dataset.i];
      if (it0) copyText(intro(st.sec, 0) + itemText(it0, st.sec, 1)).then(function() {
        flash(e, "\u2713 \u0421\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D\u043E");
      }, function() {
        flash(e, "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C");
      });
      return;
    }
    if (e = t.closest(".pr-all")) {
      var P2 = topic(subj());
      if (P2) copyText(intro(st.sec, 1) + P2[st.sec].map(function(x) {
        return itemText(x, st.sec);
      }).join("\n\n")).then(function() {
        flash(e, "\u2713 \u0421\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D\u043E");
      }, function() {
        flash(e, "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C");
      });
      return;
    }
    if (e = t.closest(".pr-lb")) {
      var it = e.closest(".pr-it"), k = it.dataset.k;
      if (done[k]) {
        delete done[k];
        it.classList.remove("done");
      } else {
        done[k] = 1;
        it.classList.add("done");
      }
      ls("prac:done", JSON.stringify(done));
      return;
    }
    if (e = t.closest(".pr-seg button")) {
      st.sec = e.dataset.sec;
      render();
      return;
    }
    if (e = t.closest(".pr-hit")) {
      st.l = "topic";
      st.t = e.dataset.t;
      st.sec = e.dataset.s;
      render(true);
      var el = $("cvList").querySelector('.pr-it[data-i="' + e.dataset.i + '"]');
      if (el) {
        el.scrollIntoView({ block: "start" });
        el.classList.add("pr-flash");
      }
      return;
    }
    if (e = t.closest(".pr-tp")) {
      st.t = e.dataset.t;
      st.l = "topic";
      render();
      return;
    }
    if (e = t.closest(".cv-card")) {
      st.s = e.dataset.s;
      st.l = "sub";
      go("sub");
      return;
    }
  }
  function open() {
    var sc = $("sheetScrim");
    sc && sc.classList.contains("open") && sc.click();
    var v = $("codesView");
    if (!ph0) ph0 = $("cvQ").placeholder;
    $("cvQ").placeholder = "\u041F\u043E\u0438\u0441\u043A \u043F\u043E \u043F\u0440\u0430\u043A\u0442\u0438\u043A\u0443\u043C\u0443";
    $("cvQ").value = "";
    st = { l: "root", s: null, t: null, sec: "z", q: "" };
    v.classList.add("open", "prac");
    v.setAttribute("aria-hidden", "false");
    $("cvList").innerHTML = '<div class="cv-empty">\u0417\u0430\u0433\u0440\u0443\u0437\u043A\u0430 \u043F\u0440\u0430\u043A\u0442\u0438\u043A\u0443\u043C\u043E\u0432\u2026</div>';
    load().then(function() {
      if (v.classList.contains("prac") && v.classList.contains("open")) {
        render();
      }
    });
  }
  function init() {
    var v = $("codesView");
    if (!v) return;
    var fb = document.createElement("button");
    fb.type = "button";
    fb.id = "prBack";
    fb.setAttribute("aria-label", "\u041D\u0430\u0437\u0430\u0434");
    fb.innerHTML = '<svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M15 5l-7 7 7 7"/></svg>';
    v.appendChild(fb);
    addEventListener("resize", function() {
      if (v.classList.contains("prac")) placeBack();
    });
    v.addEventListener("click", function(e) {
      if (!v.classList.contains("prac")) return;
      var t = e.target;
      if (t.closest("#cvClose")) return;
      if (t.closest("#cvBk") || t.closest("#prBack")) {
        e.stopPropagation();
        back();
        return;
      }
      if (t.closest("#cvList")) {
        e.stopPropagation();
        onList(t);
      }
    }, true);
    v.addEventListener("input", function(e) {
      if (!v.classList.contains("prac") || e.target.id !== "cvQ") return;
      e.stopPropagation();
      clearTimeout(tmr);
      tmr = setTimeout(function() {
        st.q = $("cvQ").value;
        if (st.l === "sub") render(false);
      }, 150);
    }, true);
  }
  var oc = window.openCodes;
  window.openCodes = function() {
    var v = $("codesView");
    v.classList.remove("prac");
    if (ph0) $("cvQ").placeholder = ph0;
    return oc && oc.apply(this, arguments);
  };
  window.openPrac = open;
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
