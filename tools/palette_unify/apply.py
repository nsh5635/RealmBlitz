import numpy as np
from PIL import Image, ImageFilter
T = np.load("/home/claude/unify/lut.npy")
LUT = ImageFilter.Color3DLUT(33, [tuple(c) for c in T], channels=3)
def grade(im):
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA"); a = im.getchannel("A")
        out = im.convert("RGB").filter(LUT).convert("RGBA"); out.putalpha(a); return out
    return im.convert("RGB").filter(LUT)
