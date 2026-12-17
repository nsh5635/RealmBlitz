extends Node
## card_face.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var W
var H
var fontPath
var curl
var FONT_SIZE
var fontCache
var PAPER
var parchImgs
var INK
var RAINBOW


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	var __a1 = 230
	var __a2 = 321
	W = __a1
	H = __a2
	fontPath = "NanumMyeongjoExtraBold.ttf"
	curl = false
	FONT_SIZE = 23
	fontCache = {}
	PAPER = {1: 0.96, 2: 0.92, 3: 0.82}
	parchImgs = {}
	INK = {1: 0.16, 2: 0.11, 3: 0.08}
	RAINBOW = {1: {1: 1, 2: 0.35, 3: 0.35}, 2: {1: 1, 2: 0.75, 3: 0.24}, 3: {1: 0.35, 2: 0.82, 3: 0.47}, 4: {1: 0.31, 2: 0.63, 3: 1}, 5: {1: 0.75, 2: 0.43, 3: 1}}

func cardFont(_x1 = null, _x2 = null, _x3 = null):
	var p = fontPath
	if (not L.t(p)):
		return null
	if (fontCache.get(L.k(p)) == null):
		fontCache[L.k(p)] = false
		if L.t(LOV.filesystem_getInfo(p)):
			var __m = L.pcall(Callable(LG, "newFont"), [p, FONT_SIZE])
			var ok = __m[0] if __m.size() > 0 else null
			var f = __m[1] if __m.size() > 1 else null
			if (L.t(ok) and L.t(f)):
				[true, f.setFilter("linear", "linear")]
				fontCache[L.k(p)] = f
	return (fontCache.get(L.k(p)) if L.t(fontCache.get(L.k(p))) else null)

func parch(name = null, _x1 = null, _x2 = null, _x3 = null):
	if (parchImgs.get(L.k(name)) == null):
		parchImgs[L.k(name)] = false
		var path = ("art/ui_kit/card/parch_" + L.tostring(name) + ".png")
		if L.t(LOV.filesystem_getInfo(path)):
			var __m = L.pcall(Callable(LG, "newImage"), [path])
			var ok = __m[0] if __m.size() > 0 else null
			var im = __m[1] if __m.size() > 1 else null
			if (L.t(ok) and L.t(im)):
				parchImgs[L.k(name)] = im
	return (parchImgs.get(L.k(name)) if L.t(parchImgs.get(L.k(name))) else null)

func paperRect(old = null, name = null, x = null, y = null, w = null, h = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var im = null
	if L.t(old):
		im = parch(name)
	if L.t(im):
		LG.setColor(1, 1, 1)
		LG.draw(im, x, y, 0, L.div(w, im.getWidth()), L.div(h, im.getHeight()))
	else:
		LG.setColor(PAPER)
		LG.rectangle("fill", x, y, w, h, r)

func txt(s = null, x = null, y = null, w = null, align = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(col.get(1), col.get(2), col.get(3), (col.get(4) if L.t(col.get(4)) else 1))
	LG.printf(s, x, y, L.div(w, sc), align, 0, sc, sc)

func txt1(s = null, x = null, cy = null, w = null, align = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	var f = LG.getFont()
	var tw = (f.getWidth(s) * sc)
	if (tw > w):
		sc = L.div((sc * w), tw)
		tw = w
	var dx = 0
	if (align == "center"):
		dx = L.div((w - tw), 2)
	if (align == "right"):
		dx = (w - tw)
	var top = (cy - ((f.getAscent() * 0.65) * sc))
	LG.setColor(col.get(1), col.get(2), col.get(3), (col.get(4) if L.t(col.get(4)) else 1))
	LG.lprint(s, (x + dx), top, 0, sc, sc)

func star(cx = null, cy = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var pts = {}
	for q in range(0, int(9) + 1):
		var rr = r
		if (L.mod(q, 2) == 1):
			rr = (r * 0.45)
		var a = L.div((((-90) + (q * 36)) * PI), 180)
		L.tinsert(pts, (cx + (cos(a) * rr)))
		L.tinsert(pts, (cy + (sin(a) * rr)))
	LG.setColor(1, 0.83, 0.24)
	LG.polygon("fill", pts)
	LG.setColor(0.43, 0.27, 0.06)
	LG.setLineWidth(1)
	LG.polygon("line", pts)

func drawCornerCurl(W_2 = null, H_2 = null, col = null, bg = null, _x1 = null, _x2 = null, _x3 = null):
	var r = 30
	var ax = (W_2 - r)
	var ay = H_2
	var bx = W_2
	var by = (H_2 - r)
	var tx = (W_2 - (r * 0.62))
	var ty = (H_2 - (r * 0.62))
	LG.setColor(bg.get(1), bg.get(2), bg.get(3))
	LG.polygon("fill", ax, ay, (W_2 + 1), (H_2 + 1), bx, by)
	LG.setColor(0, 0, 0, 0.28)
	LG.polygon("fill", (ax - 2), ay, bx, (by - 2), (tx - 5), (ty - 1))
	var pts = {1: ax, 2: ay}
	for k in range(1, int(6) + 1):
		var t = L.div(k, 6)
		var x = ((ax + ((tx - ax) * t)) + (sin((t * PI)) * 2))
		var y = ((ay + ((ty - ay) * t)) + (sin((t * PI)) * 2))
		L.tinsert(pts, x)
		L.tinsert(pts, y)
	for k_2 in range(1, int(6) + 1):
		var t_2 = L.div(k_2, 6)
		var x_2 = ((tx + ((bx - tx) * t_2)) + (sin((t_2 * PI)) * 2))
		var y_2 = ((ty + ((by - ty) * t_2)) + (sin((t_2 * PI)) * 2))
		L.tinsert(pts, x_2)
		L.tinsert(pts, y_2)
	LG.setColor((col.get(1) * 0.86), (col.get(2) * 0.8), (col.get(3) * 0.7))
	LG.polygon("fill", pts)
	LG.setColor(1, 0.98, 0.92, 0.55)
	LG.polygon("fill", ax, ay, bx, by, (bx - (r * 0.22)), (by + (r * 0.1)), (ax + (r * 0.1)), (ay - (r * 0.22)))
	LG.setColor(0.24, 0.18, 0.12)
	LG.setLineWidth(1.5)
	LG.polygon("line", pts)
	LG.setLineWidth(1)

func draw_(c = null, artFn = null, _x1 = null, _x2 = null, _x3 = null):
	var W_2 = W
	var H_2 = H
	var prevFont = LG.getFont()
	var cf = cardFont()
	if L.t(cf):
		LG.setFont(cf)
	var gi = CardGrade.info(c.get("grade"))
	var ri = UnitCatalog.raceInfo(c.get("race"))
	var col = ri.get("color")
	if L.t(c.get("gradeFrame")):
		col = gi.get("color")
	var fh = LG.getFont().getHeight()
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", 3, 7, W_2, H_2, 12)
	if L.t(c.get("gradeFrame")):
		LG.setColor(0.1, 0.08, 0.07)
	else:
		LG.setColor(0.36, 0.28, 0.21)
	LG.rectangle("fill", 0, 0, W_2, H_2, 12)
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.rectangle("fill", 3, 3, (W_2 - 6), (H_2 - 6), 10)
	LG.setColor(1, 1, 1, 0.18)
	LG.rectangle("fill", 3, 3, (W_2 - 6), (H_2 * 0.45), 10)
	LG.setColor(gi.get("color").get(1), gi.get("color").get(2), gi.get("color").get(3))
	LG.setLineWidth(3)
	LG.rectangle("line", 7, 7, (W_2 - 14), (H_2 - 14), 8)
	LG.setLineWidth(1)
	if L.t(gi.get("rainbow")):
		for k in L.ipairs(RAINBOW):
			var rc = RAINBOW[k]
			LG.setColor(rc.get(1), rc.get(2), rc.get(3))
			var y0 = (10 + L.div(((k - 1) * (H_2 - 20)), 5))
			LG.rectangle("fill", 3, y0, 4, L.div((H_2 - 20), 5))
			LG.rectangle("fill", (W_2 - 7), y0, 4, L.div((H_2 - 20), 5))
	var old = c.get("oldPaper")
	paperRect(old, "name", 12, 12, (W_2 - 24), 30, 15)
	LG.setColor(0.24, 0.18, 0.12)
	LG.setLineWidth(2)
	LG.rectangle("line", 12, 12, (W_2 - 24), 30, 15)
	LG.setColor(0.24, 0.18, 0.13)
	LG.rectangle("fill", 17, 16, 40, 22, 6)
	txt1(("Lv." + L.tostring(L.tostring((c.get("level") if L.t(c.get("level")) else 1)))), 19, 27, 36, "center", 0.62, {1: 1, 2: 0.93, 3: 0.78})
	txt1((c.get("name") if L.t(c.get("name")) else ""), 62, 27, (W_2 - 110), "left", 0.82, INK)
	LG.setColor(0.16, 0.08, 0.16)
	LG.circle("fill", (W_2 - 30), 27, 15)
	LG.setColor(0.8, 0.24, 0.84)
	LG.circle("fill", (W_2 - 30), 27, 13)
	txt1(L.tostring((c.get("cost") if L.t(c.get("cost")) else 0)), (W_2 - 42), 27, 24, "center", 0.85, {1: 1, 2: 1, 3: 1})
	var ax = 16
	var ay = 48
	var aw = (W_2 - 32)
	var ah = 128
	LG.setColor(0.31, 0.24, 0.17)
	LG.rectangle("fill", (ax - 2), (ay - 2), (aw + 4), (ah + 4))
	if L.t(c.get("gradeFrame")):
		LG.setColor(0.99, 0.95, 0.8)
	else:
		LG.setColor(((gi.get("color").get(1) * 0.3) + 0.6), ((gi.get("color").get(2) * 0.3) + 0.6), ((gi.get("color").get(3) * 0.3) + 0.6))
	LG.rectangle("fill", ax, ay, aw, ah)
	if L.t(old):
		paperRect(old, "art", ax, ay, aw, ah, 0)
	if L.t(artFn):
		artFn.call(ax, ay, aw, ah)
	if ((not L.t(c.get("noStats"))) and (not L.t(c.get("dim")))):
		var tw = 54
		LG.setColor(0.1, 0.08, 0.07, 0.85)
		LG.rectangle("fill", (ax + 3), (ay + 3), (tw + 4), 22, 6)
		LG.setColor(gi.get("color").get(1), gi.get("color").get(2), gi.get("color").get(3))
		LG.rectangle("fill", (ax + 5), (ay + 5), tw, 18, 5)
		txt1(gi.get("name"), (ax + 5), (ay + 14), tw, "center", 0.55, {1: 1, 2: 1, 3: 1})
		var rn = RaceSyn.def(c.get("race")).get("name")
		var rc_2 = UnitCatalog.raceInfo(c.get("race")).get("color")
		var rw = 54
		LG.setColor(0.1, 0.08, 0.07, 0.85)
		LG.rectangle("fill", (((ax + aw) - rw) - 7), (ay + 3), (rw + 4), 22, 11)
		LG.setColor(rc_2.get(1), rc_2.get(2), rc_2.get(3))
		LG.rectangle("fill", (((ax + aw) - rw) - 5), (ay + 5), rw, 18, 9)
		txt1(rn, (((ax + aw) - rw) - 5), (ay + 14), rw, "center", 0.55, {1: 1, 2: 1, 3: 1})
		if L.t(gi.get("rainbow")):
			var tt = LOV.timer_getTime()
			var sx = ((ax + (L.mod((tt * 0.5), 1.6) * aw)) - (aw * 0.3))
			if (((sx - 40) >= ax) and ((sx + 26) <= (ax + aw))):
				LG.setColor(1, 1, 0.9, 0.22)
				LG.polygon("fill", sx, ay, (sx + 26), ay, (sx - 14), (ay + ah), (sx - 40), (ay + ah))
	if L.t(c.get("oneUse")):
		var rw2 = 70
		var rx = ((ax + L.div(aw, 2)) - L.div(rw2, 2))
		var ry = ((ay + ah) - 26)
		LG.setColor(0.1, 0.04, 0.04, 0.85)
		LG.rectangle("fill", (rx - 2), (ry - 2), (rw2 + 4), 24, 6)
		LG.setColor(0.86, 0.18, 0.16)
		LG.rectangle("fill", rx, ry, rw2, 20, 5)
		txt1("1회용", rx, (ry + 10), rw2, "center", 0.55, {1: 1, 2: 0.95, 3: 0.8})
	if L.t(c.get("usedUp")):
		LG.setColor(0.05, 0.04, 0.06, 0.55)
		LG.rectangle("fill", ax, ay, aw, ah)
		LG.push()
		LG.translate((ax + L.div(aw, 2)), (ay + L.div(ah, 2)))
		LG.rotate((-0.25))
		LG.setLineWidth(4)
		LG.setColor(0.9, 0.2, 0.18)
		LG.rectangle("line", (-70), (-22), 140, 44, 8)
		LG.setLineWidth(1)
		txt1("사용 완료", (-70), 0, 140, "center", 0.9, {1: 1, 2: 0.35, 3: 0.3})
		LG.pop()
	var ty = ((ay + ah) + 5)
	paperRect(old, "type", 12, ty, (W_2 - 24), 24, 12)
	LG.setColor(0.24, 0.18, 0.12)
	LG.rectangle("line", 12, ty, (W_2 - 24), 24, 12)
	txt1((c.get("typeLine") if L.t(c.get("typeLine")) else "유닛"), 20, (ty + 12), (((W_2 - 30) - (gi.get("stars") * 13)) - 14), "left", 0.66, INK)
	for s in range(1, int(gi.get("stars")) + 1):
		star(((W_2 - 24) - ((s - 1) * 13)), (ty + 12), 6)
	var by = (ty + 30)
	paperRect(old, "desc", 16, by, (W_2 - 32), ((H_2 - 16) - by), 0)
	LG.setColor(0.24, 0.18, 0.12)
	LG.setLineWidth(1)
	LG.rectangle("line", 16, by, (W_2 - 32), ((H_2 - 16) - by))
	txt((c.get("desc") if L.t(c.get("desc")) else ""), 22, (by + 5), (W_2 - 44), "left", 0.56, INK)
	if (L.t(c.get("flavor")) and (c.get("flavor") != "")):
		txt(c.get("flavor"), 24, (H_2 - 58), (W_2 - 80), "left", 0.5, {1: 0.45, 2: 0.36, 3: 0.27})
	if (not L.t(c.get("noStats"))):
		var pt = (L.tostring(L.tostring((c.get("atk") if L.t(c.get("atk")) else 0))) + "/" + L.tostring(L.tostring((c.get("hp") if L.t(c.get("hp")) else 0))))
		var px = (W_2 - 70)
		if (L.t(curl) or L.t(c.get("curl"))):
			px = (W_2 - 100)
		if (L.t(old) and L.t(parch("pt"))):
			paperRect(old, "pt", px, (H_2 - 32), 58, 24, 6)
		else:
			LG.setColor(0.91, 0.86, 0.77)
			LG.rectangle("fill", px, (H_2 - 32), 58, 24, 6)
		LG.setColor(0.16, 0.12, 0.08)
		LG.setLineWidth(2)
		LG.rectangle("line", px, (H_2 - 32), 58, 24, 6)
		LG.setLineWidth(1)
		txt1(pt, (px + 4), (H_2 - 20), 50, "center", 0.68, INK)
	var curl_2 = (curl if L.t(curl) else c.get("curl"))
	var curlCol = PAPER
	if L.t(old):
		curlCol = {1: 0.86, 2: 0.76, 3: 0.58}
	if L.t(curl_2):
		drawCornerCurl(W_2, H_2, curlCol, (c.get("bg") if L.t(c.get("bg")) else {1: 0.13, 2: 0.19, 3: 0.35}))
	if L.t(c.get("dim")):
		LG.setColor(0.05, 0.04, 0.1, 0.45)
		LG.rectangle("fill", 0, 0, W_2, H_2, 12)
	if (L.t(c.get("cd")) and (c.get("cd") > 0)):
		LG.setColor(0.05, 0.04, 0.1, 0.55)
		LG.rectangle("fill", 0, (H_2 * (1 - c.get("cd"))), W_2, (H_2 * c.get("cd")), 12)
	if L.t(c.get("sel")):
		LG.setColor(1, 0.92, 0.45)
		LG.setLineWidth(4)
		LG.rectangle("line", (-3), (-3), (W_2 + 6), (H_2 + 6), 14)
		LG.setLineWidth(1)
	if L.t(cf):
		LG.setFont(prevFont)

