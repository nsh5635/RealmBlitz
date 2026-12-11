extends Node
## hero_roster.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var ORDER
var CLASS_LINE
var LINE_BASE
var HEROES
var SYNERGY_ATK
var EXCLUSIVE
var EX_BY_ID
var EX_OF_HERO
var BASE_TYPE
var NEW_HEROES


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	ORDER = {1: "human", 2: "leo", 3: "ella", 4: "sera", 5: "grom", 6: "sylva", 7: "morg"}
	CLASS_LINE = {"Knight": "warrior", "Swordsman": "warrior", "Berserker": "warrior", "Lancer": "lancer", "Horseman": "lancer", "Griffin": "griffin", "SkyKnight": "griffin"}
	LINE_BASE = {"warrior": "Knight", "lancer": "Lancer", "griffin": "Griffin"}
	HEROES = {"human": {"id": "human", "name": "인간 왕국", "title": "왕국 기사단", "color": {1: 0.36, 2: 0.71, 3: 0.92}, "unlockCurrency": "free", "unlockCost": 0, "skillName": "성광 폭격", "skillType": "smite", "skillShout": "성광이여, 쏟아져라!", "skillDesc": "지정 범위에 강력한 성광 광역 마법 피해", "units": {"Knight": {"name": "전사", "mark": "전", "hp": 166, "atk": 19, "def": 2, "range": 34, "area": 1, "atkSpeed": 0.95, "speed": 76, "color": {1: 0.84, 2: 0.84, 3: 0.88}}, "Lancer": {"name": "창병", "mark": "창", "hp": 150, "atk": 21, "def": 2, "range": 44, "area": 1, "atkSpeed": 1.05, "speed": 74, "color": {1: 0.75, 2: 0.79, 3: 0.85}}, "Swordsman": {"name": "검사", "mark": "검", "hp": 262, "atk": 25, "def": 8, "range": 38, "area": 1, "atkSpeed": 0.95, "speed": 72, "color": {1: 0.81, 2: 0.84, 3: 0.89}, "traitDesc": "단단한 방어형 근접"}, "Berserker": {"name": "광전사", "mark": "광", "hp": 205, "atk": 30, "def": 3, "range": 36, "area": 1, "atkSpeed": 0.8, "speed": 84, "color": {1: 0.98, 2: 0.54, 3: 0.4}, "trait": "berserk", "traitDesc": "체력 50% 이하 시 공격력 +45%"}, "Horseman": {"name": "기마병", "mark": "기", "hp": 300, "atk": 34, "def": 9, "range": 50, "area": 2, "atkSpeed": 0.9, "speed": 100, "color": {1: 0.99, 2: 0.82, 3: 0.34}, "traitDesc": "빠른 정예 기병 · 2명 동시 공격"}, "Archer": {"name": "궁수", "mark": "궁", "hp": 86, "atk": 16, "def": 0, "range": 135, "area": 1, "atkSpeed": 1.05, "speed": 68, "color": {1: 0.53, 2: 0.85, 3: 0.4}, "canHitAir": true}, "Mage": {"name": "마법사", "mark": "마", "hp": 90, "atk": 26, "def": 0, "range": 135, "area": 3, "atkSpeed": 1.35, "speed": 64, "color": {1: 0.67, 2: 0.41, 3: 0.93}, "canHitAir": true}, "King": {"name": "영웅", "mark": "영", "hp": 480, "atk": 38, "def": 15, "range": 42, "area": 2, "atkSpeed": 0.9, "speed": 70, "color": {1: 1.0, 2: 0.85, 3: 0.35}, "trait": "king", "traitDesc": "주변 아군 공격력 +5% · 방어력 +3"}, "Special1": {"name": "성직자", "mark": "성", "hp": 104, "atk": 12, "def": 1, "range": 128, "area": 2, "atkSpeed": 1.3, "speed": 66, "color": {1: 1.0, 2: 0.95, 3: 0.66}, "trait": "healer", "traitDesc": "주변 아군 체력 주기적 회복"}, "Griffin": {"name": "그리폰", "mark": "그", "hp": 150, "atk": 20, "def": 2, "range": 42, "area": 1, "atkSpeed": 0.85, "speed": 98, "color": {1: 1.0, 2: 0.85, 3: 0.39}, "isAir": true, "canHitAir": true, "traitDesc": "빠른 공중 돌격 · 근접 유닛은 공격 불가"}, "SkyKnight": {"name": "하늘기사단장", "mark": "하", "hp": 290, "atk": 33, "def": 6, "range": 62, "area": 2, "atkSpeed": 0.95, "speed": 92, "color": {1: 0.42, 2: 0.74, 3: 0.93}, "isAir": true, "canHitAir": true, "traitDesc": "하늘에서 창 돌격 · 충격파로 2명 동시 공격"}, "Special2": {"name": "공성 투석기", "mark": "투", "hp": 134, "atk": 29, "def": 2, "range": 182, "area": 2, "atkSpeed": 1.6, "speed": 50, "color": {1: 0.76, 2: 0.56, 3: 0.33}, "trait": "siege", "traitDesc": "건물·본성에 1.8배 추가 피해"}, "PetMole": {"name": "금광 두더지", "mark": "두", "hp": 420, "atk": 30, "def": 6, "range": 40, "area": 1, "atkSpeed": 1.0, "speed": 92, "color": {1: 0.96, 2: 0.8, 3: 0.32}, "trait": "stun", "traitDesc": "맞은 적 잠깐 기절"}, "PetBoar": {"name": "전투 멧돼지", "mark": "멧", "hp": 720, "atk": 36, "def": 12, "range": 40, "area": 2, "atkSpeed": 1.05, "speed": 86, "color": {1: 0.95, 2: 0.53, 3: 0.38}, "traitDesc": "돌진 탱커 · 2명 동시 공격"}, "PetOwl": {"name": "정찰 부엉이", "mark": "부", "hp": 300, "atk": 30, "def": 2, "range": 150, "area": 1, "atkSpeed": 0.95, "speed": 92, "color": {1: 0.46, 2: 0.74, 3: 0.94}, "isAir": true, "canHitAir": true, "traitDesc": "공중 · 깃털 화살"}, "PetFox": {"name": "불꽃 여우", "mark": "여", "hp": 330, "atk": 32, "def": 2, "range": 140, "area": 3, "atkSpeed": 1.25, "speed": 80, "color": {1: 0.98, 2: 0.52, 3: 0.36}, "canHitAir": true, "trait": "flamer", "traitDesc": "여우불 범위 공격 · 불태우기"}, "PetPuppy": {"name": "나홍준·나승준", "mark": "강", "hp": 620, "atk": 46, "def": 8, "range": 40, "area": 2, "atkSpeed": 0.9, "speed": 96, "color": {1: 0.97, 2: 0.8, 3: 0.56}, "traitDesc": "영웅과 같은 공격력 · 2명 동시 공격"}, "PetTurtle": {"name": "수호 거북", "mark": "거", "hp": 950, "atk": 20, "def": 18, "range": 40, "area": 1, "atkSpeed": 1.1, "speed": 55, "color": {1: 0.48, 2: 0.79, 3: 0.48}, "trait": "def_aura", "traitDesc": "주변 아군 방어 +3"}}}}
	SYNERGY_ATK = 0.1
	EXCLUSIVE = {1: {"id": "u_lionshield", "hero": "leo", "line": "warrior", "bld": "barracks", "base": "Knight", "iv": 3.2, "name": "사자 방패기사", "mark": "방", "hp": 270, "atk": 20, "def": 10, "range": 36, "area": 1, "atkSpeed": 1.0, "speed": 70, "color": {1: 0.98, 2: 0.7, 3: 0.25}, "trait": "def_aura", "traitDesc": "단단한 방패 · 주변 아군 방어 +3", "tags": {1: "근접", 2: "탱커"}, "desc": "사자 문장의 큰 방패로 앞줄을 막습니다. 곁에 있는 아군의 방어도 올려 줍니다."}, 2: {"id": "u_lionhalberd", "hero": "leo", "line": "lancer", "bld": "barracks", "base": "Lancer", "iv": 3.4, "name": "사자 미늘창병", "mark": "미", "hp": 210, "atk": 26, "def": 5, "range": 58, "area": 2, "atkSpeed": 1.05, "speed": 74, "color": {1: 0.95, 2: 0.65, 3: 0.2}, "traitDesc": "긴 미늘창 · 2명 동시 공격", "tags": {1: "근접", 2: "중거리"}, "desc": "창병보다 긴 미늘창으로 한 번에 두 명을 베어 넘깁니다."}, 3: {"id": "u_frostmage", "hero": "ella", "line": "mage", "bld": "mage_tower", "base": "Mage", "iv": 3.2, "name": "서리 마법사", "mark": "서", "hp": 100, "atk": 24, "def": 1, "range": 140, "area": 3, "atkSpeed": 1.35, "speed": 64, "color": {1: 0.54, 2: 0.84, 3: 0.93}, "canHitAir": true, "trait": "slow_shot", "traitDesc": "서리 광역 마법 · 맞은 적 둔화", "proj": "p_water", "tint": {1: 0.64, 2: 0.89, 3: 0.96}, "tags": {1: "원거리", 2: "광역", 3: "대공"}, "desc": "얼음 결정을 터뜨려 여러 적을 한 번에 얼리고 느리게 만듭니다."}, 4: {"id": "u_frosthawk", "hero": "ella", "line": "griffin", "bld": "griffin_nest", "base": "Griffin", "iv": 3.6, "name": "서리 매 기수", "mark": "매", "hp": 165, "atk": 22, "def": 2, "range": 42, "area": 1, "atkSpeed": 0.8, "speed": 112, "color": {1: 0.61, 2: 0.87, 3: 0.95}, "isAir": true, "canHitAir": true, "trait": "slow_shot", "flanker": true, "traitDesc": "아주 빠른 공중 기수 · 맞은 적 둔화", "tags": {1: "공중", 2: "근접"}, "desc": "서리 매를 탄 정찰 기수. 빠르게 날아가 차가운 발톱으로 적을 느리게 만듭니다."}, 5: {"id": "u_paladin", "hero": "sera", "line": "warrior", "bld": "barracks", "base": "Knight", "iv": 3.3, "name": "성기사", "mark": "성", "hp": 250, "atk": 22, "def": 7, "range": 36, "area": 1, "atkSpeed": 1.0, "speed": 70, "color": {1: 1.0, 2: 0.92, 3: 0.6}, "healPulse": 10, "traitDesc": "근접 · 3초마다 주변 아군 체력 회복", "tags": {1: "근접", 2: "치유"}, "desc": "빛의 망치를 든 기사. 싸우면서 곁에 있는 아군을 조금씩 치유합니다."}, 6: {"id": "u_angel", "hero": "sera", "line": "griffin", "bld": "griffin_nest", "base": "Griffin", "iv": 4.0, "name": "빛의 천사", "mark": "천", "hp": 170, "atk": 22, "def": 3, "range": 120, "area": 2, "atkSpeed": 1.15, "speed": 90, "color": {1: 1.0, 2: 0.86, 3: 0.38}, "isAir": true, "canHitAir": true, "traitDesc": "공중 · 성광탄으로 2명 동시 공격", "proj": "p_arcane", "tint": {1: 1.0, 2: 0.86, 3: 0.38}, "tags": {1: "공중", 2: "원거리", 3: "대공"}, "desc": "하늘에서 성스러운 빛의 화살을 쏘아 두 적을 함께 공격합니다."}, 7: {"id": "u_orcaxe", "hero": "grom", "line": "warrior", "bld": "barracks", "base": "Knight", "iv": 3.3, "name": "오크 도끼전사", "mark": "도", "hp": 230, "atk": 30, "def": 4, "range": 38, "area": 2, "atkSpeed": 0.95, "speed": 82, "color": {1: 0.55, 2: 0.82, 3: 0.36}, "charge": 1.6, "traitDesc": "돌격 · 2명 동시 베기 · 5초마다 강타 1.6배", "tags": {1: "근접", 2: "공격형"}, "desc": "거대한 도끼를 휘두르며 돌진하는 오크 전사. 한 번에 두 명을 벱니다."}, 8: {"id": "u_wolfrider", "hero": "grom", "line": "lancer", "bld": "barracks", "base": "Lancer", "iv": 3.6, "name": "늑대 기수", "mark": "늑", "hp": 240, "atk": 27, "def": 5, "range": 44, "area": 1, "atkSpeed": 0.85, "speed": 112, "color": {1: 0.74, 2: 0.82, 3: 0.45}, "flanker": true, "traitDesc": "아주 빠른 기병 · 뒤쪽 원거리 유닛 먼저 노림", "tags": {1: "근접", 2: "기병"}, "desc": "늑대를 탄 날쌘 기수. 적진 뒤쪽의 궁수와 마법사를 먼저 노립니다."}, 9: {"id": "u_elflongbow", "hero": "sylva", "line": "archer", "bld": "archery", "base": "Archer", "iv": 3.3, "name": "엘프 장궁수", "mark": "장", "hp": 95, "atk": 20, "def": 0, "range": 185, "area": 1, "atkSpeed": 1.15, "speed": 68, "color": {1: 0.61, 2: 0.9, 3: 0.43}, "canHitAir": true, "traitDesc": "아주 긴 사거리 · 공중 유닛도 공격", "tags": {1: "원거리", 2: "대공"}, "desc": "숲의 장궁으로 누구보다 멀리서 활을 쏘는 엘프 명사수."}, 10: {"id": "u_elfdruid", "hero": "sylva", "line": "mage", "bld": "mage_tower", "base": "Mage", "iv": 3.4, "name": "엘프 숲 마법사", "mark": "숲", "hp": 105, "atk": 20, "def": 1, "range": 130, "area": 2, "atkSpeed": 1.4, "speed": 64, "color": {1: 0.59, 2: 0.89, 3: 0.44}, "canHitAir": true, "stun": 0.3, "traitDesc": "자연 마법 · 30% 확률로 덩굴이 묶음", "proj": "p_arcane", "tint": {1: 0.63, 2: 0.93, 3: 0.45}, "tags": {1: "원거리", 2: "광역", 3: "대공"}, "desc": "덩굴 마법으로 두 적을 공격하고, 가끔 땅에 묶어 잠깐 멈춰 세웁니다."}, 11: {"id": "u_skelknight", "hero": "morg", "line": "warrior", "bld": "barracks", "base": "Knight", "iv": 3.2, "name": "해골 기사", "mark": "해", "hp": 250, "atk": 24, "def": 8, "range": 36, "area": 1, "atkSpeed": 0.95, "speed": 70, "color": {1: 0.64, 2: 0.67, 3: 0.99}, "lifesteal": 0.2, "traitDesc": "단단한 근접 · 준 피해 20% 흡혈", "tags": {1: "근접", 2: "탱커"}, "desc": "죽음에서 돌아온 기사. 벨 때마다 생명력을 빨아들여 오래 버팁니다."}, 12: {"id": "u_wraith", "hero": "morg", "line": "griffin", "bld": "griffin_nest", "base": "Griffin", "iv": 4.0, "name": "망령", "mark": "망", "hp": 150, "atk": 26, "def": 1, "range": 110, "area": 2, "atkSpeed": 1.25, "speed": 92, "color": {1: 0.7, 2: 0.48, 3: 0.98}, "isAir": true, "canHitAir": true, "trait": "curse", "traitDesc": "공중 · 저주탄 2명 · 맞은 적 공격 약화", "proj": "p_arcane", "tint": {1: 0.65, 2: 0.41, 3: 0.92}, "tags": {1: "공중", 2: "원거리", 3: "대공"}, "desc": "떠도는 망령. 보랏빛 저주를 날려 적의 공격력을 떨어뜨립니다."}}
	EX_BY_ID = {}
	EX_OF_HERO = {}
	BASE_TYPE = {}
	for _u in L.ipairs(EXCLUSIVE):
		var e = EXCLUSIVE[_u]
		EX_BY_ID[L.k(e.get("id"))] = e
		EX_OF_HERO[L.k(e.get("hero"))] = (EX_OF_HERO.get(L.k(e.get("hero"))) if L.t(EX_OF_HERO.get(L.k(e.get("hero")))) else {})
		L.tinsert(EX_OF_HERO.get(L.k(e.get("hero"))), e.get("id"))
		BASE_TYPE[L.k(e.get("id"))] = e.get("base")
		if (((e.get("line") == "warrior") or (e.get("line") == "lancer")) or (e.get("line") == "griffin")):
			CLASS_LINE[L.k(e.get("id"))] = e.get("line")
		HEROES.get("human").get("units")[L.k(e.get("id"))] = {"name": e.get("name"), "mark": e.get("mark"), "hp": e.get("hp"), "atk": e.get("atk"), "def": e.get("def"), "range": e.get("range"), "area": e.get("area"), "atkSpeed": e.get("atkSpeed"), "speed": e.get("speed"), "color": e.get("color"), "trait": e.get("trait"), "traitDesc": e.get("traitDesc"), "isAir": e.get("isAir"), "canHitAir": e.get("canHitAir"), "hero": e.get("hero")}
	var __it1 = UnitCatalog.LIST
	for _u_2 in L.ipairs(__it1):
		var c = __it1[_u_2]
		if (L.t(c.get("hp")) and (not L.t(HEROES.get("human").get("units").get(L.k(c.get("id")))))):
			var b = (HEROES.get("human").get("units").get(L.k(c.get("base"))) if L.t(HEROES.get("human").get("units").get(L.k(c.get("base")))) else HEROES.get("human").get("units").get("Knight"))
			var rc = UnitCatalog.raceInfo(c.get("race")).get("color")
			HEROES.get("human").get("units")[L.k(c.get("id"))] = {"name": c.get("name"), "mark": L.ssub(c.get("name"), 1, 3), "hp": c.get("hp"), "atk": c.get("atk"), "def": c.get("def"), "range": c.get("range"), "area": c.get("area"), "atkSpeed": c.get("atkSpeed"), "speed": c.get("speed"), "color": rc, "trait": b.get("trait"), "traitDesc": c.get("desc"), "isAir": false, "canHitAir": b.get("canHitAir")}
			BASE_TYPE[L.k(c.get("id"))] = c.get("base")
			if L.t(CLASS_LINE.get(L.k(c.get("base")))):
				CLASS_LINE[L.k(c.get("id"))] = CLASS_LINE.get(L.k(c.get("base")))
	NEW_HEROES = {1: {"id": "leo", "skillShout": "전군, 돌격하라!", "auraShort": "방어 +5", "name": "사자 장군 레오", "title": "근접 탱커", "color": {1: 0.95, 2: 0.65, 3: 0.19}, "skillName": "전쟁 함성", "skillType": "warcry", "skillDesc": "범위 피해 + 주변 아군 6초 광폭화(공격 속도↑)", "aura": "guard", "auraDesc": "주변 아군 방어 +5", "unlockWins": 10, "unlockGems": 300, "king": {"hp": 640, "atk": 40, "def": 20, "range": 42, "area": 2, "atkSpeed": 0.95, "speed": 70}}, 2: {"id": "ella", "skillShout": "별빛이여, 얼어붙어라!", "auraShort": "원거리 공격+25%", "name": "서리 마녀 엘라", "title": "원거리 마법", "color": {1: 0.49, 2: 0.78, 3: 0.96}, "skillName": "별빛 낙하", "skillType": "starfall", "skillDesc": "넓은 범위 피해 + 3.5초 얼려서 느리게", "aura": "arcane", "auraDesc": "주변 아군 원거리 유닛 공격 +25%", "unlockWins": 20, "unlockGems": 450, "king": {"hp": 400, "atk": 46, "def": 8, "range": 140, "area": 3, "atkSpeed": 1.3, "speed": 64, "canHitAir": true}}, 3: {"id": "sera", "skillShout": "빛이여, 우리를 지켜주소서!", "auraShort": "체력 회복", "name": "새벽의 성녀 세라", "title": "지원 · 회복", "color": {1: 1.0, 2: 0.88, 3: 0.41}, "skillName": "치유의 빛", "skillType": "bless", "skillDesc": "약한 범위 피해 + 범위 안 아군 회복 · 건물과 본성 수리", "aura": "heal", "auraDesc": "주변 아군 체력 천천히 회복", "unlockWins": 30, "unlockGems": 600, "king": {"hp": 440, "atk": 26, "def": 10, "range": 120, "area": 2, "atkSpeed": 1.2, "speed": 66, "canHitAir": true}}, 4: {"id": "grom", "skillShout": "대지여, 갈라져라!", "auraShort": "근접 공격+20%", "name": "오크 대족장 그롬", "title": "근접 돌격", "color": {1: 0.52, 2: 0.82, 3: 0.35}, "skillName": "대지 강타", "skillType": "quake", "skillDesc": "강한 범위 피해 + 1초 기절", "aura": "fury", "auraDesc": "주변 아군 근접 유닛 공격 +20%", "unlockWins": 45, "unlockGems": 750, "king": {"hp": 560, "atk": 56, "def": 12, "range": 42, "area": 2, "atkSpeed": 0.95, "speed": 76}}, 5: {"id": "sylva", "skillShout": "화살비를 퍼부어라!", "auraShort": "원거리 속도+15%", "name": "숲의 엘프 실바", "title": "장거리 사수", "color": {1: 0.61, 2: 0.9, 3: 0.43}, "skillName": "화살비", "skillType": "volley", "skillDesc": "범위 안 적에게 큰 피해 · 공중 유닛은 1.5배", "aura": "swift", "auraDesc": "주변 아군 원거리 유닛 공격 속도 +15%", "unlockWins": 60, "unlockGems": 900, "king": {"hp": 360, "atk": 40, "def": 6, "range": 170, "area": 1, "atkSpeed": 0.8, "speed": 74, "canHitAir": true}}, 6: {"id": "morg", "skillShout": "망자여, 일어나라!", "auraShort": "해골 부활", "name": "네크로맨서 모르그", "title": "소환사", "color": {1: 0.72, 2: 0.5, 3: 1.0}, "skillName": "망자 소환", "skillType": "raise", "skillDesc": "범위 피해 + 해골 병사 2기 소환(25초)", "aura": "soul", "auraDesc": "주변에서 적이 쓰러지면 가끔 해골 병사가 일어남", "unlockWins": 80, "unlockGems": 1000, "king": {"hp": 420, "atk": 34, "def": 8, "range": 120, "area": 2, "atkSpeed": 1.1, "speed": 66, "canHitAir": true}}}
	HEROES.get("human")["title"] = "균형형"
	HEROES.get("human")["aura"] = "king"
	HEROES.get("human")["auraDesc"] = "주변 아군 공격 +5% · 방어 +3"
	HEROES.get("human")["auraShort"] = "공격+5%"
	HEROES.get("human")["name"] = "왕국의 영웅"
	for _u_3 in L.ipairs(NEW_HEROES):
		var d = NEW_HEROES[_u_3]
		var units = {}
		var __it3 = HEROES.get("human").get("units")
		for k in L.pairs(__it3):
			var v = __it3[k]
			units[L.k(k)] = v
		var base = HEROES.get("human").get("units").get("King")
		var kg = d.get("king")
		units["King"] = {"name": d.get("name"), "mark": "영", "hp": kg.get("hp"), "atk": kg.get("atk"), "def": kg.get("def"), "range": kg.get("range"), "area": kg.get("area"), "atkSpeed": kg.get("atkSpeed"), "speed": kg.get("speed"), "color": d.get("color"), "trait": "king", "traitDesc": d.get("auraDesc"), "canHitAir": (kg.get("canHitAir") if L.t(kg.get("canHitAir")) else base.get("canHitAir"))}
		HEROES[L.k(d.get("id"))] = {"id": d.get("id"), "name": d.get("name"), "title": d.get("title"), "color": d.get("color"), "unlockCurrency": "gems", "unlockCost": d.get("unlockGems"), "unlockWins": d.get("unlockWins"), "skillName": d.get("skillName"), "skillType": d.get("skillType"), "skillDesc": d.get("skillDesc"), "skillShout": d.get("skillShout"), "aura": d.get("aura"), "auraDesc": d.get("auraDesc"), "auraShort": d.get("auraShort"), "units": units}

func exclusiveNames(heroId = null, _x1 = null, _x2 = null, _x3 = null):
	var names = {}
	var __it2 = (EX_OF_HERO.get(L.k(heroId)) if L.t(EX_OF_HERO.get(L.k(heroId))) else {})
	for _u in L.ipairs(__it2):
		var eid = __it2[_u]
		L.tinsert(names, EX_BY_ID.get(L.k(eid)).get("name"))
	return L.tconcat(names, " · ")

func baseType(t = null, _x1 = null, _x2 = null, _x3 = null):
	return (BASE_TYPE.get(L.k(t)) if L.t(BASE_TYPE.get(L.k(t))) else t)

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

