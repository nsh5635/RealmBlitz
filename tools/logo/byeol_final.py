"""BYEOL STUDIO final logo: 'byeol' (Poppins 600) over widely tracked 'STUDIO'.
The y tail passes in front of the T with a knock-out gap (SVG mask), so it also works on transparent backgrounds."""
import sys, os
sys.path.insert(0, "/home/claude/fonts")
from wordmark import glyph_runs, ink_bounds, solve_tracking, path_for, NAVY, GOLD, CREAM
from fontTools.ttLib import TTFont
import cairosvg

POP = "/home/claude/fonts/fontsource-poppins-5.3.1/files/poppins-latin-600-normal.ttf"
OUT = "/home/claude/fonts/final"
os.makedirs(OUT, exist_ok=True)


def geometry(gap_em=0.10, k=0.36, track_em=0.01):
    font = TTFont(POP); upm = font["head"].unitsPerEm; s = 200 / upm
    r1 = glyph_runs(font, "byeol", track_em * upm); b1 = ink_bounds(font, r1); w = b1[2] - b1[0]
    s2 = s * k
    r2 = glyph_runs(font, "STUDIO", solve_tracking(font, "STUDIO", w / k)); b2 = ink_bounds(font, r2)
    pad = 90
    base1 = pad + b1[3] * s
    base2 = base1 + gap_em * 200 + b2[3] * s2
    W = int(pad * 2 + w * s); H = int(base2 + pad)
    d1 = path_for(font, r1, pad - b1[0] * s, base1, s)
    d2 = path_for(font, r2, pad - b2[0] * s2, base2, s2)
    return W, H, d1, d2


def svg(fg, bg=None, knock=9):
    W, H, d1, d2 = geometry()
    return "\n".join([
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">',
        f'<defs><mask id="k" maskUnits="userSpaceOnUse" x="0" y="0" width="{W}" height="{H}">'
        f'<rect width="{W}" height="{H}" fill="#fff"/>'
        f'<path d="{d1}" fill="#000" stroke="#000" stroke-width="{knock * 2}" stroke-linejoin="round"/></mask></defs>',
        f'<rect width="100%" height="100%" fill="{bg}"/>' if bg else "",
        f'<path d="{d2}" fill="{fg}" mask="url(#k)"/>',
        f'<path d="{d1}" fill="{fg}"/>',
        "</svg>"])


def icon_svg(fg, bg, size=1024):
    W, H, d1, d2 = geometry()
    sc = size * 0.78 / W
    tx = (size - W * sc) / 2; ty = (size - H * sc) / 2
    inner = svg(fg).split("\n", 1)[1].rsplit("</svg>", 1)[0]
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">'
            f'<rect width="{size}" height="{size}" rx="{size*0.18:.0f}" fill="{bg}"/>'
            f'<g transform="translate({tx:.1f},{ty:.1f}) scale({sc:.4f})">{inner}</g></svg>')


if __name__ == "__main__":
    files = {
        "byeol_studio_navy_on_cream": svg(NAVY, CREAM),
        "byeol_studio_gold_on_navy": svg(GOLD, NAVY),
        "byeol_studio_navy_transparent": svg(NAVY),
        "byeol_studio_gold_transparent": svg(GOLD),
        "byeol_studio_white_transparent": svg("#ffffff"),
        "byeol_studio_icon_gold_on_navy": icon_svg(GOLD, NAVY),
    }
    for name, content in files.items():
        p = f"{OUT}/{name}.svg"; open(p, "w").write(content)
        w = 1024 if "icon" in name else 2400
        cairosvg.svg2png(url=p, write_to=p[:-4] + ".png", output_width=w)
        print(p)


# ---------------- typographic variants ----------------
import math
from custom import line_paths


def spark(cx, cy, r, thin=0.22):
    """4-point sparkle star (별)."""
    pts = []
    for i in range(8):
        a = -math.pi / 2 + i * math.pi / 4
        rr = r if i % 2 == 0 else r * thin
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in pts) + "Z"


def variant(kind, fg, bg=None, knock=9):
    font = TTFont(POP); upm = font["head"].unitsPerEm; s = 200 / upm; k = 0.36
    r1 = glyph_runs(font, "byeol", 0.01 * upm); b1 = ink_bounds(font, r1); w = b1[2] - b1[0]
    s2 = s * k
    r2 = glyph_runs(font, "STUDIO", solve_tracking(font, "STUDIO", w / k)); b2 = ink_bounds(font, r2)
    pad = 110
    base1 = pad + b1[3] * s
    gap = 0.10 * 200 + (40 if kind in ("swash", "all") else 0)
    base2 = base1 + gap + b2[3] * s2
    W = int(pad * 2 + w * s); H = int(base2 + pad + (40 if kind in ("swash", "all") else 0))
    tweaks = {}
    hide = set()
    if kind in ("star_o", "all"): hide.add(3)
    if kind in ("tilt", "all"): tweaks[2] = {"rot": -8}           # e tilts
    # draw line 1 glyph by glyph so we can hide/replace
    runs = [r for i, r in enumerate(r1)]
    d_all, boxes = line_paths(font, runs, pad - b1[0] * s, base1, s, tweaks)
    # rebuild without hidden glyphs
    keep = [r for i, r in enumerate(r1) if i not in hide]
    kept_tw = {}
    j = 0
    for i, r in enumerate(r1):
        if i in hide: continue
        if i in tweaks: kept_tw[j] = tweaks[i]
        j += 1
    # positions must stay those of the full run: shift by x already inside runs, so reuse placement
    d1, _ = line_paths(font, keep, pad - b1[0] * s, base1, s, kept_tw)
    d2 = path_for(font, r2, pad - b2[0] * s2, base2, s2)
    extra = []
    xh = None
    if kind in ("star_o", "all"):
        o = boxes[3]; cx, cy = (o[0] + o[2]) / 2, (o[1] + o[3]) / 2; r = (o[3] - o[1]) * 0.56
        extra.append(spark(cx, cy, r, 0.40))
    if kind in ("spark_l", "tilt"):
        l = boxes[4]; extra.append(spark(l[2] + 22, l[1] + 4, 26, 0.18))
    if kind in ("swash", "all"):
        y = boxes[1]; yw, yh = y[2] - y[0], y[3] - y[1]; th = 26
        fx, fy = y[0] + yw * 0.30, y[3] - th * 0.5
        under = base2 + 26
        x_end = pad + w * s
        sw = f"M{fx + 4:.1f},{fy - 20:.1f} C{fx - 22:.1f},{under - 14:.1f} {pad - 10:.1f},{under:.1f} {pad + 40:.1f},{under:.1f} L{x_end:.1f},{under:.1f}"
        extra.append(f'<path d="{sw}" fill="none" stroke="FG" stroke-width="{th * 0.8:.1f}" stroke-linecap="round"/>')
        xh = (sw, th * 0.8)
    mask_src = d1 + " " + " ".join(e for e in extra if not e.startswith("<"))
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">',
             f'<defs><mask id="k" maskUnits="userSpaceOnUse" x="0" y="0" width="{W}" height="{H}">'
             f'<rect width="{W}" height="{H}" fill="#fff"/>'
             f'<path d="{mask_src}" fill="#000" stroke="#000" stroke-width="{knock * 2}" stroke-linejoin="round"/>'
             + "".join(e.replace('stroke="FG"', f'stroke="#000"').replace('stroke-width="', f'data-w="').replace('data-w="', f'stroke-width="{0}" data-w="') if False else "" for e in extra)
             + (f'<path d="{xh[0]}" fill="none" stroke="#000" stroke-width="{xh[1] + knock * 2:.1f}"/>' if xh else '')
             + '</mask></defs>',
             f'<rect width="100%" height="100%" fill="{bg}"/>' if bg else "",
             f'<path d="{d2}" fill="{fg}" mask="url(#k)"/>', f'<path d="{d1}" fill="{fg}"/>']
    for e in extra:
        parts.append(e.replace("FG", fg) if e.startswith("<") else f'<path d="{e}" fill="{fg}"/>')
    parts.append("</svg>")
    return "\n".join(parts)


def spark_curved(cx, cy, rx, ry, pinch=0.18):
    """4-point twinkle with concave sides: tips at N/E/S/W, sides pulled toward the centre."""
    N, E, S, W_ = (cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)
    def c(a, b):  # control point pulled toward centre
        mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        return (cx + (mx - cx) * pinch, cy + (my - cy) * pinch)
    pts = [N, E, S, W_, N]
    d = f"M{N[0]:.1f},{N[1]:.1f}"
    for a, b in zip(pts, pts[1:]):
        q = c(a, b); d += f" Q{q[0]:.1f},{q[1]:.1f} {b[0]:.1f},{b[1]:.1f}"
    return d + "Z"


def refined(shape="curved", fg=None, bg=None, star=None, rise=0.0, scale=1.0, knock=9):
    star = star or fg
    font = TTFont(POP); upm = font["head"].unitsPerEm; s = 200 / upm; k = 0.36
    r1 = glyph_runs(font, "byeol", 0.01 * upm); b1 = ink_bounds(font, r1); w = b1[2] - b1[0]
    s2 = s * k
    r2 = glyph_runs(font, "STUDIO", solve_tracking(font, "STUDIO", w / k)); b2 = ink_bounds(font, r2)
    pad = 110
    base1 = pad + b1[3] * s
    base2 = base1 + 0.10 * 200 + b2[3] * s2
    W = int(pad * 2 + w * s); H = int(base2 + pad)
    _, boxes = line_paths(font, r1, pad - b1[0] * s, base1, s, {})
    keep = [r for i, r in enumerate(r1) if i != 3]
    d1, _ = line_paths(font, keep, pad - b1[0] * s, base1, s, {})
    d2 = path_for(font, r2, pad - b2[0] * s2, base2, s2)
    # optical spacing: the gap e->star and star->l equals the average gap between b,y,e
    gaps = [boxes[1][0] - boxes[0][2], boxes[2][0] - boxes[1][2]]
    G = max(6.0, sum(gaps) / len(gaps))
    e, l = boxes[2], boxes[4]
    avail = (l[0] - e[2]) - 2 * G
    rx = avail / 2 * 0.82 * scale
    xh_top, xh_bot = e[1], e[3]
    cy = (xh_top + xh_bot) / 2 - rise * (xh_bot - xh_top)
    ry = (xh_bot - xh_top) / 2 * 1.18 * scale
    cx = (e[2] + l[0]) / 2
    sd = spark_curved(cx, cy, rx, ry, 0.16) if shape == "curved" else spark(cx, cy, max(rx, ry), 0.40)
    return "\n".join([
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">',
        f'<defs><mask id="k" maskUnits="userSpaceOnUse" x="0" y="0" width="{W}" height="{H}">'
        f'<rect width="{W}" height="{H}" fill="#fff"/>'
        f'<path d="{d1}" fill="#000" stroke="#000" stroke-width="{knock * 2}" stroke-linejoin="round"/></mask></defs>',
        f'<rect width="100%" height="100%" fill="{bg}"/>' if bg else "",
        f'<path d="{d2}" fill="{fg}" mask="url(#k)"/>', f'<path d="{d1}" fill="{fg}"/>',
        f'<path d="{sd}" fill="{star}"/>', "</svg>"])


def boxed(fg, bg, star, frame, style="thin", size=1200, logo_frac=0.66):
    inner_svg = refined(shape="curved", fg=fg, bg=None, star=star)
    head, body = inner_svg.split("\n", 1)
    import re
    W, H = [float(v) for v in re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', head).groups()]
    body = body.rsplit("</svg>", 1)[0].replace('id="k"', 'id="kk"').replace("url(#k)", "url(#kk)")
    sc = size * logo_frac / W
    tx = (size - W * sc) / 2; ty = (size - H * sc) / 2
    sw = {"thin": size * 0.012, "thick": size * 0.035, "double": size * 0.010, "inset": size * 0.012}[style]
    m = size * 0.06 if style != "inset" else size * 0.085
    parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">',
             f'<rect width="{size}" height="{size}" fill="{bg}"/>',
             f'<rect x="{m:.1f}" y="{m:.1f}" width="{size - 2 * m:.1f}" height="{size - 2 * m:.1f}" fill="none" stroke="{frame}" stroke-width="{sw:.1f}"/>']
    if style == "double":
        m2 = m + size * 0.025
        parts.append(f'<rect x="{m2:.1f}" y="{m2:.1f}" width="{size - 2 * m2:.1f}" height="{size - 2 * m2:.1f}" fill="none" stroke="{frame}" stroke-width="{sw * 0.5:.1f}"/>')
    parts.append(f'<g transform="translate({tx:.1f},{ty:.1f}) scale({sc:.4f})">{body}</g></svg>')
    return "\n".join(parts)


def boxed2(fg, bg, star, frame, style="thin", size=1200, logo_frac=0.80, big_star=False):
    import re
    inner_svg = refined(shape="curved", fg=fg, bg=None, star=star)
    head, body = inner_svg.split("\n", 1)
    W, H = [float(v) for v in re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', head).groups()]
    body = body.rsplit("</svg>", 1)[0].replace('id="k"', 'id="kk"').replace("url(#k)", "url(#kk)")
    m = size * 0.045
    sw = {"thin": size * 0.012, "thick": size * 0.03}[style]
    sc = size * logo_frac / W
    lh = H * sc
    if big_star:
        st_r = size * 0.16
        total = st_r * 2 + size * 0.02 + lh
        top = (size - total) / 2
        cy = top + st_r
        ty = top + st_r * 2 + size * 0.02 - H * sc * 0.08
        extra = f'<path d="{spark_curved(size / 2, cy, st_r * 0.78, st_r, 0.16)}" fill="{star}"/>'
    else:
        ty = (size - lh) / 2; extra = ""
    tx = (size - W * sc) / 2
    return "\n".join([
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">',
        f'<rect width="{size}" height="{size}" fill="{bg}"/>',
        f'<rect x="{m:.1f}" y="{m:.1f}" width="{size - 2 * m:.1f}" height="{size - 2 * m:.1f}" fill="none" stroke="{frame}" stroke-width="{sw:.1f}"/>',
        extra,
        f'<g transform="translate({tx:.1f},{ty:.1f}) scale({sc:.4f})">{body}</g></svg>'])
