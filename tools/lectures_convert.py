#!/usr/bin/env python3
"""Делает PDF-копии для PPT/PPTX из web/lectures, чтобы приложение показывало их само.

Нужны LibreOffice, пакет cryptography и ключ лекций в переменной LECTURES_KEY.
Запускается workflow .github/workflows/lectures-pdf.yml.
"""
import base64, hashlib, hmac, json, os, subprocess, sys, tempfile
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

ROOT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "web", "lectures")


def seal(key, data):
    iv = hmac.new(key, b"iv" + hashlib.sha256(data).digest(), hashlib.sha256).digest()[:12]
    return iv + AESGCM(key).encrypt(iv, data, None)


def unseal(key, data):
    return AESGCM(key).decrypt(data[:12], data[12:], None)


def convert(data, ext):
    with tempfile.TemporaryDirectory() as tmp:
        src = os.path.join(tmp, "slides" + ext)
        with open(src, "wb") as f:
            f.write(data)
        subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", tmp, src],
                       check=True, timeout=600)
        with open(os.path.join(tmp, "slides.pdf"), "rb") as f:
            return f.read()


def needs_pdf(node):
    ext = os.path.splitext(node.get("name", ""))[1].lower()
    if node.get("dir") or ext not in (".ppt", ".pptx"):
        return False
    return not (node.get("pdf") and os.path.exists(os.path.join(ROOT, "blobs", node["pdf"])))


def main():
    index = os.path.join(ROOT, "index.bin")
    if not os.path.exists(index):
        return print("need=false" if "--check" in sys.argv else "Лекций пока нет")
    k = os.environ.get("LECTURES_KEY", "").strip()
    if not k:
        sys.exit("Не задан секрет LECTURES_KEY")
    key = base64.urlsafe_b64decode(k + "=" * (-len(k) % 4))
    manifest = json.loads(unseal(key, open(index, "rb").read()))
    pending = [n for n in manifest["files"] if needs_pdf(n)]
    if "--check" in sys.argv:
        return print("need=%s" % ("true" if pending else "false"))
    done = failed = 0
    for node in pending:
        ext = os.path.splitext(node["name"])[1].lower()
        try:
            source = open(os.path.join(ROOT, "blobs", node["blob"]), "rb").read()
            pdf = convert(unseal(key, source), ext)
            sealed = seal(key, pdf)
            if len(sealed) > 95 * 1048576:
                raise ValueError("PDF больше лимита GitHub")
            name = hmac.new(key, b"pdf" + node["blob"].encode(), hashlib.sha256).hexdigest()[:32] + ".bin"
            with open(os.path.join(ROOT, "blobs", name), "wb") as f:
                f.write(sealed)
            node["pdf"] = name
            node["pdfSize"] = len(pdf)
            done += 1
        except Exception as e:  # один битый файл не должен останавливать остальные
            failed += 1
            print("Не удалось перевести файл:", type(e).__name__)
    if done:
        data = json.dumps(manifest, ensure_ascii=False, separators=(",", ":")).encode()
        with open(index, "wb") as f:
            f.write(seal(key, data))
    print("Переведено: %d, с ошибкой: %d" % (done, failed))


main()
