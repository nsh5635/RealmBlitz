"""BYEOL STUDIO logo intro animation: the star twinkles into being, letters rise in its light,
the thin frame draws itself, one last twinkle, hold. Renders PNG frames (cairosvg + PIL glow)."""
import math, os, sys, io
sys.path.insert(0, "/home/claude/fonts")
from wordmark import glyph_runs, ink_bounds, solve_tracking, path_for
from byeol_final import POP, spark_curved
from custom import line_paths
from fontTools.ttLib import TTFont
from PIL import Image, ImageFilter, ImageChops
import cairosvg

NAVY, GOLD, CREAM = "#14214a", "#e2b85c", "#f6f1e6"
FPS, DUR = 30, 4.0


def clamp(x, a=0.0, b=1.0): return max(a, min(b, x))
def seg(t, t0, t1): return clamp((t - t0) / (t1 - t0))
def ease_out(x): return 1 - (1 - x) ** 3
def ease_in_out(x): return 3 * x * x - 2 * x * x * x
def back(x, s=2.2): x -= 1; return 1 + (s + 1) * x ** 3 + s * x ** 2


def layout(size):
    """Geometry of the C1 logo inside a size x size square (same numbers as byeol_final.boxed2)."""
    font = TTFont(POP); upm = font["head"].unitsPerEm; s = 200 / upm; k = 0.36
    r1 = glyph_runs(font, "byeol", 0.01 * upm); b1 = ink_bounds(font, r1); w = b1[2] - b1[0]
    s2 = s * k
    r2 = glyph_runs(font, "STUDIO", solve_tracking(font, "STUDIO", w / k)); b2 = ink_bounds(font, r2)
    pad = 110
    base1 = pad + b1[3] * s
    base2 = base1 + 0.10 * 200 + b2[3] * s2
    W = pad * 2 + w * s; H = base2 + pad
    ox = pad - b1[0] * s
    _, boxes = line_paths(font, r1, ox, base1, s, {})
    glyphs = {i: path_for(font, [r1[i]], ox, base1, s) for i in (0, 1, 2, 4)}
    studio = [path_for(font, [r], pad - b2[0] * s2, base2, s2) for r in r2]
    gaps = [boxes[1][0] - boxes[0][2], boxes[2][0] - boxes[1][2]]
    G = max(6.0, sum(gaps) / 2)
    e, l = boxes[2], boxes[4]
    rx = ((l[0] - e[2]) - 2 * G) / 2 * 0.82
    ry = (e[3] - e[1]) / 2 * 1.18
    star_c = ((e[2] + l[0]) / 2, (e[1] + e[3]) / 2)
    sc = size * 0.80 / W
    tx, ty = (size - W * sc) / 2, (size - H * sc) / 2
    return dict(W=W, H=H, sc=sc, tx=tx, ty=ty, glyphs=glyphs, studio=studio, rx=rx, ry=ry, star_c=star_c,
                y_path=glyphs[1], size=size)


def to_screen(L, x, y): return L["tx"] + x * L["sc"], L["ty"] + y * L["sc"]


def frame_svg(L, t, bg, fg, star_col, frame_col, canvas=None, show_star=True):
    size = L["size"]; cw, ch = canvas or (size, size); ox, oy = (cw - size) / 2, (ch - size) / 2
    m = size * 0.045; sw = size * 0.012
    per = 4 * (size - 2 * m)
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {cw} {ch}" width="{cw}" height="{ch}">',
             f'<rect width="{cw}" height="{ch}" fill="{bg}"/>' if bg else ""]
    # frame draws itself 2.0 -> 2.9 s, starting top-left, clockwise
    fd = ease_in_out(seg(t, 2.0, 2.9))
    if fd > 0:
        parts.append(f'<rect x="{ox + m:.1f}" y="{oy + m:.1f}" width="{size - 2 * m:.1f}" height="{size - 2 * m:.1f}" fill="none" '
                     f'stroke="{frame_col}" stroke-width="{sw:.1f}" stroke-dasharray="{per:.1f}" stroke-dashoffset="{per * (1 - fd):.1f}"/>')
    g = f'translate({ox + L["tx"]:.1f},{oy + L["ty"]:.1f}) scale({L["sc"]:.4f})'
    parts.append(f'<defs><mask id="k" maskUnits="userSpaceOnUse" x="-5000" y="-5000" width="20000" height="20000">'
                 f'<rect x="-5000" y="-5000" width="20000" height="20000" fill="#fff"/>'
                 f'<path d="{L["y_path"]}" fill="#000" stroke="#000" stroke-width="18" stroke-linejoin="round"/></mask></defs>')
    parts.append(f'<g transform="{g}">')
    # letters b y e l rise in the star light: stagger outward from the star (e, y, l, b)
    order = {2: 0.70, 4: 0.80, 1: 0.88, 0: 1.00}
    for i, t0 in order.items():
        p = ease_out(seg(t, t0, t0 + 0.55))
        if p <= 0: continue
        dy = (1 - p) * 26
        parts.append(f'<path d="{L["glyphs"][i]}" fill="{fg}" opacity="{p:.3f}" transform="translate(0,{dy:.1f})"/>')
    # STUDIO letters fade in left -> right, 1.45 -> 2.1 s
    for j, d in enumerate(L["studio"]):
        p = ease_out(seg(t, 1.45 + j * 0.07, 1.45 + j * 0.07 + 0.4))
        if p <= 0: continue
        parts.append(f'<path d="{d}" fill="{fg}" opacity="{p:.3f}" mask="url(#k)"/>')
    # star
    if show_star:
        sx, sy = L["star_c"]
        a = seg(t, 0.15, 0.75)
        sc_ = back(a) if a > 0 else 0
        pulse = math.sin(math.pi * seg(t, 3.0, 3.45)) * 0.16
        sc_ = sc_ * (1 + pulse)
        rot = (1 - ease_out(a)) * 90
        if sc_ > 0.001:
            d = spark_curved(0, 0, L["rx"], L["ry"], 0.16)
            parts.append(f'<path d="{d}" fill="{star_col}" transform="translate({sx:.1f},{sy:.1f}) rotate({rot:.1f}) scale({sc_:.4f})"/>')
    parts.append("</g></svg>")
    return "\n".join(parts)


def glow_layer(L, t, canvas, col=(255, 214, 140)):
    """Soft glow + cross flare around the star (PIL, since cairosvg has no blur)."""
    size = L["size"]; cw, ch = canvas; ox, oy = (cw - size) / 2, (ch - size) / 2
    sx, sy = to_screen(L, *L["star_c"]); sx += ox; sy += oy
    birth = math.sin(math.pi * seg(t, 0.0, 1.1)) * 1.0
    point = seg(t, 0.0, 0.25) * (1 - seg(t, 0.25, 0.6))
    twinkle = math.sin(math.pi * seg(t, 2.95, 3.55)) * 0.9
    ambient = 0.35 * seg(t, 0.6, 1.2)
    I = max(birth, twinkle, point) + ambient * (1 - twinkle * 0.0)
    if I <= 0.01: return None
    img = Image.new("RGB", (cw, ch), (0, 0, 0))
    from PIL import ImageDraw
    d = ImageDraw.Draw(img)
    R = size * 0.05 * (0.6 + I)
    c = tuple(int(v * min(1, I)) for v in col)
    d.ellipse([sx - R, sy - R, sx + R, sy + R], fill=c)
    halo = img.filter(ImageFilter.GaussianBlur(size * 0.035))
    # cross flare
    fl = Image.new("RGB", (cw, ch), (0, 0, 0)); fd = ImageDraw.Draw(fl)
    F = max(birth, twinkle)
    if F > 0.02:
        Lh = size * 0.30 * F; th = max(1, int(size * 0.004))
        cc = tuple(int(v * F) for v in (255, 236, 190))
        fd.polygon([(sx - Lh, sy), (sx, sy - th), (sx + Lh, sy), (sx, sy + th)], fill=cc)
        Lv = Lh * 0.55
        fd.polygon([(sx, sy - Lv), (sx - th, sy), (sx, sy + Lv), (sx + th, sy)], fill=cc)
        fl = fl.filter(ImageFilter.GaussianBlur(1.2))
    return ImageChops.add(halo, fl)


def render(out_dir, canvas=(1080, 1080), size=1080, bg=NAVY, fg=CREAM, star=GOLD, frame=GOLD):
    os.makedirs(out_dir, exist_ok=True)
    L = layout(size)
    n = int(FPS * DUR)
    for f in range(n):
        t = f / FPS
        png = cairosvg.svg2png(bytestring=frame_svg(L, t, bg, fg, star, frame, canvas).encode())
        im = Image.open(io.BytesIO(png)).convert("RGB")
        gl = glow_layer(L, t, canvas)
        if gl is not None:
            im = ImageChops.screen(im, gl)
            # redraw the star crisp on top of its own glow
            if t > 0.15:
                top = cairosvg.svg2png(bytestring=frame_svg(L, t, None, "none", star, "none", canvas).encode())
                ti = Image.open(io.BytesIO(top)).convert("RGBA")
                im.paste(ti, (0, 0), ti)
        im.save(f"{out_dir}/f{f:04d}.png")
    return n


if __name__ == "__main__":
    which = sys.argv[1] if len(sys.argv) > 1 else "square"
    if which == "square":
        print(render("/home/claude/anim/sq", (1080, 1080), 1080))
    else:
        print(render("/home/claude/anim/pt", (1080, 1920), 1080))


def _one(args):
    f, canvas, size, out_dir = args
    L = _L.setdefault(size, layout(size)); t = f / FPS
    png = cairosvg.svg2png(bytestring=frame_svg(L, t, NAVY, CREAM, GOLD, GOLD, canvas).encode())
    im = Image.open(io.BytesIO(png)).convert("RGB")
    gl = glow_layer(L, t, canvas)
    if gl is not None:
        im = ImageChops.screen(im, gl)
        if t > 0.15:
            ti = Image.open(io.BytesIO(cairosvg.svg2png(bytestring=frame_svg(L, t, None, "none", GOLD, "none", canvas).encode()))).convert("RGBA")
            im.paste(ti, (0, 0), ti)
    im.save(f"{out_dir}/f{f:04d}.png")


_L = {}


def render_parallel(out_dir, canvas, size, procs=8):
    from multiprocessing import Pool
    os.makedirs(out_dir, exist_ok=True)
    n = int(FPS * DUR)
    with Pool(procs) as p:
        p.map(_one, [(f, canvas, size, out_dir) for f in range(n)])
    return n


# ---------------- milky way shower (prepended, 1.0 s offset) ----------------
OFF = 1.0
DUR2 = 5.0


def _particles(size, n=520, seed=11):
    rng = np.random.default_rng(seed)
    P = []
    for i in range(n):
        u = rng.random()                      # position across the band
        start_t = rng.uniform(-0.15, 1.05)    # launch time
        conv = rng.random() < 0.62            # converges into the star, else falls through and fades
        r = rng.choice([0.6, 0.9, 1.3, 1.8, 2.6], p=[0.34, 0.28, 0.2, 0.12, 0.06]) * size / 1080
        tw = rng.uniform(4, 11); ph = rng.uniform(0, 6.28)
        hue = rng.choice([0, 1, 2], p=[0.55, 0.3, 0.15])
        spread = rng.normal(0, 1)
        P.append((u, start_t, conv, r, tw, ph, hue, spread))
    return P


import numpy as np
_PCACHE = {}


def milky_layer(L, t, canvas):
    size = L["size"]; cw, ch = canvas; ox, oy = (cw - size) / 2, (ch - size) / 2
    sx, sy = to_screen(L, *L["star_c"]); sx += ox; sy += oy
    P = _PCACHE.setdefault(size, _particles(size))
    from PIL import ImageDraw
    img = Image.new("RGB", (cw, ch), (0, 0, 0)); d = ImageDraw.Draw(img)
    band = Image.new("RGB", (cw, ch), (0, 0, 0)); bd = ImageDraw.Draw(band)
    # band runs from top-right (off screen) down-left to the star
    A = (cw * 1.05, oy - size * 0.25); B = (sx, sy)
    vx, vy = B[0] - A[0], B[1] - A[1]; Lb = math.hypot(vx, vy); nx, ny = -vy / Lb, vx / Lb
    width = size * 0.22
    # soft nebula band: grows 0->0.9 s, fades 0.9->1.9 s
    neb = seg(t, 0.0, 0.7) * (1 - seg(t, 0.9, 1.9))
    if neb > 0.01:
        for k in range(26):
            f = k / 25
            cx, cy = A[0] + vx * f * 1.15, A[1] + vy * f * 1.15
            R = width * (0.55 + 0.45 * math.sin(math.pi * min(1, f)))
            c = int(70 * neb * (0.5 + 0.5 * math.sin(f * 9 + 1.3)))
            bd.ellipse([cx - R, cy - R * 0.6, cx + R, cy + R * 0.6], fill=(c // 2, c // 2 + 6, c + 14))
        band = band.filter(ImageFilter.GaussianBlur(size * 0.06))
    for (u, st, conv, r, tw, ph, hue, spread) in P:
        age = t - st
        if age < 0: continue
        travel = 0.95
        p = age / travel
        off = (u - 0.5) * width * 2.0 + spread * width * 0.15
        if conv:
            if p > 1: continue
            e = p ** 1.6                         # accelerate toward the star
            pull = 1 - e ** 0.8                  # band width collapses near the star
            x = A[0] + vx * e + nx * off * pull
            y = A[1] + vy * e + ny * off * pull
            a = min(1, p * 4) * (1 - seg(p, 0.85, 1.0))
        else:
            e = p ** 1.3
            x = A[0] + vx * e * 1.25 + nx * off + spread * size * 0.02
            y = A[1] + vy * e * 1.25 + ny * off + p * p * size * 0.25   # keeps falling
            a = min(1, p * 4) * (1 - seg(age, 1.1, 2.0))
        a *= 0.55 + 0.45 * math.sin(tw * t + ph)
        if a <= 0.02: continue
        col = [(255, 244, 214), (190, 214, 255), (255, 214, 150)][hue]
        c = tuple(int(v * a) for v in col)
        rr = max(0.6, r * (1.2 if a > 0.8 else 1.0))
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=c)
        if r > 1.7 and a > 0.5:              # tiny cross glints on the bigger specks
            g = tuple(int(v * a * 0.6) for v in col); Lg = r * 4
            d.line([(x - Lg, y), (x + Lg, y)], fill=g); d.line([(x, y - Lg), (x, y + Lg)], fill=g)
    glow = img.filter(ImageFilter.GaussianBlur(2.2))
    return ImageChops.add(ImageChops.add(band, glow), img)


def _one2(args):
    f, canvas, size, out_dir = args
    L = _L.setdefault(size, layout(size)); T = f / FPS; t = T - OFF
    png = cairosvg.svg2png(bytestring=frame_svg(L, t, NAVY, CREAM, GOLD, GOLD, canvas).encode())
    im = Image.open(io.BytesIO(png)).convert("RGB")
    if T < 3.2:
        im = ImageChops.screen(im, milky_layer(L, T, canvas))
    gl = glow_layer(L, t, canvas) if t > -0.05 else None
    if gl is not None:
        im = ImageChops.screen(im, gl)
        if t > 0.15:
            ti = Image.open(io.BytesIO(cairosvg.svg2png(bytestring=frame_svg(L, t, None, "none", GOLD, "none", canvas).encode()))).convert("RGBA")
            im.paste(ti, (0, 0), ti)
    im.save(f"{out_dir}/f{f:04d}.png")


def render2(out_dir, canvas, size, procs=2):
    from multiprocessing import Pool
    os.makedirs(out_dir, exist_ok=True)
    n = int(FPS * DUR2)
    with Pool(procs) as p:
        p.map(_one2, [(f, canvas, size, out_dir) for f in range(n)])
    return n
