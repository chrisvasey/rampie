# /// script
# dependencies = ["pillow", "numpy"]
# ///
"""Turns skin art on a flat green background into a PNG with a transparent one.

    uv run tools/cutout.py design/shells/knine-shell.png themes/knine/shell.png
"""
import sys
import numpy as np
from PIL import Image, ImageFilter

src, dst = sys.argv[1:3]
rgb = np.asarray(Image.open(src).convert("RGB")).astype(float)
r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
spill = g - np.maximum(r, b)

# Background green is vivid; green details in a skin, such as a status light, are much darker.
near = np.asarray(Image.fromarray(((spill > 150) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(7))) > 0
alpha = np.where(near, 1 - np.clip(spill / 235, 0, 1), 1.0)
alpha[alpha < 0.06] = 0
# Take the green back out of the half-covered edge pixels. The edges are metal, so grey is right.
a = np.maximum(alpha, 0.2)[..., None]
clean = np.clip((rgb - (1 - alpha)[..., None] * np.array([2, 250, 3])) / a, 0, 255)
grey = np.minimum(clean[..., 0], clean[..., 2])[..., None].repeat(3, axis=2)
clean = np.where((near & (alpha < 1))[..., None], grey, rgb)
out = np.dstack([np.where(alpha[..., None] > 0, clean, 0), alpha * 255]).round().astype("uint8")
Image.fromarray(out, "RGBA").save(dst, optimize=True)
print(dst, "transparent", f"{(alpha == 0).mean():.0%}", "soft edge", f"{((alpha > 0) & (alpha < 1)).mean():.2%}")
