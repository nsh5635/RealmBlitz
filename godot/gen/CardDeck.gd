extends Node
## card_deck.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var SIZE
var DEFAULT
var ROLE_NAME


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	SIZE = 8
	DEFAULT = {1: "Knight", 2: "Archer", 3: "Lancer", 4: "Mage", 5: "Swordsman", 6: "Special1", 7: "Special2", 8: "Griffin"}
	ROLE_NAME = {"melee": "근접", "ranged": "활", "magic": "마법"}

func roleOf(u = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(u)):
		return "melee"
	if ((u.get("line") == "mage") or (u.get("line") == "special1")):
		return "magic"
	if ((u.get("line") == "archer") or (u.get("line") == "special2")):
		return "ranged"
	return "melee"

func collectionOrder(units = null, _x1 = null, _x2 = null, _x3 = null):
	var by = {"melee": {}, "ranged": {}, "magic": {}}
	for _u in L.ipairs(units):
		var u = units[_u]
		L.tinsert(by.get(L.k(roleOf(u))), u.get("id"))
	var out = {}
	var i = 1
	while (L.length(out) < L.length(units)):
		var __it1 = {1: "melee", 2: "ranged", 3: "magic"}
		for _u_2 in L.ipairs(__it1):
			var r = __it1[_u_2]
			if L.t(by.get(L.k(r)).get(L.k(i))):
				L.tinsert(out, by.get(L.k(r)).get(L.k(i)))
		i = (i + 1)
	return out

func ensure(Account = null, isOwned = null, allIds = null, _x1 = null, _x2 = null, _x3 = null):
	var deck = Account.get("cardDeck")
	if (L.type_(deck) != "table"):
		deck = {}
	var clean = {}
	var seen = {}
	for i in range(1, int(SIZE) + 1):
		var id = deck.get(i)
		if ((((L.type_(id) == "string") and (id != "")) and (not L.t(seen.get(L.k(id))))) and L.t(isOwned.call(id))):
			clean[i] = id
			seen[L.k(id)] = true
		else:
			clean[i] = ""
	var fill = func(id_2 = null, _x1 = null, _x2 = null, _x3 = null):
		if (L.t(seen.get(L.k(id_2))) or (not L.t(isOwned.call(id_2)))):
			return
		for i_2 in range(1, int(SIZE) + 1):
			if (clean.get(i_2) == ""):
				clean[i_2] = id_2
				seen[L.k(id_2)] = true
				return
	for _u in L.ipairs(DEFAULT):
		var id_2 = DEFAULT[_u]
		fill.call(id_2)
	for _u_2 in L.ipairs(allIds):
		var id_3 = allIds[_u_2]
		fill.call(id_3)
	Account["cardDeck"] = clean
	return clean

func slotOf(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var __it2 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for i in L.ipairs(__it2):
		var d = __it2[i]
		if (d == id):
			return i
	return null

func count(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	var __it3 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for _u in L.ipairs(__it3):
		var d = __it3[_u]
		if (d != ""):
			n = (n + 1)
	return n

func put(Account = null, i = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var deck = Account.get("cardDeck")
	if (((not L.t(deck)) or (i < 1)) or (i > SIZE)):
		return false
	var j = slotOf(Account, id)
	if L.t(j):
		var __a4 = deck.get(L.k(j))
		var __a5 = deck.get(L.k(i))
		deck[L.k(i)] = __a4
		deck[L.k(j)] = __a5
	else:
		deck[L.k(i)] = id
	return true

func syncLines(Account = null, unitById = null, _x1 = null, _x2 = null, _x3 = null):
	var lines = {}
	var __it6 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for _u in L.ipairs(__it6):
		var id = __it6[_u]
		var u = unitById.get(L.k(id))
		if ((L.t(u) and L.t(u.get("line"))) and (lines.get(L.k(u.get("line"))) == null)):
			lines[L.k(u.get("line"))] = id
	var ad = (Account.get("armyDeck") if L.t(Account.get("armyDeck")) else {})
	for line in L.pairs(ad):
		var _u_2 = ad[line]
		ad[L.k(line)] = (lines.get(L.k(line)) if L.t(lines.get(L.k(line))) else "")
	for line_2 in L.pairs(lines):
		var id_2 = lines[line_2]
		ad[L.k(line_2)] = id_2
	Account["armyDeck"] = ad

