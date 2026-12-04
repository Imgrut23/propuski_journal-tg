// ── featJs ──
(function() {
  "use strict";
  var l = function(e) {
    return document.getElementById(e);
  }, u = function(e, n) {
    try {
      if (n === void 0) return localStorage.getItem(e);
      n === null ? localStorage.removeItem(e) : localStorage.setItem(e, n);
    } catch {
      return null;
    }
  };
  function c() {
    return !!me && !isGuest && norm(me) === norm(SUPER_ADMIN);
  }
  function p(e) {
    return JSON.parse(JSON.stringify(e));
  }
  function b(e, n) {
    var t = l("mineMsg");
    t && (t.textContent = e || "", t.style.color = n ? "var(--bad)" : "");
  }
  function T(e) {
    window.hzToast && hzToast(e);
  }
  function d(e, n) {
    var t = l(e);
    return t && t.closest(n);
  }
  var i = [["roles", "\u0420\u043E\u043B\u0438 \u0438 \u0434\u043E\u0441\u0442\u0443\u043F (\u0432\u0440\u0435\u043C. \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430, \u0426\u041A\u0412\u0420, \u043F\u0430\u0440\u043E\u043B\u0438, \xAB\u0432\u044B\u0439\u0442\u0438 \u0432\u0441\u0435\u043C\xBB)", function() {
    return [l("grpRoles")];
  }, ["thBtn", "thCancelBtn", "ckvrAdd", "ckvrDel", "pwToggle", "pwSetBtn", "pwResetAll", "logoutAll"]], ["qr", "\u041B\u0438\u0447\u043D\u044B\u0439 QR-\u0432\u0445\u043E\u0434", function() {
    return [d("qrWho", ".sect")];
  }, ["qrMake", "qrCopy", "qrShare"]], ["random", "\u0421\u043B\u0443\u0447\u0430\u0439\u043D\u044B\u0439 \u0432\u044B\u0431\u043E\u0440 \u0438 \u0440\u0430\u043D\u0434\u043E\u043C \u0438\u0437 \u0441\u043F\u0438\u0441\u043A\u0430", function() {
    return [d("randCount", ".sect"), d("rlCount", ".sect")];
  }, ["btnRand", "btnRl", "randCopy", "rlCopy"]], ["santa", "\u0422\u0430\u0439\u043D\u044B\u0439 \u0421\u0430\u043D\u0442\u0430", function() {
    return [d("santaToggle", ".sect")];
  }, ["santaToggle"]], ["limit", "\u041B\u0438\u043C\u0438\u0442 \u043E\u0442\u043C\u0435\u0442\u043E\u043A \u0432 \u0434\u0435\u043D\u044C", function() {
    return [d("limitIn", ".sect")];
  }, ["limitBtn"]], ["delstu", "\u0423\u0434\u0430\u043B\u0435\u043D\u0438\u0435 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430 \u0438\u0437 \u0433\u0440\u0443\u043F\u043F\u044B", function() {
    return [d("delStu", ".row"), l("delStuMsg")];
  }, ["delStuBtn"]], ["rpw", "\u0421\u0431\u0440\u043E\u0441 \u043F\u0430\u0440\u043E\u043B\u044F \u0438 \u043E\u0442\u0432\u044F\u0437\u043A\u0430 Telegram", function() {
    return [d("rpw", ".row"), l("rpwMsg")];
  }, ["rpwBtn", "tgUnbindBtn"]], ["rbase", "\u0421\u0431\u0440\u043E\u0441 \u0447\u0430\u0441\u043E\u0432 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430", function() {
    return [d("rbase", ".row"), l("rbaseMsg")];
  }, ["rbaseBtn"]], ["csv", "\u0412\u044B\u0433\u0440\u0443\u0437\u043A\u0430 CSV \u0438 PDF", function() {
    return [l("csv"), l("pdfBtn")];
  }, ["csv", "pdfBtn"]], ["logclr", "\u041E\u0447\u0438\u0441\u0442\u043A\u0430 \u043B\u043E\u0433\u0430", function() {
    return [];
  }, ["clearLogsBtn"]], ["bulk", "\u041C\u0430\u0441\u0441\u043E\u0432\u0430\u044F \u043E\u0442\u043C\u0435\u0442\u043A\u0430", function() {
    return [l("bulkMini"), l("bulkCard")];
  }, ["bulkMini"]], ["roll", "\u041F\u0435\u0440\u0435\u043A\u043B\u0438\u0447\u043A\u0430", function() {
    return [l("rollBtn")];
  }, ["rollBtn"]], ["cal", "\u041A\u0430\u043B\u0435\u043D\u0434\u0430\u0440\u044C \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432", function() {
    return [l("calMini")];
  }, ["calMini"]], ["statclr", "\u041E\u0447\u0438\u0441\u0442\u043A\u0430 \u0441\u0442\u0430\u0442\u0438\u0441\u0442\u0438\u043A\u0438", function() {
    return [l("statClr")];
  }, ["statClrBtn", "statClrUndo"]], ["undo", "\u041A\u043D\u043E\u043F\u043A\u0430 \xAB\u041E\u0442\u043C\u0435\u043D\u0438\u0442\u044C\xBB", function() {
    return [l("undo")];
  }, ["undo"]]];
  function O(e) {
    return !c() && (!!(db.cfg && db.cfg.headOff && db.cfg.headOff[e]) || isJourn() && JOURN_OFF.indexOf(e) >= 0);
  }
  window.__featOff = O;
  function g() {
    i.forEach(function(e) {
      var n = O(e[0]);
      document.documentElement.classList.toggle("hf-" + e[0], n), e[2]().forEach(function(t) {
        t && t.classList.toggle("hf-off", n);
      });
    });
  }
  document.addEventListener("click", function(e) {
    var n = e.target.closest && e.target.closest("button");
    if (!(!n || !n.id)) {
      for (var t = 0; t < i.length; t++) if (i[t][3].indexOf(n.id) >= 0 && O(i[t][0])) {
        e.preventDefault(), e.stopImmediatePropagation(), T("\u0424\u0443\u043D\u043A\u0446\u0438\u044F \u043E\u0442\u043A\u043B\u044E\u0447\u0435\u043D\u0430 \u0430\u0434\u043C\u0438\u043D\u0438\u0441\u0442\u0440\u0430\u0442\u043E\u0440\u043E\u043C");
        return;
      }
    }
  }, true);
  function A() {
    var e = l("saFeat");
    e && (e.dataset.built || (e.dataset.built = "1", e.innerHTML = i.map(function(n) {
      return '<label class="chk"><input type="checkbox" data-f="' + n[0] + '"> ' + n[1] + "</label>";
    }).join(""), e.addEventListener("change", function(n) {
      var t = n.target;
      if (!(!t.dataset || !t.dataset.f || !c())) {
        var r = t.dataset.f, a = i.filter(function(s) {
          return s[0] === r;
        })[0][1];
        db.cfg = db.cfg || {}, db.cfg.headOff = db.cfg.headOff || {}, t.checked ? (delete db.cfg.headOff[r], net("/cfg/headOff/" + r, null)) : (db.cfg.headOff[r] = true, net("/cfg/headOff/" + r, true)), save(), logAct((t.checked ? "\u0432\u043A\u043B\u044E\u0447\u0438\u043B" : "\u043E\u0442\u043A\u043B\u044E\u0447\u0438\u043B") + " \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430\u043C: " + a), g();
      }
    })), e.querySelectorAll("input[data-f]").forEach(function(n) {
      n.checked = !(db.cfg && db.cfg.headOff && db.cfg.headOff[n.dataset.f]);
    }));
  }
  function v(e) {
    return !(db.cfg && db.cfg.headOff && db.cfg.headOff[e]);
  }
  function I(e, n) {
    var t = i.filter(function(r) {
      return r[0] === e;
    })[0];
    !t || !c() || (db.cfg = db.cfg || {}, db.cfg.headOff = db.cfg.headOff || {}, n ? (delete db.cfg.headOff[e], net("/cfg/headOff/" + e, null)) : (db.cfg.headOff[e] = true, net("/cfg/headOff/" + e, true)), save(), logAct((n ? "\u0432\u043A\u043B\u044E\u0447\u0438\u043B" : "\u043E\u0442\u043A\u043B\u044E\u0447\u0438\u043B") + " \u0441\u0442\u0430\u0440\u043E\u0441\u0442\u0430\u043C: " + t[1]), g());
  }
  var N = { roles: ["\u{1F451}", "\u0420\u043E\u043B\u0438 \u0438 \u0434\u043E\u0441\u0442\u0443\u043F"], qr: ["\u{1F4F2}", "QR-\u0432\u0445\u043E\u0434"], random: ["\u{1F3B2}", "\u0420\u0430\u043D\u0434\u043E\u043C"], santa: ["\u{1F385}", "\u0422\u0430\u0439\u043D\u044B\u0439 \u0421\u0430\u043D\u0442\u0430"], limit: ["\u{1F522}", "\u041B\u0438\u043C\u0438\u0442 \u043E\u0442\u043C\u0435\u0442\u043E\u043A"], delstu: ["\u{1F5D1}", "\u0423\u0434\u0430\u043B\u0435\u043D\u0438\u0435 \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u0430"], rpw: ["\u{1F511}", "\u0421\u0431\u0440\u043E\u0441 \u043F\u0430\u0440\u043E\u043B\u044F"], rbase: ["\u23F1", "\u0421\u0431\u0440\u043E\u0441 \u0447\u0430\u0441\u043E\u0432"], csv: ["\u{1F4C4}", "CSV \u0438 PDF"], logclr: ["\u{1F9F9}", "\u041E\u0447\u0438\u0441\u0442\u043A\u0430 \u043B\u043E\u0433\u0430"], bulk: ["\u2705", "\u041C\u0430\u0441\u0441\u043E\u0432\u0430\u044F \u043E\u0442\u043C\u0435\u0442\u043A\u0430"], roll: ["\u{1F4E3}", "\u041F\u0435\u0440\u0435\u043A\u043B\u0438\u0447\u043A\u0430"], cal: ["\u{1F5D3}", "\u041A\u0430\u043B\u0435\u043D\u0434\u0430\u0440\u044C"], statclr: ["\u{1F9FD}", "\u041E\u0447\u0438\u0441\u0442\u043A\u0430 \u0441\u0442\u0430\u0442\u0438\u0441\u0442\u0438\u043A\u0438"], undo: ["\u21B6", "\u041E\u0442\u043C\u0435\u043D\u0430 \u0434\u0435\u0439\u0441\u0442\u0432\u0438\u044F"] };
  function E(e) {
    e.querySelectorAll(".ft").forEach(function(r) {
      var a = v(r.dataset.k);
      r.classList.toggle("on", a), r.setAttribute("aria-pressed", a ? "true" : "false"), r.querySelector("i").textContent = a ? "\u0412\u041A\u041B" : "\u0412\u042B\u041A\u041B";
    });
    var n = i.filter(function(r) {
      return v(r[0]);
    }).length, t = l("svcFeatCnt");
    t && (t.textContent = "\u0432\u043A\u043B\u044E\u0447\u0435\u043D\u043E " + n + " \u0438\u0437 " + i.length);
  }
  window.__featUI = function(e) {
    !e || !c() || (e.innerHTML = '<p class="mute" style="margin:0 0 8px;font-size:12.5px">\u041D\u0430\u0436\u043C\u0438 \u043F\u043B\u0438\u0442\u043A\u0443, \u0447\u0442\u043E\u0431\u044B \u043E\u0442\u043A\u043B\u044E\u0447\u0438\u0442\u044C \u0444\u0443\u043D\u043A\u0446\u0438\u044E \u0443 \u0441\u0442\u0430\u0440\u043E\u0441\u0442 \u0438\u043B\u0438 \u0432\u0435\u0440\u043D\u0443\u0442\u044C. \u0423 \u0442\u0435\u0431\u044F \u0432\u0441\u0451 \u043E\u0441\u0442\u0430\u0451\u0442\u0441\u044F.</p><div class="ft-acts"><button type="button" data-all="1">\u0412\u0435\u0440\u043D\u0443\u0442\u044C \u0432\u0441\u0435</button><button type="button" class="danger" data-all="0">\u041E\u0442\u043A\u043B\u044E\u0447\u0438\u0442\u044C \u0432\u0441\u0435</button></div><div class="ft-grid">' + i.map(function(n) {
      var t = N[n[0]] || ["\u2699\uFE0F", n[1]];
      return '<button type="button" class="ft" data-k="' + n[0] + '"><span>' + t[0] + "</span><b>" + t[1] + "</b><i></i></button>";
    }).join("") + "</div>", e.onclick = function(n) {
      var t = n.target.closest("button");
      if (t) {
        if (t.dataset.all) {
          var r = t.dataset.all === "1";
          if (!r && !confirm("\u041E\u0442\u043A\u043B\u044E\u0447\u0438\u0442\u044C \u0432\u0441\u0435 \u0444\u0443\u043D\u043A\u0446\u0438\u0438 \u0443 \u0441\u0442\u0430\u0440\u043E\u0441\u0442?")) return;
          i.forEach(function(s) {
            v(s[0]) !== r && I(s[0], r);
          });
        } else t.dataset.k && I(t.dataset.k, !v(t.dataset.k));
        E(e);
        var a = l("saFeat");
        a && a.dataset.built && A();
      }
    }, E(e));
  };
  var y = "absence:lastMine";
  function m() {
    return typeof myName == "function" && myName() || me;
  }
  function M(e) {
    var n = k(m()), t = { kind: e, key: n, marks: [], base: null };
    Object.keys(db.marks).forEach(function(a) {
      var s = (db.marks[a] || {})[n];
      if (s) {
        var o = pairsOf(s);
        (e !== "pn" || o.indexOf("\u041F\u041D") >= 0) && t.marks.push({ d: a, m: s });
      }
    });
    var r = db.base[n];
    return r && (e !== "pn" || (parseInt(r.pn) || 0) > 0) && (t.base = r), t;
  }
  function R() {
    try {
      return JSON.parse(u(y) || "null");
    } catch {
      return null;
    }
  }
  function _(e) {
    var n = { t: Date.now(), kind: e.kind, key: e.key, marks: [], base: e.base ? p(e.base) : null }, t = encodeURIComponent(e.key);
    if (e.marks.forEach(function(a) {
      if (n.marks.push({ d: a.d, m: p(a.m) }), e.kind === "pn") {
        var s = pairsOf(a.m).map(function(f) {
          return f === "\u041F\u041D" ? "" : f;
        });
        if (s.every(function(f) {
          return !f;
        })) delete db.marks[a.d][e.key], net("/marks/" + a.d + "/" + t, null);
        else {
          var o = Object.assign({}, a.m, { p: s, msg: "" });
          typeof o.c == "string" && delete o.c, db.marks[a.d][e.key] = o, net("/marks/" + a.d + "/" + t, o);
        }
      } else delete db.marks[a.d][e.key], net("/marks/" + a.d + "/" + t, null);
      db.marks[a.d] && !Object.keys(db.marks[a.d]).length && delete db.marks[a.d];
    }), e.base) if (e.kind === "pn") {
      var r = { tot: Math.max(0, (parseInt(e.base.tot) || 0) - (parseInt(e.base.pn) || 0)), pn: 0 };
      db.base[e.key] = r, net("/base/" + t, r);
    } else delete db.base[e.key], net("/base/" + t, null);
    save(), u(y, JSON.stringify(n));
  }
  function U() {
    var e = R();
    if (e) {
      var n = encodeURIComponent(e.key), t = 0;
      e.marks.forEach(function(r) {
        db.marks[r.d] = db.marks[r.d] || {}, db.marks[r.d][e.key] = r.m, net("/marks/" + r.d + "/" + n, r.m), t++;
      }), e.base && (db.base[e.key] = e.base, net("/base/" + n, e.base), t++), save(), u(y, null), logAct("\u0432\u0435\u0440\u043D\u0443\u043B \u0441\u0432\u043E\u0438 \u0447\u0430\u0441\u044B (\u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + t + ")"), b("\u0412\u043E\u0437\u0432\u0440\u0430\u0449\u0435\u043D\u043E \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + t), render();
    }
  }
  function C(e) {
    if (c()) {
      var n = M(e), t = n.marks.length + (n.base ? 1 : 0);
      if (!t) {
        b(e === "pn" ? "\u041F\u041D \u0443 \u0442\u0435\u0431\u044F \u043D\u0435\u0442." : "\u0421\u043D\u0438\u043C\u0430\u0442\u044C \u043D\u0435\u0447\u0435\u0433\u043E.", 1);
        return;
      }
      var r = n.marks.reduce(function(a, s) {
        return a + (typeof hoursOf == "function" ? hoursOf(s.m) : 0);
      }, 0);
      confirm((e === "pn" ? "\u0421\u043D\u044F\u0442\u044C \u0442\u043E\u043B\u044C\u043A\u043E \u041F\u041D" : "\u0421\u043D\u044F\u0442\u044C \u0412\u0421\u0415 \u0447\u0430\u0441\u044B") + " \u0443 \xAB" + m() + `\xBB?
\u041E\u0442\u043C\u0435\u0442\u043E\u043A: ` + n.marks.length + (n.base ? ", \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0435 \u0447\u0430\u0441\u044B \u0431\u0443\u0434\u0443\u0442 " + (e === "pn" ? "\u0443\u043C\u0435\u043D\u044C\u0448\u0435\u043D\u044B \u043D\u0430 \u041F\u041D" : "\u0441\u0431\u0440\u043E\u0448\u0435\u043D\u044B") : "") + (r ? " (\u043E\u043A\u043E\u043B\u043E " + r + " \u0447)" : "") + `.

\u041F\u043E\u0441\u043B\u0435\u0434\u043D\u0435\u0435 \u0441\u043D\u044F\u0442\u0438\u0435 \u043C\u043E\u0436\u043D\u043E \u0432\u0435\u0440\u043D\u0443\u0442\u044C \u043A\u043D\u043E\u043F\u043A\u043E\u0439 \xAB\u0412\u0435\u0440\u043D\u0443\u0442\u044C\xBB.`) && (_(n), logAct((e === "pn" ? "\u0441\u043D\u044F\u043B \u0441\u0432\u043E\u0438 \u041F\u041D" : "\u0441\u043D\u044F\u043B \u0432\u0441\u0435 \u0441\u0432\u043E\u0438 \u0447\u0430\u0441\u044B") + " (\u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + t + ")", m()), b("\u0421\u043D\u044F\u0442\u043E \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + t), render());
    }
  }
  function D(e) {
    if (c()) {
      var n = k(m()), t = (db.marks[e] || {})[n];
      t && confirm("\u0421\u043D\u044F\u0442\u044C \u0447\u0430\u0441\u044B \u0437\u0430 " + e.split("-").reverse().join(".") + "?") && (u(y, JSON.stringify({ t: Date.now(), kind: "day", key: n, marks: [{ d: e, m: p(t) }], base: null })), delete db.marks[e][n], Object.keys(db.marks[e]).length || delete db.marks[e], net("/marks/" + e + "/" + encodeURIComponent(n), null), save(), logAct("\u0441\u043D\u044F\u043B \u0441\u0432\u043E\u0438 \u0447\u0430\u0441\u044B \u0437\u0430 " + e.split("-").reverse().join("."), m()), render());
    }
  }
  function j() {
    var e = l("mineSA");
    if (e) {
      var n = l("baseFold");
      n && n.classList.toggle("hidden", !c());
      var t = c() && !!m();
      if (e.classList.toggle("hidden", !t), !!t) {
        var r = L(), a = l("mineUndoAll");
        a && (a.classList.toggle("hidden", !r), r && (a.textContent = "\u21B6 \u0412\u0435\u0440\u043D\u0443\u0442\u044C \u041F\u041D \u0432\u0441\u0435\u043C (" + r.marks.length + ")"));
        var s = R(), o = l("mineUndo");
        o.classList.toggle("hidden", !s), s && (o.textContent = "\u21B6 \u0412\u0435\u0440\u043D\u0443\u0442\u044C (" + (s.kind === "pn" ? "\u041F\u041D" : s.kind === "day" ? "\u0434\u0435\u043D\u044C" : "\u0432\u0441\u0435") + ")");
        var f = l("mine") && l("mine").querySelector("table");
        if (f && !f.dataset.sa) {
          f.dataset.sa = "1";
          var F = f.querySelector("thead tr");
          F && F.insertAdjacentHTML("beforeend", '<th class="mx"></th>'), f.querySelectorAll("tbody tr").forEach(function(S) {
            var h = S.cells[0] && S.cells[0].textContent.trim().split(".");
            h && h.length === 3 && S.insertAdjacentHTML("beforeend", '<td class="mx"><button type="button" class="mineX" data-d="' + h[2] + "-" + h[1] + "-" + h[0] + '" title="\u0421\u043D\u044F\u0442\u044C \u0447\u0430\u0441\u044B \u0437\u0430 \u044D\u0442\u043E\u0442 \u0434\u0435\u043D\u044C" aria-label="\u0421\u043D\u044F\u0442\u044C \u0447\u0430\u0441\u044B \u0437\u0430 \u0434\u0435\u043D\u044C">\u2715</button></td>');
          });
        }
      }
    }
  }
  document.addEventListener("click", function(e) {
    var n = e.target;
    if (n.closest) if (n.closest("#mineClrPn")) C("pn");
    else if (n.closest("#mineClrAll")) C("all");
    else if (n.closest("#mineClrPnAll")) H();
    else if (n.closest("#mineUndoAll")) confirm("\u0412\u0435\u0440\u043D\u0443\u0442\u044C \u041F\u041D \u0432\u0441\u0435\u043C?") && z();
    else if (n.closest("#mineUndo")) confirm("\u0412\u0435\u0440\u043D\u0443\u0442\u044C \u043F\u043E\u0441\u043B\u0435\u0434\u043D\u0435\u0435 \u0441\u043D\u044F\u0442\u0438\u0435?") && U();
    else {
      var t = n.closest("button.mineX");
      t && D(t.dataset.d);
    }
  });
  var w = "absence:lastPnAll";
  function L() {
    try {
      return JSON.parse(u(w) || "null");
    } catch {
      return null;
    }
  }
  function J() {
    var e = { marks: [], bases: [] }, n = {};
    return Object.keys(db.marks || {}).forEach(function(t) {
      var r = db.marks[t] || {};
      Object.keys(r).forEach(function(a) {
        var s = r[a];
        s && pairsOf(s).indexOf("\u041F\u041D") >= 0 && (e.marks.push({ d: t, key: a, m: s }), n[a] = 1);
      });
    }), Object.keys(db.base || {}).forEach(function(t) {
      var r = db.base[t];
      r && (parseInt(r.pn) || 0) > 0 && (e.bases.push({ key: t, b: r }), n[t] = 1);
    }), e.people = Object.keys(n).length, e;
  }
  function H() {
    if (c()) {
      var e = J(), n = e.marks.length + e.bases.length;
      if (!n) {
        b("\u041F\u041D \u043D\u0438 \u0443 \u043A\u043E\u0433\u043E \u043D\u0435\u0442.", 1);
        return;
      }
      if (confirm("\u0421\u043D\u044F\u0442\u044C \u041F\u041D \u0443 \u0412\u0421\u0415\u0425 \u0432 \u0433\u0440\u0443\u043F\u043F\u0435 " + GROUP + `?
\u0421\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: ` + e.people + ", \u043E\u0442\u043C\u0435\u0442\u043E\u043A: " + e.marks.length + (e.bases.length ? ", \u0441\u0442\u0430\u0440\u0442\u043E\u0432\u044B\u0445 \u0447\u0430\u0441\u043E\u0432: " + e.bases.length : "") + `.

\u041E\u0441\u0442\u0430\u043B\u044C\u043D\u044B\u0435 \u043F\u0440\u0438\u0447\u0438\u043D\u044B \u043D\u0435 \u0437\u0430\u0442\u0440\u0430\u0433\u0438\u0432\u0430\u044E\u0442\u0441\u044F. \u041F\u043E\u0441\u043B\u0435\u0434\u043D\u0435\u0435 \u0441\u043D\u044F\u0442\u0438\u0435 \u043C\u043E\u0436\u043D\u043E \u0432\u0435\u0440\u043D\u0443\u0442\u044C \u043A\u043D\u043E\u043F\u043A\u043E\u0439 \xAB\u0412\u0435\u0440\u043D\u0443\u0442\u044C\xBB.`)) {
        var t = { t: Date.now(), marks: [], bases: [] };
        e.marks.forEach(function(r) {
          t.marks.push({ d: r.d, key: r.key, m: p(r.m) });
          var a = encodeURIComponent(r.key), s = pairsOf(r.m).map(function(f) {
            return f === "\u041F\u041D" ? "" : f;
          });
          if (s.every(function(f) {
            return !f;
          })) delete db.marks[r.d][r.key], net("/marks/" + r.d + "/" + a, null);
          else {
            var o = Object.assign({}, r.m, { p: s, msg: "" });
            typeof o.c == "string" && delete o.c, db.marks[r.d][r.key] = o, net("/marks/" + r.d + "/" + a, o);
          }
          db.marks[r.d] && !Object.keys(db.marks[r.d]).length && delete db.marks[r.d];
        }), e.bases.forEach(function(r) {
          t.bases.push({ key: r.key, b: p(r.b) });
          var a = encodeURIComponent(r.key), s = { tot: Math.max(0, (parseInt(r.b.tot) || 0) - (parseInt(r.b.pn) || 0)), pn: 0 };
          db.base[r.key] = s, net("/base/" + a, s);
        }), save(), u(w, JSON.stringify(t)), logAct("\u0441\u043D\u044F\u043B \u041F\u041D \u0432\u0441\u0435\u043C (\u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432: " + e.people + ", \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + n + ")"), b("\u0421\u043D\u044F\u0442\u043E \u041F\u041D: \u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432 " + e.people + ", \u0437\u0430\u043F\u0438\u0441\u0435\u0439 " + n), render();
      }
    }
  }
  function z() {
    var e = L();
    if (e) {
      var n = 0;
      e.marks.forEach(function(t) {
        db.marks[t.d] = db.marks[t.d] || {}, db.marks[t.d][t.key] = t.m, net("/marks/" + t.d + "/" + encodeURIComponent(t.key), t.m), n++;
      }), e.bases.forEach(function(t) {
        db.base[t.key] = t.b, net("/base/" + encodeURIComponent(t.key), t.b), n++;
      }), save(), u(w, null), logAct("\u0432\u0435\u0440\u043D\u0443\u043B \u041F\u041D \u0432\u0441\u0435\u043C (\u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + n + ")"), b("\u0412\u043E\u0437\u0432\u0440\u0430\u0449\u0435\u043D\u043E \u0437\u0430\u043F\u0438\u0441\u0435\u0439: " + n), render();
    }
  }
  window.__mine = { plan: M, clear: C, restore: U };
  var B = window.render;
  typeof B == "function" && (window.render = function() {
    var e = B.apply(this, arguments);
    try {
      g(), j();
    } catch {
    }
    return e;
  });
  var q = window.renderSA;
  typeof q == "function" && (window.renderSA = function() {
    var e = q.apply(this, arguments);
    try {
      A();
    } catch {
    }
    return e;
  }), setInterval(function() {
    try {
      g();
    } catch {
    }
  }, 1e4);
  try {
    g(), A(), j();
  } catch {
  }
})();
