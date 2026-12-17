#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Render the artwork of the Console Select boot theme.

Writes the Plymouth images (ribbon layers, glow, vignette, glitter, password
field, bullet, busy dots, glyphs of the bundled Outfit font) into
plymouth/console-select/, refreshes the glyph table inside
console-select.script, and renders the Limine wallpaper (one still of the
same scene, darker so the boot menu stays readable) into limine/.

Needs Python 3 with numpy and Pillow. Run from anywhere:

    plymouth/render.py
"""
import math
import os
import re

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
THEME = os.path.join(HERE, "console-select")
LIMINE = os.path.join(REPO, "limine")
FONT = os.path.join(REPO, "console-select", "fonts", "Outfit-300.ttf")

# Reference canvas: the art is drawn for 2560x1440 and scaled per screen.
W, H = 2560, 1440
# The ribbon layers cover this band of the screen (fractions of the height).
BAND_TOP, BAND_H = 0.30, 0.56

# Backdrop colours (the gradient itself is drawn by Plymouth, these match the
# values in console-select.script). Top is darker, like the PS3 style.
BASE = np.array([0.140, 0.290, 0.640])
TOP = BASE * 0.34
BOTTOM = BASE * 0.95

# Each ribbon layer holds a few crests. A crest is a sum of sines whose
# wavelengths divide the layer width, so a layer tiles seamlessly as it
# scrolls. Values are fractions of the screen height.
#   centre, [(amplitude, cycles per width, phase)...], line strength, veil strength
# The first two crests of a layer are the edges of a translucent ribbon
# (SHEETS gives its strength per layer).
LAYERS = [
    [  # slow, broad
        (0.560, [(0.075, 1, 0.0), (0.030, 2, 1.3), (0.010, 5, 2.1)], 0.60, 0.060),
        (0.590, [(0.068, 1, 0.45), (0.034, 2, 2.2), (0.012, 4, 0.4)], 0.28, 0.035),
    ],
    [  # a second ribbon, drifting slower
        (0.548, [(0.062, 1, 2.2), (0.036, 2, 0.4), (0.012, 3, 1.0)], 0.42, 0.045),
        (0.592, [(0.058, 1, 2.9), (0.030, 3, 1.8), (0.010, 5, 2.9)], 0.20, 0.030),
    ],
    [  # quick, faint threads
        (0.575, [(0.080, 2, 4.0), (0.025, 3, 0.7), (0.008, 7, 1.1)], 0.30, 0.025),
        (0.530, [(0.050, 1, 5.1), (0.030, 2, 3.3), (0.010, 6, 0.2)], 0.16, 0.0),
    ],
]
SHEETS = [0.18, 0.13, 0.0]


def crest(x01, centre, waves):
    """Crest height (fraction of screen height) at x01 in [0, 1) of the layer."""
    y = centre
    for amp, cyc, ph in waves:
        y = y + amp * np.sin(2 * math.pi * cyc * x01 + ph)
    return y


def ribbon_layer(crests, sheet=0.0, width=W, height=H):
    """RGBA image of one scrolling layer: thin light lines with a haze below."""
    band_px = int(round(BAND_H * height))
    top_px = BAND_TOP * height
    x01 = (np.arange(width) + 0.5) / width
    yy = (np.arange(band_px)[:, None] + 0.5 + top_px) / height      # screen fraction
    alpha = np.zeros((band_px, width))
    if sheet > 0 and len(crests) >= 2:
        a = crest(x01, crests[0][0], crests[0][1])[None, :]
        b = crest(x01, crests[1][0], crests[1][1])[None, :]
        lo, hi = np.minimum(a, b), np.maximum(a, b)
        gap = np.maximum(hi - lo, 1e-4)
        inside = np.clip((yy - lo) / gap, 0, 1) * np.clip((hi - yy) / gap, 0, 1) * 4
        inside = np.where((yy > lo) & (yy < hi), inside, 0.0)
        # the surface is brighter along its edges and where it is narrow (a fold)
        edge_glow = 1 - inside
        fold = np.clip(0.035 / gap, 0.7, 1.6)
        alpha += sheet * np.where((yy > lo) & (yy < hi), 0.45 + 0.55 * edge_glow, 0.0) * fold
    for centre, waves, line_k, veil_k in crests:
        c = crest(x01, centre, waves)[None, :]
        d = yy - c                                                   # >0 below the crest
        d_px = d * height
        core = np.exp(-(d_px / 1.1) ** 2)                            # ~2 px line
        halo = np.exp(-(d_px / 6.0) ** 2) * 0.25
        veil = np.where(d > 0, np.exp(-d * 9.0), np.exp(d * 70.0))
        alpha += line_k * (core + halo) + veil_k * veil
    # Fade the layer out towards the edges of its band so nothing is clipped.
    edge = np.clip(np.minimum(yy - BAND_TOP, BAND_TOP + BAND_H - yy) / 0.06, 0, 1)
    alpha *= edge * edge * (3 - 2 * edge)
    alpha = np.clip(alpha, 0, 1)
    rgba = np.zeros((band_px, width, 4), np.uint8)
    rgba[..., :3] = 255
    rgba[..., 3] = np.round(alpha * 255).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def glow_image():
    """Soft light behind the ribbons; tiny, Plymouth scales it to the screen."""
    h = 180
    y = (np.arange(h) + 0.5) / h
    a = 0.34 * np.exp(-((y - 0.58) * 3.2) ** 2)
    rgba = np.zeros((h, 8, 4), np.uint8)
    rgba[..., :3] = np.array([150, 190, 255], np.uint8)
    rgba[..., 3] = np.round(a * 255).astype(np.uint8)[:, None]
    return Image.fromarray(rgba, "RGBA")


def vignette_image():
    w, h = 320, 180
    x = (np.arange(w) + 0.5) / w - 0.5
    y = (np.arange(h) + 0.5) / h - 0.5
    r = np.sqrt((x[None, :] * 1.0) ** 2 + (y[:, None] * 1.25) ** 2)
    a = np.clip((r - 0.32) / 0.45, 0, 1) ** 1.6 * 0.55
    rgba = np.zeros((h, w, 4), np.uint8)
    rgba[..., 3] = np.round(a * 255).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def dot_image(size, sigma, peak=1.0):
    c = (size - 1) / 2
    y, x = np.mgrid[0:size, 0:size]
    r = np.sqrt((x - c) ** 2 + (y - c) ** 2)
    a = np.clip(peak * np.exp(-(r / sigma) ** 2) + 0.9 * np.exp(-(r / (sigma * 0.35)) ** 2), 0, 1)
    rgba = np.zeros((size, size, 4), np.uint8)
    rgba[..., :3] = 255
    rgba[..., 3] = np.round(a * 255).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def supersampled(size, draw_fn, ss=4):
    big = Image.new("RGBA", (size[0] * ss, size[1] * ss), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(big), ss)
    return big.resize(size, Image.LANCZOS)


# The interface follows the login screen: u = 0.68 * height / 1080 at 1440p.
U = 0.68 * H / 1080


def field_images():
    w, h, r = int(520 * U), int(66 * U), 6 * U

    def make(border_alpha, border_w):
        def draw(d, s):
            d.rounded_rectangle([0, 0, w * s - 1, h * s - 1], radius=r * s,
                                fill=(0, 0, 0, 0x38), outline=(255, 255, 255, border_alpha),
                                width=int(round(border_w * s)))
        return supersampled((w, h), draw)

    return make(0xFF, 2 * U), make(0xB0, 2 * U)


def bullet_image():
    s = int(round(14 * U))
    return supersampled((s, s), lambda d, k: d.ellipse([0, 0, s * k - 1, s * k - 1], fill=(255, 255, 255, 255)))


def busy_image():
    s = int(round(10 * U))
    return supersampled((s, s), lambda d, k: d.ellipse([0, 0, s * k - 1, s * k - 1], fill=(255, 255, 255, 255)))


# Characters the glyph atlas covers: printable ASCII plus the Latin-1 letters
# a translated passphrase prompt is most likely to use.
CHARS = [chr(c) for c in range(32, 127)] + list("ÀÁÂÄÅÆÇÈÉÊËÌÍÎÏÑÒÓÔÖØÙÚÛÜßàáâäåæçèéêëìíîïñòóôöøùúûüÿ…")
GLYPH_PX = int(round(22 * U))


def glyphs():
    """One white PNG per character, all the same height, plus the advances."""
    font = ImageFont.truetype(FONT, GLYPH_PX)
    asc, desc = font.getmetrics()
    height = asc + desc + 4
    out = []
    for ch in CHARS:
        adv = font.getlength(ch)
        w = max(1, int(math.ceil(adv)) + 4)
        im = Image.new("L", (w, height), 0)
        ImageDraw.Draw(im).text((2, 2), ch, font=font, fill=255)
        rgba = Image.merge("RGBA", (Image.new("L", im.size, 255),) * 3 + (im,))
        out.append((ch, rgba, adv))
    return out, height


def script_string(ch):
    if ch in ('"', "\\"):
        return '"\\' + ch + '"'
    return '"' + ch + '"'


def write_glyph_table(entries, height):
    lines = ["# --- glyph table (generated by render.py; do not edit) ---",
             "glyph_height = %d;" % height]
    for i, (ch, _img, adv) in enumerate(entries):
        lines.append('glyph_file[%s] = "glyphs/g%03d.png"; glyph_adv[%s] = %.2f;'
                     % (script_string(ch), i, script_string(ch), adv))
    lines.append("# --- end of glyph table ---")
    block = "\n".join(lines)
    path = os.path.join(THEME, "console-select.script")
    with open(path, encoding="utf-8") as f:
        text = f.read()
    text = re.sub(r"# --- glyph table.*?# --- end of glyph table ---", lambda m: block, text, flags=re.S)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def still(width, height, scroll=(0.0, 0.0, 0.0), dim=1.0):
    """A full frame of the scene as numpy RGB floats (for previews and Limine)."""
    y = ((np.arange(height) + 0.5) / height)[:, None, None]
    img = TOP[None, None, :] * (1 - y) + BOTTOM[None, None, :] * y
    img = np.broadcast_to(img, (height, width, 3)).copy()

    def over(layer, x0, y0, w, h):
        a = np.asarray(layer.resize((w, h), Image.BILINEAR), np.float64) / 255.0
        region = img[y0:y0 + h, x0:x0 + w]
        region[:] = region * (1 - a[..., 3:4]) + a[..., :3] * a[..., 3:4]

    over(glow_image(), 0, 0, width, height)
    band_y = int(round(BAND_TOP * height))
    band_h = int(round(BAND_H * height))
    for crests, sheet, s in zip(LAYERS, SHEETS, scroll):
        layer = ribbon_layer(crests, sheet, width, height)
        shift = int(round(s * width)) % width
        layer = Image.fromarray(np.roll(np.asarray(layer), -shift, axis=1), "RGBA")
        over(layer, 0, band_y, width, min(band_h, height - band_y))
    over(vignette_image(), 0, 0, width, height)
    return img * dim


def to_image(rgb):
    noise = (np.random.default_rng(7).random(rgb.shape[:2])[..., None] - 0.5) / 255.0
    return Image.fromarray(np.clip(np.round((rgb + noise) * 255), 0, 255).astype(np.uint8), "RGB")


def main():
    os.makedirs(THEME, exist_ok=True)
    os.makedirs(LIMINE, exist_ok=True)
    for i, crests in enumerate(LAYERS):
        ribbon_layer(crests, SHEETS[i]).save(os.path.join(THEME, "ribbon-%d.png" % i), optimize=True)
    glow_image().save(os.path.join(THEME, "glow.png"))
    vignette_image().save(os.path.join(THEME, "vignette.png"))
    dot_image(23, 4.5, 0.7).save(os.path.join(THEME, "glitter.png"))
    focused, idle = field_images()
    focused.save(os.path.join(THEME, "field.png"))
    idle.save(os.path.join(THEME, "field-idle.png"))
    bullet_image().save(os.path.join(THEME, "bullet.png"))
    busy_image().save(os.path.join(THEME, "busy.png"))

    entries, height = glyphs()
    gdir = os.path.join(THEME, "glyphs")
    os.makedirs(gdir, exist_ok=True)
    for old in os.listdir(gdir):
        if old.endswith(".png"):
            os.remove(os.path.join(gdir, old))
    for i, (_ch, img, _adv) in enumerate(entries):
        img.save(os.path.join(gdir, "g%03d.png" % i), optimize=True)
    write_glyph_table(entries, height)

    # Limine draws its menu over the wallpaper: a dimmed still of the scene.
    frame = still(W, H, scroll=(0.12, 0.47, 0.81), dim=0.82)
    to_image(frame).save(os.path.join(LIMINE, "wallpaper.png"), optimize=True)


if __name__ == "__main__":
    main()
