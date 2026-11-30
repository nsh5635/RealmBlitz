import sys; sys.path.insert(0,'/home/claude/art')
from common import *
src = Image.open('/home/claude/rb/hero.png').convert('RGBA')
out = Image.new('RGBA', (W*6, W*4), (0,0,0,0))

# 행 0: 대기 / 행 1: 이동 — 기존 시트 그대로
for c in range(6):
    out.alpha_composite(frame(src, c, 0), (c*W, 0))
    out.alpha_composite(frame(src, c, 1), (c*W, W))

# 행 2: 스킬 시전 — 검을 치켜든 프레임(원본 3행) + 성광 오라가 차오름
raise_frames = [frame(src, c, 2) for c in range(3)]
seq = [0, 1, 2, 2, 2, 1]
def glow_layer(strength, t):
    g = Image.new('RGBA', (W, W), (0,0,0,0)); d = ImageDraw.Draw(g)
    cx, cy = 112, 56   # 치켜든 검 끝 근처
    # 검 끝 별빛 (픽셀 십자)
    L = 4 + int(strength * 10)
    for i in range(-L, L+1):
        a = 1 - abs(i) / (L + 1)
        col = rgba('white') if abs(i) < L*0.4 else rgba('gold')
        if a > 0.15:
            d.point((cx+i, cy), fill=col); d.point((cx, cy+i), fill=col)
    for i in range(-L//2, L//2+1):
        d.point((cx+i, cy+i), fill=rgba('pale')); d.point((cx+i, cy-i), fill=rgba('pale'))
    # 발밑 성광 원 (점선 픽셀)
    r = 18 + int(strength * 22)
    for k in range(0, 360, 12):
        ang = math.radians(k + t*30)
        x = int(96 + math.cos(ang) * r); y = int(132 + math.sin(ang) * r * 0.35)
        d.rectangle((x, y, x+1, y), fill=rgba('gold' if k % 24 else 'cream'))
    # 상승 입자
    rnd = random.Random(t)
    for _ in range(int(4 + strength*10)):
        x = rnd.randint(70, 124); y = rnd.randint(60, 128) - int(t*6) % 30
        d.point((x, y), fill=rgba(rnd.choice(['gold','cream','white'])))
    return g
for i, fi in enumerate(seq):
    base = Image.new('RGBA', (W, W), (0,0,0,0))
    strength = [0.2, 0.45, 0.7, 1.0, 0.85, 0.4][i]
    base.alpha_composite(glow_layer(strength * 0.6, i), (0, 0))
    base.alpha_composite(raise_frames[fi])
    if i == 3:   # 최고점: 몸 전체가 금빛으로 번쩍
        # 외곽선(잉크색)은 유지하고 안쪽 색만 밝게 → 번쩍임
        fl = raise_frames[fi].copy(); fpx = fl.load()
        for yy in range(W):
            for xx in range(W):
                p = fpx[xx, yy]
                if p[3] > 200 and p[:3] != PAL['ink']:
                    fpx[xx, yy] = tuple(min(255, int(c * 0.45 + w * 0.55)) for c, w in zip(p[:3], PAL['pale'])) + (255,)
        base.alpha_composite(fl)
    base.alpha_composite(glow_layer(strength, i + 10))
    out.alpha_composite(base, (i*W, 2*W))

# 행 3: 사망 — 비틀거림 → 쓰러짐 → 빛 입자로 흩어짐
idle = frame(src, 0, 0)
# 반투명 그림자 픽셀 제거 (몸과 함께 회전하지 않도록)
ipx = idle.load()
for yy in range(W):
    for xx in range(W):
        if ipx[xx, yy][3] < 200: ipx[xx, yy] = (0, 0, 0, 0)
bbox = idle.getbbox()
def shadow(f, cx, w):
    d = ImageDraw.Draw(f)
    d.ellipse((cx - w, 130, cx + w, 138), fill=(0x16, 0x1C, 0x2E, 90))
for i in range(6):
    f = Image.new('RGBA', (W, W), (0,0,0,0))
    if i < 4:
        ang = [0, -10, -45, -85][i]
        body = idle.crop(bbox)
        # 그림자 분리 없이 통째로 회전 (픽셀아트 유지 위해 NEAREST)
        rot = body.rotate(ang, resample=Image.NEAREST, expand=True)
        if i >= 2:   # 쓰러지며 탈색
            r,g,b,a = rot.split()
            gray = Image.merge('RGB', (r,g,b)).convert('L').convert('RGB')
            rot = Image.merge('RGBA', (*Image.blend(Image.merge('RGB',(r,g,b)), gray, 0.35 * (i-1)).split(), a))
        shadow(f, 96 + [0, -3, 4, 10][i], [20, 20, 26, 32][i])
        x = 96 - rot.width // 2 + [0, -3, 4, 10][i]
        y = 136 - rot.height + [0, 1, 6, 12][i]
        f.alpha_composite(rot, (x, y))
    else:
        # 빛 입자로 흩어짐
        body = idle.crop(bbox).rotate(-85, resample=Image.NEAREST, expand=True)
        rnd = random.Random(100 + i)
        bx = 96 - body.width // 2 + 10; by = 136 - body.height + 12
        bpx = body.load(); d = ImageDraw.Draw(f)
        keep = 0.45 if i == 4 else 0.12
        for yy in range(0, body.height, 2):
            for xx in range(0, body.width, 2):
                p = bpx[xx, yy]
                if p[3] and rnd.random() < keep:
                    lift = int(rnd.random() * (12 if i == 4 else 30))
                    col = rgba(rnd.choice(['gold','cream','pale','white'])) if rnd.random() < 0.5 else p
                    d.rectangle((bx+xx, by+yy-lift, bx+xx+1, by+yy-lift+1), fill=col)
    out.alpha_composite(f, (i*W, 3*W))
# 원본 그림자(반투명)를 보존하기 위해 알파 양자화는 하지 않음
out.save('/home/claude/art/hero_human/hero_human_sheet.png')
prev = Image.new('RGBA', out.size, (58,92,62,255)); prev.alpha_composite(out)
for r in range(1,4): ImageDraw.Draw(prev).line((0, r*W, out.width, r*W), fill=(40,60,40,255))
prev.save('/tmp/prev_sheet.png')
print('ok', out.size)
