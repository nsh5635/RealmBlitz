extends Node
## logo_splash.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var IMG
var FPS
var DATA
var img
var sheets
var quads


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	IMG = "art/ui/logo_deckhold.png"
	FPS = 12
	DATA = {"W": 1100, "H": 886, "units": {1: {"name": "fa_mage_4", "anim": "Attack", "frames": 10, "fh": 246, "x": 27.7, "y": 450.8, "s": 0.9543, "flip": false, "layer": "back", "phase": 0}, 2: {"name": "fa_pikeman_3", "anim": "Idle", "frames": 10, "fh": 314, "x": 156.4, "y": 433.6, "s": 0.8927, "flip": false, "layer": "back", "phase": 3}, 3: {"name": "en_e8", "anim": "Walk", "frames": 10, "fh": 356, "x": 875.2, "y": 469.0, "s": 0.6133, "flip": true, "layer": "back", "phase": 2}, 4: {"name": "en_e10", "anim": "Idle", "frames": 10, "fh": 242, "x": 673.5, "y": 435.2, "s": 1.1653, "flip": true, "layer": "back", "phase": 5}, 5: {"name": "fa_paladin_4", "anim": "Idle", "frames": 10, "fh": 240, "x": (-26.2), "y": 555.0, "s": 1.1356, "flip": false, "layer": "front", "phase": 1}, 6: {"name": "fa_archer_4", "anim": "Attack", "frames": 9, "fh": 106, "x": 157.7, "y": 679.5, "s": 1.7403, "flip": false, "layer": "front", "phase": 4}, 7: {"name": "fa_warrior_4", "anim": "Attack", "frames": 10, "fh": 312, "x": 186.8, "y": 464.4, "s": 1.301, "flip": false, "layer": "front", "phase": 0}, 8: {"name": "en_e3", "anim": "Attack", "frames": 10, "fh": 196, "x": 578.0, "y": 600.0, "s": 1.4157, "flip": true, "layer": "front", "phase": 5}, 9: {"name": "en_e12", "anim": "Idle", "frames": 10, "fh": 199, "x": 731.6, "y": 599.8, "s": 1.301, "flip": true, "layer": "front", "phase": 2}, 10: {"name": "en_e2", "anim": "Attack", "frames": 10, "fh": 108, "x": 916.2, "y": 660.8, "s": 1.5953, "flip": true, "layer": "front", "phase": 7}}}
	img = null
	sheets = {}
	quads = {}

func easeOutBack(x = null, _x1 = null, _x2 = null, _x3 = null):
	var c1 = 1.70158
	var c3 = (c1 + 1)
	return ((1 + (c3 * pow((x - 1), 3))) + (c1 * pow((x - 1), 2)))

func sheetOf(u = null, _x1 = null, _x2 = null, _x3 = null):
	var key = (L.tostring(u.get("name")) + "/" + L.tostring(u.get("anim")))
	if (sheets.get(L.k(key)) == null):
		sheets[L.k(key)] = false
		var path = ("art/units_fa/" + L.tostring(key) + ".png")
		if L.t(LOV.filesystem_getInfo(path)):
			var im = LG.newImage(path)
			if L.t(im):
				sheets[L.k(key)] = im
				var qs = {}
				for i in range(0, int((u.get("frames") - 1)) + 1):
					qs[(i + 1)] = LG.newQuad((i * u.get("fh")), 0, u.get("fh"), u.get("fh"), im.getWidth(), im.getHeight())
				quads[L.k(key)] = qs
	return [sheets.get(L.k(key)), quads.get(L.k(key))]

func drawRays(cx = null, cy = null, R = null, t = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.98, 0.94, 0.8, (0.55 * a))
	var n = 16
	var spin = (t * 0.12)
	for i in range(0, int((n - 1)) + 1):
		var a0 = (spin + L.div(((i * PI) * 2), n))
		var a1 = (a0 + L.div(PI, n))
		LG.polygon("fill", cx, cy, (cx + (cos(a0) * R)), (cy + (sin(a0) * R)), (cx + (cos(a1) * R)), (cy + (sin(a1) * R)))

func drawUnits(layer = null, ox = null, oy = null, sc = null, t = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	var frameNo = L.floor_((t * FPS))
	var __it1 = DATA.get("units")
	for _u in L.ipairs(__it1):
		var u = __it1[_u]
		if (u.get("layer") == layer):
			var __m = sheetOf(u)
			var im = __m[0] if __m.size() > 0 else null
			var qs = __m[1] if __m.size() > 1 else null
			if L.t(im):
				var p = L.lmax(0, L.lmin(1, L.div((t - 0.25), 0.5)))
				var side = 1
				if (u.get("x") < L.div(DATA.get("W"), 2)):
					side = (-1)
				var slide = ((((1 - p) * (1 - p)) * 120) * side)
				var q = qs.get(L.k((L.mod((frameNo + u.get("phase")), u.get("frames")) + 1)))
				var us = (u.get("s") * sc)
				var x0 = ((ox + (u.get("x") * sc)) + slide)
				var y0 = (oy + (u.get("y") * sc))
				LG.setColor(1, 1, 1, (a * p))
				if L.t(u.get("flip")):
					LG.draw(im, q, (x0 + (u.get("fh") * us)), y0, 0, (-us), us)
				else:
					LG.draw(im, q, x0, y0, 0, us, us)

func draw_(W = null, H = null, t = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	if (img == null):
		img = false
		if L.t(LOV.filesystem_getInfo(IMG)):
			img = (LG.newImage(IMG) if L.t(LG.newImage(IMG)) else false)
	LG.setColor(0.55, 0.74, 0.4, a)
	LG.rectangle("fill", 0, 0, W, H)
	LG.setColor(0.47, 0.66, 0.33, a)
	LG.rectangle("fill", 0, (H * 0.72), W, (H * 0.28))
	var D = DATA
	var sc = L.div((W * 0.98), D.get("W"))
	var ox = L.div((W - (D.get("W") * sc)), 2)
	var oy = ((H * 0.44) - L.div((D.get("H") * sc), 2))
	drawRays(L.div(W, 2), (oy + ((D.get("H") * sc) * 0.32)), (H * 0.9), t, a)
	drawUnits("back", ox, oy, sc, t, a)
	var im = img
	if L.t(im):
		var p = L.lmin(1, L.div(t, 0.5))
		var k = (0.6 + (0.4 * easeOutBack(p)))
		var bob = (sin((t * 2.0)) * 4)
		var iw = im.getWidth()
		var ih = im.getHeight()
		var s2 = (L.div((sc * D.get("W")), iw) * k)
		var cx = (ox + L.div((D.get("W") * sc), 2))
		var cy = (oy + L.div((D.get("H") * sc), 2))
		LG.setColor(1, 1, 1, (a * L.lmin(1, L.div(t, 0.2))))
		LG.draw(im, (cx - L.div((iw * s2), 2)), ((cy - L.div((ih * s2), 2)) + bob), 0, s2, s2)
	drawUnits("front", ox, oy, sc, t, a)

