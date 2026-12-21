#!/usr/bin/env python3
"""Пересобирает sw.js: список предзагрузки (SHELL) берётся из index.html вместе с ?v=…,
номер кэша (journal-vN) увеличивается на 1.

Запуск после любой правки js/css/data:   python3 tools/sync_sw.py
Сначала поднимите ?v=… у изменённого файла в index.html, потом запустите скрипт.
"""
import re, sys, pathlib

REPO = pathlib.Path(__file__).resolve().parent.parent
ROOT = REPO / "web"
html = (ROOT / "index.html").read_text(encoding="utf8")
sw_path = ROOT / "sw.js"
old = sw_path.read_text(encoding="utf8") if sw_path.exists() else ""

m = re.search(r'journal-v(\d+)', old)
n = (int(m.group(1)) + 1) if m else 1
if "--keep" in sys.argv and m:
    n = int(m.group(1))

shell = ["./", "./index.html", "./widget.html", "./manifest.webmanifest"]
for u in re.findall(r'(?:src|href)="([^"#]+)"', html):
    if re.match(r'^(?:[a-z]+:|//|data:)', u) or u.startswith("'") or "+" in u:
        continue
    u = "./" + u.lstrip("./")
    if u not in shell and (ROOT / u.split("?")[0]).exists():
        shell.append(u)
for extra in ["./icons/icon-192.png", "./icons/icon-512.png", "./icons/icon-maskable-512.png",
              "./data/codes.bin", "./data/prac.bin", "./js/diary/sched.js?v=1"]:
    if extra not in shell and (ROOT / extra.split("?")[0]).exists():
        shell.append(extra)

import json
tpl = (REPO / "tools" / "sw.template.js").read_text(encoding="utf8")
out = tpl.replace("__CACHE__", f"journal-v{n}").replace("__SHELL__", json.dumps(shell, ensure_ascii=False))
sw_path.write_text(out, encoding="utf8")
print(f"sw.js: journal-v{n}, предзагрузка {len(shell)} файлов")
