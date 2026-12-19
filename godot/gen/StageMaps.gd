extends Node
## stage_maps.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var COUNT
var TEST_ONLY
var TEST_MAPS
var OLD_TEST_MAPS
var HARD_MAPS
var PATH
var WEATHER
var WEATHER_LABEL
var DIFF_LABEL
var DIFF_COLOR
var cache
var parser
var TREE_R
var ROCK_R


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	COUNT = 45
	TEST_ONLY = true
	TEST_MAPS = {1: 41, 2: 45, 3: 42, 4: 43, 5: 44}
	OLD_TEST_MAPS = {1: 33, 2: 34, 3: 37, 4: 38}
	HARD_MAPS = {1: 43, 2: 42, 3: 41, 4: 44}
	PATH = "maps/stage_%02d.lua"
	WEATHER = {1: "clear", 2: "clear", 3: "rain", 4: "leaves", 5: "lightning", 6: "snow", 7: "rain", 8: "thunderrain", 9: "blizzard", 10: "thunderrain", 11: "clear", 12: "snow", 13: "leaves", 14: "clear", 15: "rain", 16: "clear", 17: "blizzard", 18: "clear", 19: "clear", 20: "lightning", 21: "thunderrain", 22: "thunderrain", 23: "clear", 24: "leaves", 25: "snow", 26: "clear", 27: "leaves", 28: "clear", 29: "lightning", 30: "thunderrain", 31: "blizzard", 32: "rain", 33: "clear", 34: "snow", 35: "clear", 36: "rain", 37: "clear", 38: "leaves", 39: "rain", 40: "clear", 41: "clear", 42: "snow", 43: "clear", 44: "clear", 45: "clear"}
	WEATHER_LABEL = {"clear": "맑음", "leaves": "낙엽 바람", "rain": "비", "lightning": "번개", "snow": "눈", "blizzard": "눈보라", "thunderrain": "비 + 번개"}
	DIFF_LABEL = {"easy": "쉬움", "normal": "보통", "hard": "어려움"}
	DIFF_COLOR = {"easy": {1: 0.45, 2: 1.0, 3: 0.55}, "normal": {1: 1.0, 2: 0.85, 3: 0.35}, "hard": {1: 1.0, 2: 0.42, 3: 0.4}}
	cache = {}
	parser = null
	TREE_R = 20
	ROCK_R = 18

func weatherFor(index = null, _x1 = null, _x2 = null, _x3 = null):
	return (WEATHER.get(L.k(index)) if L.t(WEATHER.get(L.k(index))) else "clear")

func setParser(fn = null, _x1 = null, _x2 = null, _x3 = null):
	parser = fn

func readFile(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(LOV) and L.t(LOV.get("filesystem"))):
		if (not L.t(LOV.filesystem_getInfo(path))):
			return null
		return LOV.filesystem_read(path)
	var f = LOV.io.get("open").call(path, "r")
	if (not L.t(f)):
		return null
	var s = f.read("*a")
	f.close()
	return s

func indexForStage(stage = null, _x1 = null, _x2 = null, _x3 = null):
	stage = L.lmax(1, (stage if L.t(stage) else 1))
	if L.t(TEST_ONLY):
		return TEST_MAPS.get(L.k((L.mod((stage - 1), L.length(TEST_MAPS)) + 1)))
	return (L.mod((stage - 1), 10) + 1)

func load_(index = null, _x1 = null, _x2 = null, _x3 = null):
	if (cache.get(L.k(index)) != null):
		return (cache.get(L.k(index)) if L.t(cache.get(L.k(index))) else null)
	var path = L.format(PATH, [index])
	var src = readFile(path)
	var data = (parser.call(src) if (L.t(src) and L.t(parser)) else (parser if L.t(src) else src))
	cache[L.k(index)] = (data if L.t(data) else false)
	return data

func dist(ax = null, ay = null, bx = null, by = null, _x1 = null, _x2 = null, _x3 = null):
	var dx = (ax - bx)
	var dy = (ay - by)
	return sqrt(((dx * dx) + (dy * dy)))

func obstacleDist(o = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(o.get("w")):
		var cx = L.lmax(o.get("x"), L.lmin(x, (o.get("x") + o.get("w"))))
		var cy = L.lmax(o.get("y"), L.lmin(y, (o.get("y") + o.get("h"))))
		return dist(x, y, cx, cy)
	return (dist(x, y, o.get("x"), o.get("y")) - o.get("r"))

func obstacles(m = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	var __it1 = (m.get("trees") if L.t(m.get("trees")) else {})
	for _u in L.ipairs(__it1):
		var t = __it1[_u]
		L.tinsert(list, {"x": t.get("x"), "y": t.get("y"), "r": TREE_R, "kind": "나무"})
	var __it2 = (m.get("rocks") if L.t(m.get("rocks")) else {})
	for _u_2 in L.ipairs(__it2):
		var r = __it2[_u_2]
		L.tinsert(list, {"x": r.get("x"), "y": r.get("y"), "r": ROCK_R, "kind": "바위"})
	var __it3 = (m.get("ponds") if L.t(m.get("ponds")) else {})
	for _u_3 in L.ipairs(__it3):
		var p = __it3[_u_3]
		L.tinsert(list, {"x": p.get("x"), "y": p.get("y"), "w": p.get("w"), "h": p.get("h"), "rect": true, "kind": "연못"})
	var __it4 = (m.get("blocks") if L.t(m.get("blocks")) else {})
	for _u_4 in L.ipairs(__it4):
		var p_2 = __it4[_u_4]
		L.tinsert(list, {"x": p_2.get("x"), "y": p_2.get("y"), "w": p_2.get("w"), "h": p_2.get("h"), "rect": true, "kind": "용암·얼음"})
	var __it5 = (m.get("ground").get("cliffs") if L.t(m.get("ground")) else {})
	for _u_5 in L.ipairs(__it5):
		var cl = __it5[_u_5]
		L.tinsert(list, {"x": (cl.get(1) * 64), "y": (cl.get(2) * 64), "w": (((cl.get(3) - cl.get(1)) + 1) * 64), "h": (((cl.get(4) - cl.get(2)) + 2) * 64), "rect": true, "kind": "고원"})
	return list

func validate(m = null, _mod_Nav = null, mapW = null, mapH = null, _x1 = null, _x2 = null, _x3 = null):
	var errs = {}
	var err = func(s = null, _x1 = null, _x2 = null, _x3 = null):
		L.tinsert(errs, s)
	var __a6 = (mapW if L.t(mapW) else 1400)
	var __a7 = (mapH if L.t(mapH) else 720)
	mapW = __a6
	mapH = __a7
	if (not L.t(m)):
		return {1: "맵 파일을 읽을 수 없음"}
	if ((L.length((m.get("blueSlots") if L.t(m.get("blueSlots")) else {})) != 5) or (L.length((m.get("redSlots") if L.t(m.get("redSlots")) else {})) != 5)):
		err.call("건물 슬롯이 진영별 5개가 아님")
	var __it8 = {1: "blueBasePos", 2: "redBasePos", 3: "blueMinePos", 4: "redMinePos", 5: "blueDefenseSpot", 6: "redDefenseSpot"}
	for _u in L.ipairs(__it8):
		var k = __it8[_u]
		if (not L.t(m.get(L.k(k)))):
			err.call((L.tostring(k) + " 없음"))
	if (L.length(errs) > 0):
		return errs
	var obs = obstacles(m)
	var keyPts = {}
	var __it9 = m.get("blueSlots")
	for i in L.ipairs(__it9):
		var s = __it9[i]
		L.tinsert(keyPts, {1: s.get("x"), 2: s.get("y"), 3: 38, 4: ("아군 슬롯" + L.tostring(i))})
	var __it10 = m.get("redSlots")
	for i_2 in L.ipairs(__it10):
		var s_2 = __it10[i_2]
		L.tinsert(keyPts, {1: s_2.get("x"), 2: s_2.get("y"), 3: 38, 4: ("적군 슬롯" + L.tostring(i_2))})
	L.tinsert(keyPts, {1: m.get("blueBasePos").get("x"), 2: m.get("blueBasePos").get("y"), 3: 85, 4: "아군 본성"})
	L.tinsert(keyPts, {1: m.get("redBasePos").get("x"), 2: m.get("redBasePos").get("y"), 3: 85, 4: "적군 본성"})
	L.tinsert(keyPts, {1: m.get("blueMinePos").get("x"), 2: m.get("blueMinePos").get("y"), 3: 42, 4: "아군 금광"})
	L.tinsert(keyPts, {1: m.get("redMinePos").get("x"), 2: m.get("redMinePos").get("y"), 3: 42, 4: "적군 금광"})
	L.tinsert(keyPts, {1: m.get("blueDefenseSpot").get("x"), 2: m.get("blueDefenseSpot").get("y"), 3: 36, 4: "아군 방어탑"})
	L.tinsert(keyPts, {1: m.get("redDefenseSpot").get("x"), 2: m.get("redDefenseSpot").get("y"), 3: 36, 4: "적군 방어탑"})
	for _u_2 in L.ipairs(keyPts):
		var kp = keyPts[_u_2]
		for _u_3 in L.ipairs(obs):
			var o = obs[_u_3]
			if (obstacleDist(o, kp.get(1), kp.get(2)) < kp.get(3)):
				err.call(L.format("%s(%d,%d)에 %s(%d,%d)이 너무 가까움", [kp.get(4), kp.get(1), kp.get(2), o.get("kind"), o.get("x"), o.get("y")]))
	for _u_4 in L.ipairs(obs):
		var o_2 = obs[_u_4]
		if ((((o_2.get("x") < (-64)) or (o_2.get("y") < (-64))) or (o_2.get("x") > (mapW + 64))) or (o_2.get("y") > (mapH + 64))):
			err.call((L.tostring(o_2.get("kind")) + " 맵 밖에 있음"))
	if L.t(Nav):
		Nav.build(obs, mapW, mapH, 110, (mapH - 80))
		var reach = func(ax = null, ay = null, bx = null, by = null, label = null, _x1 = null, _x2 = null, _x3 = null):
			var p = Nav.findPath(ax, ay, bx, by, 6000)
			if ((not L.t(p)) and (not L.t(Nav.lineClear(ax, ay, bx, by)))):
				err.call((L.tostring(label) + " 경로 없음"))
		var B = m.get("blueBasePos")
		var R = m.get("redBasePos")
		reach.call((B.get("x") + 60), B.get("y"), (R.get("x") - 60), R.get("y"), "아군 본성→적군 본성")
		reach.call(m.get("blueMinePos").get("x"), (m.get("blueMinePos").get("y") + 28), B.get("x"), (B.get("y") - 25), "아군 금광→본성")
		reach.call(m.get("redMinePos").get("x"), (m.get("redMinePos").get("y") + 28), R.get("x"), (R.get("y") - 25), "적군 금광→본성")
		var __it11 = m.get("blueSlots")
		for i_3 in L.ipairs(__it11):
			var s_3 = __it11[i_3]
			reach.call((s_3.get("x") + 45), s_3.get("y"), (R.get("x") - 60), R.get("y"), ("아군 슬롯" + L.tostring(i_3) + " 출격"))
		var __it12 = m.get("redSlots")
		for i_4 in L.ipairs(__it12):
			var s_4 = __it12[i_4]
			reach.call((s_4.get("x") - 45), s_4.get("y"), (B.get("x") + 60), B.get("y"), ("적군 슬롯" + L.tostring(i_4) + " 출격"))
	return errs

