"""승인된 정지 그림(art/unify_drafts/<id>.png)에서 걷기·공격 동작 안내 그림을 만든다.
칸마다 몸을 조금씩 기울이고 다리 부분을 비틀어 ComfyUI img2img 의 밑그림으로 쓴다."""
import sys, math
from PIL import Image
import numpy as np
CELL = 384; FOOT = 352; BG = (214, 222, 206)

def load(uid, h=250):
    im = Image.open(f"art/unify_drafts/{uid}.png").convert("RGBA")
    s = h / im.height
    if im.width * s > 260: s = 260 / im.width
    return im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)

def legs(im, phase, amp):
    """아래 28%를 좌우 반쪽씩 앞뒤로 밀어 걸음 흉내"""
    a = np.array(im); h, w = a.shape[:2]; top = int(h * 0.72)
    out = a.copy(); out[top:] = 0
    mid = w // 2
    for half, sgn in ((slice(0, mid), 1), (slice(mid, w), -1)):
        dx = int(round(amp * math.sin(phase) * sgn))
        part = a[top:, half]
        tgt = np.zeros_like(a[top:]); x0 = half.start + dx
        lo, hi = max(0, x0), min(w, x0 + part.shape[1])
        tgt[:, lo:hi] = part[:, lo - x0:hi - x0]
        m = tgt[..., 3] > 0; out[top:][m] = tgt[m]
    return Image.fromarray(out)

def place(cell, im, rot=0, dx=0, dy=0, sx=1.0, sy=1.0):
    if sx != 1 or sy != 1: im = im.resize((round(im.width * sx), round(im.height * sy)), Image.LANCZOS)
    if rot: im = im.rotate(rot, resample=Image.BICUBIC, expand=True, center=(im.width // 2, im.height))
    x = (CELL - im.width) // 2 + dx; y = FOOT - im.height + dy
    cell.alpha_composite(im, (max(0, x), max(0, y)))

def sheet(uid, kind):
    base = load(uid)
    if kind == "run":
        n, cols = 6, 3; frames = []
        for i in range(n):
            ph = i / n * 2 * math.pi
            fr = legs(base, ph, base.width * 0.07)
            frames.append(dict(im=fr, rot=-6, dy=-int(abs(math.sin(ph)) * 10)))
    else:  # attack: 준비(뒤로) → 힘 모으기 → 내려치기(앞으로) → 돌아오기
        n, cols = 4, 2
        frames = [dict(im=base, rot=8, dx=-10), dict(im=base, rot=14, dx=-16, dy=-6),
                  dict(im=base, rot=-16, dx=10, sy=0.96), dict(im=base, rot=-6, dx=6)]
    rows = (n + cols - 1) // cols
    out = Image.new("RGBA", (CELL * cols, CELL * rows), BG + (255,))
    for i, f in enumerate(frames):
        c = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        place(c, f.pop("im"), **f)
        out.alpha_composite(c, ((i % cols) * CELL, (i // cols) * CELL))
    return out.convert("RGB")

if __name__ == "__main__":
    for uid in sys.argv[2:]:
        sheet(uid, sys.argv[1]).save(f"/mnt/user-data/outputs/art_guides/{sys.argv[1]}_{uid}.png")
