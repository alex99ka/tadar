"""Cuts the notebook crops the lessons show out of the lecture PDFs.

    python tool/build_shots.py "C:/Users/User/Downloads/pdf/עיבוד אותות"

SHOTS: name -> (source, page, x0, y0, x1, y1), as fractions of the page. The
source is a lecture's number, "exe1" for a worksheet, "24b" for a past exam.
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
    "e1_cos3": ("exe1", 11, 0.300, 0.590, 0.700, 0.655),
    "e1_geometric": ("exe1", 13, 0.160, 0.232, 0.770, 0.325),
    "e1_one_plus_tj": ("exe1", 14, 0.285, 0.362, 0.835, 0.560),
    "l01_continuous": (1, 1, 0.450, 0.100, 0.935, 0.240),
    "l01_sampled": (1, 1, 0.500, 0.519, 0.790, 0.628),
    "l02_nyquist": (2, 1, 0.050, 0.135, 0.935, 0.248),
    "l02_lollipop": (2, 2, 0.500, 0.170, 0.870, 0.355),
    "l02_causal": (2, 2, 0.340, 0.685, 0.720, 0.850),
    "l02_cos_to_sin": (2, 3, 0.020, 0.342, 0.925, 0.428),
    "l03_minus_sine": (3, 1, 0.030, 0.212, 0.925, 0.300),
    "l03_amp": (3, 1, 0.640, 0.523, 0.990, 0.650),
    "l03_freq": (3, 1, 0.530, 0.713, 0.950, 0.860),
    "l03_phase": (3, 1, 0.500, 0.880, 0.960, 0.995),
    "l03_dc": (3, 2, 0.500, 0.300, 0.830, 0.405),
    "l03_speakers": (3, 2, 0.480, 0.825, 0.930, 0.970),
    "l04_ceil": (4, 1, 0.340, 0.182, 0.860, 0.268),
    "l04_combo": (4, 1, 0.040, 0.680, 0.460, 0.785),
    "l04_shift": (4, 2, 0.490, 0.210, 0.850, 0.460),
    "l04_step": (4, 2, 0.210, 0.530, 0.470, 0.612),
    "l04_rect_proof": (4, 3, 0.015, 0.040, 0.930, 0.278),
    "l04_window": (4, 3, 0.080, 0.495, 0.880, 0.745),
    "l04_impulses": (4, 4, 0.450, 0.437, 0.930, 0.585),
    "l04_decompose": (4, 4, 0.020, 0.895, 0.935, 0.975),
    "l05_energy": (5, 1, 0.030, 0.722, 0.640, 0.840),
    "l05_definition": (5, 2, 0.080, 0.080, 0.930, 0.190),
    "l05_triangle": (5, 3, 0.230, 0.040, 0.930, 0.415),
    "l05_exp": (5, 3, 0.010, 0.532, 0.935, 0.705),
    "l05_commute": (5, 4, 0.020, 0.218, 0.935, 0.370),
    "l06_shift_proof": (6, 1, 0.005, 0.340, 0.860, 0.480),
    "l06_deltas": (6, 1, 0.030, 0.640, 0.930, 0.785),
    "l06_radar": (6, 1, 0.575, 0.877, 0.740, 0.940),
    "l06_two_pulses": (6, 2, 0.440, 0.350, 0.800, 0.448),
    "l06_overlap": (6, 2, 0.380, 0.605, 0.660, 0.805),
    "l05_long_mul": (5, 2, 0.010, 0.605, 0.558, 0.790),
    "l05_support": (5, 2, 0.462, 0.632, 0.925, 0.745),
    "l05_first_value": (5, 2, 0.205, 0.434, 0.660, 0.462),
    "l06_similar": (6, 3, 0.410, 0.0995, 0.780, 0.318),
    "l07_rho": (7, 1, 0.260, 0.380, 0.480, 0.436),
    "l07_example": (7, 1, 0.040, 0.676, 0.650, 0.718),
    "l07_remark": (7, 1, 0.183, 0.880, 0.706, 0.915),
    "l07_polygon": (7, 2, 0.580, 0.105, 0.890, 0.165),
    "l07_slide": (7, 2, 0.450, 0.538, 0.745, 0.645),
    "l07_cross": (7, 2, 0.393, 0.7135, 0.665, 0.748),
    "l08_echo": (8, 1, 0.555, 0.4035, 0.780, 0.472),
    "l08_pattern": (8, 1, 0.015, 0.912, 0.350, 0.942),
    "l08_theorem": (8, 2, 0.440, 0.382, 0.930, 0.412),
    "l08_cos2": (8, 2, 0.005, 0.755, 0.930, 0.965),
    "l09_plus_half_pi": (9, 1, 0.020, 0.745, 0.520, 0.800),
    "l09_square": (9, 2, 0.330, 0.688, 0.900, 0.790),
    "l09_leibniz": (9, 2, 0.020, 0.885, 0.930, 1.000),
    "l09_jump": (9, 3, 0.020, 0.020, 0.930, 0.120),
    "l10_gibbs": (10, 1, 0.500, 0.550, 0.870, 0.690),
    "l10_triangle": (10, 1, 0.400, 0.880, 0.830, 0.985),
    "l10_clipping": (10, 2, 0.000, 0.355, 0.930, 0.456),
    "l11_chain": (11, 1, 0.070, 0.020, 0.930, 0.220),
    "l11_roots": (11, 1, 0.440, 0.4585, 0.705, 0.710),
    "l11_calc": (11, 2, 0.020, 0.235, 0.700, 0.380),
    "l11_plots": (11, 2, 0.120, 0.565, 0.920, 0.748),
    "l11_constant": (11, 3, 0.540, 0.360, 0.900, 0.440),
    "l12_values": (12, 1, 0.430, 0.430, 0.850, 0.620),
    "l12_properties": (12, 2, 0.380, 0.500, 0.930, 0.860),
    "l13_values": (13, 1, 0.200, 0.689, 0.930, 0.792),
    "l13_idft": (13, 2, 0.300, 0.240, 0.930, 0.360),
    "l13_theorem": (13, 2, 0.000, 0.610, 0.930, 0.830),
    "l14_sum": (14, 1, 0.000, 0.216, 0.930, 0.430),
    "l16_gcd": (16, 1, 0.100, 0.428, 0.930, 0.517),
    "l17_three": (17, 1, 0.020, 0.020, 0.930, 0.190),
    "l14_minus": (14, 2, 0.000, 0.4325, 0.830, 0.632),
    "l15_dc": (15, 3, 0.020, 0.095, 0.360, 0.218),
    "l15_spectra": (15, 2, 0.095, 0.445, 0.860, 0.545),
    "l16_band": (16, 2, 0.140, 0.868, 0.955, 0.998),
    "l17_sinq": (17, 2, 0.030, 0.408, 0.950, 0.558),
    "l18_leak": (18, 1, 0.130, 0.1275, 0.950, 0.285),
    "l18_smooth": (18, 2, 0.100, 0.000, 0.950, 0.278),
    "l18_jump": (18, 2, 0.280, 0.352, 0.900, 0.550),
    "l18_near": (18, 3, 0.300, 0.130, 0.950, 0.225),
    "l18_long": (18, 3, 0.300, 0.4075, 0.950, 0.500),
    "l18_hamming": (18, 4, 0.340, 0.496, 0.800, 0.612),
    "x26b_four": ("26b", 3, 0.250, 0.480, 0.800, 0.810),
    "x26b_ten": ("26b", 5, 0.200, 0.290, 0.720, 0.620),
    "l19_min": (19, 1, 0.050, 0.4085, 0.850, 0.605),
    "l19_homog": (19, 2, 0.000, 0.932, 0.520, 0.966),
    "l19_blocks": (19, 3, 0.350, 0.105, 0.830, 0.330),
    "l19_counter": (19, 3, 0.080, 0.5985, 0.930, 0.785),
    "l20_shift": (20, 2, 0.030, 0.215, 0.690, 0.430),
    "l20_causal": (20, 4, 0.050, 0.020, 0.930, 0.130),
    "l21_mult2": (21, 2, 0.350, 0.585, 0.930, 0.725),
    "l22_delay": (22, 1, 0.200, 0.806, 0.712, 0.995),
    "l22_h": (22, 3, 0.020, 0.215, 0.800, 0.410),
    "l23_mean": (23, 1, 0.225, 0.576, 0.780, 0.650),
    "l23_three": (23, 3, 0.460, 0.546, 0.680, 0.650),
    "x24b_saw": ("24b", 23, 0.150, 0.300, 0.920, 0.445),
}
ERASE = {
    "l06_similar": [(0.62, 0.0, 1.0, 0.06)],
    "l01_continuous": [(0.30, 0.0, 1.0, 0.05)],
    "l02_lollipop": [(0.56, 0.0, 1.0, 0.08)],
    "l02_causal": [(0.80, 0.0, 1.0, 0.16)],
    "l05_support": [(0.0, 0.78, 0.09, 1.0)],
    "l05_long_mul": [(0.815, 0.13, 1.0, 0.50)],
}
EXAMS = {"24b": "2024A2BF2G", "26b": "2026A1BF2G"}  # year, session, tail of the name
GRID_PT = 16.35  # the notebook's square, so covered boxes keep their lines


def render(pg, clip):
    png = pg.get_pixmap(dpi=220, clip=clip).tobytes("png")
    return Image.open(io.BytesIO(png)).convert("RGB")


if __name__ == "__main__":
    src, out = Path(sys.argv[1]), Path("assets/notebook")
    out.mkdir(parents=True, exist_ok=True)
    for name, (lec, page, x0, y0, x1, y1) in SHOTS.items():
        if lec in EXAMS:
            code = EXAMS[lec]
            pdf = next((src / "מבחני עבר").glob(f"*{code[:7]}*{code[7:]}.pdf"))
        else:
            pdf = f"שיעור {lec}.pdf" if isinstance(lec, int) else f"DSP_exe_0{lec[-1]}.pdf"
        pg = pymupdf.open(src / pdf)[page - 1]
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
