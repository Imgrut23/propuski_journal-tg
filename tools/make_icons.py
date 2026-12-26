#!/usr/bin/env python3
"""Рисует иконки приложения (web/icons/*.png) и исходник для нативной версии. Нужен Pillow: pip install pillow"""
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 1024  # рабочий размер, потом уменьшаем (сглаживание)

def gradient(size, c1, c2):
    g = Image.new("RGB", (size, size))
    px = g.load()
    for y in range(size):
        for x in range(size):
            t = (x * 0.35 + y * 0.65) / size
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return g

def shadow(img, box, r, blur, off, alpha):
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(sh)
    x0, y0, x1, y1 = box
    d.rounded_rectangle((x0, y0 + off, x1, y1 + off), r, fill=(60, 0, 0, alpha))
    img.alpha_composite(sh.filter(ImageFilter.GaussianBlur(blur)))

def check(d, cx, cy, k, w, col):
    pts = [(cx - 0.42 * k, cy + 0.02 * k), (cx - 0.1 * k, cy + 0.34 * k), (cx + 0.46 * k, cy - 0.32 * k)]
    d.line(pts, fill=col, width=w, joint="curve")
    for p in (pts[0], pts[-1]):
        d.ellipse((p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2), fill=col)

def cross(d, cx, cy, k, w, col):
    for a, b in (((-1, -1), (1, 1)), ((-1, 1), (1, -1))):
        d.line((cx + a[0] * k, cy + a[1] * k, cx + b[0] * k, cy + b[1] * k), fill=col, width=w)
    for s in (-1, 1):
        for t in (-1, 1):
            d.ellipse((cx + s * k - w / 2, cy + t * k - w / 2, cx + s * k + w / 2, cy + t * k + w / 2), fill=col)

def draw(content=1.0):
    """content — доля холста под рисунок (для maskable меньше, чтобы не обрезалось маской)."""
    img = gradient(S, (232, 72, 60), (128, 18, 22)).convert("RGBA")
    k = content
    c = S / 2
    w, h = 600 * k, 660 * k
    x0, y0, x1, y1 = c - w / 2, c - h / 2 + 10 * k, c + w / 2, c + h / 2 + 10 * k
    shadow(img, (x0, y0, x1, y1), int(70 * k), int(26 * k), int(24 * k), 120)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((x0, y0, x1, y1), int(70 * k), fill=(255, 255, 255, 255))
    band = 150 * k
    d.rounded_rectangle((x0, y0, x1, y0 + band), int(70 * k), fill=(70, 12, 16, 255))
    d.rectangle((x0, y0 + band - 70 * k, x1, y0 + band), fill=(70, 12, 16, 255))
    for px in (x0 + w * 0.28, x1 - w * 0.28):  # кольца
        d.rounded_rectangle((px - 20 * k, y0 - 46 * k, px + 20 * k, y0 + 66 * k), int(20 * k), fill=(255, 255, 255, 255))
    gx0, gy0 = x0 + 78 * k, y0 + band + 62 * k
    cell = (w - 156 * k) / 3
    rows = [["ok", "ok", "ok"], ["ok", "no", "ok"], ["ok", "ok", "ok"]]
    for r, row in enumerate(rows):
        for q, v in enumerate(row):
            cx, cy = gx0 + cell * (q + .5), gy0 + cell * 0.92 * (r + .5)
            rad = cell * 0.34
            col = (19, 135, 96, 255) if v == "ok" else (206, 38, 30, 255)
            d.ellipse((cx - rad, cy - rad, cx + rad, cy + rad), fill=col)
            if v == "ok":
                check(d, cx, cy, rad * 0.85, max(6, int(rad * 0.26)), (255, 255, 255, 255))
            else:
                cross(d, cx, cy, rad * 0.42, max(6, int(rad * 0.26)), (255, 255, 255, 255))
    return img

def save(img, name, size, flat=False):
    out = img.resize((size, size), Image.LANCZOS)
    (out.convert("RGB") if flat else out).save(os.path.join(ROOT, name), optimize=True)

def main():
    os.makedirs(os.path.join(ROOT, "web", "icons"), exist_ok=True)
    full = draw(1.0)
    safe = draw(0.8)  # maskable: рисунок в центральных 80%
    save(full, "web/icons/icon-512.png", 512, True)
    save(full, "web/icons/icon-192.png", 192, True)
    save(full, "web/icons/apple-touch-icon.png", 180, True)
    save(draw(1.12), "web/icons/favicon.png", 48, True)
    save(safe, "web/icons/icon-maskable-512.png", 512, True)
    os.makedirs(os.path.join(ROOT, "app", "assets"), exist_ok=True)
    save(full, "app/assets/icon-1024.png", 1024, True)
    print("иконки готовы")

main()
