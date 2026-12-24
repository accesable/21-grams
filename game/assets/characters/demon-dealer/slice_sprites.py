#!/usr/bin/env python3
"""Slice the 4 Demon Dealer stage portraits from the concept sheet into
Godot-ready, brooch-aligned transparent PNGs on one shared canvas.

Usage:
    python3 slice_sprites.py [SOURCE_JPG] [OUT_DIR]

Defaults: the bundled concept sheet path and this script's own folder.
Requires: pillow, numpy, scipy.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = Path(__file__).resolve().parent
DEFAULT_SRC = ("/cursor/stores/user/grok-bot/agents/b52dfa6c-d382-423d-9ed0-7d66233f70a8/"
               "assets/28ff388cc8522f1ebf59a51d32ff02b80ae247b927e876829369df9244e5baf6.jpg")

# ---- tunables ----------------------------------------------------------------
BG = np.array([18.7, 19.7, 22.1])   # solid charcoal background colour (measured)
FG_DIST = 6.0        # colour distance from BG above which a pixel is "not background"
CLOSE_ITER = 1       # close 1px gaps in dark ink outlines before flood fill
TOP_ROW_BOTTOM = 451 # everything at/below this y belongs to the bottom hand-pose row
# Bottom-row cyan wisp rising into the gap left of Stage 4 (x, y ranges, source px)
WISP_BOX = (944, 428, 992, 451)
# Bottom fade of the busts (source y): alpha ramps 1 -> 0 across this range
FADE_START, FADE_END = 432, 450

CANVAS = 512
ANCHOR = (256, 300)  # where the ruby brooch centre lands on every output canvas

STAGES = [
    # name, seed point inside the portrait (x, y), brooch centre (x, y) in source px
    ("stage1_masked_neutral",    (170, 300), (158.0, 272.5)),
    ("stage2_cold_disgust",      (470, 300), (462.0, 275.0)),
    ("stage3_monstrous_yandere", (790, 320), (779.0, 284.0)),
    ("stage4_unmasked_human",    (1100, 300), (1094.0, 281.0)),
]
# Detached comic spark fragments are attached to the nearest stage whose bbox
# (expanded by this margin) contains them.
SPARK_MARGIN = 12


def build_foreground(rgb):
    d = np.sqrt(((rgb - BG) ** 2).sum(2))
    fg = ndimage.binary_closing(d > FG_DIST, iterations=CLOSE_ITER)
    lab, _ = ndimage.label(~fg)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    outside = np.isin(lab, list(border))
    return ~outside, d


def main():
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(DEFAULT_SRC)
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else HERE
    out.mkdir(parents=True, exist_ok=True)

    rgb = np.asarray(Image.open(src).convert("RGB")).astype(np.float64)
    H, W = rgb.shape[:2]
    inside, dist = build_foreground(rgb)

    # Exclude the bottom hand-pose row and the stray bottom-row wisp.
    inside[TOP_ROW_BOTTOM:, :] = False
    x0, y0, x1, y1 = WISP_BOX
    inside[y0:y1, x0:x1] = False

    lab, n = ndimage.label(inside, structure=np.ones((3, 3)))
    objs = ndimage.find_objects(lab)
    stage_ids = [lab[sy, sx] for _, (sx, sy), _ in STAGES]
    masks = {sid: (lab == sid) for sid in stage_ids}

    # Attach small detached fragments (comic sparks) to the nearest stage.
    sizes = ndimage.sum(inside, lab, range(1, n + 1))
    for cid in range(1, n + 1):
        if cid in stage_ids or sizes[cid - 1] < 3:
            continue
        ob = objs[cid - 1]
        cy = (ob[0].start + ob[0].stop) / 2
        cx = (ob[1].start + ob[1].stop) / 2
        best, best_d = None, 1e9
        for sid in stage_ids:
            so = objs[sid - 1]
            if (so[0].start - SPARK_MARGIN <= cy <= so[0].stop + SPARK_MARGIN and
                    so[1].start - SPARK_MARGIN <= cx <= so[1].stop + SPARK_MARGIN):
                dd = ndimage.distance_transform_edt(~masks[sid])[int(cy), int(cx)]
                if dd < best_d:
                    best, best_d = sid, dd
        if best is not None and best_d <= SPARK_MARGIN * 2:
            masks[best] |= (lab == cid)

    # Alpha: opaque core; anti-aliased rim from colour distance; soft cyan glow
    # kept as partial alpha; bottom bust fade.
    yy = np.arange(H)[:, None] * np.ones((1, W))
    fade = np.clip((FADE_END - yy) / (FADE_END - FADE_START), 0, 1)
    # smoothstep the fade
    fade = fade * fade * (3 - 2 * fade)

    results = []
    for (name, _, (bx, by)), sid in zip(STAGES, stage_ids):
        m = masks[sid]
        core = ndimage.binary_erosion(m, iterations=2)
        rim = m & ~core
        alpha = np.zeros((H, W))
        alpha[core] = 1.0
        # rim alpha: how far the pixel is from the background colour
        rim_a = np.clip((dist - 3.0) / 22.0, 0, 1)
        alpha[rim] = np.maximum(rim_a[rim], 0.0)
        # keep dark ink outline pixels on the rim opaque if they are enclosed by the mask
        alpha[~m] = 0
        alpha *= fade

        # Colour decontamination on partial-alpha pixels: remove background bleed.
        a3 = alpha[..., None]
        col = rgb.copy()
        part = (alpha > 0.02) & (alpha < 0.98)
        safe = np.maximum(a3, 0.25)
        decon = (rgb - (1 - a3) * BG) / safe
        col[part] = np.clip(decon[part], 0, 255)

        col[alpha <= 0.0] = 0
        rgba = np.dstack([col, alpha * 255]).round().astype(np.uint8)
        sprite = Image.fromarray(rgba, "RGBA")

        canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        ox = int(round(ANCHOR[0] - bx))
        oy = int(round(ANCHOR[1] - by))
        canvas.paste(sprite, (ox, oy))
        canvas.save(out / f"{name}.png")
        ys, xs = np.nonzero(np.asarray(canvas)[..., 3] > 8)
        results.append(dict(name=name, offset=(ox, oy),
                            bbox=(int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max()))))
        print(name, "paste offset", (ox, oy), "content bbox", results[-1]["bbox"])

    make_preview(out)


def checker(w, h, cell=16, c1=150, c2=110):
    yy, xx = np.mgrid[0:h, 0:w]
    m = ((xx // cell) + (yy // cell)) % 2 == 0
    img = np.where(m[..., None], c1, c2).astype(np.uint8).repeat(3, 2)
    return Image.fromarray(img, "RGB")


EYE_LINE_Y = 156  # canvas y of the eye line (guide only)


def make_preview(out):
    """4 sprites side-by-side on a mid-gray checkerboard, with guide lines
    through the brooch anchor (red) and the eyes (cyan)."""
    names = [s[0] for s in STAGES]
    pad, label_h = 12, 28
    Wp = pad + len(names) * (CANVAS + pad)
    Hp = CANVAS + 2 * pad + label_h
    prev = checker(Wp, Hp)
    d = ImageDraw.Draw(prev)
    for i, nm in enumerate(names):
        sp = Image.open(out / f"{nm}.png").convert("RGBA")
        x = pad + i * (CANVAS + pad)
        prev.paste(sp, (x, pad), sp)
        d.text((x + 8, CANVAS + pad + 8), nm, fill=(20, 20, 20))
    ay = pad + ANCHOR[1]
    ey = pad + EYE_LINE_Y
    d.line([(0, ay), (Wp, ay)], fill=(230, 30, 30), width=1)
    d.line([(0, ey), (Wp, ey)], fill=(0, 200, 230), width=1)
    for i in range(len(names)):
        ax = pad + i * (CANVAS + pad) + ANCHOR[0]
        d.line([(ax, ay - 10), (ax, ay + 10)], fill=(230, 30, 30), width=1)
    d.text((4, ay + 3), "brooch", fill=(230, 30, 30))
    d.text((4, ey - 12), "eyes", fill=(0, 160, 200))
    prev.save(out / "preview_checkerboard.png")


if __name__ == "__main__":
    main()
