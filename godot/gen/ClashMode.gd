extends Node
## clash_mode.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var on
var MATCH_SEC
var MANA_MAX
var MANA_START
var MANA_SEC
var DOUBLE_LAST
var CD_PER_COST
var AI_MANA_MULT
var COUNT
var teams


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	on = true
	MATCH_SEC = 180
	MANA_MAX = 10
	MANA_START = 5
	MANA_SEC = 2.8
	DOUBLE_LAST = 60
	CD_PER_COST = 1.2
	AI_MANA_MULT = 1.15
	COUNT = {"Archer": 2, "Lancer": 2}
	teams = {}

func start(team = null, deck = null, _x1 = null, _x2 = null, _x3 = null):
	var t = {"mana": MANA_START, "hand": {}, "cd": {}, "cdMax": {}, "aiWait": (2.0 + (L.random() * 2))}
	for i in range(1, int(12) + 1):
		var id = (deck.get(i) if L.t(deck) else deck)
		if ((L.type_(id) == "string") and (id != "")):
			L.tinsert(t.get("hand"), id)
			t.get("cd")[L.length(t.get("hand"))] = 0
			t.get("cdMax")[L.length(t.get("hand"))] = 1
	teams[L.k(team)] = t
	return t

func state(team = null, _x1 = null, _x2 = null, _x3 = null):
	return teams.get(L.k(team))

func tick(dt = null, timeLeft = null, _x1 = null, _x2 = null, _x3 = null):
	var mult = (2 if (L.t(timeLeft) and (timeLeft <= DOUBLE_LAST)) else 1)
	for _u in L.pairs(teams):
		var t = teams[_u]
		var rate = L.div(mult, MANA_SEC)
		if L.t(t.get("ai")):
			rate = (rate * AI_MANA_MULT)
		if ((t.get("manaBoostT") if L.t(t.get("manaBoostT")) else 0) > 0):
			rate = (rate * 2)
			t["manaBoostT"] = (t.get("manaBoostT") - dt)
		t["mana"] = L.lmin(MANA_MAX, (t.get("mana") + (dt * rate)))
		var __it1 = t.get("cd")
		for i in L.pairs(__it1):
			var c = __it1[i]
			if (c > 0):
				t.get("cd")[L.k(i)] = L.lmax(0, (c - dt))

func isDouble(timeLeft = null, _x1 = null, _x2 = null, _x3 = null):
	return ((timeLeft != null) and (timeLeft <= DOUBLE_LAST))

func canPlay(team = null, i = null, cost = null, _x1 = null, _x2 = null, _x3 = null):
	var t = teams.get(L.k(team))
	if (not L.t(t)):
		return false
	var id = t.get("hand").get(L.k(i))
	if (L.t(t.get("cd").get(L.k(i))) and (t.get("cd").get(L.k(i)) > 0)):
		return false
	return (((id != null) and (id != "")) and (t.get("mana") >= cost))

func cdFrac(team = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	var t = teams.get(L.k(team))
	if (((not L.t(t)) or (not L.t(t.get("cd").get(L.k(i))))) or (t.get("cd").get(L.k(i)) <= 0)):
		return 0
	return L.div(t.get("cd").get(L.k(i)), L.lmax(0.01, (t.get("cdMax").get(L.k(i)) if L.t(t.get("cdMax").get(L.k(i))) else 1)))

func play(team = null, i = null, cost = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(canPlay(team, i, cost))):
		return null
	var t = teams.get(L.k(team))
	t["mana"] = (t.get("mana") - cost)
	t.get("cd")[L.k(i)] = (BattleDeck.cdOf(t.get("hand").get(L.k(i))) if L.t(BattleDeck.cdOf(t.get("hand").get(L.k(i)))) else (cost * CD_PER_COST))
	t.get("cdMax")[L.k(i)] = t.get("cd").get(L.k(i))
	if L.t(BattleDeck.isOneUse(t.get("hand").get(L.k(i)))):
		var id = t.get("hand").get(L.k(i))
		L.tremove(t.get("hand"), i)
		L.tremove(t.get("cd"), i)
		L.tremove(t.get("cdMax"), i)
		t["usedIds"] = (t.get("usedIds") if L.t(t.get("usedIds")) else {})
		L.tinsert(t.get("usedIds"), id)
		return id
	return t.get("hand").get(L.k(i))

func isUsedUp(team = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	var t = teams.get(L.k(team))
	return (((t != null) and (t.get("used") != null)) and (t.get("used").get(L.k(i)) == true))

func aiPick(team = null, dt = null, costFn = null, urgent = null, _x1 = null, _x2 = null, _x3 = null):
	var t = teams.get(L.k(team))
	if (not L.t(t)):
		return null
	t["aiWait"] = (t.get("aiWait") - dt)
	if ((t.get("aiWait") > 0) and (not L.t(urgent))):
		return null
	var options = {}
	var __it2 = t.get("hand")
	for i in L.ipairs(__it2):
		var id = __it2[i]
		if (((id != "") and (t.get("mana") >= costFn.call(id))) and (not (L.t(t.get("cd").get(i)) and (t.get("cd").get(i) > 0)))):
			L.tinsert(options, i)
	if (L.length(options) == 0):
		return null
	if (((not L.t(urgent)) and (t.get("mana") < 7)) and (L.random() < 0.5)):
		t["aiWait"] = 1.0
		return null
	t["aiWait"] = (1.5 + (L.random() * 2.5))
	return options.get(L.k(L.random(1, L.length(options))))

