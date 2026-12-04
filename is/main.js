// ── main ──
let HEADS = ["\u0410\u043B\u0435\u0439\u043D\u0438\u043A\u043E\u0432 \u0412\u043B\u0430\u0434\u0438\u0441\u043B\u0430\u0432", "\u0414\u0430\u043B\u0438\u0434\u043E\u0432\u0438\u0447 \u0410\u043B\u0435\u043A\u0441\u0430\u043D\u0434\u0440\u0430", "\u0416\u0438\u0433\u0430\u043B\u043A\u043E\u0432\u0438\u0447 \u0415\u043B\u0438\u0437\u0430\u0432\u0435\u0442\u0430"];
const SUPER_ADMIN = "\u0421\u0430\u0440\u044B\u0447\u0435\u0432 \u0410\u0440\u0441\u0435\u043D\u0438\u0439", svcNames = (t) => {
  const e = REG[t || GROUP];
  return e && Array.isArray(e.svc) ? e.svc : [];
}, isSvcName = (t, e) => !!t && svcNames(e).some((n) => norm(n) === norm(t)), isSvcHere = () => !!me && !isGuest && isSvcName(me), canSvc = () => !!me && norm(me) === norm(SUPER_ADMIN) || isSvcHere();
let DEFAULT_STUDENTS = ["\u0410\u043B\u0435\u0439\u043D\u0438\u043A\u043E\u0432 \u0412\u043B\u0430\u0434\u0438\u0441\u043B\u0430\u0432", "\u0410\u043F\u043E\u043B\u043E\u043D\u0438\u043A \u0410\u043B\u0438\u043D\u0430", "\u0411\u0443\u0441\u0441\u043E\u043B\u044C \u0410\u043B\u0435\u043A\u0441\u0435\u0439", "\u0411\u044B\u043A\u043E\u0432\u0430 \u0410\u043D\u0430\u0441\u0442\u0430\u0441\u0438\u044F", "\u0412\u043E\u0439\u043D\u0430 \u0420\u043E\u043C\u0430\u043D", "\u0413\u043E\u0442\u0438\u043D \u041D\u0438\u043A\u0438\u0442\u0430", "\u0413\u0440\u0438\u0436\u043D\u0435\u0432\u0438\u0447 \u0410\u043B\u0451\u043D\u0430", "\u0414\u0430\u043B\u0438\u0434\u043E\u0432\u0438\u0447 \u0410\u043B\u0435\u043A\u0441\u0430\u043D\u0434\u0440\u0430", "\u0415\u0432\u0441\u0442\u0440\u0430\u0442\u043E\u0432\u0441\u043A\u0430\u044F \u0414\u0430\u0440\u044C\u044F", "\u0416\u0438\u0433\u0430\u043B\u043A\u043E\u0432\u0438\u0447 \u0415\u043B\u0438\u0437\u0430\u0432\u0435\u0442\u0430", "\u0416\u043E\u043B\u043D\u0435\u0440\u043E\u0432\u0438\u0447 \u0412\u0430\u043B\u0435\u0440\u0438\u044F", "\u0416\u0443\u043A \u0418\u0433\u043E\u0440\u044C", "\u0417\u044B\u0433\u043C\u0430\u043D\u0442\u043E\u0432\u0438\u0447 \u041C\u0430\u0440\u0438\u044F", "\u0418\u0432\u0430\u0448\u043A\u0435\u0432\u0438\u0447 \u042F\u043D\u0430", "\u041A\u0430\u043B\u0430\u043D\u0446\u0435\u0440 \u0414\u0430\u0440\u044C\u044F", "\u041A\u043E\u043C\u0430\u0440\u043E\u0432 \u041F\u0430\u0432\u0435\u043B", "\u041A\u0440\u044E\u043A \u0412\u0438\u043A\u0442\u043E\u0440\u0438\u044F", "\u0411\u0443\u043A\u0430\u043D\u043E\u0432\u0430 \u0412\u0438\u043A\u0442\u043E\u0440\u0438\u044F", "\u041D\u043E\u0432\u0438\u043A \u0410\u043B\u0435\u043A\u0441\u0430\u043D\u0434\u0440\u0430", "\u041F\u0430\u0441\u043A\u043E \u0412\u0430\u043B\u0435\u043D\u0442\u0438\u043D", "\u041F\u0440\u0438\u0449\u0438\u043A \u0410\u043B\u044C\u0431\u0438\u043D\u0430", "\u0420\u043E\u043C\u0430\u043D\u043E\u0432\u0438\u0447 \u041C\u0430\u0440\u0438\u044F", "\u0421\u0430\u0432\u0438\u043B\u043E\u0432\u0430 \u0410\u043D\u0430\u0441\u0442\u0430\u0441\u0438\u044F", "\u0421\u0430\u0440\u044B\u0447\u0435\u0432 \u0410\u0440\u0441\u0435\u043D\u0438\u0439", "\u0421\u0435\u043B\u044C\u043A\u043E\u0432\u0430 \u0415\u043A\u0430\u0442\u0435\u0440\u0438\u043D\u0430", "\u0421\u0442\u0430\u043C\u0431\u0440\u043E\u0432\u0441\u043A\u0430\u044F \u0422\u0430\u0442\u044C\u044F\u043D\u0430", "\u0421\u0443\u0431\u043E\u0447 \u0410\u043B\u0435\u043A\u0441\u0430\u043D\u0434\u0440\u0430", "\u0422\u044F\u043C\u0447\u0438\u043A \u041B\u0438\u043B\u0438\u044F", "\u0426\u0435\u0445\u0430\u043D\u043E\u0432\u0438\u0447 \u0414\u0430\u0440\u044C\u044F", "\u0429\u0435\u043F\u043A\u043E \u0423\u043B\u044C\u044F\u043D\u0430"], STUDENT_CODE = "4501", HEAD_CODE = "";
const G4501 = { heads: HEADS.slice(), students: DEFAULT_STUDENTS.slice() }, DEFAULT_REG = { 4501: { title: "4501", faculty: "\u0424\u041F", course: "3", code: "4501", headCode: "", heads: HEADS.slice(), svc: [] }, 4502: { title: "4502", faculty: "\u0424\u041F", course: "3", code: "4502", headCode: "", heads: [], svc: [] }, 4503: { title: "4503", faculty: "\u0424\u041F", course: "3", code: "4503", headCode: "", heads: [], svc: [] } };
let REG = JSON.parse(JSON.stringify(DEFAULT_REG)), GROUP = (function() {
  try {
    return localStorage.getItem("absence:group") || "4501";
  } catch {
    return "4501";
  }
})();
const ROOT_URL = () => DB_URL.replace(/\/$/, ""), groupPath = (t) => t === "4501" ? "/journal" : "/journal_" + t, grpTitle = (t) => String(REG[t] && REG[t].title || t).replace(/^Группа\s+/i, "");
function normReg(t, e) {
  const n = { ...e || {}, ...t }, s = n.heads;
  n.heads = Array.isArray(s) ? s.filter(Boolean) : s && typeof s == "object" ? Object.values(s).filter(Boolean) : [];
  const a = n.svc;
  return n.svc = Array.isArray(a) ? a.filter(Boolean) : a && typeof a == "object" ? Object.values(a).filter(Boolean) : [], n;
}
async function loadReg() {
  if (DB_URL) {
    try {
      const t = await (await fetch(ROOT_URL() + "/registry.json")).json();
      if (t && typeof t == "object") {
        for (const [e, n] of Object.entries(t)) if (!(!n || typeof n != "object")) {
          if (n.deleted) {
            delete REG[e];
            continue;
          }
          REG[e] = normReg(n, DEFAULT_REG[e]);
        }
      }
    } catch {
    }
    REG[GROUP] || (GROUP = "4501");
  }
}
function applyGroup(t) {
  REG[t] || (t = Object.keys(REG)[0] || "4501"), GROUP = t, lsSet("absence:group", t);
  const e = REG[t];
  HEADS = (e.heads || []).slice(), STUDENT_CODE = e.code || "", HEAD_CODE = e.headCode || "", DEFAULT_STUDENTS = t === "4501" ? G4501.students.slice() : [], db = { students: [], marks: {}, users: {}, base: {}, cfg: {}, log: {}, picks: {} }, seeded = false, studentsFixed = false, migrated = false, typeof paintGroup == "function" && paintGroup(), window._dvSetGroup && window._dvSetGroup(t);
}
const DB_URL = "https://propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app/", RESET_HOUR = 20, PAIR_HOURS = 2;
function syncThemeColor() {
  const t = document.documentElement, e = t.getAttribute("data-theme") === "dark", n = t.classList.contains("glass-theme"), s = t.classList.contains("girl"), a = t.classList.contains("ios"), o = t.classList.contains("honor"), i = t.classList.contains("boy");
  let c = e ? "#111318" : "#f9f9ff";
  n ? c = e ? "#070a12" : "#eef2fb" : s ? c = e ? "#1b1019" : "#fff4f8" : i ? c = e ? "#0b0e13" : "#eceff3" : o ? c = e ? "#04070f" : "#eaf1ff" : a && (c = e ? "#000000" : "#f2f2f7");
  const r = document.getElementById("theme-color-meta");
  r && r.setAttribute("content", c);
  const d = document.querySelector('meta[name="msapplication-navbutton-color"]');
  d && d.setAttribute("content", c);
}
new MutationObserver(syncThemeColor).observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme"] });
function applyAutoTheme() {
  const t = (/* @__PURE__ */ new Date()).getHours(), e = window.__applyPeriod(t);
  document.documentElement.setAttribute("data-theme", e), syncThemeColor();
}
applyAutoTheme(), setInterval(() => {
  document.hidden || applyAutoTheme();
}, 6e4);
function lsGet(t) {
  try {
    return localStorage.getItem(t);
  } catch {
    return null;
  }
}
function lsSet(t, e) {
  try {
    localStorage.setItem(t, e);
  } catch {
  }
}
const UA = navigator.userAgent, DEFAULT_GLASS = true, glassPref = lsGet("absence:glass");
let isGlass = true;
function applyGlass() {
  document.documentElement.classList.remove("pixel"), document.documentElement.classList.remove("glass-theme", "glass-on");
  const t = document.getElementById("glassToggle");
  t && (t.style.opacity = isGlass ? "1" : "0.5"), syncThemeColor();
}
applyGlass();
const CODES = ["\u0411", "\u0423\u041F", "\u041F\u041D", "\u041D", "\u0421\u0411", "\u041E\u041C", "\u0426", "\u041F\u0420"], LABELS = { \u0411: "\u0411 \u2014 \u0431\u043E\u043B\u0435\u0437\u043D\u044C (\u0432\u0435\u0441\u044C \u0434\u0435\u043D\u044C)", \u0423\u041F: "\u0423\u041F \u2014 \u043F\u043E \u0437\u0430\u044F\u0432\u043B\u0435\u043D\u0438\u044E", \u041F\u041D: "\u041F\u041D \u2014 \u043D\u0435\u0438\u0437\u0432\u0435\u0441\u0442\u043D\u0430 (\u043F\u0440\u043E\u0433\u0443\u043B)", \u041D: "\u041D \u2014 \u043C\u0435\u043D\u044F \u043D\u0435 \u0431\u0443\u0434\u0435\u0442", \u0421\u0411: "\u0421\u0411 \u2014 \u0441\u043F\u043E\u0440\u0442\u0438\u0432\u043D\u044B\u0435 \u0441\u0431\u043E\u0440\u044B", \u041E\u041C: "\u041E\u041C \u2014 \u043E\u0431\u0449\u0435\u0441\u0442\u0432\u0435\u043D\u043D\u044B\u0435 \u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u044F", \u0426: "\u0426 \u2014 \u0426\u041A\u0412\u0420", \u041F\u0420: "\u041F\u0420 \u2014 \u043F\u0440\u0438\u0441\u0443\u0442\u0441\u0442\u0432\u043E\u0432\u0430\u043B, \u043D\u0435 \u0443\u0447\u0430\u0441\u0442\u0432\u043E\u0432\u0430\u043B" }, $ = (t) => document.getElementById(t), norm = (t) => t.trim().toLowerCase().replace(/ё/g, "\u0435").replace(/\s+/g, " "), pad = (t) => String(t).padStart(2, "0"), ymd = (t) => t.getFullYear() + "-" + pad(t.getMonth() + 1) + "-" + pad(t.getDate()), fmt = (t) => t.split("-").reverse().join("."), k = (t) => t.replace(/[.$#\[\]\/]/g, "_"), nmc = (t) => t;
function workDate() {
  const t = /* @__PURE__ */ new Date();
  return t.getHours() >= RESET_HOUR && t.setDate(t.getDate() + 1), t.getDay() === 0 && t.setDate(t.getDate() + 1), ymd(t);
}
function tomorrowDate() {
  const t = /* @__PURE__ */ new Date(workDate() + "T12:00:00");
  return t.setDate(t.getDate() + 1), t.getDay() === 0 && t.setDate(t.getDate() + 1), ymd(t);
}
const emptyP = () => ["", "", "", ""], pairsOf = (t) => t.p || (t.c ? [t.c, t.c, t.c, t.c] : emptyP()), hoursOf = (t) => {
  const e = pairsOf(t);
  return (e.includes("\u0411") || e.includes("\u0426")) && t.sickH !== void 0 ? t.sickH : e.filter((n) => n && n !== "\u041F\u0420" && n !== "\u041D").length * PAIR_HOURS;
};
function setPair(t, e, n) {
  if (n === "\u0411" || n === "\u0426") return Array(4).fill(n);
  const s = t.slice();
  return s[e] = n === "+" ? "" : n, s;
}
function describe(t, e = false) {
  const n = pairsOf(t);
  let s = "";
  return n.every((a) => !a) ? s = "\u043F\u0440\u0438\u0441\u0443\u0442\u0441\u0442\u0432\u0443\u0435\u0442" : n.every((a) => a === n[0]) ? s = n[0] + ", \u0432\u0435\u0441\u044C \u0434\u0435\u043D\u044C" : s = [...new Set(n.filter(Boolean))].map((a) => a + ": " + n.map((o, i) => o === a ? i + 1 : 0).filter(Boolean).join(", ") + " \u043F.").join("; "), n.includes("\u041F\u041D") && t.msg && e && (s += ` (\u043F\u0440\u0438\u0447\u0438\u043D\u0430: ${t.msg})`), s;
}
const descH = (t, e) => esc(describe(t, e));
let tab = null, me = null, isGuest = false, isHead = false, isTempHead = false, role = "user", seeded = false, dirty = false, db = { students: [], marks: {}, users: {}, base: {}, cfg: {}, log: {}, picks: {} }, undo = [], lastWork = workDate(), markMode = "today", lastRandTime = 0;
const checkCkvr = (t) => isHead || db.cfg && db.cfg.ckvr && db.cfg.ckvr.some((e) => norm(e) === norm(t)), getLimit = () => Math.min(10, Math.max(1, parseInt(db.cfg && db.cfg.limit) || 2)), base = () => ROOT_URL() + groupPath(GROUP);
var _svT = 0;
function save() {
  _svT || (_svT = setTimeout(saveNow, 400));
}
function saveNow() {
  _svT && (clearTimeout(_svT), _svT = 0), lsSet("absence:db", JSON.stringify(db));
}
addEventListener("pagehide", saveNow), addEventListener("beforeunload", saveNow), document.addEventListener("visibilitychange", function() {
  document.hidden && saveNow();
});
function net(t, e) {
  if (DB_URL) return fetch(base() + t + ".json", { method: e === null ? "DELETE" : "PUT", body: e === null ? void 0 : JSON.stringify(e) }).catch(() => {
  });
}
const RENAMES = { "\u041A\u0430\u043B\u0430\u043D\u0446\u0451\u0440 \u0414\u0430\u0440\u044C\u044F": "\u041A\u0430\u043B\u0430\u043D\u0446\u0435\u0440 \u0414\u0430\u0440\u044C\u044F" };
let migrated = false, studentsFixed = false;
function migrate() {
  if (db.students = [...new Set(db.students.map((t) => RENAMES[t] || t))], db.students.length) {
    const t = new Set(db.students.map((e) => norm(e)));
    DEFAULT_STUDENTS.forEach((e) => {
      t.has(norm(e)) || db.cfg && db.cfg.removed && db.cfg.removed.some((n) => norm(n) === norm(e)) || (db.students.push(e), studentsFixed = true);
    }), studentsFixed && db.students.sort((e, n) => e.localeCompare(n, "ru"));
  }
  for (const [t, e] of Object.entries(RENAMES)) {
    const n = k(t), s = k(e);
    for (const a of [db.users, db.base]) a[n] !== void 0 && (a[s] === void 0 && (a[s] = a[n]), delete a[n], migrated = true);
    Object.keys(db.marks).forEach((a) => {
      const o = db.marks[a];
      o && o[n] !== void 0 && (o[s] === void 0 && (o[s] = o[n]), delete o[n], migrated = true);
    });
  }
}
async function pull() {
  let t = null;
  if (DB_URL) try {
    t = await (await fetch(base() + ".json")).json();
  } catch {
  }
  else try {
    t = JSON.parse(lsGet("absence:db"));
  } catch {
  }
  t && (db = { students: t.students || [], marks: t.marks || {}, users: t.users || {}, base: t.base || {}, cfg: t.cfg || {}, log: t.log || {}, picks: t.picks || {}, hrs: t.hrs || {} }), fixDv(), migrate(), db.students.length || (db.students = [...DEFAULT_STUDENTS], seeded = true);
}
const getMark = (t, e) => (db.marks[t] || {})[k(e)];
function putMark(t, e) {
  save();
  const n = getMark(t, e);
  net("/marks/" + t + "/" + encodeURIComponent(k(e)), n === void 0 ? null : n);
}
function putDay(t) {
  save(), net("/marks/" + t, db.marks[t] || null);
}
function putStudents() {
  save(), net("/students", db.students);
}
function writeMark(t, e, n, s, a, o, i) {
  db.marks[t] = db.marks[t] || {}, db.marks[t][k(e)] = { p: n, by: s, dv: DEV, t: Date.now(), msg: a || "", ...o ? { c: o } : {}, ...i != null ? { sickH: i } : {} }, putMark(t, e);
}
function dropMark(t, e) {
  db.marks[t] && (delete db.marks[t][k(e)], Object.keys(db.marks[t]).length || delete db.marks[t], putMark(t, e));
}
async function hashPw(t, e) {
  const n = "absence|" + norm(t) + "|" + e;
  try {
    const s = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(n));
    return [...new Uint8Array(s)].map((a) => a.toString(16).padStart(2, "0")).join("");
  } catch {
    let s = 5381;
    for (const a of n) s = (s << 5) + s + a.charCodeAt(0) | 0;
    return "x" + (s >>> 0).toString(16);
  }
}
function logAct(t, e, n) {
  const s = Date.now();
  if (/^вход/i.test(t || "")) {
    const i = norm(n || me || "");
    if (Object.values(db.log || {}).some((c) => c && /^вошёл/i.test(String(c.a || "")) && norm(c.w || "") === i && s - c.t < 6e4)) return;
  }
  const a = s + "_" + Math.random().toString(36).slice(2, 6), o = { t: s, w: n || me || "", n: e || "", a: t };
  db.log[a] = o, save(), net("/log/" + a, o);
}
const DEV = (() => {
  try {
    let t = localStorage.getItem("absence:dev");
    return t || (t = Array.from(crypto.getRandomValues(new Uint8Array(5)), (e) => e.toString(16).padStart(2, "0")).join(""), localStorage.setItem("absence:dev", t)), t;
  } catch {
    return Array.from(crypto.getRandomValues(new Uint8Array(5)), (t) => t.toString(16).padStart(2, "0")).join("");
  }
})();
function sessPriv(t) {
  return !!t && (HEADS.some((e) => norm(e) === norm(t)) || norm(t) === norm(SUPER_ADMIN) || isSvcName(t));
}
function rememberSet(t, e) {
  t = { ...t, v: 2 }, delete t.fresh, t.exp = t.exp || Date.now() + 2592e6, lsSet("absence:current", "");
  try {
    sessionStorage.removeItem("absence:current");
  } catch {
  }
  if (e) lsSet("absence:current", JSON.stringify(t));
  else try {
    sessionStorage.setItem("absence:current", JSON.stringify(t));
  } catch {
  }
}
function savedLogin() {
  try {
    const t = JSON.parse(sessionStorage.getItem("absence:current") || lsGet("absence:current"));
    return t && t.exp && t.exp < Date.now() ? (rememberClear(), null) : t && t.r === "head" && t.v !== 2 ? null : t;
  } catch {
    return null;
  }
}
function rememberClear() {
  lsSet("absence:current", "");
  try {
    sessionStorage.removeItem("absence:current");
  } catch {
  }
}
function applyLoginMode() {
  $("loginForm").classList.toggle("hidden", true);
  const e = document.querySelector("#login .tabs");
  e && e.classList.toggle("hidden", true);
}
function setRole(t) {
  role = t, $("tabU").classList.toggle("main", t === "user"), $("tabH").classList.toggle("main", t === "head"), $("code").value = "", $("gcode").value = "", $("err").textContent = "", fillWho();
}
function fillWho() {
  const t = role === "head" ? HEADS : db.students.filter((e) => !HEADS.some((n) => norm(n) === norm(e)));
  $("who").innerHTML = t.map((e) => `<option>${esc(e)}</option>`).join(""), updateHint();
}
function updateHint() {
  const t = role === "head", e = !!db.users[k($("who").value || "")];
  $("codeLbl").textContent = t ? "\u041F\u0430\u0440\u043E\u043B\u044C \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u044B" : e ? "\u0412\u0430\u0448 \u043F\u0430\u0440\u043E\u043B\u044C" : "\u041F\u0440\u0438\u0434\u0443\u043C\u0430\u0439\u0442\u0435 \u0441\u0435\u0431\u0435 \u043F\u0430\u0440\u043E\u043B\u044C", $("gBox").classList.toggle("hidden", t || e);
}
$("who").onchange = updateHint, $("tabU").onclick = () => setRole("user"), $("tabH").onclick = () => setRole("head"), $("loginForm").onsubmit = async (t) => {
  t.preventDefault(), $("err").textContent = "\u0412\u0445\u043E\u0434 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E \u043E\u0442\u043A\u043B\u044E\u0447\u0451\u043D. \u0412\u043E\u0439\u0434\u0438\u0442\u0435 \u0447\u0435\u0440\u0435\u0437 Telegram \u0438\u043B\u0438 \u043B\u0438\u0447\u043D\u044B\u0439 QR-\u043A\u043E\u0434.";
}, $("logout").onclick = () => {
  if (isGuest) {
    isGuest = false, document.documentElement.classList.remove("guest");
    const t = savedLogin();
    if (t && t.n) {
      me = null, tab = null, start(t.n, t.r);
      return;
    }
    setSched(false, true), me = null, tab = null, fillWho(), show();
    return;
  }
  rememberClear(), setSched(false, true), me = null, tab = null, $("code").value = "", $("gcode").value = "", fillWho(), show();
};
function fixDv() {
  try {
    for (const t of Object.keys(db.marks || {})) {
      const e = db.marks[t];
      if (e && typeof e == "object") for (const n of Object.keys(e)) {
        const s = e[n];
        s && typeof s == "object" && !s.dv && (s.dv = "0000000000");
      }
    }
  } catch {
  }
}
const sessUrl = (t) => base() + "/sess/" + encodeURIComponent(k(t)) + ".json";
let sessTimer = null;
const sessUa = () => ((window.__devModel ? window.__devModel + " \xB7 " : "") + (navigator.userAgent || "").replace(/\s+/g, " ")).slice(0, 120);
async function sessGet(t) {
  try {
    return await (await fetch(sessUrl(t), { cache: "no-store" })).json();
  } catch {
    return;
  }
}
function sessKick(t) {
  clearInterval(sessTimer), sessTimer = null;
  try {
    $("logout").click();
  } catch {
    rememberClear(), location.reload();
    return;
  }
  setTimeout(() => {
    const e = $("tgErr");
    e && (e.textContent = t);
    try {
      alert(t);
    } catch {
    }
  }, 60);
}
async function sessClaim(t) {
  if (!t || isGuest) return;
  isHead && db.users && Object.keys(db.users).length && (db.users = {}, save(), net("/users", null));
  clearInterval(sessTimer);
  sessTimer = null;
}
async function start(t, e) {
  if (me = t, dirty = false, isGuest = false, document.documentElement.classList.remove("guest"), await pull(), isHead = HEADS.some((n) => norm(n) === norm(t)) || norm(t) === norm(SUPER_ADMIN) || isSvcName(t), isTempHead = false, isHead && norm(t) === norm(SUPER_ADMIN) && !HEADS.some((n) => norm(n) === norm(t)) && !(function () { try { return localStorage.getItem("set:headview") === "1"; } catch (e) { return false; } })() && (isHead = false), !isHead && db.cfg && db.cfg.tempHead && db.cfg.tempHead.n === norm(t) && Date.now() < db.cfg.tempHead.exp && (isHead = true, isTempHead = true), db.cfg && db.cfg.randAlert && (lastRandTime = db.cfg.randAlert.t), isHead && !(norm(t) === norm(SUPER_ADMIN) && GROUP !== "4501") && !db.students.some((n) => norm(n) === norm(t)) && (db.students.push(t), db.students.sort((n, s) => n.localeCompare(s, "ru")), putStudents()), isHead && seeded && (putStudents(), seeded = false), isHead && studentsFixed && (putStudents(), studentsFixed = false), isHead && migrated && (putStudents(), net("/marks", db.marks), net("/users", db.users), net("/base", db.base), migrated = false), tab = null, isHead) {
    const n = Date.now() - 5184e6;
    Object.keys(db.log).forEach((s) => {
      db.log[s].t < n && (delete db.log[s], net("/log/" + s, null));
    });
  }
  lsSet("absence:mode", "head"), $("date").value = workDate(), lastWork = workDate(), show(), sessClaim(t);
}
async function startGuest() {
  setSched(false, true), me = "\u0413\u043E\u0441\u0442\u044C", isGuest = true, isHead = false, isTempHead = false, dirty = false, await pull(), db.cfg && db.cfg.randAlert && (lastRandTime = db.cfg.randAlert.t), tab = null, $("date").value = workDate(), lastWork = workDate(), document.documentElement.classList.add("guest"), show();
}
$("guestBtn").onclick = startGuest, $("guestTile").onclick = startGuest;
function show() {
  if (qrSync(), honorSync(), $("login").classList.toggle("hidden", !!me), $("app").classList.toggle("hidden", !me), me || (applyLoginMode(), typeof mountTg == "function" && mountTg()), !me) {
    navKey = null, $("bnav").innerHTML = "", $("streak").classList.add("hidden");
    return;
  }
  $("guestTile").classList.toggle("hidden", isGuest), $("logout").lastChild.textContent = isGuest ? "\u0412\u044B\u0439\u0442\u0438 \u0438\u0437 \u0433\u043E\u0441\u0442\u044F" : "\u0412\u044B\u0439\u0442\u0438";
  const t = norm(me) === norm(SUPER_ADMIN);
  $("user").textContent = isGuest ? "\u0413\u043E\u0441\u0442\u044C \xB7 \u0442\u043E\u043B\u044C\u043A\u043E \u043F\u0440\u043E\u0441\u043C\u043E\u0442\u0440 \xB7 " + GROUP : me + (isSvcHere() && !t ? " \xB7 \u0441\u0435\u0440\u0432\u0438\u0441" : isHead ? (isJourn() ? " \xB7 журналист" : " \xB7 староста") : " \xB7 студент") + " \xB7 " + GROUP, $("modeSwitch").classList.toggle("hidden", !t), $("svcBtn").classList.toggle("hidden", !canSvc()), t && [...$("modeSwitch").children].forEach((n) => {
    const s = n.dataset.m === "head" === isHead;
    n.classList.toggle("on", s), n.setAttribute("aria-pressed", s ? "true" : "false");
  });
  const e = GROUP === "4501";
  !tab && isGuest ? tab = e ? "diary" : "grp" : !tab && e ? (tab = isHead ? "today" : "diary", isHead && setSched(true, true)) : tab || (tab = NAVS[isHead ? "head" : "user"].some((n) => n[0] === null) || !isHead && false ? null : isHead ? "today" : "mark"), applyTab(), render(), paintPay();
}
function stats(t, e, n = false) {
  const s = {};
  return db.students.forEach((a) => {
    if (s[a] = { tot: 0, by: {} }, !n) {
      const o = db.base[k(a)] || { tot: 0, pn: 0 };
      s[a].tot += parseInt(o.tot) || 0, s[a].by.\u041F\u041D = parseInt(o.pn) || 0;
      const i = (db.hrs || {})[k(a)];
      if (i) for (const c in i) {
        const r = parseInt(i[c]) || 0;
        r && (s[a].by[c] = (s[a].by[c] || 0) + r, c !== "\u041F\u0420" && c !== "\u041D" && (s[a].tot += r));
      }
    }
  }), Object.keys(db.marks).forEach((a) => {
    t && a < t || e && a > e || db.students.forEach((o) => {
      const i = getMark(a, o);
      if (i) if (pairsOf(i).forEach((c) => {
        c && (c !== "\u0411" && c !== "\u0426" || i.sickH === void 0) && (s[o].by[c] = (s[o].by[c] || 0) + PAIR_HOURS);
      }), (pairsOf(i).includes("\u0411") || pairsOf(i).includes("\u0426")) && i.sickH !== void 0) {
        const c = pairsOf(i).includes("\u0411") ? "\u0411" : "\u0426";
        s[o].by[c] = (s[o].by[c] || 0) + i.sickH, s[o].tot += i.sickH;
      } else pairsOf(i).forEach((c) => {
        c && c !== "\u041F\u0420" && c !== "\u041D" && (s[o].tot += PAIR_HOURS);
      });
    });
  }), s;
}
function snap() {
  undo.push(JSON.stringify(db.marks)), undo.length > 30 && undo.shift();
}
function headSet(t, e) {
  const n = $("date").value, s = getMark(n, t), a = s && e.includes("\u041F\u041D") ? s.msg : "", o = s && (e.includes("\u0411") || e.includes("\u0426")) && s.sickH !== void 0 ? s.sickH : null;
  snap(), writeMark(n, t, e, "h", a, void 0, o), logAct("\u0437\u0430 " + fmt(n) + ": " + describe({ p: e, msg: a, sickH: o }, true) + (hoursOf({ p: e, sickH: o }) ? " (" + hoursOf({ p: e, sickH: o }) + " \u0447)" : ""), t), render();
}
function headClear(t) {
  const e = $("date").value;
  snap(), dropMark(e, t), logAct("\u0437\u0430 " + fmt(e) + ": \u0441\u043D\u044F\u043B \u043E\u0442\u043C\u0435\u0442\u043A\u0443", t), render();
}
$("undo").onclick = () => {
  undo.length && (db.marks = JSON.parse(undo.pop()), save(), net("/marks", db.marks), logAct("\u043E\u0442\u043C\u0435\u043D\u0438\u043B \u043F\u043E\u0441\u043B\u0435\u0434\u043D\u0435\u0435 \u0434\u0435\u0439\u0441\u0442\u0432\u0438\u0435"), render());
}, $("date").onchange = render, $("from").onchange = render, $("to").onchange = render, $("btnToday").onclick = () => {
  $("date").value = workDate(), render();
}, $("sortStat").onchange = render;
function updateRng() {
  const t = $("from").value, e = $("to").value, n = (s) => s.slice(8) + "." + s.slice(5, 7);
  $("rngBtn").textContent = "\u{1F4C5} " + (t || e ? (t ? n(t) : "\u2026") + " \u2013 " + (e ? n(e) : "\u0441\u0435\u0433\u043E\u0434\u043D\u044F") : "\u0417\u0430 \u0432\u0441\u0451 \u0432\u0440\u0435\u043C\u044F") + " \u25BE";
}
$("rngBtn").onclick = () => $("rngPanel").classList.toggle("hidden"), $("rngPanel").querySelector(".presets").onclick = (t) => {
  const e = t.target.closest("button[data-p]");
  if (!e) return;
  const n = workDate(), s = /* @__PURE__ */ new Date(n + "T12:00");
  let a = "", o = "";
  e.dataset.p === "week" ? (s.setDate(s.getDate() - (s.getDay() + 6) % 7), a = ymd(s), o = n) : e.dataset.p === "month" && (a = n.slice(0, 8) + "01", o = n), $("from").value = a, $("to").value = o, lsSet("absence:f:from", a), lsSet("absence:f:to", o), render();
}, $("stat").onclick = (t) => {
  const e = t.target.closest(".srow");
  if (!e) return;
  const n = e.dataset.n.replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"'), s = window._statOpen || (window._statOpen = /* @__PURE__ */ new Set());
  e.classList.toggle("open"), e.classList.contains("open") ? s.add(n) : s.delete(n);
}, $("add").onclick = () => {
  $("names").value.split(`
`).map((t) => t.trim().replace(/\s+/g, " ")).filter(Boolean).forEach((t) => {
    db.students.includes(t) || db.students.push(t);
  }), db.students.sort((t, e) => t.localeCompare(e, "ru")), $("names").value = "", putStudents(), logAct("\u0438\u0437\u043C\u0435\u043D\u0438\u043B \u0441\u043F\u0438\u0441\u043E\u043A \u0433\u0440\u0443\u043F\u043F\u044B"), render();
}, $("csv").onclick = () => {
  const t = Object.keys(db.marks).sort(), e = stats(), n = [["\u0421\u0442\u0443\u0434\u0435\u043D\u0442", ...t, "\u0412\u0441\u0435\u0433\u043E \u0447\u0430\u0441\u043E\u0432", "\u041F\u041D \u0447\u0430\u0441\u043E\u0432", "\u041D \u0447\u0430\u0441\u043E\u0432"]];
  db.students.forEach((o) => n.push([o, ...t.map((i) => {
    const c = getMark(i, o);
    return c ? hoursOf(c) ? describe(c, true) + " (" + hoursOf(c) + " \u0447)" : "+" : "";
  }), e[o].tot, e[o].by.\u041F\u041D || 0, e[o].by.\u041D || 0]));
  const s = "\uFEFF" + n.map((o) => o.map((i) => '"' + String(i).replace(/"/g, '""') + '"').join(";")).join(`
`), a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([s], { type: "text/csv;charset=utf-8" })), a.download = "propuski.csv", a.click();
};
const myName = () => db.students.find((t) => norm(t) === norm(me)), STU_OPTS_DEF = '<option value="+">\u042F \u043D\u0430 \u043F\u0430\u0440\u0435</option>' + CODES.map((t) => `<option value="${t}">${LABELS[t]}</option>`).join("");
$("mall").innerHTML = STU_OPTS_DEF, $("mpairs").innerHTML = [0, 1, 2, 3].map((t) => `<div><label class="mute" for="mp${t}">${t + 1} \u043F\u0430\u0440\u0430</label><select id="mp${t}">${STU_OPTS_DEF}</select></div>`).join("");
const stuVals = () => [0, 1, 2, 3].map((t) => $("mp" + t).value);
function updateOptionsBox() {
  const t = $("mall").value === "\u041F\u041D" || stuVals().includes("\u041F\u041D");
  $("pnReasonBox").classList.toggle("hidden", !t);
  const e = ["\u0411", "\u0426"].includes($("mall").value) || stuVals().some((n) => ["\u0411", "\u0426"].includes(n));
  $("sickDet").classList.toggle("hidden", !e), paintChips();
}
$("mall").onchange = () => {
  dirty = true, [0, 1, 2, 3].forEach((t) => $("mp" + t).value = $("mall").value), updateOptionsBox();
}, [0, 1, 2, 3].forEach((t) => $("mp" + t).onchange = () => {
  dirty = true, ($("mp" + t).value === "\u0411" || $("mp" + t).value === "\u0426") && ([0, 1, 2, 3].forEach((e) => $("mp" + e).value = $("mp" + t).value), $("mall").value = $("mp" + t).value), updateOptionsBox();
}), $("btnMarkToday").onclick = () => {
  markMode = "today", renderUser();
}, $("btnMarkTomorrow").onclick = () => {
  markMode = "tomorrow", renderUser();
}, $("msave").onclick = async () => {
  const t = myName();
  if (!t) return;
  const e = markMode === "today" ? workDate() : tomorrowDate();
  await pull();
  const n = stuVals().map((i) => i === "+" ? "" : i), s = n.includes("\u041F\u041D") ? $("pnReason").value.trim() : "";
  let a = null;
  if ((n.includes("\u0411") || n.includes("\u0426")) && $("sickHours").value && (a = parseInt($("sickHours").value)), (n.includes("\u0411") || n.includes("\u0426")) && $("sickFrom").value && $("sickTo").value) {
    const i = n.includes("\u0411") ? "\u0411" : "\u0426";
    let c = /* @__PURE__ */ new Date($("sickFrom").value + "T12:00"), r = /* @__PURE__ */ new Date($("sickTo").value + "T12:00");
    if (c <= r) {
      for (let d = new Date(c); d <= r; d.setDate(d.getDate() + 1)) if (d.getDay() !== 0) {
        let u = ymd(d);
        const m = getMark(u, t);
        if (m && !isHead && (m.by === "h" || (m.c || 1) >= getLimit() || pairsOf(m).includes("\u041F\u041D"))) continue;
        writeMark(u, t, [i, i, i, i], "s", s, (m ? m.c || 1 : 0) + 1, null);
      }
      logAct(`\u0443\u043A\u0430\u0437\u0430\u043B \u043F\u0435\u0440\u0438\u043E\u0434 ${i} \u0441 ${fmt($("sickFrom").value)} \u043F\u043E ${fmt($("sickTo").value)}`, t), dirty = false, render();
      return;
    }
  }
  const o = getMark(e, t);
  if (o && !isHead && (o.by === "h" || (o.c || 1) >= getLimit() || pairsOf(o).includes("\u041F\u041D"))) {
    dirty = false, render();
    return;
  }
  writeMark(e, t, n, "s", s, (o ? o.c || 1 : 0) + 1, a), logAct(`\u0437\u0430 ${fmt(e)} (${markMode === "today" ? "\u0441\u0435\u0433\u043E\u0434\u043D\u044F" : "\u0437\u0430\u0432\u0442\u0440\u0430"}): ` + describe({ p: n, msg: s, sickH: a }, true) + (hoursOf({ p: n, sickH: a }) ? " (" + hoursOf({ p: n, sickH: a }) + " \u0447)" : ""), t), dirty = false, render();
}, $("saveBase").onclick = async () => {
  const t = myName();
  if (!t) return;
  const e = parseInt($("baseTot").value) || 0, n = parseInt($("basePn").value) || 0;
  db.base[k(t)] = { tot: e, pn: n }, save(), net("/base/" + encodeURIComponent(k(t)), { tot: e, pn: n }), logAct("\u0443\u043A\u0430\u0437\u0430\u043B \u0447\u0430\u0441\u044B \u0434\u043E \u0436\u0443\u0440\u043D\u0430\u043B\u0430: " + e + " \u0447 (\u0438\u0437 \u043D\u0438\u0445 \u041F\u041D: " + n + ")", t), render();
};
const tgOf = (t) => {
  if (t && t.charAt(0) === "@") return t;
  const e = db.cfg && db.cfg.tg && db.cfg.tg[k(t)];
  return e ? "@" + e : "";
}, tgClean = (t) => (t || "").trim().replace(/^(https?:\/\/)?(t\.me\/|telegram\.me\/)/i, "").replace(/^@+/, "").replace(/[^A-Za-z0-9_]/g, "").slice(0, 32);
function tgLine(t, e) {
  const n = t.charAt(0) === "@" ? "" : tgOf(t);
  return e ? esc(t) + (n ? ' <span class="tgn">\u2014 ' + esc(n) + "</span>" : "") : t + (n ? " \u2014 " + n : "");
}
function renderTg() {
  if (!isHead || isJourn() || !$("tgList")) return;
  const t = document.activeElement;
  t && t.classList && t.classList.contains("tgIn") || ($("tgCnt").textContent = db.students.filter((e) => tgOf(e)).length + "/" + db.students.length, $("tgList").innerHTML = "", db.students.forEach((e) => {
    const n = document.createElement("div");
    n.className = "tgrow";
    const s = document.createElement("span");
    s.textContent = e, s.title = e;
    const a = document.createElement("input");
    a.className = "tgIn", a.type = "text", a.placeholder = "@username", a.autocapitalize = "off", a.autocomplete = "off", a.spellcheck = false, a.setAttribute("aria-label", "Telegram: " + e), a.value = tgOf(e), a.onchange = () => {
      const o = tgClean(a.value);
      db.cfg || (db.cfg = {}), db.cfg.tg || (db.cfg.tg = {}), o ? db.cfg.tg[k(e)] = o : delete db.cfg.tg[k(e)], a.value = o ? "@" + o : "", save(), net("/cfg", db.cfg), render();
    }, n.append(s, a), $("tgList").appendChild(n);
  }));
}
async function copyTg(t, e) {
  const n = db.cfg && db.cfg.randAlert;
  if (!n) return;
  const s = (n.names || []).map(tgOf).filter(Boolean).join(" ");
  if (!s) return;
  try {
    await navigator.clipboard.writeText(s);
  } catch {
    prompt("\u0421\u043A\u043E\u043F\u0438\u0440\u0443\u0439:", s);
  }
  const a = $(t), o = a.textContent;
  a.textContent = "\u0421\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D\u043E \u2713", setTimeout(() => a.textContent = o, 1500);
}
$("randCopy").onclick = () => copyTg("randCopy"), $("rlCopy").onclick = () => copyTg("rlCopy");
function pickRand(t, e) {
  const n = [...t];
  for (let s = n.length - 1; s > 0; s--) {
    const a = Math.floor(Math.random() * (s + 1));
    [n[s], n[a]] = [n[a], n[s]];
  }
  return n.slice(0, e);
}
$("btnRl").onclick = () => {
  const t = /* @__PURE__ */ new Set(), e = [];
  if (($("rlText").value || "").split(/[\s,;]+/).forEach((a) => {
    const o = tgClean(a);
    if (!o || t.has(o.toLowerCase())) return;
    t.add(o.toLowerCase());
    const i = db.students.find((c) => tgOf(c).toLowerCase() === "@" + o.toLowerCase());
    e.push(i || "@" + o);
  }), !e.length) {
    $("rlRes").textContent = "\u0421\u043F\u0438\u0441\u043E\u043A \u043F\u0443\u0441\u0442 \u2014 \u0432\u043F\u0438\u0448\u0438 @\u044E\u0437\u0435\u0440\u043D\u0435\u0439\u043C\u044B.";
    return;
  }
  let n = parseInt($("rlCount").value) || 1;
  n = Math.max(1, Math.min(n, e.length));
  const s = pickRand(e, n);
  db.cfg || (db.cfg = {}), db.cfg.randAlert = { names: s, t: Date.now(), by: myName() || me, kind: "list" }, save(), net("/cfg", db.cfg), logAct("\u0440\u0430\u043D\u0434\u043E\u043C \u0438\u0437 \u0441\u043F\u0438\u0441\u043A\u0430 (" + e.length + "), \u0432\u044B\u043F\u0430\u043B\u0438: " + s.map((a) => tgLine(a)).join(", ")), $("rlRes").classList.remove("pulse-anim"), $("rlRes").offsetWidth, $("rlRes").classList.add("pulse-anim"), render();
}, $("btnRand").onclick = () => {
  let t = parseInt($("randCount").value) || 1;
  t < 1 && (t = 1), t > db.students.length && (t = db.students.length);
  let e = pickRand(db.students, t);
  db.cfg || (db.cfg = {}), db.cfg.randAlert = { names: e, t: Date.now(), by: myName(), kind: "all" }, save(), net("/cfg", db.cfg), logAct("\u0437\u0430\u043F\u0443\u0441\u0442\u0438\u043B \u0440\u0430\u043D\u0434\u043E\u043C, \u0432\u044B\u043F\u0430\u043B\u0438: " + e.map((n) => tgLine(n)).join(", ")), $("randRes").classList.remove("pulse-anim"), $("randRes").offsetWidth, $("randRes").classList.add("pulse-anim"), render();
}, $("thBtn").onclick = () => {
  const t = $("thName").value, e = parseInt($("thHours").value);
  t && e && (db.cfg || (db.cfg = {}), db.cfg.tempHead = { name: t, n: norm(t), exp: Date.now() + e * 36e5 }, save(), net("/cfg", db.cfg), logAct("\u043D\u0430\u0437\u043D\u0430\u0447\u0438\u043B \u0432\u0440\u0435\u043C\u0435\u043D\u043D\u043E\u0433\u043E \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0443", t), render());
};
const NAV_ICO = { today: '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="4.5" width="14" height="16.5" rx="3"/><path d="M9.5 3h5v3h-5z"/><path d="M9 13.5l2.2 2.2 4-4.2"/></svg>', stats: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 20v-8M12 20V4M19 20v-5"/></svg>', hrs: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/></svg>', self: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8.5" r="3.5"/><path d="M5 20c.8-3.6 3.6-5.5 7-5.5s6.2 1.9 7 5.5"/></svg>', set: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 7h9M17 7h3M4 17h3M11 17h9"/><circle cx="15" cy="7" r="2"/><circle cx="9" cy="17" r="2"/></svg>', mark: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8.5"/><path d="M8.5 12.3l2.4 2.4 4.6-5"/></svg>', me: '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="3.5" width="14" height="17" rx="3"/><path d="M9 9h6M9 13h6M9 17h3"/></svg>', grp: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="9" cy="9" r="3"/><circle cx="17" cy="10" r="2.3"/><path d="M3.5 19c.6-3 2.8-4.7 5.5-4.7s4.9 1.7 5.5 4.7M15.5 14.6c2.6-.3 4.6 1 5.2 4"/></svg>', diary: '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M9 3v4M15 3v4"/></svg>' }, navIco = (t, e) => NAV_ICO[t] || e;
let navKey = null, rv = 0;
const rdone = { h: 0, u: 0 }, NAVS = { head: [["today", "\u0421\u0435\u0433\u043E\u0434\u043D\u044F"], ["stats", "\u0421\u0442\u0430\u0442\u0438\u0441\u0442\u0438\u043A\u0430"], ["self", "\u041C\u043E\u044F"], ["set", "\u0413\u0440\u0443\u043F\u043F\u0430"]], user: [["mark", "\u041E\u0442\u043C\u0435\u0442\u043A\u0430"], ["me", "\u041C\u043E\u0438"]], guest: [["grp", "\u0413\u0440\u0443\u043F\u043F\u0430"], ["diary", "\u0414\u043D\u0435\u0432\u043D\u0438\u043A"]] };
const JOURNALISTS = ["Далидович Александра"];
const JOURN_OFF = ["roles", "qr", "random", "santa", "limit", "delstu", "rpw", "rbase", "csv", "logclr", "statclr"];
function isJourn() {
  try { return !!me && !isGuest && isHead && !isTempHead && JOURNALISTS.some((n) => norm(n) === norm(me)); } catch (e) { return false; }
}
function navList(n) {
  return n === "headj" ? NAVS.head.filter((x) => x[0] === "today" || x[0] === "self") : NAVS[n];
}
function applyTab() {
  isHead && tab === "diary" && (tab = "today");
  isJourn() && tab !== "today" && tab !== "self" && (tab = "today");
  const t = !isHead && tab === "diary", e = isHead && tab === "self";
  document.documentElement.classList.toggle("diary", t), $("head").classList.toggle("hidden", !isHead || e), $("user-view").classList.toggle("hidden", isHead && !e || t), document.querySelectorAll("[data-t]").forEach((s) => {
    let a = e && s.closest("#user-view") ? s.dataset.t !== "grp" : s.dataset.t.split(" ").includes(tab);
    s.classList.toggle("tabhide", !a);
  });
  const n = isGuest ? "guest" : isHead ? (isJourn() ? "headj" : "head") : "user";
  navKey !== n ? (navKey = n, renderNav(navList(n).map(([s, a]) => `<button type="button" class="${s === tab ? "on" : ""}" data-tab="${s}" aria-label="${a}" title="${a}">${navIco(s, a)}</button>`).join(""))) : ($("bnav").querySelectorAll("button").forEach((s) => s.classList.toggle("on", s.dataset.tab === tab)), navSync()), syncSched(), paintHHead();
}
function paintHHead() {
  const t = $("hTitle"), e = $("hSub");
  if (!t || !e) return;
  let n = "", s = "";
  if (tab === "today") {
    const a = $("date").value || workDate(), o = (/* @__PURE__ */ new Date(a + "T12:00")).toLocaleDateString("ru-RU", { weekday: "long", day: "numeric", month: "long" }), i = db.students.length, c = db.students.filter((d) => {
      const u = getMark(a, d);
      return u && pairsOf(u).some(Boolean);
    }).length, r = db.students.filter((d) => {
      const u = getMark(a, d);
      return u && pairsOf(u).includes("\u041F\u041D");
    }).length;
    n = o.charAt(0).toUpperCase() + o.slice(1), s = "\u041E\u0442\u043C\u0435\u0447\u0435\u043D\u043E " + c + " \u0438\u0437 " + i + (r ? " \xB7 \u043F\u0440\u043E\u0433\u0443\u043B\u043E\u0432 (\u041F\u041D): " + r : "");
  } else tab === "stats" ? (n = "\u0421\u0442\u0430\u0442\u0438\u0441\u0442\u0438\u043A\u0430", s = "\u041F\u0440\u043E\u043F\u0443\u0449\u0435\u043D\u043E \u0447\u0430\u0441\u043E\u0432 \u0438 \u0443\u0441\u043F\u0435\u0432\u0430\u0435\u043C\u043E\u0441\u0442\u044C \u0433\u0440\u0443\u043F\u043F\u044B") : tab === "hrs" ? (n = "\u0412\u043D\u0435\u0441\u0435\u043D\u0438\u0435 \u0447\u0430\u0441\u043E\u0432", s = "\u0427\u0430\u0441\u044B \u043F\u043E \u0432\u0438\u0434\u0430\u043C \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432 \xB7 \u0442\u043E\u043B\u044C\u043A\u043E \u0434\u043B\u044F \u0441\u0442\u0430\u0440\u043E\u0441\u0442") : tab === "set" && (n = "\u041D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0438", s = "\u0413\u0440\u0443\u043F\u043F\u0430 " + grpTitle(GROUP));
  t.textContent = n, e.textContent = s;
}
function goTab(t) {
  tab = t, scrollTo({ top: 0, left: 0, behavior: "instant" }), applyTab(), tab !== "diary" && (rdone[isHead && tab !== "self" ? "h" : "u"] !== rv || isHead && tab !== "self" && (window._rt || {})[tab] !== rv ? render() : renderCal());
}
const shiftDay = (t) => {
  const e = /* @__PURE__ */ new Date($("date").value + "T12:00");
  e.setDate(e.getDate() + t), e.getDay() === 0 && e.setDate(e.getDate() + (t > 0 ? 1 : -1)), $("date").value = ymd(e), render();
};
$("dPrev").onclick = () => shiftDay(-1), $("dNext").onclick = () => shiftDay(1);
const CHIPS = [["+", "\u2713", "\u042F \u043D\u0430 \u043F\u0430\u0440\u0435"], ["\u0411", "\u0411", "\u0431\u043E\u043B\u0435\u0437\u043D\u044C"], ["\u0426", "\u0426", "\u0426\u041A\u0412\u0420"], ["\u041F\u041D", "\u041F\u041D", "\u043D\u0435\u0438\u0437\u0432\u0435\u0441\u0442\u043D\u0430"], ["\u041D", "\u041D", "\u043D\u0435 \u0431\u0443\u0434\u0435\u0442"], ["\u0423\u041F", "\u0423\u041F", "\u043F\u043E \u0437\u0430\u044F\u0432\u043B\u0435\u043D\u0438\u044E"], ["\u0421\u0411", "\u0421\u0411", "\u0441\u0431\u043E\u0440\u044B"], ["\u041E\u041C", "\u041E\u041C", "\u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u0435"], ["\u041F\u0420", "\u041F\u0420", "\u0444\u0438\u0437\u0440\u0430, \u0437\u0434\u043E\u0440\u043E\u0432\u044C\u0435"]];
function renderChips(t) {
  $("chips").innerHTML = CHIPS.map(([e, n, s]) => `<button type="button" class="chip" data-v="${e}" title="${s}" aria-label="${s}"><b>${n}</b></button>`).join("");
}
$("chips").onclick = (t) => {
  const e = t.target.closest(".chip");
  !e || e.disabled || ($("mall").value = e.dataset.v, $("mall").onchange());
};
function paintChips() {
  const t = stuVals(), e = t.every((n) => n === t[0]) ? t[0] : null;
  document.querySelectorAll("#chips .chip").forEach((n) => {
    n.classList.toggle("on", n.dataset.v === e), n.disabled = $("msave").disabled;
  });
}
function calcStreak(t) {
  const e = Object.keys(db.marks).sort();
  if (!e.length) return 0;
  const n = e[0], s = /* @__PURE__ */ new Date(workDate() + "T12:00:00");
  let a = 0;
  for (let o = 0; o < 500; o++) {
    const i = ymd(s);
    if (i < n) break;
    if (s.getDay() !== 0) {
      const c = getMark(i, t);
      if (c && pairsOf(c).includes("\u041F\u041D")) break;
      a++;
    }
    s.setDate(s.getDate() - 1);
  }
  return a;
}
function renderStreak() {
  const t = $("streak"), e = me && myName();
  if (!e) {
    t.classList.add("hidden");
    return;
  }
  const n = calcStreak(e), s = t.dataset.c;
  t.classList.remove("hidden"), t.classList.toggle("off", n === 0), $("streakN").textContent = n, t.title = "\u0414\u043D\u0435\u0439 \u043F\u043E\u0434\u0440\u044F\u0434 \u0431\u0435\u0437 \u043F\u0440\u043E\u0433\u0443\u043B\u043E\u0432 (\u041F\u041D): " + n, s !== void 0 && +s !== n && (t.classList.remove("pulse-anim"), t.offsetWidth, t.classList.add("pulse-anim")), t.dataset.c = n;
}
function render() {
  if (!me) return;
  rv++;
  const t = isHead && tab !== "self";
  t ? renderHead() : renderUser(), rdone[t ? "h" : "u"] = rv, (window._rt || (window._rt = {}))[tab] = rv, renderCal(), renderStreak(), checkRandAlert(), window.renderSA && renderSA();
}
const editing = /* @__PURE__ */ new Set();
function getOptsFor(t) {
  return '<option value="">\u2014</option>' + (checkCkvr(t) ? CODES : CODES.filter((e) => e !== "\u0426")).map((e) => `<option>${e}</option>`).join("");
}
function editor(t, e) {
  const n = e ? pairsOf(e) : null, s = document.createElement("div");
  s.className = "ed eg";
  for (let i = 0; i < 4; i++) {
    const c = document.createElement("div"), r = document.createElement("select");
    c.innerHTML = `<label>${i + 1} \u043F\u0430\u0440\u0430</label>`, r.setAttribute("aria-label", t + ", " + (i + 1) + " \u043F\u0430\u0440\u0430"), r.innerHTML = getOptsFor(t), r.value = e && n[i] || "", r.onchange = () => {
      !e && r.value === "" || headSet(t, setPair(n || emptyP(), i, r.value === "" ? "+" : r.value));
    }, c.appendChild(r), s.appendChild(c);
  }
  const a = document.createElement("div"), o = document.createElement("select");
  return a.innerHTML = "<label>\u0412\u0435\u0441\u044C \u0434\u0435\u043D\u044C</label>", o.setAttribute("aria-label", t + ", \u0432\u0435\u0441\u044C \u0434\u0435\u043D\u044C"), o.innerHTML = getOptsFor(t).replace('<option value="">\u2014</option>', '<option value="">\u0432\u044B\u0431\u0440\u0430\u0442\u044C</option>'), o.onchange = () => {
    o.value && headSet(t, Array(4).fill(o.value));
  }, a.appendChild(o), s.appendChild(a), s;
}
function cell(t, e, n) {
  const s = document.createElement("td");
  return n && (s.className = n), e instanceof Node ? s.appendChild(e) : s.textContent = e, t.appendChild(s), s;
}
function clearBtn(t) {
  const e = document.createElement("button");
  return e.textContent = "\u0421\u043D\u044F\u0442\u044C", e.title = "\u0421\u043D\u044F\u0442\u044C \u043E\u0442\u043C\u0435\u0442\u043A\u0443", e.onclick = () => headClear(t), e;
}
function checkRandAlert() {
  if (db.cfg && db.cfg.randAlert && db.cfg.randAlert.t > lastRandTime && (Date.now() - db.cfg.randAlert.t < 3e5 && ($("randAlertBy").textContent = "\u041A\u0442\u043E \u043A\u0440\u0443\u0442\u0438\u043B: " + db.cfg.randAlert.by, $("randAlertNames").innerHTML = db.cfg.randAlert.names.map((t) => tgLine(t, true)).join("<br>"), $("randAlertModal").classList.remove("hidden")), lastRandTime = db.cfg.randAlert.t), db.cfg && db.cfg.randAlert && $("randRes")) {
    const t = db.cfg.randAlert, e = t.names || [], n = t.kind === "list", s = $(n ? "rlRes" : "randRes"), a = $(n ? "rlCopy" : "randCopy");
    s.innerHTML = "\u0412\u044B\u043F\u0430\u043B\u0438:<br>" + e.map((c) => tgLine(c, true)).join("<br>"), a.classList.toggle("hidden", !e.some(tgOf));
    const o = $(n ? "randRes" : "rlRes"), i = $(n ? "randCopy" : "rlCopy");
    o.innerHTML = "", i.classList.add("hidden");
  }
}
function renderHead() {
  const t = $("date").value, e = (l) => norm(l) === norm(me);
  if ($("undo").disabled = !undo.length, $("btnToday").classList.toggle("hidden", t === workDate()), document.activeElement !== $("limitIn") && ($("limitIn").value = getLimit()), isHead && tab === "set") {
    const l = HEADS.map(norm).includes(norm(me)) || norm(me) === norm(SUPER_ADMIN) || isSvcHere();
    if ($("grpRoles").classList.toggle("hidden", !l), l) {
      $("thName").innerHTML = db.students.map((w) => `<option value="${esc(w)}">${esc(w)}</option>`).join("");
      const g = !!(db.cfg && db.cfg.pwLogin), h = $("pwName"), b = h.value, v = db.students.map((w) => `<option value="${esc(w)}">${esc(w)}${db.users[k(w)] ? "" : " (\u043D\u0435\u0442 \u043F\u0430\u0440\u043E\u043B\u044F)"}</option>`).join("");
      h.dataset.sig !== v && (h.innerHTML = v, h.dataset.sig = v, b && (h.value = b)), $("pwToggle").textContent = g ? "\u{1F512} \u0412\u044B\u043A\u043B\u044E\u0447\u0438\u0442\u044C \u0432\u0445\u043E\u0434 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E" : "\u{1F513} \u0412\u043A\u043B\u044E\u0447\u0438\u0442\u044C \u0432\u0445\u043E\u0434 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E", $("pwToggle").className = g ? "danger" : "main", $("pwStatus").textContent = g ? "\u0412\u0445\u043E\u0434 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E \u0432\u043A\u043B\u044E\u0447\u0451\u043D (\u0440\u044F\u0434\u043E\u043C \u0441 Telegram)." : "\u0421\u0435\u0439\u0447\u0430\u0441 \u0432\u0445\u043E\u0434 \u0442\u043E\u043B\u044C\u043A\u043E \u0447\u0435\u0440\u0435\u0437 Telegram.";
      const L = db.cfg && db.cfg.tempHead;
      if ($("thCancelBtn").classList.add("hidden"), L && L.exp > Date.now()) {
        const w = Math.ceil((L.exp - Date.now()) / 36e5);
        isTempHead ? $("thStatus").innerHTML = `<b>${esc(L.name)}</b> \u2014 \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430 \u0435\u0449\u0451 ${w} \u0447.` : ($("thCancelBtn").classList.remove("hidden"), $("thStatus").innerHTML = `<b>${esc(L.name)}</b> \u2014 \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430 \u0435\u0449\u0451 ${w} \u0447.`);
      } else $("thStatus").innerHTML = "";
    }
  }
  if (isHead && tab === "set") {
    $("ckvrName").innerHTML = db.students.map((g) => `<option value="${esc(g)}">${esc(g)}</option>`).join("");
    let l = db.cfg && db.cfg.ckvr || [];
    renderTg(), $("ckvrList").innerHTML = l.length ? "\u0414\u043E\u0441\u0442\u0443\u043F \u0435\u0441\u0442\u044C \u0443: <b>" + l.map(esc).join(", ") + "</b>" : "\u041D\u0438 \u0443 \u043A\u043E\u0433\u043E \u043D\u0435\u0442 \u043F\u0440\u0430\u0432.";
  }
  if (isHead && tab === "set") {
    const l = !!(db.cfg && db.cfg.santa), g = $("santaToggle");
    g.textContent = l ? "\u2715 \u041E\u0442\u043C\u0435\u043D\u0438\u0442\u044C \u0422\u0430\u0439\u043D\u043E\u0433\u043E \u0421\u0430\u043D\u0442\u0443" : "\u{1F385} \u0417\u0430\u043F\u0443\u0441\u0442\u0438\u0442\u044C \u0438\u0433\u0440\u0443", g.className = l ? "danger" : "main", g.style.background = "", $("santaStatus").textContent = l ? "\u0418\u0433\u0440\u0430 \u0438\u0434\u0451\u0442 \xB7 \u0443\u0447\u0430\u0441\u0442\u043D\u0438\u043A\u043E\u0432: " + db.students.length : "\u0421\u043B\u0443\u0447\u0430\u0439\u043D\u043E\u0435 \u0440\u0430\u0441\u043F\u0440\u0435\u0434\u0435\u043B\u0435\u043D\u0438\u0435 \u0433\u0440\u0443\u043F\u043F\u044B.";
  }
  const n = /* @__PURE__ */ new Date(), s = n.getDay(), a = n.getDate() - s + (s === 0 ? -6 : 1), o = new Date(n.getTime());
  o.setDate(a);
  const i = new Date(n.getTime());
  i.setDate(o.getDate() + 6);
  const c = ymd(o), r = ymd(i), d = tab === "today" ? stats(c, r, true) : {};
  let u = 0, m = [];
  for (const [l, g] of Object.entries(d)) {
    const h = g.by.\u041F\u041D || 0;
    h > u ? (u = h, m = [l]) : h === u && h > 0 && m.push(l);
  }
  u > 0 ? $("askList").innerHTML = `<div class="warn">\u0421\u043F\u0440\u043E\u0441\u0438\u0442\u044C: <b>${m.map(esc).join(", ")}</b> \u2014 ${u} \u0447 \u041F\u041D \u0437\u0430 \u043D\u0435\u0434\u0435\u043B\u044E</div>` : $("askList").innerHTML = "", $("askCard").classList.toggle("hidden", u === 0);
  const p = (l) => {
    const g = getMark(t, l);
    return !!g && pairsOf(g).some(Boolean);
  }, f = tab !== "today" ? [] : db.students.filter(p).sort((l, g) => l.localeCompare(g, "ru")), y = $("tbl").tBodies[0];
  y.innerHTML = "", f.forEach((l) => {
    const g = getMark(t, l), h = document.createElement("tr");
    h.dataset.k = pairsOf(g).includes("\u041F\u041D") ? "pn" : pairsOf(g).some((w) => w === "\u0411" || w === "\u0426") ? "b" : "o", cell(h, nmc(l), "n");
    const b = document.createElement("div");
    b.textContent = describe(g, true) + (hoursOf(g) ? " \xB7 " + hoursOf(g) + " \u0447" : ""), b.insertAdjacentHTML("beforeend", subjHtml(g, t)), cell(h, b, "n");
    const v = document.createElement("div");
    v.className = "ed";
    const L = document.createElement("button");
    if (L.textContent = editing.has(l) ? "\u0413\u043E\u0442\u043E\u0432\u043E" : "\u0418\u0437\u043C\u0435\u043D\u0438\u0442\u044C", L.onclick = () => {
      editing.has(l) ? editing.delete(l) : editing.add(l), render();
    }, v.append(L, ...typeof histBtn == "function" ? [histBtn(l)] : [], clearBtn(l)), cell(h, v), y.appendChild(h), editing.has(l)) {
      const w = document.createElement("tr"), O = document.createElement("td");
      O.colSpan = 3, O.appendChild(editor(l, g)), w.appendChild(O), y.appendChild(w);
    }
  }), $("empty").textContent = f.length ? "" : "\u041F\u043E\u043A\u0430 \u043D\u0438\u043A\u043E\u0433\u043E.", $("empty").classList.toggle("hidden", f.length > 0);
  const C = tab !== "today" ? [] : db.students.filter((l) => !p(l));
  $("unm").classList.remove("hidden"), $("unm").open = true, $("unmS").textContent = `\u0411\u0435\u0437 \u043E\u0442\u043C\u0435\u0442\u043E\u043A: ${C.length} \u0438\u0437 ${db.students.length}`, paintHHead();
  const M = $("unmL");
  M.innerHTML = "";
  const UQ_FAST = ["\u041F\u041D", "\u0411", "\u0423\u041F"], UQ_MORE = [["\u041D", "\u043D\u0435 \u0431\u0443\u0434\u0435\u0442"], ["\u0421\u0411", "\u0441\u0431\u043E\u0440\u044B"], ["\u041E\u041C", "\u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u0435"], ["\u0426", "\u0426\u041A\u0412\u0420"], ["\u041F\u0420", "\u0444\u0438\u0437\u0440\u0430"]];
  tab === "today" && window._uqOpen && !C.includes(window._uqOpen) && (window._uqOpen = null), C.length || (M.innerHTML = '<div class="uq-done">\u0412\u0441\u0435 \u043E\u0442\u043C\u0435\u0447\u0435\u043D\u044B \u2713</div>'), C.forEach((l) => {
    const g = document.createElement("div");
    g.className = "uq" + (window._uqOpen === l ? " open" : "");
    const tp = document.createElement("div");
    tp.className = "uq-top";
    const h = document.createElement("span");
    h.className = "uq-n", h.textContent = nmc(l), h.title = l;
    const bx = document.createElement("div");
    bx.className = "uq-c";
    const mk = (c2, sub) => {
      const b = document.createElement("button");
      return b.type = "button", b.className = "uq-b", b.dataset.c = c2, b.title = LABELS[c2] || c2, b.setAttribute("aria-label", (LABELS[c2] || c2) + ": " + l), b.innerHTML = "<b>" + c2 + "</b>" + (sub ? "<small>" + sub + "</small>" : ""), b.onclick = () => {
        window._uqOpen = null, headSet(l, Array(4).fill(c2));
      }, b;
    };
    UQ_FAST.forEach((c2) => bx.appendChild(mk(c2)));
    const mo = document.createElement("button");
    mo.type = "button", mo.className = "uq-b uq-more", mo.textContent = "\u22EF", mo.setAttribute("aria-label", "\u0414\u0440\u0443\u0433\u0438\u0435 \u043F\u0440\u0438\u0447\u0438\u043D\u044B: " + l), mo.onclick = () => {
      const o2 = g.classList.contains("open");
      M.querySelectorAll(".uq.open").forEach((e2) => e2.classList.remove("open")), o2 ? window._uqOpen = null : (g.classList.add("open"), window._uqOpen = l, g.scrollIntoView({ block: "nearest" }));
    }, bx.appendChild(mo), tp.append(h, bx);
    const ex = document.createElement("div");
    ex.className = "uq-ext", UQ_MORE.forEach(([c2, sub]) => ex.appendChild(mk(c2, sub))), g.append(tp, ex), M.appendChild(g);
  });
  const x = $("delStu"), D = db.students.join("|");
  if (x.dataset.sig !== D) {
    const l = x.value;
    x.innerHTML = db.students.map((g) => `<option value="${esc(g)}">${esc(g)}</option>`).join(""), x.dataset.sig = D, l && (x.value = l);
  }
  const S = $("rpw"), B = db.students.map((l) => l + (db.users[k(l)] ? "+" : "-")).join("|");
  if (S.dataset.sig !== B) {
    const l = S.value;
    S.innerHTML = db.students.map((g) => `<option value="${g}">${g}${db.users[k(g)] ? "" : " (\u043D\u0435\u0442 \u043F\u0430\u0440\u043E\u043B\u044F)"}</option>`).join(""), S.dataset.sig = B, l && (S.value = l);
  }
  const T = $("rbase"), E = db.students.map((l) => l + (db.base[k(l)] ? "+" : "-")).join("|");
  if (T.dataset.sig !== E) {
    const l = T.value;
    T.innerHTML = db.students.map((g) => `<option value="${g}">${g}${db.base[k(g)] ? " (\u0443\u0436\u0435 \u0432\u043D\u0435\u0441\u0435\u043D\u044B)" : " (\u043D\u0435 \u0432\u043D\u043E\u0441\u0438\u043B\u0438\u0441\u044C)"}</option>`).join(""), T.dataset.sig = E, l && (T.value = l);
  }
  if (tab !== "stats" && !(window.MINI && MINI.merge && tab === "today")) return;
  if (paintStatMode(), statMode === "perf") {
    renderPerf();
    return;
  }
  const A = stats($("from").value, $("to").value), j = ["\u041F\u041D", "\u0411", "\u0423\u041F", "\u0421\u0411", "\u041E\u041C", "\u0426", "\u041F\u0420"], H = $("sortStat").value, I = Object.entries(A).sort((l, g) => H === "hours" && (g[1].tot - l[1].tot || (g[1].by.\u041F\u041D || 0) - (l[1].by.\u041F\u041D || 0)) || H === "pn" && ((g[1].by.\u041F\u041D || 0) - (l[1].by.\u041F\u041D || 0) || g[1].tot - l[1].tot) || l[0].localeCompare(g[0], "ru")), R = (l) => H === "pn" ? l.by.\u041F\u041D || 0 : l.tot, _ = Math.max(1, ...I.map(([l, g]) => R(g))), P = window._statOpen || (window._statOpen = /* @__PURE__ */ new Set());
  updateRng(), $("stat").style.setProperty("--n", Math.max(I.length, 1)), $("stat").innerHTML = '<div class="shead"><span class="sname">\u0421\u0442\u0443\u0434\u0435\u043D\u0442</span>' + j.map((l) => '<span class="c">' + l + "</span>").join("") + '<span class="c ct">\u0412\u0441\u0435\u0433\u043E</span></div>' + I.map(([l, g]) => {
    const h = Math.round(R(g) / _ * 100), b = [...j, "\u041D"].filter((v) => g.by[v]).map((v) => '<span class="tag' + (v === "\u041F\u041D" ? " pn" : "") + '">' + v + " " + g.by[v] + " \u0447</span>").join("") || '<span class="mute">\u041D\u0435\u0442 \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432</span>';
    return '<div class="srow' + (P.has(l) ? " open" : "") + '" data-n="' + esc(l) + '" style="--w:' + h + '%"><div class="s1"><span class="sname">' + esc(nmc(l)) + "</span>" + j.map((v) => {
      const L = g.by[v] || 0;
      return '<span class="c' + (L ? v === "\u041F\u041D" ? " pn" : "" : " z") + '">' + L + "</span>";
    }).join("") + '<span class="c ct"><b>' + g.tot + '</b></span></div><div class="sdet">' + b + "</div></div>";
  }).join("");
}
function renderUser() {
  const t = myName();
  if (isGuest) {
    $("santaCard").classList.add("hidden"), renderGroupList();
    return;
  }
  if (db.cfg && db.cfg.santa && db.cfg.santaMap) {
    $("santaCard").classList.remove("hidden");
    let p = db.cfg.santaMap[t];
    $("santaBtn").onclick = () => {
      $("santaTarget").textContent = p || "\u0423\u043F\u0441, \u043E\u0448\u0438\u0431\u043A\u0430 :(", $("santaBtn").classList.add("hidden");
    }, $("santaTarget").textContent = "???", $("santaBtn").classList.remove("hidden");
  } else $("santaCard").classList.add("hidden");
  const e = markMode === "today" ? workDate() : tomorrowDate();
  if ($("btnMarkToday").classList.toggle("active", markMode === "today"), $("btnMarkTomorrow").classList.toggle("active", markMode === "tomorrow"), $("mdate").textContent = fmt(e), $("mark-card").classList.toggle("hidden", !t), !t) {
    $("mine").innerHTML = '<p class="mute">\u0412\u0430\u0441 \u043D\u0435\u0442 \u0432 \u0441\u043F\u0438\u0441\u043A\u0435. \u041E\u0431\u0440\u0430\u0442\u0438\u0442\u0435\u0441\u044C \u043A \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0435.</p>';
    return;
  }
  $("chips").innerHTML || renderChips(t);
  const n = checkCkvr(t);
  document.querySelectorAll(".chip[data-v='\u0426']").forEach((p) => p.classList.toggle("hidden", !n));
  const s = '<option value="+">\u042F \u043D\u0430 \u043F\u0430\u0440\u0435</option>' + (n ? CODES : CODES.filter((p) => p !== "\u0426")).map((p) => `<option value="${p}">${LABELS[p]}</option>`).join("");
  $("mall").dataset.ckr !== String(n) && ($("mall").innerHTML = s, [0, 1, 2, 3].forEach((p) => {
    const f = $("mp" + p).value;
    $("mp" + p).innerHTML = s, $("mp" + p).value = f || "+";
  }), $("mall").dataset.ckr = String(n));
  const a = getMark(e, t), o = a ? Math.max(0, getLimit() - (a.c || 1)) : getLimit(), i = !!a && !isHead && (a.by === "h" || o <= 0 || pairsOf(a).includes("\u041F\u041D"));
  if ($("mstate").innerHTML = a ? `<span class="ok">${a.by === "h" ? "\u0421\u0442\u0430\u0440\u043E\u0441\u0442\u0430" : "\u041E\u0442\u043C\u0435\u0447\u0435\u043D\u043E"}:</span> ` + descH(a, true) + (hoursOf(a) ? ` (${hoursOf(a)} \u0447)` : "") + '<div class="mute">' + (i ? "\u0414\u0430\u043B\u044C\u0448\u0435 \u2014 \u0442\u043E\u043B\u044C\u043A\u043E \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430." : "\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C \u0438\u0437\u043C\u0435\u043D\u0435\u043D\u0438\u0439: " + o) + "</div>" : '<span class="ok">\u041F\u043E \u0443\u043C\u043E\u043B\u0447\u0430\u043D\u0438\u044E: \u043F\u0440\u0438\u0441\u0443\u0442\u0441\u0442\u0432\u0443\u0435\u0442.</span> <span class="mute">\u0415\u0441\u043B\u0438 \u043D\u0435\u0442 \u2014 \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u043F\u0440\u0438\u0447\u0438\u043D\u0443.</span>', !dirty) {
    const p = a ? pairsOf(a) : emptyP();
    [0, 1, 2, 3].forEach((f) => $("mp" + f).value = p[f] || "+"), $("mall").value = p.every((f) => f === p[0]) && p[0] || "+", $("pairsDet").open = !p.every((f) => f === p[0]), $("pnReasonBox").classList.toggle("hidden", !p.includes("\u041F\u041D")), $("pnReason").value = a && a.msg ? a.msg : "", $("sickDet").classList.toggle("hidden", !(p.includes("\u0411") || p.includes("\u0426"))), $("sickHours").value = a && a.sickH !== void 0 ? a.sickH : "";
  }
  ["mall", "mp0", "mp1", "mp2", "mp3", "msave", "pnReason", "sickHours", "sickFrom", "sickTo"].forEach((p) => $(p).disabled = i), paintChips();
  const c = db.base[k(t)], r = !!c;
  $("baseTot").value = c ? c.tot || 0 : "", $("basePn").value = c ? c.pn || 0 : "", $("baseTot").disabled = r, $("basePn").disabled = r, $("saveBase").disabled = r, $("saveBase").textContent = r ? "\u0423\u0436\u0435 \u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u043E" : "\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C", $("baseHint").textContent = r ? "\u0412\u043D\u0435\u0441\u0442\u0438 \u043C\u043E\u0436\u043D\u043E \u043E\u0434\u0438\u043D \u0440\u0430\u0437. \u0418\u0441\u043F\u0440\u0430\u0432\u0438\u0442\u044C \u2014 \u0447\u0435\u0440\u0435\u0437 \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0443." : "\u0427\u0430\u0441\u044B \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432 \u0434\u043E \u044D\u0442\u043E\u0433\u043E \u0441\u0430\u0439\u0442\u0430 (\u0432\u043D\u043E\u0441\u0438\u0442\u0441\u044F 1 \u0440\u0430\u0437).";
  const d = stats()[t], u = [];
  Object.keys(db.marks).sort().reverse().forEach((p) => {
    const f = getMark(p, t);
    f && hoursOf(f) && u.push([p, f]);
  });
  let m = c && (c.tot || c.pn) ? `<p class="mute" style="margin:4px 0 10px">\u0412\u043A\u043B\u044E\u0447\u0430\u044F \u043F\u0440\u043E\u0448\u043B\u044B\u0435 \u0447\u0430\u0441\u044B (\u0412\u0441\u0435\u0433\u043E: ${c.tot}, \u041F\u041D: ${c.pn})</p>` : "";
  $("mine").innerHTML = `<p style="margin-bottom:4px"><span class="tag">\u0412\u0441\u0435\u0433\u043E: ${d.tot} \u0447</span><span class="tag ${d.by.\u041F\u041D ? "pn" : ""}">\u041F\u041D: ${d.by.\u041F\u041D || 0} \u0447</span></p>` + m + (u.length ? '<div class="scroll"><table><thead><tr><th>\u0414\u0430\u0442\u0430</th><th>\u041F\u0440\u0438\u0447\u0438\u043D\u0430</th><th>\u0427\u0430\u0441\u044B</th></tr></thead><tbody>' + u.map(([p, f]) => `<tr><td>${fmt(p)}</td><td>${descH(f, true)}</td><td>${hoursOf(f)}</td></tr>`).join("") + "</tbody></table></div>" : '<p class="mute">\u041F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432 \u043D\u0435\u0442.</p>'), renderGroupList();
}
function renderGroupList() {
  const t = workDate(), e = db.students.filter((s) => getMark(t, s) && (hoursOf(getMark(t, s)) > 0 || pairsOf(getMark(t, s)).includes("\u041D"))), n = db.students.filter((s) => {
    const a = getMark(t, s);
    return !(a && pairsOf(a).some(Boolean));
  });
  $("stu-group").innerHTML = e.length ? e.map((s) => `<div style="padding:8px 0;border-bottom:1px solid var(--line)"><b>${esc(s)}</b>: ${descH(getMark(t, s), false)} ${hoursOf(getMark(t, s)) ? `(${hoursOf(getMark(t, s))} \u0447)` : ""}${subjHtml(getMark(t, s), t)}</div>`).join("") : '<div class="empty-ok"><span aria-hidden="true">\u2705</span><b>\u0421\u0435\u0433\u043E\u0434\u043D\u044F \u0432\u0441\u0435 \u043D\u0430 \u043C\u0435\u0441\u0442\u0435</b><small>\u041E\u0442\u0441\u0443\u0442\u0441\u0442\u0432\u0443\u044E\u0449\u0438\u0445 \u043D\u0435\u0442</small></div>', n.length && ($("stu-group").innerHTML += `<details class="fold"><summary>\u0411\u0435\u0437 \u043E\u0442\u043C\u0435\u0442\u043E\u043A (${n.length})</summary><div class="mute" style="margin-top:5px">${n.map(esc).join("<br>")}</div></details>`);
}
function rollover() {
  const t = workDate();
  t !== lastWork && ($("date").value === lastWork && ($("date").value = t), lastWork = t, undo = [], dirty = false, render());
}
function schedule() {
  const t = /* @__PURE__ */ new Date(), e = new Date(t);
  e.setHours(RESET_HOUR, 0, 1, 0), e <= t && e.setDate(e.getDate() + 1), setTimeout(() => {
    rollover(), schedule();
  }, e - t);
}
if (document.addEventListener("visibilitychange", () => {
  document.hidden || rollover();
}), setInterval(async () => {
  if (!document.hidden) {
    if (me && DB_URL && (!document.activeElement || !document.activeElement.matches("select,input,textarea"))) {
      const t = JSON.stringify(db);
      await pull(), isHead && studentsFixed && (putStudents(), studentsFixed = false), JSON.stringify(db) !== t && (render(), window._dvPaint && window._dvPaint());
    }
    rollover();
  }
}, 3e4), $("pwToggle").onclick = () => {
  db.cfg = db.cfg || {}, db.cfg.pwLogin = !db.cfg.pwLogin, save(), net("/cfg/pwLogin", db.cfg.pwLogin), logAct(db.cfg.pwLogin ? "\u0432\u043A\u043B\u044E\u0447\u0438\u043B \u0432\u0445\u043E\u0434 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E" : "\u0432\u044B\u043A\u043B\u044E\u0447\u0438\u043B \u0432\u0445\u043E\u0434 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E"), render();
}, $("pwSetBtn").onclick = async () => {
  const t = $("pwName").value, e = $("pwVal").value;
  if (!t) return;
  if (e.length < 4) {
    $("pwMsg").textContent = "\u041F\u0430\u0440\u043E\u043B\u044C \u2014 \u043C\u0438\u043D\u0438\u043C\u0443\u043C 4 \u0441\u0438\u043C\u0432\u043E\u043B\u0430.";
    return;
  }
  const n = await hashPw(t, e);
  db.users[k(t)] = n, save(), await net("/users/" + encodeURIComponent(k(t)), n), logAct("\u0437\u0430\u0434\u0430\u043B \u043F\u0430\u0440\u043E\u043B\u044C", t), $("pwVal").value = "", $("pwMsg").textContent = "\u041F\u0430\u0440\u043E\u043B\u044C \u0434\u043B\u044F " + t + " \u0437\u0430\u0434\u0430\u043D. \u041F\u0435\u0440\u0435\u0434\u0430\u0439\u0442\u0435 \u0435\u0433\u043E \u043B\u0438\u0447\u043D\u043E.", render();
}, $("pwResetAll").onclick = async () => {
  confirm("\u041E\u0431\u043D\u0443\u043B\u0438\u0442\u044C \u043F\u0430\u0440\u043E\u043B\u0438 \u0412\u0421\u0415\u041C \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430\u043C? \u041A\u0430\u0436\u0434\u044B\u0439 \u0437\u0430\u0434\u0430\u0441\u0442 \u043D\u043E\u0432\u044B\u0439 \u043F\u0440\u0438 \u0441\u043B\u0435\u0434\u0443\u044E\u0449\u0435\u043C \u0432\u0445\u043E\u0434\u0435 \u043F\u043E \u043F\u0430\u0440\u043E\u043B\u044E.") && (db.users = {}, save(), await net("/users", null), logAct("\u043E\u0431\u043D\u0443\u043B\u0438\u043B \u043F\u0430\u0440\u043E\u043B\u0438 \u0432\u0441\u0435\u043C"), $("pwMsg").textContent = "\u041F\u0430\u0440\u043E\u043B\u0438 \u043E\u0431\u043D\u0443\u043B\u0435\u043D\u044B \u0443 \u0432\u0441\u0435\u0445.", render());
}, $("thCancelBtn").onclick = () => {
  db.cfg.tempHead = null, save(), net("/cfg", db.cfg), render();
}, $("ckvrAdd").onclick = () => {
  const t = $("ckvrName").value;
  db.cfg = db.cfg || {}, db.cfg.ckvr = db.cfg.ckvr || [], !db.cfg.ckvr.some((e) => norm(e) === norm(t)) && (db.cfg.ckvr.push(t), save(), net("/cfg", db.cfg), logAct("\u0432\u044B\u0434\u0430\u043B \u043F\u0440\u0430\u0432\u0430 \u0426\u041A\u0412\u0420", t), render());
}, $("ckvrDel").onclick = () => {
  const t = $("ckvrName").value;
  !db.cfg || !db.cfg.ckvr || (db.cfg.ckvr = db.cfg.ckvr.filter((e) => norm(e) !== norm(t)), save(), net("/cfg", db.cfg), logAct("\u0437\u0430\u0431\u0440\u0430\u043B \u043F\u0440\u0430\u0432\u0430 \u0426\u041A\u0412\u0420", t), render());
}, $("santaToggle").onclick = () => {
  if (db.cfg = db.cfg || {}, db.cfg.santa) {
    if (!confirm("\u041E\u0442\u043C\u0435\u043D\u0438\u0442\u044C \u0438\u0433\u0440\u0443? \u0412\u0441\u0435 \u043D\u0430\u0437\u043D\u0430\u0447\u0435\u043D\u043D\u044B\u0435 \u043F\u0430\u0440\u044B \u0431\u0443\u0434\u0443\u0442 \u0443\u0434\u0430\u043B\u0435\u043D\u044B.")) return;
    db.cfg.santa = false, db.cfg.santaMap = null, logAct("\u043E\u0442\u043C\u0435\u043D\u0438\u043B \u0438\u0433\u0440\u0443 \u0422\u0430\u0439\u043D\u044B\u0439 \u0421\u0430\u043D\u0442\u0430");
  } else {
    const t = [...db.students].sort(() => Math.random() - 0.5), e = {};
    t.forEach((n, s) => e[n] = t[(s + 1) % t.length]), db.cfg.santa = true, db.cfg.santaMap = e, logAct("\u0437\u0430\u043F\u0443\u0441\u0442\u0438\u043B \u0422\u0430\u0439\u043D\u043E\u0433\u043E \u0421\u0430\u043D\u0442\u0443");
  }
  save(), net("/cfg", db.cfg), render();
}, $("limitBtn").onclick = () => {
  const t = Math.min(10, Math.max(1, parseInt($("limitIn").value) || 2));
  db.cfg.limit = t, save(), net("/cfg/limit", t), logAct("\u0438\u0437\u043C\u0435\u043D\u0438\u043B \u043B\u0438\u043C\u0438\u0442 \u043E\u0442\u043C\u0435\u0442\u043E\u043A \u0432 \u0434\u0435\u043D\u044C: " + t), render();
}, $("delStuBtn").onclick = () => {
  const t = $("delStu").value, e = (s) => {
    $("delStuMsg").textContent = s;
  };
  if (!t || !isHead || isJourn()) return;
  if (HEADS.some((s) => norm(s) === norm(t)) || norm(t) === norm(SUPER_ADMIN)) {
    e("\u0421\u0442\u0430\u0440\u043E\u0441\u0442\u0443 \u0438\u043B\u0438 \u0430\u0434\u043C\u0438\u043D\u0438\u0441\u0442\u0440\u0430\u0442\u043E\u0440\u0430 \u0443\u0434\u0430\u043B\u0438\u0442\u044C \u043D\u0435\u043B\u044C\u0437\u044F.");
    return;
  }
  if (!confirm("\u0423\u0434\u0430\u043B\u0438\u0442\u044C \xAB" + t + "\xBB \u0438\u0437 \u0433\u0440\u0443\u043F\u043F\u044B? \u0411\u0443\u0434\u0443\u0442 \u0443\u0434\u0430\u043B\u0435\u043D\u044B \u0435\u0433\u043E \u043E\u0442\u043C\u0435\u0442\u043A\u0438, \u043F\u0430\u0440\u043E\u043B\u044C, \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u0438 \u043F\u0440\u0438\u0432\u044F\u0437\u043A\u0430 Telegram.")) return;
  const n = k(t);
  db.students = db.students.filter((s) => s !== t), putStudents(), Object.keys(db.marks).forEach((s) => {
    const a = db.marks[s];
    a && a[n] !== void 0 && (delete a[n], Object.keys(a).length || delete db.marks[s], net("/marks/" + s + "/" + encodeURIComponent(n), null));
  }), delete db.users[n], net("/users/" + encodeURIComponent(n), null), delete db.base[n], net("/base/" + encodeURIComponent(n), null), db.cfg = db.cfg || {}, db.cfg.tg && delete db.cfg.tg[n], db.cfg.ckvr && (db.cfg.ckvr = db.cfg.ckvr.filter((s) => norm(s) !== norm(t))), db.cfg.tgId && Object.keys(db.cfg.tgId).forEach((s) => {
    db.cfg.tgId[s] === t && delete db.cfg.tgId[s];
  }), db.cfg.removed = [...(db.cfg.removed || []).filter((s) => norm(s) !== norm(t)), t], save(), net("/cfg", db.cfg), logAct("\u0443\u0434\u0430\u043B\u0438\u043B \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430 \u0438\u0437 \u0433\u0440\u0443\u043F\u043F\u044B", t), e("\xAB" + t + "\xBB \u0443\u0434\u0430\u043B\u0451\u043D \u0438\u0437 \u0433\u0440\u0443\u043F\u043F\u044B."), render();
}, $("rpwBtn").onclick = () => {
  const t = $("rpw").value;
  if (t) {
    if (!db.users[k(t)]) {
      $("rpwMsg").textContent = t + ": \u043F\u0430\u0440\u043E\u043B\u044C \u0435\u0449\u0451 \u043D\u0435 \u0441\u043E\u0437\u0434\u0430\u043D.";
      return;
    }
    delete db.users[k(t)], save(), net("/users/" + encodeURIComponent(k(t)), null), logAct("\u0441\u0431\u0440\u043E\u0441\u0438\u043B \u043F\u0430\u0440\u043E\u043B\u044C", t), $("rpwMsg").textContent = "\u041F\u0430\u0440\u043E\u043B\u044C \u0441\u0431\u0440\u043E\u0448\u0435\u043D. " + t + " \u0437\u0430\u0434\u0430\u0441\u0442 \u043D\u043E\u0432\u044B\u0439 \u043F\u0440\u0438 \u0441\u043B\u0435\u0434\u0443\u044E\u0449\u0435\u043C \u0432\u0445\u043E\u0434\u0435.", render();
  }
}, $("rbaseBtn").onclick = () => {
  const t = $("rbase").value;
  if (t) {
    if (!db.base[k(t)]) {
      $("rbaseMsg").textContent = t + ": \u0447\u0430\u0441\u044B \u0435\u0449\u0451 \u043D\u0435 \u0432\u043D\u043E\u0441\u0438\u043B\u0438\u0441\u044C.";
      return;
    }
    delete db.base[k(t)], save(), net("/base/" + encodeURIComponent(k(t)), null), logAct("\u0441\u0431\u0440\u043E\u0441\u0438\u043B \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B", t), $("rbaseMsg").textContent = "\u0427\u0430\u0441\u044B \u0441\u0431\u0440\u043E\u0448\u0435\u043D\u044B. " + t + " \u0442\u0435\u043F\u0435\u0440\u044C \u043C\u043E\u0436\u0435\u0442 \u0432\u043D\u0435\u0441\u0442\u0438 \u0438\u0445 \u0437\u0430\u043D\u043E\u0432\u043E.", render();
  }
}, "serviceWorker" in navigator) {
  let t = false;
  navigator.serviceWorker.addEventListener("controllerchange", () => {
    t || !navigator.serviceWorker.controller || (t = true, location.reload());
  }), addEventListener("load", () => navigator.serviceWorker.register("./sw.js", { updateViaCache: "none" }).then((e) => e.update()).catch((e) => {
    window.__swErr = String(e && e.message || e);
  }));
}
const MONTHS = ["\u042F\u043D\u0432\u0430\u0440\u044C", "\u0424\u0435\u0432\u0440\u0430\u043B\u044C", "\u041C\u0430\u0440\u0442", "\u0410\u043F\u0440\u0435\u043B\u044C", "\u041C\u0430\u0439", "\u0418\u044E\u043D\u044C", "\u0418\u044E\u043B\u044C", "\u0410\u0432\u0433\u0443\u0441\u0442", "\u0421\u0435\u043D\u0442\u044F\u0431\u0440\u044C", "\u041E\u043A\u0442\u044F\u0431\u0440\u044C", "\u041D\u043E\u044F\u0431\u0440\u044C", "\u0414\u0435\u043A\u0430\u0431\u0440\u044C"], esc = (t) => String(t).replace(/[&<>"]/g, (e) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[e]);
let calY = null, calM = 0, calSel = null;
const pnOf = (t) => pairsOf(t).filter((e) => e === "\u041F\u041D").length * PAIR_HOURS;
function renderCal() {
  if (tab !== "me" && tab !== "self" && !(window.MINI && MINI.merge && tab === "mark") || !me) return;
  if (calY === null) {
    const [d, u] = workDate().split("-");
    calY = +d, calM = +u - 1;
  }
  const t = $("calU"), e = myName() || "";
  if (!e) {
    t.innerHTML = '<p class="mute">\u0412\u0430\u0441 \u043D\u0435\u0442 \u0432 \u0441\u043F\u0438\u0441\u043A\u0435. \u041E\u0431\u0440\u0430\u0442\u0438\u0442\u0435\u0441\u044C \u043A \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0435.</p>';
    return;
  }
  const n = workDate(), s = calY + "-" + pad(calM + 1), a = (new Date(calY, calM, 1).getDay() + 6) % 7, o = new Date(calY, calM + 1, 0).getDate();
  let i = "", c = 0;
  ["\u041F\u043D", "\u0412\u0442", "\u0421\u0440", "\u0427\u0442", "\u041F\u0442", "\u0421\u0431", "\u0412\u0441"].forEach((d) => i += `<div class="dh">${d}</div>`);
  for (let d = 0; d < a; d++) i += "<div></div>";
  for (let d = 1; d <= o; d++) {
    const u = s + "-" + pad(d), m = getMark(u, e), p = m ? pnOf(m) : 0;
    c += p, new Date(calY, calM, d).getDay() !== 0 ? i += `<button type="button" class="d ${p ? "pn" : ""}${u === n ? " today" : ""}${u === calSel ? " sel" : ""}" data-d="${u}"><span>${d}</span><small>${p || ""}</small></button>` : i += `<div class="d mute" style="border:none; background:transparent; font-size:10px; display:flex; align-items:center; justify-content:center;">${d}</div>`;
  }
  let r = "";
  if (calSel && calSel.startsWith(s + "-")) {
    const d = getMark(calSel, e), u = d ? pnOf(d) : 0;
    let m = '<div class="mute">\u041F\u041D \u043D\u0435\u0442.</div>';
    u && (m = `<div>\u041F\u041D: ${pairsOf(d).map((p, f) => p === "\u041F\u041D" ? f + 1 : 0).filter(Boolean).join(", ")} \u043F. (${u} \u0447)${d.msg ? "<br>\u041F\u0440\u0438\u0447\u0438\u043D\u0430: " + esc(d.msg) : ""}</div>`), r = `<div class="caldet"><b>${fmt(calSel)}</b>${m}</div>`;
  }
  t.innerHTML = `<div class="calbox"><div class="calhd"><button type="button" data-c="-1" aria-label="\u041F\u0440\u0435\u0434\u044B\u0434\u0443\u0449\u0438\u0439 \u043C\u0435\u0441\u044F\u0446">\u2039</button><b>${MONTHS[calM]} ${calY}</b><button type="button" data-c="1" aria-label="\u0421\u043B\u0435\u0434\u0443\u044E\u0449\u0438\u0439 \u043C\u0435\u0441\u044F\u0446">\u203A</button></div><div class="cal">${i}</div><div class="cleg"><span><i class="pn"></i>\u041F\u041D</span><span>\xB7 \u0447\u0438\u0441\u043B\u043E \u2014 \u0447\u0430\u0441\u043E\u0432</span></div><div class="calsum">\u041F\u041D \u0437\u0430 \u043C\u0435\u0441\u044F\u0446: <b class="${c ? "pn" : ""}">${c} \u0447</b></div>${r}</div>`;
}
function calClick(t) {
  const e = t.target.closest("button");
  if (e) {
    if (e.dataset.c) calM += +e.dataset.c, calM > 11 && (calM = 0, calY++), calM < 0 && (calM = 11, calY--), calSel = null;
    else if (e.dataset.d) calSel = calSel === e.dataset.d ? null : e.dataset.d;
    else return;
    renderCal();
  }
}
$("calU").onclick = calClick;
const MAX_PICK = 2;
function pickers(t, e) {
  const n = (db.picks || {})[t] || {}, s = [];
  return db.students.forEach((a) => {
    const o = n[k(a)];
    o && o.i === e && s.push(a);
  }), s;
}
function ansBtn(t, off) {
  const r0 = ((db.picks || {})[t.dataset.pk] || {})[k(myName())] || {}, r = r0.i === +t.dataset.qi ? r0 : {}, has = !!(r.a || r.ph || r.mq);
  return '<button type="button" class="q-ans' + (has ? " has" : "") + '"' + (off ? " disabled" : "") + ' aria-label="Вопросы мне">✎ Вопросы мне' + (has ? " ✓" : "") + (r.ph ? " \uD83D\uDCF7" : "") + "</button>";
}
function qaOthers(t, a, s) {
  const m = (db.picks || {})[t.dataset.pk] || {};
  return a.filter((n) => n !== s).map((n) => {
    const r = m[k(n)] || {};
    if (!(r.mq || r.a || r.ph)) return "";
    return '<details class="q-qa"><summary>' + esc(n) + ": вопрос и ответ</summary>" + (r.mq ? '<div class="q-qa-b"><b>Вопрос</b><p>' + esc(r.mq) + "</p></div>" : "") + (r.a ? '<div class="q-qa-b"><b>Ответ</b><p>' + esc(r.a) + "</p></div>" : "") + (r.ph ? '<div class="q-qa-ph">\uD83D\uDCF7 к ответу приложено фото</div>' : "") + "</details>";
  }).join("");
}
function paintPick(t) {
  const e = t.querySelector(".q-slot");
  if (!e) return;
  const n = +t.dataset.qi, s = me && myName(), a = pickers(t.dataset.pk, n), o = !!s && a.includes(s), i = !o && a.length >= MAX_PICK;
  e.innerHTML = '<button type="button" class="q-vote' + (o ? " on" : "") + '"' + (s && !i ? "" : " disabled") + ">" + (o ? "\u2713 \u041C\u043E\u0439 \u0432\u043E\u043F\u0440\u043E\u0441" : i ? "\u0417\u0430\u043D\u044F\u0442\u043E" : "\u0411\u0435\u0440\u0443") + (a.length ? " \xB7 " + a.length + "/" + MAX_PICK : "") + "</button>" + (s ? ansBtn(t, i) : "") + (a.length ? '<span class="q-who">' + a.map(esc).join(", ") + "</span>" : "") + qaOthers(t, a, s);
}
function paintPicks(t) {
  (t || document).querySelectorAll("li[data-pk]").forEach(paintPick);
}
function togglePick(t) {
  const e = myName();
  if (!e) return;
  const n = t.dataset.pk, s = +t.dataset.qi, a = k(e);
  db.picks = db.picks || {};
  {
    const r = (db.picks[n] || {})[a];
    if (!(r && r.i === s) && pickers(n, s).filter((d) => d !== e).length >= MAX_PICK) {
      window.hzToast && hzToast("\u041D\u0430 \u044D\u0442\u043E\u0442 \u0432\u043E\u043F\u0440\u043E\u0441 \u0443\u0436\u0435 2 \u0447\u0435\u043B\u043E\u0432\u0435\u043A\u0430"), paintPicks(t.closest("ol"));
      return;
    }
  }
  db.picks[n] = db.picks[n] || {};
  const o = db.picks[n][a], i = "/picks/" + n + "/" + encodeURIComponent(a), c = fmt(n.slice(0, 10));
  if (o && o.i === s) delete db.picks[n][a], window.hzPickGone && hzPickGone(n, a, o), Object.keys(db.picks[n]).length || delete db.picks[n], save(), net(i, null), logAct("\u0441\u043D\u044F\u043B \u0432\u044B\u0431\u043E\u0440 \u0432\u043E\u043F\u0440\u043E\u0441\u0430 " + (s + 1) + " (" + c + ", " + t.dataset.subj + ")", e);
  else {
    const r = { i: s, s: t.dataset.subj || "", q: (t.querySelector(".q-text") || {}).textContent || "" };
    db.picks[n][a] = r, save(), net(i, r), logAct("\u0432\u044B\u0431\u0440\u0430\u043B \u0432\u043E\u043F\u0440\u043E\u0441 " + (s + 1) + " (" + c + ", " + r.s + ")", e);
  }
  paintPicks(t.closest("ol"));
}
let statMode = lsGet("absence:statMode") === "perf" ? "perf" : "abs";
function paintStatMode() {
  $("stAbs").classList.toggle("active", statMode === "abs"), $("stPerf").classList.toggle("active", statMode === "perf"), $("stat").classList.toggle("perf", statMode === "perf"), $("sortStat").options[1].textContent = statMode === "perf" ? "\u041F\u043E \u0432\u043E\u043F\u0440\u043E\u0441\u0430\u043C" : "\u041F\u043E \u0447\u0430\u0441\u0430\u043C", $("sortStat").options[2] && ($("sortStat").options[2].hidden = statMode === "perf", statMode === "perf" && $("sortStat").value === "pn" && ($("sortStat").value = "name"));
}
$("stAbs").onclick = () => {
  statMode = "abs", lsSet("absence:statMode", "abs"), render();
}, $("stPerf").onclick = () => {
  statMode = "perf", lsSet("absence:statMode", "perf"), render();
};
function renderPerf() {
  const t = $("from").value, e = $("to").value;
  updateRng();
  const n = {}, s = {};
  db.students.forEach((c) => {
    n[c] = [], s[k(c)] = c;
  }), Object.keys(db.picks || {}).sort().forEach((c) => {
    const r = c.slice(0, 10);
    if (t && r < t || e && r > e) return;
    const d = db.picks[c] || {};
    Object.keys(d).forEach((u) => {
      const m = s[u];
      m && d[u] && n[m].push({ d: r, s: d[u].s || "", q: d[u].q || "" });
    });
  });
  const a = Object.entries(n).sort($("sortStat").value === "hours" ? (c, r) => r[1].length - c[1].length || c[0].localeCompare(r[0], "ru") : (c, r) => c[0].localeCompare(r[0], "ru")), o = Math.max(1, ...a.map((c) => c[1].length)), i = window._statOpen || (window._statOpen = /* @__PURE__ */ new Set());
  $("stat").style.setProperty("--n", Math.max(a.length, 1)), $("stat").innerHTML = '<div class="shead"><span class="sname">\u0421\u0442\u0443\u0434\u0435\u043D\u0442</span><span class="c" style="flex-basis:64px">\u0412\u043E\u043F\u0440\u043E\u0441\u043E\u0432</span></div>' + a.map(([c, r]) => {
    const d = r.length ? r.map((u) => '<div class="mute" style="font-size:12px;margin-top:3px"><b>' + fmt(u.d) + "</b> \xB7 " + esc(u.s) + " \u2014 " + esc(u.q) + "</div>").join("") : '<span class="mute">\u0412\u043E\u043F\u0440\u043E\u0441\u044B \u043D\u0435 \u0432\u044B\u0431\u0438\u0440\u0430\u043B\u0438\u0441\u044C</span>';
    return '<div class="srow' + (i.has(c) ? " open" : "") + '" data-n="' + esc(c) + '" style="--w:' + Math.round(r.length / o * 100) + '%"><div class="s1"><span class="sname">' + esc(nmc(c)) + '</span><span class="c" style="flex-basis:64px"><b>' + r.length + '</b></span></div><div class="sdet">' + d + "</div></div>";
  }).join("");
}
let infoTab = "new";
const LOG_NOISE = /^(вышел|выход|вход)/i;
let logCache = [], logQ = "", logLimit = 150;
function logDayLabel(t) {
  const e = new Date(t), n = /* @__PURE__ */ new Date(), s = (o) => new Date(o.getFullYear(), o.getMonth(), o.getDate()).getTime(), a = Math.round((s(n) - s(e)) / 864e5);
  return a === 0 ? "\u0421\u0435\u0433\u043E\u0434\u043D\u044F" : a === 1 ? "\u0412\u0447\u0435\u0440\u0430" : e.getDate() + " " + RU_MON_G[e.getMonth()] + (e.getFullYear() !== n.getFullYear() ? " " + e.getFullYear() : "");
}
function renderLogList() {
  const t = document.getElementById("logList");
  if (!t) return;
  const e = logCache.filter((i) => !logQ || ((i.w || "") + " " + i.a + " " + (i.n || "")).toLowerCase().includes(logQ)), n = e.slice(0, logLimit);
  if (!n.length) {
    t.innerHTML = '<p class="mute">\u041D\u0438\u0447\u0435\u0433\u043E \u043D\u0435 \u043D\u0430\u0439\u0434\u0435\u043D\u043E.</p>';
    return;
  }
  let s = "", a = "";
  for (const i of n) {
    const c = logDayLabel(i.t);
    c !== a && (a = c, s += `<div class="lg-day">${esc(c)}</div>`);
    const r = new Date(i.t);
    s += `<div class="lg-row"><span class="lg-t">${pad(r.getHours())}:${pad(r.getMinutes())}</span><div class="lg-b"><b>${esc(i.w || "?")}</b> ${esc(i.a)}${i.m === "tg" ? " \u0447\u0435\u0440\u0435\u0437 Telegram" : ""}${i.tg && i.tg.u ? ` <span class="lg-for">@${esc(i.tg.u)}</span>` : ""}${i.n && i.n !== i.w ? ` <span class="lg-for">\u0434\u043B\u044F ${esc(i.n)}</span>` : ""}</div></div>`;
  }
  e.length > n.length && (s += `<button type="button" id="logMore" class="quiet" style="width:100%;margin-top:10px">\u041F\u043E\u043A\u0430\u0437\u0430\u0442\u044C \u0435\u0449\u0451 (${e.length - n.length})</button>`), t.innerHTML = s;
  const o = document.getElementById("logMore");
  o && (o.onclick = () => {
    logLimit += 150, renderLogList();
  });
}
function renderInfoModal() {
  if ($("tabLog").classList.toggle("hidden", !isHead || isJourn()), (!isHead || isJourn()) && infoTab === "log" && (infoTab = "new"), $("tabLog").classList.toggle("main", infoTab === "log"), $("tabNew").classList.toggle("main", infoTab === "new"), infoTab === "log") {
    const t = canSvc();
    logCache = Object.values(db.log || {}).filter((e) => !LOG_NOISE.test(String(e.a || "").trim())).map((e) => ({ ...e, a: String(e.a || "").replace(/\s+и вошёл$/i, "") })).filter((e) => t || norm(e.w) === norm(me) || /^вошёл/i.test(String(e.a || "").trim())).sort((e, n) => n.t - e.t), logQ = "", logLimit = 150, logCache.length ? ($("infoContent").innerHTML = '<div class="lg-bar"><input id="logQ" type="search" placeholder="\u041F\u043E\u0438\u0441\u043A: \u0438\u043C\u044F \u0438\u043B\u0438 \u0434\u0435\u0439\u0441\u0442\u0432\u0438\u0435" autocomplete="off"><button type="button" id="clearLogsBtn" class="danger" title="\u041E\u0447\u0438\u0441\u0442\u0438\u0442\u044C \u043B\u043E\u0433">\u{1F5D1}</button></div><div id="logList"></div>', renderLogList(), $("logQ").oninput = (e) => {
      logQ = e.target.value.trim().toLowerCase(), logLimit = 150, renderLogList();
    }, $("clearLogsBtn").onclick = async () => {
      if (isHead && !isJourn() && confirm("Очистить лог действий?")) {
        if (t) db.log = {}, save(), await net("/log", null);
        else {
          for (const [e, n] of Object.entries(db.log || {})) norm(n.w) === norm(me) && (delete db.log[e], net("/log/" + e, null));
          save();
        }
        renderInfoModal();
      }
    }) : $("infoContent").innerHTML = '<p class="mute">\u041B\u043E\u0433 \u043F\u0443\u0441\u0442.</p>';
  } else $("infoContent").innerHTML = window.newsHtml ? window.newsHtml() : '<p class="mute">\u041F\u043E\u043A\u0430 \u043D\u0438\u0447\u0435\u0433\u043E \u043D\u043E\u0432\u043E\u0433\u043E.</p>';
}
$("infoBtn").onclick = (t) => {
  t.stopPropagation(), $("legendBox").classList.add("hidden");
  const e = $("infoModal").classList.contains("hidden");
  $("infoModal").classList.toggle("hidden", !e), e && renderInfoModal();
}, $("infoClose2").onclick = () => $("infoModal").classList.add("hidden"), $("tabLog").onclick = () => {
  infoTab = "log", renderInfoModal();
}, $("tabNew").onclick = () => {
  infoTab = "new", renderInfoModal();
};
function legend(t) {
  $("infoModal").classList.add("hidden"), $("legendBox").classList.toggle("hidden", !t), $("legendBtn").setAttribute("aria-expanded", t ? "true" : "false");
}
$("legendBtn").onclick = (t) => {
  t.stopPropagation(), legend($("legendBox").classList.contains("hidden"));
}, document.addEventListener("click", (t) => {
  !t.target.closest(".floatBox") && !t.target.closest("#legendBtn") && !t.target.closest("#infoBtn") && ($("legendBox").classList.add("hidden"), $("infoModal").classList.add("hidden"), $("legendBtn").setAttribute("aria-expanded", "false"));
}), document.addEventListener("keydown", (t) => {
  t.key === "Escape" && ($("legendBox").classList.add("hidden"), $("infoModal").classList.add("hidden"));
});
const LENS_GX = 14, LENS_GY = 10;
let navDrag = null, lensKey = "";
function lensMap(t, e) {
  const n = Math.min(window.devicePixelRatio || 1, 2), s = Math.max(2, Math.round(t * n)), a = Math.max(2, Math.round(e * n)), o = document.createElement("canvas");
  o.width = s, o.height = a;
  const i = o.getContext("2d"), c = i.createImageData(s, a), r = e / 2, d = Math.min(r * 0.35, 7), u = 0.07, m = d + u * Math.max(t / 2, r);
  for (let p = 0; p < a; p++) for (let f = 0; f < s; f++) {
    const y = (f + 0.5) / n, C = (p + 0.5) / n, M = Math.max(r, Math.min(t - r, y)), x = y - M, D = C - r, S = Math.hypot(x, D);
    let B = 0, T = 0;
    if (S < r) {
      const A = S / r, j = d * Math.pow(A, 2.2);
      S > 1e-3 && (B = -x / S * j, T = -D / S * j), B += -(y - t / 2) * u, T += -(C - r) * u;
    }
    const E = (p * s + f) * 4;
    c.data[E] = Math.max(0, Math.min(255, Math.round(127.5 + 127.5 * B / m))), c.data[E + 1] = Math.max(0, Math.min(255, Math.round(127.5 + 127.5 * T / m))), c.data[E + 2] = 128, c.data[E + 3] = 255;
  }
  return i.putImageData(c, 0, 0), { url: o.toDataURL("image/png"), S: 2 * m };
}
function lensFilter(t, e, n) {
  const s = lensMap(e, n);
  return `<filter id="${t}" x="0" y="0" width="${e}" height="${n}" filterUnits="userSpaceOnUse" primitiveUnits="userSpaceOnUse" color-interpolation-filters="sRGB"><feImage href="${s.url}" xlink:href="${s.url}" x="0" y="0" width="${e}" height="${n}" preserveAspectRatio="none" result="m"/><feDisplacementMap in="SourceGraphic" in2="m" scale="${s.S.toFixed(2)}" xChannelSelector="R" yChannelSelector="G"/></filter>`;
}
function ensureLens(t, e) {
}
function setLens(t, e, n, s) {
  const a = $("navLens");
  a.style.width = n + "px", a.style.height = s + "px", a.style.transform = `translate(${t}px,${e}px)`;
}
function navSync() {
  if (navDrag) return;
  const t = $("bnav"), e = $("navLens"), n = t.querySelector("button.on");
  if (!n) {
    e.style.display = "none";
    return;
  }
  const s = n.getBoundingClientRect();
  s.width && (e.style.display = "", s.width, s.height, setLens(s.left, s.top, s.width, s.height));
}
function renderNav(t) {
  $("bnav").innerHTML = t, navSync();
}
(function() {
  const t = $("bnav"), e = () => [...t.querySelectorAll("button")];
  let RC = null, RB = null;
  function n(a) {
    const o = RB || (RB = e());
    if (!o.length) return;
    const R = RC || (RC = o.map((b) => b.getBoundingClientRect())), i = R[0], c = R[R.length - 1], r = i.width, d = i.height, u = Math.max(i.left, Math.min(c.right - r, a - r / 2));
    setLens(u - LENS_GX / 2, i.top - LENS_GY / 2, r + LENS_GX, d + LENS_GY);
    const m = u + r / 2;
    let p = o[0], f = 1e9;
    if (o.forEach((y, k2) => {
      const C = R[k2], M = Math.abs(C.left + C.width / 2 - m);
      M < f && (f = M, p = y);
    }), navDrag.hot !== p.dataset.tab && (navDrag.hot = p.dataset.tab, o.forEach((y) => y.classList.toggle("hot", y === p)), navigator.vibrate)) try {
      navigator.vibrate(6);
    } catch {
    }
  }
  function s(a) {
    if (!navDrag) return;
    const o = navDrag.hot;
    try {
      t.releasePointerCapture(navDrag.id);
    } catch {
    }
    navDrag = null, RC = null, RB = null, t.classList.remove("dragging"), e().forEach((i) => i.classList.remove("hot")), $("navLens").classList.remove("drag");
    if (a && o && o !== (e().find((x) => x.classList.contains("on")) || { dataset: {} }).dataset.tab) {
      const b = e().find((x) => x.dataset.tab === o);
      if (b) {
        const q = b.getBoundingClientRect();
        setLens(q.left, q.top, q.width, q.height);
      }
      requestAnimationFrame(() => requestAnimationFrame(() => {
        goTab(o);
        requestAnimationFrame(navSync);
      }));
    } else {
      navSync();
      requestAnimationFrame(navSync);
    }
  }
  t.addEventListener("pointerdown", (a) => {
    if (!(a.button > 0 || !e().length)) {
      navDrag = { id: a.pointerId, hot: null };
      try {
        t.setPointerCapture(a.pointerId);
      } catch {
      }
      t.classList.add("dragging"), $("navLens").classList.add("drag"), n(a.clientX);
    }
  }), t.addEventListener("pointermove", (a) => {
    navDrag && a.pointerId === navDrag.id && n(a.clientX);
  }), t.addEventListener("pointerup", (a) => {
    navDrag && a.pointerId === navDrag.id && s(true);
  }), t.addEventListener("pointercancel", () => s(false)), t.addEventListener("click", (a) => {
    if (a.detail !== 0) return;
    const o = a.target.closest("button[data-tab]");
    o && goTab(o.dataset.tab);
  }), addEventListener("resize", navSync), window.visualViewport && visualViewport.addEventListener("resize", navSync), window.ResizeObserver && new ResizeObserver(navSync).observe(t), document.fonts && document.fonts.ready && document.fonts.ready.then(navSync);
})(), document.addEventListener("pointerdown", (t) => {
  if (document.documentElement.classList.contains("glass-theme")) return;
  const e = t.target.closest && t.target.closest("button");
  if (!e || e.disabled || e.closest("#bnav")) return;
  const n = e.getBoundingClientRect(), s = Math.max(n.width, n.height) * 2.2, a = document.createElement("span");
  a.className = "ripple", a.style.cssText = `width:${s}px;height:${s}px;left:${t.clientX - n.left - s / 2}px;top:${t.clientY - n.top - s / 2}px`, e.appendChild(a), setTimeout(() => a.remove(), 650);
}, true), $("modeSwitch").addEventListener("click", (t) => {
  const e = t.target.closest("button[data-m]");
  return; /* переключатель «Староста / Учащийся» убран: у старосты всегда вид старосты */
  const n = e.dataset.m === "head";
  n !== isHead && (lsSet("absence:mode", n ? "head" : "user"), isHead = n, isTempHead = false, tab = null, setSched(false, true), scrollTo(0, 0), show());
}), (function() {
  const t = $("sheet"), e = $("menuFab"), n = $("sheetScrim"), s = (o) => {
    t.classList.toggle("open", o), n.classList.toggle("open", o), e.classList.toggle("open", o), e.setAttribute("aria-expanded", o ? "true" : "false"), t.setAttribute("aria-hidden", o ? "false" : "true");
  };
  e.onclick = (o) => {
    o.stopPropagation(), s(!t.classList.contains("open"));
  }, n.onclick = () => s(false), t.addEventListener("click", (o) => {
    o.target.closest("#infoBtn,#legendBtn,#logout,.inst,#modeSwitch button,#schedBtn,#guestTile,#libTile,#codesTile,#svcBtn,#absTile") && s(false);
  }, true), document.addEventListener("keydown", (o) => {
    o.key === "Escape" && s(false);
  });
  let a = null;
  t.addEventListener("touchstart", (o) => {
    a = o.touches[0].clientY;
  }, { passive: true }), t.addEventListener("touchend", (o) => {
    a !== null && o.changedTouches[0].clientY - a > 70 && s(false), a = null;
  }, { passive: true });
})();
let SCH = null, schedOn = false;
const SUBJ_CODES = ["\u041F\u041D", "\u0411", "\u0426"];
function sParseTitle(t) {
  let e = t.replace(/\s+/g, " ").trim().replace(/^\d{1,2}[.:]\d{2}\s+/, "");
  e = e.replace(/Л\/з\s*№\s*[\d-]+/gi, " ").replace(/ауд\s*\.?\s*[\d-]+/gi, " ").replace(/Преподаватель\s*[\d.]*\d/gi, " ").replace(/с\/зал|Спортгородок/gi, " ").replace(/[А-ЯЁ][а-яё-]+\s+[А-ЯЁ]\.\s?[А-ЯЁ]\.?/g, " ").replace(/(^|\s)т\.\s*\d+(?:\.\d+)?(?:\s*[-–]\s*\d+(?:\.\d+)?)?/g, " ").replace(/\s*(?:,\s*\d+)+/g, " ");
  let n = "";
  for (const [s, a] of [[/(^|\s)Диф\.?\s?зач[её]т(?=[\s.,;]|$)/i, "\u0414\u0438\u0444. \u0437\u0430\u0447\u0451\u0442"], [/(^|\s)Лекция(?=[\s.,;]|$)/i, "\u041B\u0435\u043A\u0446\u0438\u044F"], [/(^|\s)Зач[её]т(?=[\s.,;]|$)/i, "\u0417\u0430\u0447\u0451\u0442"], [/(^|\s)Экзамен(?=[\s.,;]|$)/i, "\u042D\u043A\u0437\u0430\u043C\u0435\u043D"], [/(^|\s)[сc](?=[\s.,;]|$)/, "\u0421\u0435\u043C\u0438\u043D\u0430\u0440"], [/(^|\s)пр(?=[\s.,;]|$)/i, "\u041F\u0440\u0430\u043A\u0442\u0438\u043A\u0430"]]) if (s.test(e)) {
    n = a, e = e.replace(s, " ");
    break;
  }
  return e = e.replace(/\s+/g, " ").replace(/^[\s.,;·-]+|[\s.,;·-]+$/g, ""), { title: e || t.split(`
`)[0], kind: n };
}
function schLoad() {
  if (!SCH) {
    const t = $("schedData");
    if (!t) return null;
    SCH = JSON.parse(t.textContent), SCH.p = SCH.s.map(sParseTitle);
  }
  return SCH;
}
function subjHtml(t, e) {
  if (!t || !e) return "";
  let n;
  try {
    n = schLoad();
  } catch {
    return "";
  }
  if (!n || !n.d) return "";
  const s = n.d[e];
  if (!s) return "";
  const a = [];
  if (pairsOf(t).forEach((i, c) => {
    if (!SUBJ_CODES.includes(i)) return;
    const r = s.find((u) => u[0] === c + 1);
    if (!r) return;
    const d = n.p[r[1]];
    d && a.push({ n: c + 1, c: i, t: d.title, k: d.kind });
  }), !a.length) return "";
  const o = new Set(a.map((i) => i.c)).size > 1;
  return '<div class="subj">' + a.map((i) => "<div>" + (o ? '<span class="cd">' + i.c + "</span> " : "") + "<b>" + i.n + " \u043F.</b> \xB7 " + esc(i.t) + (i.k ? " <span>(" + i.k.toLowerCase() + ")</span>" : "") + "</div>").join("") + "</div>";
}
function syncSched() {
  const t = schedOn || !isHead && tab === "diary";
  $("schedView").classList.toggle("hidden", !t), $("schedBtn").setAttribute("aria-pressed", t ? "true" : "false"), $("diaryMini").setAttribute("aria-pressed", t ? "true" : "false"), $("schedLbl").textContent = t ? "\u041A \u0436\u0443\u0440\u043D\u0430\u043B\u0443" : "\u0414\u043D\u0435\u0432\u043D\u0438\u043A", t && window._dvRefresh && window._dvRefresh();
}
function setSched(t, e) {
  schedOn = t, document.documentElement.classList.toggle("sched", t), syncSched(), t ? scrollTo(0, 0) : navSync();
}
window.__schedLast = 0;
$("schedBtn").onclick = () => {
  if (isHead) {
    setSched(!schedOn);
  } else goTab(tab === "diary" ? isGuest ? "grp" : "mark" : "diary");
}, $("diaryMini").onclick = () => $("schedBtn").onclick(), $("dvBackBtn").onclick = () => $("schedBtn").onclick(), (function() {
  document.querySelectorAll("details[data-keep]").forEach((t) => {
    const e = lsGet("absence:open:" + t.id);
    e === "1" ? t.open = true : e === "0" && (t.open = false);
  }), document.addEventListener("toggle", (t) => {
    const e = t.target;
    e && e.matches && e.matches("details[data-keep]") && lsSet("absence:open:" + e.id, e.open ? "1" : "0");
  }, true), ["randCount", "rlCount", "rlText", "sortStat", "from", "to"].forEach((t) => {
    const e = $(t);
    if (!e) return;
    const n = lsGet("absence:f:" + t);
    n !== null && (e.value = n);
    const s = () => lsSet("absence:f:" + t, e.value);
    e.addEventListener("input", s), e.addEventListener("change", s);
  });
})();
let installEv = window.__ip || null;
const isStandalone = () => matchMedia("(display-mode: standalone)").matches || navigator.standalone === true, isIOS = /iphone|ipad|ipod/i.test(navigator.userAgent);
function paintInstall() {
  if (window.Telegram && Telegram.WebApp && Telegram.WebApp.initData) {
    document.querySelectorAll(".inst").forEach((n) => n.classList.add("hidden"));
    return;
  }
  const t = document.querySelectorAll(".inst"), e = isStandalone();
  t.forEach((n) => {
    n.classList.remove("hidden"), n.innerHTML = e ? "<span>\u2705</span>\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u043B\u0435\u043D\u043E" : "<span>\u2B07\uFE0F</span>\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C";
  });
}
addEventListener("beforeinstallprompt", (t) => {
  t.preventDefault(), installEv = t, window.__ip = t, paintInstall();
}), addEventListener("appinstalled", () => {
  installEv = null, window.__ip = null, paintInstall();
}), document.querySelectorAll(".inst").forEach((t) => t.onclick = async () => {
  if (isStandalone()) {
    alert("\u041F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435 \u0443\u0436\u0435 \u0443\u0441\u0442\u0430\u043D\u043E\u0432\u043B\u0435\u043D\u043E \u0438 \u043E\u0442\u043A\u0440\u044B\u0442\u043E \u043A\u0430\u043A \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435.");
    return;
  }
  const e = installEv || window.__ip;
  if (e) {
    try {
      e.prompt(), await e.userChoice.catch(() => {
      });
    } catch {
    }
    installEv = null, window.__ip = null, paintInstall();
    return;
  }
  let n = [];
  try {
    const i = await fetch("manifest.webmanifest", { cache: "no-store" });
    i.ok ? await i.json() : n.push("\u0444\u0430\u0439\u043B manifest.webmanifest \u043D\u0435 \u043D\u0430\u0439\u0434\u0435\u043D \u043D\u0430 \u0441\u0430\u0439\u0442\u0435");
  } catch {
    n.push("manifest.webmanifest \u043D\u0435 \u0447\u0438\u0442\u0430\u0435\u0442\u0441\u044F");
  }
  try {
    await (navigator.serviceWorker && navigator.serviceWorker.getRegistration()) || n.push("\u043D\u0435 \u0437\u0430\u043F\u0443\u0449\u0435\u043D service worker (\u0444\u0430\u0439\u043B sw.js)" + (window.__swErr ? ": " + window.__swErr : ""));
  } catch {
  }
  location.protocol !== "https:" && n.push("\u0441\u0430\u0439\u0442 \u043E\u0442\u043A\u0440\u044B\u0442 \u043D\u0435 \u043F\u043E https");
  const s = navigator.userAgent, a = /Telegram|FBAN|FBAV|Instagram|VKClient|; wv\)/i.test(s);
  let o;
  a ? o = "\u0421\u0430\u0439\u0442 \u043E\u0442\u043A\u0440\u044B\u0442 \u0432\u043E \u0432\u0441\u0442\u0440\u043E\u0435\u043D\u043D\u043E\u043C \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0435 (\u043D\u0430\u043F\u0440\u0438\u043C\u0435\u0440, \u0432 Telegram), \u0432 \u043D\u0451\u043C \u0443\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435 \u043D\u0435\u043B\u044C\u0437\u044F. \u041E\u0442\u043A\u0440\u043E\u0439\u0442\u0435 \u0441\u0441\u044B\u043B\u043A\u0443 \u0432 Chrome (Android) \u0438\u043B\u0438 Safari (iPhone): \u043C\u0435\u043D\u044E \u22EE \u2192 \xAB\u041E\u0442\u043A\u0440\u044B\u0442\u044C \u0432 \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0435\xBB, \u0437\u0430\u0442\u0435\u043C \u043D\u0430\u0436\u043C\u0438\u0442\u0435 \xAB\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C\xBB \u0435\u0449\u0451 \u0440\u0430\u0437." : isIOS ? o = null : /Android/i.test(s) ? o = "Chrome: \u043C\u0435\u043D\u044E \u22EE \u2192 \xAB\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435\xBB (\u0438\u043B\u0438 \xAB\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C \u043D\u0430 \u0433\u043B\u0430\u0432\u043D\u044B\u0439 \u044D\u043A\u0440\u0430\u043D\xBB). \u0415\u0441\u043B\u0438 \u0442\u0430\u043A\u043E\u0433\u043E \u043F\u0443\u043D\u043A\u0442\u0430 \u043D\u0435\u0442, \u043E\u0431\u043D\u043E\u0432\u0438\u0442\u0435 \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0443 \u0438 \u043F\u043E\u0434\u043E\u0436\u0434\u0438\u0442\u0435 \u043D\u0435\u0441\u043A\u043E\u043B\u044C\u043A\u043E \u0441\u0435\u043A\u0443\u043D\u0434." : o = "Chrome/Edge: \u043D\u0430\u0436\u043C\u0438\u0442\u0435 \u0437\u043D\u0430\u0447\u043E\u043A \u0443\u0441\u0442\u0430\u043D\u043E\u0432\u043A\u0438 \u0432 \u0430\u0434\u0440\u0435\u0441\u043D\u043E\u0439 \u0441\u0442\u0440\u043E\u043A\u0435 \u0441\u043F\u0440\u0430\u0432\u0430 \u0438\u043B\u0438 \u043C\u0435\u043D\u044E \u22EE \u2192 \xAB\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C\u2026\xBB.", o === null ? window.__iosInstall() : alert(o + (n.length ? `

\u041F\u0440\u0438\u0447\u0438\u043D\u0430: ` + n.join("; ") + "." : ""));
}), paintInstall(), (function() {
  CSS && CSS.supports && CSS.supports("interpolate-size", "allow-keywords") || document.addEventListener("click", (t) => {
    const e = t.target.closest("summary");
    if (!e) return;
    const n = e.parentElement;
    if (!n || n.tagName !== "DETAILS" || n.dataset.animating) return;
    t.preventDefault(), n.dataset.animating = "1";
    const s = n.offsetHeight;
    if (n.open) {
      const a = e.offsetHeight;
      n.style.overflow = "hidden", n.style.height = s + "px", n.style.transition = "height .24s cubic-bezier(.22,1,.36,1)", requestAnimationFrame(() => {
        n.style.height = a + "px";
      }), setTimeout(() => {
        n.open = false, n.style.height = "", n.style.overflow = "", n.style.transition = "", delete n.dataset.animating;
      }, 250);
    } else {
      n.open = true;
      const a = n.offsetHeight;
      n.style.overflow = "hidden", n.style.height = s + "px", n.style.transition = "height .28s cubic-bezier(.22,1,.36,1)", requestAnimationFrame(() => {
        n.style.height = a + "px";
      }), setTimeout(() => {
        n.style.height = "", n.style.overflow = "", n.style.transition = "", delete n.dataset.animating;
      }, 290);
    }
  });
})();
const TG_BOT = "proverkassa_bot", TG_API = "https://propuski.lelelaal7.workers.dev/", TG_CLIENT_ID = "9293240592", TG_OIDC_API = "https://propiski-login.lelelaal7.workers.dev/";
let tgPending = null;
async function tgCall(t) {
  let e = null;
  for (let n = 0; n < 3; n++) {
    const s = new AbortController(), a = setTimeout(() => s.abort(), 15e3);
    try {
      const o = await fetch(t.tg && (t.tg.oidc || t.tg.ticket) && TG_OIDC_API ? TG_OIDC_API : TG_API || "/api/tg-login", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ ...t, group: GROUP }), signal: s.signal });
      clearTimeout(a);
      let i = {};
      try {
        i = await o.json();
      } catch {
      }
      if (o.status >= 500 && n < 2) {
        e = { ok: o.ok, j: i }, await new Promise((c) => setTimeout(c, 600 * (n + 1)));
        continue;
      }
      return { ok: o.ok, j: i };
    } catch (o) {
      if (clearTimeout(a), e = null, n === 2) throw o;
      await new Promise((i) => setTimeout(i, 600 * (n + 1)));
    }
  }
  return e || { ok: false, j: {} };
}
function tgSaveUn(t) {
  try {
    var e = tgClean(tgPending && tgPending.username);
    if (!e || !t || (db.cfg = db.cfg || {}, db.cfg.tg = db.cfg.tg || {}, db.cfg.tg[k(t)] === e)) return;
    db.cfg.tg[k(t)] = e, save(), net("/cfg/tg/" + encodeURIComponent(k(t)), e);
  } catch {
  }
}
async function tgFinish(t, e) {
  const n = HEADS.some((s) => norm(s) === norm(t)) ? "head" : "user";
  rememberSet({ n: t, r: n, g: GROUP, p: tgPending ? { k: "tg", u: tgPending } : void 0 }, $("rem2").checked), $("claimBox").classList.add("hidden"), $("claimCode").value = "", await start(t, n), tgSaveUn(t), logAct("\u0432\u0445\u043E\u0434 \xB7 Telegram \xB7 \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u043E " + DEV + " \xB7 " + navigator.userAgent.slice(0, 70), t, t), e && logAct("\u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043B Telegram");
}
let tgBusy = false;
async function onTgAuth(t) {
  const e = (n) => {
    $("tgErr").textContent = n;
  };
  if (!tgBusy) {
    tgBusy = true, tgPending = t, e("\u041F\u0440\u043E\u0432\u0435\u0440\u044F\u044E Telegram\u2026");
    try {
      const { ok: n, j: s } = await tgCall({ tg: t });
      if (t && t.oidc) tgPending = s.ticket ? { ticket: s.ticket, username: s.username } : { username: s.username };
      if (n && s.name) {
        e(""), await tgFinish(s.name, false);
        return;
      }
      if (s.needClaim) {
        e(""), $("claimName").innerHTML = '<option value="">\u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0441\u0435\u0431\u044F\u2026</option>' + (s.free || []).map((a) => "<option>" + esc(a) + "</option>").join(""), $("claimBox").classList.remove("hidden");
        return;
      }
      e(s.error || "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0432\u043E\u0439\u0442\u0438 \u0447\u0435\u0440\u0435\u0437 Telegram.");
    } catch {
      e("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C \u0432\u0445\u043E\u0434\u0430. \u041D\u0430\u0436\u043C\u0438\u0442\u0435 \u043A\u043D\u043E\u043F\u043A\u0443 Telegram \u0435\u0449\u0451 \u0440\u0430\u0437.");
    } finally {
      tgBusy = false;
    }
  }
}
$("claimBtn").onclick = async () => {
  const t = (s) => {
    $("tgErr").textContent = s;
  }, e = $("claimName").value, n = $("claimCode").value;
  if (!tgPending) {
    t("\u0421\u043D\u0430\u0447\u0430\u043B\u0430 \u043D\u0430\u0436\u043C\u0438\u0442\u0435 \u043A\u043D\u043E\u043F\u043A\u0443 Telegram.");
    return;
  }
  if (!e) {
    t("\u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0441\u0435\u0431\u044F \u0432 \u0441\u043F\u0438\u0441\u043A\u0435.");
    return;
  }
  if (!n) {
    t("\u0412\u0432\u0435\u0434\u0438\u0442\u0435 \u043A\u043E\u0434 \u0433\u0440\u0443\u043F\u043F\u044B.");
    return;
  }
  t("\u041F\u0440\u043E\u0432\u0435\u0440\u044F\u044E\u2026");
  try {
    const { ok: s, j: a } = await tgCall({ tg: tgPending, claim: { name: e, code: n } });
    if (s && a.name) {
      t(""), await tgFinish(a.name, true);
      return;
    }
    t(a.error || "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u0442\u044C Telegram.");
  } catch {
    t("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C \u0432\u0445\u043E\u0434\u0430.");
  }
}, $("tgUnbindBtn").onclick = () => {
  const t = $("rpw").value;
  if (!t) return;
  const e = db.cfg && db.cfg.tgId || {}, n = Object.keys(e).filter((s) => e[s] === t);
  if (!n.length) {
    $("rpwMsg").textContent = t + ": Telegram \u043D\u0435 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D.";
    return;
  }
  n.forEach((s) => {
    delete db.cfg.tgId[s], net("/cfg/tgId/" + encodeURIComponent(s), null);
  }), save(), logAct("\u043E\u0442\u0432\u044F\u0437\u0430\u043B Telegram", t), $("rpwMsg").textContent = "Telegram \u043E\u0442\u0432\u044F\u0437\u0430\u043D. " + t + " \u0441\u043C\u043E\u0436\u0435\u0442 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u0442\u044C\u0441\u044F \u0437\u0430\u043D\u043E\u0432\u043E.", render();
};
let tgMounted = false;
const TWA = window.Telegram && Telegram.WebApp && Telegram.WebApp.initData ? Telegram.WebApp : null;
let tgPoll = null;
function tgWatch(t, e) {
  const n = (i) => {
    $("tgErr").textContent = i;
  }, s = () => {
    const i = $("tgCheckBtn");
    i && i.remove();
  };
  clearInterval(tgPoll);
  let a = false;
  const o = async () => {
    if (!(a || tgBusy)) {
      if (Date.now() - e > 3e5) {
        clearInterval(tgPoll), s();
        try {
          localStorage.removeItem("tgPending");
        } catch {
        }
        n("\u0412\u0440\u0435\u043C\u044F \u0432\u044B\u0448\u043B\u043E. \u041D\u0430\u0436\u043C\u0438\u0442\u0435 \u043A\u043D\u043E\u043F\u043A\u0443 \u0435\u0449\u0451 \u0440\u0430\u0437.");
        return;
      }
      a = true;
      try {
        const i = await (await fetch(TG_API + "auth/poll?token=" + t, { cache: "no-store" })).json().catch(() => ({}));
        if (i.ok && i.user) {
          clearInterval(tgPoll), s();
          try {
            localStorage.removeItem("tgPending");
          } catch {
          }
          onTgAuth(i.user);
        }
      } catch {
      }
      a = false;
    }
  };
  if (window._tgTick = o, tgPoll = setInterval(o, 2e3), o(), !window._tgEv) {
    window._tgEv = 1;
    const i = () => {
      document.visibilityState !== "hidden" && window._tgTick && window._tgTick();
    };
    document.addEventListener("visibilitychange", i), window.addEventListener("pageshow", i), window.addEventListener("focus", i);
  }
  if (!$("tgCheckBtn")) {
    const i = document.createElement("button");
    i.type = "button", i.id = "tgCheckBtn", i.textContent = "\u042F \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0434\u0438\u043B \u0432 \u0431\u043E\u0442\u0435 \u2014 \u043F\u0440\u043E\u0432\u0435\u0440\u0438\u0442\u044C", i.style.cssText = "margin-top:10px", i.onclick = () => {
      n("\u041F\u0440\u043E\u0432\u0435\u0440\u044F\u044E\u2026"), window._tgTick && window._tgTick();
    }, $("tgErr").parentNode.insertBefore(i, $("tgErr").nextSibling);
  }
}
function tgCleanBot() {
  try {
    localStorage.removeItem("tgPending");
  } catch {
  }
  clearInterval(tgPoll);
  ["tgBotBtn", "tgCheckBtn"].forEach(function(i) {
    var e = document.getElementById(i);
    e && e.remove();
  });
}
function tgResume() {
  try {
    const t = JSON.parse(localStorage.getItem("tgPending") || "null");
    t && t.tok && Date.now() - t.t < 3e5 ? ($("tgErr").textContent = "\u041F\u0440\u043E\u0432\u0435\u0440\u044F\u044E \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u0435 \u0432 \u0431\u043E\u0442\u0435\u2026", tgWatch(t.tok, t.t)) : localStorage.removeItem("tgPending");
  } catch {
  }
}
const tgB64 = (a) => btoa(String.fromCharCode.apply(null, new Uint8Array(a))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
async function tgOidcStart() {
  try {
    const r = (n) => {
      const a = new Uint8Array(n);
      crypto.getRandomValues(a);
      return tgB64(a);
    }, v = r(32), st = r(16), ru = location.origin + location.pathname, c = tgB64(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(v)));
    localStorage.setItem("tgOidc", JSON.stringify({ v, s: st, ru, t: Date.now() }));
    location.href = "https://oauth.telegram.org/auth?" + new URLSearchParams({ client_id: TG_CLIENT_ID, redirect_uri: ru, response_type: "code", scope: "openid profile", state: st, code_challenge: c, code_challenge_method: "S256" });
  } catch {
    $("tgErr").textContent = "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u043E\u0442\u043A\u0440\u044B\u0442\u044C \u0432\u0445\u043E\u0434 Telegram. \u041E\u0431\u043D\u043E\u0432\u0438\u0442\u0435 \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0443.";
  }
}
function tgOidcResume() {
  try {
    const t = JSON.parse(localStorage.getItem("tgOidcDone") || "null");
    if (!t) return;
    localStorage.removeItem("tgOidcDone");
    onTgAuth({ oidc: t });
  } catch {
  }
}
function tgStartLogin() {
  const t = (o) => {
    $("tgErr").textContent = o;
  }, e = new Uint8Array(16);
  crypto.getRandomValues(e);
  const n = Array.from(e, (o) => o.toString(16).padStart(2, "0")).join(""), s = Date.now();
  try {
    localStorage.setItem("tgPending", JSON.stringify({ tok: n, t: s }));
  } catch {
  }
  t("\u041D\u0430\u0436\u043C\u0438\u0442\u0435 \xAB\u0412\u043E\u0439\u0442\u0438\xBB \u0432 \u0431\u043E\u0442\u0435 \u0438 \u0432\u0435\u0440\u043D\u0438\u0442\u0435\u0441\u044C \u0441\u044E\u0434\u0430\u2026"), tgWatch(n, s);
  const a = "https://t.me/" + TG_BOT + "?start=" + n;
  location.href = "tg://resolve?domain=" + TG_BOT + "&start=" + n, setTimeout(function() {
    document.hidden || (location.href = a);
  }, 1800);
}
function mountTg() {
  if (!(tgMounted || me)) {
    if (TWA) {
      tgMounted = true;
      try {
        TWA.ready(), TWA.expand();
      } catch {
      }
      const t = $("tgWidget");
      t.innerHTML = '<button type="button" id="twaBtn" class="main" style="min-width:220px">\u0412\u043E\u0439\u0442\u0438 \u0447\u0435\u0440\u0435\u0437 Telegram</button>';
      const e = TWA.initDataUnsafe && TWA.initDataUnsafe.start_param;
      if (e && REG[e] && e !== GROUP) {
        applyGroup(e);
        try {
          $("grpPick").value = GROUP;
        } catch {
        }
      }
      const n = () => onTgAuth({ webapp: true, initData: TWA.initData, id: TWA.initDataUnsafe && TWA.initDataUnsafe.user && TWA.initDataUnsafe.user.id, username: TWA.initDataUnsafe && TWA.initDataUnsafe.user && TWA.initDataUnsafe.user.username });
      $("twaBtn").onclick = n, n();
      return;
    }
    if (!TG_BOT) {
      $("tgErr").textContent = "\u0412\u0445\u043E\u0434 \u0435\u0449\u0451 \u043D\u0435 \u043D\u0430\u0441\u0442\u0440\u043E\u0435\u043D.";
      return;
    }
    $("login").classList.contains("hidden") || (tgMounted = true, $("tgWidget").innerHTML = '<button type="button" id="tgOpenBtn" class="main" style="min-width:240px">\u0412\u043E\u0439\u0442\u0438 \u0447\u0435\u0440\u0435\u0437 Telegram</button>', $("tgOpenBtn").onclick = TG_CLIENT_ID && TG_OIDC_API ? tgOidcStart : tgStartLogin, TG_CLIENT_ID && TG_OIDC_API || tgResume(), TG_CLIENT_ID && TG_OIDC_API && (tgCleanBot(), tgOidcResume()));
  }
}
function paintGroup() {
  const t = grpTitle(GROUP), e = (o, i) => {
    const c = document.getElementById(o);
    c && (c.textContent = i);
  };
  e("lgSub", t + " \xB7 \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u0438 \u0438 \u0434\u043D\u0435\u0432\u043D\u0438\u043A"), e("grpPill", t), e("gAuth1", "\u0416\u0443\u0440\u043D\u0430\u043B \xB7 " + t), e("gAuth2", "\u0420\u0430\u0441\u043F\u0438\u0441\u0430\u043D\u0438\u0435 \xB7 " + t);
  const n = document.getElementById("schedBtn");
  n && (n.title = "\u0414\u043D\u0435\u0432\u043D\u0438\u043A \xB7 " + t);
  const s = document.getElementById("schedView");
  s && s.setAttribute("aria-label", "\u0414\u043D\u0435\u0432\u043D\u0438\u043A \xB7 " + t);
  const a = document.getElementById("grpPick");
  a && a.value !== GROUP && (a.value = GROUP);
}
const grpOrder = (t, e) => {
  const n = REG[t], s = REG[e];
  return String(n.faculty).localeCompare(String(s.faculty), "ru") || String(n.course).localeCompare(String(s.course), "ru", { numeric: true }) || t.localeCompare(e, "ru", { numeric: true });
};
function fillGroupPick() {
  const t = Object.keys(REG).sort(grpOrder);
  $("grpPick").innerHTML = t.map((e) => `<option value="${esc(e)}">${esc(grpTitle(e))}${REG[e].faculty ? " \xB7 " + esc(REG[e].faculty) + (REG[e].course ? " " + esc(REG[e].course) + " \u043A\u0443\u0440\u0441" : "") : ""}</option>`).join(""), $("grpPick").value = GROUP, $("grpRow").classList.toggle("hidden", t.length < 2);
}
$("grpPick").onchange = async () => {
  applyGroup($("grpPick").value), $("claimBox").classList.add("hidden"), $("tgErr").textContent = "", $("err").textContent = "", typeof tgPending < "u" && (tgPending = null), await pull(), fillWho(), applyLoginMode();
};
const isSup = () => !!me && norm(me) === norm(SUPER_ADMIN);
async function regPut(t, e) {
  const n = await fetch(ROOT_URL() + "/registry/" + encodeURIComponent(t) + ".json", { method: "PUT", body: JSON.stringify(e) });
  if (!n.ok) throw new Error("HTTP " + n.status);
}
const regOut = (t) => {
  const e = REG[t] || {};
  return { title: e.title || t, faculty: e.faculty || "", course: String(e.course || ""), code: e.code || "", headCode: e.headCode || "", heads: e.heads && e.heads.length ? e.heads : false };
}, lines = (t) => [...new Set(String(t || "").split(/\n/).map((e) => e.trim().replace(/\s+/g, " ")).filter(Boolean))];
async function svcStudents(t) {
  try {
    const e = await (await fetch(ROOT_URL() + groupPath(t) + "/students.json")).json(), n = Array.isArray(e) ? e.filter(Boolean) : e ? Object.values(e) : [];
    return n.length ? n : t === "4501" ? G4501.students.slice() : [];
  } catch {
    return null;
  }
}
function svcRender() {
  const t = $("svcBody"), e = isSup(), n = (e ? Object.keys(REG) : [GROUP].filter((o) => REG[o])).sort(grpOrder);
  $("svcIntro").textContent = e ? "\u0413\u0440\u0443\u043F\u043F\u044B \u043F\u043E \u043A\u0443\u0440\u0441\u0430\u043C. \u0421\u0442\u0430\u0440\u043E\u0441\u0442 \u0438 \u0441\u0435\u0440\u0432\u0438\u0441\u043D\u044B\u0445 \u043B\u044E\u0434\u0435\u0439 \u0433\u0440\u0443\u043F\u043F \u043D\u0430\u0437\u043D\u0430\u0447\u0430\u0435\u0442\u0435 \u0442\u043E\u043B\u044C\u043A\u043E \u0432\u044B." : "\u0412\u0430\u0448\u0430 \u0433\u0440\u0443\u043F\u043F\u0430: \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u044B, \u043A\u043E\u0434\u044B \u0438 \u0441\u043F\u0438\u0441\u043E\u043A \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432. \u0414\u0440\u0443\u0433\u0438\u0435 \u0433\u0440\u0443\u043F\u043F\u044B \u0432\u0430\u043C \u043D\u0435\u0434\u043E\u0441\u0442\u0443\u043F\u043D\u044B.";
  let s = e ? '<div class="svc-sec">\u0418\u043D\u0441\u0442\u0440\u0443\u043C\u0435\u043D\u0442\u044B</div><div class="svc-new svc-feat" id="svcFeat"><div class="tile-face"><span>\u{1F451}</span><b>\u0424\u0443\u043D\u043A\u0446\u0438\u0438 \u0441\u0442\u0430\u0440\u043E\u0441\u0442</b><small id="svcFeatCnt"></small></div><div class="svc-edit"><div id="svcFeatBox"></div></div></div>' : "", a = "";
  for (const o of n) {
    const i = REG[o], c = (i.faculty || "\u0411\u0435\u0437 \u0444\u0430\u043A\u0443\u043B\u044C\u0442\u0435\u0442\u0430") + " \xB7 " + (i.course ? i.course + " \u043A\u0443\u0440\u0441" : "\u0431\u0435\u0437 \u043A\u0443\u0440\u0441\u0430");
    c !== a && (s += `<div class="svc-sec">${esc(c)}</div>`, a = c), s += `<div class="svc-g${o === GROUP ? " cur" : ""}" data-g="${esc(o)}">
      <div class="svc-top"><div class="nm">${esc(o)}<small>${esc([grpTitle(o) !== o ? grpTitle(o) : "", i.heads && i.heads.length ? "\u0441\u0442\u0430\u0440\u043E\u0441\u0442: " + i.heads.length : "\u0441\u0442\u0430\u0440\u043E\u0441\u0442 \u043D\u0435\u0442", e && i.svc && i.svc.length ? "\u0441\u0435\u0440\u0432\u0438\u0441: " + i.svc.length : ""].filter(Boolean).join(" \xB7 "))}</small></div>
        ${e ? `<button type="button" class="main" data-act="open">${o === GROUP ? "\u041E\u0442\u043A\u0440\u044B\u0442\u0430" : "\u041E\u0442\u043A\u0440\u044B\u0442\u044C"}</button>` : ""}
        <button type="button" data-act="edit">\u0418\u0437\u043C\u0435\u043D\u0438\u0442\u044C</button></div>
      <div class="svc-edit hidden">
        <div><label>\u041D\u0430\u0437\u0432\u0430\u043D\u0438\u0435</label><input data-f="title" value="${esc(i.title || "")}"></div>
        <div class="svc-2"><div><label>\u0424\u0430\u043A\u0443\u043B\u044C\u0442\u0435\u0442</label><input data-f="faculty" value="${esc(i.faculty || "")}"></div>
          <div><label>\u041A\u0443\u0440\u0441</label><input data-f="course" value="${esc(i.course || "")}"></div></div>
        <div class="svc-2"><div><label>\u041A\u043E\u0434 \u0433\u0440\u0443\u043F\u043F\u044B (\u0434\u043B\u044F \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432)</label><input data-f="code" value="${esc(i.code || "")}"></div>
          </div>
        <div><label>\u0421\u0442\u0430\u0440\u043E\u0441\u0442\u044B \u2014 \u043F\u043E \u043E\u0434\u043D\u043E\u043C\u0443 \u0432 \u0441\u0442\u0440\u043E\u043A\u0435, \u0424\u0418\u041E \u043A\u0430\u043A \u0432 \u0441\u043F\u0438\u0441\u043A\u0435 \u0433\u0440\u0443\u043F\u043F\u044B</label><textarea data-f="heads">${esc((i.heads || []).join(`
`))}</textarea></div>
        ${e ? `<div><label>\u0421\u0435\u0440\u0432\u0438\u0441\u043D\u044B\u0439 \u0447\u0435\u043B\u043E\u0432\u0435\u043A \u0433\u0440\u0443\u043F\u043F\u044B \u2014 \u043F\u043E \u043E\u0434\u043D\u043E\u043C\u0443 \u0432 \u0441\u0442\u0440\u043E\u043A\u0435 (\u0443\u043F\u0440\u0430\u0432\u043B\u044F\u0435\u0442 \u0442\u043E\u043B\u044C\u043A\u043E \u044D\u0442\u043E\u0439 \u0433\u0440\u0443\u043F\u043F\u043E\u0439)</label><textarea data-f="svc" style="min-height:60px">${esc((i.svc || []).join(`
`))}</textarea></div>` : ""}
        <div class="svc-acts"><button type="button" class="main" data-act="save">\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C \u0433\u0440\u0443\u043F\u043F\u0443</button></div>
        <div><label>\u0421\u043F\u0438\u0441\u043E\u043A \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432 \u2014 \u043F\u043E \u043E\u0434\u043D\u043E\u043C\u0443 \u0432 \u0441\u0442\u0440\u043E\u043A\u0435</label><textarea data-f="students" placeholder="\u0417\u0430\u0433\u0440\u0443\u0436\u0430\u044E\u2026"></textarea></div>
        <div class="svc-acts"><button type="button" class="main" data-act="saveStu">\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C \u0441\u043F\u0438\u0441\u043E\u043A</button>
          ${e ? '<button type="button" class="danger" data-act="del">\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0433\u0440\u0443\u043F\u043F\u0443</button>' : ""}</div>
        <div class="svc-msg"></div>
      </div></div>`;
  }
  e && (s += `<div class="svc-new" id="svcNew"><div class="tile-face"><span>\uFF0B</span><b>\u041D\u043E\u0432\u0430\u044F \u0433\u0440\u0443\u043F\u043F\u0430</b></div>
    <div class="svc-edit">
      <div class="svc-2"><div><label>\u041D\u043E\u043C\u0435\u0440 \u0433\u0440\u0443\u043F\u043F\u044B</label><input id="nId" placeholder="4504" maxlength="12"></div>
        <div><label>\u041A\u043E\u0434 \u0433\u0440\u0443\u043F\u043F\u044B</label><input id="nCode" placeholder="\u043F\u0440\u0438\u0434\u0443\u043C\u0430\u0439\u0442\u0435"></div></div>
      <div class="svc-2"><div><label>\u0424\u0430\u043A\u0443\u043B\u044C\u0442\u0435\u0442</label><input id="nFac" value="\u0424\u041F"></div><div><label>\u041A\u0443\u0440\u0441</label><input id="nCourse" value="3"></div></div>
      <div class="svc-acts"><button type="button" class="main" id="nAdd">\u0421\u043E\u0437\u0434\u0430\u0442\u044C \u0433\u0440\u0443\u043F\u043F\u0443</button></div>
      <div class="svc-msg" id="nMsg"></div></div></div>`), t.innerHTML = s, e && window.__featUI && window.__featUI($("svcFeatBox"));
}
function svcMsg(t, e, n) {
  const s = t.querySelector(".svc-msg");
  s.textContent = e, s.classList.toggle("bad", !!n);
}
$("svcBody").addEventListener("click", async (t) => {
  const e = t.target.closest("button[data-act]");
  if (!e || !canSvc()) return;
  const n = e.closest(".svc-g"), s = n.dataset.g, a = e.dataset.act, o = (i) => n.querySelector('[data-f="' + i + '"]');
  if (!(!isSup() && (s !== GROUP || a === "open" || a === "del"))) try {
    if (a === "open") {
      if (s === GROUP) return;
      applyGroup(s), fillGroupPick();
      const i = savedLogin();
      i && (i.g = GROUP, rememberSet(i, !!lsGet("absence:current"))), $("svcModal").classList.add("hidden"), await start(me, "head");
      return;
    }
    if (a === "edit") {
      const i = n.querySelector(".svc-edit");
      i.classList.toggle("hidden"), n.classList.toggle("open", !i.classList.contains("hidden")), setTimeout(() => n.scrollIntoView({ block: "nearest", behavior: "smooth" }), 60);
      const c = o("students");
      if (!i.classList.contains("hidden") && !c.dataset.loaded) {
        const r = await svcStudents(s);
        r === null ? c.placeholder = "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0437\u0430\u0433\u0440\u0443\u0437\u0438\u0442\u044C \u0441\u043F\u0438\u0441\u043E\u043A" : (c.value = r.slice().sort((d, u) => d.localeCompare(u, "ru")).join(`
`), c.dataset.loaded = "1");
      }
      return;
    }
    if (a === "save") {
      const i = o("code").value.trim();
      if (!i) {
        svcMsg(n, "\u0423\u043A\u0430\u0436\u0438\u0442\u0435 \u043A\u043E\u0434 \u0433\u0440\u0443\u043F\u043F\u044B.", 1);
        return;
      }
      const c = lines(o("heads").value), r = isSup() && o("svc") ? lines(o("svc").value) : REG[s].svc || [], d = [...c, ...r];
      if (d.length) {
        const m = await svcStudents(s), p = new Set((m || []).map(norm)), f = d.filter((y) => !p.has(norm(y)));
        if (m && f.length && !confirm(`\u042D\u0442\u0438\u0445 \u043B\u044E\u0434\u0435\u0439 \u043D\u0435\u0442 \u0432 \u0441\u043F\u0438\u0441\u043A\u0435 \u0433\u0440\u0443\u043F\u043F\u044B:
` + f.join(`
`) + `

\u0412\u0441\u0451 \u0440\u0430\u0432\u043D\u043E \u043D\u0430\u0437\u043D\u0430\u0447\u0438\u0442\u044C?`)) return;
      }
      const u = { title: o("title").value.trim() || s, faculty: o("faculty").value.trim(), course: o("course").value.trim(), code: i, headCode: "", heads: c.length ? c : false, svc: r.length ? r : false };
      await regPut(s, u), REG[s] = normReg(u, {}), s === GROUP && (HEADS = REG[s].heads.slice(), STUDENT_CODE = REG[s].code, HEAD_CODE = REG[s].headCode || "", paintGroup()), fillGroupPick(), svcMsg(n, "\u0421\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u043E."), logAct("\u0438\u0437\u043C\u0435\u043D\u0438\u043B \u0433\u0440\u0443\u043F\u043F\u0443 " + s, s), setTimeout(svcRender, 600);
      return;
    }
    if (a === "saveStu") {
      const i = o("students"), c = lines(i.value).sort((d, u) => d.localeCompare(u, "ru"));
      if (!i.dataset.loaded && s !== GROUP && !c.length) {
        svcMsg(n, "\u0421\u043F\u0438\u0441\u043E\u043A \u0435\u0449\u0451 \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0436\u0435\u043D.", 1);
        return;
      }
      if (!c.length && !confirm("\u0421\u043F\u0438\u0441\u043E\u043A \u043F\u0443\u0441\u0442\u043E\u0439. \u041E\u0447\u0438\u0441\u0442\u0438\u0442\u044C \u0441\u043F\u0438\u0441\u043E\u043A \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432 \u0433\u0440\u0443\u043F\u043F\u044B " + s + "?")) return;
      const r = await fetch(ROOT_URL() + groupPath(s) + "/students.json", { method: "PUT", body: JSON.stringify(c) });
      if (!r.ok) throw new Error("HTTP " + r.status);
      s === GROUP && (db.students = c, save(), typeof render == "function" && render()), i.value = c.join(`
`), i.dataset.loaded = "1", svcMsg(n, "\u0421\u043F\u0438\u0441\u043E\u043A \u0441\u043E\u0445\u0440\u0430\u043D\u0451\u043D: " + c.length + " \u0447\u0435\u043B."), logAct("\u043E\u0431\u043D\u043E\u0432\u0438\u043B \u0441\u043F\u0438\u0441\u043E\u043A \u0433\u0440\u0443\u043F\u043F\u044B " + s + " (" + c.length + ")", s);
      return;
    }
    if (a === "del") {
      if (s === GROUP) {
        svcMsg(n, "\u041D\u0435\u043B\u044C\u0437\u044F \u0443\u0434\u0430\u043B\u0438\u0442\u044C \u043E\u0442\u043A\u0440\u044B\u0442\u0443\u044E \u0433\u0440\u0443\u043F\u043F\u0443. \u041E\u0442\u043A\u0440\u043E\u0439\u0442\u0435 \u0434\u0440\u0443\u0433\u0443\u044E.", 1);
        return;
      }
      if (!confirm("\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0433\u0440\u0443\u043F\u043F\u0443 " + s + " \u0438\u0437 \u0441\u043F\u0438\u0441\u043A\u0430? \u0414\u0430\u043D\u043D\u044B\u0435 \u0432 \u0431\u0430\u0437\u0435 \u043E\u0441\u0442\u0430\u043D\u0443\u0442\u0441\u044F, \u0433\u0440\u0443\u043F\u043F\u0430 \u043F\u0440\u043E\u0441\u0442\u043E \u0438\u0441\u0447\u0435\u0437\u043D\u0435\u0442 \u0438\u0437 \u0432\u044B\u0431\u043E\u0440\u0430.")) return;
      await regPut(s, { deleted: true }), delete REG[s], fillGroupPick(), svcRender(), logAct("\u0443\u0434\u0430\u043B\u0438\u043B \u0433\u0440\u0443\u043F\u043F\u0443 " + s, s);
      return;
    }
  } catch {
    svcMsg(n, "\u041E\u0448\u0438\u0431\u043A\u0430 \u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u0438\u044F. \u041F\u0440\u043E\u0432\u0435\u0440\u044C\u0442\u0435 \u0441\u0432\u044F\u0437\u044C \u0438 \u043F\u043E\u0432\u0442\u043E\u0440\u0438\u0442\u0435.", 1);
  }
}), $("svcBody").addEventListener("click", async (t) => {
  if (t.target.id !== "nAdd" || !isSup()) return;
  const e = $("nMsg"), n = (i) => {
    e.textContent = i, e.classList.add("bad");
  }, s = $("nId").value.trim().replace(/\s+/g, ""), a = $("nCode").value.trim();
  if (!/^[0-9A-Za-zА-Яа-я_-]{2,12}$/.test(s)) {
    n("\u041D\u043E\u043C\u0435\u0440: 2\u201312 \u0441\u0438\u043C\u0432\u043E\u043B\u043E\u0432, \u0431\u0443\u043A\u0432\u044B \u0438 \u0446\u0438\u0444\u0440\u044B.");
    return;
  }
  if (REG[s]) {
    n("\u0422\u0430\u043A\u0430\u044F \u0433\u0440\u0443\u043F\u043F\u0430 \u0443\u0436\u0435 \u0435\u0441\u0442\u044C.");
    return;
  }
  if (!a) {
    n("\u041F\u0440\u0438\u0434\u0443\u043C\u0430\u0439\u0442\u0435 \u043A\u043E\u0434 \u0433\u0440\u0443\u043F\u043F\u044B.");
    return;
  }
  const o = { title: s, faculty: $("nFac").value.trim(), course: $("nCourse").value.trim(), code: a, headCode: "", heads: false };
  try {
    await regPut(s, o), REG[s] = normReg(o, {}), fillGroupPick(), svcRender(), logAct("\u0441\u043E\u0437\u0434\u0430\u043B \u0433\u0440\u0443\u043F\u043F\u0443 " + s, s);
  } catch {
    n("\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u043E\u0437\u0434\u0430\u0442\u044C. \u041F\u0440\u043E\u0432\u0435\u0440\u044C\u0442\u0435 \u0441\u0432\u044F\u0437\u044C.");
  }
}), $("svcBtn").onclick = (t) => {
  if (t.stopPropagation(), !canSvc()) return;
  const e = $("sheetScrim");
  e && e.click(), $("legendBox").classList.add("hidden"), $("infoModal").classList.add("hidden"), $("svcModal").classList.remove("hidden"), svcRender();
}, $("svcClose").onclick = () => $("svcModal").classList.add("hidden"), $("svcBody").addEventListener("click", (t) => {
  const e = t.target, n = e.closest(".svc-new");
  if (n) {
    if (e.closest(".svc-edit")) return;
    const a = n.classList.toggle("open");
    a && n.id === "svcFeat" && window.__featUI && window.__featUI($("svcFeatBox")), a && setTimeout(() => n.scrollIntoView({ block: "nearest", behavior: "smooth" }), 60);
    return;
  }
  const s = e.closest(".svc-g");
  if (s && s.dataset.g && !s.classList.contains("open") && !e.closest("button,input,textarea,select,label")) {
    const a = s.querySelector('button[data-act="edit"]');
    a && a.click();
  }
});
const PAY_PLAN = { 4501: [{ id: "2026-09", pct: 30, sum: 1443, from: "2026-09-01", to: "2026-09-15" }, { id: "2026-11", pct: 20, sum: 962, from: "2026-11-15", to: "2026-11-30" }, { id: "2027-01", pct: 30, sum: 1443, from: "2027-01-15", to: "2027-01-31" }, { id: "2027-04", pct: 20, sum: 962, from: "2027-04-15", to: "2027-04-30" }] }, PAY_TOTAL = 4810, PAY_REMIND_DAYS = 10, RU_MON_G = ["\u044F\u043D\u0432\u0430\u0440\u044F", "\u0444\u0435\u0432\u0440\u0430\u043B\u044F", "\u043C\u0430\u0440\u0442\u0430", "\u0430\u043F\u0440\u0435\u043B\u044F", "\u043C\u0430\u044F", "\u0438\u044E\u043D\u044F", "\u0438\u044E\u043B\u044F", "\u0430\u0432\u0433\u0443\u0441\u0442\u0430", "\u0441\u0435\u043D\u0442\u044F\u0431\u0440\u044F", "\u043E\u043A\u0442\u044F\u0431\u0440\u044F", "\u043D\u043E\u044F\u0431\u0440\u044F", "\u0434\u0435\u043A\u0430\u0431\u0440\u044F"], payDays = (t) => {
  const e = Math.abs(t) % 100, n = e % 10;
  return e > 10 && e < 20 ? "\u0434\u043D\u0435\u0439" : n === 1 ? "\u0434\u0435\u043D\u044C" : n > 1 && n < 5 ? "\u0434\u043D\u044F" : "\u0434\u043D\u0435\u0439";
}, payDate = (t) => {
  const e = t.split("-").map(Number);
  return new Date(e[0], e[1] - 1, e[2]);
}, payFmt = (t) => t.getDate() + " " + RU_MON_G[t.getMonth()], payKey = (t) => "absence:paid:" + norm(me || "") + ":" + t;
function payDue() {
  const t = /* @__PURE__ */ new Date(), e = new Date(t.getFullYear(), t.getMonth(), t.getDate());
  for (const n of PAY_PLAN[GROUP] || []) {
    const s = payDate(n.from), a = payDate(n.to), o = new Date(s);
    if (o.setDate(o.getDate() - PAY_REMIND_DAYS), e >= o && e <= a && lsGet(payKey(n.id)) !== "1") return { p: n, from: s, to: a, left: Math.round((a - e) / 864e5), toStart: Math.round((s - e) / 864e5) };
  }
  return null;
}
function payHtml() {
  if (!me || isGuest) return "";
  const t = payDue();
  if (!t) return "";
  const e = t.toStart <= 0, n = e && t.left <= 3, s = e ? t.left === 0 ? "\u0421\u0435\u0433\u043E\u0434\u043D\u044F \u043F\u043E\u0441\u043B\u0435\u0434\u043D\u0438\u0439 \u0434\u0435\u043D\u044C" : "\u041E\u043F\u043B\u0430\u0442\u0438\u0442\u044C \u0434\u043E " + payFmt(t.to) + " \xB7 \u043E\u0441\u0442\u0430\u043B\u043E\u0441\u044C " + t.left + " " + payDays(t.left) : "\u041E\u043F\u043B\u0430\u0442\u0430 \u043E\u0442\u043A\u0440\u043E\u0435\u0442\u0441\u044F " + payFmt(t.from) + " (\u0447\u0435\u0440\u0435\u0437 " + t.toStart + " " + payDays(t.toStart) + "), \u0441\u0440\u043E\u043A \u0434\u043E " + payFmt(t.to);
  return `<div class="card pay-card${n ? " urgent" : ""}"><div class="pay-ico">\u{1F4B3}</div><div class="pay-main"><div class="pay-t">\u041E\u043F\u043B\u0430\u0442\u0430 \u0437\u0430 3 \u043A\u0443\u0440\u0441: ${t.p.pct}% \u2014 ${t.p.sum} \u0440\u0443\u0431.</div><div class="pay-s">${esc(s)} \xB7 \u0432\u0441\u0435\u0433\u043E ${PAY_TOTAL} \u0440\u0443\u0431.</div></div><button type="button" class="quiet" data-pay="${esc(t.p.id)}">\u041E\u043F\u043B\u0430\u0447\u0435\u043D\u043E</button></div>`;
}
function paintPay() {
  const t = document.getElementById("payBox");
  t && (t.innerHTML = payHtml());
}
document.getElementById("payBox").addEventListener("click", (t) => {
  const e = t.target.closest("button[data-pay]");
  e && (lsSet(payKey(e.dataset.pay), "1"), paintPay());
}), setInterval(paintPay, 3600 * 1e3);
const qrRoot = () => ROOT_URL() + "/qrlogin";
async function qrHash(t) {
  const e = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(t));
  return [...new Uint8Array(e)].map((n) => n.toString(16).padStart(2, "0")).join("");
}
function qrNote(t) {
  const e = $("qrNote");
  e && (e.textContent = t);
}
const qrIsHead = (t) => HEADS.some((e) => norm(e) === norm(t)) || norm(t) === norm(SUPER_ADMIN) || isSvcName(t);
async function qrCheck(t) {
  try {
    const e = await (await fetch(qrRoot() + "/" + await qrHash(t) + ".json", { cache: "no-store" })).json();
    return e && e.n && !(e.exp && e.exp < Date.now()) ? e : null;
  } catch {
    return;
  }
}
async function verifySaved(t) {
  const e = (s) => {
    window.__sessMsg = s;
  };
  if (!t || !t.n) return null;
  const n = t.p;
  if (!n) return rememberClear(), e("\u0414\u043B\u044F \u0431\u0435\u0437\u043E\u043F\u0430\u0441\u043D\u043E\u0441\u0442\u0438 \u0432\u043E\u0439\u0434\u0438\u0442\u0435 \u0437\u0430\u043D\u043E\u0432\u043E \u0447\u0435\u0440\u0435\u0437 Telegram \u0438\u043B\u0438 QR-\u043A\u043E\u0434."), null;
  try {
    if (n.k === "qr") {
      const s = await qrCheck(n.q);
      return s === void 0 ? (e("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C. \u041E\u0431\u043D\u043E\u0432\u0438\u0442\u0435 \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0443."), null) : !s || norm(s.n) !== norm(t.n) ? (rememberClear(), e("\u0421\u0435\u0441\u0441\u0438\u044F \u043D\u0435\u0434\u0435\u0439\u0441\u0442\u0432\u0438\u0442\u0435\u043B\u044C\u043D\u0430 \u0438\u043B\u0438 \u043E\u0442\u043E\u0437\u0432\u0430\u043D\u0430. \u0412\u043E\u0439\u0434\u0438\u0442\u0435 \u0437\u0430\u043D\u043E\u0432\u043E."), null) : t;
    }
    if (n.k === "tg") return t;
  } catch {
    return e("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C \u0432\u0445\u043E\u0434\u0430. \u041E\u0431\u043D\u043E\u0432\u0438\u0442\u0435 \u0441\u0442\u0440\u0430\u043D\u0438\u0446\u0443."), null;
  }
  return rememberClear(), null;
}
async function qrRedeem() {
  const t = /[#&?]qr=([a-f0-9]{32})/.exec(location.hash + location.search);
  if (!t) return null;
  history.replaceState(null, "", location.pathname);
  try {
    const e = qrRoot() + "/" + await qrHash(t[1]) + ".json", n = await (await fetch(e)).json();
    if (!n || !n.n || n.exp && n.exp < Date.now()) return alert("\u0421\u0441\u044B\u043B\u043A\u0430 \u0432\u0445\u043E\u0434\u0430 \u043D\u0435\u0434\u0435\u0439\u0441\u0442\u0432\u0438\u0442\u0435\u043B\u044C\u043D\u0430 \u0438\u043B\u0438 \u043E\u0442\u043E\u0437\u0432\u0430\u043D\u0430. \u041F\u043E\u043F\u0440\u043E\u0441\u0438\u0442\u0435 \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0443 \u0441\u043E\u0437\u0434\u0430\u0442\u044C \u043D\u043E\u0432\u0443\u044E."), null;
    const s = { n: n.n, r: HEADS.some((a) => norm(a) === norm(n.n)) ? "head" : "user", g: n.g || GROUP, p: { k: "qr", q: t[1] } };
    return rememberSet(s, true), s.fresh = "QR", s;
  } catch {
    return alert("\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0432\u043E\u0439\u0442\u0438 \u043F\u043E \u0441\u0441\u044B\u043B\u043A\u0435: \u043D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0438\u043B\u0438 \u043D\u0443\u0436\u0435\u043D https."), null;
  }
}
function loadQR(t, e) {
  if (window.QRCode) return t();
  const n = document.createElement("script");
  n.src = "https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js", n.onload = t, n.onerror = e, document.head.appendChild(n);
}
$("qrMake").onclick = async () => {
  if (!me || isGuest || !isHead || isTempHead || isJourn()) {
    qrNote("QR-вход создаёт только староста.");
    return;
  }
  const t = $("qrWho").value;
  if (!t) {
    qrNote("\u0412\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430.");
    return;
  }
  if (qrIsHead(t) && !isSup() && norm(me) !== norm(t)) {
    qrNote("QR \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u044B \u0441\u043E\u0437\u0434\u0430\u0451\u0442 \u0442\u043E\u043B\u044C\u043A\u043E \u043E\u043D \u0441\u0430\u043C \u0438\u043B\u0438 \u0430\u0434\u043C\u0438\u043D.");
    return;
  }
  if (!(window.crypto && crypto.subtle)) {
    qrNote("\u041D\u0443\u0436\u0435\u043D https-\u0430\u0434\u0440\u0435\u0441 \u0441\u0430\u0439\u0442\u0430.");
    return;
  }
  const e = [...crypto.getRandomValues(new Uint8Array(16))].map((s) => s.toString(16).padStart(2, "0")).join("");
  try {
    const s = await (await fetch(qrRoot() + ".json")).json();
    for (const a of Object.keys(s || {})) s[a] && s[a].n === t && s[a].g === GROUP && await fetch(qrRoot() + "/" + a + ".json", { method: "DELETE" });
  } catch {
  }
  try {
    await fetch(qrRoot() + "/" + await qrHash(e) + ".json", { method: "PUT", body: JSON.stringify({ n: t, g: GROUP, exp: 0 }) });
  } catch {
    qrNote("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C.");
    return;
  }
  const n = location.origin + location.pathname + "#qr=" + e;
  $("qrLink").value = n, $("qrOut").classList.remove("hidden"), $("qrBox").innerHTML = "", loadQR(() => new QRCode($("qrBox"), { text: n, width: 180, height: 180, correctLevel: QRCode.CorrectLevel.M }), () => {
    $("qrBox").textContent = "QR \u043D\u0435 \u0437\u0430\u0433\u0440\u0443\u0437\u0438\u043B\u0441\u044F \u2014 \u0432\u043E\u0437\u044C\u043C\u0438\u0442\u0435 \u0441\u0441\u044B\u043B\u043A\u0443";
  }), qrNote("QR \u0434\u043B\u044F: " + t + ". \u0411\u0435\u0437 \u0441\u0440\u043E\u043A\u0430, \u043C\u043E\u0436\u043D\u043E \u0438\u0441\u043F\u043E\u043B\u044C\u0437\u043E\u0432\u0430\u0442\u044C \u043F\u043E\u0432\u0442\u043E\u0440\u043D\u043E. \u041D\u043E\u0432\u044B\u0439 QR \u043E\u0442\u043A\u043B\u044E\u0447\u0438\u0442 \u044D\u0442\u043E\u0442."), logAct("\u0441\u043E\u0437\u0434\u0430\u043B QR-\u0432\u0445\u043E\u0434", t);
}, $("qrCopy").onclick = () => {
  const t = $("qrLink");
  t.select();
  try {
    navigator.clipboard.writeText(t.value);
  } catch {
    document.execCommand("copy");
  }
  qrNote("\u0421\u0441\u044B\u043B\u043A\u0430 \u0441\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D\u0430.");
}, $("qrShare").onclick = () => {
  const t = $("qrLink").value;
  navigator.share ? navigator.share({ title: "\u0412\u0445\u043E\u0434 \u0432 \u0436\u0443\u0440\u043D\u0430\u043B", url: t }).catch(() => {
  }) : $("qrCopy").click();
};
const tgBound = () => {
  const t = db.cfg && db.cfg.tgId || {};
  return Object.keys(t).some((e) => t[e] === me);
};
function qrSync() {
  const t = !!(me && !isGuest && isHead && !isTempHead && !isJourn()), e = !!(me && !isGuest && (!isHead || isJourn()));
  if (document.querySelectorAll(".qrHeadOnly").forEach((n) => n.classList.toggle("hidden", !t)), document.querySelectorAll(".qrUserOnly").forEach((n) => n.classList.toggle("hidden", !e)), t) {
    const n = $("qrWho"), s = n.value;
    n.innerHTML = db.students.filter((a) => !qrIsHead(a) || isSup() || norm(a) === norm(me)).map((a) => "<option>" + esc(a) + "</option>").join(""), s && (n.value = s);
  }
  if (e) {
    const n = tgBound();
    $("tgBindNote").textContent = n ? "Telegram \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D \u2713 \u2014 \u0442\u0435\u043F\u0435\u0440\u044C \u043C\u043E\u0436\u043D\u043E \u0432\u0445\u043E\u0434\u0438\u0442\u044C \u0447\u0435\u0440\u0435\u0437 \u043D\u0435\u0433\u043E." : "\u041F\u0440\u0438\u0432\u044F\u0436\u0438\u0442\u0435 \u0441\u0432\u043E\u0439 Telegram, \u0447\u0442\u043E\u0431\u044B \u0432\u0445\u043E\u0434\u0438\u0442\u044C \u0431\u0435\u0437 QR.", $("tgBindBtn").classList.toggle("hidden", n || tgBindOn);
  }
}
let tgBindOn = false;
$("tgBindBtn").onclick = () => {
  if (TWA) {
    onTgBind({ webapp: true, initData: TWA.initData });
    return;
  }
  if (!TG_BOT || location.protocol !== "https:") {
    $("tgBindNote").textContent = "\u041F\u0440\u0438\u0432\u044F\u0437\u043A\u0430 \u0440\u0430\u0431\u043E\u0442\u0430\u0435\u0442 \u0442\u043E\u043B\u044C\u043A\u043E \u043D\u0430 \u0441\u0430\u0439\u0442\u0435 \u043F\u043E https.";
    return;
  }
  tgBindOn = true, $("tgBindBtn").classList.add("hidden");
  const t = document.createElement("script");
  t.async = true, t.src = "https://telegram.org/js/telegram-widget.js?22", t.setAttribute("data-telegram-login", TG_BOT), t.setAttribute("data-size", "large"), t.setAttribute("data-radius", "12"), t.setAttribute("data-onauth", "onTgBind(user)"), t.setAttribute("data-request-access", "write"), t.onerror = () => {
    tgBindOn = false, $("tgBindBtn").classList.remove("hidden"), $("tgBindNote").textContent = "\u041D\u0435 \u0437\u0430\u0433\u0440\u0443\u0437\u0438\u043B\u0430\u0441\u044C \u043A\u043D\u043E\u043F\u043A\u0430 Telegram. \u041F\u043E\u043F\u0440\u043E\u0431\u0443\u0439\u0442\u0435 \u0435\u0449\u0451 \u0440\u0430\u0437.";
  }, $("tgBindBox").appendChild(t);
};
async function onTgBind(t) {
  const e = (n) => {
    $("tgBindNote").textContent = n;
  };
  e("\u041F\u0440\u0438\u0432\u044F\u0437\u044B\u0432\u0430\u044E\u2026");
  try {
    const { ok: n, j: s } = await tgCall({ tg: t, claim: { name: me, code: STUDENT_CODE } });
    if (n && s.name && norm(s.name) === norm(me)) {
      await pull(), tgBindOn = false, $("tgBindBox").innerHTML = "", logAct("\u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043B Telegram", me), qrSync();
      return;
    }
    e(s.error || (s.name ? "\u042D\u0442\u043E\u0442 Telegram \u0443\u0436\u0435 \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u043D \u043A \u0434\u0440\u0443\u0433\u043E\u043C\u0443 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0443." : "\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u043F\u0440\u0438\u0432\u044F\u0437\u0430\u0442\u044C Telegram."));
  } catch {
    e("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438 \u0441 \u0441\u0435\u0440\u0432\u0435\u0440\u043E\u043C \u0432\u0445\u043E\u0434\u0430.");
  }
}
function honorSync() {
  const t = !!(me && !isGuest && norm(me) === norm(SUPER_ADMIN)), e = document.documentElement, n = e.classList.contains("honor");
  if (e.classList.toggle("honor", t), syncThemeColor(), !t) {
    const a = $("hCap");
    a && a.remove();
    return;
  }
  if (n || $("hCap")) return;
  const s = document.createElement("div");
  s.id = "hCap", s.innerHTML = "<i></i><span>\u041F\u0440\u0438\u0432\u0435\u0442, \u0410\u0440\u0441\u0435\u043D\u0438\u0439</span>", document.body.appendChild(s), setTimeout(() => s.classList.add("open"), 400), setTimeout(() => s.classList.remove("open"), 3400), setTimeout(() => s.remove(), 4200);
}
$("date").value = workDate(), schedule(), (async () => {
  await loadReg();
  try {
    var t = /[#&?]tg=([a-f0-9]{32})/.exec(location.hash + location.search);
    t && (history.replaceState(null, "", location.pathname), localStorage.setItem("tgPending", JSON.stringify({ tok: t[1], t: Date.now() })));
  } catch {
  }
  try {
    var oq1 = /[?&]code=([^&]+)/.exec(location.search), oq2 = /[?&]state=([^&]+)/.exec(location.search), oq3 = JSON.parse(localStorage.getItem("tgOidc") || "null");
    if (oq1 && oq2 && oq3) {
      history.replaceState(null, "", location.pathname);
      localStorage.removeItem("tgOidc");
      if (oq3.s === decodeURIComponent(oq2[1]) && Date.now() - oq3.t < 6e5) localStorage.setItem("tgOidcDone", JSON.stringify({ code: decodeURIComponent(oq1[1]), verifier: oq3.v, redirect_uri: oq3.ru })), setTimeout(function() {
        typeof tgOidcResume == "function" && (tgMounted = true, tgOidcResume());
      }, 50);
    }
  } catch {
  }
  let e = await qrRedeem();
  if (!e) {
    const n = savedLogin();
    n && (applyGroup(n.g || GROUP), e = await verifySaved(n));
  }
  applyGroup(e && e.g || GROUP), fillGroupPick(), e && e.n ? start(e.n, e.r).then(() => {
    e.fresh && logAct("\u0432\u0445\u043E\u0434 \xB7 " + e.fresh + " \xB7 \u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u043E " + DEV + " \xB7 " + navigator.userAgent.slice(0, 70), e.n, e.n);
  }) : (show(), window.__sessMsg && $("tgErr") && ($("tgErr").textContent = window.__sessMsg), pull().then(() => {
    fillWho(), applyLoginMode();
  })), fillWho();
})();
