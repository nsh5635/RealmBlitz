extends Node
## card_grade.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var MAX
var INFO
var START
var NEED_LEVEL


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	MAX = 4
	INFO = {1: {"name": "일반", "color": {1: 0.43, 2: 0.59, 3: 0.78}, "stars": 1}, 2: {"name": "희귀", "color": {1: 0.94, 2: 0.59, 3: 0.16}, "stars": 2}, 3: {"name": "영웅", "color": {1: 0.64, 2: 0.36, 3: 0.86}, "stars": 3}, 4: {"name": "전설", "color": {1: 0.98, 2: 0.78, 3: 0.22}, "stars": 4, "rainbow": true}}
	START = {"Knight": 1, "Archer": 1, "Lancer": 2, "Swordsman": 2, "Mage": 3, "Berserker": 3, "Horseman": 4, "Special1": 2, "Special2": 1, "Griffin": 2, "SkyKnight": 4}
	NEED_LEVEL = {1: 3, 2: 6, 3: 9}

func info(g = null, _x1 = null, _x2 = null, _x3 = null):
	return (INFO.get(L.k(g)) if L.t(INFO.get(L.k(g))) else INFO.get(1))

func of(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var p = (Account.get("unitProgress").get(L.k(id)) if (L.t(Account) and L.t(Account.get("unitProgress"))) else (Account.get("unitProgress") if L.t(Account) else Account))
	if (L.t(p) and L.t(p.get("grade"))):
		return L.lmax(1, L.lmin(MAX, p.get("grade")))
	return (START.get(L.k(id)) if L.t(START.get(L.k(id))) else 1)

func artStep(g = null, _x1 = null, _x2 = null, _x3 = null):
	return L.lmax(0, L.lmin(3, ((g if L.t(g) else 1) - 1)))

func canPromote(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var g = of(Account, id)
	if (g >= MAX):
		return false
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var lv = 1
	if (L.t(p) and L.t(p.get("level"))):
		lv = p.get("level")
	return (lv >= NEED_LEVEL.get(L.k(g)))

func promote(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(canPromote(Account, id))):
		return false
	Account.get("unitProgress")[L.k(id)] = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress").get(L.k(id))) else {"level": 1, "cards": 0})
	Account.get("unitProgress").get(L.k(id))["grade"] = (of(Account, id) + 1)
	return true

