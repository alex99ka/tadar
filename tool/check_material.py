"""Recomputes every number the lessons take from the course material.

Each check names its source, so a lesson can trust the value and a wrong one
points at the page. Run: python tool/check_material.py (needs numpy).
"""
import cmath
import math
from fractions import Fraction as Fr

import numpy as np

pi, j, sqrt = math.pi, 1j, math.sqrt
bad = done = 0


def ok(name, got, want, tol=5e-3):
    global bad, done
    done += 1
    if not np.allclose(np.asarray(got, complex), np.asarray(want, complex), atol=tol, rtol=0):
        bad += 1
        print('WRONG', name, '\n   got ', np.round(got, 4), '\n   want', np.round(want, 4))


def dft(x):
    return np.fft.fft(np.asarray(x, complex))


def arg(z):
    """Arg in (-pi, pi], with rounding noise around the cut removed."""
    a = np.angle(np.round(z, 9))
    return np.where(np.isclose(a, -pi), pi, a)


def H(d, f, start=0):
    return sum(c * np.exp(-2j * pi * f * (k + start)) for k, c in enumerate(d))


def same(name, f, g, lo=-5.0, hi=5.0, tol=1e-9):
    t = np.linspace(lo, hi, 1501)
    ok(name, f(t), g(t), tol)


def xcorr(x, y):
    """(x corr y)[n] = sum x[k] conj(y[k-n]); also returns the first n."""
    return np.convolve(x, np.conj(y)[::-1]), -(len(y) - 1)


def spectrum(x, L, N):
    n = np.arange(N)
    return 2 / N * dft(x(n * L / N))


cos, sin = np.cos, np.sin

# ---- lectures
ok('L2 sin(2t): f, Nyquist rate, Ts', [1 / pi, 2 / pi, pi / 2], [.318, .636, 1.57])
same('L2 cos as sine', lambda t: cos(pi * t + 3 * pi / 4), lambda t: sin(pi * t - 3 * pi / 4))
same('L3 -2sin as sine', lambda t: -2 * sin(pi / 2 * t), lambda t: 2 * sin(2 * pi * t / 4 + pi))
same('L3 -2sin as cosine', lambda t: -2 * sin(pi / 2 * t), lambda t: 2 * cos(2 * pi * t / 4 + pi / 2))
n = np.arange(-8, 9)
c = lambda a: np.array([0 if k == 0 else math.ceil(a / k) for k in n])
ok('L4 2x1-x2 with ceil', 2 * c(3) - c(6), [1 if k in (-6, -5, -4, -2, 2, 6, 7, 8) else 0 for k in n])
ok('L5 energy', sum(v * v for v in [-1, 2, 1, 0, 0, -3]), 15)
q = .7
ok('L5 energy of q^n u', sum(q ** (2 * k) for k in range(400)), 1 / (1 - q * q))
ok('L5 convolution', np.convolve([-1, -1, 2, 1], [1, 0, 1, 0, -2, 3]), [-1, -1, 1, 0, 4, 0, -7, 4, 3])
ok('L5 rect*rect', np.convolve([1] * 4, [1] * 4), [1, 2, 3, 4, 3, 2, 1])
for m in (-2, 0, 3):
    ok(f'L5 6*3^n at {m}', sum((2. ** k if k >= 0 else 4. ** k) * 3. ** (m - k) for k in range(-200, 200)), 6 * 3. ** m)
x1, x2 = np.array([1, 2, -4, -6, 1, 4, 0, 2]), np.array([1, 3, -3, -4, 0, 2, 0, 1])
ok('L7 energies and rho', [x1 @ x1, x2 @ x2, x1 @ x2, x1 @ x2 / sqrt(78 * 40)], [78, 40, 53, .9488])
x, y = np.array([3, 3, 2, 4, 1, 3, 8, 4, 0, 3, 8, 0, 7, 7, 7, 1, 2, 2]), np.array([3, 7, 5])
w = np.array([x[i:i + 3] for i in range(16)])
ok('L8 pattern products', w @ y, [40, 43, 39, 34, 64, 85, 52, 27, 61, 65, 59, 84, 105, 75, 38, 27])
ok('L8 pattern similarity', w @ y / np.sqrt((w ** 2).sum(1) * 83),
   [.936, .876, .934, .731, .816, .989, .638, .592, .783, .835, .609, .931, .950, .827, .567, .988], 1.1e-3)
same('L8 cos^2', lambda t: cos(2 * pi * t) ** 2, lambda t: .5 + .5 * cos(4 * pi * t))
same('L9 sin^3+cos^2, phase -pi/2', lambda t: sin(2 * pi * t) ** 3 + cos(3 * pi * t) ** 2,
     lambda t: .5 + sqrt(5) / 4 * cos(6 * pi * t + math.atan(.5)) + .75 * cos(2 * pi * t - pi / 2))
ok('L9 atan(1/2)', math.atan(.5), .4636, 1e-4)
K = np.arange(1, 200001)
sq = lambda t: .5 + np.sum(2 * (-1.) ** (K - 1) / ((2 * K - 1) * pi) * cos(2 * pi * (2 * K - 1) * t))
ok('L9 square wave at 1, 1/4, 1/2', [sq(1), sq(.25), sq(.5)], [1, .5, 0], 1e-5)
tri = lambda t: np.interp(np.mod(t + 1, 3) - 1, [-1, 1, 2], [0, 2, 0])
ok('L10 DC of the triangle', np.mean(tri(np.arange(30000) / 10000)), 1)
ok('L11 FFT cost at N=1000', 2 * 1000 * math.log2(1000), 2e4, 100)
ok('L11 eighth root n=6 is +j', cmath.exp(-2j * pi * 6 / 8), 1j)
ok('L11 DFT 1234', dft([1, 2, 3, 4]), [10, -2 + 2j, -2, -2 - 2j])
ok('L11 args', arg(dft([1, 2, 3, 4])), [0, 3 * pi / 4, pi, -3 * pi / 4])
R6 = [1, 1, 1, 1, 0, 0]
ok('L12 DFT 111100', dft(R6), [4, -sqrt(3) * j, 1, 0, 1, sqrt(3) * j])
ok('L13 shifted', np.array([abs(dft(np.roll(R6, 1)))[:3], arg(dft(np.roll(R6, 1)))[:3]]),
   [[4, sqrt(3), 1], [0, -5 * pi / 6, -2 * pi / 3]])
n6, n3 = np.arange(6), np.arange(3)
ok('L14 cosines of 111100', 2 / 3 + cos(2 * pi * n6 / 6 - pi / 2) / sqrt(3) + cos(2 * pi * n6 / 3) / 3, R6, 1e-9)
ok('L14 DFT of {1,2,-1} at 1', dft([1, 2, -1])[1], .5 - 3 * sqrt(3) / 2 * j)
ok('L14 cosines of {1,2,-1}', 2 / 3 + 2 * sqrt(7) / 3 * cos(2 * pi * n3 / 3 - math.atan(3 * sqrt(3))), [1, 2, -1], 1e-9)
ok('L14 atan(3 sqrt 3)', math.atan(3 * sqrt(3)), 1.38)
for N in (10, 15):
    F = dft(.5 * cos(6 * pi * np.arange(N) / N + pi / 3))
    ok(f'L15 N={N}', F[:N // 2 + 1], [N / 4 * cmath.exp(pi / 3 * j) if k == 3 else 0 for k in range(N // 2 + 1)])
gcd = lambda *f: Fr(math.gcd(*[int(a * 360) for a in f]), 360)
ok('L16 gcd(8/15,2/5)', float(gcd(Fr(8, 15), Fr(2, 5))), 2 / 15, 1e-9)
f1, f2, f3 = 5 * pi / (3 * sqrt(2)), 3 * sqrt(2) * pi / 4, 2 * pi / (3 * sqrt(8))
ok('L16 ratios 9/10 and 1/5', [f2 / f1, f3 / f1], [.9, .2], 1e-9)
g = lambda t: sin(f1 * t) - cos(f2 * t) + 3 * cos(f3 * t + 1)
same('L16 true period 12 sqrt 2', g, lambda t: g(t + 12 * sqrt(2)))
s = spectrum(lambda t: sin(2 * pi * t) ** 3 + cos(3 * pi * t) ** 2, 2, 50)
ok('L16 spectrum: 2a0, 1 Hz, 3 Hz', [abs(s[0]), abs(s[2]), abs(s[6])], [1, .75, sqrt(5) / 4])
ok('L16 phases', arg(s[[2, 6]]), [-pi / 2, .4636])
same('L17 / exe4 1a', lambda t: sin(pi * t) * cos(pi / 2 * t) ** 2,
     lambda t: .5 * cos(pi * t - pi / 2) + .25 * cos(2 * pi * t - pi / 2))
same('exe4 1b', lambda t: sin(pi * t) + cos(pi / 2 * t) ** 2, lambda t: .5 + sqrt(5) / 2 * cos(pi * t - math.atan(2)))
same('L17 / exe4 1c', lambda t: cos(pi / 2 * t + pi / 3) ** 5,
     lambda t: .625 * cos(pi / 2 * t + pi / 3) + .3125 * cos(3 * pi / 2 * t + pi) + .0625 * cos(5 * pi / 2 * t - pi / 3))
two = lambda t: 2 * cos(3 * pi * t)
s = abs(spectrum(two, 1.5, 50))[:26]
ok('L18 L=1.5 peak', [s.argmax(), s.max()], [2, 1.8], .15)
s = abs(spectrum(two, 3.9, 70))[:36]
ok('L18 L=3.9 peak near 2 at 1.54 Hz', [s.argmax(), s.max(), 6 / 3.9], [6, 1.95, 1.54], .06)
s = abs(spectrum(two, 21, 200))[:101]
ok('L18 L=21: two equal peaks of 1.27, not 1', [s[31], s[32]], [1.27, 1.27], .03)
ham = .54 - .46 * cos(2 * pi * np.arange(100) / 99)
s = 2 / 100 * abs(dft(ham * two(np.arange(100) * .02)))
ok('L18 Hamming: 1.07 and 0.46 beside it', s[2:5], [.46, 1.07, .46], .02)
ok('L20 a^n u to u', [sum(.5 ** k for k in range(m + 1)) for m in range(6)], [(1 - .5 ** (m + 1)) / .5 for m in range(6)])
dH = np.convolve([1, -2, 1], [1, 1, 0, -1])
ok('L21 block diagram', dH, [1, -1, -1, 0, 2, -1])
ok('L21 response to rect', np.convolve(dH, [1] * 4), [1, 0, -1, -1, 0, 0, 1, 1, -1])
ok('L21/22 delay by 2 at 1/3', arg(H([0, 0, 1], 1 / 3)), 2 * pi / 3)
f = np.linspace(.001, .499, 500)
ok('L22 delay phase', arg(H([0, 0, 1], f)), np.where(f < .25, -4 * pi * f, 2 * pi - 4 * pi * f))
ok('L22 11/6 folds to 1/6', cos(2 * pi * 11 / 6 * n), cos(2 * pi / 6 * n), 1e-9)
ok('L22 2,3 at 1/3', [abs(H([2, 3], 1 / 3)), arg(H([2, 3], 1 / 3))], [sqrt(7), -1.38])
ok('L23 half half', H([.5, .5], f), cos(pi * f) * np.exp(-j * pi * f), 1e-9)
ok('L23 half minus half', H([.5, -.5], f), sin(pi * f) * np.exp(j * pi * (.5 - f)), 1e-9)
ok('L23 MA3 at 0,1/3,1/2', abs(H([1 / 3] * 3, np.array([0, 1 / 3, .5]))), [1, 0, 1 / 3], 1e-9)
ok('L23 MA3 phase', arg(H([1 / 3] * 3, f)), np.where(f < 1 / 3, -2 * pi * f, pi - 2 * pi * f))
ok('L23 four in series', H(np.array([1, 4, 6, 4, 1]) / 16, f), cos(pi * f) ** 4 * np.exp(-4j * pi * f), 1e-9)

# ---- exercise sheets
ok('exe1 text', [(1 - 2j) * (2 + 3j) - (3 + j), (j ** 7 - j ** 17) ** 2, (6 + 7j) / (4 - j)], [5 - 2j, -4, 1 + 2j])
ok('exe1 ex5', (1 - sqrt(3) * j) ** 7 * (1 + j) ** 8 / (sqrt(3) - j) ** 5, 64j)
ok('exe1 q1', [(2 + j) * (1 + 2j) * (3 - 2j), sum(j ** k for k in range(1, 2024)), ((3 + 2j) * (5 - j)).real], [10 + 15j, -1, 17])
ok('exe1 q2', [abs((2 + j) / (2 - j) - (3 - j) / (3 + j)), ((1 - 2j) / (1 + 2j)).imag, (1 - 17j) / (3 - j) - (5 - 9j) / (2 + 7j)],
   [sqrt(2), -.8, 3 - 4j])
z = [-2 + 3j, -5 - 4j, 2 - j]
ok('exe1 q4 isosceles', [abs(z[0] - z[1]), abs(z[1] - z[2]), abs(z[0] - z[2])], [sqrt(58), sqrt(58), sqrt(32)])
ok('exe1 q5', arg(np.array([sqrt(2) - sqrt(2) * j, 1 + sqrt(3) * j, 5j, -sqrt(3) - j])), [-pi / 4, pi / 3, pi / 2, -5 * pi / 6])
ok('exe1 q10', [(1 / sqrt(2) - j / sqrt(2)) ** -6, ((1 + sqrt(3) * j) / (1 - j)) ** 30 / 2 ** 15, arg((-1 + j) ** 7)], [-j, -j, -3 * pi / 4])
same('exe1 q11', lambda t: sin(3 * t), lambda t: 3 * sin(t) - 4 * sin(t) ** 3)
same('exe2 q1 x', lambda t: 4 * sin(3 * t + pi / 3), lambda t: 4 * cos(3 * t - pi / 6))
same('exe2 q1 y', lambda t: -.5 * cos(5 * pi / 3 * t - pi / 4), lambda t: .5 * cos(5 * pi / 3 * t + 3 * pi / 4))
m = np.arange(13)
ok('exe2 q2 aliasing: 2 and 5 Hz at 3, 2 and 4 Hz at 4 differ/agree', [np.ptp(sin(4 * pi * m / 3) - sin(10 * pi * m / 3)),
   np.ptp(sin(4 * pi * m / 4) - sin(8 * pi * m / 4))], [0, 0], 1e-9)
ok('exe2 q3 convolution', np.convolve([1, 2, 3, 0, 0, 2, 2], [-2, -2, 2, 2, 0, -2]),
   [-2, -6, -8, 0, 10, 0, -12, -6, 8, 4, -4, -4])
for k in (-1, 0, 2, 5):
    ok(f'exe2 q6a at {k}', sum((1 / 3) ** i * .5 ** (k - i) for i in range(200)), 3 * .5 ** k)
    ok(f'exe2 q6b at {k}', sum((1 / 3) ** i * .5 ** (k - i) for i in range(k + 1)), (3 * .5 ** k - 2 * 3. ** -k) if k >= 0 else 0)
ok('exe2 q7 example', np.convolve([1, 2, 0, -1], [2, 1, 1]), [2, 5, 3, 0, -1, -1])
x, y = np.array([-1, 1, 3, -2]), np.array([2, 0, -1, 3])
ok('exe3 q1 x corr y', xcorr(x, y)[0], [-3, 4, 8, -11, 4, 6, -4])
ok('exe3 q1 y corr x', xcorr(y, x)[0], [-4, 6, 4, -11, 8, 4, -3])
ok('exe3 q1 x*y', np.convolve(x, y), [-2, 2, 7, -8, 0, 11, -6])
x, y = np.array([1, j, -1, -j]), np.array([1, 1, 1])
ok('exe3 q2 x corr y', xcorr(x, y)[0], [1, 1 + j, j, -1, -1 - j, -j])
ok('exe3 q2 x*y', np.convolve(x, y), [1, 1 + j, j, -1, -1 - j, -j])
ok('exe3 q3a N=2 n0=3', xcorr(np.ones(8), np.ones(5))[0], [1, 2, 3, 4, 5, 5, 5, 5, 4, 3, 2, 1])
ok('exe4 q2 DC', [np.mean(np.arange(1000) / 1000), np.mean(np.arcsin(sin(np.arange(1000) * 2 * pi / 1000)))], [.5, 0])
X, Y, Z = dft([1, 2, 3]), dft([3, 1, 2]), dft([1, 2, 3, 0, 0, 0])
ok('exe4 q3 x', X, [6, -1.5 + sqrt(3) / 2 * j, -1.5 - sqrt(3) / 2 * j])
ok('exe4 q3 y is x delayed by 1', Y, X * np.exp(-2j * pi * n3 / 3))
ok('exe4 q3 y args', arg(Y[1:]), [pi / 6, -pi / 6])
ok('exe4 q3 z', Z, [6, .5 - 5 * sqrt(3) / 2 * j - 0 * j, -1.5 + sqrt(3) / 2 * j, 2, -1.5 - sqrt(3) / 2 * j, .5 + 5 * sqrt(3) / 2 * j])
ok('exe4 q3 Parseval', [sum(abs(X) ** 2) / 3, sum(abs(Z) ** 2) / 6], [14, 14])
for M, N in ((4, 7), (3, 60)):
    k = np.arange(1, N)
    ok(f'exe4 q7 M={M} N={N}', dft([1] * M + [0] * (N - M))[1:], sin(pi * k * M / N) / sin(pi * k / N) * np.exp(-j * pi * (M - 1) * k / N), 1e-9)

# ---- past exams
def rec(x, u0, lo=-6, hi=12):
    """S(x)[n] = S(x)[n-1] u[n-u0] / 2 + x[n], from rest."""
    out, prev = [], 0
    for k in range(lo, hi):
        prev = (prev / 2 if k >= u0 else 0) + x(k)
        out.append(prev)
    return np.array(out)[-lo:]


step, imp = (lambda k: float(k >= 0)), (lambda k: float(k == 0))
ok('24b q1 S(u) as printed', rec(step, 2)[:5], [1, 1, 1.5, 1.75, 1.875], 1e-9)
ok('24b q1 S(u) = 2 - 2^(1-n), n>=1', rec(step, 2)[1:], [2 - 2. ** (1 - k) for k in range(1, 12)], 1e-9)
ok('24b q1 impulse as printed is only delta', rec(imp, 2), [1] + [0] * 11, 1e-9)
ok('24b q1 with u[n-1]: 2 - 2^-n', rec(step, 1), [2 - 2. ** -k for k in range(12)], 1e-9)
ok('24b q1 with u[n-1]: impulse 2^-n', rec(imp, 1), [2. ** -k for k in range(12)], 1e-9)
f = np.linspace(-.5, .5, 401)[1:]
ok('24b q2 H', H([.5, 1, .5], f), np.exp(-2j * pi * f) * (1 + cos(2 * pi * f)), 1e-9)
ok('24b q2 e', 1 / H([.5, 1, .5], 1 / 8), (sqrt(2) - 1) * (1 + j) * 1, 1e-9)
saw = lambda t: float(np.sum(sin(K * t) / K))
ok('24b q3 series', [saw(1.), saw(pi / 2), saw(0)], [(pi - 1) / 2, pi / 4, 0], 1e-4)
xa = lambda t: sin(pi * t + pi / 4) * cos(pi / 4 * t - pi / 2)
same('25a q1 series', xa, lambda t: .5 * cos(2 * pi * .375 * t + pi / 4) + .5 * cos(2 * pi * .625 * t - 3 * pi / 4))
same('25a q1 T=8', xa, lambda t: xa(t + 8))
ok('25a q1 L=16: 2 fmax L < 24 and next 24 is not', [2 * .625 * 16 < 24, 2 * .625 * 24 < 24], [1, 0])
s = spectrum(xa, 16, 24)[:13]
ok('25a q1 spectrum at k=6,10', [s[6], s[10]], [.5 * cmath.exp(pi / 4 * j), .5 * cmath.exp(-3 * pi / 4 * j)], 1e-9)
ok('25a q1 nothing else', np.delete(s, [6, 10]), np.zeros(11), 1e-9)
n4 = np.arange(4)
ok('25a q2 DFT', dft([1, -1, 3, 1]), [4, -2 + 2j, 4, -2 - 2j])
ok('25a q2 cosines', 1 + sqrt(2) * cos(pi * n4 / 2 + 3 * pi / 4) + cos(pi * n4), [1, -1, 3, 1], 1e-9)
ok('25a q3 impulse', H([-.5, 1, .5], f, -1), 1 - j * sin(2 * pi * f), 1e-9)
ok('25a q3 at 1/4', H([-.5, 1, .5], .25, -1), sqrt(2) * cmath.exp(-pi / 4 * j), 1e-9)
for name, d in (('integer', [1, 1, -1]), ('half', [-1, -.5, .5])):
    d = np.array(d, float)
    ok(f'25b q1 {name} solution', np.convolve(2 * d - np.array([0, 1, -1]), d), [2, 3, -2, -2, 1], 1e-9)
f = np.linspace(.0005, .4995, 500)
ok('25b q2 / 26a q2 H', H([.5, 0, .5], f), cos(2 * pi * f) * np.exp(-2j * pi * f), 1e-9)
ok('25b q2 / 26a q2 phase', arg(H([.5, 0, .5], f)), np.where(f < .25, -2 * pi * f, pi - 2 * pi * f), 1e-6)
F = [sqrt(3) - j, 1 + sqrt(3) * j, -1, 2 - 2j, 3]
full = np.array(F + [np.conj(F[k]) for k in (4, 3, 2, 1)])
ok('25b q3 formal x[0], x[3]', np.fft.ifft(full)[[0, 3]], [(10 + sqrt(3) - j) / 9, (sqrt(3) - 2 - j) / 9], 1e-9)
F = [3, sqrt(3) - j, 2 - 2j, -1, 1 + sqrt(3) * j]
ok('exe4 q5 is consistent: x is real', np.fft.ifft(F + [np.conj(F[k]) for k in (4, 3, 2, 1)]).imag, np.zeros(9), 1e-9)
d = np.array([-1, 1, 2])
ok('26a q1 S(S)+T', np.convolve(d, d) + np.array([0, 0, 2, -1, 0]), [1, -2, -1, 3, 4])
ok('26a q1 S(u)', np.cumsum([-1, 1, 2, 0, 0]), [-1, 0, 2, 2, 2])
ok('26a q3 x', np.fft.ifft([8, 3 + j, 2, 3 - j]), [4, 1, 1, 2], 1e-9)
xb = lambda t, hi=3: 2 * cos(2 * pi * 1.2 * t) + cos(2 * pi * hi * t)
same('26b q1 series', lambda t: 4 * cos(1.2 * pi * t) ** 2 + 2 * cos(3 * pi * t) ** 2 - 3, xb)
same('26b q1 T=5/3', xb, lambda t: xb(t + 5 / 3))
for hi in (3, 3.5):  # the text says 3 Hz, the printed plots were made with 3.5
    s = abs(spectrum(lambda t: xb(t, hi), 4, 100))[:51]
    ok(f'26b q1c L=4, {hi} Hz: 1.2 leaks, the other is clean -> (iii)', [s[int(4 * hi)], s[5] > 1.8, s[4] > .3, s[int(4 * hi) + 1] < .1], [1, 1, 1, 1], .1)
    s = abs(spectrum(lambda t: xb(t, hi), 10, 100))[:51]
    ok(f'26b q1d L=10, {hi} Hz: both clean -> (iv)', [s[12], s[int(10 * hi)], np.sort(s)[-3]], [2, 1, 0], 1e-9)
ok('26b q3 H', H([.5, 0, -.5], f), sin(2 * pi * f) * np.exp(j * (pi / 2 - 2 * pi * f)), 1e-9)

print(f'{done - bad} of {done} values agree')
raise SystemExit(bad > 0)
