import sys; sys.path.insert(0,'/home/claude/art')
from common import *
PAL.update({
 'skin':(0xF4,0xC9,0xA0),'skin2':(0xD9,0x9A,0x76),'blush':(0xEE,0x8C,0x86),'mouth':(0x8E,0x2E,0x3A),'tongue':(0xE4,0x6A,0x6A),
 'steel':(0xC9,0xD3,0xDC),'steel2':(0x8C,0x9C,0xB0),'cape':(0x2E,0x5E,0xA8),'cape2':(0x22,0x45,0x80),'hair':(0x8A,0x55,0x2E),
})
C = 92; G = 136   # 중심 x, 바닥 y

def poly_rot(pts, ox, oy, ang):
    ca, sa = math.cos(ang), math.sin(ang)
    return [(ox + x * ca - y * sa, oy + x * sa + y * ca) for x, y in pts]

def draw_sword(d, hx, hy, ang, glow=False):
    # 칼날은 손에서 ang 방향으로 (ang=-90° 위쪽)
    blade = [(2, -2), (34, -2), (39, 0), (34, 2), (2, 2)]
    d.polygon(poly_rot(blade, hx, hy, ang), fill=rgba('white' if glow else 'steel'))
    d.line(poly_rot([(4, 0), (33, 0)], hx, hy, ang), fill=rgba('white'))
    d.line(poly_rot([(4, 1.5), (33, 1.5)], hx, hy, ang), fill=rgba('steel2'))
    guard = [(-1, -7), (3, -7), (3, 7), (-1, 7)]
    d.polygon(poly_rot(guard, hx, hy, ang), fill=rgba('gold'))
    grip = [(-7, -1.5), (-1, -1.5), (-1, 1.5), (-7, 1.5)]
    d.polygon(poly_rot(grip, hx, hy, ang), fill=rgba('hair'))
    px_, py_ = poly_rot([(-9, 0)], hx, hy, ang)[0]
    d.ellipse((px_ - 2.5, py_ - 2.5, px_ + 2.5, py_ + 2.5), fill=rgba('gold'))

def face(d, fx, fy, expr, blink=False):
    ink = rgba('ink')
    # 볼터치
    if expr not in ('dizzy',):
        d.rectangle((fx - 13, fy + 3, fx - 10, fy + 4), fill=rgba('blush'))
        d.rectangle((fx + 9, fy + 3, fx + 12, fy + 4), fill=rgba('blush'))
    ex1, ex2, ey = fx - 7, fx + 6, fy - 3
    def eye(x, y, kind):
        if kind == 'open':
            d.ellipse((x - 3, y - 5, x + 2, y + 3), fill=ink)
            d.rectangle((x - 2, y - 4, x - 1, y - 3), fill=rgba('white'))
            d.point((x + 1, y + 1), fill=rgba('slate'))
        elif kind == 'closed':
            d.line((x - 3, y, x + 2, y), fill=ink); d.point((x - 3, y - 1), fill=ink); d.point((x + 2, y - 1), fill=ink)
        elif kind == 'focus':   # 질끈 감은 눈 (> <)
            d.line((x - 3, y - 2, x + 1, y), fill=ink); d.line((x - 3, y + 2, x + 1, y), fill=ink)
        elif kind == 'spark':   # 반짝이는 눈
            d.ellipse((x - 3, y - 5, x + 3, y + 3), fill=ink)
            d.line((x, y - 4, x, y + 2), fill=rgba('gold')); d.line((x - 2, y - 1, x + 2, y - 1), fill=rgba('gold'))
            d.point((x, y - 1), fill=rgba('white'))
        elif kind == 'wide':
            d.ellipse((x - 3, y - 4, x + 3, y + 4), fill=rgba('white')); d.ellipse((x - 3, y - 4, x + 3, y + 4), outline=ink)
            d.rectangle((x - 1, y - 1, x, y), fill=ink)
        elif kind == 'x':
            d.line((x - 2, y - 2, x + 2, y + 2), fill=ink); d.line((x - 2, y + 2, x + 2, y - 2), fill=ink)
        elif kind == 'wink':
            d.arc((x - 3, y - 2, x + 2, y + 3), 200, 340, fill=ink)
    if expr == 'smile':
        k = 'closed' if blink else 'open'
        eye(ex1, ey, k); eye(ex2, ey, k)
        d.line((ex1 - 3, ey - 7, ex1 + 2, ey - 8), fill=ink); d.line((ex2 - 2, ey - 8, ex2 + 3, ey - 7), fill=ink)
        d.arc((fx - 4, fy + 2, fx + 4, fy + 8), 20, 160, fill=ink)
    elif expr == 'grin':   # 달릴 때: 자신감 있는 웃음
        eye(ex1, ey, 'open'); eye(ex2, ey, 'open')
        d.line((ex1 - 3, ey - 7, ex1 + 2, ey - 6), fill=ink); d.line((ex2 - 2, ey - 6, ex2 + 3, ey - 7), fill=ink)
        d.chord((fx - 5, fy + 1, fx + 5, fy + 9), 0, 180, fill=ink)
        d.rectangle((fx - 3, fy + 5, fx + 3, fy + 5), fill=rgba('white'))
    elif expr == 'focus':  # 시전 준비: 집중
        eye(ex1, ey, 'focus'); eye(ex2 + 1, ey, 'closed')
        d.line((ex1 - 3, ey - 6, ex1 + 3, ey - 4), fill=ink); d.line((ex2 - 3, ey - 4, ex2 + 3, ey - 6), fill=ink)
        d.line((fx - 3, fy + 5, fx + 3, fy + 5), fill=ink)
    elif expr == 'shout':  # 기합! 크게 벌린 입 + 반짝 눈 + 성난 눈썹
        eye(ex1, ey, 'spark'); eye(ex2, ey, 'spark')
        d.line((ex1 - 4, ey - 9, ex1 + 3, ey - 6), fill=ink); d.line((ex1 - 4, ey - 8, ex1 + 3, ey - 5), fill=ink)
        d.line((ex2 - 3, ey - 6, ex2 + 4, ey - 9), fill=ink); d.line((ex2 - 3, ey - 5, ex2 + 4, ey - 8), fill=ink)
        d.ellipse((fx - 6, fy + 1, fx + 6, fy + 13), fill=rgba('mouth'), outline=ink)
        d.ellipse((fx - 3, fy + 7, fx + 4, fy + 12), fill=rgba('tongue'))
        d.rectangle((fx - 4, fy + 2, fx + 4, fy + 3), fill=rgba('white'))
    elif expr == 'proud':  # 시전 후: 윙크 + 씨익
        eye(ex1, ey, 'wink'); eye(ex2, ey, 'open')
        d.line((ex2 - 2, ey - 8, ex2 + 3, ey - 7), fill=ink)
        d.arc((fx - 5, fy + 1, fx + 5, fy + 9), 10, 170, fill=ink)
        d.line((fx + 4, fy + 4, fx + 6, fy + 3), fill=ink)
    elif expr == 'shock':
        eye(ex1, ey, 'wide'); eye(ex2, ey, 'wide')
        d.line((ex1 - 3, ey - 9, ex1 + 2, ey - 10), fill=ink); d.line((ex2 - 2, ey - 10, ex2 + 3, ey - 9), fill=ink)
        d.ellipse((fx - 3, fy + 3, fx + 3, fy + 10), fill=rgba('mouth'), outline=ink)
        d.line((fx + 13, fy - 8, fx + 13, fy - 4), fill=rgba('sky'))  # 식은땀
        d.point((fx + 13, fy - 3), fill=rgba('sky'))
    elif expr == 'dizzy':
        eye(ex1, ey, 'x'); eye(ex2, ey, 'x')
        d.arc((fx - 4, fy + 4, fx + 4, fy + 10), 200, 340, fill=ink)
        d.line((fx - 1, fy + 8, fx + 1, fy + 10), fill=rgba('tongue'))

def hero_frame(bob=0, lean=0, legs=0, sword_ang=-55, hand_up=0, expr='smile', blink=False, cape=0, glow=False):
    img = Image.new('RGBA', (W, W), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    by = bob; cx = C + lean
    # 망토 (몸 뒤, 왼쪽으로 흩날림)
    capePts = [(cx - 12, 96 + by), (cx + 8, 96 + by), (cx + 6, 130 + by), (cx - 14, 133 + by), (cx - 30 - cape, 131 + by + cape // 2), (cx - 24 - cape // 2, 108 + by)]
    d.polygon(capePts, fill=rgba('cape'))
    d.polygon([(cx - 24 - cape // 2, 110 + by), (cx - 30 - cape, 131 + by + cape // 2), (cx - 20, 132 + by)], fill=rgba('cape2'))
    d.line([(cx - 28 - cape, 130 + by + cape // 2), (cx - 14, 133 + by)], fill=rgba('gold'))
    # 다리
    for side, ph in ((-1, legs), (1, -legs)):
        lx = cx + side * 6 + ph
        ly = 124 + by
        foot_y = G - 2 - (2 if ph > 0 and side == -1 or ph < 0 and side == 1 else 0) * (1 if legs else 0)
        d.rectangle((lx - 3, ly, lx + 3, foot_y - 2), fill=rgba('slate'))
        d.ellipse((lx - 4, foot_y - 4, lx + 5, foot_y + 1), fill=rgba('steel2'))
    # 몸통 (흉갑 + 청록 상의 + 금색 벨트)
    d.rounded_rectangle((cx - 14, 98 + by, cx + 14, 127 + by), radius=7, fill=rgba('teal'))
    d.rounded_rectangle((cx - 13, 98 + by, cx + 13, 114 + by), radius=6, fill=rgba('steel'))
    d.line((cx - 9, 101 + by, cx - 4, 101 + by), fill=rgba('white'))
    d.rectangle((cx - 14, 114 + by, cx + 14, 116 + by), fill=rgba('gold'))
    d.rectangle((cx - 1, 114 + by, cx + 2, 116 + by), fill=rgba('dgold'))
    d.line((cx - 12, 120 + by, cx + 12, 120 + by), fill=rgba('lteal'))
    # 방패 (왼팔, 몸 앞쪽 왼편)
    sx, sy = cx - 17, 103 + by
    shield = [(sx - 9, sy), (sx + 9, sy), (sx + 9, sy + 12), (sx, sy + 22), (sx - 9, sy + 12)]
    d.polygon(shield, fill=rgba('cream'))
    d.polygon([(sx, sy), (sx + 9, sy), (sx + 9, sy + 12), (sx, sy + 22)], fill=rgba('lteal'))
    d.line((sx, sy + 3, sx, sy + 18), fill=rgba('gold'), width=2); d.line((sx - 6, sy + 8, sx + 6, sy + 8), fill=rgba('gold'), width=2)
    d.polygon(shield, outline=rgba('dgold'))
    # 큰 머리 (투구는 위쪽만 덮고 얼굴이 보임)
    hx, hy, R = cx + 3, 68 + by, 27
    d.ellipse((hx - R, hy - R, hx + R, hy + R), fill=rgba('tan'))                  # 투구 몸체
    d.ellipse((hx - R + 3, hy - R + 2, hx + R - 8, hy - 4), fill=rgba('cream'))    # 투구 하이라이트
    d.ellipse((hx - 14, hy - 20, hx - 6, hy - 14), fill=rgba('white'))
    d.arc((hx - R + 1, hy - R + 1, hx + R - 1, hy + R - 1), 100, 200, fill=rgba('brown'), width=3)
    # 얼굴 (투구 앞쪽 트임)
    fx, fy = hx + 6, hy + 8
    d.ellipse((fx - 18, fy - 15, fx + 18, fy + 17), fill=rgba('skin'))
    d.chord((fx - 18, fy - 15, fx + 18, fy + 17), 60, 120, fill=rgba('skin2'))      # 턱 그림자
    d.ellipse((fx - 16, fy - 13, fx + 16, fy + 14), fill=rgba('skin'))
    d.rectangle((fx - 18, fy - 16, fx + 18, fy - 9), fill=rgba('tan'))             # 이마 덮는 챙
    d.line((fx - 16, fy - 8, fx + 16, fy - 8), fill=rgba('skin2'))
    d.line((fx - 18, fy - 9, fx + 18, fy - 9), fill=rgba('ink'))
    d.rectangle((fx - 16, fy - 13, fx + 16, fy - 11), fill=rgba('gold'))           # 영웅 금테
    d.rectangle((fx - 2, fy - 15, fx + 2, fy - 10), fill=rgba('dgold'))
    d.point((fx, fy - 13), fill=rgba('white'))
    d.rectangle((fx - 17, fy - 8, fx - 13, fy - 4), fill=rgba('hair'))             # 삐져나온 앞머리
    d.rectangle((fx - 19, fy - 8, fx - 15, fy + 10), fill=rgba('tan'))            # 볼가리개
    d.line((fx - 15, fy - 8, fx - 15, fy + 10), fill=rgba('brown'))
    face(d, fx + 1, fy, expr, blink)
    # 깃털 장식 (청록, 뒤로 휘어짐)
    for i, (px_, py_, r) in enumerate([(hx - 2, hy - 28, 7), (hx - 10, hy - 32, 7), (hx - 18, hy - 31, 6), (hx - 24, hy - 26, 5), (hx - 27, hy - 20, 4)]):
        d.ellipse((px_ - r, py_ - r + bob * 0, px_ + r, py_ + r), fill=rgba('teal'))
        d.ellipse((px_ - r + 2, py_ - r + 1, px_ + r - 3, py_), fill=rgba('lteal'))
    d.rectangle((hx - 2, hy - 28, hx + 2, hy - 24), fill=rgba('gold'))
    # 칼 든 팔 (오른쪽, 앞)
    shx, shy = cx + 12, 104 + by
    # hand_up 0 → 허리 앞 / 1 → 머리 옆으로 치켜듦 (얼굴을 가리지 않게 바깥쪽으로)
    t_ = max(0.0, min(1.0, hand_up))
    handx = round(shx + 7 + t_ * 23); handy = round(shy + 3 - t_ * 30)
    d.line((shx, shy, handx, handy), fill=rgba('steel2'), width=5)
    draw_sword(d, handx, handy, math.radians(sword_ang), glow)
    d.ellipse((handx - 4, handy - 4, handx + 4, handy + 4), fill=rgba('steel'))
    d.point((handx - 1, handy - 2), fill=rgba('white'))
    out = outline(img, rgba('ink'))
    # 그림자
    sh = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse((cx - 22, G - 5, cx + 24, G + 3), fill=(0x16, 0x1C, 0x2E, 90))
    sh.alpha_composite(out)
    return sh

if __name__ == '__main__':
    exprs = ['smile', 'grin', 'focus', 'shout', 'proud', 'shock', 'dizzy']
    prev = Image.new('RGBA', (W * len(exprs), W), (58, 92, 62, 255))
    for i, e in enumerate(exprs):
        prev.alpha_composite(hero_frame(expr=e, sword_ang=-90 if e in ('shout', 'focus') else -55, hand_up=1 if e == 'shout' else 0), (i * W, 0))
    up(prev.crop((0, 20, prev.width, 150)), 2).save('/tmp/newhero_expr.png')
    print('ok')
