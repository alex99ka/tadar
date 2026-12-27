"""Draws the launcher icon: a corner of squared paper with a sampled wave.

    python tool/build_icon.py [out_dir]     default: android/app/src/main/res
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(sys.argv[1] if len(sys.argv) > 1 else 'android/app/src/main/res')
PAPER, GRID, RULE, INK, PLUM = '#FFFFFF', '#CFDDEC', '#E79AB0', '#1C181B', '#943464'
S = 1728  # 108 dp adaptive canvas at 16x; art stays in the middle 66 dp
U = S / 108


def background():
    im = Image.new('RGBA', (S, S), PAPER)
    d = ImageDraw.Draw(im)
    for k in range(0, 13):
        p = k * 9 * U
        d.line([(p, 0), (p, S)], fill=GRID, width=round(0.7 * U))
        d.line([(0, p), (S, p)], fill=GRID, width=round(0.7 * U))
    d.line([(81 * U, 0), (81 * U, S)], fill=RULE, width=round(1.3 * U))
    return im


def foreground():
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    zero, r, w = 54 * U, 3.7 * U, 2.6 * U
    d.line([(25 * U, zero), (78 * U, zero)], fill=INK, width=round(1.7 * U))
    for n in range(6):
        x = (31.5 + 9 * n) * U
        y = zero - 19 * U * math.sin(2 * math.pi * (n + 0.5) / 6)
        d.line([(x, zero), (x, y)], fill=PLUM, width=round(w))
        d.ellipse([x - r, y - r, x + r, y + r], fill=PLUM)
    return im


def main():
    bg, fg = background(), foreground()
    whole = Image.alpha_composite(bg, fg)
    # The old square icon shows the middle 72 dp, the part a launcher keeps.
    c = round(18 * U)
    square = whole.crop((c, c, S - c, S - c))
    for name, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
        folder = OUT / f'mipmap-{name}'
        folder.mkdir(parents=True, exist_ok=True)
        full = round(108 * k)
        bg.resize((full, full), Image.LANCZOS).save(folder / 'ic_launcher_background.png')
        fg.resize((full, full), Image.LANCZOS).save(folder / 'ic_launcher_foreground.png')
        square.resize((round(48 * k),) * 2, Image.LANCZOS).save(folder / 'ic_launcher.png')
    v26 = OUT / 'mipmap-anydpi-v26'
    v26.mkdir(exist_ok=True)
    (v26 / 'ic_launcher.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@mipmap/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '</adaptive-icon>\n', encoding='utf-8', newline='\n')


main()
