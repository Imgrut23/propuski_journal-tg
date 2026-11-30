/* «Осталось N пар» под датой в дневнике (только для сегодняшнего дня).
   Данные кладёт diary.js в #day-glance (data-ends — минуты окончания пар, data-tod — сегодня ли это). */
(function () {
  "use strict";
  var el = null;
  function word(n) {
    var a = n % 10, b = n % 100;
    if (a === 1 && b !== 11) return "пара";
    return a >= 2 && a <= 4 && (b < 10 || b >= 20) ? "пары" : "пар";
  }
  function hm(m) { return ("0" + Math.floor(m / 60)).slice(-2) + ":" + ("0" + (m % 60)).slice(-2); }
  function ensure() {
    var g = document.getElementById("day-glance");
    if (!g) return null;
    if (el && el.isConnected) return el;
    el = document.getElementById("pairsLeft");
    if (!el) {
      el = document.createElement("div");
      el.id = "pairsLeft";
      el.setAttribute("aria-live", "polite");
      var t = g.closest(".week-title") || g;
      t.parentNode.insertBefore(el, t.nextSibling);
    }
    return el;
  }
  function upd() {
    var g = document.getElementById("day-glance"), e = ensure();
    if (!g || !e) return;
    var ends = [];
    try { ends = JSON.parse(g.dataset.ends || "[]"); } catch (x) {}
    if (g.dataset.tod !== "1" || !ends.length) { e.hidden = true; return; }
    var d = new Date(), m = d.getHours() * 60 + d.getMinutes() + d.getSeconds() / 60;
    var total = ends.length, left = ends.filter(function (x) { return x > m; }).length;
    var last = Math.max.apply(null, ends), txt;
    if (!left) txt = "Пары на сегодня закончились";
    else if (left === total) txt = "Впереди " + left + " " + word(left) + " · конец в " + hm(last);
    else txt = "Осталось " + left + " из " + total + " · конец в " + hm(last);
    e.classList.toggle("done", !left);
    if (e.textContent !== txt) e.textContent = txt;
    e.hidden = false;
  }
  window.__pairsLeft = upd;
  setInterval(upd, 20000);
  document.addEventListener("visibilitychange", function () { if (!document.hidden) upd(); });
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", upd); else upd();
})();
