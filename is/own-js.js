// ── ownJs ──
(function() {
  const r = { salt: "0682babaffe01f80c4f4388cff51aba4", h: "f5bccb9486d5f2398d3e7ba9a945098e36366c51be71f320c29c42fd1d9d2159", it: 15e4 }, o = (t) => document.getElementById(t), l = (t) => [...new Uint8Array(t)].map((e) => e.toString(16).padStart(2, "0")).join(""), a = (t, e) => {
    const n = o("ownMsg");
    n.textContent = t, n.style.color = e ? "var(--bad)" : "var(--ok)";
  };
  async function f(t) {
    const e = await crypto.subtle.importKey("raw", new TextEncoder().encode(t), "PBKDF2", false, ["deriveBits"]), n = await crypto.subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt: Uint8Array.from(r.salt.match(/../g), (c) => parseInt(c, 16)), iterations: r.it }, e, 256);
    return l(n) === r.h;
  }
  function w() {
    try {
      return Math.max(0, parseInt(localStorage.getItem("absence:ol") || "0") - Date.now());
    } catch {
      return 0;
    }
  }
  o("ownDot").onclick = () => o("ownForm").classList.toggle("hidden"), o("ownGo").onclick = async () => {
    const t = w();
    if (t) {
      a("\u041F\u043E\u0434\u043E\u0436\u0434\u0438\u0442\u0435 " + Math.ceil(t / 1e3) + " \u0441", 1);
      return;
    }
    let e = false;
    try {
      e = await f(o("ownPw").value);
    } catch {
    }
    if (!e) {
      let c = 0;
      try {
        c = parseInt(localStorage.getItem("absence:of") || "0") + 1, localStorage.setItem("absence:of", c), c >= 5 && (localStorage.setItem("absence:ol", Date.now() + 3e5), localStorage.setItem("absence:of", "0"));
      } catch {
      }
      a("\u041D\u0435\u0432\u0435\u0440\u043D\u043E", 1);
      return;
    }
    try {
      localStorage.setItem("absence:of", "0");
    } catch {
    }
    o("ownPw").value = "";
    try {
      await pull();
    } catch {
    }
    const n = o("ownWho");
    n.innerHTML = (db.students || []).map((c) => "<option>" + esc(c) + "</option>").join(""), o("ownPanel").classList.remove("hidden"), a("");
  }, o("ownKick").onclick = async () => {
    const t = o("ownWho").value;
    if (t) {
      a("\u0412\u044B\u043F\u043E\u043B\u043D\u044F\u044E\u2026");
      try {
        const e = Date.now(), n = encodeURIComponent(k(t));
        await fetch(base() + "/sess/" + n + ".json", { method: "PUT", body: JSON.stringify({ dv: "0000000000", ua: "\u0437\u0430\u0432\u0435\u0440\u0448\u0435\u043D\u043E \u0432\u043B\u0430\u0434\u0435\u043B\u044C\u0446\u0435\u043C", rev: 1, t: e, hb: 0 }) });
        let c = 0;
        try {
          const h = await (await fetch(qrRoot() + ".json", { cache: "no-store" })).json() || {};
          for (const [d, s] of Object.entries(h)) s && s.n && norm(s.n) === norm(t) && (!s.g || s.g === GROUP) && (await fetch(qrRoot() + "/" + d + ".json", { method: "DELETE" }), c++);
        } catch {
        }
        fetch(base() + "/log.json", { method: "POST", body: JSON.stringify({ t: e, w: "\u0432\u043B\u0430\u0434\u0435\u043B\u0435\u0446", n: t, a: "\u0430\u0432\u0430\u0440\u0438\u0439\u043D\u044B\u0439 \u0432\u044B\u0445\u043E\u0434: \u0441\u0435\u0441\u0441\u0438\u0438 \u0437\u0430\u0432\u0435\u0440\u0448\u0435\u043D\u044B, QR-\u0441\u0441\u044B\u043B\u043E\u043A \u043E\u0442\u043E\u0437\u0432\u0430\u043D\u043E: " + c }) }).catch(() => {
        }), a("\u0413\u043E\u0442\u043E\u0432\u043E: \u0432\u0441\u0435 \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u0430 " + t + " \u043E\u0442\u043A\u043B\u044E\u0447\u0435\u043D\u044B, QR-\u0441\u0441\u044B\u043B\u043E\u043A \u043E\u0442\u043E\u0437\u0432\u0430\u043D\u043E: " + c + ". \u0422\u0435\u043F\u0435\u0440\u044C \u0432\u043E\u0439\u0434\u0438\u0442\u0435 \u0441\u0430\u043C\u0438 \u0447\u0435\u0440\u0435\u0437 Telegram.");
      } catch {
        a("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0431\u0430\u0437\u043E\u0439", 1);
      }
    }
  }, o("ownWipe").onclick = async () => {
    if (!confirm("\u0421\u0442\u0435\u0440\u0435\u0442\u044C \u043F\u0430\u0440\u043E\u043B\u0438 \u0432\u043E \u0412\u0421\u0415\u0425 \u0433\u0440\u0443\u043F\u043F\u0430\u0445?")) return;
    a("\u0412\u044B\u043F\u043E\u043B\u043D\u044F\u044E\u2026");
    let t = 0, e = 0;
    for (const n of Object.keys(REG)) try {
      (await fetch(ROOT_URL() + groupPath(n) + "/users.json", { method: "DELETE" })).ok ? t++ : e++;
    } catch {
      e++;
    }
    a("\u041F\u0430\u0440\u043E\u043B\u0438 \u0441\u0442\u0451\u0440\u0442\u044B \u0432 \u0433\u0440\u0443\u043F\u043F\u0430\u0445: " + t + (e ? ", \u043E\u0448\u0438\u0431\u043E\u043A: " + e : ""), e);
  };
  const i = o("quickOut");
  i && (i.onclick = () => o("logout").click()), ["pwToggle", "pwSetBtn", "pwResetAll", "rpwBtn"].forEach((t) => {
    const e = o(t);
    if (!e) return;
    const n = t === "rpwBtn" ? e : e.closest(".sect");
    n && n.classList.add("pwGone");
  });
})();
