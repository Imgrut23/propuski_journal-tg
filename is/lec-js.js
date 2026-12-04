// ── lecJs ──
(function() {
  "use strict";
  var m = function(e) {
    return document.getElementById(e);
  }, D = ["mon", "tue", "wed", "thu", "fri", "sat"], b = ["\u0432\u0441", "\u043F\u043D", "\u0432\u0442", "\u0441\u0440", "\u0447\u0442", "\u043F\u0442", "\u0441\u0431"];
  function _() {
    if (window.__lecData) return window.__lecData;
    for (var e = "const DATA=[", r = "", a = document.querySelectorAll("script:not([src])"), n = 0; n < a.length; n++) if (a[n].id !== "lecJs" && a[n].textContent.indexOf(e) >= 0) {
      r = a[n].textContent;
      break;
    }
    var i = r.indexOf(e);
    if (i < 0) return null;
    for (var s = i + e.length - 1, l = 0, c = false, t = false, d = -1, u = s; u < r.length; u++) {
      var o = r.charAt(u);
      if (c) t ? t = false : o === "\\" ? t = true : o === '"' && (c = false);
      else if (o === '"') c = true;
      else if (o === "[") l++;
      else if (o === "]" && (l--, !l)) {
        d = u + 1;
        break;
      }
    }
    if (d < 0) return null;
    var f = r.match(/START=new Date\((\d+),\s*(\d+),\s*(\d+)\)/);
    if (!f) return null;
    try {
      window.__lecData = { rows: JSON.parse(r.slice(s, d)), start: new Date(+f[1], +f[2], +f[3]) };
    } catch {
      return null;
    }
    return window.__lecData;
  }
  function v(e) {
    return ("0" + e).slice(-2);
  }
  function h(e) {
    return e.getFullYear() + "-" + v(e.getMonth() + 1) + "-" + v(e.getDate());
  }
  function p() {
    var e = _();
    if (!e) return [];
    var r = typeof GROUP != "undefined" ? GROUP : "4501", a = [];
    return e.rows.forEach(function(n) {
      if (n[0] === r) {
        var i = D.indexOf(n[1]);
        if (!(i < 0)) {
          var s = new Date(e.start.getFullYear(), e.start.getMonth(), e.start.getDate() + n[2] * 7 + i);
          (n[3] || []).forEach(function(l) {
            var c = String(l[0] || ""), t = String(l[4] || "");
            if (c === "\u041B\u0435\u043A\u0446\u0438\u044F" || /Лекция/i.test(t)) {
              var d = t.replace(/<br\s*\/?>/gi, "|"), u = (d.match(/т\.\s*([\d.,\-\/\s]*\d)/i) || [])[1] || "", o = (d.match(/[А-ЯЁ][а-яё-]+\s+[А-ЯЁ]\.\s?[А-ЯЁ]\./) || [])[0] || "", f = (d.match(/Л\/з\s*№?\s*[\d-]+|ауд\.?\s*[\d-]+/i) || [])[0] || "", y = String(l[2] || "").replace(/<br\s*\/?>/gi, "").replace(/\./g, ":"), M = parseInt(l[1], 10) || 0;
              a.push({ d: h(s), dt: s, num: M, time: y.split("\u2013")[0], subj: String(l[3] || "").replace(/\s+т\.\s*[\d.,\-\/\s]*\d.*$/i, "").trim(), top: u.replace(/\s+/g, ""), teach: o, room: f.replace(/\s+/g, " ") });
            }
          });
        }
      }
    }), a.sort(function(n, i) {
      return n.d < i.d ? -1 : n.d > i.d ? 1 : n.num - i.num;
    }), a;
  }
  window.__lecBuild = p;
  var g = 14;
  function w() {
    var e = m("lecBody");
    if (e) {
      var r = p(), a = h(/* @__PURE__ */ new Date()), n = r.filter(function(t) {
        return t.d >= a;
      });
      if (!n.length) {
        e.innerHTML = '<p class="mute" style="text-align:center;margin:8px 0;font-size:12px">\u041B\u0435\u043A\u0446\u0438\u0439 \u0432\u043F\u0435\u0440\u0435\u0434\u0438 \u043D\u0435\u0442.</p>';
        return;
      }
      var i = n.slice(0, g), s = "", l = "";
      i.forEach(function(t) {
        t.d !== l && (l = t.d, s += '<div class="lec-day' + (t.d === a ? " today" : "") + '">' + b[t.dt.getDay()] + ", " + t.dt.getDate() + "." + v(t.dt.getMonth() + 1) + (t.d === a ? " \xB7 \u0441\u0435\u0433\u043E\u0434\u043D\u044F" : "") + "</div>"), s += '<div class="lec-row"><span class="lec-t">' + esc(t.time) + '</span><div><div class="lec-s">' + esc(t.subj) + '</div><div class="lec-m">' + [t.num ? t.num + " \u043F\u0430\u0440\u0430" : "", t.top ? "\u0442. " + t.top : "", t.teach, t.room].filter(Boolean).map(esc).join(" \xB7 ") + "</div></div></div>";
      }), n.length > i.length && (s += '<button type="button" class="lec-btn" id="lecMore">\u0435\u0449\u0451 (' + (n.length - i.length) + ")</button>"), e.innerHTML = s;
      var c = m("lecMore");
      c && (c.onclick = function() {
        g += 14, w();
      });
    }
  }
  function S() {
    var e = m("schedView");
    if (!(!e || m("lecFold"))) {
      try {
        if (localStorage.getItem("absence:lecFold") !== "1") return;
      } catch {
        return;
      }
      var r = document.createElement("details");
      r.id = "lecFold", r.innerHTML = '<summary>\u043B\u0435\u043A\u0446\u0438\u0438</summary><div class="lec-list" id="lecBody"></div>', e.appendChild(r), r.addEventListener("toggle", function() {
        r.open && (g = 14, w());
      });
    }
  }
  S();
})();
