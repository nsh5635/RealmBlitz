import sys; sys.path.insert(0,'/home/claude/art')
from common import *
PAL.update({'grass':(0x52,0x8F,0x47),'dgrass':(0x3F,0x72,0x38),'lgrass':(0x74,0xB0,0x5A),'dusk':(0xE0,0x9A,0x5A),'rose':(0xB8,0x6A,0x6E)})
src = Image.open('/home/claude/rb/hero.png').convert('RGBA')
K = 4; WW, HH = 180, 240
img = Image.new('RGBA', (WW, HH), (0,0,0,255)); d = ImageDraw.Draw(img)
rnd = random.Random(11)

# --- 영웅 준비 (검을 치켜든 시전 프레임) ---
fr = frame(src, 2, 2); px = fr.load()
for yy in range(W):
    for xx in range(W):
        if px[xx, yy][3] < 200: px[xx, yy] = (0,0,0,0)
bb = fr.getbbox(); body = outline(fr.crop(bb), rgba('dnavy'))
FEET_Y = 212; HX = 90 - body.width // 2 + 4; HY = FEET_Y - body.height
# 검 끝 = 몸 오른쪽 절반에서 가장 위의 불투명 픽셀
bp = body.load(); tip = None
for yy in range(body.height):
    for xx in range(body.width // 2, body.width):
        if bp[xx, yy][3] > 0: tip = (HX + xx, HY + yy); break
    if tip: break
TX, TY = tip

# --- 하늘 ---
bands = [(0,'dnavy'),(34,'navy'),(66,'slate'),(98,'rose'),(118,'dusk'),(134,'gold')]
def band_at(y):
    c = bands[0][1]
    for y0, n in bands:
        if y >= y0: c = n
    return c
for y in range(0, 160):
    d.line((0, y, WW, y), fill=rgba(band_at(y)))
    if band_at(y + 2) != band_at(y):
        for x in range(y % 2, WW, 2): d.point((x, y), fill=rgba(band_at(y + 2)))
for _ in range(70):
    x, y = rnd.randint(0, WW - 1), rnd.randint(0, 64)
    d.point((x, y), fill=rgba(rnd.choice(['cream','white','sky'])))
    if rnd.random() < 0.12:
        for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)): d.point((x+dx, y+dy), fill=rgba('slate'))

# --- 성 실루엣 ---
GROUND = 168
def tower(x, w, top, flag=False, col='navy'):
    d.rectangle((x, top, x + w, GROUND), fill=rgba(col))
    for cx in range(x, x + w + 1, 3): d.rectangle((cx, top - 2, cx + 1, top - 1), fill=rgba(col))
    for wy in range(top + 7, GROUND - 6, 11):
        d.rectangle((x + w // 2 - 1, wy, x + w // 2, wy + 3), fill=rgba('gold'))
    if flag:
        d.line((x + w // 2, top - 14, x + w // 2, top - 2), fill=rgba('ink'))
        d.polygon([(x + w // 2 + 1, top - 14), (x + w // 2 + 10, top - 12), (x + w // 2 + 1, top - 9)], fill=rgba('teal'))
        d.point((x + w // 2 + 3, top - 12), fill=rgba('gold'))
d.rectangle((16, 136, 164, GROUND), fill=rgba('dnavy'))
for cx in range(16, 165, 4): d.rectangle((cx, 134, cx + 1, 135), fill=rgba('dnavy'))
tower(8, 16, 112, True); tower(156, 16, 112, True)
tower(36, 12, 122); tower(132, 12, 122)
tower(80, 20, 98, True)
# 성문
d.rectangle((84, 150, 96, GROUND), fill=rgba('ink')); d.pieslice((84, 144, 96, 156), 180, 360, fill=rgba('ink'))

# --- 성광 기둥 (하늘 → 검 끝) ---
for y in range(0, TY + 1):
    half = 2 + y * 0.06
    for x in range(int(TX - half), int(TX + half) + 1):
        e = abs(x - TX) / max(half, 0.01)
        if e > 0.8:
            if (x + y) % 2 == 0: d.point((x, y), fill=rgba('gold'))
        elif e > 0.45: d.point((x, y), fill=rgba('pale' if (x + y) % 2 else 'cream'))
        else: d.point((x, y), fill=rgba('white'))
# 기둥 주변 후광 (넓은 디더)
for y in range(0, TY):
    for x in range(int(TX - 14), int(TX + 15)):
        if 0 <= x < WW and abs(x - TX) > 3 + y * 0.06 and (x * 3 + y * 5) % 11 == 0:
            d.point((x, y), fill=rgba('gold'))

# --- 언덕 ---
for x in range(WW):
    h = int(176 + 5 * math.sin(x / 19.0) + 2 * math.sin(x / 7.0))
    d.line((x, h, x, HH), fill=rgba('grass'))
    d.point((x, h), fill=rgba('lgrass'))
    if x % 2 == 0: d.point((x, h + 1), fill=rgba('lgrass'))
for _ in range(120):
    x, y = rnd.randint(0, WW - 1), rnd.randint(184, HH - 1)
    d.point((x, y), fill=rgba(rnd.choice(['dgrass','lgrass','dgrass'])))

# --- 발밑 성광 원 ---
cx0 = HX + body.width // 2 - 4
for k in range(0, 360, 6):
    a = math.radians(k)
    x = round(cx0 + math.cos(a) * 42); y = round(FEET_Y - 1 + math.sin(a) * 9)
    d.point((x, y), fill=rgba('gold' if k % 12 else 'white'))
d.ellipse((cx0 - 30, FEET_Y - 6, cx0 + 30, FEET_Y + 4), fill=rgba('pale'))
d.ellipse((cx0 - 20, FEET_Y - 4, cx0 + 20, FEET_Y + 2), fill=rgba('white'))

# --- 영웅 ---
img.alpha_composite(body, (HX, HY))
d = ImageDraw.Draw(img)
# 검 끝 섬광
for i in range(-9, 10):
    c = rgba('white') if abs(i) < 3 else rgba('gold')
    d.point((TX + i, TY), fill=c); d.point((TX, TY + i), fill=c)
for i in range(-4, 5): d.point((TX + i, TY + i), fill=rgba('pale')); d.point((TX + i, TY - i), fill=rgba('pale'))
# 떠오르는 빛 입자
for _ in range(60):
    x = rnd.randint(30, 150); y = rnd.randint(90, 205)
    if abs(x - cx0) < 48:
        d.point((x, y), fill=rgba(rnd.choice(['gold','cream','white'])))

# --- 하단 이름표 영역 ---
for y in range(222, HH):
    for x in range(WW):
        if (x + y) % 2 == 0 or y > 226: d.point((x, y), fill=rgba('dnavy'))
d.line((0, 222, WW, 222), fill=rgba('gold'))
out = up(img, K)
out.save('/home/claude/art/hero_human/hero_human_full.png')
out.resize((360, 480), Image.NEAREST).save('/tmp/prev_full.png'); print('ok', out.size, 'tip', tip)
