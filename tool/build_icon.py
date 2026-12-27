"""Draws the launcher icon: a corner of squared paper with a sampled wave.

    python tool/build_icon.py [out_dir]     default: android/app/src/main/res

Also writes the Windows icon, windows/runner/resources/app_icon.ico.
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


def small():
    """For a title bar: the squares and six samples would only blur."""
    s = 1024
    im = Image.new('RGBA', (s, s), PAPER)
    d = ImageDraw.Draw(im)
    d.line([(s * 0.06, s / 2), (s * 0.94, s / 2)], fill=INK, width=round(s * 0.07))
    for x, y in ((0.25, 0.25), (0.5, 0.78), (0.75, 0.25)):
        d.line([(x * s, s / 2), (x * s, y * s)], fill=PLUM, width=round(s * 0.09))
        d.ellipse([(x - 0.11) * s, (y - 0.11) * s, (x + 0.11) * s, (y + 0.11) * s], fill=PLUM)
    return im


def sheet(im, size):
    """Windows doesn't cut icons to shape, and white paper needs an edge."""
    s = 1024
    im = im.resize((s, s), Image.LANCZOS)
    line = round(max(s * 0.02, s / size))
    ImageDraw.Draw(im).rounded_rectangle([0, 0, s - 1, s - 1], s * 0.16, outline=PLUM, width=line)
    mask = Image.new('L', (s, s), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, s - 1, s - 1], s * 0.16, fill=255)
    im.putalpha(mask)
    return im.resize((size, size), Image.LANCZOS)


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
    sizes = [256, 128, 64, 48, 40, 32, 24, 20, 16]
    icons = [sheet(square if n >= 48 else small(), n) for n in sizes]
    icons[0].save('windows/runner/resources/app_icon.ico',
                  sizes=[(n, n) for n in sizes], append_images=icons[1:],
                  bitmap_format='bmp')
    v26 = OUT / 'mipmap-anydpi-v26'
    v26.mkdir(exist_ok=True)
    (v26 / 'ic_launcher.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@mipmap/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '</adaptive-icon>\n', encoding='utf-8', newline='\n')


main()
