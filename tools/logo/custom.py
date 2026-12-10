"""starryface wordmark with per-letter tweaks: rotate a glyph, stretch a glyph, add swash strokes."""
import math, sys
sys.path.insert(0, "/home/claude/fonts")
from wordmark import glyph_runs, ink_bounds, NAVY, GOLD, CREAM
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.transformPen import TransformPen
import cairosvg

F = "/home/claude/fonts/"
POP = F + "fontsource-poppins-5.3.1/files/poppins-latin-600-normal.ttf"
CIN = F + "fontsource-cinzel-5.3.1/files/cinzel-latin-700-normal.ttf"


def glyph_box(gs, g):
    bp = BoundsPen(gs); gs[g].draw(bp); return bp.bounds


def line_paths(font, runs, ox, base, s, tweaks):
    """tweaks: {index: {'rot': deg, 'sx': x-scale, 'sy': y-scale}}; returns (svg path d, placed boxes)."""
    gs = font.getGlyphSet()
    sp = SVGPathPen(gs)
    boxes = []
    for i, (g, x) in enumerate(runs):
        t = tweaks.get(i, {})
        b = glyph_box(gs, g) or (0, 0, 0, 0)
        cx, cy = (b[0] + b[2]) / 2, (b[1] + b[3]) / 2
        a = math.radians(t.get("rot", 0)); sx, sy = t.get("sx", 1), t.get("sy", 1)
        ca, sa = math.cos(a), math.sin(a)
        # glyph -> (scale, rotate about glyph centre) -> place: screen = (ox + (x+..)*s, base - y*s)
        m = (sx * ca, sx * -sa, sy * sa, sy * ca)
        ex = cx - (m[0] * cx + m[2] * cy); ey = cy - (m[1] * cx + m[3] * cy)
        # combine with placement (s, 0, 0, -s, ox + x*s, base)
        A = (s * m[0], -s * m[1], s * m[2], -s * m[3], ox + (x + ex + t.get('dx', 0)) * s, base - (ey + t.get('dy', 0)) * s)
        gs[g].draw(TransformPen(sp, A))
        boxes.append((ox + (x + b[0]) * s, base - b[3] * s, ox + (x + b[2]) * s, base - b[1] * s))
    return sp.getCommands(), boxes


def taper(x1, y1, x2, y2, w1, w2):
    """filled tapered stroke from (x1,y1) width w1 to (x2,y2) width w2."""
    dx, dy = x2 - x1, y2 - y1; L = math.hypot(dx, dy) or 1; nx, ny = -dy / L, dx / L
    p = [(x1 + nx * w1 / 2, y1 + ny * w1 / 2), (x2 + nx * w2 / 2, y2 + ny * w2 / 2),
         (x2 - nx * w2 / 2, y2 - ny * w2 / 2), (x1 - nx * w1 / 2, y1 - ny * w1 / 2)]
    return "M" + " L".join(f"{a:.1f},{b:.1f}" for a, b in p) + "Z"


def make(name, fp, l1, l2, track_em, t1, t2, swash_fn, fg, bg, gap_em=None, mode='scale'):
    gap_em = gap_em if gap_em is not None else (0.10 if mode == 'sub' else (0.22 if fp == POP else 0.14))
    font = TTFont(fp); upm = font["head"].unitsPerEm; s = 200 / upm
    r1 = glyph_runs(font, l1, track_em * upm); b1 = ink_bounds(font, r1); w = b1[2] - b1[0]
    if mode == 'sub':   # small, widely tracked second line under a big first line
        from wordmark import solve_tracking
        k = 0.36; s2 = s * k
        r2 = glyph_runs(font, l2, solve_tracking(font, l2, w / k)); bb = ink_bounds(font, r2)
    elif mode == 'track':
        from wordmark import solve_tracking
        r2 = glyph_runs(font, l2, solve_tracking(font, l2, w)); bb = ink_bounds(font, r2); s2 = s
    else:
        r2 = glyph_runs(font, l2, track_em * upm); bb = ink_bounds(font, r2); s2 = s * w / (bb[2] - bb[0])
    pad = 90; x0 = pad
    base1 = pad + b1[3] * s
    base2 = base1 + gap_em * 200 + bb[3] * s2
    W = int(x0 + w * s + pad); H = int(base2 + pad + max(0, -bb[1]) * s2)
    d1, bx1 = line_paths(font, r1, x0 - b1[0] * s, base1, s, t1)
    d2, bx2 = line_paths(font, r2, x0 - bb[0] * s2, base2, s2, t2)
    extra = swash_fn(bx1, bx2, s, s2, W, H) if swash_fn else []
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">',
           f'<rect width="100%" height="100%" fill="{bg}"/>',
           f'<path d="{d1}" fill="{fg}"/>', f'<path d="{d2}" fill="{fg}"/>']
    svg += [(e.replace('FG', fg) if e.startswith('<') else f'<path d="{e}" fill="{fg}"/>') for e in extra] + ["</svg>"]
    out = f"/home/claude/fonts/out3/{name}.svg"
    open(out, "w").write("\n".join(svg)); cairosvg.svg2png(url=out, write_to=out[:-4] + ".png")
    return out


# ---- swash ideas -------------------------------------------------------
def sw_serif_E_arm(b1, b2, s, s2, W, H):
    # FACE: E middle arm pulled out far to the right as a tapering blade
    e = b2[3]; y = (e[1] + e[3]) / 2 + (e[3] - e[1]) * 0.02
    return [taper(e[2] - (e[2] - e[0]) * 0.35, y, W - 18, y - 2, (e[3] - e[1]) * 0.085, 1.5)]


def sw_serif_Y_tail(b1, b2, s, s2, W, H):
    # STARRY: a thin blade from Y's foot sweeping left under the word (between the lines)
    y = b1[5]; yy = y[3] + 10
    return [taper(y[2] - (y[2] - y[0]) * 0.25, yy, b1[0][0] + 6, yy + 2, 9, 1.5)]


def sw_sans_f_bar(b1, b2, s, s2, W, H):
    # face: f crossbar extended left beyond the f, tapering
    f = b2[0]; h = f[3] - f[1]; y = f[1] + h * 0.361
    return [taper(f[0] + (f[2] - f[0]) * 0.2, y, f[0] - 75, y, h * 0.146, h * 0.146)]


def sw_sans_t_link(b1, b2, s, s2, W, H):
    # starry: t crossbar stretched right into the a (ligature feel)
    t = b1[1]; a = b1[2]; y = t[1] + (t[3] - t[1]) * 0.265
    return [taper(t[0] + (t[2] - t[0]) * 0.5, y, a[0] + (a[2] - a[0]) * 0.35, y, (t[3] - t[1]) * 0.105, (t[3] - t[1]) * 0.105)]


def _ribbon(b1, b2, s, s2, loop):
    y = b1[5]; f = b2[0]
    yw, yh = y[2] - y[0], y[3] - y[1]; fh, fw = f[3] - f[1], f[2] - f[0]
    w = fh * 0.146 * 0.80                          # ribbon thickness
    # y tail runs from the right arm (upper right) down-left to its foot
    ax, ay = y[0] + yw * 0.74, y[1] + yh * 0.45     # point on tail
    bx, by = y[0] + yw * 0.30, y[3] - w * 0.55      # tail foot centre
    dx, dy = bx - ax, by - ay; L = (dx * dx + dy * dy) ** 0.5; dx, dy = dx / L, dy / L
    ry = f[1] + w * 0.5                             # flush with top of f
    sx, sy = bx - dx * w * 0.8, by - dy * w * 0.8   # start inside the tail
    k = max(20.0, ry - sy)
    d = (f"M{sx:.1f},{sy:.1f} C{sx + dx * k * 1.4:.1f},{sy + dy * k * 1.4:.1f} "
         f"{sx + dx * k * 1.4 - 40:.1f},{ry:.1f} {sx + dx * k * 1.4 - 90:.1f},{ry:.1f} ")
    if not loop:
        d += f"L{f[0] + fw * 0.62:.1f},{ry:.1f}"
    else:
        cb = f[1] + fh * 0.361                      # f crossbar centre
        R = (cb - ry) / 2; xl = f[0] - 45
        d += (f"L{xl + R:.1f},{ry:.1f} A{R:.1f},{R:.1f} 0 0 0 {xl + R:.1f},{cb:.1f} "
              f"L{f[0] + fw * 0.45:.1f},{cb:.1f}")
    return [f'<path d="{d}" fill="none" stroke="FG" stroke-width="{w:.1f}" stroke-linejoin="round" stroke-linecap="butt"/>']


def sw_y_to_f_top(b1, b2, s, s2, W, H): return _ribbon(b1, b2, s, s2, False)
def sw_y_to_f_front(b1, b2, s, s2, W, H): return _ribbon(b1, b2, s, s2, True)


def sw_bars_left(b1, b2, s, s2, W, H):
    # t (star) and f (face) crossbars both pulled out to the same left edge -> two parallel bars
    t = b1[1]; f = b2[0]; th = t[3] - t[1]; fh = f[3] - f[1]
    xl = min(t[0], f[0]) - 70
    yt = t[1] + th * 0.255; yf = f[1] + fh * 0.361
    return [taper(t[0] + (t[2] - t[0]) * 0.3, yt, xl, yt, th * 0.118, th * 0.118),
            taper(f[0] + (f[2] - f[0]) * 0.2, yf, xl, yf, fh * 0.146, fh * 0.146)]


if __name__ == "__main__":
    import os; os.makedirs("/home/claude/fonts/out3", exist_ok=True)
    V = [
        ("Y1_y_to_f_top", POP, "starry", "face", 0.01, {}, {}, sw_y_to_f_top),
        ("Y2_y_to_f_front", POP, "starry", "face", 0.01, {}, {}, sw_y_to_f_front),
    ] if len(sys.argv) > 1 and sys.argv[1] == 'y' else [
        ("SF1_sans", POP, "star", "face", 0.02, {}, {}, None),
        ("SF2_serif", CIN, "STAR", "FACE", 0.05, {}, {}, None),
        ("SF3_sans_fbar", POP, "star", "face", 0.02, {}, {}, sw_sans_f_bar),
        ("SF4_sans_tilt_r", POP, "star", "face", 0.02, {3: {"rot": -10, "dx": 15}}, {}, None),
    ] if len(sys.argv) > 1 and sys.argv[1] == 'sf' else [
        ("BY1_sans_sub", POP, "BYEOL", "STUDIO", 0.02, {}, {}, None, 'sub'),
        ("BY2_serif_sub", CIN, "BYEOL", "STUDIO", 0.03, {}, {}, None, 'sub'),
        ("BY3_sans_lower_sub", POP, "byeol", "STUDIO", 0.01, {}, {}, None, 'sub'),
        ("BY4_sans_stack", POP, "byeol", "studio", 0.01, {}, {}, None, 'track'),
    ] if len(sys.argv) > 1 and sys.argv[1] == 'by' else [
        # serif
        ("S1_tiltY", CIN, "STARRY", "FACE", 0.04, {5: {"rot": -12}}, {}, None),
        ("S2_tiltA_C", CIN, "STARRY", "FACE", 0.04, {2: {"rot": 6}}, {2: {"rot": -10}}, None),
        ("S3_E_blade", CIN, "STARRY", "FACE", 0.04, {}, {}, sw_serif_E_arm),
        ("S4_tiltY_E_blade", CIN, "STARRY", "FACE", 0.04, {5: {"rot": -12}}, {}, sw_serif_E_arm),
        # sans
        ("P1_tilt_y_a", POP, "starry", "face", 0.01, {5: {"rot": -9, "dx": 30}}, {1: {"rot": 8}}, None),
        ("P2_f_bar", POP, "starry", "face", 0.01, {}, {}, sw_sans_f_bar),
        ("P3_fbar_tilt_y", POP, "starry", "face", 0.01, {5: {"rot": -9, "dx": 30}}, {}, sw_sans_f_bar),
    ]
    for row in V:
        n, fp, a, b, tr, t1, t2, sw = row[:8]; md = row[8] if len(row) > 8 else ('track' if n.startswith('SF') else 'scale')
        for tag, fg, bg in (("light", NAVY, CREAM), ("dark", GOLD, NAVY)):
            print(make(f"{n}_{tag}", fp, a, b, tr, t1, t2, sw, fg, bg, mode=md))
