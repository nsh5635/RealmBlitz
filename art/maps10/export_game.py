# 맵 8종을 게임용으로 내보내기: 평면 배경 그림(원근 없음, 성 · 탑 · 유닛 · HUD 없음) + 맵 데이터(stage_33~40.lua)
# 그림 좌표 = 게임 세로 화면 좌표 × K (위 = 적군). 월드 좌표: x = 전장 길이(0 아군 → 944 적군), y = 가로(0~720)
#   그림 u = 월드 y × K,  그림 v = (944 - 월드 x) × K
import os, sys, math
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build as B

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
MW, MH = 944, 720
K = 1320 / 720.0

def wx2v(x): return (MW - x) * K
def wy2u(y): return y * K

# 게임 기하로 바꿈 (원근 없음)
B.W, B.H = 1320, round(MW * K)
B.CX = B.W // 2
B.L = [round(wy2u(195)), round(wy2u(525))]
B.EK, B.ET, B.RV, B.OT, B.OK = round(wx2v(852)), round(wx2v(694)), round(wx2v(472)), round(wx2v(250)), round(wx2v(92))
B.FX0, B.FX1 = round(wy2u(70)), round(wy2u(650))
B.FY0, B.FY1 = 40, B.H - 40
B.BAR = B.H - 60
B.SXF = lambda y: 1.0
B.PERSP = lambda y: 1.0
B.UPERSP = lambda y: 1.0
B.LAYOUTS = B.make_layouts()
B.field_mask = lambda: Image.new("L", (B.W, B.H), 255)


def border_game(c, th, rnd):
    """양옆 띠에만 나무 (전장 밖, 월드 y < 70 · > 650)"""
    if th["trees"] == "sea": return
    T = B.trees_for(th["trees"])
    bw = {"summer": 150, "snow": 130, "lava": 90, "graveyard": 150, "desert": 120, "autumn": 150, "swamp": 160, "crystal": 110}.get(th["trees"], 140)
    spots = []
    for y in range(-30, B.H + 120, 80):
        spots.append((rnd.randrange(-20, 40), y)); spots.append((rnd.randrange(B.W - 40, B.W + 20), y))
        spots.append((rnd.randrange(60, 110), y + 40)); spots.append((rnd.randrange(B.W - 110, B.W - 60), y + 40))
    for x, y in sorted(spots, key=lambda p: p[1]):
        c.put(rnd.choice(T), x, y, bw * rnd.choice([0.75, 0.85, 0.95]), flip=rnd.random() < 0.5)


def blocks_for(th):
    """통과 불가 칸: 강(다리 자리 빼고) · 연못 · 웅덩이 → 월드 사각형 목록 (8px 격자를 줄 단위로 합침)"""
    lay = B.LY(th)
    m = Image.new("L", (B.W, B.H), 0)
    d = ImageDraw.Draw(m)
    if lay.get("river") != "none" and th["river"] in B.RIVER:
        RH = 74 + 24
        top = [(x, B.river_y(th, x) - RH // 2) for x in range(-20, B.W + 40, 20)]
        bot = [(x, B.river_y(th, x) + RH // 2) for x in range(B.W + 40, -40, -20)]
        if lay.get("island"):
            IR = lay["island"]
            top = [(x, y - 70 * max(0, 1 - abs(x - B.CX) / (IR + 80))) for x, y in top]
            bot = [(x, y + 70 * max(0, 1 - abs(x - B.CX) / (IR + 80))) for x, y in bot]
        d.polygon(top + bot, fill=255)
        if lay.get("island"):
            IR = lay["island"]
            d.ellipse((B.CX - IR, B.RV - 95, B.CX + IR, B.RV + 95), fill=0)
        for x, bw, yo, ln in lay.get("crossings", []):
            yc = B.river_y(th, x) + yo
            hh = 100 * ln if lay.get("island") else 120
            d.rectangle((x - bw / 2 + 8, yc - hh, x + bw / 2 - 8, yc + hh), fill=0)
    if lay.get("pond"):
        rx, ry = lay["pond"]
        d.ellipse((B.CX - rx, B.RV - ry, B.CX + rx, B.RV + ry), fill=255)
    for x, y, rx, ry in B.OBST:
        d.ellipse((x - rx, y - ry, x + rx, y + ry), fill=255)
    G = 8
    px = m.load()
    rects = []
    open_runs = {}
    for wxi in range(0, MW, G):           # 월드 x 줄마다
        runs = []
        wy = 0
        while wy < MH:
            u, v = wy2u(wy + G / 2), wx2v(wxi + G / 2)
            if 0 <= u < B.W and 0 <= v < B.H and px[int(u), int(v)] > 0:
                start = wy
                while wy < MH:
                    u, v = wy2u(wy + G / 2), wx2v(wxi + G / 2)
                    if not (0 <= u < B.W and 0 <= v < B.H and px[int(u), int(v)] > 0): break
                    wy += G
                runs.append((start, wy))
            else:
                wy += G
        nxt = {}
        for r in runs:
            if r in open_runs:
                nxt[r] = open_runs.pop(r)
            else:
                nxt[r] = wxi
        for r, x0 in open_runs.items(): rects.append((x0, r[0], wxi - x0, r[1] - r[0]))
        open_runs = nxt
    for r, x0 in open_runs.items(): rects.append((x0, r[0], MW - x0, r[1] - r[0]))
    rects += [(0, 0, MW, 70), (0, 650, MW, 70)]
    return rects


MAPS = [  # (번호, 테마 id, 난이도, 상대 종족, 상대 성 모양, 날씨)
    (33, "summer", "normal", "goblin", "wooden", "clear"),
    (34, "snow", "normal", "skeleton", "ice", "snow"),
    (35, "lava", "hard", "goblin", "dark", "clear"),
    (36, "graveyard", "hard", "skeleton", "dark", "rain"),
    (37, "desert", "normal", "goblin", "wooden", "clear"),
    (38, "autumn", "normal", "goblin", "wooden", "leaves"),
    (39, "swamp", "hard", "skeleton", "dark", "rain"),
    (40, "crystal", "hard", "skeleton", "dark", "clear"),
]


def export(num, tid, diff, race, style, weather):
    th = next(t for t in B.THEMES if t["id"] == tid)
    B.OBST.clear()
    import random
    rnd = random.Random(hash(tid) & 0xffff)
    base, _ = B.draw_base(th)
    c = B.Canvas(base)
    B.bridges(c, th)
    border_game(c, th, rnd)
    B.props(c, th, rnd)
    os.makedirs(os.path.join(GAME, "art/maps_v3"), exist_ok=True)
    rel = "art/maps_v3/%d_%s.png" % (num, tid)
    base.convert("RGB").resize((720 * 3 // 2, round(MW * 1.5)), Image.LANCZOS).save(os.path.join(GAME, rel), optimize=True)
    blocks = blocks_for(th)
    lay = B.LY(th)
    blk = ", ".join("{ x = %d, y = %d, w = %d, h = %d }" % r for r in blocks)
    lua = f'''-- Realm Blitz 스테이지 맵 {num}: {th["name"]} ({diff}) — v0.32.0 크래프트픽스 아트 맵 (art/maps10/export_game.py로 만듦)
-- 가운데 길: {lay.get("label", "")}
-- blocks = 통과 불가 사각형 (강 · 연못 · 웅덩이 · 좌우 가장자리), 월드 좌표
return {{
  id = {num},
  name = "{th["name"]}",
  difficulty = "{diff}",
  style = "{tid}",
  desc = "{lay.get("label", "")}",
  mapW = 944,
  tileColor = 1,
  clouds = 0,
  playerGoldBonus = 20,
  enemyGoldBonus = 0,
  enemyBaseHpMult = 1.0,
  enemyRace = "{race}",
  enemyCastle = "{style}",
  bgImage = "{rel}",
  bgPortrait = "{rel}",
  blocks = {{ {blk} }},
  blueBasePos = {{ x = 92, y = 360 }},
  redBasePos = {{ x = 852, y = 360 }},
  blueMinePos = {{ x = 96, y = 612 }},
  redMinePos = {{ x = 848, y = 612 }},
  blueDefenseSpot = {{ x = 250, y = 195 }},
  redDefenseSpot = {{ x = 694, y = 195 }},
  blueDefenseSpot2 = {{ x = 250, y = 525 }},
  redDefenseSpot2 = {{ x = 694, y = 525 }},
  towers = 2,
  blueSlots = {{ {{ x = 190, y = 268 }}, {{ x = 190, y = 452 }}, {{ x = 340, y = 290 }}, {{ x = 340, y = 430 }}, {{ x = 385, y = 360 }} }},
  redSlots = {{ {{ x = 754, y = 268 }}, {{ x = 754, y = 452 }}, {{ x = 604, y = 290 }}, {{ x = 604, y = 430 }}, {{ x = 559, y = 360 }} }},
  trees = {{ }},
  rocks = {{ }},
  bushes = {{ }},
  rivers = {{ }},
  ponds = {{ }},
  sheep = {{ }},
  decos = {{ }}
}}
'''
    open(os.path.join(GAME, "maps/stage_%02d.lua" % num), "w").write(lua)
    # 확인용: 그림 위에 막힌 칸 표시
    chk = base.convert("RGBA")
    ov = Image.new("RGBA", chk.size, (0, 0, 0, 0)); od = ImageDraw.Draw(ov)
    for x, y, w, h in blocks:
        u0, u1 = wy2u(y), wy2u(y + h); v0, v1 = wx2v(x + w), wx2v(x)
        od.rectangle((u0, v0, u1, v1), fill=(255, 0, 0, 70))
    chk.alpha_composite(ov)
    chk.convert("RGB").resize((440, round(B.H / 3))).save("/tmp/chk_%d.png" % num)
    print(num, tid, len(blocks), "blocks")


if __name__ == "__main__":
    for m in MAPS: export(*m)
