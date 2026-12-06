#!/usr/bin/env python3
"""walls-ascii.py <src> <out> <fg> <bg> [cell-size] [supersample]

Turn a picture into a dense, full-colour ASCII-art wallpaper, screen sized (WALL_SIZE=WxH, default 1920x1080).
The picture is cut into tiny character cells. Each cell gets a character
whose ink density matches the brightness there, drawn in that spot's own
colour from the picture, over a darkened copy of it. From normal viewing
distance it reads as the picture; up close it's all letters.

fg is unused now (kept so older callers still work); bg tints the darkest areas."""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps, ImageEnhance

W, H = (int(v) for v in os.environ.get("WALL_SIZE", "1920x1080").split("x"))
# light to dense. No - = or _ : Iosevka joins runs of them into solid lines.
RAMP = " .'`^\",:;Il!i><~+?][}{1)(|/tfjrxnuvczXYUJCLQ0OZmwqpdbkhao*#MW&8%B@$"
FONTS = ["/usr/share/fonts/TTF/IosevkaNerdFont-Bold.ttf",              # Arch's ttf-iosevka-nerd
         "/usr/share/fonts/IosevkaNerdFont/IosevkaNerdFont-Bold.ttf",
         "/usr/share/fonts/IosevkaNerdFont/IosevkaNerdFont-Medium.ttf",
         "/usr/share/fonts/TTF/DejaVuSansMono-Bold.ttf"]


def load_font(size):
    for f in FONTS:
        try:
            return ImageFont.truetype(f, size)
        except OSError:
            continue
    return ImageFont.load_default()


def glyph_atlas(font, cw, ch):
    """Each ramp character as a cw x ch coverage mask (0..1), sorted by how much ink it has."""
    masks = []
    for c in RAMP:
        im = Image.new("L", (cw, ch), 0)
        ImageDraw.Draw(im).text((cw / 2, ch / 2), c, font=font, fill=255, anchor="mm")
        masks.append(np.asarray(im, dtype=np.float32) / 255)
    masks = np.stack(masks)
    order = np.argsort(masks.mean(axis=(1, 2)), kind="stable")
    return masks[order]


def main(src, out, fg, bg, size=5, ss=2):
    global W, H
    OW, OH = W, H
    W, H = W * ss, H * ss
    size = size * ss
    font = load_font(size)
    cw = max(3, round(font.getlength("M")))
    ch = max(5, round(size * 1.05))                 # tight lines: more vertical detail
    cols, rows = W // cw, H // ch

    img = Image.open(src)
    img.seek(0)
    img = ImageOps.fit(img.convert("RGB"), (W, H), Image.LANCZOS)
    img = ImageEnhance.Contrast(img).enhance(1.08)

    cells = np.asarray(img.resize((cols, rows), Image.BOX), dtype=np.float32) / 255   # rows x cols x 3
    lum = cells @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)

    atlas = glyph_atlas(font, cw, ch)
    k = len(atlas) - 1
    idx = np.clip(np.round(lum ** 0.7 * k), 0, k).astype(np.int32)

    # coverage: tile each cell's glyph into a full-size mask
    mask = atlas[idx]                                   # rows x cols x ch x cw
    mask = mask.transpose(0, 2, 1, 3).reshape(rows * ch, cols * cw)

    # underneath: the picture itself, dimmed and pulled a little toward the theme background
    base = np.asarray(img.crop((0, 0, cols * cw, rows * ch)), dtype=np.float32) / 255
    tint = np.array([int(bg[i:i + 2], 16) for i in (1, 3, 5)], dtype=np.float32) / 255
    DIM = 0.45
    # bright areas keep more of the picture underneath: letters can't get brighter than white
    blum = (base @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32))[..., None]
    under = base * (DIM + (1 - DIM) * blum ** 2) + tint * 0.05

    # each letter in its cell's own colour, brightened just enough that letter + dimmed
    # background average back to the original colour (so from a distance it's the picture)
    cov = atlas.mean(axis=(1, 2))[idx][..., None]                  # ink coverage per cell
    gain = (1 - DIM * (1 - cov)) / np.maximum(cov, 0.04)
    ink = np.clip(cells * gain, 0, 1)
    ink = np.maximum(ink, cells)                                     # never darker than the picture
    ink = np.repeat(np.repeat(ink, ch, axis=0), cw, axis=1)

    m = mask[..., None]
    res = under * (1 - m) + ink * m
    canvas = Image.new("RGB", (W, H), bg)
    canvas.paste(Image.fromarray((res * 255).astype(np.uint8)), ((W - cols * cw) // 2, (H - rows * ch) // 2))
    if ss > 1:
        canvas = canvas.resize((OW, OH), Image.LANCZOS)
    canvas.save(out)


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) < 4:
        sys.exit(__doc__)
    main(a[0], a[1], a[2], a[3], int(a[4]) if len(a) > 4 else 5, int(a[5]) if len(a) > 5 else 2)
