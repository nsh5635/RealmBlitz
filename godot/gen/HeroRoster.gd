extends Node
## hero_roster.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var ORDER
var CLASS_LINE
var LINE_BASE
var HEROES


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	ORDER = {1: "human"}
	CLASS_LINE = {"Knight": "warrior", "Swordsman": "warrior", "Berserker": "warrior", "Lancer": "lancer", "Horseman": "lancer", "Griffin": "griffin", "SkyKnight": "griffin"}
	LINE_BASE = {"warrior": "Knight", "lancer": "Lancer", "griffin": "Griffin"}
	HEROES = {"human": {"id": "human", "name": "인간 왕국", "title": "왕국 기사단", "color": {1: 0.3, 2: 0.72, 3: 1.0}, "unlockCurrency": "free", "unlockCost": 0, "skillName": "성광 폭격", "skillType": "smite", "skillDesc": "지정 범위에 강력한 성광 광역 마법 피해", "units": {"Knight": {"name": "전사", "mark": "전", "hp": 166, "atk": 19, "def": 2, "range": 34, "area": 1, "atkSpeed": 0.95, "speed": 76, "color": {1: 0.84, 2: 0.86, 3: 0.94}}, "Lancer": {"name": "창병", "mark": "창", "hp": 150, "atk": 21, "def": 2, "range": 44, "area": 1, "atkSpeed": 1.05, "speed": 74, "color": {1: 0.7, 2: 0.8, 3: 0.95}}, "Swordsman": {"name": "검사", "mark": "검", "hp": 262, "atk": 25, "def": 8, "range": 38, "area": 1, "atkSpeed": 0.95, "speed": 72, "color": {1: 0.78, 2: 0.86, 3: 1.0}, "traitDesc": "단단한 방어형 근접"}, "Berserker": {"name": "광전사", "mark": "광", "hp": 205, "atk": 30, "def": 3, "range": 36, "area": 1, "atkSpeed": 0.8, "speed": 84, "color": {1: 0.95, 2: 0.55, 3: 0.4}, "trait": "berserk", "traitDesc": "체력 50% 이하 시 공격력 +45%"}, "Horseman": {"name": "기마병", "mark": "기", "hp": 300, "atk": 34, "def": 9, "range": 50, "area": 2, "atkSpeed": 0.9, "speed": 100, "color": {1: 1.0, 2: 0.82, 3: 0.3}, "traitDesc": "빠른 정예 기병 · 2명 동시 공격"}, "Archer": {"name": "궁수", "mark": "궁", "hp": 86, "atk": 16, "def": 0, "range": 135, "area": 1, "atkSpeed": 1.05, "speed": 68, "color": {1: 0.35, 2: 0.9, 3: 0.45}, "canHitAir": true}, "Mage": {"name": "마법사", "mark": "마", "hp": 90, "atk": 26, "def": 0, "range": 135, "area": 3, "atkSpeed": 1.35, "speed": 64, "color": {1: 0.75, 2: 0.4, 3: 1.0}, "canHitAir": true}, "King": {"name": "영웅", "mark": "영", "hp": 480, "atk": 46, "def": 15, "range": 42, "area": 2, "atkSpeed": 0.9, "speed": 70, "color": {1: 1.0, 2: 0.86, 3: 0.3}, "trait": "king", "traitDesc": "주변 아군 공격력 +15% · 방어력 +3"}, "Special1": {"name": "성직자", "mark": "성", "hp": 104, "atk": 12, "def": 1, "range": 128, "area": 2, "atkSpeed": 1.3, "speed": 66, "color": {1: 1.0, 2: 0.96, 3: 0.7}, "trait": "healer", "traitDesc": "주변 아군 체력 주기적 회복"}, "Griffin": {"name": "그리폰", "mark": "그", "hp": 150, "atk": 20, "def": 2, "range": 42, "area": 1, "atkSpeed": 0.85, "speed": 98, "color": {1: 1.0, 2: 0.86, 3: 0.45}, "isAir": true, "canHitAir": true, "traitDesc": "빠른 공중 돌격 · 근접 유닛은 공격 불가"}, "SkyKnight": {"name": "하늘기사단장", "mark": "하", "hp": 290, "atk": 33, "def": 6, "range": 62, "area": 2, "atkSpeed": 0.95, "speed": 92, "color": {1: 0.45, 2: 0.75, 3: 1.0}, "isAir": true, "canHitAir": true, "traitDesc": "하늘에서 창 돌격 · 충격파로 2명 동시 공격"}, "Special2": {"name": "공성 투석기", "mark": "투", "hp": 134, "atk": 29, "def": 2, "range": 182, "area": 2, "atkSpeed": 1.6, "speed": 50, "color": {1: 0.76, 2: 0.56, 3: 0.34}, "trait": "siege", "traitDesc": "건물·본성에 1.8배 추가 피해"}, "PetMole": {"name": "금광 두더지", "mark": "두", "hp": 420, "atk": 30, "def": 6, "range": 40, "area": 1, "atkSpeed": 1.0, "speed": 92, "color": {1: 0.95, 2: 0.8, 3: 0.3}, "trait": "stun", "traitDesc": "맞은 적 잠깐 기절"}, "PetBoar": {"name": "전투 멧돼지", "mark": "멧", "hp": 720, "atk": 36, "def": 12, "range": 40, "area": 2, "atkSpeed": 1.05, "speed": 86, "color": {1: 0.9, 2: 0.55, 3: 0.35}, "traitDesc": "돌진 탱커 · 2명 동시 공격"}, "PetOwl": {"name": "정찰 부엉이", "mark": "부", "hp": 300, "atk": 30, "def": 2, "range": 150, "area": 1, "atkSpeed": 0.95, "speed": 92, "color": {1: 0.55, 2: 0.75, 3: 1.0}, "isAir": true, "canHitAir": true, "traitDesc": "공중 · 깃털 화살"}, "PetFox": {"name": "불꽃 여우", "mark": "여", "hp": 330, "atk": 32, "def": 2, "range": 140, "area": 3, "atkSpeed": 1.25, "speed": 80, "color": {1: 1.0, 2: 0.5, 3: 0.25}, "canHitAir": true, "trait": "flamer", "traitDesc": "여우불 범위 공격 · 불태우기"}, "PetPuppy": {"name": "나홍준·나승준", "mark": "강", "hp": 620, "atk": 46, "def": 8, "range": 40, "area": 2, "atkSpeed": 0.9, "speed": 96, "color": {1: 1.0, 2: 0.8, 3: 0.55}, "traitDesc": "영웅과 같은 공격력 · 2명 동시 공격"}, "PetTurtle": {"name": "수호 거북", "mark": "거", "hp": 950, "atk": 20, "def": 18, "range": 40, "area": 1, "atkSpeed": 1.1, "speed": 55, "color": {1: 0.4, 2: 0.85, 3: 0.6}, "trait": "def_aura", "traitDesc": "주변 아군 방어 +3"}}}}

func initAccount(Account = null, _x1 = null, _x2 = null, _x3 = null):
	Account["ownedHeroes"] = {"human": true}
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

