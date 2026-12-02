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
	SLOT_DEFS = {1: {"key": "helmet", "label": "헬멧", "short": "투구", "kind": "helmet", "group": "gear", "x": 22, "y": 136, "w": 86, "h": 84}, 2: {"key": "armor", "label": "갑옷", "short": "갑옷", "kind": "armor", "group": "gear", "x": 22, "y": 228, "w": 86, "h": 84}, 3: {"key": "gloves", "label": "장갑", "short": "장갑", "kind": "gloves", "group": "gear", "x": 22, "y": 320, "w": 86, "h": 84}, 4: {"key": "pants", "label": "바지", "short": "바지", "kind": "pants", "group": "gear", "x": 22, "y": 412, "w": 86, "h": 84}, 5: {"key": "weapon", "label": "무기", "short": "무기", "kind": "weapon", "group": "gear", "x": 138, "y": 416, "w": 136, "h": 76}, 6: {"key": "boots", "label": "신발", "short": "신발", "kind": "boots", "group": "gear", "x": 292, "y": 416, "w": 136, "h": 76}, 7: {"key": "shield", "label": "방패", "short": "방패", "kind": "shield", "group": "gear", "x": 446, "y": 416, "w": 136, "h": 76}, 8: {"key": "earring1", "label": "귀걸이(좌)", "short": "귀걸이1", "kind": "earring", "group": "accessory", "x": 612, "y": 136, "w": 86, "h": 84}, 9: {"key": "earring2", "label": "귀걸이(우)", "short": "귀걸이2", "kind": "earring", "group": "accessory", "x": 612, "y": 228, "w": 86, "h": 84}, 10: {"key": "ring1", "label": "반지(좌)", "short": "반지1", "kind": "ring", "group": "accessory", "x": 612, "y": 320, "w": 86, "h": 84}, 11: {"key": "ring2", "label": "반지(우)", "short": "반지2", "kind": "ring", "group": "accessory", "x": 612, "y": 412, "w": 86, "h": 84}, 12: {"key": "talisman1", "label": "부적 1", "short": "부적1", "kind": "talisman", "group": "talisman", "x": 138, "y": 504, "w": 136, "h": 68}, 13: {"key": "talisman2", "label": "부적 2", "short": "부적2", "kind": "talisman", "group": "talisman", "x": 292, "y": 504, "w": 136, "h": 68}, 14: {"key": "talisman3", "label": "부적 3", "short": "부적3", "kind": "talisman", "group": "talisman", "x": 446, "y": 504, "w": 136, "h": 68}}
	SLOT_BY_KEY = {}
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		SLOT_BY_KEY[L.k(sd.get("key"))] = sd
	MAX_ITEM_LEVEL = 10
	KIND_META = {"helmet": {"label": "헬멧", "group": "gear", "names": {1: "철제 투구", 2: "수호자의 투구", 3: "왕실 강철 헬멧", 4: "태양왕의 왕관"}, "statKey": "armyHpPct", "statLabel": "아군 체력", "baseVal": 3, "perLv": 1, "unit": "%"}, "armor": {"label": "갑옷", "group": "gear", "names": {1: "가죽 흉갑", 2: "기사의 판금갑", 3: "용비늘 갑옷", 4: "불멸의 성갑"}, "statKey": "armyHpPct", "statLabel": "아군 체력", "baseVal": 4, "perLv": 1.5, "unit": "%"}, "gloves": {"label": "장갑", "group": "gear", "names": {1: "전투 장갑", 2: "강철 건틀릿", 3: "폭풍의 장갑", 4: "파괴자의 건틀릿"}, "statKey": "armyAtkPct", "statLabel": "아군 공격력", "baseVal": 3, "perLv": 1, "unit": "%"}, "pants": {"label": "바지", "group": "gear", "names": {1: "천 경갑바지", 2: "철판 각반", 3: "성기사의 바지", 4: "신성의 전투바지"}, "statKey": "aoeRadius", "statLabel": "광역 반경", "baseVal": 5, "perLv": 2, "unit": ""}, "boots": {"label": "신발", "group": "gear", "names": {1: "가죽 장화", 2: "질풍의 부츠", 3: "기마대의 군화", 4: "번개걸음 신발"}, "statKey": "heroSpeed", "statLabel": "영웅 이속", "baseVal": 10, "perLv": 4, "unit": ""}, "weapon": {"label": "무기", "group": "gear", "names": {1: "강철 장검", 2: "룬 마법검", 3: "영웅의 대검", 4: "성광의 엑스칼리버"}, "statKey": "aoePower", "statLabel": "광역 피해", "baseVal": 8, "perLv": 3, "unit": ""}, "shield": {"label": "방패", "group": "gear", "names": {1: "참나무 방패", 2: "철벽 방패", 3: "왕실 문장방패", 4: "이지스의 수호방패"}, "statKey": "armyDef", "statLabel": "아군 방어력", "baseVal": 1, "perLv": 0.5, "unit": ""}, "earring": {"label": "귀걸이", "group": "accessory", "names": {1: "은빛 귀걸이", 2: "마력 수정귀걸이", 3: "청풍의 귀걸이", 4: "현자의 성석귀걸이"}, "statKey": "cdReduce", "statLabel": "쿨타임 단축", "baseVal": 0.3, "perLv": 0.1, "unit": "s"}, "ring": {"label": "반지", "group": "accessory", "names": {1: "구리 반지", 2: "루비 전투반지", 3: "왕의 인장반지", 4: "불사조의 반지"}, "statKey": "aoePower", "statLabel": "광역 피해", "baseVal": 5, "perLv": 2, "unit": ""}, "talisman": {"label": "부적", "group": "talisman", "names": {1: "수호 부적", 2: "전승의 부적", 3: "용맹의 성부적", 4: "고대 신수의 부적"}, "statKey": "armyAtkPct", "statLabel": "아군 공격력", "baseVal": 3, "perLv": 1, "unit": "%"}}
	BONUS_CAPS = {"aoePower": 150, "aoeRadius": 70, "heroSpeed": 120, "cdReduce": 4.0, "armyAtkPct": 80, "armyHpPct": 80, "armyDef": 10}
	KIND_ORDER = {1: "helmet", 2: "armor", 3: "gloves", 4: "pants", 5: "boots", 6: "weapon", 7: "shield", 8: "earring", 9: "ring", 10: "talisman"}
	RARITY = {"common": {"label": "일반", "mult": 1.0, "color": {1: 0.65, 2: 0.72, 3: 0.8}, "bg": {1: 0.14, 2: 0.17, 3: 0.24}, "sell": 40}, "rare": {"label": "희귀", "mult": 1.25, "color": {1: 0.32, 2: 0.72, 3: 1.0}, "bg": {1: 0.1, 2: 0.2, 3: 0.34}, "sell": 85}, "epic": {"label": "영웅", "mult": 1.55, "color": {1: 0.78, 2: 0.44, 3: 1.0}, "bg": {1: 0.2, 2: 0.12, 3: 0.32}, "sell": 150}, "legendary": {"label": "전설", "mult": 1.9, "color": {1: 1.0, 2: 0.82, 3: 0.22}, "bg": {1: 0.28, 2: 0.2, 3: 0.08}, "sell": 280}}
	UNIT_DEFS = {1: {"id": "Knight", "name": "전사 (검사·광전사)", "role": "근접 전위 · 전직 가능", "color": {1: 0.42, 2: 0.78, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 1}, 2: {"id": "Lancer", "name": "창병 (기마병)", "role": "중거리 근접 · 전직 가능", "color": {1: 0.6, 2: 0.72, 3: 0.98}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}, 3: {"id": "Archer", "name": "궁수", "role": "원거리 사수", "color": {1: 0.34, 2: 0.9, 3: 0.5}, "hpPctPerLv": 7, "atkPerLv": 2, "defPerLv": 0}, 4: {"id": "Mage", "name": "마법사", "role": "속성 광역 마법", "color": {1: 0.78, 2: 0.48, 3: 1.0}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 5: {"id": "King", "name": "왕", "role": "최종 유닛 · 아군 오라", "color": {1: 1.0, 2: 0.84, 3: 0.28}, "hpPctPerLv": 9, "atkPerLv": 4, "defPerLv": 1}}
	EXTRA_UNITS = {1: {"id": "Swordsman", "name": "검사", "role": "방어형 근접 · 전사 전직", "color": {1: 0.55, 2: 0.7, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 1}, 2: {"id": "Berserker", "name": "광전사", "role": "공격형 근접 · 전사 전직", "color": {1: 0.95, 2: 0.45, 3: 0.35}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 3: {"id": "Horseman", "name": "기마병", "role": "정예 기병 · 창병 전직", "color": {1: 1.0, 2: 0.78, 3: 0.3}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}, 4: {"id": "Special1", "name": "성직자", "role": "아군 치유", "color": {1: 1.0, 2: 0.96, 3: 0.7}, "hpPctPerLv": 7, "atkPerLv": 1, "defPerLv": 0}, 5: {"id": "Special2", "name": "공성 투석기", "role": "건물 공성", "color": {1: 0.76, 2: 0.56, 3: 0.34}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 6: {"id": "Griffin", "name": "그리폰", "role": "공중 돌격", "color": {1: 1.0, 2: 0.86, 3: 0.45}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 0}, 7: {"id": "SkyKnight", "name": "하늘기사단장", "role": "공중 창 돌격 · 그리폰 전직", "color": {1: 0.45, 2: 0.75, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}}
	UNIT_BY_ID = {}
	for _u_2 in L.ipairs(UNIT_DEFS):
		var ud = UNIT_DEFS[_u_2]
		UNIT_BY_ID[L.k(ud.get("id"))] = ud
	for _u_3 in L.ipairs(EXTRA_UNITS):
		var ud_2 = EXTRA_UNITS[_u_3]
		UNIT_BY_ID[L.k(ud_2.get("id"))] = ud_2
	PERKS = {1: {"lv": 3, "key": "prod", "pct": 15, "label": "생산", "desc": "생산 속도"}, 2: {"lv": 6, "key": "atk", "pct": 15, "label": "힘", "desc": "공격 피해"}, 3: {"lv": 9, "key": "hp", "pct": 20, "label": "체력", "desc": "HP"}}

func isInside(px = null, py = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= rx) and (px <= (rx + rw))) and (py >= ry)) and (py <= (ry + rh)))

func setToast(msg = null, col = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	toastMsg = msg
	toastColor = (col if L.t(col) else {1: 0.78, 2: 1.0, 3: 0.84})
	toastTimer = (sec if L.t(sec) else 2.6)

func createItem(kind = null, rarityKey = null, level = null, _x1 = null, _x2 = null, _x3 = null):
	var meta = (KIND_META.get(L.k(kind)) if L.t(KIND_META.get(L.k(kind))) else KIND_META.get("weapon"))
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
	if L.t(Account.get("heroInventoryInitialized")):
		return
	Account["heroInventoryInitialized"] = true
	Account["heroLevel"] = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	Account["heroCards"] = (Account.get("heroCards") if L.t(Account.get("heroCards")) else 4)
	Account["pendingChests"] = (Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 1)
	Account["equipped"] = (Account.get("equipped") if L.t(Account.get("equipped")) else {})
	Account["inventory"] = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	if ((L.length(Account.get("inventory")) == 0) and (L.next_(Account.get("equipped")) == null)):
		Account.get("equipped")["weapon"] = createItem("weapon", "common", 1)
		Account.get("equipped")["armor"] = createItem("armor", "common", 1)
		Account.get("equipped")["boots"] = createItem("boots", "common", 1)
		L.tinsert(Account.get("inventory"), createItem("helmet", "common", 1))
		L.tinsert(Account.get("inventory"), createItem("gloves", "common", 1))
		L.tinsert(Account.get("inventory"), createItem("talisman", "common", 1))
		L.tinsert(Account.get("inventory"), createItem("ring", "rare", 1))

func getHeroBonuses(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var hLv = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	var b = {"aoePower": ((hLv - 1) * 6), "aoeRadius": ((hLv - 1) * 4), "heroSpeed": ((hLv - 1) * 4), "cdReduce": L.lmin(3.0, ((hLv - 1) * 0.25)), "armyAtkPct": ((hLv - 1) * 2), "armyHpPct": ((hLv - 1) * 2), "armyDef": 0}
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
	var __it1 = (Account.get("ownedUnits") if L.t(Account.get("ownedUnits")) else {})
	for _u in L.ipairs(__it1):
		var uid = __it1[_u]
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
	lastOpenedRewards = {1: {"tag": "보상 1 · 골드", "title": ("+" + L.tostring(goldReward) + "G"), "desc": "영웅·유닛·장비 강화 재화", "color": {1: 1.0, 2: 0.84, 3: 0.22}}, 2: {"tag": "보상 2 · 영웅 카드", "title": ("영웅 카드 +" + L.tostring(heroCardReward) + "장"), "desc": "영웅 레벨업에 사용", "color": {1: 0.35, 2: 0.82, 3: 1.0}}, 3: {"tag": "보상 3 · 유닛 카드", "title": (L.tostring(ud1.get("name")) + " +" + L.tostring(uCnt1) + "장"), "desc": (L.tostring(ud1.get("role")) + " 레벨업 카드"), "color": ud1.get("color")}, 4: {"tag": "보상 4 · 유닛 카드", "title": (L.tostring(ud2.get("name")) + " +" + L.tostring(uCnt2) + "장"), "desc": (L.tostring(ud2.get("role")) + " 레벨업 카드"), "color": ud2.get("color")}, 5: {"tag": "보상 5 · 장비 획득", "title": ("[" + L.tostring(rarInfo.get("label")) + "] " + L.tostring(newItem.get("name"))), "desc": (L.tostring(kMeta.get("label")) + " · " + L.tostring(kMeta.get("statLabel")) + " +" + L.tostring(getItemStatValue(newItem)) + L.tostring(kMeta.get("unit"))), "color": rarInfo.get("color")}}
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
	var __it2 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for idx in L.ipairs(__it2):
		var item = __it2[idx]
		var meta = KIND_META.get(L.k(item.get("kind")))
		if ((bagFilter == "all") or (L.t(meta) and (meta.get("group") == bagFilter))):
			L.tinsert(out, {"bagIdx": idx, "item": item})
	return out

func findTargetSlotForItem(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	var k = item.get("kind")
	if (k == "earring"):
		if (not L.t(Account.get("equipped").get("earring1"))):
			return "earring1"
		if (not L.t(Account.get("equipped").get("earring2"))):
			return "earring2"
		return "earring1"
	elif (k == "ring"):
		if (not L.t(Account.get("equipped").get("ring1"))):
			return "ring1"
		if (not L.t(Account.get("equipped").get("ring2"))):
			return "ring2"
		return "ring1"
	elif (k == "talisman"):
		if (not L.t(Account.get("equipped").get("talisman1"))):
			return "talisman1"
		if (not L.t(Account.get("equipped").get("talisman2"))):
			return "talisman2"
		if (not L.t(Account.get("equipped").get("talisman3"))):
			return "talisman3"
		return "talisman1"
	return k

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
		setToast(("이미 최대 강화 단계(+" + L.tostring(MAX_ITEM_LEVEL) + ")에 도달한 장비입니다."), {1: 1.0, 2: 0.85, 3: 0.35}, 2.4)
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

func drawEquipSlotCard(sd = null, item = null, selected = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var rar = ((RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common")) if L.t(item) else null)
	var bg = (rar.get("bg") if L.t(rar) else {1: 0.08, 2: 0.11, 3: 0.17, 4: 0.92})
	var border = ({1: 1.0, 2: 0.95, 3: 0.45, 4: 1.0} if L.t(selected) else ({1: rar.get("color").get(1), 2: rar.get("color").get(2), 3: rar.get("color").get(3), 4: 0.95} if L.t(rar) else {1: 0.32, 2: 0.4, 3: 0.54, 4: 0.65}))
	var hov = App.UI_isHovered(sd.get("x"), sd.get("y"), sd.get("w"), sd.get("h"), true)
	App.UI_drawPanel(sd.get("x"), sd.get("y"), sd.get("w"), sd.get("h"), 10, bg, ({1: 1, 2: 0.94, 3: 0.62, 4: 1} if L.t(hov) else border), (2.5 if L.t(selected) else 1.6))
	LG.setColor((rar.get("color").get(1) if L.t(rar) else 0.35), (rar.get("color").get(2) if L.t(rar) else 0.45), (rar.get("color").get(3) if L.t(rar) else 0.6), (0.28 if L.t(rar) else 0.18))
	LG.rectangle("fill", (sd.get("x") + 2), (sd.get("y") + 2), (sd.get("w") - 4), 20, 8)
	LG.setColor((rar.get("color").get(1) if L.t(rar) else 0.72), (rar.get("color").get(2) if L.t(rar) else 0.8), (rar.get("color").get(3) if L.t(rar) else 0.9))
	LG.printf(sd.get("short"), (sd.get("x") + 2), (sd.get("y") + 4), (sd.get("w") - 4), "center")
	if L.t(item):
		var meta = KIND_META.get(L.k(item.get("kind")))
		var val = getItemStatValue(item)
		LG.setColor(1, 1, 1)
		LG.printf(item.get("name"), (sd.get("x") + 4), (sd.get("y") + 25), (sd.get("w") - 8), "center")
		LG.setColor(1.0, 0.92, 0.45)
		LG.printf(("+" + L.tostring(item.get("level")) + "  (" + L.tostring(L.ssub(meta.get("statLabel"), 1, 6)) + "+" + L.tostring(val) + L.tostring(meta.get("unit")) + ")"), (sd.get("x") + 2), ((sd.get("y") + sd.get("h")) - 21), (sd.get("w") - 4), "center")
	else:
		LG.setColor(0.48, 0.54, 0.64, 0.75)
		LG.printf("비어 있음", (sd.get("x") + 4), ((sd.get("y") + L.div(sd.get("h"), 2)) + 2), (sd.get("w") - 8), "center")

func drawHeroGearTab(Account = null, UI = null, Assets = null, _x1 = null, _x2 = null, _x3 = null):
	var bonuses = getHeroBonuses(Account)
	App.UI_drawPanel(122, 136, 476, 268, 16, {1: 0.08, 2: 0.12, 3: 0.2, 4: 0.96}, {1: 0.45, 2: 0.78, 3: 1.0, 4: 0.72}, 2)
	var curHero = HeroRoster.getSelectedHero(Account)
	LG.setColor(curHero.get("color").get(1), curHero.get("color").get(2), curHero.get("color").get(3), 0.22)
	LG.circle("fill", 252, 242, 72)
	LG.setColor(curHero.get("color").get(1), curHero.get("color").get(2), curHero.get("color").get(3), 0.45)
	LG.circle("line", 252, 242, 72)
	if ((L.t(Assets) and L.t(Assets.get("heroAvatar"))) and ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") == "human")):
		var av = Assets.get("heroAvatar")
		LG.setColor(1, 1, 1)
		LG.draw(av, 252, 236, 0, L.div(150, av.getWidth()), L.div(150, av.getHeight()), L.div(av.getWidth(), 2), L.div(av.getHeight(), 2))
	elif (((L.t(Assets) and L.t(Assets.get("spriteSheet"))) and L.t(Assets.get("frames"))) and L.t(Assets.get("frames").get(1))):
		var __m = Assets.get("frames").get(1).getViewport()
		var _u = __m[0] if __m.size() > 0 else null
		var _u_2 = __m[1] if __m.size() > 1 else null
		var fw = __m[2] if __m.size() > 2 else null
		var fh = __m[3] if __m.size() > 3 else null
		LG.setColor(((curHero.get("color").get(1) * 0.4) + 0.6), ((curHero.get("color").get(2) * 0.4) + 0.6), ((curHero.get("color").get(3) * 0.4) + 0.6))
		LG.draw(Assets.get("spriteSheet"), Assets.get("frames").get(1), 252, 236, 0, 1.35, 1.35, L.div(fw, 2), L.div(fh, 2))
	else:
		LG.setColor(curHero.get("color").get(1), curHero.get("color").get(2), curHero.get("color").get(3))
		LG.rectangle("fill", 214, 186, 76, 98, 12)
		LG.setColor(1, 1, 1)
		LG.printf("영웅", 214, 226, 76, "center")
	LG.setColor(curHero.get("color").get(1), curHero.get("color").get(2), curHero.get("color").get(3))
	LG.printf((L.tostring(curHero.get("name")) + "  Lv." + L.tostring((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1))), 130, 144, 236, "center", 0, 1.05, 1.05)
	LG.setColor(0.84, 0.92, 1.0)
	LG.printf(("스킬: " + L.tostring(curHero.get("skillName"))), 130, 168, 236, "center")
	App.UI_drawPanel(370, 148, 214, 152, 12, {1: 0.06, 2: 0.09, 3: 0.15, 4: 0.94}, {1: 0.95, 2: 0.8, 3: 0.3, 4: 0.55}, 1.2)
	LG.setColor(1.0, 0.9, 0.45)
	LG.printf("적용 전투 능력치", 374, 154, 206, "center")
	LG.setColor(0.88, 0.95, 1.0)
	var statsTxt = L.format("광역 피해: %d (+%d)\n광역 반경: %d (+%d)\n스킬 쿨: %.1fs (-%.1fs)\n영웅 이속: %d (+%d)\n아군 공/체: +%d%% / +%d%%", [(35 + bonuses.get("aoePower")), bonuses.get("aoePower"), (120 + bonuses.get("aoeRadius")), bonuses.get("aoeRadius"), L.lmax(9.0, (15.0 - bonuses.get("cdReduce"))), bonuses.get("cdReduce"), (260 + bonuses.get("heroSpeed")), bonuses.get("heroSpeed"), bonuses.get("armyAtkPct"), bonuses.get("armyHpPct")])
	LG.printf(statsTxt, 382, 178, 194, "left")
	var __m_2 = getHeroLevelUpCost(Account)
	var reqCards = __m_2[0] if __m_2.size() > 0 else null
	var reqGold = __m_2[1] if __m_2.size() > 1 else null
	var canHeroUp = (((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) >= reqCards) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= reqGold))
	LG.setColor(0.76, 0.92, 1.0)
	LG.printf(("영웅 카드: " + L.tostring((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0)) + " / " + L.tostring(reqCards) + "장"), 136, 314, 224, "center")
	var cardRatio = L.lmax(0, L.lmin(1, L.div((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0), L.lmax(1, reqCards))))
	LG.setColor(0.05, 0.08, 0.14)
	LG.rectangle("fill", 148, 336, 200, 10, 5)
	LG.setColor(0.32, 0.86, 1.0)
	LG.rectangle("fill", 148, 336, (200 * cardRatio), 10, 5)
	App.UI_drawButton(370, 310, 214, 46, ("영웅 레벨업 (" + L.tostring(reqGold) + "G)"), {1: 0.18, 2: 0.62, 3: 0.42}, {1: 1, 2: 1, 3: 1}, (App.UI_isHovered(370, 310, 214, 46, true) if L.t(canHeroUp) else canHeroUp), (not L.t(canHeroUp)), 10)
	LG.setColor(0.75, 0.84, 0.94)
	LG.printf("레벨당 광역피해+6 · 반경+4 · 아군+2%", 136, 368, 448, "center")
	for _u_3 in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u_3]
		drawEquipSlotCard(sd, Account.get("equipped").get(L.k(sd.get("key"))), (selectedSlotKey == sd.get("key")), UI)
	App.UI_drawPanel(18, 584, 684, 378, 16, {1: 0.07, 2: 0.1, 3: 0.16, 4: 0.95}, {1: 0.42, 2: 0.68, 3: 0.95, 4: 0.55}, 1.5)
	var filters = {1: {"id": "all", "label": "전체"}, 2: {"id": "gear", "label": "무기·방어"}, 3: {"id": "accessory", "label": "악세사리"}, 4: {"id": "talisman", "label": "부적"}}
	for i in L.ipairs(filters):
		var f = filters[i]
		var fx = (30 + ((i - 1) * 118))
		var active = (bagFilter == f.get("id"))
		App.UI_drawButton(fx, 594, 110, 30, f.get("label"), ({1: 0.22, 2: 0.54, 3: 0.88} if L.t(active) else {1: 0.14, 2: 0.18, 3: 0.28}), {1: 1, 2: 1, 3: 1}, App.UI_isHovered(fx, 594, 110, 30, true), false, 8)
	var filtered = getFilteredBag(Account)
	var perPage = 15
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(filtered), perPage)))
	bagPage = L.lmax(1, L.lmin(maxPage, bagPage))
	App.UI_drawButton(524, 594, 42, 30, "◀", {1: 0.16, 2: 0.21, 3: 0.32}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(524, 594, 42, 30, true), (bagPage <= 1), 7)
	LG.setColor(0.88, 0.94, 1.0)
	LG.printf((L.tostring(bagPage) + "/" + L.tostring(maxPage)), 570, 601, 70, "center")
	App.UI_drawButton(644, 594, 42, 30, "▶", {1: 0.16, 2: 0.21, 3: 0.32}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(644, 594, 42, 30, true), (bagPage >= maxPage), 7)
	var startIdx = (((bagPage - 1) * perPage) + 1)
	for cell in range(0, int((perPage - 1)) + 1):
		var col = L.mod(cell, 5)
		var row = L.floor_(L.div(cell, 5))
		var cx = (30 + (col * 134))
		var cy = (636 + (row * 104))
		var cw = 124
		var ch = 94
		var entry = filtered.get(L.k((startIdx + cell)))
		if L.t(entry):
			var item = entry.get("item")
			var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
			var meta = KIND_META.get(L.k(item.get("kind")))
			var sel = (selectedBagIndex == entry.get("bagIdx"))
			var hov = App.UI_isHovered(cx, cy, cw, ch, true)
			App.UI_drawPanel(cx, cy, cw, ch, 10, rar.get("bg"), ({1: 1.0, 2: 0.95, 3: 0.42, 4: 1.0} if L.t(sel) else ({1: 1, 2: 1, 3: 1, 4: 0.9} if L.t(hov) else {1: rar.get("color").get(1), 2: rar.get("color").get(2), 3: rar.get("color").get(3), 4: 0.9})), (2.5 if L.t(sel) else 1.5))
			LG.setColor(rar.get("color").get(1), rar.get("color").get(2), rar.get("color").get(3), 0.28)
			LG.rectangle("fill", (cx + 2), (cy + 2), (cw - 4), 22, 8)
			LG.setColor(rar.get("color").get(1), rar.get("color").get(2), rar.get("color").get(3))
			LG.printf(("[" + L.tostring(rar.get("label")) + "] " + L.tostring(meta.get("label"))), (cx + 2), (cy + 5), (cw - 4), "center")
			LG.setColor(1, 1, 1)
			LG.printf(item.get("name"), (cx + 4), (cy + 30), (cw - 8), "center")
			LG.setColor(1.0, 0.92, 0.45)
			LG.printf(("+" + L.tostring(item.get("level")) + "  " + L.tostring(L.ssub(meta.get("statLabel"), 1, 6)) + "+" + L.tostring(getItemStatValue(item)) + L.tostring(meta.get("unit"))), (cx + 2), (cy + 68), (cw - 4), "center")
		else:
			LG.setColor(0.05, 0.08, 0.13, 0.72)
			LG.rectangle("fill", cx, cy, cw, ch, 10)
			LG.setColor(0.25, 0.32, 0.44, 0.35)
			LG.rectangle("line", cx, cy, cw, ch, 10)
	App.UI_drawPanel(18, 974, 684, 224, 16, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.97}, {1: 0.95, 2: 0.8, 3: 0.3, 4: 0.78}, 2)
	var selItem = null
	var isEquippedSel = false
	if L.t(selectedSlotKey):
		selItem = Account.get("equipped").get(L.k(selectedSlotKey))
		isEquippedSel = (selItem != null)
	elif L.t(selectedBagIndex):
		selItem = Account.get("inventory").get(L.k(selectedBagIndex))
	if L.t(selItem):
		var rar_2 = (RARITY.get(L.k(selItem.get("rarity"))) if L.t(RARITY.get(L.k(selItem.get("rarity")))) else RARITY.get("common"))
		var meta_2 = KIND_META.get(L.k(selItem.get("kind")))
		var curVal = getItemStatValue(selItem)
		var nextDummy = {"kind": selItem.get("kind"), "rarity": selItem.get("rarity"), "level": (selItem.get("level") + 1)}
		var nextVal = getItemStatValue(nextDummy)
		var upCost = getItemUpgradeCost(selItem)
		var canUp = ((selItem.get("level") < MAX_ITEM_LEVEL) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= upCost))
		LG.setColor(rar_2.get("color").get(1), rar_2.get("color").get(2), rar_2.get("color").get(3))
		LG.lprint(("[" + L.tostring(rar_2.get("label")) + "] " + L.tostring(selItem.get("name")) + "  (+" + L.tostring(selItem.get("level")) + ")"), 36, 992, 0, 1.2, 1.2)
		LG.setColor(0.78, 0.88, 0.98)
		LG.lprint(("부위: " + L.tostring(meta_2.get("label")) + L.tostring(("  (현재 장착 중)" if L.t(isEquippedSel) else "  (가방 보관 중)"))), 36, 1028)
		LG.setColor(0.55, 1.0, 0.78)
		LG.lprint(("현재 효과: " + L.tostring(meta_2.get("statLabel")) + " +" + L.tostring(curVal) + L.tostring(meta_2.get("unit")) + "   →   강화 시 +" + L.tostring(nextVal) + L.tostring(meta_2.get("unit"))), 36, 1058)
		if L.t(isEquippedSel):
			App.UI_drawButton(36, 1112, 200, 58, "장착 해제", {1: 0.34, 2: 0.38, 3: 0.5}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(36, 1112, 200, 58, true), false, 12, 1.1)
		else:
			App.UI_drawButton(36, 1112, 200, 58, "장비 장착", {1: 0.18, 2: 0.56, 3: 0.88}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(36, 1112, 200, 58, true), false, 12, 1.1)
		App.UI_drawButton(254, 1112, 250, 58, (("최대 강화 (+" + L.tostring(MAX_ITEM_LEVEL) + ")") if (selItem.get("level") >= MAX_ITEM_LEVEL) else ("장비 업그레이드 (" + L.tostring(upCost) + "G)")), {1: 0.92, 2: 0.66, 3: 0.14}, {1: 0.12, 2: 0.07, 3: 0.01}, (App.UI_isHovered(254, 1112, 250, 58, true) if L.t(canUp) else canUp), (not L.t(canUp)), 12, 1.05)
		if (not L.t(isEquippedSel)):
			var gain = (rar_2.get("sell") + ((selItem.get("level") - 1) * 25))
			App.UI_drawButton(522, 1112, 162, 58, ("판매 (+" + L.tostring(gain) + "G)"), {1: 0.62, 2: 0.22, 3: 0.24}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(522, 1112, 162, 58, true), false, 12)
		else:
			App.UI_drawButton(522, 1112, 162, 58, "장착 중", {1: 0.2, 2: 0.24, 3: 0.32}, {1: 0.7, 2: 0.75, 3: 0.82}, false, true, 12)
	else:
		LG.setColor(0.82, 0.9, 0.98)
		LG.printf("상단 장착 슬롯 또는 가방의 장비를 클릭하면\n장착 · 해제 · 골드 업그레이드를 진행할 수 있습니다.", 36, 1052, 648, "center", 0, 1.05, 1.05)

func drawHeroSelectTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var curHero = HeroRoster.getSelectedHero(Account)
	App.UI_drawPanel(18, 136, 684, 70, 14, {1: 0.08, 2: 0.12, 3: 0.2, 4: 0.95}, {1: curHero.get("color").get(1), 2: curHero.get("color").get(2), 3: curHero.get("color").get(3), 4: 0.85}, 1.8)
	LG.setColor(1.0, 0.92, 0.45)
	LG.printf(("보유 영웅 선택 — 현재 출전: " + L.tostring(curHero.get("name")) + " (" + L.tostring(curHero.get("skillName")) + ")"), 26, 148, 668, "center", 0, 1.08, 1.08)
	LG.setColor(0.8, 0.9, 0.98)
	LG.printf("영웅을 교체하면 전장 유닛 8종(기본 5종 + 특수 3종)과 영웅 고유 스킬이 모두 변경됩니다!", 26, 178, 668, "center")
	var __it3 = HeroRoster.ORDER
	for i in L.ipairs(__it3):
		var hid = __it3[i]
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
			var __lf4 = func(_x1 = null, _x2 = null, _x3 = null):
				LG.rectangle("fill", 32, (y + 18), 102, 144, 12)
			LG.stencil(__lf4, "replace", 1)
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
	var rows = {1: {"icon": icons.get("aoe"), "name": "영웅 광역 마법", "color": {1: 1.0, 2: 0.82, 3: 0.35}, "desc": ("전장 아무 곳이나 눌러 범위 피해\n피해 " + L.tostring((35 + hb.get("aoePower"))) + " · 반경 " + L.tostring((120 + hb.get("aoeRadius"))) + " · 재사용 " + L.tostring(L.format("%.1f", [L.lmax(9, (15 - hb.get("cdReduce")))])) + "초")}, 2: {"icon": icons.get("king"), "name": "왕의 돌격", "color": {1: 1.0, 2: 0.55, 3: 0.4}, "desc": "왕 출격(400G) 후 사용 · 왕 주변 아군 6초 광폭화\n공격 속도·이동 속도 증가 · 재사용 18초"}, 3: {"icon": icons.get("fire"), "name": "마법사: 불 속성", "color": {1: 1.0, 2: 0.5, 3: 0.25}, "desc": "적중한 적에게 화상 지속 피해\n폭발 + 불꽃 이펙트"}, 4: {"icon": icons.get("ice"), "name": "마법사: 물 속성", "color": {1: 0.45, 2: 0.8, 3: 1.0}, "desc": "적중한 적의 이동·공격 속도 둔화\n물보라 이펙트"}, 5: {"icon": icons.get("wind"), "name": "마법사: 바람 속성", "color": {1: 0.4, 2: 0.95, 3: 0.8}, "desc": "공격력 증가 · 사거리 +45 · 범위 +1\n회오리 이펙트"}}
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
	var pulse = ((0.25 + (0.15 * sin((LOV.timer_getTime() * 4)))) if (chests > 0) else 0.08)
	LG.setColor(1.0, 0.8, 0.2, pulse)
	LG.circle("fill", 360, 250, 82)
	App.UI_drawPanel(284, 188, 152, 114, 14, {1: 0.56, 2: 0.34, 3: 0.12, 4: 0.98}, {1: 1.0, 2: 0.84, 3: 0.28, 4: 1.0}, 3)
	LG.setColor(1.0, 0.84, 0.26)
	LG.rectangle("fill", 284, 232, 152, 18)
	LG.rectangle("fill", 346, 224, 28, 34, 5)
	LG.setColor(0.2, 0.12, 0.02)
	LG.circle("fill", 360, 241, 6)
	LG.setColor(1.0, 0.92, 0.45)
	LG.printf(("보유 승리 보상 상자: " + L.tostring(chests) + "개"), 36, 318, L.div(648, 1.25), "center", 0, 1.25, 1.25)
	LG.setColor(0.84, 0.92, 0.98)
	LG.printf("전투 승리 시 상자 1개 획득 · 개봉 시 5가지 보상(골드 + 영웅카드 + 유닛카드 2종 + 장비) 지급", 36, 356, 648, "center")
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
		LG.printf("위의 [상자 열기] 버튼을 누르면\n골드 · 영웅 카드 · 유닛 카드 2종 · 장비 1개 등\n총 5가지 보상이 이곳에 공개됩니다!", 48, 780, 624, "center", 0, 1.1, 1.1)

func draw_(Account = null, UI = null, Assets = null, PortraitW = null, PortraitH = null, _x1 = null, _x2 = null, _x3 = null):
	_assets = Assets
	init_(Account)
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LG.clear(0.06, 0.08, 0.13)
	LG.setColor(0.05, 0.07, 0.12, 0.98)
	LG.rectangle("fill", 0, 0, PortraitW, 70)
	LG.setColor(0.95, 0.78, 0.28, 0.5)
	LG.rectangle("fill", 0, 68, PortraitW, 2)
	App.UI_drawButton(16, 15, 108, 40, "← 마을", {1: 0.2, 2: 0.26, 3: 0.38}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(16, 15, 108, 40, true), false, 10)
	LG.setColor(1.0, 0.92, 0.42)
	LG.lprint("군대", 138, 22, 0, 1.25, 1.25)
	App.UI_drawPanel(370, 14, 168, 42, 10, {1: 0.2, 2: 0.15, 3: 0.06, 4: 0.96}, {1: 0.96, 2: 0.78, 3: 0.22, 4: 0.85}, 1.2)
	LG.setColor(1.0, 0.9, 0.35)
	LG.printf(("골드 " + L.tostring((Account.get("gold") if L.t(Account.get("gold")) else 0)) + "G"), 374, 26, 160, "center")
	App.UI_drawPanel(548, 14, 156, 42, 10, {1: 0.1, 2: 0.2, 3: 0.34, 4: 0.96}, {1: 0.4, 2: 0.8, 3: 1.0, 4: 0.85}, 1.2)
	LG.setColor(0.75, 0.94, 1.0)
	LG.printf(("영웅카드 " + L.tostring((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0)) + "장"), 552, 26, 148, "center")
	var chests = (Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)
	var tabs = {1: {"id": "hero", "label": "영웅"}, 2: {"id": "units", "label": "병사"}, 3: {"id": "skill", "label": "스킬"}, 4: {"id": "chest", "label": ("보상 상자 (" + L.tostring(chests) + ")")}}
	for i in L.ipairs(tabs):
		var tb = tabs[i]
		var tx = (16 + ((i - 1) * 174))
		var active = (activeTab == tb.get("id"))
		App.UI_drawButton(tx, 80, 166, 42, tb.get("label"), ({1: 0.22, 2: 0.54, 3: 0.88} if L.t(active) else {1: 0.13, 2: 0.17, 3: 0.26}), {1: 1, 2: 1, 3: 1}, App.UI_isHovered(tx, 80, 166, 42, true), false, 10, 1.0)
	if (activeTab == "select"):
		drawHeroSelectTab(Account, UI)
	elif (activeTab == "hero"):
		drawHeroGearTab(Account, UI, Assets)
	elif (activeTab == "units"):
		drawUnitsTab(Account, UI)
	elif (activeTab == "skill"):
		drawSkillTab(Account, UI)
	else:
		drawChestTab(Account, UI)
	if (toastTimer > 0):
		var a = L.lmin(1, toastTimer)
		App.UI_drawPanel(24, (PortraitH - 64), (PortraitW - 48), 44, 12, {1: 0.05, 2: 0.08, 3: 0.14, 4: (0.94 * a)}, {1: toastColor.get(1), 2: toastColor.get(2), 3: toastColor.get(3), 4: (0.85 * a)}, 1.5)
		LG.setColor(toastColor.get(1), toastColor.get(2), toastColor.get(3), a)
		LG.printf(toastMsg, 34, (PortraitH - 50), (PortraitW - 68), "center")
	LG.pop()

func mousepressed(x = null, y = null, button = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (button != 1):
		return
	init_(Account)
	if L.t(isInside(x, y, 16, 15, 108, 40)):
		closeScreen()
		return
	var tabIds = {1: "hero", 2: "units", 3: "skill", 4: "chest"}
	for i in L.ipairs(tabIds):
		var tid = tabIds[i]
		var tx = (16 + ((i - 1) * 174))
		if L.t(isInside(x, y, tx, 80, 166, 42)):
			activeTab = tid
			return
	if (activeTab == "select"):
		var __it5 = HeroRoster.ORDER
		for i_2 in L.ipairs(__it5):
			var hid = __it5[i_2]
			var yRow = (222 + ((i_2 - 1) * 194))
			if L.t(isInside(x, y, 516, (yRow + 54), 168, 72)):
				if (L.t(Account.get("ownedHeroes")) and L.t(Account.get("ownedHeroes").get(L.k(hid)))):
					HeroRoster.selectHero(Account, hid)
					var h = HeroRoster.getHero(hid)
					setToast(("출전 영웅을 [" + L.tostring(h.get("name")) + "]으로 변경했습니다! 전용 유닛·스킬이 적용됩니다."), h.get("color"), 2.8)
				else:
					setToast("미보유 영웅입니다. 하단 [상점 → 영웅 상점]에서 먼저 해금해 주세요!", {1: 1.0, 2: 0.65, 3: 0.45}, 2.6)
				return
	elif (activeTab == "hero"):
		if L.t(isInside(x, y, 370, 310, 214, 46)):
			levelUpHero(Account)
			return
		for _u in L.ipairs(SLOT_DEFS):
			var sd = SLOT_DEFS[_u]
			if L.t(isInside(x, y, sd.get("x"), sd.get("y"), sd.get("w"), sd.get("h"))):
				selectedSlotKey = sd.get("key")
				selectedBagIndex = null
				return
		var filterIds = {1: "all", 2: "gear", 3: "accessory", 4: "talisman"}
		for i_3 in L.ipairs(filterIds):
			var fid = filterIds[i_3]
			var fx = (30 + ((i_3 - 1) * 118))
			if L.t(isInside(x, y, fx, 594, 110, 30)):
				bagFilter = fid
				bagPage = 1
				return
		var filtered = getFilteredBag(Account)
		var maxPage = L.lmax(1, L.ceil_(L.div(L.length(filtered), 15)))
		if (L.t(isInside(x, y, 524, 594, 42, 30)) and (bagPage > 1)):
			bagPage = (bagPage - 1)
			return
		if (L.t(isInside(x, y, 644, 594, 42, 30)) and (bagPage < maxPage)):
			bagPage = (bagPage + 1)
			return
		var startIdx = (((bagPage - 1) * 15) + 1)
		for cell in range(0, int(14) + 1):
			var col = L.mod(cell, 5)
			var row = L.floor_(L.div(cell, 5))
			var cx = (30 + (col * 134))
			var cy = (636 + (row * 104))
			if L.t(isInside(x, y, cx, cy, 124, 94)):
				var entry = filtered.get(L.k((startIdx + cell)))
				if L.t(entry):
					selectedBagIndex = entry.get("bagIdx")
					selectedSlotKey = null
				return
		var hasSlotItem = ((Account.get("equipped").get(L.k(selectedSlotKey)) != null) if L.t(selectedSlotKey) else selectedSlotKey)
		var hasBagItem = ((Account.get("inventory").get(L.k(selectedBagIndex)) != null) if L.t(selectedBagIndex) else selectedBagIndex)
		if (L.t(hasSlotItem) or L.t(hasBagItem)):
			if L.t(isInside(x, y, 36, 1112, 200, 58)):
				if L.t(hasSlotItem):
					unequipSlot(Account, selectedSlotKey)
				else:
					equipFromBag(Account, selectedBagIndex)
				return
			elif L.t(isInside(x, y, 254, 1112, 250, 58)):
				upgradeSelectedItem(Account)
				return
			elif (L.t(hasBagItem) and L.t(isInside(x, y, 522, 1112, 162, 58))):
				sellSelectedBagItem(Account)
				return
	elif (activeTab == "units"):
		for i_4 in L.ipairs(UNIT_DEFS):
			var ud = UNIT_DEFS[i_4]
			var yRow_2 = (216 + ((i_4 - 1) * 192))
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

