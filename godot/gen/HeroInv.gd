extends Node
## hero_inventory.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var open
var activeTab
var bagFilter
var bagPage
var selectedSlotKey
var selectedBagIndex
var toastMsg
var toastTimer
var toastColor
var lastOpenedRewards
var chestAnimTimer
var nextItemUid
var targetSlotKey
var migrateMsg
var petSel
var SLOT_DEFS
var SLOT_BY_KEY
var MAX_ITEM_LEVEL
var KIND_META
var BONUS_CAPS
var KIND_ORDER
var RARITY
var UNIT_DEFS
var EXTRA_UNITS
var UNIT_BY_ID
var PERKS
var statIc
var m_petImgs
var PET_CARD_Y
var PET_BTN1
var PET_BTN2
var CS
var CX
var CY
var _assets
var skillIcons


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	open = false
	activeTab = "hero"
	bagFilter = "all"
	bagPage = 1
	selectedSlotKey = null
	selectedBagIndex = null
	toastMsg = ""
	toastTimer = 0
	toastColor = {1: 0.78, 2: 1.0, 3: 0.84}
	lastOpenedRewards = null
	chestAnimTimer = 0
	nextItemUid = 100
	targetSlotKey = null
	migrateMsg = null
	petSel = null
	SLOT_DEFS = {1: {"key": "talisman1", "label": "부적 1", "short": "부적 1", "kind": "talisman", "group": "talisman", "x": 16, "y": 672, "w": 222, "h": 112}, 2: {"key": "talisman2", "label": "부적 2", "short": "부적 2", "kind": "talisman", "group": "talisman", "x": 249, "y": 672, "w": 222, "h": 112}, 3: {"key": "talisman3", "label": "부적 3", "short": "부적 3", "kind": "talisman", "group": "talisman", "x": 482, "y": 672, "w": 222, "h": 112}}
	SLOT_BY_KEY = {}
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		SLOT_BY_KEY[L.k(sd.get("key"))] = sd
	MAX_ITEM_LEVEL = 10
	KIND_META = {"t_atk": {"label": "공격 부적", "mark": "공", "group": "talisman", "names": {1: "용맹의 부적", 2: "전사의 부적", 3: "투신의 부적", 4: "전쟁신의 부적"}, "statKey": "armyAtkPct", "statLabel": "아군 공격력", "baseVal": 3, "perLv": 1, "unit": "%", "col": {1: 1.0, 2: 0.45, 3: 0.35}}, "t_hp": {"label": "수호 부적", "mark": "수", "group": "talisman", "names": {1: "수호의 부적", 2: "성벽의 부적", 3: "불굴의 부적", 4: "거신의 부적"}, "statKey": "armyHpPct", "statLabel": "아군 체력", "baseVal": 4, "perLv": 1.5, "unit": "%", "col": {1: 0.4, 2: 0.9, 3: 0.5}}, "t_def": {"label": "철벽 부적", "mark": "철", "group": "talisman", "names": {1: "철벽의 부적", 2: "강철의 부적", 3: "요새의 부적", 4: "불멸의 부적"}, "statKey": "armyDef", "statLabel": "아군 방어력", "baseVal": 1, "perLv": 0.5, "unit": "", "col": {1: 0.65, 2: 0.75, 3: 0.9}}, "t_crit": {"label": "치명 부적", "mark": "치", "group": "talisman", "names": {1: "예리한 부적", 2: "매의 눈 부적", 3: "급소의 부적", 4: "필살의 부적"}, "statKey": "critChance", "statLabel": "치명타 확률", "baseVal": 3, "perLv": 0.8, "unit": "%", "col": {1: 1.0, 2: 0.7, 3: 0.15}}, "t_skill": {"label": "성광 부적", "mark": "성", "group": "talisman", "names": {1: "빛의 부적", 2: "성광의 부적", 3: "태양의 부적", 4: "천상의 부적"}, "statKey": "aoePower", "statLabel": "광역 마법 피해", "baseVal": 8, "perLv": 3, "unit": "", "col": {1: 1.0, 2: 0.92, 3: 0.45}}, "t_cd": {"label": "시간 부적", "mark": "시", "group": "talisman", "names": {1: "모래시계 부적", 2: "시간의 부적", 3: "영겁의 부적", 4: "시공의 부적"}, "statKey": "cdReduce", "statLabel": "스킬 재사용 단축", "baseVal": 0.3, "perLv": 0.1, "unit": "초", "col": {1: 0.55, 2: 0.7, 3: 1.0}}}
	BONUS_CAPS = {"aoePower": 150, "aoeRadius": 70, "heroSpeed": 120, "cdReduce": 4.0, "armyAtkPct": 80, "armyHpPct": 80, "armyDef": 10, "critChance": 30}
	KIND_ORDER = {1: "t_atk", 2: "t_hp", 3: "t_def", 4: "t_crit", 5: "t_skill", 6: "t_cd"}
	RARITY = {"common": {"label": "일반", "mult": 1.0, "color": {1: 0.65, 2: 0.72, 3: 0.8}, "bg": {1: 0.14, 2: 0.17, 3: 0.24}, "sell": 40}, "rare": {"label": "희귀", "mult": 1.25, "color": {1: 0.32, 2: 0.72, 3: 1.0}, "bg": {1: 0.1, 2: 0.2, 3: 0.34}, "sell": 85}, "epic": {"label": "영웅", "mult": 1.55, "color": {1: 0.78, 2: 0.44, 3: 1.0}, "bg": {1: 0.2, 2: 0.12, 3: 0.32}, "sell": 150}, "legendary": {"label": "전설", "mult": 1.9, "color": {1: 1.0, 2: 0.82, 3: 0.22}, "bg": {1: 0.28, 2: 0.2, 3: 0.08}, "sell": 280}}
	UNIT_DEFS = {1: {"id": "Knight", "name": "전사 (검사·광전사)", "role": "근접 전위 · 전직 가능", "color": {1: 0.42, 2: 0.78, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 1}, 2: {"id": "Lancer", "name": "창병 (기마병)", "role": "중거리 근접 · 전직 가능", "color": {1: 0.6, 2: 0.72, 3: 0.98}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}, 3: {"id": "Archer", "name": "궁수", "role": "원거리 사수", "color": {1: 0.34, 2: 0.9, 3: 0.5}, "hpPctPerLv": 7, "atkPerLv": 2, "defPerLv": 0}, 4: {"id": "Mage", "name": "마법사", "role": "속성 광역 마법", "color": {1: 0.78, 2: 0.48, 3: 1.0}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 5: {"id": "King", "name": "영웅", "role": "최종 유닛 · 아군 오라", "color": {1: 1.0, 2: 0.84, 3: 0.28}, "hpPctPerLv": 9, "atkPerLv": 4, "defPerLv": 1}}
	EXTRA_UNITS = {1: {"id": "Swordsman", "name": "검사", "role": "방어형 근접 · 전사 전직", "color": {1: 0.55, 2: 0.7, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 1}, 2: {"id": "Berserker", "name": "광전사", "role": "공격형 근접 · 전사 전직", "color": {1: 0.95, 2: 0.45, 3: 0.35}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 3: {"id": "Horseman", "name": "기마병", "role": "정예 기병 · 창병 전직", "color": {1: 1.0, 2: 0.78, 3: 0.3}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}, 4: {"id": "Special1", "name": "성직자", "role": "아군 치유", "color": {1: 1.0, 2: 0.96, 3: 0.7}, "hpPctPerLv": 7, "atkPerLv": 1, "defPerLv": 0}, 5: {"id": "Special2", "name": "공성 투석기", "role": "건물 공성", "color": {1: 0.76, 2: 0.56, 3: 0.34}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 6: {"id": "Griffin", "name": "그리폰", "role": "공중 돌격", "color": {1: 1.0, 2: 0.86, 3: 0.45}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 0}, 7: {"id": "SkyKnight", "name": "하늘기사단장", "role": "공중 창 돌격 · 그리폰 전직", "color": {1: 0.45, 2: 0.75, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}}
	UNIT_BY_ID = {}
	for _u_2 in L.ipairs(UNIT_DEFS):
		var ud = UNIT_DEFS[_u_2]
		UNIT_BY_ID[L.k(ud.get("id"))] = ud
	for _u_3 in L.ipairs(EXTRA_UNITS):
		var ud_2 = EXTRA_UNITS[_u_3]
		UNIT_BY_ID[L.k(ud_2.get("id"))] = ud_2
	PERKS = {1: {"lv": 3, "key": "prod", "pct": 15, "label": "생산", "desc": "생산 속도"}, 2: {"lv": 6, "key": "atk", "pct": 15, "label": "힘", "desc": "공격 피해"}, 3: {"lv": 9, "key": "hp", "pct": 20, "label": "체력", "desc": "HP"}}
	statIc = null
	m_petImgs = null
	PET_CARD_Y = 600
	PET_BTN1 = {"x": 286, "y": 484, "w": 196, "h": 58}
	PET_BTN2 = {"x": 494, "y": 484, "w": 200, "h": 58}
	CS = 0.873
	CX = L.div((720 - (720 * 0.873)), 2)
	CY = 186

func isInside(px = null, py = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= rx) and (px <= (rx + rw))) and (py >= ry)) and (py <= (ry + rh)))

func setToast(msg = null, col = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	toastMsg = msg
	toastColor = (col if L.t(col) else {1: 0.78, 2: 1.0, 3: 0.84})
	toastTimer = (sec if L.t(sec) else 2.6)

func createItem(kind = null, rarityKey = null, level = null, _x1 = null, _x2 = null, _x3 = null):
	var meta = (KIND_META.get(L.k(kind)) if L.t(KIND_META.get(L.k(kind))) else KIND_META.get("t_atk"))
	var rKey = (rarityKey if L.t(RARITY.get(L.k(rarityKey))) else "common")
	var rIdx = (((1 if (rKey == "common") else (2 if (rKey == "rare") else (rKey == "rare"))) if L.t((1 if (rKey == "common") else (2 if (rKey == "rare") else (rKey == "rare")))) else (3 if (rKey == "epic") else (rKey == "epic"))) if L.t(((1 if (rKey == "common") else (2 if (rKey == "rare") else (rKey == "rare"))) if L.t((1 if (rKey == "common") else (2 if (rKey == "rare") else (rKey == "rare")))) else (3 if (rKey == "epic") else (rKey == "epic")))) else 4)
	nextItemUid = (nextItemUid + 1)
	return {"uid": nextItemUid, "kind": kind, "rarity": rKey, "name": (meta.get("names").get(L.k(rIdx)) if L.t(meta.get("names").get(L.k(rIdx))) else meta.get("names").get(1)), "level": (level if L.t(level) else 1)}

func getItemStatValue(item = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(item)):
		return 0
	var meta = KIND_META.get(L.k(item.get("kind")))
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	if (not L.t(meta)):
		return 0
	var raw = ((meta.get("baseVal") + ((item.get("level") - 1) * meta.get("perLv"))) * rar.get("mult"))
	if (meta.get("statKey") == "cdReduce"):
		return L.div(L.floor_(((raw * 10) + 0.5)), 10)
	return L.floor_((raw + 0.5))

func getItemUpgradeCost(item = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(item)):
		return 999999
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	return L.floor_(((80 + (item.get("level") * 60)) * rar.get("mult")))

func getHeroLevelUpCost(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var lv = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	return [(2 + lv), (120 + (lv * 80))]

func getUnitLevelUpCost(unitProg = null, _x1 = null, _x2 = null, _x3 = null):
	var lv = (unitProg.get("level") if L.t(unitProg) else 1)
	return [(3 + (lv * 2)), (100 + (lv * 75))]

func init_(Account = null, _x1 = null, _x2 = null, _x3 = null):
	HeroRoster.initAccount(Account)
	Account["unitProgress"] = (Account.get("unitProgress") if L.t(Account.get("unitProgress")) else {})
	for _u in L.ipairs(UNIT_DEFS):
		var ud = UNIT_DEFS[_u]
		if (not L.t(Account.get("unitProgress").get(L.k(ud.get("id"))))):
			Account.get("unitProgress")[L.k(ud.get("id"))] = {"level": 1, "cards": 5}
	for _u_2 in L.ipairs(EXTRA_UNITS):
		var ud_2 = EXTRA_UNITS[_u_2]
		if (not L.t(Account.get("unitProgress").get(L.k(ud_2.get("id"))))):
			Account.get("unitProgress")[L.k(ud_2.get("id"))] = {"level": 1, "cards": 0}
	if (not L.t(Account.get("talismanV18"))):
		Account["talismanV18"] = true
		var refund = [0]
		var keep = {}
		var conv = func(it = null, _x1 = null, _x2 = null, _x3 = null):
			if (not L.t(it)):
				return null
			if L.t(KIND_META.get(L.k(it.get("kind")))):
				return it
			if (it.get("kind") == "talisman"):
				it["kind"] = "t_atk"
				var rIdx = (((2 if (it.get("rarity") == "rare") else (3 if (it.get("rarity") == "epic") else (it.get("rarity") == "epic"))) if L.t((2 if (it.get("rarity") == "rare") else (3 if (it.get("rarity") == "epic") else (it.get("rarity") == "epic")))) else (4 if (it.get("rarity") == "legendary") else (it.get("rarity") == "legendary"))) if L.t(((2 if (it.get("rarity") == "rare") else (3 if (it.get("rarity") == "epic") else (it.get("rarity") == "epic"))) if L.t((2 if (it.get("rarity") == "rare") else (3 if (it.get("rarity") == "epic") else (it.get("rarity") == "epic")))) else (4 if (it.get("rarity") == "legendary") else (it.get("rarity") == "legendary")))) else 1)
				it["name"] = KIND_META.get("t_atk").get("names").get(L.k(rIdx))
				return it
			var rar = (RARITY.get(L.k(it.get("rarity"))) if L.t(RARITY.get(L.k(it.get("rarity")))) else RARITY.get("common"))
			refund[0] = ((refund[0] + rar.get("sell")) + (((it.get("level") if L.t(it.get("level")) else 1) - 1) * 25))
			return null
		var eq = (Account.get("equipped") if L.t(Account.get("equipped")) else {})
		var newEq = {}
		var slots = {1: "talisman1", 2: "talisman2", 3: "talisman3"}
		for _u_3 in L.ipairs(slots):
			var k = slots[_u_3]
			var it = conv.call(eq.get(L.k(k)))
			if L.t(it):
				newEq[L.k(k)] = it
		for k_2 in L.pairs(eq):
			var it_2 = eq[k_2]
			if (((k_2 != "talisman1") and (k_2 != "talisman2")) and (k_2 != "talisman3")):
				var c = conv.call(it_2)
				if L.t(c):
					L.tinsert(keep, c)
		var __it1 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
		for _u_4 in L.ipairs(__it1):
			var it_3 = __it1[_u_4]
			var c_2 = conv.call(it_3)
			if L.t(c_2):
				L.tinsert(keep, c_2)
		Account["equipped"] = newEq
		Account["inventory"] = keep
		if (refund[0] > 0):
			Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + refund[0])
			migrateMsg = ("장비가 부적 3칸으로 바뀌었어요! 예전 장비는 +" + L.tostring(refund[0]) + "G로 바꿔 드렸어요.")
	if L.t(Account.get("heroInventoryInitialized")):
		return
	Account["heroInventoryInitialized"] = true
	Account["heroLevel"] = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	Account["heroCards"] = (Account.get("heroCards") if L.t(Account.get("heroCards")) else 4)
	Account["pendingChests"] = (Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 1)
	Account["equipped"] = (Account.get("equipped") if L.t(Account.get("equipped")) else {})
	Account["inventory"] = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	if ((L.length(Account.get("inventory")) == 0) and (L.next_(Account.get("equipped")) == null)):
		Account.get("equipped")["talisman1"] = createItem("t_atk", "common", 1)
		L.tinsert(Account.get("inventory"), createItem("t_hp", "common", 1))
		L.tinsert(Account.get("inventory"), createItem("t_crit", "rare", 1))

func getHeroBonuses(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var hLv = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	var b = {"aoePower": ((hLv - 1) * 6), "aoeRadius": ((hLv - 1) * 4), "heroSpeed": ((hLv - 1) * 4), "cdReduce": L.lmin(3.0, ((hLv - 1) * 0.25)), "armyAtkPct": ((hLv - 1) * 2), "armyHpPct": ((hLv - 1) * 2), "armyDef": 0, "critChance": 0}
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		var item = Account.get("equipped").get(L.k(sd.get("key")))
		if L.t(item):
			var meta = KIND_META.get(L.k(item.get("kind")))
			var val = getItemStatValue(item)
			if (L.t(meta) and (b.get(L.k(meta.get("statKey"))) != null)):
				b[L.k(meta.get("statKey"))] = (b.get(L.k(meta.get("statKey"))) + val)
	for k in L.pairs(BONUS_CAPS):
		var cap = BONUS_CAPS[k]
		if (L.t(b.get(L.k(k))) and (b.get(L.k(k)) > cap)):
			b[L.k(k)] = cap
	b["cdReduce"] = L.div(L.floor_(((b.get("cdReduce") * 10) + 0.5)), 10)
	return b

func getUnitBonuses(Account = null, unitType = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var ud = UNIT_BY_ID.get(L.k(unitType))
	var prog = (Account.get("unitProgress").get(L.k(unitType)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var lv = (prog.get("level") if L.t(prog) else 1)
	if (unitType == "King"):
		lv = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	var hb = getHeroBonuses(Account)
	var extraLv = (lv - 1)
	var hpPct = ((extraLv * (ud.get("hpPctPerLv") if L.t(ud) else 7)) + hb.get("armyHpPct"))
	var atkBonus = (extraLv * (ud.get("atkPerLv") if L.t(ud) else 2))
	var defBonus = ((extraLv * (ud.get("defPerLv") if L.t(ud) else 0)) + hb.get("armyDef"))
	var prodMult = 1.0
	var atkPerk = 0
	for _u in L.ipairs(PERKS):
		var pk = PERKS[_u]
		if (lv >= pk.get("lv")):
			if (pk.get("key") == "prod"):
				prodMult = L.div(prodMult, (1 + L.div(pk.get("pct"), 100)))
			elif (pk.get("key") == "atk"):
				atkPerk = (atkPerk + pk.get("pct"))
			elif (pk.get("key") == "hp"):
				hpPct = (hpPct + pk.get("pct"))
	return {"level": lv, "hpMult": (1.0 + L.div(hpPct, 100)), "atkMult": ((1.0 + L.div(hb.get("armyAtkPct"), 100)) * (1 + L.div(atkPerk, 100))), "atkBonus": atkBonus, "defBonus": defBonus, "prodMult": prodMult}

func grantVictoryChest(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	Account["pendingChests"] = ((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0) + 1)

func rollRarity(stage = null, _x1 = null, _x2 = null, _x3 = null):
	var st = (stage if L.t(stage) else 1)
	var r = L.random(1, 100)
	var legChance = L.lmin(18, (5 + L.floor_(L.div(st, 2))))
	var epicChance = L.lmin(35, (18 + st))
	var rareChance = 42
	if (r <= legChance):
		return "legendary"
	elif (r <= (legChance + epicChance)):
		return "epic"
	elif (r <= ((legChance + epicChance) + rareChance)):
		return "rare"
	else:
		return "common"

func openOneChest(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	if ((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0) <= 0):
		setToast("열 수 있는 보상 상자가 없습니다. 전투에서 승리해 상자를 획득하세요!", {1: 1.0, 2: 0.65, 3: 0.55}, 2.8)
		return null
	Account["pendingChests"] = (Account.get("pendingChests") - 1)
	var stage = (Account.get("stage") if L.t(Account.get("stage")) else 1)
	var goldReward = ((160 + (stage * 25)) + L.random(20, 90))
	Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + goldReward)
	var heroCardReward = (L.random(2, 4) + L.floor_(L.div(stage, 4)))
	Account["heroCards"] = ((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) + heroCardReward)
	var pool = {}
	var __it2 = (Account.get("ownedUnits") if L.t(Account.get("ownedUnits")) else {})
	for _u in L.ipairs(__it2):
		var uid = __it2[_u]
		if (L.t(UNIT_BY_ID.get(L.k(uid))) and L.t(Account.get("unitProgress").get(L.k(uid)))):
			L.tinsert(pool, UNIT_BY_ID.get(L.k(uid)))
	if (L.length(pool) < 2):
		pool = UNIT_DEFS
	var uIdx1 = L.random(1, L.length(pool))
	var uIdx2 = L.random(1, (L.length(pool) - 1))
	if (uIdx2 >= uIdx1):
		uIdx2 = (uIdx2 + 1)
	var ud1 = pool.get(L.k(uIdx1))
	var ud2 = pool.get(L.k(uIdx2))
	var uCnt1 = L.random(3, 6)
	var uCnt2 = L.random(3, 6)
	Account.get("unitProgress").get(L.k(ud1.get("id")))["cards"] = (Account.get("unitProgress").get(L.k(ud1.get("id"))).get("cards") + uCnt1)
	Account.get("unitProgress").get(L.k(ud2.get("id")))["cards"] = (Account.get("unitProgress").get(L.k(ud2.get("id"))).get("cards") + uCnt2)
	var kind = KIND_ORDER.get(L.k(L.random(1, L.length(KIND_ORDER))))
	var rarity = rollRarity(stage)
	var newItem = createItem(kind, rarity, 1)
	L.tinsert(Account.get("inventory"), newItem)
	var rarInfo = RARITY.get(L.k(rarity))
	var kMeta = KIND_META.get(L.k(kind))
	lastOpenedRewards = {1: {"tag": "보상 1 · 골드", "title": ("+" + L.tostring(goldReward) + "G"), "desc": "영웅·유닛·부적 강화 재화", "color": {1: 1.0, 2: 0.84, 3: 0.22}}, 2: {"tag": "보상 2 · 영웅 카드", "title": ("영웅 카드 +" + L.tostring(heroCardReward) + "장"), "desc": "영웅 레벨업에 사용", "color": {1: 0.35, 2: 0.82, 3: 1.0}}, 3: {"tag": "보상 3 · 유닛 카드", "title": (L.tostring(ud1.get("name")) + " +" + L.tostring(uCnt1) + "장"), "desc": (L.tostring(ud1.get("role")) + " 레벨업 카드"), "color": ud1.get("color")}, 4: {"tag": "보상 4 · 유닛 카드", "title": (L.tostring(ud2.get("name")) + " +" + L.tostring(uCnt2) + "장"), "desc": (L.tostring(ud2.get("role")) + " 레벨업 카드"), "color": ud2.get("color")}, 5: {"tag": "보상 5 · 부적 획득", "title": ("[" + L.tostring(rarInfo.get("label")) + "] " + L.tostring(newItem.get("name"))), "desc": (L.tostring(kMeta.get("label")) + " · " + L.tostring(kMeta.get("statLabel")) + " +" + L.tostring(getItemStatValue(newItem)) + L.tostring(kMeta.get("unit"))), "color": rarInfo.get("color")}}
	chestAnimTimer = 0.65
	if L.t(Account.get("stats")):
		Account.get("stats")["chestsOpened"] = ((Account.get("stats").get("chestsOpened") if L.t(Account.get("stats").get("chestsOpened")) else 0) + 1)
		Account["dailyStats"] = (Account.get("dailyStats") if L.t(Account.get("dailyStats")) else {})
		Account.get("dailyStats")["chestsOpened"] = ((Account.get("dailyStats").get("chestsOpened") if L.t(Account.get("dailyStats").get("chestsOpened")) else 0) + 1)
	setToast("승리 보상 상자 개봉! 5가지 보상을 모두 획득했습니다.", {1: 1.0, 2: 0.92, 3: 0.42}, 3.2)
	return lastOpenedRewards

func openScreen(tabName = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(Account):
		init_(Account)
	open = true
	activeTab = (tabName if L.t(tabName) else "hero")
	selectedSlotKey = null
	selectedBagIndex = null

func closeScreen(_x1 = null, _x2 = null, _x3 = null):
	open = false

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return open

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (toastTimer > 0):
		toastTimer = L.lmax(0, (toastTimer - dt))
	if (chestAnimTimer > 0):
		chestAnimTimer = L.lmax(0, (chestAnimTimer - dt))

func getFilteredBag(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var out = {}
	var __it3 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for idx in L.ipairs(__it3):
		var item = __it3[idx]
		var meta = KIND_META.get(L.k(item.get("kind")))
		if L.t(meta):
			L.tinsert(out, {"bagIdx": idx, "item": item})
	return out

func findTargetSlotForItem(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	var k = item.get("kind")
	if (L.t(targetSlotKey) and L.t(SLOT_BY_KEY.get(L.k(targetSlotKey)))):
		return targetSlotKey
	if (not L.t(Account.get("equipped").get("talisman1"))):
		return "talisman1"
	if (not L.t(Account.get("equipped").get("talisman2"))):
		return "talisman2"
	if (not L.t(Account.get("equipped").get("talisman3"))):
		return "talisman3"
	return "talisman1"

func equipFromBag(Account = null, bagIdx = null, _x1 = null, _x2 = null, _x3 = null):
	var item = Account.get("inventory").get(L.k(bagIdx))
	if (not L.t(item)):
		return false
	var slotKey = findTargetSlotForItem(Account, item)
	var prev = Account.get("equipped").get(L.k(slotKey))
	Account.get("equipped")[L.k(slotKey)] = item
	L.tremove(Account.get("inventory"), bagIdx)
	if L.t(prev):
		L.tinsert(Account.get("inventory"), prev)
	selectedBagIndex = null
	selectedSlotKey = slotKey
	var sd = SLOT_BY_KEY.get(L.k(slotKey))
	setToast((L.tostring((sd.get("label") if L.t(sd) else slotKey)) + " 슬롯에 [" + L.tostring(item.get("name")) + "] 장착!"), {1: 0.48, 2: 0.95, 3: 0.72}, 2.4)
	return true

func unequipSlot(Account = null, slotKey = null, _x1 = null, _x2 = null, _x3 = null):
	var item = Account.get("equipped").get(L.k(slotKey))
	if (not L.t(item)):
		return false
	Account.get("equipped")[L.k(slotKey)] = null
	L.tinsert(Account.get("inventory"), item)
	selectedSlotKey = null
	selectedBagIndex = L.length(Account.get("inventory"))
	setToast(("[" + L.tostring(item.get("name")) + "] 장착을 해제해 가방으로 이동했습니다."), {1: 0.78, 2: 0.9, 3: 1.0}, 2.2)
	return true

func upgradeSelectedItem(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var item = null
	if L.t(selectedSlotKey):
		item = Account.get("equipped").get(L.k(selectedSlotKey))
	elif L.t(selectedBagIndex):
		item = Account.get("inventory").get(L.k(selectedBagIndex))
	if (not L.t(item)):
		return false
	if (item.get("level") >= MAX_ITEM_LEVEL):
		setToast(("이미 최대 강화 단계(+" + L.tostring(MAX_ITEM_LEVEL) + ")에 도달한 부적입니다."), {1: 1.0, 2: 0.85, 3: 0.35}, 2.4)
		return false
	var cost = getItemUpgradeCost(item)
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < cost):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(cost) + "G)"), {1: 1.0, 2: 0.45, 3: 0.45}, 2.4)
		return false
	Account["gold"] = (Account.get("gold") - cost)
	item["level"] = (item.get("level") + 1)
	if L.t(Account.get("stats")):
		Account.get("stats")["equipUpgrades"] = ((Account.get("stats").get("equipUpgrades") if L.t(Account.get("stats").get("equipUpgrades")) else 0) + 1)
		Account["dailyStats"] = (Account.get("dailyStats") if L.t(Account.get("dailyStats")) else {})
		Account.get("dailyStats")["equipUpgrades"] = ((Account.get("dailyStats").get("equipUpgrades") if L.t(Account.get("dailyStats").get("equipUpgrades")) else 0) + 1)
	setToast(("[" + L.tostring(item.get("name")) + "] +" + L.tostring(item.get("level")) + " 강화 성공! (-" + L.tostring(cost) + "G)"), {1: 1.0, 2: 0.9, 3: 0.35}, 2.5)
	return true

func sellSelectedBagItem(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(selectedBagIndex)):
		return false
	var item = Account.get("inventory").get(L.k(selectedBagIndex))
	if (not L.t(item)):
		return false
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	var gain = (rar.get("sell") + ((item.get("level") - 1) * 25))
	L.tremove(Account.get("inventory"), selectedBagIndex)
	selectedBagIndex = null
	Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + gain)
	setToast(("[" + L.tostring(item.get("name")) + "] 판매 완료 (+" + L.tostring(gain) + "G)"), {1: 1.0, 2: 0.86, 3: 0.28}, 2.2)
	return true

func levelUpHero(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var __m = getHeroLevelUpCost(Account)
	var reqCards = __m[0] if __m.size() > 0 else null
	var reqGold = __m[1] if __m.size() > 1 else null
	if ((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) < reqCards):
		setToast(("영웅 카드가 부족합니다! (" + L.tostring((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0)) + "/" + L.tostring(reqCards) + "장)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.5)
		return false
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < reqGold):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(reqGold) + "G)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.5)
		return false
	Account["heroCards"] = (Account.get("heroCards") - reqCards)
	Account["gold"] = (Account.get("gold") - reqGold)
	Account["heroLevel"] = ((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1) + 1)
	if (L.t(Account.get("unitProgress")) and L.t(Account.get("unitProgress").get("King"))):
		Account.get("unitProgress").get("King")["level"] = Account.get("heroLevel")
	setToast(("영웅 레벨업! Lv." + L.tostring(Account.get("heroLevel")) + " 달성 (광역 피해·반경·아군 버프 상승!)"), {1: 0.45, 2: 1.0, 3: 0.72}, 3.0)
	return true

func levelUpUnit(Account = null, unitId = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var prog = (Account.get("unitProgress").get(L.k(unitId)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var ud = UNIT_BY_ID.get(L.k(unitId))
	if ((not L.t(prog)) or (not L.t(ud))):
		return false
	var __m = getUnitLevelUpCost(prog)
	var reqCards = __m[0] if __m.size() > 0 else null
	var reqGold = __m[1] if __m.size() > 1 else null
	if (prog.get("cards") < reqCards):
		setToast((L.tostring(ud.get("name")) + " 카드가 부족합니다! (" + L.tostring(prog.get("cards")) + "/" + L.tostring(reqCards) + "장)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.4)
		return false
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < reqGold):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(reqGold) + "G)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.4)
		return false
	prog["cards"] = (prog.get("cards") - reqCards)
	Account["gold"] = (Account.get("gold") - reqGold)
	prog["level"] = (prog.get("level") + 1)
	setToast((L.tostring(ud.get("name")) + " Lv." + L.tostring(prog.get("level")) + " 강화 성공! 전장 능력치가 영구 상승합니다."), ud.get("color"), 2.8)
	return true

func statIcons(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(statIc)):
		statIc = {}
		var __it4 = {1: "atk", 2: "hp", 3: "def", 4: "time"}
		for _u in L.ipairs(__it4):
			var n = __it4[_u]
			var path = ("art/ui/st_" + L.tostring(n) + ".png")
			if L.t(LOV.filesystem_getInfo(path)):
				var __m = L.pcall(Callable(LG, "newImage"), [path])
				var ok = __m[0] if __m.size() > 0 else null
				var im = __m[1] if __m.size() > 1 else null
				if L.t(ok):
					im.setFilter("linear", "linear")
					statIc[L.k(n)] = im
	return statIc

func fmtNum(v = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.floor_(v) == v):
		return L.tostring(L.floor_(v))
	return L.format("%.1f", [v])

func statCell(x = null, y = null, w = null, label = null, value = null, bonus = null, ic = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.1, 0.07, 0.14, 0.78)
	LG.rectangle("fill", x, y, w, 30, 8)
	var tx = (x + 8)
	var icons = statIcons()
	if (L.t(ic) and L.t(icons.get(L.k(ic)))):
		LG.setColor(1, 1, 1)
		LG.draw(icons.get(L.k(ic)), (x + 3), (y + 1), 0, L.div(28, icons.get(L.k(ic)).getWidth()), L.div(28, icons.get(L.k(ic)).getHeight()))
		tx = (x + 34)
	var fh = LG.getFont().getHeight()
	var ty = ((y + 15) - L.div((fh * 0.92), 2))
	LobbyUI.text(label, tx, ty, (w - (tx - x)), "left", 0.92, (col if L.t(col) else {1: 1, 2: 0.9, 3: 0.65}))
	var vtxt = L.tostring(value)
	var f = LG.getFont()
	var bw = 0
	if ((bonus != null) and (bonus != "")):
		bw = ((f.getWidth(bonus) * 0.85) + 6)
	LobbyUI.text(vtxt, x, ty, ((w - 8) - bw), "right", 0.92, {1: 1, 2: 1, 3: 1})
	if (bw > 0):
		LobbyUI.text(bonus, x, (ty + 1), (w - 6), "right", 0.85, {1: 0.45, 2: 1, 3: 0.5})

func sectionHead(txt = null, x = null, y = null, w = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(1, 0.82, 0.35, 0.9)
	LG.rectangle("fill", x, (y + 13), 6, 6, 2)
	LobbyUI.text(txt, (x + 12), (y + 2), w, "left", 1.0, {1: 1, 2: 0.86, 3: 0.45})

func drawTalismanIcon(item = null, cx = null, cy = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var meta = KIND_META.get(L.k(item.get("kind")))
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	var c = (meta.get("col") if L.t(meta) else {1: 1, 2: 1, 3: 1})
	LG.setColor(0, 0, 0, 0.35)
	LG.circle("fill", (cx + 2), (cy + 3), r)
	LG.setColor(rar.get("color").get(1), rar.get("color").get(2), rar.get("color").get(3))
	LG.circle("fill", cx, cy, r)
	LG.setColor((c.get(1) * 0.55), (c.get(2) * 0.55), (c.get(3) * 0.55))
	LG.circle("fill", cx, cy, (r - 4))
	LG.setColor(c.get(1), c.get(2), c.get(3))
	LG.circle("fill", cx, (cy - 2), (r - 7))
	LG.setColor(1, 1, 1, 0.35)
	LG.circle("fill", (cx - (r * 0.3)), (cy - (r * 0.38)), (r * 0.25))
	var fh = LG.getFont().getHeight()
	var sc = L.div(r, 22)
	LobbyUI.text((meta.get("mark") if L.t(meta) else "?"), (cx - r), ((cy - 2) - L.div((fh * sc), 2)), (r * 2), "center", sc, {1: 0.2, 2: 0.1, 3: 0.05})

func heroStatBlock(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var hb = getHeroBonuses(Account)
	var pb = MetaSys.getPetBonuses(Account)
	var spec = HeroRoster.HEROES.get("human").get("units").get("King")
	var ub = getUnitBonuses(Account, "King")
	var hp = L.floor_(((spec.get("hp") * ub.get("hpMult")) + 0.5))
	var atk = L.floor_((((spec.get("atk") + ub.get("atkBonus")) * ub.get("atkMult")) + 0.5))
	var def = (spec.get("def") + ub.get("defBonus"))
	return {"hp": hp, "hpB": (hp - spec.get("hp")), "atk": atk, "atkB": (atk - spec.get("atk")), "def": def, "defB": (def - spec.get("def")), "range": spec.get("range"), "speed": spec.get("speed"), "aspd": spec.get("atkSpeed"), "armyAtk": (hb.get("armyAtkPct") + pb.get("armyAtkPct")), "armyHp": (hb.get("armyHpPct") + pb.get("armyHpPct")), "armyDef": (hb.get("armyDef") + pb.get("armyDef")), "aoe": ((35 + hb.get("aoePower")) + pb.get("aoePower")), "aoeB": (hb.get("aoePower") + pb.get("aoePower")), "rad": (120 + hb.get("aoeRadius")), "radB": hb.get("aoeRadius"), "cd": L.lmax(9.0, ((15.0 - hb.get("cdReduce")) - pb.get("cdReduce"))), "cdB": (hb.get("cdReduce") + pb.get("cdReduce")), "crit": (hb.get("critChance") if L.t(hb.get("critChance")) else 0)}

func drawHeroGearTab(Account = null, UI = null, Assets = null, _x1 = null, _x2 = null, _x3 = null):
	var S = heroStatBlock(Account)
	LobbyUI.panel(12, 190, 696, 470)
	var t = LOV.timer_getTime()
	LG.setColor(1, 0.85, 0.4, (0.14 + (0.05 * sin((t * 2)))))
	LG.circle("fill", 134, 318, 112)
	LobbyUI.drawAvatar(Account.get("skinId"), Account.get("playerColor"), 38, 214, 192, null, 1.0)
	var sk = LobbyUI.skinById(Account.get("skinId"))
	LobbyUI.text(("영웅  Lv." + L.tostring((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1))), 30, 418, 208, "center", 1.3, {1: 1, 2: 0.95, 3: 0.7})
	LobbyUI.text(("스킨: " + L.tostring((sk.get("name") if L.t(sk) else "영웅"))), 30, 456, 208, "center", 0.9, {1: 0.85, 2: 0.85, 3: 0.95})
	var __m = getHeroLevelUpCost(Account)
	var reqCards = __m[0] if __m.size() > 0 else null
	var reqGold = __m[1] if __m.size() > 1 else null
	var canHeroUp = (((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) >= reqCards) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= reqGold))
	LobbyUI.icon("card", 34, 488, 34)
	LobbyUI.bar(72, 494, 164, 24, L.div((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0), L.lmax(1, reqCards)), ({1: 0.35, 2: 0.95, 3: 0.4} if L.t(canHeroUp) else {1: 0.3, 2: 0.7, 3: 1.0}))
	var fh = LG.getFont().getHeight()
	LobbyUI.text((L.tostring((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0)) + " / " + L.tostring(reqCards)), 72, (506 - L.div((fh * 0.85), 2)), 164, "center", 0.85)
	LobbyUI.button(32, 532, 206, 62, ("레벨업  " + L.tostring(reqGold) + "G"), "green", canHeroUp, 1.05)
	LobbyUI.text("모습은 프로필 스킨을 따라가요", 24, 598, 220, "center", 0.74, {1: 0.85, 2: 0.8, 3: 0.7})
	var x0 = 258
	var cw = 213
	var x1 = ((x0 + cw) + 8)
	sectionHead("영웅 능력치", x0, 206, 400)
	statCell(x0, 238, cw, "체력", S.get("hp"), (("+" + L.tostring(S.get("hpB"))) if (S.get("hpB") > 0) else ""), "hp")
	statCell(x1, 238, cw, "공격", S.get("atk"), (("+" + L.tostring(S.get("atkB"))) if (S.get("atkB") > 0) else ""), "atk")
	statCell(x0, 274, cw, "방어", S.get("def"), (("+" + L.tostring(S.get("defB"))) if (S.get("defB") > 0) else ""), "def")
	statCell(x1, 274, cw, "사거리", S.get("range"), "")
	statCell(x0, 310, cw, "이동 속도", S.get("speed"), "")
	statCell(x1, 310, cw, "공격 간격", L.format("%.2f초", [S.get("aspd")]), "", "time")
	sectionHead("지휘 · 오라", x0, 350, 400)
	statCell(x0, 382, cw, "아군 공격", ("+" + L.tostring(fmtNum(S.get("armyAtk"))) + "%"), "")
	statCell(x1, 382, cw, "아군 체력", ("+" + L.tostring(fmtNum(S.get("armyHp"))) + "%"), "")
	statCell(x0, 418, cw, "아군 방어", ("+" + L.tostring(fmtNum(S.get("armyDef")))), "")
	statCell(x1, 418, cw, "오라 (주변)", "공격+15%", "", null, {1: 1, 2: 0.8, 3: 0.5})
	sectionHead("스킬 · 확률", x0, 458, 400)
	statCell(x0, 490, cw, "광역 피해", S.get("aoe"), (("+" + L.tostring(S.get("aoeB"))) if (S.get("aoeB") > 0) else ""))
	statCell(x1, 490, cw, "광역 범위", S.get("rad"), (("+" + L.tostring(S.get("radB"))) if (S.get("radB") > 0) else ""))
	statCell(x0, 526, cw, "재사용", L.format("%.1f초", [S.get("cd")]), (L.format("-%.1f", [S.get("cdB")]) if (S.get("cdB") > 0) else ""), "time")
	statCell(x1, 526, cw, "치명타 확률", (L.tostring(fmtNum(S.get("crit"))) + "%"), "", null, {1: 1, 2: 0.75, 3: 0.35})
	statCell(x0, 562, cw, "치명타 피해", "150%", "", null, {1: 1, 2: 0.75, 3: 0.35})
	statCell(x1, 562, cw, "영웅의 돌격", "6초 광폭화", "", null, {1: 1, 2: 0.8, 3: 0.5})
	LobbyUI.text("초록 = 레벨·부적·펫 보너스 · 치명타는 아군 전체 적용", x0, 598, 440, "left", 0.74, {1: 0.85, 2: 0.8, 3: 0.7})
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		var item = Account.get("equipped").get(L.k(sd.get("key")))
		var sel = ((selectedSlotKey == sd.get("key")) or (targetSlotKey == sd.get("key")))
		LobbyUI.panel(sd.get("x"), sd.get("y"), sd.get("w"), sd.get("h"), ("hi" if L.t(sel) else "dark"))
		if L.t(sel):
			LG.setColor(1, 0.95, 0.45, (0.6 + (0.3 * sin((t * 5)))))
			LG.setLineWidth(3)
			LG.rectangle("line", (sd.get("x") + 2), (sd.get("y") + 2), (sd.get("w") - 4), (sd.get("h") - 4), 14)
			LG.setLineWidth(1)
		if L.t(item):
			var meta = KIND_META.get(L.k(item.get("kind")))
			var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
			drawTalismanIcon(item, (sd.get("x") + 50), (sd.get("y") + L.div(sd.get("h"), 2)), 30)
			LobbyUI.text(item.get("name"), (sd.get("x") + 88), (sd.get("y") + 18), (sd.get("w") - 96), "left", 0.95, rar.get("color"))
			LobbyUI.text(("+" + L.tostring(item.get("level")) + " · " + L.tostring(rar.get("label"))), (sd.get("x") + 88), (sd.get("y") + 46), (sd.get("w") - 96), "left", 0.82, {1: 0.9, 2: 0.9, 3: 0.95})
			LobbyUI.text((L.tostring(meta.get("statLabel")) + " +" + L.tostring(fmtNum(getItemStatValue(item))) + L.tostring(meta.get("unit"))), (sd.get("x") + 88), (sd.get("y") + 72), (sd.get("w") - 96), "left", 0.82, {1: 0.45, 2: 1, 3: 0.5})
		else:
			LG.setColor(1, 1, 1, 0.12)
			LG.circle("line", (sd.get("x") + 50), (sd.get("y") + L.div(sd.get("h"), 2)), 30)
			LobbyUI.text(sd.get("short"), (sd.get("x") + 88), (sd.get("y") + 30), (sd.get("w") - 96), "left", 1.0, {1: 0.85, 2: 0.85, 3: 0.95})
			LobbyUI.text("비어 있음", (sd.get("x") + 88), (sd.get("y") + 62), (sd.get("w") - 96), "left", 0.85, {1: 0.6, 2: 0.6, 3: 0.7})
	var filtered = getFilteredBag(Account)
	var perPage = 10
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(filtered), perPage)))
	bagPage = L.lmax(1, L.lmin(maxPage, bagPage))
	LobbyUI.text(("부적 가방 (" + L.tostring(L.length(filtered)) + ")"), 24, 800, 300, "left", 1.0, {1: 1, 2: 0.88, 3: 0.5})
	LobbyUI.button(520, 794, 52, 38, "◀", "blue", (bagPage > 1), 0.9)
	LobbyUI.text((L.tostring(bagPage) + "/" + L.tostring(maxPage)), 574, 803, 76, "center", 0.95)
	LobbyUI.button(652, 794, 52, 38, "▶", "blue", (bagPage < maxPage), 0.9)
	var startIdx = (((bagPage - 1) * perPage) + 1)
	for cell in range(0, int((perPage - 1)) + 1):
		var cx = (16 + (L.mod(cell, 5) * 139))
		var cy = (842 + (L.floor_(L.div(cell, 5)) * 98))
		var entry = filtered.get(L.k((startIdx + cell)))
		LG.setColor(0.1, 0.07, 0.14, 0.85)
		LG.rectangle("fill", cx, cy, 131, 90, 12)
		if L.t(entry):
			var item_2 = entry.get("item")
			var rar_2 = (RARITY.get(L.k(item_2.get("rarity"))) if L.t(RARITY.get(L.k(item_2.get("rarity")))) else RARITY.get("common"))
			var sel_2 = (selectedBagIndex == entry.get("bagIdx"))
			LG.setColor(rar_2.get("color").get(1), rar_2.get("color").get(2), rar_2.get("color").get(3), (1 if L.t(sel_2) else 0.7))
			LG.setLineWidth((4 if L.t(sel_2) else 2))
			LG.rectangle("line", cx, cy, 131, 90, 12)
			LG.setLineWidth(1)
			drawTalismanIcon(item_2, (cx + 30), (cy + 36), 21)
			LobbyUI.text(("+" + L.tostring(item_2.get("level"))), (cx + 6), (cy + 64), 50, "center", 0.8)
			var meta_2 = KIND_META.get(L.k(item_2.get("kind")))
			LobbyUI.text(meta_2.get("label"), (cx + 54), (cy + 14), 74, "left", 0.78, rar_2.get("color"))
			LobbyUI.text(meta_2.get("statLabel"), (cx + 54), (cy + 38), 76, "left", 0.68, {1: 0.85, 2: 0.85, 3: 0.9})
			LobbyUI.text(("+" + L.tostring(fmtNum(getItemStatValue(item_2))) + L.tostring(meta_2.get("unit"))), (cx + 54), (cy + 60), 74, "left", 0.82, {1: 0.45, 2: 1, 3: 0.5})
		else:
			LG.setColor(1, 1, 1, 0.08)
			LG.rectangle("line", cx, cy, 131, 90, 12)
	var selItem = null
	var isEquippedSel = false
	if L.t(selectedSlotKey):
		selItem = Account.get("equipped").get(L.k(selectedSlotKey))
		isEquippedSel = (selItem != null)
	elif L.t(selectedBagIndex):
		selItem = Account.get("inventory").get(L.k(selectedBagIndex))
	LG.setColor(0.1, 0.07, 0.14, 0.9)
	LG.rectangle("fill", 12, 1040, 696, 82, 14)
	if L.t(selItem):
		var rar_3 = (RARITY.get(L.k(selItem.get("rarity"))) if L.t(RARITY.get(L.k(selItem.get("rarity")))) else RARITY.get("common"))
		var meta_3 = KIND_META.get(L.k(selItem.get("kind")))
		var cur = getItemStatValue(selItem)
		var nxt = getItemStatValue({"kind": selItem.get("kind"), "rarity": selItem.get("rarity"), "level": (selItem.get("level") + 1)})
		LobbyUI.text(("[" + L.tostring(rar_3.get("label")) + "] " + L.tostring(selItem.get("name")) + " +" + L.tostring(selItem.get("level"))), 26, 1050, 300, "left", 0.95, rar_3.get("color"))
		var eff = (L.tostring(meta_3.get("statLabel")) + " +" + L.tostring(fmtNum(cur)) + L.tostring(meta_3.get("unit")))
		if (selItem.get("level") < MAX_ITEM_LEVEL):
			eff = (L.tostring(eff) + " → +" + L.tostring(fmtNum(nxt)) + L.tostring(meta_3.get("unit")))
		LobbyUI.text(eff, 26, 1082, 300, "left", 0.85, {1: 0.45, 2: 1, 3: 0.5})
		var upCost = getItemUpgradeCost(selItem)
		var canUp = ((selItem.get("level") < MAX_ITEM_LEVEL) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= upCost))
		LobbyUI.button(332, 1052, 116, 58, ("해제" if L.t(isEquippedSel) else "장착"), ("gray" if L.t(isEquippedSel) else "blue"), true, 1.0)
		LobbyUI.button(456, 1052, 140, 58, ("최대 강화" if (selItem.get("level") >= MAX_ITEM_LEVEL) else ("강화 " + L.tostring(upCost) + "G")), "gold", canUp, 0.9)
		if (not L.t(isEquippedSel)):
			LobbyUI.button(604, 1052, 96, 58, "판매", "red", true, 1.0)
	else:
		LobbyUI.text("부적 칸이나 가방의 부적을 누르면 장착 · 강화 · 판매할 수 있어요", 20, 1068, 680, "center", 0.88, {1: 0.85, 2: 0.85, 3: 0.95})

func heroTabClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(isInside(x, y, 32, 532, 206, 62)):
		levelUpHero(Account)
		return
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		if L.t(isInside(x, y, sd.get("x"), sd.get("y"), sd.get("w"), sd.get("h"))):
			if (L.t(selectedBagIndex) and L.t(Account.get("inventory").get(L.k(selectedBagIndex)))):
				targetSlotKey = sd.get("key")
				equipFromBag(Account, selectedBagIndex)
				targetSlotKey = null
				return
			var cur = Account.get("equipped").get(L.k(sd.get("key")))
			if L.t(cur):
				selectedSlotKey = sd.get("key")
			else:
				selectedSlotKey = null
			targetSlotKey = sd.get("key")
			selectedBagIndex = null
			return
	var filtered = getFilteredBag(Account)
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(filtered), 10)))
	if L.t(isInside(x, y, 520, 794, 52, 38)):
		if (bagPage > 1):
			bagPage = (bagPage - 1)
		return
	if L.t(isInside(x, y, 652, 794, 52, 38)):
		if (bagPage < maxPage):
			bagPage = (bagPage + 1)
		return
	var startIdx = (((bagPage - 1) * 10) + 1)
	for cell in range(0, int(9) + 1):
		var cx = (16 + (L.mod(cell, 5) * 139))
		var cy = (842 + (L.floor_(L.div(cell, 5)) * 98))
		if L.t(isInside(x, y, cx, cy, 131, 90)):
			var entry = filtered.get(L.k((startIdx + cell)))
			if L.t(entry):
				selectedBagIndex = entry.get("bagIdx")
				selectedSlotKey = null
			return
	var hasSlotItem = ((Account.get("equipped").get(L.k(selectedSlotKey)) != null) if L.t(selectedSlotKey) else selectedSlotKey)
	var hasBagItem = ((Account.get("inventory").get(L.k(selectedBagIndex)) != null) if L.t(selectedBagIndex) else selectedBagIndex)
	if (L.t(hasSlotItem) or L.t(hasBagItem)):
		if L.t(isInside(x, y, 332, 1052, 116, 58)):
			if L.t(hasSlotItem):
				unequipSlot(Account, selectedSlotKey)
			else:
				equipFromBag(Account, selectedBagIndex)
			targetSlotKey = null
		elif L.t(isInside(x, y, 456, 1052, 140, 58)):
			upgradeSelectedItem(Account)
		elif (L.t(hasBagItem) and L.t(isInside(x, y, 604, 1052, 96, 58))):
			sellSelectedBagItem(Account)

func petImgs(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(m_petImgs)):
		m_petImgs = {"il": {}, "th": {}}
		var __it5 = MetaSys.PET_DEFS
		for _u in L.ipairs(__it5):
			var pd = __it5[_u]
			var __it6 = {1: "il", 2: "th"}
			for _u_2 in L.ipairs(__it6):
				var k = __it6[_u_2]
				var path = ("art/pets/" + L.tostring(pd.get("id")) + L.tostring(("_thumb" if (k == "th") else "")) + ".png")
				if L.t(LOV.filesystem_getInfo(path)):
					var __m = L.pcall(Callable(LG, "newImage"), [path])
					var ok = __m[0] if __m.size() > 0 else null
					var im = __m[1] if __m.size() > 1 else null
					if L.t(ok):
						im.setFilter("linear", "linear")
						m_petImgs.get(L.k(k))[L.k(pd.get("id"))] = im
	return m_petImgs

func petCardRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [(14 + ((i - 1) * 140)), PET_CARD_Y, 132, 178]

func selectedPetId(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(petSel) and L.t(MetaSys.PET_BY_ID.get(L.k(petSel)))):
		return petSel
	var eq = (Account.get("equippedPetId") if L.t(Account.get("equippedPetId")) else "")
	if L.t(MetaSys.PET_BY_ID.get(L.k(eq))):
		return eq
	return MetaSys.PET_DEFS.get(1).get("id")

func drawPetTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	MetaSys.init_(Account)
	MetaSys.migratePets(Account)
	var imgs = petImgs()
	var unlocked = MetaSys.petsUnlocked(Account)
	var ownsAny = MetaSys.ownsAnyPet(Account)
	var pid = selectedPetId(Account)
	var pd = MetaSys.PET_BY_ID.get(L.k(pid))
	var prog = Account.get("pets").get(L.k(pid))
	var owned = (prog.get("owned") if (prog != null) else (prog != null))
	var lv = 0
	if L.t(owned):
		lv = (prog.get("level") if L.t(prog.get("level")) else 1)
	var t = LOV.timer_getTime()
	var fh = LG.getFont().getHeight()
	LobbyUI.panel(12, 190, 696, 390)
	LG.setColor(pd.get("color").get(1), pd.get("color").get(2), pd.get("color").get(3), (0.2 + (0.06 * sin((t * 2)))))
	LG.circle("fill", 150, 380, 128)
	var il = imgs.get("il").get(L.k(pid))
	if L.t(il):
		var sc = L.div(300, il.getHeight())
		if (L.t(owned) or (not L.t(ownsAny))):
			LG.setColor(1, 1, 1)
		else:
			LG.setColor(0.45, 0.45, 0.52)
		var bob = (sin((t * 2)) * 3)
		LG.draw(il, 150, (386 + bob), 0, sc, sc, L.div(il.getWidth(), 2), L.div(il.getHeight(), 2))
		LG.setColor(1, 0.82, 0.35)
		LG.setLineWidth(4)
		LG.rectangle("line", (150 - L.div((il.getWidth() * sc), 2)), ((386 + bob) - 150), (il.getWidth() * sc), 300, 10)
		LG.setLineWidth(1)
	LobbyUI.text((L.tostring(pd.get("name")) + "  \"" + L.tostring(pd.get("nick")) + "\""), 286, 206, 410, "left", 1.3, {1: 1, 2: 0.95, 3: 0.75})
	LobbyUI.text(pd.get("role"), 286, 248, 410, "left", 0.95, pd.get("color"))
	for k in range(1, int(MetaSys.PET_MAX) + 1):
		var px = (286 + ((k - 1) * 40))
		var on = (k <= lv)
		LG.setColor(0.08, 0.05, 0.1)
		LG.rectangle("fill", px, 282, 34, 22, 6)
		if L.t(on):
			if (k == MetaSys.PET_MAX):
				LG.setColor(1, 0.55, 0.2)
			else:
				LG.setColor(pd.get("color").get(1), pd.get("color").get(2), pd.get("color").get(3))
			LG.rectangle("fill", (px + 2), 284, 30, 18, 5)
	LobbyUI.text(((L.tostring(lv) + " / " + L.tostring(MetaSys.PET_MAX) + " 단계") if L.t(owned) else "아직 없는 펫"), 286, 310, 400, "left", 0.95, {1: 0.9, 2: 0.9, 3: 0.95})
	var showLv = L.lmax(1, lv)
	var cur = MetaSys.petEffectLines(pid, showLv)
	for k_2 in range(1, int(2) + 1):
		LG.setColor(0.1, 0.07, 0.14, 0.8)
		LG.rectangle("fill", 286, (340 + ((k_2 - 1) * 38)), 408, 32, 8)
		LobbyUI.text(cur.get(k_2), 296, ((356 + ((k_2 - 1) * 38)) - L.div((fh * 0.88), 2)), 260, "left", 0.88, {1: 1, 2: 1, 3: 1})
		if (L.t(owned) and (lv < MetaSys.PET_MAX)):
			var nv = MetaSys.petEffectNext(pid, (lv + 1))
			LobbyUI.text(("다음 " + L.tostring(nv.get(k_2))), 296, ((356 + ((k_2 - 1) * 38)) - L.div((fh * 0.82), 2)), 392, "right", 0.82, {1: 0.45, 2: 1, 3: 0.5})
	var ready10 = ((lv >= MetaSys.PET_MAX) if L.t(owned) else owned)
	LG.setColor((0.35 if L.t(ready10) else 0.2), (0.18 if L.t(ready10) else 0.12), (0.06 if L.t(ready10) else 0.18), 0.9)
	LG.rectangle("fill", 286, 420, 408, 56, 10)
	LG.setColor(1, 0.6, 0.2, ((0.6 + (0.4 * sin((t * 4)))) if L.t(ready10) else 0.5))
	LG.setLineWidth(2)
	LG.rectangle("line", 286, 420, 408, 56, 10)
	LG.setLineWidth(1)
	LobbyUI.text((L.tostring(("★ 전투 참여 중: " if L.t(ready10) else "10단계 전투 참여: ")) + L.tostring(pd.get("lv10"))), 296, (448 - L.div((fh * 0.82), 2)), 392, "left", 0.82, ({1: 1, 2: 0.85, 3: 0.4} if L.t(ready10) else {1: 0.8, 2: 0.75, 3: 0.85}))
	if (not L.t(unlocked)):
		LobbyUI.button(PET_BTN1.get("x"), PET_BTN1.get("y"), ((PET_BTN1.get("w") + PET_BTN2.get("w")) + 12), PET_BTN1.get("h"), ("영웅 Lv." + L.tostring(MetaSys.PET_UNLOCK_HERO_LV) + "에 해금"), "gray", false, 1.0)
	elif (not L.t(ownsAny)):
		LobbyUI.button(PET_BTN1.get("x"), PET_BTN1.get("y"), ((PET_BTN1.get("w") + PET_BTN2.get("w")) + 12), PET_BTN1.get("h"), "이 펫 데려오기 (무료 1마리)", "green", true, 1.05)
	elif L.t(owned):
		var isEq = (Account.get("equippedPetId") == pid)
		LobbyUI.button(PET_BTN1.get("x"), PET_BTN1.get("y"), PET_BTN1.get("w"), PET_BTN1.get("h"), ("함께하는 중" if L.t(isEq) else "데려가기"), ("gray" if L.t(isEq) else "blue"), (not L.t(isEq)), 1.0)
		if (lv >= MetaSys.PET_MAX):
			LobbyUI.button(PET_BTN2.get("x"), PET_BTN2.get("y"), PET_BTN2.get("w"), PET_BTN2.get("h"), "최고 단계", "purple", false, 1.0)
		else:
			var __m = MetaSys.getPetUpgradeCost(prog)
			var rf = __m[0] if __m.size() > 0 else null
			var rg = __m[1] if __m.size() > 1 else null
			var can = (((Account.get("petFood") if L.t(Account.get("petFood")) else 0) >= rf) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= rg))
			LobbyUI.button(PET_BTN2.get("x"), PET_BTN2.get("y"), PET_BTN2.get("w"), PET_BTN2.get("h"), ("먹이 " + L.tostring(rf) + "개 · " + L.tostring(rg) + "G"), "gold", can, 0.88)
	else:
		LobbyUI.button(PET_BTN1.get("x"), PET_BTN1.get("y"), ((PET_BTN1.get("w") + PET_BTN2.get("w")) + 12), PET_BTN1.get("h"), "상점의 펫 알에서 얻을 수 있어요", "gray", false, 0.9)
	LobbyUI.text(("펫 먹이 " + L.tostring((Account.get("petFood") if L.t(Account.get("petFood")) else 0)) + "개"), 286, 252, 408, "right", 0.85, {1: 1, 2: 0.85, 3: 0.5})
	var __it7 = MetaSys.PET_DEFS
	for i in L.ipairs(__it7):
		var p = __it7[i]
		var __m_2 = petCardRect(i)
		var cx = __m_2[0] if __m_2.size() > 0 else null
		var cy = __m_2[1] if __m_2.size() > 1 else null
		var cw = __m_2[2] if __m_2.size() > 2 else null
		var ch = __m_2[3] if __m_2.size() > 3 else null
		var pr = Account.get("pets").get(L.k(p.get("id")))
		var has = (pr.get("owned") if (pr != null) else (pr != null))
		var sel = (p.get("id") == pid)
		LG.setColor(0, 0, 0, 0.4)
		LG.rectangle("fill", (cx + 2), (cy + 5), cw, ch, 14)
		LG.setColor(0.18, 0.12, 0.22)
		LG.rectangle("fill", cx, cy, cw, ch, 14)
		LG.setColor((p.get("color").get(1) * 0.6), (p.get("color").get(2) * 0.6), (p.get("color").get(3) * 0.6))
		LG.rectangle("fill", (cx + 6), (cy + 6), (cw - 12), 118, 10)
		var th = imgs.get("th").get(L.k(p.get("id")))
		if L.t(th):
			if (L.t(has) or (not L.t(ownsAny))):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.35, 0.35, 0.42)
			LG.draw(th, (cx + 8), (cy + 8), 0, L.div((cw - 16), th.getWidth()), L.div(114, th.getHeight()))
		LG.setColor((1 if L.t(sel) else 0.85), (0.9 if L.t(sel) else 0.65), (0.4 if L.t(sel) else 0.25))
		LG.setLineWidth((4 if L.t(sel) else 2))
		LG.rectangle("line", cx, cy, cw, ch, 14)
		LG.setLineWidth(1)
		LobbyUI.text(p.get("name"), cx, (cy + 128), cw, "center", 0.8, {1: 1, 2: 1, 3: 1})
		var sub = "미보유"
		if L.t(has):
			sub = (L.tostring((pr.get("level") if L.t(pr.get("level")) else 1)) + "단계")
		LobbyUI.text(sub, cx, (cy + 152), cw, "center", 0.8, ({1: 0.45, 2: 1, 3: 0.5} if L.t(has) else {1: 0.6, 2: 0.6, 3: 0.68}))
		if (L.t(has) and (Account.get("equippedPetId") == p.get("id"))):
			LobbyUI.icon("check", ((cx + cw) - 32), (cy - 6), 34)
		if (L.t(has) and ((pr.get("level") if L.t(pr.get("level")) else 1) >= MetaSys.PET_MAX)):
			LG.setColor(1, 0.55, 0.2)
			LG.rectangle("fill", (cx + 8), (cy + 8), 54, 22, 8)
			LobbyUI.text("전투", (cx + 8), ((cy + 19) - L.div((fh * 0.72), 2)), 54, "center", 0.72)
	LobbyUI.panel(12, 800, 696, 312, "dark")
	LobbyUI.text("펫 안내", 40, 826, 640, "left", 1.1, {1: 1, 2: 0.86, 3: 0.45})
	var lines = {1: "· 데려간 펫 1마리의 보너스가 전투에 적용돼요.", 2: "· 1~9단계: 일꾼이나 특정 유닛을 강하게 만들어요.", 3: "· 10단계: 보너스는 그대로, 펫이 전투에 직접 나가요.", 4: "   (성 옆에서 출격 · 쓰러지면 20초 뒤 다시 나와요)", 5: "· 단계를 올리려면 펫 먹이와 골드가 필요해요.", 6: "· 펫 먹이와 펫 알은 상점에서 살 수 있어요."}
	for k_3 in L.ipairs(lines):
		var ln = lines[k_3]
		LobbyUI.text(ln, 40, (866 + ((k_3 - 1) * 36)), 640, "left", 0.88, {1: 0.92, 2: 0.9, 3: 0.95})
	if (not L.t(unlocked)):
		LobbyUI.text(("지금 영웅 Lv." + L.tostring((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)) + " → Lv." + L.tostring(MetaSys.PET_UNLOCK_HERO_LV) + "가 되면 펫 1마리를 무료로 골라요!"), 40, 1086, 640, "left", 0.85, {1: 1, 2: 0.75, 3: 0.4})

func petTabClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __it8 = MetaSys.PET_DEFS
	for i in L.ipairs(__it8):
		var p = __it8[i]
		var __m = petCardRect(i)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		if L.t(isInside(x, y, cx, cy, cw, ch)):
			petSel = p.get("id")
			return
	if (not L.t(MetaSys.petsUnlocked(Account))):
		if L.t(isInside(x, y, PET_BTN1.get("x"), PET_BTN1.get("y"), ((PET_BTN1.get("w") + PET_BTN2.get("w")) + 12), PET_BTN1.get("h"))):
			setToast(("펫은 영웅 Lv." + L.tostring(MetaSys.PET_UNLOCK_HERO_LV) + "에 해금돼요!"), {1: 1, 2: 0.65, 3: 0.45}, 2.4)
		return
	var pid = selectedPetId(Account)
	var prog = Account.get("pets").get(L.k(pid))
	if (not L.t(MetaSys.ownsAnyPet(Account))):
		if L.t(isInside(x, y, PET_BTN1.get("x"), PET_BTN1.get("y"), ((PET_BTN1.get("w") + PET_BTN2.get("w")) + 12), PET_BTN1.get("h"))):
			MetaSys.claimFreePet(Account, pid)
			toastMsg = (MetaSys.toastMsg if L.t(MetaSys.toastMsg) else toastMsg)
			toastColor = (MetaSys.toastColor if L.t(MetaSys.toastColor) else toastColor)
			toastTimer = 3.0
		return
	if (L.t(prog) and L.t(prog.get("owned"))):
		if (L.t(isInside(x, y, PET_BTN1.get("x"), PET_BTN1.get("y"), PET_BTN1.get("w"), PET_BTN1.get("h"))) and (Account.get("equippedPetId") != pid)):
			MetaSys.equipPet(Account, pid)
		elif L.t(isInside(x, y, PET_BTN2.get("x"), PET_BTN2.get("y"), PET_BTN2.get("w"), PET_BTN2.get("h"))):
			MetaSys.levelUpPet(Account, pid)
		else:
			return
		toastMsg = (MetaSys.toastMsg if L.t(MetaSys.toastMsg) else toastMsg)
		toastColor = (MetaSys.toastColor if L.t(MetaSys.toastColor) else toastColor)
		toastTimer = 2.8

func drawHeroSelectTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var curHero = HeroRoster.getSelectedHero(Account)
	App.UI_drawPanel(18, 136, 684, 70, 14, {1: 0.08, 2: 0.12, 3: 0.2, 4: 0.95}, {1: curHero.get("color").get(1), 2: curHero.get("color").get(2), 3: curHero.get("color").get(3), 4: 0.85}, 1.8)
	LG.setColor(1.0, 0.92, 0.45)
	LG.printf(("보유 영웅 선택 — 현재 출전: " + L.tostring(curHero.get("name")) + " (" + L.tostring(curHero.get("skillName")) + ")"), 26, 148, 668, "center", 0, 1.08, 1.08)
	LG.setColor(0.8, 0.9, 0.98)
	LG.printf("영웅을 교체하면 전장 유닛 8종(기본 5종 + 특수 3종)과 영웅 고유 스킬이 모두 변경됩니다!", 26, 178, 668, "center")
	var __it9 = HeroRoster.ORDER
	for i in L.ipairs(__it9):
		var hid = __it9[i]
		var h = HeroRoster.HEROES.get(L.k(hid))
		var y = (222 + ((i - 1) * 194))
		var owned = ((Account.get("ownedHeroes").get(L.k(hid)) == true) if L.t(Account.get("ownedHeroes")) else Account.get("ownedHeroes"))
		var selected = (Account.get("selectedHeroId") == hid)
		var u = h.get("units")
		App.UI_drawPanel(18, y, 684, 180, 16, ({1: 0.11, 2: 0.16, 3: 0.26, 4: 0.98} if L.t(selected) else {1: 0.08, 2: 0.11, 3: 0.17, 4: 0.94}), ({1: 1.0, 2: 0.92, 3: 0.35, 4: 1.0} if L.t(selected) else {1: h.get("color").get(1), 2: h.get("color").get(2), 3: h.get("color").get(3), 4: (0.85 if L.t(owned) else 0.35)}), (2.5 if L.t(selected) else 1.6))
		var art = (_assets.get("heroArt").get(L.k(hid)) if (L.t(_assets) and L.t(_assets.get("heroArt"))) else (_assets.get("heroArt") if L.t(_assets) else _assets))
		if (L.t(art) and L.t(art.get("full"))):
			var __m = art.get("full").getDimensions()
			var iw = __m[0] if __m.size() > 0 else null
			var ih = __m[1] if __m.size() > 1 else null
			var sc = L.lmax(L.div(102, iw), L.div(144, ih))
			var __lf10 = func(_x1 = null, _x2 = null, _x3 = null):
				LG.rectangle("fill", 32, (y + 18), 102, 144, 12)
			LG.stencil(__lf10, "replace", 1)
			LG.setStencilTest("greater", 0)
			if L.t(owned):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.35, 0.35, 0.4)
			LG.draw(art.get("full"), ((32 + 51) - L.div((iw * sc), 2)), (y + 18), 0, sc, sc)
			LG.setStencilTest()
			LG.setColor(0, 0, 0, 0.6)
			LG.rectangle("fill", 32, (y + 136), 102, 26, 0)
			LG.setColor(h.get("color").get(1), h.get("color").get(2), h.get("color").get(3), (1.0 if L.t(owned) else 0.45))
			LG.rectangle("line", 32, (y + 18), 102, 144, 12)
			LG.setColor(1, 1, 1)
			LG.printf(("출전 중" if L.t(selected) else ("보유" if L.t(owned) else "잠김")), 32, (y + 141), 102, "center")
		else:
			LG.setColor(h.get("color").get(1), h.get("color").get(2), h.get("color").get(3), (0.26 if L.t(owned) else 0.12))
			LG.rectangle("fill", 32, (y + 18), 102, 144, 12)
			LG.setColor(h.get("color").get(1), h.get("color").get(2), h.get("color").get(3), (1.0 if L.t(owned) else 0.45))
			LG.rectangle("line", 32, (y + 18), 102, 144, 12)
			LG.printf(("출전 중" if L.t(selected) else ("보유" if L.t(owned) else "잠김")), 32, (y + 74), 102, "center", 0, 1.1, 1.1)
		LG.setColor(h.get("color").get(1), h.get("color").get(2), h.get("color").get(3))
		LG.lprint((L.tostring(h.get("name")) + "  ·  " + L.tostring(h.get("title"))), 150, (y + 16), 0, 1.15, 1.15)
		LG.setColor(1.0, 0.92, 0.5)
		LG.lprint(("고유 스킬 [" + L.tostring(h.get("skillName")) + "]: " + L.tostring(h.get("skillDesc"))), 150, (y + 48))
		LG.setColor(0.84, 0.92, 1.0)
		LG.printf(("기본: " + L.tostring(u.get("Knight").get("name")) + "(→" + L.tostring(u.get("Swordsman").get("name")) + "/" + L.tostring(u.get("Berserker").get("name")) + ") · " + L.tostring(u.get("Lancer").get("name")) + "(→" + L.tostring(u.get("Horseman").get("name")) + ") · " + L.tostring(u.get("Archer").get("name")) + " · " + L.tostring(u.get("Mage").get("name")) + " · " + L.tostring(u.get("King").get("name"))), 150, (y + 76), 354, "left")
		LG.setColor(0.58, 1.0, 0.8)
		LG.printf(("특수: " + L.tostring(u.get("Special1").get("name")) + " · " + L.tostring(u.get("Special2").get("name"))), 150, (y + 122), 354, "left")
		if L.t(selected):
			App.UI_drawButton(516, (y + 54), 168, 72, "출전 중 ★", {1: 0.18, 2: 0.58, 3: 0.36}, {1: 1, 2: 1, 3: 1}, false, true, 12, 1.1)
		elif L.t(owned):
			App.UI_drawButton(516, (y + 54), 168, 72, "영웅 선택", {1: 0.2, 2: 0.52, 3: 0.86}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(516, (y + 54), 168, 72, true), false, 12, 1.1)
		else:
			var costTxt = (("상점 " + L.tostring(h.get("unlockCost")) + "보석") if (h.get("unlockCurrency") == "gems") else ("상점 " + L.tostring(h.get("unlockCost")) + "G"))
			App.UI_drawButton(516, (y + 54), 168, 72, ("미보유\n(" + L.tostring(costTxt) + ")"), {1: 0.22, 2: 0.25, 3: 0.34}, {1: 0.78, 2: 0.84, 3: 0.94}, false, true, 12)

func drawUnitsTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var curHero = HeroRoster.getSelectedHero(Account)
	App.UI_drawPanel(18, 136, 684, 64, 14, {1: 0.08, 2: 0.12, 3: 0.2, 4: 0.95}, {1: curHero.get("color").get(1), 2: curHero.get("color").get(2), 3: curHero.get("color").get(3), 4: 0.75}, 1.5)
	LG.setColor(1.0, 0.92, 0.45)
	LG.printf((L.tostring(curHero.get("name")) + " 병력 영구 레벨업 (전투 승리 보상 상자에서 유닛 카드 획득)"), 26, 148, 668, "center", 0, 1.02, 1.02)
	LG.setColor(0.75, 0.88, 0.98)
	LG.printf(("특수 유닛(" + L.tostring(curHero.get("units").get("Special1").get("name")) + " · " + L.tostring(curHero.get("units").get("Special2").get("name")) + ")과 전직은 전장 건설 카드로 해금됩니다."), 26, 174, 668, "center")
	for i in L.ipairs(UNIT_DEFS):
		var ud = UNIT_DEFS[i]
		var y = (216 + ((i - 1) * 192))
		var prog = Account.get("unitProgress").get(L.k(ud.get("id")))
		var fSpec = curHero.get("units").get(L.k(ud.get("id")))
		var displayName = (fSpec.get("name") if L.t(fSpec) else ud.get("name"))
		var __m = getUnitLevelUpCost(prog)
		var reqCards = __m[0] if __m.size() > 0 else null
		var reqGold = __m[1] if __m.size() > 1 else null
		var canUp = ((prog.get("cards") >= reqCards) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= reqGold))
		App.UI_drawPanel(18, y, 684, 176, 16, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.96}, {1: ud.get("color").get(1), 2: ud.get("color").get(2), 3: ud.get("color").get(3), 4: 0.85}, 2)
		LG.setColor(ud.get("color").get(1), ud.get("color").get(2), ud.get("color").get(3), 0.24)
		LG.rectangle("fill", 32, (y + 18), 108, 140, 12)
		LG.setColor(ud.get("color").get(1), ud.get("color").get(2), ud.get("color").get(3))
		LG.rectangle("line", 32, (y + 18), 108, 140, 12)
		LG.printf(("Lv." + L.tostring(prog.get("level"))), 32, (y + 48), 108, "center", 0, 1.4, 1.4)
		LG.setColor(1, 1, 1)
		LG.printf(displayName, 34, (y + 102), 104, "center")
		LG.setColor(ud.get("color").get(1), ud.get("color").get(2), ud.get("color").get(3))
		LG.lprint((L.tostring(displayName) + "  (" + L.tostring(ud.get("role")) + ")"), 158, (y + 22), 0, 1.15, 1.15)
		var extra = (prog.get("level") - 1)
		LG.setColor(0.88, 0.95, 1.0)
		LG.lprint(L.format("현재 보너스: 체력 +%d%%  |  공격력 +%d  |  방어력 +%d", [(extra * ud.get("hpPctPerLv")), (extra * ud.get("atkPerLv")), (extra * ud.get("defPerLv"))]), 158, (y + 58))
		LG.setColor(0.62, 1.0, 0.78)
		LG.lprint(L.format("다음 레벨업: 체력 +%d%%  ·  공격력 +%d  ·  방어력 +%d", [ud.get("hpPctPerLv"), ud.get("atkPerLv"), ud.get("defPerLv")]), 158, (y + 84))
		var ratio = L.lmax(0, L.lmin(1, L.div(prog.get("cards"), L.lmax(1, reqCards))))
		LG.setColor(0.05, 0.08, 0.14)
		LG.rectangle("fill", 158, (y + 122), 290, 22, 8)
		LG.setColor(ud.get("color").get(1), ud.get("color").get(2), ud.get("color").get(3), 0.9)
		LG.rectangle("fill", 158, (y + 122), (290 * ratio), 22, 8)
		LG.setColor(1, 1, 1)
		LG.printf(("카드  " + L.tostring(prog.get("cards")) + " / " + L.tostring(reqCards) + "장"), 158, (y + 125), 290, "center")
		App.UI_drawButton(470, (y + 56), 212, 86, ("레벨업\n(" + L.tostring(reqGold) + "G)"), {1: 0.92, 2: 0.66, 3: 0.14}, {1: 0.12, 2: 0.07, 3: 0.01}, (App.UI_isHovered(470, (y + 56), 212, 86, true) if L.t(canUp) else canUp), (not L.t(canUp)), 14, 1.1)

func drawSkillTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var hb = getHeroBonuses(Account)
	var icons = (skillIcons if L.t(skillIcons) else {})
	var rows = {1: {"icon": icons.get("aoe"), "name": "영웅 광역 마법", "color": {1: 1.0, 2: 0.82, 3: 0.35}, "desc": ("전장 아무 곳이나 눌러 범위 피해\n피해 " + L.tostring((35 + hb.get("aoePower"))) + " · 반경 " + L.tostring((120 + hb.get("aoeRadius"))) + " · 재사용 " + L.tostring(L.format("%.1f", [L.lmax(9, (15 - hb.get("cdReduce")))])) + "초")}, 2: {"icon": icons.get("king"), "name": "영웅의 돌격", "color": {1: 1.0, 2: 0.55, 3: 0.4}, "desc": "영웅 출격 후 사용 · 영웅 주변 아군 6초 광폭화\n공격 속도·이동 속도 증가 · 재사용 18초"}, 3: {"icon": icons.get("fire"), "name": "마법사: 불 속성", "color": {1: 1.0, 2: 0.5, 3: 0.25}, "desc": "적중한 적에게 화상 지속 피해\n폭발 + 불꽃 이펙트"}, 4: {"icon": icons.get("ice"), "name": "마법사: 물 속성", "color": {1: 0.45, 2: 0.8, 3: 1.0}, "desc": "적중한 적의 이동·공격 속도 둔화\n물보라 이펙트"}, 5: {"icon": icons.get("wind"), "name": "마법사: 바람 속성", "color": {1: 0.4, 2: 0.95, 3: 0.8}, "desc": "공격력 증가 · 사거리 +45 · 범위 +1\n회오리 이펙트"}}
	for i in L.ipairs(rows):
		var r = rows[i]
		var y = (146 + ((i - 1) * 166))
		App.UI_drawPanel(24, y, 672, 150, 14, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.96}, {1: r.get("color").get(1), 2: r.get("color").get(2), 3: r.get("color").get(3), 4: 0.85}, 1.6)
		if L.t(r.get("icon")):
			LG.setColor(1, 1, 1)
			LG.draw(r.get("icon"), 44, (y + 17), 0, L.div(116, r.get("icon").getWidth()), L.div(116, r.get("icon").getHeight()))
		LG.setColor(r.get("color").get(1), r.get("color").get(2), r.get("color").get(3))
		LG.lprint(r.get("name"), 182, (y + 22), 0, 1.3, 1.3)
		LG.setColor(0.88, 0.93, 1.0)
		LG.printf(r.get("desc"), 182, (y + 64), 490, "left")

func drawChestTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var chests = (Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)
	App.UI_drawPanel(18, 136, 684, 340, 18, {1: 0.09, 2: 0.12, 3: 0.2, 4: 0.96}, {1: 1.0, 2: 0.82, 3: 0.25, 4: 0.9}, 2)
	var tnow = LOV.timer_getTime()
	var pulse = ((0.22 + (0.12 * sin((tnow * 4)))) if (chests > 0) else 0.06)
	LG.setColor(1.0, 0.8, 0.2, pulse)
	LG.circle("fill", 360, 238, 92)
	var cimg = LobbyUI.chestImg
	if ((chestAnimTimer > 0) and L.t(LobbyUI.chestOpenImg)):
		cimg = LobbyUI.chestOpenImg
	if L.t(cimg):
		var iw = cimg.getWidth()
		var sc = L.div(170, iw)
		var bob = ((sin((tnow * 3)) * 4) if ((chests > 0) and (chestAnimTimer <= 0)) else 0)
		if (chestAnimTimer > 0):
			sc = (sc * (1 + (0.12 * L.div(chestAnimTimer, 0.65))))
		if ((chests > 0) or (chestAnimTimer > 0)):
			LG.setColor(1, 1, 1, 1)
		else:
			LG.setColor(0.6, 0.6, 0.6, 1)
		LG.draw(cimg, 360, (236 + bob), 0, sc, sc, L.div(iw, 2), L.div(cimg.getHeight(), 2))
	LG.setColor(1.0, 0.92, 0.45)
	LG.printf(("보유 승리 보상 상자: " + L.tostring(chests) + "개"), 36, 318, L.div(648, 1.25), "center", 0, 1.25, 1.25)
	LG.setColor(0.84, 0.92, 0.98)
	LG.printf("승리하면 상자 1개 · 열면 골드 + 영웅카드 + 유닛카드 2종 + 부적", 36, 356, 648, "center")
	App.UI_drawButton(200, 396, 320, 62, ("상자 열기 (5가지 보상 획득!)" if (chests > 0) else "보유 상자 없음 (전투 승리 필요)"), {1: 0.94, 2: 0.68, 3: 0.12}, {1: 0.12, 2: 0.07, 3: 0.01}, (App.UI_isHovered(200, 396, 320, 62, true) if (chests > 0) else (chests > 0)), (chests <= 0), 14, 1.15)
	App.UI_drawPanel(18, 496, 684, 700, 18, {1: 0.07, 2: 0.1, 3: 0.16, 4: 0.95}, {1: 0.48, 2: 0.78, 3: 1.0, 4: 0.65}, 1.5)
	LG.setColor(1.0, 0.92, 0.45)
	LG.printf("획득 보상 내역 (1상자 · 총 5가지 보상)", 28, 514, L.div(664, 1.15), "center", 0, 1.15, 1.15)
	if L.t(lastOpenedRewards):
		for i in L.ipairs(lastOpenedRewards):
			var rw = lastOpenedRewards[i]
			var ry = (562 + ((i - 1) * 118))
			var glow = (L.div(chestAnimTimer, 0.65) if (chestAnimTimer > 0) else 0)
			App.UI_drawPanel(42, ry, 636, 102, 14, {1: (0.1 + (glow * 0.12)), 2: (0.14 + (glow * 0.12)), 3: (0.22 + (glow * 0.1)), 4: 0.96}, {1: rw.get("color").get(1), 2: rw.get("color").get(2), 3: rw.get("color").get(3), 4: 0.95}, 2)
			LG.setColor(rw.get("color").get(1), rw.get("color").get(2), rw.get("color").get(3), 0.25)
			LG.rectangle("fill", 44, (ry + 2), 168, 98, 12)
			LG.setColor(rw.get("color").get(1), rw.get("color").get(2), rw.get("color").get(3))
			LG.printf(rw.get("tag"), 50, (ry + 42), 156, "center")
			LG.setColor(1, 1, 1)
			LG.lprint(rw.get("title"), 230, (ry + 24), 0, 1.25, 1.25)
			LG.setColor(0.8, 0.9, 0.98)
			LG.lprint(rw.get("desc"), 230, (ry + 62))
	else:
		LG.setColor(0.68, 0.78, 0.9)
		LG.printf("위의 [상자 열기] 버튼을 누르면\n골드 · 영웅 카드 · 유닛 카드 2종 · 부적 1개 등\n총 5가지 보상이 이곳에 공개됩니다!", 48, 780, 624, "center", 0, 1.1, 1.1)

func tabList(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var petLabel = "펫"
	if (not L.t(MetaSys.petsUnlocked(Account))):
		petLabel = ("펫 (Lv." + L.tostring(MetaSys.PET_UNLOCK_HERO_LV) + ")")
	return {1: {"id": "hero", "label": "영웅 · 부적"}, 2: {"id": "pet", "label": petLabel}, 3: {"id": "chest", "label": ("보상 상자 (" + L.tostring((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)) + ")")}}

func draw_(Account = null, UI = null, Assets = null, PortraitW = null, PortraitH = null, _x1 = null, _x2 = null, _x3 = null):
	_assets = Assets
	init_(Account)
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LobbyUI.drawScreenBg()
	if L.t(migrateMsg):
		setToast(migrateMsg, {1: 1.0, 2: 0.88, 3: 0.4}, 4.0)
		migrateMsg = null
	UI["lobbyStyle"] = true
	if (activeTab == "hero"):
		drawHeroGearTab(Account, UI, Assets)
	elif (activeTab == "pet"):
		drawPetTab(Account, UI)
	LG.push()
	LG.translate(CX, CY)
	LG.scale(CS, CS)
	LG.translate(0, (-130))
	if (activeTab == "select"):
		drawHeroSelectTab(Account, UI)
	elif ((activeTab == "hero") or (activeTab == "pet")):
		pass
	elif (activeTab == "units"):
		drawUnitsTab(Account, UI)
	elif (activeTab == "skill"):
		drawSkillTab(Account, UI)
	else:
		drawChestTab(Account, UI)
	LG.pop()
	UI["lobbyStyle"] = false
	LobbyUI.drawTopBar(Account)
	var at = activeTab
	if ((at != "chest") and (at != "pet")):
		at = "hero"
	LobbyUI.drawTabs(tabList(Account), at)
	if (toastTimer > 0):
		var a = L.lmin(1, toastTimer)
		LG.setColor(0.08, 0.06, 0.12, (0.92 * a))
		LG.rectangle("fill", 40, 1040, 640, 56, 14)
		LG.setColor(1, 0.82, 0.35, (0.8 * a))
		LG.setLineWidth(2)
		LG.rectangle("line", 40, 1040, 640, 56, 14)
		LG.setLineWidth(1)
		var fh = LG.getFont().getHeight()
		LobbyUI.text(toastMsg, 52, (1068 - L.div(fh, 2)), 616, "center", 1.0, {1: toastColor.get(1), 2: toastColor.get(2), 3: toastColor.get(3), 4: a})
	LG.pop()

func mousepressed(x = null, y = null, button = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (button != 1):
		return
	init_(Account)
	var t = LobbyUI.tabHit(tabList(Account), x, y)
	if L.t(t):
		activeTab = t
		return
	if (y < LobbyUI.SCREEN_TOP):
		return
	if (activeTab == "hero"):
		heroTabClick(Account, x, y)
		return
	if (activeTab == "pet"):
		petTabClick(Account, x, y)
		return
	x = L.div((x - CX), CS)
	y = (L.div((y - CY), CS) + 130)
	if (activeTab == "select"):
		var __it11 = HeroRoster.ORDER
		for i in L.ipairs(__it11):
			var hid = __it11[i]
			var yRow = (222 + ((i - 1) * 194))
			if L.t(isInside(x, y, 516, (yRow + 54), 168, 72)):
				if (L.t(Account.get("ownedHeroes")) and L.t(Account.get("ownedHeroes").get(L.k(hid)))):
					HeroRoster.selectHero(Account, hid)
					var h = HeroRoster.getHero(hid)
					setToast(("출전 영웅을 [" + L.tostring(h.get("name")) + "]으로 변경했습니다! 전용 유닛·스킬이 적용됩니다."), h.get("color"), 2.8)
				else:
					setToast("미보유 영웅입니다. 하단 [상점 → 영웅 상점]에서 먼저 해금해 주세요!", {1: 1.0, 2: 0.65, 3: 0.45}, 2.6)
				return
	elif (activeTab == "units"):
		for i_2 in L.ipairs(UNIT_DEFS):
			var ud = UNIT_DEFS[i_2]
			var yRow_2 = (216 + ((i_2 - 1) * 192))
			if L.t(isInside(x, y, 470, (yRow_2 + 56), 212, 86)):
				levelUpUnit(Account, ud.get("id"))
				return
	elif (activeTab == "chest"):
		if L.t(isInside(x, y, 200, 396, 320, 62)):
			openOneChest(Account)
			return

func keypressed(key = null, _x1 = null, _x2 = null, _x3 = null):
	if (key == "escape"):
		closeScreen()
		return true
	return false

