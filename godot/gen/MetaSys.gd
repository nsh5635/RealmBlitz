extends Node
## meta_systems.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var activeScreen
var shopTab
var questTab
var rankTab
var selectedPetId
var toastMsg
var toastTimer
var toastColor
var PET_DEFS
var PET_BY_ID
var RARITY
var SHOP_DAILY_ITEMS
var SHOP_CHEST_ITEMS
var HERO_SHOP_CATALOG
var QUEST_DEFS
var RANK_NPCS
var SHOP_ICON
var REWARD_ICON
var SHOP_TABS
var QUEST_TABS
var RANK_TABS
var HERO_BTN
var SEASON_BTN
var heroArt


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	activeScreen = null
	shopTab = "daily"
	questTab = "daily"
	rankTab = "power"
	selectedPetId = null
	toastMsg = ""
	toastTimer = 0
	toastColor = {1: 0.78, 2: 1.0, 3: 0.84}
	PET_DEFS = {1: {"id": "gold_slime", "name": "황금 슬라임", "rarity": "common", "role": "경제 지원", "desc": "일꾼 채굴 시 추가 골드 +3G (레벨당 +1G)", "color": {1: 1.0, 2: 0.84, 3: 0.22}, "bonusType": "mineGold", "baseVal": 3, "perLv": 1, "unit": "G"}, 2: {"id": "flame_wolf", "name": "불꽃 늑대", "rarity": "rare", "role": "화력 지원", "desc": "영웅 광역 피해 +8 · 아군 공격력 +4% (레벨당 상승)", "color": {1: 1.0, 2: 0.44, 3: 0.22}, "bonusType": "atkPower", "baseVal": 8, "perLv": 4, "unit": ""}, 3: {"id": "guard_turtle", "name": "수호 거북", "rarity": "rare", "role": "방어 지원", "desc": "아군 전체 체력 +6% · 방어력 +2 (레벨당 상승)", "color": {1: 0.34, 2: 0.88, 3: 0.6}, "bonusType": "hpDef", "baseVal": 6, "perLv": 3, "unit": "%"}, 4: {"id": "wind_hawk", "name": "질풍 매", "rarity": "epic", "role": "기동 지원", "desc": "영웅 이속 +18 · 스킬 쿨타임 -0.8s (레벨당 상승)", "color": {1: 0.36, 2: 0.92, 3: 0.96}, "bonusType": "speedCd", "baseVal": 18, "perLv": 6, "unit": ""}, 5: {"id": "holy_dragon", "name": "성광 드래곤", "rarity": "legendary", "role": "올스탯 신수", "desc": "광역 피해 +15 · 아군 공/체 +8% · 채굴 +4G", "color": {1: 1.0, 2: 0.78, 3: 0.2}, "bonusType": "allStats", "baseVal": 15, "perLv": 5, "unit": ""}}
	PET_BY_ID = {}
	for _u in L.ipairs(PET_DEFS):
		var pd = PET_DEFS[_u]
		PET_BY_ID[L.k(pd.get("id"))] = pd
	RARITY = {"common": {"label": "일반", "color": {1: 0.68, 2: 0.75, 3: 0.84}, "bg": {1: 0.14, 2: 0.17, 3: 0.24}}, "rare": {"label": "희귀", "color": {1: 0.34, 2: 0.74, 3: 1.0}, "bg": {1: 0.1, 2: 0.2, 3: 0.34}}, "epic": {"label": "영웅", "color": {1: 0.78, 2: 0.46, 3: 1.0}, "bg": {1: 0.2, 2: 0.12, 3: 0.32}}, "legendary": {"label": "전설", "color": {1: 1.0, 2: 0.82, 3: 0.22}, "bg": {1: 0.28, 2: 0.2, 3: 0.08}}}
	SHOP_DAILY_ITEMS = {1: {"id": "buy_gold_pack", "title": "왕실 골드 주머니", "desc": "골드 +800G 즉시 지급", "currency": "gems", "cost": 15, "color": {1: 1.0, 2: 0.82, 3: 0.2}, "kind": "gold", "amount": 800}, 2: {"id": "buy_hero_cards", "title": "영웅 카드 5장 묶음", "desc": "영웅 레벨업용 영웅 카드 +5장", "currency": "gold", "cost": 450, "color": {1: 0.34, 2: 0.8, 3: 1.0}, "kind": "heroCards", "amount": 5}, 3: {"id": "buy_unit_bundle", "title": "5종 유닛 훈련 세트", "desc": "5종 유닛 전체 카드 각 +3장 지급", "currency": "gold", "cost": 550, "color": {1: 0.36, 2: 0.9, 3: 0.54}, "kind": "allUnits", "amount": 3}, 4: {"id": "buy_pet_food", "title": "고급 펫 먹이 5개", "desc": "펫 레벨업에 필요한 펫 먹이 +5개", "currency": "gold", "cost": 350, "color": {1: 0.96, 2: 0.58, 3: 0.3}, "kind": "petFood", "amount": 5}}
	SHOP_CHEST_ITEMS = {1: {"id": "buy_victory_chest", "title": "승리 보상 상자 (1개)", "desc": "골드·영웅카드·유닛카드2종·장비 (5종 보상)", "currency": "gold", "cost": 600, "color": {1: 1.0, 2: 0.8, 3: 0.22}, "kind": "chest", "amount": 1}, 2: {"id": "buy_epic_gear", "title": "영웅~전설 장비 소환", "desc": "14부위 중 영웅(75%) / 전설(25%) 장비 1개", "currency": "gems", "cost": 25, "color": {1: 0.78, 2: 0.46, 3: 1.0}, "kind": "epicGear", "amount": 1}, 3: {"id": "buy_pet_egg", "title": "신비한 펫 알 부화", "desc": "랜덤 펫 1마리 획득 (중복 시 펫 먹이 +6)", "currency": "gems", "cost": 20, "color": {1: 0.36, 2: 0.92, 3: 0.86}, "kind": "petEgg", "amount": 1}, 4: {"id": "buy_gem_pack", "title": "보석 지원 상자", "desc": "보석 +20개 지급 (골드 교환 상품)", "currency": "gold", "cost": 3000, "color": {1: 0.86, 2: 0.52, 3: 1.0}, "kind": "gems", "amount": 20}}
	HERO_SHOP_CATALOG = {1: {"id": "human", "name": "인간 영웅 (보유 중)", "desc": "성광 폭격 · 기사/궁수/매지션/그리핀/그랜드마스터", "status": "owned", "color": {1: 0.32, 2: 0.74, 3: 1.0}}, 2: {"id": "orc", "name": "오크 영웅 (출시 예정)", "desc": "전쟁의 함성 · 오크전사/도끼병/주술사/와이번/워치프", "status": "coming", "color": {1: 0.96, 2: 0.42, 3: 0.28}}, 3: {"id": "elf", "name": "엘프 영웅 (출시 예정)", "desc": "별빛 화살비 · 파수병/장궁수/드루이드/히포그리프", "status": "coming", "color": {1: 0.34, 2: 0.9, 3: 0.56}}, 4: {"id": "dwarf", "name": "드워프 영웅 (출시 예정)", "desc": "룬 포격 · 방패병/소총수/대장장이/자이로콥터/전차", "status": "coming", "color": {1: 0.95, 2: 0.74, 3: 0.26}}, 5: {"id": "necromancer", "name": "네크로맨서 (출시 예정)", "desc": "망자의 부름 · 해골병/저주술사/본드래곤/데스나이트", "status": "coming", "color": {1: 0.76, 2: 0.44, 3: 1.0}}}
	QUEST_DEFS = {1: {"id": "dq_win_1", "tab": "daily", "title": "오늘의 첫 승리", "desc": "전투에서 1회 승리하기", "statKey": "wins", "target": 1, "rewardType": "gold", "rewardAmt": 300, "rewardLabel": "+300G"}, 2: {"id": "dq_skill_3", "tab": "daily", "title": "지휘관의 일격", "desc": "영웅 광역 마법 3회 시전하기", "statKey": "heroSkills", "target": 3, "rewardType": "heroCards", "rewardAmt": 3, "rewardLabel": "영웅카드 +3"}, 3: {"id": "dq_chest_1", "tab": "daily", "title": "보물 상자 개봉", "desc": "승리 보상 상자 1회 열기", "statKey": "chestsOpened", "target": 1, "rewardType": "gems", "rewardAmt": 15, "rewardLabel": "보석 +15"}, 4: {"id": "dq_shop_1", "tab": "daily", "title": "상점 첫 거래", "desc": "상점에서 상품 1회 구매하기", "statKey": "shopBuys", "target": 1, "rewardType": "petFood", "rewardAmt": 4, "rewardLabel": "펫먹이 +4"}, 5: {"id": "aq_win_5", "tab": "achieve", "title": "백전노장 지휘관", "desc": "누적 전투 5회 승리 달성", "statKey": "wins", "target": 5, "rewardType": "chest", "rewardAmt": 1, "rewardLabel": "보상상자 +1"}, 6: {"id": "aq_equip_up_3", "tab": "achieve", "title": "대장간의 달인", "desc": "장비 업그레이드 누적 3회 달성", "statKey": "equipUpgrades", "target": 3, "rewardType": "gems", "rewardAmt": 25, "rewardLabel": "보석 +25"}, 7: {"id": "aq_pet_lv_3", "tab": "achieve", "title": "든든한 동반자", "desc": "펫 레벨업 누적 2회 달성", "statKey": "petUpgrades", "target": 2, "rewardType": "gold", "rewardAmt": 600, "rewardLabel": "+600G"}, 8: {"id": "aq_stage_8", "tab": "achieve", "title": "왕국 정복자", "desc": "스테이지 8단계 이상 도달", "statKey": "stage", "target": 8, "rewardType": "heroCards", "rewardAmt": 6, "rewardLabel": "영웅카드 +6"}}
	RANK_NPCS = {1: {"name": "태양왕 아서", "hero": "인간 영웅", "power": 4850, "stage": 24, "wins": 68}, 2: {"name": "강철군주 발드", "hero": "인간 영웅", "power": 3920, "stage": 19, "wins": 52}, 3: {"name": "성광기사 루나", "hero": "인간 영웅", "power": 3180, "stage": 16, "wins": 41}, 4: {"name": "폭풍마도사 카인", "hero": "인간 영웅", "power": 2540, "stage": 13, "wins": 30}, 5: {"name": "황금그리핀단", "hero": "인간 영웅", "power": 1980, "stage": 10, "wins": 21}, 6: {"name": "초원수호자 레오", "hero": "인간 영웅", "power": 1420, "stage": 8, "wins": 12}, 7: {"name": "신입사령관 민수", "hero": "인간 영웅", "power": 980, "stage": 5, "wins": 5}, 8: {"name": "견습기사 하루", "hero": "인간 영웅", "power": 620, "stage": 3, "wins": 2}}
	SHOP_ICON = {"buy_gold_pack": "gold_pack", "buy_hero_cards": "hero_cards", "buy_unit_bundle": "unit_kit", "buy_pet_food": "pet_food", "buy_victory_chest": "chest", "buy_epic_gear": "epic_gear", "buy_pet_egg": "pet_egg", "buy_gem_pack": "gems"}
	REWARD_ICON = {"gold": "gold_pack", "gems": "gems", "heroCards": "hero_cards", "petFood": "pet_food", "chest": "chest"}
	SHOP_TABS = {1: {"id": "daily", "label": "일일 상점"}, 2: {"id": "chest", "label": "소환·상자"}, 3: {"id": "hero_shop", "label": "영웅"}}
	QUEST_TABS = {1: {"id": "daily", "label": "일일 퀘스트"}, 2: {"id": "achieve", "label": "업적"}}
	RANK_TABS = {1: {"id": "power", "label": "전투력"}, 2: {"id": "rank", "label": "랭크 점수"}, 3: {"id": "wins", "label": "승수"}}
	HERO_BTN = {"x": 450, "y": 380, "w": 230, "h": 78}
	SEASON_BTN = {"x": 476, "y": 222, "w": 206, "h": 80}

func isInside(px = null, py = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= rx) and (px <= (rx + rw))) and (py >= ry)) and (py <= (ry + rh)))

func setToast(msg = null, col = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	toastMsg = msg
	toastColor = (col if L.t(col) else {1: 0.78, 2: 1.0, 3: 0.84})
	toastTimer = (sec if L.t(sec) else 2.6)

func init_(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(Account.get("metaSystemsInitialized")):
		return
	Account["metaSystemsInitialized"] = true
	Account["petFood"] = (Account.get("petFood") if L.t(Account.get("petFood")) else 6)
	Account["equippedPetId"] = (Account.get("equippedPetId") if L.t(Account.get("equippedPetId")) else "gold_slime")
	Account["pets"] = (Account.get("pets") if L.t(Account.get("pets")) else {"gold_slime": {"owned": true, "level": 1}, "flame_wolf": {"owned": true, "level": 1}})
	Account["stats"] = (Account.get("stats") if L.t(Account.get("stats")) else {"wins": 0, "heroSkills": 0, "chestsOpened": 0, "shopBuys": 0, "equipUpgrades": 0, "petUpgrades": 0})
	Account["claimedQuests"] = (Account.get("claimedQuests") if L.t(Account.get("claimedQuests")) else {})
	Account["rankRewardClaimed"] = (Account.get("rankRewardClaimed") if L.t(Account.get("rankRewardClaimed")) else false)

func checkDailyReset(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var today = L.date("%Y-%m-%d")
	if (Account.get("dailyDate") != today):
		Account["dailyDate"] = today
		Account["dailyStats"] = {}
		for _u in L.ipairs(QUEST_DEFS):
			var q = QUEST_DEFS[_u]
			if (q.get("tab") == "daily"):
				Account.get("claimedQuests")[L.k(q.get("id"))] = null
	Account["dailyStats"] = (Account.get("dailyStats") if L.t(Account.get("dailyStats")) else {})

func recordEvent(Account = null, statKey = null, delta = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	checkDailyReset(Account)
	Account.get("stats")[L.k(statKey)] = ((Account.get("stats").get(L.k(statKey)) if L.t(Account.get("stats").get(L.k(statKey))) else 0) + (delta if L.t(delta) else 1))
	Account.get("dailyStats")[L.k(statKey)] = ((Account.get("dailyStats").get(L.k(statKey)) if L.t(Account.get("dailyStats").get(L.k(statKey))) else 0) + (delta if L.t(delta) else 1))

func getQuestProgress(Account = null, qDef = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	if (qDef.get("statKey") == "stage"):
		return ((Account.get("maxStage") if L.t(Account.get("maxStage")) else Account.get("stage")) if L.t((Account.get("maxStage") if L.t(Account.get("maxStage")) else Account.get("stage"))) else 1)
	if (qDef.get("tab") == "daily"):
		checkDailyReset(Account)
		return (Account.get("dailyStats").get(L.k(qDef.get("statKey"))) if L.t(Account.get("dailyStats").get(L.k(qDef.get("statKey")))) else 0)
	return (Account.get("stats").get(L.k(qDef.get("statKey"))) if L.t(Account.get("stats").get(L.k(qDef.get("statKey")))) else 0)

func countClaimableQuests(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var cnt = 0
	for _u in L.ipairs(QUEST_DEFS):
		var q = QUEST_DEFS[_u]
		if ((not L.t(Account.get("claimedQuests").get(L.k(q.get("id"))))) and (getQuestProgress(Account, q) >= q.get("target"))):
			cnt = (cnt + 1)
	return cnt

func claimQuest(Account = null, qDef = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	if L.t(Account.get("claimedQuests").get(L.k(qDef.get("id")))):
		return false
	if (getQuestProgress(Account, qDef) < qDef.get("target")):
		setToast("아직 퀘스트 목표를 달성하지 못했습니다.", {1: 1.0, 2: 0.62, 3: 0.48}, 2.2)
		return false
	Account.get("claimedQuests")[L.k(qDef.get("id"))] = true
	if (qDef.get("rewardType") == "gold"):
		Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + qDef.get("rewardAmt"))
	elif (qDef.get("rewardType") == "gems"):
		Account["gems"] = ((Account.get("gems") if L.t(Account.get("gems")) else 0) + qDef.get("rewardAmt"))
	elif (qDef.get("rewardType") == "heroCards"):
		Account["heroCards"] = ((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) + qDef.get("rewardAmt"))
	elif (qDef.get("rewardType") == "petFood"):
		Account["petFood"] = ((Account.get("petFood") if L.t(Account.get("petFood")) else 0) + qDef.get("rewardAmt"))
	elif ((qDef.get("rewardType") == "chest") and L.t(HeroInv)):
		HeroInv.grantVictoryChest(Account)
	setToast(("[" + L.tostring(qDef.get("title")) + "] 보상 수령 완료! (" + L.tostring(qDef.get("rewardLabel")) + ")"), {1: 0.48, 2: 1.0, 3: 0.72}, 2.8)
	return true

func getActivePetInfo(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var pid = Account.get("equippedPetId")
	if (((not L.t(pid)) or (not L.t(Account.get("pets").get(L.k(pid))))) or (not L.t(Account.get("pets").get(L.k(pid)).get("owned")))):
		return [null, null]
	return [PET_BY_ID.get(L.k(pid)), Account.get("pets").get(L.k(pid))]

func getPetBonuses(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var b = {"mineGold": 0, "aoePower": 0, "armyAtkPct": 0, "armyHpPct": 0, "armyDef": 0, "heroSpeed": 0, "cdReduce": 0}
	var __m = getActivePetInfo(Account)
	var pd = __m[0] if __m.size() > 0 else null
	var prog = __m[1] if __m.size() > 1 else null
	if ((not L.t(pd)) or (not L.t(prog))):
		return b
	var extra = ((prog.get("level") if L.t(prog.get("level")) else 1) - 1)
	if (pd.get("bonusType") == "mineGold"):
		b["mineGold"] = (pd.get("baseVal") + (extra * pd.get("perLv")))
	elif (pd.get("bonusType") == "atkPower"):
		b["aoePower"] = (pd.get("baseVal") + (extra * pd.get("perLv")))
		b["armyAtkPct"] = (4 + (extra * 2))
	elif (pd.get("bonusType") == "hpDef"):
		b["armyHpPct"] = (pd.get("baseVal") + (extra * pd.get("perLv")))
		b["armyDef"] = (2 + extra)
	elif (pd.get("bonusType") == "speedCd"):
		b["heroSpeed"] = (pd.get("baseVal") + (extra * pd.get("perLv")))
		b["cdReduce"] = L.lmin(2.5, (0.8 + (extra * 0.2)))
	elif (pd.get("bonusType") == "allStats"):
		b["aoePower"] = (pd.get("baseVal") + (extra * pd.get("perLv")))
		b["armyAtkPct"] = (8 + (extra * 2))
		b["armyHpPct"] = (8 + (extra * 2))
		b["mineGold"] = (4 + extra)
	return b

func getPetUpgradeCost(prog = null, _x1 = null, _x2 = null, _x3 = null):
	var lv = (prog.get("level") if L.t(prog) else 1)
	return [(1 + lv), (120 + (lv * 80))]

func equipPet(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	if ((not L.t(Account.get("pets").get(L.k(petId)))) or (not L.t(Account.get("pets").get(L.k(petId)).get("owned")))):
		setToast("보유하지 않은 펫입니다. 상점의 [펫 알 부화]에서 획득하세요!", {1: 1.0, 2: 0.62, 3: 0.48}, 2.5)
		return false
	Account["equippedPetId"] = petId
	var pd = PET_BY_ID.get(L.k(petId))
	setToast(("[" + L.tostring((pd.get("name") if L.t(pd) else petId)) + "] 동행 펫으로 장착했습니다! 전투에 함께 출격합니다."), (pd.get("color") if L.t(pd) else {1: 0.48, 2: 1.0, 3: 0.72}), 2.6)
	return true

func levelUpPet(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var prog = Account.get("pets").get(L.k(petId))
	var pd = PET_BY_ID.get(L.k(petId))
	if (((not L.t(prog)) or (not L.t(prog.get("owned")))) or (not L.t(pd))):
		return false
	var __m = getPetUpgradeCost(prog)
	var reqFood = __m[0] if __m.size() > 0 else null
	var reqGold = __m[1] if __m.size() > 1 else null
	if ((Account.get("petFood") if L.t(Account.get("petFood")) else 0) < reqFood):
		setToast(("펫 먹이가 부족합니다! (" + L.tostring((Account.get("petFood") if L.t(Account.get("petFood")) else 0)) + "/" + L.tostring(reqFood) + "개)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.4)
		return false
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < reqGold):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(reqGold) + "G)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.4)
		return false
	Account["petFood"] = (Account.get("petFood") - reqFood)
	Account["gold"] = (Account.get("gold") - reqGold)
	prog["level"] = (prog.get("level") + 1)
	recordEvent(Account, "petUpgrades", 1)
	setToast(("[" + L.tostring(pd.get("name")) + "] Lv." + L.tostring(prog.get("level")) + " 성장 완료!"), pd.get("color"), 2.6)
	return true

func buyShopItem(Account = null, item = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	if (item.get("currency") == "gold"):
		if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < item.get("cost")):
			setToast(("골드가 부족합니다! (필요: " + L.tostring(item.get("cost")) + "G)"), {1: 1.0, 2: 0.45, 3: 0.45}, 2.4)
			return false
		Account["gold"] = (Account.get("gold") - item.get("cost"))
	else:
		if ((Account.get("gems") if L.t(Account.get("gems")) else 0) < item.get("cost")):
			setToast(("보석이 부족합니다! (필요: " + L.tostring(item.get("cost")) + "개)"), {1: 1.0, 2: 0.45, 3: 0.45}, 2.4)
			return false
		Account["gems"] = (Account.get("gems") - item.get("cost"))
	recordEvent(Account, "shopBuys", 1)
	if (item.get("kind") == "gold"):
		Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + item.get("amount"))
		setToast(("골드 +" + L.tostring(item.get("amount")) + "G 구매 완료!"), {1: 1.0, 2: 0.88, 3: 0.28}, 2.5)
	elif (item.get("kind") == "gems"):
		Account["gems"] = ((Account.get("gems") if L.t(Account.get("gems")) else 0) + item.get("amount"))
		setToast(("보석 +" + L.tostring(item.get("amount")) + "개 교환 완료!"), {1: 0.88, 2: 0.58, 3: 1.0}, 2.5)
	elif (item.get("kind") == "heroCards"):
		Account["heroCards"] = ((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) + item.get("amount"))
		setToast(("영웅 카드 +" + L.tostring(item.get("amount")) + "장 구매 완료!"), {1: 0.42, 2: 0.86, 3: 1.0}, 2.5)
	elif ((item.get("kind") == "allUnits") and L.t(HeroInv)):
		HeroInv.init_(Account)
		var __it1 = HeroInv.UNIT_DEFS
		for _u in L.ipairs(__it1):
			var ud = __it1[_u]
			Account.get("unitProgress").get(L.k(ud.get("id")))["cards"] = (Account.get("unitProgress").get(L.k(ud.get("id"))).get("cards") + item.get("amount"))
		setToast(("5종 유닛 카드 각 +" + L.tostring(item.get("amount")) + "장 획득 완료!"), {1: 0.45, 2: 1.0, 3: 0.65}, 2.6)
	elif (item.get("kind") == "petFood"):
		Account["petFood"] = ((Account.get("petFood") if L.t(Account.get("petFood")) else 0) + item.get("amount"))
		setToast(("고급 펫 먹이 +" + L.tostring(item.get("amount")) + "개 구매 완료!"), {1: 1.0, 2: 0.72, 3: 0.38}, 2.5)
	elif ((item.get("kind") == "chest") and L.t(HeroInv)):
		HeroInv.grantVictoryChest(Account)
		setToast("승리 보상 상자 +1개 획득! 인벤토리 [보상 상자]에서 개봉하세요.", {1: 1.0, 2: 0.9, 3: 0.35}, 2.8)
	elif ((item.get("kind") == "epicGear") and L.t(HeroInv)):
		HeroInv.init_(Account)
		var kind = HeroInv.KIND_ORDER.get(L.k(L.random(1, L.length(HeroInv.KIND_ORDER))))
		var rar = ("legendary" if (L.random(1, 100) <= 25) else "epic")
		var newGear = HeroInv.createItem(kind, rar, 1)
		L.tinsert(Account.get("inventory"), newGear)
		var rInfo = HeroInv.RARITY.get(L.k(rar))
		setToast(("[" + L.tostring(rInfo.get("label")) + "] " + L.tostring(newGear.get("name")) + " 소환 성공! 가방에 보관됨."), rInfo.get("color"), 3.0)
	elif (item.get("kind") == "petEgg"):
		var roll = L.random(1, 100)
		var chosenId = "gold_slime"
		if (roll <= 10):
			chosenId = "holy_dragon"
		elif (roll <= 30):
			chosenId = "wind_hawk"
		elif (roll <= 60):
			chosenId = "guard_turtle"
		elif (roll <= 85):
			chosenId = "flame_wolf"
		else:
			chosenId = "gold_slime"
		var pd = PET_BY_ID.get(L.k(chosenId))
		if (L.t(Account.get("pets").get(L.k(chosenId))) and L.t(Account.get("pets").get(L.k(chosenId)).get("owned"))):
			Account["petFood"] = ((Account.get("petFood") if L.t(Account.get("petFood")) else 0) + 6)
			setToast(("중복 펫 [" + L.tostring(pd.get("name")) + "] 부화! → 고급 펫 먹이 +6개 자동 전환!"), pd.get("color"), 3.0)
		else:
			Account.get("pets")[L.k(chosenId)] = {"owned": true, "level": 1}
			setToast(("신규 펫 [" + L.tostring(pd.get("name")) + "] 부화 성공! 펫 메뉴에서 장착해 보세요!"), pd.get("color"), 3.2)
	return true

func buyOrSelectHero(Account = null, heroId = null, _x1 = null, _x2 = null, _x3 = null):
	HeroRoster.initAccount(Account)
	var h = HeroRoster.getHero(heroId)
	if (not L.t(h)):
		return false
	if L.t(Account.get("ownedHeroes").get(L.k(heroId))):
		HeroRoster.selectHero(Account, heroId)
		setToast(("[" + L.tostring(h.get("name")) + "] 출전 영웅으로 선택했습니다!"), h.get("color"), 2.6)
		return true
	if (h.get("unlockCurrency") == "gold"):
		if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < h.get("unlockCost")):
			setToast(("골드가 부족합니다! (필요: " + L.tostring(h.get("unlockCost")) + "G)"), {1: 1.0, 2: 0.45, 3: 0.45}, 2.4)
			return false
		Account["gold"] = (Account.get("gold") - h.get("unlockCost"))
	elif (h.get("unlockCurrency") == "gems"):
		if ((Account.get("gems") if L.t(Account.get("gems")) else 0) < h.get("unlockCost")):
			setToast(("보석이 부족합니다! (필요: " + L.tostring(h.get("unlockCost")) + "개)"), {1: 1.0, 2: 0.45, 3: 0.45}, 2.4)
			return false
		Account["gems"] = (Account.get("gems") - h.get("unlockCost"))
	Account.get("ownedHeroes")[L.k(heroId)] = true
	HeroRoster.selectHero(Account, heroId)
	recordEvent(Account, "shopBuys", 1)
	setToast(("[" + L.tostring(h.get("name")) + "] 해금 & 출전 장착 완료! 전용 유닛 8종과 [" + L.tostring(h.get("skillName")) + "]이 활성화됩니다."), h.get("color"), 3.2)
	return true

func computeCombatPower(Account = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var power = (((450 + ((Account.get("level") if L.t(Account.get("level")) else 1) * 35)) + ((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1) * 140)) + ((Account.get("stage") if L.t(Account.get("stage")) else 1) * 40))
	if L.t(HeroInv):
		HeroInv.init_(Account)
		var hb = HeroInv.getHeroBonuses(Account)
		power = (((((power + (hb.get("aoePower") * 12)) + (hb.get("aoeRadius") * 4)) + (hb.get("armyAtkPct") * 15)) + (hb.get("armyHpPct") * 12)) + (hb.get("armyDef") * 25))
		var __it2 = HeroInv.UNIT_DEFS
		for _u in L.ipairs(__it2):
			var ud = __it2[_u]
			var prog = Account.get("unitProgress").get(L.k(ud.get("id")))
			if L.t(prog):
				power = (power + (prog.get("level") * 65))
	var __m = getActivePetInfo(Account)
	var _u_2 = __m[0] if __m.size() > 0 else null
	var petProg = __m[1] if __m.size() > 1 else null
	if L.t(petProg):
		power = (power + (petProg.get("level") * 110))
	return L.floor_(power)

func buildRankingList(Account = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var myPower = computeCombatPower(Account, HeroInv)
	var curH = HeroRoster.getSelectedHero(Account)
	var myEntry = {"name": (Account.get("nickname") if L.t(Account.get("nickname")) else "내 계정 (사령관)"), "hero": (L.tostring(curH.get("name")) + " Lv." + L.tostring((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1))), "power": myPower, "stage": ((Account.get("maxStage") if L.t(Account.get("maxStage")) else Account.get("stage")) if L.t((Account.get("maxStage") if L.t(Account.get("maxStage")) else Account.get("stage"))) else 1), "wins": (Account.get("stats").get("wins") if L.t(Account.get("stats").get("wins")) else 0), "rank": (Account.get("rankScore") if L.t(Account.get("rankScore")) else 0), "isPlayer": true}
	var list = {1: myEntry}
	for _u in L.ipairs(RANK_NPCS):
		var npc = RANK_NPCS[_u]
		if (not L.t(npc.get("rank"))):
			npc["rank"] = L.floor_((npc.get("wins") * 0.8))
		L.tinsert(list, npc)
	var key = rankTab
	var __lf3 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		if (a.get(L.k(key)) == b.get(L.k(key))):
			return (a.get("power") > b.get("power"))
		return (a.get(L.k(key)) > b.get(L.k(key)))
	L.tsort(list, __lf3)
	var myRank = 1
	for i in L.ipairs(list):
		var entry = list[i]
		if L.t(entry.get("isPlayer")):
			myRank = i
			break
	return [list, myRank, myEntry]

func open(screenName = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(Account):
		init_(Account)
		checkDailyReset(Account)
	activeScreen = screenName

func close(_x1 = null, _x2 = null, _x3 = null):
	activeScreen = null

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return (activeScreen != null)

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (toastTimer > 0):
		toastTimer = L.lmax(0, (toastTimer - dt))

func drawBattlePet(Account = null, heroObj = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = getActivePetInfo(Account)
	var pd = __m[0] if __m.size() > 0 else null
	var prog = __m[1] if __m.size() > 1 else null
	if ((not L.t(pd)) or (not L.t(prog))):
		return
	var t = LOV.timer_getTime()
	var px = (heroObj.get("x") - (heroObj.get("facing") * 36))
	var py = ((heroObj.get("y") - 16) + (sin((t * 5.2)) * 5))
	LG.setColor(0, 0, 0, 0.25)
	LG.ellipse("fill", px, (heroObj.get("y") + 22), 12, 5)
	LG.setColor(pd.get("color").get(1), pd.get("color").get(2), pd.get("color").get(3), 0.28)
	LG.circle("fill", px, py, 16)
	LG.setColor(pd.get("color").get(1), pd.get("color").get(2), pd.get("color").get(3))
	LG.circle("fill", px, py, 11)
	LG.setColor(1, 1, 1, 0.85)
	LG.circle("fill", (px - 3), (py - 3), 3)
	LG.circle("fill", (px + 3), (py - 3), 3)
	LG.setColor(0.08, 0.08, 0.12)
	LG.circle("fill", (px - 3), (py - 3), 1.5)
	LG.circle("fill", (px + 3), (py - 3), 1.5)
	LG.setColor(1, 0.96, 0.72)
	LG.printf(("펫 Lv." + L.tostring(prog.get("level"))), (px - 28), (py - 24), 56, "center")

func drawPetScreen(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = getActivePetInfo(Account)
	var activeDef = __m[0] if __m.size() > 0 else null
	var activeProg = __m[1] if __m.size() > 1 else null
	var pb = getPetBonuses(Account)
	App.UI_drawPanel(18, 82, 684, 210, 18, {1: 0.08, 2: 0.12, 3: 0.2, 4: 0.96}, {1: 0.4, 2: 0.92, 3: 0.84, 4: 0.85}, 2)
	LG.setColor(1.0, 0.92, 0.45)
	LG.lprint("현재 동행 펫 (전투 시 영웅과 함께 출격)", 36, 98, 0, 1.15, 1.15)
	App.UI_drawPanel(524, 94, 160, 34, 9, {1: 0.26, 2: 0.16, 3: 0.08, 4: 0.95}, {1: 0.98, 2: 0.68, 3: 0.32, 4: 0.85}, 1.2)
	LG.setColor(1.0, 0.85, 0.48)
	LG.printf(("펫 먹이: " + L.tostring((Account.get("petFood") if L.t(Account.get("petFood")) else 0)) + "개"), 528, 103, 152, "center")
	if (L.t(activeDef) and L.t(activeProg)):
		var t = LOV.timer_getTime()
		var py = (198 + (sin((t * 4)) * 5))
		LG.setColor(activeDef.get("color").get(1), activeDef.get("color").get(2), activeDef.get("color").get(3), 0.24)
		LG.circle("fill", 104, py, 44)
		LG.setColor(activeDef.get("color").get(1), activeDef.get("color").get(2), activeDef.get("color").get(3))
		LG.circle("fill", 104, py, 30)
		LG.setColor(1, 1, 1)
		LG.circle("fill", 96, (py - 7), 5)
		LG.circle("fill", 112, (py - 7), 5)
		LG.setColor(0.08, 0.08, 0.12)
		LG.circle("fill", 96, (py - 7), 2.5)
		LG.circle("fill", 112, (py - 7), 2.5)
		LG.setColor(activeDef.get("color").get(1), activeDef.get("color").get(2), activeDef.get("color").get(3))
		LG.lprint((L.tostring(activeDef.get("name")) + "  Lv." + L.tostring(activeProg.get("level")) + "  (" + L.tostring(activeDef.get("role")) + ")"), 174, 144, 0, 1.2, 1.2)
		LG.setColor(0.88, 0.95, 1.0)
		LG.printf(activeDef.get("desc"), 174, 180, 504, "left")
		LG.setColor(0.55, 1.0, 0.78)
		LG.printf(L.format("적용 중: 채굴+%dG · 광역피해+%d · 아군공+%d%% · 아군체+%d%% · 방어+%d · 이속+%d", [pb.get("mineGold"), pb.get("aoePower"), pb.get("armyAtkPct"), pb.get("armyHpPct"), pb.get("armyDef"), pb.get("heroSpeed")]), 174, 232, 504, "left")
	for i in L.ipairs(PET_DEFS):
		var pd = PET_DEFS[i]
		var y = (308 + ((i - 1) * 176))
		var prog = Account.get("pets").get(L.k(pd.get("id")))
		var owned = (prog.get("owned") if L.t(prog) else prog)
		var equipped = (Account.get("equippedPetId") == pd.get("id"))
		var rar = (RARITY.get(L.k(pd.get("rarity"))) if L.t(RARITY.get(L.k(pd.get("rarity")))) else RARITY.get("common"))
		App.UI_drawPanel(18, y, 684, 162, 16, (rar.get("bg") if L.t(owned) else {1: 0.07, 2: 0.09, 3: 0.14, 4: 0.92}), ({1: 1.0, 2: 0.92, 3: 0.35, 4: 1.0} if L.t(equipped) else {1: rar.get("color").get(1), 2: rar.get("color").get(2), 3: rar.get("color").get(3), 4: (0.85 if L.t(owned) else 0.35)}), (2.5 if L.t(equipped) else 1.6))
		LG.setColor(pd.get("color").get(1), pd.get("color").get(2), pd.get("color").get(3), (0.95 if L.t(owned) else 0.28))
		LG.circle("fill", 78, (y + 81), 30)
		LG.setColor(1, 1, 1, (0.9 if L.t(owned) else 0.35))
		LG.printf((("Lv." + L.tostring(prog.get("level"))) if L.t(owned) else "미보유"), 42, (y + 73), 72, "center")
		LG.setColor(rar.get("color").get(1), rar.get("color").get(2), rar.get("color").get(3))
		LG.lprint(("[" + L.tostring(rar.get("label")) + "] " + L.tostring(pd.get("name")) + L.tostring(("  ★ 동행 중" if L.t(equipped) else ""))), 130, (y + 20), 0, 1.15, 1.15)
		LG.setColor(0.84, 0.92, 0.98)
		LG.printf(pd.get("desc"), 130, (y + 54), 340, "left")
		if L.t(owned):
			var __m_2 = getPetUpgradeCost(prog)
			var reqFood = __m_2[0] if __m_2.size() > 0 else null
			var reqGold = __m_2[1] if __m_2.size() > 1 else null
			var canUp = (((Account.get("petFood") if L.t(Account.get("petFood")) else 0) >= reqFood) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= reqGold))
			LG.setColor(0.75, 0.88, 0.98)
			LG.lprint(("성장 필요: 먹이 " + L.tostring(reqFood) + "개 + " + L.tostring(reqGold) + "G"), 130, (y + 114))
			App.UI_drawButton(484, (y + 22), 198, 50, ("동행 중" if L.t(equipped) else "동행 장착"), ({1: 0.18, 2: 0.56, 3: 0.36} if L.t(equipped) else {1: 0.2, 2: 0.5, 3: 0.84}), {1: 1, 2: 1, 3: 1}, (App.UI_isHovered(484, (y + 22), 198, 50, true) if (not L.t(equipped)) else (not L.t(equipped))), equipped, 10)
			App.UI_drawButton(484, (y + 86), 198, 54, ("레벨업 (" + L.tostring(reqGold) + "G)"), {1: 0.92, 2: 0.66, 3: 0.14}, {1: 0.12, 2: 0.07, 3: 0.01}, (App.UI_isHovered(484, (y + 86), 198, 54, true) if L.t(canUp) else canUp), (not L.t(canUp)), 10)
		else:
			App.UI_drawButton(484, (y + 52), 198, 58, "상점 펫알로 획득", {1: 0.22, 2: 0.25, 3: 0.34}, {1: 0.78, 2: 0.84, 3: 0.94}, false, true, 10)

func icon(name = null, x = null, y = null, size = null, dim = null, _x1 = null, _x2 = null, _x3 = null):
	var K = LobbyUI.kit()
	var im = K.get("icons").get(L.k(name))
	if (not L.t(im)):
		return
	if L.t(dim):
		LG.setColor(0.45, 0.45, 0.5)
	else:
		LG.setColor(1, 1, 1)
	var k = L.div(size, L.lmax(im.getWidth(), im.getHeight()))
	LG.draw(im, (x + L.div(size, 2)), (y + L.div(size, 2)), 0, k, k, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))

func shopCardRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((i - 1), 2)
	var r = L.floor_(L.div((i - 1), 2))
	return [(18 + (c * 346)), (196 + (r * 452)), 338, 438]

func shopBuyRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = shopCardRect(i)
	var x = __m[0] if __m.size() > 0 else null
	var y = __m[1] if __m.size() > 1 else null
	var w = __m[2] if __m.size() > 2 else null
	var h = __m[3] if __m.size() > 3 else null
	return [(x + 26), ((y + h) - 96), (w - 52), 70]

func drawShopScreen(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var LB = LobbyUI
	if (shopTab == "hero_shop"):
		HeroRoster.initAccount(Account)
		var __it4 = HeroRoster.ORDER
		for i in L.ipairs(__it4):
			var hid = __it4[i]
			var h = HeroRoster.HEROES.get(L.k(hid))
			var y = (196 + ((i - 1) * 330))
			var selected = (Account.get("selectedHeroId") == hid)
			LB.get("panel").call(18, y, 684, 300, ("hi" if L.t(selected) else "wood"))
			var art = heroArt
			if (art == null):
				art = false
				if L.t(LOV.filesystem_getInfo("art/hero_human/hero_human_full.png")):
					var __m = L.pcall(Callable(LG, "newImage"), ["art/hero_human/hero_human_full.png"])
					var ok = __m[0] if __m.size() > 0 else null
					var im = __m[1] if __m.size() > 1 else null
					if L.t(ok):
						art = im
				heroArt = art
			if L.t(art):
				LG.setColor(0, 0, 0, 0.35)
				LG.rectangle("fill", 44, (y + 28), 196, 244, 14)
				LG.setColor(1, 1, 1)
				var k = L.lmin(L.div(188, art.getWidth()), L.div(236, art.getHeight()))
				LG.draw(art, 142, (y + 150), 0, k, k, L.div(art.getWidth(), 2), L.div(art.getHeight(), 2))
			LB.get("text").call(h.get("name"), 262, (y + 34), 420, "left", 1.5, {1: 1, 2: 0.95, 3: 0.75})
			LB.get("text").call(("스킬: " + L.tostring(h.get("skillName"))), 262, (y + 84), 420, "left", 1.1, {1: 1, 2: 0.85, 3: 0.45})
			LB.get("text").call(h.get("skillDesc"), 262, (y + 118), 400, "left", 0.95, {1: 0.95, 2: 0.92, 3: 0.85})
			LB.get("text").call(("특수 유닛: " + L.tostring(h.get("units").get("Special1").get("name")) + " · " + L.tostring(h.get("units").get("Special2").get("name"))), 262, (y + 170), 420, "left", 0.95, {1: 0.6, 2: 1, 3: 0.75})
			if L.t(selected):
				LB.get("button").call(HERO_BTN.get("x"), (y + 204), HERO_BTN.get("w"), (HERO_BTN.get("h") - 10), "출전 중 ★", "green", false, 1.2)
			else:
				LB.get("button").call(HERO_BTN.get("x"), (y + 204), HERO_BTN.get("w"), (HERO_BTN.get("h") - 10), "출전 선택", "blue", true, 1.2)
		return
	var items = (SHOP_DAILY_ITEMS if (shopTab == "daily") else SHOP_CHEST_ITEMS)
	for i_2 in L.ipairs(items):
		var it = items[i_2]
		var __m_2 = shopCardRect(i_2)
		var x = __m_2[0] if __m_2.size() > 0 else null
		var y_2 = __m_2[1] if __m_2.size() > 1 else null
		var w = __m_2[2] if __m_2.size() > 2 else null
		var h_2 = __m_2[3] if __m_2.size() > 3 else null
		var canAfford = (((it.get("currency") == "gold") and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= it.get("cost"))) or ((Account.get("gems") if L.t(Account.get("gems")) else 0) >= it.get("cost")))
		LB.get("panel").call(x, y_2, w, h_2, "wood")
		LG.setColor(it.get("color").get(1), it.get("color").get(2), it.get("color").get(3), 0.22)
		LG.circle("fill", (x + L.div(w, 2)), (y_2 + 128), 92)
		icon((SHOP_ICON.get(L.k(it.get("id"))) if L.t(SHOP_ICON.get(L.k(it.get("id")))) else "chest"), ((x + L.div(w, 2)) - 88), (y_2 + 40), 176)
		LB.get("text").call(it.get("title"), (x + 14), (y_2 + 232), (w - 28), "center", 1.15, {1: 1, 2: 0.95, 3: 0.75})
		LB.get("text").call(it.get("desc"), (x + 24), (y_2 + 270), (w - 48), "center", 0.9, {1: 0.95, 2: 0.9, 3: 0.82})
		var __m_3 = shopBuyRect(i_2)
		var bx = __m_3[0] if __m_3.size() > 0 else null
		var by = __m_3[1] if __m_3.size() > 1 else null
		var bw = __m_3[2] if __m_3.size() > 2 else null
		var bh = __m_3[3] if __m_3.size() > 3 else null
		var costText = ((L.tostring(it.get("cost")) + " 골드") if (it.get("currency") == "gold") else ("보석 " + L.tostring(it.get("cost"))))
		LB.get("button").call(bx, by, bw, bh, costText, ("gold" if (it.get("currency") == "gold") else "purple"), canAfford, 1.2)

func questRows(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var rows = {}
	for _u in L.ipairs(QUEST_DEFS):
		var q = QUEST_DEFS[_u]
		if (q.get("tab") == questTab):
			L.tinsert(rows, q)
	return rows

func questRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [18, (196 + ((i - 1) * 222)), 684, 206]

func questBtnRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = questRect(i)
	var x = __m[0] if __m.size() > 0 else null
	var y = __m[1] if __m.size() > 1 else null
	var w = __m[2] if __m.size() > 2 else null
	var h = __m[3] if __m.size() > 3 else null
	return [((x + w) - 206), ((y + h) - 92), 182, 70]

func drawQuestScreen(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var LB = LobbyUI
	var __it5 = questRows(Account)
	for i in L.ipairs(__it5):
		var q = __it5[i]
		var __m = questRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		var cur = L.lmin(q.get("target"), getQuestProgress(Account, q))
		var done = (cur >= q.get("target"))
		var claimed = (Account.get("claimedQuests").get(L.k(q.get("id"))) == true)
		LB.get("panel").call(x, y, w, h, ("dark" if L.t(claimed) else ("hi" if L.t(done) else "wood")))
		LG.setColor(0, 0, 0, 0.3)
		LG.circle("fill", (x + 92), (y + L.div(h, 2)), 66)
		icon((REWARD_ICON.get(L.k(q.get("rewardType"))) if L.t(REWARD_ICON.get(L.k(q.get("rewardType")))) else "chest"), (x + 32), ((y + L.div(h, 2)) - 60), 120, claimed)
		LB.get("text").call(q.get("title"), (x + 176), (y + 34), (w - 200), "left", 1.3, ({1: 0.7, 2: 0.7, 3: 0.72} if L.t(claimed) else {1: 1, 2: 0.95, 3: 0.75}))
		LB.get("text").call(q.get("desc"), (x + 176), (y + 78), (w - 200), "left", 0.95, {1: 0.95, 2: 0.9, 3: 0.82})
		var ratio = L.lmax(0, L.lmin(1, L.div(cur, L.lmax(1, q.get("target")))))
		LB.get("bar").call((x + 176), ((y + h) - 78), 270, 34, ratio, ({1: 0.35, 2: 0.95, 3: 0.45} if L.t(done) else {1: 0.3, 2: 0.7, 3: 1.0}))
		var fh = LG.getFont().getHeight()
		LB.get("text").call((L.tostring(cur) + " / " + L.tostring(q.get("target"))), (x + 176), (((y + h) - 61) - L.div(fh, 2)), 270, "center", 1.0)
		LB.get("text").call(("보상 " + L.tostring(q.get("rewardLabel"))), ((x + w) - 210), (y + 34), 190, "center", 0.95, {1: 1, 2: 0.88, 3: 0.45})
		var __m_2 = questBtnRect(i)
		var bx = __m_2[0] if __m_2.size() > 0 else null
		var by = __m_2[1] if __m_2.size() > 1 else null
		var bw = __m_2[2] if __m_2.size() > 2 else null
		var bh = __m_2[3] if __m_2.size() > 3 else null
		LB.get("button").call(bx, by, bw, bh, ("완료" if L.t(claimed) else ("받기!" if L.t(done) else "진행 중")), ("gray" if L.t(claimed) else ("green" if L.t(done) else "blue")), ((not L.t(claimed)) if L.t(done) else done), 1.2)

func drawRankingScreen(Account = null, UI = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	var LB = LobbyUI
	var __m = buildRankingList(Account, HeroInv)
	var list = __m[0] if __m.size() > 0 else null
	var myRank = __m[1] if __m.size() > 1 else null
	var myEntry = __m[2] if __m.size() > 2 else null
	LB.get("panel").call(18, 196, 684, 132, "hi")
	icon("trophy", 34, 208, 108)
	LB.get("text").call(("내 순위  " + L.tostring(myRank) + "위"), 152, 216, 320, "left", 1.45, {1: 1, 2: 0.92, 3: 0.5})
	LB.get("text").call(L.format("전투력 %d · 랭크 %d · %d승", [myEntry.get("power"), myEntry.get("rank"), myEntry.get("wins")]), 152, 272, 320, "left", 0.95, {1: 0.95, 2: 0.92, 3: 0.85})
	var canSeasonClaim = (not L.t(Account.get("rankRewardClaimed")))
	LB.get("button").call(SEASON_BTN.get("x"), SEASON_BTN.get("y"), SEASON_BTN.get("w"), SEASON_BTN.get("h"), ("시즌 보상\n보석 20 · 300G" if L.t(canSeasonClaim) else "보상 받음"), ("gold" if L.t(canSeasonClaim) else "gray"), canSeasonClaim, 1.0)
	var fh = LG.getFont().getHeight()
	for i in L.ipairs(list):
		var entry = list[i]
		var y = (346 + ((i - 1) * 86))
		if ((y + 78) <= 1120):
			LG.setColor(0, 0, 0, 0.35)
			LG.rectangle("fill", 21, (y + 5), 684, 76, 14)
			if L.t(entry.get("isPlayer")):
				LG.setColor(0.22, 0.38, 0.62)
			else:
				LG.setColor(0.24, 0.17, 0.3)
			LG.rectangle("fill", 18, y, 684, 76, 14)
			LG.setColor(1, 0.8, 0.35, (0.95 if L.t(entry.get("isPlayer")) else 0.45))
			LG.setLineWidth(2)
			LG.rectangle("line", 18, y, 684, 76, 14)
			LG.setLineWidth(1)
			if (i <= 3):
				icon(("medal" + L.tostring(i)), 30, (y + 4), 68)
			else:
				LB.get("text").call((L.tostring(i) + ""), 30, ((y + 38) - L.div((fh * 1.3), 2)), 68, "center", 1.3, {1: 0.85, 2: 0.85, 3: 0.95})
			LB.get("text").call(entry.get("name"), 112, (y + 12), 330, "left", 1.1, ({1: 1, 2: 0.95, 3: 0.5} if L.t(entry.get("isPlayer")) else {1: 1, 2: 1, 3: 1}))
			LB.get("text").call(entry.get("hero"), 112, (y + 44), 330, "left", 0.85, {1: 0.8, 2: 0.82, 3: 0.92})
			var metricTxt = ((("전투력 " + L.tostring(entry.get("power"))) if (rankTab == "power") else (("랭크 " + L.tostring(entry.get("rank"))) if (rankTab == "rank") else (rankTab == "rank"))) if L.t((("전투력 " + L.tostring(entry.get("power"))) if (rankTab == "power") else (("랭크 " + L.tostring(entry.get("rank"))) if (rankTab == "rank") else (rankTab == "rank")))) else (L.tostring(entry.get("wins")) + "승"))
			LB.get("text").call(metricTxt, 440, ((y + 38) - L.div((fh * 1.15), 2)), 246, "right", 1.15, {1: 1, 2: 0.9, 3: 0.45})

func draw_(Account = null, UI = null, _mod_HeroInv = null, PortraitW = null, PortraitH = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var LB = LobbyUI
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LB.get("drawScreenBg").call()
	if (activeScreen == "shop"):
		drawShopScreen(Account, UI)
	elif (activeScreen == "pet"):
		drawPetScreen(Account, UI)
	elif (activeScreen == "quest"):
		drawQuestScreen(Account, UI)
	elif (activeScreen == "ranking"):
		drawRankingScreen(Account, UI, HeroInv)
	LB.get("drawTopBar").call(Account)
	if (activeScreen == "shop"):
		LB.get("drawTabs").call(SHOP_TABS, shopTab)
	elif (activeScreen == "quest"):
		LB.get("drawTabs").call(QUEST_TABS, questTab)
	elif (activeScreen == "ranking"):
		LB.get("drawTabs").call(RANK_TABS, rankTab)
	else:
		LB.get("drawTitle").call("동행 펫")
	LB.get("drawNav").call(activeScreen, {"quest": countClaimableQuests(Account)})
	if (toastTimer > 0):
		var a = L.lmin(1, toastTimer)
		LG.setColor(0.08, 0.06, 0.12, (0.92 * a))
		LG.rectangle("fill", 40, 1040, 640, 56, 14)
		LG.setColor(1, 0.82, 0.35, (0.8 * a))
		LG.setLineWidth(2)
		LG.rectangle("line", 40, 1040, 640, 56, 14)
		LG.setLineWidth(1)
		var fh = LG.getFont().getHeight()
		LB.get("text").call(toastMsg, 52, (1068 - L.div(fh, 2)), 616, "center", 1.0, {1: toastColor.get(1), 2: toastColor.get(2), 3: toastColor.get(3), 4: a})
	LG.pop()

func inRect(x = null, y = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((x >= rx) and (x <= (rx + rw))) and (y >= ry)) and (y <= (ry + rh)))

func mousepressed(x = null, y = null, button = null, Account = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	if (button != 1):
		return
	init_(Account)
	var LB = LobbyUI
	if (activeScreen == "shop"):
		var t = LB.get("tabHit").call(SHOP_TABS, x, y)
		if L.t(t):
			shopTab = t
			return
		if (shopTab == "hero_shop"):
			var __it6 = HeroRoster.ORDER
			for i in L.ipairs(__it6):
				var hid = __it6[i]
				if L.t(inRect(x, y, HERO_BTN.get("x"), ((196 + ((i - 1) * 330)) + 204), HERO_BTN.get("w"), (HERO_BTN.get("h") - 10))):
					buyOrSelectHero(Account, hid)
					return
		else:
			var items = (SHOP_DAILY_ITEMS if (shopTab == "daily") else SHOP_CHEST_ITEMS)
			for i_2 in L.ipairs(items):
				var it = items[i_2]
				var __m = shopBuyRect(i_2)
				var bx = __m[0] if __m.size() > 0 else null
				var by = __m[1] if __m.size() > 1 else null
				var bw = __m[2] if __m.size() > 2 else null
				var bh = __m[3] if __m.size() > 3 else null
				if L.t(inRect(x, y, bx, by, bw, bh)):
					buyShopItem(Account, it, HeroInv)
					return
	elif (activeScreen == "pet"):
		for i_3 in L.ipairs(PET_DEFS):
			var pd = PET_DEFS[i_3]
			var yRow = (308 + ((i_3 - 1) * 176))
			var prog = Account.get("pets").get(L.k(pd.get("id")))
			if (L.t(prog) and L.t(prog.get("owned"))):
				if L.t(isInside(x, y, 484, (yRow + 22), 198, 50)):
					equipPet(Account, pd.get("id"))
					return
				elif L.t(isInside(x, y, 484, (yRow + 86), 198, 54)):
					levelUpPet(Account, pd.get("id"))
					return
	elif (activeScreen == "quest"):
		var t_2 = LB.get("tabHit").call(QUEST_TABS, x, y)
		if L.t(t_2):
			questTab = t_2
			return
		var __it7 = questRows(Account)
		for i_4 in L.ipairs(__it7):
			var q = __it7[i_4]
			var __m_2 = questBtnRect(i_4)
			var bx_2 = __m_2[0] if __m_2.size() > 0 else null
			var by_2 = __m_2[1] if __m_2.size() > 1 else null
			var bw_2 = __m_2[2] if __m_2.size() > 2 else null
			var bh_2 = __m_2[3] if __m_2.size() > 3 else null
			if L.t(inRect(x, y, bx_2, by_2, bw_2, bh_2)):
				claimQuest(Account, q, HeroInv)
				return
	elif (activeScreen == "ranking"):
		var t_3 = LB.get("tabHit").call(RANK_TABS, x, y)
		if L.t(t_3):
			rankTab = t_3
			return
		if (L.t(inRect(x, y, SEASON_BTN.get("x"), SEASON_BTN.get("y"), SEASON_BTN.get("w"), SEASON_BTN.get("h"))) and (not L.t(Account.get("rankRewardClaimed")))):
			Account["rankRewardClaimed"] = true
			Account["gems"] = ((Account.get("gems") if L.t(Account.get("gems")) else 0) + 20)
			Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + 300)
			setToast("시즌 랭킹 보상 수령 완료! (보석 +20개, +300G)", {1: 1.0, 2: 0.9, 3: 0.35}, 2.8)
			return

func keypressed(key = null, _x1 = null, _x2 = null, _x3 = null):
	if (key == "escape"):
		close()
		return true
	return false

