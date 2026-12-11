# 엘도리아 연대기 — 전투 맵 10종 시안 (아이폰 17 Pro Max 1320x2868)
# 공통: 원근 사다리꼴 전장(위가 좁음) · 성 1 + 탑 2 (양쪽) · 가운데 강(또는 해안/바다) + 다리 2개 · 아래 덱(deck_layer.png)
# 테마마다 땅 무늬 · 강 종류 · 다리 · 둘레 나무 · 소품 · 성 모양 · 날씨 · 상대 유닛이 바뀐다.
# 아트: 크래프트픽스 (판타지 군대 킷 땅 무늬 A1~A6 · Simple Summer · Snowy · Lava Cave · Forbidden Graveyard ·
#       Tower Defense Pack 3 · Top View Pirate · Thief/Pirate/Rogue Chibi · Guard & Magic Towers · Castle Guards)
import sys, os, glob, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

HERE = os.path.dirname(os.path.abspath(__file__))
UP = "/mnt/user-data/uploads/게임용 아트/"
PK = "/home/claude/packs/"
FAM = "/home/claude/fa_misc/Battle Siege/Png/"
BS = UP + "fantasy_army/Battle Siege/Png/"
CG = UP + "castle_guards/Png/Hud and Gameplay Area/"
SS = UP + "simple_summer/PNG/Top-Down Simple Summer_"
TW = UP + "towers_guard_magic/PNG/Watchtower and Magic Tower_"
SN = PK + "snow/PNG/"
GY = PK + "gy/PNG/Environment/Forbidden_Graveyard_2D_Platformer_Tileset_Environment - "
TD = PK + "td3/PNG/game_background_%d/layers/"
SEA = PK + "pirate_sea/PNG/"
LV = PK + "lava/png/"
F = lambda s: ImageFont.truetype(os.path.join(HERE, "../../MaplestoryBold.otf"), s)

W, H = 1320, 2868
CX = W // 2
P = lambda r: int(H * r)
DY = .045
EK, ET, RV, OT, OK = P(.038 + DY), P(.215 + DY), P(.46 + DY), P(.648 + DY), P(.722 + DY)
FX0, FX1, FY0, FY1 = 130, W - 130, P(.115 + DY), P(.775 + DY)
L = [int(W * 0.21), int(W * 0.79)]
BAR = 2372


def PT(y): return min(1, max(0, (y - P(.05)) / (P(.80) - P(.05))))
def PERSP(y): return 0.76 + 0.30 * PT(y)
def UPERSP(y): return 0.76 + 0.50 * PT(y) ** 1.4
def SXF(y): return 0.74 + 0.26 * PT(y)
def WX(x, y): return CX + (x - CX) * SXF(y)


def img(p):
    i = Image.open(p).convert("RGBA")
    b = i.getbbox()
    return i.crop(b) if b else i


def tint(im, rgb, k):
    a = np.array(im).astype(np.float32)
    a[..., :3] = a[..., :3] * (1 - k) + np.array(rgb) * k
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def mul(im, rgb):
    a = np.array(im).astype(np.float32)
    a[..., :3] = a[..., :3] * np.array(rgb) / 255.0
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


# ───────── 테마 ─────────
def tex_A(n): return Image.open(BS + "Gameplay Bg/A%d.png" % n).convert("RGBA")

THEMES = [
    dict(id="summer", name="여름 숲 전장", ground=("checker", (150, 204, 72), (140, 196, 64)), outside=(70, 118, 50),
         river="water", bridge="wood", trees="summer", weather="clouds", enemy="goblin", castle_r="wooden"),
    dict(id="snow", name="눈 덮인 설산", ground=("A", 4, (245, 250, 255), 0.35), outside=(214, 232, 244),
         river="ice", bridge="wood", trees="snow", weather="snow", enemy="skeleton", castle_r="ice"),
    dict(id="lava", name="용암 화산", ground=("A", 5, (95, 45, 40), 0.55), outside=(58, 34, 40),
         river="lava", bridge="stone", trees="lava", weather="embers", enemy="goblin", castle_r="dark"),
    dict(id="graveyard", name="저주받은 공동묘지", ground=("A", 5, (120, 105, 150), 0.45), outside=(52, 46, 66),
         river="poison", bridge="wood", trees="graveyard", weather="fog", enemy="skeleton", castle_r="dark"),
    dict(id="desert", name="사막 오아시스", ground=("A", 1, None, 0), outside=(226, 182, 120),
         river="oasis", bridge="wood", trees="desert", weather="heat", enemy="goblin", castle_r="wooden"),
    dict(id="autumn", name="가을 들판", ground=("A", 2, None, 0), outside=(150, 112, 50),
         river="water", bridge="wood", trees="autumn", weather="leaves", enemy="goblin", castle_r="wooden"),
    dict(id="swamp", name="안개 늪지", ground=("tex", "swamp"), outside=(70, 86, 52),
         river="murky", bridge="wood", trees="swamp", weather="fog", enemy="skeleton", castle_r="dark"),
    dict(id="crystal", name="수정 황무지", ground=("A", 3, None, 0), outside=(70, 58, 120),
         river="glow", bridge="stone", trees="crystal", weather="sparkle", enemy="skeleton", castle_r="dark"),
    dict(id="coast", name="해안 상륙전 (적 성 = 해적선)", ground=("coast",), outside=(30, 150, 170),
         river="shore", bridge="pier", trees="coast", weather="clouds", enemy="pirate", castle_r="ship"),
    dict(id="sea", name="해적 해전", ground=("sea",), outside=(20, 130, 160),
         river="sea", bridge="pier", trees="sea", weather="clouds", enemy="pirate", castle_r="ship", castle_b="ship"),
]


# ───────── 가운데 길 모양 (테마마다 다름 · 게임 데이터로도 쓸 값) ─────────
#  river: "none"이면 강 없음 · slope: 강 기울기(엇갈린 다리)
#  crossings: (x, 다리 폭, 위아래 위치 보정(강 중심 기준), 길이 배율)
#  lanes: (점 목록, 폭, 진하기)  · island: 강 가운데 섬 (가로 반지름) · pond: 가운데 연못 (가로, 세로 반지름)
def make_layouts():
    LCX, LL, LR = CX, L[0], L[1]
    return {
        "summer":    dict(label="두 갈래 다리", crossings=[(LL, 170, 0, 1), (LR, 170, 0, 1)],
                          lanes=[([(LL, ET), (LL, OT)], 100, 30), ([(LR, ET), (LR, OT)], 100, 30)]),
        "snow":      dict(label="가운데 큰 다리 하나", crossings=[(LCX, 420, 0, 1)],
                          lanes=[([(LL, ET), (LCX - 120, RV - 160), (LCX - 120, RV + 160), (LL, OT)], 110, 34),
                                 ([(LR, ET), (LCX + 120, RV - 160), (LCX + 120, RV + 160), (LR, OT)], 110, 34)]),
        "lava":      dict(label="좁은 돌다리 하나 · 양옆 용암 웅덩이", crossings=[(LCX, 140, 0, 1)],
                          lanes=[([(LL, ET), (LCX, RV - 200), (LCX, RV + 200), (LL, OT)], 90, 34),
                                 ([(LR, ET), (LCX, RV - 200), (LCX, RV + 200), (LR, OT)], 90, 34)]),
        "graveyard": dict(label="좁은 다리 셋", crossings=[(LL - 20, 120, 0, 1), (LCX, 120, 0, 1), (LR + 20, 120, 0, 1)],
                          lanes=[([(LL, ET), (LL - 20, OT)], 80, 30), ([(LR, ET), (LR + 20, OT)], 80, 30), ([(LCX, ET - 40), (LCX, OT + 40)], 70, 24)]),
        "desert":    dict(label="강 없음 · 가운데 오아시스 연못", river="none", pond=(260, 150),
                          lanes=[([(LL, ET), (LL - 30, RV), (LL, OT)], 110, 30), ([(LR, ET), (LR + 30, RV), (LR, OT)], 110, 30)]),
        "autumn":    dict(label="큰 길 하나로 통일", crossings=[(LCX, 540, 0, 1)], road=True,
                          lanes=[([(LCX, EK), (LCX, OK)], 470, 70), ([(LL, ET), (LCX - 200, ET + 120)], 120, 60), ([(LR, ET), (LCX + 200, ET + 120)], 120, 60),
                                 ([(LL, OT), (LCX - 200, OT - 120)], 120, 60), ([(LR, OT), (LCX + 200, OT - 120)], 120, 60)]),
        "swamp":     dict(label="엇갈린 다리 · 비스듬한 강", slope=0.22, crossings=[(LL, 160, 0, 1), (LR, 160, 0, 1)],
                          lanes=[([(LL, ET), (LL, OT)], 100, 30), ([(LR, ET), (LR, OT)], 100, 30)]),
        "crystal":   dict(label="가운데 섬 교차로", island=260,
                          crossings=[(LCX - 150, 110, -60, 0.6), (LCX + 150, 110, -60, 0.6), (LCX - 150, 110, 60, 0.6), (LCX + 150, 110, 60, 0.6)],
                          lanes=[([(LL, ET), (LCX - 150, RV - 140)], 90, 30), ([(LR, ET), (LCX + 150, RV - 140)], 90, 30),
                                 ([(LL, OT), (LCX - 150, RV + 140)], 90, 30), ([(LR, OT), (LCX + 150, RV + 140)], 90, 30)]),
        "coast": dict(label="", crossings=[]), "sea": dict(label="", crossings=[]),
    }

LAYOUTS = make_layouts()
OBST = []   # 게임용: 통과 불가 웅덩이 (x, y, 가로 반지름, 세로 반지름) — 그림 좌표
def LY(th): return LAYOUTS.get(th["id"], LAYOUTS["summer"])
def river_y(th, x):
    return RV + LY(th).get("slope", 0) * (x - CX)


def ground_texture(th):
    """전장 바닥 (원근 변형 전, W x H)"""
    kind = th["ground"][0]
    g = Image.new("RGBA", (W, H), th["outside"] + (255,))
    if kind == "checker":
        d = ImageDraw.Draw(g)
        G1, G2 = th["ground"][1], th["ground"][2]
        T = 66
        for y in range(FY0 - P(.05), FY1 + P(.05), T):
            for x in range(FX0, FX1, T):
                d.rectangle((x, y, x + T, y + T), fill=G1 if ((x - FX0) // T + (y - FY0) // T) % 2 == 0 else G2)
        return g
    if kind == "A":
        t = tex_A(th["ground"][1])
        if th["ground"][2]: t = tint(t, th["ground"][2], th["ground"][3])
    elif th["ground"][1] == "snowtile":
        t = Image.open(SN + "Ground Tiles/Top-Down Snowy Tileset_Ground 05.png").convert("RGBA")
    elif th["ground"][1] == "lavarock":
        t = Image.open(LV + "tiles/02.png").convert("RGBA")
        t = ImageEnhance.Brightness(t).enhance(0.78)
    elif th["ground"][1] == "swamp":
        t = Image.open(TD % 4 + "land.png").convert("RGBA")
        t = tint(t, (110, 140, 70), 0.35)
    else:
        t = tex_A(1)
    # 타일로 채움
    tw = W if kind == "A" else 220
    t = t.resize((tw, round(t.height * tw / t.width)), Image.LANCZOS)
    for y in range(0, H, t.height):
        for x in range(0, W, t.width):
            g.alpha_composite(t, (x, y))
    return g


def field_mask():
    """전장 + 성 자리 돌출(위아래 가운데)"""
    m = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(m)
    d.rounded_rectangle((FX0, FY0, FX1, FY1), 30, fill=255)
    d.rounded_rectangle((CX - 220, FY0 - P(.055), CX + 220, FY0 + 40), 40, fill=255)
    d.rounded_rectangle((CX - 220, FY1 - 40, CX + 220, FY1 + P(.055)), 40, fill=255)
    return m


RIVER = {  # 강 색 (가장자리, 물, 반짝임)
    "water": ((250, 214, 160), (41, 171, 226), (118, 214, 240)),
    "ice": ((240, 248, 255), (150, 210, 240), (225, 245, 255)),
    "lava": ((60, 30, 30), (240, 90, 30), (255, 200, 60)),
    "poison": ((60, 50, 70), (80, 150, 90), (150, 230, 140)),
    "oasis": ((240, 210, 150), (40, 180, 200), (130, 230, 230)),
    "murky": ((60, 70, 40), (60, 130, 120), (140, 200, 180)),
    "glow": ((60, 50, 110), (60, 200, 230), (190, 250, 255)),
}


def draw_base(th):
    gnd = ground_texture(th) if th["ground"][0] not in ("coast", "sea") else None
    base = Image.new("RGBA", (W, H), th["outside"] + (255,))
    kind = th["ground"][0]
    if kind in ("coast", "sea"):
        sea = tex_A(6).resize((W, round(2050 * W / 3285)), Image.LANCZOS)
        for y in range(0, H, sea.height): base.alpha_composite(sea, (0, y))
        if kind == "coast":   # 아래 절반 = 모래 해변
            sand = tex_A(1).resize((W, round(2050 * W / 3285)), Image.LANCZOS)
            sb = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            for y in range(0, H, sand.height): sb.alpha_composite(sand, (0, y))
            m = Image.new("L", (W, H), 0)
            md = ImageDraw.Draw(m)
            pts = [(0, RV + 30)] + [(x, RV + 30 + 26 * math.sin(x / 90)) for x in range(0, W + 20, 20)] + [(W, H), (0, H)]
            md.polygon(pts, fill=255)
            base.paste(sb, (0, 0), m)
            # 물가 거품 줄
            d = ImageDraw.Draw(base)
            d.line([(x, RV + 22 + 26 * math.sin(x / 90)) for x in range(0, W + 20, 10)], fill=(240, 252, 255), width=14)
        return base, True
    # 전장 밖: 어둡게 · 전장 안: 무늬 + 가장자리 그림자
    out = ImageEnhance.Brightness(gnd).enhance(0.72)
    base.alpha_composite(out)
    m = field_mask()
    base.paste(gnd, (0, 0), m)
    sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle((FX0 - 4, FY0 - 4, FX1 + 4, FY1 + 4), 32, outline=(0, 0, 0, 90), width=14)
    base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(6)))
    # 길 (레이아웃대로) · 큰길은 흙길 색
    lay = LY(th)
    ln = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(ln)
    road_col = (120, 90, 50) if lay.get("road") else (0, 0, 0)
    for pts, wd, al in lay.get("lanes", []):
        ld.line(pts, fill=road_col + (al,), width=wd, joint="curve")
        for x, y in pts: ld.ellipse((x - wd / 2, y - wd / 2, x + wd / 2, y + wd / 2), fill=road_col + (al,))
    base.alpha_composite(ln.filter(ImageFilter.GaussianBlur(4)))
    # 강
    rk = th["river"]
    if lay.get("river") == "none": rk = "none"
    if lay.get("pond"):   # 가운데 연못 (가는 길이 양옆으로 갈라짐)
        e, w_, s_ = RIVER["oasis"]
        rx, ry = lay["pond"]
        d = ImageDraw.Draw(base)
        d.ellipse((CX - rx - 16, RV - ry - 16, CX + rx + 16, RV + ry + 16), fill=e)
        d.ellipse((CX - rx, RV - ry, CX + rx, RV + ry), fill=w_)
        d.ellipse((CX - rx * 0.6, RV - ry * 0.5, CX + rx * 0.2, RV - ry * 0.2), fill=s_)
    if rk in RIVER:
        e, w_, s = RIVER[rk]
        d = ImageDraw.Draw(base)
        RH = 74
        top = [(x, river_y(th, x) - RH // 2 + 8 * math.sin(x / 70)) for x in range(-20, W + 40, 20)]
        bot = [(x, river_y(th, x) + RH // 2 + 8 * math.sin(x / 70 + 1.3)) for x in range(W + 40, -40, -20)]
        if lay.get("island"):   # 섬 자리는 강을 넓혀서 둘러 흐르게
            IR = lay["island"]
            top = [(x, y - (70 * max(0, 1 - abs(x - CX) / (IR + 80))) ) for x, y in top]
            bot = [(x, y + (70 * max(0, 1 - abs(x - CX) / (IR + 80))) ) for x, y in bot]
        d.polygon([(x, y - 12) for x, y in top] + [(x, y + 12) for x, y in bot], fill=e)
        d.polygon(top + bot, fill=w_)
        if rk == "lava":   # 용암 결 + 빛
            gl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ImageDraw.Draw(gl).rectangle((0, RV - 70, W, RV + 70), fill=(255, 120, 30, 90))
            base.alpha_composite(gl.filter(ImageFilter.GaussianBlur(30)))
            d = ImageDraw.Draw(base)
        rr = random.Random(5)
        for _ in range(26):
            x = rr.randrange(0, W)
            y = RV + rr.randrange(-20, 20)
            d.rounded_rectangle((x, y - 3, x + rr.randrange(30, 90), y + 3), 3, fill=s)
        if lay.get("island"):   # 가운데 섬 (전장 바닥 무늬)
            IR = lay["island"]
            im = Image.new("L", (W, H), 0)
            ImageDraw.Draw(im).ellipse((CX - IR, RV - 95, CX + IR, RV + 95), fill=255)
            ImageDraw.Draw(base).ellipse((CX - IR - 12, RV - 107, CX + IR + 12, RV + 107), fill=e)
            base.paste(gnd, (0, 0), im)
            d = ImageDraw.Draw(base)
        if rk == "ice":   # 얼음 금
            for _ in range(14):
                x = rr.randrange(0, W); y = RV + rr.randrange(-25, 25)
                d.line((x, y, x + rr.randrange(-40, 40), y + rr.randrange(-20, 20)), fill=(255, 255, 255), width=3)
    return base, False


def warp(g):
    A = np.array(g)
    B = np.empty_like(A)
    B[...] = A[:, :1]   # 가장자리 색으로 채움
    xs = np.arange(W)
    for y in range(H):
        sx = SXF(y)
        src = CX + (xs - CX) / sx
        src = np.clip(src, 0, W - 1).astype(int)
        B[y] = A[y, src]
    return Image.fromarray(B, "RGBA")


class Canvas:
    def __init__(self, g):
        self.g = g
        self.d = ImageDraw.Draw(g)

    def put(self, im, x, by, w, flip=False, persp=True, anchor="bottom"):
        k = PERSP(by) if persp else 1
        x = WX(x, by)
        w = max(4, round(w * k))
        t = im.resize((w, max(1, round(im.height * w / im.width))), Image.LANCZOS)
        if flip: t = t.transpose(Image.FLIP_LEFT_RIGHT)
        y0 = by - t.height if anchor == "bottom" else by - t.height // 2
        self.g.alpha_composite(t, (int(x - t.width / 2), int(y0)))
        return t.height


# ───────── 소품 묶음 ─────────
def P_SS(n):
    p = SS + "Prop - " + n + ".png"
    return img(p if os.path.exists(p) else SS + "prop - " + n + ".png")

def trees_for(kind):
    if kind == "summer": return [img(CG + "Tree.png")] * 5 + [img(CG + "Tree2.png")]
    if kind == "snow": return [img(SN + "Environment/Top-Down Snowy Tileset_Environment - Tree %02d.png" % i) for i in (1, 2, 3)]
    if kind == "lava": return [mul(img(TD % 3 + "decor_%d.png" % i), (255, 150, 120)) for i in (2, 3, 4, 5)] + [img(LV + "tiles/crystal-bottom-1.png"), img(LV + "tiles/crystal-bottom-2.png")]
    if kind == "graveyard": return [img(GY + "Tree 01.png"), img(GY + "Tree 02.png"), img(TD % 1 + "tree_1.png"), img(TD % 1 + "tree_2.png")]
    if kind == "desert": return [img(SEA + "15.png"), img(SEA + "16.png"), img(TD % 1 + "tree_3.png"), img(TD % 1 + "stone_4.png")]
    if kind == "autumn": return [tint(img(CG + "Tree.png"), (230, 130, 40), 0.45), tint(img(CG + "Tree.png"), (240, 180, 50), 0.4), tint(img(CG + "Tree2.png"), (200, 90, 40), 0.4)]
    if kind == "swamp": return [img(TD % 4 + "tree_1.png"), img(TD % 4 + "tree_2.png"), img(TD % 4 + "tree_1.png")]
    if kind == "crystal": return [img(TD % 2 + "decor_14.png"), img(TD % 2 + "decor_15.png"), img(TD % 2 + "decor_8.png"), img(TD % 2 + "decor_10.png"), img(TD % 2 + "decor_12.png"), img(TD % 2 + "decor_13.png")]
    if kind in ("coast", "sea"): return [img(SEA + "15.png"), img(SEA + "16.png")]
    return [img(CG + "Tree.png")]


def border(c, th, rnd):
    kind = th["trees"]
    if kind == "sea": return
    T = trees_for(kind)
    base_w = {"summer": 150, "snow": 130, "lava": 90, "graveyard": 150, "desert": 120, "autumn": 150, "swamp": 160, "crystal": 110, "coast": 140}.get(kind, 140)
    spots = []
    y_top = -40 if kind != "coast" else RV + 120
    for y in range(y_top, P(.12 + DY), 70):
        for x in range(-30, W + 60, 95):
            if abs(x - CX) > 330 or y < 60: spots.append((x + rnd.randrange(-20, 20), y + rnd.randrange(-10, 10)))
    for y in range(max(y_top, P(.12 + DY)), BAR + 80, 88):
        spots.append((rnd.randrange(-25, 35), y)); spots.append((rnd.randrange(W - 35, W + 25), y))
    for y in range(y_top, BAR + 80, 85):
        for x in (-150, -85, W + 85, W + 150): spots.append((x + rnd.randrange(-15, 15), y))
    if kind == "coast": spots = [s for s in spots if s[1] > RV + 80]
    for x, y in sorted(spots, key=lambda p: p[1]):
        t = rnd.choice(T)
        c.put(t, x, y, base_w * rnd.choice([0.8, 0.9, 1.0]), flip=rnd.random() < 0.5)


def bridges(c, th):
    b = th["bridge"]
    lay = LY(th)
    for x, bw, yo, ln in lay.get("crossings", []):
        yb = river_y(th, x) + yo
        if b == "wood":
            t = P_SS("Wooden Bridge Vertical")
            if th["river"] == "ice": t = tint(t, (220, 235, 245), 0.25)
            n = max(1, round(bw / 170))   # 넓은 다리 = 여러 장을 나란히
            for k in range(n):
                xx = x + (k - (n - 1) / 2) * (bw / n)
                tt = t.resize((t.width, max(1, round(t.height * ln))), Image.LANCZOS)
                c.put(tt, xx, yb + 95 * ln, bw / n + 6)
        elif b == "stone":
            t = img(LV + "tiles/bridge-2.png").rotate(90, expand=True)
            if th["river"] == "glow": t = tint(t, (170, 150, 230), 0.4)
            t = t.resize((t.width, max(1, round(t.height * ln))), Image.LANCZOS)
            c.put(t, x, yb + 92 * ln, bw)
        elif b == "pier":
            c.put(img(SEA + "14.png"), x, yb + 120, bw)


def props(c, th, rnd):
    k = th["id"]
    if k == "summer":
        for x, y, n, w in [(FX0 + 50, FY0 + 60, "Bushes Small", 80), (FX1 - 50, FY0 + 70, "Rock 02", 60), (FX0 + 40, FY1 - 40, "Rock 03", 60),
                           (FX1 - 50, FY1 - 50, "Bushes Small", 80)]:
            c.put(P_SS(n), x, y, w)
        c.put(P_SS("Treasure Chest"), CX, RV - 230, 120); c.put(P_SS("Well"), CX + 170, RV + 350, 130)
        for x_ in (FX0 + 150, FX1 - 150):
            c.put(P_SS("Bushes Large"), x_, RV - 330, 190); c.put(P_SS("Bushes Large"), x_, RV + 420, 190)
        c.put(P_SS("Tent"), CX - 300, FY0 - 20, 200); c.put(P_SS("Tent"), CX + 310, FY0 - 30, 190, True); c.put(P_SS("Campfire"), CX - 470, FY0 - 10, 120)
        c.put(P_SS("Windmill"), 200, BAR + 40, 330); c.put(P_SS("House"), W - 190, BAR + 60, 250)
    elif k == "snow":
        E = lambda n: img(SN + "Environment/Top-Down Snowy Tileset_Environment - %s.png" % n)
        Bd = lambda n: img(SN + "Buildings/Top-Down Snowy Tileset_Building - %s.png" % n)
        for x, y in ((FX0 + 140, RV - 300), (FX1 - 140, RV + 360)): c.put(E("Ground 02"), x, y, 260)
        for x, y, n, w in [(FX0 + 60, FY0 + 80, "Rock 01", 90), (FX1 - 60, FY0 + 90, "Rock 02", 100), (FX0 + 50, FY1 - 60, "Rock 03", 80),
                           (FX1 - 60, FY1 - 50, "Snow 01", 160), (CX - 250, RV - 180, "Snow 03", 120), (CX + 260, RV + 230, "Snow 04", 120),
                           (FX0 + 120, RV + 200, "Stump 01", 70), (FX1 - 120, RV - 200, "Stump 02", 70)]:
            c.put(E(n), x, y, w)
        c.put(Bd("Igloo Front"), CX - 320, FY0 - 10, 200); c.put(Bd("Igloo Back"), CX + 330, FY0 - 20, 190)
        c.put(Bd("Villager House Front"), 190, BAR + 50, 260); c.put(Bd("Knight Post Front"), W - 200, BAR + 40, 220)
        c.put(img(SN + "Environment/Top-Down Snowy Tileset_Tombstone.png"), FX0 + 90, RV - 240, 60)
    elif k == "lava":
        for x, y, n, w in [(FX0 + 70, FY0 + 90, "crystal-bottom-1", 90), (FX1 - 70, FY0 + 80, "crystal-bottom-2", 100), (FX0 + 70, FY1 - 50, "crystal-bottom-2", 90),
                           (FX1 - 70, FY1 - 60, "crystal-bottom-1", 90), (CX - 260, RV - 220, "bg-barrel", 60), (CX + 250, RV + 260, "bg-crate", 70)]:
            c.put(img(LV + "tiles/" + n + ".png"), x, y, w)
        for x, y in ((FX0 + 150, RV - 330), (FX1 - 150, RV + 400)):   # 용암 웅덩이
            pool = Image.new("RGBA", (300, 150), (0, 0, 0, 0)); pd = ImageDraw.Draw(pool)
            pd.ellipse((0, 0, 299, 149), fill=(70, 30, 30)); pd.ellipse((14, 12, 285, 137), fill=(240, 100, 30)); pd.ellipse((60, 40, 200, 100), fill=(255, 190, 70))
            c.put(pool, x, y + 75, 260); OBST.append((x, y, 120, 58))
        c.put(mul(img(TD % 3 + "decor_3.png"), (255, 120, 80)), CX + 300, RV - 300, 70)
        for x, y in ((CX - 330, FY0 - 10), (CX + 330, FY0 - 20)): c.put(img(LV + "tiles/spikes.png"), x, y, 160)
    elif k == "graveyard":
        G = lambda n: img(GY + n + ".png")
        for i, (x, y) in enumerate([(FX0 + 80, FY0 + 120), (FX0 + 150, FY0 + 170), (FX1 - 90, FY0 + 120), (FX1 - 160, FY0 + 180),
                                    (FX0 + 90, RV + 300), (FX0 + 170, RV + 340), (FX1 - 90, RV + 320), (FX1 - 170, RV + 360), (CX - 240, RV - 220), (CX + 240, RV - 200)]):
            c.put(G("Headstone %02d" % (i % 3 + 1)), x, y, 70)
        c.put(G("Crypt"), CX - 320, FY0 + 10, 230); c.put(G("Coffin"), CX + 330, FY0 - 10, 120)
        for x, y in ((FX0 + 60, RV - 120), (FX1 - 60, RV + 140), (CX - 330, RV + 520), (CX + 330, RV + 520)): c.put(G("Lantern"), x, y, 50)
        c.put(G("Skull"), CX + 120, RV + 180, 40); c.put(G("Bone"), CX - 150, RV + 230, 60)
        for x_ in (CX - 200, CX + 200): c.put(G("Stone fence 01"), x_, OT - 70, 200)
        c.put(G("Fire"), CX + 300, RV - 320, 60)
    elif k == "desert":
        D = lambda n: img(TD % 1 + n + ".png")
        c.put(D("decor_2"), CX - 330, FY0 + 10, 230); c.put(D("decor_1"), CX + 330, FY0 - 10, 170)
        for x, y, n, w in [(FX0 + 70, FY0 + 80, "stone_4", 90), (FX1 - 70, FY0 + 90, "stone_3", 70), (FX0 + 60, FY1 - 40, "stone_5", 90), (FX1 - 60, FY1 - 50, "stone_4", 80),
                           (CX - 260, RV - 250, "decor_11", 160), (CX + 260, RV + 280, "decor_12", 30), (FX0 + 140, RV + 260, "decor_4", 40), (FX1 - 140, RV - 260, "decor_5", 50)]:
            c.put(D(n), x, y, w)
        for x, y in ((FX0 + 160, RV - 330), (FX1 - 160, RV + 380)):
            c.put(img(SEA + "15.png"), x, y, 150)
        c.put(D("decor_3"), CX + 260, RV - 320, 50)
    elif k == "autumn":
        for x, y, n, w in [(FX0 + 50, FY0 + 60, "Bushes Small", 80), (FX1 - 50, FY0 + 70, "Rock 02", 60), (FX0 + 40, FY1 - 40, "Rock 03", 60), (FX1 - 50, FY1 - 50, "Tree Stump Tall", 70)]:
            c.put(P_SS(n), x, y, w)
        for x_ in (FX0 + 150, FX1 - 150):
            c.put(tint(P_SS("Bushes Large"), (220, 140, 50), 0.45), x_, RV - 330, 190); c.put(tint(P_SS("Bushes Large"), (230, 160, 60), 0.45), x_, RV + 420, 190)
        # 건초 더미
        for x, y in ((FX0 + 120, RV - 220), (FX1 - 120, RV + 260), (FX0 + 110, RV + 120)):
            hay = Image.new("RGBA", (180, 120), (0, 0, 0, 0)); hd = ImageDraw.Draw(hay)
            hd.ellipse((0, 20, 179, 119), fill=(196, 150, 60), outline=(120, 80, 30), width=5); hd.arc((20, 40, 160, 110), 200, 340, fill=(150, 105, 40), width=4)
            c.put(hay, x, y, 110)
        c.put(P_SS("Tent"), CX - 300, FY0 - 20, 200); c.put(P_SS("Campfire"), CX + 320, FY0 - 10, 120)
        c.put(P_SS("Windmill"), 200, BAR + 40, 330); c.put(P_SS("Wooden Cart"), W - 210, BAR + 20, 200)
    elif k == "swamp":
        S = lambda n: img(TD % 4 + n + ".png")
        c.put(S("decor_1"), CX - 330, FY0 + 10, 230); c.put(S("decor_2"), CX + 330, FY0 - 10, 200)
        for x, y, n, w in [(FX0 + 70, FY0 + 90, "stone_4", 90), (FX1 - 70, FY0 + 80, "stone_5", 60), (FX0 + 60, FY1 - 40, "decor_4", 40), (FX1 - 60, FY1 - 50, "stone_4", 80),
                           (CX - 250, RV - 230, "decor_5", 60), (CX + 260, RV + 250, "decor_3", 40)]:
            c.put(S(n), x, y, w)
        for x, y in ((FX0 + 160, RV - 320), (FX1 - 160, RV + 380)):   # 늪 웅덩이
            pool = Image.new("RGBA", (300, 150), (0, 0, 0, 0)); pd = ImageDraw.Draw(pool)
            pd.ellipse((0, 0, 299, 149), fill=(60, 80, 40)); pd.ellipse((14, 12, 285, 137), fill=(80, 120, 80)); pd.ellipse((70, 50, 120, 70), fill=(140, 190, 120))
            c.put(pool, x, y + 75, 240); OBST.append((x, y, 110, 54))
    elif k == "crystal":
        Cr = lambda n: img(TD % 2 + n + ".png")
        for x, y, n, w in [(FX0 + 70, FY0 + 90, "decor_2", 50), (FX1 - 70, FY0 + 80, "decor_3", 50), (FX0 + 60, FY1 - 40, "decor_4", 50), (FX1 - 60, FY1 - 50, "decor_5", 50),
                           (CX - 250, RV - 230, "decor_6", 50), (CX + 260, RV + 250, "decor_2", 60), (FX0 + 140, RV + 250, "decor_15", 90), (FX1 - 140, RV - 260, "decor_8", 90)]:
            c.put(Cr(n), x, y, w)
        c.put(Cr("decor_1"), CX - 330, FY0 + 10, 200); c.put(Cr("decor_14"), CX + 330, FY0 - 10, 120)
        for x, y in ((FX0 + 160, RV - 330), (FX1 - 160, RV + 380)): c.put(Cr("decor_14"), x, y, 120)
    elif k == "coast":
        # 위 = 바다 위 모래톱 길 (탑 · 성 자리) + 나무 다리
        for lx in L:
            c.put(img(SEA + "17.png"), lx, ET + 160, 260); c.put(img(SEA + "18.png"), lx, ET + 380, 230)
        c.put(img(SEA + "21.png"), CX, EK + 260, 300)
        c.put(img(SEA + "13.png"), CX - 260, RV - 120, 130); c.put(img(SEA + "13.png"), CX + 260, RV - 120, 130)
        c.put(img(SEA + "09.png"), CX + 120, RV - 330, 110)   # 문어
        c.put(img(SEA + "07.png"), CX - 120, RV + 260, 120); c.put(img(SEA + "06.png"), CX - 40, RV + 280, 80)
        c.put(img(SEA + "11.png"), FX0 + 120, RV + 280, 140); c.put(img(SEA + "24.png"), FX1 - 120, RV + 300, 120)
        for x, y in ((FX0 + 140, RV + 420), (FX1 - 140, RV + 440)): c.put(img(SEA + "15.png"), x, y, 160)
        c.put(img(SEA + "12.png"), 160, BAR + 40, 220); c.put(img(SEA + "10.png"), W - 190, BAR + 50, 200)
    elif k == "sea":
        # 섬 사슬 전장 + 나무 다리
        for lx in L:
            c.put(img(SEA + "22.png"), lx, ET + 170, 280); c.put(img(SEA + "17.png"), lx, ET + 390, 250)
            c.put(img(SEA + "21.png"), lx, OT - 150, 280); c.put(img(SEA + "18.png"), lx, OT + 40, 250)
        c.put(img(SEA + "23.png"), CX, RV - 210, 230); c.put(img(SEA + "19.png"), CX, RV + 250, 230)
        for y in (ET + 230, OT - 60):
            for side in (-1, 1): c.put(img(SEA + "14.png").rotate(90, expand=True), CX + side * 140, y, 160)
        c.put(img(SEA + "09.png"), FX0 + 60, RV - 40, 120); c.put(img(SEA + "08.png"), FX1 - 60, RV + 40, 120)
        c.put(img(SEA + "06.png"), CX, RV - 240, 80); c.put(img(SEA + "07.png"), CX, RV + 230, 100)
        for x, y in ((CX - 120, RV + 250), (CX + 130, RV - 210)): c.put(img(SEA + "16.png"), x, y, 120)


def castles(c, th):
    TWR = lambda n, l: img(TW + "%s - Level %d.png" % (n, l))
    cr = th["castle_r"]
    out = []
    # 적 (위)
    if cr == "wooden":
        out.append(("r", CX, EK, c.put(TWR("Wooden Watchtower", 4), CX, EK + 140, 340)))
        for x in L: out.append(("r", x, ET, c.put(TWR("Wooden Watchtower", 3), x, ET + 110, 230)))
    elif cr == "dark":
        out.append(("r", CX, EK, c.put(TWR("Debuff Magic Tower", 4), CX, EK + 140, 300)))
        for x in L: out.append(("r", x, ET, c.put(TWR("Debuff Magic Tower", 1), x, ET + 110, 200)))
    elif cr == "ice":
        Bd = lambda n: img(SN + "Buildings/Top-Down Snowy Tileset_Building - %s.png" % n)
        out.append(("r", CX, EK, c.put(Bd("Castle"), CX, EK + 150, 330)))
        for x in L: out.append(("r", x, ET, c.put(Bd("Castle Tower Front"), x, ET + 110, 180)))
    elif cr == "ship":   # 해적선: 큰 배 = 성, 작은 배 = 탑
        ship = img(SEA + "04.png").rotate(180, expand=True)
        out.append(("r", CX, EK, c.put(ship, CX, EK + 210, 330)))
        for x in L: out.append(("r", x, ET, c.put(img(SEA + "05.png").rotate(180, expand=True), x, ET + 140, 190)))
    # 우리 (아래)
    if th.get("castle_b") == "ship":
        for x in L: out.append(("b", x, OT, c.put(img(SEA + "03.png"), x, OT + 130, 190)))
        out.append(("b", CX, OK, c.put(img(SEA + "01.png"), CX, OK + 200, 330)))
    else:
        for x in L: out.append(("b", x, OT, c.put(TWR("Brick Watchtower", 3), x, OT + 110, 230)))
        out.append(("b", CX, OK, c.put(TWR("Brick Watchtower", 4), CX, OK + 140, 340)))
    return out


def hp_bars(c, blds):
    d = c.d
    for team, x, y, h in blds:
        col = (236, 70, 90) if team == "r" else (70, 160, 240)
        hp = 2400 if x == CX else 1512
        if team == "r": yy = y + 150 if x == CX else y + 130
        else: yy = y - 200 if x == CX else y - 140
        X = int(WX(x, yy))
        d.polygon([(X - 110, yy + 2), (X - 100, yy - 6), (X - 90, yy + 2), (X - 80, yy - 6), (X - 70, yy + 2), (X - 70, yy + 38), (X - 110, yy + 38)], fill=(250, 200, 40), outline=(90, 60, 20))
        d.text((X - 99, yy), "2", font=F(32), fill=(90, 60, 20))
        d.rounded_rectangle((X - 64, yy, X + 120, yy + 34), 10, fill=(40, 32, 28))
        d.rounded_rectangle((X - 60, yy + 4, X - 60 + int(176 * (hp / 2400 if x == CX else 0.85)), yy + 30), 8, fill=col)
        d.text((X - 56, yy - 8), str(hp), font=F(36), fill=(255, 255, 255), stroke_width=4, stroke_fill=(40, 32, 28))


def unit_imgs(th):
    T = lambda n, l: img(glob.glob(BS + f"Troops/{n}/{n} Lv{l}/Idle/*.png")[0])
    E = lambda n: img(glob.glob(BS + f"Enemies/E{n}/Idle/*.png")[0])
    ours = [T("Guard", 1), T("Swordman", 0), T("Paladin", 2), T("Pikeman", 1), T("Archer", 0), T("Mage", 2)]
    e = th["enemy"]
    if e == "goblin": theirs = [E(6), E(1), E(4), E(7), E(2), E(3)]
    elif e == "skeleton": theirs = [E(15), E(9), E(11), E(14), E(13), E(12)]
    else:
        pir = []
        for who in ("Pirate", "Thief", "Rogue", "Pirate", "Thief", "Rogue"):
            fs = sorted(glob.glob(PK + "pirates/%s/PNG/PNG Sequences/Idle/*.png" % who))
            pir.append(img(fs[0]).transpose(Image.FLIP_LEFT_RIGHT))
        theirs = pir
    return ours, theirs


def units(c, th):
    ours, theirs = unit_imgs(th)
    U = []
    scale_e = 0.8 if th["enemy"] != "pirate" else 0.42
    rs = [(L[1] + 20, RV - 150, 0.8), (L[0] + 40, RV - 170, 0.7), (L[0] + 190, RV - 330, 1), (L[0] + 10, RV + 230, 0.5), (L[0] + 150, RV + 280, 1), (L[1] - 40, RV + 250, 0.4)]
    bs = [(L[0] + 40, RV + 420, 0.9), (L[0] + 220, RV + 470, 1), (L[1] + 10, RV + 190, 0.7), (CX - 60, RV + 300, 1), (L[1] + 90, OT - 120, 1), (L[0] - 90, OT - 110, 0.6)]
    for im, (x, y, hp) in zip(theirs, rs): U.append((y, x, "r", hp, im, scale_e))
    for im, (x, y, hp) in zip(ours, bs): U.append((y, x, "b", hp, im, 0.8))
    if len(LY(th).get("crossings", [])) == 1:   # 다리가 하나면 유닛도 가운데로 모임
        U = [(y, CX + (x - CX) * 0.45, t, hp, im, s) for y, x, t, hp, im, s in U]
    for y, x, team, hp, im, s in sorted(U, key=lambda u: u[0]):
        k = s * UPERSP(y)
        im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
        X = int(WX(x, y))
        col = (70, 160, 240) if team == "b" else (236, 70, 90)
        rw = int(min(max(im.width * 0.6, 60), 220))
        r = Image.new("RGBA", (rw + 30, 32), (0, 0, 0, 0)); ImageDraw.Draw(r).ellipse((2, 2, rw + 27, 29), fill=(0, 0, 0, 50), outline=col + (230,), width=5)
        c.g.alpha_composite(r, (int(X - r.width / 2), int(y - 18))); c.g.alpha_composite(im, (int(X - im.width / 2), int(y - im.height)))
        bw = 80; yb = y - im.height - 16
        c.d.rounded_rectangle((X - bw / 2 - 3, yb, X + bw / 2 + 3, yb + 14), 5, fill=(40, 32, 28)); c.d.rounded_rectangle((X - bw / 2, yb + 3, X - bw / 2 + int(bw * hp), yb + 11), 4, fill=col)


def weather(g, th, rnd):
    w = th["weather"]
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(lay)
    if w == "snow":
        for _ in range(420):
            x, y, r = rnd.randrange(W), rnd.randrange(BAR), rnd.choice([3, 4, 5, 7])
            d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, rnd.randrange(150, 240)))
        g.alpha_composite(lay)
        cold = Image.new("RGBA", (W, H), (190, 220, 255, 26)); g.alpha_composite(cold)
    elif w == "embers":
        for _ in range(160):
            x, y, r = rnd.randrange(W), rnd.randrange(BAR), rnd.choice([3, 4, 6])
            d.ellipse((x - r, y - r, x + r, y + r), fill=(255, rnd.randrange(120, 220), 40, rnd.randrange(150, 240)))
        g.alpha_composite(lay.filter(ImageFilter.GaussianBlur(1)))
        g.alpha_composite(Image.new("RGBA", (W, H), (120, 30, 0, 22)))
    elif w == "fog":
        for _ in range(9):
            x, y = rnd.randrange(W), rnd.randrange(200, BAR - 200)
            d.ellipse((x - 380, y - 90, x + 380, y + 90), fill=(220, 225, 240, 60))
        g.alpha_composite(lay.filter(ImageFilter.GaussianBlur(40)))
        g.alpha_composite(Image.new("RGBA", (W, H), (40, 30, 70, 30)))
    elif w == "leaves":
        for _ in range(90):
            x, y = rnd.randrange(W), rnd.randrange(BAR)
            c = rnd.choice([(230, 120, 40), (240, 180, 50), (200, 80, 40)])
            a = rnd.random() * 6
            d.polygon([(x, y), (x + 14 * math.cos(a), y + 14 * math.sin(a)), (x + 6 * math.cos(a + 1.5), y + 6 * math.sin(a + 1.5))], fill=c + (230,))
        g.alpha_composite(lay)
    elif w == "heat":
        g.alpha_composite(Image.new("RGBA", (W, H), (255, 200, 120, 18)))
    elif w == "sparkle":
        for _ in range(120):
            x, y = rnd.randrange(W), rnd.randrange(BAR)
            r = rnd.choice([4, 6, 9])
            d.polygon([(x, y - r), (x + r / 3, y), (x, y + r), (x - r / 3, y)], fill=(200, 240, 255, 220))
            d.polygon([(x - r, y), (x, y - r / 3), (x + r, y), (x, y + r / 3)], fill=(200, 240, 255, 220))
        g.alpha_composite(lay)
    elif w == "clouds":
        def cloud(sc):
            cl = Image.new("RGBA", (int(520 * sc), int(260 * sc)), (0, 0, 0, 0)); cd = ImageDraw.Draw(cl)
            for dy, col in ((0.06, (205, 215, 230)), (0, (255, 255, 255))):
                for bx, by, r in [(0.18, 0.62, 0.17), (0.35, 0.42, 0.22), (0.58, 0.38, 0.25), (0.78, 0.58, 0.18), (0.5, 0.66, 0.2)]:
                    R = r * cl.width * 0.5; X = bx * cl.width; Y = (by + dy) * cl.height
                    cd.ellipse((X - R, Y - R, X + R, Y + R), fill=col + (235,))
            return cl
        for cx, cy, sc in ((CX + 250, P(.36 + DY), 1.6), (CX - 380, P(.70), 1.3)):
            sh = cloud(sc); a = np.array(sh); a[..., :3] = (20, 40, 20); a[..., 3] = (a[..., 3] > 0) * 55
            sh = Image.fromarray(a).filter(ImageFilter.GaussianBlur(14)); g.alpha_composite(sh, (int(cx - sh.width / 2), int(cy - sh.height / 2)))
        c = cloud(1.0); g.alpha_composite(c, (W - 200 - c.width // 2, P(.03) - c.height // 2))


def hud(c, th):
    d = c.d
    d.text((90, 62), "9:41", font=F(46), fill=(255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0))
    d.rounded_rectangle((W // 2 - 190, 36, W // 2 + 190, 140), 52, fill=(0, 0, 0))
    y0 = 200
    nm = {"goblin": "고블린 족장", "skeleton": "해골 군주", "pirate": "해적 선장"}[th["enemy"]]
    d.text((40, y0), nm, font=F(58), fill=(255, 110, 120), stroke_width=6, stroke_fill=(50, 20, 30))
    d.text((40, y0 + 76), th["name"] + ("  ·  " + LY(th)["label"] if LY(th).get("label") else ""), font=F(34), fill=(255, 255, 255), stroke_width=5, stroke_fill=(30, 30, 30))
    d.rounded_rectangle((W - 300, y0 - 10, W - 30, y0 + 140), 18, fill=(20, 20, 24), outline=(255, 255, 255), width=3)
    d.text((W - 245, y0), "남은 시간", font=F(32), fill=(220, 220, 220)); d.text((W - 262, y0 + 42), "1:48", font=F(78), fill=(255, 255, 255))
    for i, (col, t) in enumerate([((236, 70, 90), "0"), ((70, 160, 240), "1")]):
        yy = RV - 110 + i * 120
        d.rounded_rectangle((20, yy, 110, yy + 90), 16, fill=(20, 20, 24), outline=col, width=5); d.text((48, yy + 10), t, font=F(60), fill=col)


def build(th, out):
    rnd = random.Random(hash(th["id"]) & 0xffff)
    base, seaflag = draw_base(th)
    g = warp(base)
    c = Canvas(g)
    if th["river"] not in ("sea", "shore"): bridges(c, th)
    else:
        if th["river"] == "shore":
            for lx in L: c.put(img(SEA + "14.png"), lx, RV + 160, 150)
    border(c, th, rnd)
    props(c, th, rnd)
    blds = castles(c, th)
    units(c, th)
    weather(g, th, rnd)
    hp_bars(c, blds)
    hud(c, th)
    # 아래 덱(카드 8장 · 마나 · 자동)
    bot = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(bot).rectangle((0, BAR + 80, W, H), fill=(18, 14, 26, 255))
    gr = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gr)
    for i in range(160): gd.line((0, BAR - 80 + i, W, BAR - 80 + i), fill=(18, 14, 26, int(255 * i / 160)))
    g.alpha_composite(gr); g.alpha_composite(bot)
    g.alpha_composite(Image.open(os.path.join(HERE, "deck_layer.png")))
    g.convert("RGB").save(out)


if __name__ == "__main__":
    os.makedirs(os.path.join(HERE, "out"), exist_ok=True)
    which = sys.argv[1:] or [t["id"] for t in THEMES]
    for th in THEMES:
        if th["id"] in which:
            build(th, os.path.join(HERE, "out", "%02d_%s.png" % (THEMES.index(th) + 1, th["id"])))
            print("ok", th["id"])
