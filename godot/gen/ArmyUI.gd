extends Node
## army_ui.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var TEST_OPEN
var open
var tab
var picker
var menu
var useId
var scroll
var maxScroll
var pressY
var pressX
var pressScroll
var dragged
var selSlot
var icons
var loaded
var detail
var detailT
var perkRects
var TOP
var BOTTOM
var BUILDINGS
var UNITS
var BLD_CARDS
var BASE_BLD
var BASE_LINE
var BASE_TAGS
var inUnits
var UNIT_BY_ID
var ALL_CARDS
var PROMO
var FIXED_LINE
var MAX_LINES
var TRIM_ORDER
var LINE_NAMES
var DEFAULT_DECK
var SKILLS
var SPECIALS
var BASIC
var HERO_SHORT
var CARD_W
var CARD_H
var DECK_TOP
var DECK_BLDS
var MENU_W
var MENU_BH
var PK
var HERO_W
var HERO_H
var DP
var PROD_IV
var art
var _q


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	TEST_OPEN = true
	open = false
	tab = "deck"
	picker = false
	menu = null
	useId = null
	scroll = 0
	maxScroll = 0
	pressY = (-1)
	pressX = (-1)
	pressScroll = 0
	dragged = false
	selSlot = 1
	icons = {}
	loaded = false
	detail = null
	detailT = 0
	perkRects = {}
	TOP = 176
	BOTTOM = 1126
	BUILDINGS = {1: {"id": "castle", "name": "캐슬", "art": "base", "hp": 1500, "atk": 38, "hpPct": 8, "atkPct": 8, "stat2": "공격", "stat2Desc": "화살 공격"}, 2: {"id": "defense_tower", "name": "방어 타워", "art": "defense_tower", "hp": 650, "atk": 34, "hpPct": 10, "atkPct": 8}, 3: {"id": "barracks", "name": "병영", "art": "barracks", "hp": 1000, "atk": 19, "hpPct": 10, "atkPct": 5}, 4: {"id": "archery", "name": "궁술장", "art": "archery", "hp": 900, "atk": 16, "hpPct": 10, "atkPct": 5}, 5: {"id": "mage_tower", "name": "마법사 건물", "art": "mage_tower", "hp": 800, "atk": 26, "hpPct": 10, "atkPct": 5}, 6: {"id": "griffin_nest", "name": "그리폰 둥지", "art": "griffin_nest", "hp": 950, "atk": 20, "hpPct": 10, "atkPct": 5}}
	UNITS = {1: {"id": "Knight", "bld": "barracks", "line": "warrior", "basic": true, "tags": {1: "근접", 2: "지상"}, "desc": "병영의 주력 보병. 방패로 버티며 앞줄을 지킵니다."}, 2: {"id": "Swordsman", "bld": "barracks", "line": "warrior", "lvl": 8, "tags": {1: "근접", 2: "방어형"}, "desc": "두꺼운 갑옷을 입은 전사. 오래 버티며 전선을 붙잡습니다."}, 3: {"id": "Berserker", "bld": "barracks", "line": "warrior", "lvl": 15, "tags": {1: "근접", 2: "공격형"}, "desc": "광폭한 전사. 체력이 절반 아래로 떨어지면 공격력이 크게 오릅니다."}, 4: {"id": "Lancer", "bld": "barracks", "line": "lancer", "tags": {1: "근접", 2: "중거리"}, "desc": "긴 창으로 한 걸음 뒤에서 찌르는 보병."}, 5: {"id": "Horseman", "bld": "barracks", "line": "lancer", "lvl": 20, "tags": {1: "근접", 2: "기병"}, "desc": "빠른 정예 기병. 한 번에 두 명을 공격합니다."}, 6: {"id": "Special2", "bld": "barracks", "line": "special2", "lvl": 7, "tags": {1: "원거리", 2: "공성"}, "desc": "건물과 본성에 큰 피해를 주는 공성 병기."}, 7: {"id": "Archer", "bld": "archery", "line": "archer", "basic": true, "tags": {1: "원거리", 2: "대공"}, "desc": "멀리서 화살을 쏘는 사수. 공중 유닛도 맞힐 수 있습니다."}, 8: {"id": "Mage", "bld": "mage_tower", "line": "mage", "lvl": 7, "tags": {1: "원거리", 2: "광역", 3: "대공"}, "desc": "불·물·바람 속성 마법으로 여러 적을 한 번에 공격합니다."}, 9: {"id": "Special1", "bld": "mage_tower", "line": "special1", "lvl": 10, "tags": {1: "원거리", 2: "치유"}, "desc": "주변 아군의 체력을 주기적으로 회복합니다."}, 10: {"id": "Griffin", "bld": "griffin_nest", "line": "griffin", "tags": {1: "공중", 2: "근접"}, "desc": "빠르게 날아가 발톱으로 할퀴는 공중 유닛. 근접 유닛은 그리폰을 공격할 수 없습니다."}, 11: {"id": "SkyKnight", "bld": "griffin_nest", "line": "griffin", "lvl": 25, "tags": {1: "공중", 2: "광역"}, "desc": "그리폰을 탄 왕실 기사. 하늘에서 창을 내리꽂아 충격파를 일으킵니다."}}
	var __it1 = HeroRoster.EXCLUSIVE
	for _u in L.ipairs(__it1):
		var e = __it1[_u]
		L.tinsert(UNITS, {"id": e.get("id"), "bld": e.get("bld"), "line": e.get("line"), "hero": e.get("hero"), "tags": e.get("tags"), "desc": e.get("desc")})
	BLD_CARDS = {1: {"id": "BarracksCard", "kind": "building", "bld": "barracks", "name": "병영", "tags": {1: "건물", 2: "근접"}, "desc": "놓으면 5초 동안 서 있으며 전사 라인 유닛을 3마리까지 천천히 내보냅니다."}, 2: {"id": "ArcheryCard", "kind": "building", "bld": "archery", "name": "궁술장", "tags": {1: "건물", 2: "원거리"}, "desc": "놓으면 5초 동안 서 있으며 궁수 라인 유닛을 3마리까지 천천히 내보냅니다."}, 3: {"id": "MageCard", "kind": "building", "bld": "mage_tower", "name": "마법사 건물", "tags": {1: "건물", 2: "광역"}, "desc": "놓으면 5초 동안 서 있으며 마법사를 3마리까지 천천히 내보냅니다."}, 4: {"id": "GriffinCard", "kind": "building", "bld": "griffin_nest", "name": "그리폰 둥지", "tags": {1: "건물", 2: "공중"}, "desc": "놓으면 5초 동안 서 있으며 그리폰을 3마리까지 천천히 내보냅니다."}}
	BASE_BLD = {"Archer": "archery", "Mage": "mage_tower"}
	BASE_LINE = {"Knight": "warrior", "Swordsman": "warrior", "Berserker": "warrior", "Lancer": "lancer", "Horseman": "lancer", "Archer": "archer", "Mage": "mage", "Special1": "special1"}
	BASE_TAGS = {"Knight": {1: "근접"}, "Swordsman": {1: "근접", 2: "방어형"}, "Berserker": {1: "근접", 2: "공격형"}, "Lancer": {1: "근접", 2: "중거리"}, "Horseman": {1: "근접", 2: "기병"}, "Archer": {1: "원거리", 2: "대공"}, "Mage": {1: "원거리", 2: "광역", 3: "대공"}, "Special1": {1: "원거리", 2: "치유"}}
	inUnits = {}
	for _u_2 in L.ipairs(UNITS):
		var u = UNITS[_u_2]
		inUnits[L.k(u.get("id"))] = true
	var __it2 = UnitCatalog.LIST
	for _u_3 in L.ipairs(__it2):
		var c = __it2[_u_3]
		if (not L.t(inUnits.get(L.k(c.get("id"))))):
			L.tinsert(UNITS, {"id": c.get("id"), "bld": (BASE_BLD.get(L.k(c.get("base"))) if L.t(BASE_BLD.get(L.k(c.get("base")))) else "barracks"), "line": (BASE_LINE.get(L.k(c.get("base"))) if L.t(BASE_LINE.get(L.k(c.get("base")))) else "warrior"), "basic": true, "race": c.get("race"), "tags": (BASE_TAGS.get(L.k(c.get("base"))) if L.t(BASE_TAGS.get(L.k(c.get("base")))) else {1: "근접"}), "desc": c.get("desc")})
	UNIT_BY_ID = {}
	for _u_4 in L.ipairs(UNITS):
		var u_2 = UNITS[_u_4]
		UNIT_BY_ID[L.k(u_2.get("id"))] = u_2
	for _u_5 in L.ipairs(BLD_CARDS):
		var u_3 = BLD_CARDS[_u_5]
		UNIT_BY_ID[L.k(u_3.get("id"))] = u_3
	ALL_CARDS = {}
	var __it3 = UnitCatalog.LIST
	for _u_6 in L.ipairs(__it3):
		var c_2 = __it3[_u_6]
		if L.t(UNIT_BY_ID.get(L.k(c_2.get("id")))):
			L.tinsert(ALL_CARDS, UNIT_BY_ID.get(L.k(c_2.get("id"))))
	PROMO = {"Swordsman": {"lv": 5, "gold": 1500}, "Berserker": {"lv": 5, "gold": 1500}, "Horseman": {"lv": 5, "gold": 1800}, "SkyKnight": {"lv": 5, "gold": 2000}}
	FIXED_LINE = {"warrior": true, "archer": true, "king": true}
	MAX_LINES = 8
	TRIM_ORDER = {1: "special1", 2: "special2", 3: "griffin", 4: "mage", 5: "lancer"}
	LINE_NAMES = {"warrior": "전사", "lancer": "창병", "special2": "공성", "archer": "궁수", "mage": "마법", "special1": "치유", "griffin": "공중"}
	DEFAULT_DECK = {"warrior": "Knight", "lancer": "Lancer", "special2": "Special2", "archer": "Archer", "mage": "Mage", "special1": "Special1", "griffin": "Griffin"}
	SKILLS = {1: {"id": "king", "name": "영웅의 돌격", "icon": "skill_king", "need": 0, "cd": 0, "desc": "영웅이 돌진해 적을 쓸어버림"}, 2: {"id": "meteor", "name": "메테오", "icon": "skill_meteor", "need": 1, "cd": 28, "desc": "운석을 떨어뜨려 큰 범위 피해"}, 3: {"id": "heal", "name": "치유의 빛", "icon": "skill_heal", "need": 3, "cd": 30, "desc": "아군 전체 체력 22% 회복"}, 4: {"id": "warcry", "name": "함성", "icon": "skill_warcry", "need": 5, "cd": 32, "desc": "6초 동안 아군 공격력 +35%"}, 5: {"id": "freeze", "name": "빙결", "icon": "skill_freeze", "need": 8, "cd": 30, "desc": "범위 안의 적을 2초 동안 얼림"}, 6: {"id": "lightning", "name": "번개", "icon": "skill_lightning", "need": 12, "cd": 26, "desc": "적 5명에게 연쇄 번개"}, 7: {"id": "trap", "name": "덫", "icon": "skill_trap", "need": 16, "cd": 28, "desc": "가시 덫을 깔아 피해 + 이동 둔화"}}
	SPECIALS = {1: {"id": "Special1", "need": 5}, 2: {"id": "Special2", "need": 10}}
	BASIC = {"Knight": true, "Archer": true, "King": true}
	HERO_SHORT = {"leo": "레오", "ella": "엘라", "sera": "세라", "grom": "그롬", "sylva": "실바", "morg": "모르그"}
	CARD_W = 158
	CARD_H = 222
	DECK_TOP = 70
	DECK_BLDS = {1: "castle", 2: "defense_tower"}
	MENU_W = 176
	MENU_BH = 66
	PK = {"x": 24, "y": 150, "w": 672, "h": 1000}
	HERO_W = 208
	HERO_H = 290
	DP = {"x": 36, "y": 396, "w": 648, "h": 846}
	PROD_IV = {"Knight": 3.0, "Swordsman": 3.0, "Berserker": 3.0, "Lancer": 3.2, "Horseman": 4.0, "Archer": 3.0, "Mage": 3.0, "Special1": 4.2, "Special2": 4.8, "Griffin": 3.6, "SkyKnight": 4.4}
	var __it14 = HeroRoster.EXCLUSIVE
	for _u_7 in L.ipairs(__it14):
		var e_2 = __it14[_u_7]
		PROD_IV[L.k(e_2.get("id"))] = e_2.get("iv")

func deckHas(deck = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(deck):
		var d = deck[_u]
		if (d == id):
			return true
	return false

func fixSkillDeck(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var wcount = (Account.get("matchStats").get("wins") if L.t(Account.get("matchStats")) else 0)
	if ((L.type_(Account.get("skillDeck")) != "table") or (L.length(Account.get("skillDeck")) == 0)):
		Account["skillDeck"] = {1: "king", 2: "meteor", 3: ""}
	var deck = Account.get("skillDeck")
	for i in range(1, int(3) + 1):
		var id = deck.get(i)
		var known = false
		if ((L.type_(id) == "string") and (id != "")):
			for _u in L.ipairs(SKILLS):
				var s = SKILLS[_u]
				if (s.get("id") == id):
					known = true
			for j in range(1, int((i - 1)) + 1):
				if (deck.get(j) == id):
					known = false
		if (not L.t(known)):
			deck[i] = ""
	for i_2 in range(1, int(3) + 1):
		if (deck.get(i_2) == ""):
			for _u_2 in L.ipairs(SKILLS):
				var s_2 = SKILLS[_u_2]
				if ((wcount >= s_2.get("need")) and (not L.t(deckHas(deck, s_2.get("id"))))):
					deck[i_2] = s_2.get("id")
					break
	while (L.length(deck) > 3):
		L.tremove(deck, L.length(deck))

func img(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(LOV.filesystem_getInfo(path))):
		return null
	var __m = L.pcall(Callable(LG, "newImage"), [path])
	var ok = __m[0] if __m.size() > 0 else null
	var i = __m[1] if __m.size() > 1 else null
	if L.t(ok):
		i.setFilter("linear", "linear")
		return i
	return null

func inside(px = null, py = null, x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= x) and (px <= (x + w))) and (py >= y)) and (py <= (y + h)))

func shortNum(n = null, _x1 = null, _x2 = null, _x3 = null):
	n = (n if L.t(n) else 0)
	if (n >= 1000000):
		return L.format("%.1fM", [L.div(n, 1000000)])
	if (n >= 10000):
		return L.format("%.1fk", [L.div(n, 1000)])
	if (n >= 1000):
		return L.format("%.2fk", [L.div(n, 1000)])
	return L.tostring(L.floor_(n))

func load_(_x1 = null, _x2 = null, _x3 = null):
	if L.t(loaded):
		return
	loaded = true
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		icons[L.k(s.get("id"))] = img(("art/ui/" + L.tostring(s.get("icon")) + ".png"))
	art = {"panel": img("art/ui/army_panel.png"), "card": img("art/ui/army_card.png"), "atk": img("art/ui/st_atk.png"), "hp": img("art/ui/st_hp.png"), "def": img("art/ui/st_def.png"), "time": img("art/ui/st_time.png"), "thumbs": {}, "illus": {}}
	art["heroPort"] = {}
	var __it4 = HeroRoster.ORDER
	for _u_2 in L.ipairs(__it4):
		var hid = __it4[_u_2]
		art.get("heroPort")[L.k(hid)] = img(("art/hero_" + L.tostring(hid) + "/hero_" + L.tostring(hid) + "_portrait.png"))
	for _u_3 in L.ipairs(UNITS):
		var u = UNITS[_u_3]
		art.get("thumbs")[L.k(u.get("id"))] = img(("art/units/thumbs/" + L.tostring(u.get("id")) + ".png"))
		art.get("illus")[L.k(u.get("id"))] = img(("art/units/illust/" + L.tostring(u.get("id")) + ".png"))

func wins(Account = null, _x1 = null, _x2 = null, _x3 = null):
	return (Account.get("matchStats").get("wins") if L.t(Account.get("matchStats")) else 0)

func isOwned(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var u = UNIT_BY_ID.get(L.k(id))
	if (not L.t(u)):
		return false
	if (u.get("kind") == "building"):
		return true
	if L.t(u.get("hero")):
		return ((Account.get("ownedHeroes") != null) and (Account.get("ownedHeroes").get(L.k(u.get("hero"))) == true))
	if L.t(u.get("lvl")):
		return ((TEST_OPEN if L.t(TEST_OPEN) else ((Account.get("level") if L.t(Account.get("level")) else 1) >= u.get("lvl"))) if L.t((TEST_OPEN if L.t(TEST_OPEN) else ((Account.get("level") if L.t(Account.get("level")) else 1) >= u.get("lvl")))) else ((Account.get("promoted") != null) and (Account.get("promoted").get(L.k(id)) == true)))
	if L.t(u.get("from")):
		if (L.t(Account.get("promoted")) and L.t(Account.get("promoted").get(L.k(id)))):
			return true
		return false
	if L.t(u.get("need")):
		return (TEST_OPEN if L.t(TEST_OPEN) else (wins(Account) >= u.get("need")))
	return true

func isDeployed(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	return (CardDeck.slotOf(Account, id) != null)

func deployedCount(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	var __it5 = (Account.get("armyDeck") if L.t(Account.get("armyDeck")) else {})
	for _u in L.pairs(__it5):
		var id = __it5[_u]
		if ((L.type_(id) == "string") and (id != "")):
			n = (n + 1)
	return n

func costOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	return CardDeck.costOf(id, UNIT_BY_ID.get(L.k(id)), HeroRoster.baseType)

func unitName(id = null, _x1 = null, _x2 = null, _x3 = null):
	var bu = UNIT_BY_ID.get(L.k(id))
	if (L.t(bu) and (bu.get("kind") == "building")):
		return bu.get("name")
	var spec = HeroRoster.HEROES.get("human").get("units").get(L.k(id))
	return (spec.get("name") if L.t(spec) else id)

func heroShort(hid = null, _x1 = null, _x2 = null, _x3 = null):
	return (HERO_SHORT.get(L.k(hid)) if L.t(HERO_SHORT.get(L.k(hid))) else hid)

func heroFull(hid = null, _x1 = null, _x2 = null, _x3 = null):
	var h = HeroRoster.HEROES.get(L.k(hid))
	return (h.get("name") if L.t(h) else hid)

func hasSynergy(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var e = HeroRoster.EX_BY_ID.get(L.k(id))
	return ((e != null) and (Account.get("selectedHeroId") == e.get("hero")))

func init_(Account = null, _x1 = null, _x2 = null, _x3 = null):
	Account["buildings"] = (Account.get("buildings") if L.t(Account.get("buildings")) else {})
	for _u in L.ipairs(BUILDINGS):
		var b = BUILDINGS[_u]
		if (not L.t(Account.get("buildings").get(L.k(b.get("id"))))):
			Account.get("buildings")[L.k(b.get("id"))] = {"level": 1, "cards": 2}
	fixSkillDeck(Account)
	Account["promoted"] = (Account.get("promoted") if L.t(Account.get("promoted")) else {})
	Account["armyDeck"] = (Account.get("armyDeck") if L.t(Account.get("armyDeck")) else {})
	for line in L.pairs(DEFAULT_DECK):
		var id = DEFAULT_DECK[line]
		if (Account.get("armyDeck").get(L.k(line)) == null):
			Account.get("armyDeck")[L.k(line)] = id
	var __it6 = Account.get("armyDeck")
	for line_2 in L.pairs(__it6):
		var id_2 = __it6[line_2]
		if (L.type_(id_2) != "string"):
			Account.get("armyDeck")[L.k(line_2)] = ""
			id_2 = ""
		if ((id_2 != "") and (not L.t(isOwned(Account, id_2)))):
			var base = DEFAULT_DECK.get(L.k(line_2))
			if (L.t(base) and L.t(isOwned(Account, base))):
				Account.get("armyDeck")[L.k(line_2)] = base
			else:
				Account.get("armyDeck")[L.k(line_2)] = ""
	for _u_2 in L.ipairs(TRIM_ORDER):
		var line_3 = TRIM_ORDER[_u_2]
		if (deployedCount(Account) <= MAX_LINES):
			break
		if (L.t(Account.get("armyDeck").get(L.k(line_3))) and (Account.get("armyDeck").get(L.k(line_3)) != "")):
			Account.get("armyDeck")[L.k(line_3)] = ""
	HeroInv.init_(Account)
	var allIds = {}
	for _u_3 in L.ipairs(ALL_CARDS):
		var u = ALL_CARDS[_u_3]
		L.tinsert(allIds, u.get("id"))
	var __lf7 = func(id_3 = null, _x1 = null, _x2 = null, _x3 = null):
		return isOwned(Account, id_3)
	CardDeck.ensure(Account, __lf7, allIds)
	CardDeck.syncLines(Account, UNIT_BY_ID)
	var owned = {}
	for _u_4 in L.ipairs(UNITS):
		var u_2 = UNITS[_u_4]
		if L.t(isOwned(Account, u_2.get("id"))):
			L.tinsert(owned, u_2.get("id"))
	Account["ownedUnits"] = owned

func applyDeck(Account = null, st = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var d = Account.get("armyDeck")
	var pick = func(line = null, fallback = null, _x1 = null, _x2 = null, _x3 = null):
		var id = d.get(L.k(line))
		if ((L.t(id) and (id != "")) and L.t(isOwned(Account, id))):
			return id
		return fallback
	st["warriorClass"] = pick.call("warrior", "Knight")
	var lancer = pick.call("lancer", null)
	st["allow"] = (st.get("allow") if L.t(st.get("allow")) else {})
	st.get("allow")["lancer"] = (lancer != null)
	st["lancerClass"] = (lancer if L.t(lancer) else "Lancer")
	var mg = pick.call("mage", null)
	st.get("allow")["mage"] = (mg != null)
	st["mageClass"] = (mg if L.t(mg) else "Mage")
	st["archerClass"] = pick.call("archer", "Archer")
	st.get("allow")["special1"] = (pick.call("special1", null) != null)
	st.get("allow")["special2"] = (pick.call("special2", null) != null)
	var gr = pick.call("griffin", null)
	st.get("allow")["griffin"] = (gr != null)
	st["griffinClass"] = (gr if L.t(gr) else "Griffin")
	st["prodMult"] = {}
	for _u in L.ipairs(UNITS):
		var u = UNITS[_u]
		st.get("prodMult")[L.k(u.get("id"))] = (HeroInv.getUnitBonuses(Account, u.get("id")).get("prodMult") if L.t(HeroInv.getUnitBonuses(Account, u.get("id")).get("prodMult")) else 1)

func applyRandomDeck(st = null, tier = null, noPromo = null, heroId = null, _x1 = null, _x2 = null, _x3 = null):
	var p = L.lmin(0.75, (0.15 + ((tier if L.t(tier) else 0) * 0.08)))
	if L.t(noPromo):
		p = 0
	st["allow"] = {"lancer": false, "mage": false, "special1": false, "special2": false, "griffin": false}
	var pool = {1: {1: "lancer", 2: 3}, 2: {1: "mage", 2: 3}, 3: {1: "griffin", 2: 3}, 4: {1: "special1", 2: 1.5}, 5: {1: "special2", 2: 1.5}}
	for _u in range(1, int((MAX_LINES - 2)) + 1):
		var tot = 0
		for _u_2 in L.ipairs(pool):
			var e = pool[_u_2]
			tot = (tot + e.get(2))
		var r = (L.random() * tot)
		for i in L.ipairs(pool):
			var e_2 = pool[i]
			r = (r - e_2.get(2))
			if ((r <= 0) or (i == L.length(pool))):
				st.get("allow")[L.k(e_2.get(1))] = true
				L.tremove(pool, i)
				break
	st["warriorClass"] = (("Swordsman" if (L.random() < 0.5) else "Berserker") if (L.random() < p) else "Knight")
	st["lancerClass"] = ("Horseman" if (L.random() < p) else "Lancer")
	st["griffinClass"] = ("SkyKnight" if (L.random() < p) else "Griffin")
	st["archerClass"] = "Archer"
	st["mageClass"] = "Mage"
	var exList = (HeroRoster.EX_OF_HERO.get(L.k(heroId)) if L.t(heroId) else heroId)
	if (L.t(exList) and (not L.t(noPromo))):
		var pe = L.lmin(0.65, (0.35 + ((tier if L.t(tier) else 0) * 0.04)))
		var KEY = {"warrior": "warriorClass", "lancer": "lancerClass", "griffin": "griffinClass", "archer": "archerClass", "mage": "mageClass"}
		for _u_3 in L.ipairs(exList):
			var eid = exList[_u_3]
			var e_3 = HeroRoster.EX_BY_ID.get(L.k(eid))
			var open_2 = (((e_3.get("line") == "warrior") or (e_3.get("line") == "archer")) or (st.get("allow").get(L.k(e_3.get("line"))) == true))
			if (L.t(open_2) and (L.random() < pe)):
				st[L.k(KEY.get(L.k(e_3.get("line"))))] = eid
	st["prodMult"] = {}

func promoteState(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var u = UNIT_BY_ID.get(L.k(id))
	var pr = PROMO.get(L.k(id))
	if (((not L.t(u)) or (not L.t(u.get("from")))) or (not L.t(pr))):
		return null
	var baseLv = 1
	var bp = Account.get("unitProgress").get(L.k(u.get("from")))
	if L.t(bp):
		baseLv = (bp.get("level") if L.t(bp.get("level")) else 1)
	var gold = (0 if L.t(TEST_OPEN) else pr.get("gold"))
	return {"from": u.get("from"), "lv": pr.get("lv"), "gold": gold, "baseLv": baseLv, "ok": (TEST_OPEN if L.t(TEST_OPEN) else ((baseLv >= pr.get("lv")) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= pr.get("gold"))))}

func promote(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var ps = promoteState(Account, id)
	if (not L.t(ps)):
		return false
	if (not L.t(ps.get("ok"))):
		if (ps.get("baseLv") < ps.get("lv")):
			LobbyUI.toast((L.tostring(unitName(ps.get("from"))) + " Lv." + L.tostring(ps.get("lv")) + "이 되어야 전직할 수 있어요"))
		else:
			LobbyUI.toast(("골드가 부족합니다 (필요 " + L.tostring(ps.get("gold")) + "G)"))
		return false
	Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) - ps.get("gold"))
	Account.get("promoted")[L.k(id)] = true
	var u = UNIT_BY_ID.get(L.k(id))
	Account.get("armyDeck")[L.k(u.get("line"))] = id
	init_(Account)
	LobbyUI.toast(("전직 완료! " + L.tostring(unitName(id)) + " 출전"))
	SFX.play("coin")
	SaveSystem.save(Account)
	return true

func toggleDeploy(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var u = UNIT_BY_ID.get(L.k(id))
	if ((not L.t(u)) or (not L.t(isOwned(Account, id)))):
		return
	if L.t(isDeployed(Account, id)):
		if L.t(FIXED_LINE.get(L.k(u.get("line")))):
			LobbyUI.toast("기본 유닛은 뺄 수 없어요 (같은 계열의 다른 유닛으로 바꿀 수 있어요)")
			return
		Account.get("armyDeck")[L.k(u.get("line"))] = ""
		LobbyUI.toast((L.tostring(unitName(id)) + " 출전 해제"))
	else:
		var cur = Account.get("armyDeck").get(L.k(u.get("line")))
		if (((cur == null) or (cur == "")) and (deployedCount(Account) >= MAX_LINES)):
			LobbyUI.toast(("출전 칸은 최대 " + L.tostring(MAX_LINES) + "개예요. 다른 칸을 먼저 해제해 주세요"))
			SFX.play("click")
			return
		Account.get("armyDeck")[L.k(u.get("line"))] = id
		LobbyUI.toast((L.tostring(unitName(id)) + " 출전! (" + L.tostring(deployedCount(Account)) + "/" + L.tostring(MAX_LINES) + "칸)"))
	SFX.play("click")
	SaveSystem.save(Account)

func skillById(id = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		if (s.get("id") == id):
			return s
	return null

func skillUnlocked(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var s = skillById(id)
	return ((s != null) and (wins(Account) >= s.get("need")))

func specialUnlocked(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	return isOwned(Account, id)

func buildingCost(lv = null, _x1 = null, _x2 = null, _x3 = null):
	return [(2 + (lv * 2)), (150 + (lv * 100))]

func buildingMult(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var bd = null
	for _u in L.ipairs(BUILDINGS):
		var b = BUILDINGS[_u]
		if (b.get("id") == id):
			bd = b
	var st = (Account.get("buildings").get(L.k(id)) if L.t(Account.get("buildings")) else Account.get("buildings"))
	if ((not L.t(bd)) or (not L.t(st))):
		return [1, 1]
	var ex = ((st.get("level") if L.t(st.get("level")) else 1) - 1)
	return [(1 + L.div((ex * bd.get("hpPct")), 100)), (1 + L.div((ex * bd.get("atkPct")), 100))]

func grantBuildingCard(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var b = BUILDINGS.get(L.k(L.random(1, L.length(BUILDINGS))))
	var n = L.random(1, 2)
	Account.get("buildings").get(L.k(b.get("id")))["cards"] = (Account.get("buildings").get(L.k(b.get("id"))).get("cards") + n)
	return {"id": b.get("id"), "name": b.get("name"), "n": n}

func openScreen(tab_2 = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	load_()
	init_(Account)
	open = true
	tab = ("collection" if (tab_2 == "collection") else "deck")
	scroll = 0
	detail = null
	picker = false
	menu = null
	useId = null

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return open

func countUpgradable(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var n = 0
	for _u in L.ipairs(BUILDINGS):
		var b = BUILDINGS[_u]
		var st = Account.get("buildings").get(L.k(b.get("id")))
		var __m = buildingCost(st.get("level"))
		var c = __m[0] if __m.size() > 0 else null
		var g = __m[1] if __m.size() > 1 else null
		if ((st.get("cards") >= c) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= g)):
			n = (n + 1)
	for _u_2 in L.ipairs(UNITS):
		var u = UNITS[_u_2]
		var p = Account.get("unitProgress").get(L.k(u.get("id")))
		if (L.t(p) and L.t(isOwned(Account, u.get("id")))):
			var __m_2 = HeroInv.getUnitLevelUpCost(p)
			var c_2 = __m_2[0] if __m_2.size() > 0 else null
			var g_2 = __m_2[1] if __m_2.size() > 1 else null
			if (((p.get("level") < HeroInv.MAX_UNIT_LEVEL) and (p.get("cards") >= c_2)) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= g_2)):
				n = (n + 1)
	return n

func frame(im = null, x = null, y = null, w = null, h = null, cs = null, d = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(im)):
		return false
	var __m = im.getDimensions()
	var iw = __m[0] if __m.size() > 0 else null
	var ih = __m[1] if __m.size() > 1 else null
	var c = L.floor_((L.lmin(iw, ih) * cs))
	d = L.lmin(d, L.div(w, 2), L.div(h, 2))
	var k = L.div(d, c)
	var mw = (iw - (c * 2))
	var mh = (ih - (c * 2))
	var sx = L.div((w - (d * 2)), mw)
	var sy = L.div((h - (d * 2)), mh)
	var q = (_q if L.t(_q) else {})
	_q = q
	var key = (L.tostring(L.tostring(iw)) + "x" + L.tostring(L.tostring(ih)) + ":" + L.tostring(c))
	if (not L.t(q.get(L.k(key)))):
		var t = {}
		var xs = {1: {1: 0, 2: c}, 2: {1: c, 2: mw}, 3: {1: (iw - c), 2: c}}
		var ys = {1: {1: 0, 2: c}, 2: {1: c, 2: mh}, 3: {1: (ih - c), 2: c}}
		for r in range(1, int(3) + 1):
			t[r] = {}
			for cc in range(1, int(3) + 1):
				t.get(r)[cc] = LG.newQuad(xs.get(cc).get(1), ys.get(r).get(1), xs.get(cc).get(2), ys.get(r).get(2), iw, ih)
		q[L.k(key)] = t
	var t_2 = q.get(L.k(key))
	var dx = {1: x, 2: (x + d), 3: ((x + w) - d)}
	var dy = {1: y, 2: (y + d), 3: ((y + h) - d)}
	var scx = {1: k, 2: sx, 3: k}
	var scy = {1: k, 2: sy, 3: k}
	for r_2 in range(1, int(3) + 1):
		for cc_2 in range(1, int(3) + 1):
			LG.draw(im, t_2.get(r_2).get(cc_2), dx.get(cc_2), dy.get(r_2), 0, scx.get(cc_2), scy.get(r_2))
	return true

func shadowText(txt = null, x = null, y = null, w = null, align = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	sc = (sc if L.t(sc) else 1)
	LG.setColor(0, 0, 0, 0.75)
	LG.printf(txt, (x + 2), (y + 2), L.div(w, sc), (align if L.t(align) else "left"), 0, sc, sc)
	LG.setColor((col.get(1) if L.t(col) else 1), (col.get(2) if L.t(col) else 1), (col.get(3) if L.t(col) else 1), (col.get(4) if L.t(col) else 1))
	LG.printf(txt, x, y, L.div(w, sc), (align if L.t(align) else "left"), 0, sc, sc)

func bar(x = null, y = null, w = null, h = null, ratio = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.08, 0.09, 0.17, 0.95)
	LG.rectangle("fill", x, y, w, h, L.div(h, 2))
	var r = L.lmax(0, L.lmin(1, ratio))
	if (r > 0):
		LG.setColor(col.get(1), col.get(2), col.get(3))
		LG.rectangle("fill", (x + 2), (y + 2), L.lmax((h - 4), ((w - 4) * r)), (h - 4), L.div((h - 4), 2))
		LG.setColor(1, 1, 1, 0.25)
		LG.rectangle("fill", (x + 4), (y + 3), L.lmax(0, ((w - 8) * r)), ((h - 4) * 0.35), 3)

func upArrow(x = null, y = null, s = null, ready = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.03, 0.1, 0.25, 0.8)
	LG.polygon("fill", (x + L.div(s, 2)), (y - 2), ((x + s) + 2), (y + (s * 0.58)), (x - 2), (y + (s * 0.58)))
	LG.rectangle("fill", (x + (s * 0.27)), (y + (s * 0.5)), (s * 0.46), (s * 0.54))
	if L.t(ready):
		LG.setColor(0.6, 0.93, 0.44)
	else:
		LG.setColor(0.41, 0.65, 0.9)
	LG.polygon("fill", (x + L.div(s, 2)), (y + 1), ((x + s) - 1), (y + (s * 0.55)), (x + 1), (y + (s * 0.55)))
	LG.rectangle("fill", (x + (s * 0.31)), (y + (s * 0.5)), (s * 0.38), (s * 0.48))

func goldButton(x = null, y = null, w = null, h = null, label = null, kind = null, enabled = null, sc = null, _x1 = null, _x2 = null, _x3 = null):
	var cols = {"gold": {1: 1.0, 2: 0.74, 3: 0.25}, "green": {1: 0.44, 2: 0.76, 3: 0.31}, "gray": {1: 0.54, 2: 0.56, 3: 0.61}, "blue": {1: 0.31, 2: 0.58, 3: 0.96}, "purple": {1: 0.68, 2: 0.45, 3: 0.95}, "red": {1: 0.91, 2: 0.29, 3: 0.24}}
	var c = (cols.get(L.k(kind)) if L.t(cols.get(L.k(kind))) else cols.get("gold"))
	if (not L.t(enabled)):
		c = {1: (c.get(1) * 0.55), 2: (c.get(2) * 0.55), 3: (c.get(3) * 0.55)}
	var hov = (App.UI_isHovered(x, y, w, h, true) if L.t(enabled) else enabled)
	var press = (LOV.mouse_isDown(1) if L.t(hov) else hov)
	var oy = (3 if L.t(press) else 0)
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 2), (y + 6), w, h, 14)
	LG.setColor((c.get(1) * 0.6), (c.get(2) * 0.6), (c.get(3) * 0.6))
	LG.rectangle("fill", x, (y + oy), w, h, 14)
	LG.setColor(c.get(1), c.get(2), c.get(3))
	LG.rectangle("fill", (x + 3), ((y + 3) + oy), (w - 6), (h - 9), 12)
	LG.setColor(1, 1, 1, (0.38 if L.t(hov) else 0.28))
	LG.rectangle("fill", (x + 8), ((y + 6) + oy), (w - 16), ((h - 12) * 0.38), 8)
	LG.setColor(0.27, 0.15, 0.11, 0.9)
	LG.setLineWidth(2)
	LG.rectangle("line", x, (y + oy), w, h, 14)
	LG.setLineWidth(1)
	var fh = LG.getFont().getHeight()
	sc = (sc if L.t(sc) else 1.25)
	var lines = 1
	var nl = L.sfind(label, "\n", 1, true)[0]
	if L.t(nl):
		lines = 2
	shadowText(label, x, ((((y + oy) + L.div(h, 2)) - L.div(((fh * sc) * lines), 2)) - 2), w, "center", sc, ({1: 1, 2: 1, 3: 1} if L.t(enabled) else {1: 0.85, 2: 0.85, 3: 0.85}))

func chip(x = null, y = null, w = null, h = null, label = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor((col.get(1) * 0.55), (col.get(2) * 0.55), (col.get(3) * 0.55))
	LG.rectangle("fill", x, (y + 3), w, h, L.div(h, 2))
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.rectangle("fill", x, y, w, h, L.div(h, 2))
	var fh = LG.getFont().getHeight()
	shadowText(label, x, (((y + L.div(h, 2)) - L.div(fh, 2)) - 1), w, "center", 1.0)

func drawBuildingArt(art_2 = null, color = null, x = null, y = null, size = null, _x1 = null, _x2 = null, _x3 = null):
	var set = TeamArt.get_((color if L.t(color) else "Blue"))
	var b = (set.get("buildings").get(L.k(art_2)) if L.t(set) else set)
	if L.t(b):
		LG.setColor(1, 1, 1)
		var k = L.div(size, L.lmax(b.get("img").getWidth(), b.get("img").getHeight()))
		LG.draw(b.get("img"), (x + L.div(size, 2)), (y + size), 0, k, k, L.div(b.get("img").getWidth(), 2), b.get("img").getHeight())

func drawThumb(id = null, x = null, y = null, w = null, h = null, Account = null, dim = null, _x1 = null, _x2 = null, _x3 = null):
	var bu = UNIT_BY_ID.get(L.k(id))
	if (L.t(bu) and (bu.get("kind") == "building")):
		var sz = (L.lmin(w, h) * 0.95)
		drawBuildingArt(bu.get("bld"), Account.get("playerColor"), (x + L.div((w - sz), 2)), ((y + L.div((h - sz), 2)) - 8), sz)
		return
	var th = (art.get("thumbs").get(L.k(id)) if L.t(art) else art)
	if L.t(dim):
		LG.setColor(0.31, 0.32, 0.39)
	else:
		LG.setColor(1, 1, 1)
	if L.t(th):
		var k = L.lmax(L.div(w, th.getWidth()), L.div(h, th.getHeight()))
		LG.draw(th, (x + L.div(w, 2)), (y + h), 0, k, k, L.div(th.getWidth(), 2), th.getHeight())
		return
	var set = TeamArt.get_((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"))
	if (not L.t(set)):
		return
	var spec = HeroRoster.HEROES.get("human").get("units").get(L.k(id))
	var kind = TeamArt.unitKind(id, (spec.get("trait") if L.t(spec) else spec))
	if (not L.t(set.get("units").get(L.k(kind)))):
		kind = TeamArt.unitKind(HeroRoster.baseType(id))
	var u = set.get("units").get(L.k(kind))
	var anim = ((u.get("idle") if L.t(u.get("idle")) else u.get("run")) if L.t(u) else u)
	if L.t(anim):
		TeamArt.drawAnim(anim, (x + L.div(w, 2)), ((y + h) - 8), 1, (TeamArt.kindScale(kind) * 0.8), LOV.timer_getTime(), 7)

func cardState(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var owned = isOwned(Account, id)
	var deployed = (isDeployed(Account, id) if L.t(owned) else owned)
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress").get(L.k(id))) else {"level": 1, "cards": 0})
	var __m = HeroInv.getUnitLevelUpCost(p)
	var needC = __m[0] if __m.size() > 0 else null
	var needG = __m[1] if __m.size() > 1 else null
	var ready = (((Account.get("gold") if L.t(Account.get("gold")) else 0) >= needG) if ((L.t(owned) and (p.get("level") < HeroInv.MAX_UNIT_LEVEL)) and (p.get("cards") >= needC)) else ((p.get("cards") >= needC) if (L.t(owned) and (p.get("level") < HeroInv.MAX_UNIT_LEVEL)) else ((p.get("level") < HeroInv.MAX_UNIT_LEVEL) if L.t(owned) else owned)))
	return [owned, deployed, p, needC, needG, ready]

func drawUnitCard(Account = null, id = null, x = null, y = null, w = null, h = null, big = null, _x1 = null, _x2 = null, _x3 = null):
	var u = UNIT_BY_ID.get(L.k(id))
	var __m = cardState(Account, id)
	var owned = __m[0] if __m.size() > 0 else null
	var deployed = __m[1] if __m.size() > 1 else null
	var p = __m[2] if __m.size() > 2 else null
	var needC = __m[3] if __m.size() > 3 else null
	var needG = __m[4] if __m.size() > 4 else null
	var ready = __m[5] if __m.size() > 5 else null
	var ph = (h - 44)
	var bg = ({1: 0.28, 2: 0.6, 3: 0.28} if L.t(deployed) else ({1: 0.28, 2: 0.41, 3: 0.74} if L.t(owned) else {1: 0.15, 2: 0.17, 3: 0.34}))
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 3), (y + 6), w, h, 14)
	LG.setColor(0.12, 0.11, 0.18)
	LG.rectangle("fill", x, y, w, h, 14)
	LG.setColor(bg.get(1), bg.get(2), bg.get(3))
	LG.rectangle("fill", (x + 6), (y + 6), (w - 12), (ph - 10), 10)
	LG.setColor(1, 1, 1, 0.12)
	LG.circle("fill", (x + L.div(w, 2)), (y + (ph * 0.42)), (w * 0.38))
	drawThumb(id, (x + 6), (y + 6), (w - 12), (ph - 10), Account, (not L.t(owned)))
	LG.setColor(1, 1, 1)
	if (not L.t(frame((art.get("card") if L.t(art) else art), x, y, w, ph, 0.16, 20))):
		LG.setColor(0.98, 0.81, 0.33)
		LG.setLineWidth(3)
		LG.rectangle("line", x, y, w, ph, 12)
		LG.setLineWidth(1)
	var sc = (1.25 if L.t(big) else 1.05)
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 6), ((y + ph) - 62), (w - 12), 52, 0)
	shadowText(unitName(id), x, ((y + ph) - 60), w, "center", (1.1 if L.t(big) else 0.92), ({1: 1, 2: 1, 3: 1} if L.t(owned) else {1: 0.7, 2: 0.7, 3: 0.75}))
	shadowText((("레벨 " + L.tostring(p.get("level"))) if L.t(owned) else ""), x, ((y + ph) - 34), w, "center", (sc * 0.95), {1: 1.0, 2: 0.88, 3: 0.45})
	var cost = costOf(id)
	var cx = (x + 10)
	var cy = (y + 10)
	var cr = (24 if L.t(big) else 20)
	LG.setColor(0.2, 0.06, 0.3)
	LG.circle("fill", cx, (cy + 2), (cr + 3))
	LG.setColor(0.82, 0.3, 0.95)
	LG.circle("fill", cx, cy, cr)
	LG.setColor(1, 1, 1, 0.35)
	LG.circle("fill", (cx - (cr * 0.35)), (cy - (cr * 0.35)), (cr * 0.35))
	var fh0 = LG.getFont().getHeight()
	shadowText(L.tostring(cost), (cx - cr), (cy - L.div((fh0 * 1.15), 2)), (cr * 2), "center", 1.15, {1: 1, 2: 1, 3: 1})
	if L.t(deployed):
		LG.setColor(0.08, 0.34, 0.11)
		LG.circle("fill", ((x + w) - 14), (y + 10), 19)
		LG.setColor(0.56, 0.89, 0.41)
		LG.circle("fill", ((x + w) - 14), (y + 8), 17)
		LG.setColor(1, 1, 1)
		LG.setLineWidth(5)
		LG.line(((x + w) - 23), (y + 8), ((x + w) - 16), (y + 15), ((x + w) - 5), (y + 0))
		LG.setLineWidth(1)
	if (L.t(u) and (u.get("kind") == "building")):
		LG.setColor(0.2, 0.28, 0.45)
		LG.rectangle("fill", ((x + L.div(w, 2)) - 34), (y - 12), 68, 28, 14)
		LG.setColor(0.55, 0.8, 1.0)
		LG.rectangle("fill", ((x + L.div(w, 2)) - 32), (y - 10), 64, 24, 12)
		var fhb = LG.getFont().getHeight()
		LG.setColor(0.1, 0.16, 0.3)
		LG.printf("건물", ((x + L.div(w, 2)) - 32), ((y + 2) - L.div(fhb, 2)), 64, "center")
	if (L.t(u) and L.t(u.get("basic"))):
		LG.setColor(0.39, 0.23, 0.12)
		LG.rectangle("fill", ((x + L.div(w, 2)) - 34), (y - 12), 68, 28, 14)
		LG.setColor(1.0, 0.85, 0.36)
		LG.rectangle("fill", ((x + L.div(w, 2)) - 32), (y - 10), 64, 24, 12)
		var fh = LG.getFont().getHeight()
		LG.setColor(0.4, 0.23, 0.12)
		LG.printf("기본", ((x + L.div(w, 2)) - 32), ((y + 2) - L.div(fh, 2)), 64, "center")
	if (L.t(u) and L.t(u.get("hero"))):
		var syn = (hasSynergy(Account, id) if L.t(owned) else owned)
		var rw = (96 if L.t(syn) else 84)
		var fh_2 = LG.getFont().getHeight()
		var hc = (HeroRoster.HEROES.get(L.k(u.get("hero"))).get("color") if L.t(HeroRoster.HEROES.get(L.k(u.get("hero")))) else {1: 1.0, 2: 0.84, 3: 0.37})
		LG.setColor(0.17, 0.1, 0.1)
		LG.rectangle("fill", (((x + L.div(w, 2)) - L.div(rw, 2)) - 2), (y - 12), (rw + 4), 28, 14)
		if L.t(syn):
			LG.setColor(0.98, 0.81, 0.32)
		else:
			LG.setColor((hc.get(1) * 0.75), (hc.get(2) * 0.75), (hc.get(3) * 0.75))
		LG.rectangle("fill", ((x + L.div(w, 2)) - L.div(rw, 2)), (y - 10), rw, 24, 12)
		LG.setColor(0.26, 0.13, 0.1)
		LG.printf(("영웅 연계" if L.t(syn) else heroShort(u.get("hero"))), ((x + L.div(w, 2)) - L.div(rw, 2)), ((y + 2) - L.div((fh_2 * 0.9), 2)), L.div(rw, 0.9), "center", 0, 0.9, 0.9)
	var by = ((y + ph) + 8)
	if L.t(owned):
		bar((x + 34), by, (w - 42), 28, L.div(p.get("cards"), needC), ({1: 0.35, 2: 0.95, 3: 0.4} if L.t(ready) else {1: 0.3, 2: 0.62, 3: 1.0}))
		upArrow((x + 6), (by - 4), 32, ready)
		var fh_3 = LG.getFont().getHeight()
		shadowText((L.tostring(p.get("cards")) + "/" + L.tostring(needC)), (x + 34), (((by + 14) - L.div(fh_3, 2)) - 1), (w - 42), "center", 1.0)
	else:
		LG.setColor(0, 0, 0, 0.5)
		LG.rectangle("fill", (x + 6), (y + 6), (w - 12), (ph - 10), 10)
		LobbyUI.icon("lock", ((x + L.div(w, 2)) - 22), (y + (ph * 0.22)), 44)
		var txt = null
		if L.t(u.get("hero")):
			txt = (L.tostring(heroShort(u.get("hero"))) + " 영웅")
		elif L.t(u.get("lvl")):
			txt = ("플레이어 Lv." + L.tostring(u.get("lvl")))
		elif L.t(u.get("from")):
			var pr = PROMO.get(L.k(id))
			txt = (L.tostring(unitName(u.get("from"))) + " Lv." + L.tostring((pr.get("lv") if L.t(pr) else 5)))
		else:
			txt = (L.tostring((u.get("need") if L.t(u.get("need")) else 0)) + "승")
		LG.setColor(0.05, 0.05, 0.1, 0.9)
		LG.rectangle("fill", (x + 6), ((y + ph) - 62), (w - 12), 52, 0)
		shadowText("잠금 해제:", x, ((y + ph) - 60), w, "center", 0.8, {1: 0.9, 2: 0.9, 3: 0.95})
		shadowText(txt, x, ((y + ph) - 36), w, "center", 0.9, {1: 0.86, 2: 0.55, 3: 1.0})
		LG.setColor(0.09, 0.09, 0.15, 0.9)
		LG.rectangle("fill", (x + 14), by, (w - 28), 28, 14)
		var fh_4 = LG.getFont().getHeight()
		shadowText(("영웅 전용" if L.t(u.get("hero")) else ("전직 가능" if (L.t(u.get("from")) and (not L.t(u.get("lvl")))) else "미획득")), (x + 14), (((by + 14) - L.div(fh_4, 2)) - 1), (w - 28), "center", 0.95, {1: 0.65, 2: 0.65, 3: 0.7})
	if (L.t(ready) and (sin((LOV.timer_getTime() * 5)) > 0)):
		LG.setColor(0.61, 0.93, 0.46, 0.5)
		LG.setLineWidth(3)
		LG.rectangle("line", (x - 2), (y - 2), (w + 4), (h + 4), 15)
		LG.setLineWidth(1)

func drawMiniCard(Account = null, id = null, x = null, y = null, w = null, h = null, dim = null, sel = null, _x1 = null, _x2 = null, _x3 = null):
	load_()
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 2), (y + 5), w, h, 12)
	LG.setColor(0.12, 0.11, 0.18)
	LG.rectangle("fill", x, y, w, h, 12)
	var bu = UNIT_BY_ID.get(L.k(id))
	if (L.t(bu) and (bu.get("kind") == "building")):
		LG.setColor(0.22, 0.34, 0.55)
	else:
		LG.setColor(0.28, 0.41, 0.74)
	LG.rectangle("fill", (x + 4), (y + 4), (w - 8), (h - 8), 10)
	drawThumb(id, (x + 4), (y + 4), (w - 8), (h - 30), Account, false)
	LG.setColor(0, 0, 0, 0.5)
	LG.rectangle("fill", (x + 4), ((y + h) - 28), (w - 8), 24, 0)
	shadowText(unitName(id), x, ((y + h) - 26), w, "center", 0.78, {1: 1, 2: 1, 3: 1})
	LG.setColor(1, 1, 1)
	frame((art.get("card") if L.t(art) else art), x, y, w, h, 0.16, 16)
	if L.t(dim):
		LG.setColor(0.05, 0.05, 0.1, 0.55)
		LG.rectangle("fill", x, y, w, h, 12)
	if L.t(sel):
		LG.setColor(1.0, 0.9, 0.35)
		LG.setLineWidth(4)
		LG.rectangle("line", (x - 2), (y - 2), (w + 4), (h + 4), 13)
		LG.setLineWidth(1)
	var cr = 15
	LG.setColor(0.2, 0.06, 0.3)
	LG.circle("fill", (x + 8), (y + 10), (cr + 3))
	LG.setColor(0.82, 0.3, 0.95)
	LG.circle("fill", (x + 8), (y + 8), cr)
	var fh0 = LG.getFont().getHeight()
	shadowText(L.tostring(costOf(id)), ((x + 8) - cr), ((y + 8) - L.div((fh0 * 1.0), 2)), (cr * 2), "center", 1.0, {1: 1, 2: 1, 3: 1})

func unitsOf(bid = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	for _u in L.ipairs(UNITS):
		var u = UNITS[_u]
		if (u.get("bld") == bid):
			L.tinsert(list, u)
	return list

func layoutUnits(_x1 = null, _x2 = null, _x3 = null):
	var items = {}
	L.tinsert(items, {"kind": "info", "x": 16, "y": 18, "w": 688, "h": 64})
	var y = 112
	for i in L.ipairs(BUILDINGS):
		var b = BUILDINGS[i]
		L.tinsert(items, {"kind": "bld", "b": b, "x": 16, "y": y, "w": 688, "h": 168, "btn": {"x": 476, "y": (y + 82), "w": 208, "h": 70}})
		y = (y + 182)
		var us = unitsOf(b.get("id"))
		for k in L.ipairs(us):
			var u = us[k]
			var c = L.mod((k - 1), 4)
			var r = L.floor_(L.div((k - 1), 4))
			L.tinsert(items, {"kind": "unit", "id": u.get("id"), "x": (20 + (c * 172)), "y": ((y + 10) + (r * 246)), "w": CARD_W, "h": CARD_H})
		if (L.length(us) > 0):
			y = ((y + (L.ceil_(L.div(L.length(us), 4)) * 246)) + 6)
		if (i < L.length(BUILDINGS)):
			L.tinsert(items, {"kind": "line", "y": (y + 4)})
			y = (y + 26)
	return [items, (y + 24)]

func statLine(x = null, y = null, label = null, cur = null, nxt = null, _x1 = null, _x2 = null, _x3 = null):
	shadowText(label, x, y, 80, "left", 1.15, {1: 1, 2: 0.92, 3: 0.7})
	shadowText(L.tostring(cur), (x + 70), y, 110, "left", 1.15)
	LG.setColor(0.56, 0.89, 0.41)
	LG.polygon("fill", (x + 172), (y + 3), (x + 172), (y + 21), (x + 186), (y + 12))
	shadowText(L.tostring(nxt), (x + 192), y, 110, "left", 1.15, {1: 0.45, 2: 1, 3: 0.5})

func drawBuildingPanel(Account = null, it = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var b = it.get("b")
	var x = it.get("x")
	var y = (it.get("y") + oy)
	var w = it.get("w")
	var h = it.get("h")
	var st = Account.get("buildings").get(L.k(b.get("id")))
	var lv = st.get("level")
	var __m = buildingCost(lv)
	var needC = __m[0] if __m.size() > 0 else null
	var needG = __m[1] if __m.size() > 1 else null
	var can = ((st.get("cards") >= needC) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= needG))
	var producer = ((L.length(unitsOf(b.get("id"))) > 0) and (b.get("id") != "castle"))
	LG.setColor(0, 0, 0, 0.4)
	LG.rectangle("fill", (x + 3), (y + 8), w, h, 18)
	if L.t(producer):
		LG.setColor(1, 1, 1)
	else:
		LG.setColor(0.8, 0.78, 0.85)
	if (not L.t(frame((art.get("panel") if L.t(art) else art), x, y, w, h, 0.22, 46))):
		App.UI_drawPanel(x, y, w, h, 16, {1: 0.25, 2: 0.16, 3: 0.08, 4: 0.96}, {1: 0.95, 2: 0.78, 3: 0.28, 4: 0.9}, 2)
	drawBuildingArt(b.get("art"), Account.get("playerColor"), (x + 8), (y - 22), 158)
	LG.setColor(0, 0, 0, 0.55)
	LG.rectangle("fill", (x + 22), ((y + h) - 46), 78, 32, 10)
	shadowText(("Lv." + L.tostring(lv)), (x + 22), ((y + h) - 42), 78, "center", 1.2, {1: 1, 2: 0.9, 3: 0.4})
	shadowText(b.get("name"), (x + 168), (y + 22), 300, "left", 1.4, {1: 1, 2: 0.95, 3: 0.8})
	var ex = (lv - 1)
	var hpNow = L.floor_((b.get("hp") * (1 + L.div((ex * b.get("hpPct")), 100))))
	var hpNext = L.floor_((b.get("hp") * (1 + L.div(((ex + 1) * b.get("hpPct")), 100))))
	statLine((x + 168), (y + 66), "HP", shortNum(hpNow), shortNum(hpNext))
	if (b.get("atk") > 0):
		var aNow = L.floor_(((b.get("atk") * (1 + L.div((ex * b.get("atkPct")), 100))) + 0.5))
		var aNext = L.floor_(((b.get("atk") * (1 + L.div(((ex + 1) * b.get("atkPct")), 100))) + 0.5))
		statLine((x + 168), (y + 104), "공격", aNow, aNext)
	else:
		shadowText("본성 체력 · 화살 공격", (x + 168), (y + 106), 300, "left", 1.0, {1: 0.85, 2: 0.85, 3: 0.95})
	var bx = it.get("btn").get("x")
	LG.setColor(1, 1, 1)
	LobbyUI.icon("card", (bx - 6), (y + 22), 44)
	bar((bx + 36), (y + 30), (it.get("btn").get("w") - 36), 30, L.div(st.get("cards"), needC), ({1: 0.35, 2: 0.95, 3: 0.4} if L.t(can) else {1: 0.3, 2: 0.75, 3: 1}))
	var fh = LG.getFont().getHeight()
	shadowText((L.tostring(st.get("cards")) + "/" + L.tostring(needC)), (bx + 36), (((y + 45) - L.div(fh, 2)) - 1), (it.get("btn").get("w") - 36), "center", 1.0)
	goldButton(bx, (it.get("btn").get("y") + oy), it.get("btn").get("w"), it.get("btn").get("h"), ("업그레이드\n" + L.tostring(shortNum(needG)) + "G"), "gold", can, 1.05)

func drawUnitsTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = layoutUnits()
	var items = __m[0] if __m.size() > 0 else null
	var total = __m[1] if __m.size() > 1 else null
	for _u in L.ipairs(items):
		var it = items[_u]
		var y = (it.get("y") + oy)
		if (((y + (it.get("h") if L.t(it.get("h")) else 10)) > (TOP - 40)) and (y < (BOTTOM + 40))):
			if (it.get("kind") == "info"):
				var n = deployedCount(Account)
				LG.setColor(0, 0, 0, 0.45)
				LG.rectangle("fill", it.get("x"), y, it.get("w"), it.get("h"), 16)
				LG.setColor(1.0, 0.84, 0.37, 0.8)
				LG.setLineWidth(2)
				LG.rectangle("line", it.get("x"), y, it.get("w"), it.get("h"), 16)
				LG.setLineWidth(1)
				var fh = LG.getFont().getHeight()
				shadowText(("출전 칸 " + L.tostring(n) + " / " + L.tostring(MAX_LINES)), (it.get("x") + 20), ((y + L.div(it.get("h"), 2)) - (fh * 0.65)), 260, "left", 1.3, ({1: 1, 2: 0.85, 3: 0.35} if (n >= MAX_LINES) else {1: 0.45, 2: 1, 3: 0.5}))
				shadowText("전사 · 궁수 + 3칸 선택", (it.get("x") + 280), ((y + L.div(it.get("h"), 2)) - (fh * 0.5)), (it.get("w") - 300), "right", 1.0, {1: 0.85, 2: 0.85, 3: 0.95})
			elif (it.get("kind") == "bld"):
				drawBuildingPanel(Account, it, oy)
			elif (it.get("kind") == "unit"):
				drawUnitCard(Account, it.get("id"), it.get("x"), y, it.get("w"), it.get("h"))
			elif (it.get("kind") == "line"):
				LG.setColor(1.0, 0.84, 0.37, 0.35)
				LG.rectangle("fill", 40, y, 640, 4, 2)
	return total

func skillCard(s = null, x = null, y = null, w = null, h = null, state = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	var ic = icons.get(L.k(s.get("id")))
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 3), (y + 6), w, h, 14)
	LG.setColor(0.12, 0.11, 0.18)
	LG.rectangle("fill", x, y, w, h, 14)
	var bg = ({1: 0.28, 2: 0.6, 3: 0.28} if (state == "deck") else ({1: 0.28, 2: 0.41, 3: 0.74} if (state == "own") else {1: 0.15, 2: 0.17, 3: 0.34}))
	LG.setColor(bg.get(1), bg.get(2), bg.get(3))
	LG.rectangle("fill", (x + 6), (y + 6), (w - 12), (w - 12), 10)
	if L.t(ic):
		LG.setColor(1, 1, 1, (0.4 if (state == "lock") else 1))
		var k = L.div((w - 40), ic.getWidth())
		LG.draw(ic, (x + 20), (y + 20), 0, k, k)
	LG.setColor(1, 1, 1)
	frame((art.get("card") if L.t(art) else art), x, y, w, w, 0.16, 20)
	shadowText(s.get("name"), x, ((y + w) + 4), w, "center", 1.1, ({1: 0.7, 2: 0.7, 3: 0.75} if (state == "lock") else {1: 1, 2: 1, 3: 1}))
	LG.setColor(0.81, 0.83, 0.88, (0.6 if (state == "lock") else 1))
	LG.printf(s.get("desc"), (x + 8), ((y + w) + 34), L.div((w - 16), 0.85), "center", 0, 0.85, 0.85)
	if (state == "lock"):
		LobbyUI.icon("lock", ((x + L.div(w, 2)) - 26), (y + 40), 52)
		shadowText((L.tostring(s.get("need")) + "승 해금"), x, (y + 96), w, "center", 1.1, {1: 1, 2: 0.85, 3: 0.5})
	elif (state == "deck"):
		LG.setColor(0.56, 0.89, 0.41)
		LG.circle("fill", ((x + w) - 14), (y + 8), 17)
		LG.setColor(1, 1, 1)
		LG.setLineWidth(5)
		LG.line(((x + w) - 23), (y + 8), ((x + w) - 16), (y + 15), ((x + w) - 5), (y + 0))
		LG.setLineWidth(1)

func deckRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [(30 + ((i - 1) * 226)), 62, 208, 300]

func cardRect(i = null, top = null, _x1 = null, _x2 = null, _x3 = null):
	var col = L.mod((i - 1), 3)
	var row = L.floor_(L.div((i - 1), 3))
	return [(30 + (col * 226)), (top + (row * 316)), 208, 300]

func skillLists(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var own = {}
	var lock = {}
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		var inDeck = false
		var __it8 = Account.get("skillDeck")
		for _u_2 in L.ipairs(__it8):
			var d = __it8[_u_2]
			if (d == s.get("id")):
				inDeck = true
		if (not L.t(inDeck)):
			if (wins(Account) >= s.get("need")):
				L.tinsert(own, s)
			else:
				L.tinsert(lock, s)
	return [own, lock]

func sectionTitle(txt = null, y = null, sub = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(UISkin.ready_):
		LG.setColor(1, 1, 1)
		UISkin.ribbon(20, (y - 8), 240, 54, 3)
	shadowText(txt, 20, (y + 4), 240, "center", 1.3)
	if L.t(sub):
		shadowText(sub, 280, (y + 10), 420, "left", 0.95, {1: 0.85, 2: 0.88, 3: 0.95})

func drawSkillsTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	sectionTitle("덱 (3칸)", (oy + 8), "칸을 고른 뒤 아래 카드를 눌러 바꾸기")
	for i in range(1, int(3) + 1):
		var __m = deckRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		y = (y + oy)
		var s = skillById(Account.get("skillDeck").get(i))
		if (selSlot == i):
			LG.setColor(0.61, 0.93, 0.46, (0.5 + (0.3 * sin((LOV.timer_getTime() * 5)))))
			LG.rectangle("fill", (x - 6), (y - 6), (w + 12), (h + 12), 18)
		if L.t(s):
			skillCard(s, x, y, w, h, "deck", Account)
	var __m_2 = skillLists(Account)
	var own = __m_2[0] if __m_2.size() > 0 else null
	var lock = __m_2[1] if __m_2.size() > 1 else null
	var top = ((62 + 300) + 80)
	sectionTitle("카드", ((oy + top) - 56))
	for i_2 in L.ipairs(own):
		var s_2 = own[i_2]
		var __m_3 = cardRect(i_2, top)
		var x_2 = __m_3[0] if __m_3.size() > 0 else null
		var y_2 = __m_3[1] if __m_3.size() > 1 else null
		var w_2 = __m_3[2] if __m_3.size() > 2 else null
		var h_2 = __m_3[3] if __m_3.size() > 3 else null
		skillCard(s_2, x_2, (y_2 + oy), w_2, h_2, "own", Account)
	if (L.length(own) == 0):
		shadowText("덱에 넣지 않은 스킬이 없습니다", 30, ((oy + top) + 10), 600, "left", 1.0, {1: 0.75, 2: 0.8, 3: 0.9})
	var top2 = ((top + (L.lmax(1, L.ceil_(L.div(L.length(own), 3))) * 316)) + 80)
	if (L.length(lock) > 0):
		sectionTitle("미해금", ((oy + top2) - 56))
	for i_3 in L.ipairs(lock):
		var s_3 = lock[i_3]
		var __m_4 = cardRect(i_3, top2)
		var x_3 = __m_4[0] if __m_4.size() > 0 else null
		var y_3 = __m_4[1] if __m_4.size() > 1 else null
		var w_3 = __m_4[2] if __m_4.size() > 2 else null
		var h_3 = __m_4[3] if __m_4.size() > 3 else null
		skillCard(s_3, x_3, (y_3 + oy), w_3, h_3, "lock", Account)
	return ((top2 + (L.ceil_(L.div(L.length(lock), 3)) * 316)) + 20)

func deckSlotRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((i - 1), 4)
	var r = L.floor_(L.div((i - 1), 4))
	return [(20 + (c * 172)), (DECK_TOP + (r * 262)), CARD_W, CARD_H]

func deckBuildingItems(_x1 = null, _x2 = null, _x3 = null):
	var items = {}
	var y = ((DECK_TOP + (2 * 262)) + 70)
	for _u in L.ipairs(DECK_BLDS):
		var bid = DECK_BLDS[_u]
		for _u_2 in L.ipairs(BUILDINGS):
			var b = BUILDINGS[_u_2]
			if (b.get("id") == bid):
				L.tinsert(items, {"kind": "bld", "b": b, "x": 16, "y": y, "w": 688, "h": 168, "btn": {"x": 476, "y": (y + 82), "w": 208, "h": 70}})
				y = (y + 194)
	return [items, y]

func emptySlot(x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", x, y, w, (h - 40), 14)
	LG.setColor(1, 1, 1, 0.35)
	LG.setLineWidth(3)
	LG.rectangle("line", x, y, w, (h - 40), 14)
	LG.setLineWidth(1)
	shadowText("+", x, ((y + L.div((h - 40), 2)) - 30), w, "center", 2.6, {1: 1, 2: 1, 3: 1})

func divider(txt = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(1, 1, 1, 0.18)
	LG.rectangle("fill", 30, (y + 12), 250, 4, 2)
	LG.rectangle("fill", 440, (y + 12), 250, 4, 2)
	shadowText(txt, 0, y, 720, "center", 1.05, {1: 0.92, 2: 0.94, 3: 1})

func deckCollectionLayout(Account = null, top = null, _x1 = null, _x2 = null, _x3 = null):
	var found = {}
	var missing = {}
	var __it9 = CardDeck.collectionOrder(ALL_CARDS)
	for _u in L.ipairs(__it9):
		var id = __it9[_u]
		if L.t(isOwned(Account, id)):
			if (not L.t(CardDeck.slotOf(Account, id))):
				L.tinsert(found, id)
		else:
			L.tinsert(missing, id)
	var items = {}
	var y = (top + 70)
	var foundY = y
	y = (y + 44)
	for k in L.ipairs(found):
		var id_2 = found[k]
		var c = L.mod((k - 1), 4)
		var r = L.floor_(L.div((k - 1), 4))
		L.tinsert(items, {"kind": "unit", "id": id_2, "x": (20 + (c * 172)), "y": (y + (r * 246)), "w": CARD_W, "h": CARD_H})
	y = ((y + (L.lmax(1, L.ceil_(L.div(L.length(found), 4))) * 246)) + 10)
	var missY = y
	y = (y + 44)
	for k_2 in L.ipairs(missing):
		var id_3 = missing[k_2]
		var c_2 = L.mod((k_2 - 1), 4)
		var r_2 = L.floor_(L.div((k_2 - 1), 4))
		L.tinsert(items, {"kind": "unit", "id": id_3, "x": (20 + (c_2 * 172)), "y": (y + (r_2 * 246)), "w": CARD_W, "h": CARD_H})
	y = (y + (L.ceil_(L.div(L.length(missing), 4)) * 246))
	return [items, foundY, missY, L.length(found), (y + 20)]

func drawDeckTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var avg = CardDeck.avgCost(Account, costOf)
	sectionTitle("전투 덱", (oy + 8), L.format("평균 비용 %.1f · 카드를 누르면 [정보][제거]", [avg]))
	var t = LOV.timer_getTime()
	for i in range(1, int(CardDeck.SIZE) + 1):
		var __m = deckSlotRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		y = (y + oy)
		var id = Account.get("cardDeck").get(i)
		if L.t(useId):
			y = (y + (sin(((t * 14) + i)) * 3))
		if (L.t(id) and (id != "")):
			drawUnitCard(Account, id, x, y, w, h)
		else:
			emptySlot(x, y, w, h)
	var __m_2 = deckBuildingItems()
	var items = __m_2[0] if __m_2.size() > 0 else null
	var btop = __m_2[1] if __m_2.size() > 1 else null
	sectionTitle("건물", ((oy + items.get(1).get("y")) - 64))
	for _u in L.ipairs(items):
		var it = items[_u]
		drawBuildingPanel(Account, it, oy)
	var own = 0
	var all = L.length(ALL_CARDS)
	for _u_2 in L.ipairs(ALL_CARDS):
		var u = ALL_CARDS[_u_2]
		if L.t(isOwned(Account, u.get("id"))):
			own = (own + 1)
	var __m_3 = deckCollectionLayout(Account, btop)
	var citems = __m_3[0] if __m_3.size() > 0 else null
	var foundY = __m_3[1] if __m_3.size() > 1 else null
	var missY = __m_3[2] if __m_3.size() > 2 else null
	var nFound = __m_3[3] if __m_3.size() > 3 else null
	var total = __m_3[4] if __m_3.size() > 4 else null
	sectionTitle("카드 컬렉션", ((oy + btop) + 8), ("찾음: " + L.tostring(own) + " / " + L.tostring(all)))
	divider("발견함", (oy + foundY))
	if (nFound == 0):
		shadowText("덱에 넣지 않은 카드가 없어요", 0, ((oy + foundY) + 110), 720, "center", 1.0, {1: 0.75, 2: 0.8, 3: 0.9})
	divider("미발견", (oy + missY))
	for _u_3 in L.ipairs(citems):
		var it_2 = citems[_u_3]
		var y_2 = (it_2.get("y") + oy)
		if (((y_2 + it_2.get("h")) > (TOP - 40)) and (y_2 < (BOTTOM + 40))):
			drawUnitCard(Account, it_2.get("id"), it_2.get("x"), y_2, it_2.get("w"), it_2.get("h"))
	return total

func menuRects(_x1 = null, _x2 = null, _x3 = null):
	var m = menu
	var x = L.lmax(8, L.lmin(((720 - MENU_W) - 8), m.get("x")))
	var y = m.get("y")
	if (((y + (MENU_BH * 2)) + 20) > BOTTOM):
		y = ((BOTTOM - (MENU_BH * 2)) - 20)
	return [{"x": x, "y": y, "w": MENU_W, "h": ((MENU_BH * 2) + 20)}, {"x": (x + 8), "y": (y + 6), "w": (MENU_W - 16), "h": MENU_BH}, {"x": (x + 8), "y": ((y + 14) + MENU_BH), "w": (MENU_W - 16), "h": MENU_BH}]

func drawMenu(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var m = menu
	if (not L.t(m)):
		return
	var __m = menuRects()
	var box = __m[0] if __m.size() > 0 else null
	var b1 = __m[1] if __m.size() > 1 else null
	var b2 = __m[2] if __m.size() > 2 else null
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", 0, TOP, 720, (BOTTOM - TOP))
	App.UI_drawPanel(box.get("x"), box.get("y"), box.get("w"), box.get("h"), 16, {1: 0.16, 2: 0.36, 3: 0.72, 4: 0.98}, {1: 0.62, 2: 0.84, 3: 1.0, 4: 1}, 3)
	goldButton(b1.get("x"), b1.get("y"), b1.get("w"), b1.get("h"), "정보", "blue", true, 1.15)
	if L.t(m.get("slot")):
		goldButton(b2.get("x"), b2.get("y"), b2.get("w"), b2.get("h"), "제거", "red", true, 1.15)
	else:
		goldButton(b2.get("x"), b2.get("y"), b2.get("w"), b2.get("h"), "사용", "green", true, 1.15)

func menuClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var m = menu
	var __m = menuRects()
	var _u = __m[0] if __m.size() > 0 else null
	var b1 = __m[1] if __m.size() > 1 else null
	var b2 = __m[2] if __m.size() > 2 else null
	menu = null
	if L.t(inside(x, y, b1.get("x"), b1.get("y"), b1.get("w"), b1.get("h"))):
		openDetail(m.get("id"))
		return
	if L.t(inside(x, y, b2.get("x"), b2.get("y"), b2.get("w"), b2.get("h"))):
		if L.t(m.get("slot")):
			CardDeck.removeAt(Account, m.get("slot"))
			CardDeck.syncLines(Account, UNIT_BY_ID)
			LobbyUI.toast((L.tostring(unitName(m.get("id"))) + " 카드를 덱에서 뺐어요 (빈 칸을 눌러 채우기)"))
			SaveSystem.save(Account)
		else:
			useId = m.get("id")
			scroll = 0
			LobbyUI.toast("바꿀 덱 카드를 누르세요")
		SFX.play("click")

func pickerList(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	var __it10 = CardDeck.collectionOrder(ALL_CARDS)
	for _u in L.ipairs(__it10):
		var id = __it10[_u]
		if (L.t(isOwned(Account, id)) and (not L.t(CardDeck.slotOf(Account, id)))):
			L.tinsert(list, id)
	return list

func pickerRect(k = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((k - 1), 4)
	var r = L.floor_(L.div((k - 1), 4))
	return [((PK.get("x") + 22) + (c * 160)), ((PK.get("y") + 110) + (r * 214)), 144, 200]

func drawPicker(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(picker)):
		return
	LG.setColor(0.05, 0.05, 0.12, 0.8)
	LG.rectangle("fill", 0, 0, 720, 1280)
	LG.setColor(1, 1, 1)
	if (not L.t(frame((art.get("panel") if L.t(art) else art), PK.get("x"), PK.get("y"), PK.get("w"), PK.get("h"), 0.22, 56))):
		App.UI_drawPanel(PK.get("x"), PK.get("y"), PK.get("w"), PK.get("h"), 20, {1: 0.25, 2: 0.16, 3: 0.08, 4: 0.97}, {1: 0.95, 2: 0.78, 3: 0.28, 4: 1}, 3)
	var cur = Account.get("cardDeck").get(L.k(picker))
	var title = (L.tostring(picker) + "번 칸" + L.tostring(((" · 지금: " + L.tostring(unitName(cur))) if (L.t(cur) and (cur != "")) else "")))
	shadowText(title, PK.get("x"), (PK.get("y") + 30), PK.get("w"), "center", 1.3, {1: 1, 2: 0.95, 3: 0.75})
	shadowText("넣을 카드를 고르세요", PK.get("x"), (PK.get("y") + 70), PK.get("w"), "center", 0.95, {1: 0.85, 2: 0.88, 3: 0.95})
	var list = pickerList(Account)
	for k in L.ipairs(list):
		var id = list[k]
		if (k > 16):
			break
		var __m = pickerRect(k)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		drawUnitCard(Account, id, x, y, w, h)
	if (L.length(list) == 0):
		shadowText("덱에 넣을 수 있는 다른 카드가 없어요", PK.get("x"), (PK.get("y") + 300), PK.get("w"), "center", 1.1, {1: 1, 2: 0.85, 3: 0.5})
	goldButton(((PK.get("x") + L.div(PK.get("w"), 2)) - 110), ((PK.get("y") + PK.get("h")) - 90), 220, 66, "닫기", "gray", true, 1.2)

func pickerClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(inside(x, y, ((PK.get("x") + L.div(PK.get("w"), 2)) - 110), ((PK.get("y") + PK.get("h")) - 90), 220, 66)) or (not L.t(inside(x, y, PK.get("x"), PK.get("y"), PK.get("w"), PK.get("h"))))):
		picker = false
		SFX.play("click")
		return
	var __it11 = pickerList(Account)
	for k in L.ipairs(__it11):
		var id = __it11[k]
		if (k > 16):
			break
		var __m = pickerRect(k)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, cx, cy, cw, ch)):
			CardDeck.put(Account, picker, id)
			CardDeck.syncLines(Account, UNIT_BY_ID)
			LobbyUI.toast((L.tostring(picker) + "번 칸: " + L.tostring(unitName(id))))
			picker = false
			SFX.play("click")
			SaveSystem.save(Account)
			return

func collectionLayout(_x1 = null, _x2 = null, _x3 = null):
	var items = {}
	var order = CardDeck.collectionOrder(ALL_CARDS)
	var top = 76
	for k in L.ipairs(order):
		var id = order[k]
		var c = L.mod((k - 1), 4)
		var r = L.floor_(L.div((k - 1), 4))
		L.tinsert(items, {"kind": "unit", "id": id, "x": (20 + (c * 172)), "y": (top + (r * 246)), "w": CARD_W, "h": CARD_H})
	var hy = ((top + (L.ceil_(L.div(L.length(order), 4)) * 246)) + 80)
	var __it12 = HeroRoster.ORDER
	for k_2 in L.ipairs(__it12):
		var hid = __it12[k_2]
		var c_2 = L.mod((k_2 - 1), 3)
		var r_2 = L.floor_(L.div((k_2 - 1), 3))
		L.tinsert(items, {"kind": "hero", "hid": hid, "x": (24 + (c_2 * 226)), "y": (hy + (r_2 * (HERO_H + 20))), "w": HERO_W, "h": HERO_H})
	return [items, hy, ((hy + (L.ceil_(L.div(L.length(HeroRoster.ORDER), 3)) * (HERO_H + 20))) + 20)]

func drawHeroCard(Account = null, hid = null, x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	var hdef = HeroRoster.HEROES.get(L.k(hid))
	if (not L.t(hdef)):
		return
	var owned = ((Account.get("ownedHeroes") != null) and (Account.get("ownedHeroes").get(L.k(hid)) == true))
	var sel = (Account.get("selectedHeroId") == hid)
	var col = (hdef.get("color") if L.t(hdef.get("color")) else {1: 1, 2: 0.84, 3: 0.37})
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 3), (y + 6), w, h, 16)
	LG.setColor(0.12, 0.11, 0.18)
	LG.rectangle("fill", x, y, w, h, 16)
	LG.setColor((col.get(1) * 0.55), (col.get(2) * 0.55), (col.get(3) * 0.55))
	LG.rectangle("fill", (x + 6), (y + 6), (w - 12), (h - 70), 12)
	var im = (art.get("heroPort").get(L.k(hid)) if (L.t(art) and L.t(art.get("heroPort"))) else (art.get("heroPort") if L.t(art) else art))
	if L.t(im):
		var k = L.lmin(L.div((w - 20), im.getWidth()), L.div((h - 82), im.getHeight()))
		if L.t(owned):
			LG.setColor(1, 1, 1)
		else:
			LG.setColor(0.32, 0.32, 0.4)
		LG.draw(im, (x + L.div(w, 2)), ((y + 12) + L.div((h - 82), 2)), 0, k, k, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
	LG.setColor(1, 1, 1)
	if (not L.t(frame((art.get("card") if L.t(art) else art), x, y, w, (h - 58), 0.16, 20))):
		LG.setColor(col.get(1), col.get(2), col.get(3))
		LG.setLineWidth(3)
		LG.rectangle("line", x, y, w, (h - 58), 14)
		LG.setLineWidth(1)
	shadowText((hdef.get("name") if L.t(hdef.get("name")) else hid), x, ((y + h) - 52), w, "center", 1.1, ({1: 1, 2: 1, 3: 1} if L.t(owned) else {1: 0.7, 2: 0.7, 3: 0.75}))
	shadowText((hdef.get("title") if L.t(hdef.get("title")) else ""), x, ((y + h) - 24), w, "center", 0.8, {1: 0.85, 2: 0.85, 3: 0.95})
	if (not L.t(owned)):
		LobbyUI.icon("lock", ((x + L.div(w, 2)) - 26), (y + 70), 52)
		var txt = ((L.tostring(hdef.get("unlockWins")) + "승 해금") if L.t(hdef.get("unlockWins")) else "미획득")
		shadowText(txt, x, (y + 128), w, "center", 1.0, {1: 1, 2: 0.88, 3: 0.5})
	elif L.t(sel):
		LG.setColor(0.98, 0.81, 0.32)
		LG.rectangle("fill", ((x + L.div(w, 2)) - 44), (y - 12), 88, 28, 14)
		var fh = LG.getFont().getHeight()
		LG.setColor(0.26, 0.13, 0.1)
		LG.printf("출전 중", ((x + L.div(w, 2)) - 44), ((y + 2) - L.div(fh, 2)), 88, "center")

func drawCollectionTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = collectionLayout()
	var items = __m[0] if __m.size() > 0 else null
	var hy = __m[1] if __m.size() > 1 else null
	var total = __m[2] if __m.size() > 2 else null
	var own = 0
	var all = 0
	for _u in L.ipairs(ALL_CARDS):
		var u = ALL_CARDS[_u]
		all = (all + 1)
		if L.t(isOwned(Account, u.get("id"))):
			own = (own + 1)
	sectionTitle("유닛", (oy + 8), ("보유 " + L.tostring(own) + " / " + L.tostring(all) + " · 근접 · 활 · 마법"))
	var hown = 0
	var __it13 = HeroRoster.ORDER
	for _u_2 in L.ipairs(__it13):
		var hid = __it13[_u_2]
		if (L.t(Account.get("ownedHeroes")) and L.t(Account.get("ownedHeroes").get(L.k(hid)))):
			hown = (hown + 1)
	sectionTitle("영웅", ((oy + hy) - 64), ("보유 " + L.tostring(hown) + " / " + L.tostring(L.length(HeroRoster.ORDER)) + " · 누르면 출전 영웅으로"))
	for _u_3 in L.ipairs(items):
		var it = items[_u_3]
		var y = (it.get("y") + oy)
		if (((y + it.get("h")) > (TOP - 40)) and (y < (BOTTOM + 40))):
			if (it.get("kind") == "unit"):
				drawUnitCard(Account, it.get("id"), it.get("x"), y, it.get("w"), it.get("h"))
			else:
				drawHeroCard(Account, it.get("hid"), it.get("x"), y, it.get("w"), it.get("h"))
	return total

func tapBuilding(Account = null, it = null, _x1 = null, _x2 = null, _x3 = null):
	var b = it.get("b")
	var st = Account.get("buildings").get(L.k(b.get("id")))
	var __m = buildingCost(st.get("level"))
	var c = __m[0] if __m.size() > 0 else null
	var g = __m[1] if __m.size() > 1 else null
	if (st.get("cards") < c):
		LobbyUI.toast((L.tostring(b.get("name")) + " 카드가 부족합니다 (" + L.tostring(st.get("cards")) + "/" + L.tostring(c) + ")"))
	elif ((Account.get("gold") if L.t(Account.get("gold")) else 0) < g):
		LobbyUI.toast(("골드가 부족합니다 (필요 " + L.tostring(g) + "G)"))
	else:
		st["cards"] = (st.get("cards") - c)
		Account["gold"] = (Account.get("gold") - g)
		st["level"] = (st.get("level") + 1)
		LobbyUI.toast((L.tostring(b.get("name")) + " Lv." + L.tostring(st.get("level")) + " 업그레이드!"))
		SFX.play("coin")
		SaveSystem.save(Account)

func tapDeck(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var sy = ((y - scroll) + TOP)
	for i in range(1, int(CardDeck.SIZE) + 1):
		var __m = deckSlotRect(i)
		var dx = __m[0] if __m.size() > 0 else null
		var dy = __m[1] if __m.size() > 1 else null
		var dw = __m[2] if __m.size() > 2 else null
		var dh = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, dx, dy, dw, dh)):
			var id = Account.get("cardDeck").get(i)
			if L.t(useId):
				var nid = useId
				useId = null
				CardDeck.put(Account, i, nid)
				CardDeck.syncLines(Account, UNIT_BY_ID)
				LobbyUI.toast((L.tostring(i) + "번 칸: " + L.tostring(unitName(nid)) + L.tostring(((" (" + L.tostring(unitName(id)) + " 대신)") if (L.t(id) and (id != "")) else ""))))
				SaveSystem.save(Account)
			elif (L.t(id) and (id != "")):
				selSlot = i
				menu = {"id": id, "slot": i, "x": (dx - 9), "y": ((((dy + dh) - scroll) + TOP) - 60)}
			else:
				selSlot = i
				picker = i
			SFX.play("click")
			return
	if L.t(useId):
		useId = null
		LobbyUI.toast("교체를 취소했어요")
		return
	var __m_2 = deckBuildingItems()
	var items = __m_2[0] if __m_2.size() > 0 else null
	var btop = __m_2[1] if __m_2.size() > 1 else null
	for _u in L.ipairs(items):
		var it = items[_u]
		if L.t(inside(x, y, it.get("btn").get("x"), it.get("btn").get("y"), it.get("btn").get("w"), it.get("btn").get("h"))):
			tapBuilding(Account, it)
			return
	var citems = deckCollectionLayout(Account, btop)[0]
	for _u_2 in L.ipairs(citems):
		var it_2 = citems[_u_2]
		if L.t(inside(x, y, it_2.get("x"), it_2.get("y"), it_2.get("w"), it_2.get("h"))):
			if L.t(isOwned(Account, it_2.get("id"))):
				menu = {"id": it_2.get("id"), "slot": null, "x": (it_2.get("x") - 9), "y": ((((it_2.get("y") + it_2.get("h")) - scroll) + TOP) - 60)}
				SFX.play("click")
			else:
				openDetail(it_2.get("id"))
			return

func tapCollection(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var items = collectionLayout()[0]
	for _u in L.ipairs(items):
		var it = items[_u]
		if L.t(inside(x, y, it.get("x"), it.get("y"), it.get("w"), it.get("h"))):
			if (it.get("kind") == "unit"):
				openDetail(it.get("id"))
				return
			var hdef = HeroRoster.HEROES.get(L.k(it.get("hid")))
			if (L.t(Account.get("ownedHeroes")) and L.t(Account.get("ownedHeroes").get(L.k(it.get("hid"))))):
				HeroRoster.selectHero(Account, it.get("hid"))
				LobbyUI.toast(("출전 영웅: " + L.tostring((hdef.get("name") if L.t(hdef) else it.get("hid")))))
				SFX.play("click")
				SaveSystem.save(Account)
			else:
				LobbyUI.toast((L.tostring((hdef.get("name") if L.t(hdef) else it.get("hid"))) + ": " + L.tostring(((L.tostring(hdef.get("unlockWins")) + "승을 달성하면 해금") if (L.t(hdef) and L.t(hdef.get("unlockWins"))) else "아직 얻지 못한 영웅"))))
			return

func drawTopBar(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var U = (LobbyUI.ui if L.t(LobbyUI.ui) else {})
	LG.setColor(1, 1, 1)
	if L.t(U.get("barTop")):
		LG.draw(U.get("barTop"), 0, (-4), 0, L.div(720, U.get("barTop").getWidth()), L.div(104, U.get("barTop").getHeight()))
	elif L.t(UISkin.ready_):
		UISkin.nine(UISkin.sheets.get("wood"), 0, 0, 720, 100, 0.5)
	var fh = LG.getFont().getHeight()
	if L.t(U.get("level")):
		LG.setColor(1, 1, 1)
		LG.draw(U.get("level"), 12, 14, 0, L.div(66, U.get("level").getWidth()), L.div(66, U.get("level").getHeight()))
	shadowText(L.tostring((Account.get("level") if L.t(Account.get("level")) else 1)), 12, ((14 + 33) - L.div((fh * 1.2), 2)), 66, "center", 1.2)
	var pill = func(px = null, icon = null, txt = null, col = null, _x1 = null, _x2 = null, _x3 = null):
		var w = 228
		var h = 62
		LG.setColor(1, 1, 1)
		if L.t(U.get("pill")):
			LG.draw(U.get("pill"), px, 16, 0, L.div(w, U.get("pill").getWidth()), L.div(h, U.get("pill").getHeight()))
		else:
			App.UI_drawPanel(px, 16, w, h, 20, {1: 0.12, 2: 0.09, 3: 0.08, 4: 0.95}, {1: 0.95, 2: 0.78, 3: 0.3, 4: 1}, 2)
		if L.t(icon):
			LG.draw(icon, (px - 2), 12, 0, L.div(70, icon.getWidth()), L.div(70, icon.getHeight()))
		shadowText(txt, (px + (w * 0.22)), ((16 + L.div(h, 2)) - L.div((fh * 1.15), 2)), (w * 0.58), "center", 1.15, col)
	pill.call(150, U.get("gold"), shortNum((Account.get("gold") if L.t(Account.get("gold")) else 0)), {1: 1.0, 2: 0.88, 3: 0.39})
	pill.call(440, U.get("gem"), L.tostring((Account.get("gems") if L.t(Account.get("gems")) else 0)), {1: 0.92, 2: 0.78, 3: 1.0})

func detailRects(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var u = UNIT_BY_ID.get(L.k(id))
	var r = {"close": {"x": ((DP.get("x") + DP.get("w")) - 58), "y": (DP.get("y") - 24), "w": 72, "h": 72}, "b1": {"x": (DP.get("x") + 30), "y": ((DP.get("y") + DP.get("h")) - 100), "w": 180, "h": 76}, "b2": {"x": (DP.get("x") + 228), "y": ((DP.get("y") + DP.get("h")) - 100), "w": 236, "h": 76}, "b3": {"x": (DP.get("x") + 482), "y": ((DP.get("y") + DP.get("h")) - 100), "w": 136, "h": 76}, "promos": {}}
	for _u in L.ipairs(UNITS):
		var v = UNITS[_u]
		if ((v.get("from") == id) and (not L.t(v.get("lvl")))):
			L.tinsert(r.get("promos"), v.get("id"))
	return [r, u]

func unitStats(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var spec = (HeroRoster.HEROES.get("human").get("units").get(L.k(id)) if L.t(HeroRoster.HEROES.get("human").get("units").get(L.k(id))) else {})
	var ub = HeroInv.getUnitBonuses(Account, id)
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress").get(L.k(id))) else {"level": 1})
	var ud = HeroInv.UNIT_BY_ID.get(L.k(id))
	var atk = L.floor_(((((spec.get("atk") if L.t(spec.get("atk")) else 0) + ub.get("atkBonus")) * ub.get("atkMult")) + 0.5))
	var hp = L.floor_((((spec.get("hp") if L.t(spec.get("hp")) else 0) * ub.get("hpMult")) + 0.5))
	var def = ((spec.get("def") if L.t(spec.get("def")) else 0) + ub.get("defBonus"))
	var ivBase = PROD_IV.get(L.k(id))
	var iv = ((ivBase * (ub.get("prodMult") if L.t(ub.get("prodMult")) else 1)) if L.t(ivBase) else null)
	var nAtk = L.floor_((((ud.get("atkPerLv") if L.t(ud) else 2) * ub.get("atkMult")) + 0.5))
	var nHp = L.floor_((L.div(((spec.get("hp") if L.t(spec.get("hp")) else 0) * (ud.get("hpPctPerLv") if L.t(ud) else 7)), 100) + 0.5))
	return {"atk": atk, "hp": hp, "def": def, "iv": iv, "nAtk": nAtk, "nHp": nHp, "nDef": (ud.get("defPerLv") if L.t(ud) else 0), "level": p.get("level")}

func drawDetail(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var id = detail
	if (not L.t(id)):
		return
	var __m = detailRects(Account, id)
	var r = __m[0] if __m.size() > 0 else null
	var u = __m[1] if __m.size() > 1 else null
	var __m_2 = cardState(Account, id)
	var owned = __m_2[0] if __m_2.size() > 0 else null
	var deployed = __m_2[1] if __m_2.size() > 1 else null
	var p = __m_2[2] if __m_2.size() > 2 else null
	var needC = __m_2[3] if __m_2.size() > 3 else null
	var needG = __m_2[4] if __m_2.size() > 4 else null
	var ready = __m_2[5] if __m_2.size() > 5 else null
	var appear = L.lmin(1, L.div(detailT, 0.18))
	LG.setColor(0.07, 0.07, 0.14, (0.78 * appear))
	LG.rectangle("fill", 0, 0, 720, 1280)
	var il = (art.get("illus").get(L.k(id)) if L.t(art) else art)
	var glow = (0.5 + (0.5 * sin((LOV.timer_getTime() * 2))))
	LG.setColor(1.0, 0.84, 0.37, (0.18 + (0.08 * glow)))
	LG.circle("fill", 360, 300, 230)
	if L.t(il):
		var s = L.div(470, L.lmax(il.getWidth(), il.getHeight()))
		var bob = (sin((LOV.timer_getTime() * 2)) * 4)
		if L.t(owned):
			LG.setColor(1, 1, 1, appear)
		else:
			LG.setColor(0.34, 0.34, 0.42, appear)
		LG.draw(il, 360, ((DP.get("y") + 40) + bob), 0, (s * (0.9 + (0.1 * appear))), (s * (0.9 + (0.1 * appear))), L.div(il.getWidth(), 2), il.getHeight())
	LG.setColor(1, 1, 1)
	if (not L.t(frame((art.get("panel") if L.t(art) else art), DP.get("x"), DP.get("y"), DP.get("w"), DP.get("h"), 0.22, 56))):
		App.UI_drawPanel(DP.get("x"), DP.get("y"), DP.get("w"), DP.get("h"), 20, {1: 0.25, 2: 0.16, 3: 0.08, 4: 0.97}, {1: 0.95, 2: 0.78, 3: 0.28, 4: 1}, 3)
	drawUnitCard(Account, id, (DP.get("x") + 34), (DP.get("y") + 40), 176, 246, true)
	var nx = (DP.get("x") + 232)
	var ny = (DP.get("y") + 40)
	var nw = (DP.get("w") - 266)
	LG.setColor(0.1, 0.12, 0.3, 0.95)
	LG.rectangle("fill", nx, ny, nw, 60, 14)
	LG.setColor(0.99, 0.82, 0.35)
	LG.setLineWidth(3)
	LG.rectangle("line", nx, ny, nw, 60, 14)
	LG.setLineWidth(1)
	var fh = LG.getFont().getHeight()
	shadowText(unitName(id), nx, ((ny + 30) - L.div((fh * 1.5), 2)), nw, "center", 1.5, {1: 1, 2: 0.95, 3: 0.75})
	LG.setColor(0.09, 0.1, 0.18, 0.75)
	LG.rectangle("fill", nx, (ny + 72), nw, 174, 12)
	LG.setColor(1, 1, 1)
	LG.printf((u.get("desc") if L.t(u.get("desc")) else ""), (nx + 14), (ny + 84), L.div((nw - 28), 1.05), "left", 0, 1.05, 1.05)
	if L.t(u.get("hero")):
		var syn = hasSynergy(Account, id)
		var pct = L.floor_(((HeroRoster.SYNERGY_ATK * 100) + 0.5))
		var stxt = (("영웅 연계 적용 중: 공격 +" + L.tostring(pct) + "%") if L.t(syn) else ("영웅 연계: " + L.tostring(heroShort(u.get("hero"))) + " 출전 시 공격 +" + L.tostring(pct) + "%"))
		shadowText(stxt, (nx + 14), (ny + 168), (nw - 28), "left", 0.85, ({1: 0.45, 2: 1, 3: 0.5} if L.t(syn) else {1: 1, 2: 0.82, 3: 0.4}))
	var tx = (nx + 14)
	var TAGC = {"공중": {1: 0.62, 2: 0.4, 3: 0.95}, "지상": {1: 0.25, 2: 0.68, 3: 0.3}, "근접": {1: 0.85, 2: 0.45, 3: 0.25}, "원거리": {1: 0.25, 2: 0.62, 3: 0.9}, "광역": {1: 0.9, 2: 0.55, 3: 0.15}, "치유": {1: 0.3, 2: 0.78, 3: 0.55}, "공성": {1: 0.65, 2: 0.48, 3: 0.3}, "대공": {1: 0.35, 2: 0.55, 3: 0.95}}
	var __it15 = (u.get("tags") if L.t(u.get("tags")) else {})
	for _u in L.ipairs(__it15):
		var tg = __it15[_u]
		var tw = (30 + LG.getFont().getWidth(tg))
		chip(tx, (ny + 200), tw, 34, tg, (TAGC.get(L.k(tg)) if L.t(TAGC.get(L.k(tg))) else {1: 0.5, 2: 0.5, 3: 0.6}))
		tx = ((tx + tw) + 10)
	var s_2 = unitStats(Account, id)
	var cells = {1: {"ic": "atk", "label": "공격", "v": s_2.get("atk"), "n": s_2.get("nAtk")}, 2: {"ic": "hp", "label": "HP", "v": s_2.get("hp"), "n": s_2.get("nHp")}, 3: {"ic": "def", "label": "방어", "v": s_2.get("def"), "n": s_2.get("nDef")}, 4: {"ic": "time", "label": "생산 시간", "v": (L.format("%.1f초", [s_2.get("iv")]) if L.t(s_2.get("iv")) else "1회"), "n": null}}
	var sy = (DP.get("y") + 300)
	LG.setColor(0.09, 0.1, 0.18, 0.7)
	LG.rectangle("fill", (DP.get("x") + 28), sy, (DP.get("w") - 56), 196, 14)
	for i in L.ipairs(cells):
		var c = cells[i]
		var cx = ((DP.get("x") + 40) + (L.mod((i - 1), 2) * 292))
		var cy = ((sy + 12) + (L.floor_(L.div((i - 1), 2)) * 92))
		LG.setColor(0.16, 0.16, 0.25)
		LG.rectangle("fill", cx, cy, 280, 80, 12)
		LG.setColor(0.28, 0.56, 0.95)
		LG.rectangle("fill", (cx + 4), (cy + 4), 72, 72, 10)
		var im = (art.get(L.k(c.get("ic"))) if L.t(art) else art)
		if L.t(im):
			LG.setColor(1, 1, 1)
			LG.draw(im, (cx + 8), (cy + 8), 0, L.div(64, im.getWidth()), L.div(64, im.getHeight()))
		shadowText(c.get("label"), (cx + 88), (cy + 10), 180, "left", 1.1, {1: 1, 2: 0.92, 3: 0.7})
		shadowText(L.tostring(c.get("v")), (cx + 88), (cy + 42), 100, "left", 1.25)
		if ((L.t(c.get("n")) and (c.get("n") > 0)) and L.t(owned)):
			shadowText(("+" + L.tostring(c.get("n"))), (((cx + 88) + (LG.getFont().getWidth(L.tostring(c.get("v"))) * 1.25)) + 10), (cy + 42), 100, "left", 1.25, {1: 0.45, 2: 1, 3: 0.5})
	var ky = (sy + 206)
	var perks = HeroInv.perksFor(id)
	shadowText(("스킬 " + L.tostring(L.length(perks)) + "개  (최대 Lv." + L.tostring(HeroInv.MAX_UNIT_LEVEL) + ")"), (DP.get("x") + 30), ky, DP.get("w"), "left", 1.15, {1: 1, 2: 0.9, 3: 0.55})
	var nextPk = null
	for _u_2 in L.ipairs(perks):
		var pk = perks[_u_2]
		if ((p.get("level") < pk.get("lv")) and (not L.t(nextPk))):
			nextPk = pk
	if L.t(nextPk):
		shadowText(("다음 Lv." + L.tostring(nextPk.get("lv")) + " " + L.tostring(nextPk.get("name")) + ": " + L.tostring(nextPk.get("desc"))), (DP.get("x") + 30), (ky + 30), (DP.get("w") - 60), "left", 0.82, {1: 0.6, 2: 1, 3: 0.65})
	else:
		shadowText("모든 스킬을 열었어요!", (DP.get("x") + 30), (ky + 30), (DP.get("w") - 60), "left", 0.85, {1: 1, 2: 0.85, 3: 0.4})
	perkRects = {}
	for i2 in L.ipairs(perks):
		var pk_2 = perks[i2]
		var col = L.mod((i2 - 1), 2)
		var row = L.floor_(L.div((i2 - 1), 2))
		var rx = ((DP.get("x") + 28) + (col * 298))
		var ry = ((ky + 58) + (row * 35))
		var on = (owned if (p.get("level") >= pk_2.get("lv")) else (p.get("level") >= pk_2.get("lv")))
		LG.setColor((0.2 if L.t(on) else 0.12), (0.17 if L.t(on) else 0.1), (0.3 if L.t(on) else 0.16), 0.95)
		LG.rectangle("fill", rx, ry, 290, 31, 8)
		if L.t(on):
			LG.setColor(0.99, 0.82, 0.35, 0.9)
		else:
			LG.setColor(0.37, 0.37, 0.47, 0.6)
		LG.rectangle("line", rx, ry, 290, 31, 8)
		LG.setColor((1 if L.t(on) else 0.35), (0.82 if L.t(on) else 0.33), (0.3 if L.t(on) else 0.4))
		LG.rectangle("fill", (rx + 3), (ry + 3), 56, 25, 6)
		shadowText(("Lv." + L.tostring(pk_2.get("lv"))), (rx + 3), ((ry + 15) - L.div((fh * 0.8), 2)), 56, "center", 0.8, ({1: 0.25, 2: 0.12, 3: 0.02} if L.t(on) else {1: 0.8, 2: 0.8, 3: 0.85}))
		shadowText(pk_2.get("name"), (rx + 66), ((ry + 15) - L.div((fh * 0.88), 2)), 220, "left", 0.88, ({1: 1, 2: 1, 3: 1} if L.t(on) else {1: 0.55, 2: 0.55, 3: 0.62}))
		L.tinsert(perkRects, {"x": rx, "y": ry, "w": 290, "h": 31, "pk": pk_2})
	if L.t(owned):
		if L.t(deployed):
			goldButton(r.get("b1").get("x"), r.get("b1").get("y"), r.get("b1").get("w"), r.get("b1").get("h"), ("덱 " + L.tostring(CardDeck.slotOf(Account, id)) + "번"), "gray", false, 1.2)
		else:
			goldButton(r.get("b1").get("x"), r.get("b1").get("y"), r.get("b1").get("w"), r.get("b1").get("h"), ("덱에 넣기\n(" + L.tostring(selSlot) + "번 칸)"), "blue", true, 1.0)
		var canUp = ((p.get("cards") >= needC) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= needG))
		if (p.get("level") >= HeroInv.MAX_UNIT_LEVEL):
			goldButton(r.get("b2").get("x"), r.get("b2").get("y"), r.get("b2").get("w"), r.get("b2").get("h"), "최대 레벨", "gray", false, 1.15)
		else:
			goldButton(r.get("b2").get("x"), r.get("b2").get("y"), r.get("b2").get("w"), r.get("b2").get("h"), (L.tostring(shortNum(needG)) + "G\n업그레이드"), "green", canUp, 1.15)
		if (L.length(r.get("promos")) > 0):
			goldButton(r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h"), "전직", "purple", true, 1.3)
	elif L.t(u.get("hero")):
		shadowText(("[" + L.tostring(heroFull(u.get("hero"))) + "] 영웅을 해금하면 함께 합류합니다"), DP.get("x"), (r.get("b2").get("y") + 20), DP.get("w"), "center", 1.1, {1: 1, 2: 0.85, 3: 0.5})
	elif L.t(u.get("lvl")):
		shadowText(("플레이어 Lv." + L.tostring(u.get("lvl")) + "에 해금됩니다 (지금 Lv." + L.tostring((Account.get("level") if L.t(Account.get("level")) else 1)) + ")"), DP.get("x"), (r.get("b2").get("y") + 20), DP.get("w"), "center", 1.2, {1: 1, 2: 0.85, 3: 0.5})
	elif L.t(u.get("from")):
		var ps = promoteState(Account, id)
		goldButton((r.get("b2").get("x") - 100), r.get("b2").get("y"), (r.get("b2").get("w") + 200), r.get("b2").get("h"), ("전직하기" + L.tostring((("  " + L.tostring(shortNum(ps.get("gold"))) + "G") if (ps.get("gold") > 0) else "")) + "\n" + L.tostring(unitName(u.get("from"))) + " Lv." + L.tostring(ps.get("lv")) + " 필요 (지금 Lv." + L.tostring(ps.get("baseLv")) + ")"), "purple", ps.get("ok"), 0.95)
	else:
		shadowText((L.tostring((u.get("need") if L.t(u.get("need")) else 0)) + "승을 달성하면 해금됩니다"), DP.get("x"), (r.get("b2").get("y") + 20), DP.get("w"), "center", 1.2, {1: 1, 2: 0.85, 3: 0.5})
	var c_2 = r.get("close")
	LG.setColor(0.3, 0.13, 0.11)
	LG.circle("fill", (c_2.get("x") + L.div(c_2.get("w"), 2)), ((c_2.get("y") + L.div(c_2.get("h"), 2)) + 3), L.div(c_2.get("w"), 2))
	LG.setColor(0.9, 0.28, 0.24)
	LG.circle("fill", (c_2.get("x") + L.div(c_2.get("w"), 2)), (c_2.get("y") + L.div(c_2.get("h"), 2)), (L.div(c_2.get("w"), 2) - 3))
	LG.setColor(1, 1, 1)
	LG.setLineWidth(7)
	LG.line((c_2.get("x") + 22), (c_2.get("y") + 22), ((c_2.get("x") + c_2.get("w")) - 22), ((c_2.get("y") + c_2.get("h")) - 22))
	LG.line(((c_2.get("x") + c_2.get("w")) - 22), (c_2.get("y") + 22), (c_2.get("x") + 22), ((c_2.get("y") + c_2.get("h")) - 22))
	LG.setLineWidth(1)

func openDetail(id = null, _x1 = null, _x2 = null, _x3 = null):
	var bu = UNIT_BY_ID.get(L.k(id))
	if (L.t(bu) and (bu.get("kind") == "building")):
		LobbyUI.toast((L.tostring(bu.get("name")) + " (비용 " + L.tostring(costOf(id)) + "): " + L.tostring(bu.get("desc"))))
		SFX.play("click")
		return
	detail = id
	detailT = 0
	SFX.play("click")

func detailClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var id = detail
	var __m = detailRects(Account, id)
	var r = __m[0] if __m.size() > 0 else null
	var u = __m[1] if __m.size() > 1 else null
	if (L.t(inside(x, y, r.get("close").get("x"), r.get("close").get("y"), r.get("close").get("w"), r.get("close").get("h"))) or (not L.t(inside(x, y, DP.get("x"), (DP.get("y") - 380), DP.get("w"), (DP.get("h") + 380))))):
		detail = null
		SFX.play("click")
		return
	var owned = isOwned(Account, id)
	var __it16 = (perkRects if L.t(perkRects) else {})
	for _u in L.ipairs(__it16):
		var pr = __it16[_u]
		if L.t(inside(x, y, pr.get("x"), pr.get("y"), pr.get("w"), pr.get("h"))):
			LobbyUI.toast(("Lv." + L.tostring(pr.get("pk").get("lv")) + " " + L.tostring(pr.get("pk").get("name")) + ": " + L.tostring(pr.get("pk").get("desc"))))
			SFX.play("click")
			return
	if L.t(owned):
		if L.t(inside(x, y, r.get("b1").get("x"), r.get("b1").get("y"), r.get("b1").get("w"), r.get("b1").get("h"))):
			if (not L.t(CardDeck.slotOf(Account, id))):
				var old = Account.get("cardDeck").get(L.k(selSlot))
				CardDeck.put(Account, selSlot, id)
				CardDeck.syncLines(Account, UNIT_BY_ID)
				LobbyUI.toast((L.tostring(selSlot) + "번 칸: " + L.tostring(unitName(id)) + L.tostring(((" (" + L.tostring(unitName(old)) + " 대신)") if (L.t(old) and (old != "")) else ""))))
				SFX.play("click")
				SaveSystem.save(Account)
		elif L.t(inside(x, y, r.get("b2").get("x"), r.get("b2").get("y"), r.get("b2").get("w"), r.get("b2").get("h"))):
			var ok = HeroInv.levelUpUnit(Account, id)
			LobbyUI.toast(HeroInv.toastMsg)
			if L.t(ok):
				SFX.play("coin")
				SaveSystem.save(Account)
		elif ((L.length(r.get("promos")) > 0) and L.t(inside(x, y, r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h")))):
			var nextId = r.get("promos").get(1)
			var __it17 = r.get("promos")
			for _u_2 in L.ipairs(__it17):
				var pid = __it17[_u_2]
				if (not L.t(isOwned(Account, pid))):
					nextId = pid
					break
			openDetail(nextId)
	elif (L.t(u.get("from")) and (not L.t(u.get("lvl")))):
		if L.t(inside(x, y, (r.get("b2").get("x") - 100), r.get("b2").get("y"), (r.get("b2").get("w") + 200), r.get("b2").get("h"))):
			promote(Account, id)

func draw_(Account = null, PortraitW = null, PortraitH = null, _x1 = null, _x2 = null, _x3 = null):
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LG.clear(0.14, 0.11, 0.2)
	for i in range(0, int(15) + 1):
		LG.setColor((0.16 + (i * 0.003)), (0.13 + (i * 0.003)), (0.24 + (i * 0.002)), 1)
		LG.rectangle("fill", 0, (i * 80), 720, 81)
	LG.setColor(1, 1, 1, 0.035)
	for i_2 in L.irange((-6), 18, 1):
		LG.polygon("fill", (i_2 * 90), 0, ((i_2 * 90) + 40), 0, ((i_2 * 90) - 600), 1280, ((i_2 * 90) - 640), 1280)
	LG.setScissor(0, (TOP * sy), LG.getWidth(), ((BOTTOM - TOP) * sy))
	var oy = (TOP - scroll)
	var contentH = null
	if (tab == "collection"):
		contentH = drawCollectionTab(Account, oy)
	else:
		contentH = drawDeckTab(Account, oy)
	LG.setScissor()
	maxScroll = L.lmax(0, (contentH - (BOTTOM - TOP)))
	LG.setColor(0.11, 0.11, 0.19, 0.96)
	LG.rectangle("fill", 0, 96, 720, (TOP - 96))
	LG.setColor(0.99, 0.81, 0.34, 0.5)
	LG.rectangle("fill", 0, (TOP - 4), 720, 4)
	drawTopBar(Account)
	var tabs = {1: {"id": "deck", "label": "덱"}, 2: {"id": "collection", "label": "컬렉션"}}
	for i_3 in L.ipairs(tabs):
		var tb = tabs[i_3]
		var tx = (80 + ((i_3 - 1) * 290))
		var on = (tab == tb.get("id"))
		goldButton(tx, 104, 270, 62, tb.get("label"), ("gold" if L.t(on) else "blue"), true, 1.4)
		if (not L.t(on)):
			LG.setColor(0, 0, 0, 0.25)
			LG.rectangle("fill", tx, 104, 270, 62, 14)
	if (maxScroll > 0):
		var trackH = ((BOTTOM - TOP) - 20)
		var thumb = L.lmax(60, L.div((trackH * (BOTTOM - TOP)), ((BOTTOM - TOP) + maxScroll)))
		var ty = ((TOP + 10) + L.div(((trackH - thumb) * scroll), maxScroll))
		LG.setColor(1, 1, 1, 0.25)
		LG.rectangle("fill", 710, ty, 6, thumb, 3)
	LobbyUI.drawNav("army", {"army": countUpgradable(Account)})
	drawPicker(Account)
	drawMenu(Account)
	if L.t(detail):
		drawDetail(Account)
	LobbyUI.drawToast(720, 1280)
	LG.pop()

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(detail):
		detailT = (detailT + dt)
	if ((pressY >= 0) and L.t(LOV.mouse_isDown(1))):
		var my = (LOV.mouse_getY() * L.div(1280, L.lmax(1, LG.getHeight())))
		var d = (pressY - my)
		if (abs(d) > 12):
			dragged = true
		if L.t(dragged):
			scroll = L.lmax(0, L.lmin(maxScroll, (pressScroll + d)))

func wheel(dy = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(detail) or L.t(picker)):
		return
	scroll = L.lmax(0, L.lmin(maxScroll, (scroll - (dy * 80))))

func mousepressed(x = null, y = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(detail):
		detailClick(Account, x, y)
		return null
	if L.t(picker):
		pickerClick(Account, x, y)
		return null
	if L.t(menu):
		menuClick(Account, x, y)
		return null
	if (y >= LobbyUI.NAV_HIT):
		var nav = LobbyUI.navClick(x, y)
		if (L.t(nav) and (nav != "army")):
			open = false
			return nav
		if (nav == "army"):
			open = false
		return null
	var __it18 = {1: "deck", 2: "collection"}
	for i in L.ipairs(__it18):
		var id = __it18[i]
		if L.t(inside(x, y, (80 + ((i - 1) * 290)), 104, 270, 62)):
			useId = null
			tab = id
			scroll = 0
			SFX.play("click")
			return null
	if ((y >= TOP) and (y <= BOTTOM)):
		var __a19 = x
		var __a20 = y
		var __a21 = scroll
		var __a22 = false
		pressX = __a19
		pressY = __a20
		pressScroll = __a21
		dragged = __a22
	return null

func tapUnits(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var items = layoutUnits()[0]
	for _u in L.ipairs(items):
		var it = items[_u]
		if ((it.get("kind") == "bld") and L.t(inside(x, y, it.get("btn").get("x"), it.get("btn").get("y"), it.get("btn").get("w"), it.get("btn").get("h")))):
			var b = it.get("b")
			var st = Account.get("buildings").get(L.k(b.get("id")))
			var __m = buildingCost(st.get("level"))
			var c = __m[0] if __m.size() > 0 else null
			var g = __m[1] if __m.size() > 1 else null
			if (st.get("cards") < c):
				LobbyUI.toast((L.tostring(b.get("name")) + " 카드가 부족합니다 (" + L.tostring(st.get("cards")) + "/" + L.tostring(c) + ")"))
			elif ((Account.get("gold") if L.t(Account.get("gold")) else 0) < g):
				LobbyUI.toast(("골드가 부족합니다 (필요 " + L.tostring(g) + "G)"))
			else:
				st["cards"] = (st.get("cards") - c)
				Account["gold"] = (Account.get("gold") - g)
				st["level"] = (st.get("level") + 1)
				LobbyUI.toast((L.tostring(b.get("name")) + " Lv." + L.tostring(st.get("level")) + " 업그레이드!"))
				SFX.play("coin")
				SaveSystem.save(Account)
			return
		elif ((it.get("kind") == "unit") and L.t(inside(x, y, it.get("x"), it.get("y"), it.get("w"), it.get("h")))):
			openDetail(it.get("id"))
			return

func tapSkills(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(3) + 1):
		var __m = deckRect(i)
		var dx = __m[0] if __m.size() > 0 else null
		var dy = __m[1] if __m.size() > 1 else null
		var dw = __m[2] if __m.size() > 2 else null
		var dh = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, dx, dy, dw, dh)):
			selSlot = i
			SFX.play("click")
			return
	var __m_2 = skillLists(Account)
	var own = __m_2[0] if __m_2.size() > 0 else null
	var lock = __m_2[1] if __m_2.size() > 1 else null
	var top = ((62 + 300) + 80)
	for i_2 in L.ipairs(own):
		var s = own[i_2]
		var __m_3 = cardRect(i_2, top)
		var cx = __m_3[0] if __m_3.size() > 0 else null
		var cy = __m_3[1] if __m_3.size() > 1 else null
		var cw = __m_3[2] if __m_3.size() > 2 else null
		var ch = __m_3[3] if __m_3.size() > 3 else null
		if L.t(inside(x, y, cx, cy, cw, ch)):
			Account.get("skillDeck")[L.k(selSlot)] = s.get("id")
			LobbyUI.toast((L.tostring(selSlot) + "번 칸: " + L.tostring(s.get("name"))))
			SFX.play("click")
			SaveSystem.save(Account)
			return
	var top2 = ((top + (L.lmax(1, L.ceil_(L.div(L.length(own), 3))) * 316)) + 80)
	for i_3 in L.ipairs(lock):
		var s_2 = lock[i_3]
		var __m_4 = cardRect(i_3, top2)
		var cx_2 = __m_4[0] if __m_4.size() > 0 else null
		var cy_2 = __m_4[1] if __m_4.size() > 1 else null
		var cw_2 = __m_4[2] if __m_4.size() > 2 else null
		var ch_2 = __m_4[3] if __m_4.size() > 3 else null
		if L.t(inside(x, y, cx_2, cy_2, cw_2, ch_2)):
			LobbyUI.toast((L.tostring(s_2.get("name")) + ": " + L.tostring(s_2.get("need")) + "승을 달성하면 해금"))
			return

func mousereleased(x = null, y = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (pressY < 0):
		return
	var wasDrag = dragged
	pressY = (-1)
	dragged = false
	if (((L.t(wasDrag) or L.t(detail)) or L.t(picker)) or L.t(menu)):
		return
	var cy = ((y - TOP) + scroll)
	if (tab == "collection"):
		tapCollection(Account, x, cy)
	else:
		tapDeck(Account, x, cy)

