extends Node
## card_face.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var W
var H
var PAPER
var INK
var RAINBOW


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	var __a1 = 230
	var __a2 = 321
	W = __a1
	H = __a2
	PAPER = {1: 0.96, 2: 0.92, 3: 0.82}
	INK = {1: 0.16, 2: 0.11, 3: 0.08}
	RAINBOW = {1: {1: 1, 2: 0.35, 3: 0.35}, 2: {1: 1, 2: 0.75, 3: 0.24}, 3: {1: 0.35, 2: 0.82, 3: 0.47}, 4: {1: 0.31, 2: 0.63, 3: 1}, 5: {1: 0.75, 2: 0.43, 3: 1}}

func txt(s = null, x = null, y = null, w = null, align = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(col.get(1), col.get(2), col.get(3), (col.get(4) if L.t(col.get(4)) else 1))
	LG.printf(s, x, y, L.div(w, sc), align, 0, sc, sc)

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

func draw_(c = null, artFn = null, _x1 = null, _x2 = null, _x3 = null):
	var W_2 = W
	var H_2 = H
	var gi = CardGrade.info(c.get("grade"))
	var ri = UnitCatalog.raceInfo(c.get("race"))
	var col = ri.get("color")
	var fh = LG.getFont().getHeight()
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", 3, 7, W_2, H_2, 12)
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
	LG.setColor(PAPER)
	LG.rectangle("fill", 12, 12, (W_2 - 24), 30, 15)
	LG.setColor(0.24, 0.18, 0.12)
	LG.setLineWidth(2)
	LG.rectangle("line", 12, 12, (W_2 - 24), 30, 15)
	LG.setColor(0.24, 0.18, 0.13)
	LG.rectangle("fill", 17, 16, 40, 22, 6)
	txt(("Lv." + L.tostring(L.tostring((c.get("level") if L.t(c.get("level")) else 1)))), 17, (27 - L.div((fh * 0.6), 2)), 40, "center", 0.6, {1: 1, 2: 0.93, 3: 0.78})
	txt((c.get("name") if L.t(c.get("name")) else ""), 62, (27 - L.div((fh * 0.82), 2)), (W_2 - 110), "left", 0.82, INK)
	LG.setColor(0.16, 0.08, 0.16)
	LG.circle("fill", (W_2 - 30), 27, 15)
	LG.setColor(0.8, 0.24, 0.84)
	LG.circle("fill", (W_2 - 30), 27, 13)
	txt(L.tostring((c.get("cost") if L.t(c.get("cost")) else 0)), (W_2 - 45), (27 - L.div((fh * 0.85), 2)), 30, "center", 0.85, {1: 1, 2: 1, 3: 1})
	var ax = 16
	var ay = 48
	var aw = (W_2 - 32)
	var ah = 128
	LG.setColor(0.31, 0.24, 0.17)
	LG.rectangle("fill", (ax - 2), (ay - 2), (aw + 4), (ah + 4))
	LG.setColor(((gi.get("color").get(1) * 0.3) + 0.6), ((gi.get("color").get(2) * 0.3) + 0.6), ((gi.get("color").get(3) * 0.3) + 0.6))
	LG.rectangle("fill", ax, ay, aw, ah)
	if L.t(artFn):
		artFn.call(ax, ay, aw, ah)
	var ty = ((ay + ah) + 5)
	LG.setColor(PAPER)
	LG.rectangle("fill", 12, ty, (W_2 - 24), 24, 12)
	LG.setColor(0.24, 0.18, 0.12)
	LG.rectangle("line", 12, ty, (W_2 - 24), 24, 12)
	txt((c.get("typeLine") if L.t(c.get("typeLine")) else "유닛"), 20, ((ty + 12) - L.div((fh * 0.6), 2)), (W_2 - 90), "left", 0.6, INK)
	for s in range(1, int(gi.get("stars")) + 1):
		star(((W_2 - 24) - ((s - 1) * 13)), (ty + 12), 6)
	var by = (ty + 30)
	LG.setColor(PAPER)
	LG.rectangle("fill", 16, by, (W_2 - 32), ((H_2 - 16) - by))
	LG.setColor(0.24, 0.18, 0.12)
	LG.setLineWidth(1)
	LG.rectangle("line", 16, by, (W_2 - 32), ((H_2 - 16) - by))
	txt((c.get("desc") if L.t(c.get("desc")) else ""), 22, (by + 5), (W_2 - 44), "left", 0.56, INK)
	if (L.t(c.get("flavor")) and (c.get("flavor") != "")):
		txt(c.get("flavor"), 24, (H_2 - 58), (W_2 - 80), "left", 0.5, {1: 0.45, 2: 0.36, 3: 0.27})
	var pt = (L.tostring(L.tostring((c.get("atk") if L.t(c.get("atk")) else 0))) + "/" + L.tostring(L.tostring((c.get("hp") if L.t(c.get("hp")) else 0))))
	LG.setColor(0.91, 0.86, 0.77)
	LG.rectangle("fill", (W_2 - 70), (H_2 - 32), 58, 24, 6)
	LG.setColor(0.16, 0.12, 0.08)
	LG.setLineWidth(2)
	LG.rectangle("line", (W_2 - 70), (H_2 - 32), 58, 24, 6)
	LG.setLineWidth(1)
	txt(pt, (W_2 - 70), ((H_2 - 20) - L.div((fh * 0.68), 2)), 58, "center", 0.68, INK)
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

