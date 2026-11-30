extends Node
## ui_skin.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var ready_
var UIP
var sheets
var ribbonBig
var ribbonSmallImg
var barBig
var barSmall
var icons
var ICON


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	ready_ = false
	UIP = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/UI Elements/UI Elements/"

func img(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(LOV.filesystem_getInfo(path))):
		return null
	var __m = L.pcall(Callable(LG, "newImage"), [path])
	var ok = __m[0] if __m.size() > 0 else null
	var i = __m[1] if __m.size() > 1 else null
	if L.t(ok):
		i.setFilter("nearest", "nearest")
		return i

func l_nine(path = null, big = null, pad = null, _x1 = null, _x2 = null, _x3 = null):
	var i = img((L.tostring(UIP) + L.tostring(path)))
	if (not L.t(i)):
		return null
	var __m = i.getDimensions()
	var W = __m[0] if __m.size() > 0 else null
	var H = __m[1] if __m.size() > 1 else null
	var b = ({1: {1: 0, 2: 128}, 2: {1: 192, 2: 64}, 3: {1: 320, 2: 128}} if L.t(big) else {1: {1: 0, 2: 64}, 2: {1: 128, 2: 64}, 3: {1: 256, 2: 64}})
	var q = {}
	for r in range(1, int(3) + 1):
		q[r] = {}
		for c in range(1, int(3) + 1):
			q.get(r)[c] = LG.newQuad(b.get(c).get(1), b.get(r).get(1), b.get(c).get(2), b.get(r).get(2), W, H)
	return {"img": i, "q": q, "band": b, "pad": (pad if L.t(pad) else 0)}

func load_(_x1 = null, _x2 = null, _x3 = null):
	sheets = {"btnBlue": l_nine("Buttons/BigBlueButton_Regular.png", false, 20), "btnBluePress": l_nine("Buttons/BigBlueButton_Pressed.png", false, 20), "btnRed": l_nine("Buttons/BigRedButton_Regular.png", false, 20), "btnRedPress": l_nine("Buttons/BigRedButton_Pressed.png", false, 20), "paper": l_nine("Papers/RegularPaper.png", false, 14), "dark": l_nine("Papers/SpecialPaper.png", false, 14), "wood": l_nine("Wood Table/WoodTable.png", true, 44), "scroll": l_nine("Banners/Banner.png", true, 40)}
	ribbonBig = img((L.tostring(UIP) + "Ribbons/BigRibbons.png"))
	ribbonSmallImg = img((L.tostring(UIP) + "Ribbons/SmallRibbons.png"))
	barBig = img((L.tostring(UIP) + "Bars/BigBar_Base.png"))
	barSmall = img((L.tostring(UIP) + "Bars/SmallBar_Base.png"))
	icons = {}
	for i in range(1, int(12) + 1):
		icons[i] = img((L.tostring(UIP) + L.tostring(L.format("Icons/Icon_%02d.png", [i]))))
	ICON = {"hammer": 1, "wood": 2, "gold": 3, "meat": 4, "sword": 5, "shield": 6, "up": 7, "back": 8, "close": 9, "gear": 10, "info": 11, "music": 12}
	ready_ = ((sheets.get("btnBlue") != null) and (sheets.get("dark") != null))
	return ready_

func nine(s = null, x = null, y = null, w = null, h = null, k = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(s)):
		return false
	k = (k if L.t(k) else 0.5)
	var p = (s.get("pad") * k)
	var __a1 = (x - p)
	var __a2 = (y - p)
	var __a3 = (w + (p * 2))
	var __a4 = (h + (p * 2))
	x = __a1
	y = __a2
	w = __a3
	h = __a4
	var b = s.get("band")
	var cl = (b.get(1).get(2) * k)
	var cr = (b.get(3).get(2) * k)
	var ct = (b.get(1).get(2) * k)
	var cb = (b.get(3).get(2) * k)
	var fx = L.lmin(1, L.div(w, (cl + cr)))
	var __a5 = (cl * fx)
	var __a6 = (cr * fx)
	cl = __a5
	cr = __a6
	var fy = L.lmin(1, L.div(h, (ct + cb)))
	var __a7 = (ct * fy)
	var __a8 = (cb * fy)
	ct = __a7
	cb = __a8
	var mw = L.lmax(0, ((w - cl) - cr))
	var mh = L.lmax(0, ((h - ct) - cb))
	var xs = {1: x, 2: (x + cl), 3: ((x + cl) + mw)}
	var ys = {1: y, 2: (y + ct), 3: ((y + ct) + mh)}
	var ws = {1: cl, 2: mw, 3: cr}
	var hs = {1: ct, 2: mh, 3: cb}
	for r in range(1, int(3) + 1):
		for c in range(1, int(3) + 1):
			if ((ws.get(c) > 0) and (hs.get(r) > 0)):
				LG.draw(s.get("img"), s.get("q").get(r).get(c), xs.get(c), ys.get(r), 0, L.div(ws.get(c), b.get(c).get(2)), L.div(hs.get(r), b.get(r).get(2)))
	return true

func colorIndex(c = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(c)):
		return 1
	var r = c.get(1)
	var g = c.get(2)
	var bl = c.get(3)
	var mx = L.lmax(r, g, bl)
	var mn = L.lmin(r, g, bl)
	if ((mx - mn) < 0.12):
		return 5
	if (((r > 0.75) and (g > 0.6)) and (bl < 0.5)):
		return 3
	if ((r >= g) and (r >= bl)):
		return (4 if (bl > 0.6) else 2)
	if ((bl >= r) and (bl >= g)):
		return (4 if (r > 0.55) else 1)
	return 1

func ribbon(x = null, y = null, w = null, h = null, colorIdx = null, _x1 = null, _x2 = null, _x3 = null):
	var im = ribbonBig
	if (not L.t(im)):
		return false
	var __m = im.getDimensions()
	var W = __m[0] if __m.size() > 0 else null
	var H = __m[1] if __m.size() > 1 else null
	var row = (((colorIdx if L.t(colorIdx) else 1) - 1) * 128)
	var k = L.div(h, 128)
	var endW = (128 * k)
	if (w < (endW * 2)):
		k = L.div(w, 256)
		endW = (128 * k)
	var mid = (w - (endW * 2))
	LG.draw(im, LG.newQuad(0, row, 128, 128, W, H), x, y, 0, k, k)
	if (mid > 0):
		LG.draw(im, LG.newQuad(192, row, 64, 128, W, H), (x + endW), y, 0, L.div(mid, 64), k)
	LG.draw(im, LG.newQuad(320, row, 128, 128, W, H), ((x + endW) + mid), y, 0, k, k)
	return true

func ribbonSmall(x = null, y = null, w = null, h = null, colorIdx = null, rounded = null, _x1 = null, _x2 = null, _x3 = null):
	var im = ribbonSmallImg
	if (not L.t(im)):
		return false
	var __m = im.getDimensions()
	var W = __m[0] if __m.size() > 0 else null
	var H = __m[1] if __m.size() > 1 else null
	var row = (((((colorIdx if L.t(colorIdx) else 1) - 1) * 2) + (1 if L.t(rounded) else 0)) * 64)
	var k = L.div(h, 64)
	var endW = (64 * k)
	var mid = L.lmax(0, (w - (endW * 2)))
	LG.draw(im, LG.newQuad(0, row, 64, 64, W, H), x, y, 0, k, k)
	if (mid > 0):
		LG.draw(im, LG.newQuad(128, row, 64, 64, W, H), (x + endW), y, 0, L.div(mid, 64), k)
	LG.draw(im, LG.newQuad(256, row, 64, 64, W, H), ((x + endW) + mid), y, 0, k, k)
	return true

func bar(x = null, y = null, w = null, h = null, ratio = null, rgb = null, small = null, _x1 = null, _x2 = null, _x3 = null):
	var im = (barSmall if L.t(small) else barBig)
	if (not L.t(im)):
		return false
	var __m = im.getDimensions()
	var W = __m[0] if __m.size() > 0 else null
	var H = __m[1] if __m.size() > 1 else null
	var k = L.div(h, 64)
	var capW = (64 * k)
	var ix = (x + (capW * 0.45))
	var iy = (y + (h * 0.36))
	var iw = (w - (capW * 0.9))
	var ih = (h * 0.28)
	LG.setColor(0.1, 0.07, 0.05, 0.9)
	LG.rectangle("fill", ix, iy, iw, ih)
	LG.setColor(rgb.get(1), rgb.get(2), rgb.get(3), (rgb.get(4) if L.t(rgb.get(4)) else 1))
	LG.rectangle("fill", ix, iy, (iw * L.lmax(0, L.lmin(1, ratio))), ih)
	LG.setColor(1, 1, 1, 1)
	LG.draw(im, LG.newQuad(0, 0, 64, 64, W, H), x, y, 0, k, k)
	LG.draw(im, LG.newQuad(128, 0, 64, 64, W, H), (x + capW), y, 0, L.div(L.lmax(0, (w - (capW * 2))), 64), k)
	LG.draw(im, LG.newQuad(256, 0, 64, 64, W, H), ((x + w) - capW), y, 0, k, k)
	return true

func icon(name = null, x = null, y = null, size = null, _x1 = null, _x2 = null, _x3 = null):
	var im = (icons.get(L.k((ICON.get(L.k(name)) if L.t(ICON.get(L.k(name))) else name))) if L.t(icons) else icons)
	if (not L.t(im)):
		return false
	LG.draw(im, x, y, 0, L.div(size, im.getWidth()), L.div(size, im.getHeight()))
	return true

func buttonKind(bg = null, _x1 = null, _x2 = null, _x3 = null):
	var r = bg.get(1)
	var g = bg.get(2)
	var b = bg.get(3)
	if (((r > 0.55) and (g < 0.45)) and (b < 0.45)):
		return "red"
	if (((r > 0.75) and (g > 0.5)) and (b < 0.35)):
		return "paper"
	return "blue"

