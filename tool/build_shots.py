"""Cuts the notebook crops the lessons show out of the lecture PDFs.

    python tool/build_shots.py "C:/Users/User/Downloads/pdf/עיבוד אותות"

SHOTS: name -> (lecture, page, x0, y0, x1, y1), as fractions of the page.
ERASE: name -> boxes (fractions of the crop) where a neighbouring note runs
into the crop; each is covered with blank grid from the bottom of the page.
Needs PyMuPDF and Pillow. Overwrites assets/notebook/*.webp.
"""
import io
import sys
from pathlib import Path

import pymupdf
from PIL import Image

SHOTS = {
    "l05_long_mul": (5, 2, 0.010, 0.605, 0.558, 0.790),
    "l05_support": (5, 2, 0.462, 0.632, 0.925, 0.745),
    "l05_first_value": (5, 2, 0.205, 0.434, 0.660, 0.462),
}
ERASE = {
    "l05_support": [(0.0, 0.78, 0.09, 1.0)],
    "l05_long_mul": [(0.815, 0.13, 1.0, 0.50)],
}
GRID_PT = 16.35  # the notebook's square, so covered boxes keep their lines


def render(pg, clip):
    png = pg.get_pixmap(dpi=220, clip=clip).tobytes("png")
    return Image.open(io.BytesIO(png)).convert("RGB")


if __name__ == "__main__":
    src, out = Path(sys.argv[1]), Path("assets/notebook")
    out.mkdir(parents=True, exist_ok=True)
    for name, (lec, page, x0, y0, x1, y1) in SHOTS.items():
        pg = pymupdf.open(src / f"שיעור {lec}.pdf")[page - 1]
        r = pg.rect
        clip = pymupdf.Rect(r.width * x0, r.height * y0, r.width * x1, r.height * y1)
        im = render(pg, clip)
        for a, b, c, d in ERASE.get(name, []):
            box = pymupdf.Rect(clip.x0 + clip.width * a, clip.y0 + clip.height * b,
                               clip.x0 + clip.width * c, clip.y0 + clip.height * d)
            blank = render(pg, box + (0, 8 * GRID_PT, 0, 8 * GRID_PT))
            im.paste(blank, (round(im.width * a), round(im.height * b)))
        im.save(out / f"{name}.webp", quality=82, method=6)
        print(name, im.size, (out / f"{name}.webp").stat().st_size // 1024, "KB")
