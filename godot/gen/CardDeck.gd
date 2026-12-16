extends Node
## card_deck.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var SIZE
var COST
var DEFAULT
var ROLE_NAME
var MAX_DECKS
var clip


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	SIZE = 8
	COST = {"Knight": 3, "Swordsman": 4, "Berserker": 4, "Lancer": 3, "Horseman": 4, "Special2": 5, "Archer": 3, "Mage": 4, "Special1": 4, "Griffin": 4, "SkyKnight": 6, "BarracksCard": 4, "ArcheryCard": 4, "MageCard": 5, "GriffinCard": 5}
	DEFAULT = {1: "Knight", 2: "Archer", 3: "Horseman", 4: "Mage", 5: "Lancer", 6: "Swordsman", 7: "Assassin", 8: "Skirmisher"}
	ROLE_NAME = {"melee": "근접", "ranged": "활", "magic": "마법", "building": "건물"}
	MAX_DECKS = 4
	clip = null

func costOf(id = null, u = null, baseOf = null, _x1 = null, _x2 = null, _x3 = null):
	var bc = BattleDeck.costOf(id)
	if L.t(bc):
		return bc
	var c = UnitCatalog.get_(id)
	if (L.t(c) and L.t(c.get("cost"))):
		return c.get("cost")
	if L.t(COST.get(L.k(id))):
		return COST.get(L.k(id))
	var b = (baseOf.call(id) if L.t(baseOf) else baseOf)
	if (L.t(b) and L.t(COST.get(L.k(b)))):
		return (COST.get(L.k(b)) + 1)
	return 4

func avgCost(Account = null, costFn = null, _x1 = null, _x2 = null, _x3 = null):
	var sum = 0
	var n = 0
	var __it1 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for _u in L.ipairs(__it1):
		var id = __it1[_u]
		if (id != ""):
			sum = (sum + costFn.call(id))
			n = (n + 1)
	if (n == 0):
		return 0
	return L.div(sum, n)

func removeAt(Account = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(Account.get("cardDeck")) and L.t(Account.get("cardDeck").get(L.k(i)))):
		Account.get("cardDeck")[L.k(i)] = ""
	storeSlot(Account)

func roleOf(u = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(u)):
		return "melee"
	if (u.get("kind") == "building"):
		return "building"
	if ((u.get("line") == "mage") or (u.get("line") == "special1")):
		return "magic"
	if ((u.get("line") == "archer") or (u.get("line") == "special2")):
		return "ranged"
	return "melee"

func collectionOrder(units = null, _x1 = null, _x2 = null, _x3 = null):
	var by = {"melee": {}, "ranged": {}, "magic": {}, "building": {}}
	for _u in L.ipairs(units):
		var u = units[_u]
		L.tinsert(by.get(L.k(roleOf(u))), u.get("id"))
	var out = {}
	var i = 1
	var n = (L.length(units) - L.length(by.get("building")))
	while (L.length(out) < n):
		var __it2 = {1: "melee", 2: "ranged", 3: "magic"}
		for _u_2 in L.ipairs(__it2):
			var r = __it2[_u_2]
			if L.t(by.get(L.k(r)).get(L.k(i))):
				L.tinsert(out, by.get(L.k(r)).get(L.k(i)))
		i = (i + 1)
	var __it3 = by.get("building")
	for _u_3 in L.ipairs(__it3):
		var id = __it3[_u_3]
		L.tinsert(out, id)
	return out

func ensure(Account = null, isOwned = null, allIds = null, _x1 = null, _x2 = null, _x3 = null):
	var deck = Account.get("cardDeck")
	var fresh = (L.type_(deck) != "table")
	if L.t(fresh):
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
	if L.t(fresh):
		for _u in L.ipairs(DEFAULT):
			var id_2 = DEFAULT[_u]
			fill.call(id_2)
		for _u_2 in L.ipairs(allIds):
			var id_3 = allIds[_u_2]
			fill.call(id_3)
	Account["cardDeck"] = clean
	initSlots(Account)
	storeSlot(Account)
	return clean

func slotOf(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var __it4 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for i in L.ipairs(__it4):
		var d = __it4[i]
		if (d == id):
			return i
	return null

func count(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	var __it5 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for _u in L.ipairs(__it5):
		var d = __it5[_u]
		if (d != ""):
			n = (n + 1)
	return n

func put(Account = null, i = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var deck = Account.get("cardDeck")
	if (((not L.t(deck)) or (i < 1)) or (i > SIZE)):
		return false
	var j = slotOf(Account, id)
	if L.t(j):
		var __a6 = deck.get(L.k(j))
		var __a7 = deck.get(L.k(i))
		deck[L.k(i)] = __a6
		deck[L.k(j)] = __a7
	else:
		deck[L.k(i)] = id
	storeSlot(Account)
	return true

func syncLines(Account = null, unitById = null, _x1 = null, _x2 = null, _x3 = null):
	var lines = {}
	var __it8 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for _u in L.ipairs(__it8):
		var id = __it8[_u]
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

func copy8(src = null, _x1 = null, _x2 = null, _x3 = null):
	var t = {}
	for i in range(1, int(SIZE) + 1):
		var v = (src.get(i) if L.t(src) else src)
		if (L.type_(v) != "string"):
			v = ""
		t[i] = v
	return t

func initSlots(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if ((L.type_(Account.get("decks")) != "table") or (L.length(Account.get("decks")) == 0)):
		Account["decks"] = {1: copy8(Account.get("cardDeck"))}
		Account["deckIndex"] = 1
	if (((L.type_(Account.get("deckIndex")) != "number") or (Account.get("deckIndex") < 1)) or (Account.get("deckIndex") > L.length(Account.get("decks")))):
		Account["deckIndex"] = 1

func storeSlot(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.type_(Account.get("decks")) != "table"):
		return
	var i = (Account.get("deckIndex") if L.t(Account.get("deckIndex")) else 1)
	if L.t(Account.get("decks").get(L.k(i))):
		Account.get("decks")[L.k(i)] = copy8(Account.get("cardDeck"))

func slotCount(Account = null, _x1 = null, _x2 = null, _x3 = null):
	initSlots(Account)
	return L.length(Account.get("decks"))

func selectSlot(Account = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	initSlots(Account)
	if ((i < 1) or (i > L.length(Account.get("decks")))):
		return false
	storeSlot(Account)
	Account["deckIndex"] = i
	Account["cardDeck"] = copy8(Account.get("decks").get(L.k(i)))
	return true

func addSlot(Account = null, _x1 = null, _x2 = null, _x3 = null):
	initSlots(Account)
	if (L.length(Account.get("decks")) >= MAX_DECKS):
		return null
	storeSlot(Account)
	L.tinsert(Account.get("decks"), copy8(Account.get("cardDeck")))
	Account["deckIndex"] = L.length(Account.get("decks"))
	return Account.get("deckIndex")

func deleteSlot(Account = null, _x1 = null, _x2 = null, _x3 = null):
	initSlots(Account)
	if (L.length(Account.get("decks")) <= 1):
		return false
	L.tremove(Account.get("decks"), Account.get("deckIndex"))
	if (Account.get("deckIndex") > L.length(Account.get("decks"))):
		Account["deckIndex"] = L.length(Account.get("decks"))
	Account["cardDeck"] = copy8(Account.get("decks").get(L.k(Account.get("deckIndex"))))
	return true

func autoFill(Account = null, isOwned = null, orderIds = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	for i in range(1, int(SIZE) + 1):
		if (Account.get("cardDeck").get(i) == ""):
			for _u in L.ipairs(orderIds):
				var id = orderIds[_u]
				if (L.t(isOwned.call(id)) and (not L.t(slotOf(Account, id)))):
					Account.get("cardDeck")[i] = id
					n = (n + 1)
					break
	storeSlot(Account)
	return n

func copyDeck(Account = null, _x1 = null, _x2 = null, _x3 = null):
	clip = copy8(Account.get("cardDeck"))

func pasteDeck(Account = null, isOwned = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(clip)):
		return false
	var t = {}
	for i in range(1, int(SIZE) + 1):
		var id = clip.get(i)
		if ((id != "") and L.t(isOwned.call(id))):
			t[i] = id
		else:
			t[i] = ""
	Account["cardDeck"] = t
	storeSlot(Account)
	return true

func linkCode(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var parts = {}
	for i in range(1, int(SIZE) + 1):
		parts[i] = (Account.get("cardDeck").get(i) if L.t(Account.get("cardDeck").get(i)) else "")
	return ("DH1:" + L.tostring(L.tconcat(parts, ",")))

