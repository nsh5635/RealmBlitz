# 카드용 낡은 양피지 판 텍스처 생성 (v0.37.1) — 얼룩 · 결 · 섬유 · 가장자리 그을림 · 둥근 모서리 알파
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import sys, os
S = 3  # 카드 논리 크기의 3배
rng = np.random.default_rng(7)

def blur_noise(h, w, scale):
    sm = rng.random((max(2, h // scale), max(2, w // scale)))
    im = Image.fromarray((sm * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    im = im.filter(ImageFilter.GaussianBlur(scale * 0.35))
    a = np.asarray(im).astype(np.float32) / 255
    return (a - a.min()) / max(1e-6, a.max() - a.min())

def panel(w, h, radius, seed):
    global rng
    rng = np.random.default_rng(seed)
    W, H, R = w * S, h * S, radius * S
    base = np.array([0.93, 0.86, 0.71])
    stain = np.array([0.70, 0.54, 0.33])
    n1 = blur_noise(H, W, 40)
    n2 = blur_noise(H, W, 12)
    grain = rng.random((H, W)) * 0.06
    t = np.clip(n1 * 0.55 + n2 * 0.25, 0, 1)
    t = t ** 2.2
    img = base[None, None, :] * (1 - t[..., None] * 0.55) + stain[None, None, :] * (t[..., None] * 0.55)
    img = img * (1 - grain[..., None])
    # 가장자리 그을림
    yy, xx = np.mgrid[0:H, 0:W]
    d = np.minimum(np.minimum(xx, W - 1 - xx), np.minimum(yy, H - 1 - yy)).astype(np.float32)
    edge = np.clip(1 - d / (min(W, H) * 0.22), 0, 1) ** 1.6
    edge *= (0.6 + 0.4 * blur_noise(H, W, 18))
    burn = np.array([0.48, 0.33, 0.18])
    img = img * (1 - edge[..., None] * 0.55) + burn[None, None, :] * edge[..., None] * 0.55
    out = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8), "RGB")
    dr = ImageDraw.Draw(out, "RGBA")
    # 섬유 결 (짧은 가는 선)
    for _ in range(int(W * H / 900)):
        x, y = rng.random() * W, rng.random() * H
        ang = rng.normal(0, 0.35)
        L = rng.random() * 10 * S + 3
        c = int(110 + rng.random() * 60)
        dr.line([x, y, x + np.cos(ang) * L, y + np.sin(ang) * L], fill=(c, int(c * 0.8), int(c * 0.55), int(25 + rng.random() * 30)), width=1)
    # 얼룩 점 (foxing)
    spots = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spots)
    for _ in range(int(W * H / 40000) + 1):
        x, y = rng.random() * W, rng.random() * H
        r = rng.random() * 2.5 * S + 2
        sd.ellipse([x - r, y - r, x + r, y + r], fill=(130, 85, 45, int(25 + rng.random() * 30)))
    spots = spots.filter(ImageFilter.GaussianBlur(S * 1.2))
    out = out.filter(ImageFilter.GaussianBlur(0.5)).convert("RGBA")
    out = Image.alpha_composite(out, spots).convert("RGB")
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, W - 1, H - 1], R, fill=255)
    out.putalpha(mask)
    return out

dst = sys.argv[1]
os.makedirs(dst, exist_ok=True)
# 카드 230x321 기준 판들
panel(206, 30, 15, 1).save(f"{dst}/parch_name.png")
panel(198, 128, 0, 2).save(f"{dst}/parch_art.png")
panel(206, 24, 12, 3).save(f"{dst}/parch_type.png")
panel(198, 94, 0, 4).save(f"{dst}/parch_desc.png")
panel(58, 24, 6, 5).save(f"{dst}/parch_pt.png")
print("ok")
