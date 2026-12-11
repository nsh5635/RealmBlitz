# 판타지 군대 킷(크래프트픽스) 프레임 → 게임용 가로 스트립 + 카드 그림 + 매니페스트 조각
# 사용: python3 build.py <fa_units.zip(절반 크기 프레임)> <전체 크기 Idle_00 폴더(Battle Siege/Png)> <게임 폴더>
import sys, zipfile, io, re, os, json
from PIL import Image
ZIP, FULL, GAME = sys.argv[1], sys.argv[2], sys.argv[3]
MAXF = 10            # 동작당 최대 프레임 (메모리 절약)
ANIMS = {"Idle": "idle", "Walk": "run", "Attack": "attack", "Dead": "dead"}
# 게임 유닛 → 킷 병사 (우리 편, 등급 1~4 = Lv0~Lv3)
TROOP = {"Knight": "Guard", "Swordsman": "Swordman", "Berserker": "Warrior", "Lancer": "Pikeman", "Horseman": "Paladin",
         "Archer": "Archer", "Mage": "Mage", "Assassin": "Assasin", "Gladiator": "Gladiator", "Skirmisher": "Skirmisher"}
z = zipfile.ZipFile(ZIP)
groups = {}   # (key) -> {anim: [(idx, name)]}
for n in z.namelist():
    if not n.endswith(".png"): continue
    m = re.search(r"Png/Troops/(\w+)/\w+ Lv(\d)/(\w+)/[^/]*?(\d+)\.png$", n)
    if m:
        key = ("t", m.group(1), int(m.group(2)))
    else:
        m = re.search(r"Png/Enemies/(E\d+)/(\w+)/[^/]*?(\d+)\.png$", n)
        if not m: continue
        key = ("e", m.group(1), 0)
        m = (None, None, None, m.group(2), m.group(3))
        groups.setdefault(key, {}).setdefault(m[3], []).append((int(m[4]), n)); continue
    groups.setdefault(key, {}).setdefault(m.group(3), []).append((int(m.group(4)), n))
manifest = {}
out_root = os.path.join(GAME, "art/units_fa")
for key, anims in sorted(groups.items()):
    kind = ("fa_%s_%d" % (key[1].lower(), key[2] + 1)) if key[0] == "t" else ("en_%s" % key[1].lower())
    frames = {}
    for an, lst in anims.items():
        if an not in ANIMS: continue
        lst.sort()
        step = max(1, len(lst) // MAXF + (1 if len(lst) % MAXF else 0))
        pick = lst[::step][:MAXF]
        frames[an] = [Image.open(io.BytesIO(z.read(n))).convert("RGBA") for _, n in pick]
    # 같은 유닛의 모든 동작이 같은 발 위치를 쓰도록 공통 영역(합집합)으로 자름
    W0 = max(f.width for fs in frames.values() for f in fs); H0 = max(f.height for fs in frames.values() for f in fs)
    x0, y0, x1, y1 = W0, H0, 0, 0
    for an, fs in frames.items():
        for f in fs:
            b = f.getbbox()
            if b and an != "Dead":
                x0, y0, x1, y1 = min(x0, b[0]), min(y0, b[1]), max(x1, b[2]), max(y1, b[3])
    # 몸통(Idle 첫 프레임) 기준: 가운데 x · 발 y
    ib = frames["Idle"][0].getbbox()
    cxs, foot = (ib[0] + ib[2]) / 2, ib[3]
    half = int(max(cxs - x0, x1 - cxs)) + 4
    up = int(foot - y0) + 4
    S = max(2 * half, up + 12)
    os.makedirs(os.path.join(out_root, kind), exist_ok=True)
    ent = {}
    for an, fs in frames.items():
        strip = Image.new("RGBA", (S * len(fs), S), (0, 0, 0, 0))
        for k, f in enumerate(fs):
            # 프레임 안의 (cxs, foot)을 칸 안의 (S/2, S-12)로
            strip.alpha_composite(f, (int(k * S + S / 2 - cxs), int(S - 12 - foot)))
        p = "art/units_fa/%s/%s.png" % (kind, an)
        strip.save(os.path.join(GAME, p), optimize=True)
        ent[ANIMS[an]] = {"path": p, "size": S, "frames": len(fs), "footY": S - 12, "cx": S // 2, "bodyH": int(foot - ib[1])}
    manifest[kind] = ent
    print(kind, S, {a: len(f) for a, f in frames.items()})
json.dump(manifest, open(os.path.join(GAME, "tools/fa_units/manifest.json"), "w"), indent=1)
# 카드 그림 (전체 크기 Idle_00, 윗몸 위주로 잘라 카드 그림 창 비율 198:128 → 396x256)
os.makedirs(os.path.join(GAME, "art/cards"), exist_ok=True)
for gid, tr in TROOP.items():
    for lv in range(4):
        d = os.path.join(FULL, "Troops", tr, "%s Lv%d" % (tr, lv), "Idle")
        if not os.path.isdir(d): continue
        f = sorted(os.listdir(d))[0]
        im = Image.open(os.path.join(d, f)).convert("RGBA"); im = im.crop(im.getbbox())
        w, h = im.size; AR = 396 / 256
        # 위에서 78%까지(발 아래 자름) 담고 가로 비율 맞춤
        ch = int(h * 0.80); cw = int(ch * AR)
        canvas = Image.new("RGBA", (max(cw, w), ch), (0, 0, 0, 0))
        canvas.alpha_composite(im, ((canvas.width - w) // 2, 0))
        cx = canvas.width // 2
        crop = canvas.crop((cx - cw // 2, 0, cx - cw // 2 + cw, ch)).resize((396, 256), Image.LANCZOS)
        crop.save(os.path.join(GAME, "art/cards/%s_g%d.png" % (gid, lv + 1)))
print("cards ok")
