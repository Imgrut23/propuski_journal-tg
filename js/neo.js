/* «Новый вид»: переключатель интерфейса Новый / Классический.
   Класс html.neo ставится ещё в <head> (inline-скрипт), чтобы не было вспышки старого вида.
   Хранится в localStorage "absence:neo": "1" — новый (по умолчанию), "0" — классический. */
(function () {
  "use strict";
  var K = "absence:neo", root = document.documentElement;
  /* значения: "1" — новый, "g" — новый «жидкое стекло», "0" — классический */
  function get() { try { return localStorage.getItem(K) || "1"; } catch (e) { return "1"; } }
  function mode() { return root.classList.contains("neo-glass") ? "g" : root.classList.contains("neo") ? "1" : "0"; }
  function setCls(v) { root.classList.toggle("neo", v !== "0"); root.classList.toggle("neo-glass", v === "g"); }
  function apply(v) {
    v = v === true ? "1" : v === false ? "0" : v === "glass" ? "g" : String(v);
    setCls(v);
    try { localStorage.setItem(K, v); } catch (e) {}
    paint();
    try { window.dispatchEvent(new Event("resize")); } catch (e) {}
  }
  var boxes = [];
  function paint() {
    var m = mode();
    boxes.forEach(function (b) {
      b.querySelectorAll("button[data-neo]").forEach(function (x) { x.setAttribute("aria-pressed", String(x.dataset.neo === m)); });
    });
  }
  function card(title, sub, v, preview) {
    var b = document.createElement("button");
    b.type = "button"; b.dataset.neo = v;
    b.innerHTML = '<span class="neo-pv ' + preview + '"><i></i><i></i><i></i></span><b></b><small></small>';
    b.querySelector("b").textContent = title; b.querySelector("small").textContent = sub;
    b.onclick = function () { apply(v); };
    return b;
  }
  function box() {
    boxes = boxes.filter(function (b) { return b.isConnected; });
    var w = document.createElement("div");
    w.className = "neo-pick";
    var h = document.createElement("div"); h.className = "neo-pick-h"; h.textContent = "Вид интерфейса";
    var g = document.createElement("div"); g.className = "neo-pick-g";
    g.appendChild(card("Новый", "Свежий дизайн", "1", "pv-new"));
    g.appendChild(card("Классический", "Как раньше", "0", "pv-old"));
    g.appendChild(card("Жидкое стекло", "Прозрачные блики и размытие", "g", "pv-glass"));
    w.appendChild(h); w.appendChild(g); boxes.push(w); paint();
    return w;
  }
  function inject() {
    /* блок «Вид интерфейса» — первым в экране «Тема» (ios-page[data-id=theme]) */
    var pg = document.querySelector('#stSheet .ios-page[data-id="theme"]');
    if (!pg) return;
    var have = pg.querySelector(":scope > .neo-pick");
    document.querySelectorAll(".neo-pick").forEach(function (x) { if (x !== have) x.remove(); });
    if (!have) pg.insertBefore(box(), pg.firstChild);
  }
  /* журнал выключен — «Обозначения» убираем и из настроек (кнопка/строка с таким текстом) */
  function legendOff() {
    if (!root.classList.contains("journal-off")) return;
    document.querySelectorAll("#stSheet button,#stSheet .st-r,#stSheet li,#stSheet a").forEach(function (el) {
      if ((el.textContent || "").replace(/[^\p{L}]/gu, "").toLowerCase() === "обозначения") el.classList.add("neo-no-legend");
    });
  }
  var q = 0;
  new MutationObserver(function () { if (q) return; q = setTimeout(function () { q = 0; inject(); legendOff(); }, 60); })
    .observe(document.body || document.documentElement, { childList: true, subtree: true });
  document.addEventListener("click", function (e) { if (e.target.closest && e.target.closest("#stTile")) setTimeout(function () { inject(); legendOff(); }, 80); });
  window.NeoUI = { set: apply, get: mode };
  setCls(get());
  inject();
})();
