# v0.46.0 PixelLab 8방향 유닛 → art/units_px/<kind>/{walk,atk}_{s,se,e,ne,n}.png + lua_src/px_manifest.lua
# 서쪽 3방향(sw,w,nw)은 게임에서 좌우 반전으로 그림. 색은 B맵 팔레트(unitpal.npy)로 보정.
import os, re, glob, sys
import numpy as np
from PIL import Image, ImageEnhance
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '../..'))
SRC = '/home/claude/vert/pxl/u'
P = np.load(os.path.join(HERE, 'unitpal.npy')).astype(float); Wt = np.array([0.30, 0.59, 0.11]) * 3
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']; KEY = {'south': 's', 'south-east': 'se', 'east': 'e', 'north-east': 'ne', 'north': 'n'}
def recolor(im):
    im = im.convert('RGBA'); a = im.getchannel('A')
    rgb = ImageEnhance.Contrast(ImageEnhance.Color(im.convert('RGB')).enhance(1.28)).enhance(1.12)
    x = np.array(rgb).reshape(-1, 3).astype(float); d = (((x[:, None, :] - P[None]) ** 2) * Wt).sum(-1)
    y = P[d.argmin(1)].astype(np.uint8).reshape(im.height, im.width, 3)
    out = Image.fromarray(y).convert('RGBA'); out.putalpha(a.point(lambda v: 255 if v >= 128 else 0)); return out
man = open(os.path.join(REPO, 'lua_src/sprite_manifest.lua'), encoding='utf-8').read()
def old_bodyH(kind):
    m = re.search(r'\n  ' + re.escape(kind) + r' = \{.*?bodyH = (\d+)', man, re.S); return int(m.group(1)) if m else 80
tags = sorted(os.path.basename(p) for p in glob.glob(SRC + '/*') if os.path.isdir(p) and os.path.isdir(p + '/Idle/animations'))
tags = [t for t in tags if t != 'fa_guard_1' and t != 'fa_guard_1b']   # 경비병 1등급은 칼 든 최종본(fa_guard_1c)
out = ['  -- PX_BEGIN 자동 생성 (tools/px_units/build.py): PixelLab 8방향 유닛 (v0.46.0) — 서쪽은 좌우 반전', '  _px = {']
for tag in tags:
    kind = 'fa_guard_1' if tag == 'fa_guard_1c' else tag
    base = f'{SRC}/{tag}/Idle'
    wf = sorted(glob.glob(f'{base}/animations/walking*/south/frame_*.png'))
    W0 = Image.open(wf[0]).size[0]   # 애니메이션 프레임은 회전 그림(128)보다 큰 캔버스(176)
    bbs = [Image.open(f).convert('RGBA').getbbox() for f in wf]
    h = max(b[3] for b in bbs) - min(b[1] for b in bbs); footY = sorted(b[3] for b in bbs)[len(bbs) // 2]
    rs = round(old_bodyH(kind) / max(1, h) * 1.05, 4)
    od = os.path.join(REPO, 'art/units_px', kind); os.makedirs(od, exist_ok=True)
    out.append(f'    {kind} = {{')
    for an, folder in (('walk', 'walking'), ('atk', 'attack')):
        for d in DIRS:
            fs = sorted(glob.glob(f'{base}/animations/{folder}*/{d}/frame_*.png'))
            if not fs: continue
            frames = [recolor(Image.open(f)) for f in fs]
            S = frames[0].size[0]; sheet = Image.new('RGBA', (S * len(frames), S))
            for i, f in enumerate(frames): sheet.alpha_composite(f, (i * S, 0))
            fn = f'{an}_{KEY[d]}.png'; sheet.save(os.path.join(od, fn))
            out.append(f'      {an}_{KEY[d]} = {{ path = "art/units_px/{kind}/{fn}", size = {S}, frames = {len(frames)}, footY = {footY}, cx = {S // 2}, bodyH = {round(h * rs)}, rs = {rs} }},')
    out.append('    },')
    print(kind, 'rs', rs, flush=True)
out.append('  },'); out.append('  -- PX_END')
mp = os.path.join(REPO, 'lua_src/sprite_manifest.lua'); txt = open(mp, encoding='utf-8').read()
txt = re.sub(r'\n  -- PX_BEGIN.*?-- PX_END\n', '\n', txt, flags=re.S)
i = txt.rstrip().rfind('}')
txt = txt[:i].rstrip() + '\n' + '\n'.join(out) + '\n}\n'
open(mp, 'w', encoding='utf-8').write(txt)
