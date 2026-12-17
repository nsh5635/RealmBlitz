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
var ks
var SCROLL_ROW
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
var TABS
var deckMenu
var SHOW_NAME
var TAB_Y
var TAB_H
var TAB_W
var TAB_GAP
var RC_W
var RC_H
var RC_CELL
var RC_COLS
var COL_X
var GRADE_COL
var INK
var PAPER
var CARD_ASPECT
var curlBg
var CT_BAR
var CT_DECK
var CT_COL
var MENU_BTN
var ELF_CARDS
var DECK_MENU
var MENU_W
var MENU_BH
var PK
var PICK_S
var MAGIC_W
var MAGIC_H
var MAGIC_CELL
var magicNext
var TW_W
var TW_H
var TW_BLD_TOP
var EV_TOP
var EV_H
var BG_W
var BG_H
var DP
var PROD_IV
var art
var _q


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	TEST_OPEN = true
	open = false
	tab = "cards"
	picker = false
	menu = null
	useId = null
	scroll = 0
	maxScroll = 0
	ks = KineticScroll.new()
	SCROLL_ROW = 330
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
	TOP = 196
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
	TABS = {1: {"id": "cards", "name": "카드 컬렉션", "icon": "nav2_army"}, 2: {"id": "magic", "name": "마법 스킬", "icon": "col_magic"}, 3: {"id": "emote", "name": "이모티콘", "icon": "col_emote"}, 4: {"id": "tower", "name": "타워 컬렉션", "icon": "col_tower"}}
	deckMenu = false
	SHOW_NAME = true
	TAB_Y = 110
	TAB_H = 76
	TAB_W = 128
	TAB_GAP = 9
	RC_W = 208
	RC_H = 290
	RC_CELL = 350
	RC_COLS = 3
	COL_X = {1: 24, 2: 256, 3: 488}
	GRADE_COL = {1: {1: 0.8, 2: 0.52, 3: 0.28}, 2: {1: 0.8, 2: 0.84, 3: 0.9}, 3: {1: 1.0, 2: 0.8, 3: 0.3}, 4: {1: 0.72, 2: 0.47, 3: 0.96}}
	INK = {1: 0.23, 2: 0.14, 3: 0.09}
	PAPER = {1: 0.98, 2: 0.89, 3: 0.71}
	CARD_ASPECT = L.div(RC_H, RC_W)
	curlBg = null
	CT_BAR = 84
	CT_DECK = 176
	CT_COL = ((CT_DECK + (3 * RC_CELL)) + 10)
	MENU_BTN = {"x": 20, "y": CT_BAR, "w": 72, "h": 64}
	ELF_CARDS = {1: {"id": "elf_sword", "name": "엘프 검사", "kind": "검사"}, 2: {"id": "elf_guard", "name": "엘프 수호자", "kind": "방패병"}, 3: {"id": "elf_spear", "name": "엘프 창병", "kind": "창병"}, 4: {"id": "elf_archer", "name": "엘프 궁수", "kind": "궁병"}, 5: {"id": "elf_druid", "name": "드루이드", "kind": "치유사"}, 6: {"id": "elf_assassin", "name": "엘프 암살자", "kind": "암살자"}, 7: {"id": "elf_rider", "name": "사슴 기수", "kind": "기병"}, 8: {"id": "elf_ent", "name": "엔트", "kind": "거목"}}
	DECK_MENU = {1: {"id": "add", "label": "덱 추가", "kind": "green"}, 2: {"id": "del", "label": "삭제", "kind": "red", "gapAfter": true}, 3: {"id": "auto", "label": "자동 채우기", "kind": "green"}, 4: {"id": "copy", "label": "복사", "kind": "blue"}, 5: {"id": "paste", "label": "붙여넣기", "kind": "gray", "gapAfter": true}, 6: {"id": "link", "label": "링크", "kind": "blue"}}
	MENU_W = 176
	MENU_BH = 62
	PK = {"x": 24, "y": 150, "w": 672, "h": 1000}
	PICK_S = 0.68
	MAGIC_W = 208
	MAGIC_H = 214
	MAGIC_CELL = 270
	magicNext = 1
	TW_W = 320
	TW_H = 250
	TW_BLD_TOP = ((96 + (2 * (TW_H + 30))) + 110)
	EV_TOP = 96
	EV_H = 470
	BG_W = 320
	BG_H = 170
	DP = {"x": 36, "y": 396, "w": 648, "h": 846}
	PROD_IV = {"Knight": 3.0, "Swordsman": 3.0, "Berserker": 3.0, "Lancer": 3.2, "Horseman": 4.0, "Archer": 3.0, "Mage": 3.0, "Special1": 4.2, "Special2": 4.8, "Griffin": 3.6, "SkyKnight": 4.4}
	var __it22 = HeroRoster.EXCLUSIVE
	for _u_7 in L.ipairs(__it22):
		var e_2 = __it22[_u_7]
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

func buildingCost(lv = null, _x1 = null, _x2 = null, _x3 = null):
	return [(2 + (lv * 2)), (150 + (lv * 100))]

func buildingMult(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	if ((id == "castle") or (id == "defense_tower")):
		var m = BuildingUp.mult(BuildingUp.level(Account, id))
		return [m, m]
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
	tab = "cards"
	deckMenu = false
	scroll = 0
	KineticScroll.reset(ks)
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
	var th = TeamArt.cardArtImage(id, CardGrade.of(Account, id))
	if L.t(dim):
		LG.setColor(0.31, 0.32, 0.39)
	else:
		LG.setColor(1, 1, 1)
	if L.t(th):
		var k = L.lmin(L.div(w, th.getWidth()), L.div(h, th.getHeight()))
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

func unitsOf(bid = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	for _u in L.ipairs(UNITS):
		var u = UNITS[_u]
		if (u.get("bld") == bid):
			L.tinsert(list, u)
	return list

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
	LobbyHud.clothPanel(x, y, w, h)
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

func sectionTitle(txt = null, y = null, sub = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(UISkin.ready_):
		LG.setColor(1, 1, 1)
		UISkin.ribbon(20, (y - 8), 240, 54, 3)
	shadowText(txt, 20, (y + 4), 240, "center", 1.3)
	if L.t(sub):
		shadowText(sub, 280, (y + 10), 420, "left", 0.95, {1: 0.85, 2: 0.88, 3: 0.95})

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

func colTabRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var n = L.length(TABS)
	var x0 = L.div((720 - ((n * TAB_W) + ((n - 1) * TAB_GAP))), 2)
	return [(x0 + ((i - 1) * (TAB_W + TAB_GAP))), TAB_Y, TAB_W, TAB_H]

func cardGrade(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var g = (CardGrade.of(Account, id) if L.t(CardGrade.of(Account, id)) else 1)
	if (g < 1):
		g = 1
	if (g > 4):
		g = 4
	return g

func manaGem(cx = null, cy = null, n = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(INK.get(1), INK.get(2), INK.get(3))
	LG.polygon("fill", cx, (cy - 24), (cx + 21), cy, cx, (cy + 24), (cx - 21), cy)
	LG.setColor(0.62, 0.3, 0.9)
	LG.polygon("fill", cx, (cy - 19), (cx + 16), cy, cx, (cy + 19), (cx - 16), cy)
	LG.setColor(0.8, 0.58, 1.0)
	LG.polygon("fill", cx, (cy - 19), (cx + 16), cy, cx, (cy - 2), (cx - 16), cy)
	LG.setColor(1, 1, 1, 0.6)
	LG.polygon("fill", (cx - 4), (cy - 14), (cx + 1), (cy - 9), (cx - 7), (cy - 4))
	LobbyHud.text(L.tostring(n), (cx - 20), (cy - 12), 40, "center", 1.0)

func drawSeal(x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	var cx = (x + L.div(w, 2))
	var cy = (y + L.div(h, 2))
	for side in L.irange((-1), 1, 2):
		var x1 = (x + 10)
		var y1 = ((y + L.div(h, 2)) - ((side * h) * 0.34))
		var x2 = ((x + w) - 10)
		var y2 = ((y + L.div(h, 2)) + ((side * h) * 0.34))
		LG.setLineWidth(9)
		LG.setColor(INK.get(1), INK.get(2), INK.get(3))
		LG.line(x1, y1, x2, y2)
		LG.setLineWidth(5)
		LG.setColor(0.62, 0.62, 0.68)
		LG.line(x1, y1, x2, y2)
		LG.setLineWidth(1)
		for k in range(1, int(6) + 1):
			var t = L.div(k, 7)
			LG.setColor(0.78, 0.78, 0.84)
			LG.circle("fill", (x1 + ((x2 - x1) * t)), (y1 + ((y2 - y1) * t)), 4)
	LG.setColor(INK.get(1), INK.get(2), INK.get(3))
	LG.circle("fill", cx, cy, 34)
	LG.setColor(0.7, 0.15, 0.12)
	LG.circle("fill", cx, cy, 30)
	LG.setColor(0.55, 0.1, 0.08)
	LG.circle("fill", cx, cy, 23)
	LG.setColor(0.86, 0.3, 0.24)
	LG.circle("fill", (cx - 10), (cy - 12), 6)
	LG.setLineWidth(4)
	LG.setColor(1.0, 0.8, 0.3)
	var sh = {}
	for k_2 in range(0, int(8) + 1):
		var t_2 = (PI + L.div((PI * k_2), 8))
		L.tinsert(sh, (cx + (cos(t_2) * 8)))
		L.tinsert(sh, ((cy - 3) + (sin(t_2) * 8)))
	LG.line(sh)
	LG.setLineWidth(1)
	LG.rectangle("fill", (cx - 11), (cy - 3), 22, 16, 3, 3)
	LG.setColor(INK.get(1), INK.get(2), INK.get(3))
	LG.circle("fill", cx, (cy + 4), 2.5)

func paperGrain(x = null, y = null, w = null, h = null, seed_ = null, _x1 = null, _x2 = null, _x3 = null):
	for k in range(1, int(7) + 1):
		var px = (x + (L.div(L.mod(((seed_ * 37) + (k * 53)), 100), 100) * w))
		var py = (y + (L.div(L.mod(((seed_ * 71) + (k * 29)), 100), 100) * h))
		LG.setColor(0.55, 0.4, 0.2, 0.07)
		LG.ellipse("fill", px, py, (10 + (L.mod(k, 3) * 6)), (5 + (L.mod(k, 2) * 4)))
	LG.setColor(0.45, 0.32, 0.16, 0.1)
	for k_2 in range(1, int(4) + 1):
		var ly = (y + L.div((h * k_2), 5))
		LG.rectangle("fill", (x + 4), ly, (w - 8), 1)

func gradeStars(x = null, y = null, g = null, n = null, _x1 = null, _x2 = null, _x3 = null):
	for k in range(1, int(n) + 1):
		var cx = (x + ((k - 1) * 15))
		var pts = {}
		for j in range(0, int(9) + 1):
			var a = (L.div((-PI), 2) + L.div((j * PI), 5))
			var r = 6.5
			if (L.mod(j, 2) == 1):
				r = 2.8
			L.tinsert(pts, (cx + (cos(a) * r)))
			L.tinsert(pts, (y + (sin(a) * r)))
		if (k <= g):
			LG.setColor(0.9, 0.62, 0.12)
		else:
			LG.setColor(0.62, 0.52, 0.4, 0.6)
		LG.polygon("fill", pts)

func drawRealCard(Account = null, id = null, x = null, y = null, mode = null, lifted = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(lifted):
		y = (y - 10)
	var g = cardGrade(Account, id)
	var cat = UnitCatalog.get_(id)
	var bu = UNIT_BY_ID.get(L.k(id))
	var spec = (HeroRoster.HEROES.get("human").get("units").get(L.k(id)) if L.t(HeroRoster.HEROES.get("human").get("units").get(L.k(id))) else {})
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress").get(L.k(id))) else {"level": 1})
	var c = {"name": "", "level": (p.get("level") if L.t(p.get("level")) else 1), "grade": g, "cost": costOf(id), "typeLine": "유닛", "desc": "", "race": "human", "atk": L.floor_((spec.get("atk") if L.t(spec.get("atk")) else 0)), "hp": L.floor_((spec.get("hp") if L.t(spec.get("hp")) else 0)), "gradeFrame": true, "curl": true, "oldPaper": true, "bg": curlBg}
	if L.t(SHOW_NAME):
		c["name"] = unitName(id)
	c["oneUse"] = BattleDeck.isOneUse(id)
	if L.t(cat):
		c["typeLine"] = ("유닛 · " + L.tostring((cat.get("kind") if L.t(cat.get("kind")) else "")))
		c["race"] = (cat.get("race") if L.t(cat.get("race")) else "human")
	if (L.t(bu) and L.t(bu.get("desc"))):
		c["desc"] = bu.get("desc")
	if (mode == "sealed"):
		c["dim"] = true
		c["desc"] = "아직 발견하지 못한 카드"
		c["flavor"] = null
	var s = L.div(RC_W, CardFace.W)
	LG.push()
	LG.translate(x, y)
	LG.scale(s, s)
	var __lf8 = func(ax = null, ay = null, aw = null, ah = null, _x1 = null, _x2 = null, _x3 = null):
		var path = TeamArt.cardArtPath(id, g)
		var im = null
		if L.t(path):
			im = LobbyHud.img(path)
		if L.t(im):
			if (mode == "sealed"):
				LG.setColor(0.13, 0.11, 0.16)
			else:
				LG.setColor(1, 1, 1)
			LG.draw(im, ax, ay, 0, L.div(aw, im.getWidth()), L.div(ah, im.getHeight()))
	CardFace.draw_(c, __lf8)
	LG.pop()
	if (mode == "sealed"):
		drawSeal((x + (16 * s)), (y + (48 * s)), ((CardFace.W - 32) * s), (128 * s))
		return
	if L.t(lifted):
		LG.setLineWidth(4)
		LG.setColor(1, 0.84, 0.37)
		LG.rectangle("line", (x - 4), (y - 4), (RC_W + 8), (RC_H + 8), 14, 14)
		LG.setLineWidth(1)

func drawDeckCard(Account = null, id = null, x = null, y = null, w = null, bg = null, _x1 = null, _x2 = null, _x3 = null):
	curlBg = bg
	var k = L.div(w, RC_W)
	LG.push()
	LG.translate(x, y)
	LG.scale(k, k)
	drawRealCard(Account, id, 0, 0, "deck", false)
	LG.pop()
	curlBg = null

func drawCardProgress(Account = null, id = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = cardState(Account, id)
	var owned = __m[0] if __m.size() > 0 else null
	var deployed = __m[1] if __m.size() > 1 else null
	var p = __m[2] if __m.size() > 2 else null
	var needC = __m[3] if __m.size() > 3 else null
	var needG = __m[4] if __m.size() > 4 else null
	var ready = __m[5] if __m.size() > 5 else null
	var c = {1: 0.3, 2: 0.62, 3: 1.0}
	if L.t(ready):
		c = {1: 0.35, 2: 0.95, 3: 0.4}
	bar((x + 30), y, (RC_W - 32), 26, L.div(p.get("cards"), L.lmax(1, needC)), c)
	upArrow((x + 2), (y - 4), 30, ready)
	var fh = LG.getFont().getHeight()
	shadowText((L.tostring(p.get("cards")) + "/" + L.tostring(needC)), (x + 30), (((y + 13) - L.div((fh * 0.9), 2)) - 1), (RC_W - 32), "center", 0.9)

func drawEmptyCard(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.3)
	LG.rectangle("fill", x, y, RC_W, RC_H, 14, 14)
	LG.setLineWidth(3)
	LG.setColor(1, 0.85, 0.6, 0.45)
	LG.rectangle("line", (x + 4), (y + 4), (RC_W - 8), (RC_H - 8), 12, 12)
	LG.setLineWidth(1)
	shadowText("+", x, ((y + L.div(RC_H, 2)) - 34), RC_W, "center", 2.6, {1: 1, 2: 0.9, 3: 0.7})

func subTitle(txt = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(1, 0.84, 0.37, 0.7)
	LG.rectangle("fill", 30, (y + 13), 220, 3)
	LG.rectangle("fill", 470, (y + 13), 220, 3)
	LobbyHud.text(txt, 250, y, 220, "center", 1.05, {1: 1, 2: 0.88, 3: 0.5})

func deckCardPos(i = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((i - 1), RC_COLS)
	var r = L.floor_(L.div((i - 1), RC_COLS))
	return [COL_X.get(L.k((c + 1))), (CT_DECK + (r * RC_CELL))]

func slotTabRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [(104 + ((i - 1) * 84)), CT_BAR, 76, 64]

func collectionItems(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var owned = {}
	var sealed = {}
	var __it9 = CardDeck.collectionOrder(ALL_CARDS)
	for _u in L.ipairs(__it9):
		var id = __it9[_u]
		if L.t(isOwned(Account, id)):
			if (not L.t(CardDeck.slotOf(Account, id))):
				L.tinsert(owned, id)
		else:
			L.tinsert(sealed, id)
	var items = {}
	var y = (CT_COL + 100)
	var ownY = y
	y = (y + 44)
	for k in L.ipairs(owned):
		var id_2 = owned[k]
		var c = L.mod((k - 1), RC_COLS)
		var r = L.floor_(L.div((k - 1), RC_COLS))
		L.tinsert(items, {"id": id_2, "x": COL_X.get(L.k((c + 1))), "y": (y + (r * RC_CELL)), "mode": "owned"})
	y = (y + (L.lmax(1, L.ceil_(L.div(L.length(owned), RC_COLS))) * RC_CELL))
	var sealY = y
	y = (y + 44)
	for k_2 in L.ipairs(sealed):
		var id_3 = sealed[k_2]
		var c_2 = L.mod((k_2 - 1), RC_COLS)
		var r_2 = L.floor_(L.div((k_2 - 1), RC_COLS))
		L.tinsert(items, {"id": id_3, "x": COL_X.get(L.k((c_2 + 1))), "y": (y + (r_2 * (RC_H + 34))), "mode": "sealed"})
	y = (y + (L.ceil_(L.div(L.length(sealed), RC_COLS)) * (RC_H + 34)))
	var elfY = y
	y = (y + 44)
	for k_3 in L.ipairs(ELF_CARDS):
		var e = ELF_CARDS[k_3]
		var c_3 = L.mod((k_3 - 1), RC_COLS)
		var r_3 = L.floor_(L.div((k_3 - 1), RC_COLS))
		L.tinsert(items, {"id": e.get("id"), "x": COL_X.get(L.k((c_3 + 1))), "y": (y + (r_3 * (RC_H + 34))), "mode": "elf", "elf": e})
	y = (y + (L.ceil_(L.div(L.length(ELF_CARDS), RC_COLS)) * (RC_H + 34)))
	return [items, ownY, sealY, L.length(owned), (y + 30), elfY]

func drawElfCard(e = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var g = (L.mod(L.floor_(L.div(LOV.timer_getTime(), 1.4)), 4) + 1)
	var c = {"name": e.get("name"), "level": 1, "grade": g, "cost": 0, "typeLine": ("엘프 · " + L.tostring(e.get("kind"))), "desc": "전투 그림을 만드는 중이에요.", "race": "elf", "atk": 0, "hp": 0, "noStats": true, "gradeFrame": true, "curl": true, "oldPaper": true, "bg": curlBg}
	var s = L.div(RC_W, CardFace.W)
	LG.push()
	LG.translate(x, y)
	LG.scale(s, s)
	var __lf10 = func(ax = null, ay = null, aw = null, ah = null, _x1 = null, _x2 = null, _x3 = null):
		var im = TeamArt.cardArtImage(e.get("id"), g)
		if L.t(im):
			LG.setColor(1, 1, 1)
			var kk = L.lmin(L.div(aw, im.getWidth()), L.div(ah, im.getHeight()))
			LG.draw(im, (ax + L.div(aw, 2)), (ay + ah), 0, kk, kk, L.div(im.getWidth(), 2), im.getHeight())
	CardFace.draw_(c, __lf10)
	LG.pop()
	LobbyHud.box(((x + L.div(RC_W, 2)) - 60), (y - 10), 120, 30, 15, {1: 0.2, 2: 0.55, 3: 0.3}, INK, 2)
	LobbyHud.text("준비 중", ((x + L.div(RC_W, 2)) - 60), (y - 6), 120, "center", 0.8)

func drawCardsTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	CardDeck.initSlots(Account)
	LobbyHud.ribbon("카드 컬렉션", 360, (oy + 10), 330)
	LobbyHud.tab(MENU_BTN.get("x"), (MENU_BTN.get("y") + oy), MENU_BTN.get("w"), MENU_BTN.get("h"), deckMenu)
	LG.setColor(PAPER.get(1), PAPER.get(2), PAPER.get(3))
	for k in range(0, int(2) + 1):
		LG.rectangle("fill", (MENU_BTN.get("x") + 18), (((MENU_BTN.get("y") + oy) + 17) + (k * 12)), 36, 6, 3, 3)
	for i in range(1, int(L.length(Account.get("decks"))) + 1):
		var __m = slotTabRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		var on = (i == Account.get("deckIndex"))
		LobbyHud.tab(x, (y + oy), w, h, on)
		var c = PAPER
		var ty = ((y + oy) + 12)
		if L.t(on):
			c = {1: 1, 2: 0.84, 3: 0.37}
			ty = (ty - 4)
		LobbyHud.text(L.tostring(i), x, ty, w, "center", 1.5, c)
	var avg = CardDeck.avgCost(Account, costOf)
	LobbyHud.box(476, ((CT_BAR + oy) + 6), 224, 54, 27, {1: 0.08, 2: 0.11, 3: 0.21}, INK, 4)
	manaGem(506, ((CT_BAR + oy) + 33), "")
	LobbyHud.text(L.format("평균 %.1f", [avg]), 528, ((CT_BAR + oy) + 18), 164, "center", 1.05, {1: 0.85, 2: 0.65, 3: 1})
	for i_2 in range(1, int(CardDeck.SIZE) + 1):
		var __m_2 = deckCardPos(i_2)
		var x_2 = __m_2[0] if __m_2.size() > 0 else null
		var y_2 = __m_2[1] if __m_2.size() > 1 else null
		y_2 = (y_2 + oy)
		var id = Account.get("cardDeck").get(i_2)
		if L.t(useId):
			y_2 = (y_2 + (sin(((LOV.timer_getTime() * 14) + i_2)) * 3))
		if (L.t(id) and (id != "")):
			var lifted = ((menu != null) and (menu.get("slot") == i_2))
			drawRealCard(Account, id, x_2, y_2, "deck", lifted)
			drawCardProgress(Account, id, x_2, ((y_2 + RC_H) + 14))
		else:
			drawEmptyCard(x_2, y_2)
	var __m_3 = collectionItems(Account)
	var items = __m_3[0] if __m_3.size() > 0 else null
	var ownY = __m_3[1] if __m_3.size() > 1 else null
	var sealY = __m_3[2] if __m_3.size() > 2 else null
	var nOwn = __m_3[3] if __m_3.size() > 3 else null
	var total = __m_3[4] if __m_3.size() > 4 else null
	var elfY = __m_3[5] if __m_3.size() > 5 else null
	var own = 0
	var all = L.length(ALL_CARDS)
	for _u in L.ipairs(ALL_CARDS):
		var u = ALL_CARDS[_u]
		if L.t(isOwned(Account, u.get("id"))):
			own = (own + 1)
	LobbyHud.ribbon("내 카드 컬렉션", 360, (CT_COL + oy), 360)
	LobbyHud.text(("모은 카드 " + L.tostring(own) + " / " + L.tostring(all)), 0, ((CT_COL + oy) + 62), 720, "center", 0.95, PAPER)
	subTitle("해금된 카드", (ownY + oy))
	if (nOwn == 0):
		LobbyHud.text("덱에 넣지 않은 카드가 없어요", 0, ((ownY + oy) + 110), 720, "center", 0.95, PAPER)
	subTitle("미발견 카드", (sealY + oy))
	subTitle("엘프 (전투 그림 준비 중)", (elfY + oy))
	for _u_2 in L.ipairs(items):
		var it = items[_u_2]
		var y_3 = (it.get("y") + oy)
		if (((y_3 + RC_CELL) > (TOP - 40)) and (y_3 < (BOTTOM + 40))):
			var lifted_2 = (((menu != null) and (menu.get("slot") == null)) and (menu.get("id") == it.get("id")))
			if (it.get("mode") == "elf"):
				drawElfCard(it.get("elf"), it.get("x"), y_3)
			else:
				drawRealCard(Account, it.get("id"), it.get("x"), y_3, it.get("mode"), lifted_2)
			if (it.get("mode") == "owned"):
				drawCardProgress(Account, it.get("id"), it.get("x"), ((y_3 + RC_H) + 14))
	return total

func deckMenuRects(_x1 = null, _x2 = null, _x3 = null):
	var x = 20
	var y = L.lmax((TOP + 6), (((TOP + CT_BAR) - scroll) + 70))
	var rects = {}
	var by = (y + 16)
	for i in L.ipairs(DECK_MENU):
		var it = DECK_MENU[i]
		rects[i] = {"x": (x + 16), "y": by, "w": 248, "h": 58}
		by = (by + 68)
		if L.t(it.get("gapAfter")):
			by = (by + 14)
	return [{"x": x, "y": y, "w": 280, "h": ((by - y) + 6)}, rects]

func drawDeckMenu(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(deckMenu)):
		return
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", 0, TOP, 720, (BOTTOM - TOP))
	var __m = deckMenuRects()
	var panel = __m[0] if __m.size() > 0 else null
	var rects = __m[1] if __m.size() > 1 else null
	LobbyHud.box(panel.get("x"), panel.get("y"), panel.get("w"), panel.get("h"), 20, PAPER, INK, 5)
	for i in L.ipairs(DECK_MENU):
		var it = DECK_MENU[i]
		var r = rects.get(i)
		goldButton(r.get("x"), r.get("y"), r.get("w"), r.get("h"), it.get("label"), it.get("kind"), true, 1.15)
		if L.t(it.get("gapAfter")):
			LG.setColor(0.6, 0.45, 0.3, 0.6)
			LG.rectangle("fill", (r.get("x") + 20), ((r.get("y") + r.get("h")) + 9), (r.get("w") - 40), 3)

func afterDeckChange(Account = null, _x1 = null, _x2 = null, _x3 = null):
	CardDeck.syncLines(Account, UNIT_BY_ID)
	SaveSystem.save(Account)

func deckMenuClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = deckMenuRects()
	var panel = __m[0] if __m.size() > 0 else null
	var rects = __m[1] if __m.size() > 1 else null
	deckMenu = false
	var act = null
	for i in L.ipairs(DECK_MENU):
		var it = DECK_MENU[i]
		var r = rects.get(i)
		if L.t(inside(x, y, r.get("x"), r.get("y"), r.get("w"), r.get("h"))):
			act = it.get("id")
	if (not L.t(act)):
		return
	SFX.play("click")
	if (act == "add"):
		var n = CardDeck.addSlot(Account)
		if L.t(n):
			LobbyUI.toast((L.tostring(n) + "번 덱을 만들었어요 (지금 덱을 본떠 시작)"))
		else:
			LobbyUI.toast(("덱은 " + L.tostring(CardDeck.MAX_DECKS) + "개까지 만들 수 있어요"))
	elif (act == "del"):
		if L.t(CardDeck.deleteSlot(Account)):
			LobbyUI.toast("덱을 지웠어요")
		else:
			LobbyUI.toast("마지막 덱은 지울 수 없어요")
	elif (act == "auto"):
		var __lf11 = func(id = null, _x1 = null, _x2 = null, _x3 = null):
			return isOwned(Account, id)
		var n_2 = CardDeck.autoFill(Account, __lf11, CardDeck.collectionOrder(ALL_CARDS))
		if (n_2 > 0):
			LobbyUI.toast(("빈 칸 " + L.tostring(n_2) + "개를 채웠어요"))
		else:
			LobbyUI.toast("채울 빈 칸이 없어요")
	elif (act == "copy"):
		CardDeck.copyDeck(Account)
		LobbyUI.toast("덱을 복사했어요")
	elif (act == "paste"):
		var __lf12 = func(id = null, _x1 = null, _x2 = null, _x3 = null):
			return isOwned(Account, id)
		if L.t(CardDeck.pasteDeck(Account, __lf12)):
			LobbyUI.toast("복사한 덱을 붙여넣었어요")
		else:
			LobbyUI.toast("먼저 덱을 복사하세요")
	elif (act == "link"):
		var code = CardDeck.linkCode(Account)
		LOV.system_setClipboardText(code)
		LobbyUI.toast("덱 코드를 복사했어요")
	afterDeckChange(Account)

func menuRects(_x1 = null, _x2 = null, _x3 = null):
	var m = menu
	var x = L.lmax(8, L.lmin(((720 - MENU_W) - 8), m.get("x")))
	var y = m.get("y")
	if (((y + (MENU_BH * 2)) + 26) > BOTTOM):
		y = ((BOTTOM - (MENU_BH * 2)) - 26)
	if (y < (TOP + 4)):
		y = (TOP + 4)
	return [{"x": x, "y": y, "w": MENU_W, "h": ((MENU_BH * 2) + 26)}, {"x": (x + 10), "y": (y + 8), "w": (MENU_W - 20), "h": MENU_BH}, {"x": (x + 10), "y": ((y + 16) + MENU_BH), "w": (MENU_W - 20), "h": MENU_BH}]

func drawMenu(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var m = menu
	if (not L.t(m)):
		return
	var __m = menuRects()
	var panel = __m[0] if __m.size() > 0 else null
	var b1 = __m[1] if __m.size() > 1 else null
	var b2 = __m[2] if __m.size() > 2 else null
	LG.setColor(0, 0, 0, 0.25)
	LG.rectangle("fill", 0, TOP, 720, (BOTTOM - TOP))
	LobbyHud.box(panel.get("x"), panel.get("y"), panel.get("w"), panel.get("h"), 16, PAPER, INK, 4)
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
			afterDeckChange(Account)
			LobbyUI.toast((L.tostring(unitName(m.get("id"))) + " 카드를 덱에서 뺐어요 (빈 칸을 눌러 채우기)"))
		else:
			useId = m.get("id")
			scroll = 0
			KineticScroll.reset(ks)
			LobbyUI.toast("바꿀 덱 카드를 누르세요")
		SFX.play("click")

func pickerList(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	var __it13 = CardDeck.collectionOrder(ALL_CARDS)
	for _u in L.ipairs(__it13):
		var id = __it13[_u]
		if (L.t(isOwned(Account, id)) and (not L.t(CardDeck.slotOf(Account, id)))):
			L.tinsert(list, id)
	return list

func pickerRect(k = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((k - 1), 4)
	var r = L.floor_(L.div((k - 1), 4))
	return [((PK.get("x") + 22) + (c * 160)), ((PK.get("y") + 110) + (r * 212)), (RC_W * PICK_S), (RC_H * PICK_S)]

func drawPicker(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(picker)):
		return
	LG.setColor(0.05, 0.03, 0.01, 0.75)
	LG.rectangle("fill", 0, 0, 720, 1280)
	LobbyHud.box(PK.get("x"), PK.get("y"), PK.get("w"), PK.get("h"), 26, {1: 0.2, 2: 0.32, 3: 0.56}, INK, 6)
	LobbyHud.ribbon((L.tostring(picker) + "번 칸에 넣을 카드"), (PK.get("x") + L.div(PK.get("w"), 2)), (PK.get("y") + 24), 420, 1.1)
	var list = pickerList(Account)
	for k in L.ipairs(list):
		var id = list[k]
		if (k > 16):
			break
		var __m = pickerRect(k)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		LG.push()
		LG.translate(x, y)
		LG.scale(PICK_S, PICK_S)
		drawRealCard(Account, id, 0, 0, "owned", false)
		LG.pop()
	if (L.length(list) == 0):
		LobbyHud.text("덱에 넣을 수 있는 다른 카드가 없어요", PK.get("x"), (PK.get("y") + 300), PK.get("w"), "center", 1.1, {1: 1, 2: 0.85, 3: 0.5})
	goldButton(((PK.get("x") + L.div(PK.get("w"), 2)) - 110), ((PK.get("y") + PK.get("h")) - 90), 220, 66, "닫기", "gray", true, 1.2)

func pickerClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(inside(x, y, ((PK.get("x") + L.div(PK.get("w"), 2)) - 110), ((PK.get("y") + PK.get("h")) - 90), 220, 66)) or (not L.t(inside(x, y, PK.get("x"), PK.get("y"), PK.get("w"), PK.get("h"))))):
		picker = false
		SFX.play("click")
		return
	var __it14 = pickerList(Account)
	for k in L.ipairs(__it14):
		var id = __it14[k]
		if (k > 16):
			break
		var __m = pickerRect(k)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, cx, cy, cw, ch)):
			CardDeck.put(Account, picker, id)
			afterDeckChange(Account)
			LobbyUI.toast((L.tostring(picker) + "번 칸: " + L.tostring(unitName(id))))
			picker = false
			SFX.play("click")
			return

func tapCards(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	CardDeck.initSlots(Account)
	if L.t(inside(x, y, MENU_BTN.get("x"), MENU_BTN.get("y"), MENU_BTN.get("w"), MENU_BTN.get("h"))):
		deckMenu = true
		SFX.play("click")
		return
	for i in range(1, int(L.length(Account.get("decks"))) + 1):
		var __m = slotTabRect(i)
		var sx = __m[0] if __m.size() > 0 else null
		var sy = __m[1] if __m.size() > 1 else null
		var sw = __m[2] if __m.size() > 2 else null
		var sh = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, sx, sy, sw, sh)):
			if (i != Account.get("deckIndex")):
				CardDeck.selectSlot(Account, i)
				afterDeckChange(Account)
				LobbyUI.toast((L.tostring(i) + "번 덱으로 바꿨어요 (전투에 이 덱이 나가요)"))
			SFX.play("click")
			return
	for i_2 in range(1, int(CardDeck.SIZE) + 1):
		var __m_2 = deckCardPos(i_2)
		var dx = __m_2[0] if __m_2.size() > 0 else null
		var dy = __m_2[1] if __m_2.size() > 1 else null
		if L.t(inside(x, y, dx, dy, RC_W, RC_H)):
			var id = Account.get("cardDeck").get(i_2)
			if L.t(useId):
				var nid = useId
				useId = null
				CardDeck.put(Account, i_2, nid)
				afterDeckChange(Account)
				LobbyUI.toast((L.tostring(i_2) + "번 칸: " + L.tostring(unitName(nid))))
			elif (L.t(id) and (id != "")):
				menu = {"id": id, "slot": i_2, "x": (dx - 12), "y": ((((dy + RC_H) - scroll) + TOP) - 70)}
			else:
				picker = i_2
			SFX.play("click")
			return
	if L.t(useId):
		useId = null
		LobbyUI.toast("교체를 취소했어요")
		return
	var items = collectionItems(Account)[0]
	for _u in L.ipairs(items):
		var it = items[_u]
		if L.t(inside(x, y, it.get("x"), it.get("y"), RC_W, RC_H)):
			if (it.get("mode") == "owned"):
				menu = {"id": it.get("id"), "slot": null, "x": (it.get("x") - 12), "y": ((((it.get("y") + RC_H) - scroll) + TOP) - 70)}
			elif (it.get("mode") == "elf"):
				LobbyUI.toast((L.tostring(it.get("elf").get("name")) + ": 엘프 종족은 전투 그림을 만드는 중이에요 (4단계 진화 카드 완성)"))
			else:
				LobbyUI.toast("아직 발견하지 못한 카드예요 · 보상 상자와 상점에서 얻을 수 있어요")
			SFX.play("click")
			return

func magicList(_x1 = null, _x2 = null, _x3 = null):
	var list = {}
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		if (s.get("id") != "king"):
			L.tinsert(list, s)
	return list

func magicPos(k = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((k - 1), 3)
	var r = L.floor_(L.div((k - 1), 3))
	return [(24 + (c * 232)), (96 + (r * MAGIC_CELL))]

func magicUnlocked(Account = null, s = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(TEST_OPEN):
		return true
	return (wins(Account) >= (s.get("need") if L.t(s.get("need")) else 0))

func drawMagicTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyHud.ribbon("마법 카드 (1회용)", 360, (oy + 10), 360)
	BattleDeck.ensure(Account)
	var __it15 = BattleDeck.SKILL_ORDER
	for k in L.ipairs(__it15):
		var key = __it15[k]
		var sd = BattleDeck.SKILLS.get(L.k(key))
		var __m = magicPos(k)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		y = (y + oy)
		var slot = null
		for i in range(1, int(BattleDeck.SKILL_SLOTS) + 1):
			if (Account.get("skillCards").get(i) == key):
				slot = i
		var fc = {1: 0.72, 2: 0.47, 3: 0.96}
		if L.t(slot):
			fc = {1: 1.0, 2: 0.84, 3: 0.43}
		LG.setColor(0, 0, 0, 0.35)
		LG.ellipse("fill", (x + L.div(MAGIC_W, 2)), ((y + MAGIC_H) + 12), (MAGIC_W * 0.45), 9)
		LG.setColor((fc.get(1) * 0.45), (fc.get(2) * 0.45), (fc.get(3) * 0.45))
		LG.rectangle("fill", x, (y + 7), MAGIC_W, MAGIC_H, 14, 14)
		LobbyHud.box(x, y, MAGIC_W, MAGIC_H, 14, fc, INK, 4)
		var ax = (x + 9)
		var ay = (y + 9)
		var aw = (MAGIC_W - 18)
		var ah = (MAGIC_H - 60)
		var im = TeamArt.cardArtImage(BattleDeck.skillId(key), 1)
		if L.t(im):
			LG.setColor(1, 1, 1)
			var kk = L.lmin(L.div(aw, im.getWidth()), L.div(ah, im.getHeight()))
			LG.draw(im, (ax + L.div(aw, 2)), (ay + L.div(ah, 2)), 0, kk, kk, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
		LG.setColor(0.45, 0.25, 0.85)
		LG.circle("fill", (ax + 18), (ay + 18), 16)
		LobbyHud.text(L.tostring(sd.get("cost")), (ax + 2), (ay + 6), 32, "center", 0.9)
		LobbyHud.text(sd.get("name"), x, ((y + MAGIC_H) - 44), MAGIC_W, "center", 0.95, PAPER)
		if L.t(slot):
			LobbyHud.text(("덱 " + L.tostring(slot) + "번"), x, ((y + MAGIC_H) + 18), MAGIC_W, "center", 0.8, {1: 1, 2: 0.88, 3: 0.5})
		else:
			LobbyHud.text("눌러서 덱에 넣기", x, ((y + MAGIC_H) + 18), MAGIC_W, "center", 0.72, {1: 0.85, 2: 0.85, 3: 0.95})
	return ((96 + (L.ceil_(L.div(L.length(BattleDeck.SKILL_ORDER), 3)) * MAGIC_CELL)) + 40)

func tapMagic(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	BattleDeck.ensure(Account)
	var __it16 = BattleDeck.SKILL_ORDER
	for k in L.ipairs(__it16):
		var key = __it16[k]
		var __m = magicPos(k)
		var mx = __m[0] if __m.size() > 0 else null
		var my = __m[1] if __m.size() > 1 else null
		if L.t(inside(x, y, mx, my, MAGIC_W, MAGIC_H)):
			var sd = BattleDeck.SKILLS.get(L.k(key))
			var slot = null
			for i in range(1, int(BattleDeck.SKILL_SLOTS) + 1):
				if (Account.get("skillCards").get(i) == key):
					slot = i
			if L.t(slot):
				LobbyUI.toast((L.tostring(sd.get("name")) + " (덱 " + L.tostring(slot) + "번): " + L.tostring(sd.get("desc"))))
			else:
				var i_2 = magicNext
				BattleDeck.putSkill(Account, i_2, key)
				magicNext = (L.mod(i_2, BattleDeck.SKILL_SLOTS) + 1)
				LobbyUI.toast(("마법 " + L.tostring(i_2) + "번 칸: " + L.tostring(sd.get("name")) + " — " + L.tostring(sd.get("desc"))))
				SaveSystem.save(Account)
			SFX.play("click")
			return

func drawEmoteTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyHud.ribbon("이모티콘", 360, (oy + 10), 280)
	LobbyHud.box(40, (oy + 96), 640, 120, 22, PAPER, INK, 4)
	LobbyHud.text("곧 열려요", 40, (oy + 116), 640, "center", 1.4, {1: 0.2, 2: 0.32, 3: 0.56}, false)
	LobbyHud.text("전투 중에 쓸 이모티콘을 모을 수 있어요", 40, (oy + 166), 640, "center", 0.95, {1: 0.54, 2: 0.35, 3: 0.17}, false)
	for k in range(1, int(8) + 1):
		var c = L.mod((k - 1), 4)
		var r = L.floor_(L.div((k - 1), 4))
		var cx = (104 + (c * 170))
		var cy = ((oy + 330) + (r * 190))
		LG.setColor(0, 0, 0, 0.3)
		LG.circle("fill", cx, (cy + 8), 66)
		LG.setColor(INK.get(1), INK.get(2), INK.get(3))
		LG.circle("fill", cx, cy, 66)
		LG.setColor(0.36, 0.3, 0.3)
		LG.circle("fill", cx, cy, 60)
		LG.polygon("fill", (cx - 30), (cy + 40), (cx - 46), (cy + 76), (cx - 4), (cy + 54))
		drawSeal((cx - 60), (cy - 60), 120, 120)
	return 760

func towerPos(k = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((k - 1), 2)
	var r = L.floor_(L.div((k - 1), 2))
	return [(26 + (c * 348)), (96 + (r * (TW_H + 30)))]

func towerBuildingItems(top = null, _x1 = null, _x2 = null, _x3 = null):
	var items = {}
	var y = top
	var __it17 = {1: "castle", 2: "defense_tower"}
	for _u in L.ipairs(__it17):
		var bid = __it17[_u]
		for _u_2 in L.ipairs(BUILDINGS):
			var b = BUILDINGS[_u_2]
			if (b.get("id") == bid):
				L.tinsert(items, {"kind": "bld", "b": b, "x": 16, "y": y, "w": 688, "h": 168, "btn": {"x": 476, "y": (y + 82), "w": 208, "h": 70}})
				y = (y + 194)
	return [items, y]

func evoRect(k = null, _x1 = null, _x2 = null, _x3 = null):
	var y = (EV_TOP + ((k - 1) * (EV_H + 24)))
	return {"x": 16, "y": y, "w": 688, "h": EV_H, "btn": {"x": 400, "y": ((y + EV_H) - 96), "w": 280, "h": 76}}

func drawTowerTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyHud.ribbon("건물 진화", 360, (oy + 10), 300)
	var __it18 = BuildingUp.IDS
	for k in L.ipairs(__it18):
		var id = __it18[k]
		var r = evoRect(k)
		var x = r.get("x")
		var y = (r.get("y") + oy)
		var w = r.get("w")
		var h = r.get("h")
		var info = BuildingUp.INFO.get(L.k(id))
		var lv = BuildingUp.level(Account, id)
		LG.setColor(0, 0, 0, 0.4)
		LG.rectangle("fill", (x + 3), (y + 8), w, h, 18)
		LG.setColor(1, 1, 1)
		LobbyHud.clothPanel(x, y, w, h)
		var im = LobbyHud.img(BuildingUp.art(id, lv))
		if L.t(im):
			LG.setColor(1, 1, 1, 0.25)
			LG.circle("fill", (x + 170), (y + 200), 140)
			LG.setColor(1, 1, 1)
			var kk = L.lmin(L.div(300, im.getWidth()), L.div(300, im.getHeight()))
			LG.draw(im, (x + 170), (y + 352), 0, kk, kk, L.div(im.getWidth(), 2), im.getHeight())
		shadowText((L.tostring(info.get("name")) + "  " + L.tostring(lv) + "단계"), (x + 340), (y + 26), 330, "left", 1.5, {1: 1, 2: 0.95, 3: 0.8})
		shadowText(info.get("stageNames").get(L.k(lv)), (x + 340), (y + 74), 330, "left", 1.1, {1: 1, 2: 0.84, 3: 0.43})
		shadowText(("지금: " + L.tostring(info.get("perks").get(L.k(lv)))), (x + 340), (y + 118), 330, "left", 0.9, {1: 0.9, 2: 0.92, 3: 1})
		if (lv < BuildingUp.MAX):
			shadowText(("다음: " + L.tostring(info.get("perks").get(L.k((lv + 1))))), (x + 340), (y + 152), 330, "left", 0.9, {1: 0.55, 2: 1, 3: 0.55})
		for st in range(1, int(BuildingUp.MAX) + 1):
			var tx = ((x + 340) + ((st - 1) * 84))
			var ty = (y + 196)
			if (st == lv):
				LobbyHud.box((tx - 4), (ty - 4), 80, 108, 12, {1: 1.0, 2: 0.84, 3: 0.43}, INK, 3)
			else:
				LobbyHud.box(tx, ty, 72, 100, 10, {1: 0.16, 2: 0.22, 3: 0.42}, INK, 2)
			var ti = LobbyHud.img(BuildingUp.art(id, st))
			if L.t(ti):
				var tk = L.lmin(L.div(64, ti.getWidth()), L.div(88, ti.getHeight()))
				if (st <= lv):
					LG.setColor(1, 1, 1)
				else:
					LG.setColor(0.15, 0.15, 0.25, 0.9)
				LG.draw(ti, (tx + 36), (ty + 96), 0, tk, tk, L.div(ti.getWidth(), 2), ti.getHeight())
		var cost = BuildingUp.need(Account, id)
		if L.t(cost):
			var can = ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= cost)
			goldButton(r.get("btn").get("x"), (r.get("btn").get("y") + oy), r.get("btn").get("w"), r.get("btn").get("h"), ("진화!  " + L.tostring(shortNum(cost)) + "G"), "gold", can, 1.15)
		else:
			goldButton(r.get("btn").get("x"), (r.get("btn").get("y") + oy), r.get("btn").get("w"), r.get("btn").get("h"), "최고 단계", "gray", false, 1.15)
	return ((EV_TOP + (L.length(BuildingUp.IDS) * (EV_H + 24))) + 30)

func tapTower(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __it19 = BuildingUp.IDS
	for k in L.ipairs(__it19):
		var id = __it19[k]
		var r = evoRect(k)
		if L.t(inside(x, y, r.get("btn").get("x"), r.get("btn").get("y"), r.get("btn").get("w"), r.get("btn").get("h"))):
			var lv0 = BuildingUp.level(Account, id)
			var __m = BuildingUp.up(Account, id)
			var ok = __m[0] if __m.size() > 0 else null
			var why = __m[1] if __m.size() > 1 else null
			if L.t(ok):
				PromoFx.startBuilding(BuildingUp.art(id, lv0), BuildingUp.art(id, (lv0 + 1)), BuildingUp.INFO.get(L.k(id)).get("name"), (lv0 + 1), BuildingUp.INFO.get(L.k(id)).get("stageNames").get(L.k((lv0 + 1))))
				SaveSystem.save(Account)
			else:
				LobbyUI.toast((why if L.t(why) else "진화할 수 없어요"))
				SFX.play("click")
			return

func badgePos(k = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((k - 1), 2)
	var r = L.floor_(L.div((k - 1), 2))
	return [(26 + (c * 348)), (96 + (r * (BG_H + 24)))]

func drawBadgeTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyHud.ribbon("배지", 360, (oy + 10), 240)
	var cur = BadgeArt.current(Account)
	var __it20 = BadgeArt.LIST
	for k in L.ipairs(__it20):
		var b = __it20[k]
		var __m = badgePos(k)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		y = (y + oy)
		var on = (b.get("id") == cur)
		if L.t(on):
			LobbyHud.box((x - 4), (y - 4), (BG_W + 8), (BG_H + 8), 18, {1: 1, 2: 0.84, 3: 0.37}, INK, 4)
		else:
			LobbyHud.box(x, y, BG_W, BG_H, 16, {1: 0.93, 2: 0.82, 3: 0.62}, {1: 0.6, 2: 0.42, 3: 0.24}, 3)
		BadgeArt.draw_(b.get("id"), (x + 8), (y + 16), L.div(((BG_W - 16) * BadgeArt.BANNER_W), BadgeArt.SRC_W))
		var label = b.get("name")
		if L.t(on):
			label = (L.tostring(label) + " · 사용 중")
		LobbyHud.text(label, x, ((y + BG_H) - 38), BG_W, "center", 0.9, {1: 0.23, 2: 0.14, 3: 0.09}, false)
	return ((96 + (L.ceil_(L.div(L.length(BadgeArt.LIST), 2)) * (BG_H + 24))) + 30)

func tapBadge(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __it21 = BadgeArt.LIST
	for k in L.ipairs(__it21):
		var b = __it21[k]
		var __m = badgePos(k)
		var bx = __m[0] if __m.size() > 0 else null
		var by = __m[1] if __m.size() > 1 else null
		if L.t(inside(x, y, bx, by, BG_W, BG_H)):
			Account["badgeId"] = b.get("id")
			SaveSystem.save(Account)
			LobbyUI.toast(("배지를 '" + L.tostring(b.get("name")) + "'(으)로 바꿨어요"))
			SFX.play("click")
			return

func drawTabContent(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var t = tab
	if (t == "magic"):
		return drawMagicTab(Account, oy)
	if (t == "emote"):
		return drawEmoteTab(Account, oy)
	if (t == "tower"):
		return drawTowerTab(Account, oy)
	return drawCardsTab(Account, oy)

func tapTabContent(Account = null, x = null, cy = null, _x1 = null, _x2 = null, _x3 = null):
	var t = tab
	if (t == "magic"):
		tapMagic(Account, x, cy)
	elif (t == "tower"):
		tapTower(Account, x, cy)
	elif (t == "badge"):
		tapBadge(Account, x, cy)
	elif (t == "cards"):
		tapCards(Account, x, cy)

func drawColTabs(_x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(TABS):
		var tb = TABS[i]
		var __m = colTabRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		var on = (tab == tb.get("id"))
		LobbyHud.tab(x, y, w, h, on)
		var s = 58
		var cy = (y + L.div(h, 2))
		if L.t(on):
			s = 68
			cy = (cy - 4)
		LobbyHud.icon(tb.get("icon"), (x + L.div(w, 2)), cy, s)

func drawTopBar(Account = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyHud.drawTopBand(Account)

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

func drawGradeStrip(Account = null, id = null, appear = null, _x1 = null, _x2 = null, _x3 = null):
	var cur = CardGrade.of(Account, id)
	var tw = 104
	var th = 80
	var gap = 14
	var x0 = (360 - L.div(((tw * 4) + (gap * 3)), 2))
	var y0 = 72
	LG.setColor(0.06, 0.09, 0.22, (0.85 * appear))
	LG.rectangle("fill", (x0 - 14), (y0 - 40), (((tw * 4) + (gap * 3)) + 28), (th + 82), 18)
	LG.setColor(1.0, 0.84, 0.43, appear)
	LG.printf("전직 단계", x0, (y0 - 34), L.div(((tw * 4) + (gap * 3)), 0.9), "center", 0, 0.9, 0.9)
	for g in range(1, int(4) + 1):
		var x = (x0 + ((g - 1) * (tw + gap)))
		var gi = CardGrade.info(g)
		LG.setColor(gi.get("color").get(1), gi.get("color").get(2), gi.get("color").get(3), appear)
		LG.rectangle("fill", (x - 4), (y0 - 4), (tw + 8), (th + 8), 10)
		LG.setColor(0.95, 0.89, 0.76, appear)
		LG.rectangle("fill", x, y0, tw, th, 7)
		var im = TeamArt.cardArtImage(id, g)
		if L.t(im):
			if (g <= cur):
				LG.setColor(1, 1, 1, appear)
			elif (g == (cur + 1)):
				LG.setColor(0.18, 0.16, 0.26, (0.9 * appear))
			else:
				LG.setColor(0.1, 0.1, 0.16, (0.8 * appear))
			LG.draw(im, x, y0, 0, L.div(tw, im.getWidth()), L.div(th, im.getHeight()))
		if (g == cur):
			LG.setColor(1.0, 0.84, 0.43, appear)
			LG.setLineWidth(4)
			LG.rectangle("line", (x - 6), (y0 - 6), (tw + 12), (th + 12), 12)
			LG.setLineWidth(1)
		var label = gi.get("name")
		if (g > cur):
			label = ("Lv." + L.tostring(L.tostring((CardGrade.NEED_LEVEL.get((g - 1)) if L.t(CardGrade.NEED_LEVEL.get((g - 1))) else 0))) + " 전직")
		if (g == cur):
			label = (L.tostring(gi.get("name")) + " (지금)")
		LG.setColor(1, 1, 1, appear)
		LG.printf(label, (x - 10), ((y0 + th) + 10), L.div((tw + 20), 0.72), "center", 0, 0.72, 0.72)
	LG.setColor(1, 1, 1)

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
	var il = TeamArt.cardArtImage(id, CardGrade.of(Account, id))
	var glow = (0.5 + (0.5 * sin((LOV.timer_getTime() * 2))))
	LG.setColor(1.0, 0.84, 0.37, (0.18 + (0.08 * glow)))
	LG.circle("fill", 360, (DP.get("y") - 110), 150)
	if L.t(il):
		var bob = (sin((LOV.timer_getTime() * 2)) * 4)
		var aw = (260 * (0.9 + (0.1 * appear)))
		var ah = L.div((aw * il.getHeight()), il.getWidth())
		var ax = (360 - L.div(aw, 2))
		var ay = (((DP.get("y") - 18) - ah) + bob)
		var gc = CardGrade.info(CardGrade.of(Account, id)).get("color")
		LG.setColor(0, 0, 0, (0.35 * appear))
		LG.rectangle("fill", (ax - 8), (ay - 2), (aw + 16), (ah + 18), 16)
		LG.setColor(gc.get(1), gc.get(2), gc.get(3), appear)
		LG.rectangle("fill", (ax - 10), (ay - 10), (aw + 20), (ah + 20), 16)
		LG.setColor(0.99, 0.84, 0.4, appear)
		LG.setLineWidth(3)
		LG.rectangle("line", (ax - 10), (ay - 10), (aw + 20), (ah + 20), 16)
		LG.setLineWidth(1)
		var pa = LobbyHud.img("art/ui_kit/card/parch_art.png")
		if L.t(pa):
			LG.setColor(1, 1, 1, appear)
			LG.draw(pa, ax, ay, 0, L.div(aw, pa.getWidth()), L.div(ah, pa.getHeight()))
		else:
			LG.setColor(0.95, 0.89, 0.76, appear)
			LG.rectangle("fill", ax, ay, aw, ah)
		if L.t(owned):
			LG.setColor(1, 1, 1, appear)
		else:
			LG.setColor(0.34, 0.34, 0.42, appear)
		LG.draw(il, ax, ay, 0, L.div(aw, il.getWidth()), L.div(ah, il.getHeight()))
	drawGradeStrip(Account, id, appear)
	LG.setColor(1, 1, 1)
	LobbyHud.clothPanel(DP.get("x"), DP.get("y"), DP.get("w"), DP.get("h"), "hi")
	var dmode = "deck"
	if (not L.t(isOwned(Account, id))):
		dmode = "sealed"
	LG.push()
	LG.translate((DP.get("x") + 34), (DP.get("y") + 40))
	LG.scale(0.85, 0.85)
	drawRealCard(Account, id, 0, 0, dmode, false)
	LG.pop()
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
	var __it23 = (u.get("tags") if L.t(u.get("tags")) else {})
	for _u in L.ipairs(__it23):
		var tg = __it23[_u]
		var tw = (30 + LG.getFont().getWidth(tg))
		chip(tx, (ny + 200), tw, 34, tg, (TAGC.get(L.k(tg)) if L.t(TAGC.get(L.k(tg))) else {1: 0.5, 2: 0.5, 3: 0.6}))
		tx = ((tx + tw) + 10)
	var s = unitStats(Account, id)
	var cells = {1: {"ic": "atk", "label": "공격", "v": s.get("atk"), "n": s.get("nAtk")}, 2: {"ic": "hp", "label": "HP", "v": s.get("hp"), "n": s.get("nHp")}, 3: {"ic": "def", "label": "방어", "v": s.get("def"), "n": s.get("nDef")}, 4: {"ic": "time", "label": "생산 시간", "v": (L.format("%.1f초", [s.get("iv")]) if L.t(s.get("iv")) else "1회"), "n": null}}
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
		if L.t(UnitCatalog.get_(id)):
			var miss = CardGrade.missing(Account, id)
			if (miss == null):
				goldButton(r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h"), "전직!", "purple", true, 1.3)
			elif (CardGrade.need(Account, id) == null):
				goldButton(r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h"), "전설", "gray", false, 1.2)
			else:
				goldButton(r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h"), ("전직\n" + L.tostring(miss)), "gray", false, 0.72)
		elif (L.length(r.get("promos")) > 0):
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
	var __it24 = (perkRects if L.t(perkRects) else {})
	for _u in L.ipairs(__it24):
		var pr = __it24[_u]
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
		elif (L.t(UnitCatalog.get_(id)) and L.t(inside(x, y, r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h")))):
			var miss = CardGrade.missing(Account, id)
			if L.t(miss):
				LobbyUI.toast(("전직 조건: " + L.tostring(miss)))
				SFX.play("click")
			else:
				var g0 = CardGrade.of(Account, id)
				if L.t(CardGrade.promote(Account, id)):
					PromoFx.start(id, g0, (g0 + 1), unitName(id))
					SaveSystem.save(Account)
		elif ((L.length(r.get("promos")) > 0) and L.t(inside(x, y, r.get("b3").get("x"), r.get("b3").get("y"), r.get("b3").get("w"), r.get("b3").get("h")))):
			var nextId = r.get("promos").get(1)
			var __it25 = r.get("promos")
			for _u_2 in L.ipairs(__it25):
				var pid = __it25[_u_2]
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
	LobbyHud.drawScreenBg()
	LG.setScissor(0, (TOP * sy), LG.getWidth(), ((BOTTOM - TOP) * sy))
	var oy = (TOP - scroll)
	var contentH = null
	contentH = drawTabContent(Account, oy)
	LG.setScissor()
	maxScroll = L.lmax(0, (contentH - (BOTTOM - TOP)))
	ks["max"] = maxScroll
	LG.setColor(0.14, 0.25, 0.5, 0.97)
	LG.rectangle("fill", 0, 96, 720, (TOP - 96))
	LG.setColor(1.0, 0.84, 0.37, 0.5)
	LG.rectangle("fill", 0, (TOP - 4), 720, 4)
	drawTopBar(Account)
	drawColTabs()
	if (maxScroll > 0):
		var trackH = ((BOTTOM - TOP) - 20)
		var thumb = L.lmax(60, L.div((trackH * (BOTTOM - TOP)), ((BOTTOM - TOP) + maxScroll)))
		var sp = L.lmax(0, L.lmin(maxScroll, scroll))
		var ty = ((TOP + 10) + L.div(((trackH - thumb) * sp), maxScroll))
		LG.setColor(1, 1, 1, 0.25)
		LG.rectangle("fill", 710, ty, 6, thumb, 3)
	LobbyUI.drawNav("army", {"army": countUpgradable(Account)})
	drawPicker(Account)
	drawMenu(Account)
	drawDeckMenu()
	if L.t(detail):
		drawDetail(Account)
	PromoFx.draw_()
	LobbyUI.drawToast(720, 1280)
	LG.pop()

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	PromoFx.update_(dt)
	if L.t(detail):
		detailT = (detailT + dt)
	var ks_2 = ks
	if ((pressY >= 0) and L.t(LOV.mouse_isDown(1))):
		var my = (LOV.mouse_getY() * L.div(1280, L.lmax(1, LG.getHeight())))
		KineticScroll.move_(ks_2, my)
		if L.t(ks_2.get("dragged")):
			dragged = true
	var __m = KineticScroll.update_(ks_2, dt, SCROLL_ROW)
	var crossed = __m[0] if __m.size() > 0 else null
	var hitEdge = __m[1] if __m.size() > 1 else null
	if (crossed > 0):
		Haptics.play("scrollTick")
	if L.t(hitEdge):
		Haptics.play("scrollEdge")
	scroll = KineticScroll.offset(ks_2)

func wheel(dy = null, _x1 = null, _x2 = null, _x3 = null):
	if ((L.t(detail) or L.t(picker)) or L.t(deckMenu)):
		return
	KineticScroll.wheel(ks, dy)

func mousepressed(x = null, y = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(PromoFx.active()):
		PromoFx.tap()
		return null
	if L.t(detail):
		detailClick(Account, x, y)
		return null
	if L.t(picker):
		pickerClick(Account, x, y)
		return null
	if L.t(menu):
		menuClick(Account, x, y)
		return null
	if L.t(deckMenu):
		deckMenuClick(Account, x, y)
		return null
	if (y >= LobbyUI.NAV_HIT):
		var nav = LobbyUI.navClick(x, y)
		if (L.t(nav) and (nav != "army")):
			open = false
			return nav
		if (nav == "army"):
			open = false
		return null
	for i in L.ipairs(TABS):
		var tb = TABS[i]
		var __m = colTabRect(i)
		var tx = __m[0] if __m.size() > 0 else null
		var ty = __m[1] if __m.size() > 1 else null
		var tw = __m[2] if __m.size() > 2 else null
		var th = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, tx, (ty - 8), tw, (th + 8))):
			useId = null
			menu = null
			tab = tb.get("id")
			scroll = 0
			KineticScroll.reset(ks)
			SFX.play("click")
			return null
	if ((y >= TOP) and (y <= BOTTOM)):
		var __a26 = x
		var __a27 = y
		var __a28 = scroll
		var __a29 = false
		pressX = __a26
		pressY = __a27
		pressScroll = __a28
		dragged = __a29
		KineticScroll.press(ks, y)
	return null

func mousereleased(x = null, y = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (pressY < 0):
		return
	var wasDrag = KineticScroll.release(ks)
	if L.t(dragged):
		wasDrag = true
	pressY = (-1)
	dragged = false
	if ((((L.t(wasDrag) or L.t(detail)) or L.t(picker)) or L.t(menu)) or L.t(deckMenu)):
		return
	var cy = ((y - TOP) + scroll)
	tapTabContent(Account, x, cy)

