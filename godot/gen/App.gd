extends Node2D
## main.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var HERO_UNLOCK_SEC
var lobbyHudCtx
var profileViewCtx
var VILLAGE_DY
var Tut
var AI_RALLY_DX
var AI_AGGRO_MELEE
var AI_AGGRO_RANGED_PLUS
var AI_LANE_Y
var AI_FLANKER
var BT
var GAME_VERSION
var BUILD_ID
var Assets
var Account
var PortraitW
var PortraitH
var PortraitWindowScale
var BattleW
var BattleH
var World
var UI
var SETTINGS
var Screen
var CHOICE_COSTS
var HERO_BASE_AOE_POWER
var HERO_BASE_AOE_RADIUS
var HERO_SKILL_CD
var hero
var redHero
var blueState
var redState
var UI_FONT_SIZE
var PROD_SLOW
var PROD_BOOST_MAX
var RED_EXTRA_WORKERS
var ENEMY_BOOST
var NEWBIE_WINS
var UNIT_SKILLS
var UNIT_SKILL_MAX
var OBS_CELL
var obsGrid
var CRIT_FX_MAX
var CRIT_FX_DUR
var CRIT_JOLT_CD
var EMOTE_IDX
var CARD_W
var CARD_H
var CARD_GAP
var CARD_TOP
var AIM_SKILLS
var CLASH_TOWER_HP
var CASTLE_SHIFT
var DIAL_CS
var DIAL_G
var MANA_PANEL
var UNIT_TYPE_LINE
var cardArtCache
var HERO_CAST_RANGE
var HERO_CAST_MIN_SCORE
var laneFront
var PET_ROLE_FX
var TUT_SKIP
var TEST_UNLIMITED
var TEST_UNLIMITED_AMOUNT
var MATCH_LANG
var MATCH_TIPS
var recentOppNames
var recentOppFaces
var groundBatch
var groundBatchColor
var bgImageCache
var unitFaces
var PET_KIND
var pawnFaceQuads
var EMOTES
var EMOTE_REPLY
var DECK_R
var depthStatic
var depthDyn
var sectionKey
var sectionT


func _lua_init() -> void:
	HERO_UNLOCK_SEC = 90
	lobbyHudCtx = null
	profileViewCtx = null
	VILLAGE_DY = 24
	StageMaps.setParser(SaveSystem.parse)
	Tut = null
	AI_RALLY_DX = 330
	AI_AGGRO_MELEE = 230
	AI_AGGRO_RANGED_PLUS = 130
	AI_LANE_Y = {1: 205, 2: 370, 3: 535}
	AI_FLANKER = {"Horseman": true, "Berserker": true, "Griffin": true, "SkyKnight": true, "PetOwl": true}
	BT = HeroRoster.baseType
	var __it1 = HeroRoster.EXCLUSIVE
	for _u in L.ipairs(__it1):
		var e = __it1[_u]
		if L.t(e.get("flanker")):
			AI_FLANKER[L.k(e.get("id"))] = true
	GAME_VERSION = "v0.30.0"
	BUILD_ID = "2026-12-01 #15 (글꼴 · 음악 · VS 화면 · 스킬 조준)"
	Assets = {"spriteSheet": null, "frames": {}, "currentFrame": 1, "animTimer": 0, "baseBlue": null, "baseRed": null, "mine": null, "treeImg": null, "treeQuad": null, "rockImg": null, "bushImg": null, "workerBlueImg": null, "workerRedImg": null, "workerQuads": {}, "towerBlueImg": null, "barracksBlueImg": null, "towerRedImg": null, "barracksRedImg": null}
	Account = {"level": 1, "exp": 0, "maxExp": 100, "gold": 600, "gems": 20, "stage": 1, "maxStage": 1, "playerColor": "Blue", "loggedIn": true, "provider": "게스트 계정", "graphicsQuality": "사각화(블록)", "soundEnabled": true, "vibrateOn": true, "aiLevel": 1, "googleStoreLinked": false, "appleStoreLinked": false}
	PortraitW = 720
	PortraitH = 1280
	PortraitWindowScale = 1.0
	BattleW = 720
	BattleH = 1280
	World = {"tutorialMatch": false, "winW": PortraitW, "winH": PortraitH, "mapW": 1400, "mapH": 720, "UNIT_SPEED_SCALE": 0.8, "ATK_INTERVAL_MULT": 1.5, "UNIT_ATK_MULT": 0.85, "weather": "clear", "weatherFx": null, "shake": 0, "hitstop": 0, "dmgNums": {}, "HERO_FIXED": true, "bgPath": null, "bgScale": 1, "camX": 0, "isDragging": false, "gameTimer": 300, "redExtraWorkerAt": null, "spawnEnabled": true, "gamePhase": "title", "winner": null, "heroDeathAnim": {"active": false, "team": null, "timer": 0, "duration": 1.4}, "BASE_HP_MAIN": 1500, "BUILDING_HP": {"barracks": 1000, "mage_tower": 800, "archery": 900, "defense_tower": 650, "gm_tower": 900, "royal_guard_post": 1000, "griffin_nest": 950}, "ROYAL_POST_COST": 250, "GM_TOWER_COST": 300, "blueBaseHp": 1500, "redBaseHp": 1500, "MAX_BUILDINGS": 5, "MAX_CAP_LIMIT": 6, "MAX_WORKERS": 6, "INITIAL_AUTO_WORKERS": 3, "WORKER_RESPAWN_DELAY": 9.0, "WORKER_AUTO_PRODUCE_INTERVAL": 11.0, "MINE_DURATION": 2.0, "MAX_CLASS_SKILL_LEVEL": 3, "MAX_HERO_SKILL_UP": 1, "blueWorkerChance": 20, "redWorkerChance": 20, "blueWorkerProduceTimer": 8.0, "redWorkerProduceTimer": 8.0, "START_GOLD": 150, "blueGold": 150, "redGold": 150, "blueAiTimer": 1.6, "redAiTimer": 2.2, "redHeroId": "human", "blueBasePos": {"x": 110, "y": 400}, "blueMinePos": {"x": 120, "y": 175}, "redBasePos": {"x": 1290, "y": 400}, "redMinePos": {"x": 1280, "y": 175}, "goldMineSpots": {}, "blueSlots": {}, "redSlots": {}, "blueDefenseSpot": {"x": 455, "y": 390}, "redDefenseSpot": {"x": 945, "y": 390}, "trees": {}, "rocks": {}, "bushes": {}, "rivers": {}, "grassPatches": {}, "ponds": {}, "decos": {}, "sheep": {}, "clouds": {}, "tileColor": 1, "mapInfo": null, "cliffs": {}, "groundSpec": null, "groundCanvas": null, "groundCanvasSpec": null, "baseHpMax": {"blue": 1500, "red": 1500}, "workers": {}, "units": {}, "popups": {}, "attackLines": {}, "areaEffects": {}, "projectiles": {}, "spriteFx": {}, "blueWorkerRespawnQueue": {}, "redWorkerRespawnQueue": {}}
	UI = {"settingsBtn": {"x": (PortraitW - 96), "y": 118, "w": 82, "h": 82}, "helpBtn": {"x": (PortraitW - 96), "y": 214, "w": 82, "h": 82}, "introHeroCard": {"x": 12, "y": 106, "w": 452, "h": 187}, "introChestBtn": {"x": 34, "y": 926, "w": 104, "h": 104}, "pillLevel": {"x": 8, "y": 16, "w": 228, "h": 62}, "pillGold": {"x": 246, "y": 16, "w": 228, "h": 62}, "pillGem": {"x": 484, "y": 16, "w": 228, "h": 62}, "stageUpBtn": {"x": (L.div(PortraitW, 2) - 115), "y": 872, "w": 230, "h": 44}, "deployBtn": {"x": (L.div(PortraitW, 2) - 190), "y": 930, "w": 380, "h": 124}, "armyBtns": {1: {"id": "hero", "label": "영웅", "sub": "부적 · 레벨 성장"}, 2: {"id": "units", "label": "병사", "sub": "유닛 영구 강화"}, 3: {"id": "skill", "label": "스킬", "sub": "영웅의 돌격 · 메테오 · 속성"}}, "drawBtn": {"x": 172, "y": 1150, "w": 378, "h": 116, "cost": 80}, "emoteBtn": {"x": 508, "y": 62, "w": 52, "h": 44}, "pauseBtn": {"x": 508, "y": 12, "w": 52, "h": 44}, "pauseResumeBtn": {"x": (L.div(BattleW, 2) - 160), "y": (L.div(BattleH, 2) - 50), "w": 320, "h": 66}, "pauseQuitBtn": {"x": (L.div(BattleW, 2) - 160), "y": (L.div(BattleH, 2) + 40), "w": 320, "h": 66}, "emoteOpen": false, "heroSkillIcon": {"x": 330, "y": 612, "size": 76}, "kingSkillIcon": {"x": 418, "y": 612, "size": 76}, "surrenderBtn": {"x": 1176, "y": 84, "w": 90, "h": 40}, "autoBattleBtn": {"x": 600, "y": 994, "w": 106, "h": 56}, "armyMenuOpen": false, "matching": null, "matchCancelBtn": {"x": (L.div(PortraitW, 2) - 120), "y": 1136, "w": 240, "h": 56}, "autoBattle": false, "settingsModalOpen": false, "surrenderConfirmOpen": false, "choiceModalOpen": false, "elementModalOpen": false, "elementSkillModalOpen": false, "currentChoices": {}, "pendingChoices": null, "REROLL_COST": 30, "drawBanner": {"text": "", "timer": 0, "color": {1: 1, 2: 1, 3: 1}}}
	SETTINGS = {"panel": {"x": 95, "y": 270, "w": 530, "h": 560}, "charRow": {"x": 140, "y": 350, "w": 440, "h": 104}, "prev": {"x": 452, "y": 380, "w": 52, "h": 46}, "nextB": {"x": 516, "y": 380, "w": 52, "h": 46}, "account": {"x": 140, "y": 474, "w": 440, "h": 56}, "graphics": {"x": 140, "y": 544, "w": 440, "h": 56}, "sound": {"x": 140, "y": 614, "w": 440, "h": 56}, "close": {"x": 220, "y": 700, "w": 280, "h": 52}}
	Screen = {"scale": 1, "ox": 0, "oy": 0}
	var __a2 = 0
	var __a3 = 214
	World["VIEW_TOP"] = __a2
	World["VIEW_BOTTOM"] = __a3
	CHOICE_COSTS = {"worker": 100, "build_barracks": 100, "build_archery": 110, "unlock_lancer": 90, "lancer_cap_plus": 80, "promote_swordsman": 150, "promote_berserker": 150, "promote_horseman": 180, "summon_king": 400, "build_mage_tower": 120, "build_defense_tower": 120, "build_royal_guard_post": 250, "build_griffin_nest": 140, "griffin_cap_plus": 90, "build_gm_tower": 300, "tower_cap_plus": 90, "prod_boost_30": 130, "prod_boost_60": 280, "knight_cap_plus": 80, "archer_cap_plus": 80, "unlock_archer": 80, "knight_skill_def_atk": 110, "archer_skill_range_area": 110, "gm_skill_up": 130, "griffin_skill_up": 120, "unlock_special1": 120, "unlock_special2": 120, "unlock_special3": 160, "select_mage_element": 100, "upgrade_chosen_element_skill": 100, "hero_aoe_skill": 150}
	World["teamColor"] = {"blue": "Blue", "red": "Red"}
	HERO_BASE_AOE_POWER = 28
	HERO_BASE_AOE_RADIUS = 120
	HERO_SKILL_CD = 18.0
	hero = {"x": 430, "y": 400, "speed": 260, "facing": 1, "isMoving": false, "level": 1, "aoePower": HERO_BASE_AOE_POWER, "aoeRadius": HERO_BASE_AOE_RADIUS, "skillCd": HERO_SKILL_CD, "skillTimer": 0, "targetingMode": false}
	redHero = {"x": 970, "y": 400, "facing": (-1), "level": 1, "aoePower": HERO_BASE_AOE_POWER, "aoeRadius": HERO_BASE_AOE_RADIUS, "skillCd": HERO_SKILL_CD, "skillTimer": HERO_SKILL_CD}
	blueState = newTeamState()
	redState = newTeamState()
	UI_FONT_SIZE = 23
	PROD_SLOW = 2.0
	PROD_BOOST_MAX = 150
	RED_EXTRA_WORKERS = 1
	ENEMY_BOOST = {"hp": 1.0, "atk": 1.0, "def": 0, "unitLv": 0, "mineGold": 10, "startGold": 0, "baseHp": 1.1}
	NEWBIE_WINS = 5
	UNIT_SKILLS = {"Knight": {"name": "방패 막기", "vals": {1: 0.12, 2: 0.2, 3: 0.28}, "fmt": "받는 피해 절반 막기 확률 %d%%"}, "Lancer": {"name": "관통 찌르기", "vals": {1: 1, 2: 1, 3: 2}, "fmt": "뒤의 적 +%d명 함께 찌르기 · 공격 +3"}, "Swordsman": {"name": "연속 베기", "vals": {1: 0.15, 2: 0.25, 3: 0.35}, "fmt": "치명타 확률 +%d%% (피해 1.5배)"}, "Horseman": {"name": "기병 돌격", "vals": {1: 2.0, 2: 2.5, 3: 3.0}, "fmt": "5초마다 다음 공격 피해 %s배"}, "Berserker": {"name": "피의 분노", "vals": {1: 0.1, 2: 0.15, 3: 0.2}, "fmt": "준 피해의 %d%% 체력 회복"}}
	UNIT_SKILL_MAX = 3
	OBS_CELL = 64
	obsGrid = {"on": false, "sig": (-1), "cells": {}}
	CRIT_FX_MAX = 12
	CRIT_FX_DUR = 0.3
	CRIT_JOLT_CD = 0.35
	EMOTE_IDX = {"cheer": 0, "sweat": 1, "question": 2, "angry": 3, "heart": 4, "zzz": 5, "excl": 6}
	World["unitEmote"] = unitEmote
	Nav.budget = 0
	Nav.BUDGET_PER_FRAME = 6
	CARD_W = 620
	CARD_H = 200
	CARD_GAP = 34
	CARD_TOP = 404
	AIM_SKILLS = {"meteor": 120, "freeze": 140, "trap": 110}
	CLASH_TOWER_HP = 1000
	UI["clashSel"] = null
	CASTLE_SHIFT = 130
	DIAL_CS = 0.85
	DIAL_G = {"px": 360, "py": 1534, "r": 339}
	MANA_PANEL = {"x": 14, "y": 994, "w": 230, "h": 56}
	UI["dial"] = null
	UI["dialDrag"] = null
	UI["dialPress"] = null
	UNIT_TYPE_LINE = {"Knight": "유닛 · 보병", "Swordsman": "유닛 · 검사", "Berserker": "유닛 · 전사", "Lancer": "유닛 · 창병", "Horseman": "유닛 · 기사 · 기병", "Archer": "유닛 · 궁병", "Mage": "유닛 · 마법사", "Special1": "유닛 · 성직자", "Special2": "유닛 · 공성", "Griffin": "유닛 · 공중", "SkyKnight": "유닛 · 공중 · 기사"}
	cardArtCache = {}
	HERO_CAST_RANGE = 300
	HERO_CAST_MIN_SCORE = 2
	laneFront = {"t": "", "blue": null, "red": null, "onBr": {"blue": 0, "red": 0}}
	World["BRIDGE_CAP"] = 3
	var __a168 = laneProject
	var __a169 = lanePointAt
	World["laneProject"] = __a168
	World["lanePointAt"] = __a169
	World["laneUsePath"] = laneUsePath
	PET_ROLE_FX = {"mole": "heal", "boar": "dust", "owl": "heal", "fox": "heal", "turtle": "heal"}
	Tut = {}
	var __lf184 = func(_x1 = null, _x2 = null, _x3 = null):
		return UI.get("deployBtn")
	var __lf185 = func(_x1 = null, _x2 = null, _x3 = null):
		return ((UI.get("matching") != null) or (World.get("gamePhase") != "title"))
	var __lf186 = func(_x1 = null, _x2 = null, _x3 = null):
		return MANA_PANEL
	var __lf187 = func(_x1 = null, _x2 = null, _x3 = null):
		return {"x": 0, "y": (BattleH - World.get("VIEW_BOTTOM")), "w": 720, "h": World.get("VIEW_BOTTOM")}
	var __lf188 = func(_x1 = null, _x2 = null, _x3 = null):
		return {"x": 560, "y": 8, "w": 152, "h": 96}
	var __lf189 = func(_x1 = null, _x2 = null, _x3 = null):
		var ab = UI.get("autoBattleBtn")
		return {"x": ab.get("x"), "y": ab.get("y"), "w": ab.get("w"), "h": ab.get("h")}
	var __lf190 = func(_x1 = null, _x2 = null, _x3 = null):
		return tutNavRect(2)
	var __lf191 = func(_x1 = null, _x2 = null, _x3 = null):
		return LobbyHud.R.get("deck")
	var __lf192 = func(_x1 = null, _x2 = null, _x3 = null):
		var c = UI.get("introChestBtn")
		return {"x": c.get("x"), "y": c.get("y"), "w": c.get("w"), "h": (c.get("h") + 26)}
	var __lf193 = func(_x1 = null, _x2 = null, _x3 = null):
		return {"x": 4, "y": (LobbyUI.NAV_Y - 70), "w": 712, "h": ((1280 - LobbyUI.NAV_Y) + 66)}
	var __lf194 = func(_x1 = null, _x2 = null, _x3 = null):
		return UI.get("settingsBtn")
	Tut["STEPS"] = {1: {"scene": "lobby", "kind": "act", "text": "환영해요, 영주님!\n[전투]를 눌러 첫 전투를 시작해요.", "rect": __lf184, "done": __lf185}, 2: {"scene": "battle", "kind": "tap", "title": "마나", "text": "보라색 마나가 계속 차올라요 (최대 10).\n카드를 낼 때마다 마나를 써요.", "rect": __lf186}, 3: {"scene": "battle", "kind": "tap", "title": "손패 (덱 11장)", "text": "옆으로 밀면 카드가 돌아가요.\n카드를 위로 끌어 우리 진영에 놓으면 나와요.", "rect": __lf187}, 4: {"scene": "battle", "kind": "tap", "title": "방어탑 · 우두머리", "text": "방어탑과 우두머리 유닛(1회용 리본)도\n한 판에 한 번만 낼 수 있어요."}, 5: {"scene": "battle", "kind": "tap", "title": "마법 카드 (1회용)", "text": "마법 3장은 한 번 쓰면 사라져요.\n운석 · 저주처럼 자리를 고르거나, 강화처럼 바로 걸려요."}, 6: {"scene": "battle", "kind": "tap", "title": "승리 조건", "text": "상대 성을 무너뜨리면 승리!\n3분이 지나면 성 체력이 더 남은 쪽이 이겨요.", "rect": __lf188}, 7: {"scene": "battle", "kind": "tap", "title": "자동 전투", "text": "어려우면 [AUTO]를 켜 보세요.\n카드를 알아서 내 줘요.", "rect": __lf189}, 8: {"scene": "lobby", "kind": "tap", "title": "첫 전투 수고했어요!", "text": "이제 군대를 키우는 방법을 알려 드릴게요.\n(오른쪽 위 [건너뛰기]로 언제든 끝낼 수 있어요)"}, 9: {"scene": "lobby", "kind": "tap", "title": "컬렉션", "rect": __lf190, "text": "유닛 카드와 골드로 카드 레벨을 올려요.\n레벨이 차면 [전직]으로 그림과 등급이 바뀌어요."}, 10: {"scene": "lobby", "kind": "tap", "title": "전투 덱 11장", "rect": __lf191, "text": "유닛 8장 · 스킬 2장 · 방어탑 1장을 넣어야\n전투를 시작할 수 있어요."}, 11: {"scene": "lobby", "kind": "tap", "title": "보물 상자", "rect": __lf192, "text": "승리하면 보물 상자를 받아요.\n카드 · 골드가 들어 있어요. 눌러서 열어요!"}, 12: {"scene": "lobby", "kind": "tap", "title": "상점 · 퀘스트 · 소셜", "rect": __lf193, "text": "상점에서 상품을 사고, 퀘스트로 보상을 받고,\n소셜에서 순위를 확인해요."}, 13: {"scene": "lobby", "kind": "tap", "title": "준비 끝!", "rect": __lf194, "text": "도움말(?)을 누르면 튜토리얼을 다시 볼 수 있어요.\n이제 마음껏 즐겨 보세요, 영주님!"}}
	TUT_SKIP = {"w": 170, "h": 56}
	TEST_UNLIMITED = true
	TEST_UNLIMITED_AMOUNT = 9999999
	MATCH_LANG = {1: {1: "ko", 2: 50, 3: "KR"}, 2: {1: "zh", 2: 25, 3: "CN"}, 3: {1: "ja", 2: 25, 3: "JP"}}
	MATCH_TIPS = {1: "일꾼들이 전 세계를 뛰어다니며 상대를 찾는 중...", 2: "상대가 갑옷 끈을 묶는 중...", 3: "양 떼가 길을 막고 있습니다. 비켜 달라고 부탁하는 중...", 4: "서버 탐색 중 · KR · CN · JP", 5: "비슷한 실력의 영웅을 찾고 있습니다...", 6: "상대 영웅이 투구를 고쳐 쓰는 중..."}
	recentOppNames = {}
	recentOppFaces = {}
	groundBatch = null
	groundBatchColor = null
	bgImageCache = {}
	unitFaces = {}
	PET_KIND = {"mole": "pet_mole", "boar": "pet_boar", "owl": "pet_owl", "fox": "pet_fox", "turtle": "pet_turtle", "puppy": "pet_puppy"}
	pawnFaceQuads = {}
	EMOTES = {1: "좋아!", 2: "하하하", 3: "으악!", 4: "GG"}
	EMOTE_REPLY = {1: "어림없지!", 2: "하하하", 3: "덤벼라!", 4: "GG", 5: "좋은 승부!", 6: "으악!"}
	DECK_R = 52
	depthStatic = {"sig": (-1), "n": 0, "list": {}}
	depthDyn = {"n": 0, "list": {}}
	sectionKey = null
	sectionT = (-10)

func vibrate(name = null, _x1 = null, _x2 = null, _x3 = null):
	Haptics.play(name)

func Screen_updateLandscape(_x1 = null, _x2 = null, _x3 = null):
	var ww = LG.getWidth()
	var wh = LG.getHeight()
	if ((ww <= 0) or (wh <= 0)):
		return
	var VW = BattleW
	var VH = BattleH
	var s = L.lmin(L.div(ww, VW), L.div(wh, VH))
	Screen["scale"] = s
	Screen["ox"] = L.floor_(L.div((ww - (VW * s)), 2))
	Screen["oy"] = L.floor_(L.div((wh - (VH * s)), 2))
	World["topExtra"] = 0
	if (L.div(wh, ww) > (L.div(VH, VW) + 0.01)):
		Screen["oy"] = L.floor_((wh - (VH * s)))
		World["topExtra"] = L.div(Screen.get("oy"), s)

func Screen_toVirtual(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	return [L.div((x - Screen.get("ox")), Screen.get("scale")), L.div((y - Screen.get("oy")), Screen.get("scale"))]

func World_computeView(_x1 = null, _x2 = null, _x3 = null):
	var mw = (World.get("mapW") if L.t(World.get("mapW")) else 1400)
	var mh = (World.get("mapH") if L.t(World.get("mapH")) else 720)
	var top = (World.get("VIEW_TOP") - (World.get("topExtra") if L.t(World.get("topExtra")) else 0))
	var availH = ((BattleH - top) - World.get("VIEW_BOTTOM"))
	var sW = L.div(BattleW, mh)
	var sH = L.div(availH, mw)
	var s = L.lmin(sW, sH)
	World["viewScale"] = s
	World["viewOX"] = L.floor_(L.div((BattleW - (mh * s)), 2))
	World["viewOY"] = L.floor_((top + L.div((availH - (mw * s)), 2)))
	if L.t(World.get("bgPortrait")):
		World["viewOY"] = L.floor_(((top + availH) - (mw * s)))
	World["viewRot"] = true

func World_toScreen(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var s = (World.get("viewScale") if L.t(World.get("viewScale")) else 1)
	return [((World.get("viewOX") if L.t(World.get("viewOX")) else 0) + (y * s)), ((World.get("viewOY") if L.t(World.get("viewOY")) else 0) + (((World.get("mapW") if L.t(World.get("mapW")) else 1400) - x) * s))]

func World_toWorld(sx = null, sy = null, _x1 = null, _x2 = null, _x3 = null):
	var s = (World.get("viewScale") if L.t(World.get("viewScale")) else 1)
	return [L.div((((World.get("viewOY") if L.t(World.get("viewOY")) else 0) + ((World.get("mapW") if L.t(World.get("mapW")) else 1400) * s)) - sy), s), L.div((sx - (World.get("viewOX") if L.t(World.get("viewOX")) else 0)), s)]

func World_uprightBegin(ax = null, ay = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(World.get("viewRot"))):
		return
	LG.push()
	LG.translate(ax, ay)
	LG.rotate(L.div(PI, 2))
	LG.translate((-ax), (-ay))

func World_faceBy(e = null, dx = null, dy = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(World.get("viewRot")):
		if (L.t(dy) and (abs(dy) > 0.5)):
			e["facing"] = (1 if (dy > 0) else (-1))
		var ax = abs((dx if L.t(dx) else 0))
		var ay = abs((dy if L.t(dy) else 0))
		if ((ax > 0.5) and (ax >= (ay * 0.7))):
			e["vface"] = (1 if (dx > 0) else (-1))
		elif ((ay > 0.5) and (ay > (ax * 1.6))):
			e["vface"] = null
		if ((ax > 0.5) or (ay > 0.5)):
			var __m4 = TeamArt.dir8((dy if L.t(dy) else 0), (-(dx if L.t(dx) else 0)))
			e["dir8"] = (__m4[0] if __m4.size() > 0 else null)
			e["dir8m"] = (__m4[1] if __m4.size() > 1 else null)
	elif (L.t(dx) and (dx != 0)):
		e["facing"] = (1 if (dx > 0) else (-1))

func World_uprightEnd(_x1 = null, _x2 = null, _x3 = null):
	if L.t(World.get("viewRot")):
		LG.pop()

func distBetween(x1 = null, y1 = null, x2 = null, y2 = null, _x1 = null, _x2 = null, _x3 = null):
	var dx = (x2 - x1)
	var dy = (y2 - y1)
	return sqrt(((dx * dx) + (dy * dy)))

func teamColor(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (World.get("teamColor").get(L.k(team)) if L.t(World.get("teamColor").get(L.k(team))) else ("Blue" if (team == "blue") else "Red"))

func teamRGB(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (TeamArt.RGB.get(L.k(teamColor(team))) if L.t(TeamArt.RGB.get(L.k(teamColor(team)))) else {1: 1, 2: 1, 3: 1})

func teamSet(team = null, _x1 = null, _x2 = null, _x3 = null):
	return TeamArt.get_(teamColor(team))

func hasVertArt(u = null, _x1 = null, _x2 = null, _x3 = null):
	var set = teamSet(u.get("team"))
	var kind = (u.get("artKind") if L.t(u.get("artKind")) else TeamArt.unitKind(u.get("type"), u.get("trait")))
	var spr = (set.get("units").get(L.k(kind)) if L.t(set) else set)
	return (((spr != null) and (spr.get("runUp") != null)) and (spr.get("runDown") != null))

func baseMax(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (World.get("baseHpMax").get(L.k(team)) if L.t(World.get("baseHpMax")) else World.get("BASE_HP_MAIN"))

func teamBuff(team = null, key = null, _x1 = null, _x2 = null, _x3 = null):
	var b = (World.get("buff").get(L.k(team)) if L.t(World.get("buff")) else World.get("buff"))
	return ((b != null) and ((b.get(L.k(key)) if L.t(b.get(L.k(key))) else 0) > 0))

func setBuff(team = null, key = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	World["buff"] = (World.get("buff") if L.t(World.get("buff")) else {"blue": {}, "red": {}})
	World.get("buff")[L.k(team)] = (World.get("buff").get(L.k(team)) if L.t(World.get("buff").get(L.k(team))) else {})
	World.get("buff").get(L.k(team))[L.k(key)] = L.lmax((World.get("buff").get(L.k(team)).get(L.k(key)) if L.t(World.get("buff").get(L.k(team)).get(L.k(key))) else 0), sec)

func refreshTeamColors(_x1 = null, _x2 = null, _x3 = null):
	var pc = (Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue")
	if (not L.t(TeamArt.RGB.get(L.k(pc)))):
		pc = "Blue"
		Account["playerColor"] = pc
	World.get("teamColor")["blue"] = pc
	World.get("teamColor")["red"] = (World.get("opponent").get("color") if L.t(World.get("opponent")) else TeamArt.enemyColorFor(pc, Account.get("stage")))
	var mySet = TeamArt.get_(World.get("teamColor").get("blue"))
	TeamArt.get_(World.get("teamColor").get("red"))
	if (L.t(mySet) and L.t(mySet.get("avatar"))):
		Assets["heroAvatar"] = mySet.get("avatar")
		if (L.t(Assets.get("heroArt")) and L.t(Assets.get("heroArt").get("human"))):
			Assets.get("heroArt").get("human")["full"] = mySet.get("avatar")

func hasValidSpot(pt = null, _x1 = null, _x2 = null, _x3 = null):
	return ((pt.get("y") > 0) if (((L.t(pt) and (L.type_(pt.get("x")) == "number")) and (L.type_(pt.get("y")) == "number")) and (pt.get("x") > 0)) else ((pt.get("x") > 0) if ((L.t(pt) and (L.type_(pt.get("x")) == "number")) and (L.type_(pt.get("y")) == "number")) else ((L.type_(pt.get("y")) == "number") if (L.t(pt) and (L.type_(pt.get("x")) == "number")) else ((L.type_(pt.get("x")) == "number") if L.t(pt) else pt))))

func anyModalOpen(_x1 = null, _x2 = null, _x3 = null):
	return ((((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen")) if L.t((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen"))) else UI.get("choiceModalOpen")) if L.t(((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen")) if L.t((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen"))) else UI.get("choiceModalOpen"))) else UI.get("elementModalOpen")) if L.t((((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen")) if L.t((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen"))) else UI.get("choiceModalOpen")) if L.t(((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen")) if L.t((UI.get("settingsModalOpen") if L.t(UI.get("settingsModalOpen")) else UI.get("surrenderConfirmOpen"))) else UI.get("choiceModalOpen"))) else UI.get("elementModalOpen"))) else UI.get("elementSkillModalOpen"))

func UI_getMousePos(isPortrait = null, _x1 = null, _x2 = null, _x3 = null):
	var mx = LOV.mouse_getX()
	var my = LOV.mouse_getY()
	if L.t(isPortrait):
		var ww = LG.getWidth()
		var wh = LG.getHeight()
		if ((ww > 0) and (wh > 0)):
			return [(mx * L.div(PortraitW, ww)), (my * L.div(PortraitH, wh))]
		return [mx, my]
	return Screen_toVirtual(mx, my)

func UI_isHovered(x = null, y = null, w = null, h = null, isPortrait = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = UI_getMousePos(isPortrait)
	var mx = __m[0] if __m.size() > 0 else null
	var my = __m[1] if __m.size() > 1 else null
	return ((((mx >= x) and (mx <= (x + w))) and (my >= y)) and (my <= (y + h)))

func UI_drawPanel(x = null, y = null, w = null, h = null, r = null, bg = null, border = null, borderW = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(UI.get("lobbyStyle")):
		if ((w >= 150) and (h >= 110)):
			LobbyUI.panel(x, y, w, h, "wood")
		else:
			LG.setColor(0, 0, 0, 0.35)
			LG.rectangle("fill", (x + 2), (y + 4), w, h, 10)
			LG.setColor(0.17, 0.17, 0.34, 0.96)
			LG.rectangle("fill", x, y, w, h, 10)
			LG.setColor(0.99, 0.81, 0.34, 0.85)
			LG.setLineWidth(2)
			LG.rectangle("line", x, y, w, h, 10)
			if L.t(border):
				LG.setColor(border.get(1), border.get(2), border.get(3), ((border.get(4) if L.t(border.get(4)) else 0.9) * 0.6))
				LG.rectangle("line", (x + 4), (y + 4), (w - 8), (h - 8), 7)
			LG.setLineWidth(1)
		return
	if ((L.t(UISkin.ready_) and (w >= 48)) and (h >= 34)):
		LG.setColor(1, 1, 1, L.lmin(1, ((bg.get(4) if L.t(bg.get(4)) else 0.96) + 0.1)))
		UISkin.nine(UISkin.sheets.get("dark"), x, y, w, h, L.lmin(0.5, L.div(h, 140)))
		if L.t(border):
			LG.setLineWidth(L.lmin(2, (borderW if L.t(borderW) else 1.5)))
			LG.setColor(border.get(1), border.get(2), border.get(3), ((border.get(4) if L.t(border.get(4)) else 0.95) * 0.55))
			LG.rectangle("line", (x + 7), (y + 7), (w - 14), (h - 14), 6)
			LG.setLineWidth(1)
		return
	var rad = (r if L.t(r) else 12)
	LG.setColor(0, 0, 0, 0.38)
	LG.rectangle("fill", (x + 2), (y + 4), w, h, rad)
	LG.setColor(bg.get(1), bg.get(2), bg.get(3), (bg.get(4) if L.t(bg.get(4)) else 0.96))
	LG.rectangle("fill", x, y, w, h, rad)
	LG.setColor(1, 1, 1, 0.06)
	LG.rectangle("fill", (x + 2), (y + 1), (w - 4), L.lmin(18, (h * 0.3)), rad)
	if L.t(border):
		LG.setLineWidth((borderW if L.t(borderW) else 1.5))
		LG.setColor(border.get(1), border.get(2), border.get(3), (border.get(4) if L.t(border.get(4)) else 0.95))
		LG.rectangle("line", x, y, w, h, rad)
		LG.setLineWidth(1)

func UI_drawButton(x = null, y = null, w = null, h = null, label = null, bg = null, textCol = null, hovered = null, disabled = null, r = null, textScale = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(UI.get("lobbyStyle")):
		var kind = "blue"
		if (((bg.get(1) > 0.75) and (bg.get(2) > 0.45)) and (bg.get(3) < 0.35)):
			kind = "gold"
		elif ((bg.get(2) > (bg.get(1) + 0.15)) and (bg.get(2) > bg.get(3))):
			kind = "green"
		elif (((bg.get(1) > 0.5) and (bg.get(3) > 0.6)) and (bg.get(2) < 0.5)):
			kind = "purple"
		elif ((bg.get(1) > 0.7) and (bg.get(2) < 0.4)):
			kind = "red"
		elif (((bg.get(1) < 0.3) and (bg.get(2) < 0.3)) and (bg.get(3) < 0.4)):
			kind = "gray"
		LobbyUI.button(x, y, w, h, label, kind, (not L.t(disabled)), (textScale if L.t(textScale) else 1.0))
		return
	var rad = (r if L.t(r) else 10)
	var sc = (textScale if L.t(textScale) else 1.0)
	if ((L.t(UISkin.ready_) and (w >= 40)) and (h >= 28)):
		var kind_2 = UISkin.buttonKind(bg)
		var pressed = (LOV.mouse_isDown(1) if (L.t(hovered) and (not L.t(disabled))) else ((not L.t(disabled)) if L.t(hovered) else hovered))
		var sheet = null
		if (kind_2 == "red"):
			sheet = (UISkin.sheets.get("btnRedPress") if L.t(pressed) else UISkin.sheets.get("btnRed"))
		elif (kind_2 == "paper"):
			sheet = UISkin.sheets.get("paper")
		else:
			sheet = (UISkin.sheets.get("btnBluePress") if L.t(pressed) else UISkin.sheets.get("btnBlue"))
		if L.t(disabled):
			LG.setColor(0.54, 0.54, 0.6, 0.92)
		elif L.t(hovered):
			LG.setColor(1, 1, 1)
		else:
			LG.setColor(0.97, 0.95, 0.9)
		var dy = (3 if L.t(pressed) else 0)
		UISkin.nine(sheet, x, (y + dy), w, h, L.lmin(0.5, L.div(h, 120)))
		var tc = ({1: 0.85, 2: 0.85, 3: 0.88, 4: 0.9} if L.t(disabled) else (textCol if L.t(textCol) else {1: 1, 2: 1, 3: 1, 4: 1}))
		if (kind_2 == "paper"):
			tc = ({1: 0.35, 2: 0.3, 3: 0.25, 4: 0.9} if L.t(disabled) else {1: 0.2, 2: 0.12, 3: 0.04, 4: 1})
		var ty = (((y + dy) + L.div((h - (LG.getFont().getHeight() * sc)), 2)) - 1)
		if (kind_2 != "paper"):
			LG.setColor(0, 0, 0, 0.45)
			LG.printf(label, (x + 5), (ty + 1), L.div((w - 8), sc), "center", 0, sc, sc)
		LG.setColor(tc.get(1), tc.get(2), tc.get(3), (tc.get(4) if L.t(tc.get(4)) else 1))
		LG.printf(label, (x + 4), ty, L.div((w - 8), sc), "center", 0, sc, sc)
		return
	var boost = (0.09 if (L.t(hovered) and (not L.t(disabled))) else 0)
	if (not L.t(disabled)):
		LG.setColor(0, 0, 0, 0.35)
		LG.rectangle("fill", (x + 1), (y + 3), w, h, rad)
	var br = (0.24 if L.t(disabled) else L.lmin(1, (bg.get(1) + boost)))
	var bgc = (0.26 if L.t(disabled) else L.lmin(1, (bg.get(2) + boost)))
	var bb = (0.32 if L.t(disabled) else L.lmin(1, (bg.get(3) + boost)))
	LG.setColor(br, bgc, bb, (bg.get(4) if L.t(bg.get(4)) else 1.0))
	LG.rectangle("fill", x, y, w, h, rad)
	if (not L.t(disabled)):
		LG.setColor(1, 1, 1, (0.16 if L.t(hovered) else 0.1))
		LG.rectangle("fill", (x + 2), (y + 1), (w - 4), (h * 0.44), rad)
	LG.setLineWidth((2 if (L.t(hovered) and (not L.t(disabled))) else 1.5))
	if L.t(disabled):
		LG.setColor(0.46, 0.48, 0.55, 0.45)
	elif L.t(hovered):
		LG.setColor(1.0, 0.94, 0.63, 0.95)
	else:
		LG.setColor(1, 1, 1, 0.28)
	LG.rectangle("line", x, y, w, h, rad)
	LG.setLineWidth(1)
	var tc_2 = ({1: 0.65, 2: 0.68, 3: 0.74, 4: 0.85} if L.t(disabled) else (textCol if L.t(textCol) else {1: 1, 2: 1, 3: 1, 4: 1}))
	LG.setColor(tc_2.get(1), tc_2.get(2), tc_2.get(3), (tc_2.get(4) if L.t(tc_2.get(4)) else 1))
	var textH = (16 * sc)
	var ty_2 = ((y + L.div((h - textH), 2)) - 1)
	LG.printf(label, (x + 4), ty_2, L.div((w - 8), sc), "center", 0, sc, sc)

func getPortraitDisplayScale(_x1 = null, _x2 = null, _x3 = null):
	var scale = PortraitWindowScale
	if (L.t(LOV.get("window")) and L.t(LOV.get("window").get("getDesktopDimensions"))):
		var __m = LOV.window_getDesktopDimensions()
		var _u = __m[0] if __m.size() > 0 else null
		var deskH = __m[1] if __m.size() > 1 else null
		if (L.t(deskH) and (deskH > 0)):
			scale = L.lmin(scale, L.div((deskH * 0.92), PortraitH))
	return L.lmax(0.45, scale)

func applyResolution(w = null, h = null, displayW = null, displayH = null, tall = null, _x1 = null, _x2 = null, _x3 = null):
	World["winW"] = w
	World["winH"] = h
	LOV.window_setMode((displayW if L.t(displayW) else w), (displayH if L.t(displayH) else h), {"virtualW": w, "virtualH": h, "tallH": (true if L.t(tall) else false)})
	Screen_updateLandscape()

func love_resize(_x1 = null, _x2 = null, _x3 = null):
	Screen_updateLandscape()

func applyPortraitResolution(tall = null, _x1 = null, _x2 = null, _x3 = null):
	var scale = getPortraitDisplayScale()
	var units = L.lmax(36, L.floor_((L.div((PortraitW * scale), 9) + 0.5)))
	applyResolution(PortraitW, PortraitH, (units * 9), (units * 16), tall)

func syncWindowOrientationForPhase(phase = null, _x1 = null, _x2 = null, _x3 = null):
	applyPortraitResolution((phase != "title"))
	Screen_updateLandscape()

func newTeamState(_x1 = null, _x2 = null, _x3 = null):
	return {"hasBarracks": false, "hasMageTower": false, "hasGrandMasterTower": false, "hasDefenseTower": false, "hasRoyalGuardPost": false, "hasGriffinNest": false, "griffinClass": "Griffin", "griffinTimer": 0, "allow": {"lancer": true, "mage": true, "special1": true, "special2": true, "griffin": true}, "prodMult": {}, "uskill": {}, "heroReady": false, "heroAutoT": 0, "castleTimer": 0, "petTimer": 0, "prodBoost": 0, "hasArchery": false, "lancerUnlocked": false, "lancerCap": 1, "warriorClass": "Knight", "lancerClass": "Lancer", "archerClass": "Archer", "mageClass": "Mage", "kingUsed": false, "kingChargeTimer": 18, "archerUnlocked": false, "special1Unlocked": false, "special2Unlocked": false, "special3Unlocked": false, "special1Cap": 1, "special2Cap": 1, "special3Cap": 1, "special1Timer": 0, "special2Timer": 0, "special3Timer": 0, "knightCap": 1, "archerCap": 1, "mageCap": 1, "grandMasterCap": 1, "griffinCap": 1, "knightSkillCount": 0, "archerSkillCount": 0, "gmSkillCount": 0, "griffinSkillCount": 0, "mageSkillCount": 0, "heroSkillUpCount": 0, "learnedElementSkills": {}, "knightBonusAtk": 0, "knightBonusDef": 0, "archerBonusAtk": 0, "archerRangeMult": 1.0, "archerAreaMult": 1.0, "gmBonusAtk": 0, "gmBonusDef": 0, "griffinBonusAtk": 0, "griffinBonusRange": 0, "griffinAreaTargets": 2, "mageElement": null, "mageBonusAtk": 0, "mageBonusRange": 0, "mageBonusArea": 0, "fireDotBonus": 0, "iceSlowBonus": 0, "windPowerBonus": 0, "heroBonusPower": 0, "heroBonusRadius": 0}

func loadKoreanFont(_x1 = null, _x2 = null, _x3 = null):
	var fontPath = "NanumGothicExtraBold.ttf"
	if (not L.t(LOV.filesystem_getInfo(fontPath))):
		fontPath = "MaplestoryBold.otf"
	if (not L.t(LOV.filesystem_getInfo(fontPath))):
		fontPath = "NanumGothic.ttf"
	if L.t(LOV.filesystem_getInfo(fontPath)):
		var __m = L.pcall(Callable(LG, "newFont"), [fontPath, UI_FONT_SIZE])
		var ok = __m[0] if __m.size() > 0 else null
		var font = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(font)):
			[true, font.setFilter("linear", "linear")]
			LG.setFont(font)

func formatShortGold(amount = null, _x1 = null, _x2 = null, _x3 = null):
	if (amount >= 1000000):
		return L.format("%.1fM", [L.div(amount, 1000000)])
	if (amount >= 1000):
		return L.format("%.2fk", [L.div(amount, 1000)])
	return L.tostring(amount)

func syncHeroStats(_x1 = null, _x2 = null, _x3 = null):
	var hb = HeroInv.getHeroBonuses(Account)
	var pb = MetaSys.getPetBonuses(Account)
	hero["aoePower"] = (((HERO_BASE_AOE_POWER + blueState.get("heroBonusPower")) + hb.get("aoePower")) + pb.get("aoePower"))
	hero["aoeRadius"] = ((HERO_BASE_AOE_RADIUS + blueState.get("heroBonusRadius")) + hb.get("aoeRadius"))
	hero["speed"] = ((260 + hb.get("heroSpeed")) + pb.get("heroSpeed"))
	hero["skillCd"] = L.lmax(9.0, ((HERO_SKILL_CD - hb.get("cdReduce")) - pb.get("cdReduce")))
	hero["level"] = ((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1) + blueState.get("heroSkillUpCount"))
	var tier = (World.get("opponent").get("tier") if L.t(World.get("opponent")) else L.lmax(0, ((Account.get("aiLevel") - 1) + ((Account.get("stage") if L.t(Account.get("stage")) else 1) - 1))))
	redHero["aoePower"] = ((HERO_BASE_AOE_POWER + redState.get("heroBonusPower")) + L.lmin(90, (tier * 4)))
	redHero["aoeRadius"] = ((HERO_BASE_AOE_RADIUS + redState.get("heroBonusRadius")) + L.lmin(30, (tier * 2)))
	redHero["skillCd"] = L.lmax(9.0, (HERO_SKILL_CD - L.lmin(5, (tier * 0.25))))

func newSlot(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	return {"x": x, "y": y, "building": null, "hp": 0, "maxHp": 0, "spawnTimer": 0, "spawnInterval": 3.0, "isProducing": false, "nextType": "Knight"}

func initSlots(_x1 = null, _x2 = null, _x3 = null):
	World["goldMineSpots"] = {}
	World["blueBasePos"] = {"x": 110, "y": 400}
	World["redBasePos"] = {"x": 1290, "y": 400}
	World["blueMinePos"] = {"x": 120, "y": 175}
	World["redMinePos"] = {"x": 1280, "y": 175}
	World["blueDefenseSpot"] = {"x": 455, "y": 390}
	World["redDefenseSpot"] = {"x": 945, "y": 390}
	World["blueSlots"] = {1: newSlot(235, 230), 2: newSlot(235, 390), 3: newSlot(235, 550), 4: newSlot(360, 310), 5: newSlot(360, 470)}
	World["redSlots"] = {1: newSlot(1165, 230), 2: newSlot(1165, 390), 3: newSlot(1165, 550), 4: newSlot(1040, 310), 5: newSlot(1040, 470)}

func applyMapTableToWorld(data = null, full = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.type_(data) != "table"):
		return false
	if L.t(full):
		var __a5 = {}
		var __a6 = {}
		var __a7 = {}
		var __a8 = {}
		World["trees"] = __a5
		World["rocks"] = __a6
		World["bushes"] = __a7
		World["rivers"] = __a8
		var __a9 = {}
		var __a10 = {}
		var __a11 = {}
		World["ponds"] = __a9
		World["decos"] = __a10
		World["sheepSpots"] = __a11
		var __a12 = {}
		var __a13 = null
		World["cliffs"] = __a12
		World["groundSpec"] = __a13
		var __a14 = null
		var __a15 = 1
		World["bgPath"] = __a14
		World["bgScale"] = __a15
		World["bgPortrait"] = null
		var __a16 = null
		var __a17 = false
		var __a18 = null
		var __a19 = null
		World["bgDotBottom"] = __a16
		World["castleBaked"] = __a17
		World["blueCastleTop"] = __a18
		World["redBarDY"] = __a19
		var __a20 = null
		var __a21 = null
		var __a22 = null
		var __a23 = null
		World["lanePath"] = __a20
		World["laneBridge"] = __a21
		World["laneLen"] = __a22
		World["lanePaths"] = __a23
		World["mapW"] = (data.get("mapW") if L.t(data.get("mapW")) else 1400)
	if L.t(data.get("bgImage")):
		World["bgPath"] = data.get("bgImage")
		World["bgScale"] = (data.get("bgScale") if L.t(data.get("bgScale")) else 1)
	if L.t(data.get("bgPortrait")):
		World["bgPortrait"] = data.get("bgPortrait")
	if L.t(data.get("bgDotBottom")):
		World["bgDotBottom"] = data.get("bgDotBottom")
	if L.t(data.get("castleBaked")):
		World["castleBaked"] = true
		World["blueCastleTop"] = data.get("blueCastleTop")
		World["redBarDY"] = data.get("redBarDY")
	var mkPath = func(src = null, br = null, _x1 = null, _x2 = null, _x3 = null):
		if ((not L.t(src)) or (L.length(src) < 2)):
			return null
		var P = {}
		var acc = 0
		for i in L.ipairs(src):
			var q = src[i]
			if (i > 1):
				acc = (acc + distBetween(P.get((i - 1)).get("x"), P.get((i - 1)).get("y"), q.get("x"), q.get("y")))
			P[i] = {"x": q.get("x"), "y": q.get("y"), "s": acc}
		return {"P": P, "len": acc, "br": br}
	var p1 = mkPath.call(data.get("lanePath"), data.get("laneBridge"))
	if L.t(p1):
		World["lanePaths"] = {1: p1, 2: mkPath.call(data.get("lanePath2"), data.get("laneBridge2"))}
		var __a24 = p1.get("P")
		var __a25 = p1.get("len")
		var __a26 = p1.get("br")
		World["lanePath"] = __a24
		World["laneLen"] = __a25
		World["laneBridge"] = __a26
	if L.t(data.get("blocks")):
		World["cliffs"] = data.get("blocks")
	if L.t(data.get("ground")):
		World["groundSpec"] = data.get("ground")
		World["cliffs"] = TeamArt.cliffRects(data.get("ground"))
	if L.t(data.get("ponds")):
		World["ponds"] = data.get("ponds")
	if L.t(data.get("decos")):
		World["decos"] = data.get("decos")
	if L.t(data.get("sheep")):
		World["sheepSpots"] = data.get("sheep")
	World["tileColor"] = (data.get("tileColor") if L.t(data.get("tileColor")) else 1)
	World["cloudCount"] = (data.get("clouds") if L.t(data.get("clouds")) else 2)
	if L.t(hasValidSpot(data.get("blueBasePos"))):
		World["blueBasePos"] = {"x": data.get("blueBasePos").get("x"), "y": data.get("blueBasePos").get("y")}
	if L.t(hasValidSpot(data.get("redBasePos"))):
		World["redBasePos"] = {"x": data.get("redBasePos").get("x"), "y": data.get("redBasePos").get("y")}
	if L.t(data.get("blueDefenseSpot")):
		World["blueDefenseSpot"] = {"x": data.get("blueDefenseSpot").get("x"), "y": data.get("blueDefenseSpot").get("y")}
	World["blueDefenseSpot2"] = ({"x": data.get("blueDefenseSpot2").get("x"), "y": data.get("blueDefenseSpot2").get("y")} if L.t(data.get("blueDefenseSpot2")) else null)
	World["redDefenseSpot2"] = ({"x": data.get("redDefenseSpot2").get("x"), "y": data.get("redDefenseSpot2").get("y")} if L.t(data.get("redDefenseSpot2")) else null)
	if L.t(data.get("redDefenseSpot")):
		World["redDefenseSpot"] = {"x": data.get("redDefenseSpot").get("x"), "y": data.get("redDefenseSpot").get("y")}
	if L.t(hasValidSpot(data.get("blueMinePos"))):
		World["blueMinePos"] = {"x": data.get("blueMinePos").get("x"), "y": data.get("blueMinePos").get("y")}
	if L.t(hasValidSpot(data.get("redMinePos"))):
		World["redMinePos"] = {"x": data.get("redMinePos").get("x"), "y": data.get("redMinePos").get("y")}
	if ((((not L.t(data.get("blueMinePos"))) and (not L.t(data.get("redMinePos")))) and L.t(data.get("goldMineSpots"))) and L.t(hasValidSpot(data.get("goldMineSpots").get(1)))):
		var pt = data.get("goldMineSpots").get(1)
		var mirrorX = (World.get("mapW") - pt.get("x"))
		if (pt.get("x") <= L.div(World.get("mapW"), 2)):
			World["blueMinePos"] = {"x": pt.get("x"), "y": pt.get("y")}
			World["redMinePos"] = {"x": mirrorX, "y": pt.get("y")}
		else:
			World["redMinePos"] = {"x": pt.get("x"), "y": pt.get("y")}
			World["blueMinePos"] = {"x": mirrorX, "y": pt.get("y")}
	World["goldMineSpots"] = {}
	if L.t(data.get("blueSlots")):
		World["blueSlots"] = {}
		var __it27 = data.get("blueSlots")
		for _u in L.ipairs(__it27):
			var pt_2 = __it27[_u]
			L.tinsert(World.get("blueSlots"), {"x": pt_2.get("x"), "y": pt_2.get("y"), "building": null, "hp": 0, "maxHp": 0, "spawnTimer": 0, "spawnInterval": 3.0, "isProducing": false, "nextType": "Knight"})
	if L.t(data.get("redSlots")):
		World["redSlots"] = {}
		var __it28 = data.get("redSlots")
		for _u_2 in L.ipairs(__it28):
			var pt_3 = __it28[_u_2]
			L.tinsert(World.get("redSlots"), {"x": pt_3.get("x"), "y": pt_3.get("y"), "building": null, "hp": 0, "maxHp": 0, "spawnTimer": 0, "spawnInterval": 3.0, "isProducing": false, "nextType": "Knight"})
	if L.t(data.get("trees")):
		World["trees"] = data.get("trees")
	if L.t(data.get("rocks")):
		World["rocks"] = data.get("rocks")
	if L.t(data.get("bushes")):
		World["bushes"] = data.get("bushes")
	if L.t(data.get("rivers")):
		World["rivers"] = data.get("rivers")
	return true

func countAliveWorkers(team = null, _x1 = null, _x2 = null, _x3 = null):
	var c = 0
	var __it29 = World.get("workers")
	for _u in L.ipairs(__it29):
		var w = __it29[_u]
		if ((w.get("team") == team) and (w.get("hp") > 0)):
			c = (c + 1)
	return c

func getWorkerQueue(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (World.get("blueWorkerRespawnQueue") if (team == "blue") else World.get("redWorkerRespawnQueue"))

func maxWorkers(team = null, _x1 = null, _x2 = null, _x3 = null):
	return World.get("MAX_WORKERS")

func getWorkerCurrentAndTotal(team = null, _x1 = null, _x2 = null, _x3 = null):
	var alive = countAliveWorkers(team)
	var queue = getWorkerQueue(team)
	var total = L.lmin(maxWorkers(team), (alive + L.length(queue)))
	return [alive, total]

func spawnWorker(team = null, offsetX = null, offsetY = null, _x1 = null, _x2 = null, _x3 = null):
	var alive = countAliveWorkers(team)
	var queue = getWorkerQueue(team)
	if ((alive + L.length(queue)) >= maxWorkers(team)):
		return false
	var base = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
	L.tinsert(World.get("workers"), {"team": team, "x": (base.get("x") + (offsetX if L.t(offsetX) else 0)), "y": (base.get("y") + (offsetY if L.t(offsetY) else 0)), "hp": 45, "maxHp": 45, "def": 0, "speed": (L.floor_(((95 * (1 + L.div((MetaSys.getPetBonuses(Account).get("workerSpeedPct") + HB().get("workerSpeedPct")), 100))) + 0.5)) if (team == "blue") else 95), "slowTimer": 0, "burnTimer": 0, "burnDmg": 0, "state": "to_mine", "mineTimer": 0, "mineDuration": World.get("MINE_DURATION"), "carryGold": false, "facing": (1 if (team == "blue") else (-1)), "animTimer": 0, "frame": 1})
	return true

func isWorkerAttackable(w = null, _x1 = null, _x2 = null, _x3 = null):
	return ((w.get("state") != "mining") if (L.t(w) and (w.get("hp") > 0)) else ((w.get("hp") > 0) if L.t(w) else w))

func isWorkerInMine(w = null, _x1 = null, _x2 = null, _x3 = null):
	return (w.get("state") == "mining")

func hitWorkersIn(team = null, x = null, y = null, radius = null, dmg = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	if (dmg <= 0):
		return 0
	var r2 = (radius * radius)
	var __it30 = World.get("workers")
	for _u in L.ipairs(__it30):
		var w = __it30[_u]
		if (((w.get("team") != team) and (w.get("hp") > 0)) and (not L.t(isWorkerInMine(w)))):
			var dx = (w.get("x") - x)
			var dy = (w.get("y") - y)
			if (((dx * dx) + (dy * dy)) <= r2):
				w["hp"] = (w.get("hp") - L.lmax(5, (dmg - (w.get("def") if L.t(w.get("def")) else 0))))
				n = (n + 1)
	return n

func getTeamState(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (blueState if (team == "blue") else redState)

func getEnemyTier(_x1 = null, _x2 = null, _x3 = null):
	if (L.t(World.get("opponent")) and L.t(World.get("opponent").get("tier"))):
		return World.get("opponent").get("tier")
	return L.lmax(0, ((Account.get("aiLevel") - 1) + (Account.get("stage") - 1)))

func winCount(_x1 = null, _x2 = null, _x3 = null):
	return (Account.get("stats").get("wins") if L.t(Account.get("stats")) else 0)

func newbieMatch(_x1 = null, _x2 = null, _x3 = null):
	return (winCount() < NEWBIE_WINS)

func enemyBoostOn(_x1 = null, _x2 = null, _x3 = null):
	return ((not L.t(newbieMatch())) if ((L.t(World.get("opponent")) and L.t(World.get("opponent").get("strong"))) and (not L.t(World.get("tutorialMatch")))) else ((not L.t(World.get("tutorialMatch"))) if (L.t(World.get("opponent")) and L.t(World.get("opponent").get("strong"))) else (World.get("opponent").get("strong") if L.t(World.get("opponent")) else World.get("opponent"))))

func getEnemyMults(_x1 = null, _x2 = null, _x3 = null):
	if L.t(World.get("tutorialMatch")):
		return [0.5, 0.45, 0]
	var tier = getEnemyTier()
	var bo = enemyBoostOn()
	var hpMult = ((1.0 + L.lmin(1.2, (tier * 0.03))) * (ENEMY_BOOST.get("hp") if L.t(bo) else 1))
	var atkMult = ((1.0 + L.lmin(0.9, (tier * 0.025))) * (ENEMY_BOOST.get("atk") if L.t(bo) else 1))
	var defBonus = (L.lmin(5, L.floor_(L.div(tier, 6))) + (ENEMY_BOOST.get("def") if L.t(bo) else 0))
	if L.t(newbieMatch()):
		var k = (0.6 + (0.08 * winCount()))
		if ((Account.get("lossStreak") if L.t(Account.get("lossStreak")) else 0) >= 2):
			k = (k - 0.1)
		var __a31 = (hpMult * k)
		var __a32 = (atkMult * k)
		hpMult = __a31
		atkMult = __a32
	elif (not L.t(bo)):
		var k_2 = (0.8 if (L.t(World.get("opponent")) and L.t(World.get("opponent").get("relief"))) else 0.9)
		var __a33 = (hpMult * k_2)
		var __a34 = (atkMult * k_2)
		hpMult = __a33
		atkMult = __a34
	else:
		var __a35 = (hpMult * 0.95)
		var __a36 = (atkMult * 0.95)
		hpMult = __a35
		atkMult = __a36
	return [hpMult, atkMult, defBonus]

func HB(_x1 = null, _x2 = null, _x3 = null):
	var c = World.get("hbCache")
	if (not L.t(c)):
		c = HeroInv.getHeroBonuses(Account)
		World["hbCache"] = c
	return c

func unitSkillText(uType = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	var sk = UNIT_SKILLS.get(L.k(uType))
	if (not L.t(sk)):
		return ""
	var v = sk.get("vals").get(L.k(L.lmax(1, L.lmin(UNIT_SKILL_MAX, lv))))
	if (uType == "Horseman"):
		return L.format(sk.get("fmt"), [L.tostring(v)])
	if (uType == "Lancer"):
		return L.format(sk.get("fmt"), [v])
	return L.format(sk.get("fmt"), [L.floor_(((v * 100) + 0.5))])

func applyUnitSkill(u = null, lv = null, _x1 = null, _x2 = null, _x3 = null):
	var sk = UNIT_SKILLS.get(L.k(u.get("type")))
	if ((not L.t(sk)) or (lv <= 0)):
		return
	var prev = (u.get("uskillLv") if L.t(u.get("uskillLv")) else 0)
	if (lv <= prev):
		return
	var v = sk.get("vals").get(L.k(L.lmin(UNIT_SKILL_MAX, lv)))
	if (u.get("type") == "Knight"):
		u["blockChance"] = (u.get("blockBase") + v)
	elif (u.get("type") == "Lancer"):
		u["areaTargets"] = ((u.get("baseArea") if L.t(u.get("baseArea")) else 1) + v)
		u["atk"] = (u.get("atk") + (3 * (lv - prev)))
	elif (u.get("type") == "Swordsman"):
		u["critChance"] = ((u.get("baseCrit") if L.t(u.get("baseCrit")) else 0) + v)
	elif (u.get("type") == "Horseman"):
		u["chargeMult"] = L.lmax(u.get("chargeMult"), v)
	elif (u.get("type") == "Berserker"):
		u["lifesteal"] = (u.get("lifeBase") + v)
	u["uskillLv"] = lv

func spawnUnit(team = null, unitType = null, customX = null, customY = null, ownerSlot = null, isSummon = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var heroId = ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if (team == "blue") else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))
	var spec = HeroRoster.getUnitSpec(heroId, unitType)
	var basePos = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
	var spawnX = (customX if L.t(customX) else (basePos.get("x") + (110 if (team == "blue") else (-110))))
	var spawnY = (customY if L.t(customY) else (basePos.get("y") + L.random((-40), 40)))
	if (L.t(ownerSlot) and (not L.t(isSummon))):
		SFX.play("spawn", null, (1.0 if (team == "blue") else 0.6))
	var hpMult = 1.0
	var atkMult = 1.0
	var defTier = 0
	if (team == "red"):
		var __m37 = getEnemyMults()
		hpMult = (__m37[0] if __m37.size() > 0 else null)
		atkMult = (__m37[1] if __m37.size() > 1 else null)
		defTier = (__m37[2] if __m37.size() > 2 else null)
	var hp = L.floor_((spec.get("hp") * hpMult))
	var atk = L.floor_(((spec.get("atk") * atkMult) + 0.5))
	var def = (spec.get("def") + defTier)
	var range_ = spec.get("range")
	var areaTargets = spec.get("area")
	var atkSpeed = (spec.get("atkSpeed") * (World.get("ATK_INTERVAL_MULT") if L.t(World.get("ATK_INTERVAL_MULT")) else 1))
	var speed = (spec.get("speed") * (World.get("UNIT_SPEED_SCALE") if L.t(World.get("UNIT_SPEED_SCALE")) else 1))
	var color = spec.get("color")
	var line = (HeroRoster.CLASS_LINE.get(L.k(unitType)) if L.t(HeroRoster.CLASS_LINE) else HeroRoster.CLASS_LINE)
	var canHitAir = spec.get("canHitAir")
	var isAir = spec.get("isAir")
	var bt = BT.call(unitType)
	var ex = HeroRoster.EX_BY_ID.get(L.k(unitType))
	if ((line == "warrior") or (line == "lancer")):
		atk = (atk + st.get("knightBonusAtk"))
		def = (def + st.get("knightBonusDef"))
	elif (bt == "Archer"):
		atk = (atk + st.get("archerBonusAtk"))
		range_ = (spec.get("range") * st.get("archerRangeMult"))
		areaTargets = (3 if (st.get("archerAreaMult") > 1.0) else areaTargets)
	elif (bt == "Mage"):
		atk = (atk + st.get("mageBonusAtk"))
		range_ = (range_ + st.get("mageBonusRange"))
		areaTargets = (areaTargets + st.get("mageBonusArea"))
		if (st.get("mageElement") == "wind"):
			atk = ((atk + 8) + st.get("windPowerBonus"))
			range_ = (range_ + 45)
			areaTargets = (areaTargets + 1)
			if (not L.t(ex)):
				color = {1: 0.58, 2: 0.9, 3: 0.93}
		elif (st.get("mageElement") == "fire"):
			if (not L.t(ex)):
				color = {1: 0.99, 2: 0.39, 3: 0.28}
		elif (st.get("mageElement") == "ice"):
			if (not L.t(ex)):
				color = {1: 0.54, 2: 0.84, 3: 0.93}
	elif (unitType == "GrandMaster"):
		atk = (atk + st.get("gmBonusAtk"))
		def = (def + st.get("gmBonusDef"))
	elif (line == "griffin"):
		atk = (atk + st.get("griffinBonusAtk"))
		range_ = (range_ + st.get("griffinBonusRange"))
		areaTargets = L.lmin(3, st.get("griffinAreaTargets"))
	var unitLv = L.lmax(1, L.lmin(20, (1 + L.floor_(L.div(getEnemyTier(), 2)))))
	var baseCrit = 0
	var critMult = 1.5
	var tLife = 0
	var tReflect = 0
	var tHeal = 0
	var pt = null
	if (team == "blue"):
		var ub = HeroInv.getUnitBonuses(Account, unitType)
		var pb = MetaSys.getPetBonuses(Account)
		var pHp = pb.get("armyHpPct")
		var pAtk = pb.get("armyAtkPct")
		if ((line == "warrior") or (line == "lancer")):
			pHp = (pHp + pb.get("meleeHpPct"))
			pAtk = (pAtk + pb.get("meleeAtkPct"))
		elif ((bt == "Archer") or (line == "griffin")):
			pAtk = (pAtk + pb.get("rangedAtkPct"))
		elif (bt == "Mage"):
			pAtk = (pAtk + pb.get("mageAtkPct"))
		if (bt == "Archer"):
			range_ = (range_ * (1 + L.div(pb.get("archerRangePct"), 100)))
		hp = L.floor_(((hp * (ub.get("hpMult") + L.div(pHp, 100))) + 0.5))
		atk = L.floor_((((atk + ub.get("atkBonus")) * (ub.get("atkMult") + L.div(pAtk, 100))) + 0.5))
		def = ((def + ub.get("defBonus")) + pb.get("armyDef"))
		if ((pb.get("defPct") if L.t(pb.get("defPct")) else 0) > 0):
			def = (def + L.lmax(1, L.floor_((L.div((def * pb.get("defPct")), 100) + 0.5))))
		var bId = ("barracks" if ((line == "warrior") or (line == "lancer")) else ("archery" if (bt == "Archer") else ("mage_tower" if (bt == "Mage") else ("griffin_nest" if (line == "griffin") else null))))
		if L.t(bId):
			var __m = ArmyUI.buildingMult(Account, bId)
			var _u = __m[0] if __m.size() > 0 else null
			var bAtk = __m[1] if __m.size() > 1 else null
			atk = L.floor_(((atk * bAtk) + 0.5))
		unitLv = (ub.get("level") if L.t(ub.get("level")) else 1)
		var hb = HB()
		baseCrit = L.div((hb.get("critChance") if L.t(hb.get("critChance")) else 0), 100)
		critMult = (1.5 + L.div((hb.get("critDmgPct") if L.t(hb.get("critDmgPct")) else 0), 100))
		tLife = L.div((hb.get("lifestealPct") if L.t(hb.get("lifestealPct")) else 0), 100)
		tReflect = L.div((hb.get("reflectPct") if L.t(hb.get("reflectPct")) else 0), 100)
		tHeal = L.div((hb.get("healPct") if L.t(hb.get("healPct")) else 0), 100)
		var tAtk = 0
		var tHp = 0
		if ((line == "warrior") or (line == "lancer")):
			tAtk = (tAtk + hb.get("meleeAtkPct"))
			tHp = (tHp + hb.get("meleeHpPct"))
		if (bt == "Archer"):
			tAtk = (tAtk + hb.get("archerAtkPct"))
		if (bt == "Mage"):
			tAtk = (tAtk + hb.get("mageAtkPct"))
		if (unitType == "Special2"):
			tAtk = (tAtk + hb.get("siegeAtkPct"))
		if L.t(isAir):
			tHp = (tHp + hb.get("airHpPct"))
		if (range_ >= 100):
			range_ = (range_ * (1 + L.div(hb.get("rangedRangePct"), 100)))
		hp = L.floor_(((hp * (1 + L.div(tHp, 100))) + 0.5))
		atk = L.floor_(((atk * (1 + L.div(tAtk, 100))) + 0.5))
		speed = (speed * (1 + L.div(hb.get("unitSpeedPct"), 100)))
		pt = ub.get("perks")
	else:
		var myProg = (Account.get("unitProgress").get(L.k(unitType)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
		var myLv = (myProg.get("level") if L.t(myProg) else 1)
		if (unitType == "King"):
			myLv = (Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1)
		var catU = UnitCatalog.get_(unitType)
		if (L.t(catU) and (catU.get("race") != "human")):
			var sum = 0
			var n = 0
			var __it38 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
			for _u_2 in L.ipairs(__it38):
				var did = __it38[_u_2]
				var dp = (Account.get("unitProgress").get(L.k(did)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
				if ((did != "") and L.t(dp)):
					sum = (sum + (dp.get("level") if L.t(dp.get("level")) else 1))
					n = (n + 1)
			if (n > 0):
				myLv = (L.lmax(1, L.floor_((L.div(sum, n) + 0.5))) + 1)
		if L.t(World.get("tutorialMatch")):
			unitLv = 1
		else:
			unitLv = (myLv + (ENEMY_BOOST.get("unitLv") if L.t(enemyBoostOn()) else 0))
		var ls = HeroInv.levelStats(unitType, unitLv)
		unitLv = ls.get("level")
		hp = L.floor_(((hp * ls.get("hpMult")) + 0.5))
		atk = L.floor_((((atk + ls.get("atkBonus")) * ls.get("atkMult")) + 0.5))
		def = (def + ls.get("defBonus"))
		pt = ls.get("perks")
	if L.t(pt):
		atkSpeed = L.div(atkSpeed, (1 + pt.get("aspd")))
		range_ = (range_ * (1 + pt.get("range")))
		areaTargets = (areaTargets + pt.get("area"))
		speed = (speed * (1 + pt.get("speed")))
		baseCrit = (baseCrit + pt.get("crit"))
	var rb = {}
	if ((L.t(World.get("raceCounts")) and L.t(World.get("raceCounts").get(L.k(team)))) and L.t(UnitCatalog.get_(unitType))):
		rb = RaceSyn.bonus(World.get("raceCounts").get(L.k(team)), RaceSyn.raceOf(unitType))
	if L.t(rb.get("hp")):
		hp = L.floor_(((hp * (1 + rb.get("hp"))) + 0.5))
	if L.t(rb.get("def")):
		def = (def + rb.get("def"))
	if L.t(rb.get("aspd")):
		atkSpeed = L.div(atkSpeed, (1 + rb.get("aspd")))
	if L.t(rb.get("speed")):
		speed = (speed * (1 + rb.get("speed")))
	if L.t(rb.get("range")):
		range_ = (range_ * (1 + rb.get("range")))
	if L.t(rb.get("atk")):
		atk = L.floor_(((atk * (1 + rb.get("atk"))) + 0.5))
	var synergy = false
	if (L.t(ex) and (ex.get("hero") == heroId)):
		synergy = true
		atk = L.floor_(((atk * (1 + HeroRoster.SYNERGY_ATK)) + 0.5))
	L.tinsert(World.get("units"), {"team": team, "type": unitType, "heroId": heroId, "displayName": spec.get("name"), "mark": spec.get("mark"), "trait": spec.get("trait"), "isAir": isAir, "canHitAir": canHitAir, "ownerSlot": ownerSlot, "isSummon": (isSummon if L.t(isSummon) else false), "line": line, "baseRange": spec.get("range"), "x": spawnX, "y": spawnY, "hp": hp, "maxHp": hp, "atk": atk, "def": def, "range": (L.floor_((range_ * 1.5)) if (L.t(World.get("lanePath")) and (range_ < 70)) else range_), "areaTargets": areaTargets, "atkSpeed": atkSpeed, "atkTimer": 0, "speed": speed, "slowTimer": 0, "burnTimer": 0, "burnDmg": 0, "frenzyTimer": 0, "weakenTimer": 0, "color": color, "lv": unitLv, "bobOffset": (L.random() * 6), "baseArea": areaTargets, "baseCrit": baseCrit, "critChance": baseCrit, "critMult": critMult, "blockBase": (pt.get("block") if L.t(pt) else 0), "blockChance": (pt.get("block") if L.t(pt) else 0), "chargeMult": (pt.get("charge") if L.t(pt) else 0), "chargeCd": 0, "lifeBase": (((pt.get("lifesteal") if L.t(pt) else 0) + tLife) + (rb.get("life") if L.t(rb.get("life")) else 0)), "lifesteal": (((pt.get("lifesteal") if L.t(pt) else 0) + tLife) + (rb.get("life") if L.t(rb.get("life")) else 0)), "raceSlow": (rb.get("slow") if L.t(rb.get("slow")) else 0), "reflect": ((pt.get("reflect") if L.t(pt) else 0) + tReflect), "stunChance": (pt.get("stun") if L.t(pt) else 0), "burnOnHit": (pt.get("burn") if L.t(pt) else 0), "airDmgMult": (1 + (pt.get("air") if L.t(pt) else 0)), "bldDmgMult": (1 + (pt.get("bld") if L.t(pt) else 0)), "lastStand": (pt.get("laststand") if L.t(pt) else 0), "regen": (pt.get("regen") if L.t(pt) else 0), "healMult": ((1 + (pt.get("heal") if L.t(pt) else 0)) + tHeal), "lane": 0, "petLv": 0, "laneY": spawnY, "rallyT": 0, "retreatT": 0, "retreated": false, "kiteT": 0, "elemFx": "", "elemFxT": 0, "dustT": 0, "uskillLv": 0, "castAnimT": 0, "castAnimDur": 0.9, "shoutT": 0, "shoutText": "", "headY": (spawnY - 60)})
	var nu = World.get("units").get(L.length(World.get("units")))
	if L.t(ex):
		nu["exUnit"] = true
		nu["synergy"] = synergy
		nu["artKind"] = unitType
		if L.t(ex.get("charge")):
			nu["chargeMult"] = L.lmax(nu.get("chargeMult"), ex.get("charge"))
		if L.t(ex.get("lifesteal")):
			nu["lifeBase"] = (nu.get("lifeBase") + ex.get("lifesteal"))
			nu["lifesteal"] = (nu.get("lifesteal") + ex.get("lifesteal"))
		if L.t(ex.get("stun")):
			nu["stunChance"] = (nu.get("stunChance") + ex.get("stun"))
		if L.t(ex.get("healPulse")):
			nu["healPulse"] = ex.get("healPulse")
			nu["healPulseT"] = 1.5
		if L.t(ex.get("proj")):
			nu["projKind"] = ex.get("proj")
			nu["projTint"] = ex.get("tint")
	if (unitType == "King"):
		var hdef = HeroRoster.getHero(heroId)
		nu["heroAura"] = (hdef.get("aura") if L.t(hdef.get("aura")) else "king")
		nu["heroColor"] = (hdef.get("color") if L.t(hdef.get("color")) else {1: 1.0, 2: 0.84, 3: 0.36})
		if (heroId != "human"):
			nu["artKind"] = ("hero_" + L.tostring(heroId))
	if ((not L.t(nu.get("artKind"))) and L.t(UnitCatalog.get_(unitType))):
		var grade = 1
		if (team == "blue"):
			grade = CardGrade.of(Account, unitType)
		nu["artKind"] = UnitCatalog.artKind(unitType, grade)
	assignLane(nu)
	var slv = (st.get("uskill").get(L.k(unitType)) if L.t(st.get("uskill").get(L.k(unitType))) else 0)
	if (slv > 0):
		applyUnitSkill(nu, slv)

func countAliveLine(slot = null, line = null, _x1 = null, _x2 = null, _x3 = null):
	var c = 0
	var __it39 = World.get("units")
	for _u in L.ipairs(__it39):
		var u = __it39[_u]
		if (((u.get("ownerSlot") == slot) and (u.get("hp") > 0)) and (u.get("line") == line)):
			c = (c + 1)
	return c

func fwdY(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (1 if (team == "blue") else (-1))

func findKing(team = null, _x1 = null, _x2 = null, _x3 = null):
	var __it40 = World.get("units")
	for _u in L.ipairs(__it40):
		var u = __it40[_u]
		if (((u.get("team") == team) and (u.get("type") == "King")) and (u.get("hp") > 0)):
			return u
	return null

func countAliveUnitsForSlotAndType(slot = null, unitType = null, _x1 = null, _x2 = null, _x3 = null):
	var c = 0
	var __it41 = World.get("units")
	for _u in L.ipairs(__it41):
		var u = __it41[_u]
		if (((u.get("ownerSlot") == slot) and (u.get("hp") > 0)) and ((not L.t(unitType)) or (u.get("type") == unitType))):
			c = (c + 1)
	return c

func countBuildings(team = null, _x1 = null, _x2 = null, _x3 = null):
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	var c = 0
	for _u in L.ipairs(slots):
		var s = slots[_u]
		if ((L.t(s.get("building")) and (s.get("building") != "defense_tower")) and (s.get("hp") > 0)):
			c = (c + 1)
	return c

func getMaxBuildings(team = null, _x1 = null, _x2 = null, _x3 = null):
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	var n = 0
	for _u in L.ipairs(slots):
		var s = slots[_u]
		if (s.get("building") != "defense_tower"):
			n = (n + 1)
	return L.lmin(World.get("MAX_BUILDINGS"), n)

func slotScore(buildingType = null, slot = null, base = null, _x1 = null, _x2 = null, _x3 = null):
	var dist = abs((slot.get("x") - base.get("x")))
	var edge = abs((slot.get("y") - base.get("y")))
	if (buildingType == "barracks"):
		return ((-dist) + (edge * 0.1))
	elif (buildingType == "archery"):
		return (dist + (edge * 0.3))
	elif (buildingType == "mage_tower"):
		return ((dist + (edge * 0.15)) + 5)
	elif (buildingType == "griffin_nest"):
		return (((-edge) * 2) + (dist * 0.3))
	return null

func findSlotFor(slots = null, buildingType = null, _x1 = null, _x2 = null, _x3 = null):
	var base = (World.get("redBasePos") if (slots == World.get("redSlots")) else World.get("blueBasePos"))
	var best = null
	var bestS = null
	for i in range(1, int(L.length(slots)) + 1):
		if (not L.t(slots.get(i).get("building"))):
			var sc = slotScore(buildingType, slots.get(i), base)
			if (sc == null):
				return slots.get(i)
			if ((bestS == null) or (sc < bestS)):
				var __a42 = slots.get(i)
				var __a43 = sc
				best = __a42
				bestS = __a43
	return best

func findAnyEmptySlot(slots = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(L.length(slots)) + 1):
		if (not L.t(slots.get(i).get("building"))):
			return slots.get(i)
	return null

func buildOnSlot(slot = null, buildingType = null, _x1 = null, _x2 = null, _x3 = null):
	var maxHp = (World.get("BUILDING_HP").get(L.k(buildingType)) if L.t(World.get("BUILDING_HP").get(L.k(buildingType))) else 800)
	var __it44 = World.get("blueSlots")
	for _u in L.ipairs(__it44):
		var bs = __it44[_u]
		if (bs == slot):
			maxHp = L.floor_((((maxHp * ArmyUI.buildingMult(Account, buildingType)[0]) * (1 + L.div(HB().get("bldHpPct"), 100))) + 0.5))
	slot["building"] = buildingType
	slot["hp"] = maxHp
	slot["maxHp"] = maxHp
	slot["spawnTimer"] = 0
	slot["spawnInterval"] = 3.0
	slot["isProducing"] = false
	slot["knightSpawnTimer"] = 0
	slot["knightSpawnInterval"] = 3.0
	slot["isProducingKnight"] = false
	slot["archerSpawnTimer"] = 0
	slot["archerSpawnInterval"] = 3.0
	slot["isProducingArcher"] = false
	slot["nextType"] = "Knight"

func spawnPopup(x = null, y = null, text = null, color = null, _x1 = null, _x2 = null, _x3 = null):
	L.tinsert(World.get("popups"), {"x": x, "y": y, "text": text, "color": color, "timer": 1.2})

func countUnits(team = null, _x1 = null, _x2 = null, _x3 = null):
	var c = 0
	var __it45 = World.get("units")
	for _u in L.ipairs(__it45):
		var u = __it45[_u]
		if ((u.get("team") == team) and (u.get("hp") > 0)):
			c = (c + 1)
	return c

func resetGame(targetPhase = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyUI.result = null
	World["paused"] = false
	var __a46 = null
	var __a47 = null
	World["myEmote"] = __a46
	World["oppEmote"] = __a47
	UI["emoteOpen"] = false
	World["deck"] = {}
	World["deckCd"] = {}
	World["heroShouts"] = {}
	var oldSkills = (Account.get("skillDeck") if L.t(Account.get("skillDeck")) else {})
	if L.t(ClashMode.on):
		oldSkills = {}
	for _u in L.ipairs(oldSkills):
		var sid = oldSkills[_u]
		var sd = ArmyUI.skillById(sid)
		if L.t(sd):
			L.tinsert(World.get("deck"), sid)
			if (sd.get("cd") > 0):
				World.get("deckCd")[L.k(sid)] = sd.get("cd")
	var nextPhase = (targetPhase if L.t(targetPhase) else "prep")
	if (nextPhase != "title"):
		HeroInv.closeScreen()
		MetaSys.close()
	syncWindowOrientationForPhase(nextPhase)
	World["gameTimer"] = 300
	World["spawnEnabled"] = true
	World["gamePhase"] = nextPhase
	World["winner"] = null
	World["heroDeathAnim"] = {"active": false, "team": null, "timer": 0, "duration": 1.4}
	World["blueBaseHp"] = World.get("BASE_HP_MAIN")
	World["redBaseHp"] = World.get("BASE_HP_MAIN")
	World["blueGold"] = World.get("START_GOLD")
	World["redGold"] = World.get("START_GOLD")
	World["blueWorkerProduceTimer"] = World.get("WORKER_AUTO_PRODUCE_INTERVAL")
	World["redWorkerProduceTimer"] = World.get("WORKER_AUTO_PRODUCE_INTERVAL")
	World["blueAiTimer"] = 1.6
	World["redAiTimer"] = 2.2
	if (L.t(World.get("tutorialMatch")) or L.t(newbieMatch())):
		World["redHeroId"] = "human"
	else:
		World["redHeroId"] = HeroRoster.ORDER.get(L.k(L.random(1, L.length(HeroRoster.ORDER))))
	refreshTeamColors()
	World["projectiles"] = {}
	World["spriteFx"] = {}
	PxFx.clear_()
	World["buff"] = {"blue": {}, "red": {}}
	World["curses"] = {}
	World["summonFx"] = {}
	World["camX"] = 0
	UI["settingsModalOpen"] = false
	UI["surrenderConfirmOpen"] = false
	UI["choiceModalOpen"] = false
	UI["elementModalOpen"] = false
	UI["elementSkillModalOpen"] = false
	UI["currentChoices"] = {}
	UI.get("drawBanner")["timer"] = 0
	World["blueWorkerRespawnQueue"] = {}
	World["redWorkerRespawnQueue"] = {}
	World["workers"] = {}
	World["units"] = {}
	World["popups"] = {}
	World["attackLines"] = {}
	World["areaEffects"] = {}
	blueState = newTeamState()
	redState = newTeamState()
	ArmyUI.applyDeck(Account, blueState)
	ArmyUI.applyRandomDeck(redState, getEnemyTier(), ((newbieMatch() if L.t(newbieMatch()) else (not L.t(Account.get("tutMatchDone")))) if L.t((newbieMatch() if L.t(newbieMatch()) else (not L.t(Account.get("tutMatchDone"))))) else ((getEnemyTier() < 4) if (L.t(World.get("opponent")) and (not L.t(World.get("opponent").get("strong")))) else ((not L.t(World.get("opponent").get("strong"))) if L.t(World.get("opponent")) else World.get("opponent")))), World.get("redHeroId"))
	hero = {"x": 430, "y": 400, "speed": 260, "facing": 1, "isMoving": false, "level": 1, "aoePower": HERO_BASE_AOE_POWER, "aoeRadius": HERO_BASE_AOE_RADIUS, "skillCd": HERO_SKILL_CD, "skillTimer": HERO_SKILL_CD, "targetingMode": false}
	redHero = {"x": 970, "y": 400, "facing": (-1), "level": 1, "aoePower": HERO_BASE_AOE_POWER, "aoeRadius": HERO_BASE_AOE_RADIUS, "skillCd": HERO_SKILL_CD, "skillTimer": 5.0}
	syncHeroStats()
	initSlots()
	var mapIndex = (World.get("opponent").get("mapIndex") if L.t(World.get("opponent")) else StageMaps.indexForStage(Account.get("stage")))
	var stageMap = (StageMaps.load_(mapIndex) if L.t(StageMaps.load_(mapIndex)) else StageMaps.load_(1))
	World["weather"] = StageMaps.weatherFor(mapIndex)
	World["mapInfo"] = stageMap
	if L.t(stageMap):
		applyMapTableToWorld(stageMap, true)
	World["tutorialMatch"] = (not L.t(Account.get("tutMatchDone")))
	if (L.t(World.get("tutorialMatch")) and L.t(World.get("opponent"))):
		World.get("opponent")["strong"] = false
	var mi = ({} if (L.t(World.get("opponent")) and (not L.t(World.get("opponent").get("strong")))) else (World.get("mapInfo") if L.t(World.get("mapInfo")) else {}))
	World["hbCache"] = null
	World["blueGold"] = ((World.get("blueGold") + (mi.get("playerGoldBonus") if L.t(mi.get("playerGoldBonus")) else 0)) + (HB().get("startGold") if L.t(HB().get("startGold")) else 0))
	World["redGold"] = L.lmax(0, ((World.get("redGold") + L.lmin(0, (mi.get("enemyGoldBonus") if L.t(mi.get("enemyGoldBonus")) else 0))) + (ENEMY_BOOST.get("startGold") if L.t(enemyBoostOn()) else 0)))
	if L.t(World.get("tutorialMatch")):
		World["redGold"] = L.lmax(30, (World.get("redGold") - 80))
	if (L.t(World.get("opponent")) and (not L.t(World.get("opponent").get("strong")))):
		World["redGold"] = L.lmax(60, (World.get("redGold") - 20))
	World["baseHpMax"] = {"blue": L.floor_((((World.get("BASE_HP_MAIN") * ArmyUI.buildingMult(Account, "castle")[0]) * (1 + L.div((MetaSys.getPetBonuses(Account).get("bldHpPct") + HB().get("bldHpPct")), 100))) + 0.5)), "red": L.floor_(((((World.get("BASE_HP_MAIN") * BuildingUp.mult(BuildingUp.level(Account, "castle"))) * (mi.get("enemyBaseHpMult") if L.t(mi.get("enemyBaseHpMult")) else 1.0)) * (0.6 if L.t(World.get("tutorialMatch")) else (ENEMY_BOOST.get("baseHp") if L.t(enemyBoostOn()) else 1))) + 0.5))}
	World["blueBaseHp"] = World.get("baseHpMax").get("blue")
	World["redBaseHp"] = World.get("baseHpMax").get("red")
	World["sheep"] = {}
	var __it48 = (World.get("sheepSpots") if L.t(World.get("sheepSpots")) else {})
	for i in L.ipairs(__it48):
		var sp = __it48[i]
		L.tinsert(World.get("sheep"), {"x": sp.get("x"), "y": sp.get("y"), "hx": sp.get("x"), "hy": sp.get("y"), "tx": sp.get("x"), "ty": sp.get("y"), "state": "grass", "t": (L.random() * 3), "seed": (i * 0.37), "facing": (1 if (L.mod(i, 2) == 0) else (-1))})
	World["clouds"] = {}
	for i_2 in range(1, int((World.get("cloudCount") if L.t(World.get("cloudCount")) else 2)) + 1):
		L.tinsert(World.get("clouds"), {"x": L.random((-300), World.get("mapW")), "y": L.random(80, (World.get("mapH") - 160)), "v": (10 + (L.random() * 14)), "kind": L.random(1, 8), "s": (0.55 + (L.random() * 0.45))})
	buildNavGrid()
	var __a49 = (World.get("blueBasePos").get("x") + 70)
	var __a50 = World.get("blueBasePos").get("y")
	hero["x"] = __a49
	hero["y"] = __a50
	var __a51 = (World.get("redBasePos").get("x") - 70)
	var __a52 = World.get("redBasePos").get("y")
	redHero["x"] = __a51
	redHero["y"] = __a52
	if (((nextPhase == "prep") and L.t(World.get("mapInfo"))) and L.t(World.get("mapInfo").get("name"))):
		var mi2 = World.get("mapInfo")
		var opp = World.get("opponent")
		UI.get("drawBanner")["text"] = (L.tostring((("VS " + L.tostring(opp.get("name")) + "  ·  ") if L.t(opp) else "")) + L.tostring(mi2.get("name")) + "  ·  날씨: " + L.tostring((StageMaps.WEATHER_LABEL.get(L.k(World.get("weather"))) if L.t(StageMaps.WEATHER_LABEL.get(L.k(World.get("weather")))) else "맑음")))
		UI.get("drawBanner")["color"] = (StageMaps.DIFF_COLOR.get(L.k(mi2.get("difficulty"))) if L.t(StageMaps.DIFF_COLOR.get(L.k(mi2.get("difficulty")))) else {1: 1, 2: 1, 3: 1})
		UI.get("drawBanner")["timer"] = 4.0
	if (nextPhase == "prep"):
		var dark = 0
		if ((L.t(World.get("opponent")) and L.t(World.get("opponent").get("strong"))) and (not L.t(World.get("tutorialMatch")))):
			dark = (dark + 1)
		if (L.t(World.get("mapInfo")) and (World.get("mapInfo").get("difficulty") == "hard")):
			dark = (dark + 1)
		SFX.pickBattleTrack(dark)
	World["redExtraWorkerAt"] = null
	clashSetup()
	var __a53 = 0
	var __a54 = 0
	var __a55 = {}
	World["shake"] = __a53
	World["hitstop"] = __a54
	World["dmgNums"] = __a55
	var __a56 = 0
	var __a57 = 0
	World["critJoltCd"] = __a56
	World["critSfxCd"] = __a57
	if L.t(World.get("critFx")):
		var __it58 = World.get("critFx")
		for _u_2 in L.ipairs(__it58):
			var cf = __it58[_u_2]
			cf["on"] = false
	World["baseHitT"] = {"blue": 0, "red": 0}
	if L.t(initWeather):
		initWeather()

func beginMatchEnd(winningTeam = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") == "gameover") or (World.get("gamePhase") == "dying")):
		return
	World["winner"] = winningTeam
	World["gamePhase"] = "dying"
	Haptics.play(("win" if (winningTeam == "BLUE") else "lose"))
	if L.t(World.get("tutorialMatch")):
		Account["tutMatchDone"] = true
	if (winningTeam == "BLUE"):
		Account["lossStreak"] = 0
	else:
		Account["lossStreak"] = ((Account.get("lossStreak") if L.t(Account.get("lossStreak")) else 0) + 1)
	UI["surrenderConfirmOpen"] = false
	UI["choiceModalOpen"] = false
	UI["elementModalOpen"] = false
	UI["elementSkillModalOpen"] = false
	hero["targetingMode"] = false
	World["aimSkill"] = null
	World.get("heroDeathAnim")["active"] = true
	World.get("heroDeathAnim")["team"] = ("red" if (winningTeam == "BLUE") else "blue")
	World.get("heroDeathAnim")["timer"] = 0
	var playedStage = Account.get("stage")
	var tierR = getEnemyTier()
	var strongR = (World.get("opponent").get("strong") if L.t(World.get("opponent")) else World.get("opponent"))
	World["lastResult"] = {"win": (winningTeam == "BLUE"), "stage": playedStage, "gold": 0, "exp": 0, "gems": 0, "newStage": false}
	Account["matchStats"] = (Account.get("matchStats") if L.t(Account.get("matchStats")) else {"wins": 0, "losses": 0})
	if (winningTeam == "BLUE"):
		Account.get("matchStats")["wins"] = (Account.get("matchStats").get("wins") + 1)
	else:
		Account.get("matchStats")["losses"] = (Account.get("matchStats").get("losses") + 1)
	if (winningTeam == "BLUE"):
		var goldGain = ((150 + (tierR * 12)) + (80 if L.t(strongR) else 0))
		var expGain = ((25 + (tierR * 2)) + (10 if L.t(strongR) else 0))
		Account["exp"] = (Account.get("exp") + expGain)
		Account["gold"] = (Account.get("gold") + goldGain)
		Account["gems"] = (Account.get("gems") + 3)
		MetaSys.recordEvent(Account, "wins", 1)
		var newHero = HeroRoster.refreshUnlocks(Account)
		if L.t(newHero):
			LobbyUI.toast(("새 영웅 해금! [" + L.tostring(newHero.get("name")) + "] 전용 유닛 합류: " + L.tostring(HeroRoster.exclusiveNames(newHero.get("id")))))
		var newStage = L.lmin(30, (1 + L.floor_(L.div(winCount(), 3))))
		if (newStage > (Account.get("stage") if L.t(Account.get("stage")) else 1)):
			Account["stage"] = newStage
			Account["maxStage"] = L.lmax((Account.get("maxStage") if L.t(Account.get("maxStage")) else 1), newStage)
		var __a59 = goldGain
		var __a60 = expGain
		var __a61 = 3
		World.get("lastResult")["gold"] = __a59
		World.get("lastResult")["exp"] = __a60
		World.get("lastResult")["gems"] = __a61
		SFX.play("win")
	else:
		Account["exp"] = (Account.get("exp") + 8)
		Account["gold"] = (Account.get("gold") + 40)
		var __a62 = 40
		var __a63 = 8
		World.get("lastResult")["gold"] = __a62
		World.get("lastResult")["exp"] = __a63
		SFX.play("lose")
	while (Account.get("exp") >= Account.get("maxExp")):
		Account["exp"] = (Account.get("exp") - Account.get("maxExp"))
		Account["level"] = (Account.get("level") + 1)
		Account["maxExp"] = (Account.get("maxExp") + 20)
	var res = LobbyUI.applyMatchResult(Account, (winningTeam == "BLUE"), strongR, World.get("lastResult").get("gold"))
	if (winningTeam == "BLUE"):
		res["building"] = {"name": "건물 진화 자금", "n": 300}
		Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + 300)
	World["pendingResult"] = res
	SaveSystem.save(Account)

func openSurrenderConfirm(_x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") == "gameover") or (World.get("gamePhase") == "dying")):
		return
	UI["surrenderConfirmOpen"] = true
	hero["targetingMode"] = false
	World["aimSkill"] = null

func getElementDetailCards(st = null, element = null, _x1 = null, _x2 = null, _x3 = null):
	var allCards = null
	if (element == "fire"):
		allCards = {1: {"id": "fire_dot_up", "title": "작열 화상 강화 (100G)", "desc": "교전 시 화상 지속 피해\n초당 +6 추가", "color": {1: 0.98, 2: 0.37, 3: 0.27}}, 2: {"id": "fire_burst_up", "title": "폭발 잉걸불 (100G)", "desc": "교전 마법 공격력 +10\n화상 피해 초당 +4", "color": {1: 0.89, 2: 0.55, 3: 0.22}}, 3: {"id": "fire_inferno_mark", "title": "연쇄 작열 (100G)", "desc": "화상 지속 피해 초당 +5\n마법사 공격력 +6", "color": {1: 0.9, 2: 0.3, 3: 0.23}}}
	elif (element == "ice"):
		allCards = {1: {"id": "ice_slow_up", "title": "빙결 한파 강화 (100G)", "desc": "교전 시 이동·공격속도\n둔화 비율 추가 상승", "color": {1: 0.52, 2: 0.83, 3: 0.93}}, 2: {"id": "ice_chill_area", "title": "서리 파동 (100G)", "desc": "둔화 효율 +8%\n교전 마법 공격력 +8", "color": {1: 0.62, 2: 0.89, 3: 0.96}}, 3: {"id": "ice_deep_freeze", "title": "혹한 결빙 (100G)", "desc": "둔화 효율 +10%\n마법사 공격력 +6", "color": {1: 0.34, 2: 0.7, 3: 0.9}}}
	else:
		allCards = {1: {"id": "wind_gale_power", "title": "질풍 공격 강화 (100G)", "desc": "교전 바람 마법\n공격력 +10 강화", "color": {1: 0.55, 2: 0.87, 3: 0.58}}, 2: {"id": "wind_storm_range", "title": "폭풍 사거리·범위 (100G)", "desc": "사정거리 +25 / 범위 +1\n바람 위력 +5", "color": {1: 0.6, 2: 0.91, 3: 0.62}}, 3: {"id": "wind_tempest_burst", "title": "선풍 돌격 (100G)", "desc": "바람 마법 공격력 +8\n다중 타격 범위 +1", "color": {1: 0.46, 2: 0.79, 3: 0.5}}}
	var result = {}
	for _u in L.ipairs(allCards):
		var card = allCards[_u]
		var alreadyLearned = (st.get("learnedElementSkills").get(L.k(card.get("id"))) if (L.t(st) and L.t(st.get("learnedElementSkills"))) else (st.get("learnedElementSkills") if L.t(st) else st))
		if (not L.t(alreadyLearned)):
			L.tinsert(result, card)
	return result

func getChoiceCost(choiceId = null, team = null, _x1 = null, _x2 = null, _x3 = null):
	var base = (CHOICE_COSTS.get(L.k(choiceId)) if L.t(CHOICE_COSTS.get(L.k(choiceId))) else 100)
	if (L.ssub(choiceId, 1, 7) == "uskill_"):
		base = 120
	if (team == "blue"):
		var d = (HB().get("buildDiscount") if L.t(HB().get("buildDiscount")) else 0)
		if (d > 0):
			base = L.lmax(10, L.floor_(((base * (1 - L.div(d, 100))) + 0.5)))
	return base

func generateThreeChoices(team = null, gold = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	var defSpot = (World.get("blueDefenseSpot") if (team == "blue") else World.get("redDefenseSpot"))
	var choices = {}
	var usedIds = {}
	var canBuildMore = ((countBuildings(team) < getMaxBuildings(team)) and (findAnyEmptySlot(slots) != null))
	var __m = getWorkerCurrentAndTotal(team)
	var _u = __m[0] if __m.size() > 0 else null
	var curTotalWorkers = __m[1] if __m.size() > 1 else null
	var heroId = ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if (team == "blue") else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))
	var U = HeroRoster.getHero(heroId).get("units")
	var card = func(id = null, title = null, desc = null, color = null, priority = null, art = null, _x1 = null, _x2 = null, _x3 = null):
		var cost = getChoiceCost(id, team)
		return {"id": id, "title": (L.tostring(title) + " (" + L.tostring(cost) + "G)"), "desc": desc, "color": color, "priority": priority, "cost": cost, "art": art}
	var pushChoice = func(item = null, _x1 = null, _x2 = null, _x3 = null):
		if (not L.t(usedIds.get(L.k(item.get("id"))))):
			usedIds[L.k(item.get("id"))] = true
			L.tinsert(choices, item)
	if (L.t(st.get("hasBarracks")) and (st.get("prodBoost") < PROD_BOOST_MAX)):
		if (L.random(1, 100) <= 30):
			pushChoice.call(card.call("prod_boost_30", "생산 속도 +30%", ("모든 건물 유닛 생산 속도 +30%\n(현재 +" + L.tostring(st.get("prodBoost")) + "%)"), {1: 0.45, 2: 0.85, 3: 1.0}, 3, "tower"))
		if (((st.get("prodBoost") + 60) <= PROD_BOOST_MAX) and (L.random(1, 100) <= 20)):
			pushChoice.call(card.call("prod_boost_60", "생산 속도 +60%", ("모든 건물 유닛 생산 속도 +60%\n(현재 +" + L.tostring(st.get("prodBoost")) + "%)"), {1: 1.0, 2: 0.75, 3: 0.25}, 4, "tower"))
	if ((L.t(st.get("hasMageTower")) and (st.get("mageCap") < World.get("MAX_CAP_LIMIT"))) and (L.random(1, 100) <= 15)):
		pushChoice.call(card.call("tower_cap_plus", "마법사 정원 추가", ("마법사 정원 +1\n(현재 " + L.tostring(st.get("mageCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.72, 2: 0.35, 3: 0.95}, 2, "Mage"))
	var workerChance = (World.get("blueWorkerChance") if (team == "blue") else World.get("redWorkerChance"))
	var tutNeedBarracks = ((not L.t(st.get("hasBarracks"))) if (L.t(World.get("tutorialMatch")) and (team == "blue")) else ((team == "blue") if L.t(World.get("tutorialMatch")) else World.get("tutorialMatch")))
	if ((((L.length(choices) < 3) and (not L.t(tutNeedBarracks))) and (curTotalWorkers < maxWorkers(team))) and (L.random(1, 100) <= workerChance)):
		pushChoice.call(card.call("worker", "일꾼 추가 투입", ("금광 채굴 일꾼 +1\n(현재 " + L.tostring(curTotalWorkers) + "/" + L.tostring(maxWorkers(team)) + "명)"), {1: 0.95, 2: 0.76, 3: 0.18}, 3, "pawn"))
	var pool = {}
	var add = func(item = null, _x1 = null, _x2 = null, _x3 = null):
		L.tinsert(pool, item)
	if (L.t(canBuildMore) and (not L.t(st.get("hasBarracks")))):
		add.call(card.call("build_barracks", "병영 건설", "체력 1000 / 전사 1명부터 생산\n다른 생산 건물의 필수 건물", {1: 0.25, 2: 0.65, 3: 0.95}, 5, "Knight"))
	if ((L.t(canBuildMore) and (not L.t(st.get("hasArchery")))) and L.t(st.get("hasBarracks"))):
		add.call(card.call("build_archery", "궁술장 건설", "체력 900 / 궁수 1명부터 생산\n원거리 지원 사격", {1: 0.28, 2: 0.78, 3: 0.42}, 4, "Archer"))
	if (((L.t(canBuildMore) and (not L.t(st.get("hasMageTower")))) and L.t(st.get("allow").get("mage"))) and L.t(st.get("hasBarracks"))):
		add.call(card.call("build_mage_tower", "마법사 건물 건설", "체력 800 / 마법사 생산\n불·물·바람 속성 선택", {1: 0.6, 2: 0.35, 3: 0.9}, 4, "Mage"))
	if ((not L.t(st.get("hasDefenseTower"))) and L.t(hasValidSpot(defSpot))):
		add.call(card.call("build_defense_tower", "방어 타워 건설", "체력 650 / 사거리 250\n자동 사격 (전용 자리)", {1: 0.35, 2: 0.72, 3: 0.55}, 3, "tower"))
	if L.t(st.get("hasBarracks")):
		if (st.get("knightCap") < World.get("MAX_CAP_LIMIT")):
			add.call(card.call("knight_cap_plus", (L.tostring(U.get(L.k(st.get("warriorClass"))).get("name")) + " 정원 추가"), ("전사 라인 최대 정원 +1\n(현재 " + L.tostring(st.get("knightCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.2, 2: 0.75, 3: 0.85}, 2, st.get("warriorClass")))
		var skTypes = {1: st.get("warriorClass")}
		if L.t(st.get("lancerUnlocked")):
			L.tinsert(skTypes, st.get("lancerClass"))
		for _u_2 in L.ipairs(skTypes):
			var ut = skTypes[_u_2]
			var sk = UNIT_SKILLS.get(L.k(ut))
			var lvNow = (st.get("uskill").get(L.k(ut)) if L.t(st.get("uskill").get(L.k(ut))) else 0)
			if (L.t(sk) and (lvNow < UNIT_SKILL_MAX)):
				add.call(card.call(("uskill_" + L.tostring(ut)), (L.tostring(U.get(L.k(ut)).get("name")) + " 스킬: " + L.tostring(sk.get("name"))), (L.tostring(unitSkillText(ut, (lvNow + 1))) + "\n(Lv." + L.tostring(lvNow) + " → Lv." + L.tostring((lvNow + 1)) + " / 최대 " + L.tostring(UNIT_SKILL_MAX) + ")"), {1: 0.55, 2: 0.7, 3: 0.95}, 3, ut))
		if (not L.t(st.get("lancerUnlocked"))):
			if L.t(st.get("allow").get("lancer")):
				add.call(card.call("unlock_lancer", (L.tostring(U.get(L.k(st.get("lancerClass"))).get("name")) + " 훈련"), ("병영에서 " + L.tostring(U.get(L.k(st.get("lancerClass"))).get("name")) + " 생산 시작\n(1명부터 · 정원 추가로 늘어남)"), {1: 0.5, 2: 0.66, 3: 0.95}, 4, st.get("lancerClass")))
		else:
			if (st.get("lancerCap") < World.get("MAX_CAP_LIMIT")):
				add.call(card.call("lancer_cap_plus", (L.tostring(U.get(L.k(st.get("lancerClass"))).get("name")) + " 정원 추가"), ("창병 라인 최대 정원 +1\n(현재 " + L.tostring(st.get("lancerCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.45, 2: 0.62, 3: 0.92}, 2, st.get("lancerClass")))
	if L.t(st.get("hasArchery")):
		if (st.get("archerCap") < World.get("MAX_CAP_LIMIT")):
			add.call(card.call("archer_cap_plus", "궁수 정원 추가", ("궁수 최대 정원 +1\n(현재 " + L.tostring(st.get("archerCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.22, 2: 0.8, 3: 0.55}, 2, "Archer"))
		if (st.get("archerSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL")):
			add.call(card.call("archer_skill_range_area", "궁수 스킬 강화", ("사거리 +20% · 3인 관통 · 공격력 +5\n(강화 " + L.tostring(st.get("archerSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + "회)"), {1: 0.35, 2: 0.88, 3: 0.52}, 3, "Archer"))
	if ((L.t(st.get("hasBarracks")) and (not L.t(st.get("special1Unlocked")))) and L.t(st.get("allow").get("special1"))):
		var sp1 = U.get("Special1")
		add.call(card.call("unlock_special1", (L.tostring(sp1.get("name")) + " 해금"), (L.tostring((sp1.get("traitDesc") if L.t(sp1.get("traitDesc")) else "특수 유닛")) + "\n(본성에서 생산 · 1기부터)"), sp1.get("color"), 4, "Special1"))
	if ((L.t(st.get("hasBarracks")) and (not L.t(st.get("special2Unlocked")))) and L.t(st.get("allow").get("special2"))):
		var sp2 = U.get("Special2")
		add.call(card.call("unlock_special2", (L.tostring(sp2.get("name")) + " 해금"), (L.tostring((sp2.get("traitDesc") if L.t(sp2.get("traitDesc")) else "특수 유닛")) + "\n(본성에서 생산 · 1기부터)"), sp2.get("color"), 4, "Special2"))
	if (((L.t(canBuildMore) and (not L.t(st.get("hasGriffinNest")))) and L.t(st.get("allow").get("griffin"))) and L.t(st.get("hasBarracks"))):
		add.call(card.call("build_griffin_nest", "그리폰 둥지 건설", ("체력 950 / " + L.tostring(U.get(L.k(st.get("griffinClass"))).get("name")) + " 생산\n공중 유닛 · 근접 유닛은 공격 불가"), {1: 1.0, 2: 0.82, 3: 0.35}, 4, st.get("griffinClass")))
	if L.t(st.get("hasGriffinNest")):
		if (st.get("griffinCap") < World.get("MAX_CAP_LIMIT")):
			add.call(card.call("griffin_cap_plus", (L.tostring(U.get(L.k(st.get("griffinClass"))).get("name")) + " 정원 추가"), ("공중 유닛 정원 +1\n(현재 " + L.tostring(st.get("griffinCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 1.0, 2: 0.85, 3: 0.4}, 2, st.get("griffinClass")))
		if (st.get("griffinSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL")):
			add.call(card.call("griffin_skill_up", "공중 유닛 강화", ("공격 +6 · 사거리 +15\n(강화 " + L.tostring(st.get("griffinSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + "회)"), {1: 1.0, 2: 0.9, 3: 0.45}, 3, st.get("griffinClass")))
	if L.t(st.get("hasMageTower")):
		if (not L.t(st.get("mageElement"))):
			add.call(card.call("select_mage_element", "마법사 속성 선택", "불 / 물 / 바람 속성 확정 후\n다음 선택에서 기술 강화 가능", {1: 0.75, 2: 0.45, 3: 1.0}, 4, "Mage"))
		elif ((st.get("mageSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL")) and (L.length(getElementDetailCards(st, st.get("mageElement"))) > 0)):
			var elemName = (("불 속성" if (st.get("mageElement") == "fire") else ("물 속성" if (st.get("mageElement") == "ice") else (st.get("mageElement") == "ice"))) if L.t(("불 속성" if (st.get("mageElement") == "fire") else ("물 속성" if (st.get("mageElement") == "ice") else (st.get("mageElement") == "ice")))) else "바람 속성")
			add.call(card.call("upgrade_chosen_element_skill", (L.tostring(elemName) + " 기술 업그레이드"), ("확정된 " + L.tostring(elemName) + " 기술 (중복불가)\n(강화 " + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + "회)"), {1: 1.0, 2: 0.55, 3: 0.25}, 4, ("icon_" + L.tostring(st.get("mageElement")))))
	if (st.get("heroSkillUpCount") < World.get("MAX_HERO_SKILL_UP")):
		add.call(card.call("hero_aoe_skill", "영웅 광역 마법", "광역 피해 +15 / 반경 +15\n(단 1회 강화 가능)", {1: 0.92, 2: 0.45, 3: 0.28}, 2, "skill"))
	if L.t(tutNeedBarracks):
		for pi in L.ipairs(pool):
			var it = pool[pi]
			if (it.get("id") == "build_barracks"):
				pushChoice.call(L.tremove(pool, pi))
				break
	while ((L.length(choices) < 3) and (L.length(pool) > 0)):
		var idx = L.random(1, L.length(pool))
		pushChoice.call(L.tremove(pool, idx))
	var bestIdx = 1
	var bestScore = (-1)
	for i in L.ipairs(choices):
		var c = choices[i]
		var sc = ((c.get("priority") if L.t(c.get("priority")) else 1) + (10 if (gold >= c.get("cost")) else 0))
		if (sc > bestScore):
			bestScore = sc
			bestIdx = i
	for i_2 in L.ipairs(choices):
		var c_2 = choices[i_2]
		c_2["recommended"] = (i_2 == bestIdx)
	return choices

func applyMageElement(team = null, element = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	if L.t(st.get("mageElement")):
		return false
	st["mageElement"] = element
	var __it64 = World.get("units")
	for _u in L.ipairs(__it64):
		var u = __it64[_u]
		if (((u.get("team") == team) and (BT.call(u.get("type")) == "Mage")) and (u.get("hp") > 0)):
			if (element == "fire"):
				u["color"] = {1: 0.99, 2: 0.39, 3: 0.28}
			elif (element == "ice"):
				u["color"] = {1: 0.54, 2: 0.84, 3: 0.93}
			elif (element == "wind"):
				u["color"] = {1: 0.58, 2: 0.9, 3: 0.93}
				u["atk"] = ((u.get("atk") + 8) + st.get("windPowerBonus"))
				u["range"] = (u.get("range") + 45)
				u["areaTargets"] = (u.get("areaTargets") + 1)
	var labelMap = {"fire": "불 속성 확정! 다음 선택에서 불 속성 기술을 고를 수 있습니다.", "ice": "물 속성 확정! 다음 선택에서 물 속성 기술을 고를 수 있습니다.", "wind": "바람 속성 확정! 다음 선택에서 바람 속성 기술을 고를 수 있습니다."}
	if (team == "blue"):
		UI.get("drawBanner")["text"] = labelMap.get(L.k(element))
		UI.get("drawBanner")["color"] = {1: 1.0, 2: 0.84, 3: 0.35}
		UI.get("drawBanner")["timer"] = 2.6
	return true

func applyElementDetailSkill(team = null, skillId = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	if (st.get("mageSkillCount") >= World.get("MAX_CLASS_SKILL_LEVEL")):
		return false
	if L.t(st.get("learnedElementSkills").get(L.k(skillId))):
		return false
	st.get("learnedElementSkills")[L.k(skillId)] = true
	st["mageSkillCount"] = (st.get("mageSkillCount") + 1)
	if (skillId == "fire_dot_up"):
		st["fireDotBonus"] = (st.get("fireDotBonus") + 6)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("불 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 작열 화상 강화!")
	elif (skillId == "fire_burst_up"):
		st["fireDotBonus"] = (st.get("fireDotBonus") + 4)
		st["mageBonusAtk"] = (st.get("mageBonusAtk") + 10)
		var __it65 = World.get("units")
		for _u in L.ipairs(__it65):
			var u = __it65[_u]
			if ((u.get("team") == team) and (BT.call(u.get("type")) == "Mage")):
				u["atk"] = (u.get("atk") + 10)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("불 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 폭발 잉걸불!")
	elif (skillId == "fire_inferno_mark"):
		st["fireDotBonus"] = (st.get("fireDotBonus") + 5)
		st["mageBonusAtk"] = (st.get("mageBonusAtk") + 6)
		var __it66 = World.get("units")
		for _u_2 in L.ipairs(__it66):
			var u_2 = __it66[_u_2]
			if ((u_2.get("team") == team) and (BT.call(u_2.get("type")) == "Mage")):
				u_2["atk"] = (u_2.get("atk") + 6)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("불 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 연쇄 작열!")
	elif (skillId == "ice_slow_up"):
		st["iceSlowBonus"] = (st.get("iceSlowBonus") + 0.12)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("물 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 빙결 한파 강화!")
	elif (skillId == "ice_chill_area"):
		st["iceSlowBonus"] = (st.get("iceSlowBonus") + 0.08)
		st["mageBonusAtk"] = (st.get("mageBonusAtk") + 8)
		var __it67 = World.get("units")
		for _u_3 in L.ipairs(__it67):
			var u_3 = __it67[_u_3]
			if ((u_3.get("team") == team) and (BT.call(u_3.get("type")) == "Mage")):
				u_3["atk"] = (u_3.get("atk") + 8)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("물 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 서리 파동!")
	elif (skillId == "ice_deep_freeze"):
		st["iceSlowBonus"] = (st.get("iceSlowBonus") + 0.1)
		st["mageBonusAtk"] = (st.get("mageBonusAtk") + 6)
		var __it68 = World.get("units")
		for _u_4 in L.ipairs(__it68):
			var u_4 = __it68[_u_4]
			if ((u_4.get("team") == team) and (BT.call(u_4.get("type")) == "Mage")):
				u_4["atk"] = (u_4.get("atk") + 6)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("물 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 혹한 결빙!")
	elif (skillId == "wind_gale_power"):
		st["windPowerBonus"] = (st.get("windPowerBonus") + 10)
		var __it69 = World.get("units")
		for _u_5 in L.ipairs(__it69):
			var u_5 = __it69[_u_5]
			if ((u_5.get("team") == team) and (BT.call(u_5.get("type")) == "Mage")):
				u_5["atk"] = (u_5.get("atk") + 10)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("바람 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 질풍 공격 강화!")
	elif (skillId == "wind_storm_range"):
		st["windPowerBonus"] = (st.get("windPowerBonus") + 5)
		st["mageBonusRange"] = (st.get("mageBonusRange") + 25)
		st["mageBonusArea"] = (st.get("mageBonusArea") + 1)
		var __it70 = World.get("units")
		for _u_6 in L.ipairs(__it70):
			var u_6 = __it70[_u_6]
			if ((u_6.get("team") == team) and (BT.call(u_6.get("type")) == "Mage")):
				u_6["atk"] = (u_6.get("atk") + 5)
				u_6["range"] = (u_6.get("range") + 25)
				u_6["areaTargets"] = (u_6.get("areaTargets") + 1)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("바람 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 폭풍 사거리·범위!")
	elif (skillId == "wind_tempest_burst"):
		st["windPowerBonus"] = (st.get("windPowerBonus") + 8)
		st["mageBonusArea"] = (st.get("mageBonusArea") + 1)
		var __it71 = World.get("units")
		for _u_7 in L.ipairs(__it71):
			var u_7 = __it71[_u_7]
			if ((u_7.get("team") == team) and (BT.call(u_7.get("type")) == "Mage")):
				u_7["atk"] = (u_7.get("atk") + 8)
				u_7["areaTargets"] = (u_7.get("areaTargets") + 1)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("바람 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 선풍 돌격!")
	if (team == "blue"):
		UI.get("drawBanner")["color"] = {1: 0.81, 2: 0.96, 3: 0.91}
		UI.get("drawBanner")["timer"] = 2.4
	return true

func applyChoice(team = null, choice = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	var basePos = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
	var isBlue = (team == "blue")
	var done = false
	var banner = func(text = null, color = null, _x1 = null, _x2 = null, _x3 = null):
		if L.t(isBlue):
			UI.get("drawBanner")["text"] = text
			UI.get("drawBanner")["color"] = color
	var buildAt = func(buildingType = null, flagKey = null, text = null, color = null, popup = null, _x1 = null, _x2 = null, _x3 = null):
		var slot = findSlotFor(slots, buildingType)
		if (L.t(slot) and (countBuildings(team) < getMaxBuildings(team))):
			buildOnSlot(slot, buildingType)
			spawnSpriteFx("dust", slot.get("x"), (slot.get("y") + 20), 1.2, 0.6)
			if (team == "blue"):
				SFX.play("build", 0.1)
			st[L.k(flagKey)] = true
			banner.call(text, color)
			spawnPopup(slot.get("x"), (slot.get("y") - 42), popup, color)
			return true
		return false
	var fy = fwdY(team)
	var U = HeroRoster.getHero(((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if L.t(isBlue) else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))).get("units")
	if (choice.get("id") == "build_archery"):
		done = buildAt.call("archery", "hasArchery", "궁술장 건설(체력 900)! 궁수 생산 시작", {1: 0.45, 2: 1, 3: 0.6}, "궁술장 건설!")
		if L.t(done):
			st["archerUnlocked"] = true
	elif (choice.get("id") == "unlock_lancer"):
		if (L.t(st.get("hasBarracks")) and (not L.t(st.get("lancerUnlocked")))):
			st["lancerUnlocked"] = true
			banner.call(("창병 훈련 시작! 병영에서 " + L.tostring(U.get(L.k(st.get("lancerClass"))).get("name")) + " 생산 (최대 " + L.tostring(st.get("lancerCap")) + "명)"), {1: 0.6, 2: 0.8, 3: 1})
			done = true
	elif (choice.get("id") == "lancer_cap_plus"):
		if (L.t(st.get("lancerUnlocked")) and (st.get("lancerCap") < World.get("MAX_CAP_LIMIT"))):
			st["lancerCap"] = (st.get("lancerCap") + 1)
			banner.call(("창병 라인 정원 추가! (현재 " + L.tostring(st.get("lancerCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.6, 2: 0.8, 3: 1})
			done = true
	elif ((choice.get("id") == "promote_swordsman") or (choice.get("id") == "promote_berserker")):
		if (L.t(st.get("hasBarracks")) and (st.get("warriorClass") == "Knight")):
			st["warriorClass"] = ("Swordsman" if (choice.get("id") == "promote_swordsman") else "Berserker")
			banner.call(("전직 완료! 이제부터 병영에서 [" + L.tostring(U.get(L.k(st.get("warriorClass"))).get("name")) + "]이(가) 생산됩니다."), {1: 1, 2: 0.85, 3: 0.4})
			for _u in L.ipairs(slots):
				var sl = slots[_u]
				if ((sl.get("building") == "barracks") and (sl.get("hp") > 0)):
					spawnSpriteFx("heal", sl.get("x"), (sl.get("y") - 10), 0.5, 0.8)
			done = true
	elif (choice.get("id") == "promote_horseman"):
		if (L.t(st.get("lancerUnlocked")) and (st.get("lancerClass") == "Lancer")):
			st["lancerClass"] = "Horseman"
			banner.call(("전직 완료! 이제부터 병영에서 [" + L.tostring(U.get("Horseman").get("name")) + "]이 생산됩니다."), {1: 1, 2: 0.85, 3: 0.4})
			done = true
	elif (choice.get("id") == "summon_king"):
		if ((not L.t(st.get("kingUsed"))) and L.t(st.get("heroReady"))):
			st["kingUsed"] = true
			spawnUnit(team, "King", (basePos.get("x") + (fy * 110)), basePos.get("y"), null)
			spawnSpriteFx("heal", (basePos.get("x") + (fy * 110)), (basePos.get("y") - 20), 1.6, 1.2)
			spawnSpriteFx("heal", (basePos.get("x") + (fy * 110)), (basePos.get("y") - 70), 1.1, 1.0, 0.15)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 5)
			SFX.play("hero", 0.9)
			if (team == "blue"):
				vibrate("bigSkill")
			var bHid = ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if (team == "blue") else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))
			banner.call(("영웅이 출격했습니다! " + L.tostring((HeroRoster.getHero(bHid).get("auraDesc") if L.t(HeroRoster.getHero(bHid).get("auraDesc")) else "")) + " · 스킬 자동 사용"), {1: 1, 2: 0.85, 3: 0.3})
			spawnPopup((basePos.get("x") + (fy * 110)), (basePos.get("y") - 60), "영웅 출격!", {1: 1, 2: 0.9, 3: 0.3})
			done = true
	elif (choice.get("id") == "worker"):
		if L.t(spawnWorker(team, L.random((-20), 20), L.random((-20), 20))):
			banner.call("일꾼이 1명 추가 투입되었습니다!", {1: 1, 2: 0.85, 3: 0.2})
			spawnPopup(basePos.get("x"), (basePos.get("y") - 60), "+1 일꾼", {1: 1, 2: 0.85, 3: 0.2})
			done = true
	elif (choice.get("id") == "build_barracks"):
		done = buildAt.call("barracks", "hasBarracks", "병영 건설(체력 1000)! 전사(최대 3명) 생산", {1: 0.4, 2: 0.9, 3: 1}, "병영 건설!")
	elif (choice.get("id") == "build_mage_tower"):
		done = buildAt.call("mage_tower", "hasMageTower", "마법사 건물 건설(체력 800)! 마법사 생산", {1: 0.8, 2: 0.55, 3: 1}, "마법사 건물!")
	elif (choice.get("id") == "build_griffin_nest"):
		done = buildAt.call("griffin_nest", "hasGriffinNest", ("그리폰 둥지 건설! " + L.tostring(U.get(L.k(st.get("griffinClass"))).get("name")) + " 생산 (공중)"), {1: 1.0, 2: 0.85, 3: 0.35}, "그리폰 둥지!")
	elif (choice.get("id") == "griffin_cap_plus"):
		if (L.t(st.get("hasGriffinNest")) and (st.get("griffinCap") < World.get("MAX_CAP_LIMIT"))):
			st["griffinCap"] = (st.get("griffinCap") + 1)
			banner.call(("공중 유닛 정원 추가! (현재 " + L.tostring(st.get("griffinCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 1.0, 2: 0.85, 3: 0.4})
			done = true
	elif (choice.get("id") == "build_royal_guard_post"):
		done = buildAt.call("royal_guard_post", "hasRoyalGuardPost", "왕실 근위소 건설! 공중 유닛 소환", {1: 1.0, 2: 0.85, 3: 0.25}, "왕실 근위소!")
	elif (choice.get("id") == "build_gm_tower"):
		done = buildAt.call("gm_tower", "hasGrandMasterTower", "기사 타워 건설! 그랜드마스터 소환!", {1: 1, 2: 0.8, 3: 0.2}, "기사 타워!")
	elif (choice.get("id") == "build_defense_tower"):
		var spot = (World.get("blueDefenseSpot") if L.t(isBlue) else World.get("redDefenseSpot"))
		if ((not L.t(st.get("hasDefenseTower"))) and L.t(hasValidSpot(spot))):
			var hpMax = World.get("BUILDING_HP").get("defense_tower")
			L.tinsert(slots, {"x": spot.get("x"), "y": spot.get("y"), "building": "defense_tower", "hp": hpMax, "maxHp": hpMax, "spawnTimer": 0, "spawnInterval": 1.0, "isProducing": false, "nextType": "Knight"})
			st["hasDefenseTower"] = true
			banner.call("방어 타워 건설! 사거리 안 적을 자동 사격합니다.", {1: 0.5, 2: 1, 3: 0.75})
			spawnPopup(spot.get("x"), (spot.get("y") - 40), "방어 타워!", {1: 0.5, 2: 1, 3: 0.75})
			done = true
	elif (choice.get("id") == "griffin_skill_up"):
		if (L.t(st.get("hasGriffinNest")) and (st.get("griffinSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL"))):
			st["griffinSkillCount"] = (st.get("griffinSkillCount") + 1)
			st["griffinBonusAtk"] = (st.get("griffinBonusAtk") + 6)
			st["griffinBonusRange"] = (st.get("griffinBonusRange") + 15)
			if (st.get("griffinSkillCount") >= 3):
				st["griffinAreaTargets"] = L.lmin(3, (st.get("griffinAreaTargets") + 1))
			var __it72 = World.get("units")
			for _u_2 in L.ipairs(__it72):
				var u = __it72[_u_2]
				if (((u.get("team") == team) and (u.get("line") == "griffin")) and (u.get("hp") > 0)):
					u["atk"] = (u.get("atk") + 6)
					u["range"] = ((u.get("baseRange") if L.t(u.get("baseRange")) else 130) + st.get("griffinBonusRange"))
					u["areaTargets"] = L.lmin(3, st.get("griffinAreaTargets"))
			banner.call(("공중 유닛 강화 (" + L.tostring(st.get("griffinSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ")! 공격+6 · 사거리+15"), {1: 1.0, 2: 0.88, 3: 0.35})
			done = true
	elif (choice.get("id") == "unlock_archer"):
		if (L.t(st.get("hasBarracks")) and (not L.t(st.get("archerUnlocked")))):
			st["archerUnlocked"] = true
			for _u_3 in L.ipairs(slots):
				var slot = slots[_u_3]
				if ((slot.get("building") == "barracks") and (slot.get("hp") > 0)):
					if (countAliveUnitsForSlotAndType(slot, "Archer") < st.get("archerCap")):
						var dir = (1 if L.t(isBlue) else (-1))
						spawnUnit(team, "Archer", (slot.get("x") + (dir * 45)), (slot.get("y") + L.random((-18), 18)), slot)
			banner.call("병영 궁수 소환(최대 2명)! 기사 정원과 분리되었습니다.", {1: 0.45, 2: 1, 3: 0.6})
			done = true
	elif (choice.get("id") == "knight_cap_plus"):
		if (st.get("knightCap") < World.get("MAX_CAP_LIMIT")):
			st["knightCap"] = (st.get("knightCap") + 1)
			banner.call(("전사 라인 정원 추가! (현재 " + L.tostring(st.get("knightCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.4, 2: 0.9, 3: 1})
			done = true
	elif (choice.get("id") == "archer_cap_plus"):
		if (st.get("archerCap") < World.get("MAX_CAP_LIMIT")):
			st["archerCap"] = (st.get("archerCap") + 1)
			banner.call(("궁수 정원 추가! (현재 " + L.tostring(st.get("archerCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.45, 2: 1, 3: 0.65})
			done = true
	elif ((choice.get("id") == "prod_boost_30") or (choice.get("id") == "prod_boost_60")):
		if (st.get("prodBoost") < PROD_BOOST_MAX):
			var add = (60 if (choice.get("id") == "prod_boost_60") else 30)
			st["prodBoost"] = L.lmin(PROD_BOOST_MAX, (st.get("prodBoost") + add))
			banner.call(("생산 속도 +" + L.tostring(add) + "%! (지금 +" + L.tostring(st.get("prodBoost")) + "%)"), {1: 0.55, 2: 0.9, 3: 1})
			if L.t(isBlue):
				SFX.play("skill", 0.1)
			done = true
	elif (choice.get("id") == "tower_cap_plus"):
		if (st.get("mageCap") < World.get("MAX_CAP_LIMIT")):
			st["mageCap"] = (st.get("mageCap") + 1)
			banner.call(("타워 유닛 추가 증설! (현재 " + L.tostring(st.get("mageCap")) + "/" + L.tostring(World.get("MAX_CAP_LIMIT")) + "명)"), {1: 0.85, 2: 0.6, 3: 1})
			done = true
	elif (choice.get("id") == "select_mage_element"):
		if (L.t(isBlue) and (not L.t(st.get("mageElement")))):
			UI["elementModalOpen"] = true
		return false
	elif (choice.get("id") == "upgrade_chosen_element_skill"):
		if ((L.t(isBlue) and L.t(st.get("mageElement"))) and (st.get("mageSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL"))):
			UI["elementSkillModalOpen"] = true
		return false
	elif (L.ssub(choice.get("id"), 1, 7) == "uskill_"):
		var ut = L.ssub(choice.get("id"), 8)
		st["uskill"] = (st.get("uskill") if L.t(st.get("uskill")) else {})
		var lvNow = (st.get("uskill").get(L.k(ut)) if L.t(st.get("uskill").get(L.k(ut))) else 0)
		if (L.t(UNIT_SKILLS.get(L.k(ut))) and (lvNow < UNIT_SKILL_MAX)):
			st.get("uskill")[L.k(ut)] = (lvNow + 1)
			var __it73 = World.get("units")
			for _u_4 in L.ipairs(__it73):
				var u_2 = __it73[_u_4]
				if (((u_2.get("team") == team) and (u_2.get("type") == ut)) and (u_2.get("hp") > 0)):
					applyUnitSkill(u_2, (lvNow + 1))
			banner.call((L.tostring(HeroRoster.HEROES.get("human").get("units").get(L.k(ut)).get("name")) + " [" + L.tostring(UNIT_SKILLS.get(L.k(ut)).get("name")) + "] Lv." + L.tostring((lvNow + 1)) + "! " + L.tostring(unitSkillText(ut, (lvNow + 1)))), {1: 0.75, 2: 0.85, 3: 1})
			done = true
	elif (choice.get("id") == "knight_skill_def_atk"):
		if (st.get("knightSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL")):
			st["knightSkillCount"] = (st.get("knightSkillCount") + 1)
			st["knightBonusDef"] = (st.get("knightBonusDef") + 4)
			st["knightBonusAtk"] = (st.get("knightBonusAtk") + 5)
			var __it74 = World.get("units")
			for _u_5 in L.ipairs(__it74):
				var u_3 = __it74[_u_5]
				if (((u_3.get("team") == team) and ((u_3.get("line") == "warrior") or (u_3.get("line") == "lancer"))) and (u_3.get("hp") > 0)):
					u_3["def"] = (u_3.get("def") + 4)
					u_3["atk"] = (u_3.get("atk") + 5)
			banner.call(("근접 라인 강화 (" + L.tostring(st.get("knightSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ")! 방어 +4 · 공격 +5"), {1: 0.75, 2: 0.85, 3: 1})
			done = true
	elif (choice.get("id") == "archer_skill_range_area"):
		if ((L.t(st.get("archerUnlocked")) or L.t(st.get("hasArchery"))) and (st.get("archerSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL"))):
			st["archerSkillCount"] = (st.get("archerSkillCount") + 1)
			st["archerRangeMult"] = (st.get("archerRangeMult") + 0.2)
			st["archerAreaMult"] = (st.get("archerAreaMult") + 0.35)
			st["archerBonusAtk"] = (st.get("archerBonusAtk") + 5)
			var __it75 = World.get("units")
			for _u_6 in L.ipairs(__it75):
				var u_4 = __it75[_u_6]
				if (((u_4.get("team") == team) and (BT.call(u_4.get("type")) == "Archer")) and (u_4.get("hp") > 0)):
					u_4["range"] = ((u_4.get("baseRange") if L.t(u_4.get("baseRange")) else 135) * st.get("archerRangeMult"))
					u_4["atk"] = (u_4.get("atk") + 5)
					u_4["areaTargets"] = 3
			banner.call(("궁수 스킬 강화 (" + L.tostring(st.get("archerSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ")!"), {1: 0.55, 2: 1, 3: 0.65})
			done = true
	elif (choice.get("id") == "gm_skill_up"):
		if (st.get("gmSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL")):
			st["gmSkillCount"] = (st.get("gmSkillCount") + 1)
			st["gmBonusAtk"] = (st.get("gmBonusAtk") + 8)
			st["gmBonusDef"] = (st.get("gmBonusDef") + 4)
			var __it76 = World.get("units")
			for _u_7 in L.ipairs(__it76):
				var u_5 = __it76[_u_7]
				if (((u_5.get("team") == team) and (u_5.get("type") == "GrandMaster")) and (u_5.get("hp") > 0)):
					u_5["atk"] = (u_5.get("atk") + 8)
					u_5["def"] = (u_5.get("def") + 4)
			banner.call(("그랜드마스터 스킬 강화 (" + L.tostring(st.get("gmSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ")!"), {1: 1.0, 2: 0.82, 3: 0.2})
			done = true
	elif (((choice.get("id") == "unlock_special1") or (choice.get("id") == "unlock_special2")) or (choice.get("id") == "unlock_special3")):
		var idx = L.ssub(choice.get("id"), (-1))
		var flagKey = ("special" + L.tostring(idx) + "Unlocked")
		if (not L.t(st.get(L.k(flagKey)))):
			st[L.k(flagKey)] = true
			spawnUnit(team, ("Special" + L.tostring(idx)), (basePos.get("x") + (fy * 120)), (basePos.get("y") + L.random((-40), 40)), null)
			if L.t(isBlue):
				var sp = HeroRoster.getUnitSpec(Account.get("selectedHeroId"), ("Special" + L.tostring(idx)))
				banner.call(("[" + L.tostring(sp.get("name")) + "] 해금 및 즉시 출격! (" + L.tostring((sp.get("traitDesc") if L.t(sp.get("traitDesc")) else "")) + ")"), sp.get("color"))
			done = true
	elif (choice.get("id") == "hero_aoe_skill"):
		if (st.get("heroSkillUpCount") < World.get("MAX_HERO_SKILL_UP")):
			st["heroSkillUpCount"] = (st.get("heroSkillUpCount") + 1)
			st["heroBonusPower"] = (st.get("heroBonusPower") + 15)
			st["heroBonusRadius"] = L.lmin(110, (st.get("heroBonusRadius") + 15))
			syncHeroStats()
			if L.t(isBlue):
				banner.call(("영웅 광역 마법 강화 완료 (1/1)! 피해 " + L.tostring(hero.get("aoePower")) + " / 반경 " + L.tostring(hero.get("aoeRadius"))), {1: 1, 2: 0.65, 3: 0.35})
			else:
				redHero["level"] = (redHero.get("level") + 1)
			done = true
	if L.t(done):
		if L.t(isBlue):
			UI.get("drawBanner")["timer"] = 2.2
			SFX.play(("build" if L.t(L.sfind(choice.get("id"), "^build_")[0]) else "click"))
	return done

func tryBuyChoice(team = null, picked = null, pickSkillFn = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var goldKey = ("blueGold" if (team == "blue") else "redGold")
	var cost = getChoiceCost(picked.get("id"), team)
	if (World.get(L.k(goldKey)) < cost):
		return false
	var ok = false
	if (picked.get("id") == "select_mage_element"):
		if (not L.t(st.get("mageElement"))):
			var elems = {1: "fire", 2: "ice", 3: "wind"}
			ok = applyMageElement(team, elems.get(L.k(L.random(1, L.length(elems)))))
	elif (picked.get("id") == "upgrade_chosen_element_skill"):
		var cards = getElementDetailCards(st, (st.get("mageElement") if L.t(st.get("mageElement")) else "fire"))
		if (L.length(cards) > 0):
			var chosen = (pickSkillFn.call(cards) if L.t(pickSkillFn) else cards.get(L.k(L.random(1, L.length(cards)))))
			ok = applyElementDetailSkill(team, chosen.get("id"))
	else:
		ok = applyChoice(team, picked)
	if L.t(ok):
		World[L.k(goldKey)] = (World.get(L.k(goldKey)) - cost)
	return ok

func obsGridPut(cells = null, cx = null, cy = null, e = null, _x1 = null, _x2 = null, _x3 = null):
	var key = ((cy * 4096) + cx)
	var lst = cells.get(L.k(key))
	if (not L.t(lst)):
		lst = {"n": 0}
		cells[L.k(key)] = lst
	lst["n"] = (lst.get("n") + 1)
	lst[L.k(lst.get("n"))] = e

func obsGridAdd(cells = null, x = null, y = null, base = null, _x1 = null, _x2 = null, _x3 = null):
	obsGridPut(cells, L.floor_(L.div(x, OBS_CELL)), L.floor_(L.div(y, OBS_CELL)), {"x": x, "y": y, "base": base, "rect": false, "w": 0, "h": 0})

func obsGridAddRect(cells = null, p = null, _x1 = null, _x2 = null, _x3 = null):
	var e = {"x": p.get("x"), "y": p.get("y"), "base": 0, "rect": true, "w": p.get("w"), "h": p.get("h")}
	var x0 = L.lmin(p.get("x"), (p.get("x") + p.get("w")))
	var x1 = L.lmax(p.get("x"), (p.get("x") + p.get("w")))
	var y0 = L.lmin(p.get("y"), (p.get("y") + p.get("h")))
	var y1 = L.lmax(p.get("y"), (p.get("y") + p.get("h")))
	for cy in L.irange(L.floor_(L.div(y0, OBS_CELL)), L.floor_(L.div(y1, OBS_CELL)), 1):
		for cx in L.irange(L.floor_(L.div(x0, OBS_CELL)), L.floor_(L.div(x1, OBS_CELL)), 1):
			obsGridPut(cells, cx, cy, e)

func obsGridPrepare(_x1 = null, _x2 = null, _x3 = null):
	var trees = World.get("trees")
	var rocks = World.get("rocks")
	var ponds = (World.get("ponds") if L.t(World.get("ponds")) else {})
	var cliffs = (World.get("cliffs") if L.t(World.get("cliffs")) else {})
	var sig = 0
	var n = 0
	for _u in L.ipairs(trees):
		var tr = trees[_u]
		n = (n + 1)
		sig = ((sig + (tr.get("x") * 1.37)) + (tr.get("y") * 0.71))
	for _u_2 in L.ipairs(rocks):
		var rk = rocks[_u_2]
		n = (n + 1)
		sig = ((sig + (rk.get("x") * 0.53)) + (rk.get("y") * 1.91))
	for _u_3 in L.ipairs(ponds):
		var p = ponds[_u_3]
		n = (n + 1)
		sig = ((((sig + (p.get("x") * 0.29)) + (p.get("y") * 1.13)) + (p.get("w") * 0.61)) + (p.get("h") * 1.77))
	for _u_4 in L.ipairs(cliffs):
		var p_2 = cliffs[_u_4]
		n = (n + 1)
		sig = ((((sig + (p_2.get("x") * 1.59)) + (p_2.get("y") * 0.37)) + (p_2.get("w") * 1.21)) + (p_2.get("h") * 0.83))
	sig = (sig + (n * 100003))
	if (obsGrid.get("sig") != sig):
		var cells = {}
		for _u_5 in L.ipairs(trees):
			var tr_2 = trees[_u_5]
			obsGridAdd(cells, tr_2.get("x"), tr_2.get("y"), 20)
		for _u_6 in L.ipairs(rocks):
			var rk_2 = rocks[_u_6]
			obsGridAdd(cells, rk_2.get("x"), rk_2.get("y"), 18)
		for _u_7 in L.ipairs(ponds):
			var p_3 = ponds[_u_7]
			obsGridAddRect(cells, p_3)
		for _u_8 in L.ipairs(cliffs):
			var p_4 = cliffs[_u_8]
			obsGridAddRect(cells, p_4)
		obsGrid["cells"] = cells
		obsGrid["sig"] = sig
	obsGrid["on"] = true

func obsGridHit(nx = null, ny = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var reach = ((20 + r) + 1)
	var c0 = L.floor_(L.div((nx - reach), OBS_CELL))
	var c1 = L.floor_(L.div((nx + reach), OBS_CELL))
	var r0 = L.floor_(L.div((ny - reach), OBS_CELL))
	var r1 = L.floor_(L.div((ny + reach), OBS_CELL))
	var cells = obsGrid.get("cells")
	for cy in L.irange(r0, r1, 1):
		for cx in L.irange(c0, c1, 1):
			var lst = cells.get(L.k(((cy * 4096) + cx)))
			if L.t(lst):
				for k in range(1, int(lst.get("n")) + 1):
					var e = lst.get(k)
					if L.t(e.get("rect")):
						if ((((nx > (e.get("x") - r)) and (nx < ((e.get("x") + e.get("w")) + r))) and (ny > (e.get("y") - r))) and (ny < ((e.get("y") + e.get("h")) + r))):
							return true
					else:
						var dx = (nx - e.get("x"))
						var dy = (ny - e.get("y"))
						if (sqrt(((dx * dx) + (dy * dy))) < (e.get("base") + r)):
							return true
	return false

func isBlockedByObstacle(nx = null, ny = null, entityRadius = null, _x1 = null, _x2 = null, _x3 = null):
	var r = (entityRadius if L.t(entityRadius) else 12)
	if L.t(obsGrid.get("on")):
		return obsGridHit(nx, ny, r)
	var __it77 = World.get("trees")
	for _u in L.ipairs(__it77):
		var tr = __it77[_u]
		var dx = (nx - tr.get("x"))
		var dy = (ny - tr.get("y"))
		if (sqrt(((dx * dx) + (dy * dy))) < (20 + r)):
			return true
	var __it78 = World.get("rocks")
	for _u_2 in L.ipairs(__it78):
		var rk = __it78[_u_2]
		var dx_2 = (nx - rk.get("x"))
		var dy_2 = (ny - rk.get("y"))
		if (sqrt(((dx_2 * dx_2) + (dy_2 * dy_2))) < (18 + r)):
			return true
	var __it79 = (World.get("ponds") if L.t(World.get("ponds")) else {})
	for _u_3 in L.ipairs(__it79):
		var p = __it79[_u_3]
		if ((((nx > (p.get("x") - r)) and (nx < ((p.get("x") + p.get("w")) + r))) and (ny > (p.get("y") - r))) and (ny < ((p.get("y") + p.get("h")) + r))):
			return true
	var __it80 = (World.get("cliffs") if L.t(World.get("cliffs")) else {})
	for _u_4 in L.ipairs(__it80):
		var p_2 = __it80[_u_4]
		if ((((nx > (p_2.get("x") - r)) and (nx < ((p_2.get("x") + p_2.get("w")) + r))) and (ny > (p_2.get("y") - r))) and (ny < ((p_2.get("y") + p_2.get("h")) + r))):
			return true
	return false

func getTerrainSpeedMult(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var mult = 1.0
	var __it81 = World.get("rivers")
	for _u in L.ipairs(__it81):
		var rv = __it81[_u]
		var dx = (x - rv.get("x"))
		var dy = (y - rv.get("y"))
		if (sqrt(((dx * dx) + (dy * dy))) <= 52):
			mult = L.lmin(mult, 0.7)
	var __it82 = World.get("bushes")
	for _u_2 in L.ipairs(__it82):
		var bs = __it82[_u_2]
		var dx_2 = (x - bs.get("x"))
		var dy_2 = (y - bs.get("y"))
		if (sqrt(((dx_2 * dx_2) + (dy_2 * dy_2))) <= 22):
			mult = L.lmin(mult, 0.85)
	return mult

func applySlow(target = null, duration = null, factor = null, _x1 = null, _x2 = null, _x3 = null):
	factor = (factor if L.t(factor) else 0.55)
	if ((L.t(target.get("slowTimer")) and (target.get("slowTimer") > 0)) and L.t(target.get("slowFactor"))):
		factor = L.lmin(target.get("slowFactor"), factor)
	target["slowFactor"] = factor
	target["slowTimer"] = L.lmax((target.get("slowTimer") if L.t(target.get("slowTimer")) else 0), duration)

func setElemFx(target = null, kind = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(target) and (target.get("elemFxT") != null)):
		target["elemFx"] = kind
		target["elemFxT"] = 1.0

func applyBurn(target = null, duration = null, dps = null, _x1 = null, _x2 = null, _x3 = null):
	if ((L.t(target.get("burnTimer")) and (target.get("burnTimer") > 0)) and ((target.get("burnDmg") if L.t(target.get("burnDmg")) else 0) > dps)):
		target["burnTimer"] = L.lmax(target.get("burnTimer"), duration)
		return
	target["burnDmg"] = dps
	target["burnTimer"] = L.lmax((target.get("burnTimer") if L.t(target.get("burnTimer")) else 0), duration)

func stepTowards(entity = null, tx = null, ty = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var dx = (tx - entity.get("x"))
	var dy = (ty - entity.get("y"))
	var dist = sqrt(((dx * dx) + (dy * dy)))
	if (dist < 6):
		return true
	var slowFactor = ((entity.get("slowFactor") if L.t(entity.get("slowFactor")) else 0.55) if (L.t(entity.get("slowTimer")) and (entity.get("slowTimer") > 0)) else 1.0)
	var frenzyFactor = (1.35 if (L.t(entity.get("frenzyTimer")) and (entity.get("frenzyTimer") > 0)) else 1.0)
	if (L.t(entity.get("team")) and L.t(teamBuff(entity.get("team"), "haste"))):
		frenzyFactor = (frenzyFactor * 1.3)
	var terrainMult = (1.0 if (L.t(entity.get("isAir")) or (entity.get("trait") == "treant")) else getTerrainSpeedMult(entity.get("x"), entity.get("y")))
	var effectiveSpeed = L.lmax(12, (((entity.get("speed") * slowFactor) * frenzyFactor) * terrainMult))
	var ux = L.div(dx, dist)
	var uy = L.div(dy, dist)
	var step_ = (effectiveSpeed * dt)
	var nextX = (entity.get("x") + (ux * step_))
	var nextY = (entity.get("y") + (uy * step_))
	if (L.t(entity.get("isAir")) or L.t(isBlockedByObstacle(entity.get("x"), entity.get("y"), 12))):
		entity["x"] = nextX
		entity["y"] = nextY
	elif (not L.t(isBlockedByObstacle(nextX, nextY, 12))):
		entity["x"] = nextX
		entity["y"] = nextY
	elif ((abs(ux) > 0.15) and (not L.t(isBlockedByObstacle(nextX, entity.get("y"), 12)))):
		entity["x"] = nextX
	elif ((abs(uy) > 0.15) and (not L.t(isBlockedByObstacle(entity.get("x"), nextY, 12)))):
		entity["y"] = nextY
	else:
		var sideA_x = (entity.get("x") - (uy * step_))
		var sideA_y = (entity.get("y") + (ux * step_))
		var sideB_x = (entity.get("x") + (uy * step_))
		var sideB_y = (entity.get("y") - (ux * step_))
		var aOk = (((sideA_y >= 110) and (sideA_y <= (World.get("mapH") - 80))) and (not L.t(isBlockedByObstacle(sideA_x, sideA_y, 12))))
		var bOk = (((sideB_y >= 110) and (sideB_y <= (World.get("mapH") - 80))) and (not L.t(isBlockedByObstacle(sideB_x, sideB_y, 12))))
		if (L.t(aOk) and L.t(bOk)):
			if (distBetween(sideA_x, sideA_y, tx, ty) <= distBetween(sideB_x, sideB_y, tx, ty)):
				var __a83 = sideA_x
				var __a84 = sideA_y
				entity["x"] = __a83
				entity["y"] = __a84
			else:
				var __a85 = sideB_x
				var __a86 = sideB_y
				entity["x"] = __a85
				entity["y"] = __a86
		elif L.t(aOk):
			var __a87 = sideA_x
			var __a88 = sideA_y
			entity["x"] = __a87
			entity["y"] = __a88
		elif L.t(bOk):
			var __a89 = sideB_x
			var __a90 = sideB_y
			entity["x"] = __a89
			entity["y"] = __a90
	World_faceBy(entity, dx, dy)
	entity["movedT"] = 0.15
	return false

func spawnSpriteFx(kind = null, x = null, y = null, scale = null, dur = null, delay = null, _x1 = null, _x2 = null, _x3 = null):
	World["spriteFx"] = (World.get("spriteFx") if L.t(World.get("spriteFx")) else {})
	L.tinsert(World.get("spriteFx"), {"kind": kind, "x": x, "y": y, "scale": (scale if L.t(scale) else 0.5), "t": (-(delay if L.t(delay) else 0)), "dur": (dur if L.t(dur) else 0.6)})

func spawnProjectile(kind = null, x1 = null, y1 = null, x2 = null, y2 = null, dur = null, tint = null, _x1 = null, _x2 = null, _x3 = null):
	World["projectiles"] = (World.get("projectiles") if L.t(World.get("projectiles")) else {})
	L.tinsert(World.get("projectiles"), {"kind": kind, "x1": x1, "y1": y1, "x2": x2, "y2": y2, "t": 0, "dur": (dur if L.t(dur) else 0.25), "tint": tint})

func addDmgNum(x = null, y = null, v = null, red = null, big = null, _x1 = null, _x2 = null, _x3 = null):
	World["dmgNums"] = (World.get("dmgNums") if L.t(World.get("dmgNums")) else {})
	if (L.length(World.get("dmgNums")) >= 70):
		L.tremove(World.get("dmgNums"), 1)
	L.tinsert(World.get("dmgNums"), {"x": (x + L.random((-8), 8)), "y": y, "v": v, "t": 0, "red": red, "big": big})

func critImpact(x = null, y = null, big = null, _x1 = null, _x2 = null, _x3 = null):
	var pool = World.get("critFx")
	if (not L.t(pool)):
		pool = {}
		for i in range(1, int(CRIT_FX_MAX) + 1):
			pool[i] = {"on": false, "x": 0, "y": 0, "t": 0, "s": 0.6, "rot": 0}
		World["critFx"] = pool
	var slot = null
	var oldest = (-1)
	for i_2 in range(1, int(CRIT_FX_MAX) + 1):
		var c = pool.get(i_2)
		if (not L.t(c.get("on"))):
			slot = c
			break
		if (c.get("t") > oldest):
			oldest = c.get("t")
			slot = c
	slot["on"] = true
	var __a91 = x
	var __a92 = y
	var __a93 = 0
	slot["x"] = __a91
	slot["y"] = __a92
	slot["t"] = __a93
	slot["s"] = (0.8 if L.t(big) else 0.62)
	slot["rot"] = ((L.random() * 0.8) - 0.4)
	if (PxFx.count("crit") < 6):
		PxFx.spawn("crit", x, (y + 16), (1.3 if L.t(big) else 1.0))
	if ((World.get("critJoltCd") if L.t(World.get("critJoltCd")) else 0) <= 0):
		World["critJoltCd"] = CRIT_JOLT_CD
		World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 4)
		World["hitstop"] = L.lmax((World.get("hitstop") if L.t(World.get("hitstop")) else 0), 0.05)
	if ((World.get("critSfxCd") if L.t(World.get("critSfxCd")) else 0) <= 0):
		World["critSfxCd"] = 0.1
		SFX.play("crit", 0.08)

func updateCritFx(rdt = null, _x1 = null, _x2 = null, _x3 = null):
	World["critJoltCd"] = L.lmax(0, ((World.get("critJoltCd") if L.t(World.get("critJoltCd")) else 0) - rdt))
	World["critSfxCd"] = L.lmax(0, ((World.get("critSfxCd") if L.t(World.get("critSfxCd")) else 0) - rdt))
	var pool = World.get("critFx")
	if (not L.t(pool)):
		return
	for i in range(1, int(CRIT_FX_MAX) + 1):
		var c = pool.get(i)
		if L.t(c.get("on")):
			c["t"] = (c.get("t") + rdt)
			if (c.get("t") >= CRIT_FX_DUR):
				c["on"] = false

func drawCritFx(sh = null, _x1 = null, _x2 = null, _x3 = null):
	var pool = World.get("critFx")
	if (not L.t(pool)):
		return
	var ca = (sh.get("fx").get("crit") if L.t(sh) else sh)
	for i in range(1, int(CRIT_FX_MAX) + 1):
		var c = pool.get(i)
		if L.t(c.get("on")):
			var p = L.lmin(1, L.div(c.get("t"), CRIT_FX_DUR))
			var a = (1 - L.lmax(0, L.div((p - 0.6), 0.4)))
			if L.t(ca):
				var n = L.length(ca.get("quads"))
				var idx = L.lmin(n, (L.floor_((p * n)) + 1))
				if L.t(ca.get("additive")):
					LG.setBlendMode("add")
				LG.setColor(1, 1, 1, a)
				LG.draw(ca.get("img"), ca.get("quads").get(L.k(idx)), c.get("x"), c.get("y"), c.get("rot"), c.get("s"), c.get("s"), L.div(ca.get("size"), 2), L.div(ca.get("size"), 2))
				LG.setBlendMode("alpha")
			else:
				var grow = (1 - ((1 - p) * (1 - p)))
				var R = ((64 * c.get("s")) * (0.7 + (0.5 * grow)))
				LG.setColor(1.0, 0.84, 0.35, ((0.75 * a) * (1 - p)))
				LG.setLineWidth(3)
				LG.circle("line", c.get("x"), c.get("y"), (R * (0.45 + (0.6 * grow))))
				LG.setLineWidth(1)
				for k in range(0, int(7) + 1):
					var ang = (c.get("rot") + L.div((k * PI), 4))
					var len_ = (R * (1 if (L.mod(k, 2) == 0) else 0.6))
					var wdt = (R * (0.16 if (L.mod(k, 2) == 0) else 0.11))
					var cs = cos(ang)
					var sn = sin(ang)
					var px = ((-sn) * wdt)
					var py = (cs * wdt)
					LG.setColor(0.83, 0.5, 0.15, (0.9 * a))
					LG.polygon("fill", (c.get("x") + (px * 1.35)), (c.get("y") + (py * 1.35)), (c.get("x") + (cs * (len_ + 4))), (c.get("y") + (sn * (len_ + 4))), (c.get("x") - (px * 1.35)), (c.get("y") - (py * 1.35)))
					LG.setColor(1.0, 0.84, 0.32, a)
					LG.polygon("fill", (c.get("x") + px), (c.get("y") + py), (c.get("x") + (cs * len_)), (c.get("y") + (sn * len_)), (c.get("x") - px), (c.get("y") - py))
					LG.setColor(1.0, 1.0, 0.89, a)
					LG.polygon("fill", (c.get("x") + (px * 0.45)), (c.get("y") + (py * 0.45)), (c.get("x") + ((cs * len_) * 0.62)), (c.get("y") + ((sn * len_) * 0.62)), (c.get("x") - (px * 0.45)), (c.get("y") - (py * 0.45)))
				LG.setColor(1.0, 1.0, 0.91, a)
				LG.circle("fill", c.get("x"), c.get("y"), ((R * 0.2) * (1.3 - p)))
				LG.setBlendMode("add")
				LG.setColor(0.98, 0.81, 0.33, (0.4 * a))
				LG.circle("fill", c.get("x"), c.get("y"), (R * 0.5))
				LG.setBlendMode("alpha")

func unitEmote(u = null, id = null, dur = null, force = null, _x1 = null, _x2 = null, _x3 = null):
	if (((not L.t(World.get("castleBaked"))) or (not L.t(u))) or L.t(u.get("isAir"))):
		return
	var now = LOV.timer_getTime()
	if ((not L.t(force)) and ((u.get("emoteCdUntil") if L.t(u.get("emoteCdUntil")) else 0) > now)):
		return
	dur = L.lmax(3.0, (dur if L.t(dur) else 3.0))
	u["emote"] = {"id": id, "t0": now, "dur": dur}
	u["emoteCdUntil"] = (((now + dur) + 2.0) + (L.random() * 2.5))

func onHit(src = null, target = null, dmg = null, kind = null, _x1 = null, _x2 = null, _x3 = null):
	target["hitT"] = 0.14
	if (((kind != "building") and L.t(target.get("hp"))) and L.t(target.get("maxHp"))):
		if ((target.get("hp") <= 0) and L.t(src)):
			unitEmote(src, ("heart" if (L.random() < 0.6) else "cheer"), 1.4, true)
		elif ((target.get("hp") < (target.get("maxHp") * 0.3)) and (not L.t(target.get("lowHpEmoted")))):
			target["lowHpEmoted"] = true
			unitEmote(target, "sweat", 1.5, true)
		elif ((target.get("hp") > 0) and (L.random() < 0.12)):
			unitEmote(target, "angry", 1.2)
	if (((L.t(src) and ((src.get("raceSlow") if L.t(src.get("raceSlow")) else 0) > 0)) and (kind != "building")) and L.t(target.get("hp"))):
		applySlow(target, 1.0, (1 - src.get("raceSlow")))
	if ((kind != "building") and L.t(src)):
		var dx = (target.get("x") - src.get("x"))
		var dy = (target.get("y") - src.get("y"))
		var d = sqrt(((dx * dx) + (dy * dy)))
		if (d < 1):
			d = 1
		var melee = ((src.get("range") if L.t(src.get("range")) else 40) < 70)
		var kb = (10 if (src.get("trait") == "siege") else (7 if L.t(melee) else 3))
		if L.t(World.get("lanePath")):
			kb = 0
		var nx = (target.get("x") + (L.div(dx, d) * kb))
		var ny = (target.get("y") + ((L.div(dy, d) * kb) * 0.6))
		if (((ny > 100) and (ny < (World.get("mapH") - 40))) and (not L.t(isBlockedByObstacle(nx, ny, 10)))):
			var __a94 = nx
			var __a95 = ny
			target["x"] = __a94
			target["y"] = __a95
		if L.t(melee):
			if (PxFx.count("hit") < 10):
				PxFx.spawn("hit", (target.get("x") + L.random((-6), 6)), (target.get("y") - 12), 0.9)
			if ((World.get("hitCd") if L.t(World.get("hitCd")) else 0) <= 0):
				World["hitstop"] = L.lmax((World.get("hitstop") if L.t(World.get("hitstop")) else 0), 0.035)
				World["hitCd"] = 0.22
	addDmgNum(target.get("x"), (target.get("y") - 34), dmg, (target.get("team") == "blue"), (dmg >= 40))
	if (dmg >= 40):
		World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 3)

func startAttackAnim(u = null, tx = null, ty = null, _x1 = null, _x2 = null, _x3 = null):
	var dur = L.lmin(0.55, L.lmax(0.3, (u.get("atkSpeed") * 0.7)))
	var __a96 = dur
	var __a97 = dur
	u["atkAnimT"] = __a96
	u["atkAnimDur"] = __a97
	if L.t(tx):
		World_faceBy(u, (tx - u.get("x")), ((ty if L.t(ty) else u.get("y")) - u.get("y")))

func buildNavGrid(_x1 = null, _x2 = null, _x3 = null):
	var obstacles = {}
	var __it98 = World.get("trees")
	for _u in L.ipairs(__it98):
		var tr = __it98[_u]
		L.tinsert(obstacles, {"x": tr.get("x"), "y": tr.get("y"), "r": 20})
	var __it99 = World.get("rocks")
	for _u_2 in L.ipairs(__it99):
		var rk = __it99[_u_2]
		L.tinsert(obstacles, {"x": rk.get("x"), "y": rk.get("y"), "r": 18})
	var __it100 = (World.get("ponds") if L.t(World.get("ponds")) else {})
	for _u_3 in L.ipairs(__it100):
		var p = __it100[_u_3]
		L.tinsert(obstacles, {"x": p.get("x"), "y": p.get("y"), "w": p.get("w"), "h": p.get("h"), "rect": true})
	var __it101 = (World.get("cliffs") if L.t(World.get("cliffs")) else {})
	for _u_4 in L.ipairs(__it101):
		var p_2 = __it101[_u_4]
		L.tinsert(obstacles, {"x": p_2.get("x"), "y": p_2.get("y"), "w": p_2.get("w"), "h": p_2.get("h"), "rect": true})
	Nav.build(obstacles, World.get("mapW"), World.get("mapH"), 110, (World.get("mapH") - 80))

func moveTowards(entity = null, tx = null, ty = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(entity.get("isAir")) or (not L.t(Nav.ready_))):
		return stepTowards(entity, tx, ty, dt)
	var dx = (tx - entity.get("x"))
	var dy = (ty - entity.get("y"))
	if (((dx * dx) + (dy * dy)) < 36):
		entity["path"] = null
		return true
	entity["stuckT"] = ((entity.get("stuckT") if L.t(entity.get("stuckT")) else 0) + dt)
	if (entity.get("stuckT") >= 0.5):
		var lx = (entity.get("lastX") if L.t(entity.get("lastX")) else (entity.get("x") + 100))
		var ly = (entity.get("lastY") if L.t(entity.get("lastY")) else entity.get("y"))
		var moved = distBetween(lx, ly, entity.get("x"), entity.get("y"))
		var expected = (((entity.get("speed") if L.t(entity.get("speed")) else 60) * 0.5) * 0.2)
		if (moved < L.lmax(3, expected)):
			entity["forcePathT"] = 1.5
			entity["path"] = null
			entity["repathT"] = 0
			entity["unstickSide"] = (-(entity.get("unstickSide") if L.t(entity.get("unstickSide")) else 1))
		var __a102 = entity.get("x")
		var __a103 = entity.get("y")
		entity["lastX"] = __a102
		entity["lastY"] = __a103
		entity["stuckT"] = 0
	if (L.t(entity.get("forcePathT")) and (entity.get("forcePathT") > 0)):
		entity["forcePathT"] = (entity.get("forcePathT") - dt)
	var forced = ((entity.get("forcePathT") > 0) if L.t(entity.get("forcePathT")) else entity.get("forcePathT"))
	if ((not L.t(forced)) and L.t(Nav.lineClear(entity.get("x"), entity.get("y"), tx, ty))):
		entity["path"] = null
		return stepTowards(entity, tx, ty, dt)
	entity["repathT"] = ((entity.get("repathT") if L.t(entity.get("repathT")) else 0) - dt)
	var p = entity.get("path")
	var needPath = ((((not L.t(p)) or (entity.get("pathVer") != Nav.version)) or (entity.get("repathT") <= 0)) if L.t((((not L.t(p)) or (entity.get("pathVer") != Nav.version)) or (entity.get("repathT") <= 0))) else ((distBetween(entity.get("pathGX"), entity.get("pathGY"), tx, ty) > 48) if L.t(entity.get("pathGX")) else entity.get("pathGX")))
	if (L.t(needPath) and (Nav.budget > 0)):
		Nav.budget = (Nav.budget - 1)
		p = Nav.findPath(entity.get("x"), entity.get("y"), tx, ty)
		entity["path"] = p
		entity["pathIdx"] = 1
		entity["pathVer"] = Nav.version
		var __a104 = tx
		var __a105 = ty
		entity["pathGX"] = __a104
		entity["pathGY"] = __a105
		entity["repathT"] = (1.0 + (L.random() * 0.6))
	if (L.t(p) and L.t(p.get(L.k((entity.get("pathIdx") if L.t(entity.get("pathIdx")) else 1))))):
		var i = (entity.get("pathIdx") if L.t(entity.get("pathIdx")) else 1)
		if ((i < L.length(p)) and L.t(Nav.lineClear(entity.get("x"), entity.get("y"), p.get(L.k((i + 1))).get("x"), p.get(L.k((i + 1))).get("y")))):
			i = (i + 1)
		var wp = p.get(L.k(i))
		if (distBetween(entity.get("x"), entity.get("y"), wp.get("x"), wp.get("y")) < 8):
			if (i >= L.length(p)):
				if L.t(p.get("short")):
					entity["path"] = null
					return true
				entity["path"] = null
				return stepTowards(entity, tx, ty, dt)
			i = (i + 1)
			wp = p.get(L.k(i))
		entity["pathIdx"] = i
		var arrived = stepTowards(entity, wp.get("x"), wp.get("y"), dt)
		return ((distBetween(entity.get("x"), entity.get("y"), tx, ty) < 6) if ((L.t(arrived) and (i >= L.length(p))) and (not L.t(p.get("short")))) else ((not L.t(p.get("short"))) if (L.t(arrived) and (i >= L.length(p))) else ((i >= L.length(p)) if L.t(arrived) else arrived)))
	if (L.t(forced) and L.t(entity.get("unstickSide"))):
		var len_ = sqrt(((dx * dx) + (dy * dy)))
		var px = (L.div((-dy), len_) * entity.get("unstickSide"))
		var py = (L.div(dx, len_) * entity.get("unstickSide"))
		var s = ((entity.get("speed") if L.t(entity.get("speed")) else 60) * dt)
		var nx = (entity.get("x") + (px * s))
		var ny = (entity.get("y") + (py * s))
		if (((ny > 110) and (ny < (World.get("mapH") - 80))) and (not L.t(isBlockedByObstacle(nx, ny, 12)))):
			var __a106 = nx
			var __a107 = ny
			entity["x"] = __a106
			entity["y"] = __a107
			return false
	return stepTowards(entity, tx, ty, dt)

func love_load(_x1 = null, _x2 = null, _x3 = null):
	LobbyUI.account = Account
	LOV.window_setTitle("Deckhold: Eldoria Defense")
	LG.setDefaultFilter("nearest", "nearest")
	loadKoreanFont()
	UISkin.load_()
	var uiImg = func(p = null, _x1 = null, _x2 = null, _x3 = null):
		if (not L.t(LOV.filesystem_getInfo(p))):
			return null
		var __m = L.pcall(Callable(LG, "newImage"), [p])
		var ok = __m[0] if __m.size() > 0 else null
		var im = __m[1] if __m.size() > 1 else null
		return (im if L.t(ok) else null)
	Assets["ui"] = {"chestClosed": uiImg.call("art/ui/chest_closed.png"), "chestOpen": uiImg.call("art/ui/chest_open.png"), "skill": {"aoe": uiImg.call("art/ui/skill_aoe.png"), "king": uiImg.call("art/ui/skill_king.png"), "fire": uiImg.call("art/ui/skill_fire.png"), "ice": uiImg.call("art/ui/skill_water.png"), "wind": uiImg.call("art/ui/skill_wind.png"), "none": uiImg.call("art/ui/skill_none.png")}}
	HeroInv.skillIcons = Assets.get("ui").get("skill")
	var loadImg = func(__va = []):
		var __it108 = L.arr(__va)
		for _u in L.ipairs(__it108):
			var name = __it108[_u]
			if L.t(LOV.filesystem_getInfo(name)):
				var __m = L.pcall(Callable(LG, "newImage"), [name])
				var ok = __m[0] if __m.size() > 0 else null
				var img = __m[1] if __m.size() > 1 else null
				if L.t(ok):
					return img
		return null
	Assets["spriteSheet"] = loadImg.call(["hero.png"])
	Assets["baseBlue"] = loadImg.call(["base_Blue.png", "base_blue.png"])
	Assets["baseRed"] = loadImg.call(["base_Red.png", "base_red.png"])
	Assets["mine"] = loadImg.call(["mine.png"])
	Assets["treeImg"] = loadImg.call(["Tree.png", "tree.png"])
	if L.t(Assets.get("treeImg")):
		var __m = Assets.get("treeImg").getDimensions()
		var tw = __m[0] if __m.size() > 0 else null
		var th = __m[1] if __m.size() > 1 else null
		if ((tw >= 500) and (th >= 400)):
			Assets["treeQuad"] = LG.newQuad(0, 0, L.div(tw, 4), L.div(th, 3), tw, th)
	Assets["rockImg"] = loadImg.call(["rock.png"])
	Assets["bushImg"] = loadImg.call(["bush.png"])
	Assets["towerBlueImg"] = loadImg.call(["Tower_Blue.png", "tower_blue.png"])
	Assets["towerRedImg"] = loadImg.call(["Tower_Red.png", "tower_red.png"])
	Assets["barracksBlueImg"] = loadImg.call(["barracks_blue.png"])
	Assets["barracksRedImg"] = loadImg.call(["barracks_red.png"])
	Assets["workerBlueImg"] = loadImg.call(["worker_blue.png", "Pawn.png"])
	Assets["workerRedImg"] = (loadImg.call(["worker_red.png"]) if L.t(loadImg.call(["worker_red.png"])) else Assets.get("workerBlueImg"))
	Assets["workerRedTint"] = (not L.t(LOV.filesystem_getInfo("worker_red.png")))
	if L.t(Assets.get("workerBlueImg")):
		var __m_2 = Assets.get("workerBlueImg").getDimensions()
		var iw = __m_2[0] if __m_2.size() > 0 else null
		var ih = __m_2[1] if __m_2.size() > 1 else null
		var fw = L.div(iw, 6)
		var rowY = (fw if (ih >= (fw * 2)) else 0)
		for i in range(0, int(5) + 1):
			L.tinsert(Assets.get("workerQuads"), LG.newQuad((i * fw), rowY, fw, fw, iw, ih))
	Assets["heroArt"] = {}
	var __it109 = HeroRoster.ORDER
	for _u in L.ipairs(__it109):
		var hid = __it109[_u]
		var dir = ("art/hero_" + L.tostring(hid) + "/")
		var art = {"sheet": loadImg.call([(L.tostring(dir) + "hero_" + L.tostring(hid) + "_sheet.png")]), "portrait": loadImg.call([(L.tostring(dir) + "hero_" + L.tostring(hid) + "_portrait.png")]), "full": loadImg.call([(L.tostring(dir) + "hero_" + L.tostring(hid) + "_full.png")]), "fx": loadImg.call([(L.tostring(dir) + "fx_skill_" + L.tostring(hid) + ".png")]), "icon": loadImg.call([(L.tostring(dir) + "icon_skill_" + L.tostring(hid) + ".png")])}
		if L.t(art.get("sheet")):
			var __m_3 = art.get("sheet").getDimensions()
			var sw = __m_3[0] if __m_3.size() > 0 else null
			var sh = __m_3[1] if __m_3.size() > 1 else null
			var fw_2 = L.div(sw, 6)
			art["rows"] = {}
			for row in range(0, int((L.floor_(L.div(sh, fw_2)) - 1)) + 1):
				var q = {}
				for c in range(0, int(5) + 1):
					L.tinsert(q, LG.newQuad((c * fw_2), (row * fw_2), fw_2, fw_2, sw, sh))
				art.get("rows")[(row + 1)] = q
		if L.t(art.get("fx")):
			var __m_4 = art.get("fx").getDimensions()
			var fxw = __m_4[0] if __m_4.size() > 0 else null
			var fxh = __m_4[1] if __m_4.size() > 1 else null
			art["fxFrames"] = {}
			for c_2 in range(0, int((L.floor_(L.div(fxw, fxh)) - 1)) + 1):
				L.tinsert(art.get("fxFrames"), LG.newQuad((c_2 * fxh), 0, fxh, fxh, fxw, fxh))
		if L.t(art.get("full")):
			art.get("full").setFilter("linear", "linear")
		if L.t(art.get("portrait")):
			art.get("portrait").setFilter("linear", "nearest")
		Assets.get("heroArt")[L.k(hid)] = art
	if L.t(Assets.get("spriteSheet")):
		var __m_5 = Assets.get("spriteSheet").getDimensions()
		var imgW = __m_5[0] if __m_5.size() > 0 else null
		var imgH = __m_5[1] if __m_5.size() > 1 else null
		var cols = 6
		var frameW = L.div(imgW, cols)
		var frameH = frameW
		var runRowY = (frameH if (imgH >= (frameH * 2)) else 0)
		for i_2 in range(0, int((cols - 1)) + 1):
			L.tinsert(Assets.get("frames"), LG.newQuad((i_2 * frameW), runRowY, frameW, frameH, imgW, imgH))
	L.randomseed(42)
	for x in L.irange(40, (World.get("mapW") - 40), 85):
		if ((x > 220) and (x < (World.get("mapW") - 220))):
			L.tinsert(World.get("trees"), {"x": (x + L.random((-15), 15)), "y": (95 + L.random((-10), 15))})
		L.tinsert(World.get("trees"), {"x": (x + L.random((-15), 15)), "y": (665 + L.random((-15), 15))})
	for i_3 in range(1, int(12) + 1):
		var rx = L.random(400, (World.get("mapW") - 400))
		var ry = (L.random(150, 250) if (L.mod(i_3, 2) == 0) else L.random(520, 610))
		L.tinsert(World.get("rocks"), {"x": rx, "y": ry})
	for i_4 in range(1, int(16) + 1):
		var bx = L.random(390, (World.get("mapW") - 390))
		var by = (L.random(140, 290) if (L.mod(i_4, 2) == 0) else L.random(490, 620))
		L.tinsert(World.get("bushes"), {"x": bx, "y": by})
	for i_5 in range(1, int(35) + 1):
		L.tinsert(World.get("grassPatches"), {"x": L.random(40, (World.get("mapW") - 40)), "y": L.random(80, (World.get("mapH") - 40)), "w": L.random(40, 100), "h": L.random(20, 45)})
	L.randomseed(L.time_())
	SaveSystem.load_(Account)
	if ((Account.get("tutVer") if L.t(Account.get("tutVer")) else 0) < 2):
		Account["tutVer"] = 2
		Account["tutDone"] = false
		Account["tutStep"] = 1
		Account["tutSeen"] = false
	elif (L.t(Account.get("tutSeen")) and (not L.t(Account.get("tutDone")))):
		if L.t(Account.get("tutMatchDone")):
			Account["tutDone"] = true
		else:
			Account["tutStep"] = 1
	Account["maxStage"] = L.lmax((Account.get("maxStage") if L.t(Account.get("maxStage")) else 1), (Account.get("stage") if L.t(Account.get("stage")) else 1))
	if L.t(Account.get("nextItemUid")):
		HeroInv.nextItemUid = L.lmax(HeroInv.nextItemUid, Account.get("nextItemUid"))
	var __it110 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for _u_2 in L.ipairs(__it110):
		var it = __it110[_u_2]
		if (L.t(it.get("uid")) and (it.get("uid") > HeroInv.nextItemUid)):
			HeroInv.nextItemUid = it.get("uid")
	HeroInv.init_(Account)
	MetaSys.init_(Account)
	MetaSys.checkDailyReset(Account)
	LobbyUI.load_()
	LobbyUI.init_(Account)
	ArmyUI.load_()
	ArmyUI.init_(Account)
	SFX.init_()
	SFX.setEnabled(Account.get("soundEnabled"))
	TeamArt.shared()
	resetGame("title")

func love_quit(_x1 = null, _x2 = null, _x3 = null):
	Account["nextItemUid"] = HeroInv.nextItemUid
	SaveSystem.save(Account)
	return false

func love_focus(focused = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(focused)):
		Account["nextItemUid"] = HeroInv.nextItemUid
		SaveSystem.save(Account)

func love_textinput(t = null, _x1 = null, _x2 = null, _x3 = null):
	pass

func love_keypressed(key = null, _x1 = null, _x2 = null, _x3 = null):
	if (key == "back"):
		if (World.get("gamePhase") == "title"):
			if L.t(MetaSys.reveal):
				MetaSys.revealClick(Account)
			elif L.t(LobbyUI.isOpen()):
				LobbyUI.popup = null
			elif L.t(UI.get("matching")):
				if (not L.t(UI.get("matching").get("found"))):
					UI["matching"] = null
			elif L.t(MetaSys.isOpen()):
				MetaSys.close()
			elif L.t(HeroInv.isOpen()):
				HeroInv.closeScreen()
			elif L.t(ArmyUI.isOpen()):
				ArmyUI.open = false
			else:
				var nowB = LOV.timer_getTime()
				if (L.t(UI.get("backQuitT")) and ((nowB - UI.get("backQuitT")) < 2.5)):
					SaveSystem.save(Account)
					LOV.event_quit()
				else:
					UI["backQuitT"] = nowB
					LobbyUI.toast("한 번 더 누르면 게임을 끝내요")
		elif ((World.get("gamePhase") == "gameover") or (World.get("gamePhase") == "dying")):
			pass
		elif L.t(UI.get("surrenderConfirmOpen")):
			UI["surrenderConfirmOpen"] = false
		elif ((L.t(UI.get("choiceModalOpen")) or L.t(UI.get("elementModalOpen"))) or L.t(UI.get("elementSkillModalOpen"))):
			UI["choiceModalOpen"] = false
			UI["elementModalOpen"] = false
			UI["elementSkillModalOpen"] = false
			UI["currentChoices"] = {}
		else:
			World["paused"] = (not L.t(World.get("paused")))
		return
	if (World.get("gamePhase") == "title"):
		if L.t(MetaSys.reveal):
			if (((key == "escape") or (key == "return")) or (key == "space")):
				MetaSys.revealClick(Account)
			return
		if L.t(MetaSys.isOpen()):
			MetaSys.keypressed(key)
			return
		if L.t(HeroInv.isOpen()):
			HeroInv.keypressed(key)
			return
		if L.t(UI.get("settingsModalOpen")):
			if (key == "escape"):
				UI["settingsModalOpen"] = false
			return
		if L.t(UI.get("matching")):
			if (key == "escape"):
				UI["matching"] = null
			return
		if L.t(UI.get("armyMenuOpen")):
			if (key == "escape"):
				UI["armyMenuOpen"] = false
			return
		if ((key == "return") or (key == "space")):
			startMatching()
		return
	if L.t(UI.get("surrenderConfirmOpen")):
		if (key == "escape"):
			UI["surrenderConfirmOpen"] = false
		return
	if ((L.t(UI.get("choiceModalOpen")) or L.t(UI.get("elementModalOpen"))) or L.t(UI.get("elementSkillModalOpen"))):
		if (key == "escape"):
			UI["choiceModalOpen"] = false
			UI["elementModalOpen"] = false
			UI["elementSkillModalOpen"] = false
			UI["currentChoices"] = {}
		return
	if ((World.get("gamePhase") == "gameover") and (((key == "return") or (key == "space")) or (key == "escape"))):
		resetGame("title")
		return
	if ((key == "r") and (World.get("gamePhase") == "gameover")):
		resetGame("title")
	elif ((key == "t") and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))):
		UI["autoBattle"] = (not L.t(UI.get("autoBattle")))
		hero["targetingMode"] = false
		UI.get("drawBanner")["text"] = ("아군 자동 전투 ON — 건설·강화·영웅 이동/스킬 자동 진행" if L.t(UI.get("autoBattle")) else "아군 자동 전투 OFF — 수동 조작 모드")
		UI.get("drawBanner")["color"] = ({1: 0.57, 2: 0.9, 3: 0.57} if L.t(UI.get("autoBattle")) else {1: 0.86, 2: 0.87, 3: 0.92})
		UI.get("drawBanner")["timer"] = 2.2
	elif (key == "escape"):
		hero["targetingMode"] = false
		hero["moveTarget"] = null

func getChoiceModalButtons(withReroll = null, _x1 = null, _x2 = null, _x3 = null):
	var y = (((CARD_TOP + (CARD_H * 3)) + (CARD_GAP * 2)) + 34)
	var h = 60
	if L.t(withReroll):
		return [{"x": (L.div(BattleW, 2) - 290), "y": y, "w": 270, "h": h}, {"x": (L.div(BattleW, 2) + 20), "y": y, "w": 270, "h": h}]
	return [{"x": (L.div(BattleW, 2) - 135), "y": y, "w": 270, "h": h}, null]

func getCardRect(index = null, _x1 = null, _x2 = null, _x3 = null):
	return [L.div((BattleW - CARD_W), 2), (CARD_TOP + ((index - 1) * (CARD_H + CARD_GAP))), CARD_W, CARD_H]

func addSummonFx(x = null, y = null, r = null, dur = null, _x1 = null, _x2 = null, _x3 = null):
	World["summonFx"] = (World.get("summonFx") if L.t(World.get("summonFx")) else {})
	if (L.length(World.get("summonFx")) < 12):
		L.tinsert(World.get("summonFx"), {"x": x, "y": y, "r": r, "t": 0, "dur": (dur if L.t(dur) else 1.4)})
	SFX.play("summon")

func riseSkeleton(sk = null, _x1 = null, _x2 = null, _x3 = null):
	sk["artKind"] = "skeleton"
	var __a111 = 0.75
	var __a112 = 0.75
	sk["riseT"] = __a111
	sk["riseDur"] = __a112
	SFX.play("summon")

func triggerAreaMagicAt(caster = null, team = null, targetX = null, targetY = null, _x1 = null, _x2 = null, _x3 = null):
	caster["skillTimer"] = caster.get("skillCd")
	caster["castTimer"] = 0.6
	caster["facing"] = (1 if (targetX >= caster.get("x")) else (-1))
	if (team == "blue"):
		vibrate("skill")
		MetaSys.recordEvent(Account, "heroSkills", 1)
	var heroId = ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if (team == "blue") else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))
	var hDef = HeroRoster.getHero(heroId)
	var sType = (hDef.get("skillType") if L.t(hDef.get("skillType")) else "smite")
	var effPower = caster.get("aoePower")
	var effRadius = caster.get("aoeRadius")
	if (sType == "warcry"):
		effPower = L.floor_((caster.get("aoePower") * 0.96))
	elif (sType == "starfall"):
		effPower = L.floor_((caster.get("aoePower") * 0.85))
		effRadius = (caster.get("aoeRadius") + 25)
	elif (sType == "barrage"):
		effPower = L.floor_((caster.get("aoePower") * 1.22))
		effRadius = L.lmax(85, (caster.get("aoeRadius") - 10))
	elif (sType == "raise"):
		effPower = L.floor_((caster.get("aoePower") * 0.68))
	elif (sType == "bless"):
		effPower = L.floor_((caster.get("aoePower") * 0.5))
		effRadius = (caster.get("aoeRadius") + 20)
	elif (sType == "quake"):
		effPower = L.floor_((caster.get("aoePower") * 1.15))
		effRadius = L.lmax(90, (caster.get("aoeRadius") - 15))
	elif (sType == "volley"):
		effPower = L.floor_((caster.get("aoePower") * 1.1))
	var __it113 = World.get("units")
	for _u in L.ipairs(__it113):
		var u = __it113[_u]
		if ((u.get("team") != team) and (u.get("hp") > 0)):
			var dx = (u.get("x") - targetX)
			var dy = (u.get("y") - targetY)
			if (sqrt(((dx * dx) + (dy * dy))) <= effRadius):
				var dealtA = L.lmax(5, (effPower - u.get("def")))
				if ((sType == "volley") and L.t(u.get("isAir"))):
					dealtA = L.floor_((dealtA * 1.5))
				u["hp"] = (u.get("hp") - dealtA)
				onHit({"x": targetX, "y": targetY, "range": 30}, u, dealtA, "unit")
				if (sType == "starfall"):
					applySlow(u, 3.5, 0.55)
				elif (sType == "quake"):
					applySlow(u, 1.0, 0.05)
				var HERO_ELEM = {"smite": "shock", "starfall": "ice", "barrage": "fire", "warcry": "wind", "quake": "fire", "volley": "wind"}
				if L.t(HERO_ELEM.get(L.k(sType))):
					setElemFx(u, HERO_ELEM.get(L.k(sType)))
		elif (((u.get("team") == team) and (u.get("hp") > 0)) and (sType == "bless")):
			var dx_2 = (u.get("x") - targetX)
			var dy_2 = (u.get("y") - targetY)
			if ((sqrt(((dx_2 * dx_2) + (dy_2 * dy_2))) <= (effRadius + 40)) and (u.get("hp") < u.get("maxHp"))):
				u["hp"] = L.lmin(u.get("maxHp"), (u.get("hp") + L.floor_(((60 + (caster.get("aoePower") * 0.9)) + (u.get("maxHp") * 0.15)))))
				spawnSpriteFx("heal", u.get("x"), (u.get("y") - 6), 0.35, 0.6)
		elif (((u.get("team") == team) and (u.get("hp") > 0)) and (sType == "warcry")):
			var dx_3 = (u.get("x") - targetX)
			var dy_3 = (u.get("y") - targetY)
			if (sqrt(((dx_3 * dx_3) + (dy_3 * dy_3))) <= (effRadius + 40)):
				u["frenzyTimer"] = L.lmax((u.get("frenzyTimer") if L.t(u.get("frenzyTimer")) else 0), 6.0)
	hitWorkersIn(team, targetX, targetY, effRadius, effPower)
	if ((sType == "barrage") or (sType == "bless")):
		var mySlots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
		for _u_2 in L.ipairs(mySlots):
			var sl = mySlots[_u_2]
			if ((L.t(sl.get("building")) and (sl.get("hp") > 0)) and (sl.get("hp") < sl.get("maxHp"))):
				sl["hp"] = L.lmin(sl.get("maxHp"), (sl.get("hp") + 60))
		if (team == "blue"):
			World["blueBaseHp"] = L.lmin(baseMax("blue"), (World.get("blueBaseHp") + 60))
		else:
			World["redBaseHp"] = L.lmin(baseMax("red"), (World.get("redBaseHp") + 60))
	elif (sType == "raise"):
		var alive = 0
		var __it114 = World.get("units")
		for _u_3 in L.ipairs(__it114):
			var u_2 = __it114[_u_3]
			if (((u_2.get("team") == team) and L.t(u_2.get("isSummon"))) and (u_2.get("hp") > 0)):
				alive = (alive + 1)
		addSummonFx(targetX, targetY, 78, 1.7)
		addSummonFx(caster.get("x"), (caster.get("y") + 14), 30, 1.0)
		for i in range(1, int(L.lmin(2, (4 - alive))) + 1):
			spawnUnit(team, "Knight", (targetX + L.random((-28), 28)), (targetY + L.random((-24), 24)), null, true)
			var sk = World.get("units").get(L.length(World.get("units")))
			sk["lifeTimer"] = 25
			riseSkeleton(sk)
			sk["hp"] = L.floor_((sk.get("hp") * 0.6))
			sk["maxHp"] = sk.get("hp")
			sk["atk"] = L.floor_((sk.get("atk") * 0.7))
	spawnSpriteFx("explosion", targetX, (targetY - 10), L.div(effRadius, 70), 0.7)
	spawnSpriteFx("explosion_small", (targetX - (effRadius * 0.4)), targetY, L.div(effRadius, 140), 0.5, 0.08)
	spawnSpriteFx("explosion_small", (targetX + (effRadius * 0.4)), (targetY - 6), L.div(effRadius, 140), 0.5, 0.14)
	World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 9)
	World["hitstop"] = 0.06
	SFX.play("boom", 0.15)
	var fxCol = (hDef.get("color") if (team == "blue") else {1: 0.69, 2: 0.38, 3: 0.88})
	var art = (Assets.get("heroArt").get(L.k(heroId)) if L.t(Assets.get("heroArt")) else Assets.get("heroArt"))
	if (((L.t(art) and L.t(art.get("fx"))) and L.t(art.get("fxFrames"))) and (L.length(art.get("fxFrames")) > 0)):
		L.tinsert(World.get("areaEffects"), {"x": targetX, "y": targetY, "radius": effRadius, "color": fxCol, "timer": 0.85, "maxTimer": 0.85, "sprite": art.get("fx"), "frames": art.get("fxFrames"), "enemyTint": (team == "red"), "blend": ("alpha" if (sType == "quake") else "add")})
	else:
		L.tinsert(World.get("areaEffects"), {"x": targetX, "y": targetY, "radius": effRadius, "color": fxCol, "timer": 0.45, "maxTimer": 0.45})
	spawnPopup(targetX, (targetY - 25), (L.tostring(hDef.get("skillName")) + " -" + L.tostring(effPower)), fxCol)

func enemyCluster(team = null, radius = null, _x1 = null, _x2 = null, _x3 = null):
	var best = null
	var bestN = 0
	var r2 = (radius * radius)
	var __it115 = World.get("units")
	for _u in L.ipairs(__it115):
		var u = __it115[_u]
		if ((u.get("team") != team) and (u.get("hp") > 0)):
			var n = 0
			var __it116 = World.get("units")
			for _u_2 in L.ipairs(__it116):
				var v = __it116[_u_2]
				if ((v.get("team") == u.get("team")) and (v.get("hp") > 0)):
					var dx = (v.get("x") - u.get("x"))
					var dy = (v.get("y") - u.get("y"))
					if (((dx * dx) + (dy * dy)) <= r2):
						n = (n + 1)
			if (n > bestN):
				var __a117 = u
				var __a118 = n
				best = __a117
				bestN = __a118
	return [best, bestN]

func hitEnemiesIn(team = null, x = null, y = null, radius = null, dmg = null, slowDur = null, slowFactor = null, elem = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	var r2 = (radius * radius)
	var __it119 = World.get("units")
	for _u in L.ipairs(__it119):
		var u = __it119[_u]
		if ((u.get("team") != team) and (u.get("hp") > 0)):
			var dx = (u.get("x") - x)
			var dy = (u.get("y") - y)
			if (((dx * dx) + (dy * dy)) <= r2):
				if (dmg > 0):
					var d = L.lmax(5, (dmg - (u.get("def") if L.t(u.get("def")) else 0)))
					u["hp"] = (u.get("hp") - d)
					onHit({"x": x, "y": y, "range": 30}, u, d, "unit")
				if L.t(slowDur):
					applySlow(u, slowDur, slowFactor)
				if L.t(elem):
					setElemFx(u, elem)
				n = (n + 1)
	hitWorkersIn(team, x, y, radius, dmg)
	return n

func skillCentroid(team = null, _x1 = null, _x2 = null, _x3 = null):
	var sx = 0
	var sy = 0
	var n = 0
	var __it120 = World.get("units")
	for _u in L.ipairs(__it120):
		var u = __it120[_u]
		if ((u.get("team") == team) and (u.get("hp") > 0)):
			sx = (sx + u.get("x"))
			sy = (sy + u.get("y"))
			n = (n + 1)
	if (n == 0):
		var b = World.get("blueBasePos")
		if (team == "red"):
			b = World.get("redBasePos")
		return [b.get("x"), b.get("y")]
	return [L.div(sx, n), L.div(sy, n)]

func castDeckSkill(team = null, id = null, aimX = null, aimY = null, _x1 = null, _x2 = null, _x3 = null):
	var sd = BattleDeck.SKILLS.get(L.k(id))
	if (not L.t(sd)):
		return false
	var __m = skillCentroid(team)
	var cx = __m[0] if __m.size() > 0 else null
	var cy = __m[1] if __m.size() > 1 else null
	if (id == "mana"):
		var t = ClashMode.state(team)
		if L.t(t):
			t["manaBoostT"] = 20
		PxFx.spawn("warcry", cx, cy, 1.6)
	elif (id == "drum"):
		setBuff(team, "drum", 60)
		PxFx.spawn("warcry", cx, cy, 2.0)
		World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 5)
	elif (id == "iron"):
		setBuff(team, "iron", 60)
		PxFx.spawn("freeze", cx, (cy + 20), 1.2)
	elif (id == "haste"):
		setBuff(team, "haste", 30)
		PxFx.spawn("heal", cx, (cy + 20), 1.6)
	elif (id == "heal"):
		var __it121 = World.get("units")
		for _u in L.ipairs(__it121):
			var u = __it121[_u]
			if (((u.get("team") == team) and (u.get("hp") > 0)) and (u.get("hp") < u.get("maxHp"))):
				var h = L.floor_((u.get("maxHp") * 0.5))
				u["hp"] = L.lmin(u.get("maxHp"), (u.get("hp") + h))
				spawnPopup(u.get("x"), (u.get("y") - 40), ("+" + L.tostring(h)), {1: 0.4, 2: 1, 3: 0.5})
		PxFx.spawn("heal", cx, (cy + 20), 2.2)
	elif (id == "repair"):
		var maxHp = baseMax(team)
		if (team == "blue"):
			World["blueBaseHp"] = L.lmin(maxHp, (World.get("blueBaseHp") + (maxHp * 0.25)))
			PxFx.spawn("heal", World.get("blueBasePos").get("x"), (World.get("blueBasePos").get("y") + 30), 2.2)
		else:
			World["redBaseHp"] = L.lmin(maxHp, (World.get("redBaseHp") + (maxHp * 0.25)))
			PxFx.spawn("heal", World.get("redBasePos").get("x"), (World.get("redBasePos").get("y") + 30), 2.2)
	else:
		var tx = aimX
		var ty = aimY
		if (not L.t(tx)):
			var target = enemyCluster(team, 120)[0]
			if (not L.t(target)):
				var eb = World.get("redBasePos")
				if (team == "red"):
					eb = World.get("blueBasePos")
				var __a122 = eb.get("x")
				var __a123 = eb.get("y")
				tx = __a122
				ty = __a123
			else:
				var __a124 = target.get("x")
				var __a125 = target.get("y")
				tx = __a124
				ty = __a125
		if (id == "meteor"):
			hitEnemiesIn(team, tx, ty, 140, 260, null, null, "fire")
			PxFx.spawn("meteor", tx, (ty + 10), 2.3, null, 0.55)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 16)
			World["hitstop"] = 0.1
			World["flashT"] = 0.2
			SFX.play("boom", 0.1)
		elif (id == "freeze"):
			hitEnemiesIn(team, tx, ty, 160, 60, 4.0, 0.3, "ice")
			L.tinsert(World.get("areaEffects"), {"x": tx, "y": ty, "radius": 160, "color": {1: 0.59, 2: 0.87, 3: 0.95}, "timer": 1.2, "maxTimer": 1.2})
			PxFx.spawn("freeze", tx, (ty + 30), 1.5)
			PxFx.spawn("freeze", tx, (ty - 30), 1.2, 0.12)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 6)
		elif (id == "curse"):
			World["curses"] = (World.get("curses") if L.t(World.get("curses")) else {})
			L.tinsert(World.get("curses"), {"team": team, "x": tx, "y": ty, "r": 170, "t": 25, "tick": 0})
			PxFx.spawn("trap", tx, (ty + 20), 1.6)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 5)
		elif (id == "lightning"):
			var px = tx
			var py = (ty - 320)
			var stamp = L.random(1, 999999)
			for k in range(1, int(6) + 1):
				var best = null
				var bd = 999999
				var __it126 = World.get("units")
				for _u_2 in L.ipairs(__it126):
					var u_2 = __it126[_u_2]
					if (((u_2.get("team") != team) and (u_2.get("hp") > 0)) and (u_2.get("chainStamp") != stamp)):
						var dx = (u_2.get("x") - px)
						var dy = (u_2.get("y") - py)
						var d2 = ((dx * dx) + (dy * dy))
						if (d2 < bd):
							var __a127 = u_2
							var __a128 = d2
							best = __a127
							bd = __a128
				if (not L.t(best)):
					break
				best["chainStamp"] = stamp
				var d = L.lmax(10, (120 - (best.get("def") if L.t(best.get("def")) else 0)))
				best["hp"] = (best.get("hp") - d)
				onHit({"x": px, "y": py, "range": 200}, best, d, "unit")
				setElemFx(best, "shock")
				L.tinsert(World.get("attackLines"), {"x1": px, "y1": py, "x2": best.get("x"), "y2": (best.get("y") - 20), "color": {1: 1.0, 2: 0.94, 3: 0.61}, "timer": 0.32})
				if (k == 1):
					PxFx.spawn("lightning", best.get("x"), (best.get("y") + 6), 1.6, null, 0.7)
				else:
					PxFx.spawn("zap_hit", best.get("x"), (best.get("y") - 20), 0.9, ((k - 1) * 0.06))
				var __a129 = best.get("x")
				var __a130 = (best.get("y") - 20)
				px = __a129
				py = __a130
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 10)
			World["hitstop"] = 0.07
			World["flashT"] = 0.14
	if (team == "blue"):
		SFX.play("skill")
		vibrate("skill")
		UI.get("drawBanner")["text"] = ("[" + L.tostring(sd.get("name")) + "] 발동!")
		UI.get("drawBanner")["color"] = {1: 1.0, 2: 0.84, 3: 0.37}
		UI.get("drawBanner")["timer"] = 1.6
	return true

func isInsideRect(px = null, py = null, rx = null, ry = null, rw = null, rh = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= rx) and (px <= (rx + rw))) and (py >= ry)) and (py <= (ry + rh)))

func getSurrenderChoiceRects(_x1 = null, _x2 = null, _x3 = null):
	var boxW = 420
	var boxH = 250
	var bx = L.div((World.get("winW") - boxW), 2)
	var by = L.div((World.get("winH") - boxH), 2)
	var btnW = 165
	var btnH = 50
	var gap = 24
	var totalBtnW = ((btnW * 2) + gap)
	var startBtnX = (bx + L.div((boxW - totalBtnW), 2))
	var btnY = ((by + boxH) - 76)
	return [bx, by, boxW, boxH, startBtnX, btnY, btnW, btnH, ((startBtnX + btnW) + gap), btnY, btnW, btnH]

func openLobbyNav(nav = null, _x1 = null, _x2 = null, _x3 = null):
	if (nav == "army"):
		ArmyUI.openScreen("units", Account)
	elif (((nav == "shop") or (nav == "quest")) or (nav == "ranking")):
		MetaSys.open(nav, Account)

func handleTitleClick(x = null, y = null, button = null, _x1 = null, _x2 = null, _x3 = null):
	if (button != 1):
		return
	if L.t(StudioSplash.active()):
		StudioSplash.trySkip()
		return
	if L.t(LobbyUI.splashActive()):
		LobbyUI.trySkipSplash()
		return
	if L.t(UI.get("chestAnim")):
		return
	if L.t(UI.get("settingsModalOpen")):
		if L.t(isInsideRect(x, y, SETTINGS.get("prev").get("x"), SETTINGS.get("prev").get("y"), SETTINGS.get("prev").get("w"), SETTINGS.get("prev").get("h"))):
			Account["playerColor"] = TeamArt.nextColor((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"), (-1))
			refreshTeamColors()
			return
		var R = SETTINGS.get("charRow")
		if L.t(isInsideRect(x, y, R.get("x"), R.get("y"), R.get("w"), R.get("h"))):
			Account["playerColor"] = TeamArt.nextColor((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"), 1)
			refreshTeamColors()
			return
		if L.t(isInsideRect(x, y, 140, 474, 440, 56)):
			Account["loggedIn"] = (not L.t(Account.get("loggedIn")))
			Account["provider"] = ("구글/애플 연동 계정" if L.t(Account.get("loggedIn")) else "로그아웃 상태 (재로그인 필요)")
			return
		if L.t(isInsideRect(x, y, 140, 544, 440, 56)):
			Account["graphicsQuality"] = ("고대비 사각화" if (Account.get("graphicsQuality") == "사각화(블록)") else "사각화(블록)")
			return
		if L.t(isInsideRect(x, y, 140, 614, 440, 56)):
			Account["soundEnabled"] = (not L.t(Account.get("soundEnabled")))
			SFX.setEnabled(Account.get("soundEnabled"))
			return
		if L.t(isInsideRect(x, y, 220, 700, 280, 52)):
			UI["settingsModalOpen"] = false
			return
		return
	if L.t(LobbyUI.isOpen()):
		LobbyUI.profileClick(Account, x, y)
		return
	var act = LobbyHud.hit(x, y)
	if L.t(act):
		SFX.play("click")
		if (act == "profile"):
			ProfileView.open(LOV.timer_getTime())
		elif ((act == "gold") or (act == "gem")):
			MetaSys.open("shop", Account)
		elif (act == "menu"):
			LobbyUI.openProfile("settings")
		elif (act == "help"):
			Tut_restart()
		elif (act == "deck"):
			DeckView.open(LOV.timer_getTime())
		elif (act == "battle"):
			startMatching()
		elif (act == "chest"):
			if ((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0) > 0):
				UI["chestAnim"] = {"start": LOV.timer_getTime()}
			else:
				LobbyUI.toast((L.tostring((LobbyUI.CHEST_WINS - (Account.get("chestWins") if L.t(Account.get("chestWins")) else 0))) + "번 더 이기면 보물 상자를 받아요"))
		elif (act == "friends"):
			LobbyUI.toast("친구 기능은 곧 열려요")
		elif (act == "pass"):
			LobbyUI.toast("별빛 패스는 곧 열려요")
		if (act != "level"):
			return
	var nav = LobbyUI.navClick(x, y)
	if L.t(nav):
		Haptics.play("nav")
		openLobbyNav(nav)
		return
	var __m = VillageScene.mousepressed(x, (y - VILLAGE_DY), Account, LOV.timer_getTime())
	var hit = __m[0] if __m.size() > 0 else null
	var msg = __m[1] if __m.size() > 1 else null
	if L.t(hit):
		SFX.play("click")
		if L.t(msg):
			LobbyUI.toast(msg)
			SaveSystem.markDirty()

func toggleAutoBattle(_x1 = null, _x2 = null, _x3 = null):
	UI["autoBattle"] = (not L.t(UI.get("autoBattle")))
	hero["targetingMode"] = false
	hero["moveTarget"] = null
	UI.get("drawBanner")["text"] = ("아군 자동 전투 ON — 건설·강화·영웅 이동/스킬 자동 진행" if L.t(UI.get("autoBattle")) else "아군 자동 전투 OFF — 수동 조작 모드")
	UI.get("drawBanner")["color"] = ({1: 0.57, 2: 0.9, 3: 0.57} if L.t(UI.get("autoBattle")) else {1: 0.86, 2: 0.87, 3: 0.92})
	UI.get("drawBanner")["timer"] = 2.2

func showBanner(text = null, color = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	UI.get("drawBanner")["text"] = text
	UI.get("drawBanner")["color"] = (color if L.t(color) else {1: 1, 2: 1, 3: 1})
	UI.get("drawBanner")["timer"] = (sec if L.t(sec) else 2.2)

func love_mousepressed(x = null, y = null, button = null, _x1 = null, _x2 = null, _x3 = null):
	if ((button != 1) and (button != 2)):
		return
	if (World.get("gamePhase") == "title"):
		if L.t(Tut_mousepressed(L.div(x, L.div(LG.getWidth(), PortraitW)), L.div(y, L.div(LG.getHeight(), PortraitH)), PortraitW)):
			return
	else:
		var __m = Screen_toVirtual(x, y)
		var tvx = __m[0] if __m.size() > 0 else null
		var tvy = __m[1] if __m.size() > 1 else null
		if L.t(Tut_mousepressed(tvx, tvy, BattleW)):
			return
	if (World.get("gamePhase") == "title"):
		var sx = L.div(LG.getWidth(), PortraitW)
		var sy = L.div(LG.getHeight(), PortraitH)
		if L.t(UI.get("matching")):
			var vx = L.div(x, sx)
			var vy = L.div(y, sy)
			var mcb = UI.get("matchCancelBtn")
			if ((not L.t(UI.get("matching").get("found"))) and L.t(isInsideRect(vx, vy, mcb.get("x"), (mcb.get("y") + 50), mcb.get("w"), mcb.get("h")))):
				UI["matching"] = null
				SFX.play("click")
			return
		if L.t(ProfileView.isOpen()):
			if (button == 1):
				ProfileView.mousepressed(L.div(x, sx), L.div(y, sy))
			return
		if L.t(DeckView.isOpen()):
			if (button == 1):
				DeckView.mousepressed(L.div(x, sx), L.div(y, sy))
			return
		if L.t(MetaSys.reveal):
			if (button == 1):
				MetaSys.revealClick(Account)
			return
		if (((button == 1) and (L.t(MetaSys.isOpen()) or L.t(HeroInv.isOpen()))) and (L.div(y, sy) >= LobbyUI.NAV_HIT)):
			var nav = LobbyUI.navClick(L.div(x, sx), L.div(y, sy))
			var cur = (MetaSys.activeScreen if L.t(MetaSys.isOpen()) else "hero")
			if L.t(nav):
				Haptics.play("nav")
				MetaSys.close()
				HeroInv.closeScreen()
				if ((nav != cur) and (nav != "battle")):
					openLobbyNav(nav)
				SFX.play("click")
			return
		if L.t(MetaSys.isOpen()):
			MetaSys.mousepressed(L.div(x, sx), L.div(y, sy), button, Account, HeroInv)
		elif L.t(ArmyUI.isOpen()):
			if (button == 1):
				var nav_2 = ArmyUI.mousepressed(L.div(x, sx), L.div(y, sy), Account)
				if (L.t(nav_2) and (nav_2 != "battle")):
					openLobbyNav(nav_2)
		elif L.t(HeroInv.isOpen()):
			HeroInv.mousepressed(L.div(x, sx), L.div(y, sy), button, Account)
		else:
			handleTitleClick(L.div(x, sx), L.div(y, sy), button)
		if (button == 1):
			SFX.play("click")
		Account["nextItemUid"] = HeroInv.nextItemUid
		SaveSystem.markDirty()
		return
	var __m131 = Screen_toVirtual(x, y)
	x = (__m131[0] if __m131.size() > 0 else null)
	y = (__m131[1] if __m131.size() > 1 else null)
	if (World.get("gamePhase") == "gameover"):
		if ((button == 1) and (LobbyUI.resultClick(x, y) == "continue")):
			resetGame("title")
		return
	if (World.get("gamePhase") == "dying"):
		return
	if L.t(World.get("paused")):
		var r1 = UI.get("pauseResumeBtn")
		var r2 = UI.get("pauseQuitBtn")
		if L.t(isInsideRect(x, y, r1.get("x"), r1.get("y"), r1.get("w"), r1.get("h"))):
			World["paused"] = false
		elif L.t(isInsideRect(x, y, r2.get("x"), r2.get("y"), r2.get("w"), r2.get("h"))):
			World["paused"] = false
			openSurrenderConfirm()
		return
	if (button == 2):
		hero["moveTarget"] = null
		return
	if L.t(UI.get("surrenderConfirmOpen")):
		var __m_2 = getSurrenderChoiceRects()
		var _u = __m_2[0] if __m_2.size() > 0 else null
		var _u_2 = __m_2[1] if __m_2.size() > 1 else null
		var _u_3 = __m_2[2] if __m_2.size() > 2 else null
		var _u_4 = __m_2[3] if __m_2.size() > 3 else null
		var yesX = __m_2[4] if __m_2.size() > 4 else null
		var yesY = __m_2[5] if __m_2.size() > 5 else null
		var yesW = __m_2[6] if __m_2.size() > 6 else null
		var yesH = __m_2[7] if __m_2.size() > 7 else null
		var noX = __m_2[8] if __m_2.size() > 8 else null
		var noY = __m_2[9] if __m_2.size() > 9 else null
		var noW = __m_2[10] if __m_2.size() > 10 else null
		var noH = __m_2[11] if __m_2.size() > 11 else null
		if L.t(isInsideRect(x, y, yesX, yesY, yesW, yesH)):
			UI["surrenderConfirmOpen"] = false
			UI["pauseOpen"] = false
			World["paused"] = false
			beginMatchEnd("RED")
			return
		elif L.t(isInsideRect(x, y, noX, noY, noW, noH)):
			UI["surrenderConfirmOpen"] = false
			return
		return
	if (not L.t(anyModalOpen())):
		if L.t(isInsideRect(x, y, UI.get("autoBattleBtn").get("x"), UI.get("autoBattleBtn").get("y"), UI.get("autoBattleBtn").get("w"), UI.get("autoBattleBtn").get("h"))):
			toggleAutoBattle()
			return
		var pb = UI.get("pauseBtn")
		var eb = UI.get("emoteBtn")
		var tyT = (y + (World.get("topExtra") if L.t(World.get("topExtra")) else 0))
		if L.t(isInsideRect(x, tyT, pb.get("x"), pb.get("y"), pb.get("w"), pb.get("h"))):
			World["paused"] = true
			UI["emoteOpen"] = false
			return
		if L.t(isInsideRect(x, tyT, eb.get("x"), eb.get("y"), eb.get("w"), eb.get("h"))):
			UI["emoteOpen"] = (not L.t(UI.get("emoteOpen")))
			return
		if L.t(UI.get("emoteOpen")):
			for i in L.ipairs(EMOTES):
				var txt = EMOTES[i]
				var ex = ((eb.get("x") + eb.get("w")) - 104)
				var ey = (((eb.get("y") + eb.get("h")) + 8) + ((i - 1) * 50))
				if L.t(isInsideRect(x, (y + (World.get("topExtra") if L.t(World.get("topExtra")) else 0)), ex, ey, 104, 46)):
					World["myEmote"] = {"text": txt, "t": 2.5}
					UI["emoteOpen"] = false
					if (L.random() < 0.6):
						World["oppEmote"] = {"text": EMOTE_REPLY.get(L.k(L.random(1, L.length(EMOTE_REPLY)))), "t": ((2.5 + 0.8) + (L.random() * 1.5))}
					SFX.play("click")
					return
			UI["emoteOpen"] = false
		clashMousePressed(x, y)
		return
	if L.t(UI.get("elementSkillModalOpen")):
		var cards = getElementDetailCards(blueState, (blueState.get("mageElement") if L.t(blueState.get("mageElement")) else "fire"))
		for i_2 in L.ipairs(cards):
			var card = cards[i_2]
			var __m_3 = getCardRect(i_2)
			var cx = __m_3[0] if __m_3.size() > 0 else null
			var cy = __m_3[1] if __m_3.size() > 1 else null
			var cw = __m_3[2] if __m_3.size() > 2 else null
			var ch = __m_3[3] if __m_3.size() > 3 else null
			if L.t(isInsideRect(x, y, cx, cy, cw, ch)):
				var cost = getChoiceCost("upgrade_chosen_element_skill", "blue")
				if (World.get("blueGold") < cost):
					showBanner(("골드가 부족합니다! (필요 " + L.tostring(cost) + "G)"), {1: 1, 2: 0.45, 3: 0.45})
					return
				UI["elementSkillModalOpen"] = false
				if L.t(applyElementDetailSkill("blue", card.get("id"))):
					World["blueGold"] = (World.get("blueGold") - cost)
					UI["pendingChoices"] = null
					SFX.play("click")
				return
		var closeBtn = getChoiceModalButtons(false)[0]
		if L.t(isInsideRect(x, y, closeBtn.get("x"), closeBtn.get("y"), closeBtn.get("w"), closeBtn.get("h"))):
			UI["elementSkillModalOpen"] = false
		return
	if L.t(UI.get("elementModalOpen")):
		var elems = {1: "fire", 2: "ice", 3: "wind"}
		for i_3 in L.ipairs(elems):
			var el = elems[i_3]
			var __m_4 = getCardRect(i_3)
			var cx_2 = __m_4[0] if __m_4.size() > 0 else null
			var cy_2 = __m_4[1] if __m_4.size() > 1 else null
			var cw_2 = __m_4[2] if __m_4.size() > 2 else null
			var ch_2 = __m_4[3] if __m_4.size() > 3 else null
			if L.t(isInsideRect(x, y, cx_2, cy_2, cw_2, ch_2)):
				var cost_2 = getChoiceCost("select_mage_element", "blue")
				if (World.get("blueGold") < cost_2):
					showBanner(("골드가 부족합니다! (필요 " + L.tostring(cost_2) + "G)"), {1: 1, 2: 0.45, 3: 0.45})
					return
				UI["elementModalOpen"] = false
				if ((not L.t(blueState.get("mageElement"))) and L.t(applyMageElement("blue", el))):
					World["blueGold"] = (World.get("blueGold") - cost_2)
					UI["pendingChoices"] = null
					SFX.play("click")
				return
		var closeBtn_2 = getChoiceModalButtons(false)[0]
		if L.t(isInsideRect(x, y, closeBtn_2.get("x"), closeBtn_2.get("y"), closeBtn_2.get("w"), closeBtn_2.get("h"))):
			UI["elementModalOpen"] = false
		return
	if L.t(UI.get("choiceModalOpen")):
		var __it132 = UI.get("currentChoices")
		for i_4 in L.ipairs(__it132):
			var choice = __it132[i_4]
			var __m_5 = getCardRect(i_4)
			var cx_3 = __m_5[0] if __m_5.size() > 0 else null
			var cy_3 = __m_5[1] if __m_5.size() > 1 else null
			var cw_3 = __m_5[2] if __m_5.size() > 2 else null
			var ch_3 = __m_5[3] if __m_5.size() > 3 else null
			if L.t(isInsideRect(x, y, cx_3, cy_3, cw_3, ch_3)):
				var cost_3 = getChoiceCost(choice.get("id"), "blue")
				if (World.get("blueGold") < cost_3):
					showBanner(("골드가 부족합니다! (" + L.tostring(World.get("blueGold")) + "/" + L.tostring(cost_3) + "G) — 카드는 유지됩니다."), {1: 0.94, 2: 0.41, 3: 0.4})
					return
				UI["choiceModalOpen"] = false
				if ((choice.get("id") == "select_mage_element") or (choice.get("id") == "upgrade_chosen_element_skill")):
					applyChoice("blue", choice)
				elif L.t(tryBuyChoice("blue", choice)):
					UI["pendingChoices"] = null
					UI["currentChoices"] = {}
				else:
					var generated = generateThreeChoices("blue", World.get("blueGold"))
					UI["pendingChoices"] = (generated if (L.length(generated) > 0) else null)
					UI["currentChoices"] = generated
					UI["choiceModalOpen"] = (L.length(generated) > 0)
					showBanner("상황이 바뀌어 적용할 수 없는 카드라 새 카드로 교체했습니다.", {1: 1, 2: 0.7, 3: 0.45})
				return
		var __m_6 = getChoiceModalButtons(true)
		var closeBtn_3 = __m_6[0] if __m_6.size() > 0 else null
		var rerollBtn = __m_6[1] if __m_6.size() > 1 else null
		if L.t(isInsideRect(x, y, closeBtn_3.get("x"), closeBtn_3.get("y"), closeBtn_3.get("w"), closeBtn_3.get("h"))):
			UI["choiceModalOpen"] = false
			return
		if (L.t(rerollBtn) and L.t(isInsideRect(x, y, rerollBtn.get("x"), rerollBtn.get("y"), rerollBtn.get("w"), rerollBtn.get("h")))):
			if (World.get("blueGold") >= UI.get("REROLL_COST")):
				World["blueGold"] = (World.get("blueGold") - UI.get("REROLL_COST"))
				var generated_2 = generateThreeChoices("blue", World.get("blueGold"))
				if (L.length(generated_2) > 0):
					UI["currentChoices"] = generated_2
					UI["pendingChoices"] = generated_2
				SFX.play("click")
			else:
				showBanner(("다시 뽑기 골드가 부족합니다! (" + L.tostring(UI.get("REROLL_COST")) + "G)"), {1: 1, 2: 0.45, 3: 0.45})
		return
	if L.t(World.get("aimSkill")):
		if ((y < World.get("VIEW_TOP")) or (y > (BattleH - World.get("VIEW_BOTTOM")))):
			return
		if ((x < (World.get("viewOX") if L.t(World.get("viewOX")) else 0)) or (x > ((World.get("viewOX") if L.t(World.get("viewOX")) else 0) + ((World.get("mapH") if L.t(World.get("mapH")) else 720) * (World.get("viewScale") if L.t(World.get("viewScale")) else 1))))):
			return
		var __m_7 = World_toWorld(x, y)
		var wx = __m_7[0] if __m_7.size() > 0 else null
		var wy = __m_7[1] if __m_7.size() > 1 else null
		var worldX = L.lmax(30, L.lmin((World.get("mapW") - 30), wx))
		var worldY = L.lmax(30, L.lmin((World.get("mapH") - 30), wy))
		var sid = World.get("aimSkill")
		World["aimSkill"] = null
		castDeckSkill("blue", sid, worldX, worldY)
		return
	World["isDragging"] = true
	var __a133 = x
	var __a134 = y
	World["pressX"] = __a133
	World["pressY"] = __a134
	World["dragDist"] = 0

func love_mousereleased(x = null, y = null, button = null, _x1 = null, _x2 = null, _x3 = null):
	if (((button == 1) and L.t(UI.get("dialPress"))) and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))):
		var __m = Screen_toVirtual(x, y)
		var vx = __m[0] if __m.size() > 0 else null
		var vy = __m[1] if __m.size() > 1 else null
		clashMouseReleased(vx, vy)
	if (((World.get("gamePhase") == "title") and L.t(DeckView.isOpen())) and (button == 1)):
		var r = DeckView.mousereleased(L.div((x * PortraitW), LG.getWidth()), L.div((y * PortraitH), LG.getHeight()))
		if (r == "edit"):
			ArmyUI.openScreen("units", Account)
		if (r == "changed"):
			SaveSystem.save(Account)
		if L.t(r):
			SFX.play("click")
		return
	if (((World.get("gamePhase") == "title") and L.t(ProfileView.isOpen())) and (button == 1)):
		var r_2 = ProfileView.mousereleased(L.div((x * PortraitW), LG.getWidth()), L.div((y * PortraitH), LG.getHeight()))
		if ((r_2 == "pick") and L.t(ProfileView.pickedId)):
			Account["skinId"] = ProfileView.pickedId
			SaveSystem.save(Account)
			LobbyUI.toast("프로필 얼굴을 바꿨어요")
		if L.t(r_2):
			SFX.play("click")
		return
	if (((World.get("gamePhase") == "title") and L.t(ArmyUI.isOpen())) and (button == 1)):
		ArmyUI.mousereleased(L.div((x * PortraitW), LG.getWidth()), L.div((y * PortraitH), LG.getHeight()), Account)
		return
	if (button == 1):
		if ((L.t(World.get("isDragging")) and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))) and (not L.t(anyModalOpen()))):
			if (((World.get("dragDist") if L.t(World.get("dragDist")) else 0) < 14) and (not L.t(World.get("HERO_FIXED")))):
				var __m_2 = Screen_toVirtual(x, y)
				var vx_2 = __m_2[0] if __m_2.size() > 0 else null
				var vy_2 = __m_2[1] if __m_2.size() > 1 else null
				if (vy_2 > 70):
					var tx = L.lmax(40, L.lmin((World.get("mapW") - 40), (vx_2 + World.get("camX"))))
					var ty = L.lmax(120, L.lmin((World.get("mapH") - 95), vy_2))
					hero["moveTarget"] = {"x": tx, "y": ty}
					spawnPopup(tx, (ty - 10), "▼", {1: 0.6, 2: 0.95, 3: 1.0})
		World["isDragging"] = false
	elif (button == 2):
		pass

func love_wheelmoved(dx = null, dy = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") == "title") and L.t(ArmyUI.isOpen())):
		ArmyUI.wheel(dy)
	if ((World.get("gamePhase") == "title") and L.t(ProfileView.isOpen())):
		ProfileView.wheel(dy)

func love_mousemoved(x = null, y = null, dx = null, dy = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") == "title") and L.t(ProfileView.isOpen())):
		ProfileView.mousemoved(L.div((x * PortraitW), LG.getWidth()), L.div((y * PortraitH), LG.getHeight()))
		return
	var __m135 = Screen_toVirtual(x, y)
	x = (__m135[0] if __m135.size() > 0 else null)
	y = (__m135[1] if __m135.size() > 1 else null)
	var __a136 = L.div(dx, Screen.get("scale"))
	var __a137 = L.div(dy, Screen.get("scale"))
	dx = __a136
	dy = __a137
	if L.t(UI.get("dialPress")):
		clashMouseMoved(x, y)
	if (L.t(World.get("isDragging")) and (not L.t(anyModalOpen()))):
		World["dragDist"] = (((World.get("dragDist") if L.t(World.get("dragDist")) else 0) + abs(dx)) + abs(dy))

func clashCost(id = null, _x1 = null, _x2 = null, _x3 = null):
	return ArmyUI.costOf(id)

func clashSpot2(team = null, _x1 = null, _x2 = null, _x3 = null):
	var sp = (World.get("blueDefenseSpot2") if (team == "blue") else World.get("redDefenseSpot2"))
	if L.t(hasValidSpot(sp)):
		return sp
	var s1 = (World.get("blueDefenseSpot") if (team == "blue") else World.get("redDefenseSpot"))
	return {"x": s1.get("x"), "y": (World.get("mapH") - s1.get("y"))}

func clashCanPlace(team = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if ((((x < 30) or (x > (World.get("mapW") - 30))) or (y < 40)) or (y > (World.get("mapH") - 40))):
		return false
	var half = L.div(World.get("mapW"), 2)
	if ((team == "blue") and (x > (half - 50))):
		return false
	if ((team == "red") and (x < (half + 50))):
		return false
	return (not L.t(isBlockedByObstacle(x, y, 14)))

func clashHasTower(team = null, _x1 = null, _x2 = null, _x3 = null):
	var slots = World.get("redSlots")
	if (team == "blue"):
		slots = World.get("blueSlots")
	var __it138 = (slots if L.t(slots) else {})
	for _u in L.ipairs(__it138):
		var sl = __it138[_u]
		if ((sl.get("cardBld") == "tower") and (sl.get("hp") > 0)):
			return true
	return false

func clashCanPlaceCard(team = null, id = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(BattleDeck.isSkill(id)):
		return ((((x >= 20) and (x <= (World.get("mapW") - 20))) and (y >= 20)) and (y <= (World.get("mapH") - 20)))
	return clashCanPlace(team, x, y)

func clashBldLv(id = null, _x1 = null, _x2 = null, _x3 = null):
	var b = (Account.get("buildings").get(L.k(id)) if L.t(Account.get("buildings")) else Account.get("buildings"))
	return (b.get("level") if L.t(b) else 1)

func clashShiftCastles(_x1 = null, _x2 = null, _x3 = null):
	if L.t(World.get("castleBaked")):
		World["castleSide"] = 1
		return
	var mid = L.div(World.get("mapH"), 2)
	var side = 1
	if (L.random() < 0.5):
		side = (-1)
	var by = (mid + (side * CASTLE_SHIFT))
	var ry = (mid - (side * CASTLE_SHIFT))
	for k in range(0, int(5) + 1):
		var d = (CASTLE_SHIFT - (k * 25))
		by = (mid + (side * d))
		ry = (mid - (side * d))
		if ((not L.t(isBlockedByObstacle(World.get("blueBasePos").get("x"), by, 40))) and (not L.t(isBlockedByObstacle(World.get("redBasePos").get("x"), ry, 40)))):
			break
	World["blueBasePos"] = {"x": World.get("blueBasePos").get("x"), "y": by}
	World["redBasePos"] = {"x": World.get("redBasePos").get("x"), "y": ry}
	World["castleSide"] = side

func clashSetup(_x1 = null, _x2 = null, _x3 = null):
	clashShiftCastles()
	World["baseLv"] = {"blue": BuildingUp.level(Account, "castle"), "red": BuildingUp.level(Account, "castle")}
	World["gameTimer"] = ClashMode.MATCH_SEC
	var __a139 = 0
	var __a140 = 0
	World["blueGold"] = __a139
	World["redGold"] = __a140
	var __it141 = {1: "blue", 2: "red"}
	for _u in L.ipairs(__it141):
		var team = __it141[_u]
		var st = getTeamState(team)
		var slots = {}
		if (team == "blue"):
			World["blueSlots"] = slots
		else:
			World["redSlots"] = slots
		st["hasDefenseTower"] = false
	var bdeck = {}
	var used = {}
	for i in range(1, int(CardDeck.SIZE) + 1):
		var id = (Account.get("cardDeck").get(i) if L.t(Account.get("cardDeck")) else Account.get("cardDeck"))
		if (((L.type_(id) == "string") and (id != "")) and L.t(UnitCatalog.get_(id))):
			L.tinsert(bdeck, id)
			used[L.k(id)] = true
	var __it142 = CardDeck.DEFAULT
	for _u_2 in L.ipairs(__it142):
		var id_2 = __it142[_u_2]
		if (L.length(bdeck) >= CardDeck.SIZE):
			break
		if (not L.t(used.get(L.k(id_2)))):
			L.tinsert(bdeck, id_2)
			used[L.k(id_2)] = true
	var noTower = func(id_3 = null, _x1 = null, _x2 = null, _x3 = null):
		return (not ((L.t(World.get("castleBaked")) and L.t(BattleDeck.isBuilding(id_3))) and (BattleDeck.keyOf(id_3) == "tower")))
	var __it143 = BattleDeck.extraCards(Account)
	for _u_3 in L.ipairs(__it143):
		var id_3 = __it143[_u_3]
		if L.t(noTower.call(id_3)):
			L.tinsert(bdeck, id_3)
	ClashMode.start("blue", bdeck)
	Account["raceTurn"] = (L.mod((Account.get("raceTurn") if L.t(Account.get("raceTurn")) else 0), 2) + 1)
	World["redFaction"] = ("goblin" if (Account.get("raceTurn") == 1) else "skeleton")
	if (L.t(World.get("opponent")) and L.t(World.get("opponent").get("race"))):
		World["redFaction"] = World.get("opponent").get("race")
	if (L.t(World.get("mapInfo")) and L.t(World.get("mapInfo").get("enemyRace"))):
		World["redFaction"] = World.get("mapInfo").get("enemyRace")
	var pool = UnitCatalog.ofRace(World.get("redFaction"))
	for i_2 in L.irange(L.length(pool), 2, (-1)):
		var j = L.random(1, i_2)
		var __a144 = pool.get(L.k(j))
		var __a145 = pool.get(L.k(i_2))
		pool[L.k(i_2)] = __a144
		pool[L.k(j)] = __a145
	var rdeck = {}
	for i_3 in range(1, int(L.lmin(8, L.length(pool))) + 1):
		rdeck[i_3] = pool.get(i_3)
	var __it146 = BattleDeck.enemyExtras()
	for _u_4 in L.ipairs(__it146):
		var id_4 = __it146[_u_4]
		if L.t(noTower.call(id_4)):
			L.tinsert(rdeck, id_4)
	ClashMode.start("red", rdeck)["ai"] = true
	World["raceCounts"] = {"blue": RaceSyn.count(bdeck), "red": RaceSyn.count(rdeck)}
	UI["clashSel"] = null

func clashDeploy(team = null, handIdx = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var t = ClashMode.state(team)
	var id = (t.get("hand").get(L.k(handIdx)) if L.t(t) else t)
	if ((not L.t(id)) or (id == "")):
		return false
	var cost = clashCost(id)
	var landSpot = func(px = null, py = null, _x1 = null, _x2 = null, _x3 = null):
		if ((not L.t(World.get("lanePath"))) or (not L.t(World.get("laneProject")))):
			return [px, py]
		var base = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
		var fw = (1 if (team == "blue") else (-1))
		var startS = (0 if (team == "blue") else World.get("laneLen"))
		var inCastle = (distBetween(px, py, base.get("x"), base.get("y")) < 150)
		if ((not L.t(inCastle)) and (not L.t(isBlockedByObstacle(px, py, 16)))):
			return [px, py]
		if L.t(World_laneNearestPath):
			World.get("laneUsePath").call(World_laneNearestPath(px, py))
		startS = (0 if (team == "blue") else World.get("laneLen"))
		var sv = World.get("laneProject").call(px, py)
		if ((fw * (sv - startS)) < 150):
			sv = (startS + (fw * 150))
		var __m = World.get("lanePointAt").call(sv)
		var lx = __m[0] if __m.size() > 0 else null
		var ly = __m[1] if __m.size() > 1 else null
		var tx = __m[2] if __m.size() > 2 else null
		var ty = __m[3] if __m.size() > 3 else null
		var __it147 = {1: 0, 2: 30, 3: (-30), 4: 55, 5: (-55)}
		for _u in L.ipairs(__it147):
			var off = __it147[_u]
			var qx = (lx - (ty * off))
			var qy = (ly + (tx * off))
			if (not L.t(isBlockedByObstacle(qx, qy, 16))):
				return [qx, qy]
		return [lx, ly]
	if (((not L.t(BattleDeck.isSkill(id))) and (not L.t(BattleDeck.isBuilding(id)))) and L.t(World.get("lanePath"))):
		var half = L.div(World.get("mapW"), 2)
		if (((team == "blue") and (x < (half - 50))) or ((team == "red") and (x > (half + 50)))):
			var __m148 = landSpot.call(x, y)
			x = (__m148[0] if __m148.size() > 0 else null)
			y = (__m148[1] if __m148.size() > 1 else null)
	if L.t(BattleDeck.isSkill(id)):
		if (not L.t(ClashMode.canPlay(team, handIdx, cost))):
			return false
		var key = BattleDeck.keyOf(id)
		World["deckCd"] = (World.get("deckCd") if L.t(World.get("deckCd")) else {})
		World.get("deckCd")[L.k(key)] = 0
		var px = L.lmax(30, L.lmin((World.get("mapW") - 30), x))
		var py = L.lmax(30, L.lmin((World.get("mapH") - 30), y))
		if (not L.t(castDeckSkill(team, key, px, py))):
			return false
		World.get("deckCd")[L.k(key)] = 0
		ClashMode.play(team, handIdx, cost)
		return true
	if ((not L.t(ClashMode.canPlay(team, handIdx, cost))) or (not L.t(clashCanPlace(team, x, y)))):
		return false
	if L.t(BattleDeck.isBuilding(id)):
		if ((BattleDeck.keyOf(id) == "tower") and L.t(clashHasTower(team))):
			return false
		ClashMode.play(team, handIdx, cost)
		var key_2 = BattleDeck.keyOf(id)
		var bd = BattleDeck.BUILDINGS.get(L.k(key_2))
		var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
		var bhp = bd.get("hp")
		if (key_2 == "tower"):
			bhp = L.floor_(((bhp * BuildingUp.mult(BuildingUp.level(Account, "defense_tower"))) + 0.5))
		var sl = {"x": x, "y": y, "hp": bhp, "maxHp": bhp, "cardBld": key_2, "life": bd.get("life"), "lifeMax": bd.get("life"), "spawnTimer": 0, "spawnInterval": 1.0, "isProducing": false, "nextType": "Knight", "lv": clashBldLv("defense_tower")}
		if (key_2 == "tower"):
			sl["building"] = "defense_tower"
			sl["crownTower"] = true
		else:
			sl["building"] = "barracks"
			sl["clash"] = true
			sl["spawnT"] = 0.6
			var race = ("human" if (team == "blue") else (World.get("redFaction") if L.t(World.get("redFaction")) else "goblin"))
			sl["unitId"] = ("skel_sword" if (race == "skeleton") else ("gob_warrior" if (race == "goblin") else "Knight"))
		L.tinsert(slots, sl)
		spawnSpriteFx("explosion_small", x, y, 0.8, 0.4)
		if (team == "blue"):
			SFX.play("build")
			Haptics.play("deploy")
		return true
	ClashMode.play(team, handIdx, cost)
	var n = (ClashMode.COUNT.get(L.k(id)) if L.t(ClashMode.COUNT.get(L.k(id))) else 1)
	for k in range(1, int(n) + 1):
		var __m = landSpot.call((x + (((k - 1) * 10) * fwdY(team))), (y + ((k - L.div((n + 1), 2)) * 26)))
		var sx = __m[0] if __m.size() > 0 else null
		var sy = __m[1] if __m.size() > 1 else null
		spawnUnit(team, id, sx, sy, null, false)
		if L.t(World.get("castleBaked")):
			addSummonFx(sx, (sy + 14), 52, 1.3)
	if L.t(World.get("castleBaked")):
		spawnSpriteFx("explosion_small", x, (y - 6), 0.7, 0.35)
	spawnSpriteFx("heal", x, (y - 10), 0.8, 0.5)
	if (team == "blue"):
		SFX.play("spawn")
	return true

func clashAi(team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var t = ClashMode.state(team)
	if (not L.t(t)):
		return
	var half = L.div(World.get("mapW"), 2)
	var threat = null
	var __it149 = World.get("units")
	for _u in L.ipairs(__it149):
		var u = __it149[_u]
		if (((u.get("team") != team) and (u.get("hp") > 0)) and (((team == "red") and (u.get("x") > half)) or ((team == "blue") and (u.get("x") < half)))):
			if (((not L.t(threat)) or ((team == "red") and (u.get("x") > threat.get("x")))) or ((team == "blue") and (u.get("x") < threat.get("x")))):
				threat = u
	var i = ClashMode.aiPick(team, dt, clashCost, (threat != null))
	if (not L.t(i)):
		return
	var pid = t.get("hand").get(L.k(i))
	if L.t(BattleDeck.isSkill(pid)):
		var key = BattleDeck.keyOf(pid)
		if ((key == "heal") or (key == "warcry")):
			var mine = 0
			var __it150 = World.get("units")
			for _u_2 in L.ipairs(__it150):
				var u_2 = __it150[_u_2]
				if ((u_2.get("team") == team) and (u_2.get("hp") > 0)):
					mine = (mine + 1)
			if (mine >= 4):
				clashDeploy(team, i, L.div(World.get("mapW"), 2), L.div(World.get("mapH"), 2))
			return
		var __m = enemyCluster(team, 120)
		var tgt = __m[0] if __m.size() > 0 else null
		var cnt = __m[1] if __m.size() > 1 else null
		if (L.t(tgt) and ((cnt if L.t(cnt) else 0) >= 2)):
			clashDeploy(team, i, tgt.get("x"), tgt.get("y"))
		return
	if L.t(BattleDeck.isBuilding(pid)):
		var base = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
		var fw = (1 if (team == "blue") else (-1))
		var ahead = (200 if (BattleDeck.keyOf(pid) == "tower") else 300)
		for _u_3 in range(1, int(8) + 1):
			var bx = (base.get("x") + (fw * (ahead + L.random((-40), 40))))
			var by = (L.div(World.get("mapH"), 2) + L.random((-220), 220))
			if L.t(threat):
				by = (threat.get("y") + L.random((-60), 60))
			if L.t(clashDeploy(team, i, bx, by)):
				return
		return
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	for _u_4 in range(1, int(8) + 1):
		var x = null
		var y = null
		if L.t(threat):
			x = ((threat.get("x") + (fwdY(team) * (-70))) + L.random((-20), 20))
			y = (threat.get("y") + L.random((-30), 30))
		else:
			var sp = (slots.get(L.k(L.random(1, L.lmax(1, L.length(slots))))) if L.t(slots.get(L.k(L.random(1, L.lmax(1, L.length(slots)))))) else (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos")))
			x = (sp.get("x") + (fwdY(team) * L.random(20, 70)))
			y = (sp.get("y") + L.random((-40), 40))
			if ((L.t(World.get("lanePath")) and L.t(World.get("lanePointAt"))) and (L.length(slots) == 0)):
				var fw_2 = (1 if (team == "blue") else (-1))
				var startS = (0 if (team == "blue") else World.get("laneLen"))
				var __m151 = World.get("lanePointAt").call((startS + (fw_2 * L.random(160, 240))))
				x = (__m151[0] if __m151.size() > 0 else null)
				y = (__m151[1] if __m151.size() > 1 else null)
				y = (y + L.random((-30), 30))
		if (team == "blue"):
			x = L.lmin(x, (half - 60))
		else:
			x = L.lmax(x, (half + 60))
		if L.t(clashDeploy(team, i, x, y)):
			return

func clashBuildings(team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	for _u in L.ipairs(slots):
		var sl = slots[_u]
		if (L.t(sl.get("cardBld")) and (sl.get("hp") > 0)):
			if (sl.get("cardBld") == "barracks"):
				sl["life"] = (sl.get("life") - dt)
				if (sl.get("life") <= 0):
					sl["expired"] = true
					sl["hp"] = 0
			if (((sl.get("cardBld") == "barracks") and (sl.get("hp") > 0)) and L.t(World.get("spawnEnabled"))):
				sl["spawnT"] = (sl.get("spawnT") - dt)
				if (sl.get("spawnT") <= 0):
					sl["spawnT"] = BattleDeck.BUILDINGS.get("barracks").get("spawnEvery")
					spawnUnit(team, sl.get("unitId"), (sl.get("x") + (fwdY(team) * 44)), (sl.get("y") + L.random((-14), 14)), null, false)

func clashUpdate(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") != "prep") and (World.get("gamePhase") != "battle")):
		return
	ClashMode.tick(dt, World.get("gameTimer"))
	clashBuildings("blue", dt)
	clashBuildings("red", dt)
	clashDialUpdate(dt)
	clashAi("red", dt)
	if L.t(UI.get("autoBattle")):
		clashAi("blue", dt)

func clashResolveTime(_x1 = null, _x2 = null, _x3 = null):
	var alive = func(slots = null, _x1 = null, _x2 = null, _x3 = null):
		var n = 0
		for _u in L.ipairs(slots):
			var sl = slots[_u]
			if (L.t(sl.get("crownTower")) and (sl.get("hp") > 0)):
				n = (n + 1)
		return n
	var bR = L.div(World.get("blueBaseHp"), L.lmax(1, World.get("baseHpMax").get("blue")))
	var rR = L.div(World.get("redBaseHp"), L.lmax(1, World.get("baseHpMax").get("red")))
	beginMatchEnd(("BLUE" if (bR >= rR) else "RED"))

func dialGeom(_x1 = null, _x2 = null, _x3 = null):
	return {"px": DIAL_G.get("px"), "py": DIAL_G.get("py"), "r": DIAL_G.get("r")}

func dialCardW(_x1 = null, _x2 = null, _x3 = null):
	return [(CardFace.W * DIAL_CS), (CardFace.H * DIAL_CS)]

func dialCardData(id = null, i = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var bu = ArmyUI.UNIT_BY_ID.get(L.k(id))
	var spec = (HeroRoster.HEROES.get("human").get("units").get(L.k(id)) if L.t(HeroRoster.HEROES.get("human").get("units").get(L.k(id))) else {})
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var cost = clashCost(id)
	var cat = UnitCatalog.get_(id)
	var desc = (bu.get("desc") if L.t(bu) else "")
	var hp = (spec.get("hp") if L.t(spec.get("hp")) else 0)
	var atk = (spec.get("atk") if L.t(spec.get("atk")) else 0)
	if L.t(BattleDeck.isSpecial(id)):
		desc = BattleDeck.descOf(id)
		return {"name": BattleDeck.nameOf(id), "level": 1, "grade": 1, "cost": cost, "typeLine": BattleDeck.typeLine(id), "desc": desc, "race": "human", "atk": 0, "hp": 0, "noStats": true, "dim": (t.get("mana") < cost), "cd": ClashMode.cdFrac("blue", i), "oneUse": BattleDeck.isOneUse(id), "usedUp": ClashMode.isUsedUp("blue", i)}
	return {"name": ArmyUI.unitName(id), "level": (p.get("level") if L.t(p) else 1), "grade": CardGrade.of(Account, id), "cost": cost, "typeLine": ((("유닛 · " + L.tostring(cat.get("kind"))) if L.t(cat) else UNIT_TYPE_LINE.get(L.k(id))) if L.t((("유닛 · " + L.tostring(cat.get("kind"))) if L.t(cat) else UNIT_TYPE_LINE.get(L.k(id)))) else "유닛"), "desc": desc, "flavor": (cat.get("flavor") if L.t(cat) else cat), "race": (cat.get("race") if L.t(cat) else "human"), "atk": L.floor_(atk), "hp": L.floor_(hp), "dim": (t.get("mana") < cost), "cd": ClashMode.cdFrac("blue", i), "oneUse": BattleDeck.isOneUse(id), "usedUp": ClashMode.isUsedUp("blue", i)}

func cardArtImage(id = null, grade = null, _x1 = null, _x2 = null, _x3 = null):
	var key = (L.tostring(id) + "_" + L.tostring(grade))
	if (cardArtCache.get(L.k(key)) != null):
		return (cardArtCache.get(L.k(key)) if L.t(cardArtCache.get(L.k(key))) else null)
	var path = (TeamArt.cardArtPath(id, grade) if L.t(TeamArt.cardArtPath) else TeamArt.cardArtPath)
	var img = false
	if (L.t(path) and L.t(LOV.filesystem_getInfo(path))):
		img = LG.newImage(path)
	cardArtCache[L.k(key)] = img
	return (img if L.t(img) else null)

func dialCardArt(id = null, grade = null, x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	var img = cardArtImage(id, grade)
	LG.setColor(1, 1, 1)
	if L.t(img):
		LG.draw(img, x, y, 0, L.div(w, img.getWidth()), L.div(h, img.getHeight()))
		return
	var bu = ArmyUI.UNIT_BY_ID.get(L.k(id))
	var set = TeamArt.get_((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"))
	if (not L.t(set)):
		return
	if (L.t(bu) and (bu.get("kind") == "building")):
		var b = set.get("buildings").get(L.k(bu.get("bld")))
		if L.t(b):
			var k = L.div((h - 8), b.get("img").getHeight())
			LG.draw(b.get("img"), (x + L.div(w, 2)), ((y + h) - 4), 0, k, k, L.div(b.get("img").getWidth(), 2), b.get("img").getHeight())
		return
	var kind = TeamArt.unitKind(id)
	var u = set.get("units").get(L.k(kind))
	var anim = ((u.get("idle") if L.t(u.get("idle")) else u.get("run")) if L.t(u) else u)
	if L.t(anim):
		var sc = L.div((h * 0.9), L.lmax(1, (anim.get("size") * 0.55)))
		LG.draw(anim.get("img"), anim.get("quads").get(1), (x + L.div(w, 2)), ((y + h) + 6), 0, (sc * 0.55), (sc * 0.55), L.div(anim.get("size"), 2), anim.get("footY"))

func drawDialCard(id = null, i = null, t = null, cx = null, cy = null, ang = null, sc = null, sel = null, _x1 = null, _x2 = null, _x3 = null):
	var c = dialCardData(id, i, t)
	c["sel"] = sel
	LG.push()
	LG.translate(cx, cy)
	LG.rotate(ang)
	LG.scale(sc, sc)
	LG.translate(L.div((-CardFace.W), 2), L.div((-CardFace.H), 2))
	var __lf152 = func(x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
		dialCardArt(id, c.get("grade"), x, y, w, h)
	CardFace.draw_(c, __lf152)
	LG.pop()

func glassPanel(x = null, y = null, w = null, h = null, glow = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(glow):
		LG.setColor(0.75, 0.31, 1, (0.25 + (0.15 * sin((LOV.timer_getTime() * 3)))))
		LG.rectangle("fill", (x - 6), (y - 6), (w + 12), (h + 12), 22)
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", x, (y + 4), w, h, 18)
	LG.setColor(0.07, 0.055, 0.13, 0.82)
	LG.rectangle("fill", x, y, w, h, 18)
	LG.setColor(1, 1, 1, 0.06)
	LG.rectangle("fill", (x + 6), (y + 3), (w - 12), (L.div(h, 2) - 3), 14)
	if L.t(glow):
		LG.setColor(0.86, 0.59, 1, 0.75)
	else:
		LG.setColor(1, 1, 1, 0.2)
	LG.setLineWidth(1.5)
	LG.rectangle("line", x, y, w, h, 18)
	LG.setLineWidth(1)

func drawCrystal(cx = null, cy = null, s = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.93, 0.67, 1)
	LG.polygon("fill", cx, (cy - s), (cx - (s * 0.62)), (cy - (s * 0.15)), cx, (cy - (s * 0.05)))
	LG.setColor(0.77, 0.42, 0.96)
	LG.polygon("fill", cx, (cy - s), cx, (cy - (s * 0.05)), (cx + (s * 0.62)), (cy - (s * 0.15)))
	LG.setColor(0.59, 0.24, 0.84)
	LG.polygon("fill", (cx - (s * 0.62)), (cy - (s * 0.15)), cx, (cy + s), cx, (cy - (s * 0.05)))
	LG.setColor(0.44, 0.16, 0.69)
	LG.polygon("fill", cx, (cy - (s * 0.05)), cx, (cy + s), (cx + (s * 0.62)), (cy - (s * 0.15)))

func drawManaPanel(t = null, _x1 = null, _x2 = null, _x3 = null):
	var b = MANA_PANEL
	var m = L.floor_(t.get("mana"))
	var maxed = (m >= ClashMode.MANA_MAX)
	glassPanel(b.get("x"), b.get("y"), b.get("w"), b.get("h"), maxed)
	drawCrystal((b.get("x") + 28), (b.get("y") + 24), 17)
	var fh = LG.getFont().getHeight()
	LG.setColor(1, 1, 1)
	LG.printf(L.tostring(m), (b.get("x") + 50), ((b.get("y") + 22) - L.div((fh * 1.3), 2)), L.div(40, 1.3), "left", 0, 1.3, 1.3)
	LG.setColor(0.75, 0.69, 0.84)
	LG.printf(("/" + L.tostring(ClashMode.MANA_MAX)), (((b.get("x") + 50) + (14 * L.length(L.tostring(m)))) + 4), ((b.get("y") + 26) - L.div((fh * 0.7), 2)), L.div(40, 0.7), "left", 0, 0.7, 0.7)
	if L.t(maxed):
		LG.setColor(0.96, 0.78, 1)
		LG.printf("MAX", ((b.get("x") + b.get("w")) - 70), ((b.get("y") + 22) - L.div((fh * 0.8), 2)), L.div(60, 0.8), "right", 0, 0.8, 0.8)
	elif L.t(ClashMode.isDouble(World.get("gameTimer"))):
		LG.setColor(1, 0.6, 1)
		LG.printf("x2", ((b.get("x") + b.get("w")) - 70), ((b.get("y") + 22) - L.div((fh * 0.8), 2)), L.div(60, 0.8), "right", 0, 0.8, 0.8)
	var sx = (b.get("x") + 12)
	var sw = L.div((b.get("w") - 24), ClashMode.MANA_MAX)
	var sy = ((b.get("y") + b.get("h")) - 13)
	for k in range(1, int(ClashMode.MANA_MAX) + 1):
		var f = L.lmax(0, L.lmin(1, (t.get("mana") - (k - 1))))
		LG.setColor(0.27, 0.24, 0.37)
		LG.rectangle("fill", ((sx + ((k - 1) * sw)) + 1.5), sy, (sw - 3), 6, 3)
		if (f > 0):
			if L.t(maxed):
				LG.setColor(0.91, 0.59, 1)
			else:
				LG.setColor(0.84, 0.43, 1)
			LG.rectangle("fill", ((sx + ((k - 1) * sw)) + 1.5), sy, ((sw - 3) * f), 6, 3)

func drawAutoPanel(_x1 = null, _x2 = null, _x3 = null):
	var ab = UI.get("autoBattleBtn")
	glassPanel(ab.get("x"), ab.get("y"), ab.get("w"), ab.get("h"), false)
	var fh = LG.getFont().getHeight()
	LG.setColor(0.75, 0.69, 0.84)
	LG.printf("AUTO", (ab.get("x") + 10), (ab.get("y") + 6), L.div(60, 0.6), "left", 0, 0.6, 0.6)
	var on = UI.get("autoBattle")
	if L.t(on):
		LG.setColor(0.38, 0.78, 0.43)
	else:
		LG.setColor(0.33, 0.31, 0.42)
	LG.rectangle("fill", (ab.get("x") + 10), (ab.get("y") + 28), 44, 20, 10)
	LG.setColor(1, 1, 1)
	LG.circle("fill", ((ab.get("x") + 44) if L.t(on) else (ab.get("x") + 20)), (ab.get("y") + 38), 8)
	LG.printf(("ON" if L.t(on) else "OFF"), (ab.get("x") + 58), ((ab.get("y") + 38) - L.div((fh * 0.75), 2)), L.div(50, 0.75), "left", 0, 0.75, 0.75)

func clashDrawHand(W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	var t = ClashMode.state("blue")
	if (not L.t(t)):
		return
	if (not L.t(UI.get("dial"))):
		UI["dial"] = DeckDial.new(L.length(t.get("hand")))
	elif (UI.get("dial").get("n") != L.length(t.get("hand"))):
		var keep = UI.get("dial").get("pos")
		UI["dial"] = DeckDial.new(L.length(t.get("hand")))
		if (L.length(t.get("hand")) > 0):
			UI.get("dial")["pos"] = L.mod(L.floor_((keep + 0.5)), L.length(t.get("hand")))
	var top = (H - World.get("VIEW_BOTTOM"))
	if L.t(World.get("bgPortrait")):
		var gTop = (top - 60)
		var steps = 16
		var gh = L.div((H - gTop), steps)
		for k in range(0, int((steps - 1)) + 1):
			LG.setColor(0.04, 0.03, 0.08, (0.42 * pow(L.div((k + 1), steps), 1.4)))
			LG.rectangle("fill", 0, (gTop + (k * gh)), W, (gh + 1))
	else:
		LG.setColor(0.1, 0.08, 0.13, 1)
		LG.rectangle("fill", 0, top, W, World.get("VIEW_BOTTOM"))
	if L.t(UI.get("dialDrag")):
		var __m = World_toScreen((L.div(World.get("mapW"), 2) - 50), 0)
		var _u = __m[0] if __m.size() > 0 else null
		var sy = __m[1] if __m.size() > 1 else null
		LG.setColor(0.9, 0.15, 0.15, 0.18)
		LG.rectangle("fill", 0, World.get("VIEW_TOP"), W, (sy - World.get("VIEW_TOP")))
		LG.setColor(1, 1, 1, 0.5)
		LG.setLineWidth(3)
		LG.line(0, sy, W, sy)
		LG.setLineWidth(1)
	var __m_2 = dialCardW()
	var cw = __m_2[0] if __m_2.size() > 0 else null
	var ch = __m_2[1] if __m_2.size() > 1 else null
	var list = DeckDial.layout(UI.get("dial"), dialGeom())
	var centerI = DeckDial.center(UI.get("dial"))
	for _u_2 in L.ipairs(list):
		var c = list[_u_2]
		var id = t.get("hand").get(L.k(c.get("i")))
		if ((L.t(id) and (id != "")) and (not (L.t(UI.get("dialDrag")) and (UI.get("dialDrag").get("i") == c.get("i"))))):
			var sc = (DIAL_CS * (0.94 + (0.06 * c.get("front"))))
			if (c.get("i") == centerI):
				sc = (sc * 1.04)
			drawDialCard(id, c.get("i"), t, c.get("x"), c.get("y"), c.get("ang"), sc, ((c.get("i") == centerI) and (abs(c.get("k")) < 0.25)))
			if (abs(c.get("k")) > 0.3):
				LG.push()
				LG.translate(c.get("x"), c.get("y"))
				LG.rotate(c.get("ang"))
				LG.setColor(0.04, 0.02, 0.08, L.lmin(0.35, (abs(c.get("k")) * 0.09)))
				LG.rectangle("fill", L.div(L.div(((-cw) * sc), DIAL_CS), 2), L.div(L.div(((-ch) * sc), DIAL_CS), 2), L.div((cw * sc), DIAL_CS), L.div((ch * sc), DIAL_CS), 10)
				LG.pop()
	drawManaPanel(t)
	drawAutoPanel()
	var dr = UI.get("dialDrag")
	if L.t(dr):
		var id_2 = t.get("hand").get(L.k(dr.get("i")))
		var overMap = (dr.get("y") < (H - World.get("VIEW_BOTTOM")))
		if L.t(overMap):
			var __m_3 = World_toWorld(dr.get("x"), dr.get("y"))
			var wx = __m_3[0] if __m_3.size() > 0 else null
			var wy = __m_3[1] if __m_3.size() > 1 else null
			var ok = ((t.get("mana") >= clashCost(id_2)) if L.t(clashCanPlaceCard("blue", id_2, wx, wy)) else clashCanPlaceCard("blue", id_2, wx, wy))
			if L.t(ok):
				LG.setColor(0.5, 1, 0.6, 0.35)
			else:
				LG.setColor(1, 0.3, 0.3, 0.35)
			LG.ellipse("fill", dr.get("x"), dr.get("y"), 46, 20)
			if L.t(ok):
				LG.setColor(0.6, 1, 0.7, 0.9)
			else:
				LG.setColor(1, 0.45, 0.45, 0.9)
			LG.setLineWidth(2)
			LG.ellipse("line", dr.get("x"), dr.get("y"), 46, 20)
			LG.setLineWidth(1)
			drawDialCard(id_2, dr.get("i"), t, dr.get("x"), (dr.get("y") - 110), 0, (DIAL_CS * 0.42), false)
		else:
			drawDialCard(id_2, dr.get("i"), t, dr.get("x"), (dr.get("y") - 40), 0, (DIAL_CS * 0.9), true)

func clashMousePressed(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var t = ClashMode.state("blue")
	if ((not L.t(t)) or (not L.t(UI.get("dial")))):
		return
	var __m = dialCardW()
	var cw = __m[0] if __m.size() > 0 else null
	var ch = __m[1] if __m.size() > 1 else null
	var list = DeckDial.layout(UI.get("dial"), dialGeom())
	var hi = DeckDial.hit(list, x, y, cw, ch)
	if (L.t(hi) or (y >= (BattleH - World.get("VIEW_BOTTOM")))):
		UI["dialPress"] = {"x": x, "y": y, "i": hi, "t": LOV.timer_getTime(), "lastT": LOV.timer_getTime(), "mode": null}
		DeckDial.press(UI.get("dial"), x)
		return
	if ((y > World.get("VIEW_TOP")) and (y < (BattleH - World.get("VIEW_BOTTOM")))):
		var i = DeckDial.center(UI.get("dial"))
		var id = (t.get("hand").get(L.k(i)) if L.t(i) else i)
		if ((not L.t(id)) or (id == "")):
			return
		var __m_2 = World_toWorld(x, y)
		var wx = __m_2[0] if __m_2.size() > 0 else null
		var wy = __m_2[1] if __m_2.size() > 1 else null
		if ((id == "bd_tower") and (L.t(ClashMode.isUsedUp("blue", i)) or L.t(clashHasTower("blue")))):
			showBanner("방어탑 카드는 한 판에 한 번만 쓸 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.2)
		elif (ClashMode.cdFrac("blue", i) > 0):
			showBanner("이 카드는 잠시 뒤에 다시 낼 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.0)
		elif (t.get("mana") < clashCost(id)):
			showBanner(("마나가 부족해요 (" + L.tostring(clashCost(id)) + " 필요)"), {1: 1, 2: 0.6, 3: 1}, 1.0)
		elif (not L.t(clashCanPlaceCard("blue", id, wx, wy))):
			showBanner("우리 진영(강 아래)의 빈 땅에만 놓을 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.2)
		elif L.t(clashDeploy("blue", i, wx, wy)):
			vibrate("deploy")

func clashMouseMoved(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var pr = UI.get("dialPress")
	if ((not L.t(pr)) or (not L.t(UI.get("dial")))):
		return
	var now = LOV.timer_getTime()
	var dx = (x - pr.get("x"))
	var dy = (y - pr.get("y"))
	if (not L.t(pr.get("mode"))):
		var dist = sqrt(((dx * dx) + (dy * dy)))
		if (dist < 14):
			pr["lastT"] = now
			return
		if (L.t(pr.get("i")) and ((-dy) > (abs(dx) * 0.75))):
			pr["mode"] = "pull"
			var t = ClashMode.state("blue")
			UI["dialDrag"] = {"i": pr.get("i"), "x": x, "y": y}
			DeckDial.release(UI.get("dial"))
			UI.get("dial")["vel"] = 0
			vibrate("dialRelease")
		else:
			pr["mode"] = "spin"
	if (pr.get("mode") == "spin"):
		DeckDial.move_(UI.get("dial"), x, (now - pr.get("lastT")))
	elif ((pr.get("mode") == "pull") and L.t(UI.get("dialDrag"))):
		var __a153 = x
		var __a154 = y
		UI.get("dialDrag")["x"] = __a153
		UI.get("dialDrag")["y"] = __a154
	pr["lastT"] = now

func clashMouseReleased(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var pr = UI.get("dialPress")
	UI["dialPress"] = null
	if ((not L.t(pr)) or (not L.t(UI.get("dial")))):
		return
	var t = ClashMode.state("blue")
	if ((pr.get("mode") == "pull") and L.t(UI.get("dialDrag"))):
		var i = UI.get("dialDrag").get("i")
		UI["dialDrag"] = null
		if ((y < (BattleH - World.get("VIEW_BOTTOM"))) and (y > World.get("VIEW_TOP"))):
			var id = t.get("hand").get(L.k(i))
			var __m = World_toWorld(x, y)
			var wx = __m[0] if __m.size() > 0 else null
			var wy = __m[1] if __m.size() > 1 else null
			if ((id == "bd_tower") and (L.t(ClashMode.isUsedUp("blue", i)) or L.t(clashHasTower("blue")))):
				showBanner("방어탑 카드는 한 판에 한 번만 쓸 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.2)
			elif (ClashMode.cdFrac("blue", i) > 0):
				showBanner("이 카드는 잠시 뒤에 다시 낼 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.0)
			elif (t.get("mana") < clashCost(id)):
				showBanner(("마나가 부족해요 (" + L.tostring(clashCost(id)) + " 필요)"), {1: 1, 2: 0.6, 3: 1}, 1.0)
			elif (not L.t(clashCanPlaceCard("blue", id, wx, wy))):
				showBanner("우리 진영(강 아래)의 빈 땅에만 놓을 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.2)
			elif L.t(clashDeploy("blue", i, wx, wy)):
				vibrate("deploy")
		return
	DeckDial.release(UI.get("dial"))
	if ((not L.t(pr.get("mode"))) and L.t(pr.get("i"))):
		DeckDial.focus(UI.get("dial"), pr.get("i"))
		SFX.play("click")

func clashDialUpdate(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(UI.get("dial"))):
		return
	var ticks = DeckDial.update_(UI.get("dial"), dt)
	if (ticks > 0):
		vibrate("dialTick")
		SFX.play("click", null, 0.35)

func useKingCharge(team = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var king = findKing(team)
	if ((not L.t(king)) or (st.get("kingChargeTimer") > 0)):
		return false
	st["kingChargeTimer"] = 18
	var n = 0
	var __it155 = World.get("units")
	for _u in L.ipairs(__it155):
		var a = __it155[_u]
		if (((a.get("team") == team) and (a.get("hp") > 0)) and (distBetween(a.get("x"), a.get("y"), king.get("x"), king.get("y")) <= 220)):
			a["frenzyTimer"] = L.lmax((a.get("frenzyTimer") if L.t(a.get("frenzyTimer")) else 0), 6.0)
			n = (n + 1)
	L.tinsert(World.get("areaEffects"), {"x": king.get("x"), "y": king.get("y"), "radius": 220, "color": {1: 0.98, 2: 0.8, 3: 0.31}, "timer": 0.6, "maxTimer": 0.6})
	spawnSpriteFx("heal", king.get("x"), (king.get("y") - 20), 0.9, 0.8)
	spawnPopup(king.get("x"), (king.get("y") - 50), ("영웅의 돌격! (" + L.tostring(n) + "명 광폭화)"), {1: 1, 2: 0.85, 3: 0.3})
	if (team == "blue"):
		SFX.play("skill")
		vibrate("bigSkill")
	return true

func autoKingCharge(team = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	if (st.get("kingChargeTimer") > 0):
		return
	var king = findKing(team)
	if (not L.t(king)):
		return
	var __it156 = World.get("units")
	for _u in L.ipairs(__it156):
		var o = __it156[_u]
		if (((o.get("team") != team) and (o.get("hp") > 0)) and (distBetween(o.get("x"), o.get("y"), king.get("x"), king.get("y")) <= 200)):
			useKingCharge(team)
			return

func heroShout(king = null, team = null, heroId = null, facing = null, _x1 = null, _x2 = null, _x3 = null):
	var hDef = HeroRoster.getHero(heroId)
	king["facing"] = facing
	king["shoutText"] = (hDef.get("skillShout") if L.t(hDef.get("skillShout")) else (L.tostring(hDef.get("skillName")) + "!"))
	king["shoutT"] = 1.6
	king["castAnimT"] = 0.9
	king["castAnimDur"] = 0.9
	World["heroShouts"] = (World.get("heroShouts") if L.t(World.get("heroShouts")) else {})
	for i in L.irange(L.length(World.get("heroShouts")), 1, (-1)):
		if (World.get("heroShouts").get(L.k(i)).get("team") == team):
			L.tremove(World.get("heroShouts"), i)
	L.tinsert(World.get("heroShouts"), {"team": team, "heroId": heroId, "text": (L.tostring((hDef.get("name") if L.t(hDef.get("name")) else "")) + ": " + L.tostring((hDef.get("skillName") if L.t(hDef.get("skillName")) else "")) + "!"), "t": 1.8, "dur": 1.8})
	SFX.play("hero_cast", null, (1.0 if (team == "blue") else 0.75))

func updateKingAutoSkill(team = null, _x1 = null, _x2 = null, _x3 = null):
	var cmd = redHero
	if (team == "blue"):
		cmd = hero
	if (cmd.get("skillTimer") > 0):
		return
	var king = findKing(team)
	if (not L.t(king)):
		return
	var heroId = ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if (team == "blue") else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))
	var sType = (HeroRoster.getHero(heroId).get("skillType") if L.t(HeroRoster.getHero(heroId).get("skillType")) else "smite")
	var R = cmd.get("aoeRadius")
	if ((sType == "bless") or (sType == "starfall")):
		R = (R + 20)
	var R2 = (R * R)
	var bestX = null
	var bestY = null
	var bestScore = 0
	var cands = {}
	var __it157 = World.get("units")
	for _u in L.ipairs(__it157):
		var c = __it157[_u]
		if ((c.get("hp") > 0) and (distBetween(king.get("x"), king.get("y"), c.get("x"), c.get("y")) <= HERO_CAST_RANGE)):
			if ((c.get("team") != team) or ((sType == "bless") and (c.get("hp") < (c.get("maxHp") * 0.8)))):
				L.tinsert(cands, c)
	for _u_2 in L.ipairs(cands):
		var c_2 = cands[_u_2]
		var score = 0
		var __it158 = World.get("units")
		for _u_3 in L.ipairs(__it158):
			var o = __it158[_u_3]
			if (o.get("hp") > 0):
				var dx = (o.get("x") - c_2.get("x"))
				var dy = (o.get("y") - c_2.get("y"))
				var d2 = ((dx * dx) + (dy * dy))
				if (o.get("team") != team):
					if (d2 <= R2):
						score = (score + 1)
				elif (((sType == "bless") and (o.get("hp") < (o.get("maxHp") * 0.8))) and (d2 <= ((R + 40) * (R + 40)))):
					score = (score + 1)
		if (score > bestScore):
			bestScore = score
			var __a159 = c_2.get("x")
			var __a160 = c_2.get("y")
			bestX = __a159
			bestY = __a160
	if ((not L.t(bestX)) or (bestScore < HERO_CAST_MIN_SCORE)):
		return
	if ((team == "red") and (L.random(1, 100) > L.lmin(90, (35 + (getEnemyTier() * 7))))):
		var alt = cands.get(L.k(L.random(1, L.length(cands))))
		if (alt.get("team") != team):
			var __a161 = alt.get("x")
			var __a162 = alt.get("y")
			bestX = __a161
			bestY = __a162
	var caster = {"x": king.get("x"), "y": king.get("y"), "facing": (king.get("facing") if L.t(king.get("facing")) else 1), "aoePower": cmd.get("aoePower"), "aoeRadius": cmd.get("aoeRadius"), "skillCd": cmd.get("skillCd"), "skillTimer": 0, "castTimer": 0}
	triggerAreaMagicAt(caster, team, bestX, bestY)
	cmd["skillTimer"] = caster.get("skillTimer")
	heroShout(king, team, heroId, caster.get("facing"))

func updateRedHeroAutoMagic(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (redHero.get("skillTimer") > 0):
		redHero["skillTimer"] = L.lmax(0, (redHero.get("skillTimer") - dt))
	updateKingAutoSkill("red")

func updateBlueAutoBattle(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(UI.get("autoBattle"))) or L.t(anyModalOpen())):
		return
	if ((World.get("gamePhase") != "prep") and (World.get("gamePhase") != "battle")):
		return
	if (L.t(World.get("spawnEnabled")) and (World.get("blueGold") >= 80)):
		World["blueAiTimer"] = (World.get("blueAiTimer") - dt)
		if (World.get("blueAiTimer") <= 0):
			World["blueAiTimer"] = 1.6
			var blueBld = countBuildings("blue")
			var wantSave = false
			if (L.t(wantSave) and (L.random(1, 100) <= 25)):
				return
			var list = (UI.get("pendingChoices") if L.t(UI.get("pendingChoices")) else generateThreeChoices("blue", World.get("blueGold")))
			if (L.length(list) > 0):
				var picked = list.get(1)
				for _u in L.ipairs(list):
					var c = list[_u]
					if L.t(c.get("recommended")):
						picked = c
						break
				var __lf163 = func(cards = null, _x1 = null, _x2 = null, _x3 = null):
					return cards.get(1)
				if L.t(tryBuyChoice("blue", picked, __lf163)):
					UI["pendingChoices"] = null
				elif (World.get("blueGold") >= getChoiceCost(picked.get("id"), "blue")):
					UI["pendingChoices"] = null

func assignLane(u = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(u.get("isAir")):
		u["lane"] = 0
		u["laneY"] = u.get("y")
		return
	var cnt = {1: 0, 2: 0, 3: 0}
	var __it164 = World.get("units")
	for _u in L.ipairs(__it164):
		var a = __it164[_u]
		if ((((a != u) and (a.get("team") == u.get("team"))) and (a.get("hp") > 0)) and (a.get("lane") > 0)):
			cnt[L.k(a.get("lane"))] = (cnt.get(L.k(a.get("lane"))) + 1)
	if L.t(AI_FLANKER.get(L.k(u.get("type")))):
		cnt[2] = (cnt.get(2) + 3)
	var best = 2
	var bc = cnt.get(2)
	for li in range(1, int(3) + 1):
		if (cnt.get(li) < bc):
			best = li
			bc = cnt.get(li)
	u["lane"] = best
	u["laneY"] = (AI_LANE_Y.get(L.k(best)) + L.random((-24), 24))

func lanePointAt(sv = null, _x1 = null, _x2 = null, _x3 = null):
	var P = World.get("lanePath")
	sv = L.lmax(0, L.lmin(World.get("laneLen"), sv))
	for i in range(2, int(L.length(P)) + 1):
		if ((sv <= P.get(i).get("s")) or (i == L.length(P))):
			var a = P.get((i - 1))
			var b = P.get(i)
			var L_ = L.lmax(0.01, (b.get("s") - a.get("s")))
			var t = L.lmax(0, L.lmin(1, L.div((sv - a.get("s")), L_)))
			var br = World.get("laneBridge")
			return [(a.get("x") + ((b.get("x") - a.get("x")) * t)), (a.get("y") + ((b.get("y") - a.get("y")) * t)), L.div((b.get("x") - a.get("x")), L_), L.div((b.get("y") - a.get("y")), L_), ((i <= br.get(2)) if (L.t(br) and ((i - 1) >= br.get(1))) else (((i - 1) >= br.get(1)) if L.t(br) else br))]

func laneProject(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var P = World.get("lanePath")
	var bestD = INF
	var bestS = 0
	for i in range(2, int(L.length(P)) + 1):
		var a = P.get((i - 1))
		var b = P.get(i)
		var vx = (b.get("x") - a.get("x"))
		var vy = (b.get("y") - a.get("y"))
		var L2 = L.lmax(0.01, ((vx * vx) + (vy * vy)))
		var t = L.lmax(0, L.lmin(1, L.div((((x - a.get("x")) * vx) + ((y - a.get("y")) * vy)), L2)))
		var px = (a.get("x") + (vx * t))
		var py = (a.get("y") + (vy * t))
		var d = (pow((x - px), 2) + pow((y - py), 2))
		if (d < bestD):
			bestD = d
			bestS = (a.get("s") + ((b.get("s") - a.get("s")) * t))
	return bestS

func laneBridgeRange(_x1 = null, _x2 = null, _x3 = null):
	var br = World.get("laneBridge")
	var P = World.get("lanePath")
	if (((not L.t(br)) or (not L.t(P.get(L.k(br.get(1)))))) or (not L.t(P.get(L.k(br.get(2)))))):
		return [null, null]
	return [P.get(L.k(br.get(1))).get("s"), P.get(L.k(br.get(2))).get("s")]

func laneFrontRefresh(_x1 = null, _x2 = null, _x3 = null):
	var now = (L.tostring(L.tostring(LOV.timer_getTime())) + ":" + L.tostring(L.tostring((World.get("lanePathIdx") if L.t(World.get("lanePathIdx")) else 1))))
	if (laneFront.get("t") == now):
		return
	laneFront["t"] = now
	laneFront["blue"] = null
	laneFront["red"] = null
	var __a165 = 0
	var __a166 = 0
	laneFront.get("onBr")["blue"] = __a165
	laneFront.get("onBr")["red"] = __a166
	var __m = laneBridgeRange()
	var b0 = __m[0] if __m.size() > 0 else null
	var b1 = __m[1] if __m.size() > 1 else null
	var __it167 = World.get("units")
	for _u in L.ipairs(__it167):
		var a = __it167[_u]
		if ((((a.get("hp") > 0) and (not L.t(a.get("isAir")))) and L.t(a.get("laneS"))) and ((a.get("pathIdx") if L.t(a.get("pathIdx")) else 1) == (World.get("lanePathIdx") if L.t(World.get("lanePathIdx")) else 1))):
			if ((a.get("range") if L.t(a.get("range")) else 0) < 90):
				if (a.get("team") == "blue"):
					laneFront["blue"] = L.lmax((laneFront.get("blue") if L.t(laneFront.get("blue")) else (-1000000000.0)), a.get("laneS"))
				else:
					laneFront["red"] = L.lmin((laneFront.get("red") if L.t(laneFront.get("red")) else 1000000000.0), a.get("laneS"))
			if ((L.t(b0) and (a.get("laneS") > (b0 + 8))) and (a.get("laneS") < (b1 - 8))):
				laneFront.get("onBr")[L.k(a.get("team"))] = (laneFront.get("onBr").get(L.k(a.get("team"))) + 1)

func laneFrontOf(team = null, _x1 = null, _x2 = null, _x3 = null):
	laneFrontRefresh()
	return laneFront.get(L.k(team))

func laneUsePath(i = null, _x1 = null, _x2 = null, _x3 = null):
	var L_ = ((World.get("lanePaths").get(L.k(i)) if L.t(World.get("lanePaths").get(L.k(i))) else World.get("lanePaths").get(1)) if L.t(World.get("lanePaths")) else World.get("lanePaths"))
	if L.t(L_):
		var __a170 = L_.get("P")
		var __a171 = L_.get("len")
		var __a172 = L_.get("br")
		World["lanePath"] = __a170
		World["laneLen"] = __a171
		World["laneBridge"] = __a172
	World["lanePathIdx"] = (2 if (L.t(L_) and (World.get("lanePaths").get(2) == L_)) else 1)

func World_laneNearestPath(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(World.get("lanePaths"))) or (not L.t(World.get("lanePaths").get(2)))):
		return 1
	var bi = 1
	var bd = INF
	for i in range(1, int(2) + 1):
		laneUsePath(i)
		var sv = laneProject(x, y)
		var __m = lanePointAt(sv)
		var px = __m[0] if __m.size() > 0 else null
		var py = __m[1] if __m.size() > 1 else null
		var d = distBetween(x, y, px, py)
		if (d < bd):
			var __a173 = d
			var __a174 = i
			bd = __a173
			bi = __a174
	laneUsePath(1)
	return bi

func lanePathMove(u = null, enemyBase = null, gather = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(World.get("lanePaths")) and L.t(World.get("lanePaths").get(2))):
		if (not L.t(u.get("pathIdx"))):
			var ob = (World.get("blueBasePos") if (u.get("team") == "blue") else World.get("redBasePos"))
			if (distBetween(u.get("x"), u.get("y"), ob.get("x"), ob.get("y")) > 220):
				u["pathIdx"] = World_laneNearestPath(u.get("x"), u.get("y"))
			else:
				u["pathIdx"] = (2 if (u.get("lane") == 1) else 1)
		laneUsePath(u.get("pathIdx"))
	else:
		laneUsePath(1)
	var blue = (u.get("team") == "blue")
	var fw = (1 if L.t(blue) else (-1))
	u["laneS"] = laneProject(u.get("x"), u.get("y"))
	if ((u.get("movedT") if L.t(u.get("movedT")) else 0) > 0.1):
		u["waitT"] = 0
	u["laneJit"] = (u.get("laneJit") if L.t(u.get("laneJit")) else (((L.random() * 2) - 1) * 10))
	if (distBetween(u.get("x"), u.get("y"), enemyBase.get("x"), enemyBase.get("y")) < 260):
		moveTowards(u, enemyBase.get("x"), enemyBase.get("y"), dt)
		return
	var startS = (0 if L.t(blue) else World.get("laneLen"))
	var rallyS = (startS + (fw * 150))
	if L.t(ClashMode.on):
		u["rallyT"] = 99
	var goalS = null
	if (((u.get("rallyT") < 5) and ((fw * (rallyS - u.get("laneS"))) > (-20))) and (gather.get(L.k(u.get("team"))).get(L.k(u.get("lane"))) < 3)):
		u["rallyT"] = (u.get("rallyT") + dt)
		goalS = rallyS
	else:
		u["rallyT"] = 99
		goalS = (u.get("laneS") + (fw * 90))
		if ((u.get("range") if L.t(u.get("range")) else 0) >= 90):
			var front = laneFrontOf(u.get("team"))
			if L.t(front):
				var cap = (front - (fw * 60))
				if ((fw * (goalS - cap)) > 0):
					goalS = cap
				if ((fw * (goalS - u.get("laneS"))) < 4):
					u["movedT"] = 0
					return
	if (((u.get("range") if L.t(u.get("range")) else 0) < 90) and (u.get("rallyT") >= 99)):
		var now = LOV.timer_getTime()
		var __it175 = World.get("units")
		for _u in L.ipairs(__it175):
			var a = __it175[_u]
			if ((((((a != u) and (a.get("team") == u.get("team"))) and (a.get("hp") > 0)) and L.t(a.get("laneS"))) and L.t(a.get("engagedAt"))) and ((now - a.get("engagedAt")) < 0.4)):
				var ahead = (fw * (a.get("laneS") - u.get("laneS")))
				if (((ahead > 0) and (ahead < 95)) and (distBetween(a.get("x"), a.get("y"), u.get("x"), u.get("y")) < 110)):
					u["movedT"] = 0
					u["waitT"] = ((u.get("waitT") if L.t(u.get("waitT")) else 0) + dt)
					u["cheerUntil"] = (LOV.timer_getTime() + 1.2)
					if (u.get("waitT") > 0.8):
						var r = L.random()
						unitEmote(u, ("zzz" if ((u.get("waitT") > 6) and (r < 0.35)) else ("cheer" if (r < 0.65) else ("excl" if (r < 0.85) else "sweat"))), 3.0)
					return
	var waitWide = false
	var __m = laneBridgeRange()
	var b0 = __m[0] if __m.size() > 0 else null
	var b1 = __m[1] if __m.size() > 1 else null
	if L.t(b0):
		var entry = (b0 if L.t(blue) else b1)
		var onMine = ((u.get("laneS") > (b0 + 8)) and (u.get("laneS") < (b1 - 8)))
		var crossing = (((fw * (goalS - entry)) > 0) and ((fw * (u.get("laneS") - entry)) <= 0))
		laneFrontRefresh()
		if ((L.t(crossing) and (not L.t(onMine))) and (laneFront.get("onBr").get(L.k(u.get("team"))) >= World.get("BRIDGE_CAP"))):
			goalS = (entry - (fw * (45 + ((u.get("laneJit") + 10) * 2.5))))
			waitWide = true
			u["waitT"] = ((u.get("waitT") if L.t(u.get("waitT")) else 0) + dt)
			if (u.get("waitT") > 1.2):
				unitEmote(u, ("question" if (L.random() < 0.5) else "angry"), 1.5)
			if (abs((u.get("laneS") - goalS)) < 10):
				u["movedT"] = 0
				return
	var __m_2 = lanePointAt(goalS)
	var gx = __m_2[0] if __m_2.size() > 0 else null
	var gy = __m_2[1] if __m_2.size() > 1 else null
	var tx = __m_2[2] if __m_2.size() > 2 else null
	var ty = __m_2[3] if __m_2.size() > 3 else null
	var onBridge = __m_2[4] if __m_2.size() > 4 else null
	var off = ((((u.get("lane") if L.t(u.get("lane")) else 2) - 2) * (24 if L.t(onBridge) else (62 if L.t(waitWide) else 40))) + (u.get("laneJit") * (0.5 if L.t(onBridge) else 1)))
	var __a176 = (gx - (ty * off))
	var __a177 = (gy + (tx * off))
	gx = __a176
	gy = __a177
	moveTowards(u, gx, gy, dt)

func laneMove(u = null, enemyBase = null, gather = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	if ((L.t(World.get("lanePath")) and (not L.t(u.get("isAir")))) and ((u.get("lane") if L.t(u.get("lane")) else 0) > 0)):
		return lanePathMove(u, enemyBase, gather, dt)
	var fw = (1 if (u.get("team") == "blue") else (-1))
	if (L.t(u.get("isAir")) or (u.get("lane") <= 0)):
		moveTowards(u, enemyBase.get("x"), enemyBase.get("y"), dt)
		return null
	var mb = (World.get("blueBasePos") if (u.get("team") == "blue") else World.get("redBasePos"))
	var rallyX = (mb.get("x") + (fw * AI_RALLY_DX))
	if L.t(ClashMode.on):
		u["rallyT"] = 99
	if ((u.get("rallyT") < 5) and ((fw * (rallyX - u.get("x"))) > (-20))):
		if (gather.get(L.k(u.get("team"))).get(L.k(u.get("lane"))) < 3):
			u["rallyT"] = (u.get("rallyT") + dt)
			if ((abs((u.get("x") - rallyX)) > 30) or (abs((u.get("y") - u.get("laneY"))) > 30)):
				moveTowards(u, rallyX, u.get("laneY"), dt)
			return null
	u["rallyT"] = 99
	var distB = abs((enemyBase.get("x") - u.get("x")))
	if (distB < 320):
		moveTowards(u, enemyBase.get("x"), enemyBase.get("y"), dt)
	else:
		moveTowards(u, (u.get("x") + (fw * 160)), u.get("laneY"), dt)

func exIv(t = null, default = null, _x1 = null, _x2 = null, _x3 = null):
	var e = HeroRoster.EX_BY_ID.get(L.k(t))
	if (L.t(e) and L.t(e.get("iv"))):
		return e.get("iv")
	return default

func updateBuildings(slots = null, team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var fy = fwdY(team)
	var produce = func(slot = null, timerKey = null, intervalKey = null, alive = null, cap = null, unitType = null, iv = null, xOff = null, _x1 = null, _x2 = null, _x3 = null):
		var pm = st.get("prodMult").get(L.k(unitType))
		if L.t(pm):
			iv = (iv * pm)
		if (team == "blue"):
			iv = L.div(iv, (1 + L.div(HB().get("prodSpeedPct"), 100)))
		iv = L.div((iv * PROD_SLOW), (1 + L.div(st.get("prodBoost"), 100)))
		if (alive < cap):
			slot[L.k(intervalKey)] = iv
			slot[L.k(timerKey)] = ((slot.get(L.k(timerKey)) if L.t(slot.get(L.k(timerKey))) else 0) + dt)
			if (slot.get(L.k(timerKey)) >= iv):
				slot[L.k(timerKey)] = 0
				spawnUnit(team, unitType, (slot.get("x") + (fy * 46)), ((slot.get("y") + (xOff if L.t(xOff) else 0)) + L.random((-8), 8)), slot)
			return true
		slot[L.k(timerKey)] = 0
		return false
	for _u in L.ipairs(slots):
		var slot = slots[_u]
		slot["isProducing"] = false
		slot["isProducingKnight"] = false
		slot["isProducingArcher"] = false
		if ((L.t(slot.get("building")) and (slot.get("hp") > 0)) and (not L.t(slot.get("clash")))):
			if (slot.get("building") == "mage_tower"):
				if (L.t(World.get("spawnEnabled")) and L.t(st.get("hasBarracks"))):
					slot["isProducing"] = produce.call(slot, "spawnTimer", "spawnInterval", countAliveUnitsForSlotAndType(slot, st.get("mageClass")), st.get("mageCap"), st.get("mageClass"), exIv(st.get("mageClass"), 3.0))
			elif (slot.get("building") == "griffin_nest"):
				if (L.t(World.get("spawnEnabled")) and L.t(st.get("hasBarracks"))):
					slot["isProducing"] = produce.call(slot, "spawnTimer", "spawnInterval", countAliveLine(slot, "griffin"), st.get("griffinCap"), st.get("griffinClass"), exIv(st.get("griffinClass"), (4.4 if (st.get("griffinClass") == "SkyKnight") else 3.6)))
			elif (slot.get("building") == "archery"):
				if (L.t(World.get("spawnEnabled")) and L.t(st.get("hasBarracks"))):
					slot["isProducing"] = produce.call(slot, "spawnTimer", "spawnInterval", countAliveUnitsForSlotAndType(slot, st.get("archerClass")), st.get("archerCap"), st.get("archerClass"), exIv(st.get("archerClass"), 3.0))
			elif (slot.get("building") == "barracks"):
				if L.t(World.get("spawnEnabled")):
					slot["isProducingKnight"] = produce.call(slot, "knightSpawnTimer", "knightSpawnInterval", countAliveLine(slot, "warrior"), st.get("knightCap"), st.get("warriorClass"), exIv(st.get("warriorClass"), 3.0), (-14))
					if L.t(st.get("lancerUnlocked")):
						slot["isProducingArcher"] = produce.call(slot, "archerSpawnTimer", "archerSpawnInterval", countAliveLine(slot, "lancer"), st.get("lancerCap"), st.get("lancerClass"), exIv(st.get("lancerClass"), (4.0 if (st.get("lancerClass") == "Horseman") else 3.2)), 14)
					else:
						slot["archerSpawnTimer"] = 0
					slot["isProducing"] = (slot.get("isProducingKnight") if L.t(slot.get("isProducingKnight")) else slot.get("isProducingArcher"))
			elif (slot.get("building") == "defense_tower"):
				slot["spawnInterval"] = (1.0 * (World.get("ATK_INTERVAL_MULT") if L.t(World.get("ATK_INTERVAL_MULT")) else 1))
				slot["spawnTimer"] = (slot.get("spawnTimer") + dt)
				if (slot.get("spawnTimer") >= slot.get("spawnInterval")):
					var bestEnemy = null
					var bestDist = 250
					if (BuildingUp.level(Account, "defense_tower") >= 4):
						bestDist = 300
					var __it178 = World.get("units")
					for _u_2 in L.ipairs(__it178):
						var u = __it178[_u_2]
						if ((u.get("team") != team) and (u.get("hp") > 0)):
							var d = distBetween(slot.get("x"), slot.get("y"), u.get("x"), u.get("y"))
							if (d <= bestDist):
								bestDist = d
								bestEnemy = u
					var __it179 = World.get("workers")
					for _u_3 in L.ipairs(__it179):
						var w = __it179[_u_3]
						if ((w.get("team") != team) and L.t(isWorkerAttackable(w))):
							var d_2 = distBetween(slot.get("x"), slot.get("y"), w.get("x"), w.get("y"))
							if (d_2 <= bestDist):
								bestDist = d_2
								bestEnemy = w
					if L.t(bestEnemy):
						slot["spawnTimer"] = 0
						var towerDmg = (34 + (L.lmin(30, (getEnemyTier() * 2)) if (team == "red") else 0))
						if (team == "red"):
							towerDmg = L.floor_(((towerDmg * BuildingUp.mult(BuildingUp.level(Account, "defense_tower"))) + 0.5))
						if (team == "blue"):
							var __m = ArmyUI.buildingMult(Account, "defense_tower")
							var _u_4 = __m[0] if __m.size() > 0 else null
							var tAtk = __m[1] if __m.size() > 1 else null
							towerDmg = L.floor_((((towerDmg * tAtk) * (1 + L.div((MetaSys.getPetBonuses(Account).get("bldAtkPct") + HB().get("towerAtkPct")), 100))) + 0.5))
						var dealtT = L.lmax(6, (towerDmg - (bestEnemy.get("def") if L.t(bestEnemy.get("def")) else 0)))
						bestEnemy["hp"] = (bestEnemy.get("hp") - dealtT)
						onHit({"x": slot.get("x"), "y": slot.get("y"), "range": 250}, bestEnemy, dealtT, "unit")
						spawnProjectile("arrow", slot.get("x"), (slot.get("y") - 40), bestEnemy.get("x"), (bestEnemy.get("y") - 8), 0.22)
						SFX.play("bow")
	var basePos = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
	var hpKey = ("blueBaseHp" if (team == "blue") else "redBaseHp")
	st["castleTimer"] = ((st.get("castleTimer") if L.t(st.get("castleTimer")) else 0) + dt)
	var iv = (1.0 * (World.get("ATK_INTERVAL_MULT") if L.t(World.get("ATK_INTERVAL_MULT")) else 1))
	if ((L.t(basePos) and ((World.get(L.k(hpKey)) if L.t(World.get(L.k(hpKey))) else 0) > 0)) and (st.get("castleTimer") >= iv)):
		var bestEnemy_2 = null
		var bestDist_2 = (World.get("CASTLE_RANGE") if L.t(World.get("CASTLE_RANGE")) else 260)
		var __it180 = World.get("units")
		for _u_5 in L.ipairs(__it180):
			var u_2 = __it180[_u_5]
			if ((u_2.get("team") != team) and (u_2.get("hp") > 0)):
				var d_3 = distBetween(basePos.get("x"), basePos.get("y"), u_2.get("x"), u_2.get("y"))
				if (d_3 <= bestDist_2):
					bestDist_2 = d_3
					bestEnemy_2 = u_2
		var __it181 = World.get("workers")
		for _u_6 in L.ipairs(__it181):
			var w_2 = __it181[_u_6]
			if ((w_2.get("team") != team) and L.t(isWorkerAttackable(w_2))):
				var d_4 = distBetween(basePos.get("x"), basePos.get("y"), w_2.get("x"), w_2.get("y"))
				if (d_4 <= bestDist_2):
					bestDist_2 = d_4
					bestEnemy_2 = w_2
		if L.t(bestEnemy_2):
			st["castleTimer"] = 0
			var cDmg = (38 + (L.lmin(30, (getEnemyTier() * 2)) if (team == "red") else 0))
			if (team == "red"):
				cDmg = L.floor_(((cDmg * BuildingUp.mult(BuildingUp.level(Account, "castle"))) + 0.5))
			if (team == "blue"):
				var __m_2 = ArmyUI.buildingMult(Account, "castle")
				var _u_7 = __m_2[0] if __m_2.size() > 0 else null
				var cAtk = __m_2[1] if __m_2.size() > 1 else null
				cDmg = L.floor_((((cDmg * cAtk) * (1 + L.div((MetaSys.getPetBonuses(Account).get("bldAtkPct") + HB().get("towerAtkPct")), 100))) + 0.5))
			var dealtC = L.lmax(6, (cDmg - (bestEnemy_2.get("def") if L.t(bestEnemy_2.get("def")) else 0)))
			bestEnemy_2["hp"] = (bestEnemy_2.get("hp") - dealtC)
			onHit({"x": basePos.get("x"), "y": basePos.get("y"), "range": 260}, bestEnemy_2, dealtC, "unit")
			spawnProjectile("arrow", basePos.get("x"), (basePos.get("y") - 70), bestEnemy_2.get("x"), (bestEnemy_2.get("y") - 8), 0.24)
			SFX.play("bow")
			if (BuildingUp.level(Account, "castle") >= 4):
				var __it182 = World.get("units")
				for _u_8 in L.ipairs(__it182):
					var u_3 = __it182[_u_8]
					if ((((u_3 != bestEnemy_2) and (u_3.get("team") != team)) and (u_3.get("hp") > 0)) and (distBetween(basePos.get("x"), basePos.get("y"), u_3.get("x"), u_3.get("y")) <= (World.get("CASTLE_RANGE") if L.t(World.get("CASTLE_RANGE")) else 260))):
						var d2 = L.lmax(6, (cDmg - (u_3.get("def") if L.t(u_3.get("def")) else 0)))
						u_3["hp"] = (u_3.get("hp") - d2)
						onHit({"x": basePos.get("x"), "y": basePos.get("y"), "range": 260}, u_3, d2, "unit")
						spawnProjectile("arrow", (basePos.get("x") + 12), (basePos.get("y") - 70), u_3.get("x"), (u_3.get("y") - 8), 0.24)
						break
	if (L.t(World.get("spawnEnabled")) and L.t(st.get("hasBarracks"))):
		var basePos_2 = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
		var spList = {1: {"flag": st.get("special1Unlocked"), "tKey": "special1Timer", "uType": "Special1", "cap": st.get("special1Cap"), "iv": 4.2}, 2: {"flag": st.get("special2Unlocked"), "tKey": "special2Timer", "uType": "Special2", "cap": st.get("special2Cap"), "iv": 4.8}}
		for _u_9 in L.ipairs(spList):
			var sp = spList[_u_9]
			if L.t(sp.get("flag")):
				var alive = 0
				var __it183 = World.get("units")
				for _u_10 in L.ipairs(__it183):
					var u_4 = __it183[_u_10]
					if (((u_4.get("team") == team) and (u_4.get("type") == sp.get("uType"))) and (u_4.get("hp") > 0)):
						alive = (alive + 1)
				if (alive < sp.get("cap")):
					st[L.k(sp.get("tKey"))] = ((st.get(L.k(sp.get("tKey"))) if L.t(st.get(L.k(sp.get("tKey")))) else 0) + dt)
					var spm = (st.get("prodMult").get(L.k(sp.get("uType"))) if L.t(st.get("prodMult").get(L.k(sp.get("uType")))) else 1)
					if (st.get(L.k(sp.get("tKey"))) >= L.div(((sp.get("iv") * spm) * PROD_SLOW), (1 + L.div(st.get("prodBoost"), 100)))):
						st[L.k(sp.get("tKey"))] = 0
						spawnUnit(team, sp.get("uType"), (basePos_2.get("x") + (fy * 120)), (basePos_2.get("y") + L.random((-48), 48)), null)
				else:
					st[L.k(sp.get("tKey"))] = 0
	if (st.get("kingChargeTimer") > 0):
		st["kingChargeTimer"] = L.lmax(0, (st.get("kingChargeTimer") - dt))

func cleanupDestroyedBuildings(slots = null, team = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	for i in L.irange(L.length(slots), 1, (-1)):
		var sl = slots.get(L.k(i))
		if (L.t(sl.get("cardBld")) and L.t(sl.get("expired"))):
			spawnSpriteFx("explosion_small", sl.get("x"), (sl.get("y") - 10), 1.0, 0.5)
			L.tremove(slots, i)
		elif ((L.t(sl.get("cardBld")) and (sl.get("hp") <= 0)) and (sl.get("building") != "defense_tower")):
			Haptics.play(("towerDown" if (team == "red") else "myTowerDown"))
			PxFx.spawn("boom", sl.get("x"), (sl.get("y") + 10), 0.9)
			SFX.play("boom")
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 10)
			World["hitstop"] = 0.07
			L.tremove(slots, i)
		elif (L.t(sl.get("building")) and (sl.get("hp") <= 0)):
			Haptics.play(("towerDown" if (team == "red") else "myTowerDown"))
			spawnPopup(sl.get("x"), (sl.get("y") - 30), "건물 파괴!", ({1: 0.98, 2: 0.35, 3: 0.3} if (team == "blue") else {1: 0.56, 2: 0.87, 3: 0.95}))
			SFX.play("boom")
			PxFx.spawn("boom", sl.get("x"), (sl.get("y") + 14), 1.05)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 14)
			World["hitstop"] = 0.1
			World["flashT"] = 0.12
			if (team == "blue"):
				UI["pendingChoices"] = null
			if (sl.get("building") == "barracks"):
				st["hasBarracks"] = false
				sl["building"] = null
				sl["hp"] = 0
				sl["maxHp"] = 0
				sl["isProducing"] = false
				sl["knightSpawnTimer"] = 0
				sl["archerSpawnTimer"] = 0
				sl["isProducingKnight"] = false
				sl["isProducingArcher"] = false
			elif (sl.get("building") == "griffin_nest"):
				st["hasGriffinNest"] = false
				sl["building"] = null
				sl["hp"] = 0
				sl["maxHp"] = 0
				sl["isProducing"] = false
			elif (sl.get("building") == "royal_guard_post"):
				st["hasRoyalGuardPost"] = false
				sl["building"] = null
				sl["hp"] = 0
				sl["maxHp"] = 0
				sl["isProducing"] = false
			elif (sl.get("building") == "gm_tower"):
				st["hasGrandMasterTower"] = false
				sl["building"] = null
				sl["hp"] = 0
				sl["maxHp"] = 0
				sl["isProducing"] = false
			elif (sl.get("building") == "mage_tower"):
				st["hasMageTower"] = false
				sl["building"] = null
				sl["hp"] = 0
				sl["maxHp"] = 0
				sl["isProducing"] = false
			elif (sl.get("building") == "archery"):
				st["hasArchery"] = false
				sl["building"] = null
				sl["hp"] = 0
				sl["maxHp"] = 0
				sl["isProducing"] = false
			elif (sl.get("building") == "defense_tower"):
				st["hasDefenseTower"] = false
				L.tremove(slots, i)

func tutSkillRect(_x1 = null, _x2 = null, _x3 = null):
	var __m = deckSlotPos(1)
	var x1 = __m[0] if __m.size() > 0 else null
	var y1 = __m[1] if __m.size() > 1 else null
	var __m_2 = deckSlotPos(3)
	var x3 = __m_2[0] if __m_2.size() > 0 else null
	var y3 = __m_2[1] if __m_2.size() > 1 else null
	return {"x": (x1 - 54), "y": (y1 - 84), "w": 108, "h": ((y3 - y1) + 154)}

func tutNavRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return {"x": (((i - 1) * 144) + 4), "y": (LobbyUI.NAV_Y - 70), "w": 136, "h": ((1280 - LobbyUI.NAV_Y) + 66)}

func Tut_cur(_x1 = null, _x2 = null, _x3 = null):
	if L.t(Account.get("tutDone")):
		return [null, null]
	var i = (Account.get("tutStep") if L.t(Account.get("tutStep")) else 1)
	var st = Tut.get("STEPS").get(L.k(i))
	if (not L.t(st)):
		Account["tutDone"] = true
		return [null, null]
	var inBattle = ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))
	if ((st.get("scene") == "battle") and (not L.t(inBattle))):
		return [null, null]
	if ((st.get("scene") == "lobby") and ((((((((World.get("gamePhase") != "title") or L.t(UI.get("matching"))) or L.t(StudioSplash.active())) or L.t(LobbyUI.splashActive())) or L.t(MetaSys.isOpen())) or L.t(HeroInv.isOpen())) or L.t(ArmyUI.isOpen())) or L.t(DeckView.isOpen()))):
		return [null, null]
	return [st, i]

func Tut_next(_x1 = null, _x2 = null, _x3 = null):
	Account["tutStep"] = ((Account.get("tutStep") if L.t(Account.get("tutStep")) else 1) + 1)
	Tut["shownT"] = LOV.timer_getTime()
	if (Account.get("tutStep") > L.length(Tut.get("STEPS"))):
		Account["tutDone"] = true
	SaveSystem.save(Account)

func Tut_restart(_x1 = null, _x2 = null, _x3 = null):
	Account["tutDone"] = false
	Account["tutStep"] = 1
	Account["tutSeen"] = true
	Tut["shownT"] = LOV.timer_getTime()
	SaveSystem.save(Account)

func Tut_skip(_x1 = null, _x2 = null, _x3 = null):
	Account["tutDone"] = true
	SaveSystem.save(Account)

func Tut_update(_x1 = null, _x2 = null, _x3 = null):
	if L.t(Account.get("tutDone")):
		return
	var st = Tut.get("STEPS").get(L.k((Account.get("tutStep") if L.t(Account.get("tutStep")) else 1)))
	if (((L.t(st) and (st.get("kind") == "act")) and L.t(st.get("done"))) and L.t(st.get("done").call())):
		Tut_next()

func Tut_freeze(_x1 = null, _x2 = null, _x3 = null):
	var st = Tut_cur()[0]
	return (((st != null) and (st.get("kind") == "tap")) and (st.get("scene") == "battle"))

func tutSkipRect(W = null, _x1 = null, _x2 = null, _x3 = null):
	if (World.get("gamePhase") != "title"):
		return [((W - TUT_SKIP.get("w")) - 10), 118]
	if (W <= 720):
		return [((W - TUT_SKIP.get("w")) - 112), 92]
	return [((W - TUT_SKIP.get("w")) - 16), 92]

func Tut_mousepressed(vx = null, vy = null, W = null, _x1 = null, _x2 = null, _x3 = null):
	var st = Tut_cur()[0]
	if (not L.t(st)):
		return false
	var __m = tutSkipRect(W)
	var sx = __m[0] if __m.size() > 0 else null
	var sy = __m[1] if __m.size() > 1 else null
	if ((((vx >= sx) and (vx <= (sx + TUT_SKIP.get("w")))) and (vy >= sy)) and (vy <= (sy + TUT_SKIP.get("h")))):
		Tut_skip()
		SFX.play("click")
		return true
	if (st.get("kind") == "tap"):
		if ((LOV.timer_getTime() - (Tut.get("shownT") if L.t(Tut.get("shownT")) else 0)) > 0.4):
			Tut_next()
			SFX.play("click")
		return true
	return false

func Tut_draw(W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	var st = Tut_cur()[0]
	if (not L.t(st)):
		return
	if (not L.t(Account.get("tutSeen"))):
		Account["tutSeen"] = true
		SaveSystem.markDirty()
	if (not L.t(Tut.get("shownT"))):
		Tut["shownT"] = LOV.timer_getTime()
	var t = LOV.timer_getTime()
	var r = (st.get("rect").call() if L.t(st.get("rect")) else null)
	if ((st.get("kind") == "tap") or L.t(r)):
		LG.setColor(0, 0, 0, (0.55 if (st.get("kind") == "tap") else 0.35))
		if L.t(r):
			var pad = 10
			var x1 = (r.get("x") - pad)
			var y1 = (r.get("y") - pad)
			var x2 = ((r.get("x") + r.get("w")) + pad)
			var y2 = ((r.get("y") + r.get("h")) + pad)
			LG.rectangle("fill", 0, 0, W, L.lmax(0, y1))
			LG.rectangle("fill", 0, y2, W, (H - y2))
			LG.rectangle("fill", 0, y1, L.lmax(0, x1), (y2 - y1))
			LG.rectangle("fill", x2, y1, (W - x2), (y2 - y1))
			var pulse = (0.5 + (0.5 * sin((t * 5))))
			LG.setColor(1.0, 0.84, 0.35, (0.6 + (0.4 * pulse)))
			LG.setLineWidth(4)
			LG.rectangle("line", x1, y1, (x2 - x1), (y2 - y1), 14)
			LG.setLineWidth(1)
			if (st.get("kind") == "act"):
				var ax = L.div((x1 + x2), 2)
				var ay = ((y1 - 18) - (pulse * 10))
				LG.setColor(1.0, 0.88, 0.39)
				LG.polygon("fill", (ax - 16), (ay - 24), (ax + 16), (ay - 24), ax, ay)
		else:
			LG.rectangle("fill", 0, 0, W, H)
	var TS = 1.28
	var HS = 1.5
	var bw = L.lmin((W - 30), 700)
	var font = LG.getFont()
	var fh = font.getHeight()
	var tw = (bw - 150)
	var __m = font.getWrap(st.get("text"), L.div(tw, TS))
	var _u = __m[0] if __m.size() > 0 else null
	var lines = __m[1] if __m.size() > 1 else null
	var titleH = (((fh * HS) + 10) if L.t(st.get("title")) else 0)
	var bh = L.lmax(130, ((titleH + ((L.length(lines) * fh) * TS)) + 70))
	var bx = L.div((W - bw), 2)
	var by = (H * 0.28)
	if L.t(st.get("top")):
		by = (182 if (World.get("gamePhase") != "title") else 96)
	if (L.t(r) and (not L.t(st.get("top")))):
		if ((r.get("y") + L.div(r.get("h"), 2)) > L.div(H, 2)):
			by = L.lmax(90, ((r.get("y") - bh) - 60))
		else:
			by = L.lmin(((H - bh) - 20), ((r.get("y") + r.get("h")) + 40))
	UI_drawPanel(bx, by, bw, bh, 16, {1: 0.1, 2: 0.08, 3: 0.06, 4: 0.97}, {1: 1.0, 2: 0.82, 3: 0.32, 4: 1}, 3)
	LobbyUI.drawHeroFace(Account, Account.get("selectedHeroId"), teamColor("blue"), (bx + 16), (by + 20), 100, {1: 1.0, 2: 0.84, 3: 0.35}, 1.0)
	var ty = (by + 18)
	if L.t(st.get("title")):
		LG.setColor(0.38, 0.22, 0.11)
		LG.lprint(st.get("title"), ((bx + 132) + 2), (ty + 2), 0, HS, HS)
		LG.setColor(1.0, 0.84, 0.36)
		LG.lprint(st.get("title"), (bx + 132), ty, 0, HS, HS)
		ty = (ty + titleH)
	LG.setColor(1.0, 0.96, 0.87)
	LG.printf(st.get("text"), (bx + 132), ty, L.div(tw, TS), "left", 0, TS, TS)
	if (st.get("kind") == "tap"):
		LG.setColor(1.0, 0.84, 0.37, (0.6 + (0.4 * sin((t * 4)))))
		LG.printf("화면을 눌러 계속 ▶", bx, ((by + bh) - 36), L.div((bw - 24), 1.05), "right", 0, 1.05, 1.05)
	var __m_2 = tutSkipRect(W)
	var sx = __m_2[0] if __m_2.size() > 0 else null
	var sy = __m_2[1] if __m_2.size() > 1 else null
	UI_drawButton(sx, sy, TUT_SKIP.get("w"), TUT_SKIP.get("h"), "건너뛰기", {1: 0.25, 2: 0.22, 3: 0.3}, {1: 1, 2: 1, 3: 1}, false, false, 10, 1.15)
	var __m_3 = Tut_cur()
	var _u_2 = __m_3[0] if __m_3.size() > 0 else null
	var idx = __m_3[1] if __m_3.size() > 1 else null
	LG.setColor(0, 0, 0, 0.55)
	LG.rectangle("fill", (sx - 232), (sy + 8), 224, 40, 10)
	LG.setColor(1, 1, 1, 0.95)
	LG.printf(("튜토리얼 " + L.tostring(idx) + " / " + L.tostring(L.length(Tut.get("STEPS")))), (sx - 232), (sy + 16), L.div(224, 1.1), "center", 0, 1.1, 1.1)

func testUnlimitedTick(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(TEST_UNLIMITED)):
		return
	if ((Account.get("gold") if L.t(Account.get("gold")) else 0) < TEST_UNLIMITED_AMOUNT):
		Account["gold"] = TEST_UNLIMITED_AMOUNT
	if ((Account.get("gems") if L.t(Account.get("gems")) else 0) < TEST_UNLIMITED_AMOUNT):
		Account["gems"] = TEST_UNLIMITED_AMOUNT
	if ((not L.t(Account.get("testTalismansV202"))) and L.t(Account.get("inventory"))):
		Account["testTalismansV202"] = true
		var __it195 = {1: "t_atk", 2: "t_hp", 3: "t_crit", 4: "t_gold"}
		for _u in L.ipairs(__it195):
			var k = __it195[_u]
			for _u_2 in range(1, int(3) + 1):
				L.tinsert(Account.get("inventory"), HeroInv.createItem(k, "common", 1))
		for _u_3 in range(1, int(3) + 1):
			L.tinsert(Account.get("inventory"), HeroInv.createItem("t_tower", "rare", 4))
		for _u_4 in range(1, int(3) + 1):
			L.tinsert(Account.get("inventory"), HeroInv.createItem("t_all", "unique", 5))

func love_update(rawDt = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyUI.account = Account
	rawDt = L.lmin(rawDt, 0.1)
	Haptics.on = (Account.get("vibrateOn") != false)
	Haptics.update_()
	if ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle")):
		var tot = (World.get("blueBaseHp") if L.t(World.get("blueBaseHp")) else 0)
		var __it196 = (World.get("blueSlots") if L.t(World.get("blueSlots")) else {})
		for _u in L.ipairs(__it196):
			var sl = __it196[_u]
			if (L.t(sl.get("crownTower")) and (sl.get("hp") > 0)):
				tot = (tot + sl.get("hp"))
		Haptics.watchHp(tot)
	else:
		Haptics.resetWatch()
	testUnlimitedTick()
	Tut_update()
	HeroInv.update_(rawDt)
	MetaSys.update_(rawDt)
	SaveSystem.update_(Account, rawDt)
	LobbyUI.update_(rawDt, Account)
	LobbyUI.updateResult(rawDt)
	if L.t(ArmyUI.isOpen()):
		ArmyUI.update_(rawDt)
	var ph = World.get("gamePhase")
	var want = null
	if (ph == "title"):
		if L.t(UI.get("matching")):
			want = "loading"
		else:
			want = "intro"
		if (L.t(LobbyUI.isIntro) and L.t(LobbyUI.splashActive())):
			want = "intro_cine"
		if L.t(StudioSplash.active()):
			want = "studio_logo"
	elif (((ph == "prep") or (ph == "battle")) or (ph == "dying")):
		want = "battle"
	SFX.setMusic(want)
	if (L.t(UI.get("vsVideo")) and (not L.t(UI.get("matching")))):
		UI.get("vsVideo").pause()
	SFX.updateMusic(rawDt, (Account.get("musicVol") if L.t(Account.get("musicVol")) else 0.7))
	if L.t(LobbyUI.colorDirty):
		LobbyUI.colorDirty = false
		refreshTeamColors()
		SaveSystem.save(Account)
	if L.t(LobbyUI.resetDirty):
		LobbyUI.resetDirty = false
		HeroInv.init_(Account)
		MetaSys.init_(Account)
		LobbyUI.init_(Account)
		ArmyUI.init_(Account)
		refreshTeamColors()
		SaveSystem.save(Account)
	if L.t(UI.get("matching")):
		updateMatching(rawDt)
	if ((World.get("gamePhase") == "title") or (World.get("gamePhase") == "gameover")):
		return
	if (L.t(World.get("paused")) and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))):
		return
	if L.t(Tut_freeze()):
		return
	if (World.get("gamePhase") == "dying"):
		World.get("heroDeathAnim")["timer"] = (World.get("heroDeathAnim").get("timer") + rawDt)
		if (World.get("heroDeathAnim").get("timer") >= World.get("heroDeathAnim").get("duration")):
			World.get("heroDeathAnim")["active"] = false
			World["gamePhase"] = "gameover"
			if L.t(World.get("pendingResult")):
				LobbyUI.openResult(World.get("pendingResult"), (World.get("opponent").get("name") if L.t(World.get("opponent")) else ""))
				World["pendingResult"] = null
		return
	Nav.budget = Nav.BUDGET_PER_FRAME
	obsGridPrepare()
	var speedMult = (2.0 if (not L.t(World.get("spawnEnabled"))) else 1.0)
	var dt = (rawDt * speedMult)
	if ((World.get("hitstop") if L.t(World.get("hitstop")) else 0) > 0):
		World["hitstop"] = (World.get("hitstop") - rawDt)
		dt = (dt * 0.2)
	World["hitCd"] = L.lmax(0, ((World.get("hitCd") if L.t(World.get("hitCd")) else 0) - rawDt))
	World["flashT"] = L.lmax(0, ((World.get("flashT") if L.t(World.get("flashT")) else 0) - rawDt))
	if L.t(World.get("buff")):
		var __it197 = World.get("buff")
		for _u_2 in L.pairs(__it197):
			var tb = __it197[_u_2]
			for k in L.pairs(tb):
				var v = tb[k]
				tb[L.k(k)] = L.lmax(0, (v - dt))
	if L.t(World.get("curses")):
		for i in L.irange(L.length(World.get("curses")), 1, (-1)):
			var c = World.get("curses").get(L.k(i))
			c["t"] = (c.get("t") - dt)
			c["tick"] = (c.get("tick") - dt)
			if (c.get("tick") <= 0):
				c["tick"] = 0.5
				var __it198 = World.get("units")
				for _u_3 in L.ipairs(__it198):
					var u = __it198[_u_3]
					if ((u.get("team") != c.get("team")) and (u.get("hp") > 0)):
						var dx = (u.get("x") - c.get("x"))
						var dy = (u.get("y") - c.get("y"))
						if (((dx * dx) + (dy * dy)) <= (c.get("r") * c.get("r"))):
							u["hp"] = (u.get("hp") - 7)
							applySlow(u, 0.8, 0.6)
			if (c.get("t") <= 0):
				L.tremove(World.get("curses"), i)
	PxFx.update_(dt)
	World["shake"] = L.lmax(0, ((World.get("shake") if L.t(World.get("shake")) else 0) - (rawDt * 28)))
	for i_2 in L.irange(L.length(World.get("dmgNums")), 1, (-1)):
		var d = World.get("dmgNums").get(L.k(i_2))
		d["t"] = (d.get("t") + rawDt)
		if (d.get("t") > (1.0 if L.t(d.get("crit")) else 0.8)):
			L.tremove(World.get("dmgNums"), i_2)
	updateCritFx(rawDt)
	var __it199 = World.get("units")
	for _u_4 in L.ipairs(__it199):
		var hu = __it199[_u_4]
		if ((hu.get("hitT") if L.t(hu.get("hitT")) else 0) > 0):
			hu["hitT"] = (hu.get("hitT") - rawDt)
	var __it200 = World.get("blueSlots")
	for _u_5 in L.ipairs(__it200):
		var sl_2 = __it200[_u_5]
		if ((sl_2.get("hitT") if L.t(sl_2.get("hitT")) else 0) > 0):
			sl_2["hitT"] = (sl_2.get("hitT") - rawDt)
	var __it201 = World.get("redSlots")
	for _u_6 in L.ipairs(__it201):
		var sl_3 = __it201[_u_6]
		if ((sl_3.get("hitT") if L.t(sl_3.get("hitT")) else 0) > 0):
			sl_3["hitT"] = (sl_3.get("hitT") - rawDt)
	if L.t(World.get("baseHitT")):
		var __it202 = World.get("baseHitT")
		for k_2 in L.pairs(__it202):
			var v_2 = __it202[k_2]
			World.get("baseHitT")[L.k(k_2)] = L.lmax(0, (v_2 - rawDt))
	updateWeather(rawDt)
	if ((L.t(World.get("redExtraWorkerAt")) and ((300 - World.get("gameTimer")) >= World.get("redExtraWorkerAt"))) and L.t(World.get("spawnEnabled"))):
		World["redExtraWorkerAt"] = null
		for k_3 in range(1, int(RED_EXTRA_WORKERS) + 1):
			spawnWorker("red", (16 * k_3), (20 * k_3))
	if (World.get("gameTimer") > 0):
		World["gameTimer"] = L.lmax(0, (World.get("gameTimer") - dt))
		if (World.get("gameTimer") <= 0):
			clashResolveTime()
	var __it203 = (World.get("deckCd") if L.t(World.get("deckCd")) else {})
	for k_4 in L.pairs(__it203):
		var v_3 = __it203[k_4]
		World.get("deckCd")[L.k(k_4)] = L.lmax(0, (v_3 - dt))
	if L.t(World.get("skillTip")):
		World.get("skillTip")["t"] = (World.get("skillTip").get("t") - rawDt)
		if (World.get("skillTip").get("t") <= 0):
			World["skillTip"] = null
	if (L.t(UI.get("autoBattle")) and ((World.get("gamePhase") == "battle") or (World.get("gamePhase") == "prep"))):
		World["autoSkillT"] = ((World.get("autoSkillT") if L.t(World.get("autoSkillT")) else 0) - dt)
		if (World.get("autoSkillT") <= 0):
			World["autoSkillT"] = 1.5
			var __it204 = (World.get("deck") if L.t(World.get("deck")) else {})
			for _u_7 in L.ipairs(__it204):
				var sid = __it204[_u_7]
				var sd = ArmyUI.skillById(sid)
				if ((L.t(sd) and (sd.get("cd") > 0)) and ((World.get("deckCd").get(L.k(sid)) if L.t(World.get("deckCd").get(L.k(sid))) else 0) <= 0)):
					var __m = enemyCluster("blue", 120)
					var _u_8 = __m[0] if __m.size() > 0 else null
					var cnt = __m[1] if __m.size() > 1 else null
					if (cnt >= 3):
						castDeckSkill("blue", sid)
						break
	if L.t(World.get("myEmote")):
		World.get("myEmote")["t"] = (World.get("myEmote").get("t") - rawDt)
		if (World.get("myEmote").get("t") <= 0):
			World["myEmote"] = null
	if L.t(World.get("oppEmote")):
		World.get("oppEmote")["t"] = (World.get("oppEmote").get("t") - rawDt)
		if (World.get("oppEmote").get("t") <= 0):
			World["oppEmote"] = null
	clashUpdate(dt)
	updateBuildings(World.get("blueSlots"), "blue", dt)
	updateBuildings(World.get("redSlots"), "red", dt)
	autoKingCharge("red")
	if L.t(UI.get("autoBattle")):
		autoKingCharge("blue")
	if (UI.get("drawBanner").get("timer") > 0):
		UI.get("drawBanner")["timer"] = (UI.get("drawBanner").get("timer") - rawDt)
	hero["isMoving"] = false
	if ((not L.t(World.get("HERO_FIXED"))) and (not L.t(anyModalOpen()))):
		var hMoveX = 0
		var hMoveY = 0
		if L.t(LOV.keyboard_isDown("right", "d")):
			hMoveX = 1
			hero["facing"] = 1
			hero["isMoving"] = true
		elif L.t(LOV.keyboard_isDown("left", "a")):
			hMoveX = (-1)
			hero["facing"] = (-1)
			hero["isMoving"] = true
		if L.t(LOV.keyboard_isDown("down", "s")):
			hMoveY = 1
			hero["isMoving"] = true
		elif L.t(LOV.keyboard_isDown("up", "w")):
			hMoveY = (-1)
			hero["isMoving"] = true
		if ((hMoveX != 0) or (hMoveY != 0)):
			hero["moveTarget"] = null
			var len_ = sqrt(((hMoveX * hMoveX) + (hMoveY * hMoveY)))
			var hMult = getTerrainSpeedMult(hero.get("x"), hero.get("y"))
			var hSpd = L.lmax(20, (hero.get("speed") * hMult))
			var nx = (hero.get("x") + ((L.div(hMoveX, len_) * hSpd) * dt))
			var ny = (hero.get("y") + ((L.div(hMoveY, len_) * hSpd) * dt))
			if (not L.t(isBlockedByObstacle(nx, ny, 14))):
				var __a205 = nx
				var __a206 = ny
				hero["x"] = __a205
				hero["y"] = __a206
			elif (not L.t(isBlockedByObstacle(nx, hero.get("y"), 14))):
				hero["x"] = nx
			elif (not L.t(isBlockedByObstacle(hero.get("x"), ny, 14))):
				hero["y"] = ny
		elif L.t(hero.get("moveTarget")):
			if L.t(moveTowards(hero, hero.get("moveTarget").get("x"), hero.get("moveTarget").get("y"), dt)):
				hero["moveTarget"] = null
			else:
				hero["isMoving"] = true
		elif L.t(UI.get("autoBattle")):
			var frontX = 500
			var frontY = 400
			var foundBlue = false
			var __it207 = World.get("units")
			for _u_9 in L.ipairs(__it207):
				var u_2 = __it207[_u_9]
				if ((u_2.get("team") == "blue") and (u_2.get("hp") > 0)):
					if ((not L.t(foundBlue)) or (u_2.get("x") > frontX)):
						var __a208 = u_2.get("x")
						var __a209 = u_2.get("y")
						frontX = __a208
						frontY = __a209
						foundBlue = true
			var goalX = (L.lmax(240, L.lmin((World.get("mapW") - 240), (frontX - 95))) if L.t(foundBlue) else 500)
			var goalY = (L.lmax(180, L.lmin((World.get("mapH") - 160), frontY)) if L.t(foundBlue) else 400)
			if (distBetween(hero.get("x"), hero.get("y"), goalX, goalY) > 22):
				moveTowards(hero, goalX, goalY, dt)
				hero["isMoving"] = true
	hero["x"] = L.lmax(40, L.lmin((World.get("mapW") - 40), hero.get("x")))
	hero["y"] = L.lmax(120, L.lmin((World.get("mapH") - 95), hero.get("y")))
	if (L.t(hero.get("isMoving")) and (not L.t(World.get("isDragging")))):
		var targetCamX = L.lmax(0, L.lmin((World.get("mapW") - World.get("winW")), (hero.get("x") - L.div(World.get("winW"), 2))))
		World["camX"] = (World.get("camX") + ((targetCamX - World.get("camX")) * L.lmin(1, (rawDt * 8))))
	if (L.t(hero.get("isMoving")) and (L.length(Assets.get("frames")) > 0)):
		Assets["animTimer"] = (Assets.get("animTimer") + dt)
		if (Assets.get("animTimer") >= 0.09):
			Assets["animTimer"] = 0
			Assets["currentFrame"] = (L.mod(Assets.get("currentFrame"), L.length(Assets.get("frames"))) + 1)
	else:
		Assets["currentFrame"] = 1
	if (hero.get("skillTimer") > 0):
		hero["skillTimer"] = L.lmax(0, (hero.get("skillTimer") - dt))
	if (L.t(hero.get("castTimer")) and (hero.get("castTimer") > 0)):
		hero["castTimer"] = (hero.get("castTimer") - dt)
	if (L.t(redHero.get("castTimer")) and (redHero.get("castTimer") > 0)):
		redHero["castTimer"] = (redHero.get("castTimer") - dt)
	Assets["idleTimer"] = ((Assets.get("idleTimer") if L.t(Assets.get("idleTimer")) else 0) + rawDt)
	updateBlueAutoBattle(dt)
	updateRedHeroAutoMagic(dt)
	updateKingAutoSkill("blue")
	if L.t(World.get("heroShouts")):
		for i_3 in L.irange(L.length(World.get("heroShouts")), 1, (-1)):
			World.get("heroShouts").get(L.k(i_3))["t"] = (World.get("heroShouts").get(L.k(i_3)).get("t") - rawDt)
			if (World.get("heroShouts").get(L.k(i_3)).get("t") <= 0):
				L.tremove(World.get("heroShouts"), i_3)
	var __it210 = World.get("workers")
	for _u_10 in L.ipairs(__it210):
		var w = __it210[_u_10]
		if (w.get("hp") > 0):
			if (w.get("slowTimer") > 0):
				w["slowTimer"] = (w.get("slowTimer") - dt)
				if (w.get("slowTimer") <= 0):
					w["slowFactor"] = null
			if ((w.get("burnTimer") > 0) and L.t(isWorkerAttackable(w))):
				w["burnTimer"] = (w.get("burnTimer") - dt)
				w["hp"] = L.lmax(1, (w.get("hp") - (w.get("burnDmg") * dt)))
			var basePos = (World.get("blueBasePos") if (w.get("team") == "blue") else World.get("redBasePos"))
			var minePos = (World.get("blueMinePos") if (w.get("team") == "blue") else World.get("redMinePos"))
			if (w.get("state") == "to_mine"):
				if L.t(moveTowards(w, minePos.get("x"), (minePos.get("y") + 28), dt)):
					w["state"] = "mining"
					w["mineTimer"] = 0
			elif (w.get("state") == "mining"):
				w["mineTimer"] = (w.get("mineTimer") + dt)
				if (w.get("mineTimer") >= w.get("mineDuration")):
					w["carryGold"] = true
					w["state"] = "to_base"
			elif (w.get("state") == "to_base"):
				if L.t(moveTowards(w, basePos.get("x"), (basePos.get("y") - 25), dt)):
					w["carryGold"] = false
					w["state"] = "to_mine"
					if (w.get("team") == "blue"):
						var pbm = MetaSys.getPetBonuses(Account)
						var gainG = L.floor_(((((10 + pbm.get("mineGold")) + HB().get("mineGold")) * (1 + L.div((pbm.get("goldPct") if L.t(pbm.get("goldPct")) else 0), 100))) + 0.5))
						World["blueGold"] = (World.get("blueGold") + gainG)
						SFX.play("coin")
						spawnPopup(basePos.get("x"), (basePos.get("y") - 55), ("+" + L.tostring(gainG) + "G"), {1: 1, 2: 0.9, 3: 0.2})
					else:
						var rg = (6 if L.t(World.get("tutorialMatch")) else (ENEMY_BOOST.get("mineGold") if L.t(enemyBoostOn()) else ((7 + L.floor_((winCount() * 0.6))) if L.t(newbieMatch()) else 10)))
						World["redGold"] = (World.get("redGold") + rg)
						spawnPopup(basePos.get("x"), (basePos.get("y") - 55), ("+" + L.tostring(rg) + "G"), {1: 1.0, 2: 0.58, 3: 0.43})
			w["animTimer"] = (w.get("animTimer") + dt)
			if (w.get("animTimer") >= 0.12):
				w["animTimer"] = 0
				w["frame"] = (L.mod(w.get("frame"), 6) + 1)
	var auraEmitters = {}
	var __it211 = World.get("units")
	for _u_11 in L.ipairs(__it211):
		var a = __it211[_u_11]
		if ((a.get("hp") > 0) and (((a.get("trait") == "def_aura") or (a.get("trait") == "atk_aura")) or (a.get("trait") == "king"))):
			L.tinsert(auraEmitters, a)
	var inRange = {}
	var gather = {"blue": {1: 0, 2: 0, 3: 0}, "red": {1: 0, 2: 0, 3: 0}}
	var __it212 = World.get("units")
	for _u_12 in L.ipairs(__it212):
		var a_2 = __it212[_u_12]
		if (((a_2.get("hp") > 0) and (a_2.get("lane") > 0)) and (not L.t(a_2.get("isAir")))):
			var mb = (World.get("blueBasePos") if (a_2.get("team") == "blue") else World.get("redBasePos"))
			var fw = (1 if (a_2.get("team") == "blue") else (-1))
			if (abs((a_2.get("x") - (mb.get("x") + (fw * AI_RALLY_DX)))) < 140):
				gather.get(L.k(a_2.get("team")))[L.k(a_2.get("lane"))] = (gather.get(L.k(a_2.get("team"))).get(L.k(a_2.get("lane"))) + 1)
	var __it213 = World.get("units")
	for _u_13 in L.ipairs(__it213):
		var u_3 = __it213[_u_13]
		if (u_3.get("hp") > 0):
			if (u_3.get("slowTimer") > 0):
				u_3["slowTimer"] = (u_3.get("slowTimer") - dt)
				if (u_3.get("slowTimer") <= 0):
					u_3["slowFactor"] = null
			if (u_3.get("burnTimer") > 0):
				u_3["burnTimer"] = (u_3.get("burnTimer") - dt)
				u_3["hp"] = (u_3.get("hp") - (u_3.get("burnDmg") * dt))
			if (L.t(u_3.get("frenzyTimer")) and (u_3.get("frenzyTimer") > 0)):
				u_3["frenzyTimer"] = (u_3.get("frenzyTimer") - dt)
			if (L.t(u_3.get("weakenTimer")) and (u_3.get("weakenTimer") > 0)):
				u_3["weakenTimer"] = (u_3.get("weakenTimer") - dt)
			if (u_3.get("atkTimer") > 0):
				u_3["atkTimer"] = (u_3.get("atkTimer") - dt)
			if (u_3.get("chargeCd") > 0):
				u_3["chargeCd"] = (u_3.get("chargeCd") - dt)
			if (u_3.get("kiteT") > 0):
				u_3["kiteT"] = (u_3.get("kiteT") - dt)
			if (u_3.get("elemFxT") > 0):
				u_3["elemFxT"] = (u_3.get("elemFxT") - dt)
			if ((u_3.get("regen") > 0) and (u_3.get("hp") < u_3.get("maxHp"))):
				u_3["hp"] = L.lmin(u_3.get("maxHp"), (u_3.get("hp") + (u_3.get("regen") * dt)))
			if (L.t(u_3.get("movedT")) and (u_3.get("movedT") > 0)):
				u_3["movedT"] = (u_3.get("movedT") - dt)
			if (L.t(u_3.get("atkAnimT")) and (u_3.get("atkAnimT") > 0)):
				u_3["atkAnimT"] = (u_3.get("atkAnimT") - dt)
			if (L.t(u_3.get("castAnimT")) and (u_3.get("castAnimT") > 0)):
				u_3["castAnimT"] = (u_3.get("castAnimT") - dt)
			if (L.t(u_3.get("shoutT")) and (u_3.get("shoutT") > 0)):
				u_3["shoutT"] = (u_3.get("shoutT") - dt)
			if (L.t(u_3.get("riseT")) and (u_3.get("riseT") > 0)):
				u_3["riseT"] = (u_3.get("riseT") - dt)
			if L.t(u_3.get("lifeTimer")):
				u_3["lifeTimer"] = (u_3.get("lifeTimer") - dt)
				if (u_3.get("lifeTimer") <= 0):
					u_3["hp"] = 0
			if ((u_3.get("trait") == "treant") and (u_3.get("hp") < u_3.get("maxHp"))):
				u_3["hp"] = L.lmin(u_3.get("maxHp"), (u_3.get("hp") + (6 * dt)))
			var auraDefBonus = 0
			var auraAtkMult = 1.0
			var auraSpeedMult = 1.0
			u_3["auraColor"] = null
			for _u_14 in L.ipairs(auraEmitters):
				var ally = auraEmitters[_u_14]
				if ((((ally != u_3) and (ally.get("team") == u_3.get("team"))) and (ally.get("hp") > 0)) and (distBetween(u_3.get("x"), u_3.get("y"), ally.get("x"), ally.get("y")) <= (144 if (ally.get("trait") == "king") else 125))):
					if (ally.get("trait") == "king"):
						u_3["auraColor"] = ally.get("heroColor")
						var ha = (ally.get("heroAura") if L.t(ally.get("heroAura")) else "king")
						var isRanged = ((u_3.get("range") if L.t(u_3.get("range")) else 0) >= 100)
						if (ha == "guard"):
							auraDefBonus = L.lmax(auraDefBonus, 5)
						elif (ha == "arcane"):
							if L.t(isRanged):
								auraAtkMult = L.lmax(auraAtkMult, 1.25)
						elif (ha == "heal"):
							if (u_3.get("hp") < u_3.get("maxHp")):
								u_3["hp"] = L.lmin(u_3.get("maxHp"), (u_3.get("hp") + ((4 + (u_3.get("maxHp") * 0.01)) * dt)))
						elif (ha == "fury"):
							if (not L.t(isRanged)):
								auraAtkMult = L.lmax(auraAtkMult, 1.2)
						elif (ha == "swift"):
							if L.t(isRanged):
								auraSpeedMult = 0.87
						else:
							auraDefBonus = L.lmax(auraDefBonus, 3)
							auraAtkMult = L.lmax(auraAtkMult, 1.05)
					elif (ally.get("trait") == "def_aura"):
						auraDefBonus = L.lmax(auraDefBonus, 3)
					else:
						auraAtkMult = L.lmax(auraAtkMult, 1.15)
			var slowCd = ((1 + ((1 - (u_3.get("slowFactor") if L.t(u_3.get("slowFactor")) else 0.55)) * 1.2)) if (u_3.get("slowTimer") > 0) else 1.0)
			var cdMult = ((slowCd * (0.72 if (L.t(u_3.get("frenzyTimer")) and (u_3.get("frenzyTimer") > 0)) else 1.0)) * auraSpeedMult)
			if L.t(u_3.get("healPulse")):
				u_3["healPulseT"] = (u_3.get("healPulseT") - dt)
				if (u_3.get("healPulseT") <= 0):
					u_3["healPulseT"] = 3.0
					var nh = 0
					var __it214 = World.get("units")
					for _u_15 in L.ipairs(__it214):
						var ally_2 = __it214[_u_15]
						if ((((ally_2.get("team") == u_3.get("team")) and (ally_2.get("hp") > 0)) and (ally_2.get("hp") < ally_2.get("maxHp"))) and (distBetween(u_3.get("x"), u_3.get("y"), ally_2.get("x"), ally_2.get("y")) <= 110)):
							ally_2["hp"] = L.lmin(ally_2.get("maxHp"), (ally_2.get("hp") + L.floor_(((u_3.get("healPulse") * u_3.get("healMult")) + 0.5))))
							if (L.length(World.get("spriteFx")) < 70):
								spawnSpriteFx("heal", ally_2.get("x"), (ally_2.get("y") - 4), 0.25, 0.5)
							nh = (nh + 1)
							if (nh >= 4):
								break
			var didSupport = false
			if ((u_3.get("trait") == "healer") and (u_3.get("atkTimer") <= 0)):
				var healed = 0
				var __it215 = World.get("units")
				for _u_16 in L.ipairs(__it215):
					var ally_3 = __it215[_u_16]
					if (((((ally_3 != u_3) and (ally_3.get("team") == u_3.get("team"))) and (ally_3.get("hp") > 0)) and (ally_3.get("hp") < ally_3.get("maxHp"))) and (distBetween(u_3.get("x"), u_3.get("y"), ally_3.get("x"), ally_3.get("y")) <= (u_3.get("range") + 20))):
						ally_3["hp"] = L.lmin(ally_3.get("maxHp"), (ally_3.get("hp") + L.floor_(((14 * u_3.get("healMult")) + 0.5))))
						L.tinsert(World.get("attackLines"), {"x1": u_3.get("x"), "y1": (u_3.get("y") - 6), "x2": ally_3.get("x"), "y2": (ally_3.get("y") - 6), "color": {1: 0.59, 2: 0.91, 3: 0.56}, "timer": 0.16})
						spawnSpriteFx("heal", ally_3.get("x"), (ally_3.get("y") - 4), 0.3, 0.55)
						healed = (healed + 1)
						if (healed >= u_3.get("areaTargets")):
							break
				if (healed > 0):
					u_3["atkTimer"] = (u_3.get("atkSpeed") * cdMult)
					startAttackAnim(u_3)
					didSupport = true
			elif ((u_3.get("trait") == "repair") and (u_3.get("atkTimer") <= 0)):
				var mySlots = (World.get("blueSlots") if (u_3.get("team") == "blue") else World.get("redSlots"))
				for _u_17 in L.ipairs(mySlots):
					var sl_4 = mySlots[_u_17]
					if (((L.t(sl_4.get("building")) and (sl_4.get("hp") > 0)) and (sl_4.get("hp") < sl_4.get("maxHp"))) and (distBetween(u_3.get("x"), u_3.get("y"), sl_4.get("x"), sl_4.get("y")) <= (u_3.get("range") + 50))):
						sl_4["hp"] = L.lmin(sl_4.get("maxHp"), (sl_4.get("hp") + 28))
						L.tinsert(World.get("attackLines"), {"x1": u_3.get("x"), "y1": (u_3.get("y") - 6), "x2": sl_4.get("x"), "y2": (sl_4.get("y") - 6), "color": {1: 1.0, 2: 0.86, 3: 0.37}, "timer": 0.16})
						startAttackAnim(u_3, sl_4.get("x"), sl_4.get("y"))
						u_3["atkTimer"] = (u_3.get("atkSpeed") * cdMult)
						didSupport = true
						break
				if (not L.t(didSupport)):
					var myBase = (World.get("blueBasePos") if (u_3.get("team") == "blue") else World.get("redBasePos"))
					var baseKey = ("blueBaseHp" if (u_3.get("team") == "blue") else "redBaseHp")
					if ((World.get(L.k(baseKey)) < baseMax(u_3.get("team"))) and (distBetween(u_3.get("x"), u_3.get("y"), myBase.get("x"), myBase.get("y")) <= (u_3.get("range") + 70))):
						World[L.k(baseKey)] = L.lmin(baseMax(u_3.get("team")), (World.get(L.k(baseKey)) + 20))
						L.tinsert(World.get("attackLines"), {"x1": u_3.get("x"), "y1": (u_3.get("y") - 6), "x2": myBase.get("x"), "y2": myBase.get("y"), "color": {1: 1.0, 2: 0.86, 3: 0.37}, "timer": 0.16})
						u_3["atkTimer"] = (u_3.get("atkSpeed") * cdMult)
						didSupport = true
			if ((not L.t(didSupport)) and (u_3.get("retreatT") > 0)):
				u_3["retreatT"] = (u_3.get("retreatT") - dt)
				var fw_2 = (1 if (u_3.get("team") == "blue") else (-1))
				moveTowards(u_3, (u_3.get("retreatX") if L.t(u_3.get("retreatX")) else (u_3.get("x") - (fw_2 * 110))), u_3.get("laneY"), dt)
				didSupport = true
			elif (((((((not L.t(didSupport)) and (not L.t(u_3.get("retreated")))) and (u_3.get("hp") < (u_3.get("maxHp") * 0.25))) and (u_3.get("type") != "Berserker")) and (u_3.get("type") != "King")) and (L.ssub(u_3.get("type"), 1, 3) != "Pet")) and (not L.t(u_3.get("isSummon")))):
				u_3["retreated"] = true
				u_3["retreatT"] = 0.9
				u_3["retreatX"] = (u_3.get("x") - ((1 if (u_3.get("team") == "blue") else (-1)) * 110))
				didSupport = true
			if (not L.t(didSupport)):
				var isAssassin = ((u_3.get("trait") == "assassin") if L.t((u_3.get("trait") == "assassin")) else (AI_FLANKER.get(L.k(u_3.get("type"))) if L.t(AI_FLANKER.get(L.k(u_3.get("type")))) else false))
				var isSiege = (u_3.get("trait") == "siege")
				var hitRange = (u_3.get("range") + 28)
				var best = null
				var bestKey = INF
				var bestDist = INF
				var nIn = 0
				var ux = u_3.get("x")
				var uy = u_3.get("y")
				var uteam = u_3.get("team")
				var canAir = u_3.get("canHitAir")
				var __it216 = World.get("units")
				for _u_18 in L.ipairs(__it216):
					var other = __it216[_u_18]
					if (((other.get("team") != uteam) and (other.get("hp") > 0)) and ((not L.t(other.get("isAir"))) or L.t(canAir))):
						var prio = 0
						if (L.t(isAssassin) and (((BT.call(other.get("type")) == "Archer") or (BT.call(other.get("type")) == "Mage")) or (other.get("type") == "Special1"))):
							prio = (-120)
						var cdx = (other.get("x") - ux)
						var cdy = (other.get("y") - uy)
						var d_2 = sqrt(((cdx * cdx) + (cdy * cdy)))
						if (L.t(World.get("lanePath")) and L.t(other.get("maxHp"))):
							prio = (prio - ((1 - L.div(L.lmax(0, other.get("hp")), other.get("maxHp"))) * 70))
							if (((((u_3.get("range") if L.t(u_3.get("range")) else 0) < 90) and L.t(other.get("targetRef"))) and (other.get("targetRef").get("team") == uteam)) and ((other.get("targetRef").get("range") if L.t(other.get("targetRef").get("range")) else 0) >= 90)):
								prio = (prio - 60)
						var key = (d_2 + prio)
						if (key < bestKey):
							best = other
							bestKey = key
							bestDist = d_2
						if (d_2 <= hitRange):
							nIn = (nIn + 1)
							var slot = inRange.get(L.k(nIn))
							if (not L.t(slot)):
								slot = {}
								inRange[L.k(nIn)] = slot
							slot["kind"] = "unit"
							slot["obj"] = other
							slot["dist"] = d_2
							slot["sortKey"] = key
				var __it217 = World.get("workers")
				for _u_19 in L.ipairs(__it217):
					var ew = __it217[_u_19]
					if ((ew.get("team") != uteam) and L.t(isWorkerAttackable(ew))):
						var prio_2 = ((-90) if L.t(isAssassin) else 0)
						var cdx_2 = (ew.get("x") - ux)
						var cdy_2 = (ew.get("y") - uy)
						var d_3 = sqrt(((cdx_2 * cdx_2) + (cdy_2 * cdy_2)))
						var key_2 = (d_3 + prio_2)
						if (key_2 < bestKey):
							best = ew
							bestKey = key_2
							bestDist = d_3
						if (d_3 <= hitRange):
							nIn = (nIn + 1)
							var slot_2 = inRange.get(L.k(nIn))
							if (not L.t(slot_2)):
								slot_2 = {}
								inRange[L.k(nIn)] = slot_2
							slot_2["kind"] = "worker"
							slot_2["obj"] = ew
							slot_2["dist"] = d_3
							slot_2["sortKey"] = key_2
				var enemySlots = (World.get("redSlots") if (u_3.get("team") == "blue") else World.get("blueSlots"))
				for _u_20 in L.ipairs(enemySlots):
					var sl_5 = enemySlots[_u_20]
					if (L.t(sl_5.get("building")) and (sl_5.get("hp") > 0)):
						var prio_3 = ((-80) if L.t(isSiege) else 0)
						var cdx_3 = (sl_5.get("x") - ux)
						var cdy_3 = (sl_5.get("y") - uy)
						var d_4 = sqrt(((cdx_3 * cdx_3) + (cdy_3 * cdy_3)))
						var key_3 = (d_4 + prio_3)
						if (key_3 < bestKey):
							best = sl_5
							bestKey = key_3
							bestDist = d_4
						if (d_4 <= hitRange):
							nIn = (nIn + 1)
							var slot_3 = inRange.get(L.k(nIn))
							if (not L.t(slot_3)):
								slot_3 = {}
								inRange[L.k(nIn)] = slot_3
							slot_3["kind"] = "building"
							slot_3["obj"] = sl_5
							slot_3["dist"] = d_4
							slot_3["sortKey"] = key_3
				var enemyBase = (World.get("redBasePos") if (u_3.get("team") == "blue") else World.get("blueBasePos"))
				var baseDist = distBetween(u_3.get("x"), u_3.get("y"), enemyBase.get("x"), enemyBase.get("y"))
				var atkMult = auraAtkMult
				if ((u_3.get("trait") == "berserk") and (u_3.get("hp") <= (u_3.get("maxHp") * 0.5))):
					atkMult = (atkMult * 1.45)
				if (L.t(u_3.get("weakenTimer")) and (u_3.get("weakenTimer") > 0)):
					atkMult = (atkMult * 0.75)
				if L.t(teamBuff(u_3.get("team"), "drum")):
					atkMult = (atkMult * 1.3)
				var effAtk = L.floor_((((u_3.get("atk") * atkMult) * (World.get("UNIT_ATK_MULT") if L.t(World.get("UNIT_ATK_MULT")) else 1)) + 0.5))
				var aggro = AI_AGGRO_MELEE
				if (u_3.get("range") >= 90):
					aggro = (u_3.get("range") + AI_AGGRO_RANGED_PLUS)
				if L.t(World.get("lanePath")):
					var L_ = u_3.get("lockTarget")
					if (((L.t(L_) and L.t(L_.get("hp"))) and (L_.get("hp") > 0)) and (L_.get("team") != u_3.get("team"))):
						var dl = distBetween(u_3.get("x"), u_3.get("y"), L_.get("x"), L_.get("y"))
						if (dl <= (u_3.get("range") * 1.2)):
							best = L_
							bestDist = dl
						else:
							u_3["lockTarget"] = null
					else:
						u_3["lockTarget"] = null
				if (((L.t(ClashMode.on) and L.t(best)) and (bestDist > u_3.get("range"))) and (baseDist <= (u_3.get("range") + 160))):
					best = null
				if (L.t(best) and ((bestDist <= u_3.get("range")) or ((bestDist < baseDist) and (bestDist <= aggro)))):
					var meleeSide = ((not L.t(best.get("isAir"))) if ((((L.t(World.get("viewRot")) and (u_3.get("range") < 70)) and (not L.t(u_3.get("isAir")))) and (best.get("type") != null)) and (best.get("atkSpeed") != null)) else ((best.get("atkSpeed") != null) if (((L.t(World.get("viewRot")) and (u_3.get("range") < 70)) and (not L.t(u_3.get("isAir")))) and (best.get("type") != null)) else ((best.get("type") != null) if ((L.t(World.get("viewRot")) and (u_3.get("range") < 70)) and (not L.t(u_3.get("isAir")))) else ((not L.t(u_3.get("isAir"))) if (L.t(World.get("viewRot")) and (u_3.get("range") < 70)) else ((u_3.get("range") < 70) if L.t(World.get("viewRot")) else World.get("viewRot"))))))
					var sideX = best.get("x")
					var sideY = best.get("y")
					var faceOff = (hasVertArt(best) if (L.t(meleeSide) and L.t(hasVertArt(u_3))) else (hasVertArt(u_3) if L.t(meleeSide) else meleeSide))
					if (L.t(meleeSide) and L.t(World.get("lanePath"))):
						u_3["ringSlot"] = (u_3.get("ringSlot") if L.t(u_3.get("ringSlot")) else (L.mod(L.floor_((u_3.get("bobOffset") * 100)), 5) - 2))
						var baseAng = (PI if (u_3.get("team") == "blue") else 0)
						var ang = (baseAng + (u_3.get("ringSlot") * 0.6))
						var R = L.lmax(44, (u_3.get("range") * 0.95))
						var __a218 = (best.get("x") + (cos(ang) * R))
						var __a219 = (best.get("y") + (sin(ang) * R))
						sideX = __a218
						sideY = __a219
						if L.t(isBlockedByObstacle(sideX, sideY, 12)):
							var found = false
							var __it220 = {1: 0, 2: (-1), 3: 1, 4: (-2), 5: 2}
							for _u_21 in L.ipairs(__it220):
								var k_5 = __it220[_u_21]
								var a2 = (baseAng + (k_5 * 0.6))
								var qx = (best.get("x") + (cos(a2) * R))
								var qy = (best.get("y") + (sin(a2) * R))
								if (not L.t(isBlockedByObstacle(qx, qy, 12))):
									var __a221 = qx
									var __a222 = qy
									sideX = __a221
									sideY = __a222
									found = true
									break
							if (not L.t(found)):
								var __a223 = u_3.get("x")
								var __a224 = u_3.get("y")
								sideX = __a223
								sideY = __a224
					elif L.t(faceOff):
						var dir = ((-1) if (u_3.get("x") <= best.get("x")) else 1)
						var __a225 = (best.get("x") + (dir * L.lmax(30, (u_3.get("range") * 0.85))))
						var __a226 = best.get("y")
						sideX = __a225
						sideY = __a226
					elif L.t(meleeSide):
						var side = 1
						if (u_3.get("y") < best.get("y")):
							side = (-1)
						var __a227 = best.get("x")
						var __a228 = (best.get("y") + (side * L.lmax(30, (u_3.get("range") * 0.85))))
						sideX = __a227
						sideY = __a228
					if ((not L.t(u_3.get("spotted"))) and L.t(best.get("atkSpeed"))):
						u_3["spotted"] = true
						unitEmote(u_3, "excl", 1.0, true)
					u_3["targetRef"] = best
					if (((((((false and L.t(World.get("lanePath"))) and ((u_3.get("range") if L.t(u_3.get("range")) else 0) >= 90)) and L.t(best.get("range"))) and (best.get("range") < 90)) and (bestDist < (u_3.get("range") * 0.45))) and L.t(u_3.get("laneS"))) and (not L.t(u_3.get("isAir")))):
						var fw_3 = (1 if (u_3.get("team") == "blue") else (-1))
						var __m_2 = lanePointAt((u_3.get("laneS") - (fw_3 * 60)))
						var bx = __m_2[0] if __m_2.size() > 0 else null
						var by = __m_2[1] if __m_2.size() > 1 else null
						if (L.t(bx) and (not L.t(isBlockedByObstacle(bx, by, 12)))):
							stepTowards(u_3, bx, by, (dt * 0.9))
					if (bestDist <= (u_3.get("range") * (1.2 if (L.t(World.get("lanePath")) and (u_3.get("lockTarget") == best)) else 1))):
						u_3["engagedAt"] = LOV.timer_getTime()
						if (L.t(World.get("lanePath")) and L.t(best.get("atkSpeed"))):
							u_3["lockTarget"] = best
						if L.t(faceOff):
							if (abs((u_3.get("y") - best.get("y"))) > 14):
								stepTowards(u_3, sideX, sideY, (dt * 0.7))
							World_faceBy(u_3, (best.get("x") - u_3.get("x")), 0)
						else:
							if (L.t(meleeSide) and L.t(World.get("lanePath"))):
								World_faceBy(u_3, (best.get("x") - u_3.get("x")), (best.get("y") - u_3.get("y")))
							else:
								if (L.t(meleeSide) and (abs((u_3.get("x") - best.get("x"))) > 14)):
									stepTowards(u_3, sideX, sideY, (dt * 0.7))
								if L.t(meleeSide):
									World_faceBy(u_3, 0, (best.get("y") - u_3.get("y")))
						if (u_3.get("atkTimer") <= 0):
							u_3["atkTimer"] = (u_3.get("atkSpeed") * cdMult)
							if L.t(teamBuff(u_3.get("team"), "haste")):
								u_3["atkTimer"] = L.div(u_3.get("atkTimer"), 1.3)
							var st = getTeamState(u_3.get("team"))
							for i_4 in L.irange((nIn + 1), L.length(inRange), 1):
								inRange.get(L.k(i_4))["sortKey"] = INF
							var __lf229 = func(a_3 = null, b = null, _x1 = null, _x2 = null, _x3 = null):
								return (a_3.get("sortKey") < b.get("sortKey"))
							L.tsort(inRange, __lf229)
							var hits = 0
							for i_5 in range(1, int(nIn) + 1):
								var item = inRange.get(i_5)
								if (hits >= u_3.get("areaTargets")):
									break
								hits = (hits + 1)
								var target = item.get("obj")
								var dmgBase = effAtk
								if ((item.get("kind") == "building") and (L.t(isSiege) or (u_3.get("trait") == "bomber"))):
									dmgBase = L.floor_((dmgBase * 1.8))
								var special = null
								if (((u_3.get("chargeMult") > 0) and (u_3.get("chargeCd") <= 0)) and (item.get("kind") == "unit")):
									dmgBase = L.floor_(((dmgBase * u_3.get("chargeMult")) + 0.5))
									u_3["chargeCd"] = 5.0
									special = "돌격!"
								if (item.get("kind") == "building"):
									dmgBase = L.floor_(((dmgBase * u_3.get("bldDmgMult")) + 0.5))
								elif ((item.get("kind") == "unit") and L.t(target.get("isAir"))):
									dmgBase = L.floor_(((dmgBase * u_3.get("airDmgMult")) + 0.5))
								var isCrit = false
								var critCh = (u_3.get("critChance") + (World.get("testCritBonus") if L.t(World.get("testCritBonus")) else 0))
								if ((critCh > 0) and (L.random() < critCh)):
									dmgBase = L.floor_(((dmgBase * u_3.get("critMult")) + 0.5))
									special = (special if L.t(special) else "치명타!")
									isCrit = true
								var targetDef = ((target.get("def") if L.t(target.get("def")) else 0) + (auraDefBonus if (item.get("kind") == "unit") else 0))
								var dealt = L.lmax(3, (dmgBase - targetDef))
								if ((item.get("kind") == "unit") and L.t(teamBuff(target.get("team"), "iron"))):
									dealt = L.lmax(1, L.floor_(((dealt * 0.7) + 0.5)))
								var blocked = false
								if (((item.get("kind") == "unit") and (target.get("blockChance") > 0)) and (L.random() < target.get("blockChance"))):
									dealt = L.lmax(1, L.floor_((dealt * 0.5)))
									blocked = true
								target["hp"] = (target.get("hp") - dealt)
								onHit(u_3, target, dealt, item.get("kind"))
								if (L.t(isCrit) and (not L.t(blocked))):
									var cdn = World.get("dmgNums").get(L.length(World.get("dmgNums")))
									if L.t(cdn):
										cdn["crit"] = true
										cdn["txt"] = (L.tostring(L.tostring(L.floor_(cdn.get("v")))) + "!")
									critImpact(target.get("x"), (target.get("y") - (26 if (item.get("kind") == "building") else 20)), (item.get("kind") == "building"))
									if (special == "치명타!"):
										special = null
								if (L.t(special) or L.t(blocked)):
									var dn = World.get("dmgNums").get(L.length(World.get("dmgNums")))
									if L.t(dn):
										dn["col"] = ({1: 0.51, 2: 0.78, 3: 0.96} if L.t(blocked) else {1: 0.94, 2: 0.64, 3: 0.17})
										dn["big"] = true
									if (L.length(World.get("popups")) < 40):
										spawnPopup(target.get("x"), (target.get("y") - 58), ("막기!" if L.t(blocked) else special), ({1: 0.6, 2: 0.8, 3: 1.0} if L.t(blocked) else {1: 1.0, 2: 0.7, 3: 0.2}))
								if (u_3.get("lifesteal") > 0):
									u_3["hp"] = L.lmin(u_3.get("maxHp"), (u_3.get("hp") + L.floor_(((dealt * u_3.get("lifesteal")) + 0.5))))
								if (item.get("kind") == "unit"):
									if ((u_3.get("stunChance") > 0) and (L.random() < u_3.get("stunChance"))):
										applySlow(target, 1.0, 0.05)
									if (u_3.get("burnOnHit") > 0):
										applyBurn(target, 3.0, u_3.get("burnOnHit"))
										setElemFx(target, "fire")
									if ((target.get("reflect") > 0) and ((u_3.get("range") if L.t(u_3.get("range")) else 40) < 90)):
										u_3["hp"] = (u_3.get("hp") - L.lmax(1, L.floor_(((dealt * target.get("reflect")) + 0.5))))
									if ((target.get("hp") <= 0) and (target.get("lastStand") > 0)):
										target["hp"] = 1
										target["lastStand"] = 0
										spawnPopup(target.get("x"), (target.get("y") - 60), "불굴!", {1: 1, 2: 0.85, 3: 0.3})
								if (BT.call(u_3.get("type")) == "Mage"):
									var el = st.get("mageElement")
									var fxKind = ("m_fire" if (el == "fire") else ("m_water" if (el == "ice") else ("m_wind" if (el == "wind") else "m_water")))
									var pk = "zap_hit"
									if (el == "fire"):
										pk = "fire_hit"
									elif ((el == "ice") or (el == "water")):
										pk = "ice_hit"
									elif (el == "wind"):
										pk = "wind_hit"
									if (PxFx.count(pk) < 8):
										PxFx.spawn(pk, target.get("x"), (target.get("y") + 6), 0.85, 0.18)
									SFX.play(("fire" if (el == "fire") else ("wind" if (el == "wind") else "water")))
									var dn_2 = World.get("dmgNums").get(L.length(World.get("dmgNums")))
									if L.t(dn_2):
										dn_2["col"] = ({1: 0.9, 2: 0.57, 3: 0.23} if (el == "fire") else ({1: 0.54, 2: 0.84, 3: 0.93} if (el == "ice") else ({1: 0.6, 2: 0.91, 3: 0.57} if (el == "wind") else {1: 0.83, 2: 0.61, 3: 1.0})))
										dn_2["big"] = true
								elif L.t(u_3.get("projKind")):
									var pk_2 = "zap_hit"
									if (u_3.get("projKind") == "p_fire"):
										pk_2 = "fire_hit"
									elif (u_3.get("projKind") == "p_water"):
										pk_2 = "ice_hit"
									if (PxFx.count(pk_2) < 8):
										PxFx.spawn(pk_2, target.get("x"), (target.get("y") + 6), 0.75, 0.18)
									var dn_3 = World.get("dmgNums").get(L.length(World.get("dmgNums")))
									if (L.t(dn_3) and L.t(u_3.get("projTint"))):
										dn_3["col"] = u_3.get("projTint")
								elif (u_3.get("line") == "griffin"):
									if (u_3.get("type") == "SkyKnight"):
										spawnSpriteFx("sky_lance", target.get("x"), (target.get("y") - 30), 1.0, 0.55, 0.05)
										World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 3)
									else:
										spawnSpriteFx("griffin_claw", target.get("x"), (target.get("y") - 26), 0.8, 0.4)
								elif (u_3.get("artKind") == "catapult"):
									spawnSpriteFx("stone_hit", target.get("x"), (target.get("y") - 6), 0.95, 0.45, 0.45)
									spawnSpriteFx("explosion_small", target.get("x"), (target.get("y") - 8), 0.5, 0.4, 0.45)
								if (item.get("kind") != "building"):
									if ((BT.call(u_3.get("type")) == "Mage") and L.t(st.get("mageElement"))):
										if (st.get("mageElement") == "fire"):
											applyBurn(target, 3.0, (8 + st.get("fireDotBonus")))
											setElemFx(target, "fire")
										elif (st.get("mageElement") == "ice"):
											applySlow(target, 3.0, L.lmax(0.25, (0.55 - st.get("iceSlowBonus"))))
											setElemFx(target, "ice")
										elif (st.get("mageElement") == "wind"):
											setElemFx(target, "wind")
									elif (u_3.get("trait") == "slow_shot"):
										applySlow(target, 2.5, 0.6)
										if L.t(u_3.get("exUnit")):
											setElemFx(target, "ice")
									elif (u_3.get("trait") == "flamer"):
										applyBurn(target, 3.0, 9)
										setElemFx(target, "fire")
									elif (u_3.get("trait") == "stun"):
										applySlow(target, 1.0, 0.05)
									elif (u_3.get("trait") == "lifesteal"):
										applyBurn(target, 2.5, 7)
										u_3["hp"] = L.lmin(u_3.get("maxHp"), (u_3.get("hp") + 8))
									elif ((u_3.get("trait") == "curse") and (item.get("kind") == "unit")):
										target["weakenTimer"] = L.lmax((target.get("weakenTimer") if L.t(target.get("weakenTimer")) else 0), 3.5)
								var ak = (u_3.get("artKind") if L.t(u_3.get("artKind")) else TeamArt.unitKind(u_3.get("type"), u_3.get("trait")))
								if ((ak == "monk") or (not L.t(teamSet(u_3.get("team"))))):
									L.tinsert(World.get("attackLines"), {"x1": u_3.get("x"), "y1": (u_3.get("y") - 6), "x2": target.get("x"), "y2": (target.get("y") - 6), "color": u_3.get("color"), "timer": 0.14})
							if (hits > 0):
								var first = inRange.get(1).get("obj")
								startAttackAnim(u_3, first.get("x"), first.get("y"))
								var kind = (u_3.get("artKind") if L.t(u_3.get("artKind")) else TeamArt.unitKind(u_3.get("type"), u_3.get("trait")))
								if ((kind == "archer") or (BT.call(u_3.get("type")) == "Archer")):
									spawnProjectile("arrow", u_3.get("x"), (u_3.get("y") - 10), first.get("x"), (first.get("y") - 8), 0.22)
									SFX.play("bow")
								elif L.t(u_3.get("projKind")):
									var fx = (u_3.get("facing") if L.t(u_3.get("facing")) else 1)
									var py = (u_3.get("y") - (70 if L.t(u_3.get("isAir")) else 50))
									spawnProjectile(u_3.get("projKind"), (u_3.get("x") + (fx * 20)), py, first.get("x"), (first.get("y") - (50 if L.t(first.get("isAir")) else 24)), 0.22, u_3.get("projTint"))
								elif (kind == "catapult"):
									spawnProjectile("stone", u_3.get("x"), (u_3.get("y") - 20), first.get("x"), (first.get("y") - 4), 0.45)
								elif (BT.call(u_3.get("type")) == "Mage"):
									var mst = getTeamState(u_3.get("team"))
									var el_2 = mst.get("mageElement")
									var pk_3 = ("p_fire" if (el_2 == "fire") else ("p_water" if (el_2 == "ice") else ("p_wind" if (el_2 == "wind") else "p_arcane")))
									var fx_2 = (u_3.get("facing") if L.t(u_3.get("facing")) else 1)
									spawnSpriteFx(("c_fire" if (el_2 == "fire") else ("c_wind" if (el_2 == "wind") else "c_water")), (u_3.get("x") + (fx_2 * 22)), (u_3.get("y") - 64), 0.55, 0.3)
									spawnProjectile(pk_3, (u_3.get("x") + (fx_2 * 22)), (u_3.get("y") - 62), first.get("x"), (first.get("y") - 24), 0.2)
								if ((kind != "archer") and (u_3.get("type") != "Mage")):
									if ((u_3.get("range") if L.t(u_3.get("range")) else 40) < 90):
										SFX.play("sword")
									else:
										SFX.play("hit")
							if ((u_3.get("trait") == "bomber") and (hits > 0)):
								L.tinsert(World.get("areaEffects"), {"x": u_3.get("x"), "y": u_3.get("y"), "radius": 64, "color": {1: 0.91, 2: 0.59, 3: 0.13}, "timer": 0.35, "maxTimer": 0.35})
								spawnSpriteFx("explosion", u_3.get("x"), (u_3.get("y") - 10), 0.6, 0.6)
								u_3["hp"] = 0
								SFX.play("boom", 0.1)
					else:
						moveTowards(u_3, sideX, sideY, dt)
					if (((((((bestDist <= u_3.get("range")) and (u_3.get("range") >= 100)) and (u_3.get("kiteT") <= 0)) and L.t(best.get("range"))) and (best.get("range") < 90)) and (bestDist < (u_3.get("range") * 0.4))) and (not L.t(u_3.get("isAir")))):
						var ddx = (u_3.get("x") - best.get("x"))
						var ddy = (u_3.get("y") - best.get("y"))
						var dd = L.lmax(1, sqrt(((ddx * ddx) + (ddy * ddy))))
						u_3["kiteT"] = 1.4
						moveTowards(u_3, (u_3.get("x") + (L.div(ddx, dd) * 70)), (u_3.get("y") + (L.div(ddy, dd) * 70)), dt)
				else:
					if (baseDist <= (u_3.get("range") + 45)):
						if (u_3.get("atkTimer") <= 0):
							u_3["atkTimer"] = (u_3.get("atkSpeed") * cdMult)
							startAttackAnim(u_3, enemyBase.get("x"), enemyBase.get("y"))
							var akb = (u_3.get("artKind") if L.t(u_3.get("artKind")) else TeamArt.unitKind(u_3.get("type"), u_3.get("trait")))
							if ((akb == "archer") or (BT.call(u_3.get("type")) == "Archer")):
								spawnProjectile("arrow", u_3.get("x"), (u_3.get("y") - 10), enemyBase.get("x"), (enemyBase.get("y") - 20), 0.25)
								SFX.play("bow")
							elif L.t(u_3.get("projKind")):
								spawnProjectile(u_3.get("projKind"), u_3.get("x"), (u_3.get("y") - 50), enemyBase.get("x"), (enemyBase.get("y") - 20), 0.25, u_3.get("projTint"))
							elif (akb == "catapult"):
								spawnProjectile("stone", u_3.get("x"), (u_3.get("y") - 20), enemyBase.get("x"), (enemyBase.get("y") - 10), 0.5)
								spawnSpriteFx("stone_hit", (enemyBase.get("x") + L.random((-20), 20)), (enemyBase.get("y") - 10), 0.7, 0.45, 0.5)
							var baseDmg = (L.floor_((effAtk * 1.8)) if (L.t(isSiege) or (u_3.get("trait") == "bomber")) else effAtk)
							if (u_3.get("team") == "blue"):
								World["redBaseHp"] = L.lmax(0, (World.get("redBaseHp") - baseDmg))
							else:
								World["blueBaseHp"] = L.lmax(0, (World.get("blueBaseHp") - baseDmg))
							addDmgNum((enemyBase.get("x") + L.random((-40), 40)), (enemyBase.get("y") - 70), baseDmg, (u_3.get("team") == "red"), true)
							World["baseHitT"] = (World.get("baseHitT") if L.t(World.get("baseHitT")) else {})
							World.get("baseHitT")[L.k(("red" if (u_3.get("team") == "blue") else "blue"))] = 0.14
							if L.t(isSiege):
								World["shake"] = L.lmax(World.get("shake"), 4)
							if (not L.t(teamSet(u_3.get("team")))):
								L.tinsert(World.get("attackLines"), {"x1": u_3.get("x"), "y1": (u_3.get("y") - 6), "x2": enemyBase.get("x"), "y2": enemyBase.get("y"), "color": {1: 1.0, 2: 0.88, 3: 0.35}, "timer": 0.14})
							if (u_3.get("trait") == "bomber"):
								L.tinsert(World.get("areaEffects"), {"x": u_3.get("x"), "y": u_3.get("y"), "radius": 64, "color": {1: 0.91, 2: 0.59, 3: 0.13}, "timer": 0.35, "maxTimer": 0.35})
								spawnSpriteFx("explosion", u_3.get("x"), (u_3.get("y") - 10), 0.6, 0.6)
								u_3["hp"] = 0
								SFX.play("boom", 0.1)
					else:
						laneMove(u_3, enemyBase, gather, dt)
	cleanupDestroyedBuildings(World.get("blueSlots"), "blue")
	cleanupDestroyedBuildings(World.get("redSlots"), "red")
	var MS = TeamArt.SIZE_MULT
	var us = World.get("units")
	var sepList = {"blue": {}, "red": {}}
	var sepIdx = {"blue": {}, "red": {}}
	var sepRad = {"blue": {}, "red": {}}
	var sepN = {"blue": 0, "red": 0}
	var nUs = L.length(us)
	for i_6 in range(1, int(nUs) + 1):
		var a_3 = us.get(i_6)
		if ((a_3.get("hp") > 0) and (not L.t(a_3.get("isAir")))):
			var tm = a_3.get("team")
			var L1 = sepList.get(L.k(tm))
			if (not L.t(L1)):
				L1 = {}
				sepList[L.k(tm)] = L1
				sepIdx[L.k(tm)] = {}
				sepRad[L.k(tm)] = {}
				sepN[L.k(tm)] = 0
			var n = (sepN.get(L.k(tm)) + 1)
			sepN[L.k(tm)] = n
			L1[L.k(n)] = a_3
			sepIdx.get(L.k(tm))[L.k(n)] = i_6
			var kingBig = ((a_3.get("trait") == "king") and (not ((a_3.get("type") == "King") and ((a_3.get("artKind") == null) or (a_3.get("artKind") == "king")))))
			sepRad.get(L.k(tm))[L.k(n)] = (((24 if L.t(kingBig) else 19) * MS) * (2.0 if L.t(World.get("lanePath")) else 1))
	for tm_2 in L.pairs(sepList):
		var L1_2 = sepList[tm_2]
		var cnt_2 = sepN.get(L.k(tm_2))
		var IX = sepIdx.get(L.k(tm_2))
		var RD = sepRad.get(L.k(tm_2))
		for ii in range(1, int(cnt_2) + 1):
			var a_4 = L1_2.get(ii)
			var ra = RD.get(ii)
			for jj in range((ii + 1), int(cnt_2) + 1):
				var b = L1_2.get(jj)
				var j = IX.get(jj)
				var SEP = ((ra + RD.get(jj)) * 0.5)
				var dx_2 = (b.get("x") - a_4.get("x"))
				var dy_2 = (b.get("y") - a_4.get("y"))
				var d2 = ((dx_2 * dx_2) + (dy_2 * dy_2))
				if (d2 < (SEP * SEP)):
					var d_5 = sqrt(d2)
					if (d_5 < 0.01):
						var __a230 = 0
						var __a231 = (1 if (L.mod(j, 2) == 0) else (-1))
						var __a232 = 1
						dx_2 = __a230
						dy_2 = __a231
						d_5 = __a232
					var push = (((L.lmin(2.5, ((SEP - d_5) * 0.5)) * dt) * 30) * 0.6)
					var px = (L.div(dx_2, d_5) * push)
					var py_2 = ((L.div(dy_2, d_5) * push) * 0.6)
					var ma = 1
					var mb_2 = 1
					if L.t(World.get("lanePath")):
						var now = LOV.timer_getTime()
						var ea = (((now - a_4.get("engagedAt")) < 0.4) if L.t(a_4.get("engagedAt")) else a_4.get("engagedAt"))
						var eb = (((now - b.get("engagedAt")) < 0.4) if L.t(b.get("engagedAt")) else b.get("engagedAt"))
						if (L.t(ea) and L.t(eb)):
							var __a233 = 0
							var __a234 = 0
							ma = __a233
							mb_2 = __a234
						elif L.t(ea):
							var __a235 = 0
							var __a236 = 2
							ma = __a235
							mb_2 = __a236
						elif L.t(eb):
							var __a237 = 2
							var __a238 = 0
							ma = __a237
							mb_2 = __a238
						else:
							var wa = UnitCatalog.sizeOf(a_4.get("type"))
							var wb = UnitCatalog.sizeOf(b.get("type"))
							var __a239 = L.div((2 * wb), (wa + wb))
							var __a240 = L.div((2 * wa), (wa + wb))
							ma = __a239
							mb_2 = __a240
					if ((mb_2 > 0) and (not L.t(isBlockedByObstacle((b.get("x") + (px * mb_2)), (b.get("y") + (py_2 * mb_2)), 8)))):
						var __a241 = (b.get("x") + (px * mb_2))
						var __a242 = (b.get("y") + (py_2 * mb_2))
						b["x"] = __a241
						b["y"] = __a242
					if ((ma > 0) and (not L.t(isBlockedByObstacle((a_4.get("x") - (px * ma)), (a_4.get("y") - (py_2 * ma)), 8)))):
						var __a243 = (a_4.get("x") - (px * ma))
						var __a244 = (a_4.get("y") - (py_2 * ma))
						a_4["x"] = __a243
						a_4["y"] = __a244
	for i_7 in L.irange(L.length(World.get("units")), 1, (-1)):
		var du = World.get("units").get(L.k(i_7))
		if (du.get("hp") <= 0):
			if (du.get("trait") == "death_nova"):
				var __it245 = World.get("units")
				for _u_22 in L.ipairs(__it245):
					var other_2 = __it245[_u_22]
					if (((other_2.get("team") != du.get("team")) and (other_2.get("hp") > 0)) and (distBetween(du.get("x"), du.get("y"), other_2.get("x"), other_2.get("y")) <= 92)):
						other_2["hp"] = (other_2.get("hp") - 32)
				L.tinsert(World.get("areaEffects"), {"x": du.get("x"), "y": du.get("y"), "radius": 92, "color": {1: 0.56, 2: 0.87, 3: 0.39}, "timer": 0.4, "maxTimer": 0.4})
			SFX.play("death", null, (1.0 if (du.get("team") == "red") else 0.7))
			if (PxFx.count("poof") < 8):
				PxFx.spawn("poof", du.get("x"), (du.get("y") + 4), 1.1)
			if (du.get("team") == "red"):
				var kg = (HB().get("killGold") if L.t(HB().get("killGold")) else 0)
				if (kg > 0):
					World["blueGold"] = (World.get("blueGold") + kg)
			spawnSpriteFx("dead", du.get("x"), (du.get("y") - 6), ((0.55 * TeamArt.SIZE_MULT) * 0.7), 1.1)
			if (du.get("type") == "King"):
				spawnPopup(du.get("x"), (du.get("y") - 40), ("아군 영웅 전사!" if (du.get("team") == "blue") else "적 영웅 쓰러짐!"), {1: 0.98, 2: 0.81, 3: 0.33})
				if (du.get("heroAura") == "soul"):
					var __it246 = World.get("units")
					for _u_23 in L.ipairs(__it246):
						var sk = __it246[_u_23]
						if (((sk.get("team") == du.get("team")) and L.t(sk.get("isSummon"))) and (sk.get("hp") > 0)):
							sk["hp"] = 0
							addSummonFx(sk.get("x"), (sk.get("y") + 14), 26, 0.8)
			if ((not L.t(du.get("isSummon"))) and L.t(World.get("spawnEnabled"))):
				var __it247 = World.get("units")
				for _u_24 in L.ipairs(__it247):
					var nk = __it247[_u_24]
					if (((((nk.get("heroAura") == "soul") and (nk.get("hp") > 0)) and (nk.get("team") != du.get("team"))) and (distBetween(nk.get("x"), nk.get("y"), du.get("x"), du.get("y")) <= 170)) and (L.random() < 0.2)):
						var alive = 0
						var __it248 = World.get("units")
						for _u_25 in L.ipairs(__it248):
							var q = __it248[_u_25]
							if (((q.get("team") == nk.get("team")) and L.t(q.get("isSummon"))) and (q.get("hp") > 0)):
								alive = (alive + 1)
						if (alive < 3):
							spawnUnit(nk.get("team"), "Knight", du.get("x"), du.get("y"), null, true)
							var sk_2 = World.get("units").get(L.length(World.get("units")))
							sk_2["lifeTimer"] = 15
							riseSkeleton(sk_2)
							addSummonFx(du.get("x"), (du.get("y") + 14), 34, 1.2)
							sk_2["hp"] = L.floor_((sk_2.get("hp") * 0.6))
							sk_2["maxHp"] = sk_2.get("hp")
							sk_2["atk"] = L.floor_((sk_2.get("atk") * 0.7))
						break
			L.tremove(World.get("units"), i_7)
	for i_8 in L.irange(L.length(World.get("workers")), 1, (-1)):
		if (World.get("workers").get(L.k(i_8)).get("hp") <= 0):
			var dw = World.get("workers").get(L.k(i_8))
			L.tremove(World.get("workers"), i_8)
			spawnSpriteFx("dead", dw.get("x"), (dw.get("y") - 4), 0.45, 1.0)
			spawnPopup(dw.get("x"), (dw.get("y") - 25), ("일꾼 사망 (" + L.tostring(World.get("WORKER_RESPAWN_DELAY")) + "초 후 복귀)"), {1: 1, 2: 0.45, 3: 0.45})
			if L.t(World.get("spawnEnabled")):
				var q_2 = getWorkerQueue(dw.get("team"))
				var aliveNow = countAliveWorkers(dw.get("team"))
				if ((aliveNow + L.length(q_2)) < maxWorkers(dw.get("team"))):
					L.tinsert(q_2, World.get("WORKER_RESPAWN_DELAY"))
	if (World.get("redBaseHp") <= 0):
		beginMatchEnd("BLUE")
	elif (World.get("blueBaseHp") <= 0):
		beginMatchEnd("RED")
	elif (not L.t(World.get("spawnEnabled"))):
		var bLeft = countUnits("blue")
		var rLeft = countUnits("red")
		if ((rLeft <= 0) and (bLeft > 0)):
			beginMatchEnd("BLUE")
		elif ((bLeft <= 0) and (rLeft > 0)):
			beginMatchEnd("RED")
		elif ((rLeft <= 0) and (bLeft <= 0)):
			beginMatchEnd(("BLUE" if (World.get("blueBaseHp") >= World.get("redBaseHp")) else "RED"))
	for i_9 in L.irange(L.length(World.get("attackLines")), 1, (-1)):
		World.get("attackLines").get(L.k(i_9))["timer"] = (World.get("attackLines").get(L.k(i_9)).get("timer") - dt)
		if (World.get("attackLines").get(L.k(i_9)).get("timer") <= 0):
			L.tremove(World.get("attackLines"), i_9)
	for i_10 in L.irange(L.length(World.get("areaEffects")), 1, (-1)):
		World.get("areaEffects").get(L.k(i_10))["timer"] = (World.get("areaEffects").get(L.k(i_10)).get("timer") - dt)
		if (World.get("areaEffects").get(L.k(i_10)).get("timer") <= 0):
			L.tremove(World.get("areaEffects"), i_10)
	for i_11 in L.irange(L.length(World.get("popups")), 1, (-1)):
		var p = World.get("popups").get(L.k(i_11))
		p["y"] = (p.get("y") - (35 * dt))
		p["timer"] = (p.get("timer") - dt)
		if (p.get("timer") <= 0):
			L.tremove(World.get("popups"), i_11)
	var __it249 = (World.get("sheep") if L.t(World.get("sheep")) else {})
	for _u_26 in L.ipairs(__it249):
		var sh = __it249[_u_26]
		sh["t"] = (sh.get("t") - dt)
		if (sh.get("state") == "move"):
			var dx_3 = (sh.get("tx") - sh.get("x"))
			var dy_3 = (sh.get("ty") - sh.get("y"))
			var d_6 = sqrt(((dx_3 * dx_3) + (dy_3 * dy_3)))
			if ((d_6 < 2) or (sh.get("t") <= 0)):
				sh["state"] = ("grass" if (L.random() < 0.5) else "idle")
				sh["t"] = (2 + (L.random() * 3))
			else:
				sh["x"] = (sh.get("x") + ((L.div(dx_3, d_6) * 18) * dt))
				sh["y"] = (sh.get("y") + ((L.div(dy_3, d_6) * 18) * dt))
				sh["facing"] = (1 if (dx_3 > 0) else (-1))
		elif (sh.get("t") <= 0):
			sh["state"] = "move"
			sh["t"] = 3
			sh["tx"] = (sh.get("hx") + L.random((-40), 40))
			sh["ty"] = (sh.get("hy") + L.random((-20), 20))
	var __it250 = (World.get("clouds") if L.t(World.get("clouds")) else {})
	for _u_27 in L.ipairs(__it250):
		var c_2 = __it250[_u_27]
		c_2["x"] = (c_2.get("x") + (c_2.get("v") * rawDt))
		if (c_2.get("x") > (World.get("mapW") + 100)):
			c_2["x"] = (-420)
			c_2["y"] = L.random(80, (World.get("mapH") - 160))
	for i_12 in L.irange(L.length(World.get("projectiles")), 1, (-1)):
		var p_2 = World.get("projectiles").get(L.k(i_12))
		p_2["t"] = (p_2.get("t") + dt)
		if (p_2.get("t") >= p_2.get("dur")):
			L.tremove(World.get("projectiles"), i_12)
	for i_13 in L.irange(L.length(World.get("spriteFx")), 1, (-1)):
		var e = World.get("spriteFx").get(L.k(i_13))
		e["t"] = (e.get("t") + dt)
		if (e.get("t") >= e.get("dur")):
			L.tremove(World.get("spriteFx"), i_13)
	World["summonFx"] = (World.get("summonFx") if L.t(World.get("summonFx")) else {})
	for i_14 in L.irange(L.length(World.get("summonFx")), 1, (-1)):
		var e_2 = World.get("summonFx").get(L.k(i_14))
		e_2["t"] = (e_2.get("t") + dt)
		if (e_2.get("t") >= e_2.get("dur")):
			L.tremove(World.get("summonFx"), i_14)
	obsGrid["on"] = false

func variantAt(x = null, y = null, n = null, _x1 = null, _x2 = null, _x3 = null):
	return (L.mod(L.floor_(((x * 7) + (y * 13))), n) + 1)

func drawRock(r = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	if (L.t(sh) and (L.length(sh.get("rocks")) > 0)):
		var img = sh.get("rocks").get(L.k(variantAt(r.get("x"), r.get("y"), L.length(sh.get("rocks")))))
		LG.setColor(1, 1, 1)
		LG.draw(img, r.get("x"), r.get("y"), 0, 0.9, 0.9, L.div(img.getWidth(), 2), (L.div(img.getHeight(), 2) + 4))
	elif L.t(Assets.get("rockImg")):
		LG.setColor(1, 1, 1)
		LG.draw(Assets.get("rockImg"), r.get("x"), r.get("y"), 0, 0.7, 0.7, L.div(Assets.get("rockImg").getWidth(), 2), L.div(Assets.get("rockImg").getHeight(), 2))
	else:
		LG.setColor(0.48, 0.5, 0.53)
		LG.ellipse("fill", r.get("x"), r.get("y"), 14, 10)

func drawBush(b = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	if (L.t(sh) and (L.length(sh.get("bushes")) > 0)):
		var bu = sh.get("bushes").get(L.k(variantAt(b.get("x"), b.get("y"), L.length(sh.get("bushes")))))
		LG.setColor(1, 1, 1)
		var n = L.length(bu.get("quads"))
		var idx = (L.mod(L.floor_(((LOV.timer_getTime() + (L.mod(b.get("x"), 11) * 0.21)) * 6)), n) + 1)
		LG.draw(bu.get("img"), bu.get("quads").get(L.k(idx)), b.get("x"), b.get("y"), 0, 0.5, 0.5, L.div(bu.get("size"), 2), L.div(bu.get("size"), 2))
	elif L.t(Assets.get("bushImg")):
		LG.setColor(1, 1, 1)
		LG.draw(Assets.get("bushImg"), b.get("x"), b.get("y"), 0, 0.7, 0.7, L.div(Assets.get("bushImg").getWidth(), 2), L.div(Assets.get("bushImg").getHeight(), 2))
	else:
		LG.setColor(0.2, 0.47, 0.2)
		LG.circle("fill", b.get("x"), b.get("y"), 12)

func drawPond(p = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	LG.setColor(0.32, 0.64, 0.73)
	if (L.t(sh) and L.t(sh.get("water"))):
		LG.setColor(1, 1, 1)
		var __lf251 = func(_x1 = null, _x2 = null, _x3 = null):
			LG.rectangle("fill", p.get("x"), p.get("y"), p.get("w"), p.get("h"), 22)
		LG.stencil(__lf251, "replace", 1)
		LG.setStencilTest("greater", 0)
		for yy in L.irange(p.get("y"), (p.get("y") + p.get("h")), 64):
			for xx in L.irange(p.get("x"), (p.get("x") + p.get("w")), 64):
				LG.draw(sh.get("water"), xx, yy)
		LG.setStencilTest()
	else:
		LG.rectangle("fill", p.get("x"), p.get("y"), p.get("w"), p.get("h"), 22)
	LG.setLineWidth(5)
	LG.setColor(0.88, 0.82, 0.55, 0.9)
	LG.rectangle("line", (p.get("x") - 2), (p.get("y") - 2), (p.get("w") + 4), (p.get("h") + 4), 24)
	LG.setLineWidth(2)
	LG.setColor(0.88, 0.97, 0.92, 0.75)
	var wob = (sin((LOV.timer_getTime() * 2)) * 1.5)
	LG.rectangle("line", ((p.get("x") + 4) + wob), (p.get("y") + 4), ((p.get("w") - 8) - (wob * 2)), (p.get("h") - 8), 18)
	LG.setLineWidth(1)
	if (L.t(sh) and (L.length(sh.get("waterRocks")) > 0)):
		var wr = sh.get("waterRocks").get(L.k(variantAt(p.get("x"), p.get("y"), L.length(sh.get("waterRocks")))))
		var idx = (L.mod(L.floor_((LOV.timer_getTime() * 6)), L.length(wr.get("quads"))) + 1)
		LG.setColor(1, 1, 1)
		LG.draw(wr.get("img"), wr.get("quads").get(L.k(idx)), (p.get("x") + (p.get("w") * 0.25)), (p.get("y") + (p.get("h") * 0.6)), 0, 1, 1, L.div(wr.get("size"), 2), L.div(wr.get("size"), 2))
		if (p.get("w") > 150):
			LG.draw(wr.get("img"), wr.get("quads").get(L.k((L.mod((idx + 3), L.length(wr.get("quads"))) + 1))), (p.get("x") + (p.get("w") * 0.75)), (p.get("y") + (p.get("h") * 0.35)), 0, 0.8, 0.8, L.div(wr.get("size"), 2), L.div(wr.get("size"), 2))

func drawDeco(d = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	var dd = (sh.get("decos").get(L.k(d.get("kind"))) if (L.t(sh) and L.t(sh.get("decos"))) else (sh.get("decos") if L.t(sh) else sh))
	if (not L.t(dd)):
		return
	LG.setColor(1, 1, 1)
	var bob = ((sin(((LOV.timer_getTime() * 3) + d.get("x"))) * 2) if (d.get("kind") == "duck") else 0)
	var sc = (0.6 if (((d.get("kind") == "stump") or (d.get("kind") == "scarecrow")) or L.t(L.sfind(d.get("kind"), "^sign")[0])) else 0.8)
	LG.draw(dd.get("img"), d.get("x"), (d.get("y") + bob), 0, sc, sc, L.div(dd.get("img").getWidth(), 2), dd.get("footY"))

func drawSheep(s = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	var a = ((sh.get("sheep").get(L.k(s.get("state"))) if L.t(sh.get("sheep").get(L.k(s.get("state")))) else sh.get("sheep").get("idle")) if (L.t(sh) and L.t(sh.get("sheep"))) else (sh.get("sheep") if L.t(sh) else sh))
	if (not L.t(a)):
		return
	LG.setColor(0, 0, 0, 0.18)
	LG.ellipse("fill", s.get("x"), (s.get("y") + 2), 14, 4)
	LG.setColor(1, 1, 1)
	TeamArt.drawAnim(a, s.get("x"), (s.get("y") + 4), (s.get("facing") if L.t(s.get("facing")) else 1), 0.5, (LOV.timer_getTime() + s.get("seed")), (10 if (s.get("state") == "move") else 7))

func initWeather(_x1 = null, _x2 = null, _x3 = null):
	var w = (World.get("weather") if L.t(World.get("weather")) else "clear")
	var n = (((((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow"))) if L.t(((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow")))) else (320 if (w == "blizzard") else (w == "blizzard"))) if L.t((((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow"))) if L.t(((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow")))) else (320 if (w == "blizzard") else (w == "blizzard")))) else (40 if (w == "leaves") else (w == "leaves"))) if L.t(((((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow"))) if L.t(((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow")))) else (320 if (w == "blizzard") else (w == "blizzard"))) if L.t((((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow"))) if L.t(((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((230 if (w == "rain") else (330 if (w == "thunderrain") else (w == "thunderrain")))) else (150 if (w == "snow") else (w == "snow")))) else (320 if (w == "blizzard") else (w == "blizzard")))) else (40 if (w == "leaves") else (w == "leaves")))) else 0)
	var P = {}
	for i in range(1, int(n) + 1):
		P[i] = {"x": (L.random() * (BattleW + 200)), "y": (L.random() * BattleH), "s": (0.5 + L.random()), "ph": (L.random() * 6.28)}
	World["weatherFx"] = {"p": P, "flash": 0, "bolt": null, "nextBolt": (2 + (L.random() * 3)), "puddles": {}, "t": 0}
	if ((w == "rain") or (w == "thunderrain")):
		for i_2 in range(1, int(16) + 1):
			L.tinsert(World.get("weatherFx").get("puddles"), {"x": L.random(80, (World.get("mapW") - 80)), "y": L.random(120, (World.get("mapH") - 60)), "w": L.random(26, 62)})

func updateWeather(dt = null, _x1 = null, _x2 = null, _x3 = null):
	var W = World.get("weatherFx")
	if (not L.t(W)):
		return
	var w = World.get("weather")
	W["t"] = (W.get("t") + dt)
	var __it252 = W.get("p")
	for _u in L.ipairs(__it252):
		var p = __it252[_u]
		if ((w == "rain") or (w == "thunderrain")):
			p["y"] = (p.get("y") + ((1000 * dt) * p.get("s")))
			p["x"] = (p.get("x") - ((170 * dt) * p.get("s")))
		elif (w == "snow"):
			p["y"] = (p.get("y") + ((42 * dt) * p.get("s")))
			p["x"] = (p.get("x") + ((sin(((W.get("t") * 1.5) + p.get("ph"))) * 22) * dt))
		elif (w == "blizzard"):
			p["y"] = (p.get("y") + ((120 * dt) * p.get("s")))
			p["x"] = (p.get("x") - ((280 * dt) * p.get("s")))
		elif (w == "leaves"):
			p["y"] = (p.get("y") + ((40 * dt) * p.get("s")))
			p["x"] = ((p.get("x") + ((95 * dt) * p.get("s"))) + ((sin(((W.get("t") * 2) + p.get("ph"))) * 30) * dt))
		if (p.get("y") > (BattleH + 10)):
			p["y"] = (-10)
			p["x"] = (L.random() * (BattleW + 200))
		if (p.get("x") < (-30)):
			p["x"] = (BattleW + 20)
		elif (p.get("x") > (BattleW + 220)):
			p["x"] = (-20)
	if ((w == "lightning") or (w == "thunderrain")):
		W["nextBolt"] = (W.get("nextBolt") - dt)
		if (W.get("nextBolt") <= 0):
			W["nextBolt"] = ((2.5 + (L.random() * 3.5)) if (w == "thunderrain") else (3 + (L.random() * 4)))
			var gx = L.random(120, (World.get("mapW") - 120))
			var gy = L.random(150, (World.get("mapH") - 70))
			var pts = {}
			var x = (gx + L.random((-80), 80))
			var y = 0
			L.tinsert(pts, {1: x, 2: y})
			while (y < (gy - 10)):
				y = L.lmin(gy, (y + L.random(30, 60)))
				x = (x + L.random((-30), 30))
				L.tinsert(pts, {1: x, 2: y})
			L.tinsert(pts, {1: gx, 2: gy})
			W["bolt"] = {"pts": pts, "t": 0.24, "gx": gx, "gy": gy}
			W["flash"] = 0.35
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 6)
			spawnSpriteFx("explosion_small", gx, (gy - 10), 0.9, 0.5)
			spawnSpriteFx("fire2", gx, (gy - 4), 0.8, 1.0, 0.1)
			SFX.play("boom", 0.25)
	if L.t(W.get("bolt")):
		W.get("bolt")["t"] = (W.get("bolt").get("t") - dt)
		if (W.get("bolt").get("t") <= 0):
			W["bolt"] = null
	if (W.get("flash") > 0):
		W["flash"] = L.lmax(0, (W.get("flash") - dt))

func drawWeatherGround(_x1 = null, _x2 = null, _x3 = null):
	var w = World.get("weather")
	if ((w == "snow") or (w == "blizzard")):
		LG.setColor(0.95, 0.95, 0.94, (0.46 if (w == "blizzard") else 0.38))
		LG.rectangle("fill", 0, 0, World.get("mapW"), World.get("mapH"))
		for i in range(1, int(46) + 1):
			var x = L.mod((i * 173), World.get("mapW"))
			var y = (90 + L.mod((i * 97), (World.get("mapH") - 120)))
			LG.setColor(1, 1, 1, 0.6)
			LG.ellipse("fill", x, y, (16 + (L.mod(i, 5) * 7)), (5 + (L.mod(i, 3) * 2)))
	elif ((w == "rain") or (w == "thunderrain")):
		var W = World.get("weatherFx")
		var now = LOV.timer_getTime()
		var __it253 = (W.get("puddles") if L.t(W) else {})
		for _u in L.ipairs(__it253):
			var p = __it253[_u]
			LG.setColor(0.23, 0.43, 0.63, 0.38)
			LG.ellipse("fill", p.get("x"), p.get("y"), p.get("w"), (p.get("w") * 0.32))
			var r = L.mod(((now * 1.3) + (p.get("x") * 0.01)), 1)
			LG.setColor(0.82, 0.91, 0.94, (0.55 * (1 - r)))
			LG.ellipse("line", (p.get("x") + (p.get("w") * 0.25)), p.get("y"), (4 + (r * 16)), ((4 + (r * 16)) * 0.35))

func drawWeatherWorld(_x1 = null, _x2 = null, _x3 = null):
	var W = World.get("weatherFx")
	if (not (L.t(W) and L.t(W.get("bolt")))):
		return
	var a = L.lmax(0, L.div(W.get("bolt").get("t"), 0.24))
	var pts = W.get("bolt").get("pts")
	LG.setBlendMode("add")
	for pass_ in range(1, int(2) + 1):
		if (pass_ == 1):
			LG.setColor(0.42, 0.64, 1.0, (0.6 * a))
			LG.setLineWidth(16)
		else:
			LG.setColor(1, 1, 1, a)
			LG.setLineWidth(5)
		for i in range(1, int((L.length(pts) - 1)) + 1):
			LG.line(pts.get(i).get(1), pts.get(i).get(2), pts.get((i + 1)).get(1), pts.get((i + 1)).get(2))
	LG.setLineWidth(1)
	LG.setColor(1.0, 0.98, 0.7, (0.5 * a))
	LG.circle("fill", W.get("bolt").get("gx"), W.get("bolt").get("gy"), 34)
	LG.setBlendMode("alpha")

func drawWeatherScreen(_x1 = null, _x2 = null, _x3 = null):
	var W = World.get("weatherFx")
	if (not L.t(W)):
		return
	var w = World.get("weather")
	var dark = ((((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain")))) else (0.26 if (w == "lightning") else (w == "lightning"))) if L.t(((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain")))) else (0.26 if (w == "lightning") else (w == "lightning")))) else (0.06 if (w == "blizzard") else (w == "blizzard"))) if L.t((((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain")))) else (0.26 if (w == "lightning") else (w == "lightning"))) if L.t(((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain"))) if L.t((0.16 if (w == "rain") else (0.3 if (w == "thunderrain") else (w == "thunderrain")))) else (0.26 if (w == "lightning") else (w == "lightning")))) else (0.06 if (w == "blizzard") else (w == "blizzard")))) else 0)
	if (dark > 0):
		LG.setColor(0.08, 0.1, 0.2, dark)
		LG.rectangle("fill", 0, 0, BattleW, BattleH)
	if ((w == "rain") or (w == "thunderrain")):
		LG.setLineWidth(2)
		LG.setColor(0.8, 0.83, 0.88, 0.5)
		var __it254 = W.get("p")
		for _u in L.ipairs(__it254):
			var p = __it254[_u]
			LG.line(p.get("x"), p.get("y"), (p.get("x") - (7 * p.get("s"))), (p.get("y") + (22 * p.get("s"))))
		LG.setLineWidth(1)
		LG.setColor(0.89, 0.91, 0.93, 0.6)
		for i in range(1, int(22) + 1):
			LG.ellipse("line", L.random(0, BattleW), L.random(100, BattleH), 5, 1.6)
	elif ((w == "snow") or (w == "blizzard")):
		LG.setColor(1, 1, 1, 0.92)
		var __it255 = W.get("p")
		for _u_2 in L.ipairs(__it255):
			var p_2 = __it255[_u_2]
			var s = (2 + (p_2.get("s") * 2.2))
			LG.rectangle("fill", p_2.get("x"), p_2.get("y"), s, s)
		if (w == "blizzard"):
			LG.setColor(0.93, 0.94, 0.94, 0.14)
			LG.rectangle("fill", 0, 0, BattleW, BattleH)
	elif (w == "leaves"):
		var __it256 = W.get("p")
		for i_2 in L.ipairs(__it256):
			var p_3 = __it256[i_2]
			var c = ({1: 0.95, 2: 0.55, 3: 0.15} if (L.mod(i_2, 3) == 0) else ({1: 0.85, 2: 0.3, 3: 0.15} if (L.mod(i_2, 3) == 1) else {1: 0.95, 2: 0.8, 3: 0.25}))
			LG.setColor(c.get(1), c.get(2), c.get(3), 0.92)
			var r = ((W.get("t") * 2) + p_3.get("ph"))
			var cx = (cos(r) * 5)
			var cy = (sin(r) * 2.5)
			LG.polygon("fill", (p_3.get("x") - cx), (p_3.get("y") - cy), (p_3.get("x") - cy), (p_3.get("y") + (cx * 0.5)), (p_3.get("x") + cx), (p_3.get("y") + cy), (p_3.get("x") + cy), (p_3.get("y") - (cx * 0.5)))
	if (W.get("flash") > 0):
		LG.setColor(1, 1, 1, L.lmin(0.75, (W.get("flash") * 2.2)))
		LG.rectangle("fill", 0, 0, BattleW, BattleH)

func playerPower(_x1 = null, _x2 = null, _x3 = null):
	var sum = 0
	var n = 0
	var __it257 = (Account.get("unitProgress") if L.t(Account.get("unitProgress")) else {})
	for _u in L.pairs(__it257):
		var p = __it257[_u]
		sum = (sum + ((p.get("level") if L.t(p.get("level")) else 1) - 1))
		n = (n + 1)
	var ul = (L.div(sum, n) if (n > 0) else 0)
	return ((((Account.get("heroLevel") if L.t(Account.get("heroLevel")) else 1) - 1) * 0.5) + (ul * 0.8))

func nextMatchStrong(_x1 = null, _x2 = null, _x3 = null):
	Account["matchQueue"] = (Account.get("matchQueue") if L.t(Account.get("matchQueue")) else {})
	if (L.length(Account.get("matchQueue")) == 0):
		var q = {1: false, 2: false, 3: false, 4: true, 5: true}
		for i in L.irange(L.length(q), 2, (-1)):
			var j = L.random(1, i)
			var __a258 = q.get(L.k(j))
			var __a259 = q.get(L.k(i))
			q[L.k(i)] = __a258
			q[L.k(j)] = __a259
		Account["matchQueue"] = q
	var v = L.tremove(Account.get("matchQueue"), 1)
	SaveSystem.markDirty()
	return v

func inList(lst = null, v = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(lst):
		var x = lst[_u]
		if (x == v):
			return true
	return false

func pushRecent(lst = null, v = null, maxN = null, _x1 = null, _x2 = null, _x3 = null):
	L.tinsert(lst, v)
	while (L.length(lst) > maxN):
		L.tremove(lst, 1)

func pickOpponent(strong = null, _x1 = null, _x2 = null, _x3 = null):
	var r = L.random(1, 100)
	var acc = 0
	var pick = MATCH_LANG.get(1)
	for _u in L.ipairs(MATCH_LANG):
		var L_ = MATCH_LANG[_u]
		acc = (acc + L_.get(2))
		if (r <= acc):
			pick = L_
			break
	var list = MatchNames.DATA.get(L.k(pick.get(1)))
	var oname = list.get(L.k(L.random(1, L.length(list))))
	for _u_2 in range(1, int(30) + 1):
		if (not L.t(inList(recentOppNames, oname))):
			break
		oname = list.get(L.k(L.random(1, L.length(list))))
	pushRecent(recentOppNames, oname, 20)
	var faces = LobbyUI.FACE_IDS
	var face = faces.get(L.k(L.random(1, L.length(faces))))
	for _u_3 in range(1, int(20) + 1):
		if (not L.t(inList(recentOppFaces, face))):
			break
		face = faces.get(L.k(L.random(1, L.length(faces))))
	pushRecent(recentOppFaces, face, 3)
	var p = L.floor_((playerPower() + 0.5))
	var relief = ((not L.t(strong)) and ((Account.get("lossStreak") if L.t(Account.get("lossStreak")) else 0) >= 2))
	var tier = ((p + L.random(0, 1)) if L.t(strong) else L.lmax(0, ((p - L.random(0, 1)) - (2 if L.t(relief) else 0))))
	var lvl = L.lmax(1, ((Account.get("level") if L.t(Account.get("level")) else 1) + (L.random(1, 4) if L.t(strong) else L.random((-2), 1))))
	var mapIndex = (L.random(5, 10) if L.t(strong) else L.random(1, 7))
	if L.t(StageMaps.TEST_ONLY):
		if (L.t(strong) and (L.random() < 0.6)):
			mapIndex = StageMaps.HARD_MAPS.get(L.k(L.random(1, L.length(StageMaps.HARD_MAPS))))
		else:
			mapIndex = StageMaps.TEST_MAPS.get(L.k(L.random(1, L.length(StageMaps.TEST_MAPS))))
	if L.t(World.get("forceMap")):
		mapIndex = World.get("forceMap")
	var skins = LobbyUI.SKINS
	return {"name": oname, "country": pick.get(3), "level": lvl, "tier": tier, "strong": strong, "relief": relief, "mapIndex": mapIndex, "wins": ((lvl * 3) + L.random(2, 40)), "color": null, "skin": face, "vp": L.lmax(0, ((Account.get("vp") if L.t(Account.get("vp")) else 0) + L.random((-40), (90 if L.t(strong) else 40))))}

func startMatching(_x1 = null, _x2 = null, _x3 = null):
	if L.t(UI.get("matching")):
		return
	var nUnits = CardDeck.count(Account)
	if (not L.t(BattleDeck.isComplete(Account, nUnits))):
		LobbyUI.toast(("덱을 완성하세요 (" + L.tostring(BattleDeck.missingText(Account, nUnits)) + ")"))
		SFX.play("error")
		Haptics.play("lose")
		DeckView.open(LOV.timer_getTime())
		return
	UI["matching"] = {"t": 0, "dur": (2.8 + (L.random() * 2.6)), "found": null, "foundT": 0, "shown": "?", "flick": 0, "tip": L.random(1, L.length(MATCH_TIPS))}
	SFX.play("click")

func updateMatching(dt = null, _x1 = null, _x2 = null, _x3 = null):
	var m = UI.get("matching")
	if (not L.t(m)):
		return
	m["t"] = (m.get("t") + dt)
	if (not L.t(m.get("found"))):
		m["flick"] = (m.get("flick") - dt)
		if (m.get("flick") <= 0):
			m["flick"] = 0.08
			var L_ = MATCH_LANG.get(L.k(L.random(1, L.length(MATCH_LANG))))
			var lst = MatchNames.DATA.get(L.k(L_.get(1)))
			m["shown"] = lst.get(L.k(L.random(1, L.length(lst))))
		if (L.floor_(L.div(m.get("t"), 1.6)) != L.floor_(L.div((m.get("t") - dt), 1.6))):
			m["tip"] = (L.mod(m.get("tip"), L.length(MATCH_TIPS)) + 1)
		if (m.get("t") >= m.get("dur")):
			var wantStrong = nextMatchStrong()
			if (L.t(newbieMatch()) or ((Account.get("lossStreak") if L.t(Account.get("lossStreak")) else 0) >= 2)):
				wantStrong = false
			m["found"] = pickOpponent(wantStrong)
			m.get("found")["color"] = TeamArt.enemyColorFor((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"), L.random(1, 4))
			var turn = (L.mod((Account.get("raceTurn") if L.t(Account.get("raceTurn")) else 0), 2) + 1)
			if (turn == 1):
				m.get("found")["race"] = "goblin"
			else:
				m.get("found")["race"] = "skeleton"
			var smap = StageMaps.load_((m.get("found").get("mapIndex") if L.t(m.get("found").get("mapIndex")) else 1))
			if (L.t(smap) and L.t(smap.get("enemyRace"))):
				m.get("found")["race"] = smap.get("enemyRace")
			m["foundT"] = 0
			SFX.play("coin")
	else:
		var before = m.get("foundT")
		m["foundT"] = (m.get("foundT") + dt)
		if ((before < 0.7) and (m.get("foundT") >= 0.7)):
			Haptics.play("towerDown")
			SFX.play("boom")
		if (m.get("foundT") >= 2.4):
			World["opponent"] = m.get("found")
			UI["matching"] = null
			resetGame("prep")

func drawClouds(_x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	if (not (L.t(sh) and (L.length(sh.get("clouds")) > 0))):
		return
	var hard = ((World.get("mapInfo").get("difficulty") == "hard") if L.t(World.get("mapInfo")) else World.get("mapInfo"))
	var __it260 = (World.get("clouds") if L.t(World.get("clouds")) else {})
	for _u in L.ipairs(__it260):
		var c = __it260[_u]
		var img = sh.get("clouds").get(L.k((L.mod((c.get("kind") - 1), L.length(sh.get("clouds"))) + 1)))
		LG.setColor(1, 1, 1, (0.88 if L.t(hard) else 0.7))
		World_uprightBegin(c.get("x"), c.get("y"))
		LG.draw(img, c.get("x"), c.get("y"), 0, c.get("s"), c.get("s"), L.div(img.getWidth(), 2), L.div(img.getHeight(), 2))
		World_uprightEnd()

func drawGround(_x1 = null, _x2 = null, _x3 = null):
	if (L.t(World.get("viewRot")) and L.t(World.get("bgPortrait"))):
		if (bgImageCache.get(L.k(World.get("bgPortrait"))) == null):
			var im = false
			if L.t(LOV.filesystem_getInfo(World.get("bgPortrait"))):
				var __m = L.pcall(Callable(LG, "newImage"), [World.get("bgPortrait")])
				var ok = __m[0] if __m.size() > 0 else null
				var i = __m[1] if __m.size() > 1 else null
				if L.t(ok):
					i.setFilter("nearest", "nearest")
					im = i
			bgImageCache[L.k(World.get("bgPortrait"))] = im
		var pim = bgImageCache.get(L.k(World.get("bgPortrait")))
		if (L.t(pim) and L.t(World.get("bgDotBottom"))):
			var k = L.div(World.get("mapH"), pim.getWidth())
			LG.setColor(1, 1, 1)
			LG.draw(pim, (World.get("bgDotBottom") * k), 0, L.div(PI, 2), k, k)
			return true
		if L.t(pim):
			LG.setColor(1, 1, 1)
			LG.draw(pim, World.get("mapW"), 0, L.div(PI, 2), L.div(World.get("mapH"), pim.getWidth()), L.div(World.get("mapW"), pim.getHeight()))
			LG.draw(pim, World.get("mapW"), 0, L.div(PI, 2), L.div(World.get("mapH"), pim.getWidth()), L.div((-World.get("mapW")), pim.getHeight()))
			LG.draw(pim, (-World.get("mapW")), 0, L.div(PI, 2), L.div(World.get("mapH"), pim.getWidth()), L.div((-World.get("mapW")), pim.getHeight()))
			return true
	if L.t(World.get("bgPath")):
		if (bgImageCache.get(L.k(World.get("bgPath"))) == null):
			var im_2 = false
			if L.t(LOV.filesystem_getInfo(World.get("bgPath"))):
				var __m_2 = L.pcall(Callable(LG, "newImage"), [World.get("bgPath")])
				var ok_2 = __m_2[0] if __m_2.size() > 0 else null
				var i_2 = __m_2[1] if __m_2.size() > 1 else null
				if L.t(ok_2):
					i_2.setFilter("linear", "linear")
					im_2 = i_2
			bgImageCache[L.k(World.get("bgPath"))] = im_2
		var bim = bgImageCache.get(L.k(World.get("bgPath")))
		if L.t(bim):
			LG.setColor(1, 1, 1)
			LG.draw(bim, 0, 0, 0, L.div(World.get("mapW"), bim.getWidth()), L.div(World.get("mapH"), bim.getHeight()))
			return true
	var sh = TeamArt.shared()
	if (not (L.t(sh) and L.t(sh.get("groundImg")))):
		return false
	if L.t(World.get("groundSpec")):
		if (World.get("groundCanvasSpec") != World.get("groundSpec")):
			World["groundCanvas"] = TeamArt.buildGround(World.get("groundSpec"), World.get("mapW"), World.get("mapH"))
			World["groundCanvasSpec"] = World.get("groundSpec")
		if L.t(World.get("groundCanvas")):
			LG.setColor(1, 1, 1)
			LG.draw(World.get("groundCanvas"), 0, 0)
			return true
	var g = (sh.get("ground").get(L.k((World.get("tileColor") if L.t(World.get("tileColor")) else 1))) if L.t(sh.get("ground")) else {"img": sh.get("groundImg"), "quad": sh.get("grassQuad")})
	if ((not L.t(groundBatch)) or (groundBatchColor != (World.get("tileColor") if L.t(World.get("tileColor")) else 1))):
		groundBatch = LG.newSpriteBatch(g.get("img"), 400)
		groundBatchColor = (World.get("tileColor") if L.t(World.get("tileColor")) else 1)
		for gy in L.irange(0, World.get("mapH"), 64):
			for gx in L.irange(0, World.get("mapW"), 64):
				groundBatch.add(g.get("quad"), gx, gy)
	LG.setColor(1, 1, 1)
	LG.draw(groundBatch)
	return true

func drawTree(x = null, y = null, kind = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	if (L.t(sh) and (L.length(sh.get("trees")) > 0)):
		var tr = sh.get("trees").get(L.k((kind if (L.t(kind) and L.t(sh.get("trees").get(L.k(kind)))) else variantAt(x, y, L.length(sh.get("trees"))))))
		LG.setColor(1, 1, 1)
		var t = (LOV.timer_getTime() + (L.mod(x, 17) * 0.13))
		TeamArt.drawAnim(tr, x, (y + 16), 1, (0.52 if (tr.get("height") == 256) else 0.6), t, 6)
		if ((World.get("weather") == "snow") or (World.get("weather") == "blizzard")):
			LG.setBlendMode("add")
			LG.setColor(0.43, 0.47, 0.53)
			TeamArt.drawAnim(tr, x, (y + 16), 1, (0.52 if (tr.get("height") == 256) else 0.6), t, 6)
			LG.setBlendMode("alpha")
		return
	if L.t(Assets.get("treeImg")):
		LG.setColor(1, 1, 1)
		if L.t(Assets.get("treeQuad")):
			var __m = Assets.get("treeQuad").getViewport()
			var _u = __m[0] if __m.size() > 0 else null
			var _u_2 = __m[1] if __m.size() > 1 else null
			var qw = __m[2] if __m.size() > 2 else null
			var qh = __m[3] if __m.size() > 3 else null
			LG.draw(Assets.get("treeImg"), Assets.get("treeQuad"), x, y, 0, 0.7, 0.7, L.div(qw, 2), L.div(qh, 2))
		else:
			LG.draw(Assets.get("treeImg"), x, y, 0, 0.7, 0.7, L.div(Assets.get("treeImg").getWidth(), 2), L.div(Assets.get("treeImg").getHeight(), 2))
	else:
		LG.setColor(0, 0, 0, 0.25)
		LG.ellipse("fill", x, (y + 18), 22, 10)
		LG.setColor(0.4, 0.25, 0.19)
		LG.rectangle("fill", (x - 6), y, 12, 20)
		LG.setColor(0.17, 0.44, 0.18)
		LG.circle("fill", x, (y - 10), 24)
		LG.setColor(0.23, 0.52, 0.23)
		LG.circle("fill", (x - 5), (y - 16), 16)

func outlinedText(txt = null, x = null, y = null, w = null, align = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.1, 0.06, 0.05, 0.95)
	var __it261 = {1: {1: (-2), 2: 0}, 2: {1: 2, 2: 0}, 3: {1: 0, 2: (-2)}, 4: {1: 0, 2: 2}, 5: {1: (-1.5), 2: (-1.5)}, 6: {1: 1.5, 2: 1.5}, 7: {1: (-1.5), 2: 1.5}, 8: {1: 1.5, 2: (-1.5)}}
	for _u in L.ipairs(__it261):
		var o = __it261[_u]
		LG.printf(txt, (x + o.get(1)), (y + o.get(2)), L.div(w, sc), align, 0, sc, sc)
	LG.setColor(col.get(1), col.get(2), col.get(3), (col.get(4) if L.t(col.get(4)) else 1))
	LG.printf(txt, x, y, L.div(w, sc), align, 0, sc, sc)

func hpBadgeBar(cx = null, y = null, hp = null, maxHp = null, lv = null, team = null, bw = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(maxHp)) or (maxHp <= 0)):
		return
	var ratio = L.lmax(0, L.lmin(1, L.div(hp, maxHp)))
	bw = (bw if L.t(bw) else 96)
	var bh = 20
	var bs = 26
	var total = ((bs + 4) + bw)
	var x0 = (cx - L.div(total, 2))
	var fh = LG.getFont().getHeight()
	LG.setColor(0.16, 0.1, 0.04)
	LG.rectangle("fill", (x0 - 1), (y - 1), (bs + 2), (bs + 2), 5)
	LG.setColor(1.0, 0.8, 0.2)
	LG.rectangle("fill", (x0 + 1), (y + 1), (bs - 2), (bs - 2), 4)
	LG.setColor(1, 0.93, 0.55)
	LG.rectangle("fill", (x0 + 3), (y + 3), (bs - 6), 5, 2)
	LG.setColor(0.28, 0.16, 0.04)
	LG.printf(L.tostring((lv if L.t(lv) else 1)), x0, ((y + L.div(bs, 2)) - L.div((fh * 0.72), 2)), L.div(bs, 0.72), "center", 0, 0.72, 0.72)
	var bx = ((x0 + bs) + 4)
	var by = (y + L.div((bs - bh), 2))
	LG.setColor(0.08, 0.06, 0.1, 0.85)
	LG.rectangle("fill", (bx - 1), (by - 1), (bw + 2), (bh + 2), 6)
	var c = ({1: 0.24, 2: 0.56, 3: 1.0} if (team == "blue") else {1: 0.92, 2: 0.22, 3: 0.27})
	if (ratio > 0):
		LG.setColor(c.get(1), c.get(2), c.get(3))
		LG.rectangle("fill", bx, by, L.lmax(8, (bw * ratio)), bh, 5)
		LG.setColor(1, 1, 1, 0.28)
		LG.rectangle("fill", (bx + 2), (by + 2), L.lmax(0, ((bw * ratio) - 4)), 5, 2)
	outlinedText(L.tostring(L.ceil_(hp)), (bx + 6), (((by + L.div(bh, 2)) - L.div((fh * 0.78), 2)) - 1), (bw - 8), "left", 0.78, {1: 1, 2: 1, 3: 1})

func drawBuildingHpBar(x = null, y = null, hp = null, maxHp = null, lv = null, team = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(maxHp)) or (maxHp <= 0)):
		return
	hpBadgeBar(x, (y - 64), hp, maxHp, lv, (team if L.t(team) else "red"), 92)

func drawMiniProdBar(x = null, y = null, label = null, timer = null, interval = null, fillCol = null, textCol = null, _x1 = null, _x2 = null, _x3 = null):
	var ratio = L.lmax(0, L.lmin(1, L.div((timer if L.t(timer) else 0), L.lmax(0.01, (interval if L.t(interval) else 3.0)))))
	var remain = L.lmax(0, ((interval if L.t(interval) else 3.0) - (timer if L.t(timer) else 0)))
	LG.setColor(0, 0, 0, 0.82)
	LG.rectangle("fill", (x - 42), y, 84, 13, 3)
	LG.setColor(fillCol.get(1), fillCol.get(2), fillCol.get(3), 0.92)
	LG.rectangle("fill", (x - 24), (y + 2), (42 * ratio), 9, 2)
	LG.setColor(textCol.get(1), textCol.get(2), textCol.get(3))
	LG.printf(label, (x - 42), (y - 1), 18, "center")
	LG.printf(L.format("%.1f", [remain]), (x + 18), (y - 1), 26, "center")

func drawBuildingProductionGauge(slot = null, _x1 = null, _x2 = null, _x3 = null):
	if (slot.get("building") == "barracks"):
		var yOff = (slot.get("y") + 42)
		if L.t(slot.get("isProducingKnight")):
			drawMiniProdBar(slot.get("x"), yOff, "전", slot.get("knightSpawnTimer"), slot.get("knightSpawnInterval"), {1: 0.35, 2: 0.78, 3: 1.0}, {1: 0.82, 2: 0.95, 3: 1.0})
			yOff = (yOff + 15)
		if L.t(slot.get("isProducingArcher")):
			drawMiniProdBar(slot.get("x"), yOff, "창", slot.get("archerSpawnTimer"), slot.get("archerSpawnInterval"), {1: 0.5, 2: 0.7, 3: 1.0}, {1: 0.8, 2: 0.9, 3: 1.0})
		return
	if (((not L.t(slot.get("isProducing"))) or (not L.t(slot.get("spawnInterval")))) or (slot.get("spawnInterval") <= 0)):
		return
	var ratio = L.lmax(0, L.lmin(1, L.div(slot.get("spawnTimer"), slot.get("spawnInterval"))))
	var remain = L.lmax(0, (slot.get("spawnInterval") - slot.get("spawnTimer")))
	var bx = (slot.get("x") - 28)
	var by = (slot.get("y") + 42)
	LG.setColor(0, 0, 0, 0.8)
	LG.rectangle("fill", bx, by, 56, 7, 3)
	LG.setColor(0.99, 0.82, 0.32)
	LG.rectangle("fill", (bx + 1), (by + 1), (54 * ratio), 5, 2)
	LG.setColor(1.0, 0.95, 0.64)
	LG.printf(L.format("%.1fs", [remain]), (slot.get("x") - 32), (by + 7), 64, "center")

func unitFace(t = null, _x1 = null, _x2 = null, _x3 = null):
	if (unitFaces.get(L.k(t)) == null):
		var path = ("art/units/faces/" + L.tostring(t) + ".png")
		var im = false
		if L.t(LOV.filesystem_getInfo(path)):
			var __m = L.pcall(Callable(LG, "newImage"), [path])
			var ok = __m[0] if __m.size() > 0 else null
			var i = __m[1] if __m.size() > 1 else null
			if L.t(ok):
				i.setFilter("linear", "linear")
				im = i
		unitFaces[L.k(t)] = im
	return (unitFaces.get(L.k(t)) if L.t(unitFaces.get(L.k(t))) else null)

func prodLines(slot = null, st = null, _x1 = null, _x2 = null, _x3 = null):
	var L_ = {}
	if (slot.get("building") == "barracks"):
		L.tinsert(L_, {"t": st.get("warriorClass"), "alive": countAliveLine(slot, "warrior"), "cap": st.get("knightCap"), "tm": (slot.get("knightSpawnTimer") if L.t(slot.get("knightSpawnTimer")) else 0), "iv": (slot.get("knightSpawnInterval") if L.t(slot.get("knightSpawnInterval")) else 3), "on": slot.get("isProducingKnight")})
		if L.t(st.get("lancerUnlocked")):
			L.tinsert(L_, {"t": st.get("lancerClass"), "alive": countAliveLine(slot, "lancer"), "cap": st.get("lancerCap"), "tm": (slot.get("archerSpawnTimer") if L.t(slot.get("archerSpawnTimer")) else 0), "iv": (slot.get("archerSpawnInterval") if L.t(slot.get("archerSpawnInterval")) else 3), "on": slot.get("isProducingArcher")})
	elif (slot.get("building") == "archery"):
		L.tinsert(L_, {"t": st.get("archerClass"), "alive": countAliveUnitsForSlotAndType(slot, st.get("archerClass")), "cap": st.get("archerCap"), "tm": (slot.get("spawnTimer") if L.t(slot.get("spawnTimer")) else 0), "iv": (slot.get("spawnInterval") if L.t(slot.get("spawnInterval")) else 3), "on": slot.get("isProducing")})
	elif (slot.get("building") == "mage_tower"):
		L.tinsert(L_, {"t": st.get("mageClass"), "alive": countAliveUnitsForSlotAndType(slot, st.get("mageClass")), "cap": st.get("mageCap"), "tm": (slot.get("spawnTimer") if L.t(slot.get("spawnTimer")) else 0), "iv": (slot.get("spawnInterval") if L.t(slot.get("spawnInterval")) else 3), "on": slot.get("isProducing")})
	elif (slot.get("building") == "griffin_nest"):
		L.tinsert(L_, {"t": st.get("griffinClass"), "alive": countAliveLine(slot, "griffin"), "cap": st.get("griffinCap"), "tm": (slot.get("spawnTimer") if L.t(slot.get("spawnTimer")) else 0), "iv": (slot.get("spawnInterval") if L.t(slot.get("spawnInterval")) else 3), "on": slot.get("isProducing")})
	return L_

func drawProdBadges(slot = null, team = null, st = null, topY = null, _x1 = null, _x2 = null, _x3 = null):
	var L_ = prodLines(slot, st)
	if (L.length(L_) == 0):
		return false
	var R = 17
	var gap = 6
	var total = (((L.length(L_) * R) * 2) + ((L.length(L_) - 1) * gap))
	var x0 = ((slot.get("x") - L.div(total, 2)) + R)
	var cy = topY
	var tc = teamRGB(team)
	var fh = LG.getFont().getHeight()
	for i in L.ipairs(L_):
		var ln = L_[i]
		var cx = (x0 + ((i - 1) * ((R * 2) + gap)))
		var full = (ln.get("alive") >= ln.get("cap"))
		LG.setColor(0, 0, 0, 0.35)
		LG.circle("fill", (cx + 2), (cy + 3), (R + 4))
		LG.setColor(0.12, 0.12, 0.2, 0.95)
		LG.circle("fill", cx, cy, (R + 3))
		LG.setColor((tc.get(1) * 0.55), (tc.get(2) * 0.55), (tc.get(3) * 0.55), 1)
		LG.circle("fill", cx, cy, (R - 2))
		var face = unitFace(ln.get("t"))
		if L.t(face):
			if L.t(full):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.78, 0.77, 0.8)
			var k = L.div(((R * 2) - 6), face.getWidth())
			LG.draw(face, cx, cy, 0, k, k, L.div(face.getWidth(), 2), L.div(face.getHeight(), 2))
		LG.setLineWidth(4)
		LG.setColor(0, 0, 0, 0.55)
		LG.circle("line", cx, cy, (R + 1))
		if L.t(full):
			LG.setColor(0.99, 0.82, 0.34)
			LG.circle("line", cx, cy, (R + 1))
		else:
			var ratio = 0
			if (L.t(ln.get("on")) and (ln.get("iv") > 0)):
				ratio = L.lmax(0, L.lmin(1, L.div(ln.get("tm"), ln.get("iv"))))
			if (ratio > 0.01):
				LG.setColor(0.6, 0.93, 0.44)
				LG.arc("line", cx, cy, (R + 1), L.div((-PI), 2), (L.div((-PI), 2) + ((ratio * PI) * 2)))
		LG.setLineWidth(1)
		var txt = (L.tostring(ln.get("alive")) + "/" + L.tostring(ln.get("cap")))
		var sc = 0.85
		LG.setColor(0, 0, 0, 0.85)
		for ox in L.irange((-2), 2, 2):
			for oy in L.irange((-2), 2, 2):
				if ((ox != 0) or (oy != 0)):
					LG.printf(txt, ((cx - 40) + ox), (((cy + R) - ((fh * sc) * 0.45)) + oy), L.div(80, sc), "center", 0, sc, sc)
		if L.t(full):
			LG.setColor(1.0, 0.88, 0.41)
		else:
			LG.setColor(1, 1, 1)
		LG.printf(txt, (cx - 40), ((cy + R) - ((fh * sc) * 0.45)), L.div(80, sc), "center", 0, sc, sc)
	return true

func drawBuildingLabels(slot = null, team = null, st = null, _x1 = null, _x2 = null, _x3 = null):
	if (slot.get("building") == "mage_tower"):
		var alive = countAliveUnitsForSlotAndType(slot, st.get("mageClass"))
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (slot.get("x") - 28), (slot.get("y") + 34), 56, 16, 3)
		LG.setColor(0.69, 0.68, 1.0)
		LG.printf(("마 " + L.tostring(alive) + "/" + L.tostring(st.get("mageCap"))), (slot.get("x") - 28), (slot.get("y") + 35), 56, "center")
	elif (slot.get("building") == "barracks"):
		var kAlive = countAliveLine(slot, "warrior")
		var lAlive = countAliveLine(slot, "lancer")
		var txt = ("전" + L.tostring(kAlive) + "/" + L.tostring(st.get("knightCap")) + L.tostring(((" 창" + L.tostring(lAlive) + "/" + L.tostring(st.get("lancerCap"))) if L.t(st.get("lancerUnlocked")) else "")))
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (slot.get("x") - 46), (slot.get("y") + 34), 92, 16, 3)
		LG.setColor(0.65, 0.92, 0.98)
		LG.printf(txt, (slot.get("x") - 46), (slot.get("y") + 35), 92, "center")
	elif (slot.get("building") == "archery"):
		var aAlive = countAliveUnitsForSlotAndType(slot, st.get("archerClass"))
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (slot.get("x") - 28), (slot.get("y") + 34), 56, 16, 3)
		LG.setColor(0.63, 0.92, 0.58)
		LG.printf(("궁 " + L.tostring(aAlive) + "/" + L.tostring(st.get("archerCap"))), (slot.get("x") - 28), (slot.get("y") + 35), 56, "center")
	elif (slot.get("building") == "griffin_nest"):
		var gAlive = countAliveLine(slot, "griffin")
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (slot.get("x") - 32), (slot.get("y") + 34), 64, 16, 3)
		LG.setColor(1.0, 0.88, 0.41)
		LG.printf(("공중 " + L.tostring(gAlive) + "/" + L.tostring(st.get("griffinCap"))), (slot.get("x") - 32), (slot.get("y") + 35), 64, "center")
	elif (slot.get("building") == "royal_guard_post"):
		var gAlive_2 = countAliveUnitsForSlotAndType(slot, "RoyalGriffin")
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (slot.get("x") - 32), (slot.get("y") + 34), 64, 16, 3)
		LG.setColor(1.0, 0.88, 0.41)
		LG.printf(("공중 " + L.tostring(gAlive_2) + "/" + L.tostring(st.get("griffinCap"))), (slot.get("x") - 32), (slot.get("y") + 35), 64, "center")
	elif (slot.get("building") == "gm_tower"):
		var gmAlive = countAliveUnitsForSlotAndType(slot, "GrandMaster")
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (slot.get("x") - 32), (slot.get("y") + 34), 64, 16, 3)
		LG.setColor(1.0, 0.84, 0.36)
		LG.printf(("정예 " + L.tostring(gmAlive) + "/" + L.tostring(st.get("grandMasterCap"))), (slot.get("x") - 32), (slot.get("y") + 35), 64, "center")

func styleOf(team = null, key = null, _x1 = null, _x2 = null, _x3 = null):
	var id = "castle"
	if (key == "defense_tower"):
		id = "defense_tower"
	return ("s" + L.tostring(BuildingUp.level(Account, id)))

func drawBuilding(slot = null, team = null, _x1 = null, _x2 = null, _x3 = null):
	var isBlue = (team == "blue")
	var st = getTeamState(team)
	var set = teamSet(team)
	var b = (set.get("buildings").get(L.k(slot.get("building"))) if L.t(set) else set)
	if L.t(slot.get("crownTower")):
		b = (TeamArt.styleBuilding(styleOf(team, "defense_tower"), "defense_tower") if L.t(TeamArt.styleBuilding(styleOf(team, "defense_tower"), "defense_tower")) else b)
	if (slot.get("cardBld") == "barracks"):
		b = (TeamArt.styleBuilding("human", "barracks") if L.t(TeamArt.styleBuilding("human", "barracks")) else b)
	if L.t(b):
		var __m = b.get("img").getDimensions()
		var iw = __m[0] if __m.size() > 0 else null
		var ih = __m[1] if __m.size() > 1 else null
		var bottom = (slot.get("y") + 30)
		LG.setColor(0, 0, 0, 0.22)
		LG.ellipse("fill", slot.get("x"), (bottom - 2), ((iw * b.get("scale")) * 0.45), 7)
		LG.setColor(1, 1, 1)
		LG.draw(b.get("img"), slot.get("x"), bottom, 0, b.get("scale"), b.get("scale"), L.div(iw, 2), (ih - 8))
		if ((slot.get("hitT") if L.t(slot.get("hitT")) else 0) > 0):
			LG.setBlendMode("add")
			LG.setColor(1, 1, 1, (L.lmin(1, L.div(slot.get("hitT"), 0.14)) * 0.6))
			LG.draw(b.get("img"), slot.get("x"), bottom, 0, b.get("scale"), b.get("scale"), L.div(iw, 2), (ih - 8))
			LG.setBlendMode("alpha")
			LG.setColor(1, 1, 1)
		var top = (bottom - ((ih - 8) * b.get("scale")))
		if L.t(isBlue):
			hpBadgeBar(slot.get("x"), (bottom + 4), slot.get("hp"), slot.get("maxHp"), slot.get("lv"), team, 92)
		else:
			drawBuildingHpBar(slot.get("x"), (top + 30), slot.get("hp"), slot.get("maxHp"), slot.get("lv"), team)
		if (slot.get("cardBld") == "tower"):
			pass
		elif L.t(slot.get("cardBld")):
			var fr = L.lmax(0, L.lmin(1, L.div((slot.get("life") if L.t(slot.get("life")) else 0), L.lmax(0.1, (slot.get("lifeMax") if L.t(slot.get("lifeMax")) else 1)))))
			var bw = 70
			LG.setColor(0.05, 0.07, 0.15, 0.85)
			LG.rectangle("fill", ((slot.get("x") - L.div(bw, 2)) - 2), (top - 14), (bw + 4), 10, 4, 4)
			LG.setColor(1.0, 0.84, 0.43)
			LG.rectangle("fill", (slot.get("x") - L.div(bw, 2)), (top - 12), (bw * fr), 6, 3, 3)
			LG.setColor(1, 1, 1)
		elif (not L.t(drawProdBadges(slot, team, st, (top + ((bottom - top) * 0.42))))):
			drawBuildingLabels(slot, team, st)
			if (slot.get("building") != "defense_tower"):
				var saveY = slot.get("y")
				slot["y"] = (slot.get("y") + 12)
				drawBuildingProductionGauge(slot)
				slot["y"] = saveY
		return
	if (slot.get("building") == "mage_tower"):
		var img = (Assets.get("towerBlueImg") if L.t(isBlue) else Assets.get("towerRedImg"))
		if L.t(img):
			LG.setColor(1, 1, 1)
			LG.draw(img, slot.get("x"), (slot.get("y") - 6), 0, 0.55, 0.55, L.div(img.getWidth(), 2), L.div(img.getHeight(), 2))
		else:
			LG.setColor(0.61, 0.41, 0.91)
			LG.rectangle("fill", (slot.get("x") - 20), (slot.get("y") - 24), 40, 48, 5)
	elif (slot.get("building") == "barracks"):
		var img_2 = (Assets.get("barracksBlueImg") if L.t(isBlue) else Assets.get("barracksRedImg"))
		if L.t(img_2):
			LG.setColor(1, 1, 1)
			LG.draw(img_2, slot.get("x"), (slot.get("y") - 4), 0, 0.55, 0.55, L.div(img_2.getWidth(), 2), L.div(img_2.getHeight(), 2))
		else:
			LG.setColor(0.26, 0.55, 0.92)
			LG.rectangle("fill", (slot.get("x") - 26), (slot.get("y") - 16), 52, 40, 5)
	elif (slot.get("building") == "royal_guard_post"):
		LG.setColor(0.86, 0.71, 0.22)
		LG.rectangle("fill", (slot.get("x") - 25), (slot.get("y") - 24), 50, 48, 6)
	elif (slot.get("building") == "defense_tower"):
		LG.setColor(0.35, 0.66, 0.36)
		LG.rectangle("fill", (slot.get("x") - 20), (slot.get("y") - 22), 40, 44, 5)
	elif (slot.get("building") == "gm_tower"):
		LG.setColor(0.94, 0.66, 0.18)
		LG.rectangle("fill", (slot.get("x") - 24), (slot.get("y") - 26), 48, 50, 6)
	drawBuildingHpBar(slot.get("x"), slot.get("y"), slot.get("hp"), slot.get("maxHp"), slot.get("lv"), team)
	drawBuildingLabels(slot, team, st)
	drawBuildingProductionGauge(slot)

func drawWorker(w = null, _x1 = null, _x2 = null, _x3 = null):
	var set = teamSet(w.get("team"))
	var pawn = (set.get("units").get("pawn") if L.t(set) else set)
	var bob = 0
	if L.t(pawn):
		var anim = ((pawn.get("mine") if (w.get("state") == "mining") else (pawn.get("carry") if L.t(w.get("carryGold")) else pawn.get("run"))) if L.t((pawn.get("mine") if (w.get("state") == "mining") else (pawn.get("carry") if L.t(w.get("carryGold")) else pawn.get("run")))) else pawn.get("idle"))
		var M = TeamArt.SIZE_MULT
		LG.setColor(0, 0, 0, 0.22)
		LG.ellipse("fill", w.get("x"), (w.get("y") + 12), (10 * M), (4 * M))
		LG.setColor(1, 1, 1)
		TeamArt.drawAnim(anim, w.get("x"), (w.get("y") + 12), (w.get("facing") if L.t(w.get("facing")) else 1), TeamArt.kindScale("pawn"), (LOV.timer_getTime() + (w.get("animSeed") if L.t(w.get("animSeed")) else 0)), 10)
	else:
		var img = (Assets.get("workerBlueImg") if (w.get("team") == "blue") else Assets.get("workerRedImg"))
		bob = ((sin((LOV.timer_getTime() * 14)) * 2) if (w.get("state") == "mining") else 0)
		if (L.t(img) and (L.length(Assets.get("workerQuads")) > 0)):
			if ((w.get("team") == "red") and L.t(Assets.get("workerRedTint"))):
				LG.setColor(1.0, 0.55, 0.45)
			else:
				LG.setColor(1, 1, 1)
			var __m = Assets.get("workerQuads").get(1).getViewport()
			var _u = __m[0] if __m.size() > 0 else null
			var _u_2 = __m[1] if __m.size() > 1 else null
			var fw = __m[2] if __m.size() > 2 else null
			var fh = __m[3] if __m.size() > 3 else null
			var ws = L.div(56, fw)
			LG.draw(img, Assets.get("workerQuads").get(L.k(w.get("frame"))), w.get("x"), (w.get("y") + bob), 0, (w.get("facing") * ws), ws, L.div(fw, 2), L.div(fh, 2))
		else:
			var c = teamRGB(w.get("team"))
			LG.setColor(c.get(1), c.get(2), c.get(3))
			LG.rectangle("fill", (w.get("x") - 8), ((w.get("y") - 4) + bob), 16, 14, 4)
			LG.setColor(0.97, 0.82, 0.63)
			LG.circle("fill", w.get("x"), ((w.get("y") - 10) + bob), 7)
		if L.t(w.get("carryGold")):
			LG.setColor(1.0, 0.84, 0.31)
			LG.circle("fill", w.get("x"), (w.get("y") - 22), 6)
	var barUp = ((12 - (41 * TeamArt.SIZE_MULT)) if L.t(pawn) else (-29))
	if (w.get("hp") < w.get("maxHp")):
		var ratio = L.lmax(0, L.div(w.get("hp"), w.get("maxHp")))
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (w.get("x") - 12), (w.get("y") + barUp), 24, 4)
		LG.setColor(0.98, 0.35, 0.3)
		LG.rectangle("fill", (w.get("x") - 11), ((w.get("y") + barUp) + 1), (22 * ratio), 2)
	if (w.get("state") == "mining"):
		var ratio_2 = L.div(w.get("mineTimer"), w.get("mineDuration"))
		LG.setColor(0, 0, 0, 0.6)
		LG.rectangle("fill", (w.get("x") - 14), ((w.get("y") + barUp) - 5), 28, 5)
		LG.setColor(1.0, 0.84, 0.33)
		LG.rectangle("fill", (w.get("x") - 13), ((w.get("y") + barUp) - 4), (26 * ratio_2), 3)

func drawSummonFx(ground = null, _x1 = null, _x2 = null, _x3 = null):
	var now = LOV.timer_getTime()
	var __it262 = (World.get("summonFx") if L.t(World.get("summonFx")) else {})
	for _u in L.ipairs(__it262):
		var e = __it262[_u]
		var p = L.div(e.get("t"), e.get("dur"))
		var a = (L.lmin(1, (p * 5)) * L.lmin(1, ((1 - p) * 3.3)))
		var r = (e.get("r") * (0.55 + (0.45 * L.lmin(1, (p * 3)))))
		var sq = 0.55
		if L.t(ground):
			LG.setColor(0.42, 0.22, 0.7, (0.22 * a))
			LG.ellipse("fill", e.get("x"), e.get("y"), r, (r * sq))
			LG.setLineWidth(3)
			LG.setColor(0.73, 0.49, 0.99, (0.9 * a))
			LG.ellipse("line", e.get("x"), e.get("y"), r, (r * sq))
			LG.setLineWidth(2)
			LG.ellipse("line", e.get("x"), e.get("y"), (r * 0.78), ((r * 0.78) * sq))
			var rot = (now * 1.6)
			for k in range(0, int(11) + 1):
				var ang = (rot + L.div((k * PI), 6))
				var c = cos(ang)
				var sn = sin(ang)
				LG.line((e.get("x") + ((c * r) * 0.8)), (e.get("y") + (((sn * r) * 0.8) * sq)), (e.get("x") + ((c * r) * 0.96)), (e.get("y") + (((sn * r) * 0.96) * sq)))
			for tri in range(0, int(1) + 1):
				var pts = {}
				for k_2 in range(0, int(2) + 1):
					var ang_2 = ((((-now) * 1.1) + L.div((tri * PI), 3)) + L.div(((k_2 * 2) * PI), 3))
					pts[(L.length(pts) + 1)] = (e.get("x") + ((cos(ang_2) * r) * 0.74))
					pts[(L.length(pts) + 1)] = (e.get("y") + (((sin(ang_2) * r) * 0.74) * sq))
				LG.polygon("line", pts)
			LG.setLineWidth(1)
		else:
			LG.setBlendMode("add")
			World_uprightBegin(e.get("x"), e.get("y"))
			var h = ((e.get("r") * 2.4) * L.lmin(1, (p * 4)))
			for k_3 in range(1, int(4) + 1):
				var w = (r * (0.9 - (k_3 * 0.18)))
				LG.setColor(0.59, 0.35, 0.87, (0.16 * a))
				LG.rectangle("fill", (e.get("x") - L.div(w, 2)), (e.get("y") - (h * (1 - (k_3 * 0.12)))), w, (h * (1 - (k_3 * 0.12))), L.div(w, 2))
			for k_4 in range(1, int(10) + 1):
				var seed_ = ((k_4 * 37.1) + (e.get("x") * 0.13))
				var px = (e.get("x") + ((sin(seed_) * r) * 0.7))
				var rise = L.mod(((p * 1.6) + (L.mod(k_4, 5) * 0.17)), 1)
				var py = (e.get("y") - ((rise * e.get("r")) * 2.2))
				LG.setColor(0.81, 0.58, 1.0, (((1 - rise) * 0.85) * a))
				LG.circle("fill", px, py, (2.5 + L.mod(k_4, 3)))
			World_uprightEnd()
			LG.setBlendMode("alpha")

func drawUnitHpBar(u = null, x = null, topY = null, _x1 = null, _x2 = null, _x3 = null):
	var hpRatio = L.lmax(0, L.div(u.get("hp"), u.get("maxHp")))
	var c = teamRGB(u.get("team"))
	if L.t(World.get("castleBaked")):
		c = ({1: 0.25, 2: 0.62, 3: 1.0} if (u.get("team") == "blue") else {1: 1.0, 2: 0.27, 3: 0.27})
	LG.setColor(0, 0, 0, 0.7)
	LG.rectangle("fill", (x - 14), topY, 30, 6)
	LG.setColor(c.get(1), c.get(2), c.get(3))
	LG.rectangle("fill", (x - 13), (topY + 1), (28 * hpRatio), 4)
	if L.t(u.get("lv")):
		LG.setColor((c.get(1) * 0.6), (c.get(2) * 0.6), (c.get(3) * 0.6), 0.95)
		LG.rectangle("fill", (x - 27), (topY - 3), 13, 12, 3)
		LG.setColor(1, 1, 1)
		LG.lprint(L.tostring(u.get("lv")), (x - 24), (topY - 4), 0, 0.62, 0.62)

func drawUnit(u = null, _x1 = null, _x2 = null, _x3 = null):
	var set = teamSet(u.get("team"))
	var kind = (u.get("artKind") if L.t(u.get("artKind")) else TeamArt.unitKind(u.get("type"), u.get("trait")))
	u["artKind"] = kind
	var spr = (set.get("units").get(L.k(kind)) if L.t(set) else set)
	if ((L.t(set) and (not L.t(spr))) and L.t(u.get("exUnit"))):
		kind = TeamArt.unitKind(BT.call(u.get("type")))
		spr = set.get("units").get(L.k(kind))
	if L.t(spr):
		var sc = (TeamArt.kindScale(kind) * UnitCatalog.sizeOf(u.get("type")))
		var lift = ((18 + (sin(((LOV.timer_getTime() * 4) + u.get("bobOffset"))) * 3)) if L.t(u.get("isAir")) else 0)
		var M = TeamArt.SIZE_MULT
		lift = (lift * M)
		if (((u.get("cheerUntil") if L.t(u.get("cheerUntil")) else 0) > LOV.timer_getTime()) and ((u.get("atkAnimT") if L.t(u.get("atkAnimT")) else 0) <= 0)):
			lift = (lift + (abs(sin(((LOV.timer_getTime() * 2.0) + (u.get("bobOffset") * 3)))) * 13))
		var hv = TeamArt.heroDecoScale(kind)
		if (u.get("trait") == "king"):
			var hc = (u.get("heroColor") if L.t(u.get("heroColor")) else {1: 1.0, 2: 0.84, 3: 0.36})
			var now = LOV.timer_getTime()
			var pulse = (0.5 + (0.5 * sin((now * 3))))
			LG.setColor(hc.get(1), hc.get(2), hc.get(3), (0.09 + (0.05 * pulse)))
			LG.ellipse("fill", u.get("x"), (u.get("y") + 14), 144, (144 * 0.62))
			LG.setColor(hc.get(1), hc.get(2), hc.get(3), 0.65)
			LG.setLineWidth(2.5)
			LG.ellipse("line", u.get("x"), (u.get("y") + 14), 144, (144 * 0.62))
			for k in range(0, int(1) + 1):
				var w = L.mod(((now * 0.55) + (k * 0.5)), 1)
				LG.setColor(hc.get(1), hc.get(2), hc.get(3), (0.55 * (1 - w)))
				LG.ellipse("line", u.get("x"), (u.get("y") + 14), ((30 * hv) + ((144 - (30 * hv)) * w)), (((30 * hv) + ((144 - (30 * hv)) * w)) * 0.62))
			LG.setLineWidth(1)
			LG.setBlendMode("add")
			LG.setColor(hc.get(1), hc.get(2), hc.get(3), (0.3 + (0.15 * pulse)))
			LG.ellipse("fill", u.get("x"), ((u.get("y") + 14) - (4 * hv)), ((30 * M) * hv), ((11 * M) * hv))
			LG.setBlendMode("alpha")
		elif L.t(u.get("auraColor")):
			var hc_2 = u.get("auraColor")
			LG.setBlendMode("add")
			LG.setColor(hc_2.get(1), hc_2.get(2), hc_2.get(3), (0.28 + (0.12 * sin(((LOV.timer_getTime() * 4) + u.get("bobOffset"))))))
			LG.ellipse("fill", u.get("x"), (u.get("y") + 14), (15 * M), (5 * M))
			LG.setBlendMode("alpha")
		LG.setColor(0, 0, 0, (0.16 if L.t(u.get("isAir")) else 0.24))
		LG.ellipse("fill", u.get("x"), (u.get("y") + 14), ((10 if L.t(u.get("isAir")) else 13) * M), ((3 if L.t(u.get("isAir")) else 4) * M))
		if (L.t(World.get("castleBaked")) and (not L.t(u.get("isAir")))):
			var tc = ({1: 0.25, 2: 0.62, 3: 1.0} if (u.get("team") == "blue") else {1: 1.0, 2: 0.27, 3: 0.27})
			var rw = (22 * UnitCatalog.sizeOf(u.get("type")))
			var rh = (8 * UnitCatalog.sizeOf(u.get("type")))
			LG.setColor(tc.get(1), tc.get(2), tc.get(3), 0.28)
			LG.ellipse("fill", u.get("x"), (u.get("y") + 14), rw, rh)
			LG.setColor(tc.get(1), tc.get(2), tc.get(3), 0.95)
			LG.setLineWidth(3)
			LG.ellipse("line", u.get("x"), (u.get("y") + 14), rw, rh)
			LG.setLineWidth(1)
		if (u.get("trait") == "king"):
			var tc_2 = teamRGB(u.get("team"))
			LG.setColor(tc_2.get(1), tc_2.get(2), tc_2.get(3), 0.9)
			LG.setLineWidth(3)
			LG.ellipse("line", u.get("x"), (u.get("y") + 14), ((24 * M) * hv), ((8 * M) * hv))
			LG.setLineWidth(1)
		var anim = null
		var prog = null
		if (((u.get("castAnimT") if L.t(u.get("castAnimT")) else 0) > 0) and L.t(spr.get("cast"))):
			var __a263 = spr.get("cast")
			var __a264 = (1 - L.div(u.get("castAnimT"), (u.get("castAnimDur") if L.t(u.get("castAnimDur")) else 0.9)))
			anim = __a263
			prog = __a264
		elif (((u.get("atkAnimT") if L.t(u.get("atkAnimT")) else 0) > 0) and L.t(spr.get("attack"))):
			var __a265 = spr.get("attack")
			var __a266 = (1 - L.div(u.get("atkAnimT"), (u.get("atkAnimDur") if L.t(u.get("atkAnimDur")) else 0.4)))
			anim = __a265
			prog = __a266
		elif (((u.get("movedT") if L.t(u.get("movedT")) else 0) > 0) and L.t(spr.get("run"))):
			anim = spr.get("run")
			if (u.get("type") == "PetPuppy"):
				var nowT = LOV.timer_getTime()
				if (nowT > (u.get("dustT") if L.t(u.get("dustT")) else 0)):
					u["dustT"] = (nowT + 0.22)
					spawnSpriteFx("dust", (u.get("x") - ((u.get("facing") if L.t(u.get("facing")) else 1) * 26)), (u.get("y") + 12), 0.32, 0.4)
		elif (((kind == "catapult") and L.t(spr.get("load"))) and ((u.get("atkTimer") if L.t(u.get("atkTimer")) else 0) > 0)):
			var __a267 = spr.get("load")
			var __a268 = L.lmax(0, L.lmin(1, (1 - L.div(u.get("atkTimer"), L.lmax(0.1, u.get("atkSpeed"))))))
			anim = __a267
			prog = __a268
		else:
			anim = (spr.get("idle") if L.t(spr.get("idle")) else spr.get("run"))
		var isRun = (anim == spr.get("run"))
		var lungeY = 0
		var fac = (u.get("facing") if L.t(u.get("facing")) else 1)
		var px8 = false
		if L.t(spr.get("walk_s")):
			var d = (u.get("dir8") if L.t(u.get("dir8")) else ("n" if (u.get("team") == "blue") else "s"))
			fac = ((-1) if L.t(u.get("dir8m")) else 1)
			var a8 = null
			if (((((u.get("cheerUntil") if L.t(u.get("cheerUntil")) else 0) > LOV.timer_getTime()) and (anim != spr.get("attack"))) and (anim != spr.get("cast"))) and L.t(spr.get(L.k(("atk_" + L.tostring(d)))))):
				a8 = spr.get(L.k(("atk_" + L.tostring(d))))
				var cyc = L.mod(((LOV.timer_getTime() * 0.5) + u.get("bobOffset")), 1)
				prog = (0.45 * (1 - abs(((cyc * 2) - 1))))
			elif ((anim == spr.get("attack")) or (anim == spr.get("cast"))):
				a8 = spr.get(L.k(("atk_" + L.tostring(d))))
			elif (anim == spr.get("run")):
				a8 = spr.get(L.k(("walk_" + L.tostring(d))))
			else:
				a8 = spr.get(L.k(("walk_" + L.tostring(d))))
				prog = 0
			if L.t(a8):
				anim = a8
				px8 = true
				if L.t(World.get("bgDotBottom")):
					sc = L.div(((L.div(World.get("mapH"), 512) * L.div(128, (a8.get("size") if L.t(a8.get("size")) else 128))) * UnitCatalog.sizeOf(u.get("type"))), (a8.get("rs") if L.t(a8.get("rs")) else 1))
		if (((((not L.t(px8)) and L.t(World.get("viewRot"))) and L.t(u.get("vface"))) and L.t(spr.get("runUp"))) and L.t(spr.get("runDown"))):
			var up = (u.get("vface") > 0)
			if (anim == spr.get("attack")):
				var a2 = spr.get("attackDown")
				if L.t(up):
					a2 = spr.get("attackUp")
				if L.t(a2):
					anim = a2
				else:
					var p = (prog if L.t(prog) else 0)
					anim = (spr.get("runUp") if L.t(up) else spr.get("runDown"))
					var amt = 10
					if ((u.get("range") if L.t(u.get("range")) else 0) >= 90):
						amt = (-4)
					lungeY = (((((-1) if L.t(up) else 1) * sin((L.lmin(1, (p * 1.5)) * PI))) * amt) * TeamArt.SIZE_MULT)
			elif (anim == spr.get("run")):
				anim = (spr.get("runUp") if L.t(up) else spr.get("runDown"))
			elif (anim == spr.get("idle")):
				var __a269 = (spr.get("runUp") if L.t(up) else spr.get("runDown"))
				var __a270 = 0
				anim = __a269
				prog = __a270
		if (u.get("burnTimer") > 0):
			LG.setColor(0.97, 0.79, 0.6)
		elif (u.get("slowTimer") > 0):
			LG.setColor(0.79, 0.9, 0.93)
		elif ((u.get("weakenTimer") if L.t(u.get("weakenTimer")) else 0) > 0):
			LG.setColor(0.69, 0.7, 1.0)
		elif ((u.get("frenzyTimer") if L.t(u.get("frenzyTimer")) else 0) > 0):
			LG.setColor(1.0, 0.84, 0.65)
		else:
			LG.setColor(1, 1, 1)
		var ymul = null
		if ((u.get("riseT") if L.t(u.get("riseT")) else 0) > 0):
			var rp = (1 - L.div(u.get("riseT"), (u.get("riseDur") if L.t(u.get("riseDur")) else 0.75)))
			ymul = (0.15 + (0.85 * rp))
			var __m = LG.getColor()
			var r = __m[0] if __m.size() > 0 else null
			var g = __m[1] if __m.size() > 1 else null
			var b = __m[2] if __m.size() > 2 else null
			LG.setColor((r * 0.8), (g * 0.6), b, (0.35 + (0.65 * rp)))
		var afps = (11 if L.t(isRun) else 8)
		if L.t(px8):
			afps = L.lmax(1.75, L.lmin(3, L.div((2.25 * (u.get("speed") if L.t(u.get("speed")) else 56)), 56)))
		TeamArt.drawAnim(anim, u.get("x"), (((u.get("y") + 14) - lift) + lungeY), fac, sc, (LOV.timer_getTime() + u.get("bobOffset")), afps, prog, ymul)
		if ((u.get("hitT") if L.t(u.get("hitT")) else 0) > 0):
			LG.setBlendMode("add")
			LG.setColor(1, 1, 1, (L.lmin(1, L.div(u.get("hitT"), 0.14)) * 0.9))
			TeamArt.drawAnim(anim, u.get("x"), (((u.get("y") + 14) - lift) + lungeY), fac, sc, (LOV.timer_getTime() + u.get("bobOffset")), afps, prog)
			LG.setBlendMode("alpha")
		if (u.get("burnTimer") > 0):
			var sh = TeamArt.shared()
			var fa = (sh.get("fx").get("fire") if L.t(sh) else sh)
			if L.t(fa):
				LG.setColor(1, 1, 1, 0.9)
				var idx = (L.mod(L.floor_(((LOV.timer_getTime() * 12) + u.get("bobOffset"))), L.length(fa.get("quads"))) + 1)
				LG.draw(fa.get("img"), fa.get("quads").get(L.k(idx)), u.get("x"), ((u.get("y") + 6) - lift), 0, (0.4 * M), (0.4 * M), L.div(fa.get("size"), 2), (fa.get("size") * 0.8))
		if (u.get("elemFxT") > 0):
			var ea = L.lmin(1, L.div(u.get("elemFxT"), 0.3))
			var tt = ((LOV.timer_getTime() * 10) + u.get("bobOffset"))
			var bx = u.get("x")
			var by = ((u.get("y") + 14) - lift)
			var bh = (((spr.get("idle").get("size") if L.t(spr.get("idle")) else 192) * 0.36) * sc)
			if (u.get("elemFx") == "fire"):
				var sh_2 = TeamArt.shared()
				var fa_2 = (sh_2.get("fx").get("fire") if L.t(sh_2) else sh_2)
				LG.setBlendMode("add")
				LG.setColor(1.0, 0.41, 0.28, (0.35 * ea))
				LG.ellipse("fill", bx, (by - (bh * 0.45)), (16 * M), (bh * 0.55))
				LG.setBlendMode("alpha")
				if L.t(fa_2):
					for k_2 in range(0, int(2) + 1):
						LG.setColor(1, 1, 1, (0.95 * ea))
						var idx_2 = (L.mod(L.floor_(((tt * 1.2) + (k_2 * 3))), L.length(fa_2.get("quads"))) + 1)
						LG.draw(fa_2.get("img"), fa_2.get("quads").get(L.k(idx_2)), (bx + (((k_2 - 1) * 9) * M)), (by - (bh * (0.15 + (0.2 * L.mod(k_2, 2))))), 0, (0.5 * M), (0.5 * M), L.div(fa_2.get("size"), 2), (fa_2.get("size") * 0.8))
			elif (u.get("elemFx") == "ice"):
				var w_2 = (30 * M)
				var h = (bh + 6)
				LG.setColor(0.57, 0.85, 0.94, (0.45 * ea))
				LG.rectangle("fill", (bx - L.div(w_2, 2)), (by - h), w_2, h, 6)
				LG.setColor(0.87, 0.96, 0.95, (0.9 * ea))
				LG.setLineWidth(2)
				LG.rectangle("line", (bx - L.div(w_2, 2)), (by - h), w_2, h, 6)
				LG.line(((bx - L.div(w_2, 2)) + 5), ((by - h) + 6), ((bx - L.div(w_2, 2)) + 12), ((by - h) + 18))
				LG.line(((bx + L.div(w_2, 2)) - 8), (by - (h * 0.6)), ((bx + L.div(w_2, 2)) - 4), (by - (h * 0.45)))
				LG.setLineWidth(1)
				LG.setColor(1, 1, 1, (0.9 * ea))
				LG.polygon("fill", (bx - 6), (by - h), (bx - 2), ((by - h) - 9), (bx + 2), (by - h))
				LG.polygon("fill", (bx + 5), (by - h), (bx + 8), ((by - h) - 6), (bx + 11), (by - h))
			elif (u.get("elemFx") == "wind"):
				LG.setColor(0.88, 0.98, 0.93, (0.8 * ea))
				LG.setLineWidth(2)
				for k_3 in range(0, int(2) + 1):
					var r_2 = ((12 + (k_3 * 6)) * M)
					var a0 = ((tt * 0.8) + (k_3 * 2.1))
					LG.arc("line", "open", bx, (by - (bh * (0.25 + (k_3 * 0.22)))), r_2, a0, (a0 + 2.2))
				LG.setLineWidth(1)
			elif (u.get("elemFx") == "shock"):
				LG.setColor(1.0, 0.91, 0.41, (0.9 * ea))
				LG.setLineWidth(2)
				for k_4 in range(0, int(1) + 1):
					var sx = (bx + (((-12) if (k_4 == 0) else 12) * M))
					var j = (4 if (L.mod(L.floor_(tt), 2) == 0) else (-4))
					LG.line(sx, (by - bh), (sx + j), (by - (bh * 0.7)), (sx - j), (by - (bh * 0.45)), (sx + j), (by - (bh * 0.2)))
				LG.setLineWidth(1)
		if (u.get("trait") == "healer"):
			LG.setBlendMode("add")
			var g_2 = (0.18 + (0.1 * sin(((LOV.timer_getTime() * 4) + u.get("bobOffset")))))
			LG.setColor(1.0, 0.94, 0.61, g_2)
			LG.circle("fill", u.get("x"), ((u.get("y") - 6) - lift), (15 * M))
			LG.setBlendMode("alpha")
		if L.t(u.get("isSummon")):
			LG.setColor(0.7, 0.5, 1.0, 0.25)
			LG.circle("line", u.get("x"), ((u.get("y") + 6) - lift), (16 * M))
		var tallArt = ((L.ssub(kind, 1, 5) == "hero_") or (L.ssub(kind, 1, 2) == "u_"))
		var bodyH = (((spr.get("idle").get("size") if L.t(spr.get("idle")) else 192) * (0.62 if L.t(tallArt) else 0.42)) * sc)
		drawUnitHpBar(u, u.get("x"), ((((u.get("y") + 14) - lift) - bodyH) - 6))
		u["headY"] = ((((u.get("y") + 14) - lift) - bodyH) - 6)
		if L.t(u.get("emote")):
			var e = u.get("emote")
			var age = (LOV.timer_getTime() - e.get("t0"))
			if (age > e.get("dur")):
				u["emote"] = null
			else:
				if (World.get("emoteImg") == null):
					var __m_2 = L.pcall(Callable(LG, "newImage"), ["art/ui_px/emotes.png"])
					var ok = __m_2[0] if __m_2.size() > 0 else null
					var im = __m_2[1] if __m_2.size() > 1 else null
					World["emoteImg"] = (im if L.t(ok) else false)
					if L.t(ok):
						im.setFilter("nearest", "nearest")
						World["emoteQ"] = {}
						for k_5 in range(0, int(6) + 1):
							World.get("emoteQ")[k_5] = LG.newQuad((k_5 * 16), 0, 16, 16, im.getWidth(), im.getHeight())
				if L.t(World.get("emoteImg")):
					var pop = L.lmin(1, L.div(age, 0.12))
					var out = L.lmax(0, L.lmin(1, L.div((e.get("dur") - age), 0.2)))
					var k_6 = ((3.6 * (0.6 + (0.4 * pop))) * (1 + (0.15 * L.lmax(0, (1 - L.div(age, 0.2))))))
					var bob = (sin((age * 6)) * 1.5)
					LG.setColor(1, 1, 1, out)
					LG.draw(World.get("emoteImg"), World.get("emoteQ").get(L.k((EMOTE_IDX.get(L.k(e.get("id"))) if L.t(EMOTE_IDX.get(L.k(e.get("id")))) else 0))), (u.get("x") + 14), ((u.get("headY") - 4) + bob), 0, k_6, k_6, 8, 16)
					LG.setColor(1, 1, 1)
		return
	var isGriffin = (u.get("type") == "RoyalGriffin")
	var bob_2 = (sin(((LOV.timer_getTime() * (9 if L.t(isGriffin) else 6)) + u.get("bobOffset"))) * (4 if L.t(isGriffin) else 2))
	var scale = (1.35 if (u.get("type") == "GrandMaster") else (1.22 if L.t(isGriffin) else 1.0))
	var c = teamRGB(u.get("team"))
	LG.setColor(c.get(1), c.get(2), c.get(3), 0.75)
	LG.ellipse("fill", u.get("x"), (u.get("y") + ((20 if L.t(isGriffin) else 13) * scale)), (14 * scale), (6 * scale))
	var drawY = ((u.get("y") - (8 if L.t(isGriffin) else 0)) + bob_2)
	LG.setColor(u.get("color").get(1), u.get("color").get(2), u.get("color").get(3))
	LG.rectangle("fill", (u.get("x") - (10 * scale)), (drawY - (8 * scale)), (20 * scale), (18 * scale), 5)
	LG.setColor(0.99, 0.84, 0.65)
	LG.circle("fill", u.get("x"), (drawY - (14 * scale)), (7 * scale))
	LG.setColor(0.1, 0.11, 0.17)
	LG.printf((u.get("mark") if L.t(u.get("mark")) else "?"), (u.get("x") - 16), (drawY - (7 * scale)), 32, "center")
	drawUnitHpBar(u, u.get("x"), (drawY - (28 * scale)))

func drawBaseHpBar(x = null, y = null, hp = null, isBlue = null, topY = null, _x1 = null, _x2 = null, _x3 = null):
	var team = ("blue" if L.t(isBlue) else "red")
	var by = (y + 46)
	if (L.t(isBlue) and L.t(topY)):
		by = (topY - 12)
	hpBadgeBar(x, by, hp, baseMax(team), (World.get("baseLv").get(L.k(team)) if L.t(World.get("baseLv")) else 1), team, 140)

func drawBase(team = null, _x1 = null, _x2 = null, _x3 = null):
	var pos = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
	var hp = (World.get("blueBaseHp") if (team == "blue") else World.get("redBaseHp"))
	var set = teamSet(team)
	var b = (set.get("buildings").get("base") if L.t(set) else set)
	b = (TeamArt.styleBuilding(styleOf(team, "base"), "base") if L.t(TeamArt.styleBuilding(styleOf(team, "base"), "base")) else b)
	var baseTop = null
	LG.setColor(1, 1, 1)
	if L.t(World.get("castleBaked")):
		var s = (World.get("viewScale") if L.t(World.get("viewScale")) else 1)
		if (team == "blue"):
			drawBaseHpBar(pos.get("x"), pos.get("y"), hp, true, (pos.get("y") - L.div((World.get("blueCastleTop") if L.t(World.get("blueCastleTop")) else 170), s)))
		else:
			drawBaseHpBar(pos.get("x"), (pos.get("y") + L.div(((World.get("redBarDY") if L.t(World.get("redBarDY")) else 46) - 46), s)), hp, false)
		return
	if L.t(b):
		var __m = b.get("img").getDimensions()
		var iw = __m[0] if __m.size() > 0 else null
		var ih = __m[1] if __m.size() > 1 else null
		LG.draw(b.get("img"), pos.get("x"), (pos.get("y") + 40), 0, b.get("scale"), b.get("scale"), L.div(iw, 2), (ih - 8))
		var ht = 0
		if (L.t(World.get("baseHitT")) and L.t(World.get("baseHitT").get(L.k(team)))):
			ht = World.get("baseHitT").get(L.k(team))
		if (ht > 0):
			LG.setBlendMode("add")
			LG.setColor(0.99, 0.92, 0.83, (L.lmin(1, L.div(ht, 0.14)) * 0.45))
			LG.draw(b.get("img"), pos.get("x"), (pos.get("y") + 40), 0, b.get("scale"), b.get("scale"), L.div(iw, 2), (ih - 8))
			LG.setBlendMode("alpha")
			LG.setColor(1, 1, 1)
		var bottom = (pos.get("y") + 40)
		var top = (bottom - ((ih - 8) * b.get("scale")))
		baseTop = top
	else:
		var img = (Assets.get("baseBlue") if (team == "blue") else Assets.get("baseRed"))
		if L.t(img):
			LG.draw(img, pos.get("x"), pos.get("y"), 0, 0.55, 0.55, L.div(img.getWidth(), 2), L.div(img.getHeight(), 2))
	drawBaseHpBar(pos.get("x"), pos.get("y"), hp, (team == "blue"), baseTop)

func drawProjectilesAndFx(_x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	var __it271 = (World.get("projectiles") if L.t(World.get("projectiles")) else {})
	for _u in L.ipairs(__it271):
		var p = __it271[_u]
		var t = L.lmin(1, L.div(p.get("t"), p.get("dur")))
		var x = (p.get("x1") + ((p.get("x2") - p.get("x1")) * t))
		var arc = (70 if (p.get("kind") == "stone") else (8 if (L.ssub(p.get("kind"), 1, 2) == "p_") else 18))
		var y = ((p.get("y1") + ((p.get("y2") - p.get("y1")) * t)) - (sin((t * PI)) * arc))
		LG.setColor(1, 1, 1)
		if (((p.get("kind") == "arrow") and L.t(sh)) and L.t(sh.get("arrow"))):
			var dy = ((p.get("y2") - p.get("y1")) - ((cos((t * PI)) * PI) * arc))
			var ang = atan2(dy, (p.get("x2") - p.get("x1")))
			LG.draw(sh.get("arrow"), x, y, ang, 0.5, 0.5, 32, 32)
		elif (((p.get("kind") == "p_fire") or ((p.get("kind") == "p_water") and (not L.t(p.get("tint"))))) and L.t(PxFx.DEFS.get("proj_fire"))):
			var dy_2 = ((p.get("y2") - p.get("y1")) - ((cos((t * PI)) * PI) * arc))
			var ang_2 = atan2(dy_2, (p.get("x2") - p.get("x1")))
			if (p.get("kind") == "p_fire"):
				PxFx.drawProj("proj_fire", x, y, ang_2, 0.75, p.get("t"))
			else:
				PxFx.drawProj("proj_ice", x, y, ang_2, 0.65, p.get("t"))
		elif ((L.t(sh) and L.t(sh.get("proj"))) and L.t(sh.get("proj").get(L.k(p.get("kind"))))):
			var im = sh.get("proj").get(L.k(p.get("kind")))
			var ang_3 = atan2((p.get("y2") - p.get("y1")), (p.get("x2") - p.get("x1")))
			if (p.get("kind") == "p_wind"):
				ang_3 = (p.get("t") * 18)
			if (p.get("kind") == "p_arcane"):
				LG.setColor(0.81, 0.58, 1.0)
			var k = L.div(54, L.lmax(im.getWidth(), im.getHeight()))
			LG.setBlendMode("add")
			if L.t(p.get("tint")):
				LG.setColor(p.get("tint").get(1), p.get("tint").get(2), p.get("tint").get(3), 0.55)
			else:
				LG.setColor(1, 1, 1, 0.35)
			LG.draw(im, x, y, ang_3, (k * 1.35), (k * 1.35), L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
			LG.setBlendMode("alpha")
			if L.t(p.get("tint")):
				LG.setColor(p.get("tint").get(1), p.get("tint").get(2), p.get("tint").get(3))
			elif (p.get("kind") == "p_arcane"):
				LG.setColor(0.81, 0.58, 1.0)
			else:
				LG.setColor(1, 1, 1)
			LG.draw(im, x, y, ang_3, k, k, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
		elif (((p.get("kind") == "stone") and L.t(sh)) and L.t(sh.get("stone"))):
			var idx = (L.mod(L.floor_((p.get("t") * 12)), L.length(sh.get("stone").get("quads"))) + 1)
			LG.draw(sh.get("stone").get("img"), sh.get("stone").get("quads").get(L.k(idx)), x, y, 0, 0.35, 0.35, L.div(sh.get("stone").get("size"), 2), L.div(sh.get("stone").get("size"), 2))
		else:
			LG.setColor(0.97, 0.91, 0.63)
			LG.circle("fill", x, y, 3)
	var __it272 = (World.get("spriteFx") if L.t(World.get("spriteFx")) else {})
	for _u_2 in L.ipairs(__it272):
		var e = __it272[_u_2]
		var a = (sh.get("fx").get(L.k(e.get("kind"))) if L.t(sh) else sh)
		if (L.t(a) and (e.get("t") >= 0)):
			LG.setColor(1, 1, 1, (e.get("alpha") if L.t(e.get("alpha")) else 1))
			var n = L.length(a.get("quads"))
			var idx_2 = L.lmin(n, (L.floor_((L.div(e.get("t"), e.get("dur")) * n)) + 1))
			LG.draw(a.get("img"), a.get("quads").get(L.k(idx_2)), e.get("x"), e.get("y"), 0, e.get("scale"), e.get("scale"), L.div(a.get("size"), 2), L.div(a.get("size"), 2))
	var __it273 = (World.get("curses") if L.t(World.get("curses")) else {})
	for _u_3 in L.ipairs(__it273):
		var c = __it273[_u_3]
		var a_2 = L.lmin(1, L.div(c.get("t"), 2))
		var tt = LOV.timer_getTime()
		LG.setColor(0.45, 0.15, 0.6, (0.28 * a_2))
		LG.circle("fill", c.get("x"), c.get("y"), c.get("r"))
		LG.setLineWidth(4)
		LG.setColor(0.75, 0.4, 1.0, (0.7 * a_2))
		LG.circle("line", c.get("x"), c.get("y"), (c.get("r") * (0.92 + (0.05 * sin((tt * 3))))))
		for k_2 in range(0, int(5) + 1):
			var ang_4 = ((tt * 0.8) + L.div((k_2 * PI), 3))
			LG.circle("fill", (c.get("x") + ((cos(ang_4) * c.get("r")) * 0.7)), (c.get("y") + ((sin(ang_4) * c.get("r")) * 0.7)), 7)
		LG.setLineWidth(1)
	var pxRot = 0
	if L.t(World.get("viewRot")):
		pxRot = L.div(PI, 2)
	PxFx.draw_(pxRot)
	drawCritFx(sh)

func drawHeroShoutBubbles(_x1 = null, _x2 = null, _x3 = null):
	var font = LG.getFont()
	var vsc = (World.get("viewScale") if L.t(World.get("viewScale")) else 1)
	var minY = L.div((100 - (World.get("viewOY") if L.t(World.get("viewOY")) else 0)), vsc)
	var __it274 = World.get("units")
	for _u in L.ipairs(__it274):
		var u = __it274[_u]
		if ((((u.get("trait") == "king") and (u.get("hp") > 0)) and ((u.get("shoutT") if L.t(u.get("shoutT")) else 0) > 0)) and (u.get("shoutText") != "")):
			var a = L.lmin(1, L.div(u.get("shoutT"), 0.3))
			var pop = L.lmin(1, L.div((1.6 - u.get("shoutT")), 0.15))
			var sc = (0.85 + (0.1 * (1 - pop)))
			var tw = (font.getWidth(u.get("shoutText")) * sc)
			var bw = (tw + 28)
			var bh = ((font.getHeight() * sc) + 16)
			var bx = L.lmax(8, L.lmin(((World.get("mapW") - bw) - 8), (u.get("x") - L.div(bw, 2))))
			if L.t(World.get("viewRot")):
				bx = (u.get("x") - L.div(bw, 2))
			var by = (((u.get("headY") if L.t(u.get("headY")) else (u.get("y") - 80)) - bh) - 20)
			var bannerOn = ((L.length(World.get("heroShouts")) > 0) if L.t(World.get("heroShouts")) else (UI.get("drawBanner").get("timer") > 0))
			var topLimit = (L.div((260 - (World.get("viewOY") if L.t(World.get("viewOY")) else 0)), vsc) if L.t(bannerOn) else minY)
			var below = (by < topLimit)
			if L.t(World.get("viewRot")):
				below = false
			if L.t(below):
				by = (u.get("y") + 30)
			World_uprightBegin(u.get("x"), u.get("y"))
			var tc = teamRGB(u.get("team"))
			var tipX = L.lmax((bx + 14), L.lmin(((bx + bw) - 14), u.get("x")))
			LG.setColor(0, 0, 0, (0.3 * a))
			LG.rectangle("fill", (bx + 3), (by + 4), bw, bh, 12)
			LG.setColor(1, 1, 1, (0.97 * a))
			if L.t(below):
				LG.polygon("fill", (tipX - 10), (by + 1), (tipX + 10), (by + 1), tipX, (by - 14))
			else:
				LG.polygon("fill", (tipX - 10), ((by + bh) - 1), (tipX + 10), ((by + bh) - 1), tipX, ((by + bh) + 14))
			LG.rectangle("fill", bx, by, bw, bh, 12)
			LG.setColor(tc.get(1), tc.get(2), tc.get(3), (0.95 * a))
			LG.setLineWidth(3)
			LG.rectangle("line", bx, by, bw, bh, 12)
			LG.setLineWidth(1)
			LG.setColor(0.12, 0.08, 0.1, a)
			LG.printf(u.get("shoutText"), (bx - 150), (by + 8), L.div((bw + 300), sc), "center", 0, sc, sc)
			World_uprightEnd()

func drawHeroShoutBanners(W = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(World.get("heroShouts"))) or (L.length(World.get("heroShouts")) == 0)):
		return
	var font = LG.getFont()
	var fh = font.getHeight()
	var baseY = 122
	if ((UI.get("drawBanner").get("timer") > 0) or L.t(World.get("aimSkill"))):
		baseY = 180
	var __it275 = World.get("heroShouts")
	for i in L.ipairs(__it275):
		var sh = __it275[i]
		var isBlue = (sh.get("team") == "blue")
		var el = (sh.get("dur") - sh.get("t"))
		var a = L.lmin(1, L.div(sh.get("t"), 0.3))
		var slide = L.lmin(1, L.div(el, 0.18))
		var h = 72
		var ts = L.lmin(1, L.div(540, L.lmax(1, font.getWidth(sh.get("text")))))
		var w = ((96 + (font.getWidth(sh.get("text")) * ts)) + 32)
		var x = ((L.div(W, 2) - L.div(w, 2)) + ((1 - slide) * ((-160) if L.t(isBlue) else 160)))
		var y = (baseY + ((i - 1) * (h + 8)))
		var fill = ({1: 0.0, 2: 0.28, 3: 0.66} if L.t(isBlue) else {1: 0.61, 2: 0.14, 3: 0.17})
		var edge = ({1: 0.55, 2: 0.82, 3: 1.0} if L.t(isBlue) else {1: 1.0, 2: 0.55, 3: 0.5})
		LG.setColor(0, 0, 0, (0.35 * a))
		LG.rectangle("fill", (x + 4), (y + 5), w, h, 14)
		LG.setColor(fill.get(1), fill.get(2), fill.get(3), (0.9 * a))
		LG.rectangle("fill", x, y, w, h, 14)
		LG.setColor(1, 1, 1, (0.1 * a))
		LG.rectangle("fill", (x + 4), (y + 4), (w - 8), (h * 0.42), 10)
		LG.setColor(edge.get(1), edge.get(2), edge.get(3), a)
		LG.setLineWidth(3)
		LG.rectangle("line", x, y, w, h, 14)
		LG.setLineWidth(1)
		LobbyUI.drawHeroFace(Account, sh.get("heroId"), teamColor(sh.get("team")), (x + 8), (y + 6), (h - 12), edge, 1.05)
		LobbyUI.text(sh.get("text"), (x + 88), ((y + L.div(h, 2)) - L.div((fh * ts), 2)), (w - 100), "left", ts, {1: 1, 2: 0.95, 3: 0.75, 4: a})

func deckSlotPos(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [(BattleW - 58), (((BattleH - World.get("VIEW_BOTTOM")) - 72) - ((3 - i) * 156))]

func heroBtnPos(_x1 = null, _x2 = null, _x3 = null):
	return [84, (BattleH - 88), 42]

func drawSurrenderConfirmModal(_x1 = null, _x2 = null, _x3 = null):
	var __m = getSurrenderChoiceRects()
	var bx = __m[0] if __m.size() > 0 else null
	var by = __m[1] if __m.size() > 1 else null
	var boxW = __m[2] if __m.size() > 2 else null
	var boxH = __m[3] if __m.size() > 3 else null
	var yesX = __m[4] if __m.size() > 4 else null
	var yesY = __m[5] if __m.size() > 5 else null
	var yesW = __m[6] if __m.size() > 6 else null
	var yesH = __m[7] if __m.size() > 7 else null
	var noX = __m[8] if __m.size() > 8 else null
	var noY = __m[9] if __m.size() > 9 else null
	var noW = __m[10] if __m.size() > 10 else null
	var noH = __m[11] if __m.size() > 11 else null
	LG.setColor(0, 0, 0, 0.74)
	LG.rectangle("fill", 0, 0, World.get("winW"), World.get("winH"))
	UI_drawPanel(bx, by, boxW, boxH, 16, {1: 0.1, 2: 0.13, 3: 0.2, 4: 0.98}, {1: 0.95, 2: 0.42, 3: 0.38, 4: 0.95}, 2)
	LG.setColor(0.86, 0.25, 0.22, 0.22)
	LG.rectangle("fill", (bx + 2), (by + 2), (boxW - 4), 56, 14)
	LG.setColor(1.0, 0.88, 0.42)
	LG.printf("항복하시겠습니까?", bx, (by + 22), L.div(boxW, 1.2), "center", 0, 1.2, 1.2)
	LG.setColor(0.88, 0.89, 0.91)
	LG.printf("항복하면 이 전투는 패배로 기록돼요.", (bx + 16), (by + 78), (boxW - 32), "center")
	UI_drawButton(yesX, yesY, yesW, yesH, "항복한다", {1: 0.73, 2: 0.23, 3: 0.24}, {1: 1, 2: 1, 3: 1}, UI_isHovered(yesX, yesY, yesW, yesH, false), false, 10)
	UI_drawButton(noX, noY, noW, noH, "계속 싸운다", {1: 0.25, 2: 0.28, 3: 0.37}, {1: 0.97, 2: 0.96, 3: 0.94}, UI_isHovered(noX, noY, noW, noH, false), false, 10)

func drawCardArt(art = null, x = null, y = null, size = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(art)):
		return false
	if (L.t(Assets.get("ui")) and (L.ssub(art, 1, 5) == "icon_")):
		var im = Assets.get("ui").get("skill").get(L.k(L.ssub(art, 6)))
		if L.t(im):
			LG.setColor(1, 1, 1)
			LG.draw(im, x, y, 0, L.div(size, im.getWidth()), L.div(size, im.getHeight()))
			return true
	if (((art == "skill") and L.t(Assets.get("ui"))) and L.t(Assets.get("ui").get("skill").get("aoe"))):
		LG.setColor(1, 1, 1)
		LG.draw(Assets.get("ui").get("skill").get("aoe"), x, y, 0, L.div(size, Assets.get("ui").get("skill").get("aoe").getWidth()), L.div(size, Assets.get("ui").get("skill").get("aoe").getHeight()))
		return true
	var set = teamSet("blue")
	if (not L.t(set)):
		return false
	LG.setColor(1, 1, 1)
	if ((art == "King") or (art == "Special2")):
		LobbyUI.drawPortrait(LobbyUI.skinUnit(Account.get("skinId")), LobbyUI.skinGrade(Account.get("skinId"), Account), x, y, size, null)
		return true
	if (art == "tower"):
		var b = set.get("buildings").get("defense_tower")
		if L.t(b):
			var __m = b.get("img").getDimensions()
			var iw = __m[0] if __m.size() > 0 else null
			var ih = __m[1] if __m.size() > 1 else null
			var s = L.div(size, ih)
			LG.draw(b.get("img"), (x + L.div(size, 2)), y, 0, s, s, L.div(iw, 2), 0)
			return true
		return false
	if (art == "skill"):
		var sa = (Assets.get("heroArt").get(L.k((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human"))) if L.t(Assets.get("heroArt")) else Assets.get("heroArt"))
		if (L.t(sa) and L.t(sa.get("icon"))):
			LG.draw(sa.get("icon"), x, y, 0, L.div(size, sa.get("icon").getWidth()), L.div(size, sa.get("icon").getHeight()))
			return true
		return (UISkin.icon("sword", (x + 8), (y + 8), (size - 16)) if L.t(UISkin.ready_) else UISkin.ready_)
	var kind = ("pawn" if (art == "pawn") else TeamArt.unitKind(art, null))
	var spr = set.get("units").get(L.k(kind))
	var a = ((spr.get("idle") if L.t(spr.get("idle")) else spr.get("run")) if L.t(spr) else spr)
	if (not L.t(a)):
		return false
	var fs = a.get("size")
	var s_2 = L.div(size, (fs * 0.55))
	LG.draw(a.get("img"), a.get("quads").get(1), (x + L.div(size, 2)), (y + (size * 0.98)), 0, s_2, s_2, L.div(fs, 2), (a.get("footY") if L.t(a.get("footY")) else (fs * 0.72)))
	return true

func drawCardModal(titleText = null, cards = null, withReroll = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.74)
	LG.rectangle("fill", 0, 0, World.get("winW"), World.get("winH"))
	var __m = getCardRect(1)
	var _u = __m[0] if __m.size() > 0 else null
	var firstY = __m[1] if __m.size() > 1 else null
	var titleW = 640
	var titleH = 64
	var titleX = L.div((World.get("winW") - titleW), 2)
	var titleY = (firstY - 96)
	LG.setColor(1, 1, 1)
	if (not (L.t(UISkin.ready_) and L.t(UISkin.ribbon(titleX, titleY, titleW, titleH, 3)))):
		UI_drawPanel(titleX, (titleY + 8), titleW, 48, 12, {1: 0.1, 2: 0.13, 3: 0.22, 4: 0.96}, {1: 0.95, 2: 0.8, 3: 0.32, 4: 0.85}, 1.5)
	LG.setColor(0.24, 0.13, 0.1)
	LG.printf(titleText, (titleX + 70), (titleY + 22), (titleW - 140), "center")
	for i in L.ipairs(cards):
		var c = cards[i]
		var __m_2 = getCardRect(i)
		var cx = __m_2[0] if __m_2.size() > 0 else null
		var cy = __m_2[1] if __m_2.size() > 1 else null
		var cw = __m_2[2] if __m_2.size() > 2 else null
		var ch = __m_2[3] if __m_2.size() > 3 else null
		var hovered = UI_isHovered(cx, cy, cw, ch, false)
		var drawY = ((cy - 4) if L.t(hovered) else cy)
		if L.t(c.get("recommended")):
			var tt = LOV.timer_getTime()
			var pulse = (0.5 + (0.5 * sin((tt * 5))))
			LG.setColor(0.98, 0.81, 0.3, (0.25 + (0.25 * pulse)))
			LG.rectangle("fill", (cx - 14), (drawY - 14), (cw + 28), (ch + 28), 22)
			LG.setColor(1.0, 0.88, 0.37, (0.7 + (0.3 * pulse)))
			LG.setLineWidth(6)
			LG.rectangle("line", (cx - 7), (drawY - 7), (cw + 14), (ch + 14), 18)
			LG.setLineWidth(1)
			var per = (2 * ((cw + ch) + 28))
			var d = L.mod((tt * 360), per)
			var px = null
			var py = null
			if (d < (cw + 14)):
				var __a276 = ((cx - 7) + d)
				var __a277 = (drawY - 7)
				px = __a276
				py = __a277
			elif (d < ((cw + ch) + 28)):
				var __a278 = ((cx + cw) + 7)
				var __a279 = ((drawY - 7) + ((d - cw) - 14))
				px = __a278
				py = __a279
			elif (d < (((2 * cw) + ch) + 42)):
				var __a280 = (((cx + cw) + 7) - (((d - cw) - ch) - 28))
				var __a281 = ((drawY + ch) + 7)
				px = __a280
				py = __a281
			else:
				var __a282 = (cx - 7)
				var __a283 = (((drawY + ch) + 7) - (((d - (2 * cw)) - ch) - 42))
				px = __a282
				py = __a283
			LG.setColor(1.0, 0.99, 0.73, 0.95)
			LG.circle("fill", px, py, 7)
			LG.setColor(1.0, 0.91, 0.44, 0.4)
			LG.circle("fill", px, py, 14)
		var borderCol = ({1: 1.0, 2: 0.95, 3: 0.55, 4: 1.0} if L.t(hovered) else ({1: 1.0, 2: 0.88, 3: 0.28, 4: 1.0} if L.t(c.get("recommended")) else {1: c.get("color").get(1), 2: c.get("color").get(2), 3: c.get("color").get(3), 4: 0.9}))
		UI_drawPanel(cx, drawY, cw, ch, 14, {1: 0.1, 2: 0.13, 3: 0.2, 4: 0.98}, borderCol, (2.5 if (L.t(hovered) or L.t(c.get("recommended"))) else 1.8))
		var ci = UISkin.colorIndex(c.get("color"))
		LG.setColor(1, 1, 1)
		if (not (L.t(UISkin.ready_) and L.t(UISkin.ribbonSmall((cx + 14), (drawY + 8), (cw - 28), 44, ci)))):
			LG.setColor(c.get("color").get(1), c.get("color").get(2), c.get("color").get(3), 0.95)
			LG.rectangle("fill", (cx + 2), (drawY + 2), (cw - 4), 42, 12)
		var cts = L.lmax(0.72, L.lmin(1.05, L.div((cw - 60), L.lmax(1, LG.getFont().getWidth(c.get("title"))))))
		var cty = ((drawY + 18) + ((1.05 - cts) * 14))
		LG.setColor(0, 0, 0, 0.5)
		LG.printf(c.get("title"), (cx + 31), (cty + 1), L.div((cw - 60), cts), "center", 0, cts, cts)
		LG.setColor(1, 1, 1)
		LG.printf(c.get("title"), (cx + 30), cty, L.div((cw - 60), cts), "center", 0, cts, cts)
		if L.t(c.get("recommended")):
			var bob = (sin((LOV.timer_getTime() * 4)) * 3)
			var rw = 150
			var rh = 40
			var rx = ((cx + L.div(cw, 2)) - L.div(rw, 2))
			var ry = ((drawY - 30) + bob)
			LG.setColor(0.45, 0.27, 0.14)
			LG.rectangle("fill", (rx + 3), (ry + 4), rw, rh, 12)
			LG.setColor(0.99, 0.82, 0.31)
			LG.rectangle("fill", rx, ry, rw, rh, 12)
			LG.setColor(1, 1, 1, 0.45)
			LG.rectangle("fill", (rx + 6), (ry + 4), (rw - 12), 10, 6)
			LG.setColor(0.26, 0.13, 0.1)
			var ffh = LG.getFont().getHeight()
			LG.printf("★ 추천 ★", rx, ((ry + L.div(rh, 2)) - L.div((ffh * 1.2), 2)), L.div(rw, 1.2), "center", 0, 1.2, 1.2)
		var artX = (cx + 22)
		var artY = (drawY + 58)
		var artS = 84
		var hasArt = drawCardArt(c.get("art"), artX, artY, artS)
		var tx = ((cx + 120) if L.t(hasArt) else (cx + 20))
		LG.setColor(0.96, 0.95, 0.94)
		LG.printf(c.get("desc"), tx, (drawY + 66), (((cx + cw) - 20) - tx), ("left" if L.t(hasArt) else "center"))
		var affordable = ((not L.t(c.get("cost"))) or (World.get("blueGold") >= c.get("cost")))
		if L.t(affordable):
			LG.setColor((1 if L.t(hovered) else 0.85), (0.96 if L.t(hovered) else 0.9), (0.65 if L.t(hovered) else 0.75))
			LG.printf(("눌러서 선택" if L.t(hovered) else "선택 가능"), tx, ((drawY + ch) - 34), (((cx + cw) - 20) - tx), "right")
		else:
			LG.setColor(0.98, 0.52, 0.41)
			LG.printf(("골드 부족 (" + L.tostring(c.get("cost")) + "G)"), tx, ((drawY + ch) - 34), (((cx + cw) - 20) - tx), "right")
	var __m_3 = getChoiceModalButtons(withReroll)
	var closeBtn = __m_3[0] if __m_3.size() > 0 else null
	var rerollBtn = __m_3[1] if __m_3.size() > 1 else null
	UI_drawButton(closeBtn.get("x"), closeBtn.get("y"), closeBtn.get("w"), closeBtn.get("h"), "닫기", {1: 0.23, 2: 0.26, 3: 0.35}, {1: 0.94, 2: 0.94, 3: 0.94}, UI_isHovered(closeBtn.get("x"), closeBtn.get("y"), closeBtn.get("w"), closeBtn.get("h"), false), false, 10, 1.1)
	if L.t(rerollBtn):
		var canReroll = (World.get("blueGold") >= UI.get("REROLL_COST"))
		UI_drawButton(rerollBtn.get("x"), rerollBtn.get("y"), rerollBtn.get("w"), rerollBtn.get("h"), ("다시 뽑기 (" + L.tostring(UI.get("REROLL_COST")) + "G)"), {1: 0.7, 2: 0.22, 3: 0.22}, {1: 1, 2: 1, 3: 1}, (UI_isHovered(rerollBtn.get("x"), rerollBtn.get("y"), rerollBtn.get("w"), rerollBtn.get("h"), false) if L.t(canReroll) else canReroll), (not L.t(canReroll)), 10, 1.1)

func drawMatchingScreen(_x1 = null, _x2 = null, _x3 = null):
	var m = UI.get("matching")
	if (not L.t(m)):
		return
	var mine = {}
	var __it284 = (Account.get("cardDeck") if L.t(Account.get("cardDeck")) else {})
	for _u in L.ipairs(__it284):
		var id = __it284[_u]
		if (((id != "") and (L.length(mine) < 3)) and L.t(LOV.filesystem_getInfo(("art/cards_cut/" + L.tostring(id) + "_g1.png")))):
			var g = (CardGrade.of(Account, id) if L.t(CardGrade.of(Account, id)) else 1)
			L.tinsert(mine, (L.tostring(id) + "_g" + L.tostring(L.tostring(g))))
	if (L.length(mine) == 0):
		mine = {1: "Knight_g1", 2: "Archer_g1", 3: "Lancer_g1"}
	var ctx = {"t": m.get("t"), "dur": 2.4, "myUnits": mine, "searching": ("상대를 찾는 중... " + L.tostring(L.tostring((m.get("shown") if L.t(m.get("shown")) else "")))), "myName": (Account.get("nickname") if L.t(Account.get("nickname")) else ""), "myInfo": ("Lv." + L.tostring(L.tostring((Account.get("level") if L.t(Account.get("level")) else 1))) + "  ·  트로피 " + L.tostring(L.tostring((Account.get("vp") if L.t(Account.get("vp")) else 0)))), "myFace": LobbyUI.skinUnit(Account.get("skinId")), "myGrade": LobbyUI.skinGrade(Account.get("skinId"), Account)}
	var f = m.get("found")
	if L.t(f):
		ctx["ft"] = m.get("foundT")
		ctx["oppName"] = (f.get("name") if L.t(f.get("name")) else "")
		ctx["oppInfo"] = ("Lv." + L.tostring(L.tostring((f.get("level") if L.t(f.get("level")) else 1))) + "  ·  트로피 " + L.tostring(L.tostring((f.get("vp") if L.t(f.get("vp")) else 0))))
		var pool = UnitCatalog.ofRace((f.get("race") if L.t(f.get("race")) else "goblin"))
		if (not L.t(f.get("vsUnits"))):
			f["vsUnits"] = {}
			for k in range(1, int(L.lmin(3, L.length(pool))) + 1):
				var id_2 = pool.get(L.k((L.mod(((k * 3) + (f.get("level") if L.t(f.get("level")) else 1)), L.length(pool)) + 1)))
				if L.t(LOV.filesystem_getInfo(("art/cards_cut/" + L.tostring(id_2) + "_g1.png"))):
					L.tinsert(f.get("vsUnits"), (L.tostring(id_2) + "_g1"))
		ctx["oppUnits"] = f.get("vsUnits")
		if (f.get("race") == "skeleton"):
			ctx["oppFace"] = "skel_sword"
		else:
			ctx["oppFace"] = "gob_warrior"
	VsScreen.draw_(ctx)

func cardNameOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var c = UnitCatalog.get_(id)
	if (L.t(c) and L.t(c.get("name"))):
		return c.get("name")
	var deckAvgMana = func(_x1 = null, _x2 = null, _x3 = null):
		return L.format("%.1f", [CardDeck.avgCost(Account, ArmyUI.costOf)])
	var __lf285 = func(t = null, _x1 = null, _x2 = null, _x3 = null):
		var need = (L.tostring((LobbyUI.CHEST_WINS - (Account.get("chestWins") if L.t(Account.get("chestWins")) else 0))) + "승 더")
		var deckArt = null
		var d1 = (Account.get("cardDeck").get(1) if L.t(Account.get("cardDeck")) else Account.get("cardDeck"))
		if ((L.type_(d1) == "string") and (d1 != "")):
			deckArt = TeamArt.cardArtPath(d1, CardGrade.of(Account, d1))
		var mapIndex = StageMaps.indexForStage(Account.get("stage"))
		var mi = StageMaps.load_(mapIndex)
		var arena = ("아레나 " + L.tostring(L.tostring(mapIndex)))
		if (L.t(mi) and L.t(mi.get("name"))):
			arena = (L.tostring(arena) + " · " + L.tostring(mi.get("name")))
		return {"t": t, "level": Account.get("level"), "exp": Account.get("exp"), "maxExp": Account.get("maxExp"), "gold": Account.get("gold"), "gems": Account.get("gems"), "vp": Account.get("vp"), "name": Account.get("nickname"), "badgeId": BadgeArt.current(Account), "pendingChests": Account.get("pendingChests"), "chestNeed": need, "faceUnit": LobbyUI.skinUnit(Account.get("skinId")), "faceGrade": LobbyUI.skinGrade(Account.get("skinId"), Account), "deckArt": deckArt, "arenaName": arena}
	lobbyHudCtx = __lf285
	var __lf286 = func(_x1 = null, _x2 = null, _x3 = null):
		var deck = {}
		for i in range(1, int(8) + 1):
			var id_2 = (Account.get("cardDeck").get(i) if L.t(Account.get("cardDeck")) else Account.get("cardDeck"))
			if ((L.type_(id_2) == "string") and (id_2 != "")):
				var g = CardGrade.of(Account, id_2)
				var pr = (Account.get("unitProgress").get(L.k(id_2)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
				var lv = 1
				if (L.t(pr) and L.t(pr.get("level"))):
					lv = pr.get("level")
				L.tinsert(deck, {"id": id_2, "name": cardNameOf(id_2), "art": TeamArt.cardArtPath(id_2, g), "lv": lv, "grade": g})
		var found = 0
		var total = 0
		var __it287 = UnitCatalog.LIST
		for _u in L.ipairs(__it287):
			var u = __it287[_u]
			total = (total + 1)
			var pr_2 = (Account.get("unitProgress").get(L.k(u.get("id"))) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
			if (L.t(pr_2) and ((pr_2.get("level") if L.t(pr_2.get("level")) else 0) > 0)):
				found = (found + 1)
		var fav = "-"
		if L.t(deck.get(1)):
			fav = deck.get(1).get("name")
		var mapIndex = StageMaps.indexForStage(Account.get("stage"))
		var mi = StageMaps.load_(mapIndex)
		var arena = ("아레나 " + L.tostring(L.tostring(mapIndex)))
		if (L.t(mi) and L.t(mi.get("name"))):
			arena = (L.tostring(arena) + "\n" + L.tostring(mi.get("name")))
		var ms = (Account.get("matchStats") if L.t(Account.get("matchStats")) else {})
		var __lf288 = func(x = null, y = null, s = null, _x1 = null, _x2 = null, _x3 = null):
			LobbyUI.drawAvatar(Account.get("skinId"), Account.get("playerColor"), x, y, s)
		return {"name": Account.get("nickname"), "idText": ("#" + L.tostring(L.supper(L.ssub((Account.get("uuid") if L.t(Account.get("uuid")) else ""), 1, 8)))), "level": Account.get("level"), "wins": (ms.get("wins") if L.t(ms.get("wins")) else 0), "streak": (Account.get("winStreak") if L.t(Account.get("winStreak")) else 0), "vp": (Account.get("vp") if L.t(Account.get("vp")) else 0), "maxVp": L.lmax((Account.get("vpBest") if L.t(Account.get("vpBest")) else 0), (Account.get("vp") if L.t(Account.get("vp")) else 0)), "arena": arena, "deck": deck, "avgMana": deckAvgMana.call(), "found": found, "total": total, "fav": fav, "perfect": (Account.get("perfectWins") if L.t(Account.get("perfectWins")) else 0), "chests": (Account.get("chestsOpened") if L.t(Account.get("chestsOpened")) else 0), "faceId": Account.get("skinId"), "drawAvatar": __lf288}
	profileViewCtx = __lf286
	return ArmyUI.unitName(id)

func drawMobileIntroScreen(_x1 = null, _x2 = null, _x3 = null):
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LG.clear(0.26, 0.55, 0.58)
	LG.push()
	LG.translate(0, VILLAGE_DY)
	VillageScene.draw_(Account, LOV.timer_getTime(), PortraitW, PortraitH, cardNameOf)
	LG.pop()
	var tNow = LOV.timer_getTime()
	LobbyHud.draw_(lobbyHudCtx.call(tNow))
	LobbyUI.drawNav("battle", {"quest": MetaSys.countClaimableQuests(Account), "army": ArmyUI.countUpgradable(Account)})
	if L.t(LobbyUI.isOpen()):
		LobbyUI.drawProfilePopup(Account)
	ProfileView.draw_(profileViewCtx.call(), tNow)
	if L.t(DeckView.isOpen()):
		var pc = profileViewCtx.call()
		var __it289 = pc.get("deck")
		for _u in L.ipairs(__it289):
			var c = __it289[_u]
			c["cost"] = ArmyUI.costOf(c.get("id"))
		pc["account"] = Account
		DeckView.draw_(pc, tNow)
	if L.t(UI.get("matching")):
		drawMatchingScreen()
	if L.t(UI.get("chestAnim")):
		var ct = (LOV.timer_getTime() - UI.get("chestAnim").get("start"))
		var W = PortraitW
		var H = PortraitH
		LG.setColor(0.07, 0.08, 0.15, L.lmin(0.8, (ct * 3)))
		LG.rectangle("fill", 0, 0, W, H)
		var cx = L.div(W, 2)
		var cy = (H * 0.52)
		var opened = (ct >= 0.7)
		var im = (LobbyUI.chestOpenImg if L.t(opened) else LobbyUI.chestImg)
		if L.t(opened):
			var ot = (ct - 0.7)
			for k in range(0, int(11) + 1):
				var a = (L.div((k * PI), 6) + (ot * 0.8))
				LG.setColor(1.0, 0.85, 0.36, (0.22 * L.lmin(1, (ot * 3))))
				LG.polygon("fill", cx, (cy - 60), (cx + (cos((a - 0.12)) * 520)), ((cy - 60) + (sin((a - 0.12)) * 520)), (cx + (cos((a + 0.12)) * 520)), ((cy - 60) + (sin((a + 0.12)) * 520)))
			for k_2 in range(1, int(14) + 1):
				var ang = (L.div((-PI), 2) + ((k_2 - 7.5) * 0.16))
				var sp = (420 + L.mod((k_2 * 37), 160))
				var px = (cx + ((cos(ang) * sp) * ot))
				var py = (((cy - 60) + ((sin(ang) * sp) * ot)) + ((900 * ot) * ot))
				var ic = (LobbyUI.ui.get("gem") if (L.mod(k_2, 3) == 0) else LobbyUI.ui.get("gold"))
				if (L.t(ic) and (ot < 1.0)):
					LG.setColor(1, 1, 1, (1 - ot))
					LG.draw(ic, (px - 18), (py - 18), ((ot * 6) + k_2), L.div(36, ic.getWidth()), L.div(36, ic.getHeight()), L.div(ic.getWidth(), 2), L.div(ic.getHeight(), 2))
		if L.t(im):
			var size = 300
			var sh = 0
			if (not L.t(opened)):
				sh = ((sin((ct * 60)) * 10) * L.div(ct, 0.7))
			var pop = 1
			if L.t(opened):
				pop = (1 + (0.25 * L.lmax(0, (1 - ((ct - 0.7) * 4)))))
			var k_3 = (L.div(size, im.getWidth()) * pop)
			LG.setColor(0, 0, 0, 0.35)
			LG.ellipse("fill", cx, ((cy + L.div(size, 2)) - 10), (size * 0.4), 18)
			LG.setColor(1, 1, 1)
			LG.draw(im, (cx + sh), (cy + L.div(size, 2)), (((sin((ct * 45)) * 0.06) * L.div(ct, 0.7)) if (not L.t(opened)) else 0), k_3, k_3, L.div(im.getWidth(), 2), im.getHeight())
		if (L.t(opened) and (ct < 0.95)):
			LG.setColor(1.0, 0.97, 0.87, (0.9 * (1 - L.div((ct - 0.7), 0.25))))
			LG.rectangle("fill", 0, 0, W, H)
		LG.setColor(1.0, 0.92, 0.6)
		LG.printf(("보물 상자 개봉!" if L.t(opened) else "두근두근..."), 0, (cy + 200), L.div(W, 1.6), "center", 0, 1.6, 1.6)
		if (ct >= 1.7):
			UI["chestAnim"] = null
			HeroInv.openScreen("chest", Account)
	LobbyUI.drawToast(PortraitW, PortraitH)
	Tut_draw(PortraitW, PortraitH)
	if L.t(StudioSplash.active()):
		StudioSplash.draw_(PortraitW, PortraitH)
	else:
		LobbyUI.drawSplash(PortraitW, PortraitH)
		LobbyUI.drawTitleScreen(PortraitW, PortraitH)
	LG.pop()

func drawTreeItem(t = null, _x1 = null, _x2 = null, _x3 = null):
	drawTree(t.get("x"), t.get("y"), t.get("kind"))

func depthStaticPrepare(_x1 = null, _x2 = null, _x3 = null):
	var sig = 0
	var n = 0
	var __it290 = World.get("rocks")
	for _u in L.ipairs(__it290):
		var r = __it290[_u]
		n = (n + 1)
		sig = ((sig + (r.get("x") * 1.31)) + (r.get("y") * 0.77))
	var __it291 = (World.get("decos") if L.t(World.get("decos")) else {})
	for _u_2 in L.ipairs(__it291):
		var d = __it291[_u_2]
		n = (n + 1)
		sig = ((sig + (d.get("x") * 0.59)) + (d.get("y") * 1.43))
	var __it292 = World.get("trees")
	for _u_3 in L.ipairs(__it292):
		var t = __it292[_u_3]
		n = (n + 1)
		sig = (((sig + (t.get("x") * 1.07)) + (t.get("y") * 0.43)) + ((t.get("kind") if L.t(t.get("kind")) else 0) * 3.3))
	sig = ((sig + (n * 100003)) + (7 if L.t(World.get("viewRot")) else 0))
	if (sig == depthStatic.get("sig")):
		return
	var L2 = {}
	var k = 0
	var rot = World.get("viewRot")
	var __it293 = World.get("rocks")
	for _u_4 in L.ipairs(__it293):
		var r_2 = __it293[_u_4]
		k = (k + 1)
		L2[L.k(k)] = {"y": ((6 - r_2.get("x")) if L.t(rot) else (r_2.get("y") + 6)), "fn": drawRock, "a": r_2, "ax": r_2.get("x"), "ay": r_2.get("y")}
	var __it294 = (World.get("decos") if L.t(World.get("decos")) else {})
	for _u_5 in L.ipairs(__it294):
		var d_2 = __it294[_u_5]
		k = (k + 1)
		L2[L.k(k)] = {"y": ((-d_2.get("x")) if L.t(rot) else d_2.get("y")), "fn": drawDeco, "a": d_2, "ax": d_2.get("x"), "ay": d_2.get("y")}
	var __it295 = World.get("trees")
	for _u_6 in L.ipairs(__it295):
		var t_2 = __it295[_u_6]
		k = (k + 1)
		L2[L.k(k)] = {"y": ((16 - t_2.get("x")) if L.t(rot) else (t_2.get("y") + 16)), "fn": drawTreeItem, "a": t_2, "ax": t_2.get("x"), "ay": t_2.get("y")}
	var __lf296 = func(p = null, q = null, _x1 = null, _x2 = null, _x3 = null):
		return (p.get("y") < q.get("y"))
	L.tsort(L2, __lf296)
	depthStatic["list"] = L2
	depthStatic["n"] = k
	depthStatic["sig"] = sig

func depthPush(y = null, fn = null, a = null, b = null, ax = null, ay = null, _x1 = null, _x2 = null, _x3 = null):
	var n = (depthDyn.get("n") + 1)
	depthDyn["n"] = n
	var e = depthDyn.get("list").get(L.k(n))
	if (not L.t(e)):
		e = {"y": 0, "fn": false, "a": false, "b": false, "ax": 0, "ay": 0}
		depthDyn.get("list")[L.k(n)] = e
	if L.t(World.get("viewRot")):
		y = ((y - ay) - ax)
	e["y"] = y
	e["fn"] = fn
	e["a"] = a
	e["b"] = b
	e["ax"] = ax
	e["ay"] = ay

func depthDrawAll(_x1 = null, _x2 = null, _x3 = null):
	var D = depthDyn.get("list")
	var nD = depthDyn.get("n")
	for i in range(2, int(nD) + 1):
		var e = D.get(i)
		var ey = e.get("y")
		var j = (i - 1)
		while ((j >= 1) and (D.get(L.k(j)).get("y") > ey)):
			D[L.k((j + 1))] = D.get(L.k(j))
			j = (j - 1)
		D[L.k((j + 1))] = e
	var S = depthStatic.get("list")
	var nS = depthStatic.get("n")
	var i_2 = 1
	var j_2 = 1
	while ((i_2 <= nS) or (j_2 <= nD)):
		var e_2 = null
		if ((j_2 > nD) or ((i_2 <= nS) and (S.get(L.k(i_2)).get("y") <= D.get(L.k(j_2)).get("y")))):
			e_2 = S.get(L.k(i_2))
			i_2 = (i_2 + 1)
		else:
			e_2 = D.get(L.k(j_2))
			j_2 = (j_2 + 1)
		if L.t(World.get("viewRot")):
			World_uprightBegin(e_2.get("ax"), e_2.get("ay"))
			e_2.get("fn").call(e_2.get("a"), e_2.get("b"))
			World_uprightEnd()
		else:
			e_2.get("fn").call(e_2.get("a"), e_2.get("b"))
	depthDyn["n"] = 0

func currentSectionKey(_x1 = null, _x2 = null, _x3 = null):
	if L.t(MetaSys.isOpen()):
		return ("meta:" + L.tostring(L.tostring(MetaSys.activeScreen)))
	if L.t(HeroInv.isOpen()):
		return "chest"
	if L.t(ArmyUI.isOpen()):
		return ("army:" + L.tostring(L.tostring(ArmyUI.tab)))
	return "lobby"

func drawSectionTransition(_x1 = null, _x2 = null, _x3 = null):
	var key = currentSectionKey()
	var now = LOV.timer_getTime()
	if (key != sectionKey):
		if (sectionKey != null):
			sectionT = now
		sectionKey = key
	var k = L.div((now - sectionT), 0.28)
	if ((k >= 1) or (k < 0)):
		return
	LG.push()
	LG.scale(L.div(LG.getWidth(), PortraitW), L.div(LG.getHeight(), PortraitH))
	LG.setColor(0.05, 0.07, 0.15, ((0.55 * (1 - k)) * (1 - k)))
	LG.rectangle("fill", 0, 0, PortraitW, PortraitH)
	LG.setColor(1.0, 0.84, 0.37, (0.35 * (1 - k)))
	LG.rectangle("fill", 0, ((PortraitH * k) - 6), PortraitW, 6)
	LG.pop()
	LG.setColor(1, 1, 1)

func love_draw(_x1 = null, _x2 = null, _x3 = null):
	if (World.get("gamePhase") != "title"):
		LG.clear(0, 0, 0)
		LG.push()
		LG.translate(Screen.get("ox"), Screen.get("oy"))
		LG.scale(Screen.get("scale"), Screen.get("scale"))
		if (((Screen.get("scale") != 1) or (Screen.get("ox") != 0)) or (Screen.get("oy") != 0)):
			var tx = L.floor_(((World.get("topExtra") if L.t(World.get("topExtra")) else 0) * Screen.get("scale")))
			LG.setScissor(Screen.get("ox"), (Screen.get("oy") - tx), L.ceil_((BattleW * Screen.get("scale"))), (L.ceil_((BattleH * Screen.get("scale"))) + tx))
		drawBattleScreen()
		LG.setScissor()
		LG.pop()
		return
	if (World.get("gamePhase") == "title"):
		if L.t(MetaSys.isOpen()):
			MetaSys.draw_(Account, UI, HeroInv, PortraitW, PortraitH)
		elif L.t(HeroInv.isOpen()):
			HeroInv.draw_(Account, UI, Assets, PortraitW, PortraitH)
			LG.push()
			LG.scale(L.div(LG.getWidth(), PortraitW), L.div(LG.getHeight(), PortraitH))
			LobbyUI.drawNav("hero", {"quest": MetaSys.countClaimableQuests(Account), "army": ArmyUI.countUpgradable(Account)})
			LG.pop()
		elif L.t(ArmyUI.isOpen()):
			ArmyUI.draw_(Account, PortraitW, PortraitH)
		else:
			drawMobileIntroScreen()
		if L.t(MetaSys.reveal):
			LG.push()
			LG.scale(L.div(LG.getWidth(), PortraitW), L.div(LG.getHeight(), PortraitH))
			MetaSys.drawReveal(PortraitW, PortraitH, Account, HeroInv)
			LG.pop()
		drawSectionTransition()
		return

func drawBattleScreen(_x1 = null, _x2 = null, _x3 = null):
	var W = BattleW
	var H = BattleH
	var T = (World.get("topExtra") if L.t(World.get("topExtra")) else 0)
	LG.setColor(0.09, 0.1, 0.16)
	LG.rectangle("fill", 0, (-T), W, (H + T))
	World_computeView()
	var vs = World.get("viewScale")
	LG.setColor(0.13, 0.11, 0.15)
	LG.rectangle("fill", (World.get("viewOX") - 6), (World.get("viewOY") - 6), ((World.get("mapH") * vs) + 12), ((World.get("mapW") * vs) + 12), 10)
	LG.push()
	var shx = 0
	var shy = 0
	if ((World.get("shake") if L.t(World.get("shake")) else 0) > 0):
		shx = ((((L.random() * 2) - 1) * World.get("shake")) * 0.7)
		shy = (((L.random() * 2) - 1) * World.get("shake"))
	LG.translate((World.get("viewOX") + shx), ((World.get("viewOY") + (World.get("mapW") * vs)) + shy))
	LG.rotate(L.div((-PI), 2))
	LG.scale(vs, vs)
	if (not L.t(drawGround())):
		LG.setColor(0.25, 0.52, 0.23)
		LG.rectangle("fill", 0, 0, World.get("mapW"), World.get("mapH"))
	drawWeatherGround()
	var __it297 = (World.get("ponds") if L.t(World.get("ponds")) else {})
	for _u in L.ipairs(__it297):
		var p = __it297[_u]
		drawPond(p)
	var __it298 = World.get("bushes")
	for _u_2 in L.ipairs(__it298):
		var b = __it298[_u_2]
		drawBush(b)
	drawSummonFx(true)
	depthStaticPrepare()
	var __it299 = (World.get("sheep") if L.t(World.get("sheep")) else {})
	for _u_3 in L.ipairs(__it299):
		var s = __it299[_u_3]
		depthPush((s.get("y") + 4), drawSheep, s, null, s.get("x"), s.get("y"))
	var bm = World.get("blueMinePos")
	var rm = World.get("redMinePos")
	var bbp = World.get("blueBasePos")
	var rbp = World.get("redBasePos")
	depthPush((bbp.get("y") + 40), drawBase, "blue", null, bbp.get("x"), bbp.get("y"))
	depthPush((rbp.get("y") + 40), drawBase, "red", null, rbp.get("x"), rbp.get("y"))
	var __it300 = World.get("blueSlots")
	for _u_4 in L.ipairs(__it300):
		var slot = __it300[_u_4]
		if L.t(slot.get("building")):
			depthPush((slot.get("y") + 30), drawBuilding, slot, "blue", slot.get("x"), slot.get("y"))
	var __it301 = World.get("redSlots")
	for _u_5 in L.ipairs(__it301):
		var slot_2 = __it301[_u_5]
		if L.t(slot_2.get("building")):
			depthPush((slot_2.get("y") + 30), drawBuilding, slot_2, "red", slot_2.get("x"), slot_2.get("y"))
	var __it302 = World.get("workers")
	for _u_6 in L.ipairs(__it302):
		var w = __it302[_u_6]
		depthPush((w.get("y") + 12), drawWorker, w, null, w.get("x"), w.get("y"))
	var __it303 = World.get("units")
	for _u_7 in L.ipairs(__it303):
		var u = __it303[_u_7]
		depthPush(((u.get("y") + 14) + (40 if L.t(u.get("isAir")) else 0)), drawUnit, u, null, u.get("x"), u.get("y"))
	depthDrawAll()
	drawSummonFx(false)
	drawProjectilesAndFx()
	var __it304 = World.get("areaEffects")
	for _u_8 in L.ipairs(__it304):
		var fx = __it304[_u_8]
		var ratio = L.div(fx.get("timer"), fx.get("maxTimer"))
		if L.t(fx.get("sprite")):
			var n = L.length(fx.get("frames"))
			var idx = L.lmin(n, (L.floor_(((1 - ratio) * n)) + 1))
			var __m = fx.get("frames").get(L.k(idx)).getViewport()
			var _u_9 = __m[0] if __m.size() > 0 else null
			var _u_10 = __m[1] if __m.size() > 1 else null
			var fw = __m[2] if __m.size() > 2 else null
			var s_2 = L.div(fx.get("radius"), (fw * 0.31))
			if L.t(fx.get("enemyTint")):
				if (fx.get("blend") == "alpha"):
					LG.setColor(0.87, 0.79, 0.81)
				else:
					LG.setColor(0.96, 0.42, 0.47)
			else:
				LG.setColor(1, 1, 1)
			LG.setBlendMode((fx.get("blend") if L.t(fx.get("blend")) else "add"))
			World_uprightBegin(fx.get("x"), fx.get("y"))
			LG.draw(fx.get("sprite"), fx.get("frames").get(L.k(idx)), fx.get("x"), fx.get("y"), 0, s_2, s_2, (fw * 0.5), (fw * 0.65))
			World_uprightEnd()
			LG.setBlendMode("alpha")
		else:
			LG.setColor(fx.get("color").get(1), fx.get("color").get(2), fx.get("color").get(3), (0.35 * ratio))
			LG.circle("fill", fx.get("x"), fx.get("y"), fx.get("radius"))
			LG.setColor(fx.get("color").get(1), fx.get("color").get(2), fx.get("color").get(3), (0.9 * ratio))
			LG.setLineWidth(3)
			LG.circle("line", fx.get("x"), fx.get("y"), fx.get("radius"))
			LG.setLineWidth(1)
		LG.setColor(1, 1, 1, (0.5 * ratio))
		LG.setLineWidth(4)
		LG.circle("line", fx.get("x"), fx.get("y"), (fx.get("radius") * (1.25 - (ratio * 0.4))))
		LG.setLineWidth(1)
	LG.setLineWidth(3)
	var __it305 = World.get("attackLines")
	for _u_11 in L.ipairs(__it305):
		var line = __it305[_u_11]
		LG.setColor(line.get("color").get(1), line.get("color").get(2), line.get("color").get(3), L.div(line.get("timer"), 0.14))
		LG.line(line.get("x1"), line.get("y1"), line.get("x2"), line.get("y2"))
	LG.setLineWidth(1)
	drawWeatherWorld()
	drawHeroShoutBubbles()
	if L.t(hero.get("targetingMode")):
		var __m_2 = UI_getMousePos(false)
		var vmx = __m_2[0] if __m_2.size() > 0 else null
		var vmy = __m_2[1] if __m_2.size() > 1 else null
		var __m_3 = World_toWorld(vmx, vmy)
		var mx = __m_3[0] if __m_3.size() > 0 else null
		var my = __m_3[1] if __m_3.size() > 1 else null
		LG.setColor(0.94, 0.64, 0.18, 0.25)
		LG.circle("fill", mx, my, hero.get("aoeRadius"))
		LG.setColor(0.98, 0.7, 0.22, 0.9)
		LG.setLineWidth(2)
		LG.circle("line", mx, my, hero.get("aoeRadius"))
		LG.setLineWidth(1)
	if (L.t(World.get("aimSkill")) and L.t(AIM_SKILLS.get(L.k(World.get("aimSkill"))))):
		var __m_4 = UI_getMousePos(false)
		var vmx_2 = __m_4[0] if __m_4.size() > 0 else null
		var vmy_2 = __m_4[1] if __m_4.size() > 1 else null
		var __m_5 = World_toWorld(vmx_2, vmy_2)
		var mx_2 = __m_5[0] if __m_5.size() > 0 else null
		var my_2 = __m_5[1] if __m_5.size() > 1 else null
		var rr = AIM_SKILLS.get(L.k(World.get("aimSkill")))
		var col = {1: 1.0, 2: 0.41, 3: 0.29}
		if (World.get("aimSkill") == "freeze"):
			col = {1: 0.59, 2: 0.87, 3: 0.95}
		elif (World.get("aimSkill") == "trap"):
			col = {1: 0.84, 2: 0.63, 3: 0.39}
		var pulse = (0.5 + (0.5 * sin((LOV.timer_getTime() * 6))))
		LG.setColor(col.get(1), col.get(2), col.get(3), (0.18 + (0.1 * pulse)))
		LG.circle("fill", mx_2, my_2, rr)
		LG.setColor(col.get(1), col.get(2), col.get(3), 0.95)
		LG.setLineWidth(3)
		LG.circle("line", mx_2, my_2, rr)
		LG.setLineWidth(1)
		LG.line((mx_2 - 12), my_2, (mx_2 + 12), my_2)
		LG.line(mx_2, (my_2 - 12), mx_2, (my_2 + 12))
	drawClouds()
	var __it306 = World.get("popups")
	for _u_12 in L.ipairs(__it306):
		var p_2 = __it306[_u_12]
		World_uprightBegin(p_2.get("x"), p_2.get("y"))
		LG.setColor(0, 0, 0, (0.5 * L.lmin(1, p_2.get("timer"))))
		LG.printf(p_2.get("text"), (p_2.get("x") - 69), (p_2.get("y") + 1), 140, "center")
		LG.setColor(p_2.get("color").get(1), p_2.get("color").get(2), p_2.get("color").get(3), L.lmin(1, p_2.get("timer")))
		LG.printf(p_2.get("text"), (p_2.get("x") - 70), p_2.get("y"), 140, "center")
		World_uprightEnd()
	var dnFont = LG.getFont()
	var __it307 = (World.get("dmgNums") if L.t(World.get("dmgNums")) else {})
	for _u_13 in L.ipairs(__it307):
		var d = __it307[_u_13]
		World_uprightBegin(d.get("x"), d.get("y"))
		if L.t(d.get("crit")):
			var t = d.get("t")
			var pop = 1
			if (t < 0.09):
				pop = (1.7 - (0.82 * L.div(t, 0.09)))
			elif (t < 0.17):
				pop = (0.88 + (0.12 * L.div((t - 0.09), 0.08)))
			var sc = (1.5 * pop)
			var a = (1 - L.lmax(0, L.div((t - 0.7), 0.3)))
			var yy = ((d.get("y") - 16) - (L.lmin(t, 0.6) * 30))
			var txt = (d.get("txt") if L.t(d.get("txt")) else L.tostring(L.floor_(d.get("v"))))
			var ox = L.div(dnFont.getWidth(txt), 2)
			var oy = L.div(dnFont.getHeight(), 2)
			LG.setColor(0.16, 0.09, 0.09, (0.9 * a))
			LG.lprint(txt, (d.get("x") - 2), yy, 0, sc, sc, ox, oy)
			LG.lprint(txt, (d.get("x") + 2), yy, 0, sc, sc, ox, oy)
			LG.lprint(txt, d.get("x"), (yy - 2), 0, sc, sc, ox, oy)
			LG.lprint(txt, d.get("x"), (yy + 2.5), 0, sc, sc, ox, oy)
			LG.setColor(1.0, 0.84, 0.32, a)
			LG.lprint(txt, d.get("x"), yy, 0, sc, sc, ox, oy)
		else:
			var a_2 = (1 - L.lmax(0, L.div((d.get("t") - 0.45), 0.35)))
			var pop_2 = (1 + (L.lmax(0, (0.12 - d.get("t"))) * 4))
			var sc_2 = ((1.35 if L.t(d.get("big")) else 1.0) * pop_2)
			var yy_2 = (d.get("y") - (d.get("t") * 42))
			var txt_2 = L.tostring(L.floor_(d.get("v")))
			LG.setColor(0, 0, 0, (0.7 * a_2))
			LG.printf(txt_2, ((d.get("x") - 40) + 1), (yy_2 + 1), L.div(80, sc_2), "center", 0, sc_2, sc_2)
			if L.t(d.get("col")):
				LG.setColor(d.get("col").get(1), d.get("col").get(2), d.get("col").get(3), a_2)
			elif L.t(d.get("red")):
				LG.setColor(0.99, 0.37, 0.3, a_2)
			else:
				LG.setColor(0.94, 0.97, 0.57, a_2)
			LG.printf(txt_2, (d.get("x") - 40), yy_2, L.div(80, sc_2), "center", 0, sc_2, sc_2)
		World_uprightEnd()
	LG.pop()
	drawWeatherScreen()
	if ((World.get("flashT") if L.t(World.get("flashT")) else 0) > 0):
		LG.setColor(1, 0.97, 0.85, L.lmin(0.45, (World.get("flashT") * 2.6)))
		LG.rectangle("fill", 0, 0, (World.get("winW") if L.t(World.get("winW")) else 720), (World.get("winH") if L.t(World.get("winH")) else 1280))
		LG.setColor(1, 1, 1)
	var bUnits = countUnits("blue")
	var rUnits = countUnits("red")
	var hudB = teamRGB("blue")
	var hudR = teamRGB("red")
	var opp = World.get("opponent")
	var hf = LG.getFont()
	var cfh = hf.getHeight()
	var topH = (World.get("VIEW_TOP") - 6)
	var botY = ((H - World.get("VIEW_BOTTOM")) + 6)
	if ((not L.t(World.get("bgPortrait"))) and ((World.get("viewOY") if L.t(World.get("viewOY")) else 0) > 0)):
		LG.setColor(0.13, 0.27, 0.16)
		LG.rectangle("fill", 0, 0, W, World.get("viewOY"))
	if (not L.t(UISkin.ready_)):
		LG.setColor(0.08, 0.11, 0.19, 0.92)
		LG.rectangle("fill", 0, botY, W, (H - botY))
	var bRatio = L.lmax(0, L.div(World.get("blueBaseHp"), baseMax("blue")))
	LG.push()
	LG.translate(0, (-T))
	var oName = (opp.get("name") if L.t(opp) else ("적군 " + L.tostring((TeamArt.NAMES.get(L.k(teamColor("red"))) if L.t(TeamArt.NAMES.get(L.k(teamColor("red")))) else ""))))
	var oNs = L.lmin(1.35, L.div(300, L.lmax(1, hf.getWidth(oName))))
	outlinedText(oName, 16, 14, 340, "left", oNs, {1: 1.0, 2: 0.36, 3: 0.4})
	var trophy = L.tostring((opp.get("vp") if L.t(opp) else 0))
	if (L.length(trophy) > 3):
		trophy = (L.tostring(L.ssub(trophy, 1, (L.length(trophy) - 3))) + "," + L.tostring(L.ssub(trophy, (L.length(trophy) - 2))))
	var oInfo = ("Lv." + L.tostring(L.tostring((opp.get("level") if L.t(opp) else 1))) + "  ·  트로피 " + L.tostring(trophy))
	outlinedText(oInfo, 16, ((16 + (cfh * oNs)) + 2), 360, "left", 0.82, {1: 1, 2: 1, 3: 1})
	var mins = L.floor_(L.div(World.get("gameTimer"), 60))
	var secs = L.floor_(L.mod(World.get("gameTimer"), 60))
	var clkX = (W - 148)
	var clkY = 12
	var clkW = 136
	var clkH = 94
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", (clkX + 2), (clkY + 4), clkW, clkH, 16)
	LG.setColor(0.07, 0.07, 0.09, 0.92)
	LG.rectangle("fill", clkX, clkY, clkW, clkH, 16)
	LG.setColor(1, 1, 1, (0.85 if L.t(World.get("spawnEnabled")) else 1))
	LG.setLineWidth(2)
	LG.rectangle("line", (clkX + 1), (clkY + 1), (clkW - 2), (clkH - 2), 15)
	LG.setLineWidth(1)
	LG.setColor(0.86, 0.88, 0.92)
	LG.printf("남은 시간", clkX, (clkY + 10), L.div(clkW, 0.72), "center", 0, 0.72, 0.72)
	if L.t(World.get("spawnEnabled")):
		LG.setColor(1, 1, 1)
	else:
		LG.setColor(1, 0.42, 0.42)
	var tTxt = (L.format("%d:%02d", [mins, secs]) if L.t(World.get("spawnEnabled")) else "결판!")
	LG.printf(tTxt, clkX, (clkY + 36), L.div(clkW, 1.75), "center", 0, 1.75, 1.75)
	LG.pop()
	var rc = 0
	var bc = 0
	var __it308 = World.get("redSlots")
	for _u_14 in L.ipairs(__it308):
		var sl = __it308[_u_14]
		if (L.t(sl.get("crownTower")) and (sl.get("hp") > 0)):
			rc = (rc + 1)
	var __it309 = World.get("blueSlots")
	for _u_15 in L.ipairs(__it309):
		var sl_2 = __it309[_u_15]
		if (L.t(sl_2.get("crownTower")) and (sl_2.get("hp") > 0)):
			bc = (bc + 1)
	var __m_6 = World_toScreen(L.div(World.get("mapW"), 2), 0)
	var _u_16 = __m_6[0] if __m_6.size() > 0 else null
	var rvY = __m_6[1] if __m_6.size() > 1 else null
	var scoreBox = func(y = null, n_2 = null, fill = null, edge = null, _x1 = null, _x2 = null, _x3 = null):
		var bw = 74
		LG.setColor(0, 0, 0, 0.35)
		LG.rectangle("fill", 12, (y + 3), bw, 48, 9)
		LG.setColor(fill.get(1), fill.get(2), fill.get(3), 0.95)
		LG.rectangle("fill", 10, y, bw, 48, 9)
		LG.setColor(edge.get(1), edge.get(2), edge.get(3))
		LG.setLineWidth(3)
		LG.rectangle("line", 10, y, bw, 48, 9)
		LG.setLineWidth(1)
		var ts = L.lmin(1.15, L.div((bw - 10), L.lmax(1, hf.getWidth(L.tostring(n_2)))))
		outlinedText(L.tostring(n_2), 10, ((y + 24) - ((cfh * ts) * 0.62)), bw, "center", ts, {1: 1, 2: 1, 3: 1})
	var rp = L.floor_((L.div((100 * L.lmax(0, World.get("redBaseHp"))), L.lmax(1, baseMax("red"))) + 0.5))
	var bp = L.floor_((L.div((100 * L.lmax(0, World.get("blueBaseHp"))), L.lmax(1, baseMax("blue"))) + 0.5))
	scoreBox.call((rvY - 56), (L.tostring(rp) + "%"), {1: 0.38, 2: 0.06, 3: 0.1}, {1: 0.95, 2: 0.3, 3: 0.34})
	scoreBox.call((rvY + 8), (L.tostring(bp) + "%"), {1: 0.06, 2: 0.14, 3: 0.34}, {1: 0.36, 2: 0.62, 3: 1.0})
	var eb = UI.get("emoteBtn")
	var pb = UI.get("pauseBtn")
	LG.push()
	LG.translate(0, (-T))
	UI_drawButton(eb.get("x"), eb.get("y"), eb.get("w"), eb.get("h"), "", {1: 0.21, 2: 0.24, 3: 0.33}, {1: 1, 2: 1, 3: 1}, UI_isHovered(eb.get("x"), eb.get("y"), eb.get("w"), eb.get("h"), false), false, 10)
	var eis = (L.lmin(eb.get("w"), eb.get("h")) - 12)
	LobbyUI.icon("chat", (eb.get("x") + L.div((eb.get("w") - eis), 2)), (eb.get("y") + L.div((eb.get("h") - eis), 2)), eis)
	UI_drawButton(pb.get("x"), pb.get("y"), pb.get("w"), pb.get("h"), "", {1: 0.21, 2: 0.24, 3: 0.33}, {1: 1, 2: 1, 3: 1}, UI_isHovered(pb.get("x"), pb.get("y"), pb.get("w"), pb.get("h"), false), false, 10)
	var pis = (L.lmin(pb.get("w"), pb.get("h")) - 12)
	LobbyUI.icon("pause", (pb.get("x") + L.div((pb.get("w") - pis), 2)), (pb.get("y") + L.div((pb.get("h") - pis), 2)), pis)
	LG.pop()
	var bubble = func(x = null, y = null, txt_3 = null, right = null, down = null, _x1 = null, _x2 = null, _x3 = null):
		var w_2 = 150
		var bx = ((x - w_2) if L.t(right) else x)
		LG.setColor(1, 1, 1, 0.97)
		LG.rectangle("fill", bx, y, w_2, 46, 12)
		if L.t(down):
			LG.polygon("fill", (x + 20), (y + 46), (x + 36), (y + 46), (x + 14), (y + 60))
		else:
			LG.polygon("fill", ((x - 30) if L.t(right) else (x + 20)), y, ((x - 14) if L.t(right) else (x + 36)), y, ((x - 10) if L.t(right) else (x + 10)), (y - 14))
		LG.setColor(0.15, 0.1, 0.1)
		LG.printf(txt_3, bx, ((y + 23) - L.div(cfh, 2)), w_2, "center")
	var bannerOn = (((World.get("aimSkill") != null) if L.t((World.get("aimSkill") != null)) else hero.get("targetingMode")) if L.t(((World.get("aimSkill") != null) if L.t((World.get("aimSkill") != null)) else hero.get("targetingMode"))) else (UI.get("drawBanner").get("timer") > 0))
	if L.t(World.get("myEmote")):
		bubble.call(12, (botY - 64), World.get("myEmote").get("text"), false, true)
	if (L.t(World.get("oppEmote")) and (World.get("oppEmote").get("t") <= 2.5)):
		bubble.call(12, (170 if L.t(bannerOn) else 116), World.get("oppEmote").get("text"), false, false)
	var bnY = 112
	var bannerText = func(txt_3 = null, col_2 = null, a_3 = null, _x1 = null, _x2 = null, _x3 = null):
		var s_3 = L.lmin(1, L.div(650, L.lmax(1, hf.getWidth(txt_3))))
		LG.setColor(col_2.get(1), col_2.get(2), col_2.get(3), (a_3 if L.t(a_3) else 1))
		LG.printf(txt_3, (L.div(W, 2) - 330), ((bnY + 25) - L.div((cfh * s_3), 2)), L.div(660, s_3), "center", 0, s_3, s_3)
	if L.t(World.get("aimSkill")):
		var asd = ArmyUI.skillById(World.get("aimSkill"))
		UI_drawPanel((L.div(W, 2) - 340), bnY, 680, 50, 10, {1: 0.08, 2: 0.1, 3: 0.16, 4: 0.92}, {1: 1.0, 2: 0.72, 3: 0.22, 4: 0.9}, 1.5)
		bannerText.call(("[" + L.tostring((asd.get("name") if L.t(asd) else "")) + "] 전장의 목표 위치를 누르세요 (아이콘을 다시 누르면 취소)"), {1: 1, 2: 0.82, 3: 0.3})
	elif L.t(hero.get("targetingMode")):
		UI_drawPanel((L.div(W, 2) - 340), bnY, 680, 50, 10, {1: 0.08, 2: 0.1, 3: 0.16, 4: 0.92}, {1: 1.0, 2: 0.72, 3: 0.22, 4: 0.9}, 1.5)
		bannerText.call("광역 마법: 전장의 목표 위치를 누르세요 (아이콘을 다시 누르면 취소)", {1: 1, 2: 0.82, 3: 0.3})
	elif (UI.get("drawBanner").get("timer") > 0):
		var alpha = L.lmin(1, UI.get("drawBanner").get("timer"))
		UI_drawPanel((L.div(W, 2) - 340), bnY, 680, 50, 10, {1: 0.07, 2: 0.1, 3: 0.16, 4: (0.9 * alpha)}, {1: UI.get("drawBanner").get("color").get(1), 2: UI.get("drawBanner").get("color").get(2), 3: UI.get("drawBanner").get("color").get(3), 4: (0.75 * alpha)}, 1.5)
		bannerText.call(UI.get("drawBanner").get("text"), UI.get("drawBanner").get("color"), alpha)
	drawHeroShoutBanners(W)
	if L.t(UI.get("emoteOpen")):
		for i in L.ipairs(EMOTES):
			var txt_3 = EMOTES[i]
			var ex = ((eb.get("x") + eb.get("w")) - 104)
			var ey = ((((eb.get("y") + eb.get("h")) + 8) + ((i - 1) * 50)) - T)
			UI_drawPanel(ex, ey, 104, 46, 10, {1: 0.98, 2: 0.96, 3: 0.9, 4: 0.98}, {1: 0.3, 2: 0.3, 3: 0.4, 4: 1}, 1.5)
			LG.setColor(0.15, 0.1, 0.1)
			LG.printf(txt_3, ex, ((ey + 23) - L.div(cfh, 2)), 104, "center")
	clashDrawHand(W, H)
	if L.t(World.get("paused")):
		LG.setColor(0, 0, 0, 0.6)
		LG.rectangle("fill", 0, 0, W, H)
		UI_drawPanel((L.div(W, 2) - 220), (L.div(H, 2) - 170), 440, 340, 18, {1: 0.08, 2: 0.11, 3: 0.19, 4: 0.99}, {1: 0.95, 2: 0.78, 3: 0.28, 4: 1}, 2.5)
		LG.setColor(1.0, 0.92, 0.62)
		LG.printf("일시정지", (L.div(W, 2) - 220), (L.div(H, 2) - 140), L.div(440, 1.5), "center", 0, 1.5, 1.5)
		var r1 = UI.get("pauseResumeBtn")
		var r2 = UI.get("pauseQuitBtn")
		UI_drawButton(r1.get("x"), r1.get("y"), r1.get("w"), r1.get("h"), "계속하기", {1: 0.24, 2: 0.55, 3: 0.26}, {1: 1, 2: 1, 3: 1}, UI_isHovered(r1.get("x"), r1.get("y"), r1.get("w"), r1.get("h"), false), false, 12, 1.2)
		UI_drawButton(r2.get("x"), r2.get("y"), r2.get("w"), r2.get("h"), "항복", {1: 0.73, 2: 0.23, 3: 0.24}, {1: 1, 2: 1, 3: 1}, UI_isHovered(r2.get("x"), r2.get("y"), r2.get("w"), r2.get("h"), false), false, 12, 1.2)
	if L.t(UI.get("choiceModalOpen")):
		drawCardModal(("건설 · 강화 — 1장을 고르세요 (보유 " + L.tostring(World.get("blueGold")) + "G)"), UI.get("currentChoices"), true)
	elif L.t(UI.get("elementModalOpen")):
		drawCardModal("마법사 속성 선택 (100G)", {1: {"title": "불 속성 (100G)", "desc": "교전 시 지속 피해\n(화상 도트 데미지)", "color": {1: 0.99, 2: 0.38, 3: 0.28}, "art": "icon_fire"}, 2: {"title": "물 속성 (100G)", "desc": "교전 시 이동속도 및\n공격속도 둔화", "color": {1: 0.53, 2: 0.84, 3: 0.93}, "art": "icon_ice"}, 3: {"title": "바람 속성 (100G)", "desc": "공격력 증가\n사정거리 +45 / 범위 +1", "color": {1: 0.54, 2: 0.87, 3: 0.57}, "art": "icon_wind"}})
	elif L.t(UI.get("elementSkillModalOpen")):
		drawCardModal("속성 기술 업그레이드 (중복불가 · 100G)", getElementDetailCards(blueState, (blueState.get("mageElement") if L.t(blueState.get("mageElement")) else "fire")))
	if L.t(UI.get("surrenderConfirmOpen")):
		drawSurrenderConfirmModal()
	Tut_draw(BattleW, BattleH)
	if (World.get("gamePhase") == "gameover"):
		if (not L.t(LobbyUI.result)):
			LobbyUI.openResult((World.get("pendingResult") if L.t(World.get("pendingResult")) else {"win": (World.get("winner") == "BLUE"), "gold": 0, "cards": {}, "vpDelta": 0, "rankDelta": 0}), (World.get("opponent").get("name") if L.t(World.get("opponent")) else ""))
			World["pendingResult"] = null
		LobbyUI.drawResult(Account)


# ───────── 고도 연결부 (lua2gd 가 붙임) ─────────
var _booted := false


func _ready() -> void:
	get_viewport().size_changed.connect(_on_resized)
	_lua_init()
	love_load()
	_booted = true
	var at := OS.get_environment("RB_AUTOTEST")
	# 프로젝트 폴더의 autotest_run.txt 에 테스트 스크립트 경로를 적으면 자동 테스트 실행 (비우면 꺼짐)
	if at == "" and FileAccess.file_exists("res://autotest_run.txt"):
		at = FileAccess.get_file_as_string("res://autotest_run.txt").strip_edges()
	if at != "":
		if OS.get_environment("RB_TUTORIAL") == "":
			Account["tutDone"] = true
			Account["tutMatchDone"] = true   # 자동 테스트는 튜토리얼 끔 (RB_TUTORIAL=1이면 켬)
		# RB_SHOTW=1320 RB_SHOTH=2347 이면 창을 키워 큰 화면으로 캡처 (폰용 장면 모음)
		if OS.get_environment("RB_SHOTW") != "":
			get_window().size = Vector2i(int(OS.get_environment("RB_SHOTW")), int(OS.get_environment("RB_SHOTH")))
		var drv = load(at).new()
		drv.app = self
		add_child(drv)


func _process(dt: float) -> void:
	if not _booted:
		return
	love_update(minf(dt, 0.1))
	LG.begin_frame(self)
	love_draw()
	LG.end_frame()


func _input(ev: InputEvent) -> void:
	if not _booted:
		return
	if ev is InputEventMouse:
		LOV.last_mouse = ev.position
	if ev is InputEventMouseButton:
		var p: Vector2 = ev.position
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP or ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if ev.pressed and has_method("love_wheelmoved"):
				call("love_wheelmoved", 0, 1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			return
		var btn := 1 if ev.button_index == MOUSE_BUTTON_LEFT else (2 if ev.button_index == MOUSE_BUTTON_RIGHT else 3)
		if ev.pressed:
			love_mousepressed(p.x, p.y, btn)
		elif has_method("love_mousereleased"):
			call("love_mousereleased", p.x, p.y, btn)
	elif ev is InputEventMouseMotion:
		if has_method("love_mousemoved"):
			call("love_mousemoved", ev.position.x, ev.position.y, ev.relative.x, ev.relative.y)
	elif ev is InputEventKey:
		if ev.pressed and not ev.echo:
			love_keypressed(LOV.key_name(ev))
		elif not ev.pressed and has_method("love_keyreleased"):
			call("love_keyreleased", LOV.key_name(ev))
		if ev.pressed and ev.unicode >= 32 and has_method("love_textinput"):
			call("love_textinput", char(ev.unicode))


func _notification(what: int) -> void:
	if not _booted:
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and has_method("love_focus"):
		call("love_focus", true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and has_method("love_focus"):
		call("love_focus", false)
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and has_method("love_quit"):
		call("love_quit")
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:   # v0.21.4 안드로이드 뒤로 가기 → Lua에 "back" 키로 전달
		love_keypressed("back")


func _on_resized() -> void:
	if _booted and has_method("love_resize"):
		var s := get_viewport().get_visible_rect().size
		if Callable(self, "love_resize").get_argument_count() >= 2:
			call("love_resize", s.x, s.y)
		else:
			call("love_resize")
