extends Node
## hero_roster.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var ORDER
var CLASS_LINE
var LINE_BASE
var HEROES
var NEW_HEROES


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	ORDER = {1: "human", 2: "leo", 3: "ella", 4: "sera", 5: "grom", 6: "sylva", 7: "morg"}
	CLASS_LINE = {"Knight": "warrior", "Swordsman": "warrior", "Berserker": "warrior", "Lancer": "lancer", "Horseman": "lancer", "Griffin": "griffin", "SkyKnight": "griffin"}
	LINE_BASE = {"warrior": "Knight", "lancer": "Lancer", "griffin": "Griffin"}
	HEROES = {"human": {"id": "human", "name": "인간 왕국", "title": "왕국 기사단", "color": {1: 0.3, 2: 0.72, 3: 1.0}, "unlockCurrency": "free", "unlockCost": 0, "skillName": "성광 폭격", "skillType": "smite", "skillShout": "성광이여, 쏟아져라!", "skillDesc": "지정 범위에 강력한 성광 광역 마법 피해", "units": {"Knight": {"name": "전사", "mark": "전", "hp": 166, "atk": 19, "def": 2, "range": 34, "area": 1, "atkSpeed": 0.95, "speed": 76, "color": {1: 0.84, 2: 0.86, 3: 0.94}}, "Lancer": {"name": "창병", "mark": "창", "hp": 150, "atk": 21, "def": 2, "range": 44, "area": 1, "atkSpeed": 1.05, "speed": 74, "color": {1: 0.7, 2: 0.8, 3: 0.95}}, "Swordsman": {"name": "검사", "mark": "검", "hp": 262, "atk": 25, "def": 8, "range": 38, "area": 1, "atkSpeed": 0.95, "speed": 72, "color": {1: 0.78, 2: 0.86, 3: 1.0}, "traitDesc": "단단한 방어형 근접"}, "Berserker": {"name": "광전사", "mark": "광", "hp": 205, "atk": 30, "def": 3, "range": 36, "area": 1, "atkSpeed": 0.8, "speed": 84, "color": {1: 0.95, 2: 0.55, 3: 0.4}, "trait": "berserk", "traitDesc": "체력 50% 이하 시 공격력 +45%"}, "Horseman": {"name": "기마병", "mark": "기", "hp": 300, "atk": 34, "def": 9, "range": 50, "area": 2, "atkSpeed": 0.9, "speed": 100, "color": {1: 1.0, 2: 0.82, 3: 0.3}, "traitDesc": "빠른 정예 기병 · 2명 동시 공격"}, "Archer": {"name": "궁수", "mark": "궁", "hp": 86, "atk": 16, "def": 0, "range": 135, "area": 1, "atkSpeed": 1.05, "speed": 68, "color": {1: 0.35, 2: 0.9, 3: 0.45}, "canHitAir": true}, "Mage": {"name": "마법사", "mark": "마", "hp": 90, "atk": 26, "def": 0, "range": 135, "area": 3, "atkSpeed": 1.35, "speed": 64, "color": {1: 0.75, 2: 0.4, 3: 1.0}, "canHitAir": true}, "King": {"name": "영웅", "mark": "영", "hp": 480, "atk": 38, "def": 15, "range": 42, "area": 2, "atkSpeed": 0.9, "speed": 70, "color": {1: 1.0, 2: 0.86, 3: 0.3}, "trait": "king", "traitDesc": "주변 아군 공격력 +5% · 방어력 +3"}, "Special1": {"name": "성직자", "mark": "성", "hp": 104, "atk": 12, "def": 1, "range": 128, "area": 2, "atkSpeed": 1.3, "speed": 66, "color": {1: 1.0, 2: 0.96, 3: 0.7}, "trait": "healer", "traitDesc": "주변 아군 체력 주기적 회복"}, "Griffin": {"name": "그리폰", "mark": "그", "hp": 150, "atk": 20, "def": 2, "range": 42, "area": 1, "atkSpeed": 0.85, "speed": 98, "color": {1: 1.0, 2: 0.86, 3: 0.45}, "isAir": true, "canHitAir": true, "traitDesc": "빠른 공중 돌격 · 근접 유닛은 공격 불가"}, "SkyKnight": {"name": "하늘기사단장", "mark": "하", "hp": 290, "atk": 33, "def": 6, "range": 62, "area": 2, "atkSpeed": 0.95, "speed": 92, "color": {1: 0.45, 2: 0.75, 3: 1.0}, "isAir": true, "canHitAir": true, "traitDesc": "하늘에서 창 돌격 · 충격파로 2명 동시 공격"}, "Special2": {"name": "공성 투석기", "mark": "투", "hp": 134, "atk": 29, "def": 2, "range": 182, "area": 2, "atkSpeed": 1.6, "speed": 50, "color": {1: 0.76, 2: 0.56, 3: 0.34}, "trait": "siege", "traitDesc": "건물·본성에 1.8배 추가 피해"}, "PetMole": {"name": "금광 두더지", "mark": "두", "hp": 420, "atk": 30, "def": 6, "range": 40, "area": 1, "atkSpeed": 1.0, "speed": 92, "color": {1: 0.95, 2: 0.8, 3: 0.3}, "trait": "stun", "traitDesc": "맞은 적 잠깐 기절"}, "PetBoar": {"name": "전투 멧돼지", "mark": "멧", "hp": 720, "atk": 36, "def": 12, "range": 40, "area": 2, "atkSpeed": 1.05, "speed": 86, "color": {1: 0.9, 2: 0.55, 3: 0.35}, "traitDesc": "돌진 탱커 · 2명 동시 공격"}, "PetOwl": {"name": "정찰 부엉이", "mark": "부", "hp": 300, "atk": 30, "def": 2, "range": 150, "area": 1, "atkSpeed": 0.95, "speed": 92, "color": {1: 0.55, 2: 0.75, 3: 1.0}, "isAir": true, "canHitAir": true, "traitDesc": "공중 · 깃털 화살"}, "PetFox": {"name": "불꽃 여우", "mark": "여", "hp": 330, "atk": 32, "def": 2, "range": 140, "area": 3, "atkSpeed": 1.25, "speed": 80, "color": {1: 1.0, 2: 0.5, 3: 0.25}, "canHitAir": true, "trait": "flamer", "traitDesc": "여우불 범위 공격 · 불태우기"}, "PetPuppy": {"name": "나홍준·나승준", "mark": "강", "hp": 620, "atk": 46, "def": 8, "range": 40, "area": 2, "atkSpeed": 0.9, "speed": 96, "color": {1: 1.0, 2: 0.8, 3: 0.55}, "traitDesc": "영웅과 같은 공격력 · 2명 동시 공격"}, "PetTurtle": {"name": "수호 거북", "mark": "거", "hp": 950, "atk": 20, "def": 18, "range": 40, "area": 1, "atkSpeed": 1.1, "speed": 55, "color": {1: 0.4, 2: 0.85, 3: 0.6}, "trait": "def_aura", "traitDesc": "주변 아군 방어 +3"}}}}
	NEW_HEROES = {1: {"id": "leo", "skillShout": "전군, 돌격하라!", "auraShort": "방어 +5", "name": "사자 장군 레오", "title": "근접 탱커", "color": {1: 1.0, 2: 0.62, 3: 0.2}, "skillName": "전쟁 함성", "skillType": "warcry", "skillDesc": "범위 피해 + 주변 아군 6초 광폭화(공격 속도↑)", "aura": "guard", "auraDesc": "주변 아군 방어 +5", "unlockWins": 10, "unlockGems": 300, "king": {"hp": 640, "atk": 40, "def": 20, "range": 42, "area": 2, "atkSpeed": 0.95, "speed": 70}}, 2: {"id": "ella", "skillShout": "별빛이여, 얼어붙어라!", "auraShort": "원거리 공격+25%", "name": "서리 마녀 엘라", "title": "원거리 마법", "color": {1: 0.55, 2: 0.8, 3: 1.0}, "skillName": "별빛 낙하", "skillType": "starfall", "skillDesc": "넓은 범위 피해 + 3.5초 얼려서 느리게", "aura": "arcane", "auraDesc": "주변 아군 원거리 유닛 공격 +25%", "unlockWins": 20, "unlockGems": 450, "king": {"hp": 400, "atk": 46, "def": 8, "range": 140, "area": 3, "atkSpeed": 1.3, "speed": 64, "canHitAir": true}}, 3: {"id": "sera", "skillShout": "빛이여, 우리를 지켜주소서!", "auraShort": "체력 회복", "name": "새벽의 성녀 세라", "title": "지원 · 회복", "color": {1: 1.0, 2: 0.9, 3: 0.45}, "skillName": "치유의 빛", "skillType": "bless", "skillDesc": "약한 범위 피해 + 범위 안 아군 회복 · 건물과 본성 수리", "aura": "heal", "auraDesc": "주변 아군 체력 천천히 회복", "unlockWins": 30, "unlockGems": 600, "king": {"hp": 440, "atk": 26, "def": 10, "range": 120, "area": 2, "atkSpeed": 1.2, "speed": 66, "canHitAir": true}}, 4: {"id": "grom", "skillShout": "대지여, 갈라져라!", "auraShort": "근접 공격+20%", "name": "오크 대족장 그롬", "title": "근접 돌격", "color": {1: 0.45, 2: 0.85, 3: 0.35}, "skillName": "대지 강타", "skillType": "quake", "skillDesc": "강한 범위 피해 + 1초 기절", "aura": "fury", "auraDesc": "주변 아군 근접 유닛 공격 +20%", "unlockWins": 45, "unlockGems": 750, "king": {"hp": 560, "atk": 56, "def": 12, "range": 42, "area": 2, "atkSpeed": 0.95, "speed": 76}}, 5: {"id": "sylva", "skillShout": "화살비를 퍼부어라!", "auraShort": "원거리 속도+15%", "name": "숲의 엘프 실바", "title": "장거리 사수", "color": {1: 0.55, 2: 0.95, 3: 0.45}, "skillName": "화살비", "skillType": "volley", "skillDesc": "범위 안 적에게 큰 피해 · 공중 유닛은 1.5배", "aura": "swift", "auraDesc": "주변 아군 원거리 유닛 공격 속도 +15%", "unlockWins": 60, "unlockGems": 900, "king": {"hp": 360, "atk": 40, "def": 6, "range": 170, "area": 1, "atkSpeed": 0.8, "speed": 74, "canHitAir": true}}, 6: {"id": "morg", "skillShout": "망자여, 일어나라!", "auraShort": "해골 부활", "name": "네크로맨서 모르그", "title": "소환사", "color": {1: 0.75, 2: 0.5, 3: 1.0}, "skillName": "망자 소환", "skillType": "raise", "skillDesc": "범위 피해 + 해골 병사 2기 소환(25초)", "aura": "soul", "auraDesc": "주변에서 적이 쓰러지면 가끔 해골 병사가 일어남", "unlockWins": 80, "unlockGems": 1000, "king": {"hp": 420, "atk": 34, "def": 8, "range": 120, "area": 2, "atkSpeed": 1.1, "speed": 66, "canHitAir": true}}}
	HEROES.get("human")["title"] = "균형형"
	HEROES.get("human")["aura"] = "king"
	HEROES.get("human")["auraDesc"] = "주변 아군 공격 +5% · 방어 +3"
	HEROES.get("human")["auraShort"] = "공격+5%"
	HEROES.get("human")["name"] = "왕국의 영웅"
	for _u in L.ipairs(NEW_HEROES):
		var d = NEW_HEROES[_u]
		var units = {}
		var __it1 = HEROES.get("human").get("units")
		for k in L.pairs(__it1):
			var v = __it1[k]
			units[L.k(k)] = v
		var base = HEROES.get("human").get("units").get("King")
		var kg = d.get("king")
		units["King"] = {"name": d.get("name"), "mark": "영", "hp": kg.get("hp"), "atk": kg.get("atk"), "def": kg.get("def"), "range": kg.get("range"), "area": kg.get("area"), "atkSpeed": kg.get("atkSpeed"), "speed": kg.get("speed"), "color": d.get("color"), "trait": "king", "traitDesc": d.get("auraDesc"), "canHitAir": (kg.get("canHitAir") if L.t(kg.get("canHitAir")) else base.get("canHitAir"))}
		HEROES[L.k(d.get("id"))] = {"id": d.get("id"), "name": d.get("name"), "title": d.get("title"), "color": d.get("color"), "unlockCurrency": "gems", "unlockCost": d.get("unlockGems"), "unlockWins": d.get("unlockWins"), "skillName": d.get("skillName"), "skillType": d.get("skillType"), "skillDesc": d.get("skillDesc"), "skillShout": d.get("skillShout"), "aura": d.get("aura"), "auraDesc": d.get("auraDesc"), "auraShort": d.get("auraShort"), "units": units}

func refreshUnlocks(Account = null, _x1 = null, _x2 = null, _x3 = null):
	Account["ownedHeroes"] = (Account.get("ownedHeroes") if L.t(Account.get("ownedHeroes")) else {"human": true})
	var wins = (Account.get("stats").get("wins") if L.t(Account.get("stats")) else 0)
	var newly = null
	for _u in L.ipairs(ORDER):
		var hid = ORDER[_u]
		var h = HEROES.get(L.k(hid))
		if ((L.t(h.get("unlockWins")) and (wins >= h.get("unlockWins"))) and (not L.t(Account.get("ownedHeroes").get(L.k(hid))))):
			Account.get("ownedHeroes")[L.k(hid)] = true
			newly = h
	return newly

func initAccount(Account = null, _x1 = null, _x2 = null, _x3 = null):
	Account["ownedHeroes"] = (Account.get("ownedHeroes") if L.t(Account.get("ownedHeroes")) else {"human": true})
	Account.get("ownedHeroes")["human"] = true
	if ((not L.t(Account.get("selectedHeroId"))) or (not L.t(HEROES.get(L.k(Account.get("selectedHeroId")))))):
		Account["selectedHeroId"] = "human"

func getHero(heroId = null, _x1 = null, _x2 = null, _x3 = null):
	return (HEROES.get(L.k(heroId)) if L.t(HEROES.get(L.k(heroId))) else HEROES.get("human"))

func getSelectedHero(Account = null, _x1 = null, _x2 = null, _x3 = null):
	initAccount(Account)
	return getHero(Account.get("selectedHeroId"))

func getUnitSpec(heroId = null, unitType = null, _x1 = null, _x2 = null, _x3 = null):
	var h = getHero(heroId)
	return ((h.get("units").get(L.k(unitType)) if L.t(h.get("units").get(L.k(unitType))) else HEROES.get("human").get("units").get(L.k(unitType))) if L.t((h.get("units").get(L.k(unitType)) if L.t(h.get("units").get(L.k(unitType))) else HEROES.get("human").get("units").get(L.k(unitType)))) else HEROES.get("human").get("units").get("Knight"))

func selectHero(Account = null, heroId = null, _x1 = null, _x2 = null, _x3 = null):
	initAccount(Account)
	if (not L.t(Account.get("ownedHeroes").get(L.k(heroId)))):
		return false
	Account["selectedHeroId"] = heroId
	return true

