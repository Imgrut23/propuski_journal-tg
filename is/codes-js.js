// ── codesJs ──
(function() {
  var v = [], x = null, p = {}, h = 40, f = h, b = null, E = 0;
  function d(n) {
    return String(n).toLowerCase().replace(/ё/g, "\u0435");
  }
  function l(n) {
    return String(n).replace(/[&<>"]/g, function(t) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[t];
    });
  }
  var y = null, M = false;
  function S() {
    return y || (y = (async function() {
      try {
        v = JSON.parse(await window.__gz("codes.bin")), v.forEach(function(o) {
          o.idx = o.a.map(function(s) {
            return { n: s[0], t: s[1], x: s[2], tl: d(s[1]), xl: d(s[2]) };
          });
        });
      } catch {
        v = [];
      }
      M = true;
    })(), y);
  }
  var i = function(n) {
    return document.getElementById(n);
  };
  function A(n) {
    return d(n).split(/[^a-zа-я0-9\-]+/).filter(Boolean);
  }
  function Q(n, t) {
    t = t.trim();
    var e = n.idx;
    if (!t) return { list: e.map(function(c) {
      return { a: c };
    }), w: [] };
    var r = d(t).match(/^(?:ст(?:атья|\.)?\s*)?(\d+(?:-\d+)?)\.?$/), o = [];
    if (r) {
      var s = r[1];
      if (e.forEach(function(c) {
        c.n === s && o.push({ a: c, s: 0 });
      }), e.forEach(function(c) {
        c.n !== s && c.n.indexOf(s) === 0 && o.push({ a: c, s: 1 });
      }), o.length) return { list: o, w: [] };
    }
    var a = A(t);
    return a.length ? (e.forEach(function(c) {
      for (var u = 0, g = true, w = 0; w < a.length; w++) {
        var H = c.tl.indexOf(a[w]) >= 0, P = c.xl.indexOf(a[w]) >= 0;
        if (!H && !P) {
          g = false;
          break;
        }
        u += H ? 0 : 1;
      }
      g && o.push({ a: c, s: u, p: d(t).length > 2 && c.xl.indexOf(d(t)) >= 0 ? 0 : 1 });
    }), o.sort(function(c, u) {
      return c.s - u.s || c.p - u.p;
    }), { list: o, w: a }) : { list: [], w: [] };
  }
  function T(n, t) {
    if (!t.length) return l(n);
    var e = l(n);
    return t.forEach(function(r) {
      if (!(r.length < 2)) {
        var o = new RegExp("(" + r.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + ")", "gi");
        e = e.replace(o, "<mark>$1</mark>");
      }
    }), e;
  }
  function V(n, t) {
    if (!t.length) return "";
    for (var e = -1, r = 0; r < t.length && e < 0; r++) e = n.xl.indexOf(t[r]);
    if (e < 0) return "";
    var o = Math.max(0, e - 50), s = Math.min(n.x.length, e + 110);
    return (o ? "\u2026" : "") + n.x.slice(o, s).replace(/\n/g, " ") + (s < n.x.length ? "\u2026" : "");
  }
  function m(n) {
    if (!v.length) {
      i("cvList").innerHTML = '<div class="cv-empty">\u041A\u043E\u0434\u0435\u043A\u0441\u044B \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0436\u0435\u043D\u044B</div>';
      return;
    }
    var t = i("cvQ").value, e = v.filter(function(a) {
      return a.id === x;
    });
    if (!e.length) {
      L();
      return;
    }
    var r = [], o = [];
    if (e.forEach(function(a) {
      var c = Q(a, t);
      o = c.w, c.list.forEach(function(u) {
        u.c = a, r.push(u);
      });
    }), t.trim() && e.length > 1 && r.sort(function(a, c) {
      return (a.s || 0) - (c.s || 0) || (a.p || 0) - (c.p || 0);
    }), b = { list: r, w: o }, i("cvMeta").textContent = e[0].topic + " \xB7 " + (t.trim() ? "\u043D\u0430\u0439\u0434\u0435\u043D\u043E: " : "\u0441\u0442\u0430\u0442\u0435\u0439: ") + r.length, !r.length) {
      i("cvList").innerHTML = '<div class="cv-empty">\u041D\u0438\u0447\u0435\u0433\u043E \u043D\u0435 \u043D\u0430\u0439\u0434\u0435\u043D\u043E</div>';
      return;
    }
    var s = "";
    r.slice(0, f).forEach(function(a, c) {
      var u = a.a, g = V(u, o);
      s += '<button type="button" class="cv-it" data-i="' + c + '"><b><i>\u0421\u0442. ' + l(u.n) + ".</i>" + T(u.t, o) + "</b>" + (g ? '<span class="cv-sn">' + T(g, o) + "</span>" : "") + "</button>";
    }), r.length > f && (s += '<button type="button" class="cv-more" id="cvMore">\u041F\u043E\u043A\u0430\u0437\u0430\u0442\u044C \u0435\u0449\u0451 (' + (r.length - f) + ")</button>"), i("cvList").innerHTML = s, n || (i("cvBody").scrollTop = 0);
  }
  function B(n) {
    var t = b.list[n], e = t.a, r = t.c;
    E = i("cvBody").scrollTop;
    var o = e.x.split(`
`).map(function(u) {
      return "<p>" + T(u, b.w) + "</p>";
    }).join(""), s = r.idx, a = s.indexOf(e);
    i("cvList").innerHTML = '<div class="cv-nav"><button type="button" id="cvBack">\u2190 \u041A \u0441\u043F\u0438\u0441\u043A\u0443</button><button type="button" id="cvPrev"' + (a <= 0 ? " disabled" : "") + ">\u2039 \u0421\u0442. " + (a > 0 ? l(s[a - 1].n) : "") + '</button><button type="button" id="cvNext"' + (a >= s.length - 1 ? " disabled" : "") + ">\u0421\u0442. " + (a < s.length - 1 ? l(s[a + 1].n) : "") + ' \u203A</button></div><div class="cv-art"><h3>\u0421\u0442\u0430\u0442\u044C\u044F ' + l(e.n) + ". " + l(e.t) + "</h3>" + o + "</div>", i("cvBody").scrollTop = 0, i("cvBack").onclick = function() {
      m(true), i("cvBody").scrollTop = E;
    }, i("cvPrev").onclick = function() {
      c(a - 1);
    }, i("cvNext").onclick = function() {
      c(a + 1);
    };
    function c(u) {
      b = { list: [{ a: s[u], c: r }], w: [] }, B(0);
    }
  }
  function $(n) {
    for (var t = (n.topic || "") + " " + (n.name || ""), e = [[/уголовн.*процесс/i, "\u{1F575}\uFE0F"], [/уголовн/i, "\u{1F528}"], [/гражданск.*процесс|судопроизводств/i, "\u{1F3DB}\uFE0F"], [/гражданск/i, "\u{1F4DC}"], [/налогов/i, "\u{1F4B0}"], [/таможен/i, "\u{1F6C3}"], [/админист/i, "\u{1F694}"], [/труд/i, "\u{1F477}"], [/брак|семь/i, "\u{1F46A}"], [/жилищ/i, "\u{1F3E0}"], [/земельн/i, "\u{1F331}"], [/хозяйств/i, "\u{1F3E2}"]], r = 0; r < e.length; r++) if (e[r][0].test(t)) return e[r][1];
    return "\u{1F4D5}";
  }
  function L() {
    x = null;
    var n = i("codesView");
    if (n.classList.add("cv-home"), i("cvTitle").textContent = "\u2696\uFE0F \u041A\u043E\u0434\u0435\u043A\u0441\u044B", i("cvBk").style.display = "none", i("cvQ").value = "", !v.length) {
      i("cvList").innerHTML = '<div class="cv-empty">\u041A\u043E\u0434\u0435\u043A\u0441\u044B \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0436\u0435\u043D\u044B</div>';
      return;
    }
    i("cvList").innerHTML = '<div class="cv-cards">' + v.map(function(t) {
      return '<button type="button" class="cv-card" data-c="' + l(t.id) + '"><i class="cv-ic" aria-hidden="true">' + $(t) + "</i><b>" + l(t.short) + "</b><span>" + l(t.topic) + "</span><em>" + t.a.length + " \u0441\u0442.</em></button>";
    }).join("") + "</div>", i("cvBody").scrollTop = 0;
  }
  function D(n) {
    x = n, f = h;
    var t = v.filter(function(e) {
      return e.id === n;
    })[0];
    t && (i("codesView").classList.remove("cv-home"), i("cvTitle").textContent = t.short + " \xB7 " + t.topic, i("cvBk").style.display = "", i("cvQ").value = "", m(), setTimeout(function() {
      try {
        i("cvQ").focus();
      } catch {
      }
    }, 50));
  }
  function j() {
    var n = v.some(function(t) {
      return p[t.id];
    });
    i("cvTabs").innerHTML = '<button type="button" class="cv-tab' + (n ? "" : " on") + '" data-t="all">\u0412\u0441\u0435</button>' + v.map(function(t) {
      return '<button type="button" class="cv-tab' + (p[t.id] ? " on" : "") + '" data-t="' + l(t.id) + '">' + l(t.topic) + " (" + l(t.short) + ")</button>";
    }).join("");
  }
  var C;
  function O() {
    i("cvClose").onclick = k, i("cvBk").onclick = L, i("cvQ").addEventListener("input", function() {
      clearTimeout(C), C = setTimeout(function() {
        f = h, m();
      }, 150);
    }), i("cvTabs").onclick = function(n) {
      var t = n.target.closest(".cv-tab");
      if (t) {
        var e = t.dataset.t;
        e === "all" ? p = {} : p[e] = !p[e], f = h, j(), m();
      }
    }, i("cvList").onclick = function(n) {
      var t = n.target.closest(".cv-card");
      if (t) {
        D(t.dataset.c);
        return;
      }
      var e = n.target.closest(".cv-it");
      if (e) {
        B(+e.dataset.i);
        return;
      }
      n.target.id === "cvMore" && (f += h * 2, m(true));
    }, document.addEventListener("keydown", function(n) {
      n.key === "Escape" && i("codesView").classList.contains("open") && k();
    });
  }
  function N() {
    var n = i("sheetScrim");
    n && n.classList.contains("open") && n.click();
    var t = i("codesView");
    t.classList.add("open"), t.setAttribute("aria-hidden", "false"), M ? L() : (i("cvList").innerHTML = '<div class="cv-empty">\u0417\u0430\u0433\u0440\u0443\u0437\u043A\u0430 \u043A\u043E\u0434\u0435\u043A\u0441\u043E\u0432\u2026</div>', S().then(function() {
      t.classList.contains("open") && L();
    }));
  }
  function k() {
    var n = i("codesView");
    n.classList.remove("open"), n.setAttribute("aria-hidden", "true");
  }
  window.openCodes = N, window.closeCodes = k, document.readyState === "loading" ? document.addEventListener("DOMContentLoaded", O) : O();
})();
