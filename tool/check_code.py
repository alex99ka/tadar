"""Runs the Python that lessons 66 and 67 show, and compares what it prints.

    python tool/check_code.py

Needs numpy, scipy and matplotlib.
"""
import contextlib
import io
import re
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import numpy as np

ROOT = Path(__file__).parent.parent / "lib/study/content"
source = (ROOT / "ch11_python.dart").read_text(encoding="utf8")
spots = (ROOT / "ch05_correlation.dart").read_text(encoding="utf8")
w = [int(n) for n in re.findall(r"\d+", re.search(r"_spots = Sig\(\[(.*?)\]", spots, re.S)[1])]
assert len(w) == 100

BLOCK = re.compile(r"Code\(\s*r?'''\n(.*?)'''(?:,\s*out:\s*(?:r?'''\n(.*?)'''|'(.*?)'))?,?\s*\)", re.S)
space = {"w": w, "np": np}
bad = count = 0
for m in BLOCK.finditer(source):
    count += 1
    want = m[2] if m[2] is not None else (m[3] or "").replace("\\n", "\n")
    got = io.StringIO()
    with contextlib.redirect_stdout(got):
        exec(m[1], space)
    if got.getvalue().strip() != want.strip():
        bad += 1
        print(f"--- {m[1]}\nwant:\n{want}\ngot:\n{got.getvalue()}")
assert count == source.count("Code("), "a block was missed"
print(f"{count} blocks, {bad} wrong")
# What the questions claim.
assert [1, 2] + [3, 4] == [1, 2, 3, 4] and [1, 2, 0, -1][-1] == -1
flip = space["FlipSignal"](([5, 1, 2], 3))
assert list(flip[0]) == [2, 1, 5] and flip[1] == -5
out = space["ConvolveSignals"](([1, 1], -2), ([1, 3], 5))
assert list(out[0]) == [1, 4, 3] and out[1] == 3
assert np.fft.fft([2, -1, 4, 3])[0] == 8 and list(np.arange(0, 4)) == [0, 1, 2, 3]
assert len(np.arange(-60 // 2 + 1, 60 // 2 + 1)) == 60 and np.angle(-2) == np.pi
train = np.abs(space["RectDFT"](12, 120))
assert next(k for k in range(1, 120) if train[k] < 1e-9) == 10
x = np.random.default_rng(1).normal(size=8)
assert np.isclose(np.fft.fft(x)[5], sum(x[n] * np.exp(6j * np.pi * n / 8) for n in range(8)))
sys.exit(bad > 0)
