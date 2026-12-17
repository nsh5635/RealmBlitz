extends Node
## px_fx.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var DEFS
var MAX
var list
var cache


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	DEFS = {"meteor": {"glow": true, "file": "art/fx/px/meteor.png", "fw": 261, "fh": 224, "cols": 7, "n": 40, "fps": 15, "px": 150, "py": 198}, "freeze": {"glow": true, "center": true, "file": "art/fx/px/freeze.png", "fw": 261, "fh": 103, "cols": 7, "n": 37, "fps": 15, "px": 22, "py": 86}, "lightning": {"glow": true, "file": "art/fx/px/lightning.png", "fw": 235, "fh": 265, "cols": 8, "n": 34, "fps": 15, "px": 117, "py": 228}, "trap": {"center": true, "file": "art/fx/px/trap.png", "fw": 197, "fh": 80, "cols": 10, "n": 34, "fps": 15, "px": 22, "py": 65}, "heal": {"glow": true, "file": "art/fx/px/heal.png", "fw": 238, "fh": 119, "cols": 8, "n": 37, "fps": 15, "px": 119, "py": 86}, "warcry": {"glow": true, "file": "art/fx/px/warcry.png", "fw": 174, "fh": 150, "cols": 11, "n": 28, "fps": 15, "px": 87, "py": 123}, "poof": {"file": "art/fx/px/poof.png", "fw": 95, "fh": 80, "cols": 21, "n": 22, "fps": 15, "px": 45, "py": 67}, "hit": {"file": "art/fx/px/hit.png", "fw": 125, "fh": 75, "cols": 16, "n": 16, "fps": 30, "px": 36, "py": 58}, "crit": {"glow": true, "file": "art/fx/px/crit.png", "fw": 178, "fh": 135, "cols": 11, "n": 25, "fps": 30, "px": 79, "py": 104}, "fire_hit": {"glow": true, "file": "art/fx/px/fire_hit.png", "fw": 178, "fh": 135, "cols": 11, "n": 22, "fps": 30, "px": 79, "py": 104}, "ice_hit": {"file": "art/fx/px/ice_hit.png", "fw": 190, "fh": 112, "cols": 10, "n": 14, "fps": 15, "px": 60, "py": 89}, "zap_hit": {"glow": true, "file": "art/fx/px/zap_hit.png", "fw": 132, "fh": 108, "cols": 15, "n": 28, "fps": 30, "px": 76, "py": 54}, "wind_hit": {"file": "art/fx/px/wind_hit.png", "fw": 147, "fh": 151, "cols": 13, "n": 16, "fps": 15, "px": 78, "py": 135}, "proj_fire": {"glow": true, "loop": true, "file": "art/fx/px/proj_fire.png", "fw": 121, "fh": 57, "cols": 16, "n": 18, "fps": 15, "px": 96, "py": 28}, "proj_ice": {"glow": true, "loop": true, "file": "art/fx/px/proj_ice.png", "fw": 146, "fh": 54, "cols": 12, "n": 12, "fps": 15, "px": 131, "py": 27}, "boom": {"glow": true, "file": "art/fx/px/boom.png", "fw": 309, "fh": 260, "cols": 6, "n": 37, "fps": 15, "px": 158, "py": 226}}
	MAX = 40
	list = {}
	cache = {}

func sheet(kind = null, _x1 = null, _x2 = null, _x3 = null):
	var d = DEFS.get(L.k(kind))
	if (not L.t(d)):
		return null
	if (cache.get(L.k(kind)) == null):
		cache[L.k(kind)] = false
		if L.t(LOV.filesystem_getInfo(d.get("file"))):
			var __m = L.pcall(Callable(LG, "newImage"), [d.get("file")])
			var ok = __m[0] if __m.size() > 0 else null
			var im = __m[1] if __m.size() > 1 else null
			if (L.t(ok) and L.t(im)):
				im.setFilter("linear", "linear")
				var quads = {}
				for i in range(0, int((d.get("n") - 1)) + 1):
					var cx = L.mod(i, d.get("cols"))
					var cy = L.floor_(L.div(i, d.get("cols")))
					quads[(i + 1)] = LG.newQuad((cx * d.get("fw")), (cy * d.get("fh")), d.get("fw"), d.get("fh"), im.getWidth(), im.getHeight())
				cache[L.k(kind)] = {"img": im, "quads": quads}
	return (cache.get(L.k(kind)) if L.t(cache.get(L.k(kind))) else null)

func spawn(kind = null, x = null, y = null, scale = null, delay = null, startT = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(DEFS.get(L.k(kind)))):
		return
	if (L.length(list) >= MAX):
		L.tremove(list, 1)
	var t = (startT if L.t(startT) else 0)
	if (L.t(delay) and (delay > 0)):
		t = (-delay)
	L.tinsert(list, {"kind": kind, "x": x, "y": y, "scale": (scale if L.t(scale) else 2), "t": t})

func drawProj(kind = null, x = null, y = null, ang = null, scale = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var d = DEFS.get(L.k(kind))
	var s = sheet(kind)
	if ((not L.t(d)) or (not L.t(s))):
		return false
	var idx = (L.mod(L.floor_((t * d.get("fps"))), d.get("n")) + 1)
	LG.setColor(1, 1, 1, 1)
	LG.draw(s.get("img"), s.get("quads").get(L.k(idx)), x, y, ang, scale, scale, d.get("px"), d.get("py"))
	if L.t(d.get("glow")):
		LG.setBlendMode("add")
		LG.setColor(1, 1, 1, 0.45)
		LG.draw(s.get("img"), s.get("quads").get(L.k(idx)), x, y, ang, scale, scale, d.get("px"), d.get("py"))
		LG.setBlendMode("alpha")
	LG.setColor(1, 1, 1, 1)
	return true

func count(kind = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	for _u in L.ipairs(list):
		var e = list[_u]
		if (e.get("kind") == kind):
			n = (n + 1)
	return n

func clear_(_x1 = null, _x2 = null, _x3 = null):
	list = {}

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.irange(L.length(list), 1, (-1)):
		var e = list.get(L.k(i))
		e["t"] = (e.get("t") + dt)
		var d = DEFS.get(L.k(e.get("kind")))
		if (e.get("t") >= L.div(d.get("n"), d.get("fps"))):
			L.tremove(list, i)

func draw_(rot = null, _x1 = null, _x2 = null, _x3 = null):
	rot = (rot if L.t(rot) else 0)
	for _u in L.ipairs(list):
		var e = list[_u]
		if (e.get("t") >= 0):
			var d = DEFS.get(L.k(e.get("kind")))
			var s = sheet(e.get("kind"))
			if L.t(s):
				var idx = L.lmin(d.get("n"), (L.floor_((e.get("t") * d.get("fps"))) + 1))
				var ox = d.get("px")
				if L.t(d.get("center")):
					ox = L.div(d.get("fw"), 2)
				LG.setColor(1, 1, 1, 1)
				LG.draw(s.get("img"), s.get("quads").get(L.k(idx)), e.get("x"), e.get("y"), rot, e.get("scale"), e.get("scale"), ox, d.get("py"))
				if L.t(d.get("glow")):
					LG.setBlendMode("add")
					LG.setColor(1, 1, 1, 0.45)
					LG.draw(s.get("img"), s.get("quads").get(L.k(idx)), e.get("x"), e.get("y"), rot, e.get("scale"), e.get("scale"), ox, d.get("py"))
					LG.setBlendMode("alpha")
	LG.setColor(1, 1, 1, 1)

