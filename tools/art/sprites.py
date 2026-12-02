# 힉스필드 시트 -> 게임용 가로 스트립 (정사각 셀) + 팀 색 5종
import sys, json, colorsys
from PIL import Image

TEAM = {  # (어두운 팀색, 밝은 팀색) — Tiny Swords Blue 팔레트 대응
    "Blue":   None,
    "Red":    ((146, 65, 89), (231, 97, 97)),
    "Yellow": ((136, 96, 73), (220, 170, 70)),
    "Purple": ((92, 84, 126), (171, 110, 156)),
    "Black":  ((67, 64, 85), (94, 111, 134)),
}

def cells(path, cols, rows):
    im = Image.open(path).convert("RGBA")
    W, H = im.size
    cw, ch = W / cols, H / rows
    out = []
    for r in range(rows):
        for c in range(cols):
            f = im.crop((round(c * cw), round(r * ch), round((c + 1) * cw), round((r + 1) * ch)))
            px = f.load()
            for y in range(f.size[1]):
                for x in range(f.size[0]):
                    if px[x, y][3] < 40: px[x, y] = (0, 0, 0, 0)
            out.append(f)
    return out

def bbox(f):
    return f.getbbox() or (0, 0, f.size[0], f.size[1])

def foot_x(f, bb):
    # 아래쪽 20% 줄에 있는 불투명 픽셀의 가운데
    x0, y0, x1, y1 = bb
    top = y1 - max(2, (y1 - y0) // 5)
    px = f.load(); xs = []
    for y in range(top, y1):
        for x in range(x0, x1):
            if px[x, y][3] > 128: xs.append(x)
    return (min(xs) + max(xs)) / 2 if xs else (x0 + x1) / 2

def body_x(f, bb, frac=0.55):
    # 몸통 기준: 위쪽 frac 비율 영역 무게중심 (이펙트로 bbox가 늘어나도 흔들리지 않게)
    x0, y0, x1, y1 = bb
    px = f.load(); sx = n = 0
    for y in range(y0, int(y0 + (y1 - y0) * frac)):
        for x in range(x0, x1):
            if px[x, y][3] > 128: sx += x; n += 1
    return sx / n if n else (x0 + x1) / 2

def build(frames, cell, scale, mode, footY, centerY=None, refH=None):
    strip = Image.new("RGBA", (cell * len(frames), cell), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        bb = bbox(f)
        g = f.resize((max(1, round(f.size[0] * scale)), max(1, round(f.size[1] * scale))), Image.LANCZOS)
        if mode == "ground":
            ax = foot_x(f, bb) * scale; ay = bb[3] * scale
            ox = cell / 2 - ax; oy = footY - ay
        else:  # air: 몸통 무게중심을 셀 가운데에
            ax = body_x(f, bb, 1.0) * scale
            cy = (bb[1] + bb[3]) / 2 * scale
            ox = cell / 2 - ax; oy = centerY - cy
        layer = Image.new("RGBA", strip.size, (0, 0, 0, 0))
        layer.paste(g, (round(i * cell + ox), round(oy)), g)
        # 다른 칸으로 넘친 부분 잘라내기
        mask = Image.new("L", strip.size, 0); mask.paste(255, (i * cell, 0, (i + 1) * cell, cell))
        clipped = Image.new("RGBA", strip.size, (0, 0, 0, 0)); clipped.paste(layer, (0, 0), mask)
        strip.alpha_composite(clipped)
    return strip

def recolor(im, team):
    if TEAM[team] is None: return im.copy()
    d, l = TEAM[team]
    out = im.copy(); px = out.load()
    for y in range(out.size[1]):
        for x in range(out.size[0]):
            r, g, b, a = px[x, y]
            if a == 0: continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            hd = h * 360
            if 195 <= hd <= 255 and s > 0.28 and v < 0.93:
                t = max(0.0, min(1.0, (v - 0.30) / 0.45))
                tr = [d[k] + (l[k] - d[k]) * t for k in range(3)]
                tv = max(tr) / 255 or 1e-3
                k = min(1.6, v / tv)
                nr, ng, nb = [max(0, min(255, round(c * k))) for c in tr]
                # 경계 픽셀(채도 낮음)은 원래 색과 섞기
                w = max(0.0, min(1.0, (s - 0.28) / 0.2))
                px[x, y] = (round(r + (nr - r) * w), round(g + (ng - g) * w), round(b + (nb - b) * w), a)
    return out

if __name__ == "__main__":
    spec = json.load(open(sys.argv[1]))
    import os
    for unit in spec["units"]:
        allf = {}
        for an in unit["anims"]:
            fr = cells(an["src"], an["cols"], an["rows"])
            if "pick" in an: fr = [fr[i] for i in an["pick"]]
            allf[an["name"]] = fr
        ref = allf[unit.get("refAnim", unit["anims"][0]["name"])]
        hs = sorted(bbox(f)[3] - bbox(f)[1] for f in ref)
        medH = hs[len(hs) // 2]
        scale = unit["targetH"] / medH
        for an in unit["anims"]:
            sc = scale
            if unit.get("perAnim", True):
                if unit.get("normBy") == "w":
                    hh = sorted(bbox(f)[2] - bbox(f)[0] for f in allf[an["name"]])
                else:
                    hh = sorted(bbox(f)[3] - bbox(f)[1] for f in allf[an["name"]])
                sc = unit["targetH"] / hh[len(hh) // 2] * an.get("adj", 1.0)
            strip = build(allf[an["name"]], unit["cell"], sc, unit["mode"], unit.get("footY", 0), unit.get("centerY"))
            for team in TEAM:
                d = os.path.join(unit["out"], team); os.makedirs(d, exist_ok=True)
                recolor(strip, team).save(os.path.join(d, an["file"]))
        print(unit["out"], "scale", round(scale, 4), "medH", medH)
