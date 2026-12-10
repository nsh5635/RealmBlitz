"""Export the knight cut-out rig for the game: part PNGs per team color + a Lua data table.
Parts are cropped to their content; each records its pivot (joint) and where it sits relative to the feet."""
import os, sys, colorsys, json
import numpy as np
from PIL import Image
sys.path.insert(0, "/home/claude/cut")
import cutout as C

OUT = "/home/claude/realmblitz/art/rigs/knight"
S = 0.25                      # 512 → 128 px canvas (the game draws it ~0.47x)
FOOT = (268, 494)             # feet centre in the 512 source
TEAM_HUE = {"Blue": None, "Red": 0.0, "Yellow": 0.12, "Purple": 0.78, "Black": "gray"}
ORDER = ["leg_b", "leg_f", "base", "head", "shield", "sword"]


def recolor(img, team):
    h = TEAM_HUE[team]
    if h is None: return img
    a = np.asarray(img).astype(float) / 255
    rgb, al = a[..., :3], a[..., 3:]
    hsv = np.array(np.vectorize(colorsys.rgb_to_hsv)(rgb[..., 0], rgb[..., 1], rgb[..., 2])).transpose(1, 2, 0)
    blue = (hsv[..., 0] > 0.53) & (hsv[..., 0] < 0.72) & (hsv[..., 1] > 0.28)
    if h == "gray":
        hsv[..., 1] = np.where(blue, hsv[..., 1] * 0.12, hsv[..., 1])
        hsv[..., 2] = np.where(blue, hsv[..., 2] * 0.62, hsv[..., 2])
    else:
        hsv[..., 0] = np.where(blue, h, hsv[..., 0])
        if team == "Yellow":
            hsv[..., 2] = np.where(blue, np.minimum(1, hsv[..., 2] * 1.15), hsv[..., 2])
    out = np.array(np.vectorize(colorsys.hsv_to_rgb)(hsv[..., 0], hsv[..., 1], hsv[..., 2])).transpose(1, 2, 0)
    return Image.fromarray((np.dstack([out, al]) * 255).clip(0, 255).astype(np.uint8))


def main():
    parts = {k: C.part_img[k] for k in ("leg_b", "leg_f", "head", "shield", "sword")}
    parts["base"] = C.BASE
    pivots = {k: C.PARTS[k][1] for k in C.PARTS}
    pivots["base"] = FOOT
    meta = {}
    for k in ORDER:
        im = parts[k].resize((int(512 * S), int(512 * S)), Image.LANCZOS)
        bb = im.getbbox()
        px, py = pivots[k][0] * S, pivots[k][1] * S
        meta[k] = {"x": bb[0], "y": bb[1], "w": bb[2] - bb[0], "h": bb[3] - bb[1],
                   "px": round(px - bb[0], 2), "py": round(py - bb[1], 2),
                   # pivot position relative to the feet (origin of the unit)
                   "ox": round(px - FOOT[0] * S, 2), "oy": round(py - FOOT[1] * S, 2)}
        for team in TEAM_HUE:
            d = f"{OUT}/{team}"; os.makedirs(d, exist_ok=True)
            recolor(im.crop(bb), team).save(f"{d}/{k}.png")
    json.dump(meta, open(f"{OUT}/rig.json", "w"), indent=1)
    lua = ["    knight = {", '        dir = "art/rigs/knight/",', f"        height = {round((494 - 40) * S)},",
           "        order = { " + ", ".join(f'"{k}"' for k in ORDER) + " },", "        parts = {"]
    for k in ORDER:
        m = meta[k]
        lua.append(f'            {k} = {{ px = {m["px"]}, py = {m["py"]}, ox = {m["ox"]}, oy = {m["oy"]} }},')
    lua += ["        }", "    }"]
    print("\n".join(lua))


if __name__ == "__main__":
    main()
