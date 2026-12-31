#!/usr/bin/env python3
"""Draws INSTALL_DEVELOPMENT/scripts/ZED_Images/card_ring.png: the rings around the bank cards in Focus (Focus.draw, ZED_Focus.luau).
1024 x 1024, 4 x 4 cells of white with alpha, the mod gives them their colour. Columns = four different ones. Rows, as the game's own looks in a recording
of the user (2026-12-31), measured frame by frame:
  0  the calm ring: a thin, slightly wavy line with a faint glow
  1  the calm ring at its end: a sharp scalloped inner edge, soft and wide outwards
  2  the burst when it starts: threads and lines close together, most of them on one side
  3  the burst when it is big: a jagged line, long threads on that side
The line is at LINE of half a cell. Needs numpy and Pillow. Run it, then dev/make_release.py."""
import os
import numpy as np
from PIL import Image

CELL, OVER = 256, 3
N = CELL * OVER
LINE = 0.62
rng = np.random.default_rng(11)
A = 4096  # steps around the circle
TH = np.linspace(-np.pi, np.pi, A, endpoint=False)


def wave(low, high, fall=0.6):
    out = np.zeros(A)
    for n in range(low, high + 1):
        out += np.cos(n * TH + rng.uniform(0, 2 * np.pi)) * rng.uniform(0.4, 1.0) / n ** fall
    return out / np.abs(out).max()


def scallop(low, high):
    """arches with sharp corners between them, 0 to 1"""
    n, p = rng.integers(low, high), rng.uniform(0, 2 * np.pi)
    return np.abs(np.sin((n * (TH + 0.22 * wave(1, 4)) + p) / 2)) * (0.55 + 0.45 * np.abs(wave(2, 5)))


y, x = np.mgrid[0:N, 0:N]
x, y = (x + 0.5) / N * 2 - 1, (y + 0.5) / N * 2 - 1
r, th = np.hypot(x, y), np.arctan2(y, x)
IDX = ((th + np.pi) / (2 * np.pi) * A).astype(int) % A


def line(edge, width, strength=1.0):
    """a line along the contour edge(angle), as thick on its steep parts as on the others"""
    slope = np.gradient(edge, 2 * np.pi / A)
    d = (r - edge[IDX]) / np.sqrt(1 + (slope[IDX] / np.maximum(r, 0.05)) ** 2)
    s = strength[IDX] if isinstance(strength, np.ndarray) else strength
    return s * np.exp(-(d / width) ** 2)


def add(a, b):
    return a + b - a * b


def side(sharp):
    """where it is loud: one side, 0 to 1"""
    t = rng.uniform(0, 2 * np.pi)
    return np.clip(0.36 + 0.72 * np.cos(TH - t) + 0.22 * wave(2, 5), 0.06, 1) ** sharp


def spikes(low, high, power=2.2):
    return np.clip(0.5 + 0.5 * wave(low, high, 0.15), 0, 1) ** power


def power(v, e):
    return np.maximum(v, 0) ** e


def calm(_):
    edge = LINE + 0.022 * wave(7, 12) + 0.008 * wave(13, 20)
    d = r - edge[IDX]
    a = line(edge, 0.026, 0.86)
    return add(a, np.where(d > 0, 0.36 * np.exp(-d / 0.075), 0.30 * np.exp(d / 0.026)))


def dissolved(_):
    edge = LINE - 0.02 + 0.055 * scallop(12, 17) + 0.014 * wave(5, 11)
    d = r - edge[IDX]
    lump = 0.75 + 0.25 * wave(5, 14)[IDX]
    a = np.where(d > 0, 0.66 * lump * np.exp(-power(d / 0.15, 1.5)), 0.66 * lump * np.exp(np.minimum(d, 0) / 0.016))
    return add(a, line(edge, 0.022, 0.30))


def curl(field, amount):
    """the threads are not straight: the angle turns a little with the way outwards"""
    bend = amount * wave(2, 6)[IDX] * np.maximum(r - LINE, 0)
    return field[((IDX + bend * A).astype(int)) % A]


def threads(low, high):
    """thin lines with dark gaps: where a wave goes through zero"""
    return np.exp(-(wave(low, high, 0.1) / 0.15) ** 2) * (0.35 + 0.65 * np.abs(wave(4, 9)))


def burst(_):
    loud, a = side(1.2), np.zeros_like(r)
    base = LINE + 0.026 * wave(5, 11)
    a = line(base, 0.034, 0.55 + 0.35 * loud)
    second = base + 0.16 + 0.05 * wave(4, 10) + 0.05 * loud * spikes(9, 17)
    a = add(a, line(second, 0.030, 0.62))
    d = r - base[IDX]
    for _k in range(3):  # threads between the two lines and beyond, thick and few like tufts of hair
        comb = curl(threads(7, 15), 0.20)
        reach = (0.20 + 0.15 * spikes(5, 12, 1.0))[IDX]
        a = add(a, 0.95 * comb * loud[IDX] ** 1.2 * np.exp(-power(d / reach, 5)) * (d > 0))
    haze = 0.17 * np.exp(-power(d / 0.20, 2)) * (0.4 + 0.6 * loud[IDX]) * (d > 0)
    inner = 0.42 * loud[IDX] ** 1.3 * spikes(12, 24)[IDX] * np.exp(-power(-d / 0.20, 2)) * (d <= 0)  # and some that hang inwards
    return add(add(a, haze), inner)


def torn(_):
    loud = side(1.4)
    base = LINE + 0.030 * wave(5, 12)
    jag = spikes(9, 19, 1.5)
    edge = base + (0.04 + 0.22 * loud) * jag * (0.35 + 0.65 * loud)
    a = line(edge, 0.030, 0.82)
    d = r - edge[IDX]
    for _k in range(3):  # the tips go on as soft threads
        comb = curl(threads(6, 13), 0.17)
        a = add(a, 0.88 * comb * loud[IDX] ** 1.3 * np.exp(-power((r - base[IDX]) / 0.31, 4)) * np.clip((r - base[IDX]) / 0.10, 0, 1))
    glow = 0.32 * np.where(d > 0, np.exp(-power(d / 0.13, 1.4)), np.exp(np.minimum(d, 0) / 0.026))
    return add(a, glow)


sheet = np.zeros((CELL * 4, CELL * 4), np.float32)
for row, make in enumerate((calm, dissolved, burst, torn)):
    for col in range(4):
        a = np.clip(make(col), 0, 1) * np.clip((1.0 - r) / 0.10, 0, 1) * np.clip((r - 0.30) / 0.12, 0, 1)  # nothing at the border of the cell or in the middle
        a = a.reshape(CELL, OVER, CELL, OVER).mean((1, 3))
        sheet[row * CELL:(row + 1) * CELL, col * CELL:(col + 1) * CELL] = a
img = np.full((CELL * 4, CELL * 4, 4), 255, np.uint8)
img[..., 3] = np.round(sheet * 255)
to = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "INSTALL_DEVELOPMENT", "scripts", "ZED_Images", "card_ring.png")
Image.fromarray(img).save(to, optimize=True)
print(os.path.normpath(to), os.path.getsize(to), "bytes")
