import sys; sys.path.insert(0,'/home/claude/art')
from common import *
src = Image.open('/home/claude/rb/hero.png').convert('RGBA')
K = 2; S = 128  # 128*2 = 256
bg = Image.new('RGBA', (S, S), (0,0,0,0)); d = ImageDraw.Draw(bg)
# 하늘 그라데이션 (단계형 밴드 = 픽셀아트 느낌)
bands = ['dnavy', 'navy', 'slate', 'teal']
for y in range(S):
    i = min(len(bands) - 1, int((y / S) ** 0.8 * len(bands)))
    d.line((0, y, S, y), fill=rgba(bands[i]))
# 디더링 경계
for y in range(S):
    i = min(len(bands) - 1, int((y / S) ** 0.8 * len(bands)))
    if i + 1 < len(bands):
        nxt = min(len(bands) - 1, int(((y + 2) / S) ** 0.8 * len(bands)))
        if nxt != i:
            for x in range(y % 2, S, 2): d.point((x, y), fill=rgba(bands[nxt]))
# 성광 후광 (머리 뒤 원 + 방사선)
hx, hy = 66, 50
for a in range(0, 360, 20):
    r = math.radians(a)
    for k in range(26, 62, 1):
        if (k + a // 20) % 3 == 0: continue
        x = round(hx + math.cos(r) * k); y = round(hy + math.sin(r) * k)
        if 0 <= x < S and 0 <= y < S: d.point((x, y), fill=rgba('dgold' if k > 46 else 'gold'))
d.ellipse((hx - 25, hy - 25, hx + 25, hy + 25), fill=rgba('gold'))
d.ellipse((hx - 21, hy - 21, hx + 21, hy + 21), fill=rgba('pale'))
# 반짝이 별
rnd = random.Random(3)
for _ in range(14):
    x, y = rnd.randint(4, S - 5), rnd.randint(4, 60)
    if abs(x - hx) + abs(y - hy) > 40:
        d.point((x, y), fill=rgba('cream'))
        if rnd.random() < 0.3:
            for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)): d.point((x+dx, y+dy), fill=rgba('gold'))
# 영웅 (그림자 제외한 대기 프레임)
fr = frame(src, 0, 0); px = fr.load()
for yy in range(W):
    for xx in range(W):
        if px[xx, yy][3] < 200: px[xx, yy] = (0,0,0,0)
body = fr.crop(fr.getbbox())
# 흉상 구도: 몸통 아래쪽은 프레임 밖으로
bx = (S - body.width) // 2 + 2; by = S - body.height + 6
bg.alpha_composite(outline(body, rgba('dnavy')), (bx, by))
img = up(bg, K)
# 액자 테두리 (금테 + 잉크)
dd = ImageDraw.Draw(img)
for i, c in enumerate(['ink', 'gold', 'gold', 'dgold', 'ink']):
    dd.rectangle((i * 3, i * 3, 255 - i * 3, 255 - i * 3), outline=rgba(c), width=3)
# 모서리 장식
for cx_, cy_ in ((0, 0), (241, 0), (0, 241), (241, 241)):
    dd.rectangle((cx_, cy_, cx_ + 14, cy_ + 14), fill=rgba('ink'))
    dd.rectangle((cx_ + 3, cy_ + 3, cx_ + 11, cy_ + 11), fill=rgba('teal'))
    dd.rectangle((cx_ + 6, cy_ + 6, cx_ + 8, cy_ + 8), fill=rgba('lteal'))
img.save('/home/claude/art/hero_human/hero_human_portrait.png')
prev = Image.new('RGBA', (400, 270), (58,92,62,255)); prev.alpha_composite(img, (6, 6)); prev.alpha_composite(img.resize((92, 92), Image.LANCZOS), (290, 90))
prev.save('/tmp/prev_portrait.png'); print('ok', img.size)
