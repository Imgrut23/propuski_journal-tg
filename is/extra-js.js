// ── extraJs ──
(function() {
  "use strict";
  const n = (t) => document.getElementById(t), I = (t) => {
    const e = new Date(t);
    return pad(e.getDate()) + "." + pad(e.getMonth() + 1) + " " + pad(e.getHours()) + ":" + pad(e.getMinutes());
  }, L = () => !!(me && isHead && !isGuest), d = /* @__PURE__ */ new Set();
  let k = "";
  function E(t, e) {
    const s = getMark(e, t);
    if (!s) return "";
    const c = [...new Set(pairsOf(s).filter(Boolean))];
    return c.length ? c.join("/") : "\u2713";
  }
  function P() {
    if (!n("bulkList")) return;
    const t = d.size;
    n("bulkCnt").textContent = t ? "\u0412\u044B\u0431\u0440\u0430\u043D\u043E: " + t : "\u041E\u0442\u043C\u0435\u0442\u044C\u0442\u0435 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432 \u0433\u0430\u043B\u043E\u0447\u043A\u0430\u043C\u0438", document.querySelectorAll("#bulkCard [data-bk], #bkClear").forEach((e) => e.disabled = !t);
  }
  let M = "";
  function S() {
    const t = norm(M || "");
    return t ? db.students.filter((e) => norm(e).includes(t)) : db.students.slice();
  }
  function p() {
    const t = n("bulkList");
    if (!t || !L() || tab !== "today") return;
    const e = n("date").value, s = db.students.slice();
    [...d].forEach((a) => {
      s.includes(a) || d.delete(a);
    });
    const c = S(), o = s.filter((a) => {
      const i = E(a, e);
      return !i || i === "\u2713";
    }).length, l = n("bulkBadge");
    l && (l.textContent = o, l.classList.toggle("hidden", !o)), n("bulkDate").textContent = (/* @__PURE__ */ new Date(e + "T12:00")).toLocaleDateString("ru-RU", { weekday: "long", day: "numeric", month: "long" });
    const r = e + "|" + (M || "") + "|" + c.map((a) => a + ":" + E(a, e)).join("|");
    if (r !== k) {
      k = r;
      const a = t.scrollTop;
      t.innerHTML = c.length ? c.map((i) => {
        const b = E(i, e);
        return '<label class="bk-row"><input type="checkbox" data-n="' + esc(i) + '"><span class="bk-ck"></span><span class="bk-nm">' + esc(i) + "</span>" + (b && b !== "\u2713" ? '<span class="bk-m' + (b.includes("\u041F\u041D") ? " pn" : "") + '">' + esc(b) + "</span>" : b ? '<span class="bk-m">\u2713</span>' : "") + "</label>";
      }).join("") : '<p class="mute" style="text-align:center;padding:18px 0">\u041D\u0438\u043A\u043E\u0433\u043E \u043D\u0435 \u043D\u0430\u0439\u0434\u0435\u043D\u043E</p>', t.scrollTop = a;
    }
    t.querySelectorAll("input").forEach((a) => {
      a.checked = d.has(a.dataset.n), a.parentElement.classList.toggle("on", a.checked);
    }), P();
  }
  function H(t) {
    if (!L() || !d.size) return;
    const e = n("date").value, s = db.students.filter((c) => d.has(c));
    s.length && (snap(), s.forEach((c) => {
      t === "" ? dropMark(e, c) : writeMark(e, c, Array(4).fill(t), "h", "");
      const o = { p: Array(4).fill(t), msg: "" }, l = t ? hoursOf(o) : 0;
      logAct(t ? "\u0437\u0430 " + fmt(e) + ": " + describe(o, true) + (l ? " (" + l + " \u0447)" : "") + " \xB7 \u043C\u0430\u0441\u0441\u043E\u0432\u043E" : "\u0437\u0430 " + fmt(e) + ": \u0441\u043D\u044F\u043B \u043E\u0442\u043C\u0435\u0442\u043A\u0443 \xB7 \u043C\u0430\u0441\u0441\u043E\u0432\u043E", c);
    }), n("bulkMsg").textContent = (t || "\u041E\u0442\u043C\u0435\u0442\u043A\u0438 \u0441\u043D\u044F\u0442\u044B") + (t ? " \u043F\u043E\u0441\u0442\u0430\u0432\u043B\u0435\u043D\u043E" : "") + ": " + s.length + " \u0447\u0435\u043B. \u041C\u043E\u0436\u043D\u043E \u043E\u0442\u043C\u0435\u043D\u0438\u0442\u044C.", d.clear(), k = "", render());
  }
  n("bulkList").addEventListener("change", (t) => {
    const e = t.target.closest("input[data-n]");
    e && (e.checked ? d.add(e.dataset.n) : d.delete(e.dataset.n), e.parentElement.classList.toggle("on", e.checked), P());
  }), n("bkAll").onclick = () => {
    const t = S(), e = t.every((s) => d.has(s));
    t.forEach((s) => e ? d.delete(s) : d.add(s)), p();
  }, n("bkNone").onclick = () => {
    d.clear(), p();
  }, n("bkFree").onclick = () => {
    d.clear();
    const t = n("date").value;
    S().forEach((e) => {
      const s = E(e, t);
      (!s || s === "\u2713") && d.add(e);
    }), p();
  }, n("bkClear").onclick = () => H(""), document.querySelectorAll("#bulkCard [data-bk]").forEach((t) => t.onclick = () => H(t.dataset.bk));
  function j() {
    n("histBox").classList.add("hidden");
  }
  window.histBtn = function(t) {
    const e = document.createElement("button");
    return e.type = "button", e.className = "hist-btn", e.textContent = "\u0418\u0441\u0442\u043E\u0440\u0438\u044F", e.onclick = (s) => {
      s.stopPropagation(), W(t);
    }, e;
  };
  function W(t) {
    const e = n("date").value, s = "\u0437\u0430 " + fmt(e), c = getMark(e, t), o = Object.values(db.log || {}).filter((r) => r && norm(r.n || "") === norm(t) && String(r.a || "").startsWith(s)).sort((r, a) => r.t - a.t);
    let l;
    if (c) {
      const r = hoursOf(c);
      l = esc(describe(c, true)) + (r ? " (" + r + " \u0447)" : "") + '<div class="mute">' + (c.by === "h" ? "\u041F\u043E\u0441\u0442\u0430\u0432\u0438\u043B(\u0430) \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430" : "\u041F\u043E\u0441\u0442\u0430\u0432\u0438\u043B(\u0430) \u0441\u0442\u0443\u0434\u0435\u043D\u0442") + (c.t ? " \xB7 " + I(c.t) : "") + "</div>";
    } else l = '<span class="mute">\u041E\u0442\u043C\u0435\u0442\u043A\u0438 \u043D\u0435\u0442</span>';
    n("histBody").innerHTML = '<div class="warn" style="margin-top:0"><b>\u0421\u0435\u0439\u0447\u0430\u0441:</b> ' + l + "</div>" + (o.length ? o.map((r) => '<div class="lg-row"><span class="lg-t" style="flex-basis:78px">' + I(r.t) + '</span><div class="lg-b"><b>' + esc(r.w || "?") + "</b> " + esc(String(r.a).slice(s.length).replace(/^:\s*/, "")) + "</div></div>").join("") : '<p class="mute" style="margin:10px 0 0">\u0412 \u043B\u043E\u0433\u0435 \u043D\u0435\u0442 \u0437\u0430\u043F\u0438\u0441\u0435\u0439 \u043F\u043E \u044D\u0442\u043E\u0439 \u043E\u0442\u043C\u0435\u0442\u043A\u0435 (\u043B\u043E\u0433 \u0445\u0440\u0430\u043D\u0438\u0442\u0441\u044F 60 \u0434\u043D\u0435\u0439).</p>'), n("histTitle").textContent = "\u0418\u0441\u0442\u043E\u0440\u0438\u044F \xB7 " + t, n("histDate").textContent = fmt(e), n("legendBox").classList.add("hidden"), n("infoModal").classList.add("hidden"), n("histBox").classList.remove("hidden");
  }
  n("histClose").onclick = j;
  const x = n("rollCall");
  let g = [], u = 0, m = [], h = "", w = 0, C = 0;
  const Z = ["\u0411", "\u0423\u041F", "\u0421\u0411", "\u041E\u041C", "\u041D"];
  function A() {
    const t = g.length, e = u >= t;
    n("rcProg").textContent = t ? e ? "\u0413\u043E\u0442\u043E\u0432\u043E" : u + 1 + " \u0438\u0437 " + t : "", n("rcBar").style.width = (t ? Math.round(u / t * 100) : 100) + "%", n("rcBack").disabled = !m.length, n("rcBtns").style.display = n("rcMore").style.display = e ? "none" : "";
    const s = (/* @__PURE__ */ new Date(h + "T12:00")).toLocaleDateString("ru-RU", { weekday: "long", day: "numeric", month: "long" });
    if (!t) {
      n("rcMid").innerHTML = '<div class="rc-end"><b>\u0412\u0441\u0435 \u0443\u0436\u0435 \u043E\u0442\u043C\u0435\u0447\u0435\u043D\u044B</b><div class="rc-sub">\u041D\u0430 ' + esc(s) + " \u043D\u0435\u0442 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432 \u0431\u0435\u0437 \u043E\u0442\u043C\u0435\u0442\u043A\u0438.</div></div>";
      return;
    }
    if (e) {
      n("rcMid").innerHTML = '<div class="rc-end"><b>\u041F\u0435\u0440\u0435\u043A\u043B\u0438\u0447\u043A\u0430 \u043E\u043A\u043E\u043D\u0447\u0435\u043D\u0430</b><div class="rc-sub">\u0417\u0434\u0435\u0441\u044C: ' + w + " \xB7 \u041D\u0435\u0442: " + C + " \xB7 \u041F\u0440\u043E\u043F\u0443\u0449\u0435\u043D\u043E: " + m.filter((c) => c.t === "s").length + '</div><button type="button" class="main" id="rcDone" style="margin-top:18px;min-width:180px">\u0417\u0430\u043A\u0440\u044B\u0442\u044C</button></div>', n("rcDone").onclick = D;
      return;
    }
    n("rcMid").innerHTML = '<div class="rc-date">' + esc(s) + '</div><div class="rc-name">' + esc(g[u]) + '</div><div class="rc-sub">\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C: ' + (t - u) + "</div>";
  }
  function T(t, e) {
    if (u >= g.length) return;
    const s = g[u];
    if (e !== "skip") {
      const c = t ? Array(4).fill(t) : emptyP(), o = { p: c, msg: "" };
      writeMark(h, s, c, "h", "");
      const l = hoursOf(o);
      logAct("\u0437\u0430 " + fmt(h) + ": " + describe(o, true) + (l ? " (" + l + " \u0447)" : "") + " \xB7 \u043F\u0435\u0440\u0435\u043A\u043B\u0438\u0447\u043A\u0430", s);
    }
    m.push({ i: u, n: s, t: e === "skip" ? "s" : t === "" ? "h" : t === "\u041F\u041D" ? "a" : "o" }), e !== "skip" && (t === "" ? w++ : C++), u++;
    try {
      navigator.vibrate && navigator.vibrate(10);
    } catch {
    }
    A();
  }
  function _() {
    const t = m.pop();
    t && (t.t !== "s" && (dropMark(h, t.n), logAct("\u0437\u0430 " + fmt(h) + ": \u0441\u043D\u044F\u043B \u043E\u0442\u043C\u0435\u0442\u043A\u0443 \xB7 \u043F\u0435\u0440\u0435\u043A\u043B\u0438\u0447\u043A\u0430, \u0448\u0430\u0433 \u043D\u0430\u0437\u0430\u0434", t.n), t.t === "h" ? w-- : C--), u = t.i, A());
  }
  function z() {
    L() && (h = n("date").value, g = db.students.filter((t) => !getMark(h, t)), u = 0, m = [], w = 0, C = 0, g.length && snap(), x.classList.remove("hidden"), A());
  }
  function D() {
    x.classList.add("hidden"), k = "", render();
  }
  n("rcMore").innerHTML = '<span class="mute">\u0414\u0440\u0443\u0433\u043E\u0435:</span>' + Z.map((t) => '<button type="button" data-rc="' + t + '">' + t + "</button>").join("") + '<button type="button" id="rcSkip">\u041F\u0440\u043E\u043F\u0443\u0441\u0442\u0438\u0442\u044C</button>', n("rcMore").onclick = (t) => {
    const e = t.target.closest("button");
    e && (e.id === "rcSkip" ? T("", "skip") : e.dataset.rc && T(e.dataset.rc, "mark"));
  }, n("rcYes").onclick = () => T("", "mark"), n("rcNo").onclick = () => T("\u041F\u041D", "mark"), n("rcBack").onclick = _, n("rcClose").onclick = D, n("rollBtn").onclick = z, document.addEventListener("keydown", (t) => {
    t.key === "Escape" && (j(), x.classList.contains("hidden") || D());
  });
  function O(t) {
    return String(t).replace(/\\/g, "\\\\").replace(/;/g, "\\;").replace(/,/g, "\\,").replace(/\r?\n/g, "\\n");
  }
  function Q(t) {
    const e = new TextEncoder();
    if (e.encode(t).length <= 75) return t;
    let s = "", c = "", o = 0;
    for (const l of t) {
      const r = e.encode(l).length;
      o + r > 75 && (s += c + `\r
`, c = " ", o = 1), c += l, o += r;
    }
    return s + c;
  }
  function X() {
    const t = schLoad();
    if (!t || !t.d) return null;
    const e = (a, i) => a.replace(/-/g, "") + "T" + pad(Math.floor(i / 60)) + pad(i % 60) + "00", s = (a) => {
      const i = /(\d{1,2})[:.](\d{2})/.exec(a);
      return i ? +i[1] * 60 + +i[2] : null;
    }, c = /* @__PURE__ */ new Date(), o = c.getUTCFullYear() + pad(c.getUTCMonth() + 1) + pad(c.getUTCDate()) + "T" + pad(c.getUTCHours()) + pad(c.getUTCMinutes()) + pad(c.getUTCSeconds()) + "Z", l = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Zhurnal propuskov//Diary " + GROUP + "//RU", "CALSCALE:GREGORIAN", "METHOD:PUBLISH", "X-WR-CALNAME:\u0420\u0430\u0441\u043F\u0438\u0441\u0430\u043D\u0438\u0435 " + grpTitle(GROUP), "X-WR-TIMEZONE:Europe/Minsk"];
    let r = 0;
    return Object.keys(t.d).sort().forEach((a) => {
      t.d[a].forEach(([i, b]) => {
        const U = (t.t[i] || "").split(/[–-]/);
        if (U.length < 2) return;
        const q = s(U[0]), F = s(U[1]);
        if (q == null || F == null) return;
        const v = t.s[b] || "", N = t.p[b] || { title: v.split(`
`)[0], kind: "" }, Y = (/(?:ауд\.?\s*|Л\/з\s*№\s*)\d+(?:\s*[-–]\s*\d+)?/i.exec(v) || [])[0] || (/Спортгородок/i.test(v) ? "\u0421\u043F\u043E\u0440\u0442\u0433\u043E\u0440\u043E\u0434\u043E\u043A" : /с\/зал/i.test(v) ? "\u0421\u043F\u043E\u0440\u0442\u0437\u0430\u043B" : "");
        l.push("BEGIN:VEVENT", "UID:" + a + "-" + i + "-" + GROUP + "@propuski", "DTSTAMP:" + o, "DTSTART:" + e(a, q), "DTEND:" + e(a, F), "SUMMARY:" + O(N.title + (N.kind ? " (" + N.kind.toLowerCase() + ")" : "")), ...Y ? ["LOCATION:" + O(Y)] : [], "DESCRIPTION:" + O(i + " \u043F\u0430\u0440\u0430 \xB7 " + v.replace(/\s*\n\s*/g, " \xB7 ")), "END:VEVENT"), r++;
      });
    }), l.push("END:VCALENDAR"), { text: l.map(Q).join(`\r
`) + `\r
`, count: r };
  }
  n("icsBtn").onclick = () => {
    const t = n("icsBtn"), e = t.textContent;
    let s = null;
    try {
      s = X();
    } catch {
    }
    if (!s || !s.count) {
      t.textContent = "\u041D\u0435\u0442 \u0434\u0430\u043D\u043D\u044B\u0445", setTimeout(() => t.textContent = e, 1800);
      return;
    }
    const c = new Blob([s.text], { type: "text/calendar;charset=utf-8" }), o = document.createElement("a");
    o.href = URL.createObjectURL(c), o.download = "raspisanie-" + GROUP + ".ics", document.body.appendChild(o), o.click(), o.remove(), setTimeout(() => URL.revokeObjectURL(o.href), 4e3), t.textContent = "\u2713 " + s.count + " \u043F\u0430\u0440", setTimeout(() => t.textContent = e, 2500);
  };
  const y = n("bulkCard"), G = n("bulkScrim"), R = n("bulkMini");
  function V(t) {
    y.classList.toggle("open", t), G.classList.toggle("open", t), y.setAttribute("aria-hidden", t ? "false" : "true"), R.setAttribute("aria-pressed", t ? "true" : "false"), document.documentElement.classList.toggle("bk-open", t), t && (k = "", p());
  }
  function f() {
    y.classList.contains("open") && V(false);
  }
  function B() {
    const t = !!(L() && tab === "today" && !schedOn);
    R.classList.toggle("bk-hide", !t), t || f();
  }
  R.onclick = () => {
    n("sheet") && n("sheet").classList.contains("open") && n("menuFab").click(), V(!y.classList.contains("open"));
  }, G.onclick = f, n("bulkClose").onclick = f, n("menuFab").addEventListener("click", f), n("bulkQ").oninput = (t) => {
    M = t.target.value, p();
  }, n("bkUndo").onclick = () => {
    n("undo").click(), k = "", p();
  }, document.addEventListener("keydown", (t) => {
    t.key === "Escape" && f();
  }), (function() {
    let t = null;
    const e = y.querySelector(".bk-head");
    e.addEventListener("touchstart", (s) => {
      t = s.touches[0].clientY;
    }, { passive: true }), e.addEventListener("touchend", (s) => {
      t !== null && s.changedTouches[0].clientY - t > 60 && f(), t = null;
    }, { passive: true });
  })();
  const $ = window.applyTab;
  window.applyTab = function() {
    const t = $.apply(this, arguments);
    try {
      B();
    } catch {
    }
    return t;
  };
  const J = window.syncSched;
  window.syncSched = function() {
    const t = J.apply(this, arguments);
    try {
      B();
    } catch {
    }
    return t;
  };
  const K = window.render;
  window.render = function() {
    const t = K.apply(this, arguments);
    try {
      p(), B();
    } catch {
    }
    return t;
  }, setInterval(() => {
    if (!document.hidden) try {
      p();
    } catch {
    }
  }, 1e3);
})();
