extends Node
## race_synergy.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var STEPS
var RACES
var ORDER


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	STEPS = {1: 3, 2: 5, 3: 8}
	RACES = {"human": {"name": "사람", "trait": "철벽 대열", "icon": "방패", "tiers": {1: {"hp": 0.1, "desc": "체력 +10%"}, 2: {"hp": 0.2, "desc": "체력 +20%"}, 3: {"hp": 0.3, "def": 3, "desc": "체력 +30% · 방어 +3"}}}, "goblin": {"name": "고블린", "trait": "떼거리 돌격", "icon": "도끼", "tiers": {1: {"aspd": 0.1, "desc": "공격 속도 +10%"}, 2: {"aspd": 0.2, "desc": "공격 속도 +20%"}, 3: {"aspd": 0.25, "speed": 0.1, "desc": "공격 속도 +25% · 이동 +10%"}}}, "skeleton": {"name": "해골", "trait": "뼈의 저주", "icon": "해골", "tiers": {1: {"slow": 0.15, "desc": "공격하면 적 둔화 15%"}, 2: {"slow": 0.25, "desc": "공격하면 적 둔화 25%"}, 3: {"slow": 0.35, "life": 0.1, "desc": "둔화 35% · 흡혈 10%"}}}, "elf": {"name": "엘프", "trait": "숲의 축복", "icon": "잎", "tiers": {1: {"range": 0.1, "desc": "사거리 +10%"}, 2: {"range": 0.15, "desc": "사거리 +15%"}, 3: {"range": 0.2, "atk": 0.1, "desc": "사거리 +20% · 공격 +10%"}}}}
	ORDER = {1: "human", 2: "goblin", 3: "skeleton", 4: "elf"}

func raceOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var c = UnitCatalog.get_(id)
	if (L.t(c) and L.t(c.get("race"))):
		return c.get("race")
	return "human"

func def(race = null, _x1 = null, _x2 = null, _x3 = null):
	return (RACES.get(L.k(race)) if L.t(RACES.get(L.k(race))) else RACES.get("human"))

func count(ids = null, _x1 = null, _x2 = null, _x3 = null):
	var n = {}
	var __it1 = (ids if L.t(ids) else {})
	for _u in L.ipairs(__it1):
		var id = __it1[_u]
		if (((L.type_(id) == "string") and (id != "")) and L.t(UnitCatalog.get_(id))):
			var r = raceOf(id)
			n[L.k(r)] = ((n.get(L.k(r)) if L.t(n.get(L.k(r))) else 0) + 1)
	return n

func level(n = null, _x1 = null, _x2 = null, _x3 = null):
	var lv = 0
	for i in L.ipairs(STEPS):
		var need = STEPS[i]
		if ((n if L.t(n) else 0) >= need):
			lv = i
	return lv

func bonus(counts = null, race = null, _x1 = null, _x2 = null, _x3 = null):
	var lv = level((counts.get(L.k(race)) if L.t(counts) else counts))
	if (lv == 0):
		return {}
	return def(race).get("tiers").get(L.k(lv))

func describe(race = null, n = null, _x1 = null, _x2 = null, _x3 = null):
	var d = def(race)
	var lv = level(n)
	var nextNeed = STEPS.get(L.k((lv + 1)))
	var s = (L.tostring(d.get("name")) + " " + L.tostring(L.tostring((n if L.t(n) else 0))) + "장")
	if (lv > 0):
		s = (L.tostring(s) + " · " + L.tostring(d.get("trait")) + " " + L.tostring(lv) + "단계: " + L.tostring(d.get("tiers").get(L.k(lv)).get("desc")))
	else:
		s = (L.tostring(s) + " · " + L.tostring(d.get("trait")) + " (3장부터)")
	if L.t(nextNeed):
		s = (L.tostring(s) + "  (다음 " + L.tostring(nextNeed) + "장)")
	return s

func progress(ids = null, _x1 = null, _x2 = null, _x3 = null):
	var counts = count(ids)
	var out = {}
	for _u in L.ipairs(ORDER):
		var r = ORDER[_u]
		if ((counts.get(L.k(r)) if L.t(counts.get(L.k(r))) else 0) > 0):
			L.tinsert(out, {"race": r, "n": counts.get(L.k(r)), "lv": level(counts.get(L.k(r)))})
	var __lf2 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (a.get("n") > b.get("n"))
	L.tsort(out, __lf2)
	return out

