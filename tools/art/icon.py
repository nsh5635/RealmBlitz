import sys; sys.path.insert(0,'/home/claude/art')
from common import *
S = 32
img = Image.new('RGBA', (S, S), (0,0,0,0)); d = ImageDraw.Draw(img)
# 배경: 둥근 사각 (남색 → 위쪽 밝게)
for y in range(S):
    t = y / (S - 1)
    col = tuple(int(a * (1 - t) + b * t) for a, b in zip(PAL['slate'], PAL['dnavy'])) + (255,)
    d.line((0, y, S - 1, y), fill=col)
mask = Image.new('L', (S, S), 0); ImageDraw.Draw(mask).rounded_rectangle((0, 0, S - 1, S - 1), radius=5, fill=255)
img.putalpha(mask)
d = ImageDraw.Draw(img)
cx, cy = 16, 13
# 후광 광선 (8방향)
for a in range(0, 360, 45):
    r = math.radians(a + 22.5)
    for k in range(5, 14):
        x = round(cx + math.cos(r) * k); y = round(cy + math.sin(r) * k)
        if 0 < x < S - 1 and 0 < y < S - 1:
            d.point((x, y), fill=rgba('dgold' if k > 10 else 'gold'))
# 빛 원
d.ellipse((cx - 5, cy - 5, cx + 5, cy + 5), fill=rgba('gold'))
d.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=rgba('pale'))
d.ellipse((cx - 1, cy - 1, cx + 1, cy + 1), fill=rgba('white'))
# 아래로 내리꽂는 검 (칼날: 크림/흰, 가드: 청록, 손잡이: 갈색)
blade = [(15, 9), (16, 9)]
for y in range(9, 27):
    d.point((15, y), fill=rgba('white')); d.point((16, y), fill=rgba('cream'))
    d.point((14, y), fill=rgba('ink')); d.point((17, y), fill=rgba('ink'))
d.point((15, 27), fill=rgba('white')); d.point((16, 27), fill=rgba('ink')); d.point((14, 27), fill=rgba('ink'))
d.point((15, 28), fill=rgba('ink'))
# 가드
d.rectangle((11, 7, 20, 8), fill=rgba('teal')); d.line((11, 7, 20, 7), fill=rgba('lteal'))
d.rectangle((10, 6, 21, 9), outline=rgba('ink'))
# 손잡이 + 폼멜
d.rectangle((15, 3, 16, 5), fill=rgba('brown')); d.rectangle((14, 2, 17, 5), outline=rgba('ink'))
d.rectangle((14, 0, 17, 1), fill=rgba('gold')); d.point((15, 0), fill=rgba('pale'))
# 착탄 섬광 (아래)
for i in range(-5, 6):
    d.point((15 + i, 29), fill=rgba('gold' if abs(i) > 2 else 'white'))
for i in range(-2, 3): d.point((15, 29 + i), fill=rgba('pale'))
# 테두리
ImageDraw.Draw(img).rounded_rectangle((0, 0, S - 1, S - 1), radius=5, outline=rgba('gold'))
ImageDraw.Draw(img).rounded_rectangle((1, 1, S - 2, S - 2), radius=4, outline=rgba('dgold'))
big = up(img, 4)
big.save('/home/claude/art/hero_human/icon_skill_human.png')
prev = Image.new('RGBA', (300, 140), (58,92,62,255)); prev.alpha_composite(big, (6, 6)); prev.alpha_composite(img.resize((62,62), Image.NEAREST), (180, 40))
prev.save('/tmp/prev_icon.png'); print('ok')
