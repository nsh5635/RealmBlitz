extends Node
## card_grade.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var MAX
var INFO
var START
var NEED_LEVEL
var NEED_CARDS
var NEED_GOLD
var STAT_STEP


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	MAX = 4
	INFO = {1: {"name": "일반", "color": {1: 0.43, 2: 0.59, 3: 0.78}, "stars": 1}, 2: {"name": "희귀", "color": {1: 0.94, 2: 0.59, 3: 0.16}, "stars": 2}, 3: {"name": "영웅", "color": {1: 0.64, 2: 0.36, 3: 0.86}, "stars": 3}, 4: {"name": "전설", "color": {1: 0.98, 2: 0.78, 3: 0.22}, "stars": 4, "rainbow": true}}
	START = {}
	NEED_LEVEL = {1: 3, 2: 6, 3: 9}
	NEED_CARDS = {1: 5, 2: 15, 3: 30}
	NEED_GOLD = {1: 2000, 2: 10000, 3: 50000}
	STAT_STEP = 0.15

func info(g = null, _x1 = null, _x2 = null, _x3 = null):
	return (INFO.get(L.k(g)) if L.t(INFO.get(L.k(g))) else INFO.get(1))

func of(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var p = (Account.get("unitProgress").get(L.k(id)) if (L.t(Account) and L.t(Account.get("unitProgress"))) else (Account.get("unitProgress") if L.t(Account) else Account))
	if (L.t(p) and L.t(p.get("grade"))):
		return L.lmax(1, L.lmin(MAX, p.get("grade")))
	return (START.get(L.k(id)) if L.t(START.get(L.k(id))) else 1)

func statMult(g = null, _x1 = null, _x2 = null, _x3 = null):
	g = L.lmax(1, L.lmin(MAX, (g if L.t(g) else 1)))
	return (1 + ((g - 1) * STAT_STEP))

func need(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var g = of(Account, id)
	if (g >= MAX):
		return null
	return {"level": NEED_LEVEL.get(L.k(g)), "cards": NEED_CARDS.get(L.k(g)), "gold": NEED_GOLD.get(L.k(g)), "to": (g + 1)}

func missing(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var nd = need(Account, id)
	if (not L.t(nd)):
		return "이미 전설 등급이에요"
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var lv = 1
	var cards = 0
	if (L.t(p) and L.t(p.get("level"))):
		lv = p.get("level")
	if (L.t(p) and L.t(p.get("cards"))):
		cards = p.get("cards")
	if (lv < nd.get("level")):
		return ("카드 레벨 " + L.tostring(lv) + "/" + L.tostring(nd.get("level")))
	if (cards < nd.get("cards")):
		return ("같은 카드 " + L.tostring(cards) + "/" + L.tostring(nd.get("cards")) + "장")
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < nd.get("gold")):
		return ("골드 " + L.tostring(nd.get("gold")) + " 필요")
	return null

func canPromote(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	return (missing(Account, id) == null)

func promote(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(canPromote(Account, id))):
		return false
	var nd = need(Account, id)
	Account.get("unitProgress")[L.k(id)] = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress").get(L.k(id))) else {"level": 1, "cards": 0})
	var p = Account.get("unitProgress").get(L.k(id))
	p["cards"] = ((p.get("cards") if L.t(p.get("cards")) else 0) - nd.get("cards"))
	Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) - nd.get("gold"))
	p["grade"] = nd.get("to")
	return true

