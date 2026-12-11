extends Node
## deck_dial.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var STEP
var SHOW
var PX_PER_CARD
var FRICTION
var SNAP


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	STEP = 13
	SHOW = 3
	PX_PER_CARD = 110
	FRICTION = 6.0
	SNAP = 14.0

func new(n = null, _x1 = null, _x2 = null, _x3 = null):
	return {"n": n, "pos": 0, "vel": 0, "drag": null, "tickIdx": 0}

func wrap_(k = null, n = null, _x1 = null, _x2 = null, _x3 = null):
	if (n <= 0):
		return 0
	k = L.mod(k, n)
	if (k >= L.div(n, 2)):
		k = (k - n)
	return k

func center(d = null, _x1 = null, _x2 = null, _x3 = null):
	if (d.get("n") <= 0):
		return null
	return (L.mod(L.floor_((d.get("pos") + 0.5)), d.get("n")) + 1)

func press(d = null, x = null, _x1 = null, _x2 = null, _x3 = null):
	d["drag"] = {"x0": x, "pos0": d.get("pos")}
	d["vel"] = 0

func move_(d = null, x = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(d.get("drag"))):
		return
	var np = (d.get("drag").get("pos0") - L.div((x - d.get("drag").get("x0")), PX_PER_CARD))
	if (L.t(dt) and (dt > 0)):
		d["vel"] = ((L.div((np - d.get("pos")), dt) * 0.6) + (d.get("vel") * 0.4))
	d["pos"] = np

func release(d = null, _x1 = null, _x2 = null, _x3 = null):
	d["drag"] = null
	d["vel"] = L.lmax((-12), L.lmin(12, d.get("vel")))

func focus(d = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	var k = wrap_(((i - 1) - d.get("pos")), d.get("n"))
	d["target"] = (d.get("pos") + k)
	d["vel"] = 0

func update_(d = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(d.get("drag"))):
		if L.t(d.get("target")):
			d["pos"] = (d.get("pos") + ((d.get("target") - d.get("pos")) * L.lmin(1, (dt * SNAP))))
			if (abs((d.get("target") - d.get("pos"))) < 0.002):
				d["pos"] = d.get("target")
				d["target"] = null
		else:
			d["pos"] = (d.get("pos") + (d.get("vel") * dt))
			d["vel"] = (d.get("vel") * L.lmax(0, (1 - (FRICTION * dt))))
			if (abs(d.get("vel")) < 1.5):
				var goal = L.floor_((d.get("pos") + 0.5))
				d["pos"] = (d.get("pos") + ((goal - d.get("pos")) * L.lmin(1, (dt * SNAP))))
				d["vel"] = (d.get("vel") * 0.5)
	var idx = L.floor_((d.get("pos") + 0.5))
	var ticks = abs((idx - d.get("tickIdx")))
	d["tickIdx"] = idx
	return ticks

func layout(d = null, g = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	for i in range(1, int(d.get("n")) + 1):
		var k = wrap_(((i - 1) - d.get("pos")), d.get("n"))
		if (abs(k) <= (SHOW + 0.6)):
			var a = L.div(((k * STEP) * PI), 180)
			L.tinsert(list, {"i": i, "k": k, "ang": a, "x": (g.get("px") + (sin(a) * g.get("r"))), "y": (g.get("py") - (cos(a) * g.get("r"))), "front": L.lmax(0, (1 - L.div(abs(k), (SHOW + 0.6))))})
	var __lf1 = func(a_2 = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (abs(a_2.get("k")) > abs(b.get("k")))
	L.tsort(list, __lf1)
	return list

func hit(list = null, x = null, y = null, cw = null, ch = null, _x1 = null, _x2 = null, _x3 = null):
	for j in L.irange(L.length(list), 1, (-1)):
		var c = list.get(L.k(j))
		var dx = (x - c.get("x"))
		var dy = (y - c.get("y"))
		var ca = cos((-c.get("ang")))
		var sa = sin((-c.get("ang")))
		var lx = ((dx * ca) - (dy * sa))
		var ly = ((dx * sa) + (dy * ca))
		if ((abs(lx) <= L.div(cw, 2)) and (abs(ly) <= L.div(ch, 2))):
			return c.get("i")
	return null

