"""starryface stacked wordmark: two lines with identical ink width (tracking solved per line)."""
import math, sys
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.transformPen import TransformPen

NAVY, GOLD, CREAM = "#14214a", "#e2b85c", "#f6f1e6"


def glyph_runs(font, text, tracking):
    """Return [(glyphname, x_advance_pos)] in font units with tracking (font units) between letters."""
    cmap, hmtx = font.getBestCmap(), font["hmtx"]
    out, x = [], 0
    for i, ch in enumerate(text):
        g = cmap[ord(ch)]
        out.append((g, x))
        x += hmtx[g][0] + (tracking if i < len(text) - 1 else 0)
    return out


def ink_bounds(font, runs):
    gs = font.getGlyphSet()
    xs, ys = [], []
    for g, x in runs:
        bp = BoundsPen(gs)
        gs[g].draw(TransformPen(bp, (1, 0, 0, 1, x, 0)))
        if bp.bounds:
            xs += [bp.bounds[0], bp.bounds[2]]; ys += [bp.bounds[1], bp.bounds[3]]
    return min(xs), min(ys), max(xs), max(ys)


def solve_tracking(font, text, target_w, lo=-200, hi=2000):
    for _ in range(60):
        mid = (lo + hi) / 2
        b = ink_bounds(font, glyph_runs(font, text, mid))
        lo, hi = (mid, hi) if b[2] - b[0] < target_w else (lo, mid)
    return (lo + hi) / 2


def path_for(font, runs, dx, dy, s):
    gs = font.getGlyphSet()
    sp = SVGPathPen(gs)
    for g, x in runs:
        gs[g].draw(TransformPen(sp, (s, 0, 0, -s, dx + x * s, dy)))
    return sp.getCommands()


def star_face(cx, cy, r, body, accent):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.48
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d = "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in pts) + "Z"
    er = r * 0.075
    eye_y, eye_dx = cy - r * 0.02, r * 0.17
    smile = (f"M{cx - r*0.15:.1f},{cy + r*0.14:.1f} Q{cx:.1f},{cy + r*0.29:.1f} {cx + r*0.15:.1f},{cy + r*0.14:.1f}")
    return (f'<path d="{d}" fill="{body}" stroke="{body}" stroke-width="{r*0.16:.1f}" stroke-linejoin="round"/>'
            f'<circle cx="{cx-eye_dx:.1f}" cy="{eye_y:.1f}" r="{er:.1f}" fill="{accent}"/>'
            f'<circle cx="{cx+eye_dx:.1f}" cy="{eye_y:.1f}" r="{er:.1f}" fill="{accent}"/>'
            f'<path d="{smile}" fill="none" stroke="{accent}" stroke-width="{r*0.07:.1f}" stroke-linecap="round"/>')


def build(font_path, l1, l2, base_track_em, fg, bg, with_symbol, out_svg, gap_em=0.14, mode='track'):
    font = TTFont(font_path)
    upm = font["head"].unitsPerEm
    r1 = glyph_runs(font, l1, base_track_em * upm)
    b1 = ink_bounds(font, r1)
    w = b1[2] - b1[0]
    s = 200 / upm  # 200px em
    if mode == 'track':
        t2 = solve_tracking(font, l2, w); s2 = s
    else:  # 'scale': same tracking, line 2 enlarged so both ink widths match
        t2 = base_track_em * upm
        bb = ink_bounds(font, glyph_runs(font, l2, t2))
        k = w / (bb[2] - bb[0]); t2 = t2 / k * 1.0; s2 = s * k
        t2 = solve_tracking(font, l2, w / k * 1.0) if False else base_track_em * upm
        bb = ink_bounds(font, glyph_runs(font, l2, t2)); s2 = s * w / (bb[2] - bb[0])
    r2 = glyph_runs(font, l2, t2)
    b2 = ink_bounds(font, r2)
    # line 1 baseline; line 2 top (ink) sits gap below line-1 baseline
    pad = 80
    sym = 0
    block_top_ink = b1[3] * s
    line_h1 = (b1[3]) * s                      # ascender ink above baseline 1
    base1 = pad + line_h1
    base2 = base1 + gap_em * 200 + b2[3] * s2     # ink-top of line 2 sits gap below baseline 1
    block_h = base2 - (pad) + max(0, -b2[1]) * s2
    if with_symbol:
        sym = block_h * 1.12 + 70
    x0 = pad + sym
    W = int(x0 + w * s + pad)
    H = int(base2 + pad + max(0, -b2[1]) * s2)
    p1 = path_for(font, r1, x0 - b1[0] * s, base1, s)
    p2 = path_for(font, r2, x0 - b2[0] * s2, base2, s2)
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">',
           f'<rect width="100%" height="100%" fill="{bg}"/>' if bg else ""]
    if with_symbol:
        cy = pad + block_h / 2
        svg.append(star_face(pad + block_h * 0.56, cy + block_h * 0.04, block_h * 0.56 * 1.0, fg if bg != NAVY else GOLD,
                             GOLD if bg != NAVY else NAVY))
    svg += [f'<path d="{p1}" fill="{fg}"/>', f'<path d="{p2}" fill="{fg}"/>', "</svg>"]
    open(out_svg, "w").write("\n".join(svg))
    return round(t2 / upm, 3), round(s2 / s, 3), round((b1[2]-b1[0]) * s - (b2[2]-b2[0]) * s2, 2)


if __name__ == "__main__":
    F = "/home/claude/fonts/"
    P = F + "fontsource-poppins-5.3.1/files/poppins-latin-600-normal.ttf"
    C = F + "fontsource-cinzel-5.3.1/files/cinzel-latin-700-normal.ttf"
    jobs = [("1_poppins_track", P, "starry", "face", 0.01, "track"), ("2_poppins_scale", P, "starry", "face", 0.01, "scale"),
            ("3_cinzel_track", C, "STARRY", "FACE", 0.04, "track"), ("4_cinzel_scale", C, "STARRY", "FACE", 0.04, "scale")]
    for name, fp, a, b, t, m in jobs:
        for bgname, fg, bg in (("light", NAVY, CREAM), ("dark", GOLD, NAVY)):
            for sy in (False, True):
                out = f"/home/claude/fonts/out2/{name}_{bgname}{'_sym' if sy else ''}.svg"
                print(out.split('/')[-1], build(fp, a, b, t, fg, bg, sy, out, mode=m))
