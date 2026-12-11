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
var TEST_OPEN
var PET_MAX
var PET_UNLOCK_HERO_LV
var PET_DEFS
var PET_BY_ID
var PET_STAR
var forceRoll
var RARITY
var SHOP_DAILY_ITEMS
var SHOP_CHEST_ITEMS
var HERO_SHOP_CATALOG
var QUEST_DEFS
var RANK_NPCS
var PETS_ENABLED
var SHOP_ICON
var REWARD_ICON
var SHOP_TABS
var QUEST_TABS
var RANK_TABS
var HERO_BTN
var SEASON_BTN
var reveal
var revealImgs
var REVEAL_OPEN_T
var REVEAL_STEP
var revealPetThumbs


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
	toastColor = {1: 0.85, 2: 0.97, 3: 0.92}
	TEST_OPEN = true
	PET_MAX = 10
	PET_UNLOCK_HERO_LV = 10
	PET_DEFS = {1: {"id": "mole", "name": "금광 두더지", "nick": "두디", "role": "일꾼 지원", "color": {1: 0.96, 2: 0.8, 3: 0.32}, "unit": "PetMole", "lv10": "땅속으로 이동해 기습 · 맞은 적 잠깐 기절"}, 2: {"id": "boar", "name": "전투 멧돼지", "nick": "부르", "role": "근접 지원", "color": {1: 0.95, 2: 0.53, 3: 0.38}, "unit": "PetBoar", "lv10": "돌진해 적을 밀쳐내는 탱커"}, 3: {"id": "owl", "name": "정찰 부엉이", "nick": "호루", "role": "원거리 · 공중 지원", "color": {1: 0.46, 2: 0.74, 3: 0.94}, "unit": "PetOwl", "lv10": "공중에서 깃털 화살 · 공중 유닛도 공격"}, 4: {"id": "fox", "name": "불꽃 여우", "nick": "루나", "role": "마법 지원", "color": {1: 0.98, 2: 0.52, 3: 0.36}, "unit": "PetFox", "lv10": "여우불 범위 공격 · 불태우기"}, 5: {"id": "turtle", "name": "수호 거북", "nick": "단단이", "role": "방어 지원", "color": {1: 0.48, 2: 0.79, 3: 0.48}, "unit": "PetTurtle", "lv10": "성 앞에서 버티며 주변 아군 방어 +3"}, 6: {"id": "puppy", "name": "나홍준·나승준", "cardName": "홍준·승준", "nick": "강아지 형제", "role": "영웅의 삶의 이유", "color": {1: 0.97, 2: 0.8, 3: 0.56}, "unit": "PetPuppy", "desc": "게임 개발자의 아들들로, 영웅에게 삶의 이유가 된다.", "lv10": "영웅과 같은 공격력으로 함께 싸워요"}}
	PET_BY_ID = {}
	for _u in L.ipairs(PET_DEFS):
		var pd = PET_DEFS[_u]
		PET_BY_ID[L.k(pd.get("id"))] = pd
	PET_STAR = {"max": 5, "dupShards": 1, "bonusPerStar": 8, "steps": {1: {"need": 2, "gold": 200, "rate": 100, "lose": 0}, 2: {"need": 3, "gold": 400, "rate": 85, "lose": 1}, 3: {"need": 4, "gold": 700, "rate": 70, "lose": 2}, 4: {"need": 6, "gold": 1000, "rate": 55, "lose": 3}}}
	forceRoll = null
	RARITY = {"common": {"label": "일반", "color": {1: 0.7, 2: 0.74, 3: 0.8}, "bg": {1: 0.16, 2: 0.19, 3: 0.27}}, "rare": {"label": "희귀", "color": {1: 0.38, 2: 0.72, 3: 0.92}, "bg": {1: 0.12, 2: 0.18, 3: 0.35}}, "epic": {"label": "영웅", "color": {1: 0.72, 2: 0.49, 3: 0.99}, "bg": {1: 0.12, 2: 0.14, 3: 0.32}}, "legendary": {"label": "전설", "color": {1: 0.99, 2: 0.82, 3: 0.32}, "bg": {1: 0.31, 2: 0.19, 3: 0.14}}}
	SHOP_DAILY_ITEMS = {1: {"id": "buy_gold_pack", "title": "왕실 골드 주머니", "desc": "골드 +800G 즉시 지급", "currency": "gems", "cost": 15, "color": {1: 0.99, 2: 0.82, 3: 0.31}, "kind": "gold", "amount": 800}, 2: {"id": "buy_hero_cards", "title": "영웅 카드 5장 묶음", "desc": "영웅 레벨업용 영웅 카드 +5장", "currency": "gold", "cost": 450, "color": {1: 0.42, 2: 0.76, 3: 0.95}, "kind": "heroCards", "amount": 5}, 3: {"id": "buy_unit_bundle", "title": "5종 유닛 훈련 세트", "desc": "5종 유닛 전체 카드 각 +3장 지급", "currency": "gold", "cost": 550, "color": {1: 0.49, 2: 0.83, 3: 0.48}, "kind": "allUnits", "amount": 3}, 4: {"id": "buy_pet_food", "title": "고급 펫 먹이 5개", "desc": "펫 레벨업에 필요한 펫 먹이 +5개", "currency": "gold", "cost": 350, "color": {1: 0.89, 2: 0.58, 3: 0.25}, "kind": "petFood", "amount": 5}}
	SHOP_CHEST_ITEMS = {1: {"id": "buy_victory_chest", "title": "승리 보상 상자 (1개)", "desc": "골드·영웅카드·유닛카드2종·부적 (5종 보상)", "currency": "gold", "cost": 600, "color": {1: 0.98, 2: 0.81, 3: 0.31}, "kind": "chest", "amount": 1}, 2: {"id": "buy_epic_gear", "title": "유니크~신화 부적 소환", "desc": "부적 30종 중 유니크(80%) / 신화(20%) 1개", "currency": "gems", "cost": 25, "color": {1: 0.72, 2: 0.49, 3: 0.99}, "kind": "epicGear", "amount": 1}, 3: {"id": "buy_pet_egg", "title": "신비한 펫 알 부화", "desc": "랜덤 펫 1마리 획득 (중복 시 펫 조각)", "currency": "gems", "cost": 20, "color": {1: 0.56, 2: 0.88, 3: 0.92}, "kind": "petEgg", "amount": 1}, 4: {"id": "buy_gem_pack", "title": "보석 지원 상자", "desc": "보석 +20개 지급 (골드 교환 상품)", "currency": "gold", "cost": 3000, "color": {1: 0.78, 2: 0.53, 3: 1.0}, "kind": "gems", "amount": 20}}
	HERO_SHOP_CATALOG = {1: {"id": "human", "name": "인간 영웅 (보유 중)", "desc": "성광 폭격 · 기사/궁수/매지션/그리핀/그랜드마스터", "status": "owned", "color": {1: 0.38, 2: 0.72, 3: 0.92}}, 2: {"id": "orc", "name": "오크 영웅 (출시 예정)", "desc": "전쟁의 함성 · 오크전사/도끼병/주술사/와이번/워치프", "status": "coming", "color": {1: 0.98, 2: 0.38, 3: 0.29}}, 3: {"id": "elf", "name": "엘프 영웅 (출시 예정)", "desc": "별빛 화살비 · 파수병/장궁수/드루이드/히포그리프", "status": "coming", "color": {1: 0.49, 2: 0.83, 3: 0.48}}, 4: {"id": "dwarf", "name": "드워프 영웅 (출시 예정)", "desc": "룬 포격 · 방패병/소총수/대장장이/자이로콥터/전차", "status": "coming", "color": {1: 0.94, 2: 0.76, 3: 0.28}}, 5: {"id": "necromancer", "name": "네크로맨서 (출시 예정)", "desc": "망자의 부름 · 해골병/저주술사/본드래곤/데스나이트", "status": "coming", "color": {1: 0.71, 2: 0.48, 3: 0.98}}}
	QUEST_DEFS = {1: {"id": "dq_win_1", "tab": "daily", "title": "오늘의 첫 승리", "desc": "전투에서 1회 승리하기", "statKey": "wins", "target": 1, "rewardType": "gold", "rewardAmt": 300, "rewardLabel": "+300G"}, 2: {"id": "dq_skill_3", "tab": "daily", "title": "지휘관의 일격", "desc": "영웅 광역 마법 3회 시전하기", "statKey": "heroSkills", "target": 3, "rewardType": "heroCards", "rewardAmt": 3, "rewardLabel": "영웅카드 +3"}, 3: {"id": "dq_chest_1", "tab": "daily", "title": "보물 상자 개봉", "desc": "승리 보상 상자 1회 열기", "statKey": "chestsOpened", "target": 1, "rewardType": "gems", "rewardAmt": 15, "rewardLabel": "보석 +15"}, 4: {"id": "dq_shop_1", "tab": "daily", "title": "상점 첫 거래", "desc": "상점에서 상품 1회 구매하기", "statKey": "shopBuys", "target": 1, "rewardType": "petFood", "rewardAmt": 4, "rewardLabel": "펫먹이 +4"}, 5: {"id": "aq_win_5", "tab": "achieve", "title": "백전노장 지휘관", "desc": "누적 전투 5회 승리 달성", "statKey": "wins", "target": 5, "rewardType": "chest", "rewardAmt": 1, "rewardLabel": "보상상자 +1"}, 6: {"id": "aq_equip_up_3", "tab": "achieve", "title": "대장간의 달인", "desc": "부적 강화 누적 3회 달성", "statKey": "equipUpgrades", "target": 3, "rewardType": "gems", "rewardAmt": 25, "rewardLabel": "보석 +25"}, 7: {"id": "aq_pet_lv_3", "tab": "achieve", "title": "든든한 동반자", "desc": "펫 레벨업 누적 2회 달성", "statKey": "petUpgrades", "target": 2, "rewardType": "gold", "rewardAmt": 600, "rewardLabel": "+600G"}, 8: {"id": "aq_stage_8", "tab": "achieve", "title": "왕국 정복자", "desc": "스테이지 8단계 이상 도달", "statKey": "stage", "target": 8, "rewardType": "heroCards", "rewardAmt": 6, "rewardLabel": "영웅카드 +6"}}
	RANK_NPCS = {1: {"name": "태양왕 아서", "hero": "인간 영웅", "power": 4850, "stage": 24, "wins": 68}, 2: {"name": "강철군주 발드", "hero": "인간 영웅", "power": 3920, "stage": 19, "wins": 52}, 3: {"name": "성광기사 루나", "hero": "인간 영웅", "power": 3180, "stage": 16, "wins": 41}, 4: {"name": "폭풍마도사 카인", "hero": "인간 영웅", "power": 2540, "stage": 13, "wins": 30}, 5: {"name": "황금그리핀단", "hero": "인간 영웅", "power": 1980, "stage": 10, "wins": 21}, 6: {"name": "초원수호자 레오", "hero": "인간 영웅", "power": 1420, "stage": 8, "wins": 12}, 7: {"name": "신입사령관 민수", "hero": "인간 영웅", "power": 980, "stage": 5, "wins": 5}, 8: {"name": "견습기사 하루", "hero": "인간 영웅", "power": 620, "stage": 3, "wins": 2}}
	PETS_ENABLED = false
	SHOP_ICON = {"buy_gold_pack": "gold_pack", "buy_hero_cards": "hero_cards", "buy_unit_bundle": "unit_kit", "buy_pet_food": "pet_food", "buy_victory_chest": "chest", "buy_epic_gear": "epic_gear", "buy_pet_egg": "pet_egg", "buy_gem_pack": "gems"}
	REWARD_ICON = {"gold": "gold_pack", "gems": "gems", "heroCards": "hero_cards", "petFood": "pet_food", "chest": "chest"}
	var __it7 = {1: SHOP_DAILY_ITEMS, 2: SHOP_CHEST_ITEMS}
	for _u_2 in L.ipairs(__it7):
		var list = __it7[_u_2]
		for i in L.irange(L.length(list), 1, (-1)):
			if ((list.get(L.k(i)).get("kind") == "petFood") or (list.get(L.k(i)).get("kind") == "petEgg")):
				L.tremove(list, i)
	SHOP_TABS = {1: {"id": "daily", "label": "일일 상점"}, 2: {"id": "chest", "label": "소환·상자"}, 3: {"id": "hero_shop", "label": "영웅"}}
	QUEST_TABS = {1: {"id": "daily", "label": "일일 퀘스트"}, 2: {"id": "achieve", "label": "업적"}}
	RANK_TABS = {1: {"id": "power", "label": "전투력"}, 2: {"id": "rank", "label": "랭크 점수"}, 3: {"id": "wins", "label": "승수"}}
	HERO_BTN = {"x": 450, "y": 380, "w": 230, "h": 78}
	SEASON_BTN = {"x": 476, "y": 222, "w": 206, "h": 80}
	reveal = null
	revealImgs = null
	REVEAL_OPEN_T = 1.0
	REVEAL_STEP = 0.22
	revealPetThumbs = {}

func rollPct(pct = null, _x1 = null, _x2 = null, _x3 = null):
	if (forceRoll == "success"):
		return true
	if (forceRoll == "fail"):
		return false
	if (pct >= 100):
		return true
	if (pct <= 0):
		return false
	return (L.random(1, 100) <= pct)

func petStar(prog = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(prog)):
		return 1
	var s = (prog.get("star") if L.t(prog.get("star")) else 1)
	if (s < 1):
		s = 1
	if (s > PET_STAR.get("max")):
		s = PET_STAR.get("max")
	return s

func petStarBonusPct(prog = null, _x1 = null, _x2 = null, _x3 = null):
	return ((petStar(prog) - 1) * PET_STAR.get("bonusPerStar"))

func petStarMult(prog = null, _x1 = null, _x2 = null, _x3 = null):
	return (1 + L.div(petStarBonusPct(prog), 100))

func petStarStep(prog = null, _x1 = null, _x2 = null, _x3 = null):
	var s = petStar(prog)
	if (s >= PET_STAR.get("max")):
		return null
	return PET_STAR.get("steps").get(L.k(s))

func petShards(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	var pr = (Account.get("pets").get(L.k(petId)) if L.t(Account.get("pets")) else Account.get("pets"))
	if (not L.t(pr)):
		return 0
	return (pr.get("shards") if L.t(pr.get("shards")) else 0)

func starUpPet(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var prog = Account.get("pets").get(L.k(petId))
	var pd = PET_BY_ID.get(L.k(petId))
	if (((not L.t(prog)) or (not L.t(prog.get("owned")))) or (not L.t(pd))):
		return null
	var st = petStarStep(prog)
	if (not L.t(st)):
		setToast(("[" + L.tostring(pd.get("name")) + "] 이미 최고 ★" + L.tostring(PET_STAR.get("max")) + "이에요!"), pd.get("color"), 2.4)
		return null
	var sh = (prog.get("shards") if L.t(prog.get("shards")) else 0)
	if (sh < st.get("need")):
		setToast(("펫 조각이 부족해요! (" + L.tostring(sh) + "/" + L.tostring(st.get("need")) + "개)"), {1: 1.0, 2: 0.5, 3: 0.45}, 2.4)
		return null
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < st.get("gold")):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(st.get("gold")) + "G)"), {1: 0.98, 2: 0.52, 3: 0.41}, 2.4)
		return null
	Account["gold"] = (Account.get("gold") - st.get("gold"))
	if L.t(rollPct(st.get("rate"))):
		prog["shards"] = (sh - st.get("need"))
		prog["star"] = (petStar(prog) + 1)
		setToast(("[" + L.tostring(pd.get("name")) + "] ★" + L.tostring(prog.get("star")) + " 승급 성공! 능력치 +" + L.tostring(petStarBonusPct(prog)) + "%"), pd.get("color"), 2.8)
		return "ok"
	prog["shards"] = L.lmax(0, (sh - st.get("lose")))
	setToast(("[" + L.tostring(pd.get("name")) + "] 승급 실패… 조각 " + L.tostring(st.get("lose")) + "개를 잃었어요. (펫 · ★ 유지)"), {1: 0.75, 2: 0.75, 3: 0.8}, 2.8)
	return "fail"

func isInside(px = null, py = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= rx) and (px <= (rx + rw))) and (py >= ry)) and (py <= (ry + rh)))

func setToast(msg = null, col = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	toastMsg = msg
	toastColor = (col if L.t(col) else {1: 0.85, 2: 0.97, 3: 0.92})
	toastTimer = (sec if L.t(sec) else 2.6)

func init_(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(Account.get("metaSystemsInitialized")):
		Account["pets"] = (Account.get("pets") if L.t(Account.get("pets")) else {})
		Account["stats"] = (Account.get("stats") if L.t(Account.get("stats")) else {"wins": 0, "heroSkills": 0, "chestsOpened": 0, "shopBuys": 0, "equipUpgrades": 0, "petUpgrades": 0})
		Account["claimedQuests"] = (Account.get("claimedQuests") if L.t(Account.get("claimedQuests")) else {})
		return
	Account["metaSystemsInitialized"] = true
	Account["petFood"] = (Account.get("petFood") if L.t(Account.get("petFood")) else 6)
	Account["pets"] = (Account.get("pets") if L.t(Account.get("pets")) else {})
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

func migratePets(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(Account.get("petsV24"))) and L.t(Account.get("petsV18"))):
		Account["petsV24"] = true
		var __it1 = (Account.get("pets") if L.t(Account.get("pets")) else {})
		for pid in L.pairs(__it1):
			var pr = __it1[pid]
			if (L.type_(pr) == "table"):
				if (pr.get("star") == null):
					pr["star"] = 1
				if (pr.get("shards") == null):
					pr["shards"] = 0
	if L.t(Account.get("petsV18")):
		return
	Account["petsV18"] = true
	var food = 0
	var __it2 = (Account.get("pets") if L.t(Account.get("pets")) else {})
	for pid_2 in L.pairs(__it2):
		var pr_2 = __it2[pid_2]
		if (((not L.t(PET_BY_ID.get(L.k(pid_2)))) and L.t(pr_2)) and L.t(pr_2.get("owned"))):
			food = ((food + 6) + (((pr_2.get("level") if L.t(pr_2.get("level")) else 1) - 1) * 2))
	var newPets = {}
	var __it3 = (Account.get("pets") if L.t(Account.get("pets")) else {})
	for pid_3 in L.pairs(__it3):
		var pr_3 = __it3[pid_3]
		if L.t(PET_BY_ID.get(L.k(pid_3))):
			newPets[L.k(pid_3)] = pr_3
	Account["pets"] = newPets
	Account["petFood"] = ((Account.get("petFood") if L.t(Account.get("petFood")) else 0) + food)
	if (not L.t(PET_BY_ID.get(L.k((Account.get("equippedPetId") if L.t(Account.get("equippedPetId")) else ""))))):
		Account["equippedPetId"] = ""

func petsUnlocked(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(PETS_ENABLED)):
		return false
	return (TEST_OPEN if L.t(TEST_OPEN) else ((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1) >= PET_UNLOCK_HERO_LV))

func ownsAnyPet(Account = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(PET_DEFS):
		var pd = PET_DEFS[_u]
		var pr = Account.get("pets").get(L.k(pd.get("id")))
		if (L.t(pr) and L.t(pr.get("owned"))):
			return true
	return false

func claimFreePet(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	migratePets(Account)
	if ((not L.t(petsUnlocked(Account))) or L.t(ownsAnyPet(Account))):
		return false
	var pd = PET_BY_ID.get(L.k(petId))
	if (not L.t(pd)):
		return false
	Account.get("pets")[L.k(petId)] = {"owned": true, "level": 1, "star": 1, "shards": 0}
	Account["equippedPetId"] = petId
	setToast(("[" + L.tostring(pd.get("name")) + "] 펫을 데려왔어요! 먹이로 10단계까지 키워 보세요."), pd.get("color"), 3.0)
	return true

func getActivePetInfo(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	migratePets(Account)
	var pid = Account.get("equippedPetId")
	if (((not L.t(pid)) or (not L.t(Account.get("pets").get(L.k(pid))))) or (not L.t(Account.get("pets").get(L.k(pid)).get("owned")))):
		return [null, null]
	return [PET_BY_ID.get(L.k(pid)), Account.get("pets").get(L.k(pid))]

func getPetBonuses(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var b = {"mineGold": 0, "aoePower": 0, "armyAtkPct": 0, "armyHpPct": 0, "armyDef": 0, "heroSpeed": 0, "cdReduce": 0, "meleeHpPct": 0, "meleeAtkPct": 0, "archerRangePct": 0, "rangedAtkPct": 0, "mageAtkPct": 0, "bldHpPct": 0, "bldAtkPct": 0, "workerSpeedPct": 0, "goldPct": 0, "defPct": 0}
	if (not L.t(petsUnlocked(Account))):
		return b
	var __m = getActivePetInfo(Account)
	var pd = __m[0] if __m.size() > 0 else null
	var prog = __m[1] if __m.size() > 1 else null
	if ((not L.t(pd)) or (not L.t(prog))):
		return b
	var lv = (prog.get("level") if L.t(prog.get("level")) else 1)
	if (pd.get("id") == "mole"):
		b["mineGold"] = (2 + lv)
		b["workerSpeedPct"] = (3 * lv)
	elif (pd.get("id") == "boar"):
		b["meleeHpPct"] = (3 + (2 * lv))
		b["meleeAtkPct"] = (2 + (2 * lv))
	elif (pd.get("id") == "owl"):
		b["archerRangePct"] = (2 + lv)
		b["rangedAtkPct"] = (2 + (2 * lv))
	elif (pd.get("id") == "fox"):
		b["mageAtkPct"] = (3 + (2 * lv))
		b["aoePower"] = (2 + (3 * lv))
	elif (pd.get("id") == "turtle"):
		b["bldHpPct"] = (3 + (2 * lv))
		b["bldAtkPct"] = (3 + (2 * lv))
	elif (pd.get("id") == "puppy"):
		b["armyAtkPct"] = (10 + (2 * (lv - 1)))
		b["goldPct"] = (10 + (2 * (lv - 1)))
		b["defPct"] = (10 + (2 * (lv - 1)))
	var boost = (Account.get("petBoostCache") if L.t(Account.get("petBoostCache")) else 0)
	var starPct = petStarBonusPct(prog)
	boost = (boost + starPct)
	if (boost > 0):
		for k in L.pairs(b):
			var v = b[k]
			b[L.k(k)] = L.div(L.floor_((((v * (1 + L.div(boost, 100))) * 10) + 0.5)), 10)
	return b

func petEffectNext(petId = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	if (petId == "mole"):
		return {1: ("+" + L.tostring((2 + lv)) + "G"), 2: ("+" + L.tostring((3 * lv)) + "%")}
	elif (petId == "boar"):
		return {1: ("+" + L.tostring((3 + (2 * lv))) + "%"), 2: ("+" + L.tostring((2 + (2 * lv))) + "%")}
	elif (petId == "owl"):
		return {1: ("+" + L.tostring((2 + lv)) + "%"), 2: ("+" + L.tostring((2 + (2 * lv))) + "%")}
	elif (petId == "fox"):
		return {1: ("+" + L.tostring((3 + (2 * lv))) + "%"), 2: ("+" + L.tostring((2 + (3 * lv))))}
	elif (petId == "turtle"):
		return {1: ("+" + L.tostring((3 + (2 * lv))) + "%"), 2: ("+" + L.tostring((3 + (2 * lv))) + "%")}
	elif (petId == "puppy"):
		return {1: ("+" + L.tostring((10 + (2 * (lv - 1)))) + "%"), 2: ("+" + L.tostring((10 + (2 * (lv - 1)))) + "%")}
	return {1: "", 2: ""}

func petEffectLines(petId = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	if (petId == "mole"):
		return {1: ("일꾼 채굴 +" + L.tostring((2 + lv)) + "G"), 2: ("일꾼 이동 속도 +" + L.tostring((3 * lv)) + "%")}
	elif (petId == "boar"):
		return {1: ("전사·창병 계열 체력 +" + L.tostring((3 + (2 * lv))) + "%"), 2: ("전사·창병 계열 공격 +" + L.tostring((2 + (2 * lv))) + "%")}
	elif (petId == "owl"):
		return {1: ("궁수 사거리 +" + L.tostring((2 + lv)) + "%"), 2: ("궁수·그리폰 계열 공격 +" + L.tostring((2 + (2 * lv))) + "%")}
	elif (petId == "fox"):
		return {1: ("마법사 공격 +" + L.tostring((3 + (2 * lv))) + "%"), 2: ("영웅 광역 마법 피해 +" + L.tostring((2 + (3 * lv))))}
	elif (petId == "turtle"):
		return {1: ("캐슬·방어 타워 체력 +" + L.tostring((3 + (2 * lv))) + "%"), 2: ("캐슬·방어 타워 공격 +" + L.tostring((3 + (2 * lv))) + "%")}
	elif (petId == "puppy"):
		var v = (10 + (2 * (lv - 1)))
		return {1: ("아군 공격 · 골드 획득 +" + L.tostring(v) + "%"), 2: ("아군 방어 +" + L.tostring(v) + "%")}
	return {1: "", 2: ""}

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
	setToast(("[" + L.tostring((pd.get("name") if L.t(pd) else petId)) + "] 동행 펫으로 장착했습니다! 전투에 함께 출격합니다."), (pd.get("color") if L.t(pd) else {1: 0.6, 2: 0.91, 3: 0.58}), 2.6)
	return true

func levelUpPet(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var prog = Account.get("pets").get(L.k(petId))
	var pd = PET_BY_ID.get(L.k(petId))
	if (((not L.t(prog)) or (not L.t(prog.get("owned")))) or (not L.t(pd))):
		return false
	if ((prog.get("level") if L.t(prog.get("level")) else 1) >= PET_MAX):
		setToast(("[" + L.tostring(pd.get("name")) + "] 이미 최고 단계(10)예요! 전투에 직접 참여합니다."), pd.get("color"), 2.4)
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
	if (prog.get("level") >= PET_MAX):
		setToast(("[" + L.tostring(pd.get("name")) + "] 10단계 달성! 이제 전투에 직접 참여합니다!"), pd.get("color"), 3.2)
	else:
		setToast(("[" + L.tostring(pd.get("name")) + "] " + L.tostring(prog.get("level")) + "단계 성장 완료!"), pd.get("color"), 2.6)
	return true

func buyShopItem(Account = null, item = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	if (((item.get("kind") == "petFood") or (item.get("kind") == "petEgg")) and (not L.t(petsUnlocked(Account)))):
		setToast(("펫은 영웅 Lv." + L.tostring(PET_UNLOCK_HERO_LV) + "에 해금돼요!"), {1: 1.0, 2: 0.65, 3: 0.45}, 2.4)
		return false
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
		startReveal("gems", "보석 상자를 여는 중...", {1: {"title": ("보석 +" + L.tostring(item.get("amount")) + "개"), "sub": "보석은 부적 소환 · 펫 알 부화에 써요", "color": {1: 0.81, 2: 0.57, 3: 1.0}, "icon": LobbyUI.ui.get("gem")}}, Account)
	elif (item.get("kind") == "heroCards"):
		Account["heroCards"] = ((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) + item.get("amount"))
		setToast(("영웅 카드 +" + L.tostring(item.get("amount")) + "장 구매 완료!"), {1: 0.42, 2: 0.86, 3: 1.0}, 2.5)
	elif ((item.get("kind") == "allUnits") and L.t(HeroInv)):
		HeroInv.init_(Account)
		var __it4 = HeroInv.UNIT_DEFS
		for _u in L.ipairs(__it4):
			var ud = __it4[_u]
			Account.get("unitProgress").get(L.k(ud.get("id")))["cards"] = (Account.get("unitProgress").get(L.k(ud.get("id"))).get("cards") + item.get("amount"))
		setToast(("5종 유닛 카드 각 +" + L.tostring(item.get("amount")) + "장 획득 완료!"), {1: 0.45, 2: 1.0, 3: 0.65}, 2.6)
	elif (item.get("kind") == "petFood"):
		Account["petFood"] = ((Account.get("petFood") if L.t(Account.get("petFood")) else 0) + item.get("amount"))
		setToast(("고급 펫 먹이 +" + L.tostring(item.get("amount")) + "개 구매 완료!"), {1: 1.0, 2: 0.72, 3: 0.38}, 2.5)
	elif ((item.get("kind") == "chest") and L.t(HeroInv)):
		HeroInv.grantVictoryChest(Account)
		var rws = HeroInv.openOneChest(Account)
		revealVictoryChest(Account, HeroInv, rws)
	elif ((item.get("kind") == "epicGear") and L.t(HeroInv)):
		HeroInv.init_(Account)
		var kind = HeroInv.KIND_ORDER.get(L.k(L.random(1, L.length(HeroInv.KIND_ORDER))))
		var rar = "unique"
		if (L.random(1, 100) <= 20):
			rar = "mythic"
		var newGear = HeroInv.createItem(kind, rar, 1)
		L.tinsert(Account.get("inventory"), newGear)
		var rInfo = HeroInv.RARITY.get(L.k(rar))
		setToast(("[" + L.tostring(rInfo.get("label")) + "] " + L.tostring(newGear.get("name")) + " 소환 성공! 가방에 보관됨."), rInfo.get("color"), 3.0)
		var km = HeroInv.KIND_META.get(L.k(newGear.get("kind")))
		startReveal("epicGear", "부적 소환 중...", {1: {"title": ("[" + L.tostring(rInfo.get("label")) + "] " + L.tostring(newGear.get("name"))), "sub": (L.tostring(km.get("statLabel")) + " +" + L.tostring(HeroInv.getItemStatValue(newGear)) + L.tostring(km.get("unit")) + " · 가방에 보관됨"), "color": rInfo.get("color"), "item": newGear, "big": (rar == "mythic")}}, Account)
	elif (item.get("kind") == "petEgg"):
		migratePets(Account)
		var pd = PET_DEFS.get(L.k(L.random(1, L.length(PET_DEFS))))
		var chosenId = pd.get("id")
		var have = Account.get("pets").get(L.k(chosenId))
		if (L.t(have) and L.t(have.get("owned"))):
			var add = PET_STAR.get("dupShards")
			have["shards"] = ((have.get("shards") if L.t(have.get("shards")) else 0) + add)
			setToast(("중복 펫 [" + L.tostring(pd.get("name")) + "] 부화! → " + L.tostring(pd.get("name")) + " 조각 +" + L.tostring(add) + "개 (대장간에서 ★ 승급)"), pd.get("color"), 3.0)
			startReveal("petEgg", "알이 꿈틀꿈틀...", {1: {"title": (L.tostring(pd.get("name")) + " 조각 +" + L.tostring(add)), "sub": "이미 있는 펫이라 조각으로 바꿨어요 · 대장간에서 ★ 승급", "color": pd.get("color"), "icon": petThumb(pd.get("id"))}}, Account)
		else:
			Account.get("pets")[L.k(chosenId)] = {"owned": true, "level": 1, "star": 1, "shards": 0}
			if ((Account.get("equippedPetId") if L.t(Account.get("equippedPetId")) else "") == ""):
				Account["equippedPetId"] = chosenId
			setToast(("새 펫 [" + L.tostring(pd.get("name")) + "] 부화 성공! 영웅 → 펫 탭에서 확인하세요"), pd.get("color"), 3.2)
			startReveal("petEgg", "알이 꿈틀꿈틀...", {1: {"title": ("새 펫! " + L.tostring(pd.get("name"))), "sub": "영웅 → 펫 탭에서 함께할 수 있어요", "color": pd.get("color"), "icon": petThumb(pd.get("id")), "big": true}}, Account)
	return true

func buyOrSelectHero(Account = null, heroId = null, _x1 = null, _x2 = null, _x3 = null):
	HeroRoster.initAccount(Account)
	var h = HeroRoster.getHero(heroId)
	if (not L.t(h)):
		return false
	HeroRoster.refreshUnlocks(Account)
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
	setToast(("[" + L.tostring(h.get("name")) + "] 해금! 출전 영웅으로 골랐어요. 스킬: " + L.tostring(h.get("skillName"))), h.get("color"), 3.2)
	startReveal("epicGear", "새 영웅 합류...", {1: {"title": h.get("name"), "sub": (L.tostring(h.get("title")) + " · 스킬: " + L.tostring(h.get("skillName"))), "color": h.get("color"), "icon": LobbyUI.heroFaceImage(heroId), "big": true}, 2: {"title": "전용 유닛 합류!", "sub": (L.tostring(HeroRoster.exclusiveNames(heroId)) + " · 군대 화면에서 출전"), "color": h.get("color")}}, Account)
	return true

func computeCombatPower(Account = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var power = (((450 + ((Account.get("level") if L.t(Account.get("level")) else 1) * 35)) + ((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1) * 140)) + ((Account.get("stage") if L.t(Account.get("stage")) else 1) * 40))
	if L.t(HeroInv):
		HeroInv.init_(Account)
		var hb = HeroInv.getHeroBonuses(Account)
		power = (((((power + (hb.get("aoePower") * 12)) + (hb.get("aoeRadius") * 4)) + (hb.get("armyAtkPct") * 15)) + (hb.get("armyHpPct") * 12)) + (hb.get("armyDef") * 25))
		var __it5 = HeroInv.UNIT_DEFS
		for _u in L.ipairs(__it5):
			var ud = __it5[_u]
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
	var __lf6 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		if (a.get(L.k(key)) == b.get(L.k(key))):
			return (a.get("power") > b.get("power"))
		return (a.get(L.k(key)) > b.get(L.k(key)))
	L.tsort(list, __lf6)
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
	LG.setColor(0.1, 0.11, 0.18)
	LG.circle("fill", (px - 3), (py - 3), 1.5)
	LG.circle("fill", (px + 3), (py - 3), 1.5)
	LG.setColor(1.0, 0.95, 0.66)
	LG.printf(("펫 Lv." + L.tostring(prog.get("level"))), (px - 28), (py - 24), 56, "center")

func drawPetScreen(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	pass

func icon(name = null, x = null, y = null, size = null, dim = null, _x1 = null, _x2 = null, _x3 = null):
	var K = LobbyUI.kit()
	var im = K.get("icons").get(L.k(name))
	if (not L.t(im)):
		return
	if L.t(dim):
		LG.setColor(0.45, 0.46, 0.52)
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

func heroCardRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((i - 1), 2)
	var r = L.floor_(L.div((i - 1), 2))
	return [(18 + (c * 346)), (194 + (r * 222)), 338, 212]

func heroBtnRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = heroCardRect(i)
	var x = __m[0] if __m.size() > 0 else null
	var y = __m[1] if __m.size() > 1 else null
	var w = __m[2] if __m.size() > 2 else null
	var h = __m[3] if __m.size() > 3 else null
	return [(x + 12), (y + 142), (w - 24), 56]

func drawShopScreen(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var LB = LobbyUI
	if (shopTab == "hero_shop"):
		HeroRoster.initAccount(Account)
		HeroRoster.refreshUnlocks(Account)
		var wins = (Account.get("stats").get("wins") if L.t(Account.get("stats")) else 0)
		var f = LG.getFont()
		var __it8 = HeroRoster.ORDER
		for i in L.ipairs(__it8):
			var hid = __it8[i]
			var h = HeroRoster.HEROES.get(L.k(hid))
			var __m = heroCardRect(i)
			var x = __m[0] if __m.size() > 0 else null
			var y = __m[1] if __m.size() > 1 else null
			var w = __m[2] if __m.size() > 2 else null
			var hh = __m[3] if __m.size() > 3 else null
			var owned = (Account.get("ownedHeroes").get(L.k(hid)) == true)
			var selected = (Account.get("selectedHeroId") == hid)
			LB.get("panel").call(x, y, w, hh, ("hi" if L.t(selected) else ("wood" if L.t(owned) else "dark")))
			LobbyUI.drawHeroFace(Account, hid, Account.get("playerColor"), (x + 12), (y + 14), 112, ({1: 1.0, 2: 0.84, 3: 0.35} if L.t(selected) else ({1: 0.82, 2: 0.62, 3: 0.37} if L.t(owned) else {1: 0.45, 2: 0.46, 3: 0.52})), 1.0)
			if (not L.t(owned)):
				LG.setColor(0, 0, 0, 0.45)
				LG.rectangle("fill", (x + 12), (y + 14), 112, 112, 10)
				LB.get("icon").call("lock", (x + 48), (y + 50), 40)
			var nmS = L.lmin(1.0, L.div(192, L.lmax(1, f.getWidth(h.get("name")))))
			LB.get("text").call(h.get("name"), (x + 134), ((y + 16) + ((1 - nmS) * 14)), 196, "left", nmS, {1: ((h.get("color").get(1) * 0.4) + 0.6), 2: ((h.get("color").get(2) * 0.4) + 0.6), 3: ((h.get("color").get(3) * 0.4) + 0.6)})
			LB.get("text").call((h.get("title") if L.t(h.get("title")) else ""), (x + 134), (y + 50), 196, "left", 0.85, {1: 0.9, 2: 0.9, 3: 0.95})
			LB.get("text").call(("스킬: " + L.tostring(h.get("skillName"))), (x + 134), (y + 78), 196, "left", 0.85, {1: 1, 2: 0.85, 3: 0.45})
			LB.get("text").call(("주변: " + L.tostring((h.get("auraShort") if L.t(h.get("auraShort")) else ""))), (x + 134), (y + 106), 196, "left", 0.85, {1: 0.6, 2: 1, 3: 0.75})
			var __m_2 = heroBtnRect(i)
			var bx = __m_2[0] if __m_2.size() > 0 else null
			var by = __m_2[1] if __m_2.size() > 1 else null
			var bw = __m_2[2] if __m_2.size() > 2 else null
			var bh = __m_2[3] if __m_2.size() > 3 else null
			if L.t(selected):
				LB.get("button").call(bx, by, bw, bh, "출전 중 ★", "green", false, 1.0)
			elif L.t(owned):
				LB.get("button").call(bx, by, bw, bh, "출전하기", "blue", true, 1.0)
			else:
				var can = ((Account.get("gems") if L.t(Account.get("gems")) else 0) >= (h.get("unlockCost") if L.t(h.get("unlockCost")) else 0))
				LB.get("button").call(bx, by, bw, bh, ("보석 " + L.tostring((h.get("unlockCost") if L.t(h.get("unlockCost")) else 0)) + "  ·  " + L.tostring((h.get("unlockWins") if L.t(h.get("unlockWins")) else 0)) + "승(지금 " + L.tostring(wins) + ")"), ("purple" if L.t(can) else "gray"), true, 0.85)
		LB.get("text").call(("카드를 누르면 스킬 설명 · " + "승리 수를 채우면 무료로 열려요"), 18, 1090, 684, "center", 0.85, {1: 0.9, 2: 0.85, 3: 0.7})
		return
	var items = (SHOP_DAILY_ITEMS if (shopTab == "daily") else SHOP_CHEST_ITEMS)
	for i_2 in L.ipairs(items):
		var it = items[i_2]
		var __m_3 = shopCardRect(i_2)
		var x_2 = __m_3[0] if __m_3.size() > 0 else null
		var y_2 = __m_3[1] if __m_3.size() > 1 else null
		var w_2 = __m_3[2] if __m_3.size() > 2 else null
		var h_2 = __m_3[3] if __m_3.size() > 3 else null
		var canAfford = (((it.get("currency") == "gold") and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= it.get("cost"))) or ((Account.get("gems") if L.t(Account.get("gems")) else 0) >= it.get("cost")))
		LB.get("panel").call(x_2, y_2, w_2, h_2, "wood")
		LG.setColor(it.get("color").get(1), it.get("color").get(2), it.get("color").get(3), 0.22)
		LG.circle("fill", (x_2 + L.div(w_2, 2)), (y_2 + 128), 92)
		icon((SHOP_ICON.get(L.k(it.get("id"))) if L.t(SHOP_ICON.get(L.k(it.get("id")))) else "chest"), ((x_2 + L.div(w_2, 2)) - 88), (y_2 + 40), 176)
		LB.get("text").call(it.get("title"), (x_2 + 14), (y_2 + 232), (w_2 - 28), "center", 1.15, {1: 1, 2: 0.95, 3: 0.75})
		LB.get("text").call(it.get("desc"), (x_2 + 24), (y_2 + 270), (w_2 - 48), "center", 0.9, {1: 0.95, 2: 0.9, 3: 0.82})
		var __m_4 = shopBuyRect(i_2)
		var bx_2 = __m_4[0] if __m_4.size() > 0 else null
		var by_2 = __m_4[1] if __m_4.size() > 1 else null
		var bw_2 = __m_4[2] if __m_4.size() > 2 else null
		var bh_2 = __m_4[3] if __m_4.size() > 3 else null
		var costText = ((L.tostring(it.get("cost")) + " 골드") if (it.get("currency") == "gold") else ("보석 " + L.tostring(it.get("cost"))))
		LB.get("button").call(bx_2, by_2, bw_2, bh_2, costText, ("gold" if (it.get("currency") == "gold") else "purple"), canAfford, 1.2)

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
	var __it9 = questRows(Account)
	for i in L.ipairs(__it9):
		var q = __it9[i]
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
				LG.setColor(0.16, 0.4, 0.62)
			else:
				LG.setColor(0.17, 0.17, 0.34)
			LG.rectangle("fill", 18, y, 684, 76, 14)
			LG.setColor(0.99, 0.81, 0.34, (0.95 if L.t(entry.get("isPlayer")) else 0.45))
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
		LG.setColor(0.09, 0.1, 0.18, (0.92 * a))
		LG.rectangle("fill", 40, 1040, 640, 56, 14)
		LG.setColor(0.99, 0.82, 0.35, (0.8 * a))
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
			var __it10 = HeroRoster.ORDER
			for i in L.ipairs(__it10):
				var hid = __it10[i]
				var __m = heroBtnRect(i)
				var bx = __m[0] if __m.size() > 0 else null
				var by = __m[1] if __m.size() > 1 else null
				var bw = __m[2] if __m.size() > 2 else null
				var bh = __m[3] if __m.size() > 3 else null
				if L.t(inRect(x, y, bx, by, bw, bh)):
					buyOrSelectHero(Account, hid)
					return
				var __m_2 = heroCardRect(i)
				var cx = __m_2[0] if __m_2.size() > 0 else null
				var cy = __m_2[1] if __m_2.size() > 1 else null
				var cw = __m_2[2] if __m_2.size() > 2 else null
				var ch = __m_2[3] if __m_2.size() > 3 else null
				if L.t(inRect(x, y, cx, cy, cw, ch)):
					var h = HeroRoster.HEROES.get(L.k(hid))
					setToast(("[" + L.tostring(h.get("skillName")) + "] " + L.tostring(h.get("skillDesc")) + " · 주변: " + L.tostring((h.get("auraDesc") if L.t(h.get("auraDesc")) else ""))), h.get("color"), 3.6)
					return
		else:
			var items = (SHOP_DAILY_ITEMS if (shopTab == "daily") else SHOP_CHEST_ITEMS)
			for i_2 in L.ipairs(items):
				var it = items[i_2]
				var __m_3 = shopBuyRect(i_2)
				var bx_2 = __m_3[0] if __m_3.size() > 0 else null
				var by_2 = __m_3[1] if __m_3.size() > 1 else null
				var bw_2 = __m_3[2] if __m_3.size() > 2 else null
				var bh_2 = __m_3[3] if __m_3.size() > 3 else null
				if L.t(inRect(x, y, bx_2, by_2, bw_2, bh_2)):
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
		var __it11 = questRows(Account)
		for i_4 in L.ipairs(__it11):
			var q = __it11[i_4]
			var __m_4 = questBtnRect(i_4)
			var bx_3 = __m_4[0] if __m_4.size() > 0 else null
			var by_3 = __m_4[1] if __m_4.size() > 1 else null
			var bw_3 = __m_4[2] if __m_4.size() > 2 else null
			var bh_3 = __m_4[3] if __m_4.size() > 3 else null
			if L.t(inRect(x, y, bx_3, by_3, bw_3, bh_3)):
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

func revealImg(path = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(LOV.filesystem_getInfo(path)):
		var __m = L.pcall(Callable(LG, "newImage"), [path])
		var ok = __m[0] if __m.size() > 0 else null
		var im = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(im)):
			return im
	return null

func revealArt(kind = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(revealImgs)):
		revealImgs = {"chest": {1: revealImg("art/ui/chest_closed.png"), 2: revealImg("art/ui/chest_open.png")}, "epicGear": {1: revealImg("art/ui/reveal_scroll.png"), 2: revealImg("art/ui/reveal_scroll_open.png")}, "petEgg": {1: revealImg("art/ui/reveal_egg.png"), 2: revealImg("art/ui/reveal_egg_open.png")}, "gems": {1: revealImg("art/ui/reveal_gembox.png"), 2: revealImg("art/ui/reveal_gembox_open.png")}}
	return (revealImgs.get(L.k(kind)) if L.t(revealImgs.get(L.k(kind))) else revealImgs.get("chest"))

func startReveal(kind = null, headline = null, rewards = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	reveal = {"kind": kind, "start": LOV.timer_getTime(), "headline": headline, "rewards": rewards, "sfxOpen": false, "shown": 0}
	toastTimer = 0
	SFX.play("click")

func revealActive(_x1 = null, _x2 = null, _x3 = null):
	return (reveal != null)

func petThumb(id = null, _x1 = null, _x2 = null, _x3 = null):
	if (revealPetThumbs.get(L.k(id)) == null):
		revealPetThumbs[L.k(id)] = (revealImg(("art/pets/" + L.tostring(id) + "_thumb.png")) if L.t(revealImg(("art/pets/" + L.tostring(id) + "_thumb.png"))) else false)
	return (revealPetThumbs.get(L.k(id)) if L.t(revealPetThumbs.get(L.k(id))) else null)

func revealVictoryChest(Account = null, _mod_HeroInv = null, rws = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(rws)):
		return
	var item = Account.get("inventory").get(L.length(Account.get("inventory")))
	var list = {}
	for i in L.ipairs(rws):
		var rw = rws[i]
		var e = {"title": rw.get("title"), "sub": rw.get("desc"), "color": rw.get("color")}
		if (i == 1):
			e["icon"] = LobbyUI.ui.get("gold")
		elif (i == 5):
			e["item"] = item
			e["big"] = ((item.get("rarity") == "mythic") if L.t(item) else item)
		else:
			e["icon"] = LobbyUI.ic.get("card")
			e["tint"] = rw.get("color")
		L.tinsert(list, e)
	startReveal("chest", "승리 보상 상자 개봉!", list, Account)

func revealSlot(i = null, n = null, W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	if (n == 1):
		return [L.div(W, 2), (H * 0.34)]
	var row = (0 if (i <= 3) else 1)
	var col = ((i - 1) if (i <= 3) else (i - 4))
	var cnt = (L.lmin(3, n) if (row == 0) else (n - 3))
	var gap = 224
	var x0 = (L.div(W, 2) - L.div(((cnt - 1) * gap), 2))
	return [(x0 + (col * gap)), ((H * 0.25) + (row * 250))]

func revealClick(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var r = reveal
	if (not L.t(r)):
		return
	var t = (LOV.timer_getTime() - r.get("start"))
	var n = L.length(r.get("rewards"))
	var doneT = (((REVEAL_OPEN_T + 0.35) + ((n - 1) * REVEAL_STEP)) + 0.4)
	if (t < REVEAL_OPEN_T):
		r["start"] = (LOV.timer_getTime() - REVEAL_OPEN_T)
	elif (t < doneT):
		r["start"] = (LOV.timer_getTime() - doneT)
	else:
		reveal = null
		SFX.play("click")

func easeOutBack(x = null, _x1 = null, _x2 = null, _x3 = null):
	var c1 = 1.70158
	var c3 = 2.70158
	var m = (x - 1)
	return ((1 + (((c3 * m) * m) * m)) + ((c1 * m) * m))

func drawReveal(W = null, H = null, Account = null, _mod_HeroInv = null, _x1 = null, _x2 = null, _x3 = null):
	var r = reveal
	if (not L.t(r)):
		return
	var now = LOV.timer_getTime()
	var t = (now - r.get("start"))
	var n = L.length(r.get("rewards"))
	var art = revealArt(r.get("kind"))
	var opened = (t >= REVEAL_OPEN_T)
	var mythic = false
	var __it12 = r.get("rewards")
	for _u in L.ipairs(__it12):
		var rw = __it12[_u]
		if L.t(rw.get("big")):
			mythic = true
	if (L.t(opened) and (not L.t(r.get("sfxOpen")))):
		r["sfxOpen"] = true
		SFX.play(("hero" if L.t(mythic) else "coin"))
		if (L.t(Account) and (Account.get("vibrateOn") != false)):
			LOV.system_vibrate((0.25 if L.t(mythic) else 0.08))
	LG.setColor(0.07, 0.08, 0.15, L.lmin(0.92, (t * 3)))
	LG.rectangle("fill", 0, 0, W, H)
	var cx = L.div(W, 2)
	var cy = (H * 0.62)
	if L.t(opened):
		cy = (H * 0.82)
	var glowCol = (r.get("rewards").get(1).get("color") if L.t(r.get("rewards").get(1)) else {1: 1.0, 2: 0.84, 3: 0.36})
	if L.t(mythic):
		glowCol = {1: 0.95, 2: 0.65, 3: 0.18}
	if L.t(opened):
		var ot = (t - REVEAL_OPEN_T)
		var by = ((H * 0.34) if (n == 1) else (cy - 60))
		for k in range(0, int(13) + 1):
			var a = (L.div((k * PI), 7) + (ot * 0.6))
			LG.setColor(glowCol.get(1), glowCol.get(2), glowCol.get(3), (0.16 * L.lmin(1, (ot * 3))))
			LG.polygon("fill", cx, by, (cx + (cos((a - 0.1)) * 700)), (by + (sin((a - 0.1)) * 700)), (cx + (cos((a + 0.1)) * 700)), (by + (sin((a + 0.1)) * 700)))
	else:
		for k_2 in range(1, int(16) + 1):
			var ph = L.mod(((t * 1.3) + L.div(k_2, 16)), 1)
			var ang = (k_2 * 2.4)
			var d = (260 * (1 - ph))
			LG.setColor(glowCol.get(1), glowCol.get(2), glowCol.get(3), (0.7 * ph))
			LG.circle("fill", (cx + (cos(ang) * d)), ((cy - 90) + ((sin(ang) * d) * 0.7)), (3 + (4 * ph)))
		var gr = (120 + (60 * L.div(t, REVEAL_OPEN_T)))
		LG.setColor(glowCol.get(1), glowCol.get(2), glowCol.get(3), (0.1 + (0.25 * L.div(t, REVEAL_OPEN_T))))
		LG.circle("fill", cx, (cy - 90), gr)
	var im = ((art.get(2) if L.t(art.get(2)) else art.get(1)) if L.t(opened) else art.get(1))
	var size = (220 if L.t(opened) else 300)
	if L.t(im):
		var sh = 0
		var rot = 0
		var pop = 1
		if (not L.t(opened)):
			var p = L.div(t, REVEAL_OPEN_T)
			if (t < 0.25):
				pop = easeOutBack(L.div(t, 0.25))
			sh = ((sin((t * 55)) * 9) * p)
			rot = ((sin((t * 40)) * 0.07) * p)
		else:
			pop = (1 + (0.22 * L.lmax(0, (1 - ((t - REVEAL_OPEN_T) * 4)))))
		var k_3 = (L.div(size, L.lmax(im.getWidth(), im.getHeight())) * pop)
		LG.setColor(0, 0, 0, 0.35)
		LG.ellipse("fill", cx, (cy + 6), (size * 0.38), 16)
		LG.setColor(1, 1, 1)
		LG.draw(im, (cx + sh), cy, rot, k_3, k_3, L.div(im.getWidth(), 2), im.getHeight())
	if (L.t(opened) and (t < (REVEAL_OPEN_T + 0.3))):
		LG.setColor(1.0, 0.98, 0.88, (0.9 * (1 - L.div((t - REVEAL_OPEN_T), 0.3))))
		LG.rectangle("fill", 0, 0, W, H)
	if L.t(opened):
		var __it13 = r.get("rewards")
		for i in L.ipairs(__it13):
			var rw_2 = __it13[i]
			var st = ((REVEAL_OPEN_T + 0.12) + ((i - 1) * REVEAL_STEP))
			if (t >= st):
				var p_2 = L.lmin(1, L.div((t - st), 0.45))
				var __m = revealSlot(i, n, W, H)
				var tx = __m[0] if __m.size() > 0 else null
				var ty = __m[1] if __m.size() > 1 else null
				var fx = cx
				var fy = (cy - (size * 0.45))
				var e = easeOutBack(p_2)
				var x = (fx + ((tx - fx) * L.lmin(1, (p_2 * 1.4))))
				var y = (fy + ((ty - fy) * L.lmin(1, (p_2 * 1.4))))
				var sc = (0.2 + (0.8 * e))
				var c = (rw_2.get("color") if L.t(rw_2.get("color")) else {1: 1, 2: 1, 3: 1})
				var R = ((130 if (n == 1) else 76) * sc)
				var pulse = (0.5 + (0.5 * sin(((now * 4) + i))))
				if L.t(rw_2.get("big")):
					for k_4 in range(0, int(5) + 1):
						var hue = L.mod(((now * 0.6) + L.div(k_4, 6)), 1)
						var rr = (0.5 + (0.5 * cos((hue * 6.283))))
						var gg = (0.5 + (0.5 * cos(((hue - 0.333) * 6.283))))
						var bb = (0.5 + (0.5 * cos(((hue - 0.667) * 6.283))))
						LG.setColor(rr, gg, bb, 0.22)
						LG.circle("fill", (x + (cos(((now * 2) + k_4)) * 10)), (y + (sin(((now * 2) + k_4)) * 10)), (R * 1.15))
				LG.setColor(c.get(1), c.get(2), c.get(3), (0.28 + (0.18 * pulse)))
				LG.circle("fill", x, y, (R * 1.25))
				LG.setColor(0.09, 0.1, 0.18, 0.92)
				LG.circle("fill", x, y, R)
				LG.setColor(c.get(1), c.get(2), c.get(3))
				LG.setLineWidth(4)
				LG.circle("line", x, y, R)
				LG.setLineWidth(1)
				if ((L.t(rw_2.get("item")) and L.t(HeroInv)) and L.t(HeroInv.drawTalismanIcon)):
					LG.setColor(1, 1, 1)
					HeroInv.drawTalismanIcon(rw_2.get("item"), x, y, (R * 0.78))
				elif L.t(rw_2.get("icon")):
					var ic = rw_2.get("icon")
					var kk = L.div((R * 1.5), L.lmax(ic.getWidth(), ic.getHeight()))
					if L.t(rw_2.get("tint")):
						LG.setColor(rw_2.get("tint").get(1), rw_2.get("tint").get(2), rw_2.get("tint").get(3))
					else:
						LG.setColor(1, 1, 1)
					LG.draw(ic, x, y, 0, kk, kk, L.div(ic.getWidth(), 2), L.div(ic.getHeight(), 2))
				var bt = (t - st)
				if (bt < 0.6):
					for k_5 in range(1, int(10) + 1):
						var a_2 = ((k_5 * 0.628) + i)
						var d_2 = (R + (120 * bt))
						LG.setColor(1.0, 0.94, 0.63, (1 - L.div(bt, 0.6)))
						LG.circle("fill", (x + (cos(a_2) * d_2)), (y + (sin(a_2) * d_2)), 4)
				if (p_2 >= 0.6):
					var ta = L.lmin(1, L.div((p_2 - 0.6), 0.3))
					if (n == 1):
						LobbyUI.text(rw_2.get("title"), 20, ((y + R) + 36), (W - 40), "center", 1.5, {1: c.get(1), 2: c.get(2), 3: c.get(3), 4: ta})
						if L.t(rw_2.get("sub")):
							LobbyUI.text(rw_2.get("sub"), 20, ((y + R) + 90), (W - 40), "center", 1.0, {1: 1, 2: 1, 3: 1, 4: ta})
					else:
						LobbyUI.text(rw_2.get("title"), (x - 110), ((y + R) + 12), 220, "center", 0.85, {1: c.get(1), 2: c.get(2), 3: c.get(3), 4: ta})
	var fh = LG.getFont().getHeight()
	if (not L.t(opened)):
		LobbyUI.text((r.get("headline") if L.t(r.get("headline")) else "두근두근..."), 0, (H * 0.7), W, "center", 1.5, {1: 1, 2: 0.92, 3: 0.55})
	else:
		if (L.t(mythic) and (n == 1)):
			var s2 = (1.7 + (0.15 * sin((now * 6))))
			LobbyUI.text(("★ 새 친구 등장! ★" if (r.get("kind") == "petEgg") else "★ 신화 등장! ★"), 0, (H * 0.1), W, "center", s2, {1: 1, 2: 0.75, 3: 0.25})
		elif (n > 1):
			LobbyUI.text((r.get("headline") if L.t(r.get("headline")) else ""), 0, (H * 0.12), W, "center", 1.4, {1: 1, 2: 0.92, 3: 0.55})
		var doneT = (((REVEAL_OPEN_T + 0.35) + ((n - 1) * REVEAL_STEP)) + 0.4)
		if (t >= doneT):
			var a_3 = (0.55 + (0.45 * sin((now * 4))))
			LobbyUI.text("화면을 눌러 닫기", 0, (H - 200), W, "center", 1.0, {1: 1, 2: 1, 3: 1, 4: a_3})

