// ── examNextJs ──
(function() {
  "use strict";
  var d = document, MON = ["\u044F\u043D\u0432", "\u0444\u0435\u0432", "\u043C\u0430\u0440", "\u0430\u043F\u0440", "\u043C\u0430\u044F", "\u0438\u044E\u043D", "\u0438\u044E\u043B", "\u0430\u0432\u0433", "\u0441\u0435\u043D", "\u043E\u043A\u0442", "\u043D\u043E\u044F", "\u0434\u0435\u043A"], WD = ["\u0432\u0441", "\u043F\u043D", "\u0432\u0442", "\u0441\u0440", "\u0447\u0442", "\u043F\u0442", "\u0441\u0431"];
  function pl(n) {
    var a = n % 100, b = a % 10;
    return a > 10 && a < 20 ? "\u0434\u043D\u0435\u0439" : b === 1 ? "\u0434\u0435\u043D\u044C" : b > 1 && b < 5 ? "\u0434\u043D\u044F" : "\u0434\u043D\u0435\u0439";
  }
  function grp() {
    try {
      return GROUP;
    } catch (e) {
      return "4501";
    }
  }
  function parse(e) {
    var m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(e[0]), t = /(\d{1,2})[:.](\d{2})/.exec(e[1] || "");
    if (!m) return null;
    var hh = t ? +t[1] : 0, mm = t ? +t[2] : 0;
    return { e, at: new Date(+m[1], +m[2] - 1, +m[3], hh, mm), day: new Date(+m[1], +m[2] - 1, +m[3]), t: t ? +t[1] + ":" + t[2] : "" };
  }
  function esc(x) {
    return String(x).replace(/[&<>"]/g, function(c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c];
    });
  }
  function ensure() {
    var el = d.getElementById("examNext");
    if (el) return el;
    var sb = d.getElementById("status-bar");
    if (!sb || !sb.parentNode) return null;
    var w = d.createElement("div");
    w.id = "dvUnit";
    w.className = "card";
    sb.parentNode.insertBefore(w, sb);
    w.appendChild(sb);
    el = d.createElement("div");
    el.id = "examNext";
    el.className = "hidden";
    w.appendChild(el);
    var open = false;
    try {
      open = localStorage.getItem("absence:dvOpen") === "1";
    } catch (_) {
    }
    function set(v) {
      w.classList.toggle("open", v);
      w.setAttribute("aria-expanded", v ? "true" : "false");
      try {
        localStorage.setItem("absence:dvOpen", v ? "1" : "0");
      } catch (_) {
      }
    }
    var hd = d.createElement("span");
    hd.className = "dv-handle";
    hd.setAttribute("aria-hidden", "true");
    w.appendChild(hd);
    w.setAttribute("role", "button");
    w.setAttribute("tabindex", "0");
    w.setAttribute("aria-label", "\u0420\u0430\u0437\u0432\u0435\u0440\u043D\u0443\u0442\u044C \u0438\u043B\u0438 \u0441\u0432\u0435\u0440\u043D\u0443\u0442\u044C \u043F\u043B\u0430\u0448\u043A\u0443");
    set(open);
    w.addEventListener("click", function(e) {
      if (e.target.closest && e.target.closest("a,button")) return;
      set(!w.classList.contains("open"));
    });
    w.addEventListener("keydown", function(e) {
      if (e.key === "Enter" || e.key === " ") {
        e.preventDefault();
        set(!w.classList.contains("open"));
      }
    });
    return el;
  }
  function paint() {
    var el = ensure();
    if (!el) return;
    var list = ((window.HZ_EXAMS || {})[grp()] || []).filter(function(e) {
      return e[2] !== "\u041A\u043E\u043D\u0441\u0443\u043B\u044C\u0442\u0430\u0446\u0438\u044F";
    }).map(parse).filter(Boolean), now = /* @__PURE__ */ new Date();
    var up = list.filter(function(x) {
      return x.at >= now || x.day >= new Date(now.getFullYear(), now.getMonth(), now.getDate()) && x.at.getHours() === 0;
    }).sort(function(a, b) {
      return a.at - b.at;
    });
    if (!up.length) {
      el.classList.add("hidden");
      return;
    }
    var n = up[0], prep = window.ansId && window.ansId(n.e[3]), today = new Date(now.getFullYear(), now.getMonth(), now.getDate()), diff = Math.round((n.day - today) / 864e5), big = diff <= 0 ? "\u0441\u0435\u0433\u043E\u0434\u043D\u044F" : diff === 1 ? "\u0437\u0430\u0432\u0442\u0440\u0430" : "\u0447\u0435\u0440\u0435\u0437 " + diff + " " + pl(diff), when = WD[n.day.getDay()] + ", " + n.day.getDate() + " " + MON[n.day.getMonth()] + (n.t ? " \xB7 " + n.t : ""), next = up[1] ? "\u0414\u0430\u043B\u044C\u0448\u0435: " + esc(up[1].e[3]) + " \u2014 " + up[1].day.getDate() + " " + MON[up[1].day.getMonth()] : "";
    el.classList.toggle("urgent", diff <= 3);
    var html = '<div class="en-c"><span class="en-cs">' + (n.e[2] === "\u042D\u043A\u0437\u0430\u043C\u0435\u043D" ? "\u042D\u043A\u0437\u0430\u043C\u0435\u043D" : "\u0417\u0430\u0447\u0451\u0442") + '</span><span class="en-cn">' + esc(n.e[3]) + " \xB7 " + big + '</span></div><div class="en-l"><div class="en-k">\u0411\u043B\u0438\u0436\u0430\u0439\u0448\u0438\u0439 ' + (n.e[2] === "\u042D\u043A\u0437\u0430\u043C\u0435\u043D" ? "\u044D\u043A\u0437\u0430\u043C\u0435\u043D" : "\u0437\u0430\u0447\u0451\u0442") + '</div><div class="en-s">' + esc(n.e[3]) + "</div>" + (next ? '<div class="en-n">' + next + "</div>" : "") + (prep ? '<button type="button" class="en-prep" data-id="' + prep + '">Готовиться ›</button>' : "") + '</div><div class="en-r"><div class="en-d">' + big + '</div><div class="en-w">' + when + '</div></div><span class="en-ch" aria-hidden="true">\u25BE</span>';
    if (el._h !== html) {
      el._h = html;
      el.innerHTML = html;
    }
    el.classList.remove("hidden");
  }
  d.addEventListener("click", function(e) {
    var b = e.target.closest && e.target.closest(".en-prep");
    if (b && window.openAnswers) { e.stopPropagation(); window.openAnswers(b.getAttribute("data-id")); }
  }, true);
  function go() {
    paint();
    setTimeout(paint, 1200);
    setTimeout(paint, 4e3);
    setInterval(paint, 6e4);
    ["diaryMini", "schedBtn"].forEach(function(i) {
      var b = d.getElementById(i);
      b && b.addEventListener("click", function() {
        setTimeout(paint, 100);
      });
    });
  }
  d.readyState === "loading" ? d.addEventListener("DOMContentLoaded", go) : go();
})();
