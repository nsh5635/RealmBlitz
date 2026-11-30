import sys; sys.path.insert(0,'/home/claude/art')
from common import *
from PIL import ImageFilter
SS = 2                 # 2배 슈퍼샘플링 후 축소 (계단 현상 제거)
OUT = 320              # 최종 프레임 크기 (고리·섬광이 잘리지 않도록 여유)
FS = OUT * SS          # 작업용 프레임 크기
N = 12                 # 프레임 수 (8 → 12, 더 부드럽게)
CX, CY = 160 * SS, 208 * SS   # 착탄점 (최종 160,208 = 프레임의 0.5, 0.65)
RATIO = 0.45           # 원근 타원 비율
GOLD = (255, 214, 102); WHITE = (255, 255, 255); PALE = (255, 246, 200); SKY = (170, 236, 255); AMBER = (255, 170, 60)

def L(): return Image.new('RGBA', (FS, FS), (0, 0, 0, 0))
def glow(layer, radius): return layer.filter(ImageFilter.GaussianBlur(radius * SS))
def ell(d, r, width, col, a):
    if r <= 0: return
    d.ellipse((CX - r, CY - r * RATIO, CX + r, CY + r * RATIO), outline=col + (int(a),), width=max(1, int(width)))
def star(d, x, y, size, col, a, thin=1.0):
    s = size
    w = max(1, int(s * 0.18 * thin))
    d.polygon([(x, y - s), (x + w, y - w), (x + s, y), (x + w, y + w), (x, y + s), (x - w, y + w), (x - s, y), (x - w, y - w)], fill=col + (int(a),))
def clamp01(v): return max(0.0, min(1.0, v))
def seg(t, a, b): return clamp01((t - a) / (b - a))

rnd = random.Random(21)
inward = [(rnd.uniform(0, 2 * math.pi), rnd.uniform(120, 200), rnd.uniform(0.7, 1.3)) for _ in range(26)]
sparks = [(rnd.uniform(-1, 1), rnd.uniform(-0.5, 0.3), rnd.uniform(0.6, 1.5), rnd.choice([GOLD, PALE, WHITE, SKY])) for _ in range(40)]
runes = 16

sheet = Image.new('RGBA', (OUT * N, OUT), (0, 0, 0, 0))
for f in range(N):
    t = f / (N - 1)
    crisp = L(); soft = L()
    dc = ImageDraw.Draw(crisp); ds = ImageDraw.Draw(soft)

    # ① 마법진 (0 → 0.7 나타났다 사라짐)
    circle_a = seg(t, -0.12, 0.18) * (1 - seg(t, 0.55, 0.8))
    if circle_a > 0:
        grow = 0.6 + 0.4 * seg(t, -0.05, 0.25)
        R1, R2 = 100 * SS * grow, 78 * SS * grow
        ell(dc, R1, 2 * SS, GOLD, 255 * circle_a)
        ell(dc, R2, 1.5 * SS, PALE, 220 * circle_a)
        ell(ds, R1, 6 * SS, AMBER, 200 * circle_a)
        rot = t * 2.2
        for k in range(runes):            # 회전하는 룬 눈금
            a = rot + 2 * math.pi * k / runes
            x1 = CX + math.cos(a) * R2; y1 = CY + math.sin(a) * R2 * RATIO
            x2 = CX + math.cos(a) * (R1 - 4 * SS); y2 = CY + math.sin(a) * (R1 - 4 * SS) * RATIO
            dc.line((x1, y1, x2, y2), fill=GOLD + (int(200 * circle_a),), width=SS)
            if k % 4 == 0: star(dc, (x1 + x2) / 2, (y1 + y2) / 2, 5 * SS, WHITE, 230 * circle_a)
        # 내부 십자 문양
        for a in (0, math.pi / 2, math.pi, 3 * math.pi / 2):
            a2 = a - rot * 0.6
            dc.line((CX, CY, CX + math.cos(a2) * R2, CY + math.sin(a2) * R2 * RATIO), fill=PALE + (int(150 * circle_a),), width=SS)

    # ② 모여드는 빛 입자 (0 → 0.4)
    gather = seg(t, 0.0, 0.4)
    if 0 < gather < 1:
        for ang, dist, sp in inward:
            r = dist * SS * (1 - gather * sp * 0.9)
            if r < 8 * SS: continue
            x = CX + math.cos(ang) * r; y = CY - 30 * SS + math.sin(ang) * r * 0.6
            star(dc, x, y, 4 * SS, PALE, 255 * (1 - gather * 0.5))
            ds.ellipse((x - 6 * SS, y - 6 * SS, x + 6 * SS, y + 6 * SS), fill=GOLD + (140,))

    # ③ 빛기둥 (0.2 → 0.75)
    head = seg(t, 0.2, 0.38)              # 하강 진행도
    beam_a = seg(t, 0.2, 0.26) * (1 - seg(t, 0.55, 0.78))
    if beam_a > 0:
        bc = L(); bs = L(); dcb = ImageDraw.Draw(bc); dsb = ImageDraw.Draw(bs)
        bottom = CY * head
        width = (6 + 22 * seg(t, 0.3, 0.45) - 14 * seg(t, 0.55, 0.75)) * SS
        dsb.rectangle((CX - width * 2.2, 0, CX + width * 2.2, bottom), fill=AMBER + (int(150 * beam_a),))
        dsb.rectangle((CX - width * 1.2, 0, CX + width * 1.2, bottom), fill=GOLD + (int(220 * beam_a),))
        dcb.rectangle((CX - width * 0.55, 0, CX + width * 0.55, bottom), fill=PALE + (int(255 * beam_a),))
        dcb.rectangle((CX - width * 0.22, 0, CX + width * 0.22, bottom), fill=WHITE + (int(255 * beam_a),))
        for k in range(6):
            yy = (k * 0.17 + t * 2.0) % 1.0 * bottom
            dcb.line((CX - width * 0.4, yy, CX + width * 0.4, yy + 18 * SS), fill=WHITE + (int(120 * beam_a),), width=SS)
        # 위쪽으로 갈수록 투명 (프레임 상단에서 뚝 끊기지 않게)
        fade = Image.linear_gradient('L').resize((FS, FS)).point(lambda v: min(255, int(v * 3.2)))
        for lay in (bc, bs):
            r_, g_, b_, a_ = lay.split()
            lay.putalpha(ImageChops.multiply(a_, fade))
        crisp.alpha_composite(bc); soft.alpha_composite(bs)
        if head < 1:   # 내려오는 머리 부분 섬광
            star(dc, CX, bottom, 22 * SS, WHITE, 255 * beam_a)
            ds.ellipse((CX - 30 * SS, bottom - 30 * SS, CX + 30 * SS, bottom + 30 * SS), fill=GOLD + (220,))

    # ④ 착탄 섬광 (0.38 → 0.62)
    imp = seg(t, 0.36, 0.42) * (1 - seg(t, 0.45, 0.66))
    if imp > 0:
        rr = 70 * SS + 40 * SS * seg(t, 0.36, 0.55)
        ds.ellipse((CX - rr * 1.2, CY - rr * 0.6, CX + rr * 1.2, CY + rr * 0.6), fill=AMBER + (int(200 * imp),))
        ds.ellipse((CX - rr * 0.8, CY - rr * 0.4, CX + rr * 0.8, CY + rr * 0.4), fill=GOLD + (int(255 * imp),))
        dc.ellipse((CX - rr * 0.55, CY - rr * 0.26, CX + rr * 0.55, CY + rr * 0.26), fill=PALE + (int(255 * imp),))
        dc.ellipse((CX - rr * 0.3, CY - rr * 0.14, CX + rr * 0.3, CY + rr * 0.14), fill=WHITE + (int(255 * imp),))
        star(dc, CX, CY - 20 * SS, 70 * SS * imp, WHITE, 255 * imp, thin=0.6)
        for a in range(8):                    # 방사 광선
            ang = a * math.pi / 4 + math.pi / 8
            x2 = CX + math.cos(ang) * 120 * SS; y2 = CY + math.sin(ang) * 120 * SS * RATIO
            ds.line((CX, CY, x2, y2), fill=GOLD + (int(200 * imp),), width=6 * SS)
            dc.line((CX, CY, (CX + x2) / 2, (CY + y2) / 2), fill=WHITE + (int(220 * imp),), width=2 * SS)

    # ⑤ 충격파 고리 (0.45 → 1.0)
    sw = seg(t, 0.45, 1.0)
    if sw > 0:
        a = (1 - sw) ** 1.3
        r = (90 + 40 * sw ** 0.7) * SS
        ell(ds, r, 14 * SS * (1 - sw * 0.6), GOLD, 230 * a)
        ell(dc, r, 3 * SS * (1 - sw * 0.5) + 1, WHITE, 255 * a)
        ell(dc, r * 0.82, 1.5 * SS, PALE, 180 * a * (1 - sw))

    # ⑥ 떠오르는 반짝이 (0.45 → 1.0)
    rise = seg(t, 0.45, 1.0)
    if rise > 0:
        for (px_, py_, sp, col) in sparks:
            a = (1 - rise) ** 0.8
            x = CX + px_ * 105 * SS * (0.7 + 0.3 * rise)
            y = CY + py_ * 45 * SS - rise * 120 * SS * sp
            star(dc, x, y, (3 + 4 * sp) * SS * (1 - rise * 0.5), col, 255 * a)
            ds.ellipse((x - 5 * SS, y - 5 * SS, x + 5 * SS, y + 5 * SS), fill=col + (int(130 * a),))

    frame_img = L()
    frame_img.alpha_composite(glow(soft, 10))
    frame_img.alpha_composite(glow(crisp, 2.5))
    frame_img.alpha_composite(crisp)
    frame_img = frame_img.resize((OUT, OUT), Image.LANCZOS)
    sheet.alpha_composite(frame_img, (f * OUT, 0))

sheet.save('/home/claude/art/hero_human/fx_skill_human.png')
# 미리보기: 게임과 같은 가산 혼합으로 잔디 배경 위에 합성
import numpy as np
bg = np.zeros((OUT, OUT * N, 3), dtype=np.float32); bg[:] = (82/255, 143/255, 71/255)
bg[180:240, :, :] = (0.74, 0.64, 0.46)
s = np.asarray(sheet).astype(np.float32) / 255
outp = np.clip(bg + s[..., :3] * s[..., 3:4], 0, 1)
Image.fromarray((outp * 255).astype(np.uint8)).save('/tmp/prev_fx_hd.png')
print('ok', sheet.size)
