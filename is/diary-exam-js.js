// ── diaryExamJs ──
(function() {
  "use strict";
  var y = { "\u0443\u0433\u043E\u043B\u043E\u0432\u043D\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 0, \u043A\u0440\u0438\u043C\u0438\u043D\u0430\u043B\u0438\u0441\u0442\u0438\u043A\u0430: 30, "\u043D\u0430\u043B\u043E\u0433\u043E\u0432\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 52, \u0444\u0438\u0437\u043A\u0443\u043B\u044C\u0442\u0443\u0440\u0430: 96, "\u0442\u0430\u043C\u043E\u0436\u0435\u043D\u043D\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 150, "\u0445\u043E\u0437\u044F\u0439\u0441\u0442\u0432\u0435\u043D\u043D\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 186, "\u0433\u0440\u0430\u0436\u0434\u0430\u043D\u0441\u043A\u043E\u0435 \u043F\u0440\u0430\u0432\u043E": 214, "\u0433\u0440\u0430\u0436\u0434\u0430\u043D\u0441\u043A\u0438\u0439 \u043F\u0440\u043E\u0446\u0435\u0441\u0441": 254, "\u0443\u0433\u043E\u043B\u043E\u0432\u043D\u044B\u0439 \u043F\u0440\u043E\u0446\u0435\u0441\u0441": 290, \u043A\u0440\u0438\u043C\u0438\u043D\u043E\u043B\u043E\u0433\u0438\u044F: 326 }, N = { \u0417\u0430\u0447\u0451\u0442: "\u{1F4DD}", \u042D\u043A\u0437\u0430\u043C\u0435\u043D: "\u{1F393}", \u041A\u043E\u043D\u0441\u0443\u043B\u044C\u0442\u0430\u0446\u0438\u044F: "\u{1F4AC}" }, Y = ["mon", "tue", "wed", "thu", "fri", "sat"];
  function o(t) {
    return String(t || "").toLowerCase().replace(/\([^)]*\)/g, " ").replace(/ё/g, "\u0435").replace(/\s+/g, " ").trim();
  }
  function b(t) {
    var e = o(t), r;
    for (r in y) if (o(r) === e || e.indexOf(o(r)) === 0) return y[r];
    for (var s = 0, a = 0; a < e.length; a++) s = (s * 31 + e.charCodeAt(a)) % 360;
    return s;
  }
  function u(t) {
    return String(t).replace(/[&<>"']/g, function(e) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[e];
    });
  }
  function E(t) {
    var e = /(\d{1,2})[:.](\d{2})/.exec(t || "");
    return e ? +e[1] * 60 + +e[2] : null;
  }
  function $(t) {
    return t.getFullYear() + "-" + String(t.getMonth() + 1).padStart(2, "0") + "-" + String(t.getDate()).padStart(2, "0");
  }
  function k(t) {
    var e = t % 100, r = e % 10;
    return e > 10 && e < 20 ? "\u0434\u043D\u0435\u0439" : r === 1 ? "\u0434\u0435\u043D\u044C" : r > 1 && r < 5 ? "\u0434\u043D\u044F" : "\u0434\u043D\u0435\u0439";
  }
  function z(t) {
    var e = /panel-[^-]+-(\w+)-(\d+)/.exec(t.className);
    if (!e) return null;
    var r = Y.indexOf(e[1]);
    return r < 0 ? null : $(new Date(2026, 7, 31 + +e[2] * 7 + r));
  }
  function F(t) {
    var e = /* @__PURE__ */ new Date(), r = new Date(e.getFullYear(), e.getMonth(), e.getDate()), s = t.split("-"), a = Math.round((new Date(+s[0], s[1] - 1, +s[2]) - r) / 864e5);
    return a < 0 ? "" : a === 0 ? "\u0441\u0435\u0433\u043E\u0434\u043D\u044F" : a === 1 ? "\u0437\u0430\u0432\u0442\u0440\u0430" : "\u0447\u0435\u0440\u0435\u0437 " + a + " " + k(a);
  }
  function q(t) {
    var e = F(t[0]);
    return '<div class="xnote">' + (e ? '<span class="xleft">' + e + "</span>" : "") + (t[5] ? '<span class="xwarn">\u0434\u0430\u0442\u0430 \u0442\u0440\u0435\u0431\u0443\u0435\u0442 \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u044F</span>' : "") + "</div>";
  }
  function P(t) {
    var e = [], r = [];
    return String(t || "").split(" \xB7 ").forEach(function(s) {
      (/^(ауд|л\/з|спортзал)/i.test(s.trim()) ? e : r).push(s.trim());
    }), { loc: e, tch: r.join(" \xB7 ") };
  }
  function C(t) {
    var e = t.querySelector(".lesson-time b");
    return e ? E(e.textContent) : null;
  }
  function h(t) {
    var e = t.querySelector(".subject");
    return e ? e.textContent.replace(/^\s*\d{1,2}[.:]\d{2}\s+/, "").replace(/\s+(диф\.?\s*)?зач[её]т\s*$/i, "").trim() : "";
  }
  function U() {
    try {
      return GROUP;
    } catch {
      return "4501";
    }
  }
  function j() {
    var t = document.getElementById("schedule");
    if (t) {
      var e = t.querySelector(".panel");
      if (!(!e || e.dataset.hzx)) {
        e.dataset.hzx = "1";
        var r = null;
        try {
          r = z(e);
        } catch {
        }
        var s = ((window.HZ_EXAMS || {})[U()] || []).filter(function(n) {
          return n[0] === r;
        }), a = e.querySelector(".lessons");
        if (s.length && !a) {
          a = document.createElement("div"), a.className = "lessons";
          var L = e.querySelector(".no-data");
          L && L.remove(), e.appendChild(a);
        }
        s.forEach(function(n) {
          var d = E(n[1]), H = /[–-]\s*(\d{1,2}[:.]\d{2})/.exec(n[1]), G = b(n[3]), c = P(n[4]), w = a ? [].slice.call(a.querySelectorAll(".lesson-card")) : [], l = null;
          if (w.forEach(function(i) {
            !l && C(i) === d && (o(h(i)).indexOf(o(n[3])) === 0 || o(n[3]).indexOf(o(h(i))) === 0) && (l = i);
          }), l) {
            l.classList.add("exam-card");
            var T = l.querySelector(".subject");
            T && (T.textContent = n[3]);
            var p = l.querySelector(".lesson-meta");
            if (p) {
              var B = p.querySelector(".badge");
              B && B.remove(), p.insertAdjacentHTML("afterbegin", '<span class="badge xk-' + n[2] + '">' + n[2] + "</span>");
            }
            var x = l.querySelector(".lesson-body");
            x && (c.tch && l.textContent.indexOf(c.tch.split(" ")[0]) < 0 && x.insertAdjacentHTML("beforeend", '<div class="details">' + u(c.tch + (c.loc.length ? " \xB7 " + c.loc.join(" \xB7 ") : "")) + "</div>"), x.insertAdjacentHTML("beforeend", q(n)));
            return;
          }
          var f = document.createElement("div");
          f.className = "card lesson-card exam-card", f.dataset.exam = "1", f.innerHTML = '<div class="lesson-time"><span class="xic">' + (N[n[2]] || "") + "</span><b>" + u(n[1].split(/[–-]/)[0].replace(/^0/, "")) + "</b>" + (H ? "<i>" + u(H[1].replace(/^0/, "")) + "</i>" : "") + '</div><div class="lesson-body"><p class="subject">' + u(n[3]) + '</p><div class="lesson-meta"><span class="badge xk-' + n[2] + '">' + n[2] + "</span>" + (c.loc.length ? '<span class="lesson-location">' + c.loc.map(u).join(" \xB7 ") + "</span>" : "") + "</div>" + (c.tch ? '<div class="details">' + u(c.tch) + "</div>" : "") + q(n) + "</div>";
          var v = null;
          if (w.some(function(i) {
            var I = C(i);
            return I !== null && I > d ? (v = i, true) : false;
          }), v) {
            var S = v.previousElementSibling;
            S && S.classList.contains("dv-gap") && (v = S), a.insertBefore(f, v);
          } else a.appendChild(f);
        }), [].forEach.call(e.querySelectorAll(".lesson-card"), function(n) {
          n.style.setProperty("--sh", b(h(n))), n.dataset.sh = "1";
        });
        var m = document.getElementById("day-glance");
        if (m && s.length) {
          var A = [], D = {};
          s.forEach(function(n) {
            var d = n[2].toLowerCase();
            D[d] || (D[d] = 1, A.push(d));
          });
          var g = m.textContent, O = A.join(", ");
          m.textContent = / · занятий нет$/.test(g) ? g.replace(/ занятий нет$/, O) : g + " \xB7 " + O;
        }
      }
    }
  }
  var M = document.getElementById("schedule");
  if (M) {
    new MutationObserver(function() {
      try {
        j();
      } catch {
      }
    }).observe(M, { childList: true });
    try {
      j();
    } catch {
    }
  }
})();
