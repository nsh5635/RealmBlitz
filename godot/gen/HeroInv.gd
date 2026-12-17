extends Node
## hero_inventory.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var open
var activeTab
var bagFilter
var bagPage
var BAG_PER_PAGE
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
var RARITY_ORDER
var UNIT_DEFS
var EXTRA_UNITS
var UNIT_BY_ID
var SYNTH_BONUS
var BREAK_FROM
var BREAK_CHANCE
var SYNTH_NEED
var m_sameItem
var MAX_UNIT_LEVEL
var UNIT_PERKS
var COMMON_PERKS
var SPECIAL_PERKS
var PERKS
var m_rollRarity
var bagSort
var KIND_IDX
var forceRoll
var statIc
var talImgs
var m_drawTalismanIcon
var HERO_ARROW_L
var HERO_ARROW_R
var m_petImgs
var PET_CARD_Y
var PET_BTN1
var PET_BTN2
var forgeMode
var forgeSel
var forgePetSel
var forgePage
var forgeAnim
var FORGE_PER_PAGE
var FORGE_HIT_T
var FORGE_REVEAL_T
var FORGE_DUR
var FORGE_MODE_A
var FORGE_MODE_P
var FORGE_PREV
var FORGE_NEXT
var FORGE_ENH_BTN
var FORGE_FUSE_BTN
var FORGE_PET_BTN
var m_forgeImgs
var CS
var CX
var CY
var synthFx
var breakFx
var _assets
var skillIcons


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	open = false
	activeTab = "hero"
	bagFilter = "all"
	bagPage = 1
	BAG_PER_PAGE = 5
	selectedSlotKey = null
	selectedBagIndex = null
	toastMsg = ""
	toastTimer = 0
	toastColor = {1: 0.85, 2: 0.97, 3: 0.92}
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
	KIND_META = {"t_atk": {"label": "용맹의 부적", "mark": "공", "group": "talisman", "names": {1: "용맹의 부적", 2: "용맹의 부적", 3: "용맹의 부적", 4: "용맹의 부적", 5: "용맹의 부적"}, "statKey": "armyAtkPct", "statLabel": "아군 공격력", "baseVal": 3, "perLv": 1, "unit": "%", "col": {1: 1.0, 2: 0.4, 3: 0.32}}, "t_hp": {"label": "수호의 부적", "mark": "수", "group": "talisman", "names": {1: "수호의 부적", 2: "수호의 부적", 3: "수호의 부적", 4: "수호의 부적", 5: "수호의 부적"}, "statKey": "armyHpPct", "statLabel": "아군 체력", "baseVal": 4, "perLv": 1.5, "unit": "%", "col": {1: 0.54, 2: 0.85, 3: 0.41}}, "t_def": {"label": "철벽 문장", "mark": "철", "group": "talisman", "names": {1: "철벽 문장", 2: "철벽 문장", 3: "철벽 문장", 4: "철벽 문장", 5: "철벽 문장"}, "statKey": "armyDef", "statLabel": "아군 방어력", "baseVal": 1, "perLv": 0.5, "unit": "", "col": {1: 0.71, 2: 0.74, 3: 0.81}}, "t_crit": {"label": "매의 눈 반지", "mark": "치", "group": "talisman", "names": {1: "매의 눈 반지", 2: "매의 눈 반지", 3: "매의 눈 반지", 4: "매의 눈 반지", 5: "매의 눈 반지"}, "statKey": "critChance", "statLabel": "치명타 확률", "baseVal": 3, "perLv": 0.8, "unit": "%", "col": {1: 0.98, 2: 0.7, 3: 0.21}}, "t_critdmg": {"label": "사자 송곳니 목걸이", "mark": "사", "group": "talisman", "names": {1: "사자 송곳니 목걸이", 2: "사자 송곳니 목걸이", 3: "사자 송곳니 목걸이", 4: "사자 송곳니 목걸이", 5: "사자 송곳니 목걸이"}, "statKey": "critDmgPct", "statLabel": "치명타 피해", "baseVal": 10, "perLv": 4, "unit": "%", "col": {1: 0.9, 2: 0.57, 3: 0.23}}, "t_skill": {"label": "태양 메달", "mark": "성", "group": "talisman", "names": {1: "태양 메달", 2: "태양 메달", 3: "태양 메달", 4: "태양 메달", 5: "태양 메달"}, "statKey": "aoePower", "statLabel": "광역 마법 피해", "baseVal": 8, "perLv": 3, "unit": "", "col": {1: 1.0, 2: 0.89, 3: 0.41}}, "t_radius": {"label": "폭풍 룬 돌", "mark": "룬", "group": "talisman", "names": {1: "폭풍 룬 돌", 2: "폭풍 룬 돌", 3: "폭풍 룬 돌", 4: "폭풍 룬 돌", 5: "폭풍 룬 돌"}, "statKey": "aoeRadius", "statLabel": "광역 마법 범위", "baseVal": 6, "perLv": 2, "unit": "", "col": {1: 0.7, 2: 0.5, 3: 1.0}}, "t_cd": {"label": "모래시계 펜던트", "mark": "시", "group": "talisman", "names": {1: "모래시계 펜던트", 2: "모래시계 펜던트", 3: "모래시계 펜던트", 4: "모래시계 펜던트", 5: "모래시계 펜던트"}, "statKey": "cdReduce", "statLabel": "스킬 재사용 단축", "baseVal": 0.3, "perLv": 0.1, "unit": "초", "col": {1: 0.49, 2: 0.69, 3: 1.0}}, "t_herospd": {"label": "바람 깃털 장식", "mark": "풍", "group": "talisman", "names": {1: "바람 깃털 장식", 2: "바람 깃털 장식", 3: "바람 깃털 장식", 4: "바람 깃털 장식", 5: "바람 깃털 장식"}, "statKey": "heroSpeed", "statLabel": "영웅 이동 속도", "baseVal": 10, "perLv": 4, "unit": "", "col": {1: 0.76, 2: 0.92, 3: 0.89}}, "t_melee": {"label": "늑대 이빨 팔찌", "mark": "늑", "group": "talisman", "names": {1: "늑대 이빨 팔찌", 2: "늑대 이빨 팔찌", 3: "늑대 이빨 팔찌", 4: "늑대 이빨 팔찌", 5: "늑대 이빨 팔찌"}, "statKey": "meleeAtkPct", "statLabel": "근접 유닛 공격", "baseVal": 4, "perLv": 1.5, "unit": "%", "col": {1: 1.0, 2: 0.57, 3: 0.42}}, "t_meleehp": {"label": "곰 토템", "mark": "곰", "group": "talisman", "names": {1: "곰 토템", 2: "곰 토템", 3: "곰 토템", 4: "곰 토템", 5: "곰 토템"}, "statKey": "meleeHpPct", "statLabel": "근접 유닛 체력", "baseVal": 5, "perLv": 2, "unit": "%", "col": {1: 0.73, 2: 0.51, 3: 0.29}}, "t_range": {"label": "독수리 깃털 귀걸이", "mark": "독", "group": "talisman", "names": {1: "독수리 깃털 귀걸이", 2: "독수리 깃털 귀걸이", 3: "독수리 깃털 귀걸이", 4: "독수리 깃털 귀걸이", 5: "독수리 깃털 귀걸이"}, "statKey": "rangedRangePct", "statLabel": "원거리 사거리", "baseVal": 3, "perLv": 1, "unit": "%", "col": {1: 0.55, 2: 0.83, 3: 0.39}}, "t_archer": {"label": "화살촉 목걸이", "mark": "화", "group": "talisman", "names": {1: "화살촉 목걸이", 2: "화살촉 목걸이", 3: "화살촉 목걸이", 4: "화살촉 목걸이", 5: "화살촉 목걸이"}, "statKey": "archerAtkPct", "statLabel": "궁수 공격", "baseVal": 4, "perLv": 1.5, "unit": "%", "col": {1: 0.52, 2: 0.82, 3: 0.37}}, "t_mage": {"label": "마나 수정 반지", "mark": "마", "group": "talisman", "names": {1: "마나 수정 반지", 2: "마나 수정 반지", 3: "마나 수정 반지", 4: "마나 수정 반지", 5: "마나 수정 반지"}, "statKey": "mageAtkPct", "statLabel": "마법사 공격", "baseVal": 4, "perLv": 1.5, "unit": "%", "col": {1: 0.43, 2: 0.62, 3: 1.0}}, "t_air": {"label": "구름 날개 브로치", "mark": "구", "group": "talisman", "names": {1: "구름 날개 브로치", 2: "구름 날개 브로치", 3: "구름 날개 브로치", 4: "구름 날개 브로치", 5: "구름 날개 브로치"}, "statKey": "airHpPct", "statLabel": "공중 유닛 체력", "baseVal": 5, "perLv": 2, "unit": "%", "col": {1: 0.86, 2: 0.87, 3: 0.92}}, "t_heal": {"label": "생명의 나무 토템", "mark": "생", "group": "talisman", "names": {1: "생명의 나무 토템", 2: "생명의 나무 토템", 3: "생명의 나무 토템", 4: "생명의 나무 토템", 5: "생명의 나무 토템"}, "statKey": "healPct", "statLabel": "성직자 치유량", "baseVal": 8, "perLv": 3, "unit": "%", "col": {1: 0.59, 2: 0.9, 3: 0.45}}, "t_siege": {"label": "전쟁 망치 문장", "mark": "망", "group": "talisman", "names": {1: "전쟁 망치 문장", 2: "전쟁 망치 문장", 3: "전쟁 망치 문장", 4: "전쟁 망치 문장", 5: "전쟁 망치 문장"}, "statKey": "siegeAtkPct", "statLabel": "투석기 공격", "baseVal": 6, "perLv": 2, "unit": "%", "col": {1: 0.8, 2: 0.59, 3: 0.35}}, "t_gold": {"label": "황금 동전 목걸이", "mark": "금", "group": "talisman", "names": {1: "황금 동전 목걸이", 2: "황금 동전 목걸이", 3: "황금 동전 목걸이", 4: "황금 동전 목걸이", 5: "황금 동전 목걸이"}, "statKey": "mineGold", "statLabel": "일꾼 채굴 골드", "baseVal": 1, "perLv": 0.5, "unit": "G", "col": {1: 1.0, 2: 0.84, 3: 0.34}}, "t_start": {"label": "상인의 주머니", "mark": "상", "group": "talisman", "names": {1: "상인의 주머니", 2: "상인의 주머니", 3: "상인의 주머니", 4: "상인의 주머니", 5: "상인의 주머니"}, "statKey": "startGold", "statLabel": "시작 골드", "baseVal": 15, "perLv": 6, "unit": "G", "col": {1: 0.94, 2: 0.77, 3: 0.33}}, "t_bldhp": {"label": "성벽 돌 토템", "mark": "벽", "group": "talisman", "names": {1: "성벽 돌 토템", 2: "성벽 돌 토템", 3: "성벽 돌 토템", 4: "성벽 돌 토템", 5: "성벽 돌 토템"}, "statKey": "bldHpPct", "statLabel": "건물·캐슬 체력", "baseVal": 5, "perLv": 2, "unit": "%", "col": {1: 0.71, 2: 0.7, 3: 0.74}}, "t_tower": {"label": "불화살 문장", "mark": "불", "group": "talisman", "names": {1: "불화살 문장", 2: "불화살 문장", 3: "불화살 문장", 4: "불화살 문장", 5: "불화살 문장"}, "statKey": "towerAtkPct", "statLabel": "캐슬·타워 공격", "baseVal": 5, "perLv": 2, "unit": "%", "col": {1: 1.0, 2: 0.41, 3: 0.29}}, "t_discount": {"label": "장인의 인장 반지", "mark": "장", "group": "talisman", "names": {1: "장인의 인장 반지", 2: "장인의 인장 반지", 3: "장인의 인장 반지", 4: "장인의 인장 반지", 5: "장인의 인장 반지"}, "statKey": "buildDiscount", "statLabel": "건설 비용 할인", "baseVal": 3, "perLv": 1, "unit": "%", "col": {1: 0.86, 2: 0.74, 3: 0.54}}, "t_kill": {"label": "해골 부적", "mark": "해", "group": "talisman", "names": {1: "해골 부적", 2: "해골 부적", 3: "해골 부적", 4: "해골 부적", 5: "해골 부적"}, "statKey": "killGold", "statLabel": "적 처치 골드", "baseVal": 2, "perLv": 0.6, "unit": "G", "col": {1: 0.86, 2: 0.94, 3: 0.59}}, "t_life": {"label": "흡혈 박쥐 펜던트", "mark": "흡", "group": "talisman", "names": {1: "흡혈 박쥐 펜던트", 2: "흡혈 박쥐 펜던트", 3: "흡혈 박쥐 펜던트", 4: "흡혈 박쥐 펜던트", 5: "흡혈 박쥐 펜던트"}, "statKey": "lifestealPct", "statLabel": "아군 흡혈", "baseVal": 2, "perLv": 0.6, "unit": "%", "col": {1: 0.88, 2: 0.25, 3: 0.24}}, "t_reflect": {"label": "가시 덩굴 팔찌", "mark": "가", "group": "talisman", "names": {1: "가시 덩굴 팔찌", 2: "가시 덩굴 팔찌", 3: "가시 덩굴 팔찌", 4: "가시 덩굴 팔찌", 5: "가시 덩굴 팔찌"}, "statKey": "reflectPct", "statLabel": "받은 피해 반사", "baseVal": 4, "perLv": 1.5, "unit": "%", "col": {1: 0.44, 2: 0.74, 3: 0.29}}, "t_pet": {"label": "동물 친구 방울", "mark": "펫", "group": "talisman", "names": {1: "동물 친구 방울", 2: "동물 친구 방울", 3: "동물 친구 방울", 4: "동물 친구 방울", 5: "동물 친구 방울"}, "statKey": "petBoostPct", "statLabel": "펫 보너스 강화", "baseVal": 6, "perLv": 2.5, "unit": "%", "col": {1: 0.95, 2: 0.77, 3: 0.55}}, "t_prod": {"label": "대장간 톱니 부적", "mark": "톱", "group": "talisman", "names": {1: "대장간 톱니 부적", 2: "대장간 톱니 부적", 3: "대장간 톱니 부적", 4: "대장간 톱니 부적", 5: "대장간 톱니 부적"}, "statKey": "prodSpeedPct", "statLabel": "유닛 생산 속도", "baseVal": 3, "perLv": 1, "unit": "%", "col": {1: 0.88, 2: 0.82, 3: 0.51}}, "t_speed": {"label": "질풍 발찌", "mark": "질", "group": "talisman", "names": {1: "질풍 발찌", 2: "질풍 발찌", 3: "질풍 발찌", 4: "질풍 발찌", 5: "질풍 발찌"}, "statKey": "unitSpeedPct", "statLabel": "유닛 이동 속도", "baseVal": 3, "perLv": 1, "unit": "%", "col": {1: 0.62, 2: 0.88, 3: 0.96}}, "t_worker": {"label": "곡괭이 토템", "mark": "곡", "group": "talisman", "names": {1: "곡괭이 토템", 2: "곡괭이 토템", 3: "곡괭이 토템", 4: "곡괭이 토템", 5: "곡괭이 토템"}, "statKey": "workerSpeedPct", "statLabel": "일꾼 이동 속도", "baseVal": 5, "perLv": 2, "unit": "%", "col": {1: 0.86, 2: 0.71, 3: 0.48}}, "t_all": {"label": "왕관 문장", "mark": "왕", "group": "talisman", "names": {1: "왕관 문장", 2: "왕관 문장", 3: "왕관 문장", 4: "왕관 문장", 5: "왕관 문장"}, "statKey": "allPct", "statLabel": "아군 공격·체력", "baseVal": 2, "perLv": 0.8, "unit": "%", "col": {1: 1.0, 2: 0.84, 3: 0.35}}}
	BONUS_CAPS = {"aoePower": 150, "aoeRadius": 70, "heroSpeed": 120, "cdReduce": 4.0, "armyAtkPct": 80, "armyHpPct": 80, "armyDef": 10, "critChance": 30, "critDmgPct": 150, "meleeAtkPct": 80, "meleeHpPct": 80, "rangedRangePct": 40, "archerAtkPct": 80, "mageAtkPct": 80, "airHpPct": 80, "healPct": 150, "siegeAtkPct": 120, "mineGold": 20, "startGold": 400, "bldHpPct": 100, "towerAtkPct": 100, "buildDiscount": 40, "killGold": 30, "lifestealPct": 25, "reflectPct": 50, "petBoostPct": 150, "prodSpeedPct": 40, "unitSpeedPct": 40, "workerSpeedPct": 80, "allPct": 40}
	KIND_ORDER = {1: "t_atk", 2: "t_hp", 3: "t_def", 4: "t_crit", 5: "t_critdmg", 6: "t_skill", 7: "t_radius", 8: "t_cd", 9: "t_herospd", 10: "t_melee", 11: "t_meleehp", 12: "t_range", 13: "t_archer", 14: "t_mage", 15: "t_air", 16: "t_heal", 17: "t_siege", 18: "t_gold", 19: "t_start", 20: "t_bldhp", 21: "t_tower", 22: "t_discount", 23: "t_kill", 24: "t_life", 25: "t_reflect", 26: "t_pet", 27: "t_prod", 28: "t_speed", 29: "t_worker", 30: "t_all"}
	RARITY = {"common": {"label": "일반", "mult": 1.0, "color": {1: 0.73, 2: 0.74, 3: 0.78}, "bg": {1: 0.16, 2: 0.17, 3: 0.25}, "sell": 40, "order": 1}, "rare": {"label": "레어", "mult": 1.25, "color": {1: 0.54, 2: 0.85, 3: 0.4}, "bg": {1: 0.19, 2: 0.18, 3: 0.16}, "sell": 85, "order": 2}, "epic": {"label": "희귀", "mult": 1.55, "color": {1: 0.4, 2: 0.66, 3: 1.0}, "bg": {1: 0.11, 2: 0.17, 3: 0.34}, "sell": 150, "order": 3}, "unique": {"label": "유니크", "mult": 1.9, "color": {1: 0.73, 2: 0.49, 3: 0.99}, "bg": {1: 0.13, 2: 0.15, 3: 0.33}, "sell": 280, "order": 4}, "mythic": {"label": "신화", "mult": 2.4, "color": {1: 0.95, 2: 0.65, 3: 0.18}, "bg": {1: 0.31, 2: 0.17, 3: 0.13}, "sell": 500, "order": 5}}
	RARITY_ORDER = {1: "common", 2: "rare", 3: "epic", 4: "unique", 5: "mythic"}
	UNIT_DEFS = {1: {"id": "Knight", "name": "전사 (검사·광전사)", "role": "근접 전위", "color": {1: 0.43, 2: 0.75, 3: 0.94}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 1}, 2: {"id": "Lancer", "name": "창병 (기마병)", "role": "중거리 근접", "color": {1: 0.5, 2: 0.68, 3: 0.92}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}, 3: {"id": "Archer", "name": "궁수", "role": "원거리 사수", "color": {1: 0.53, 2: 0.85, 3: 0.41}, "hpPctPerLv": 7, "atkPerLv": 2, "defPerLv": 0}, 4: {"id": "Mage", "name": "마법사", "role": "속성 광역 마법", "color": {1: 0.73, 2: 0.5, 3: 1.0}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 5: {"id": "King", "name": "영웅", "role": "최종 유닛 · 아군 오라", "color": {1: 1.0, 2: 0.84, 3: 0.34}, "hpPctPerLv": 9, "atkPerLv": 4, "defPerLv": 1}}
	EXTRA_UNITS = {1: {"id": "Swordsman", "name": "검사", "role": "방어형 근접 · 전사 칸", "color": {1: 0.49, 2: 0.69, 3: 1.0}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 1}, 2: {"id": "Berserker", "name": "광전사", "role": "공격형 근접 · 전사 칸", "color": {1: 0.94, 2: 0.48, 3: 0.36}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 3: {"id": "Horseman", "name": "기마병", "role": "정예 기병 · 창병 칸", "color": {1: 0.98, 2: 0.8, 3: 0.32}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}, 4: {"id": "Special1", "name": "성직자", "role": "아군 치유", "color": {1: 1.0, 2: 0.95, 3: 0.66}, "hpPctPerLv": 7, "atkPerLv": 1, "defPerLv": 0}, 5: {"id": "Special2", "name": "공성 투석기", "role": "건물 공성", "color": {1: 0.76, 2: 0.56, 3: 0.33}, "hpPctPerLv": 7, "atkPerLv": 3, "defPerLv": 0}, 6: {"id": "Griffin", "name": "그리폰", "role": "공중 돌격", "color": {1: 1.0, 2: 0.85, 3: 0.39}, "hpPctPerLv": 8, "atkPerLv": 2, "defPerLv": 0}, 7: {"id": "SkyKnight", "name": "하늘기사단장", "role": "공중 창 돌격 · 공중 칸", "color": {1: 0.42, 2: 0.74, 3: 0.93}, "hpPctPerLv": 8, "atkPerLv": 3, "defPerLv": 1}}
	var baseDef = {}
	for _u_2 in L.ipairs(UNIT_DEFS):
		var ud = UNIT_DEFS[_u_2]
		baseDef[L.k(ud.get("id"))] = ud
	for _u_3 in L.ipairs(EXTRA_UNITS):
		var ud_2 = EXTRA_UNITS[_u_3]
		baseDef[L.k(ud_2.get("id"))] = ud_2
	var __it1 = HeroRoster.EXCLUSIVE
	for _u_4 in L.ipairs(__it1):
		var e = __it1[_u_4]
		var b = (baseDef.get(L.k(e.get("base"))) if L.t(baseDef.get(L.k(e.get("base")))) else baseDef.get("Knight"))
		var h = HeroRoster.HEROES.get(L.k(e.get("hero")))
		L.tinsert(EXTRA_UNITS, {"id": e.get("id"), "name": e.get("name"), "role": (L.tostring((h.get("name") if L.t(h) else "영웅")) + " 전용"), "color": e.get("color"), "hpPctPerLv": b.get("hpPctPerLv"), "atkPerLv": b.get("atkPerLv"), "defPerLv": b.get("defPerLv")})
	var known = {}
	for _u_5 in L.ipairs(UNIT_DEFS):
		var ud_3 = UNIT_DEFS[_u_5]
		known[L.k(ud_3.get("id"))] = ud_3
	for _u_6 in L.ipairs(EXTRA_UNITS):
		var ud_4 = EXTRA_UNITS[_u_6]
		known[L.k(ud_4.get("id"))] = ud_4
	var __it2 = UnitCatalog.LIST
	for _u_7 in L.ipairs(__it2):
		var c = __it2[_u_7]
		if (not L.t(known.get(L.k(c.get("id"))))):
			var b_2 = (known.get(L.k(c.get("base"))) if L.t(known.get(L.k(c.get("base")))) else known.get("Knight"))
			var ne = {"id": c.get("id"), "name": (c.get("name") if L.t(c.get("name")) else c.get("id")), "role": (c.get("kind") if L.t(c.get("kind")) else "유닛"), "color": b_2.get("color"), "hpPctPerLv": b_2.get("hpPctPerLv"), "atkPerLv": b_2.get("atkPerLv"), "defPerLv": b_2.get("defPerLv")}
			L.tinsert(EXTRA_UNITS, ne)
			known[L.k(c.get("id"))] = ne
	UNIT_BY_ID = {}
	for _u_8 in L.ipairs(UNIT_DEFS):
		var ud_5 = UNIT_DEFS[_u_8]
		UNIT_BY_ID[L.k(ud_5.get("id"))] = ud_5
	for _u_9 in L.ipairs(EXTRA_UNITS):
		var ud_6 = EXTRA_UNITS[_u_9]
		UNIT_BY_ID[L.k(ud_6.get("id"))] = ud_6
	SYNTH_BONUS = 1.1
	BREAK_FROM = 5
	BREAK_CHANCE = {5: 15, 6: 22, 7: 30, 8: 38, 9: 45}
	SYNTH_NEED = 3
	m_sameItem = sameItem
	MAX_UNIT_LEVEL = 20
	UNIT_PERKS = {}
	COMMON_PERKS = {1: {"lv": 2, "key": "prod", "val": 10, "name": "생산", "desc": "생산 속도 +10%"}, 2: {"lv": 6, "key": "atk", "val": 12, "name": "힘", "desc": "공격 피해 +12%"}, 3: {"lv": 10, "key": "hp", "val": 15, "name": "체력", "desc": "HP +15%"}, 4: {"lv": 14, "key": "def", "val": 3, "name": "방어", "desc": "방어 +3"}}
	SPECIAL_PERKS = {"Knight": {1: {"lv": 4, "key": "block", "val": 0.1, "name": "방패 막기", "desc": "받는 피해 절반 막기 확률 +10%"}, 2: {"lv": 8, "key": "regen", "val": 2, "name": "재생", "desc": "초당 체력 2 회복"}, 3: {"lv": 12, "key": "reflect", "val": 0.15, "name": "가시 방패", "desc": "받은 근접 피해 15% 반사"}, 4: {"lv": 16, "key": "def", "val": 4, "name": "강철 갑옷", "desc": "방어 +4"}, 5: {"lv": 18, "key": "block", "val": 0.1, "name": "철벽", "desc": "방패 막기 확률 +10%"}, 6: {"lv": 20, "key": "laststand", "val": 1, "name": "불굴", "desc": "한 번 죽을 때 체력 1로 버팀"}}, "Swordsman": {1: {"lv": 4, "key": "crit", "val": 0.1, "name": "날카로운 검", "desc": "치명타 확률 +10%"}, 2: {"lv": 8, "key": "block", "val": 0.08, "name": "검 막기", "desc": "받는 피해 절반 막기 +8%"}, 3: {"lv": 12, "key": "crit", "val": 0.1, "name": "급소 베기", "desc": "치명타 확률 +10%"}, 4: {"lv": 16, "key": "aspd", "val": 0.1, "name": "연속 베기", "desc": "공격 속도 +10%"}, 5: {"lv": 18, "key": "lifesteal", "val": 0.08, "name": "생명 흡수", "desc": "준 피해 8% 회복"}, 6: {"lv": 20, "key": "laststand", "val": 1, "name": "검성의 의지", "desc": "한 번 죽을 때 체력 1로 버팀"}}, "Berserker": {1: {"lv": 4, "key": "lifesteal", "val": 0.08, "name": "피의 갈증", "desc": "준 피해 8% 회복"}, 2: {"lv": 8, "key": "aspd", "val": 0.1, "name": "광란", "desc": "공격 속도 +10%"}, 3: {"lv": 12, "key": "speed", "val": 0.1, "name": "돌진 본능", "desc": "이동 속도 +10%"}, 4: {"lv": 16, "key": "lifesteal", "val": 0.07, "name": "피의 축제", "desc": "흡혈 +7%"}, 5: {"lv": 18, "key": "crit", "val": 0.15, "name": "분노의 일격", "desc": "치명타 확률 +15%"}, 6: {"lv": 20, "key": "laststand", "val": 1, "name": "죽지 않는 전사", "desc": "한 번 죽을 때 체력 1로 버팀"}}, "Lancer": {1: {"lv": 4, "key": "area", "val": 1, "name": "관통 창", "desc": "뒤의 적 1명 함께 찌르기"}, 2: {"lv": 8, "key": "stun", "val": 0.1, "name": "창대 치기", "desc": "10% 확률로 잠깐 기절"}, 3: {"lv": 12, "key": "range", "val": 0.1, "name": "긴 창", "desc": "사거리 +10%"}, 4: {"lv": 16, "key": "crit", "val": 0.1, "name": "정확한 찌르기", "desc": "치명타 확률 +10%"}, 5: {"lv": 18, "key": "aspd", "val": 0.1, "name": "빠른 창술", "desc": "공격 속도 +10%"}, 6: {"lv": 20, "key": "area", "val": 1, "name": "창의 벽", "desc": "뒤의 적 1명 더 찌르기"}}, "Horseman": {1: {"lv": 4, "key": "charge", "val": 2.0, "name": "기병 돌격", "desc": "5초마다 다음 공격 피해 2배"}, 2: {"lv": 8, "key": "speed", "val": 0.15, "name": "준마", "desc": "이동 속도 +15%"}, 3: {"lv": 12, "key": "stun", "val": 0.15, "name": "짓밟기", "desc": "15% 확률로 잠깐 기절"}, 4: {"lv": 16, "key": "charge", "val": 2.5, "name": "강습", "desc": "돌격 피해 2.5배"}, 5: {"lv": 18, "key": "area", "val": 1, "name": "휩쓸기", "desc": "1명 더 동시 공격"}, 6: {"lv": 20, "key": "charge", "val": 3.5, "name": "질풍 기병대", "desc": "돌격 피해 3.5배"}}, "Archer": {1: {"lv": 4, "key": "range", "val": 0.1, "name": "긴 활", "desc": "사거리 +10%"}, 2: {"lv": 8, "key": "crit", "val": 0.1, "name": "명사수", "desc": "치명타 확률 +10%"}, 3: {"lv": 12, "key": "air", "val": 0.3, "name": "대공 사격", "desc": "공중 유닛 피해 +30%"}, 4: {"lv": 16, "key": "aspd", "val": 0.12, "name": "속사", "desc": "공격 속도 +12%"}, 5: {"lv": 18, "key": "area", "val": 1, "name": "2연발", "desc": "1명 더 동시 공격"}, 6: {"lv": 20, "key": "area", "val": 1, "name": "화살비", "desc": "1명 더 동시 공격"}}, "Mage": {1: {"lv": 4, "key": "area", "val": 1, "name": "확산 마법", "desc": "1명 더 동시 공격"}, 2: {"lv": 8, "key": "aspd", "val": 0.1, "name": "빠른 영창", "desc": "공격 속도 +10%"}, 3: {"lv": 12, "key": "crit", "val": 0.1, "name": "마력 폭주", "desc": "치명타 확률 +10%"}, 4: {"lv": 16, "key": "range", "val": 0.1, "name": "원거리 마법", "desc": "사거리 +10%"}, 5: {"lv": 18, "key": "area", "val": 1, "name": "연쇄 마법", "desc": "1명 더 동시 공격"}, 6: {"lv": 20, "key": "crit", "val": 0.2, "name": "대마법", "desc": "치명타 확률 +20%"}}, "Special1": {1: {"lv": 4, "key": "heal", "val": 0.2, "name": "치유 강화", "desc": "치유량 +20%"}, 2: {"lv": 8, "key": "area", "val": 1, "name": "광역 치유", "desc": "1명 더 치유"}, 3: {"lv": 12, "key": "range", "val": 0.15, "name": "넓은 기도", "desc": "치유 거리 +15%"}, 4: {"lv": 16, "key": "heal", "val": 0.2, "name": "축복", "desc": "치유량 +20%"}, 5: {"lv": 18, "key": "regen", "val": 3, "name": "자기 치유", "desc": "초당 체력 3 회복"}, 6: {"lv": 20, "key": "area", "val": 2, "name": "성스러운 빛", "desc": "2명 더 치유"}}, "Special2": {1: {"lv": 4, "key": "bld", "val": 0.25, "name": "공성 탄", "desc": "건물 피해 +25%"}, 2: {"lv": 8, "key": "range", "val": 0.1, "name": "장거리 투석", "desc": "사거리 +10%"}, 3: {"lv": 12, "key": "stun", "val": 0.1, "name": "충격탄", "desc": "10% 확률로 잠깐 기절"}, 4: {"lv": 16, "key": "bld", "val": 0.25, "name": "성벽 파괴", "desc": "건물 피해 +25%"}, 5: {"lv": 18, "key": "area", "val": 1, "name": "파편 탄", "desc": "1명 더 동시 공격"}, 6: {"lv": 20, "key": "burn", "val": 8, "name": "화염탄", "desc": "맞은 적 불태우기"}}, "Griffin": {1: {"lv": 4, "key": "speed", "val": 0.1, "name": "빠른 날개", "desc": "이동 속도 +10%"}, 2: {"lv": 8, "key": "crit", "val": 0.1, "name": "날카로운 발톱", "desc": "치명타 확률 +10%"}, 3: {"lv": 12, "key": "lifesteal", "val": 0.08, "name": "사냥 본능", "desc": "준 피해 8% 회복"}, 4: {"lv": 16, "key": "aspd", "val": 0.1, "name": "연속 할퀴기", "desc": "공격 속도 +10%"}, 5: {"lv": 18, "key": "area", "val": 1, "name": "회오리 발톱", "desc": "1명 더 동시 공격"}, 6: {"lv": 20, "key": "crit", "val": 0.15, "name": "하늘의 포식자", "desc": "치명타 확률 +15%"}}, "SkyKnight": {1: {"lv": 4, "key": "area", "val": 1, "name": "충격파", "desc": "1명 더 동시 공격"}, 2: {"lv": 8, "key": "stun", "val": 0.1, "name": "낙하 창", "desc": "10% 확률로 잠깐 기절"}, 3: {"lv": 12, "key": "crit", "val": 0.1, "name": "기사의 일격", "desc": "치명타 확률 +10%"}, 4: {"lv": 16, "key": "aspd", "val": 0.1, "name": "연속 강하", "desc": "공격 속도 +10%"}, 5: {"lv": 18, "key": "lifesteal", "val": 0.1, "name": "천공의 가호", "desc": "준 피해 10% 회복"}, 6: {"lv": 20, "key": "area", "val": 1, "name": "하늘의 심판", "desc": "1명 더 동시 공격"}}}
	for uid in L.pairs(SPECIAL_PERKS):
		var list = SPECIAL_PERKS[uid]
		var all = {}
		for _u_10 in L.ipairs(COMMON_PERKS):
			var p = COMMON_PERKS[_u_10]
			L.tinsert(all, p)
		for _u_11 in L.ipairs(list):
			var p_2 = list[_u_11]
			L.tinsert(all, p_2)
		var __lf16 = func(a = null, b_3 = null, _x1 = null, _x2 = null, _x3 = null):
			return (a.get("lv") < b_3.get("lv"))
		L.tsort(all, __lf16)
		UNIT_PERKS[L.k(uid)] = all
	PERKS = COMMON_PERKS
	var __it17 = HeroRoster.EXCLUSIVE
	for _u_12 in L.ipairs(__it17):
		var e_2 = __it17[_u_12]
		UNIT_PERKS[L.k(e_2.get("id"))] = UNIT_PERKS.get(L.k(e_2.get("base")))
	m_rollRarity = rollRarity
	bagSort = "rarity"
	KIND_IDX = {}
	for i2 in L.ipairs(KIND_ORDER):
		var k = KIND_ORDER[i2]
		KIND_IDX[L.k(k)] = i2
	forceRoll = null
	statIc = null
	talImgs = {}
	m_drawTalismanIcon = drawTalismanIcon
	HERO_ARROW_L = {"x": 18, "y": 252, "w": 66, "h": 104}
	HERO_ARROW_R = {"x": 184, "y": 252, "w": 66, "h": 104}
	m_petImgs = null
	PET_CARD_Y = 600
	PET_BTN1 = {"x": 286, "y": 484, "w": 196, "h": 58}
	PET_BTN2 = {"x": 494, "y": 484, "w": 200, "h": 58}
	forgeMode = "amulet"
	forgeSel = null
	forgePetSel = null
	forgePage = 1
	forgeAnim = null
	FORGE_PER_PAGE = 10
	FORGE_HIT_T = {1: 0.18, 2: 0.46, 3: 0.74}
	FORGE_REVEAL_T = 0.92
	FORGE_DUR = 1.55
	FORGE_MODE_A = {"x": 24, "y": 190, "w": 330, "h": 64}
	FORGE_MODE_P = {"x": 366, "y": 190, "w": 330, "h": 64}
	FORGE_PREV = {"x": 488, "y": 262, "w": 64, "h": 52}
	FORGE_NEXT = {"x": 636, "y": 262, "w": 64, "h": 52}
	FORGE_ENH_BTN = {"x": 40, "y": 1028, "w": 300, "h": 72}
	FORGE_FUSE_BTN = {"x": 380, "y": 1028, "w": 300, "h": 72}
	FORGE_PET_BTN = {"x": 210, "y": 1028, "w": 300, "h": 72}
	m_forgeImgs = null
	CS = 0.873
	CX = L.div((720 - (720 * 0.873)), 2)
	CY = 186

func bagCellRect(cell = null, _x1 = null, _x2 = null, _x3 = null):
	return [(16 + (cell * 139)), 842, 131, 190]

func rewardPool(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var entry = func(id = null, _x1 = null, _x2 = null, _x3 = null):
		var ud = UNIT_BY_ID.get(L.k(id))
		var spec = HeroRoster.HEROES.get("human").get("units").get(L.k(id))
		return {"id": id, "name": ((spec.get("name") if L.t(spec) else (ud.get("name") if L.t(ud) else ud)) if L.t((spec.get("name") if L.t(spec) else (ud.get("name") if L.t(ud) else ud))) else id), "role": (ud.get("role") if L.t(ud) else "유닛"), "color": (ud.get("color") if L.t(ud) else {1: 0.62, 2: 0.78, 3: 1.0})}
	var pool = {}
	var seen = {}
	var __it3 = (Account.get("ownedUnits") if L.t(Account.get("ownedUnits")) else {})
	for _u in L.ipairs(__it3):
		var uid = __it3[_u]
		if (L.t(UnitCatalog.get_(uid)) and (not L.t(seen.get(L.k(uid))))):
			seen[L.k(uid)] = true
			L.tinsert(pool, entry.call(uid))
	if (L.length(pool) < 2):
		pool = {}
		var __it4 = UnitCatalog.LIST
		for _u_2 in L.ipairs(__it4):
			var c = __it4[_u_2]
			if (c.get("race") == "human"):
				L.tinsert(pool, entry.call(c.get("id")))
	for _u_3 in L.ipairs(pool):
		var e = pool[_u_3]
		Account.get("unitProgress")[L.k(e.get("id"))] = (Account.get("unitProgress").get(L.k(e.get("id"))) if L.t(Account.get("unitProgress").get(L.k(e.get("id")))) else {"level": 1, "cards": 0})
	return pool

func isInside(px = null, py = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= rx) and (px <= (rx + rw))) and (py >= ry)) and (py <= (ry + rh)))

func setToast(msg = null, col = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	toastMsg = msg
	toastColor = (col if L.t(col) else {1: 0.85, 2: 0.97, 3: 0.92})
	toastTimer = (sec if L.t(sec) else 2.6)

func createItem(kind = null, rarityKey = null, level = null, _x1 = null, _x2 = null, _x3 = null):
	var meta = (KIND_META.get(L.k(kind)) if L.t(KIND_META.get(L.k(kind))) else KIND_META.get("t_atk"))
	var rKey = (rarityKey if L.t(RARITY.get(L.k(rarityKey))) else "common")
	var rIdx = RARITY.get(L.k(rKey)).get("order")
	nextItemUid = (nextItemUid + 1)
	return {"uid": nextItemUid, "kind": kind, "rarity": rKey, "name": meta.get("names").get(1), "level": (level if L.t(level) else 1)}

func getItemStatValue(item = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(item)):
		return 0
	var meta = KIND_META.get(L.k(item.get("kind")))
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	if (not L.t(meta)):
		return 0
	var raw = ((meta.get("baseVal") + ((item.get("level") - 1) * meta.get("perLv"))) * rar.get("mult"))
	if L.t(item.get("synth")):
		raw = (raw * SYNTH_BONUS)
	if (meta.get("statKey") == "cdReduce"):
		return L.div(L.floor_(((raw * 10) + 0.5)), 10)
	return L.floor_((raw + 0.5))

func breakChance(item = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(item)) or (item.get("level") < BREAK_FROM)):
		return 0
	return (BREAK_CHANCE.get(L.k(item.get("level"))) if L.t(BREAK_CHANCE.get(L.k(item.get("level")))) else 45)

func synthCost(item = null, _x1 = null, _x2 = null, _x3 = null):
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	return (150 * rar.get("order"))

func nextRarity(rKey = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(RARITY_ORDER):
		var k = RARITY_ORDER[i]
		if (k == rKey):
			return RARITY_ORDER.get((i + 1))
	return null

func synthMaterials(Account = null, bagIdx = null, _x1 = null, _x2 = null, _x3 = null):
	var item = Account.get("inventory").get(L.k(bagIdx))
	if (not L.t(item)):
		return {}
	var list = {}
	var __it5 = Account.get("inventory")
	for i in L.ipairs(__it5):
		var it = __it5[i]
		if (((i != bagIdx) and (it.get("kind") == item.get("kind"))) and (it.get("rarity") == item.get("rarity"))):
			L.tinsert(list, i)
	var __lf6 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (Account.get("inventory").get(L.k(a)).get("level") < Account.get("inventory").get(L.k(b)).get("level"))
	L.tsort(list, __lf6)
	var out = {}
	for i_2 in range(1, int(L.lmin(L.length(list), (SYNTH_NEED - 1))) + 1):
		out[(L.length(out) + 1)] = list.get(i_2)
	return out

func canSynth(Account = null, bagIdx = null, _x1 = null, _x2 = null, _x3 = null):
	var item = Account.get("inventory").get(L.k(bagIdx))
	if ((not L.t(item)) or (not L.t(nextRarity(item.get("rarity"))))):
		return false
	return (L.length(synthMaterials(Account, bagIdx)) >= (SYNTH_NEED - 1))

func synthSelected(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var bagIdx = selectedBagIndex
	var item = (Account.get("inventory").get(L.k(bagIdx)) if L.t(bagIdx) else bagIdx)
	if (not L.t(item)):
		return false
	var ni = fuseItem(Account, item)
	if (not L.t(ni)):
		return false
	selectedBagIndex = null
	var __it7 = Account.get("inventory")
	for i in L.ipairs(__it7):
		var it = __it7[i]
		if (it == ni):
			selectedBagIndex = i
	synthFx = {"t": LOV.timer_getTime(), "rarity": ni.get("rarity")}
	return true

func sameItem(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
	if ((a == null) or (b == null)):
		return false
	if ((a.get("uid") != null) and (b.get("uid") != null)):
		return (a.get("uid") == b.get("uid"))
	return (a == b)

func equippedSlotOf(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		if L.t(sameItem(Account.get("equipped").get(L.k(sd.get("key"))), item)):
			return sd.get("key")
	return null

func bagIndexOf(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	var __it8 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for i in L.ipairs(__it8):
		var it = __it8[i]
		if L.t(sameItem(it, item)):
			return i
	return null

func fuseMaterialsFor(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	var list = {}
	if (not L.t(item)):
		return list
	var __it9 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for i in L.ipairs(__it9):
		var it = __it9[i]
		if (((not L.t(sameItem(it, item))) and (it.get("kind") == item.get("kind"))) and (it.get("rarity") == item.get("rarity"))):
			L.tinsert(list, i)
	var __lf10 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (Account.get("inventory").get(L.k(a)).get("level") < Account.get("inventory").get(L.k(b)).get("level"))
	L.tsort(list, __lf10)
	var out = {}
	for i_2 in range(1, int(L.lmin(L.length(list), (SYNTH_NEED - 1))) + 1):
		out[(L.length(out) + 1)] = list.get(i_2)
	return out

func fuseCopies(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(item)):
		return 0
	var n = 1
	var __it11 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for _u in L.ipairs(__it11):
		var it = __it11[_u]
		if (((not L.t(sameItem(it, item))) and (it.get("kind") == item.get("kind"))) and (it.get("rarity") == item.get("rarity"))):
			n = (n + 1)
	return n

func fuseItem(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(item)):
		return null
	var nr = nextRarity(item.get("rarity"))
	if (not L.t(nr)):
		setToast("신화 부적은 더 합성할 수 없어요.", {1: 1.0, 2: 0.85, 3: 0.35}, 2.2)
		return null
	var mats = fuseMaterialsFor(Account, item)
	if (L.length(mats) < (SYNTH_NEED - 1)):
		setToast(("같은 종류 · 같은 등급 부적이 " + L.tostring(SYNTH_NEED) + "개 필요해요. (지금 " + L.tostring((L.length(mats) + 1)) + "개)"), {1: 1.0, 2: 0.6, 3: 0.45}, 2.4)
		return null
	var cost = synthCost(item)
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < cost):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(cost) + "G)"), {1: 0.94, 2: 0.41, 3: 0.4}, 2.4)
		return null
	Account["gold"] = (Account.get("gold") - cost)
	var lv = item.get("level")
	var slotKey = equippedSlotOf(Account, item)
	var idxs = {}
	if (not L.t(slotKey)):
		var bi = bagIndexOf(Account, item)
		if L.t(bi):
			idxs[(L.length(idxs) + 1)] = bi
	for _u in L.ipairs(mats):
		var mi = mats[_u]
		idxs[(L.length(idxs) + 1)] = mi
		if (Account.get("inventory").get(L.k(mi)).get("level") > lv):
			lv = Account.get("inventory").get(L.k(mi)).get("level")
	var __lf12 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (a > b)
	L.tsort(idxs, __lf12)
	for _u_2 in L.ipairs(idxs):
		var ri = idxs[_u_2]
		L.tremove(Account.get("inventory"), ri)
	var ni = createItem(item.get("kind"), nr, lv)
	ni["synth"] = true
	if L.t(slotKey):
		Account.get("equipped")[L.k(slotKey)] = ni
	else:
		L.tinsert(Account.get("inventory"), ni)
	setToast(("합성 성공! [" + L.tostring(RARITY.get(L.k(nr)).get("label")) + "] " + L.tostring(ni.get("name")) + " +" + L.tostring(lv) + " (효과 +10%)"), RARITY.get(L.k(nr)).get("color"), 2.8)
	return ni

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
		var __it13 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
		for _u_4 in L.ipairs(__it13):
			var it_3 = __it13[_u_4]
			var c_2 = conv.call(it_3)
			if L.t(c_2):
				L.tinsert(keep, c_2)
		Account["equipped"] = newEq
		Account["inventory"] = keep
		if (refund[0] > 0):
			Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + refund[0])
			migrateMsg = ("장비가 부적 3칸으로 바뀌었어요! 예전 장비는 +" + L.tostring(refund[0]) + "G로 바꿔 드렸어요.")
	if (not L.t(Account.get("talismanV20"))):
		Account["talismanV20"] = true
		var fix = func(it_4 = null, _x1 = null, _x2 = null, _x3 = null):
			if (not L.t(it_4)):
				return
			if (it_4.get("rarity") == "epic"):
				it_4["rarity"] = "unique"
			elif (it_4.get("rarity") == "legendary"):
				it_4["rarity"] = "mythic"
			var meta = KIND_META.get(L.k(it_4.get("kind")))
			if L.t(meta):
				it_4["name"] = meta.get("names").get(1)
		var __it14 = {1: "talisman1", 2: "talisman2", 3: "talisman3"}
		for _u_5 in L.ipairs(__it14):
			var k_3 = __it14[_u_5]
			fix.call(Account.get("equipped").get(L.k(k_3)))
		var __it15 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
		for _u_6 in L.ipairs(__it15):
			var it_4 = __it15[_u_6]
			fix.call(it_4)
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
	var b = {"aoePower": ((hLv - 1) * 6), "aoeRadius": ((hLv - 1) * 4), "heroSpeed": ((hLv - 1) * 4), "cdReduce": L.lmin(3.0, ((hLv - 1) * 0.25)), "armyAtkPct": ((hLv - 1) * 2), "armyHpPct": ((hLv - 1) * 2), "armyDef": 0, "critChance": 0, "critDmgPct": 0, "meleeAtkPct": 0, "meleeHpPct": 0, "rangedRangePct": 0, "archerAtkPct": 0, "mageAtkPct": 0, "airHpPct": 0, "healPct": 0, "siegeAtkPct": 0, "mineGold": 0, "startGold": 0, "bldHpPct": 0, "towerAtkPct": 0, "buildDiscount": 0, "killGold": 0, "lifestealPct": 0, "reflectPct": 0, "petBoostPct": 0, "prodSpeedPct": 0, "unitSpeedPct": 0, "workerSpeedPct": 0, "allPct": 0}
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
	b["armyAtkPct"] = (b.get("armyAtkPct") + b.get("allPct"))
	b["armyHpPct"] = (b.get("armyHpPct") + b.get("allPct"))
	Account["petBoostCache"] = b.get("petBoostPct")
	return b

func perksFor(unitType = null, _x1 = null, _x2 = null, _x3 = null):
	var l = UNIT_PERKS.get(L.k(unitType))
	if L.t(l):
		return l
	return COMMON_PERKS

func perkTotals(unitType = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	var t = {"prod": 0, "atk": 0, "hp": 0, "def": 0, "block": 0, "regen": 0, "reflect": 0, "crit": 0, "aspd": 0, "lifesteal": 0, "speed": 0, "area": 0, "stun": 0, "range": 0, "charge": 0, "air": 0, "heal": 0, "bld": 0, "burn": 0, "laststand": 0}
	var __it18 = perksFor(unitType)
	for _u in L.ipairs(__it18):
		var p = __it18[_u]
		if (lv >= p.get("lv")):
			if (p.get("key") == "charge"):
				t["charge"] = L.lmax(t.get("charge"), p.get("val"))
			else:
				t[L.k(p.get("key"))] = (t.get(L.k(p.get("key"))) + p.get("val"))
	return t

func getUnitBonuses(Account = null, unitType = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var ud = UNIT_BY_ID.get(L.k(unitType))
	var prog = (Account.get("unitProgress").get(L.k(unitType)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var lv = (prog.get("level") if L.t(prog) else 1)
	if (unitType == "King"):
		lv = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
	lv = L.lmin(MAX_UNIT_LEVEL, lv)
	var hb = getHeroBonuses(Account)
	var extraLv = (lv - 1)
	var hpPct = ((extraLv * (ud.get("hpPctPerLv") if L.t(ud) else 7)) + hb.get("armyHpPct"))
	var atkBonus = (extraLv * (ud.get("atkPerLv") if L.t(ud) else 2))
	var defBonus = ((extraLv * (ud.get("defPerLv") if L.t(ud) else 0)) + hb.get("armyDef"))
	var pt = perkTotals(unitType, lv)
	hpPct = (hpPct + pt.get("hp"))
	var gm = 1
	if (unitType != "King"):
		gm = CardGrade.statMult(CardGrade.of(Account, unitType))
	return {"level": lv, "grade": CardGrade.of(Account, unitType), "hpMult": ((1.0 + L.div(hpPct, 100)) * gm), "atkMult": (((1.0 + L.div(hb.get("armyAtkPct"), 100)) * (1 + L.div(pt.get("atk"), 100))) * gm), "atkBonus": atkBonus, "defBonus": (defBonus + pt.get("def")), "prodMult": L.div(1, (1 + L.div(pt.get("prod"), 100))), "perks": pt}

func levelStats(unitType = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	var ud = UNIT_BY_ID.get(L.k(unitType))
	lv = L.lmax(1, L.lmin(MAX_UNIT_LEVEL, lv))
	var extraLv = (lv - 1)
	var pt = perkTotals(unitType, lv)
	return {"level": lv, "hpMult": (1.0 + L.div(((extraLv * (ud.get("hpPctPerLv") if L.t(ud) else 7)) + pt.get("hp")), 100)), "atkMult": (1 + L.div(pt.get("atk"), 100)), "atkBonus": (extraLv * (ud.get("atkPerLv") if L.t(ud) else 2)), "defBonus": ((extraLv * (ud.get("defPerLv") if L.t(ud) else 0)) + pt.get("def")), "perks": pt}

func grantVictoryChest(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	Account["pendingChests"] = ((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0) + 1)

func rollRarity(stage = null, _x1 = null, _x2 = null, _x3 = null):
	var st = (stage if L.t(stage) else 1)
	var r = L.random(1, 1000)
	var myth = L.lmin(40, (12 + (st * 2)))
	var uniq = L.lmin(140, (60 + (st * 5)))
	var epic = 170
	var rare = 280
	if (r <= myth):
		return "mythic"
	elif (r <= (myth + uniq)):
		return "unique"
	elif (r <= ((myth + uniq) + epic)):
		return "epic"
	elif (r <= (((myth + uniq) + epic) + rare)):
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
	var goldReward = ((160 + (L.lmin(stage, 12) * 25)) + L.random(20, 90))
	Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + goldReward)
	var pool = {}
	pool = rewardPool(Account)
	var uIdx1 = L.random(1, L.length(pool))
	var uIdx2 = L.random(1, (L.length(pool) - 1))
	if (uIdx2 >= uIdx1):
		uIdx2 = (uIdx2 + 1)
	var ud1 = pool.get(L.k(uIdx1))
	var ud2 = pool.get(L.k(uIdx2))
	var uCnt1 = L.random(3, 6)
	var uCnt2 = L.random(3, 6)
	Account.get("unitProgress")[L.k(ud1.get("id"))] = (Account.get("unitProgress").get(L.k(ud1.get("id"))) if L.t(Account.get("unitProgress").get(L.k(ud1.get("id")))) else {"level": 1, "cards": 0})
	Account.get("unitProgress")[L.k(ud2.get("id"))] = (Account.get("unitProgress").get(L.k(ud2.get("id"))) if L.t(Account.get("unitProgress").get(L.k(ud2.get("id")))) else {"level": 1, "cards": 0})
	Account.get("unitProgress").get(L.k(ud1.get("id")))["cards"] = (Account.get("unitProgress").get(L.k(ud1.get("id"))).get("cards") + uCnt1)
	Account.get("unitProgress").get(L.k(ud2.get("id")))["cards"] = (Account.get("unitProgress").get(L.k(ud2.get("id"))).get("cards") + uCnt2)
	lastOpenedRewards = {1: {"tag": "보상 1 · 골드", "title": ("+" + L.tostring(goldReward) + "G"), "desc": "유닛 강화 재화", "color": {1: 1.0, 2: 0.84, 3: 0.33}}, 2: {"tag": "보상 2\n유닛 카드", "title": (L.tostring(ud1.get("name")) + " +" + L.tostring(uCnt1) + "장"), "desc": (L.tostring(ud1.get("role")) + " 레벨업 카드"), "color": ud1.get("color"), "unitId": ud1.get("id")}, 3: {"tag": "보상 3\n유닛 카드", "title": (L.tostring(ud2.get("name")) + " +" + L.tostring(uCnt2) + "장"), "desc": (L.tostring(ud2.get("role")) + " 레벨업 카드"), "color": ud2.get("color"), "unitId": ud2.get("id")}}
	chestAnimTimer = 0.65
	if L.t(Account.get("stats")):
		Account.get("stats")["chestsOpened"] = ((Account.get("stats").get("chestsOpened") if L.t(Account.get("stats").get("chestsOpened")) else 0) + 1)
		Account["dailyStats"] = (Account.get("dailyStats") if L.t(Account.get("dailyStats")) else {})
		Account.get("dailyStats")["chestsOpened"] = ((Account.get("dailyStats").get("chestsOpened") if L.t(Account.get("dailyStats").get("chestsOpened")) else 0) + 1)
	setToast("승리 보상 상자 개봉! 3가지 보상을 모두 획득했습니다.", {1: 1.0, 2: 0.92, 3: 0.42}, 3.2)
	return lastOpenedRewards

func openScreen(tabName = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(Account):
		init_(Account)
	open = true
	activeTab = "chest"
	forgeAnim = null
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
	updateForgeAnim(dt)

func getFilteredBag(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var out = {}
	var __it19 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for idx in L.ipairs(__it19):
		var item = __it19[idx]
		var meta = KIND_META.get(L.k(item.get("kind")))
		if L.t(meta):
			L.tinsert(out, {"bagIdx": idx, "item": item})
	var __lf20 = func(a = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		var ra = (RARITY.get(L.k(a.get("item").get("rarity"))) if L.t(RARITY.get(L.k(a.get("item").get("rarity")))) else RARITY.get("common")).get("order")
		var rb = (RARITY.get(L.k(b.get("item").get("rarity"))) if L.t(RARITY.get(L.k(b.get("item").get("rarity")))) else RARITY.get("common")).get("order")
		var ka = (KIND_IDX.get(L.k(a.get("item").get("kind"))) if L.t(KIND_IDX.get(L.k(a.get("item").get("kind")))) else 99)
		var kb = (KIND_IDX.get(L.k(b.get("item").get("kind"))) if L.t(KIND_IDX.get(L.k(b.get("item").get("kind")))) else 99)
		if (bagSort == "kind"):
			if (ka != kb):
				return (ka < kb)
			if (ra != rb):
				return (ra > rb)
		else:
			if (ra != rb):
				return (ra > rb)
			if (ka != kb):
				return (ka < kb)
		if (a.get("item").get("level") != b.get("item").get("level")):
			return (a.get("item").get("level") > b.get("item").get("level"))
		return (a.get("bagIdx") < b.get("bagIdx"))
	L.tsort(out, __lf20)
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

func enhanceItem(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(item)):
		return null
	if (item.get("level") >= MAX_ITEM_LEVEL):
		setToast(("이미 최대 강화 단계(+" + L.tostring(MAX_ITEM_LEVEL) + ")에 도달한 부적입니다."), {1: 1.0, 2: 0.85, 3: 0.35}, 2.4)
		return null
	var cost = getItemUpgradeCost(item)
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < cost):
		setToast(("골드가 부족합니다! (필요: " + L.tostring(cost) + "G)"), {1: 1.0, 2: 0.45, 3: 0.45}, 2.4)
		return null
	Account["gold"] = (Account.get("gold") - cost)
	var bc = breakChance(item)
	var broke = false
	if (bc > 0):
		if (forceRoll == "fail"):
			broke = true
		elif (forceRoll == "success"):
			broke = false
		else:
			broke = (L.random(1, 100) <= bc)
	if L.t(broke):
		item["level"] = L.lmax(1, (item.get("level") - 1))
		setToast(("[" + L.tostring(item.get("name")) + "] 강화 실패! 부적이 깨져 +" + L.tostring(item.get("level")) + "(으)로 내려갔어요. (-" + L.tostring(cost) + "G)"), {1: 1.0, 2: 0.45, 3: 0.4}, 2.8)
		return "fail"
	item["level"] = (item.get("level") + 1)
	if L.t(Account.get("stats")):
		Account.get("stats")["equipUpgrades"] = ((Account.get("stats").get("equipUpgrades") if L.t(Account.get("stats").get("equipUpgrades")) else 0) + 1)
		Account["dailyStats"] = (Account.get("dailyStats") if L.t(Account.get("dailyStats")) else {})
		Account.get("dailyStats")["equipUpgrades"] = ((Account.get("dailyStats").get("equipUpgrades") if L.t(Account.get("dailyStats").get("equipUpgrades")) else 0) + 1)
	setToast(("[" + L.tostring(item.get("name")) + "] +" + L.tostring(item.get("level")) + " 강화 성공! (-" + L.tostring(cost) + "G)"), {1: 1.0, 2: 0.9, 3: 0.35}, 2.5)
	return "ok"

func upgradeSelectedItem(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var item = null
	if L.t(selectedSlotKey):
		item = Account.get("equipped").get(L.k(selectedSlotKey))
	elif L.t(selectedBagIndex):
		item = Account.get("inventory").get(L.k(selectedBagIndex))
	if (not L.t(item)):
		return false
	var r = enhanceItem(Account, item)
	if (r == "fail"):
		breakFx = {"t": LOV.timer_getTime()}
	return (r == "ok")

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
	if (prog.get("level") >= MAX_UNIT_LEVEL):
		setToast((L.tostring(ud.get("name")) + " 이미 최대 레벨(Lv." + L.tostring(MAX_UNIT_LEVEL) + ")입니다!"), {1: 1.0, 2: 0.85, 3: 0.35}, 2.4)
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
	var newPerk = null
	var __it21 = perksFor(unitId)
	for _u in L.ipairs(__it21):
		var pk = __it21[_u]
		if (pk.get("lv") == prog.get("level")):
			newPerk = pk
	if L.t(newPerk):
		setToast((L.tostring(ud.get("name")) + " Lv." + L.tostring(prog.get("level")) + "! 새 스킬 [" + L.tostring(newPerk.get("name")) + "] " + L.tostring(newPerk.get("desc"))), ud.get("color"), 3.0)
	else:
		setToast((L.tostring(ud.get("name")) + " Lv." + L.tostring(prog.get("level")) + " 강화 성공! 전장 능력치가 영구 상승합니다."), ud.get("color"), 2.8)
	return true

func statIcons(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(statIc)):
		statIc = {}
		var __it22 = {1: "atk", 2: "hp", 3: "def", 4: "time"}
		for _u in L.ipairs(__it22):
			var n = __it22[_u]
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
	LG.setColor(0.11, 0.11, 0.19, 0.78)
	LG.rectangle("fill", x, y, w, 30, 8)
	var tx = (x + 8)
	var icons = statIcons()
	if (L.t(ic) and L.t(icons.get(L.k(ic)))):
		LG.setColor(1, 1, 1)
		LG.draw(icons.get(L.k(ic)), (x + 3), (y + 1), 0, L.div(28, icons.get(L.k(ic)).getWidth()), L.div(28, icons.get(L.k(ic)).getHeight()))
		tx = (x + 34)
	var fh = LG.getFont().getHeight()
	var ty = ((y + 15) - L.div((fh * 0.92), 2))
	LobbyUI.text(label, tx, ty, (w - (tx - x)), "left", 0.92, (col if L.t(col) else {1: 0.99, 2: 0.91, 3: 0.62}))
	var vtxt = L.tostring(value)
	var f = LG.getFont()
	var bw = 0
	if ((bonus != null) and (bonus != "")):
		bw = ((f.getWidth(bonus) * 0.85) + 6)
	LobbyUI.text(vtxt, x, ty, ((w - 8) - bw), "right", 0.92, {1: 1, 2: 1, 3: 1})
	if (bw > 0):
		LobbyUI.text(bonus, x, (ty + 1), (w - 6), "right", 0.85, {1: 0.45, 2: 1, 3: 0.5})

func sectionHead(txt = null, x = null, y = null, w = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.99, 0.82, 0.35, 0.9)
	LG.rectangle("fill", x, (y + 13), 6, 6, 2)
	LobbyUI.text(txt, (x + 12), (y + 2), w, "left", 1.0, {1: 1, 2: 0.86, 3: 0.45})

func talImg(kind = null, _x1 = null, _x2 = null, _x3 = null):
	var im = talImgs.get(L.k(kind))
	if (im == null):
		im = false
		var path = ("art/talismans/" + L.tostring(kind) + ".png")
		if L.t(LOV.filesystem_getInfo(path)):
			var __m = L.pcall(Callable(LG, "newImage"), [path])
			var ok = __m[0] if __m.size() > 0 else null
			var i2 = __m[1] if __m.size() > 1 else null
			if L.t(ok):
				i2.setFilter("linear", "linear")
				im = i2
		talImgs[L.k(kind)] = im
	if L.t(im):
		return im
	return null

func drawTalismanIcon(item = null, cx = null, cy = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var meta = KIND_META.get(L.k(item.get("kind")))
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	var t = LOV.timer_getTime()
	var col = rar.get("color")
	if (item.get("rarity") == "mythic"):
		var h = L.mod((t * 0.6), 1)
		col = {1: (0.6 + (0.4 * sin((h * 6.28)))), 2: (0.6 + (0.4 * sin(((h * 6.28) + 2.1)))), 3: (0.6 + (0.4 * sin(((h * 6.28) + 4.2))))}
		LG.setColor(0.98, 0.7, 0.22, (0.25 + (0.15 * sin((t * 4)))))
		LG.circle("fill", cx, cy, (r * 1.25))
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", ((cx - r) + 2), ((cy - r) + 3), (r * 2), (r * 2), (r * 0.35))
	LG.setColor(rar.get("bg").get(1), rar.get("bg").get(2), rar.get("bg").get(3))
	LG.rectangle("fill", (cx - r), (cy - r), (r * 2), (r * 2), (r * 0.35))
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.setLineWidth(L.lmax(2, (r * 0.12)))
	LG.rectangle("line", (cx - r), (cy - r), (r * 2), (r * 2), (r * 0.35))
	LG.setLineWidth(1)
	var im = talImg(item.get("kind"))
	if L.t(im):
		LG.setColor(1, 1, 1)
		var sc = L.div(((r * 2) - 6), im.getWidth())
		LG.draw(im, cx, cy, 0, sc, sc, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
	else:
		var c = (meta.get("col") if L.t(meta) else {1: 1, 2: 1, 3: 1})
		LG.setColor(c.get(1), c.get(2), c.get(3))
		LG.circle("fill", cx, cy, (r - 6))
		var fh = LG.getFont().getHeight()
		var sc_2 = L.div(r, 22)
		LobbyUI.text((meta.get("mark") if L.t(meta) else "?"), (cx - r), (cy - L.div((fh * sc_2), 2)), (r * 2), "center", sc_2, {1: 0.2, 2: 0.1, 3: 0.05})

func heroStatBlock(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var hb = getHeroBonuses(Account)
	var pb = MetaSys.getPetBonuses(Account)
	var spec = HeroRoster.getSelectedHero(Account).get("units").get("King")
	var ub = getUnitBonuses(Account, "King")
	var hp = L.floor_(((spec.get("hp") * ub.get("hpMult")) + 0.5))
	var atk = L.floor_((((spec.get("atk") + ub.get("atkBonus")) * ub.get("atkMult")) + 0.5))
	var def = (spec.get("def") + ub.get("defBonus"))
	return {"hp": hp, "hpB": (hp - spec.get("hp")), "atk": atk, "atkB": (atk - spec.get("atk")), "def": def, "defB": (def - spec.get("def")), "range": spec.get("range"), "speed": spec.get("speed"), "aspd": spec.get("atkSpeed"), "armyAtk": (hb.get("armyAtkPct") + pb.get("armyAtkPct")), "armyHp": (hb.get("armyHpPct") + pb.get("armyHpPct")), "armyDef": (hb.get("armyDef") + pb.get("armyDef")), "aoe": ((35 + hb.get("aoePower")) + pb.get("aoePower")), "aoeB": (hb.get("aoePower") + pb.get("aoePower")), "rad": (120 + hb.get("aoeRadius")), "radB": hb.get("aoeRadius"), "cd": L.lmax(9.0, ((15.0 - hb.get("cdReduce")) - pb.get("cdReduce"))), "cdB": (hb.get("cdReduce") + pb.get("cdReduce")), "crit": (hb.get("critChance") if L.t(hb.get("critChance")) else 0)}

func ownedHeroList(Account = null, _x1 = null, _x2 = null, _x3 = null):
	HeroRoster.initAccount(Account)
	var out = {}
	var __it23 = HeroRoster.ORDER
	for _u in L.ipairs(__it23):
		var hid = __it23[_u]
		if (Account.get("ownedHeroes").get(L.k(hid)) == true):
			out[(L.length(out) + 1)] = hid
	return out

func cycleHero(Account = null, dir = null, _x1 = null, _x2 = null, _x3 = null):
	var list = ownedHeroList(Account)
	if (L.length(list) < 2):
		return false
	var cur = 1
	for i in L.ipairs(list):
		var hid = list[i]
		if (hid == Account.get("selectedHeroId")):
			cur = i
	var ni = (L.mod((((cur - 1) + dir) + L.length(list)), L.length(list)) + 1)
	var hid_2 = list.get(L.k(ni))
	HeroRoster.selectHero(Account, hid_2)
	var h = HeroRoster.getHero(hid_2)
	setToast(("출전 영웅: [" + L.tostring(h.get("name")) + "] (" + L.tostring(ni) + " / " + L.tostring(L.length(list)) + ")"), h.get("color"), 2.2)
	return true

func drawHeroGearTab(Account = null, UI = null, Assets = null, _x1 = null, _x2 = null, _x3 = null):
	var S = heroStatBlock(Account)
	LobbyUI.panel(12, 190, 696, 470)
	var t = LOV.timer_getTime()
	var curH = HeroRoster.getSelectedHero(Account)
	var heroList = ownedHeroList(Account)
	if (L.length(heroList) >= 2):
		LG.setColor(1.0, 0.84, 0.37, (0.14 + (0.05 * sin((t * 2)))))
		LG.circle("fill", 134, 296, 92)
		LobbyUI.drawHeroFace(Account, curH.get("id"), Account.get("playerColor"), 62, 222, 144, null, 1.0)
		var AL = HERO_ARROW_L
		var AR = HERO_ARROW_R
		LobbyUI.button(AL.get("x"), AL.get("y"), AL.get("w"), AL.get("h"), "◀", "blue", true, 1.5)
		LobbyUI.button(AR.get("x"), AR.get("y"), AR.get("w"), AR.get("h"), "▶", "blue", true, 1.5)
		var idx = 1
		for i in L.ipairs(heroList):
			var hid = heroList[i]
			if (hid == curH.get("id")):
				idx = i
		LG.setColor(0.09, 0.09, 0.18, 0.85)
		LG.rectangle("fill", 94, 372, 80, 32, 12)
		LG.setColor(0.99, 0.82, 0.35, 0.9)
		LG.setLineWidth(2)
		LG.rectangle("line", 94, 372, 80, 32, 12)
		LG.setLineWidth(1)
		var fh0 = LG.getFont().getHeight()
		LobbyUI.text((L.tostring(idx) + " / " + L.tostring(L.length(heroList))), 94, (388 - L.div((fh0 * 0.9), 2)), 80, "center", 0.9, {1: 1, 2: 0.95, 3: 0.7})
	else:
		LG.setColor(1.0, 0.84, 0.37, (0.14 + (0.05 * sin((t * 2)))))
		LG.circle("fill", 134, 318, 112)
		LobbyUI.drawHeroFace(Account, curH.get("id"), Account.get("playerColor"), 38, 214, 192, null, 1.0)
	var hnS = L.lmin(1.15, L.div(206, L.lmax(1, LG.getFont().getWidth(curH.get("name")))))
	LobbyUI.text(curH.get("name"), 30, (414 + ((1.15 - hnS) * 14)), 208, "center", hnS, {1: ((curH.get("color").get(1) * 0.4) + 0.6), 2: ((curH.get("color").get(2) * 0.4) + 0.6), 3: ((curH.get("color").get(3) * 0.4) + 0.6)})
	LobbyUI.text(("Lv." + L.tostring((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)) + " · " + L.tostring((curH.get("title") if L.t(curH.get("title")) else ""))), 30, 454, 208, "center", 0.9, {1: 1, 2: 0.95, 3: 0.7})
	var __m = getHeroLevelUpCost(Account)
	var reqCards = __m[0] if __m.size() > 0 else null
	var reqGold = __m[1] if __m.size() > 1 else null
	var canHeroUp = (((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0) >= reqCards) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= reqGold))
	LobbyUI.icon("card", 34, 488, 34)
	LobbyUI.bar(72, 494, 164, 24, L.div((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0), L.lmax(1, reqCards)), ({1: 0.35, 2: 0.95, 3: 0.4} if L.t(canHeroUp) else {1: 0.3, 2: 0.7, 3: 1.0}))
	var fh = LG.getFont().getHeight()
	LobbyUI.text((L.tostring((Account.get("heroCards") if L.t(Account.get("heroCards")) else 0)) + " / " + L.tostring(reqCards)), 72, (506 - L.div((fh * 0.85), 2)), 164, "center", 0.85)
	LobbyUI.button(32, 532, 206, 62, ("레벨업  " + L.tostring(reqGold) + "G"), "green", canHeroUp, 1.05)
	if (L.length(heroList) >= 2):
		LobbyUI.text("◀ ▶ 로 출전 영웅 바꾸기", 24, 598, 220, "center", 0.85, {1: 0.85, 2: 0.8, 3: 0.7})
	else:
		LobbyUI.text("영웅 바꾸기: 상점 → 영웅", 24, 598, 220, "center", 0.85, {1: 0.85, 2: 0.8, 3: 0.7})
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
	statCell(x1, 418, cw, "오라 (주변)", (HeroRoster.getSelectedHero(Account).get("auraShort") if L.t(HeroRoster.getSelectedHero(Account).get("auraShort")) else "공격+5%"), "", null, {1: 1, 2: 0.8, 3: 0.5})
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
			LG.setColor(1.0, 0.91, 0.43, (0.6 + (0.3 * sin((t * 5)))))
			LG.setLineWidth(3)
			LG.rectangle("line", (sd.get("x") + 2), (sd.get("y") + 2), (sd.get("w") - 4), (sd.get("h") - 4), 14)
			LG.setLineWidth(1)
		if L.t(item):
			var meta = KIND_META.get(L.k(item.get("kind")))
			var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
			drawTalismanIcon(item, (sd.get("x") + 50), (sd.get("y") + L.div(sd.get("h"), 2)), 30)
			LobbyUI.text(meta.get("statLabel"), (sd.get("x") + 88), (sd.get("y") + 14), (sd.get("w") - 96), "left", 0.85, rar.get("color"))
			LobbyUI.text(("+" + L.tostring(fmtNum(getItemStatValue(item))) + L.tostring(meta.get("unit"))), (sd.get("x") + 88), (sd.get("y") + 42), (sd.get("w") - 96), "left", 1.0, {1: 0.45, 2: 1, 3: 0.5})
			LobbyUI.text(("+" + L.tostring(item.get("level")) + " · " + L.tostring(rar.get("label"))), (sd.get("x") + 88), (sd.get("y") + 72), (sd.get("w") - 96), "left", 0.85, {1: 0.9, 2: 0.9, 3: 0.95})
		else:
			LG.setColor(1, 1, 1, 0.12)
			LG.circle("line", (sd.get("x") + 50), (sd.get("y") + L.div(sd.get("h"), 2)), 30)
			LobbyUI.text(sd.get("short"), (sd.get("x") + 88), (sd.get("y") + 30), (sd.get("w") - 96), "left", 1.0, {1: 0.85, 2: 0.85, 3: 0.95})
			LobbyUI.text("비어 있음", (sd.get("x") + 88), (sd.get("y") + 62), (sd.get("w") - 96), "left", 0.85, {1: 0.6, 2: 0.6, 3: 0.7})
	var filtered = getFilteredBag(Account)
	var perPage = BAG_PER_PAGE
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(filtered), perPage)))
	bagPage = L.lmax(1, L.lmin(maxPage, bagPage))
	LobbyUI.text(("부적 가방 (" + L.tostring(L.length(filtered)) + ")"), 24, 800, 220, "left", 1.0, {1: 1.0, 2: 0.87, 3: 0.41})
	LobbyUI.button(236, 794, 132, 38, "등급 순", ("gold" if (bagSort == "rarity") else "gray"), true, 0.82)
	LobbyUI.button(376, 794, 132, 38, "종류 순", ("gold" if (bagSort == "kind") else "gray"), true, 0.82)
	LobbyUI.button(520, 794, 52, 38, "◀", "blue", (bagPage > 1), 0.9)
	LobbyUI.text((L.tostring(bagPage) + "/" + L.tostring(maxPage)), 574, 803, 76, "center", 0.95)
	LobbyUI.button(652, 794, 52, 38, "▶", "blue", (bagPage < maxPage), 0.9)
	var startIdx = (((bagPage - 1) * perPage) + 1)
	for cell in range(0, int((perPage - 1)) + 1):
		var __m_2 = bagCellRect(cell)
		var cx = __m_2[0] if __m_2.size() > 0 else null
		var cy = __m_2[1] if __m_2.size() > 1 else null
		var cw_2 = __m_2[2] if __m_2.size() > 2 else null
		var ch = __m_2[3] if __m_2.size() > 3 else null
		var entry = filtered.get(L.k((startIdx + cell)))
		LG.setColor(0.11, 0.11, 0.19, 0.85)
		LG.rectangle("fill", cx, cy, cw_2, ch, 14)
		if L.t(entry):
			var item_2 = entry.get("item")
			var rar_2 = (RARITY.get(L.k(item_2.get("rarity"))) if L.t(RARITY.get(L.k(item_2.get("rarity")))) else RARITY.get("common"))
			var sel_2 = (selectedBagIndex == entry.get("bagIdx"))
			LG.setColor(rar_2.get("color").get(1), rar_2.get("color").get(2), rar_2.get("color").get(3), (1 if L.t(sel_2) else 0.7))
			LG.setLineWidth((4 if L.t(sel_2) else 2))
			LG.rectangle("line", cx, cy, cw_2, ch, 14)
			LG.setLineWidth(1)
			var icx = (cx + L.div(cw_2, 2))
			var icy = (cy + 52)
			drawTalismanIcon(item_2, icx, icy, 40)
			if L.t(item_2.get("synth")):
				LG.setColor(0.98, 0.81, 0.32)
				LG.circle("fill", (cx + 16), (cy + 16), 9)
				LG.setColor(0.4, 0.23, 0.11)
				LG.circle("line", (cx + 16), (cy + 16), 9)
			LG.setColor(0, 0, 0, 0.75)
			LG.rectangle("fill", (icx + 14), (icy + 24), 46, 26, 8)
			LobbyUI.text(("+" + L.tostring(item_2.get("level"))), (icx + 14), (icy + 26), 46, "center", 0.9, {1: 1, 2: 0.95, 3: 0.6})
			var meta_2 = KIND_META.get(L.k(item_2.get("kind")))
			LobbyUI.text(rar_2.get("label"), cx, (cy + 98), cw_2, "center", 0.92, rar_2.get("color"))
			LobbyUI.text(("+" + L.tostring(fmtNum(getItemStatValue(item_2))) + L.tostring(meta_2.get("unit"))), cx, (cy + 124), cw_2, "center", 0.95, {1: 0.45, 2: 1, 3: 0.5})
			LobbyUI.text(meta_2.get("statLabel"), (cx + 4), (cy + 150), (cw_2 - 8), "center", 0.8, {1: 0.88, 2: 0.88, 3: 0.94})
		else:
			LG.setColor(1, 1, 1, 0.08)
			LG.rectangle("line", cx, cy, cw_2, ch, 14)
	var selItem = null
	var isEquippedSel = false
	if L.t(selectedSlotKey):
		selItem = Account.get("equipped").get(L.k(selectedSlotKey))
		isEquippedSel = (selItem != null)
	elif L.t(selectedBagIndex):
		selItem = Account.get("inventory").get(L.k(selectedBagIndex))
	LG.setColor(0.11, 0.11, 0.19, 0.9)
	LG.rectangle("fill", 12, 1040, 696, 82, 14)
	if L.t(selItem):
		var rar_3 = (RARITY.get(L.k(selItem.get("rarity"))) if L.t(RARITY.get(L.k(selItem.get("rarity")))) else RARITY.get("common"))
		var meta_3 = KIND_META.get(L.k(selItem.get("kind")))
		var cur = getItemStatValue(selItem)
		var nxt = getItemStatValue({"kind": selItem.get("kind"), "rarity": selItem.get("rarity"), "level": (selItem.get("level") + 1), "synth": selItem.get("synth")})
		var nmTxt = ("[" + L.tostring(rar_3.get("label")) + "] " + L.tostring(selItem.get("name")) + " +" + L.tostring(selItem.get("level")) + L.tostring((" (합성)" if L.t(selItem.get("synth")) else "")))
		var nmS = L.lmax(0.66, L.lmin(0.95, L.div(292, L.lmax(1, LG.getFont().getWidth(nmTxt)))))
		LG.setColor(0, 0, 0, 0.6)
		LG.lprint(nmTxt, 27, (1051 + ((0.95 - nmS) * 14)), 0, nmS, nmS)
		LG.setColor(rar_3.get("color").get(1), rar_3.get("color").get(2), rar_3.get("color").get(3))
		LG.lprint(nmTxt, 26, (1050 + ((0.95 - nmS) * 14)), 0, nmS, nmS)
		var eff = (L.tostring(meta_3.get("statLabel")) + " +" + L.tostring(fmtNum(cur)) + L.tostring(meta_3.get("unit")))
		LobbyUI.text(eff, 26, 1082, 300, "left", 0.85, {1: 0.45, 2: 1, 3: 0.5})
		LobbyUI.button(324, 1044, 86, 46, ("해제" if L.t(isEquippedSel) else "장착"), ("gray" if L.t(isEquippedSel) else "blue"), true, 0.9)
		LobbyUI.button(416, 1044, (286 if L.t(isEquippedSel) else 208), 46, "대장간 (강화·합성)", "gold", true, 0.8)
		if (not L.t(isEquippedSel)):
			LobbyUI.button(630, 1044, 72, 46, "판매", "red", true, 0.85)
		LobbyUI.text("강화 · 합성은 대장간 탭에서", 324, 1094, 378, "center", 0.78, {1: 0.85, 2: 0.8, 3: 0.7})
	else:
		LobbyUI.text("부적을 누르면 장착 · 판매 · 강화와 합성은 [대장간] 탭", 20, 1068, 680, "center", 0.88, {1: 0.85, 2: 0.85, 3: 0.95})
	var now = LOV.timer_getTime()
	if (L.t(synthFx) and ((now - synthFx.get("t")) < 0.9)):
		var a2 = (1 - L.div((now - synthFx.get("t")), 0.9))
		var rc = RARITY.get(L.k(synthFx.get("rarity"))).get("color")
		LG.setColor(rc.get(1), rc.get(2), rc.get(3), (0.45 * a2))
		LG.rectangle("fill", 12, 1040, 696, 82, 14)
		LG.setColor(1.0, 0.98, 0.7, a2)
		LG.setLineWidth(4)
		LG.rectangle("line", (12 - (6 * (1 - a2))), (1040 - (6 * (1 - a2))), (696 + (12 * (1 - a2))), (82 + (12 * (1 - a2))), 14)
		LG.setLineWidth(1)
	if (L.t(breakFx) and ((now - breakFx.get("t")) < 0.8)):
		var a2_2 = (1 - L.div((now - breakFx.get("t")), 0.8))
		LG.setColor(0.91, 0.29, 0.23, (0.45 * a2_2))
		LG.rectangle("fill", 12, 1040, 696, 82, 14)
		LG.setColor(1, 1, 1, a2_2)
		LG.setLineWidth(3)
		LG.line(300, 1044, 330, 1075, 312, 1088, 345, 1118)
		LG.setLineWidth(1)

func heroTabClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(isInside(x, y, 32, 532, 206, 62)):
		levelUpHero(Account)
		return
	if (L.length(ownedHeroList(Account)) >= 2):
		var AL = HERO_ARROW_L
		var AR = HERO_ARROW_R
		if L.t(isInside(x, y, AL.get("x"), AL.get("y"), AL.get("w"), AL.get("h"))):
			cycleHero(Account, (-1))
			return
		if L.t(isInside(x, y, AR.get("x"), AR.get("y"), AR.get("w"), AR.get("h"))):
			cycleHero(Account, 1)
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
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(filtered), BAG_PER_PAGE)))
	if L.t(isInside(x, y, 236, 794, 132, 38)):
		bagSort = "rarity"
		selectedBagIndex = null
		return
	if L.t(isInside(x, y, 376, 794, 132, 38)):
		bagSort = "kind"
		selectedBagIndex = null
		return
	if L.t(isInside(x, y, 520, 794, 52, 38)):
		if (bagPage > 1):
			bagPage = (bagPage - 1)
		return
	if L.t(isInside(x, y, 652, 794, 52, 38)):
		if (bagPage < maxPage):
			bagPage = (bagPage + 1)
		return
	var startIdx = (((bagPage - 1) * BAG_PER_PAGE) + 1)
	for cell in range(0, int((BAG_PER_PAGE - 1)) + 1):
		var __m = bagCellRect(cell)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		if L.t(isInside(x, y, cx, cy, cw, ch)):
			var entry = filtered.get(L.k((startIdx + cell)))
			if L.t(entry):
				selectedBagIndex = entry.get("bagIdx")
				selectedSlotKey = null
			return
	var hasSlotItem = ((Account.get("equipped").get(L.k(selectedSlotKey)) != null) if L.t(selectedSlotKey) else selectedSlotKey)
	var hasBagItem = ((Account.get("inventory").get(L.k(selectedBagIndex)) != null) if L.t(selectedBagIndex) else selectedBagIndex)
	if (L.t(hasSlotItem) or L.t(hasBagItem)):
		if L.t(isInside(x, y, 324, 1044, 86, 46)):
			if L.t(hasSlotItem):
				unequipSlot(Account, selectedSlotKey)
			else:
				equipFromBag(Account, selectedBagIndex)
			targetSlotKey = null
		elif L.t(isInside(x, y, 416, 1044, (286 if L.t(hasSlotItem) else 208), 46)):
			var it = null
			if L.t(hasSlotItem):
				it = Account.get("equipped").get(L.k(selectedSlotKey))
			else:
				it = Account.get("inventory").get(L.k(selectedBagIndex))
			openForge(Account, it)
		elif (L.t(hasBagItem) and L.t(isInside(x, y, 630, 1044, 72, 46))):
			sellSelectedBagItem(Account)

func petImgs(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(m_petImgs)):
		m_petImgs = {"il": {}, "th": {}}
		var __it24 = MetaSys.PET_DEFS
		for _u in L.ipairs(__it24):
			var pd = __it24[_u]
			var __it25 = {1: "il", 2: "th"}
			for _u_2 in L.ipairs(__it25):
				var k = __it25[_u_2]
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
	return [(12 + ((i - 1) * 117)), PET_CARD_Y, 111, 182]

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
			LG.setColor(0.45, 0.46, 0.53)
		var bob = (sin((t * 2)) * 3)
		LG.draw(il, 150, (386 + bob), 0, sc, sc, L.div(il.getWidth(), 2), L.div(il.getHeight(), 2))
		LG.setColor(0.99, 0.82, 0.35)
		LG.setLineWidth(4)
		LG.rectangle("line", (150 - L.div((il.getWidth() * sc), 2)), ((386 + bob) - 150), (il.getWidth() * sc), 300, 10)
		LG.setLineWidth(1)
	LobbyUI.text((L.tostring(pd.get("name")) + "  \"" + L.tostring(pd.get("nick")) + "\""), 286, 206, 410, "left", 1.3, {1: 1, 2: 0.95, 3: 0.75})
	LobbyUI.text(pd.get("role"), 286, 248, 410, "left", 0.95, pd.get("color"))
	for k in range(1, int(MetaSys.PET_MAX) + 1):
		var px = (286 + ((k - 1) * 40))
		var on = (k <= lv)
		LG.setColor(0.1, 0.09, 0.17)
		LG.rectangle("fill", px, 282, 34, 22, 6)
		if L.t(on):
			if (k == MetaSys.PET_MAX):
				LG.setColor(0.9, 0.57, 0.23)
			else:
				LG.setColor(pd.get("color").get(1), pd.get("color").get(2), pd.get("color").get(3))
			LG.rectangle("fill", (px + 2), 284, 30, 18, 5)
	LobbyUI.text(((L.tostring(lv) + " / " + L.tostring(MetaSys.PET_MAX) + " 단계") if L.t(owned) else "아직 없는 펫"), 286, 310, 400, "left", 0.95, {1: 0.9, 2: 0.9, 3: 0.95})
	if L.t(owned):
		var stv = MetaSys.petStar(prog)
		LobbyUI.text(("★" + L.tostring(stv) + " (+" + L.tostring(MetaSys.petStarBonusPct(prog)) + "%)"), 286, 312, 386, "right", 0.85, {1: 1, 2: 0.82, 3: 0.3})
	var showLv = L.lmax(1, lv)
	var cur = MetaSys.petEffectLines(pid, showLv)
	for k_2 in range(1, int(2) + 1):
		LG.setColor(0.11, 0.11, 0.19, 0.8)
		LG.rectangle("fill", 286, (340 + ((k_2 - 1) * 38)), 408, 32, 8)
		LobbyUI.text(cur.get(k_2), 296, ((356 + ((k_2 - 1) * 38)) - L.div((fh * 0.88), 2)), 260, "left", 0.88, {1: 1, 2: 1, 3: 1})
		if (L.t(owned) and (lv < MetaSys.PET_MAX)):
			var nv = MetaSys.petEffectNext(pid, (lv + 1))
			LobbyUI.text(("다음 " + L.tostring(nv.get(k_2))), 296, ((356 + ((k_2 - 1) * 38)) - L.div((fh * 0.82), 2)), 392, "right", 0.82, {1: 0.45, 2: 1, 3: 0.5})
	var ready10 = ((lv >= MetaSys.PET_MAX) if L.t(owned) else owned)
	LG.setColor((0.35 if L.t(ready10) else 0.2), (0.18 if L.t(ready10) else 0.12), (0.06 if L.t(ready10) else 0.18), 0.9)
	LG.rectangle("fill", 286, 420, 408, 56, 10)
	LG.setColor(0.94, 0.64, 0.18, ((0.6 + (0.4 * sin((t * 4)))) if L.t(ready10) else 0.5))
	LG.setLineWidth(2)
	LG.rectangle("line", 286, 420, 408, 56, 10)
	LG.setLineWidth(1)
	var lvTxt = (L.tostring(("★ 전투 참여 중: " if L.t(ready10) else "10단계 전투 참여: ")) + L.tostring(pd.get("lv10")))
	var __m = LG.getFont().getWrap(lvTxt, L.div(392, 0.85))
	var _u = __m[0] if __m.size() > 0 else null
	var wl = __m[1] if __m.size() > 1 else null
	var nl = L.lmax(1, L.length(wl))
	LobbyUI.text(lvTxt, 296, (448 - L.div(((fh * 0.85) * nl), 2)), 392, "left", 0.82, ({1: 1, 2: 0.85, 3: 0.4} if L.t(ready10) else {1: 0.8, 2: 0.75, 3: 0.85}))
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
			var __m_2 = MetaSys.getPetUpgradeCost(prog)
			var rf = __m_2[0] if __m_2.size() > 0 else null
			var rg = __m_2[1] if __m_2.size() > 1 else null
			var can = (((Account.get("petFood") if L.t(Account.get("petFood")) else 0) >= rf) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= rg))
			LobbyUI.button(PET_BTN2.get("x"), PET_BTN2.get("y"), PET_BTN2.get("w"), PET_BTN2.get("h"), ("먹이 " + L.tostring(rf) + "개 · " + L.tostring(rg) + "G"), "gold", can, 0.88)
	else:
		LobbyUI.button(PET_BTN1.get("x"), PET_BTN1.get("y"), ((PET_BTN1.get("w") + PET_BTN2.get("w")) + 12), PET_BTN1.get("h"), "상점의 펫 알에서 얻을 수 있어요", "gray", false, 0.9)
	LobbyUI.text(("펫 먹이 " + L.tostring((Account.get("petFood") if L.t(Account.get("petFood")) else 0)) + "개"), 286, 252, 408, "right", 0.85, {1: 1, 2: 0.85, 3: 0.5})
	var __it26 = MetaSys.PET_DEFS
	for i in L.ipairs(__it26):
		var p = __it26[i]
		var __m_3 = petCardRect(i)
		var cx = __m_3[0] if __m_3.size() > 0 else null
		var cy = __m_3[1] if __m_3.size() > 1 else null
		var cw = __m_3[2] if __m_3.size() > 2 else null
		var ch = __m_3[3] if __m_3.size() > 3 else null
		var pr = Account.get("pets").get(L.k(p.get("id")))
		var has = (pr.get("owned") if (pr != null) else (pr != null))
		var sel = (p.get("id") == pid)
		LG.setColor(0, 0, 0, 0.4)
		LG.rectangle("fill", (cx + 2), (cy + 5), cw, ch, 14)
		LG.setColor(0.12, 0.13, 0.28)
		LG.rectangle("fill", cx, cy, cw, ch, 14)
		LG.setColor((p.get("color").get(1) * 0.6), (p.get("color").get(2) * 0.6), (p.get("color").get(3) * 0.6))
		LG.rectangle("fill", (cx + 6), (cy + 6), (cw - 12), 118, 10)
		var th = imgs.get("th").get(L.k(p.get("id")))
		if L.t(th):
			if (L.t(has) or (not L.t(ownsAny))):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.34, 0.34, 0.42)
			LG.draw(th, (cx + 8), (cy + 8), 0, L.div((cw - 16), th.getWidth()), L.div(114, th.getHeight()))
		LG.setColor((1 if L.t(sel) else 0.85), (0.9 if L.t(sel) else 0.65), (0.4 if L.t(sel) else 0.25))
		LG.setLineWidth((4 if L.t(sel) else 2))
		LG.rectangle("line", cx, cy, cw, ch, 14)
		LG.setLineWidth(1)
		LobbyUI.text((p.get("cardName") if L.t(p.get("cardName")) else p.get("name")), cx, (cy + 128), cw, "center", 0.8, {1: 1, 2: 1, 3: 1})
		var sub = "미보유"
		if L.t(has):
			sub = (L.tostring((pr.get("level") if L.t(pr.get("level")) else 1)) + "단계")
		LobbyUI.text(sub, cx, (cy + 152), cw, "center", 0.8, ({1: 0.45, 2: 1, 3: 0.5} if L.t(has) else {1: 0.6, 2: 0.6, 3: 0.68}))
		if (L.t(has) and (Account.get("equippedPetId") == p.get("id"))):
			LobbyUI.icon("check", ((cx + cw) - 32), (cy - 6), 34)
		if (L.t(has) and ((pr.get("level") if L.t(pr.get("level")) else 1) >= MetaSys.PET_MAX)):
			LG.setColor(0.9, 0.57, 0.23)
			LG.rectangle("fill", (cx + 8), (cy + 8), 54, 22, 8)
			LobbyUI.text("전투", (cx + 8), ((cy + 19) - L.div((fh * 0.72), 2)), 54, "center", 0.72)
	LobbyUI.panel(12, 800, 696, 312, "dark")
	LobbyUI.text("펫 안내", 40, 826, 640, "left", 1.1, {1: 1, 2: 0.86, 3: 0.45})
	if L.t(pd.get("desc")):
		LobbyUI.text("소개", 40, 870, 640, "left", 1.0, {1: 1, 2: 0.78, 3: 0.55})
		LobbyUI.text((L.tostring(pd.get("name")) + " — " + L.tostring(pd.get("desc"))), 40, 906, 640, "left", 0.95, {1: 1, 2: 0.95, 3: 0.85})
		LobbyUI.text("· 처음부터 아군 공격 · 골드 획득 · 방어 +10% (단계마다 +2%)", 40, 990, 640, "left", 0.88, {1: 0.92, 2: 0.9, 3: 0.95})
		LobbyUI.text("· 10단계: 영웅과 똑같은 공격력으로 전장에 함께 나가요", 40, 1030, 640, "left", 0.88, {1: 0.92, 2: 0.9, 3: 0.95})
		return
	var lines = {1: "· 데려간 펫 1마리의 보너스가 전투에 적용돼요.", 2: "· 1~9단계: 일꾼이나 특정 유닛을 강하게 만들어요.", 3: "· 10단계: 보너스는 그대로, 펫이 전투에 직접 나가요.", 4: "   (성 옆에서 출격 · 쓰러지면 20초 뒤 다시 나와요)", 5: "· 단계를 올리려면 펫 먹이와 골드가 필요해요.", 6: "· 펫 먹이와 펫 알은 상점에서 살 수 있어요."}
	for k_3 in L.ipairs(lines):
		var ln = lines[k_3]
		LobbyUI.text(ln, 40, (866 + ((k_3 - 1) * 36)), 640, "left", 0.88, {1: 0.92, 2: 0.9, 3: 0.95})
	if (not L.t(unlocked)):
		LobbyUI.text(("지금 영웅 Lv." + L.tostring((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)) + " → Lv." + L.tostring(MetaSys.PET_UNLOCK_HERO_LV) + "가 되면 펫 1마리를 무료로 골라요!"), 40, 1086, 640, "left", 0.85, {1: 1, 2: 0.75, 3: 0.4})

func petTabClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __it27 = MetaSys.PET_DEFS
	for i in L.ipairs(__it27):
		var p = __it27[i]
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
	LG.setColor(1.0, 0.89, 0.41)
	LG.printf(("보유 영웅 선택 — 현재 출전: " + L.tostring(curHero.get("name")) + " (" + L.tostring(curHero.get("skillName")) + ")"), 26, 148, 668, "center", 0, 1.08, 1.08)
	LG.setColor(0.82, 0.9, 0.93)
	LG.printf("영웅을 교체하면 전장 유닛 8종(기본 5종 + 특수 3종)과 영웅 고유 스킬이 모두 변경됩니다!", 26, 178, 668, "center")
	var __it28 = HeroRoster.ORDER
	for i in L.ipairs(__it28):
		var hid = __it28[i]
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
			var __lf29 = func(_x1 = null, _x2 = null, _x3 = null):
				LG.rectangle("fill", 32, (y + 18), 102, 144, 12)
			LG.stencil(__lf29, "replace", 1)
			LG.setStencilTest("greater", 0)
			if L.t(owned):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.34, 0.34, 0.41)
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
		LG.setColor(1.0, 0.89, 0.43)
		LG.lprint(("고유 스킬 [" + L.tostring(h.get("skillName")) + "]: " + L.tostring(h.get("skillDesc"))), 150, (y + 48))
		LG.setColor(0.85, 0.92, 0.94)
		LG.printf(("기본: " + L.tostring(u.get("Knight").get("name")) + "(→" + L.tostring(u.get("Swordsman").get("name")) + "/" + L.tostring(u.get("Berserker").get("name")) + ") · " + L.tostring(u.get("Lancer").get("name")) + "(→" + L.tostring(u.get("Horseman").get("name")) + ") · " + L.tostring(u.get("Archer").get("name")) + " · " + L.tostring(u.get("Mage").get("name")) + " · " + L.tostring(u.get("King").get("name"))), 150, (y + 76), 354, "left")
		LG.setColor(0.63, 0.92, 0.6)
		LG.printf(("특수: " + L.tostring(u.get("Special1").get("name")) + " · " + L.tostring(u.get("Special2").get("name"))), 150, (y + 122), 354, "left")
		if L.t(selected):
			App.UI_drawButton(516, (y + 54), 168, 72, "출전 중 ★", {1: 0.18, 2: 0.58, 3: 0.36}, {1: 1, 2: 1, 3: 1}, false, true, 12, 1.1)
		elif L.t(owned):
			App.UI_drawButton(516, (y + 54), 168, 72, "영웅 선택", {1: 0.23, 2: 0.53, 3: 0.9}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(516, (y + 54), 168, 72, true), false, 12, 1.1)
		else:
			var costTxt = (("상점 " + L.tostring(h.get("unlockCost")) + "보석") if (h.get("unlockCurrency") == "gems") else ("상점 " + L.tostring(h.get("unlockCost")) + "G"))
			App.UI_drawButton(516, (y + 54), 168, 72, ("미보유\n(" + L.tostring(costTxt) + ")"), {1: 0.22, 2: 0.25, 3: 0.34}, {1: 0.78, 2: 0.84, 3: 0.94}, false, true, 12)

func drawUnitsTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var curHero = HeroRoster.getSelectedHero(Account)
	App.UI_drawPanel(18, 136, 684, 64, 14, {1: 0.08, 2: 0.12, 3: 0.2, 4: 0.95}, {1: curHero.get("color").get(1), 2: curHero.get("color").get(2), 3: curHero.get("color").get(3), 4: 0.75}, 1.5)
	LG.setColor(1.0, 0.89, 0.41)
	LG.printf((L.tostring(curHero.get("name")) + " 병력 영구 레벨업 (전투 승리 보상 상자에서 유닛 카드 획득)"), 26, 148, 668, "center", 0, 1.02, 1.02)
	LG.setColor(0.78, 0.89, 0.92)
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
		LG.setColor(0.92, 0.94, 0.94)
		LG.lprint(L.format("현재 보너스: 체력 +%d%%  |  공격력 +%d  |  방어력 +%d", [(extra * ud.get("hpPctPerLv")), (extra * ud.get("atkPerLv")), (extra * ud.get("defPerLv"))]), 158, (y + 58))
		LG.setColor(0.64, 0.92, 0.6)
		LG.lprint(L.format("다음 레벨업: 체력 +%d%%  ·  공격력 +%d  ·  방어력 +%d", [ud.get("hpPctPerLv"), ud.get("atkPerLv"), ud.get("defPerLv")]), 158, (y + 84))
		var ratio = L.lmax(0, L.lmin(1, L.div(prog.get("cards"), L.lmax(1, reqCards))))
		LG.setColor(0.08, 0.11, 0.19)
		LG.rectangle("fill", 158, (y + 122), 290, 22, 8)
		LG.setColor(ud.get("color").get(1), ud.get("color").get(2), ud.get("color").get(3), 0.9)
		LG.rectangle("fill", 158, (y + 122), (290 * ratio), 22, 8)
		LG.setColor(1, 1, 1)
		LG.printf(("카드  " + L.tostring(prog.get("cards")) + " / " + L.tostring(reqCards) + "장"), 158, (y + 125), 290, "center")
		App.UI_drawButton(470, (y + 56), 212, 86, ("레벨업\n(" + L.tostring(reqGold) + "G)"), {1: 0.92, 2: 0.66, 3: 0.14}, {1: 0.12, 2: 0.07, 3: 0.01}, (App.UI_isHovered(470, (y + 56), 212, 86, true) if L.t(canUp) else canUp), (not L.t(canUp)), 14, 1.1)

func drawSkillTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var hb = getHeroBonuses(Account)
	var icons = (skillIcons if L.t(skillIcons) else {})
	var rows = {1: {"icon": icons.get("aoe"), "name": "영웅 광역 마법", "color": {1: 0.99, 2: 0.82, 3: 0.35}, "desc": ("전장 아무 곳이나 눌러 범위 피해\n피해 " + L.tostring((35 + hb.get("aoePower"))) + " · 반경 " + L.tostring((120 + hb.get("aoeRadius"))) + " · 재사용 " + L.tostring(L.format("%.1f", [L.lmax(9, (15 - hb.get("cdReduce")))])) + "초")}, 2: {"icon": icons.get("king"), "name": "영웅의 돌격", "color": {1: 1.0, 2: 0.55, 3: 0.41}, "desc": "영웅 출격 후 사용 · 영웅 주변 아군 6초 광폭화\n공격 속도·이동 속도 증가 · 재사용 18초"}, 3: {"icon": icons.get("fire"), "name": "마법사: 불 속성", "color": {1: 0.98, 2: 0.52, 3: 0.36}, "desc": "적중한 적에게 화상 지속 피해\n폭발 + 불꽃 이펙트"}, 4: {"icon": icons.get("ice"), "name": "마법사: 물 속성", "color": {1: 0.45, 2: 0.77, 3: 0.95}, "desc": "적중한 적의 이동·공격 속도 둔화\n물보라 이펙트"}, 5: {"icon": icons.get("wind"), "name": "마법사: 바람 속성", "color": {1: 0.55, 2: 0.87, 3: 0.57}, "desc": "공격력 증가 · 사거리 +45 · 범위 +1\n회오리 이펙트"}}
	for i in L.ipairs(rows):
		var r = rows[i]
		var y = (146 + ((i - 1) * 166))
		App.UI_drawPanel(24, y, 672, 150, 14, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.96}, {1: r.get("color").get(1), 2: r.get("color").get(2), 3: r.get("color").get(3), 4: 0.85}, 1.6)
		if L.t(r.get("icon")):
			LG.setColor(1, 1, 1)
			LG.draw(r.get("icon"), 44, (y + 17), 0, L.div(116, r.get("icon").getWidth()), L.div(116, r.get("icon").getHeight()))
		LG.setColor(r.get("color").get(1), r.get("color").get(2), r.get("color").get(3))
		LG.lprint(r.get("name"), 182, (y + 22), 0, 1.3, 1.3)
		LG.setColor(0.91, 0.92, 0.94)
		LG.printf(r.get("desc"), 182, (y + 64), 490, "left")

func drawChestTab(Account = null, UI = null, _x1 = null, _x2 = null, _x3 = null):
	var chests = (Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)
	App.UI_drawPanel(18, 136, 684, 340, 18, {1: 0.09, 2: 0.12, 3: 0.2, 4: 0.96}, {1: 1.0, 2: 0.82, 3: 0.25, 4: 0.9}, 2)
	var tnow = LOV.timer_getTime()
	var pulse = ((0.22 + (0.12 * sin((tnow * 4)))) if (chests > 0) else 0.06)
	LG.setColor(0.98, 0.81, 0.31, pulse)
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
			LG.setColor(0.62, 0.62, 0.63, 1)
		LG.draw(cimg, 360, (236 + bob), 0, sc, sc, L.div(iw, 2), L.div(cimg.getHeight(), 2))
	LG.setColor(1.0, 0.89, 0.41)
	LG.printf(("보유 승리 보상 상자: " + L.tostring(chests) + "개"), 36, 318, L.div(648, 1.25), "center", 0, 1.25, 1.25)
	LG.setColor(0.85, 0.92, 0.93)
	LG.printf("승리하면 상자 1개 · 열면 골드 + 영웅카드 + 유닛카드 2종 + 부적", 36, 356, 648, "center")
	App.UI_drawButton(200, 396, 320, 62, ("상자 열기 (5가지 보상 획득!)" if (chests > 0) else "상자 없음 (승리하면 획득)"), {1: 0.94, 2: 0.68, 3: 0.12}, {1: 0.12, 2: 0.07, 3: 0.01}, (App.UI_isHovered(200, 396, 320, 62, true) if (chests > 0) else (chests > 0)), (chests <= 0), 14, 1.15)
	App.UI_drawPanel(18, 496, 684, 700, 18, {1: 0.07, 2: 0.1, 3: 0.16, 4: 0.95}, {1: 0.48, 2: 0.78, 3: 1.0, 4: 0.65}, 1.5)
	LG.setColor(1.0, 0.89, 0.41)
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
			LG.printf(rw.get("tag"), 50, (ry + (18 if L.t(L.sfind(rw.get("tag"), "\n", 1, true)[0]) else 34)), 156, "center")
			LG.setColor(1, 1, 1)
			LG.lprint(rw.get("title"), 230, (ry + 24), 0, 1.25, 1.25)
			LG.setColor(0.82, 0.9, 0.93)
			LG.lprint(rw.get("desc"), 230, (ry + 62))
	else:
		LG.setColor(0.72, 0.77, 0.83)
		LG.printf("위의 [상자 열기] 버튼을 누르면\n골드 · 영웅 카드 · 유닛 카드 2종 · 부적 1개 등\n총 5가지 보상이 이곳에 공개됩니다!", 48, 780, 624, "center", 0, 1.1, 1.1)

func forgeCellRect(cell = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod(cell, 5)
	var r = L.floor_(L.div(cell, 5))
	return [(16 + (c * 139)), (322 + (r * 158)), 131, 150]

func forgePetCellRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((i - 1), 3)
	var r = L.floor_(L.div((i - 1), 3))
	return [(16 + (c * 232)), (266 + (r * 186)), 224, 176]

func forgeImgs(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(m_forgeImgs)):
		m_forgeImgs = {}
		var __it30 = {1: "anvil", 2: "hammer", 3: "spark"}
		for _u in L.ipairs(__it30):
			var n = __it30[_u]
			var path = ("art/ui/forge/" + L.tostring(n) + ".png")
			if L.t(LOV.filesystem_getInfo(path)):
				var __m = L.pcall(Callable(LG, "newImage"), [path])
				var ok = __m[0] if __m.size() > 0 else null
				var im = __m[1] if __m.size() > 1 else null
				if (L.t(ok) and L.t(im)):
					im.setFilter("linear", "linear")
					m_forgeImgs[L.k(n)] = im
	return m_forgeImgs

func forgeAmuletList(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var out = {}
	for _u in L.ipairs(SLOT_DEFS):
		var sd = SLOT_DEFS[_u]
		var it = Account.get("equipped").get(L.k(sd.get("key")))
		if L.t(it):
			out[(L.length(out) + 1)] = {"item": it, "slot": sd.get("key")}
	var __it31 = getFilteredBag(Account)
	for _u_2 in L.ipairs(__it31):
		var e = __it31[_u_2]
		out[(L.length(out) + 1)] = {"item": e.get("item"), "bagIdx": e.get("bagIdx")}
	return out

func forgeSelItem(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var it = forgeSel
	if (not L.t(it)):
		return null
	if (L.t(equippedSlotOf(Account, it)) or L.t(bagIndexOf(Account, it))):
		return it
	forgeSel = null
	return null

func forgePetId(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(forgePetSel) and L.t(MetaSys.PET_BY_ID.get(L.k(forgePetSel)))):
		return forgePetSel
	var __it32 = MetaSys.PET_DEFS
	for _u in L.ipairs(__it32):
		var pd = __it32[_u]
		var pr = Account.get("pets").get(L.k(pd.get("id")))
		if (L.t(pr) and L.t(pr.get("owned"))):
			return pd.get("id")
	return MetaSys.PET_DEFS.get(1).get("id")

func openForge(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	activeTab = "forge"
	if L.t(item):
		forgeMode = "amulet"
		forgeSel = item
		var list = forgeAmuletList(Account)
		for i in L.ipairs(list):
			var e = list[i]
			if L.t(sameItem(e.get("item"), item)):
				forgePage = (L.floor_(L.div((i - 1), FORGE_PER_PAGE)) + 1)

func startForgeAnim(kind = null, ok = null, title = null, sub = null, item = null, petId = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	toastTimer = 0
	forgeAnim = {"t": 0, "kind": kind, "ok": ok, "title": title, "sub": (sub if L.t(sub) else ""), "item": item, "petId": petId, "col": (col if L.t(col) else {1: 1.0, 2: 0.84, 3: 0.35}), "hits": 0, "revealed": false}

func updateForgeAnim(dt = null, _x1 = null, _x2 = null, _x3 = null):
	var A = forgeAnim
	if (not L.t(A)):
		return
	A["t"] = (A.get("t") + dt)
	while ((A.get("hits") < L.length(FORGE_HIT_T)) and (A.get("t") >= FORGE_HIT_T.get(L.k((A.get("hits") + 1))))):
		A["hits"] = (A.get("hits") + 1)
		if (A.get("t") < FORGE_REVEAL_T):
			SFX.play("forge_hammer", 0.08)
	if ((not L.t(A.get("revealed"))) and (A.get("t") >= FORGE_REVEAL_T)):
		A["revealed"] = true
		A["hits"] = L.length(FORGE_HIT_T)
		if L.t(A.get("ok")):
			SFX.play("forge_success")
		else:
			SFX.play("forge_fail")
	if (A.get("t") >= FORGE_DUR):
		forgeAnim = null

func forgeAnimTap(_x1 = null, _x2 = null, _x3 = null):
	var A = forgeAnim
	if (not L.t(A)):
		return
	if (A.get("t") < FORGE_REVEAL_T):
		A["t"] = FORGE_REVEAL_T
		updateForgeAnim(0)
	elif (A.get("t") > (FORGE_REVEAL_T + 0.25)):
		forgeAnim = null

func forgeEnhance(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(forgeAnim) or (not L.t(item))):
		return null
	var before = item.get("level")
	var r = enhanceItem(Account, item)
	if (not L.t(r)):
		return null
	var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
	if (r == "ok"):
		startForgeAnim("enh", true, ("강화 성공! +" + L.tostring(item.get("level"))), ("[" + L.tostring(rar.get("label")) + "] " + L.tostring(item.get("name")) + "  +" + L.tostring(before) + " → +" + L.tostring(item.get("level"))), item, null, {1: 1, 2: 0.85, 3: 0.3})
	else:
		startForgeAnim("enh", false, "실패…", ("부적이 깨져 +" + L.tostring(before) + " → +" + L.tostring(item.get("level"))), item, null, {1: 0.7, 2: 0.7, 3: 0.74})
	return r

func forgeFuse(Account = null, item = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(forgeAnim) or (not L.t(item))):
		return null
	var ni = fuseItem(Account, item)
	if (not L.t(ni)):
		return null
	forgeSel = ni
	var rar = (RARITY.get(L.k(ni.get("rarity"))) if L.t(RARITY.get(L.k(ni.get("rarity")))) else RARITY.get("common"))
	startForgeAnim("fuse", true, "합성 성공!", ("[" + L.tostring(rar.get("label")) + "] " + L.tostring(ni.get("name")) + " +" + L.tostring(ni.get("level")) + " (효과 +10%)"), ni, null, rar.get("color"))
	var list = forgeAmuletList(Account)
	for i in L.ipairs(list):
		var e = list[i]
		if L.t(sameItem(e.get("item"), ni)):
			forgePage = (L.floor_(L.div((i - 1), FORGE_PER_PAGE)) + 1)
	return ni

func forgePetStar(Account = null, petId = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(forgeAnim):
		return null
	var pr = Account.get("pets").get(L.k(petId))
	var before = MetaSys.petStar(pr)
	var r = MetaSys.starUpPet(Account, petId)
	toastMsg = (MetaSys.toastMsg if L.t(MetaSys.toastMsg) else toastMsg)
	toastColor = (MetaSys.toastColor if L.t(MetaSys.toastColor) else toastColor)
	toastTimer = 2.8
	if (not L.t(r)):
		return null
	var pd = MetaSys.PET_BY_ID.get(L.k(petId))
	if (r == "ok"):
		startForgeAnim("pet", true, ("승급 성공! ★" + L.tostring(MetaSys.petStar(pr))), (L.tostring(pd.get("name")) + "  ★" + L.tostring(before) + " → ★" + L.tostring(MetaSys.petStar(pr)) + "  (능력치 +" + L.tostring(MetaSys.petStarBonusPct(pr)) + "%)"), null, petId, pd.get("color"))
	else:
		var st = MetaSys.PET_STAR.get("steps").get(L.k(before))
		startForgeAnim("pet", false, "실패…", ("조각 " + L.tostring(st.get("lose")) + "개를 잃었어요 (펫 · ★ 유지)"), null, petId, {1: 0.7, 2: 0.7, 3: 0.74})
	return r

func starRow(x = null, y = null, n = null, maxN = null, size = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	for k in range(1, int(maxN) + 1):
		var on = (k <= n)
		if L.t(on):
			LG.setColor(col.get(1), col.get(2), col.get(3))
		else:
			LG.setColor(0.33, 0.33, 0.4)
		var cx = ((x + (((k - 1) * size) * 1.1)) + L.div(size, 2))
		var cy = (y + L.div(size, 2))
		var r1 = L.div(size, 2)
		var r2 = L.div(size, 4.6)
		var pts = {}
		for j in range(0, int(9) + 1):
			var a = (L.div((-PI), 2) + L.div((j * PI), 5))
			var rr = r1
			if (L.mod(j, 2) == 1):
				rr = r2
			pts[(L.length(pts) + 1)] = (cx + (cos(a) * rr))
			pts[(L.length(pts) + 1)] = (cy + (sin(a) * rr))
		LG.polygon("fill", pts)

func infoLine(txt = null, x = null, y = null, w = null, col = null, sc = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyUI.text(txt, x, y, w, "left", (sc if L.t(sc) else 0.85), (col if L.t(col) else {1: 0.93, 2: 0.9, 3: 0.91}))

func drawForgeAmulet(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var fh = LG.getFont().getHeight()
	var list = forgeAmuletList(Account)
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(list), FORGE_PER_PAGE)))
	forgePage = L.lmax(1, L.lmin(maxPage, forgePage))
	LobbyUI.text(("내 부적 (" + L.tostring(L.length(list)) + ")"), 24, 276, 300, "left", 1.0, {1: 1, 2: 0.88, 3: 0.5})
	LobbyUI.button(FORGE_PREV.get("x"), FORGE_PREV.get("y"), FORGE_PREV.get("w"), FORGE_PREV.get("h"), "◀", "blue", (forgePage > 1), 1.1)
	LobbyUI.text((L.tostring(forgePage) + "/" + L.tostring(maxPage)), (FORGE_PREV.get("x") + FORGE_PREV.get("w")), (288 - L.div((fh * 0.95), 2)), ((FORGE_NEXT.get("x") - FORGE_PREV.get("x")) - FORGE_PREV.get("w")), "center", 0.95)
	LobbyUI.button(FORGE_NEXT.get("x"), FORGE_NEXT.get("y"), FORGE_NEXT.get("w"), FORGE_NEXT.get("h"), "▶", "blue", (forgePage < maxPage), 1.1)
	var sel = forgeSelItem(Account)
	var startIdx = (((forgePage - 1) * FORGE_PER_PAGE) + 1)
	for cell in range(0, int((FORGE_PER_PAGE - 1)) + 1):
		var __m = forgeCellRect(cell)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		var e = list.get(L.k((startIdx + cell)))
		LG.setColor(0.11, 0.11, 0.19, 0.85)
		LG.rectangle("fill", cx, cy, cw, ch, 14)
		if L.t(e):
			var item = e.get("item")
			var rar = (RARITY.get(L.k(item.get("rarity"))) if L.t(RARITY.get(L.k(item.get("rarity")))) else RARITY.get("common"))
			var isSel = sameItem(sel, item)
			LG.setColor(rar.get("color").get(1), rar.get("color").get(2), rar.get("color").get(3), (1 if L.t(isSel) else 0.7))
			LG.setLineWidth((4 if L.t(isSel) else 2))
			LG.rectangle("line", cx, cy, cw, ch, 14)
			LG.setLineWidth(1)
			if L.t(isSel):
				LG.setColor(1.0, 0.91, 0.44, 0.18)
				LG.rectangle("fill", cx, cy, cw, ch, 14)
			var icx = (cx + L.div(cw, 2))
			var icy = (cy + 50)
			drawTalismanIcon(item, icx, icy, 36)
			LG.setColor(0, 0, 0, 0.75)
			LG.rectangle("fill", (icx + 10), (icy + 20), 48, 26, 8)
			LobbyUI.text(("+" + L.tostring(item.get("level"))), (icx + 10), (icy + 22), 48, "center", 0.9, {1: 1, 2: 0.95, 3: 0.6})
			if L.t(e.get("slot")):
				LG.setColor(0.28, 0.56, 0.95, 0.95)
				LG.rectangle("fill", (cx + 4), (cy + 4), 50, 24, 8)
				LobbyUI.text("장착", (cx + 4), ((cy + 16) - L.div((fh * 0.72), 2)), 50, "center", 0.72)
			LobbyUI.text(rar.get("label"), cx, (cy + 96), cw, "center", 0.88, rar.get("color"))
			var meta = KIND_META.get(L.k(item.get("kind")))
			LobbyUI.text(meta.get("statLabel"), (cx + 4), (cy + 122), (cw - 8), "center", 0.72, {1: 0.88, 2: 0.88, 3: 0.94})
		else:
			LG.setColor(1, 1, 1, 0.08)
			LG.rectangle("line", cx, cy, cw, ch, 14)
	LobbyUI.panel(12, 644, 696, 476)
	if (not L.t(sel)):
		LobbyUI.text("위에서 부적을 고르면\n강화 · 합성을 할 수 있어요", 40, 820, 640, "center", 1.1, {1: 0.92, 2: 0.88, 3: 0.8})
		LobbyUI.text(("강화: 골드로 +1 (최대 +" + L.tostring(MAX_ITEM_LEVEL) + " · +" + L.tostring(BREAK_FROM) + "부터 실패하면 1단계 내려감)"), 40, 930, 640, "center", 0.8, {1: 0.85, 2: 0.8, 3: 0.7})
		LobbyUI.text(("합성: 같은 종류 · 같은 등급 " + L.tostring(SYNTH_NEED) + "개 → 한 등급 위 1개"), 40, 966, 640, "center", 0.8, {1: 0.85, 2: 0.8, 3: 0.7})
		return
	var rar_2 = (RARITY.get(L.k(sel.get("rarity"))) if L.t(RARITY.get(L.k(sel.get("rarity")))) else RARITY.get("common"))
	var meta_2 = KIND_META.get(L.k(sel.get("kind")))
	drawTalismanIcon(sel, 96, 730, 50)
	var slotKey = equippedSlotOf(Account, sel)
	var nmTxt = ("[" + L.tostring(rar_2.get("label")) + "] " + L.tostring(sel.get("name")) + " +" + L.tostring(sel.get("level")) + L.tostring((" (합성)" if L.t(sel.get("synth")) else "")))
	var nmS = L.lmax(0.7, L.lmin(1.1, L.div(520, L.lmax(1, LG.getFont().getWidth(nmTxt)))))
	LobbyUI.text(nmTxt, 164, 678, 530, "left", nmS, rar_2.get("color"))
	LobbyUI.text((L.tostring(meta_2.get("statLabel")) + " +" + L.tostring(fmtNum(getItemStatValue(sel))) + L.tostring(meta_2.get("unit"))), 164, 716, 530, "left", 0.95, {1: 0.45, 2: 1, 3: 0.5})
	LobbyUI.text((("장착 중 · " + L.tostring(SLOT_BY_KEY.get(L.k(slotKey)).get("label"))) if L.t(slotKey) else "가방에 있음"), 164, 752, 530, "left", 0.8, {1: 0.8, 2: 0.8, 3: 0.88})
	var bx = 28
	var by = 796
	var bw = 324
	var bh = 312
	LG.setColor(0.11, 0.11, 0.19, 0.88)
	LG.rectangle("fill", bx, by, bw, bh, 14)
	LG.setColor(0.99, 0.81, 0.34, 0.6)
	LG.setLineWidth(2)
	LG.rectangle("line", bx, by, bw, bh, 14)
	LG.setLineWidth(1)
	LobbyUI.text("강화", (bx + 14), (by + 10), (bw - 28), "left", 1.05, {1: 1, 2: 0.86, 3: 0.45})
	var maxed = (sel.get("level") >= MAX_ITEM_LEVEL)
	var upCost = getItemUpgradeCost(sel)
	var bc = breakChance(sel)
	if L.t(maxed):
		infoLine(("최대 강화 단계 (+" + L.tostring(MAX_ITEM_LEVEL) + ")"), (bx + 14), (by + 56), (bw - 28), {1: 1, 2: 0.85, 3: 0.4}, 0.9)
		LobbyUI.button(FORGE_ENH_BTN.get("x"), FORGE_ENH_BTN.get("y"), FORGE_ENH_BTN.get("w"), FORGE_ENH_BTN.get("h"), "최대 강화", "gray", false, 1.0)
	else:
		var nxt = getItemStatValue({"kind": sel.get("kind"), "rarity": sel.get("rarity"), "level": (sel.get("level") + 1), "synth": sel.get("synth")})
		infoLine(("+" + L.tostring(sel.get("level")) + "  →  +" + L.tostring((sel.get("level") + 1))), (bx + 14), (by + 52), (bw - 28), {1: 1, 2: 1, 3: 1}, 1.0)
		infoLine(("효과 +" + L.tostring(fmtNum(getItemStatValue(sel))) + L.tostring(meta_2.get("unit")) + " → +" + L.tostring(fmtNum(nxt)) + L.tostring(meta_2.get("unit"))), (bx + 14), (by + 92), (bw - 28), {1: 0.45, 2: 1, 3: 0.5})
		var okGold = ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= upCost)
		infoLine(("비용 " + L.tostring(upCost) + "G" + L.tostring(("" if L.t(okGold) else "  (골드 부족)"))), (bx + 14), (by + 126), (bw - 28), ({1: 1, 2: 0.9, 3: 0.5} if L.t(okGold) else {1: 1, 2: 0.5, 3: 0.45}))
		infoLine(("성공 " + L.tostring((100 - bc)) + "%"), (bx + 14), (by + 160), (bw - 28), ({1: 1, 2: 0.75, 3: 0.45} if (bc > 0) else {1: 0.6, 2: 1, 3: 0.6}))
		infoLine((("실패 " + L.tostring(bc) + "%: 1단계 내려감") if (bc > 0) else "실패 없음"), (bx + 14), (by + 192), (bw - 28), ({1: 1, 2: 0.5, 3: 0.45} if (bc > 0) else {1: 0.75, 2: 0.75, 3: 0.8}))
		LobbyUI.button(FORGE_ENH_BTN.get("x"), FORGE_ENH_BTN.get("y"), FORGE_ENH_BTN.get("w"), FORGE_ENH_BTN.get("h"), "강화하기", ("red" if (bc > 0) else "gold"), okGold, 1.1)
	bx = 368
	LG.setColor(0.11, 0.11, 0.19, 0.88)
	LG.rectangle("fill", bx, by, bw, bh, 14)
	LG.setColor(0.57, 0.86, 0.42, 0.6)
	LG.setLineWidth(2)
	LG.rectangle("line", bx, by, bw, bh, 14)
	LG.setLineWidth(1)
	LobbyUI.text(("합성 (같은 부적 " + L.tostring(SYNTH_NEED) + "개)"), (bx + 14), (by + 10), (bw - 28), "left", 1.0, {1: 0.6, 2: 1, 3: 0.6})
	var nr = nextRarity(sel.get("rarity"))
	if (not L.t(nr)):
		infoLine("신화는 더 합성할 수 없어요", (bx + 14), (by + 56), (bw - 28), {1: 1, 2: 0.85, 3: 0.4}, 0.9)
		LobbyUI.button(FORGE_FUSE_BTN.get("x"), FORGE_FUSE_BTN.get("y"), FORGE_FUSE_BTN.get("w"), FORGE_FUSE_BTN.get("h"), "최고 등급", "gray", false, 1.0)
	else:
		var copies = fuseCopies(Account, sel)
		var okCopies = (copies >= SYNTH_NEED)
		var nRar = RARITY.get(L.k(nr))
		for k in range(1, int(SYNTH_NEED) + 1):
			var mx = ((bx + 14) + ((k - 1) * 58))
			LG.setColor(0.19, 0.19, 0.28)
			LG.rectangle("fill", mx, (by + 46), 50, 50, 10)
			if (k <= copies):
				drawTalismanIcon(sel, (mx + 25), (by + 71), 20)
			else:
				LG.setColor(1, 1, 1, 0.25)
				LG.rectangle("line", mx, (by + 46), 50, 50, 10)
				LobbyUI.text("?", mx, (by + 56), 50, "center", 1.0, {1: 0.6, 2: 0.6, 3: 0.7})
		infoLine((L.tostring(L.lmin(copies, 99)) + "/" + L.tostring(SYNTH_NEED)), (bx + 196), (by + 56), 110, ({1: 0.6, 2: 1, 3: 0.6} if L.t(okCopies) else {1: 1, 2: 0.5, 3: 0.45}), 1.0)
		var nCur = getItemStatValue(sel)
		var nNext = getItemStatValue({"kind": sel.get("kind"), "rarity": nr, "level": sel.get("level"), "synth": true})
		infoLine((L.tostring(rar_2.get("label")) + " → " + L.tostring(nRar.get("label"))), (bx + 14), (by + 104), (bw - 28), nRar.get("color"), 0.95)
		infoLine(("효과 +" + L.tostring(fmtNum(nCur)) + L.tostring(meta_2.get("unit")) + " → +" + L.tostring(fmtNum(nNext)) + L.tostring(meta_2.get("unit")) + " 이상"), (bx + 14), (by + 136), (bw - 28), {1: 0.45, 2: 1, 3: 0.5})
		var fCost = synthCost(sel)
		var okGold_2 = ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= fCost)
		infoLine(("비용 " + L.tostring(fCost) + "G" + L.tostring(("" if L.t(okGold_2) else "  (골드 부족)")) + " · 성공 100%"), (bx + 14), (by + 166), (bw - 28), ({1: 1, 2: 0.9, 3: 0.5} if L.t(okGold_2) else {1: 1, 2: 0.5, 3: 0.45}))
		infoLine(("강화 단계는 셋 중 가장 높은 것" if L.t(okCopies) else ("같은 부적이 " + L.tostring((SYNTH_NEED - copies)) + "개 더 필요해요")), (bx + 14), (by + 196), (bw - 28), ({1: 0.75, 2: 0.75, 3: 0.8} if L.t(okCopies) else {1: 1, 2: 0.6, 3: 0.45}), 0.78)
		LobbyUI.button(FORGE_FUSE_BTN.get("x"), FORGE_FUSE_BTN.get("y"), FORGE_FUSE_BTN.get("w"), FORGE_FUSE_BTN.get("h"), "합성하기", "green", (okGold_2 if L.t(okCopies) else okCopies), 1.1)

func drawForgePet(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var fh = LG.getFont().getHeight()
	var imgs = petImgs()
	var pid = forgePetId(Account)
	var pd = MetaSys.PET_BY_ID.get(L.k(pid))
	var ST = MetaSys.PET_STAR
	var __it33 = MetaSys.PET_DEFS
	for i in L.ipairs(__it33):
		var p = __it33[i]
		var __m = forgePetCellRect(i)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		var pr = Account.get("pets").get(L.k(p.get("id")))
		var has = (pr.get("owned") if (pr != null) else (pr != null))
		var isSel = (p.get("id") == pid)
		LG.setColor(0.11, 0.11, 0.19, 0.88)
		LG.rectangle("fill", cx, cy, cw, ch, 14)
		var th = imgs.get("th").get(L.k(p.get("id")))
		if L.t(th):
			if L.t(has):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.34, 0.34, 0.42)
			LG.draw(th, (cx + 8), (cy + 8), 0, L.div(96, th.getWidth()), L.div(96, th.getHeight()))
		else:
			LG.setColor(p.get("color").get(1), p.get("color").get(2), p.get("color").get(3), (0.8 if L.t(has) else 0.3))
			LG.rectangle("fill", (cx + 8), (cy + 8), 96, 96, 10)
		LG.setColor((1 if L.t(isSel) else 0.85), (0.9 if L.t(isSel) else 0.65), (0.4 if L.t(isSel) else 0.25))
		LG.setLineWidth((4 if L.t(isSel) else 2))
		LG.rectangle("line", cx, cy, cw, ch, 14)
		LG.setLineWidth(1)
		LobbyUI.text((p.get("cardName") if L.t(p.get("cardName")) else p.get("name")), (cx + 110), (cy + 12), (cw - 116), "left", 0.82, {1: 1, 2: 1, 3: 1})
		if L.t(has):
			starRow((cx + 110), (cy + 46), MetaSys.petStar(pr), ST.get("max"), 20, {1: 1, 2: 0.82, 3: 0.25})
			LobbyUI.text(("조각 " + L.tostring((pr.get("shards") if L.t(pr.get("shards")) else 0))), (cx + 110), (cy + 76), (cw - 116), "left", 0.8, {1: 0.6, 2: 0.9, 3: 1})
			LobbyUI.text((L.tostring((pr.get("level") if L.t(pr.get("level")) else 1)) + "단계"), (cx + 110), (cy + 104), (cw - 116), "left", 0.74, {1: 0.75, 2: 0.75, 3: 0.82})
		else:
			LobbyUI.text("미보유", (cx + 110), (cy + 50), (cw - 116), "left", 0.8, {1: 0.6, 2: 0.6, 3: 0.68})
		LobbyUI.text(p.get("role"), (cx + 8), (cy + 136), (cw - 16), "center", 0.72, {1: p.get("color").get(1), 2: p.get("color").get(2), 3: p.get("color").get(3)})
	LobbyUI.panel(12, 644, 696, 476)
	var pr_2 = Account.get("pets").get(L.k(pid))
	var has_2 = (pr_2.get("owned") if (pr_2 != null) else (pr_2 != null))
	var il = imgs.get("th").get(L.k(pid))
	if L.t(il):
		if L.t(has_2):
			LG.setColor(1, 1, 1)
		else:
			LG.setColor(0.38, 0.39, 0.45)
		LG.draw(il, 40, 672, 0, L.div(150, il.getWidth()), L.div(150, il.getHeight()))
	LG.setColor(0.99, 0.82, 0.35)
	LG.setLineWidth(3)
	LG.rectangle("line", 40, 672, 150, 150, 12)
	LG.setLineWidth(1)
	LobbyUI.text(pd.get("name"), 210, 676, 480, "left", 1.15, {1: 1, 2: 0.95, 3: 0.75})
	if (not L.t(has_2)):
		LobbyUI.text("아직 없는 펫이에요", 210, 724, 480, "left", 0.95, {1: 0.7, 2: 0.7, 3: 0.78})
		LobbyUI.text("상점의 펫 알에서 얻을 수 있어요.\n같은 펫이 또 나오면 그 펫의 조각이 돼요.", 40, 860, 640, "center", 0.95, {1: 0.9, 2: 0.88, 3: 0.8})
		LobbyUI.button(FORGE_PET_BTN.get("x"), FORGE_PET_BTN.get("y"), FORGE_PET_BTN.get("w"), FORGE_PET_BTN.get("h"), "★ 승급", "gray", false, 1.1)
		return
	var star = MetaSys.petStar(pr_2)
	starRow(210, 718, star, ST.get("max"), 34, {1: 1, 2: 0.82, 3: 0.25})
	LobbyUI.text(("★" + L.tostring(star)), 410, 722, 120, "left", 1.0, {1: 1, 2: 0.85, 3: 0.35})
	var cur = MetaSys.petStarBonusPct(pr_2)
	var st = MetaSys.petStarStep(pr_2)
	var bx = 28
	var by = 846
	var bw = 664
	LG.setColor(0.11, 0.11, 0.19, 0.88)
	LG.rectangle("fill", bx, by, bw, 168, 14)
	if (not L.t(st)):
		LobbyUI.text(("펫 효과 · 전투 펫 체력/공격 +" + L.tostring(cur) + "%"), 210, 770, 480, "left", 0.85, {1: 0.45, 2: 1, 3: 0.5})
		LobbyUI.text(("최고 ★" + L.tostring(ST.get("max")) + " 달성!"), bx, (by + 60), bw, "center", 1.2, {1: 1, 2: 0.85, 3: 0.35})
		LobbyUI.button(FORGE_PET_BTN.get("x"), FORGE_PET_BTN.get("y"), FORGE_PET_BTN.get("w"), FORGE_PET_BTN.get("h"), "최고 ★", "purple", false, 1.1)
		return
	var nxtPct = (cur + ST.get("bonusPerStar"))
	LobbyUI.text("펫 효과 · 전투 펫 체력/공격", 210, 766, 480, "left", 0.8, {1: 0.85, 2: 0.85, 3: 0.9})
	LobbyUI.text(("+" + L.tostring(cur) + "%  →  +" + L.tostring(nxtPct) + "%"), 210, 794, 480, "left", 0.95, {1: 0.45, 2: 1, 3: 0.5})
	var sh = (pr_2.get("shards") if L.t(pr_2.get("shards")) else 0)
	var okSh = (sh >= st.get("need"))
	var okGold = ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= st.get("gold"))
	LobbyUI.text(("★" + L.tostring(star) + " → ★" + L.tostring((star + 1)) + " 승급"), (bx + 16), (by + 12), (bw - 32), "left", 1.0, {1: 1, 2: 0.86, 3: 0.45})
	LobbyUI.bar((bx + 16), (by + 52), 380, 30, L.div(sh, L.lmax(1, st.get("need"))), ({1: 0.35, 2: 0.95, 3: 0.4} if L.t(okSh) else {1: 0.3, 2: 0.7, 3: 1.0}))
	LobbyUI.text(("조각 " + L.tostring(sh) + " / " + L.tostring(st.get("need"))), (bx + 16), ((by + 67) - L.div((fh * 0.85), 2)), 380, "center", 0.85)
	LobbyUI.text(("비용 " + L.tostring(st.get("gold")) + "G"), (bx + 412), ((by + 67) - L.div((fh * 0.9), 2)), 236, "left", 0.9, ({1: 1.0, 2: 0.88, 3: 0.42} if L.t(okGold) else {1: 0.98, 2: 0.52, 3: 0.41}))
	LobbyUI.text(("성공 " + L.tostring(st.get("rate")) + "%"), (bx + 16), (by + 98), 200, "left", 0.9, ({1: 0.6, 2: 1, 3: 0.6} if (st.get("rate") >= 100) else {1: 1, 2: 0.75, 3: 0.45}))
	var failTxt = "실패 없음"
	if (st.get("rate") < 100):
		failTxt = ("실패하면 조각 " + L.tostring(st.get("lose")) + "개 잃음 (펫 · ★ 유지)")
	LobbyUI.text(failTxt, (bx + 180), (by + 100), (bw - 196), "left", 0.8, ({1: 1, 2: 0.55, 3: 0.45} if (st.get("rate") < 100) else {1: 0.75, 2: 0.75, 3: 0.8}))
	var why = ""
	if (not L.t(okSh)):
		why = ("조각이 " + L.tostring((st.get("need") - sh)) + "개 더 필요해요 (펫 알에서 중복 펫 → 조각)")
	elif (not L.t(okGold)):
		why = "골드가 부족해요"
	if (why != ""):
		LobbyUI.text(why, (bx + 16), (by + 134), (bw - 32), "left", 0.78, {1: 1, 2: 0.6, 3: 0.45})
	LobbyUI.button(FORGE_PET_BTN.get("x"), FORGE_PET_BTN.get("y"), FORGE_PET_BTN.get("w"), FORGE_PET_BTN.get("h"), "★ 승급", "gold", (okGold if L.t(okSh) else okSh), 1.1)

func drawForgeTab(Account = null, _x1 = null, _x2 = null, _x3 = null):
	MetaSys.init_(Account)
	MetaSys.migratePets(Account)
	LobbyUI.button(FORGE_MODE_A.get("x"), FORGE_MODE_A.get("y"), FORGE_MODE_A.get("w"), FORGE_MODE_A.get("h"), "부적 강화 · 합성", ("gold" if (forgeMode == "amulet") else "gray"), true, 1.0)
	if L.t(MetaSys.PETS_ENABLED):
		LobbyUI.button(FORGE_MODE_P.get("x"), FORGE_MODE_P.get("y"), FORGE_MODE_P.get("w"), FORGE_MODE_P.get("h"), "펫 조각 승급", ("gold" if (forgeMode == "pet") else "gray"), true, 1.0)
	else:
		forgeMode = "amulet"
	if (forgeMode == "pet"):
		drawForgePet(Account)
	else:
		drawForgeAmulet(Account)

func forgeTabClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(isInside(x, y, FORGE_MODE_A.get("x"), FORGE_MODE_A.get("y"), FORGE_MODE_A.get("w"), FORGE_MODE_A.get("h"))):
		forgeMode = "amulet"
		return
	if (L.t(MetaSys.PETS_ENABLED) and L.t(isInside(x, y, FORGE_MODE_P.get("x"), FORGE_MODE_P.get("y"), FORGE_MODE_P.get("w"), FORGE_MODE_P.get("h")))):
		forgeMode = "pet"
		return
	if (forgeMode == "pet"):
		var __it34 = MetaSys.PET_DEFS
		for i in L.ipairs(__it34):
			var p = __it34[i]
			var __m = forgePetCellRect(i)
			var cx = __m[0] if __m.size() > 0 else null
			var cy = __m[1] if __m.size() > 1 else null
			var cw = __m[2] if __m.size() > 2 else null
			var ch = __m[3] if __m.size() > 3 else null
			if L.t(isInside(x, y, cx, cy, cw, ch)):
				forgePetSel = p.get("id")
				return
		if L.t(isInside(x, y, FORGE_PET_BTN.get("x"), FORGE_PET_BTN.get("y"), FORGE_PET_BTN.get("w"), FORGE_PET_BTN.get("h"))):
			var pid = forgePetId(Account)
			var pr = Account.get("pets").get(L.k(pid))
			if (L.t(pr) and L.t(pr.get("owned"))):
				forgePetStar(Account, pid)
			else:
				setToast("아직 없는 펫이에요. 상점의 펫 알에서 얻을 수 있어요!", {1: 1, 2: 0.65, 3: 0.45}, 2.4)
		return
	var list = forgeAmuletList(Account)
	var maxPage = L.lmax(1, L.ceil_(L.div(L.length(list), FORGE_PER_PAGE)))
	if L.t(isInside(x, y, FORGE_PREV.get("x"), FORGE_PREV.get("y"), FORGE_PREV.get("w"), FORGE_PREV.get("h"))):
		if (forgePage > 1):
			forgePage = (forgePage - 1)
		return
	if L.t(isInside(x, y, FORGE_NEXT.get("x"), FORGE_NEXT.get("y"), FORGE_NEXT.get("w"), FORGE_NEXT.get("h"))):
		if (forgePage < maxPage):
			forgePage = (forgePage + 1)
		return
	var startIdx = (((forgePage - 1) * FORGE_PER_PAGE) + 1)
	for cell in range(0, int((FORGE_PER_PAGE - 1)) + 1):
		var __m_2 = forgeCellRect(cell)
		var cx_2 = __m_2[0] if __m_2.size() > 0 else null
		var cy_2 = __m_2[1] if __m_2.size() > 1 else null
		var cw_2 = __m_2[2] if __m_2.size() > 2 else null
		var ch_2 = __m_2[3] if __m_2.size() > 3 else null
		if L.t(isInside(x, y, cx_2, cy_2, cw_2, ch_2)):
			var e = list.get(L.k((startIdx + cell)))
			if L.t(e):
				forgeSel = e.get("item")
			return
	var sel = forgeSelItem(Account)
	if (not L.t(sel)):
		return
	if L.t(isInside(x, y, FORGE_ENH_BTN.get("x"), FORGE_ENH_BTN.get("y"), FORGE_ENH_BTN.get("w"), FORGE_ENH_BTN.get("h"))):
		forgeEnhance(Account, sel)
	elif L.t(isInside(x, y, FORGE_FUSE_BTN.get("x"), FORGE_FUSE_BTN.get("y"), FORGE_FUSE_BTN.get("w"), FORGE_FUSE_BTN.get("h"))):
		forgeFuse(Account, sel)

func drawForgeAnim(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var A = forgeAnim
	if (not L.t(A)):
		return
	var t = A.get("t")
	var REV = FORGE_REVEAL_T
	var fh = LG.getFont().getHeight()
	var IM = forgeImgs()
	LG.setColor(0.06, 0.03, 0.1, L.lmin(0.86, (t * 5)))
	LG.rectangle("fill", 0, 0, 720, 1280)
	LobbyUI.panel(30, 236, 660, 784, "dark")
	LG.setColor(0.09, 0.09, 0.15, 0.8)
	LG.rectangle("fill", 62, 268, 596, 720, 16)
	var cx = 360
	var cy = 640
	var shake = 0
	if (((not L.t(A.get("ok"))) and (t >= REV)) and (t < (REV + 0.35))):
		shake = ((sin((t * 90)) * 10) * (1 - L.div((t - REV), 0.35)))
	var hitShake = 0
	for _u in L.ipairs(FORGE_HIT_T):
		var ht = FORGE_HIT_T[_u]
		if (((t >= ht) and (t < (ht + 0.08))) and (t < REV)):
			hitShake = (sin((t * 120)) * 4)
	var ax = ((cx + shake) + hitShake)
	if (L.t(A.get("ok")) and (t >= REV)):
		var k = (t - REV)
		var rc = A.get("col")
		LG.setColor(rc.get(1), rc.get(2), rc.get(3), (0.22 + (0.08 * sin((t * 8)))))
		LG.circle("fill", cx, ((cy - 90) - (L.lmin(1, (k * 3)) * 60)), (150 + (30 * L.lmin(1, (k * 3)))))
		LG.setColor(1.0, 0.94, 0.63, 0.35)
		for j in range(0, int(11) + 1):
			var a = (L.div((j * PI), 6) + (t * 0.8))
			var ry = ((cy - 90) - (L.lmin(1, (k * 3)) * 60))
			LG.polygon("fill", cx, ry, (cx + (cos((a - 0.08)) * 260)), (ry + (sin((a - 0.08)) * 260)), (cx + (cos((a + 0.08)) * 260)), (ry + (sin((a + 0.08)) * 260)))
	var anvilY = (cy + 70)
	if L.t(IM.get("anvil")):
		LG.setColor(1, 1, 1)
		var sc = L.div(320, IM.get("anvil").getWidth())
		LG.draw(IM.get("anvil"), ax, anvilY, 0, sc, sc, L.div(IM.get("anvil").getWidth(), 2), (IM.get("anvil").getHeight() * 0.35))
	else:
		LG.setColor(0.23, 0.23, 0.29)
		LG.polygon("fill", (ax - 150), (anvilY - 30), (ax + 110), (anvilY - 30), (ax + 170), (anvilY - 60), (ax + 130), (anvilY + 10), (ax - 110), (anvilY + 10), (ax - 150), (anvilY - 10))
		LG.setColor(0.31, 0.32, 0.37)
		LG.rectangle("fill", (ax - 140), (anvilY - 50), 250, 24, 6)
		LG.setColor(0.19, 0.2, 0.26)
		LG.polygon("fill", (ax - 60), (anvilY + 10), (ax + 40), (anvilY + 10), (ax + 70), (anvilY + 110), (ax - 90), (anvilY + 110))
		LG.setColor(0.16, 0.16, 0.22)
		LG.rectangle("fill", (ax - 120), (anvilY + 104), 220, 26, 8)
	var iy = (anvilY - 96)
	if (t >= REV):
		var k_2 = L.lmin(1, ((t - REV) * 3))
		if L.t(A.get("ok")):
			iy = (iy - (k_2 * 90))
	var drawThing = func(x = null, y = null, r = null, _x1 = null, _x2 = null, _x3 = null):
		if L.t(A.get("item")):
			drawTalismanIcon(A.get("item"), x, y, r)
		elif L.t(A.get("petId")):
			var th = petImgs().get("th").get(L.k(A.get("petId")))
			if L.t(th):
				if (L.t(A.get("ok")) or (t < REV)):
					LG.setColor(1, 1, 1)
				else:
					LG.setColor(0.54, 0.54, 0.6)
				LG.draw(th, (x - r), (y - r), 0, L.div((r * 2), th.getWidth()), L.div((r * 2), th.getHeight()))
			else:
				var pc = MetaSys.PET_BY_ID.get(L.k(A.get("petId"))).get("color")
				LG.setColor(pc.get(1), pc.get(2), pc.get(3))
				LG.circle("fill", x, y, r)
	var thingR = 54
	if (L.t(A.get("ok")) and (t >= REV)):
		thingR = (54 + (L.lmin(1, ((t - REV) * 3)) * 20))
	drawThing.call(ax, iy, thingR)
	if ((not L.t(A.get("ok"))) and (t >= REV)):
		LG.setColor(0.3, 0.3, 0.35, 0.45)
		LG.rectangle("fill", (ax - thingR), (iy - thingR), (thingR * 2), (thingR * 2), (thingR * 0.35))
	if (t < (REV + 0.1)):
		var ang = (-1.1)
		for _u_2 in L.ipairs(FORGE_HIT_T):
			var ht_2 = FORGE_HIT_T[_u_2]
			var d = (t - ht_2)
			if ((d >= (-0.12)) and (d < 0)):
				ang = ((-1.1) + ((1 + L.div(d, 0.12)) * 1.25))
			if ((d >= 0) and (d < 0.14)):
				ang = (0.15 - (L.div(d, 0.14) * 1.25))
		var px = (cx + 250)
		var py = (cy - 10)
		LG.push()
		LG.translate(px, py)
		LG.rotate(ang)
		if L.t(IM.get("hammer")):
			LG.setColor(1, 1, 1)
			var sc_2 = L.div(230, IM.get("hammer").getWidth())
			LG.draw(IM.get("hammer"), (-230), (((-IM.get("hammer").getHeight()) * sc_2) * 0.5), 0, sc_2, sc_2)
		else:
			LG.setColor(0.51, 0.32, 0.19)
			LG.rectangle("fill", (-170), (-9), 180, 18, 6)
			LG.setColor(0.45, 0.47, 0.51)
			LG.rectangle("fill", (-230), (-40), 72, 80, 10)
			LG.setColor(0.66, 0.67, 0.71)
			LG.rectangle("fill", (-226), (-36), 20, 72, 6)
		LG.pop()
	for hi in L.ipairs(FORGE_HIT_T):
		var ht_3 = FORGE_HIT_T[hi]
		var d_2 = (t - ht_3)
		if (((d_2 >= 0) and (d_2 < 0.4)) and (t < (REV + 0.2))):
			for j_2 in range(1, int(12) + 1):
				var a_2 = ((L.div((-PI), 2) + (L.div(L.mod(((j_2 * 37) + (hi * 53)), 100), 100) * 2.6)) - 1.3)
				var sp = (180 + (L.mod(((j_2 * 71) + (hi * 13)), 60) * 3))
				var sxp = ((ax - 10) + ((cos(a_2) * sp) * d_2))
				var syp = (((iy + 40) + ((sin(a_2) * sp) * d_2)) + ((400 * d_2) * d_2))
				var al = (1 - L.div(d_2, 0.4))
				if L.t(IM.get("spark")):
					LG.setColor(1, 1, 1, al)
					var ssc = L.div(26, IM.get("spark").getWidth())
					LG.draw(IM.get("spark"), sxp, syp, 0, ssc, ssc, L.div(IM.get("spark").getWidth(), 2), L.div(IM.get("spark").getHeight(), 2))
				else:
					LG.setColor(1.0, 0.88, 0.37, al)
					LG.circle("fill", sxp, syp, 5)
					LG.setColor(1.0, 0.98, 0.7, al)
					LG.circle("fill", sxp, syp, 2.5)
	if ((not L.t(A.get("ok"))) and (t >= REV)):
		var k_3 = (t - REV)
		for j_3 in range(1, int(7) + 1):
			var a_3 = (j_3 * 0.9)
			var d_3 = (30 + (k_3 * 120))
			var r = ((26 + (k_3 * 70)) + (L.mod(j_3, 3) * 8))
			LG.setColor(0.54, 0.54, 0.58, L.lmax(0, (0.55 - (k_3 * 0.6))))
			LG.circle("fill", (ax + (cos(a_3) * d_3)), (((iy + 10) - (k_3 * 80)) + ((sin(a_3) * d_3) * 0.5)), r)
	if (t >= REV):
		var k_4 = L.lmin(1, ((t - REV) * 5))
		var sc_3 = (2.2 * (0.6 + (0.4 * k_4)))
		if L.t(A.get("ok")):
			if (t < (REV + 0.25)):
				LG.setColor(1.0, 0.89, 0.43, (0.6 * (1 - L.div((t - REV), 0.25))))
				LG.rectangle("fill", 0, 0, 720, 1280)
			LobbyUI.text(A.get("title"), 0, (300 - L.div((fh * sc_3), 2)), 720, "center", sc_3, {1: 1, 2: 0.88, 3: 0.3})
		else:
			LobbyUI.text(A.get("title"), 0, (300 - L.div((fh * sc_3), 2)), 720, "center", sc_3, {1: 0.72, 2: 0.72, 3: 0.76})
		LobbyUI.text(A.get("sub"), 30, 900, 660, "center", 1.0, ({1: 1, 2: 0.95, 3: 0.8} if L.t(A.get("ok")) else {1: 0.8, 2: 0.8, 3: 0.84}))
		LobbyUI.text("눌러서 닫기", 0, 960, 720, "center", 0.8, {1: 0.7, 2: 0.7, 3: 0.75})
	else:
		LobbyUI.text("두드리는 중...", 0, 300, 720, "center", 1.3, {1: 1, 2: 0.85, 3: 0.5})
		LobbyUI.text("눌러서 건너뛰기", 0, 960, 720, "center", 0.8, {1: 0.7, 2: 0.7, 3: 0.75})

func tabList(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if true:
		return {1: {"id": "chest", "label": ("보상 상자 (" + L.tostring((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)) + ")")}}
	var petLabel = "펫"
	if (not L.t(MetaSys.petsUnlocked(Account))):
		petLabel = ("펫 (Lv." + L.tostring(MetaSys.PET_UNLOCK_HERO_LV) + ")")
	if (not L.t(MetaSys.PETS_ENABLED)):
		return {1: {"id": "hero", "label": "영웅 · 부적"}, 2: {"id": "chest", "label": ("보상 상자 (" + L.tostring((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)) + ")")}, 3: {"id": "forge", "label": "대장간"}}
	return {1: {"id": "hero", "label": "영웅 · 부적"}, 2: {"id": "pet", "label": petLabel}, 3: {"id": "chest", "label": ("보상 상자 (" + L.tostring((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)) + ")")}, 4: {"id": "forge", "label": "대장간"}}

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
	elif (activeTab == "forge"):
		drawForgeTab(Account)
	LG.push()
	LG.translate(CX, CY)
	LG.scale(CS, CS)
	LG.translate(0, (-130))
	if (activeTab == "select"):
		drawHeroSelectTab(Account, UI)
	elif (((activeTab == "hero") or (activeTab == "pet")) or (activeTab == "forge")):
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
	if (((at != "chest") and (at != "pet")) and (at != "forge")):
		at = "hero"
	if ((at == "pet") and (not L.t(MetaSys.PETS_ENABLED))):
		at = "hero"
	LobbyUI.drawTabs(tabList(Account), at)
	if (toastTimer > 0):
		var a = L.lmin(1, toastTimer)
		LG.setColor(0.09, 0.1, 0.18, (0.92 * a))
		LG.rectangle("fill", 40, 178, 640, 56, 14)
		LG.setColor(0.99, 0.82, 0.35, (0.8 * a))
		LG.setLineWidth(2)
		LG.rectangle("line", 40, 178, 640, 56, 14)
		LG.setLineWidth(1)
		var fh = LG.getFont().getHeight()
		LobbyUI.text(toastMsg, 52, (206 - L.div(fh, 2)), 616, "center", 1.0, {1: toastColor.get(1), 2: toastColor.get(2), 3: toastColor.get(3), 4: a})
	drawForgeAnim(Account)
	LG.pop()

func mousepressed(x = null, y = null, button = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (button != 1):
		return
	init_(Account)
	if L.t(forgeAnim):
		forgeAnimTap()
		return
	var t = LobbyUI.tabHit(tabList(Account), x, y)
	if L.t(t):
		if (t != activeTab):
			toastTimer = 0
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
	if (activeTab == "forge"):
		forgeTabClick(Account, x, y)
		return
	x = L.div((x - CX), CS)
	y = (L.div((y - CY), CS) + 130)
	if (activeTab == "select"):
		var __it35 = HeroRoster.ORDER
		for i in L.ipairs(__it35):
			var hid = __it35[i]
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
			var rws = openOneChest(Account)
			if L.t(rws):
				MetaSys.revealVictoryChest(Account, self, rws)
			return

func keypressed(key = null, _x1 = null, _x2 = null, _x3 = null):
	if (key == "escape"):
		closeScreen()
		return true
	return false

