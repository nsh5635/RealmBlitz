extends Node
## kinetic_scroll.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var FRICTION
var MIN_SPEED
var MAX_SPEED
var RUBBER
var MAX_OVER
var SPRING
var DRAG_START


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	FRICTION = 4.2
	MIN_SPEED = 18
	MAX_SPEED = 5200
	RUBBER = 0.38
	MAX_OVER = 140
	SPRING = 14
	DRAG_START = 10

func new(_x1 = null, _x2 = null, _x3 = null):
	return {"pos": 0, "vel": 0, "max": 0, "down": false, "dragged": false, "pressY": 0, "pressPos": 0, "lastY": 0, "lastT": 0, "row": 0, "atEdge": false, "ticks": 0, "edges": 0}

func reset(s = null, _x1 = null, _x2 = null, _x3 = null):
	s["pos"] = 0
	s["vel"] = 0
	s["down"] = false
	s["dragged"] = false
	s["row"] = 0
	s["atEdge"] = true

func now(_x1 = null, _x2 = null, _x3 = null):
	return LOV.timer_getTime()

func rubber(over = null, _x1 = null, _x2 = null, _x3 = null):
	var k = MAX_OVER
	return (k * (1 - L.div(1, (L.div((over * RUBBER), k) + 1))))

func press(s = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	s["down"] = true
	s["dragged"] = false
	s["pressY"] = y
	s["pressPos"] = s.get("pos")
	s["lastY"] = y
	s["lastT"] = now()
	s["vel"] = 0

func move_(s = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(s.get("down"))):
		return
	if ((not L.t(s.get("dragged"))) and (abs((s.get("pressY") - y)) > DRAG_START)):
		s["dragged"] = true
	if (not L.t(s.get("dragged"))):
		return
	var t = now()
	var dt = (t - s.get("lastT"))
	if (dt > 0.001):
		var v = L.div((s.get("lastY") - y), dt)
		s["vel"] = ((s.get("vel") * 0.35) + (v * 0.65))
		s["lastY"] = y
		s["lastT"] = t
	var raw = (s.get("pressPos") + (s.get("pressY") - y))
	if (raw < 0):
		s["pos"] = (-rubber((-raw)))
	elif (raw > s.get("max")):
		s["pos"] = (s.get("max") + rubber((raw - s.get("max"))))
	else:
		s["pos"] = raw

func release(s = null, _x1 = null, _x2 = null, _x3 = null):
	var was = s.get("dragged")
	if (L.t(s.get("down")) and L.t(s.get("dragged"))):
		if ((now() - s.get("lastT")) > 0.08):
			s["vel"] = 0
		s["vel"] = L.lmax((-MAX_SPEED), L.lmin(MAX_SPEED, s.get("vel")))
	else:
		s["vel"] = 0
	s["down"] = false
	s["dragged"] = false
	return was

func wheel(s = null, dy = null, _x1 = null, _x2 = null, _x3 = null):
	s["vel"] = (s.get("vel") - (dy * 900))

func update_(s = null, dt = null, rowH = null, _x1 = null, _x2 = null, _x3 = null):
	dt = L.lmin(dt, 0.05)
	if (not L.t(s.get("down"))):
		if ((s.get("pos") < 0) or (s.get("pos") > s.get("max"))):
			var target = 0
			if (s.get("pos") > s.get("max")):
				target = s.get("max")
			s["vel"] = (s.get("vel") * exp(((-18) * dt)))
			s["pos"] = (s.get("pos") + (s.get("vel") * dt))
			s["pos"] = (s.get("pos") + ((target - s.get("pos")) * L.lmin(1, (SPRING * dt))))
			if ((abs((target - s.get("pos"))) < 0.5) and (abs(s.get("vel")) < MIN_SPEED)):
				s["pos"] = target
				s["vel"] = 0
		elif (s.get("vel") != 0):
			s["pos"] = (s.get("pos") + (s.get("vel") * dt))
			s["vel"] = (s.get("vel") * exp(((-FRICTION) * dt)))
			if (abs(s.get("vel")) < MIN_SPEED):
				s["vel"] = 0
			if (s.get("pos") < ((-MAX_OVER) * 0.5)):
				s["pos"] = ((-MAX_OVER) * 0.5)
			if (s.get("pos") > (s.get("max") + (MAX_OVER * 0.5))):
				s["pos"] = (s.get("max") + (MAX_OVER * 0.5))
	var crossed = 0
	var h = (rowH if L.t(rowH) else 0)
	if (h > 0):
		var inside = L.lmax(0, L.lmin(s.get("max"), s.get("pos")))
		var r = L.floor_((L.div(inside, h) + 0.5))
		if (r != s.get("row")):
			crossed = abs((r - s.get("row")))
			s["row"] = r
			s["ticks"] = (s.get("ticks") + crossed)
	var edge = false
	if ((s.get("max") > 0) and ((s.get("pos") <= 0) or (s.get("pos") >= s.get("max")))):
		edge = true
	var hitEdge = false
	if (L.t(edge) and (not L.t(s.get("atEdge")))):
		hitEdge = true
		s["edges"] = (s.get("edges") + 1)
	s["atEdge"] = edge
	return [crossed, hitEdge]

func offset(s = null, _x1 = null, _x2 = null, _x3 = null):
	return L.floor_((s.get("pos") + 0.5))

