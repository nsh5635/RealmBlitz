extends Node
## clash_mode.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var on
var MATCH_SEC
var MANA_MAX
var MANA_START
var MANA_SEC
var DOUBLE_LAST
var HAND
var DIAL
var CD_PER_COST
var COUNT
var BUILDING_LIFE
var BUILDING_UNITS
var BUILDING_CARDS
var teams


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	on = true
	MATCH_SEC = 120
	MANA_MAX = 10
	MANA_START = 5
	MANA_SEC = 2.8
	DOUBLE_LAST = 60
	HAND = 4
	DIAL = true
	CD_PER_COST = 1.2
	COUNT = {"Archer": 2, "Lancer": 2}
	BUILDING_LIFE = 5
	BUILDING_UNITS = 3
	BUILDING_CARDS = {"BarracksCard": {"building": "barracks", "line": "warrior", "unit": "Knight"}, "ArcheryCard": {"building": "archery", "line": "archer", "unit": "Archer"}, "MageCard": {"building": "mage_tower", "line": "mage", "unit": "Mage"}, "GriffinCard": {"building": "griffin_nest", "line": "griffin", "unit": "Griffin"}}
	teams = {}

func isBuilding(id = null, _x1 = null, _x2 = null, _x3 = null):
	return (BUILDING_CARDS.get(L.k(id)) != null)

func spawnTime(k = null, _x1 = null, _x2 = null, _x3 = null):
	return (1.2 + ((k - 1) * 1.4))

func start(team = null, deck = null, _x1 = null, _x2 = null, _x3 = null):
	var q = {}
	for i in range(1, int(8) + 1):
		var id = (deck.get(i) if L.t(deck) else deck)
		if ((L.type_(id) == "string") and (id != "")):
			L.tinsert(q, id)
	var t = {"mana": MANA_START, "hand": {}, "nextCard": null, "queue": {}, "cd": {}, "cdMax": {}, "aiWait": (2.0 + (L.random() * 2))}
	if L.t(DIAL):
		for i_2 in range(1, int(L.length(q)) + 1):
			t.get("hand")[i_2] = q.get(i_2)
			t.get("cd")[i_2] = 0
			t.get("cdMax")[i_2] = 1
		teams[L.k(team)] = t
		return t
	for i_3 in range(1, int(HAND) + 1):
		t.get("hand")[i_3] = (q.get(i_3) if L.t(q.get(i_3)) else "")
	t["nextCard"] = q.get(L.k((HAND + 1)))
	for i_4 in L.irange((HAND + 2), L.length(q), 1):
		L.tinsert(t.get("queue"), q.get(L.k(i_4)))
	teams[L.k(team)] = t
	return t

func state(team = null, _x1 = null, _x2 = null, _x3 = null):
	return teams.get(L.k(team))

func tick(dt = null, timeLeft = null, _x1 = null, _x2 = null, _x3 = null):
	var mult = (2 if (L.t(timeLeft) and (timeLeft <= DOUBLE_LAST)) else 1)
	for _u in L.pairs(teams):
		var t = teams[_u]
		t["mana"] = L.lmin(MANA_MAX, (t.get("mana") + L.div((dt * mult), MANA_SEC)))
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
	if ((L.t(DIAL) and L.t(t.get("cd").get(L.k(i)))) and (t.get("cd").get(L.k(i)) > 0)):
		return false
	return (((id != null) and (id != "")) and (t.get("mana") >= cost))

func cdFrac(team = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	var t = teams.get(L.k(team))
	if (((not L.t(t)) or (not L.t(t.get("cd").get(L.k(i))))) or (t.get("cd").get(L.k(i)) <= 0)):
		return 0
	return L.div(t.get("cd").get(L.k(i)), L.lmax(0.01, (t.get("cdMax").get(L.k(i)) if L.t(t.get("cdMax").get(L.k(i))) else 1)))

func play(team = null, i = null, cost = null, _x1 = null, _x2 = null, _x3 = null):
	var t = teams.get(L.k(team))
	if (not L.t(canPlay(team, i, cost))):
		return null
	var id = t.get("hand").get(L.k(i))
	t["mana"] = (t.get("mana") - cost)
	if L.t(DIAL):
		t.get("cd")[L.k(i)] = (cost * CD_PER_COST)
		t.get("cdMax")[L.k(i)] = t.get("cd").get(L.k(i))
		return id
	L.tinsert(t.get("queue"), id)
	t.get("hand")[L.k(i)] = (t.get("nextCard") if L.t(t.get("nextCard")) else "")
	t["nextCard"] = L.tremove(t.get("queue"), 1)
	return id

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

