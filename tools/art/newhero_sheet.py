import sys; sys.path.insert(0,'/home/claude/art')
from newhero import *
out = Image.new('RGBA', (W * 6, W * 4), (0, 0, 0, 0))
# 행 1: 대기 (숨쉬기 + 4번째 프레임 눈 깜빡)
for i in range(6):
    bob = [0, 0, 1, 1, 1, 0][i]
    f = hero_frame(bob=bob, sword_ang=-55 + [0, 1, 2, 2, 1, 0][i], expr='smile', blink=(i == 3), cape=[0, 1, 2, 2, 1, 0][i])
    out.alpha_composite(f, (i * W, 0))
# 행 2: 이동 (통통 튀며 달리기)
for i in range(6):
    bob = [0, -3, -1, 0, -3, -1][i]
    legs = [3, 0, -3, -3, 0, 3][i]
    f = hero_frame(bob=bob, lean=1, legs=legs, sword_ang=-40 + [0, -4, 0, 0, -4, 0][i], expr='grin', cape=[4, 6, 5, 4, 6, 5][i])
    out.alpha_composite(f, (i * W, W))
# 행 3: 스킬 시전 (집중 → 기합! → 윙크)
cast = [dict(expr='focus', hand_up=0.35, sword_ang=-70, g=0.2),
        dict(expr='focus', hand_up=0.65, sword_ang=-82, g=0.45),
        dict(expr='shout', hand_up=1.0, sword_ang=-90, g=0.8, bob=-2),
        dict(expr='shout', hand_up=1.0, sword_ang=-90, g=1.0, bob=-3, glow=True),
        dict(expr='shout', hand_up=1.0, sword_ang=-90, g=0.75, bob=-1),
        dict(expr='proud', hand_up=0.4, sword_ang=-60, g=0.3)]
def glow_layer(strength, tipx, tipy, seed):
    g = Image.new('RGBA', (W, W), (0, 0, 0, 0)); d = ImageDraw.Draw(g)
    L = 3 + int(strength * 11)
    for i in range(-L, L + 1):
        col = rgba('white') if abs(i) < max(2, L * 0.35) else rgba('gold')
        d.point((tipx + i, tipy), fill=col); d.point((tipx, tipy + i), fill=col)
    for i in range(-L // 2, L // 2 + 1):
        d.point((tipx + i, tipy + i), fill=rgba('pale')); d.point((tipx + i, tipy - i), fill=rgba('pale'))
    r = 18 + int(strength * 24)
    for k in range(0, 360, 12):
        a = math.radians(k + seed * 25)
        x = int(C + math.cos(a) * r); y = int(G - 2 + math.sin(a) * r * 0.3)
        d.rectangle((x, y, x + 1, y), fill=rgba('gold' if k % 24 else 'cream'))
    rnd = random.Random(seed)
    for _ in range(int(3 + strength * 12)):
        x = rnd.randint(C - 30, C + 34); y = rnd.randint(50, 130)
        d.point((x, y), fill=rgba(rnd.choice(['gold', 'cream', 'white'])))
    # 기합 효과선 (만화 느낌)
    if strength >= 0.75:
        for a in (-150, -120, -30, -5):
            ang = math.radians(a)
            x1, y1 = C + 6 + math.cos(ang) * 36, 66 + math.sin(ang) * 36
            x2, y2 = C + 6 + math.cos(ang) * 44, 66 + math.sin(ang) * 44
            d.line((x1, y1, x2, y2), fill=rgba('white'), width=2)
    return g
for i, p in enumerate(cast):
    bob = p.get('bob', 0)
    f = hero_frame(bob=bob, sword_ang=p['sword_ang'], hand_up=p['hand_up'], expr=p['expr'], glow=p.get('glow', False), cape=3)
    # 칼끝 위치 계산 (hero_frame과 같은 식)
    t_ = p['hand_up']; hx = round(C + 12 + 7 + t_ * 23); hy = round(104 + bob + 3 - t_ * 30)
    ang = math.radians(p['sword_ang']); tipx = round(hx + math.cos(ang) * 38); tipy = round(hy + math.sin(ang) * 38)
    base = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    base.alpha_composite(glow_layer(p['g'] * 0.5, tipx, tipy, i))
    base.alpha_composite(f)
    base.alpha_composite(glow_layer(p['g'], tipx, tipy, i + 10))
    out.alpha_composite(base, (i * W, 2 * W))
# 행 4: 사망 (깜짝 → 어질어질 → 쓰러짐 → 빛 입자)
def strip_shadow(im):
    im = im.copy(); px = im.load()
    for yy in range(W):
        for xx in range(W):
            if px[xx, yy][3] < 200: px[xx, yy] = (0, 0, 0, 0)
    return im
for i in range(6):
    f = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    if i < 4:
        expr = 'shock' if i < 2 else 'dizzy'
        src = strip_shadow(hero_frame(expr=expr, sword_ang=[-30, -10, 10, 30][i], hand_up=0))
        body = src.crop(src.getbbox())
        ang = [0, 8, -45, -85][i]
        rot = body.rotate(ang, resample=Image.NEAREST, expand=True)
        ImageDraw.Draw(f).ellipse((C - 22 + [0, -4, 4, 10][i], G - 5, C + 24 + [0, -4, 4, 18][i], G + 3), fill=(0x16, 0x1C, 0x2E, 90))
        x = C - rot.width // 2 + [0, -4, 4, 12][i]; y = G - rot.height + [0, 0, 5, 12][i]
        f.alpha_composite(rot, (x, y))
        if i >= 2:   # 머리 위 빙글빙글 별
            dd = ImageDraw.Draw(f)
            sx0, sy0 = (C + 8, 56) if i == 2 else (C + 34, 98)
            for k in range(3):
                a = math.radians(k * 120 + i * 40)
                px_, py_ = sx0 + math.cos(a) * 12, sy0 + math.sin(a) * 4
                for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): dd.point((px_ + dx, py_ + dy), fill=rgba('gold'))
    else:
        src = strip_shadow(hero_frame(expr='dizzy', sword_ang=30)).rotate(-85, resample=Image.NEAREST, expand=False)
        bb = src.getbbox(); body = src.crop(bb)
        rnd = random.Random(100 + i); d = ImageDraw.Draw(f); bp = body.load()
        bx = C - body.width // 2 + 12; by = G - body.height + 12
        keep = 0.45 if i == 4 else 0.12
        for yy in range(0, body.height, 2):
            for xx in range(0, body.width, 2):
                p = bp[xx, yy]
                if p[3] and rnd.random() < keep:
                    lift = int(rnd.random() * (12 if i == 4 else 30))
                    col = rgba(rnd.choice(['gold', 'cream', 'pale', 'white'])) if rnd.random() < 0.5 else p
                    d.rectangle((bx + xx, by + yy - lift, bx + xx + 1, by + yy - lift + 1), fill=col)
    out.alpha_composite(f, (i * W, 3 * W))
out.save('/home/claude/art/hero_human/hero_human_sheet.png')
prev = Image.new('RGBA', out.size, (58, 92, 62, 255)); prev.alpha_composite(out)
for r in range(1, 4): ImageDraw.Draw(prev).line((0, r * W, out.width, r * W), fill=(40, 60, 40, 255))
prev.save('/tmp/prev_newsheet.png'); print('ok')
