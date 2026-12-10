extends Node
## intro_scene.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var TS
var OLD
var W
var H
var T
var S
var COLS
var ROWS
var cache
var land
var high
var staticCanvas
var staticColor
var BG_PATH


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	TS = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/"
	OLD = "Tiny Swords/Tiny Swords (Update 010)/"
	W = 720
	H = 1280
	T = 48
	S = L.div(T, 64)
	COLS = 15
	ROWS = 27
	cache = {}
	land = {}
	high = {}
	staticCanvas = null
	staticColor = null
	BG_PATH = "art/intro/island_bg.png"

func img(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (cache.get(L.k(path)) != null):
		return (cache.get(L.k(path)) if L.t(cache.get(L.k(path))) else null)
	var ok = false
	var i = null
	if L.t(LOV.filesystem_getInfo(path)):
		var __m1 = L.pcall(Callable(LG, "newImage"), [path])
		ok = (__m1[0] if __m1.size() > 0 else null)
		i = (__m1[1] if __m1.size() > 1 else null)
	cache[L.k(path)] = (i if L.t(ok) else false)
	if L.t(ok):
		i.setFilter("nearest", "nearest")
	return (i if L.t(ok) else null)

func strip(path = null, fw = null, _x1 = null, _x2 = null, _x3 = null):
	var key = (L.tostring(path) + "#strip")
	if (cache.get(L.k(key)) != null):
		return (cache.get(L.k(key)) if L.t(cache.get(L.k(key))) else null)
	var i = img(path)
	if (not L.t(i)):
		cache[L.k(key)] = false
		return null
	var __m = i.getDimensions()
	var iw = __m[0] if __m.size() > 0 else null
	var ih = __m[1] if __m.size() > 1 else null
	fw = (fw if L.t(fw) else ih)
	var q = {}
	for k in range(0, int((L.floor_(L.div(iw, fw)) - 1)) + 1):
		q[(L.length(q) + 1)] = LG.newQuad((k * fw), 0, fw, ih, iw, ih)
	var a = {"img": i, "quads": q, "fw": fw, "fh": ih}
	cache[L.k(key)] = a
	return a

func anim(a = null, x = null, y = null, scale = null, t = null, fps = null, flip = null, footY = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(a)):
		return
	var n = L.length(a.get("quads"))
	var idx = (L.mod(L.floor_((t * (fps if L.t(fps) else 8))), n) + 1)
	LG.draw(a.get("img"), a.get("quads").get(L.k(idx)), x, y, 0, (((-1) if L.t(flip) else 1) * scale), scale, L.div(a.get("fw"), 2), (footY if L.t(footY) else a.get("fh")))

func still(i = null, x = null, y = null, scale = null, footY = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(i)):
		return
	LG.draw(i, x, y, 0, scale, scale, L.div(i.getWidth(), 2), (footY if L.t(footY) else i.getHeight()))

func fill(g = null, c0 = null, r0 = null, c1 = null, r1 = null, v = null, _x1 = null, _x2 = null, _x3 = null):
	for c in L.irange(c0, c1, 1):
		g[L.k(c)] = (g.get(L.k(c)) if L.t(g.get(L.k(c))) else {})
		for r in L.irange(r0, r1, 1):
			g.get(L.k(c))[L.k(r)] = v

func isLand(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	return (land.get(L.k(c)).get(L.k(r)) if L.t(land.get(L.k(c))) else false)

func isHigh(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	return (high.get(L.k(c)).get(L.k(r)) if L.t(high.get(L.k(c))) else false)

func buildGrid(_x1 = null, _x2 = null, _x3 = null):
	var __a2 = {}
	var __a3 = {}
	land = __a2
	high = __a3
	fill(land, 0, 0, (COLS - 1), (ROWS - 1), false)
	fill(high, 0, 0, (COLS - 1), (ROWS - 1), false)
	fill(land, 1, 4, 13, 17, true)
	var __it4 = {1: {1: 1, 2: 4}, 2: {1: 13, 2: 4}, 3: {1: 1, 2: 17}, 4: {1: 13, 2: 17}, 5: {1: 1, 2: 5}, 6: {1: 13, 2: 16}}
	for _u in L.ipairs(__it4):
		var cr = __it4[_u]
		land.get(L.k(cr.get(1)))[L.k(cr.get(2))] = false
	fill(high, 2, 4, 12, 5, true)
	var __a5 = false
	var __a6 = false
	high.get(2)[4] = __a5
	high.get(12)[4] = __a6

func autoIdx(test = null, c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var w = test.call((c - 1), r)
	var e = test.call((c + 1), r)
	var n = test.call(c, (r - 1))
	var s = test.call(c, (r + 1))
	return [(1 if (L.t(w) and L.t(e)) else (0 if ((not L.t(w)) and L.t(e)) else (2 if (L.t(w) and (not L.t(e))) else 3))), (1 if (L.t(n) and L.t(s)) else (0 if ((not L.t(n)) and L.t(s)) else (2 if (L.t(n) and (not L.t(s))) else 3)))]

func buildStatic(tileImg = null, _x1 = null, _x2 = null, _x3 = null):
	buildGrid()
	var cv = LG.newCanvas(W, H)
	LG.push("all")
	LG.setCanvas(cv)
	LG.clear(0, 0, 0, 0)
	LG.origin()
	LG.setColor(1, 1, 1)
	var __m = tileImg.getDimensions()
	var tw = __m[0] if __m.size() > 0 else null
	var th = __m[1] if __m.size() > 1 else null
	var tile = func(sx = null, sy = null, c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
		LG.draw(tileImg, LG.newQuad(sx, sy, 64, 64, tw, th), (c * T), (r * T), 0, S, S)
	for c in range(0, int((COLS - 1)) + 1):
		for r in range(0, int((ROWS - 1)) + 1):
			if L.t(isLand(c, r)):
				var __m_2 = autoIdx(isLand, c, r)
				var cx = __m_2[0] if __m_2.size() > 0 else null
				var ry = __m_2[1] if __m_2.size() > 1 else null
				tile.call((cx * 64), (ry * 64), c, r)
	var shadow = img((L.tostring(TS) + "Terrain/Tileset/Shadow.png"))
	if L.t(shadow):
		LG.setColor(1, 1, 1, 0.45)
		for c_2 in range(0, int((COLS - 1)) + 1):
			for r_2 in range(0, int((ROWS - 1)) + 1):
				if (L.t(isHigh(c_2, r_2)) and (not L.t(isHigh(c_2, (r_2 + 1))))):
					LG.draw(shadow, ((c_2 * T) + L.div(T, 2)), ((((r_2 + 1) * T) + L.div(T, 2)) + 6), 0, S, S, 96, 96)
		LG.setColor(1, 1, 1)
	for c_3 in range(0, int((COLS - 1)) + 1):
		for r_3 in range(0, int((ROWS - 1)) + 1):
			if L.t(isHigh(c_3, r_3)):
				var __m_3 = autoIdx(isHigh, c_3, r_3)
				var cx_2 = __m_3[0] if __m_3.size() > 0 else null
				var ry_2 = __m_3[1] if __m_3.size() > 1 else null
				tile.call(((5 + cx_2) * 64), (ry_2 * 64), c_3, r_3)
			elif L.t(isHigh(c_3, (r_3 - 1))):
				var w = ((not L.t(isHigh((c_3 - 1), r_3))) if L.t(isHigh((c_3 - 1), (r_3 - 1))) else isHigh((c_3 - 1), (r_3 - 1)))
				var e = ((not L.t(isHigh((c_3 + 1), r_3))) if L.t(isHigh((c_3 + 1), (r_3 - 1))) else isHigh((c_3 + 1), (r_3 - 1)))
				tile.call(((5 + (1 if (L.t(w) and L.t(e)) else (0 if ((not L.t(w)) and L.t(e)) else (2 if (L.t(w) and (not L.t(e))) else 3)))) * 64), (256 if L.t(isLand(c_3, r_3)) else 320), c_3, r_3)
	LG.pop()
	return cv

func treeAt(list = null, x = null, y = null, k = null, sc = null, _x1 = null, _x2 = null, _x3 = null):
	list[(L.length(list) + 1)] = {"kind": "tree", "x": x, "y": y, "k": k, "s": (sc if L.t(sc) else 1)}

func sceneList(t = null, color = null, _x1 = null, _x2 = null, _x3 = null):
	var L_ = {}
	var k = 0
	for x in L.irange(130, 590, 46):
		k = (k + 1)
		treeAt(L_, (x + (L.mod(k, 3) * 6)), (232 + (L.mod(k, 2) * 10)), (L.mod(k, 4) + 1), 0.95)
	var __it7 = {1: {1: 70, 2: 360}, 2: {1: 60, 2: 420}, 3: {1: 650, 2: 360}, 4: {1: 662, 2: 430}, 5: {1: 82, 2: 780}, 6: {1: 640, 2: 772}, 7: {1: 30, 2: 560}, 8: {1: 690, 2: 590}}
	for i in L.ipairs(__it7):
		var p = __it7[i]
		treeAt(L_, p.get(1), p.get(2), (L.mod(i, 4) + 1), 1.0)
	var B = (L.tostring(TS) + "Buildings/" + L.tostring(color) + " Buildings/")
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "House1.png"), "x": 175, "y": 445, "s": 0.82}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "House2.png"), "x": 300, "y": 410, "s": 0.7}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "House3.png"), "x": 545, "y": 445, "s": 0.82}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "Monastery.png"), "x": 112, "y": 630, "s": 0.66}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "Tower.png"), "x": 612, "y": 618, "s": 0.78}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "Barracks.png"), "x": 168, "y": 800, "s": 0.78}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(B) + "Archery.png"), "x": 556, "y": 800, "s": 0.78}
	L_[(L.length(L_) + 1)] = {"kind": "castle", "x": 360, "y": 690}
	var Wr = (L.tostring(TS) + "Units/" + L.tostring(color) + " Units/Warrior/Warrior_Idle.png")
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": Wr, "x": 292, "y": 712, "s": 0.5, "fps": 7, "flip": false, "foot": 132}
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": Wr, "x": 428, "y": 712, "s": 0.5, "fps": 7.4, "flip": true, "foot": 132}
	var P = (L.tostring(TS) + "Units/" + L.tostring(color) + " Units/Pawn/")
	var u = L.mod((t * 0.12), 2)
	var p_2 = (u if (u < 1) else (2 - u))
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": ((L.tostring(P) + "Pawn_Run Wood.png") if (u < 1) else (L.tostring(P) + "Pawn_Run.png")), "x": (110 + (p_2 * 140)), "y": (720 + (p_2 * 12)), "s": 0.6, "fps": 10, "flip": (u >= 1)}
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(P) + "Pawn_Interact Pickaxe.png"), "x": 560, "y": 690, "s": 0.6, "fps": 8, "flip": true}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Resources/Gold/Gold Stones/Gold Stone 4.png"), "x": 612, "y": 702, "s": 0.7, "foot": 100}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Resources/Gold/Gold Stones/Gold Stone 2.png"), "x": 648, "y": 712, "s": 0.45, "foot": 100}
	var __it8 = {1: {1: 78, 2: 712}, 2: {1: 96, 2: 726}, 3: {1: 66, 2: 730}}
	for i_2 in L.ipairs(__it8):
		var q = __it8[i_2]
		L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Resources/Wood/Wood Resource/Wood Resource.png"), "x": q.get(1), "y": q.get(2), "s": 0.7}
	L_[(L.length(L_) + 1)] = {"kind": "farm", "x": 126, "y": 826}
	L_[(L.length(L_) + 1)] = {"kind": "pen", "x": 360, "y": 822}
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Grass.png"), "x": 300, "y": 846, "s": 0.45, "fps": 6, "flip": false, "foot": 92}
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Idle.png"), "x": 352, "y": 856, "s": 0.45, "fps": 6, "flip": true, "foot": 92}
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Grass.png"), "x": 412, "y": 848, "s": 0.45, "fps": 5, "flip": true, "foot": 92}
	treeAt(L_, 506, 852, 2, 0.85)
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(P) + "Pawn_Interact Axe.png"), "x": 552, "y": 856, "s": 0.55, "fps": 9, "flip": true}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Resources/Wood/Wood Resource/Wood Resource.png"), "x": 588, "y": 858, "s": 0.55}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Resources/Gold/Gold Resource/Gold_Resource.png"), "x": 640, "y": 846, "s": 0.55, "foot": 110}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Resources/Gold/Gold Stones/Gold Stone 1.png"), "x": 610, "y": 852, "s": 0.5, "foot": 100}
	L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(TS) + "Terrain/Resources/Meat/Sheep/Sheep_Idle.png"), "x": 455, "y": 790, "s": 0.5, "fps": 5, "flip": true, "foot": 92}
	var __it9 = {1: {1: 205, 2: 470}, 2: {1: 520, 2: 470}, 3: {1: 60, 2: 690}, 4: {1: 660, 2: 690}, 5: {1: 236, 2: 790}, 6: {1: 520, 2: 800}}
	for i_3 in L.ipairs(__it9):
		var q_2 = __it9[i_3]
		L_[(L.length(L_) + 1)] = {"kind": "anim", "path": (L.tostring(TS) + "Terrain/Decorations/Bushes/Bushe" + L.tostring((L.mod(i_3, 4) + 1)) + ".png"), "x": q_2.get(1), "y": q_2.get(2), "s": 0.5, "fps": 6, "foot": 92}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Decorations/Rocks/Rock2.png"), "x": 680, "y": 470, "s": 0.6, "foot": 50}
	L_[(L.length(L_) + 1)] = {"kind": "img", "path": (L.tostring(TS) + "Terrain/Decorations/Rocks/Rock3.png"), "x": 44, "y": 488, "s": 0.6, "foot": 50}
	var __lf10 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (a.get("y") < b.get("y"))
	L.tsort(L_, __lf10)
	return L_

func drawExtras(t = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(14) + 1):
		var x = L.mod((i * 137), 720)
		var y = (880 + L.mod((i * 89), 380))
		var a = L.lmax(0, sin(((t * 2.2) + (i * 1.7))))
		if (a > 0.6):
			LG.setColor(1.0, 0.95, 0.66, ((a - 0.6) * 2.2))
			LG.rectangle("fill", (x - 1), (y - 5), 2, 10)
			LG.rectangle("fill", (x - 5), (y - 1), 10, 2)
	for i_2 in range(1, int(3) + 1):
		var bx = (L.mod(((t * (26 + (i_2 * 5))) + (i_2 * 260)), 900) - 90)
		var by = ((120 + (i_2 * 46)) + (sin(((t * 1.3) + i_2)) * 10))
		var f = (sin(((t * 9) + (i_2 * 2))) * 4)
		LG.setColor(0.15, 0.11, 0.13, 0.75)
		LG.setLineWidth(2)
		LG.line((bx - 7), (by - f), bx, by, (bx + 7), (by - f))
		LG.setLineWidth(1)

func drawChimneySmoke(x = null, y = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	for k in range(0, int(3) + 1):
		var p = L.mod(((t * 0.35) + (k * 0.25)), 1)
		LG.setColor(0.98, 0.96, 0.91, (0.35 * (1 - p)))
		LG.circle("fill", (x + (sin(((p * 5) + k)) * 6)), (y - (p * 60)), (5 + (p * 9)))

func drawObjects(color = null, t = null, painted = null, _x1 = null, _x2 = null, _x3 = null):
	var trees = {1: strip((L.tostring(TS) + "Terrain/Resources/Wood/Trees/Tree1.png"), 192), 2: strip((L.tostring(TS) + "Terrain/Resources/Wood/Trees/Tree2.png"), 192), 3: strip((L.tostring(TS) + "Terrain/Resources/Wood/Trees/Tree3.png"), 192), 4: strip((L.tostring(TS) + "Terrain/Resources/Wood/Trees/Tree4.png"), 192)}
	var __it11 = sceneList(t, color)
	for _u in L.ipairs(__it11):
		var o = __it11[_u]
		LG.setColor(1, 1, 1)
		if (L.t(painted) and (o.get("y") >= 816)):
			o["y"] = (o.get("y") - 30)
		if (L.t(painted) and (o.get("kind") == "farm")):
			o["kind"] = "skip"
		if (o.get("kind") == "tree"):
			var a = trees.get(L.k(o.get("k")))
			if L.t(a):
				anim(a, o.get("x"), o.get("y"), (0.55 * o.get("s")), (t + (o.get("x") * 0.013)), 6, false, (205 if (a.get("fh") == 256) else 165))
		elif (o.get("kind") == "img"):
			var i = img(o.get("path"))
			if L.t(i):
				LG.setColor(0, 0, 0, 0.18)
				LG.ellipse("fill", o.get("x"), (o.get("y") - 2), ((i.getWidth() * o.get("s")) * 0.4), 6)
				LG.setColor(1, 1, 1)
				still(i, o.get("x"), o.get("y"), o.get("s"), o.get("foot"))
		elif (o.get("kind") == "castle"):
			var castle = img((L.tostring(TS) + "Buildings/" + L.tostring(color) + " Buildings/Castle.png"))
			LG.setColor(0, 0, 0, 0.22)
			LG.ellipse("fill", o.get("x"), (o.get("y") - 2), 150, 12)
			LG.setColor(1, 1, 1)
			if L.t(castle):
				still(castle, o.get("x"), (o.get("y") + 8), 1.05, 248)
		elif (o.get("kind") == "farm"):
			LG.setColor(0.47, 0.3, 0.18)
			LG.rectangle("fill", (o.get("x") - 64), (o.get("y") - 18), 128, 44, 6)
			for r in range(0, int(3) + 1):
				LG.setColor(0.36, 0.22, 0.16)
				LG.rectangle("fill", (o.get("x") - 60), ((o.get("y") - 14) + (r * 11)), 120, 4, 2)
				for k in range(0, int(6) + 1):
					var sway = (sin((((t * 2) + k) + r)) * 1.5)
					LG.setColor(0.43, 0.73, 0.28)
					LG.rectangle("fill", (((o.get("x") - 54) + (k * 17)) + sway), ((o.get("y") - 20) + (r * 11)), 4, 7, 2)
					LG.setColor(0.58, 0.86, 0.38)
					LG.rectangle("fill", (((o.get("x") - 56) + (k * 17)) + sway), ((o.get("y") - 19) + (r * 11)), 3, 3, 1)
		elif (o.get("kind") == "pen"):
			var x0 = (o.get("x") - 92)
			var x1 = (o.get("x") + 92)
			var y0 = (o.get("y") - 14)
			var y1 = (o.get("y") + 40)
			LG.setColor(0.44, 0.27, 0.15)
			LG.rectangle("fill", x0, y0, (x1 - x0), 4)
			LG.rectangle("fill", x0, (y0 + 12), (x1 - x0), 3)
			LG.rectangle("fill", x0, y1, 70, 4)
			LG.rectangle("fill", (x1 - 70), y1, 70, 4)
			LG.rectangle("fill", x0, (y1 + 10), 70, 3)
			LG.rectangle("fill", (x1 - 70), (y1 + 10), 70, 3)
			for k_2 in range(0, int(8) + 1):
				var px = (x0 + (k_2 * L.div((x1 - x0), 8)))
				LG.setColor(0.55, 0.36, 0.21)
				LG.rectangle("fill", (px - 3), (y0 - 8), 6, 26, 2)
				if ((k_2 <= 3) or (k_2 >= 5)):
					LG.rectangle("fill", (px - 3), (y1 - 8), 6, 26, 2)
			LG.rectangle("fill", (x0 - 3), y0, 6, ((y1 - y0) + 14))
			LG.rectangle("fill", (x1 - 3), y0, 6, ((y1 - y0) + 14))
		elif (o.get("kind") == "anim"):
			var a_2 = strip(o.get("path"))
			if L.t(a_2):
				LG.setColor(0, 0, 0, 0.18)
				LG.ellipse("fill", o.get("x"), (o.get("y") - 2), 14, 4)
				LG.setColor(1, 1, 1)
				anim(a_2, o.get("x"), o.get("y"), o.get("s"), t, o.get("fps"), o.get("flip"), (o.get("foot") if L.t(o.get("foot")) else 132))

func draw_(color = null, t = null, tileColor = null, _x1 = null, _x2 = null, _x3 = null):
	color = (color if L.t(color) else "Blue")
	var bg = img(BG_PATH)
	if L.t(bg):
		LG.setColor(1, 1, 1)
		LG.draw(bg, 0, 0, 0, L.div(W, bg.getWidth()), L.div(H, bg.getHeight()))
		drawExtras(t)
		drawObjects(color, t, true)
		drawChimneySmoke(175, 360, t)
		drawChimneySmoke(545, 360, (t + 1.3))
		return true
	var water = img((L.tostring(TS) + "Terrain/Tileset/Water Background color.png"))
	var tiles = img((L.tostring(TS) + "Terrain/Tileset/Tilemap_color" + L.tostring((tileColor if L.t(tileColor) else 1)) + ".png"))
	if (not (L.t(water) and L.t(tiles))):
		return false
	LG.setColor(1, 1, 1)
	var ww = water.getWidth()
	for x in L.irange(0, W, (ww * S)):
		for y in L.irange(0, H, (ww * S)):
			LG.draw(water, x, y, 0, S, S)
	if ((not L.t(staticCanvas)) or (staticColor != tileColor)):
		staticCanvas = buildStatic(tiles)
		staticColor = tileColor
	var foam = strip((L.tostring(TS) + "Terrain/Tileset/Water Foam.png"), 192)
	if L.t(foam):
		var fi = (L.mod(L.floor_((t * 10)), L.length(foam.get("quads"))) + 1)
		for c in range(0, int((COLS - 1)) + 1):
			for r in range(0, int((ROWS - 1)) + 1):
				if (L.t(isLand(c, r)) and ((((not L.t(isLand((c - 1), r))) or (not L.t(isLand((c + 1), r)))) or (not L.t(isLand(c, (r - 1))))) or (not L.t(isLand(c, (r + 1)))))):
					LG.draw(foam.get("img"), foam.get("quads").get(L.k(fi)), ((c * T) + L.div(T, 2)), ((r * T) + L.div(T, 2)), 0, S, S, 96, 96)
	LG.draw(staticCanvas, 0, 0)
	var wr = strip((L.tostring(TS) + "Terrain/Decorations/Rocks in the Water/Water Rocks_01.png"))
	if L.t(wr):
		var __it12 = {1: {1: 30, 2: 250}, 2: {1: 690, 2: 300}, 3: {1: 22, 2: 850}, 4: {1: 700, 2: 860}}
		for _u in L.ipairs(__it12):
			var q = __it12[_u]
			anim(wr, q.get(1), q.get(2), 0.7, (t + (q.get(1) * 0.01)), 8, false)
	drawObjects(color, t, false)
	var dx = 556
	var dy = 1070
	LG.setColor(0, 0, 0, 0.18)
	LG.rectangle("fill", (dx + 6), (dy + 8), 164, 46)
	for k in range(0, int(2) + 1):
		LG.setColor(0.36, 0.22, 0.16)
		LG.rectangle("fill", ((dx + 8) + (k * 70)), (dy + 28), 8, 40)
	for k_2 in range(0, int(9) + 1):
		LG.setColor((0.66 if (L.mod(k_2, 2) == 0) else 0.58), (0.45 if (L.mod(k_2, 2) == 0) else 0.39), (0.24 if (L.mod(k_2, 2) == 0) else 0.2))
		LG.rectangle("fill", (dx + (k_2 * 16)), dy, 15, 36)
	LG.setColor(0.36, 0.22, 0.16)
	LG.rectangle("fill", dx, (dy - 2), 162, 4)
	var fp = strip((L.tostring(TS) + "Units/" + L.tostring(color) + " Units/Pawn/Pawn_Idle.png"))
	if L.t(fp):
		LG.setColor(1, 1, 1)
		anim(fp, (dx + 132), (dy + 22), 0.45, t, 6, false, 140)
	LG.setColor(0.32, 0.19, 0.15)
	LG.setLineWidth(2)
	LG.line((dx + 142), (dy - 18), (dx + 188), (dy - 46))
	LG.line((dx + 188), (dy - 46), (dx + 196), ((dy + 48) + (sin((t * 2)) * 3)))
	LG.setLineWidth(1)
	var duck = strip((L.tostring(TS) + "Terrain/Decorations/Rubber Duck/Rubber duck.png"), 32)
	if L.t(duck):
		LG.setColor(1, 1, 1)
		anim(duck, (640 + (sin((t * 0.6)) * 30)), (1150 + (sin((t * 2)) * 2)), 1.3, t, 4, (cos((t * 0.6)) < 0), 26)
	var wr2 = strip((L.tostring(TS) + "Terrain/Decorations/Rocks in the Water/Water Rocks_03.png"))
	var wr3 = strip((L.tostring(TS) + "Terrain/Decorations/Rocks in the Water/Water Rocks_04.png"))
	if L.t(wr2):
		anim(wr2, 520, 1168, 0.6, t, 8, false)
	if L.t(wr3):
		anim(wr3, 700, 1040, 0.55, (t + 1), 8, false)
		anim(wr3, 18, 1180, 0.5, (t + 2), 8, true)
	for i in range(1, int(2) + 1):
		var period = (3.2 + (i * 0.9))
		var ph = L.div(L.mod((t + (i * 1.7)), period), 1.1)
		var fx0 = (520 if (i == 1) else 0)
		var fy0 = (1186 if (i == 1) else 886)
		if (ph < 1):
			var fx = (fx0 + (ph * 60))
			var fy = (fy0 - (sin((ph * PI)) * 46))
			var ang = ((ph - 0.5) * 2.2)
			LG.push()
			LG.translate(fx, fy)
			LG.rotate(ang)
			LG.setColor(0.9, 0.57, 0.23)
			LG.ellipse("fill", 0, 0, 11, 5)
			LG.polygon("fill", (-9), 0, (-17), (-6), (-17), 6)
			LG.setColor(1, 1, 1)
			LG.circle("fill", 6, (-1), 1.6)
			LG.pop()
		elif (ph < 1.35):
			var k_3 = L.div((ph - 1), 0.35)
			LG.setColor(1, 1, 1, (0.8 * (1 - k_3)))
			LG.ellipse("line", (fx0 + 60), fy0, (6 + (k_3 * 16)), (2 + (k_3 * 5)))
			LG.ellipse("line", fx0, fy0, (4 + (k_3 * 10)), (1 + (k_3 * 3)))
	for i_2 in range(1, int(3) + 1):
		var cl = img((L.tostring(TS) + "Terrain/Decorations/Clouds/Clouds_0" + L.tostring((i_2 + 2)) + ".png"))
		if L.t(cl):
			var x_2 = (L.mod(((t * (8 + (i_2 * 3))) + (i_2 * 300)), (W + 500)) - 300)
			LG.setColor(1, 1, 1, 0.55)
			LG.draw(cl, x_2, (250 + (i_2 * 150)), 0, 0.6, 0.6, L.div(cl.getWidth(), 2), L.div(cl.getHeight(), 2))
	LG.setColor(1, 1, 1)
	return true

