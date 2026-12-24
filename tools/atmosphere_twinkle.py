"""How much the sand sparkles while the camera moves.

py tools/atmosphere_twinkle.py <raw folder> [<raw folder> ...]
Reads the consecutive frames tools/atmosphere_applied.tscn saved (raw/<look>.bin
and .txt). The camera is orthographic, so between two frames the ground only
shifts: each frame is moved back by that shift and compared with the one before.
What is left in the fine detail (each pixel minus the 7 x 7 pixels round it) is
twinkle, in screen steps (0-255). dots = bright fine spots per 100 x 100 pixels.
"""
import glob
import os
import sys

import numpy as np


def srgb(c):
    c = np.clip(c, 0.0, 1.0)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(c, 1 / 2.4) - 0.055) * 255.0


def box(a, r):
    k = 2 * r + 1
    p = np.pad(a, r + 1, mode="edge")
    c = p.cumsum(0).cumsum(1)
    return ((c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]) / (k * k))[: a.shape[0], : a.shape[1]]


def shifted(a, dx, dy):
    """a sampled at (x + dx, y + dy), bilinear."""
    h, w = a.shape
    x = np.arange(w) + dx
    y = np.arange(h) + dy
    x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - x0, y - y0
    xi, xj = np.clip(x0, 0, w - 1), np.clip(x0 + 1, 0, w - 1)
    yi, yj = np.clip(y0, 0, h - 1), np.clip(y0 + 1, 0, h - 1)
    top = a[np.ix_(yi, xi)] * (1 - fx) + a[np.ix_(yi, xj)] * fx
    low = a[np.ix_(yj, xi)] * (1 - fx) + a[np.ix_(yj, xj)] * fx
    return top * (1 - fy)[:, None] + low * fy[:, None]


def measure(path):
    with open(path[:-4] + ".txt") as f:
        rows = [line.split() for line in f if line.strip()]
    w, h, _ = (int(v) for v in rows[0])
    at = np.array(rows[1:], dtype=float)
    frames = np.fromfile(path, dtype=np.float32).reshape(len(at), h, w, 3)
    rms, blink, bright = [], [], []
    last = None
    for i, frame in enumerate(frames):
        grey = srgb(frame @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32))
        fine = grey - box(grey, 3)
        peak = (fine > 8) & (fine >= np.maximum.reduce([np.roll(fine, s, a) for s in (1, -1) for a in (0, 1)]))
        bright.append(peak.sum() / (w * h) * 10000)
        if last is not None:
            back = shifted(last, *(at[i - 1, :2] - at[i, :2]))
            change = (fine - back)[16:-16, 16:-16]
            rms.append(np.sqrt((change ** 2).mean()))
            blink.append((np.abs(change) > 8).mean() * 100)
        last = fine
    speed = np.hypot(*(np.diff(at[:, :2], axis=0)).T).mean()
    print("%-40s camera %.1f px/frame   twinkle rms %.2f   pixels blinking %.2f %%   worst frame %.2f %%   dots %.1f (most %.1f)" % (
        os.path.join(os.path.basename(os.path.dirname(os.path.dirname(path))), os.path.basename(path)[:-4]),
        speed, np.mean(rms), np.mean(blink), np.max(blink), np.mean(bright), np.max(bright)))


for folder in sys.argv[1:]:
    for name in sorted(glob.glob(os.path.join(folder, "*.bin"))):
        measure(name)
