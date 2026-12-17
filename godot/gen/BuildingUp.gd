extends Node
## building_up.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var MAX
var IDS
var INFO
var COST
var MULT


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	MAX = 4
	IDS = {1: "castle", 2: "defense_tower"}
	INFO = {"castle": {"name": "캐슬", "art": "art/buildings_fa/up/castle_", "widths": {1: 140, 2: 150, 3: 165, 4: 178}, "stageNames": {1: "나무 요새", 2: "돌 기초 요새", 3: "돌성", 4: "벽돌 성"}, "perks": {1: "기본", 2: "체력 · 화살 +20%", 3: "체력 · 화살 +45%", 4: "체력 · 화살 +75% · 화살 2발"}}, "defense_tower": {"name": "방어탑", "art": "art/buildings_fa/up/tower_", "widths": {1: 92, 2: 96, 3: 100, 4: 106}, "stageNames": {1: "나무 망루", 2: "돌 기초 망루", 3: "돌탑", 4: "벽돌 석궁탑"}, "perks": {1: "기본", 2: "체력 · 공격 +20%", 3: "체력 · 공격 +45%", 4: "체력 · 공격 +75% · 사거리 +20%"}}}
	COST = {1: 6000, 2: 25000, 3: 90000}
	MULT = {1: 1.0, 2: 1.2, 3: 1.45, 4: 1.75}

func level(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var b = (Account.get("buildings").get(L.k(id)) if (L.t(Account) and L.t(Account.get("buildings"))) else (Account.get("buildings") if L.t(Account) else Account))
	var lv = 1
	if (L.t(b) and L.t(b.get("level"))):
		lv = b.get("level")
	return L.lmax(1, L.lmin(MAX, lv))

func mult(lv = null, _x1 = null, _x2 = null, _x3 = null):
	return MULT.get(L.k(L.lmax(1, L.lmin(MAX, (lv if L.t(lv) else 1)))))

func art(id = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	var d = INFO.get(L.k(id))
	if (not L.t(d)):
		return null
	return (L.tostring(d.get("art")) + L.tostring(L.tostring(L.lmax(1, L.lmin(MAX, (lv if L.t(lv) else 1))))) + ".png")

func width(id = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	var d = INFO.get(L.k(id))
	if (not L.t(d)):
		return 120
	return d.get("widths").get(L.k(L.lmax(1, L.lmin(MAX, (lv if L.t(lv) else 1)))))

func need(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var lv = level(Account, id)
	if (lv >= MAX):
		return null
	return COST.get(L.k(lv))

func up(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var cost = need(Account, id)
	if (not L.t(cost)):
		return [false, "이미 최고 단계예요"]
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < cost):
		return [false, ("골드 " + L.tostring(cost) + " 필요")]
	Account["gold"] = (Account.get("gold") - cost)
	Account["buildings"] = (Account.get("buildings") if L.t(Account.get("buildings")) else {})
	Account.get("buildings")[L.k(id)] = (Account.get("buildings").get(L.k(id)) if L.t(Account.get("buildings").get(L.k(id))) else {"level": 1, "cards": 0})
	Account.get("buildings").get(L.k(id))["level"] = (level(Account, id) + 1)
	return [true, null]

