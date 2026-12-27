#!/usr/bin/env python3
"""Шифрует папку с лекциями для публикации в репозитории.

    pip install cryptography
    python3 tools/lectures_encrypt.py ПАПКА_С_ЛЕКЦИЯМИ

Результат — папка web/lectures/ рядом с index.html:
  lectures/index.bin        зашифрованный список файлов и папок
  lectures/blobs/<хэш>.bin  зашифрованные файлы (имена не раскрывают содержимое)

Ключ (AES-256) берётся из переменной LECTURES_KEY или из файла tools/.lectures.key;
если его нет — создаётся новый и печатается. Ключ НЕ коммитьте (файл в .gitignore).
Затем ключ вставляется на сайте: «Админ» → «Ключ лекций». Без ключа файлы из репозитория не прочитать.
Шифрование детерминированное: файлы, которые не менялись, дают те же байты — git не раздувается.
"""
import base64, hashlib, hmac, json, mimetypes, os, sys
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "web", "lectures")
KEYFILE = os.path.join(ROOT, "tools", ".lectures.key")
MIME = {".pdf": "application/pdf", ".pptx": "application/vnd.openxmlformats-officedocument.presentationml.presentation",
        ".docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        ".xlsx": "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ".ppt": "application/vnd.ms-powerpoint", ".doc": "application/msword", ".xls": "application/vnd.ms-excel"}

def b64u(b): return base64.urlsafe_b64encode(b).decode().rstrip("=")
def unb64u(s): return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))

def load_key():
    k = os.environ.get("LECTURES_KEY", "").strip()
    if not k and os.path.exists(KEYFILE):
        k = open(KEYFILE).read().strip()
    if k:
        raw = unb64u(k)
        if len(raw) != 32: sys.exit("Ключ должен быть 32 байта в base64url")
        return raw
    raw = os.urandom(32)
    open(KEYFILE, "w").write(b64u(raw))
    print("Создан новый ключ (сохранён в tools/.lectures.key):\n  " + b64u(raw))
    return raw

def seal(key, data):
    iv = hmac.new(key, b"iv" + hashlib.sha256(data).digest(), hashlib.sha256).digest()[:12]
    return iv + AESGCM(key).encrypt(iv, data, None)

def main():
    if len(sys.argv) < 2 or not os.path.isdir(sys.argv[1]):
        sys.exit(__doc__)
    src = os.path.abspath(sys.argv[1])
    key = load_key()
    os.makedirs(os.path.join(OUT, "blobs"), exist_ok=True)
    nodes, keep = [], set()
    for dp, dns, fns in os.walk(src):
        dns[:] = sorted(d for d in dns if not d.startswith("."))
        rel = os.path.relpath(dp, src).replace(os.sep, "/")
        parent = "root" if rel == "." else rel
        for d in dns:
            p = d if rel == "." else rel + "/" + d
            nodes.append({"id": p, "name": d, "dir": True, "parent": parent})
        for fn in sorted(fns):
            if fn.startswith("."): continue
            p = fn if rel == "." else rel + "/" + fn
            full = os.path.join(dp, fn)
            data = open(full, "rb").read()
            blob = hmac.new(key, b"name" + p.encode() + hashlib.sha256(data).digest(), hashlib.sha256).hexdigest()[:32] + ".bin"
            keep.add(blob)
            target = os.path.join(OUT, "blobs", blob)
            if not os.path.exists(target):
                open(target, "wb").write(seal(key, data))
            ext = os.path.splitext(fn)[1].lower()
            nodes.append({"id": p, "name": fn, "dir": False, "parent": parent, "size": len(data),
                          "mime": MIME.get(ext) or mimetypes.guess_type(fn)[0] or "application/octet-stream",
                          "t": int(os.path.getmtime(full) * 1000), "blob": blob})
    for f in os.listdir(os.path.join(OUT, "blobs")):
        if f not in keep: os.remove(os.path.join(OUT, "blobs", f))
    manifest = json.dumps({"v": 1, "files": nodes}, ensure_ascii=False, separators=(",", ":")).encode()
    open(os.path.join(OUT, "index.bin"), "wb").write(seal(key, manifest))
    print("Готово: %d файлов, %d папок → %s" % (sum(1 for n in nodes if not n["dir"]), sum(1 for n in nodes if n["dir"]), OUT))

main()
