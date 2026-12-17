extends Node
## unit_catalog.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var RACES
var LIST
var BY_ID
var SIZE


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	RACES = {"human": {"name": "인간 왕국", "color": {1: 0.36, 2: 0.55, 3: 0.82}, "dark": {1: 0.18, 2: 0.28, 3: 0.48}}, "goblin": {"name": "고블린", "color": {1: 0.42, 2: 0.66, 3: 0.27}, "dark": {1: 0.2, 2: 0.34, 3: 0.12}}, "skeleton": {"name": "해골 군단", "color": {1: 0.55, 2: 0.42, 3: 0.7}, "dark": {1: 0.26, 2: 0.19, 3: 0.36}}, "elf": {"name": "엘프", "color": {1: 0.36, 2: 0.72, 3: 0.45}, "dark": {1: 0.15, 2: 0.32, 3: 0.2}}}
	LIST = {1: {"id": "Knight", "race": "human", "art": "guard", "base": "Knight", "cost": 3, "kind": "보병", "flavor": "\"이 문은 내가 지킨다.\""}, 2: {"id": "Swordsman", "race": "human", "art": "swordman", "base": "Swordsman", "cost": 4, "kind": "검사", "flavor": "\"검 한 자루면 충분하다.\""}, 3: {"id": "Berserker", "race": "human", "art": "warrior", "base": "Berserker", "cost": 4, "kind": "전사", "flavor": "\"피가 끓는다!\""}, 4: {"id": "Lancer", "race": "human", "art": "pikeman", "base": "Lancer", "cost": 3, "kind": "창병", "flavor": "\"말이 빠르면 창은 길면 된다.\""}, 5: {"id": "Horseman", "race": "human", "art": "paladin", "base": "Horseman", "cost": 4, "kind": "기사 · 기병", "flavor": "\"왕의 깃발이 서는 곳에 내 창이 먼저 닿는다.\""}, 6: {"id": "Archer", "race": "human", "art": "archer", "base": "Archer", "cost": 3, "kind": "궁병", "flavor": "\"바람을 읽는 자가 과녁을 얻는다.\""}, 7: {"id": "Mage", "race": "human", "art": "mage", "base": "Mage", "cost": 4, "kind": "마법사", "flavor": "\"불꽃은 거짓말을 하지 않는다.\""}, 8: {"id": "Assassin", "race": "human", "art": "assasin", "base": "Knight", "cost": 3, "kind": "암살자", "name": "암살자", "hp": 120, "atk": 30, "def": 1, "range": 32, "area": 1, "atkSpeed": 0.75, "speed": 100, "flanker": true, "desc": "날쌘 단검으로 적 뒤쪽의 궁수와 마법사를 먼저 노립니다.", "flavor": "\"그림자는 소리를 내지 않는다.\""}, 9: {"id": "Gladiator", "race": "human", "art": "gladiator", "base": "Knight", "cost": 4, "kind": "검투사", "name": "검투사", "hp": 280, "atk": 24, "def": 7, "range": 36, "area": 2, "atkSpeed": 1.05, "speed": 70, "desc": "철퇴를 휘둘러 한 번에 두 명을 때리는 투기장의 챔피언.", "flavor": "\"함성이 들리는가!\""}, 10: {"id": "Skirmisher", "race": "human", "art": "skirmisher", "base": "Archer", "cost": 3, "kind": "척후병", "name": "척후병", "hp": 110, "atk": 18, "def": 1, "range": 110, "area": 1, "atkSpeed": 1.0, "speed": 80, "desc": "가벼운 투창을 멀리 던지는 날쌘 척후병. 공중 유닛도 맞힙니다.", "flavor": "\"먼저 보고, 먼저 던진다.\""}, 11: {"id": "Special1", "race": "human", "art": "mage", "base": "Special1", "cost": 4, "kind": "성직자", "flavor": "\"빛이 너를 지키리라.\""}, 12: {"id": "gob_boar", "race": "goblin", "art": "e1", "base": "Horseman", "cost": 4, "kind": "기병", "name": "멧돼지 기수", "hp": 270, "atk": 30, "def": 6, "range": 46, "area": 2, "atkSpeed": 0.9, "speed": 104, "desc": "멧돼지를 타고 들이받는 고블린 대장. 두 명을 함께 공격합니다.", "flavor": "\"꾸익! 밀어붙여!\""}, 13: {"id": "gob_archer", "race": "goblin", "art": "e2", "base": "Archer", "cost": 3, "kind": "궁병", "name": "고블린 궁수", "hp": 80, "atk": 17, "def": 0, "range": 130, "area": 1, "atkSpeed": 1.0, "speed": 72, "desc": "덤불 뒤에서 화살을 쏘는 고블린. 공중 유닛도 맞힙니다.", "flavor": "\"맞았다! 맞았지?\""}, 14: {"id": "gob_shaman", "race": "goblin", "art": "e3", "base": "Mage", "cost": 4, "kind": "주술사", "name": "고블린 주술사", "hp": 95, "atk": 24, "def": 0, "range": 130, "area": 3, "atkSpeed": 1.35, "speed": 64, "desc": "해골 지팡이로 저주의 불꽃을 날려 여러 적을 태웁니다.", "flavor": "\"뼈가 말해 준다...\""}, 15: {"id": "gob_warrior", "race": "goblin", "art": "e4", "base": "Knight", "cost": 3, "kind": "보병", "name": "고블린 전사", "hp": 150, "atk": 20, "def": 2, "range": 34, "area": 1, "atkSpeed": 0.9, "speed": 80, "desc": "낡은 방패와 굽은 칼을 든 고블린 보병.", "flavor": "\"반짝이는 건 다 내 거!\""}, 16: {"id": "gob_spike", "race": "goblin", "art": "e5", "base": "Swordsman", "cost": 4, "kind": "방패병", "name": "가시방패 고블린", "hp": 270, "atk": 22, "def": 9, "range": 36, "area": 1, "atkSpeed": 1.0, "speed": 70, "desc": "가시 박힌 방패로 앞줄을 막는 고블린 탱커.", "flavor": "\"찔리면 아프지롱.\""}, 17: {"id": "gob_brute", "race": "goblin", "art": "e6", "base": "Berserker", "cost": 5, "kind": "거한", "name": "고블린 거한", "hp": 380, "atk": 34, "def": 4, "range": 40, "area": 2, "atkSpeed": 1.2, "speed": 66, "desc": "뼈 몽둥이를 휘두르는 덩치 큰 고블린. 두 명을 함께 날려 버립니다.", "flavor": "\"크와아아!\""}, 18: {"id": "gob_hammer", "race": "goblin", "art": "e7", "base": "Berserker", "cost": 4, "kind": "전사", "name": "고블린 망치병", "hp": 200, "atk": 29, "def": 3, "range": 38, "area": 1, "atkSpeed": 0.95, "speed": 80, "desc": "큰 나무망치로 내려찍는 고블린. 체력이 낮아지면 더 사나워집니다.", "flavor": "\"쾅! 쾅! 쾅!\""}, 19: {"id": "gob_raptor", "race": "goblin", "art": "e8", "base": "Horseman", "cost": 5, "kind": "기병", "name": "랩터 기수", "hp": 300, "atk": 33, "def": 5, "range": 48, "area": 2, "atkSpeed": 0.85, "speed": 112, "flanker": true, "desc": "랩터를 탄 고블린 정찰병. 아주 빠르게 적 뒤쪽으로 파고듭니다.", "flavor": "\"이 녀석은 날 안 물어. 아마도.\""}, 20: {"id": "skel_boar", "race": "skeleton", "art": "e9", "base": "Horseman", "cost": 4, "kind": "기병", "name": "해골 멧돼지 기수", "hp": 280, "atk": 30, "def": 7, "range": 48, "area": 2, "atkSpeed": 0.9, "speed": 100, "desc": "죽은 멧돼지를 탄 해골 기사. 두 명을 함께 공격합니다.", "flavor": "\"...\""}, 21: {"id": "skel_pike", "race": "skeleton", "art": "e10", "base": "Lancer", "cost": 3, "kind": "창병", "name": "해골 창방패병", "hp": 190, "atk": 21, "def": 5, "range": 46, "area": 1, "atkSpeed": 1.05, "speed": 70, "desc": "방패 뒤에서 긴 창을 찌르는 해골 병사.", "flavor": "\"딸그락.\""}, 22: {"id": "skel_sword", "race": "skeleton", "art": "e11", "base": "Knight", "cost": 3, "kind": "검사", "name": "해골 검사", "hp": 160, "atk": 22, "def": 2, "range": 34, "area": 1, "atkSpeed": 0.9, "speed": 76, "desc": "녹슨 칼을 든 해골 검사. 쓰러져도 다시 일어날 것 같습니다.", "flavor": "\"딸그락 딸그락.\""}, 23: {"id": "skel_mage", "race": "skeleton", "art": "e12", "base": "Mage", "cost": 4, "kind": "마법사", "name": "해골 마법사", "hp": 90, "atk": 26, "def": 0, "range": 135, "area": 3, "atkSpeed": 1.35, "speed": 62, "desc": "보랏빛 죽음의 마법으로 여러 적을 한 번에 공격합니다.", "flavor": "\"영원히 잠들어라.\""}, 24: {"id": "skel_archer", "race": "skeleton", "art": "e13", "base": "Archer", "cost": 3, "kind": "궁병", "name": "해골 궁수", "hp": 85, "atk": 17, "def": 0, "range": 135, "area": 1, "atkSpeed": 1.05, "speed": 68, "desc": "뼈 활로 멀리서 쏘는 해골 궁수. 공중 유닛도 맞힙니다.", "flavor": "\"눈은 없어도 잘 맞힌다.\""}, 25: {"id": "skel_spear", "race": "skeleton", "art": "e14", "base": "Archer", "cost": 3, "kind": "투창병", "name": "해골 투창병", "hp": 100, "atk": 19, "def": 1, "range": 110, "area": 1, "atkSpeed": 1.0, "speed": 78, "desc": "뼈 창을 던지는 해골 척후병.", "flavor": "\"받아라!\""}, 26: {"id": "skel_guard", "race": "skeleton", "art": "e15", "base": "Swordsman", "cost": 4, "kind": "방패병", "name": "해골 방패병", "hp": 290, "atk": 23, "def": 9, "range": 36, "area": 1, "atkSpeed": 1.0, "speed": 68, "desc": "큰 방패와 굽은 칼을 든 해골 탱커. 앞줄을 오래 버팁니다.", "flavor": "\"지나갈 수 없다.\""}}
	BY_ID = {}
	for _u in L.ipairs(LIST):
		var u = LIST[_u]
		BY_ID[L.k(u.get("id"))] = u
	SIZE = {"Horseman": 1.25, "Gladiator": 1.12, "gob_boar": 1.25, "gob_raptor": 1.35, "gob_brute": 1.3, "gob_spike": 1.1, "skel_boar": 1.25, "skel_guard": 1.1}

func get_(id = null, _x1 = null, _x2 = null, _x3 = null):
	return BY_ID.get(L.k(id))

func raceInfo(race = null, _x1 = null, _x2 = null, _x3 = null):
	return (RACES.get(L.k(race)) if L.t(RACES.get(L.k(race))) else RACES.get("human"))

func ofRace(race = null, _x1 = null, _x2 = null, _x3 = null):
	var t = {}
	for _u in L.ipairs(LIST):
		var u = LIST[_u]
		if (u.get("race") == race):
			L.tinsert(t, u.get("id"))
	return t

func artKind(id = null, grade = null, _x1 = null, _x2 = null, _x3 = null):
	var u = BY_ID.get(L.k(id))
	if (not L.t(u)):
		return null
	if (u.get("race") == "human"):
		return ("fa_" + L.tostring(u.get("art")) + "_" + L.tostring(L.tostring(L.lmax(1, L.lmin(4, (grade if L.t(grade) else 1))))))
	return ("en_" + L.tostring(u.get("art")))

func sizeOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	return (SIZE.get(L.k(id)) if L.t(SIZE.get(L.k(id))) else 1)

func gradeArt(id = null, _x1 = null, _x2 = null, _x3 = null):
	if ((L.type_(id) == "string") and (L.ssub(id, 1, 4) == "elf_")):
		return true
	var u = BY_ID.get(L.k(id))
	return ((u != null) and (u.get("race") == "human"))

