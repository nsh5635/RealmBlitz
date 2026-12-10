"""ComfyUI 격자(7줄×3칸, 칸 384)에서 고른 자세를 잘라 192 프레임 시트로 묶는다.
걷기 4장(딛기·지나가기·딛기·지나가기), 공격 6장(준비·예비동작 유지·내려치기+잔상·따라가기 유지·돌아오기),
서기 4장(1px 숨쉬기). 발은 y=156, 몸통 가운데를 x=96에 맞춘다."""
import json, sys, os
from PIL import Image, ImageDraw
import numpy as np
from scipy import ndimage
F, FOOT, BODY, C = 192, 156, 130, 384
WIDE = {"Horseman": 150, "Special2": 120}
MELEE = {"Knight", "Swordsman", "Berserker", "King", "Lancer", "Horseman"}

def cut(cell):
    a = np.asarray(cell.convert("RGB")).astype(int)
    bg = np.median(np.concatenate([a[:6].reshape(-1, 3), a[-6:].reshape(-1, 3), a[:, :6].reshape(-1, 3), a[:, -6:].reshape(-1, 3)]), 0)
    diff = np.abs(a - bg).sum(2)
    mx, mn = a.max(2), a.min(2); lum = a.mean(2)
    shadowish = (mx - mn < 14) & (lum > 105) & (lum < bg.mean() + 5)
    soft = (diff <= 45) | shadowish
    lab, n = ndimage.label(soft)
    border = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    keep = ~np.isin(lab, border[border > 0])
    tight = diff <= 14; lt, nt = ndimage.label(tight)
    sz = ndimage.sum(tight, lt, range(1, nt + 1))
    keep &= ~np.isin(lt, [i + 1 for i, v in enumerate(sz) if v > 150])
    l2, n2 = ndimage.label(keep); s2 = ndimage.sum(keep, l2, range(1, n2 + 1))
    if n2: keep = np.isin(l2, [i + 1 for i, v in enumerate(s2) if v >= 0.02 * s2.max()])
    out = Image.fromarray(np.dstack([a, keep * 255]).astype(np.uint8), "RGBA")
    return out

def anchor(im):
    """발 바닥 y, 몸통 가운데 x (몸통 = 높이 40~70% 띠의 무게중심)"""
    al = np.asarray(im)[..., 3] > 0
    ys, xs = np.nonzero(al); top, bot = ys.min(), ys.max()
    band = al[int(top + (bot - top) * .4):int(top + (bot - top) * .7)]
    bx = np.nonzero(band)[1]
    return bot, (bx.mean() if len(bx) else xs.mean())

def place(im, scale, dy=0, fx=None, rot=0):
    im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    if rot:   # 기마병처럼 AI가 자세를 잘 안 바꾸는 유닛은 몸 전체를 앞뒤로 조금 기울여 돌진 느낌
        im = im.rotate(rot, resample=Image.BICUBIC, expand=True)
    bot, cx = anchor(im)
    fr = Image.new("RGBA", (F, F), (0, 0, 0, 0))
    fr.alpha_composite(im, (int(round(F / 2 - cx)), int(FOOT - bot + dy))) if False else fr.paste(im, (int(round(F / 2 - cx)), int(FOOT - bot + dy)), im)
    if fx: fx(fr)
    return fr

def smear(fr):
    """내려치기 잔상: 앞쪽 위에서 아래로 도는 흰 호 (웹 조사: 잔상은 빠른 한 장에만)"""
    big = Image.new("RGBA", (F * 4, F * 4), (0, 0, 0, 0)); d = ImageDraw.Draw(big)
    cx, cy, r = (F / 2 + 14) * 4, (FOOT - 62) * 4, 58 * 4
    for k in range(10):
        a = int(170 * (1 - k / 10))
        d.arc((cx - r + k * 4, cy - r + k * 4, cx + r - k * 4, cy + r - k * 4), -80, 55, fill=(255, 255, 245, a), width=6)
    fr.alpha_composite(big.resize((F, F), Image.LANCZOS))

def build(uid, grid_path, picks, out_root="art/unify_drafts/anim2"):
    g = Image.open(grid_path).convert("RGB")
    cell = lambda rc: cut(g.crop((rc[1] * C, rc[0] * C, rc[1] * C + C, rc[0] * C + C)))
    ref = Image.open(f"art/unify_drafts/{uid}.png")
    ref_h_cell = ref.height * (600 / max(ref.size)) / 2      # 격자 칸 안에서의 원래 키
    scale = WIDE.get(uid, BODY) / ref_h_cell
    refc = ref.resize((round(ref.width * 300 / max(ref.size)), round(ref.height * 300 / max(ref.size))), Image.LANCZOS)
    bgc = Image.new("RGBA", (C, C), (214, 222, 206, 255)); bgc.alpha_composite(refc, ((C - refc.width) // 2, C - 20 - refc.height))
    refc = cut(bgc)   # 정지 그림의 바닥 그림자도 AI 프레임처럼 지움 (그림자는 게임이 그림)
    # AI 프레임 크기: 정지 그림 비율 대신 걷기 4장의 키 중간값으로 맞춤 (창을 가로로 든 창병처럼 정지 그림이 납작한 경우 대비)
    hs = sorted(np.ptp(np.nonzero(np.asarray(cell(rc))[..., 3].any(1))[0]) for rc in picks["walk"])
    s_ai = WIDE.get(uid, BODY) / ((hs[1] + hs[2]) / 2) * picks.get("size", 1.0)
    print(uid, "ref", round(scale, 3), "ai", round(s_ai, 3))
    scale_ref, scale = min(scale, s_ai * 1.05), s_ai
    bob = picks.get("walk_bob", 2)
    w = [place(cell(rc), scale, dy=(-bob if i % 2 else 0)) for i, rc in enumerate(picks["walk"])]
    a1, a2, a3 = [cell(rc) for rc in picks["atk"]]
    r1, r2, r3 = picks.get("atk_rot", [0, 0, 0])
    stand = place(refc, scale_ref)
    sq = refc.resize((refc.width, int(refc.height * .985)))
    idle = [stand, stand, place(sq, scale_ref), place(sq, scale_ref)]
    strike = place(a2, scale, fx=smear if uid in MELEE else None, rot=r2)
    atk = [place(a1, scale, rot=r1), place(a1, scale, rot=r1), strike, place(a3, scale, rot=r3), place(a3, scale, rot=r3), stand]
    d = f"{out_root}/{uid}/Blue"; os.makedirs(d, exist_ok=True)
    for name, fr in (("Idle", idle), ("Run", w), ("Attack", atk)):
        s = Image.new("RGBA", (F * len(fr), F), (0, 0, 0, 0))
        for i, f in enumerate(fr): s.paste(f, (i * F, 0))
        s.save(f"{d}/{name}.png")
    return idle, w, atk

if __name__ == "__main__":
    picks = json.load(open(sys.argv[1]))
    for uid, p in picks.items():
        build(uid, p["grid"], p); print("ok", uid)
