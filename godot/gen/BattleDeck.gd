extends Node
## battle_deck.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var UNIT_SLOTS
var SKILL_SLOTS
var BLD_SLOTS
var SKILLS
var SKILL_ORDER
var BOSS
var BUILDINGS
var BLD_ORDER
var DEFAULT_SKILLS
var m_infoOf


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	UNIT_SLOTS = 8
	SKILL_SLOTS = 3
	BLD_SLOTS = 1
	SKILLS = {"mana": {"name": "마나 폭주", "cost": 1, "aim": false, "desc": "20초 동안 마나가 2배 빨리 찹니다."}, "drum": {"name": "전쟁의 북", "cost": 3, "aim": false, "desc": "60초 동안 아군 공격력 +30%."}, "iron": {"name": "강철 피부", "cost": 3, "aim": false, "desc": "60초 동안 아군이 받는 피해 -30%."}, "haste": {"name": "바람의 가호", "cost": 3, "aim": false, "desc": "30초 동안 아군 이동 · 공격 속도 +30%."}, "curse": {"name": "저주받은 땅", "cost": 4, "aim": true, "desc": "25초 동안 그 땅의 적은 느려지고 계속 피해를 입습니다."}, "meteor": {"name": "운석 낙하", "cost": 5, "aim": true, "desc": "거대한 운석으로 넓은 범위에 큰 피해."}, "freeze": {"name": "눈보라", "cost": 4, "aim": true, "desc": "범위 피해 + 4초 동안 적을 꽁꽁 얼립니다."}, "lightning": {"name": "천둥 사슬", "cost": 4, "aim": true, "desc": "적 6명에게 이어지는 강한 연쇄 번개."}, "heal": {"name": "치유의 비", "cost": 3, "aim": false, "desc": "아군 전체 체력을 50% 회복합니다."}, "repair": {"name": "성벽 보수", "cost": 4, "aim": false, "desc": "내 성 체력을 25% 되살립니다."}}
	SKILL_ORDER = {1: "mana", 2: "drum", 3: "iron", 4: "haste", 5: "curse", 6: "meteor", 7: "freeze", 8: "lightning", 9: "heal", 10: "repair"}
	BOSS = {"Horseman": true, "gob_raptor": true, "skel_boar": true, "gob_brute": true}
	BUILDINGS = {"barracks": {"name": "병영", "cost": 4, "cd": 12, "life": 10, "hp": 700, "spawnEvery": 2.4, "desc": "10초 동안 병사를 내보내는 병영. 적이 부술 수 있습니다."}, "tower": {"name": "방어탑", "cost": 4, "cd": 30, "life": 0, "hp": 1000, "desc": "부서질 때까지 다가오는 적에게 화살을 쏩니다. 한 번에 1개만 지을 수 있습니다."}}
	BLD_ORDER = {1: "barracks", 2: "tower"}
	DEFAULT_SKILLS = {1: "meteor", 2: "drum", 3: "mana"}
	m_infoOf = infoOf

func skillId(key = null, _x1 = null, _x2 = null, _x3 = null):
	return ("sk_" + L.tostring(key))

func bldId(key = null, _x1 = null, _x2 = null, _x3 = null):
	return ("bd_" + L.tostring(key))

func isSkill(id = null, _x1 = null, _x2 = null, _x3 = null):
	return ((L.type_(id) == "string") and (L.ssub(id, 1, 3) == "sk_"))

func isBuilding(id = null, _x1 = null, _x2 = null, _x3 = null):
	return ((L.type_(id) == "string") and (L.ssub(id, 1, 3) == "bd_"))

func isSpecial(id = null, _x1 = null, _x2 = null, _x3 = null):
	return (isSkill(id) if L.t(isSkill(id)) else isBuilding(id))

func keyOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	return L.ssub(id, 4)

func isOneUse(id = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.type_(id) != "string"):
		return false
	if L.t(isSkill(id)):
		return true
	if (L.t(isBuilding(id)) and (keyOf(id) == "tower")):
		return true
	return (BOSS.get(L.k(id)) == true)

func infoOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(isSkill(id)):
		return SKILLS.get(L.k(keyOf(id)))
	if L.t(isBuilding(id)):
		return BUILDINGS.get(L.k(keyOf(id)))
	return null

func costOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var d = infoOf(id)
	if L.t(d):
		return d.get("cost")
	return null

func cdOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var d = infoOf(id)
	if L.t(d):
		return d.get("cd")
	return null

func nameOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var d = infoOf(id)
	if L.t(d):
		return d.get("name")
	return null

func descOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var d = infoOf(id)
	if L.t(d):
		return d.get("desc")
	return ""

func typeLine(id = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(isSkill(id)):
		return "마법 · 1회용"
	if L.t(isBuilding(id)):
		return "건물"
	return null

func has_(list = null, v = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(list):
		var x = list[_u]
		if (x == v):
			return true
	return false

func ensure(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.type_(Account.get("skillCards")) != "table"):
		var s = {}
		var __it1 = (Account.get("skillDeck") if L.t(Account.get("skillDeck")) else {})
		for _u in L.ipairs(__it1):
			var k = __it1[_u]
			if ((L.t(SKILLS.get(L.k(k))) and (L.length(s) < SKILL_SLOTS)) and (not L.t(has_(s, k)))):
				L.tinsert(s, k)
		for _u_2 in L.ipairs(DEFAULT_SKILLS):
			var k_2 = DEFAULT_SKILLS[_u_2]
			if ((L.length(s) < SKILL_SLOTS) and (not L.t(has_(s, k_2)))):
				L.tinsert(s, k_2)
		Account["skillCards"] = s
	for i in range(1, int(SKILL_SLOTS) + 1):
		var k_3 = Account.get("skillCards").get(i)
		if ((k_3 == null) or ((k_3 != "") and (not L.t(SKILLS.get(L.k(k_3)))))):
			Account.get("skillCards")[i] = ""
			for _u_3 in L.ipairs(DEFAULT_SKILLS):
				var d = DEFAULT_SKILLS[_u_3]
				if (not L.t(has_(Account.get("skillCards"), d))):
					Account.get("skillCards")[i] = d
					break
	Account["bldCards"] = {1: "tower"}

func putSkill(Account = null, i = null, key = null, _x1 = null, _x2 = null, _x3 = null):
	ensure(Account)
	var cur = Account.get("skillCards")
	for j in range(1, int(SKILL_SLOTS) + 1):
		if ((cur.get(j) == key) and (j != i)):
			cur[j] = (cur.get(L.k(i)) if L.t(cur.get(L.k(i))) else "")
	cur[L.k(i)] = key

func removeSkill(Account = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	ensure(Account)
	Account.get("skillCards")[L.k(i)] = ""

func skillSlotOf(Account = null, key = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(SKILL_SLOTS) + 1):
		if (L.t(Account.get("skillCards")) and (Account.get("skillCards").get(i) == key)):
			return i
	return null

func missing(Account = null, unitCount = null, _x1 = null, _x2 = null, _x3 = null):
	ensure(Account)
	var s = 0
	for i in range(1, int(SKILL_SLOTS) + 1):
		if (L.t(Account.get("skillCards").get(i)) and (Account.get("skillCards").get(i) != "")):
			s = (s + 1)
	var b = L.length(Account.get("bldCards"))
	return {"units": L.lmax(0, (UNIT_SLOTS - unitCount)), "skills": (SKILL_SLOTS - s), "blds": L.lmax(0, (BLD_SLOTS - b))}

func isComplete(Account = null, unitCount = null, _x1 = null, _x2 = null, _x3 = null):
	var m = missing(Account, unitCount)
	return (((m.get("units") == 0) and (m.get("skills") == 0)) and (m.get("blds") == 0))

func missingText(Account = null, unitCount = null, _x1 = null, _x2 = null, _x3 = null):
	var m = missing(Account, unitCount)
	var parts = {}
	if (m.get("units") > 0):
		L.tinsert(parts, ("유닛 " + L.tostring((UNIT_SLOTS - m.get("units"))) + "/" + L.tostring(UNIT_SLOTS)))
	if (m.get("skills") > 0):
		L.tinsert(parts, ("스킬 " + L.tostring((SKILL_SLOTS - m.get("skills"))) + "/" + L.tostring(SKILL_SLOTS)))
	if (m.get("blds") > 0):
		L.tinsert(parts, ("건물 " + L.tostring((BLD_SLOTS - m.get("blds"))) + "/" + L.tostring(BLD_SLOTS)))
	return L.tconcat(parts, " · ")

func extraCards(Account = null, _x1 = null, _x2 = null, _x3 = null):
	ensure(Account)
	var out = {}
	for i in range(1, int(SKILL_SLOTS) + 1):
		var k = Account.get("skillCards").get(i)
		if (L.t(k) and (k != "")):
			L.tinsert(out, skillId(k))
	var __it2 = Account.get("bldCards")
	for _u in L.ipairs(__it2):
		var k_2 = __it2[_u]
		L.tinsert(out, bldId(k_2))
	return out

func enemyExtras(_x1 = null, _x2 = null, _x3 = null):
	return {1: skillId("meteor"), 2: skillId("lightning"), 3: skillId("drum"), 4: bldId("tower")}

