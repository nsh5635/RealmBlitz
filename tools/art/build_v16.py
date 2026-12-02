# v0.16 힉스필드 결과물 → 게임 에셋
import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from PIL import Image
import sprites
G = "/tmp/hf/gen/"
ART = "/home/claude/rb/RealmBlitz/art/"

# 1) 유닛 스프라이트 (팀 색 5종)
spec = {"units": [
 {"out": ART + "units/mage", "cell": 192, "mode": "ground", "footY": 134, "targetH": 74, "anims": [
   {"name": "idle", "src": G + "mage_idle.png", "cols": 2, "rows": 2, "file": "Idle.png"},
   {"name": "run", "src": G + "mage_run.png", "cols": 2, "rows": 2, "file": "Run.png"},
   {"name": "attack", "src": G + "mage_attack.png", "cols": 3, "rows": 2, "file": "Attack.png"}]},
 {"out": ART + "units/griffin", "cell": 256, "mode": "air", "centerY": 120, "targetH": 118, "normBy": "w", "anims": [
   {"name": "idle", "src": G + "griffin_idle.png", "cols": 2, "rows": 2, "file": "Idle.png"},
   {"name": "run", "src": G + "griffin_fly.png", "cols": 2, "rows": 2, "file": "Run.png", "adj": 1.3},
   {"name": "attack", "src": G + "griffin_attack.png", "cols": 3, "rows": 2, "file": "Attack.png", "adj": 1.12}]},
 {"out": ART + "units/skyknight", "cell": 256, "mode": "air", "centerY": 118, "targetH": 150, "normBy": "w", "anims": [
   {"name": "idle", "src": G + "sky_idle.png", "cols": 2, "rows": 2, "file": "Idle.png"},
   {"name": "run", "src": G + "sky_fly.png", "cols": 2, "rows": 2, "file": "Run.png", "adj": 1.08},
   {"name": "attack", "src": G + "sky_attack.png", "cols": 3, "rows": 2, "file": "Attack.png", "adj": 1.12}]}]}
json.dump(spec, open("/tmp/hf/v16.json", "w"))
os.system("python3 " + os.path.join(os.path.dirname(__file__), "sprites.py") + " /tmp/hf/v16.json")

# 2) 그리폰 둥지 (팀 색 5종) — 청록 차양도 팀색으로
nest = Image.open(G + "nest.png").convert("RGBA")
nest = nest.crop(nest.getbbox())
k = 256 / nest.size[0]
nest = nest.resize((256, round(nest.size[1] * k)), Image.LANCZOS)
os.makedirs(ART + "buildings/griffin_nest", exist_ok=True)
import colorsys
def recolor_wide(im, team):
    if sprites.TEAM[team] is None: return im.copy()
    out = im.copy(); px = out.load()
    d, l = sprites.TEAM[team]
    for y in range(out.size[1]):
        for x in range(out.size[0]):
            r, g, b, a = px[x, y]
            if a == 0: continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if 180 <= h * 360 <= 255 and s > 0.25 and v < 0.95:
                t = max(0.0, min(1.0, (v - 0.30) / 0.45))
                tr = [d[i] + (l[i] - d[i]) * t for i in range(3)]
                kk = min(1.6, v / (max(tr) / 255))
                w = max(0.0, min(1.0, (s - 0.25) / 0.2))
                nr, ng, nb = [max(0, min(255, round(c * kk))) for c in tr]
                px[x, y] = (round(r + (nr - r) * w), round(g + (ng - g) * w), round(b + (nb - b) * w), a)
    return out
for team in sprites.TEAM:
    recolor_wide(nest, team).save(ART + "buildings/griffin_nest/" + team + ".png")

# 3) 이펙트 시트 (6프레임 → 128px 가로 스트립)
os.makedirs(ART + "fx", exist_ok=True)
def strip(src, out, cell=128, pick=None):
    fr = sprites.cells(src, 3, 2)
    if pick: fr = [fr[i] for i in pick]
    s = Image.new("RGBA", (cell * len(fr), cell), (0, 0, 0, 0))
    for i, f in enumerate(fr):
        g = f.resize((cell, round(f.size[1] * cell / f.size[0])), Image.LANCZOS)
        s.alpha_composite(g, (i * cell, (cell - g.size[1]) // 2))
    s.save(out)
strip(G + "fx_fire.png", ART + "fx/mage_fire.png")
strip(G + "fx_wind.png", ART + "fx/mage_wind.png")
strip(G + "fx_water.png", ART + "fx/mage_water.png")
strip(G + "fx_claw.png", ART + "fx/griffin_claw.png")
strip(G + "fx_lance.png", ART + "fx/sky_lance.png", 160)
# 투사체 3종 · 시전 빛 3종 (한 장씩)
fr = sprites.cells(G + "fx_proj.png", 3, 2)
names = ["proj_fire", "proj_wind", "proj_water", "cast_fire", "cast_wind", "cast_water"]
for n, f in zip(names, fr):
    f = f.crop(f.getbbox()); f.thumbnail((96, 96), Image.LANCZOS)
    f.save(ART + "fx/" + n + ".png")

# 4) 유닛 일러스트 · 썸네일
os.makedirs(ART + "units/illust", exist_ok=True); os.makedirs(ART + "units/thumbs", exist_ok=True)
for uid in ["Knight", "Swordsman", "Berserker", "Lancer", "Horseman", "Archer", "Mage", "Special1", "Special2", "King", "Griffin", "SkyKnight"]:
    im = Image.open(G + "il_" + uid + ".png").convert("RGBA")
    bb = im.getbbox(); im = im.crop(bb)
    il = im.copy(); il.thumbnail((560, 560), Image.LANCZOS); il.save(ART + "units/illust/" + uid + ".png")
    bw, bh = im.size
    cw = min(bw, round(bh * 0.92 * 146 / 168)) if bh > bw else bw
    cw = max(cw, round(bw * 0.78))
    ch = round(cw * 168 / 146)
    cx = bw / 2
    # 얼굴(위쪽)을 기준으로 자르기
    top = 0
    crop = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    crop.paste(im.crop((round(cx - cw / 2), top, round(cx + cw / 2), min(bh, top + ch))), (0, 0))
    crop = crop.resize((292, 336), Image.LANCZOS)
    crop.save(ART + "units/thumbs/" + uid + ".png")

# 5) UI: 패널 · 카드 테두리 · 능력치 아이콘
p = Image.open(G + "ui_panel.png").convert("RGBA"); p = p.crop(p.getbbox()); p.thumbnail((900, 900), Image.LANCZOS); p.save(ART + "ui/army_panel.png")
c = Image.open(G + "ui_card.png").convert("RGBA"); c = c.crop(c.getbbox()); c.thumbnail((420, 560), Image.LANCZOS); c.save(ART + "ui/army_card.png")
fr = sprites.cells(G + "ui_stats.png", 2, 2)
for n, f in zip(["st_atk", "st_hp", "st_def", "st_time"], fr):
    f = f.crop(f.getbbox()); f.thumbnail((128, 128), Image.LANCZOS)
    o = Image.new("RGBA", (128, 128), (0, 0, 0, 0)); o.alpha_composite(f, ((128 - f.size[0]) // 2, (128 - f.size[1]) // 2)); o.save(ART + "ui/" + n + ".png")
print("done")
