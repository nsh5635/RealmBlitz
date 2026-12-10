"""② demo: one cartoon illustration cut into parts (head, sword arm, shield arm, legs) and animated
by rotating each part around its joint — what Godot Skeleton2D/Polygon2D cut-out animation does in the game."""
import math
import numpy as np, cv2
from PIL import Image, ImageDraw

SRC = Image.open("/home/claude/cut/illust.png").convert("RGB")   # 512x512
W, H = SRC.size
rgb = np.asarray(SRC).copy()

# background → transparent (flood fill near-white from the border)
white = (rgb.min(-1) > 232).astype(np.uint8)
ff = white.copy(); mask = np.zeros((H + 2, W + 2), np.uint8)
for sx, sy in ((0, 0), (W - 1, 0), (0, H - 1), (W - 1, H - 1)):
    cv2.floodFill(ff, mask, (sx, sy), 2)
alpha = np.where(ff == 2, 0, 255).astype(np.uint8)
alpha = cv2.erode(alpha, np.ones((2, 2), np.uint8))
RGBA = np.dstack([rgb, alpha])

PARTS = {   # polygon (512 coords), pivot, draw layer
    "leg_b":  ([(178, 398), (262, 398), (266, 494), (172, 494)], (220, 402), 0),
    "leg_f":  ([(282, 398), (372, 398), (376, 494), (280, 494)], (318, 402), 0),
    "head":   ([(158, 28), (382, 28), (384, 226), (340, 238), (250, 240), (188, 226), (158, 190)], (292, 240), 2),
    "shield": ([(338, 248), (378, 246), (448, 266), (448, 428), (392, 430), (348, 404), (336, 330)], (352, 268), 3),
    "sword":  ([(14, 56), (116, 52), (166, 262), (208, 286), (204, 352), (184, 408), (138, 404), (114, 364), (86, 332), (84, 310)], (192, 290), 4),
}


def poly_mask(poly):
    m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).polygon(poly, fill=255); return np.asarray(m)


part_img = {}
hole_inpaint = np.zeros((H, W), np.uint8); hole_clear = np.zeros((H, W), np.uint8)
for k, (poly, piv, layer) in PARTS.items():
    m = poly_mask(poly)
    a = np.minimum(RGBA[..., 3], m)
    part_img[k] = Image.fromarray(np.dstack([rgb, a]))
    if k.startswith("leg"):
        hole_clear |= (m > 0).astype(np.uint8)
    else:
        hole_inpaint |= (m > 0).astype(np.uint8)

# base: arm/head holes painted in from surroundings (so a moved part never leaves a white gap),
# leg holes left transparent (legs are drawn behind the body)
base_rgb = cv2.inpaint(rgb, (hole_inpaint * 255).astype(np.uint8), 7, cv2.INPAINT_TELEA)
base_a = RGBA[..., 3].copy()
# a hole is filled only where the body would continue underneath (close to what is left of the body),
# so the sword blade's old place over the background becomes empty, not a smear
rest = np.where(hole_inpaint > 0, 0, RGBA[..., 3])
near = cv2.dilate(rest, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (31, 31))) > 0
base_a = np.where(hole_inpaint > 0, np.where(near & (RGBA[..., 3] > 0), 255, 0), base_a).astype(np.uint8)
base_a = np.where(hole_clear > 0, 0, base_a)
BASE = Image.fromarray(np.dstack([base_rgb, base_a]).astype(np.uint8))


def place(img, piv, deg, dx=0, dy=0):
    # PIL rotates counter-clockwise for positive angles; we use clockwise-positive degrees
    r = img.rotate(-deg, resample=Image.BICUBIC, center=piv)
    if dx or dy:
        c = Image.new("RGBA", img.size, (0, 0, 0, 0)); c.alpha_composite(r, (int(dx), int(dy))); r = c
    return r


def pose(walk_t=None, atk_t=None):
    A = {k: 0.0 for k in PARTS}; bob = 0; lean = 0
    if walk_t is not None:
        s = math.sin(walk_t * 2 * math.pi)
        A["leg_b"] = s * 16; A["leg_f"] = -s * 16; A["sword"] = -s * 6; A["shield"] = s * 5; A["head"] = s * 2.5
        bob = -abs(math.cos(walk_t * 2 * math.pi)) * 5
    if atk_t is not None:
        t = atk_t
        if t < 0.35: a = -28 * (t / 0.35)
        elif t < 0.55: a = -28 + 128 * ((t - 0.35) / 0.2)
        else: a = 100 * (1 - (t - 0.55) / 0.45)
        A["sword"] = a; A["shield"] = -6 if 0.35 < t < 0.7 else 0; A["head"] = 4 if 0.35 < t < 0.6 else -2 * (t < 0.35)
        lean = 7 if 0.35 < t < 0.7 else 0
        A["leg_b"] = 6; A["leg_f"] = -8
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for k in ("leg_b", "leg_f"):
        out.alpha_composite(place(part_img[k], PARTS[k][1], A[k], lean * 0.3, 0))
    out.alpha_composite(place(BASE, (W // 2, 400), 0, lean, bob))
    for k in ("head", "shield", "sword"):
        out.alpha_composite(place(part_img[k], PARTS[k][1], A[k], lean, bob))
    return out


if __name__ == "__main__":
    import os
    os.makedirs("/home/claude/cut/fr", exist_ok=True)
    for i in range(8):
        pose(walk_t=i / 8).save(f"/home/claude/cut/fr/walk_{i}.png")
        pose(atk_t=i / 8).save(f"/home/claude/cut/fr/attack_{i}.png")
    sheet = Image.new("RGBA", (256 * 8, 512), (200, 220, 240, 255))
    for i in range(8):
        sheet.alpha_composite(Image.open(f"/home/claude/cut/fr/walk_{i}.png").resize((256, 256)), (i * 256, 0))
        sheet.alpha_composite(Image.open(f"/home/claude/cut/fr/attack_{i}.png").resize((256, 256)), (i * 256, 256))
    sheet.save("/tmp/cut_peek.png")
