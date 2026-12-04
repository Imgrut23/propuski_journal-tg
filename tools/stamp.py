#!/usr/bin/env python3
"""Запускать после любой правки файлов:  python3 tools/stamp.py
Ставит в index.html ?v=<хэш файла> для всех локальных .js/.css (меняется только если файл изменился),
обновляет список предзагрузки и имя кэша в sw.js. Больше ничего вручную менять не нужно."""
import re, hashlib, os, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
rd = lambda p: open(p, encoding='utf8').read()
def wr(p, t): open(p, 'w', encoding='utf8', newline='').write(t)
H = lambda p: hashlib.md5(open(p, 'rb').read()).hexdigest()[:8]
LAZY = {'exam-ans-data.js', 'pdf.min.js', 'pdf.worker.min.js'}   # грузятся по требованию, в предзагрузку не входят

# 1) ссылка на данные внутри exam-ans.js
t = rd('exam-ans.js')
t = re.sub(r'exam-ans-data\.js\?v=\w+', 'exam-ans-data.js?v=' + H('exam-ans-data.js'), t)
wr('exam-ans.js', t)

# 2) index.html
s = rd('index.html'); shell = []
def fix(m):
    attr, path = m.group(1), m.group(2)
    if not os.path.isfile(path): print('нет файла:', path); return m.group(0)
    if path not in LAZY and path not in shell: shell.append(path)
    return '%s="%s?v=%s"' % (attr, path, H(path))
s = re.sub(r'\b(src|href)="((?:[\w\-]+/)*[\w\-.]+\.(?:js|css))(?:\?v=\w+)?"', fix, s)
wr('index.html', s)

# 3) sw.js
extra = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png', './apple-touch-icon.png', './widget.html']
items = extra + ['./' + p for p in shell]
sig = hashlib.md5(''.join(H(p) for p in shell).encode()).hexdigest()[:8]
w = rd('sw.js')
w = re.sub(r'const CACHE = "[^"]*";', 'const CACHE = "journal-%s";' % sig, w)
w = re.sub(r'const SHELL = \[.*?\];', 'const SHELL = ' + str(items).replace("'", '"') + ';', w, flags=re.S)
wr('sw.js', w)
print('файлов в оболочке:', len(shell), '· кэш journal-' + sig)
