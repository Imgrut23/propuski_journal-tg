// ── markStructJs ──
(function() {
  "use strict";
  var f = function(n) {
    return document.getElementById(n);
  }, m = ["\u041F\u041D", "\u0411", "\u0423\u041F", "\u041D", "\u0421\u0411", "\u041E\u041C", "\u0426", "\u041F\u0420"], q = { \u041F\u041D: "\u041F\u0440\u043E\u0433\u0443\u043B, \u043F\u0440\u0438\u0447\u0438\u043D\u0430 \u043D\u0435\u0438\u0437\u0432\u0435\u0441\u0442\u043D\u0430", \u0411: "\u0411\u043E\u043B\u0435\u0437\u043D\u044C", \u0423\u041F: "\u041F\u043E \u0437\u0430\u044F\u0432\u043B\u0435\u043D\u0438\u044E", \u041D: "\u041D\u0435 \u0431\u0443\u0434\u0435\u0442 \u043D\u0430 \u043F\u0430\u0440\u0435", \u0421\u0411: "\u0421\u043F\u043E\u0440\u0442\u0438\u0432\u043D\u044B\u0435 \u0441\u0431\u043E\u0440\u044B", \u041E\u041C: "\u041E\u0431\u0449\u0435\u0441\u0442\u0432\u0435\u043D\u043D\u044B\u0435 \u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u044F", \u0426: "\u0426\u041A\u0412\u0420", \u041F\u0420: "\u041F\u0440\u0438\u0441\u0443\u0442\u0441\u0442\u0432\u043E\u0432\u0430\u043B, \u043D\u0435 \u0443\u0447\u0430\u0441\u0442\u0432\u043E\u0432\u0430\u043B" }, r = null, s = null;
  function O(n) {
    return String(n).replace(/[&<>"']/g, function(t) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[t];
    });
  }
  function x(n) {
    var t = f("markSum");
    if (!t) {
      t = document.createElement("div"), t.id = "markSum";
      var a = n.querySelector(".scroll");
      n.insertBefore(t, a);
    }
    return t;
  }
  function S() {
    var n = f("tbl");
    if (!(!n || !n.tBodies[0])) {
      var t = n.tBodies[0], a = f("date").value, H = n.closest(".card");
      if (t.querySelector(".grp-h") || !t.rows.length) {
        if (!t.rows.length) {
          var M = f("markSum");
          M && (M.innerHTML = "");
        }
        return;
      }
      var i = [];
      [].slice.call(t.rows).forEach(function(e) {
        e.dataset.k ? i.push({ tr: e, ed: null }) : i.length && (i[i.length - 1].ed = e);
      });
      var E = {};
      m.forEach(function(e) {
        E[e] = [];
      }), i.forEach(function(e) {
        for (var o = e.tr.cells[0].textContent, l = getMark(a, o), d = l ? pairsOf(l) : [], L = "\u041F\u0420", v = 0; v < m.length; v++) if (d.indexOf(m[v]) >= 0) {
          L = m[v];
          break;
        }
        var A = '<div class="pr">' + [0, 1, 2, 3].map(function(g) {
          var p = d[g] || "";
          return '<span class="pc pc-' + (p || "0") + '" title="' + (g + 1) + " \u043F\u0430\u0440\u0430" + (p ? " \u2014 " + p : " \u2014 \u043D\u0430 \u043F\u0430\u0440\u0435") + '"><i>' + (g + 1) + "</i>" + (p || "\u2713") + "</span>";
        }).join("") + "</div>", u = e.tr.cells[1];
        if (u) {
          var I = u.firstElementChild && u.firstElementChild.tagName === "DIV" ? u.firstElementChild : u, c = [].slice.call(I.childNodes).filter(function(g) {
            return g.nodeType === 3;
          })[0];
          if (c) {
            var T = c.textContent, C = /·\s*(\d+)\s*ч\s*$/.exec(T), k = /причина:\s*([^)]*)\)/.exec(T);
            if (c.textContent = (C ? C[1] + " \u0447" : "") + (k ? (C ? " \xB7 " : "") + "\u043F\u0440\u0438\u0447\u0438\u043D\u0430: " + k[1] : ""), !c.textContent) c.remove();
            else {
              var y = document.createElement("div");
              y.className = "ms-note", y.textContent = c.textContent, c.replaceWith(y);
            }
          }
          u.insertAdjacentHTML("afterbegin", A);
        }
        e.tr.dataset.g = L, E[L].push(e);
      });
      var N = db.students.length, w = i.length;
      s && s.disconnect(), t.innerHTML = "";
      var B = [];
      m.forEach(function(e) {
        var o = E[e];
        if (o.length) {
          B.push([e, o.length]);
          var l = document.createElement("tr");
          l.className = "grp-h", l.dataset.g = e, l.innerHTML = '<td colspan="3"><span class="gp gp-' + e + '">' + e + '</span><span class="gn">' + q[e] + '</span><b class="gc">' + o.length + "</b></td>", t.appendChild(l), o.forEach(function(d) {
            t.appendChild(d.tr), d.ed && t.appendChild(d.ed);
          });
        }
      });
      var j = x(H);
      j.innerHTML = B.map(function(e) {
        return '<button type="button" class="ms ms-' + e[0] + (r === e[0] ? " on" : "") + '" data-g="' + e[0] + '">' + e[0] + " <b>" + e[1] + "</b></button>";
      }).join("") + '<span class="ms-free">\u0431\u0435\u0437 \u043E\u0442\u043C\u0435\u0442\u043E\u043A: <b>' + Math.max(0, N - w) + "</b></span>", b(), s && s.observe(t, { childList: true });
    }
  }
  function b() {
    var n = f("tbl").tBodies[0];
    [].forEach.call(n.rows, function(a) {
      a.classList.toggle("ms-off", !!r && a.dataset.g !== r && a.dataset.k !== void 0 || !!r && a.classList.contains("grp-h") && a.dataset.g !== r);
    });
    var t = null;
    [].forEach.call(n.rows, function(a) {
      if (a.dataset.g) {
        t = a.dataset.g;
        return;
      }
      a.classList.toggle("ms-off", !!r && t !== r);
    });
  }
  document.addEventListener("click", function(n) {
    var t = n.target.closest && n.target.closest("#markSum .ms");
    t && (r = r === t.dataset.g ? null : t.dataset.g, [].forEach.call(document.querySelectorAll("#markSum .ms"), function(a) {
      a.classList.toggle("on", a.dataset.g === r);
    }), b());
  });
  var h = document.querySelector("#tbl tbody");
  if (h) {
    s = new MutationObserver(function() {
      try {
        S();
      } catch {
        s && s.observe(h, { childList: true });
      }
    }), s.observe(h, { childList: true });
    try {
      S();
    } catch {
    }
  }
})();
