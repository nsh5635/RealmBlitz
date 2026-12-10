# v0.28 세로 맵 10종: 배치 가이드(단색 그림) + 맵 데이터 생성
# 기존 에셋은 쓰지 않음. 가이드 = 우리가 직접 칠한 단색 배치도 → 노트북 ComfyUI(Z-Image)가 이 배치를 따라 그림을 그림.
# 통과 불가 구역(blocks)은 이 배치도와 같은 좌표에서 계산하므로 그림과 충돌이 맞음.
# 좌표: 세로 P(px 0..720, py 0..L, 위 = 적군) ↔ 월드 W(wx = L - py, wy = px), L = 944
import os, random, math, sys
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
L = 944                                 # v0.29.1 전장 길이 (화면 위·아래 HUD 사이에 꽉 참)
GW, GH = 736, 960                       # 가이드·그림 크기 (16의 배수, 세로 비율 ≈ 720:944)
SX, SY = GW / 720, GH / L
RIV0, RIV1 = 432, 512
BL, BR_ = 70, 650                        # 좌우 가장자리 (막힘)
BT, BB = 24, L - 24                        # 위아래 가장자리 (그림만, 막지 않음)

def hx(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

# 월드 좌표 (wx = 길이 방향, 아군 0 → 적군 L)
_B = dict(BasePos=(92, 360), MinePos=(96, 612), DefenseSpot=(250, 195), DefenseSpot2=(250, 525),
          Slots=[(190, 268), (190, 452), (340, 290), (340, 430), (385, 360)])
def _mir(p): return (L - p[0], p[1])
BASE = {}
for k, v in _B.items():
    BASE["blue" + k] = v if k != "Slots" else list(v)
    BASE["red" + k] = _mir(v) if k != "Slots" else [_mir(p) for p in v]

STYLE = ("Top-down 2D strategy game battlefield map, vertical portrait layout, polished hand-painted HD pixel art like a bright mobile RTS, "
         "viewed straight from above, soft warm light, rich detail, readable open ground in the middle. ")
NEG = "buildings, castle, tower, house, square platform, stone tiles, characters, people, text, letters, ui, frame, blurry, photo, 3d render"

# id, key, 이름, 난이도, 설명, 날씨, 땅색, 가장자리색, 강색, 다리[(cx,w)], 다리색, 장애물[], 프롬프트
MAPS = [
 (23, "forest", "숲속 아레나", "normal", "나무로 둘러싸인 기본 맵 · 다리 2개", "clear", "6cb544", "2f5a2a", "3f9fd0", [(195, 90), (525, 90)], "8b5a32", [],
  "Lush green grass meadow with small flowers and worn dirt patches, dense pine and oak forest along the left and right edges, a clear blue stream with two wooden plank bridges."),
 (24, "fairy", "요정 마을", "normal", "버섯과 꽃이 핀 요정 숲 · 다리 2개", "leaves", "7fc45a", "a0509a", "6c8ff0", [(195, 90), (525, 90)], "8b5a32", [],
  "Magical fairy forest meadow with colorful flowers and glowing sparkles, giant red and purple mushrooms and pink blossom trees along the left and right edges, a sparkling lilac-blue stream with two wooden bridges decorated with vines."),
 (25, "snow", "설산 고개", "normal", "눈 덮인 고개와 얼음 강 · 다리 2개", "snow", "e8eef6", "8aa0c4", "a9dcf0", [(195, 90), (525, 90)], "8b5a32", [],
  "Snowy mountain pass covered in soft white snow with footprints and small ice patches, snow-covered pine trees and grey boulders along the left and right edges, a frozen pale blue icy river with two wooden bridges dusted with snow."),
 (26, "beach", "해변 항구", "normal", "모래사장과 바다 · 다리 2개", "clear", "e8c88a", "2f9fd0", "2f9fd0", [(195, 90), (525, 90)], "8b5a32", [],
  "Sunny sandy beach with shells and small tide pools, turquoise sea waves and palm trees along the left and right edges, a sea channel crossing the middle with two wooden pier bridges."),
 (27, "autumn", "가을 호박밭", "normal", "호박과 낙엽 · 다리 2개", "leaves", "c8a048", "b8541c", "3f9fd0", [(195, 90), (525, 90)], "8b5a32", [],
  "Autumn farmland with golden grass, fallen orange leaves and small pumpkin patches, orange and red autumn trees along the left and right edges, a blue stream with two wooden bridges."),
 (28, "desert", "사막 오아시스", "normal", "모래 언덕과 오아시스 · 다리 2개", "clear", "e0c070", "a8783c", "3fc0c0", [(195, 90), (525, 90)], "c08a4f", [],
  "Golden desert sand with dunes, dry shrubs and bleached bones, red sandstone cliffs and cacti along the left and right edges, a turquoise oasis river with palm trees on its banks and two wooden bridges."),
 (29, "lava", "용암 지대", "hard", "용암 강 · 가운데 다리 1개 · 용암 웅덩이 4개", "lightning", "4a3a3a", "1e1418", "e84a1c", [(360, 110)], "5a5e6a",
  [("pool", 205, 360, 40), ("pool", 515, 360, 40), ("pool", 205, 584, 40), ("pool", 515, 584, 40)],
  "Volcanic wasteland of dark cracked ash rock with glowing red cracks, jagged black volcanic rocks and dead burnt trees along the left and right edges, a river of glowing molten lava crossing the middle with one wide stone bridge in the center, four bubbling round lava pools."),
 (30, "grave", "공동묘지", "hard", "독 늪 · 좁은 다리 2개 · 묘비", "thunderrain", "4a5058", "1c1a2c", "4c8a2a", [(195, 80), (525, 80)], "6a5a4a",
  [("tomb", 202, 133, 16), ("tomb", 301, 320, 16), ("tomb", 501, 744, 16), ("tomb", 560, 890, 16), ("tomb", 137, 890, 16)],
  "Spooky graveyard with dark muddy grass and fog, dead twisted trees and black iron fences along the left and right edges, a toxic green poison swamp river crossing the middle with two old rotten wooden bridges, a few grey tombstones and crosses scattered on the ground."),
 (31, "icefort", "얼음 성채", "hard", "양 끝 다리만 · 강가 얼음 기둥 2개", "blizzard", "d8e4f2", "5a7aa8", "5a9cff", [(110, 80), (610, 80)], "8b5a32",
  [("wall", 248, 385, 298, 530), ("wall", 422, 385, 472, 530)],
  "Frozen fortress ground of packed snow and blue ice, icy cliffs and frosted pine trees along the left and right edges, a deep blue freezing river crossing the middle with two wooden bridges only at the far left and far right, two tall translucent blue ice crystal pillars standing in the center on both sides of the river."),
 (32, "crystal", "수정 늪", "hard", "좁은 다리 3개 · 수정 바위", "rain", "2e4a5a", "1c3040", "5a3a9a", [(150, 60), (360, 60), (570, 60)], "8b5a32",
  [("rock", 470, 359, 22), ("rock", 258, 566, 22)],
  "Mystical dark swamp with teal moss and glowing purple crystals, dark crystal cliffs and twisted swamp trees along the left and right edges, a glowing violet swamp river crossing the middle with three narrow wooden bridges, large purple crystal clusters on the ground."),
]

def guide(m):
    (mid, key, name, diff, desc, weather, gcol, bcol, rcol, bridges, brc, obs, prompt) = m
    rng = random.Random(mid)
    im = Image.new("RGB", (GW, GH), hx(gcol)); d = ImageDraw.Draw(im)
    def R(x0, y0, x1, y1, c): d.rectangle([x0 * SX, y0 * SY, x1 * SX, y1 * SY], fill=c)
    def E(cx, cy, rx, ry, c): d.ellipse([(cx - rx) * SX, (cy - ry) * SY, (cx + rx) * SX, (cy + ry) * SY], fill=c)
    # 땅 얼룩
    g = hx(gcol)
    for _ in range(220):
        x, y = rng.randrange(720), rng.randrange(L); r = rng.randrange(8, 30); k = rng.choice([-14, 12])
        E(x, y, r, r * 0.6, tuple(max(0, min(255, v + k)) for v in g))
    # 가장자리
    b = hx(bcol)
    R(0, 0, BL, L, b); R(BR_, 0, 720, L, b)
    R(0, 0, 720, BT, b); R(0, BB, 720, L, b)
    for _ in range(160):
        side = rng.random() < 0.5; x = rng.randrange(BL - 20, BL + 18) if side else rng.randrange(BR_ - 18, BR_ + 20)
        y = rng.randrange(0, L); r = rng.randrange(14, 30)
        E(x, y, r, r, tuple(max(0, v - 18) for v in b) if rng.random() < 0.5 else b)
    # 강
    rc = hx(rcol); R(0, RIV0, 720, RIV1, rc)
    for _ in range(40):
        x = rng.randrange(720); E(x, rng.randrange(RIV0 + 10, RIV1 - 10), rng.randrange(10, 30), 4, tuple(min(255, v + 40) for v in rc))
    # 다리
    for cx, w in bridges:
        R(cx - w / 2, RIV0 - 16, cx + w / 2, RIV1 + 16, hx(brc))
        for k in range(int((RIV1 - RIV0 + 32) / 14)):
            y = RIV0 - 16 + k * 14; d.line([((cx - w / 2) * SX, y * SY), ((cx + w / 2) * SX, y * SY)], fill=tuple(max(0, v - 50) for v in hx(brc)), width=2)
    # 장애물
    for o in obs:
        if o[0] == "pool":
            _, x, y, r = o; E(x, y, r + 6, r * 0.75 + 5, (40, 24, 24)); E(x, y, r, r * 0.75, rc); E(x, y, r * 0.5, r * 0.35, (255, 200, 60))
        elif o[0] == "wall":
            _, x0, y0, x1, y1 = o
            col = (190, 230, 250) if key == "icefort" else (150, 150, 165)
            R(x0, y0, x1, y1, col)
            if key == "grave":
                for x in range(int(x0) + 8, int(x1) - 8, 30): E(x + 8, (y0 + y1) / 2, 11, 15, (110, 110, 125))
        elif o[0] == "tomb":
            _, x, y, r = o; E(x, y, r, r * 1.2, (150, 150, 165))
        elif o[0] == "rock":
            _, x, y, r = o; d.polygon([((x - r) * SX, (y + r * 0.6) * SY), (x * SX, (y - r * 1.4) * SY), ((x + r) * SX, (y + r * 0.6) * SY)], fill=(176, 122, 255))
    return im.filter(ImageFilter.GaussianBlur(1.2))

def blocks(m):
    (mid, key, name, diff, desc, weather, gcol, bcol, rcol, bridges, brc, obs, prompt) = m
    bl = [(0, 0, BL, L), (BR_, 0, 720 - BR_, L)]
    gaps = sorted((cx - w / 2 + 6, cx + w / 2 - 6) for cx, w in bridges)
    cur = BL
    for a, bb in gaps + [(BR_, BR_)]:
        if a > cur: bl.append((cur, RIV0 + 6, a - cur, RIV1 - RIV0 - 12))
        cur = max(cur, bb)
    for o in obs:
        if o[0] == "pool": _, x, y, r = o; bl.append((x - r + 4, y - r * 0.75 + 3, (r - 4) * 2, (r * 0.75 - 3) * 2))
        elif o[0] == "wall": _, x0, y0, x1, y1 = o; bl.append((x0, y0, x1 - x0, y1 - y0))
        else: _, x, y, r = o; bl.append((x - r, y - r, r * 2, r * 2))
    return bl

def lua_rects(rs):
    return "{ " + ", ".join("{ x = %d, y = %d, w = %d, h = %d }" % (round(L - (py + h)), round(px), round(h), round(w)) for (px, py, w, h) in rs) + " }"
def lua_pt(p): return "{ x = %d, y = %d }" % p

def write_lua(m):
    (mid, key, name, diff, desc, weather, gcol, bcol, rcol, bridges, brc, obs, prompt) = m
    hard = diff == "hard"; img = f"art/maps_v2/{mid}_{key}.png"
    src = f"""-- Realm Blitz 스테이지 맵 {mid}: {name} ({diff}) — v0.28.0 세로 전장 (가운데 강 + 다리, 진영마다 성 1 + 방어탑 2)
-- 배경 bgPortrait: 배치 가이드(tools/map_gen/portrait_guides.py)를 노트북 ComfyUI(Z-Image)로 그린 세로 그림
-- blocks = 통과 불가 사각형 (강 · 좌우 가장자리 · 장애물), 월드 좌표
return {{
  id = {mid},
  name = "{name}",
  difficulty = "{diff}",
  style = "{key}",
  desc = "{desc}",
  mapW = {L},
  tileColor = 1,
  clouds = 0,
  playerGoldBonus = {0 if hard else 20},
  enemyGoldBonus = {30 if hard else 0},
  enemyBaseHpMult = {1.15 if hard else 1.0},
  bgImage = "{img}",
  bgPortrait = "{img}",
  blocks = {lua_rects(blocks(m))},
  blueBasePos = {lua_pt(BASE['blueBasePos'])},
  redBasePos = {lua_pt(BASE['redBasePos'])},
  blueMinePos = {lua_pt(BASE['blueMinePos'])},
  redMinePos = {lua_pt(BASE['redMinePos'])},
  blueDefenseSpot = {lua_pt(BASE['blueDefenseSpot'])},
  redDefenseSpot = {lua_pt(BASE['redDefenseSpot'])},
  blueDefenseSpot2 = {lua_pt(BASE['blueDefenseSpot2'])},
  redDefenseSpot2 = {lua_pt(BASE['redDefenseSpot2'])},
  towers = 2,
  blueSlots = {{ {", ".join(lua_pt(p) for p in BASE['blueSlots'])} }},
  redSlots = {{ {", ".join(lua_pt(p) for p in BASE['redSlots'])} }},
  trees = {{ }},
  rocks = {{ }},
  bushes = {{ }},
  rivers = {{ }},
  ponds = {{ }},
  sheep = {{ }},
  decos = {{ }}
}}
"""
    open(os.path.join(ROOT, "maps", f"stage_{mid}.lua"), "w", encoding="utf-8").write(src)

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/guides"
    os.makedirs(out, exist_ok=True)
    for m in MAPS:
        guide(m).save(os.path.join(out, f"guide_{m[0]}_{m[1]}.png"))
        write_lua(m)
        print(m[0], m[2])
