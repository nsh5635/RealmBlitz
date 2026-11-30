import sys; sys.path.insert(0,'/home/claude/art')
from common import *
S = 64; K = 4; N = 8
CX, CY = 32, 44          # 착탄 지점 (최종 256px 프레임에서 128,176)
sheet = Image.new('RGBA', (S*K*N, S*K), (0,0,0,0))

def ell_ring(d, r, ratio, col, step=1, dash=None, rot=0):
    pts = max(24, int(r * 7))
    for k in range(pts):
        if dash and (k // dash) % 2: continue
        a = 2 * math.pi * k / pts + rot
        x = round(CX + math.cos(a) * r); y = round(CY + math.sin(a) * r * ratio)
        d.point((x, y), fill=col)

def sparkle(d, x, y, size, col, core='white'):
    for i in range(-size, size + 1):
        c = rgba(core) if abs(i) <= size // 3 else col
        d.point((x + i, y), fill=c); d.point((x, y + i), fill=c)

def beam(d, half, top=0, alpha=255):
    if half <= 0: return
    for y in range(top, CY + 1):
        for x in range(CX - half, CX + half + 1):
            edge = abs(x - CX)
            if edge >= half: col = rgba('gold', alpha)
            elif edge >= half - 1 and half > 1: col = rgba('pale', alpha)
            else: col = rgba('white', alpha)
            d.point((x, y), fill=col)

rnd = random.Random(7)
parts = [(rnd.uniform(-22, 22), rnd.uniform(-6, 4), rnd.uniform(0.6, 1.4), rnd.choice(['gold','cream','white','sky'])) for _ in range(28)]

for f in range(N):
    img = Image.new('RGBA', (S, S), (0,0,0,0)); d = ImageDraw.Draw(img)
    if f == 0:
        ell_ring(d, 14, 0.45, rgba('gold'), dash=2)
        ell_ring(d, 9, 0.45, rgba('cream'), dash=3, rot=0.4)
        sparkle(d, CX, CY, 1, rgba('gold'))
    elif f == 1:
        ell_ring(d, 20, 0.45, rgba('gold'))
        ell_ring(d, 14, 0.45, rgba('cream'), dash=2, rot=0.3)
        beam(d, 1, 0, 200)
    elif f == 2:
        ell_ring(d, 22, 0.45, rgba('gold'))
        ell_ring(d, 16, 0.45, rgba('pale'), dash=2)
        beam(d, 3, 0)
        sparkle(d, CX, CY, 3, rgba('gold'))
    elif f == 3:
        # 착탄: 큰 섬광
        d.ellipse((CX - 24, CY - 10, CX + 24, CY + 10), fill=rgba('cream', 255))
        d.ellipse((CX - 17, CY - 7, CX + 17, CY + 7), fill=rgba('white'))
        ell_ring(d, 25, 0.45, rgba('gold'))
        beam(d, 6, 0)
        sparkle(d, CX, CY - 8, 10, rgba('gold'))
        for a in range(0, 360, 45):
            r = math.radians(a)
            x = round(CX + math.cos(r) * 20); y = round(CY + math.sin(r) * 9)
            sparkle(d, x, y, 2, rgba('gold'))
    elif f == 4:
        d.ellipse((CX - 14, CY - 6, CX + 14, CY + 6), fill=rgba('pale', 255))
        ell_ring(d, 27, 0.45, rgba('white'))
        ell_ring(d, 26, 0.45, rgba('gold'))
        beam(d, 3, 8)
        sparkle(d, CX, CY - 14, 6, rgba('gold'))
    else:
        t = f - 4
        ell_ring(d, 27 + t * 2, 0.45, rgba('gold' if t < 3 else 'dgold'), dash=t + 1)
        if f == 5:
            ell_ring(d, 20, 0.45, rgba('cream'), dash=2, rot=0.5)
            beam(d, 1, 16, 220)
        for (px_, py_, sp, col) in parts:
            rise = t * 6 * sp
            if rnd.random() < (1.0 - t * 0.22):
                x = round(CX + px_ * (1 + t * 0.15)); y = round(CY + py_ - rise)
                if t == 1 and sp > 1.1: sparkle(d, x, y, 1, rgba(col))
                else: d.point((x, y), fill=rgba(col))
    sheet.alpha_composite(up(img, K), (f * S * K, 0))

sheet.save('/home/claude/art/hero_human/fx_skill_human.png')
prev = Image.new('RGBA', sheet.size, (58,92,62,255)); prev.alpha_composite(sheet)
dd = ImageDraw.Draw(prev)
for f in range(1, N): dd.line((f*256, 0, f*256, 256), fill=(40,60,40,255))
prev.resize((prev.width//2, prev.height//2), Image.NEAREST).save('/tmp/prev_fx.png')
print('ok', sheet.size)
