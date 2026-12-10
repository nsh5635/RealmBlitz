"""One colour-grading LUT that pulls every colour toward the official cartoon palette
(art/palette/eldoria_cartoon.hex) while keeping lightness, so shading and pixel detail survive."""
import numpy as np
from skimage.color import rgb2lab, lab2rgb
PAL_HEX = [l.strip() for l in open("/home/claude/realmblitz/art/palette/eldoria_cartoon.hex") if l.strip()]
PAL = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in PAL_HEX], float) / 255
PAL_LAB = rgb2lab(PAL[None])[0]
N = 33

NAVY = rgb2lab(np.array([[[0x24/255, 0x39/255, 0x7a/255]]]))[0, 0]
GOLD = rgb2lab(np.array([[[0xff/255, 0xd4/255, 0x5a/255]]]))[0, 0]

def harmonize_lab(lab, pull=0.75, lpull=0.15):
    """lab (...,3) → harmonized lab. Nearest palette colour chosen mostly by hue/chroma."""
    flat = lab.reshape(-1, 3)
    w = np.array([0.45, 1.0, 1.0])
    d = (((flat[:, None, :] - PAL_LAB[None]) * w) ** 2).sum(-1)
    near = PAL_LAB[np.argmin(d, 1)]
    chroma = np.hypot(flat[:, 1], flat[:, 2])
    # near-grey colours keep their neutrality (only a light touch), saturated ones are pulled harder
    k = pull * np.clip(chroma / 25.0, 0.25, 1.0)
    out = flat.copy()
    out[:, 1:] = flat[:, 1:] * (1 - k[:, None]) + near[:, 1:] * k[:, None]
    out[:, 0] = flat[:, 0] * (1 - lpull) + near[:, 0] * lpull
    # shared light: shadows lean toward the brand navy, highlights toward warm gold (one "world light")
    L = out[:, 0:1] / 100
    sh = np.clip(1 - L * 1.6, 0, 1) ** 1.5 * 0.22
    hi = np.clip((L - 0.55) / 0.45, 0, 1) ** 2 * 0.12
    out[:, 1:] = out[:, 1:] * (1 - sh - hi) + NAVY[1:] * sh + GOLD[1:] * hi
    # even out saturation: tame neon colours, keep the cartoon vivid
    c = np.hypot(out[:, 1], out[:, 2]); cap = 72.0
    f = np.where(c > cap, cap / np.maximum(c, 1e-6) + (1 - cap / np.maximum(c, 1e-6)) * 0.35, 1.0)
    out[:, 1:] *= f[:, None]
    return out.reshape(lab.shape)

def build():
    g = np.linspace(0, 1, N)
    b, gg, r = np.meshgrid(g, g, g, indexing="ij")   # PIL / .cube order: r fastest
    rgb = np.stack([r, gg, b], -1).reshape(-1, 3)
    lab = rgb2lab(rgb[None])[0]
    out = lab2rgb(harmonize_lab(lab)[None])[0].clip(0, 1)
    return out   # (N^3, 3), r fastest

if __name__ == "__main__":
    t = build()
    np.save("lut.npy", t)
    with open("byeol_cartoon.cube", "w") as f:
        f.write('TITLE "Eldoria cartoon palette harmonize"\nLUT_3D_SIZE 33\n')
        for c in t: f.write(f"{c[0]:.6f} {c[1]:.6f} {c[2]:.6f}\n")
    print("ok", t.shape)
