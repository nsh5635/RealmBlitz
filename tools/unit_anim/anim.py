"""승인된 정지 그림 한 장으로 서기·걷기·공격 프레임을 만든다 (그림을 새로 그리지 않아 모습이 프레임마다 똑같음).
출력: art/unify_drafts/anim/<id>/Blue/{Idle,Run,Attack}.png  — 프레임 192×192, 발 위치 y=156 (u_ 유닛과 같은 규격)"""
import sys, math
from PIL import Image, ImageDraw
import numpy as np
F = 192; FOOT = 156; BODY = 130
RANGED = {"Archer", "Mage", "Special1", "Special2"}
WIDE = {"Horseman": 150, "Special2": 120}   # 몸 높이 대신 쓸 높이 (가로로 긴 유닛)

def load(uid, scale=4):
    im = Image.open(f"art/unify_drafts/{uid}.png").convert("RGBA")
    h = WIDE.get(uid, BODY) * scale
    s = h / im.height
    if im.width * s > (F - 8) * scale: s = (F - 8) * scale / im.width
    return im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)

def leg_shear(im, ph, amp):
    """아래 30%를 부드럽게 비틂: 왼쪽 절반은 앞으로, 오른쪽 절반은 뒤로 (위는 0, 발끝에서 최대)"""
    a = np.array(im); h, w = a.shape[:2]; top = int(h * 0.70)
    out = a.copy(); out[top:] = 0
    for y in range(top, h):
        t = (y - top) / max(1, h - top - 1); t = t * t * (3 - 2 * t)
        for half, sgn in ((slice(0, w // 2), 1), (slice(w // 2, w), -1)):
            dx = int(round(amp * math.sin(ph) * sgn * t))
            row = a[y, half]; x0 = half.start + dx
            lo, hi = max(0, x0), min(w, x0 + row.shape[0])
            seg = row[lo - x0:hi - x0]; m = seg[:, 3] > 0
            out[y, lo:hi][m] = seg[m]
    return Image.fromarray(out)

def frame(im, rot=0, dx=0, dy=0, sx=1.0, sy=1.0, scale=4, fx=None):
    if sx != 1 or sy != 1:
        im = im.resize((round(im.width * sx), round(im.height * sy)), Image.LANCZOS)
    W = F * scale; c = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    if rot:
        big = Image.new("RGBA", (im.width * 2, im.height * 2), (0, 0, 0, 0))
        big.alpha_composite(im, (im.width // 2, im.height - im.height))  # 발 가운데를 회전 중심으로
        big = big.rotate(rot, resample=Image.BICUBIC, center=(im.width, im.height))
        x = W // 2 - im.width + dx * scale; y = FOOT * scale - im.height + dy * scale
        c.alpha_composite(big, (x, y)) if x >= 0 and y >= 0 else c.paste(big, (x, y), big)
    else:
        x = W // 2 - im.width // 2 + dx * scale; y = FOOT * scale - im.height + dy * scale
        c.paste(im, (x, y), im)
    if fx: fx(c, scale)
    return c.resize((F, F), Image.LANCZOS)

def swoosh(strength):
    def fx(c, s):
        d = ImageDraw.Draw(c)
        cx, cy, r = c.width // 2 + 18 * s, (FOOT - 70) * s, 62 * s
        for k in range(6):
            a = int(200 * strength * (1 - k / 6))
            d.arc((cx - r + k * s, cy - r + k * s, cx + r - k * s, cy + r - k * s), -70, 60, fill=(255, 255, 240, a), width=3 * s)
    return fx

def build(uid):
    base = load(uid)
    idle = [frame(base, dy=d, sy=q) for d, q in ((0, 1.0), (0, 0.985), (0, 0.975), (0, 0.985))]
    run = []
    for i in range(6):
        ph = i / 6 * 2 * math.pi
        im = base if uid == "Special2" else leg_shear(base, ph, base.width * 0.06)
        run.append(frame(im, rot=-5 if uid != "Special2" else 0, dy=-int(abs(math.sin(ph)) * 5)))
    if uid in RANGED:   # 쏘기: 당기기(뒤로) → 쏨(앞으로 반동) → 돌아오기
        atk = [frame(base), frame(base, rot=5, dx=-3), frame(base, rot=8, dx=-5, sx=1.02),
               frame(base, rot=-6, dx=4), frame(base, rot=-3, dx=2), frame(base)]
    else:               # 휘두르기: 뒤로 젖힘 → 크게 젖힘 → 앞으로 내려침(궤적) → 따라감 → 돌아옴
        atk = [frame(base, rot=6, dx=-3), frame(base, rot=12, dx=-6, dy=-2),
               frame(base, rot=-14, dx=8, sy=0.97, fx=swoosh(1.0)), frame(base, rot=-10, dx=6, fx=swoosh(0.5)),
               frame(base, rot=-4, dx=3), frame(base)]
    out = f"art/unify_drafts/anim/{uid}/Blue"
    import os; os.makedirs(out, exist_ok=True)
    for name, fr in (("Idle", idle), ("Run", run), ("Attack", atk)):
        s = Image.new("RGBA", (F * len(fr), F), (0, 0, 0, 0))
        for i, f in enumerate(fr): s.paste(f, (i * F, 0))
        s.save(f"{out}/{name}.png")
    return idle, run, atk

if __name__ == "__main__":
    for u in sys.argv[1:]: build(u); print("ok", u)
