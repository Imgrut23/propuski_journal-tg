// ── netJs ──
(function() {
  "use strict";
  const s = (t) => document.getElementById(t), v = (t) => {
    try {
      window.hzToast && hzToast(t);
    } catch {
    }
  }, m = "absence:q", n = () => {
    try {
      return JSON.parse(lsGet(m) || "[]");
    } catch {
      return [];
    }
  }, f = (t) => lsSet(m, JSON.stringify(t));
  let c = false, u = false, p = 0, g = 0, k = 0;
  async function b(t) {
    const e = await fetch(t.u, { method: t.v === null ? "DELETE" : "PUT", body: t.v === null ? void 0 : JSON.stringify(t.v) });
    if (!e.ok) throw new Error("http " + e.status);
  }
  async function l() {
    if (c) return;
    c = true;
    const t = n().length;
    o();
    try {
      for (; n().length; ) {
        if (!navigator.onLine) {
          u = true;
          break;
        }
        try {
          await b(n()[0]);
        } catch {
          u = true;
          break;
        }
        const e = n();
        e.shift(), f(e), u = false, p = Date.now();
      }
      t && !n().length && (g = Date.now() + 2600);
    } finally {
      c = false, o();
    }
  }
  const D = window.net;
  window.net = function(t, e) {
    if (!DB_URL) return D.apply(this, arguments);
    const d = { u: base() + t + ".json", v: e === void 0 ? null : e }, i = n().filter((a, r) => a.u !== d.u || r === 0 && c);
    return i.push(d), f(i), o(), l();
  };
  const T = window.pull;
  window.pull = async function() {
    if (!(n().length && (await l(), n().length))) return T.apply(this, arguments);
  }, addEventListener("online", () => {
    o(), l();
  }), addEventListener("offline", o), document.addEventListener("visibilitychange", () => {
    document.hidden || l();
  }), setInterval(() => {
    !document.hidden && n().length && l();
  }, 8e3), addEventListener("beforeunload", (t) => {
    n().length && (t.preventDefault(), t.returnValue = "");
  });
  const w = s("netPill"), E = s("npBtn"), y = s("npPop");
  function h(t) {
    y.hidden = !t, E.setAttribute("aria-expanded", t ? "true" : "false");
  }
  function o() {
    if (!w) return;
    const t = n().length, e = navigator.onLine, d = Date.now() < g;
    let i = "", a = "", r = "";
    t ? e ? u && !c ? (i = "", a = "\u0421\u0435\u0440\u0432\u0435\u0440 \u043D\u0435 \u043E\u0442\u0432\u0435\u0447\u0430\u0435\u0442 \xB7 " + t, r = "\u0421\u0435\u0440\u0432\u0435\u0440 \u043D\u0435 \u043E\u0442\u0432\u0435\u0447\u0430\u0435\u0442. \u0416\u0434\u0443\u0442 \u043E\u0442\u043F\u0440\u0430\u0432\u043A\u0438: " + t) : (i = "busy", a = "\u041E\u0442\u043F\u0440\u0430\u0432\u043B\u044F\u044E \xB7 " + t, r = "\u041E\u0442\u043F\u0440\u0430\u0432\u043B\u044F\u044E: " + t) : (i = "off", a = "\u041D\u0435\u0442 \u0441\u0435\u0442\u0438 \xB7 \u0436\u0434\u0443\u0442 " + t, r = "\u041D\u0435\u0442 \u0441\u0435\u0442\u0438. \u0416\u0434\u0443\u0442 \u043E\u0442\u043F\u0440\u0430\u0432\u043A\u0438: " + t) : e ? d && (i = "ok", a = "\u0412\u0441\u0451 \u043E\u0442\u043F\u0440\u0430\u0432\u043B\u0435\u043D\u043E \u2713", r = "\u0412\u0441\u0451 \u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u043E \u043D\u0430 \u0441\u0435\u0440\u0432\u0435\u0440\u0435") : (i = "off", a = "\u041D\u0435\u0442 \u0441\u0435\u0442\u0438", r = "\u041D\u0435\u0442 \u0441\u0435\u0442\u0438. \u0412\u0441\u0451, \u0447\u0442\u043E \u0432\u044B \u043E\u0442\u043C\u0435\u0442\u0438\u0442\u0435, \u0441\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u0441\u044F \u043D\u0430 \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0435.");
    const L = !!a;
    if (w.className = (L ? "on " : "") + i, L) {
      s("npTxt").textContent = a;
      const S = p ? " \xB7 \u043F\u043E\u0441\u043B\u0435\u0434\u043D\u044F\u044F \u043E\u0442\u043F\u0440\u0430\u0432\u043A\u0430 \u0432 " + new Date(p).toLocaleTimeString("ru-RU", { hour: "2-digit", minute: "2-digit" }) : "";
      s("npState").textContent = r + (t ? "" : S), s("npDrop").disabled = !t;
    } else h(false);
    clearTimeout(k), d && !t && (k = setTimeout(o, g - Date.now() + 50));
  }
  E.onclick = (t) => {
    t.stopPropagation(), h(y.hidden);
  }, document.addEventListener("click", (t) => {
    !y.hidden && !w.contains(t.target) && h(false);
  }), document.addEventListener("keydown", (t) => {
    t.key === "Escape" && h(false);
  }), s("npSync").onclick = async () => {
    v("\u041E\u0442\u043F\u0440\u0430\u0432\u043B\u044F\u044E\u2026"), await l(), v(n().length ? "\u041D\u0435 \u0432\u044B\u0448\u043B\u043E, \u043F\u043E\u043F\u0440\u043E\u0431\u0443\u0435\u043C \u043F\u043E\u0437\u0436\u0435" : "\u0412\u0441\u0451 \u043E\u0442\u043F\u0440\u0430\u0432\u043B\u0435\u043D\u043E \u2713");
  }, s("npDrop").onclick = () => {
    const t = n().length;
    t && confirm("\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0438\u0437 \u043E\u0447\u0435\u0440\u0435\u0434\u0438 " + t + " \u043D\u0435\u043E\u0442\u043F\u0440\u0430\u0432\u043B\u0435\u043D\u043D\u044B\u0445 \u0437\u0430\u043F\u0438\u0441\u0435\u0439? \u041E\u043D\u0438 \u043F\u0440\u043E\u043F\u0430\u0434\u0443\u0442 \u0431\u0435\u0437\u0432\u043E\u0437\u0432\u0440\u0430\u0442\u043D\u043E.") && (f([]), o());
  }, setInterval(() => {
    try {
      o();
    } catch {
    }
  }, 2e3), o();
})();
