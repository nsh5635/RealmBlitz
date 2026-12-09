"""Eldoria Palette Lock: remap every pixel to the game's master palette.

One job only (SOLID-S): colour mapping. Palette lives in a .hex file
(one RRGGBB per line, Lospec format), so art direction can change the
palette without touching code (SOLID-O / D).
"""
import os
import numpy as np
import torch

DEFAULT_PALETTE = r"C:\Users\nsh56\OneDrive\Desktop\RealmBlitz\art\palette\eldoria_master.hex"


def load_hex_palette(path):
    cols = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            s = line.strip().lstrip("#")
            if len(s) >= 6 and not s.startswith(";"):
                try:
                    cols.append([int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16)])
                except ValueError:
                    pass
    if not cols:
        raise ValueError(f"no colours in palette file: {path}")
    return np.array(cols, dtype=np.float32)


def remap(rgb_u8, pal):
    """rgb_u8: (H,W,3) uint8 -> nearest palette colour (weighted RGB, chunked)."""
    w = np.array([0.30, 0.59, 0.11], dtype=np.float32) * 3.0
    flat = rgb_u8.reshape(-1, 3).astype(np.float32)
    uniq, inv = np.unique(flat, axis=0, return_inverse=True)
    idx = np.argmin((((uniq[:, None, :] - pal[None]) ** 2) * w).sum(-1), axis=1)
    return pal[idx][inv.reshape(-1)].reshape(rgb_u8.shape).astype(np.uint8)


class EldoriaPaletteLock:
    @classmethod
    def INPUT_TYPES(cls):
        return {
            "required": {
                "image": ("IMAGE",),
                "palette_file": ("STRING", {"default": DEFAULT_PALETTE}),
            }
        }

    RETURN_TYPES = ("IMAGE",)
    FUNCTION = "run"
    CATEGORY = "eldoria"

    def run(self, image, palette_file):
        if not os.path.isfile(palette_file):
            raise FileNotFoundError(palette_file)
        pal = load_hex_palette(palette_file)
        out = []
        for t in image:
            a = (t[..., :3].clamp(0, 1).cpu().numpy() * 255.0).round().astype(np.uint8)
            out.append(torch.from_numpy(remap(a, pal).astype(np.float32) / 255.0))
        return (torch.stack(out),)
