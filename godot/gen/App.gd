extends Node2D
## main.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var HERO_UNLOCK_SEC
var Tut
var AI_RALLY_DX
var AI_AGGRO_MELEE
var AI_AGGRO_RANGED_PLUS
var AI_LANE_Y
var AI_FLANKER
var BT
var GAME_VERSION
var BUILD_ID
var DEV_MODE
var Assets
var Account
var PortraitW
var PortraitH
var PortraitWindowScale
var LandscapeW
var LandscapeH
var BattleW
var BattleH
var World
var DevMenu
var DevEditor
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
var CARD_W
var CARD_H
var CARD_GAP
var CARD_TOP
var AIM_SKILLS
var CLASH_TOWER_HP
var DIAL_CS
var DIAL_G
var MANA_PANEL
var UNIT_TYPE_LINE
var cardArtCache
var HERO_CAST_RANGE
var HERO_CAST_MIN_SCORE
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


func _lua_init() -> void:
	HERO_UNLOCK_SEC = 90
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
	DEV_MODE = false
	Assets = {"spriteSheet": null, "frames": {}, "currentFrame": 1, "animTimer": 0, "baseBlue": null, "baseRed": null, "mine": null, "treeImg": null, "treeQuad": null, "rockImg": null, "bushImg": null, "workerBlueImg": null, "workerRedImg": null, "workerQuads": {}, "towerBlueImg": null, "barracksBlueImg": null, "towerRedImg": null, "barracksRedImg": null}
	Account = {"level": 1, "exp": 0, "maxExp": 100, "gold": 600, "gems": 20, "stage": 1, "maxStage": 1, "playerColor": "Blue", "loggedIn": true, "provider": "게스트 계정", "graphicsQuality": "사각화(블록)", "soundEnabled": true, "vibrateOn": true, "aiLevel": 1, "googleStoreLinked": false, "appleStoreLinked": false}
	PortraitW = 720
	PortraitH = 1280
	PortraitWindowScale = 1.0
	LandscapeW = 1280
	LandscapeH = 720
	BattleW = 720
	BattleH = 1280
	World = {"tutorialMatch": false, "winW": PortraitW, "winH": PortraitH, "mapW": 1400, "mapH": 720, "UNIT_SPEED_SCALE": 0.8, "ATK_INTERVAL_MULT": 1.5, "UNIT_ATK_MULT": 0.85, "weather": "clear", "weatherFx": null, "shake": 0, "hitstop": 0, "dmgNums": {}, "HERO_FIXED": true, "bgPath": null, "bgScale": 1, "camX": 0, "isDragging": false, "gameTimer": 300, "redExtraWorkerAt": null, "spawnEnabled": true, "gamePhase": "title", "winner": null, "heroDeathAnim": {"active": false, "team": null, "timer": 0, "duration": 1.4}, "BASE_HP_MAIN": 1500, "BUILDING_HP": {"barracks": 1000, "mage_tower": 800, "archery": 900, "defense_tower": 650, "gm_tower": 900, "royal_guard_post": 1000, "griffin_nest": 950}, "ROYAL_POST_COST": 250, "GM_TOWER_COST": 300, "blueBaseHp": 1500, "redBaseHp": 1500, "MAX_BUILDINGS": 5, "MAX_CAP_LIMIT": 6, "MAX_WORKERS": 6, "INITIAL_AUTO_WORKERS": 3, "WORKER_RESPAWN_DELAY": 9.0, "WORKER_AUTO_PRODUCE_INTERVAL": 11.0, "MINE_DURATION": 2.0, "MAX_CLASS_SKILL_LEVEL": 3, "MAX_HERO_SKILL_UP": 1, "blueWorkerChance": 20, "redWorkerChance": 20, "blueWorkerProduceTimer": 8.0, "redWorkerProduceTimer": 8.0, "START_GOLD": 150, "blueGold": 150, "redGold": 150, "blueAiTimer": 1.6, "redAiTimer": 2.2, "redHeroId": "human", "blueBasePos": {"x": 110, "y": 400}, "blueMinePos": {"x": 120, "y": 175}, "redBasePos": {"x": 1290, "y": 400}, "redMinePos": {"x": 1280, "y": 175}, "goldMineSpots": {}, "blueSlots": {}, "redSlots": {}, "blueDefenseSpot": {"x": 455, "y": 390}, "redDefenseSpot": {"x": 945, "y": 390}, "trees": {}, "rocks": {}, "bushes": {}, "rivers": {}, "grassPatches": {}, "ponds": {}, "decos": {}, "sheep": {}, "clouds": {}, "tileColor": 1, "mapInfo": null, "cliffs": {}, "groundSpec": null, "groundCanvas": null, "groundCanvasSpec": null, "baseHpMax": {"blue": 1500, "red": 1500}, "workers": {}, "units": {}, "popups": {}, "attackLines": {}, "areaEffects": {}, "projectiles": {}, "spriteFx": {}, "blueWorkerRespawnQueue": {}, "redWorkerRespawnQueue": {}}
	DevMenu = {"open": false, "activeSubView": null, "items": {1: {"id": "users", "label": "1. 전체사용자 조회"}, 2: {"id": "editor", "label": "2. 맵에디터"}, 3: {"id": "ai", "label": "3. AI레벨 강화"}, 4: {"id": "board", "label": "4. 게시판"}, 5: {"id": "google", "label": "5. 구글스토어 연동"}, 6: {"id": "apple", "label": "6. 애플스토어 연동"}}}
	DevEditor = {"active": false, "requiredBlueSlots": 5, "requiredRedSlots": 5, "requiredBlueDef": 1, "requiredRedDef": 1, "maxGoldMines": 1, "snapToGrid": true, "gridSize": 32, "removeMode": false, "saveModalOpen": false, "mapNameInput": "custom_stage", "lastSavedMapName": "custom_stage", "isPainting": false, "isErasing": false, "toolIndex": 1, "saveFile": "map_custom.lua", "msg": "가로형 맵에디터 — 아군/적군 슬롯 각 5개 + 아군/적군 방어탑 각 1개 필수 · 본성 위치 지정 지원", "msgTimer": 4.5, "tools": {1: {"id": "blue_slot", "label": "아군 건물슬롯", "color": {1: 0.37, 2: 0.73, 3: 0.93}}, 2: {"id": "red_slot", "label": "적군 건물슬롯", "color": {1: 1.0, 2: 0.38, 3: 0.32}}, 3: {"id": "base_pos", "label": "본성 위치", "color": {1: 0.96, 2: 0.86, 3: 0.35}}, 4: {"id": "gold_mine", "label": "금광(진영별1)", "color": {1: 0.98, 2: 0.81, 3: 0.3}}, 5: {"id": "blue_def", "label": "아군 방어탑", "color": {1: 0.48, 2: 0.81, 3: 0.48}}, 6: {"id": "red_def", "label": "적군 방어탑", "color": {1: 0.93, 2: 0.41, 3: 0.44}}, 7: {"id": "tree", "label": "나무(통과불가)", "color": {1: 0.22, 2: 0.52, 3: 0.22}}, 8: {"id": "rock", "label": "바위(통과불가)", "color": {1: 0.54, 2: 0.57, 3: 0.61}}, 9: {"id": "bush", "label": "덤불(속도-15%)", "color": {1: 0.32, 2: 0.64, 3: 0.31}}, 10: {"id": "river", "label": "강가(속도-30%)", "color": {1: 0.29, 2: 0.58, 3: 0.96}}}}
	UI = {"settingsBtn": {"x": (PortraitW - 96), "y": 118, "w": 82, "h": 82}, "helpBtn": {"x": (PortraitW - 96), "y": 214, "w": 82, "h": 82}, "introHeroCard": {"x": 12, "y": 106, "w": 452, "h": 187}, "introChestBtn": {"x": 34, "y": 926, "w": 104, "h": 104}, "pillLevel": {"x": 8, "y": 16, "w": 228, "h": 62}, "pillGold": {"x": 246, "y": 16, "w": 228, "h": 62}, "pillGem": {"x": 484, "y": 16, "w": 228, "h": 62}, "introDevBtn": {"x": (PortraitW - 116), "y": (PortraitH - 122), "w": 98, "h": 38}, "stageUpBtn": {"x": (L.div(PortraitW, 2) - 115), "y": 872, "w": 230, "h": 44}, "deployBtn": {"x": (L.div(PortraitW, 2) - 190), "y": 930, "w": 380, "h": 124}, "armyBtns": {1: {"id": "hero", "label": "영웅", "sub": "부적 · 레벨 성장"}, 2: {"id": "units", "label": "병사", "sub": "유닛 영구 강화"}, 3: {"id": "skill", "label": "스킬", "sub": "영웅의 돌격 · 메테오 · 속성"}}, "drawBtn": {"x": 172, "y": 1150, "w": 378, "h": 116, "cost": 80}, "emoteBtn": {"x": 652, "y": 60, "w": 60, "h": 48}, "pauseBtn": {"x": 652, "y": 6, "w": 60, "h": 48}, "pauseResumeBtn": {"x": (L.div(BattleW, 2) - 160), "y": (L.div(BattleH, 2) - 50), "w": 320, "h": 66}, "pauseQuitBtn": {"x": (L.div(BattleW, 2) - 160), "y": (L.div(BattleH, 2) + 40), "w": 320, "h": 66}, "emoteOpen": false, "heroSkillIcon": {"x": 330, "y": 612, "size": 76}, "kingSkillIcon": {"x": 418, "y": 612, "size": 76}, "surrenderBtn": {"x": 1176, "y": 84, "w": 90, "h": 40}, "autoBattleBtn": {"x": 600, "y": 994, "w": 106, "h": 56}, "armyMenuOpen": false, "matching": null, "matchCancelBtn": {"x": (L.div(PortraitW, 2) - 120), "y": 1136, "w": 240, "h": 56}, "autoBattle": false, "settingsModalOpen": false, "surrenderConfirmOpen": false, "choiceModalOpen": false, "elementModalOpen": false, "elementSkillModalOpen": false, "currentChoices": {}, "pendingChoices": null, "REROLL_COST": 30, "drawBanner": {"text": "", "timer": 0, "color": {1: 1, 2: 1, 3: 1}}}
	SETTINGS = {"panel": {"x": 95, "y": 270, "w": 530, "h": 560}, "charRow": {"x": 140, "y": 350, "w": 440, "h": 104}, "prev": {"x": 452, "y": 380, "w": 52, "h": 46}, "nextB": {"x": 516, "y": 380, "w": 52, "h": 46}, "account": {"x": 140, "y": 474, "w": 440, "h": 56}, "graphics": {"x": 140, "y": 544, "w": 440, "h": 56}, "sound": {"x": 140, "y": 614, "w": 440, "h": 56}, "close": {"x": 220, "y": 700, "w": 280, "h": 52}}
	Screen = {"scale": 1, "ox": 0, "oy": 0}
	var __a4 = 118
	var __a5 = 214
	World["VIEW_TOP"] = __a4
	World["VIEW_BOTTOM"] = __a5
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
	Nav.budget = 0
	Nav.BUDGET_PER_FRAME = 6
	CARD_W = 620
	CARD_H = 200
	CARD_GAP = 34
	CARD_TOP = 404
	AIM_SKILLS = {"meteor": 120, "freeze": 140, "trap": 110}
	CLASH_TOWER_HP = 1000
	UI["clashSel"] = null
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
	PET_ROLE_FX = {"mole": "heal", "boar": "dust", "owl": "heal", "fox": "heal", "turtle": "heal"}
	Tut = {}
	var __lf167 = func(_x1 = null, _x2 = null, _x3 = null):
		return UI.get("deployBtn")
	var __lf168 = func(_x1 = null, _x2 = null, _x3 = null):
		return ((UI.get("matching") != null) or (World.get("gamePhase") != "title"))
	var __lf169 = func(_x1 = null, _x2 = null, _x3 = null):
		var m = World.get("blueMinePos")
		var __m = World_toScreen(m.get("x"), m.get("y"))
		var sx = __m[0] if __m.size() > 0 else null
		var sy = __m[1] if __m.size() > 1 else null
		return {"x": (sx - 70), "y": (sy - 70), "w": 140, "h": 120}
	var __lf170 = func(_x1 = null, _x2 = null, _x3 = null):
		return UI.get("drawBtn")
	var __lf171 = func(_x1 = null, _x2 = null, _x3 = null):
		return UI.get("choiceModalOpen")
	var __lf172 = func(_x1 = null, _x2 = null, _x3 = null):
		return ((not L.t(UI.get("choiceModalOpen"))) and (countBuildings("blue") >= 1))
	var __lf173 = func(_x1 = null, _x2 = null, _x3 = null):
		return tutNavRect(2)
	var __lf174 = func(_x1 = null, _x2 = null, _x3 = null):
		return tutNavRect(3)
	var __lf175 = func(_x1 = null, _x2 = null, _x3 = null):
		return tutNavRect(3)
	var __lf176 = func(_x1 = null, _x2 = null, _x3 = null):
		return tutNavRect(3)
	var __lf177 = func(_x1 = null, _x2 = null, _x3 = null):
		var c = UI.get("introChestBtn")
		return {"x": c.get("x"), "y": c.get("y"), "w": c.get("w"), "h": (c.get("h") + 26)}
	var __lf178 = func(_x1 = null, _x2 = null, _x3 = null):
		return {"x": 4, "y": (LobbyUI.NAV_Y - 70), "w": 712, "h": ((1280 - LobbyUI.NAV_Y) + 66)}
	var __lf179 = func(_x1 = null, _x2 = null, _x3 = null):
		return UI.get("settingsBtn")
	Tut["STEPS"] = {1: {"scene": "lobby", "kind": "act", "text": "환영해요, 영주님!\n[전투]를 눌러 첫 전투를 시작해 볼까요?", "rect": __lf167, "done": __lf168}, 2: {"scene": "battle", "kind": "tap", "text": "일꾼이 금광에서 골드를 캐 와요.\n골드로 건물을 짓고 군대를 키워요.", "rect": __lf169}, 3: {"scene": "battle", "kind": "act", "text": "[건설]을 눌러 보세요!", "rect": __lf170, "done": __lf171}, 4: {"scene": "battle", "kind": "act", "text": "카드 1장을 고르세요.\n먼저 [병영]이 있어야 병사가 나와요.", "rect": null, "top": true, "done": __lf172}, 5: {"scene": "battle", "kind": "tap", "text": "건물이 병사를 만들어 자동으로 싸워요.\n골드가 모이면 [건설]을 계속 눌러 건물과 병사를 늘리세요!\n전투 2분이 지나면 [영웅 출전] 버튼이 켜져요."}, 6: {"scene": "battle", "kind": "tap", "text": "오른쪽 스킬 버튼으로 영웅의 돌격 · 메테오를 써요.\n메테오는 누른 뒤 전장을 누르면 그 자리에 떨어져요.\n영웅은 전장에 나오면 고유 스킬을 스스로 써요!", "rect": tutSkillRect}, 7: {"scene": "battle", "kind": "tap", "text": "적의 성을 무너뜨리면 승리!\n5분 안에 못 끝내면 병사가 남은 쪽이 이겨요.\n어려우면 오른쪽 아래 [자동전투]를 켜 보세요."}, 8: {"scene": "lobby", "kind": "tap", "title": "첫 전투 수고했어요!", "text": "이제 군대를 키우는 방법을 하나씩 알려 드릴게요.\n(오른쪽 위 [건너뛰기]로 언제든 끝낼 수 있어요)"}, 9: {"scene": "lobby", "kind": "tap", "title": "컬렉션 · 유닛 강화", "rect": __lf173, "text": "전투에서 얻은 유닛 카드와 골드로 유닛 레벨을 올려요. (최대 Lv.20)\n· 짝수 레벨마다 스킬이 하나씩 열려요 (유닛마다 10개)\n· 플레이어 레벨이 오르면 검사 · 마법사 · 성직자 · 광전사 · 기마병이 해금돼요\n· 전투에 데려갈 유닛을 [출전]으로 골라요"}, 10: {"scene": "lobby", "kind": "tap", "title": "영웅", "rect": __lf174, "text": "영웅 레벨을 올리면 영웅 스킬이 세지고 아군 전체 공격 · 체력이 올라가요.\n· 전투 2분 뒤(또는 건물 5칸 완성) [영웅 출전] 버튼으로 영웅이 직접 싸워요\n· 영웅 주변 아군은 영웅마다 다른 오라 효과를 받아요 (기본 영웅: 공격 +5% · 방어 +3)"}, 11: {"scene": "lobby", "kind": "tap", "title": "부적 (영웅 → 영웅·부적)", "rect": __lf175, "text": "부적 3칸에 장착하면 능력치가 올라가요. 종류 30가지 · 등급 5단계.\n· 같은 종류 · 같은 등급 3개를 [합성]하면 한 등급 위 + 효과 10% 더\n· [강화]는 +10까지. +5부터는 실패하면 1단계 내려가요!"}, 12: {"scene": "lobby", "kind": "tap", "title": "펫 (영웅 → 펫)", "rect": __lf176, "text": "펫은 영웅 Lv.10에 열려요. 두더지 · 멧돼지 · 부엉이 · 여우 · 거북 · 강아지 형제(나홍준·나승준) 6종.\n· 일꾼 · 근접 · 원거리 · 마법 · 성을 각각 도와주고 전투에서 함께 다녀요\n· 10단계가 되면 전장에 직접 나가 싸워요 (쓰러지면 20초 뒤 다시)"}, 13: {"scene": "lobby", "kind": "tap", "title": "보물 상자", "rect": __lf177, "text": "승리 3번마다 보물 상자를 받아요.\n부적 · 유닛 카드 · 골드가 들어 있어요. 눌러서 열어요!"}, 14: {"scene": "lobby", "kind": "tap", "title": "상점 · 퀘스트 · 소셜", "rect": __lf178, "text": "· [상점] 매일 바뀌는 상품 · 부적 상자 · 골드\n· [퀘스트] 매일 · 업적 퀘스트를 깨고 보상 받기\n· [소셜] 이기면 승리 포인트가 올라 순위가 올라가요"}, 15: {"scene": "lobby", "kind": "tap", "title": "전투 꿀팁 ①", "text": "· 병영부터! 병영이 있어야 다른 건물이 유닛을 만들어요\n· 일꾼 카드는 초반에 챙기세요. 골드가 훨씬 빨리 모여요\n· 생산 속도 +30% / +60% 카드는 빨리 받을수록 이득\n· 건물은 앞줄(병영) · 뒷줄(궁수 · 마법사)로 자동 배치돼요"}, 16: {"scene": "lobby", "kind": "tap", "title": "전투 꿀팁 ②", "text": "· 메테오는 적이 몰려 있는 곳에! 영웅은 적이 몰리면 스킬을 스스로 써요\n· 마법사 속성: 불 = 지속 피해 · 얼음 = 느리게 · 바람 = 사거리 · 범위 증가\n· 기마병 · 광전사는 적의 궁수 · 마법사를 노려요\n· 성과 방어탑도 화살을 쏴요. 위험하면 성 근처에서 버티세요"}, 17: {"scene": "lobby", "kind": "tap", "title": "준비 끝!", "rect": __lf179, "text": "튜토리얼은 [설정 → 튜토리얼 다시 보기]에서 언제든 다시 볼 수 있어요.\n이제 마음껏 즐겨 보세요, 영주님!"}}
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

func vibrate(ms = null, _x1 = null, _x2 = null, _x3 = null):
	if (Account.get("vibrateOn") == false):
		return
	LOV.system_vibrate(L.div((ms if L.t(ms) else 40), 1000))

func armyBtnRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [110, (420 + ((i - 1) * 168)), 500, 140]

func Screen_updateLandscape(_x1 = null, _x2 = null, _x3 = null):
	var ww = LG.getWidth()
	var wh = LG.getHeight()
	if ((ww <= 0) or (wh <= 0)):
		return
	var VW = BattleW
	var VH = BattleH
	if (L.t(DevEditor) and L.t(DevEditor.get("active"))):
		var __a2 = LandscapeW
		var __a3 = LandscapeH
		VW = __a2
		VH = __a3
	var s = L.lmin(L.div(ww, VW), L.div(wh, VH))
	Screen["scale"] = s
	Screen["ox"] = L.floor_(L.div((ww - (VW * s)), 2))
	Screen["oy"] = L.floor_(L.div((wh - (VH * s)), 2))

func Screen_toVirtual(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	return [L.div((x - Screen.get("ox")), Screen.get("scale")), L.div((y - Screen.get("oy")), Screen.get("scale"))]

func World_computeView(_x1 = null, _x2 = null, _x3 = null):
	var mw = (World.get("mapW") if L.t(World.get("mapW")) else 1400)
	var mh = (World.get("mapH") if L.t(World.get("mapH")) else 720)
	var availH = ((BattleH - World.get("VIEW_TOP")) - World.get("VIEW_BOTTOM"))
	var s = L.lmin(L.div(BattleW, mh), L.div(availH, mw))
	World["viewScale"] = s
	World["viewOX"] = L.floor_(L.div((BattleW - (mh * s)), 2))
	World["viewOY"] = L.floor_((World.get("VIEW_TOP") + L.div((availH - (mw * s)), 2)))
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

func baseMax(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (World.get("baseHpMax").get(L.k(team)) if L.t(World.get("baseHpMax")) else World.get("BASE_HP_MAIN"))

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

func applyResolution(w = null, h = null, displayW = null, displayH = null, _x1 = null, _x2 = null, _x3 = null):
	World["winW"] = w
	World["winH"] = h
	LOV.window_setMode((displayW if L.t(displayW) else w), (displayH if L.t(displayH) else h), {"virtualW": w, "virtualH": h})
	Screen_updateLandscape()

func love_resize(_x1 = null, _x2 = null, _x3 = null):
	Screen_updateLandscape()

func applyPortraitResolution(_x1 = null, _x2 = null, _x3 = null):
	var scale = getPortraitDisplayScale()
	var units = L.lmax(36, L.floor_((L.div((PortraitW * scale), 9) + 0.5)))
	applyResolution(PortraitW, PortraitH, (units * 9), (units * 16))

func syncWindowOrientationForPhase(phase = null, _x1 = null, _x2 = null, _x3 = null):
	if ((phase == "title") or (not (L.t(DevEditor) and L.t(DevEditor.get("active"))))):
		applyPortraitResolution()
	else:
		var s = 1.0
		if (L.t(LOV.get("window")) and L.t(LOV.get("window").get("getDesktopDimensions"))):
			var __m = LOV.window_getDesktopDimensions()
			var dw = __m[0] if __m.size() > 0 else null
			var dh = __m[1] if __m.size() > 1 else null
			if (((L.t(dw) and L.t(dh)) and (dw > 0)) and (dh > 0)):
				s = L.lmin(1.0, L.div((dw * 0.92), LandscapeW), L.div((dh * 0.86), LandscapeH))
		applyResolution(LandscapeW, LandscapeH, L.floor_((LandscapeW * s)), L.floor_((LandscapeH * s)))
	Screen_updateLandscape()

func newTeamState(_x1 = null, _x2 = null, _x3 = null):
	return {"hasBarracks": false, "hasMageTower": false, "hasGrandMasterTower": false, "hasDefenseTower": false, "hasRoyalGuardPost": false, "hasGriffinNest": false, "griffinClass": "Griffin", "griffinTimer": 0, "allow": {"lancer": true, "mage": true, "special1": true, "special2": true, "griffin": true}, "prodMult": {}, "uskill": {}, "heroReady": false, "heroAutoT": 0, "castleTimer": 0, "petTimer": 0, "prodBoost": 0, "hasArchery": false, "lancerUnlocked": false, "lancerCap": 1, "warriorClass": "Knight", "lancerClass": "Lancer", "archerClass": "Archer", "mageClass": "Mage", "kingUsed": false, "kingChargeTimer": 18, "archerUnlocked": false, "special1Unlocked": false, "special2Unlocked": false, "special3Unlocked": false, "special1Cap": 1, "special2Cap": 1, "special3Cap": 1, "special1Timer": 0, "special2Timer": 0, "special3Timer": 0, "knightCap": 1, "archerCap": 1, "mageCap": 1, "grandMasterCap": 1, "griffinCap": 1, "knightSkillCount": 0, "archerSkillCount": 0, "gmSkillCount": 0, "griffinSkillCount": 0, "mageSkillCount": 0, "heroSkillUpCount": 0, "learnedElementSkills": {}, "knightBonusAtk": 0, "knightBonusDef": 0, "archerBonusAtk": 0, "archerRangeMult": 1.0, "archerAreaMult": 1.0, "gmBonusAtk": 0, "gmBonusDef": 0, "griffinBonusAtk": 0, "griffinBonusRange": 0, "griffinAreaTargets": 2, "mageElement": null, "mageBonusAtk": 0, "mageBonusRange": 0, "mageBonusArea": 0, "fireDotBonus": 0, "iceSlowBonus": 0, "windPowerBonus": 0, "heroBonusPower": 0, "heroBonusRadius": 0}

func loadKoreanFont(_x1 = null, _x2 = null, _x3 = null):
	var fontPath = "MaplestoryBold.otf"
	if (not L.t(LOV.filesystem_getInfo(fontPath))):
		fontPath = "Galmuri11-Bold.ttf"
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
		var __a6 = {}
		var __a7 = {}
		var __a8 = {}
		var __a9 = {}
		World["trees"] = __a6
		World["rocks"] = __a7
		World["bushes"] = __a8
		World["rivers"] = __a9
		var __a10 = {}
		var __a11 = {}
		var __a12 = {}
		World["ponds"] = __a10
		World["decos"] = __a11
		World["sheepSpots"] = __a12
		var __a13 = {}
		var __a14 = null
		World["cliffs"] = __a13
		World["groundSpec"] = __a14
		var __a15 = null
		var __a16 = 1
		World["bgPath"] = __a15
		World["bgScale"] = __a16
		World["bgPortrait"] = null
		World["mapW"] = (data.get("mapW") if L.t(data.get("mapW")) else 1400)
	if L.t(data.get("bgImage")):
		World["bgPath"] = data.get("bgImage")
		World["bgScale"] = (data.get("bgScale") if L.t(data.get("bgScale")) else 1)
	if L.t(data.get("bgPortrait")):
		World["bgPortrait"] = data.get("bgPortrait")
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
		var __it17 = data.get("blueSlots")
		for _u in L.ipairs(__it17):
			var pt_2 = __it17[_u]
			L.tinsert(World.get("blueSlots"), {"x": pt_2.get("x"), "y": pt_2.get("y"), "building": null, "hp": 0, "maxHp": 0, "spawnTimer": 0, "spawnInterval": 3.0, "isProducing": false, "nextType": "Knight"})
	if L.t(data.get("redSlots")):
		World["redSlots"] = {}
		var __it18 = data.get("redSlots")
		for _u_2 in L.ipairs(__it18):
			var pt_3 = __it18[_u_2]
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

func applySavedMapToWorld(_x1 = null, _x2 = null, _x3 = null):
	var targetFile = DevEditor.get("saveFile")
	if (L.t(DevEditor.get("lastSavedMapName")) and (DevEditor.get("lastSavedMapName") != "")):
		var namedFile = ("map_" + L.tostring(DevEditor.get("lastSavedMapName")) + ".lua")
		if L.t(LOV.filesystem_getInfo(namedFile)):
			targetFile = namedFile
	if (not L.t(LOV.filesystem_getInfo(targetFile))):
		targetFile = "map_custom.lua"
	if (not L.t(LOV.filesystem_getInfo(targetFile))):
		return false
	var content = LOV.filesystem_read(targetFile)
	var data = (SaveSystem.parse(content) if L.t(content) else content)
	return (applyMapTableToWorld(data) if L.t(data) else false)

func onStageUp(_x1 = null, _x2 = null, _x3 = null):
	var maxS = L.lmax(1, (Account.get("maxStage") if L.t(Account.get("maxStage")) else 1))
	Account["stage"] = (1 if (Account.get("stage") >= maxS) else (Account.get("stage") + 1))
	syncHeroStats()
	SaveSystem.markDirty()

func countAliveWorkers(team = null, _x1 = null, _x2 = null, _x3 = null):
	var c = 0
	var __it19 = World.get("workers")
	for _u in L.ipairs(__it19):
		var w = __it19[_u]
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
	var __it20 = World.get("workers")
	for _u in L.ipairs(__it20):
		var w = __it20[_u]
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
		var __a21 = (hpMult * k)
		var __a22 = (atkMult * k)
		hpMult = __a21
		atkMult = __a22
	elif (not L.t(bo)):
		var k_2 = (0.8 if (L.t(World.get("opponent")) and L.t(World.get("opponent").get("relief"))) else 0.9)
		var __a23 = (hpMult * k_2)
		var __a24 = (atkMult * k_2)
		hpMult = __a23
		atkMult = __a24
	else:
		var __a25 = (hpMult * 0.95)
		var __a26 = (atkMult * 0.95)
		hpMult = __a25
		atkMult = __a26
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
		var __m27 = getEnemyMults()
		hpMult = (__m27[0] if __m27.size() > 0 else null)
		atkMult = (__m27[1] if __m27.size() > 1 else null)
		defTier = (__m27[2] if __m27.size() > 2 else null)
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
	var synergy = false
	if (L.t(ex) and (ex.get("hero") == heroId)):
		synergy = true
		atk = L.floor_(((atk * (1 + HeroRoster.SYNERGY_ATK)) + 0.5))
	L.tinsert(World.get("units"), {"team": team, "type": unitType, "heroId": heroId, "displayName": spec.get("name"), "mark": spec.get("mark"), "trait": spec.get("trait"), "isAir": isAir, "canHitAir": canHitAir, "ownerSlot": ownerSlot, "isSummon": (isSummon if L.t(isSummon) else false), "line": line, "baseRange": spec.get("range"), "x": spawnX, "y": spawnY, "hp": hp, "maxHp": hp, "atk": atk, "def": def, "range": range_, "areaTargets": areaTargets, "atkSpeed": atkSpeed, "atkTimer": 0, "speed": speed, "slowTimer": 0, "burnTimer": 0, "burnDmg": 0, "frenzyTimer": 0, "weakenTimer": 0, "color": color, "lv": unitLv, "bobOffset": (L.random() * 6), "baseArea": areaTargets, "baseCrit": baseCrit, "critChance": baseCrit, "critMult": critMult, "blockBase": (pt.get("block") if L.t(pt) else 0), "blockChance": (pt.get("block") if L.t(pt) else 0), "chargeMult": (pt.get("charge") if L.t(pt) else 0), "chargeCd": 0, "lifeBase": ((pt.get("lifesteal") if L.t(pt) else 0) + tLife), "lifesteal": ((pt.get("lifesteal") if L.t(pt) else 0) + tLife), "reflect": ((pt.get("reflect") if L.t(pt) else 0) + tReflect), "stunChance": (pt.get("stun") if L.t(pt) else 0), "burnOnHit": (pt.get("burn") if L.t(pt) else 0), "airDmgMult": (1 + (pt.get("air") if L.t(pt) else 0)), "bldDmgMult": (1 + (pt.get("bld") if L.t(pt) else 0)), "lastStand": (pt.get("laststand") if L.t(pt) else 0), "regen": (pt.get("regen") if L.t(pt) else 0), "healMult": ((1 + (pt.get("heal") if L.t(pt) else 0)) + tHeal), "lane": 0, "petLv": 0, "laneY": spawnY, "rallyT": 0, "retreatT": 0, "retreated": false, "kiteT": 0, "elemFx": "", "elemFxT": 0, "dustT": 0, "uskillLv": 0, "castAnimT": 0, "castAnimDur": 0.9, "shoutT": 0, "shoutText": "", "headY": (spawnY - 60)})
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
	var __it28 = World.get("units")
	for _u in L.ipairs(__it28):
		var u = __it28[_u]
		if (((u.get("ownerSlot") == slot) and (u.get("hp") > 0)) and (u.get("line") == line)):
			c = (c + 1)
	return c

func fwdY(team = null, _x1 = null, _x2 = null, _x3 = null):
	return (1 if (team == "blue") else (-1))

func findKing(team = null, _x1 = null, _x2 = null, _x3 = null):
	var __it29 = World.get("units")
	for _u in L.ipairs(__it29):
		var u = __it29[_u]
		if (((u.get("team") == team) and (u.get("type") == "King")) and (u.get("hp") > 0)):
			return u
	return null

func countAliveUnitsForSlotAndType(slot = null, unitType = null, _x1 = null, _x2 = null, _x3 = null):
	var c = 0
	var __it30 = World.get("units")
	for _u in L.ipairs(__it30):
		var u = __it30[_u]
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
				var __a31 = slots.get(i)
				var __a32 = sc
				best = __a31
				bestS = __a32
	return best

func findAnyEmptySlot(slots = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(L.length(slots)) + 1):
		if (not L.t(slots.get(i).get("building"))):
			return slots.get(i)
	return null

func buildOnSlot(slot = null, buildingType = null, _x1 = null, _x2 = null, _x3 = null):
	var maxHp = (World.get("BUILDING_HP").get(L.k(buildingType)) if L.t(World.get("BUILDING_HP").get(L.k(buildingType))) else 800)
	var __it33 = World.get("blueSlots")
	for _u in L.ipairs(__it33):
		var bs = __it33[_u]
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
	var __it34 = World.get("units")
	for _u in L.ipairs(__it34):
		var u = __it34[_u]
		if ((u.get("team") == team) and (u.get("hp") > 0)):
			c = (c + 1)
	return c

func enterLandscapeMapEditor(_x1 = null, _x2 = null, _x3 = null):
	DevMenu["open"] = false
	DevMenu["activeSubView"] = null
	DevEditor["active"] = true
	DevEditor["removeMode"] = false
	DevEditor["saveModalOpen"] = false
	applyResolution(LandscapeW, LandscapeH)
	World["camX"] = 0
	DevEditor["msg"] = "가로형 맵에디터 — 아군/적군 슬롯 각 5개 + 아군/적군 방어탑 각 1개 필수 · 본성 위치 지정 지원"
	DevEditor["msgTimer"] = 4.5

func exitLandscapeMapEditorToIntro(_x1 = null, _x2 = null, _x3 = null):
	DevEditor["active"] = false
	DevEditor["removeMode"] = false
	DevEditor["saveModalOpen"] = false
	DevEditor["isPainting"] = false
	DevEditor["isErasing"] = false
	DevMenu["open"] = false
	DevMenu["activeSubView"] = null
	if (World.get("gamePhase") == "title"):
		applyPortraitResolution()

func resetGame(targetPhase = null, _x1 = null, _x2 = null, _x3 = null):
	LobbyUI.result = null
	World["paused"] = false
	var __a35 = null
	var __a36 = null
	World["myEmote"] = __a35
	World["oppEmote"] = __a36
	UI["emoteOpen"] = false
	World["deck"] = {}
	World["deckCd"] = {}
	World["heroShouts"] = {}
	var __it37 = (Account.get("skillDeck") if L.t(Account.get("skillDeck")) else {})
	for _u in L.ipairs(__it37):
		var sid = __it37[_u]
		var sd = ArmyUI.skillById(sid)
		if L.t(sd):
			L.tinsert(World.get("deck"), sid)
			if (sd.get("cd") > 0):
				World.get("deckCd")[L.k(sid)] = sd.get("cd")
	var nextPhase = (targetPhase if L.t(targetPhase) else "prep")
	DevEditor["active"] = false
	DevEditor["removeMode"] = false
	DevEditor["saveModalOpen"] = false
	DevMenu["open"] = false
	DevMenu["activeSubView"] = null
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
	var stageMap = StageMaps.load_(mapIndex)
	World["weather"] = StageMaps.weatherFor(mapIndex)
	World["mapInfo"] = null
	if (L.t(DEV_MODE) and L.t(applySavedMapToWorld())):
		World["mapInfo"] = {"name": "커스텀 맵 (에디터)", "difficulty": "normal"}
	elif L.t(stageMap):
		applyMapTableToWorld(stageMap, true)
		World["mapInfo"] = stageMap
	else:
		applySavedMapToWorld()
	World["tutorialMatch"] = (not L.t(Account.get("tutMatchDone")))
	if (L.t(World.get("tutorialMatch")) and L.t(World.get("opponent"))):
		World.get("opponent")["strong"] = false
	var mi = ({} if (L.t(World.get("opponent")) and (not L.t(World.get("opponent").get("strong")))) else (World.get("mapInfo") if L.t(World.get("mapInfo")) else {}))
	World["hbCache"] = null
	World["blueGold"] = ((World.get("blueGold") + (mi.get("playerGoldBonus") if L.t(mi.get("playerGoldBonus")) else 0)) + (HB().get("startGold") if L.t(HB().get("startGold")) else 0))
	petVisStart()
	World["redGold"] = L.lmax(0, ((World.get("redGold") + L.lmin(0, (mi.get("enemyGoldBonus") if L.t(mi.get("enemyGoldBonus")) else 0))) + (ENEMY_BOOST.get("startGold") if L.t(enemyBoostOn()) else 0)))
	if L.t(World.get("tutorialMatch")):
		World["redGold"] = L.lmax(30, (World.get("redGold") - 80))
	if (L.t(World.get("opponent")) and (not L.t(World.get("opponent").get("strong")))):
		World["redGold"] = L.lmax(60, (World.get("redGold") - 20))
	World["baseHpMax"] = {"blue": L.floor_((((World.get("BASE_HP_MAIN") * ArmyUI.buildingMult(Account, "castle")[0]) * (1 + L.div((MetaSys.getPetBonuses(Account).get("bldHpPct") + HB().get("bldHpPct")), 100))) + 0.5)), "red": L.floor_((((World.get("BASE_HP_MAIN") * (mi.get("enemyBaseHpMult") if L.t(mi.get("enemyBaseHpMult")) else 1.0)) * (0.6 if L.t(World.get("tutorialMatch")) else (ENEMY_BOOST.get("baseHp") if L.t(enemyBoostOn()) else 1))) + 0.5))}
	World["blueBaseHp"] = World.get("baseHpMax").get("blue")
	World["redBaseHp"] = World.get("baseHpMax").get("red")
	World["sheep"] = {}
	var __it38 = (World.get("sheepSpots") if L.t(World.get("sheepSpots")) else {})
	for i in L.ipairs(__it38):
		var sp = __it38[i]
		L.tinsert(World.get("sheep"), {"x": sp.get("x"), "y": sp.get("y"), "hx": sp.get("x"), "hy": sp.get("y"), "tx": sp.get("x"), "ty": sp.get("y"), "state": "grass", "t": (L.random() * 3), "seed": (i * 0.37), "facing": (1 if (L.mod(i, 2) == 0) else (-1))})
	World["clouds"] = {}
	for i_2 in range(1, int((World.get("cloudCount") if L.t(World.get("cloudCount")) else 2)) + 1):
		L.tinsert(World.get("clouds"), {"x": L.random((-300), World.get("mapW")), "y": L.random(80, (World.get("mapH") - 160)), "v": (10 + (L.random() * 14)), "kind": L.random(1, 8), "s": (0.55 + (L.random() * 0.45))})
	buildNavGrid()
	var __a39 = (World.get("blueBasePos").get("x") + 70)
	var __a40 = World.get("blueBasePos").get("y")
	hero["x"] = __a39
	hero["y"] = __a40
	var __a41 = (World.get("redBasePos").get("x") - 70)
	var __a42 = World.get("redBasePos").get("y")
	redHero["x"] = __a41
	redHero["y"] = __a42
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
	if (L.t(ClashMode.on) and L.t(clashSetup)):
		clashSetup()
	else:
		spawnWorker("blue", 0, 0)
		spawnWorker("red", 0, 0)
	if ((not L.t(ClashMode.on)) and L.t(enemyBoostOn())):
		World["redExtraWorkerAt"] = 150
	var __a43 = 0
	var __a44 = 0
	var __a45 = {}
	World["shake"] = __a43
	World["hitstop"] = __a44
	World["dmgNums"] = __a45
	var __a46 = 0
	var __a47 = 0
	World["critJoltCd"] = __a46
	World["critSfxCd"] = __a47
	if L.t(World.get("critFx")):
		var __it48 = World.get("critFx")
		for _u_2 in L.ipairs(__it48):
			var cf = __it48[_u_2]
			cf["on"] = false
	World["baseHitT"] = {"blue": 0, "red": 0}
	if L.t(initWeather):
		initWeather()

func beginMatchEnd(winningTeam = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") == "gameover") or (World.get("gamePhase") == "dying")):
		return
	DevEditor["active"] = false
	DevEditor["removeMode"] = false
	DevEditor["saveModalOpen"] = false
	DevMenu["open"] = false
	DevMenu["activeSubView"] = null
	World["winner"] = winningTeam
	World["gamePhase"] = "dying"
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
		var __a49 = goldGain
		var __a50 = expGain
		var __a51 = 3
		World.get("lastResult")["gold"] = __a49
		World.get("lastResult")["exp"] = __a50
		World.get("lastResult")["gems"] = __a51
		SFX.play("win")
	else:
		Account["exp"] = (Account.get("exp") + 8)
		Account["gold"] = (Account.get("gold") + 40)
		var __a52 = 40
		var __a53 = 8
		World.get("lastResult")["gold"] = __a52
		World.get("lastResult")["exp"] = __a53
		SFX.play("lose")
	while (Account.get("exp") >= Account.get("maxExp")):
		Account["exp"] = (Account.get("exp") - Account.get("maxExp"))
		Account["level"] = (Account.get("level") + 1)
		Account["maxExp"] = (Account.get("maxExp") + 20)
	var res = LobbyUI.applyMatchResult(Account, (winningTeam == "BLUE"), strongR, World.get("lastResult").get("gold"))
	if (winningTeam == "BLUE"):
		res["building"] = ArmyUI.grantBuildingCard(Account)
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
	var __it54 = World.get("units")
	for _u in L.ipairs(__it54):
		var u = __it54[_u]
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
		var __it55 = World.get("units")
		for _u in L.ipairs(__it55):
			var u = __it55[_u]
			if ((u.get("team") == team) and (BT.call(u.get("type")) == "Mage")):
				u["atk"] = (u.get("atk") + 10)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("불 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 폭발 잉걸불!")
	elif (skillId == "fire_inferno_mark"):
		st["fireDotBonus"] = (st.get("fireDotBonus") + 5)
		st["mageBonusAtk"] = (st.get("mageBonusAtk") + 6)
		var __it56 = World.get("units")
		for _u_2 in L.ipairs(__it56):
			var u_2 = __it56[_u_2]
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
		var __it57 = World.get("units")
		for _u_3 in L.ipairs(__it57):
			var u_3 = __it57[_u_3]
			if ((u_3.get("team") == team) and (BT.call(u_3.get("type")) == "Mage")):
				u_3["atk"] = (u_3.get("atk") + 8)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("물 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 서리 파동!")
	elif (skillId == "ice_deep_freeze"):
		st["iceSlowBonus"] = (st.get("iceSlowBonus") + 0.1)
		st["mageBonusAtk"] = (st.get("mageBonusAtk") + 6)
		var __it58 = World.get("units")
		for _u_4 in L.ipairs(__it58):
			var u_4 = __it58[_u_4]
			if ((u_4.get("team") == team) and (BT.call(u_4.get("type")) == "Mage")):
				u_4["atk"] = (u_4.get("atk") + 6)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("물 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 혹한 결빙!")
	elif (skillId == "wind_gale_power"):
		st["windPowerBonus"] = (st.get("windPowerBonus") + 10)
		var __it59 = World.get("units")
		for _u_5 in L.ipairs(__it59):
			var u_5 = __it59[_u_5]
			if ((u_5.get("team") == team) and (BT.call(u_5.get("type")) == "Mage")):
				u_5["atk"] = (u_5.get("atk") + 10)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("바람 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 질풍 공격 강화!")
	elif (skillId == "wind_storm_range"):
		st["windPowerBonus"] = (st.get("windPowerBonus") + 5)
		st["mageBonusRange"] = (st.get("mageBonusRange") + 25)
		st["mageBonusArea"] = (st.get("mageBonusArea") + 1)
		var __it60 = World.get("units")
		for _u_6 in L.ipairs(__it60):
			var u_6 = __it60[_u_6]
			if ((u_6.get("team") == team) and (BT.call(u_6.get("type")) == "Mage")):
				u_6["atk"] = (u_6.get("atk") + 5)
				u_6["range"] = (u_6.get("range") + 25)
				u_6["areaTargets"] = (u_6.get("areaTargets") + 1)
		if (team == "blue"):
			UI.get("drawBanner")["text"] = ("바람 속성 기술(" + L.tostring(st.get("mageSkillCount")) + "/" + L.tostring(World.get("MAX_CLASS_SKILL_LEVEL")) + ") 폭풍 사거리·범위!")
	elif (skillId == "wind_tempest_burst"):
		st["windPowerBonus"] = (st.get("windPowerBonus") + 8)
		st["mageBonusArea"] = (st.get("mageBonusArea") + 1)
		var __it61 = World.get("units")
		for _u_7 in L.ipairs(__it61):
			var u_7 = __it61[_u_7]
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
				vibrate(150)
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
			var __it62 = World.get("units")
			for _u_2 in L.ipairs(__it62):
				var u = __it62[_u_2]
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
			var __it63 = World.get("units")
			for _u_4 in L.ipairs(__it63):
				var u_2 = __it63[_u_4]
				if (((u_2.get("team") == team) and (u_2.get("type") == ut)) and (u_2.get("hp") > 0)):
					applyUnitSkill(u_2, (lvNow + 1))
			banner.call((L.tostring(HeroRoster.HEROES.get("human").get("units").get(L.k(ut)).get("name")) + " [" + L.tostring(UNIT_SKILLS.get(L.k(ut)).get("name")) + "] Lv." + L.tostring((lvNow + 1)) + "! " + L.tostring(unitSkillText(ut, (lvNow + 1)))), {1: 0.75, 2: 0.85, 3: 1})
			done = true
	elif (choice.get("id") == "knight_skill_def_atk"):
		if (st.get("knightSkillCount") < World.get("MAX_CLASS_SKILL_LEVEL")):
			st["knightSkillCount"] = (st.get("knightSkillCount") + 1)
			st["knightBonusDef"] = (st.get("knightBonusDef") + 4)
			st["knightBonusAtk"] = (st.get("knightBonusAtk") + 5)
			var __it64 = World.get("units")
			for _u_5 in L.ipairs(__it64):
				var u_3 = __it64[_u_5]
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
			var __it65 = World.get("units")
			for _u_6 in L.ipairs(__it65):
				var u_4 = __it65[_u_6]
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
			var __it66 = World.get("units")
			for _u_7 in L.ipairs(__it66):
				var u_5 = __it66[_u_7]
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

func performRedAiAction(_x1 = null, _x2 = null, _x3 = null):
	if ((World.get("redGold") < 80) or ((World.get("gamePhase") != "prep") and (World.get("gamePhase") != "battle"))):
		return
	var redBld = countBuildings("red")
	var wantSave = false
	if (L.t(wantSave) and (L.random(1, 100) <= 38)):
		return
	var list = generateThreeChoices("red", World.get("redGold"))
	if (L.length(list) > 0):
		var smartChance = L.lmin(92, ((45 + (getEnemyTier() * 6)) + (15 if (L.t(World.get("opponent")) and L.t(World.get("opponent").get("strong"))) else 0)))
		if L.t(World.get("tutorialMatch")):
			smartChance = 15
		elif L.t(newbieMatch()):
			smartChance = L.lmin(smartChance, (20 + (winCount() * 6)))
		elif (L.t(World.get("opponent")) and L.t(World.get("opponent").get("relief"))):
			smartChance = L.lmax(15, (smartChance - 20))
		var picked = list.get(L.k(L.random(1, L.length(list))))
		if (L.random(1, 100) <= smartChance):
			for _u in L.ipairs(list):
				var c = list[_u]
				if L.t(c.get("recommended")):
					picked = c
					break
		tryBuyChoice("red", picked)

func updateWorkerRespawnQueue(team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var queue = getWorkerQueue(team)
	if ((not L.t(World.get("spawnEnabled"))) or (L.length(queue) == 0)):
		return
	queue[1] = (queue.get(1) - dt)
	if (queue.get(1) <= 0):
		L.tremove(queue, 1)
		var basePos = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
		L.tinsert(World.get("workers"), {"team": team, "x": (basePos.get("x") + L.random((-15), 15)), "y": (basePos.get("y") + L.random((-15), 15)), "hp": 45, "maxHp": 45, "def": 0, "speed": (L.floor_(((95 * (1 + L.div((MetaSys.getPetBonuses(Account).get("workerSpeedPct") + HB().get("workerSpeedPct")), 100))) + 0.5)) if (team == "blue") else 95), "slowTimer": 0, "burnTimer": 0, "burnDmg": 0, "state": "to_mine", "mineTimer": 0, "mineDuration": World.get("MINE_DURATION"), "carryGold": false, "facing": (1 if (team == "blue") else (-1)), "animTimer": 0, "frame": 1})
		spawnPopup(basePos.get("x"), (basePos.get("y") - 50), "일꾼 복귀!", {1: 0.6, 2: 1, 3: 0.7})

func updateSlowWorkerProduction(team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var alive = countAliveWorkers(team)
	var queue = getWorkerQueue(team)
	if ((not L.t(World.get("spawnEnabled"))) or ((alive + L.length(queue)) >= World.get("INITIAL_AUTO_WORKERS"))):
		return
	if (team == "blue"):
		World["blueWorkerProduceTimer"] = (World.get("blueWorkerProduceTimer") - dt)
		if (World.get("blueWorkerProduceTimer") <= 0):
			World["blueWorkerProduceTimer"] = World.get("WORKER_AUTO_PRODUCE_INTERVAL")
			if L.t(spawnWorker("blue", L.random((-15), 15), L.random((-15), 15))):
				spawnPopup(World.get("blueBasePos").get("x"), (World.get("blueBasePos").get("y") - 55), "새 일꾼 생산!", {1: 0.99, 2: 0.84, 3: 0.34})
	else:
		World["redWorkerProduceTimer"] = (World.get("redWorkerProduceTimer") - dt)
		if (World.get("redWorkerProduceTimer") <= 0):
			World["redWorkerProduceTimer"] = World.get("WORKER_AUTO_PRODUCE_INTERVAL")
			spawnWorker("red", L.random((-15), 15), L.random((-15), 15))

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
	var __it67 = World.get("trees")
	for _u in L.ipairs(__it67):
		var tr = __it67[_u]
		var dx = (nx - tr.get("x"))
		var dy = (ny - tr.get("y"))
		if (sqrt(((dx * dx) + (dy * dy))) < (20 + r)):
			return true
	var __it68 = World.get("rocks")
	for _u_2 in L.ipairs(__it68):
		var rk = __it68[_u_2]
		var dx_2 = (nx - rk.get("x"))
		var dy_2 = (ny - rk.get("y"))
		if (sqrt(((dx_2 * dx_2) + (dy_2 * dy_2))) < (18 + r)):
			return true
	var __it69 = (World.get("ponds") if L.t(World.get("ponds")) else {})
	for _u_3 in L.ipairs(__it69):
		var p = __it69[_u_3]
		if ((((nx > (p.get("x") - r)) and (nx < ((p.get("x") + p.get("w")) + r))) and (ny > (p.get("y") - r))) and (ny < ((p.get("y") + p.get("h")) + r))):
			return true
	var __it70 = (World.get("cliffs") if L.t(World.get("cliffs")) else {})
	for _u_4 in L.ipairs(__it70):
		var p_2 = __it70[_u_4]
		if ((((nx > (p_2.get("x") - r)) and (nx < ((p_2.get("x") + p_2.get("w")) + r))) and (ny > (p_2.get("y") - r))) and (ny < ((p_2.get("y") + p_2.get("h")) + r))):
			return true
	return false

func getTerrainSpeedMult(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var mult = 1.0
	var __it71 = World.get("rivers")
	for _u in L.ipairs(__it71):
		var rv = __it71[_u]
		var dx = (x - rv.get("x"))
		var dy = (y - rv.get("y"))
		if (sqrt(((dx * dx) + (dy * dy))) <= 52):
			mult = L.lmin(mult, 0.7)
	var __it72 = World.get("bushes")
	for _u_2 in L.ipairs(__it72):
		var bs = __it72[_u_2]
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
				var __a73 = sideA_x
				var __a74 = sideA_y
				entity["x"] = __a73
				entity["y"] = __a74
			else:
				var __a75 = sideB_x
				var __a76 = sideB_y
				entity["x"] = __a75
				entity["y"] = __a76
		elif L.t(aOk):
			var __a77 = sideA_x
			var __a78 = sideA_y
			entity["x"] = __a77
			entity["y"] = __a78
		elif L.t(bOk):
			var __a79 = sideB_x
			var __a80 = sideB_y
			entity["x"] = __a79
			entity["y"] = __a80
	if (dx != 0):
		entity["facing"] = (1 if (dx > 0) else (-1))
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
	var __a81 = x
	var __a82 = y
	var __a83 = 0
	slot["x"] = __a81
	slot["y"] = __a82
	slot["t"] = __a83
	slot["s"] = (0.8 if L.t(big) else 0.62)
	slot["rot"] = ((L.random() * 0.8) - 0.4)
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

func onHit(src = null, target = null, dmg = null, kind = null, _x1 = null, _x2 = null, _x3 = null):
	target["hitT"] = 0.14
	if ((kind != "building") and L.t(src)):
		var dx = (target.get("x") - src.get("x"))
		var dy = (target.get("y") - src.get("y"))
		var d = sqrt(((dx * dx) + (dy * dy)))
		if (d < 1):
			d = 1
		var melee = ((src.get("range") if L.t(src.get("range")) else 40) < 70)
		var kb = (10 if (src.get("trait") == "siege") else (7 if L.t(melee) else 3))
		var nx = (target.get("x") + (L.div(dx, d) * kb))
		var ny = (target.get("y") + ((L.div(dy, d) * kb) * 0.6))
		if (((ny > 100) and (ny < (World.get("mapH") - 40))) and (not L.t(isBlockedByObstacle(nx, ny, 10)))):
			var __a84 = nx
			var __a85 = ny
			target["x"] = __a84
			target["y"] = __a85
		if L.t(melee):
			spawnSpriteFx("explosion_small", (target.get("x") + L.random((-6), 6)), (target.get("y") - 14), 0.24, 0.25)
	addDmgNum(target.get("x"), (target.get("y") - 34), dmg, (target.get("team") == "blue"), (dmg >= 40))
	if (dmg >= 40):
		World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 3)

func startAttackAnim(u = null, tx = null, _x1 = null, _x2 = null, _x3 = null):
	var dur = L.lmin(0.55, L.lmax(0.3, (u.get("atkSpeed") * 0.7)))
	var __a86 = dur
	var __a87 = dur
	u["atkAnimT"] = __a86
	u["atkAnimDur"] = __a87
	if (L.t(tx) and (tx != u.get("x"))):
		u["facing"] = (1 if (tx > u.get("x")) else (-1))

func buildNavGrid(_x1 = null, _x2 = null, _x3 = null):
	var obstacles = {}
	var __it88 = World.get("trees")
	for _u in L.ipairs(__it88):
		var tr = __it88[_u]
		L.tinsert(obstacles, {"x": tr.get("x"), "y": tr.get("y"), "r": 20})
	var __it89 = World.get("rocks")
	for _u_2 in L.ipairs(__it89):
		var rk = __it89[_u_2]
		L.tinsert(obstacles, {"x": rk.get("x"), "y": rk.get("y"), "r": 18})
	var __it90 = (World.get("ponds") if L.t(World.get("ponds")) else {})
	for _u_3 in L.ipairs(__it90):
		var p = __it90[_u_3]
		L.tinsert(obstacles, {"x": p.get("x"), "y": p.get("y"), "w": p.get("w"), "h": p.get("h"), "rect": true})
	var __it91 = (World.get("cliffs") if L.t(World.get("cliffs")) else {})
	for _u_4 in L.ipairs(__it91):
		var p_2 = __it91[_u_4]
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
		var __a92 = entity.get("x")
		var __a93 = entity.get("y")
		entity["lastX"] = __a92
		entity["lastY"] = __a93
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
		var __a94 = tx
		var __a95 = ty
		entity["pathGX"] = __a94
		entity["pathGY"] = __a95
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
		if (dx != 0):
			entity["facing"] = (1 if (dx > 0) else (-1))
		return ((distBetween(entity.get("x"), entity.get("y"), tx, ty) < 6) if ((L.t(arrived) and (i >= L.length(p))) and (not L.t(p.get("short")))) else ((not L.t(p.get("short"))) if (L.t(arrived) and (i >= L.length(p))) else ((i >= L.length(p)) if L.t(arrived) else arrived)))
	if (L.t(forced) and L.t(entity.get("unstickSide"))):
		var len_ = sqrt(((dx * dx) + (dy * dy)))
		var px = (L.div((-dy), len_) * entity.get("unstickSide"))
		var py = (L.div(dx, len_) * entity.get("unstickSide"))
		var s = ((entity.get("speed") if L.t(entity.get("speed")) else 60) * dt)
		var nx = (entity.get("x") + (px * s))
		var ny = (entity.get("y") + (py * s))
		if (((ny > 110) and (ny < (World.get("mapH") - 80))) and (not L.t(isBlockedByObstacle(nx, ny, 12)))):
			var __a96 = nx
			var __a97 = ny
			entity["x"] = __a96
			entity["y"] = __a97
			return false
	return stepTowards(entity, tx, ty, dt)

func setDevMsg(text = null, sec = null, _x1 = null, _x2 = null, _x3 = null):
	DevEditor["msg"] = text
	DevEditor["msgTimer"] = (sec if L.t(sec) else 3.5)

func isTerrainDevTool(toolId = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((toolId == "tree") or (toolId == "rock")) or (toolId == "bush")) or (toolId == "river"))

func snapDevCoord(x = null, y = null, isTerrain = null, _x1 = null, _x2 = null, _x3 = null):
	var minX = (0 if L.t(isTerrain) else 36)
	var maxX = (World.get("mapW") if L.t(isTerrain) else (World.get("mapW") - 36))
	var minY = (80 if L.t(isTerrain) else 104)
	var maxY = (World.get("mapH") if L.t(isTerrain) else (World.get("mapH") - 28))
	var sx = L.lmax(minX, L.lmin(maxX, x))
	var sy = L.lmax(minY, L.lmin(maxY, y))
	if L.t(DevEditor.get("snapToGrid")):
		var g = DevEditor.get("gridSize")
		sx = (L.floor_(L.div((sx + L.div(g, 2)), g)) * g)
		sy = (L.floor_(L.div((sy + L.div(g, 2)), g)) * g)
		sx = L.lmax(minX, L.lmin(maxX, sx))
		sy = L.lmax(minY, L.lmin(maxY, sy))
	return [sx, sy]

func removeNearCoord(list = null, wx = null, wy = null, radius = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.irange(L.length(list), 1, (-1)):
		var dx = (list.get(L.k(i)).get("x") - wx)
		var dy = (list.get(L.k(i)).get("y") - wy)
		if (sqrt(((dx * dx) + (dy * dy))) <= radius):
			L.tremove(list, i)
			return true
	return false

func removeAnySlotOrObjectNear(wx = null, wy = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(removeNearCoord(World.get("blueSlots"), wx, wy, 30)):
		setDevMsg("아군 건물 슬롯 제거 완료", 2.2)
		return true
	if L.t(removeNearCoord(World.get("redSlots"), wx, wy, 30)):
		setDevMsg("적군 건물 슬롯 제거 완료", 2.2)
		return true
	if (L.t(World.get("blueDefenseSpot")) and (distBetween(wx, wy, World.get("blueDefenseSpot").get("x"), World.get("blueDefenseSpot").get("y")) <= 32)):
		World["blueDefenseSpot"] = {"x": 0, "y": 0}
		setDevMsg("아군 방어탑 슬롯 제거 완료", 2.2)
		return true
	if (L.t(World.get("redDefenseSpot")) and (distBetween(wx, wy, World.get("redDefenseSpot").get("x"), World.get("redDefenseSpot").get("y")) <= 32)):
		World["redDefenseSpot"] = {"x": 0, "y": 0}
		setDevMsg("적군 방어탑 슬롯 제거 완료", 2.2)
		return true
	if L.t(removeNearCoord(World.get("trees"), wx, wy, 26)):
		setDevMsg("나무 제거 완료", 2.0)
		return true
	if L.t(removeNearCoord(World.get("rocks"), wx, wy, 24)):
		setDevMsg("바위 제거 완료", 2.0)
		return true
	if L.t(removeNearCoord(World.get("bushes"), wx, wy, 24)):
		setDevMsg("덤불 제거 완료", 2.0)
		return true
	if L.t(removeNearCoord(World.get("rivers"), wx, wy, 48)):
		setDevMsg("강가 제거 완료", 2.0)
		return true
	return false

func removeAllEditorItems(_x1 = null, _x2 = null, _x3 = null):
	World["blueSlots"] = {}
	World["redSlots"] = {}
	World["goldMineSpots"] = {}
	World["blueDefenseSpot"] = {"x": 0, "y": 0}
	World["redDefenseSpot"] = {"x": 0, "y": 0}
	World["trees"] = {}
	World["rocks"] = {}
	World["bushes"] = {}
	World["rivers"] = {}
	setDevMsg("모든 슬롯 및 지형 오브젝트를 제거했습니다.", 3.0)

func addSlotWithMax5AndReplaceLast(slotList = null, sx = null, sy = null, teamLabel = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(removeNearCoord(slotList, sx, sy, 18)):
		setDevMsg((L.tostring(teamLabel) + " 건물 슬롯 제거 (" + L.tostring(L.length(slotList)) + "/" + L.tostring(DevEditor.get("requiredBlueSlots")) + ")"), 2.2)
		return
	if (L.length(slotList) >= DevEditor.get("requiredBlueSlots")):
		L.tremove(slotList, L.length(slotList))
		L.tinsert(slotList, {"x": sx, "y": sy, "building": null, "hp": 0, "maxHp": 0, "spawnTimer": 0, "spawnInterval": 3.0, "isProducing": false, "nextType": "Knight"})
		setDevMsg((L.tostring(teamLabel) + " 슬롯 5개 제한: 마지막 슬롯 제거 후 새 위치에 생성 (" + L.tostring(L.length(slotList)) + "/5)"), 2.8)
	else:
		L.tinsert(slotList, {"x": sx, "y": sy, "building": null, "hp": 0, "maxHp": 0, "spawnTimer": 0, "spawnInterval": 3.0, "isProducing": false, "nextType": "Knight"})
		setDevMsg((L.tostring(teamLabel) + " 건물 슬롯 추가 (" + L.tostring(L.length(slotList)) + "/" + L.tostring(DevEditor.get("requiredBlueSlots")) + ")"), 2.2)

func setBasePositionBySide(sx = null, sy = null, _x1 = null, _x2 = null, _x3 = null):
	if (sx <= L.div(World.get("mapW"), 2)):
		World["blueBasePos"] = {"x": sx, "y": sy}
		setDevMsg(("아군 본성 위치 지정 완료 (" + L.tostring(sx) + ", " + L.tostring(sy) + ")"), 2.2)
	else:
		World["redBasePos"] = {"x": sx, "y": sy}
		setDevMsg(("적군 본성 위치 지정 완료 (" + L.tostring(sx) + ", " + L.tostring(sy) + ")"), 2.2)

func setGoldMineSpotLimitedOne(sx = null, sy = null, _x1 = null, _x2 = null, _x3 = null):
	if (sx <= L.div(World.get("mapW"), 2)):
		World["blueMinePos"] = {"x": sx, "y": sy}
		setDevMsg(("아군 금광 위치 지정 (" + L.tostring(sx) + ", " + L.tostring(sy) + ")"), 2.2)
	else:
		World["redMinePos"] = {"x": sx, "y": sy}
		setDevMsg(("적군 금광 위치 지정 (" + L.tostring(sx) + ", " + L.tostring(sy) + ")"), 2.2)

func hasCoordNear(list = null, wx = null, wy = null, radius = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(L.length(list)) + 1):
		var dx = (list.get(i).get("x") - wx)
		var dy = (list.get(i).get("y") - wy)
		if (sqrt(((dx * dx) + (dy * dy))) <= radius):
			return true
	return false

func applyDevToolAt(wx = null, wy = null, isDrag = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(DevEditor.get("removeMode")):
		if ((not L.t(removeAnySlotOrObjectNear(wx, wy))) and (not L.t(isDrag))):
			setDevMsg("해당 위치에 제거할 슬롯/오브젝트가 없습니다.", 2.0)
		return
	var tool = DevEditor.get("tools").get(L.k(DevEditor.get("toolIndex")))
	if (not L.t(tool)):
		return
	var __m = snapDevCoord(wx, wy, isTerrainDevTool(tool.get("id")))
	var sx = __m[0] if __m.size() > 0 else null
	var sy = __m[1] if __m.size() > 1 else null
	if (tool.get("id") == "blue_slot"):
		if ((not L.t(isDrag)) or (not L.t(hasCoordNear(World.get("blueSlots"), sx, sy, 18)))):
			addSlotWithMax5AndReplaceLast(World.get("blueSlots"), sx, sy, "아군")
	elif (tool.get("id") == "red_slot"):
		if ((not L.t(isDrag)) or (not L.t(hasCoordNear(World.get("redSlots"), sx, sy, 18)))):
			addSlotWithMax5AndReplaceLast(World.get("redSlots"), sx, sy, "적군")
	elif (tool.get("id") == "base_pos"):
		setBasePositionBySide(sx, sy)
	elif (tool.get("id") == "gold_mine"):
		setGoldMineSpotLimitedOne(sx, sy)
	elif (tool.get("id") == "blue_def"):
		World["blueDefenseSpot"] = {"x": sx, "y": sy}
		setDevMsg("아군 방어탑 슬롯 배치 완료 (1/1)", 2.0)
	elif (tool.get("id") == "red_def"):
		World["redDefenseSpot"] = {"x": sx, "y": sy}
		setDevMsg("적군 방어탑 슬롯 배치 완료 (1/1)", 2.0)
	elif (tool.get("id") == "tree"):
		if L.t(isDrag):
			if (not L.t(hasCoordNear(World.get("trees"), sx, sy, 18))):
				L.tinsert(World.get("trees"), {"x": sx, "y": sy})
		elif (not L.t(removeNearCoord(World.get("trees"), sx, sy, 18))):
			L.tinsert(World.get("trees"), {"x": sx, "y": sy})
	elif (tool.get("id") == "rock"):
		if L.t(isDrag):
			if (not L.t(hasCoordNear(World.get("rocks"), sx, sy, 16))):
				L.tinsert(World.get("rocks"), {"x": sx, "y": sy})
		elif (not L.t(removeNearCoord(World.get("rocks"), sx, sy, 16))):
			L.tinsert(World.get("rocks"), {"x": sx, "y": sy})
	elif (tool.get("id") == "bush"):
		if L.t(isDrag):
			if (not L.t(hasCoordNear(World.get("bushes"), sx, sy, 16))):
				L.tinsert(World.get("bushes"), {"x": sx, "y": sy})
		elif (not L.t(removeNearCoord(World.get("bushes"), sx, sy, 16))):
			L.tinsert(World.get("bushes"), {"x": sx, "y": sy})
	elif (tool.get("id") == "river"):
		if (not L.t(hasCoordNear(World.get("rivers"), sx, sy, 20))):
			var merged = hasCoordNear(World.get("rivers"), sx, sy, 96)
			L.tinsert(World.get("rivers"), {"x": sx, "y": sy})
			if L.t(merged):
				setDevMsg("강가가 인접 강가와 하나로 병합되었습니다! (우클릭·제거모드로 삭제)", 2.2)
			else:
				setDevMsg("강가 배치 (겹쳐 그리면 하나로 합쳐짐 · 속도 -30%)", 2.4)

func eraseDevAt(wx = null, wy = null, _x1 = null, _x2 = null, _x3 = null):
	removeAnySlotOrObjectNear(wx, wy)

func serializeXYList(list = null, _x1 = null, _x2 = null, _x3 = null):
	var parts = {1: "{"}
	for _u in L.ipairs(list):
		var item = list[_u]
		L.tinsert(parts, L.format("    { x = %d, y = %d },", [L.floor_(item.get("x")), L.floor_(item.get("y"))]))
	L.tinsert(parts, "  }")
	return L.tconcat(parts, "\n")

func checkMapSaveRequirements(_x1 = null, _x2 = null, _x3 = null):
	var bSlots = L.length(World.get("blueSlots"))
	var rSlots = L.length(World.get("redSlots"))
	var bDef = (1 if L.t(hasValidSpot(World.get("blueDefenseSpot"))) else 0)
	var rDef = (1 if L.t(hasValidSpot(World.get("redDefenseSpot"))) else 0)
	if ((((bSlots != DevEditor.get("requiredBlueSlots")) or (rSlots != DevEditor.get("requiredRedSlots"))) or (bDef != DevEditor.get("requiredBlueDef"))) or (rDef != DevEditor.get("requiredRedDef"))):
		return [false, L.format("저장 불가! [아군건물 %d/5, 적군건물 %d/5, 아군방어탑 %d/1, 적군방어탑 %d/1] 조건이 필요합니다.", [bSlots, rSlots, bDef, rDef])]
	return [true, null]

func sanitizeMapName(raw = null, _x1 = null, _x2 = null, _x3 = null):
	var cleaned = L.sgsub(L.sgsub(L.sgsub(L.tostring((raw if L.t(raw) else "")), "[\\/:*?\"<>|]", "_")[0], "^%s+", "")[0], "%s+$", "")[0]
	if (cleaned == ""):
		return "custom_stage"
	return cleaned

func openSaveMapModal(_x1 = null, _x2 = null, _x3 = null):
	var __m = checkMapSaveRequirements()
	var ok = __m[0] if __m.size() > 0 else null
	var errMsg = __m[1] if __m.size() > 1 else null
	if (not L.t(ok)):
		setDevMsg(errMsg, 4.5)
		return false
	DevEditor["saveModalOpen"] = true
	DevEditor["isPainting"] = false
	DevEditor["isErasing"] = false
	return true

func confirmSaveMapWithName(_x1 = null, _x2 = null, _x3 = null):
	var __m = checkMapSaveRequirements()
	var okReq = __m[0] if __m.size() > 0 else null
	var errMsg = __m[1] if __m.size() > 1 else null
	if (not L.t(okReq)):
		setDevMsg(errMsg, 4.5)
		DevEditor["saveModalOpen"] = false
		return false
	var mapTitle = sanitizeMapName(DevEditor.get("mapNameInput"))
	DevEditor["lastSavedMapName"] = mapTitle
	var namedFile = ("map_" + L.tostring(mapTitle) + ".lua")
	var content = L.tconcat({1: "return {", 2: L.format("  mapName = %q,", [mapTitle]), 3: L.format("  blueBasePos = { x = %d, y = %d },", [L.floor_(World.get("blueBasePos").get("x")), L.floor_(World.get("blueBasePos").get("y"))]), 4: L.format("  redBasePos = { x = %d, y = %d },", [L.floor_(World.get("redBasePos").get("x")), L.floor_(World.get("redBasePos").get("y"))]), 5: L.format("  blueDefenseSpot = { x = %d, y = %d },", [L.floor_(World.get("blueDefenseSpot").get("x")), L.floor_(World.get("blueDefenseSpot").get("y"))]), 6: L.format("  redDefenseSpot = { x = %d, y = %d },", [L.floor_(World.get("redDefenseSpot").get("x")), L.floor_(World.get("redDefenseSpot").get("y"))]), 7: L.format("  blueMinePos = { x = %d, y = %d },", [L.floor_(World.get("blueMinePos").get("x")), L.floor_(World.get("blueMinePos").get("y"))]), 8: L.format("  redMinePos = { x = %d, y = %d },", [L.floor_(World.get("redMinePos").get("x")), L.floor_(World.get("redMinePos").get("y"))]), 9: ("  blueSlots = " + L.tostring(serializeXYList(World.get("blueSlots"))) + ","), 10: ("  redSlots = " + L.tostring(serializeXYList(World.get("redSlots"))) + ","), 11: ("  trees = " + L.tostring(serializeXYList(World.get("trees"))) + ","), 12: ("  rocks = " + L.tostring(serializeXYList(World.get("rocks"))) + ","), 13: ("  bushes = " + L.tostring(serializeXYList(World.get("bushes"))) + ","), 14: ("  rivers = " + L.tostring(serializeXYList(World.get("rivers")))), 15: "}"}, "\n")
	var okNamed = LOV.filesystem_write(namedFile, content)
	var okCustom = LOV.filesystem_write(DevEditor.get("saveFile"), content)
	DevEditor["saveModalOpen"] = false
	if (L.t(okNamed) or L.t(okCustom)):
		var saveDir = (LOV.filesystem_getSaveDirectory() if L.t(LOV.filesystem_getSaveDirectory()) else "")
		setDevMsg(("[" + L.tostring(mapTitle) + "] 저장 완료(" + L.tostring(namedFile) + ") | 저장경로: " + L.tostring(saveDir)), 5.5)
		return true
	else:
		setDevMsg("저장 실패", 3.5)
		return false

func loadDevMap(_x1 = null, _x2 = null, _x3 = null):
	if L.t(applySavedMapToWorld()):
		setDevMsg(("불러오기 완료(" + L.tostring(DevEditor.get("lastSavedMapName")) + ")"), 3.5)
	else:
		setDevMsg("불러올 수 있는 저장 맵 파일이 없습니다.", 3.0)

func getDevActionButtonRects(_x1 = null, _x2 = null, _x3 = null):
	var y = 10
	var h = 28
	var gap = 8
	var exitW = 108
	var saveW = 96
	var clearW = 96
	var removeW = 96
	var exitX = ((World.get("winW") - 12) - exitW)
	var saveX = ((exitX - gap) - saveW)
	var clearX = ((saveX - gap) - clearW)
	var removeX = ((clearX - gap) - removeW)
	return {"remove": {"x": removeX, "y": y, "w": removeW, "h": h}, "clear": {"x": clearX, "y": y, "w": clearW, "h": h}, "save": {"x": saveX, "y": y, "w": saveW, "h": h}, "exit": {"x": exitX, "y": y, "w": exitW, "h": h}}

func getDevToolButtonRect(idx = null, _x1 = null, _x2 = null, _x3 = null):
	var count = L.lmax(1, L.length(DevEditor.get("tools")))
	var marginX = 12
	var gap = 4
	var usableW = ((World.get("winW") - (marginX * 2)) - (gap * (count - 1)))
	var bw = L.floor_(L.div(usableW, count))
	var bh = 26
	var startX = (marginX + ((idx - 1) * (bw + gap)))
	return [startX, 44, bw, bh]

func love_load(_x1 = null, _x2 = null, _x3 = null):
	LOV.window_setTitle("Realm Blitz 모바일 - 인트로(세로) & 가로형 맵에디터/전장")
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
		var __it98 = L.arr(__va)
		for _u in L.ipairs(__it98):
			var name = __it98[_u]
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
	var __it99 = HeroRoster.ORDER
	for _u in L.ipairs(__it99):
		var hid = __it99[_u]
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
	var __it100 = (Account.get("inventory") if L.t(Account.get("inventory")) else {})
	for _u_2 in L.ipairs(__it100):
		var it = __it100[_u_2]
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
	if (L.t(DevEditor.get("active")) and L.t(DevEditor.get("saveModalOpen"))):
		if (L.length(DevEditor.get("mapNameInput")) < 24):
			DevEditor["mapNameInput"] = (L.tostring(DevEditor.get("mapNameInput")) + L.tostring(t))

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
	if L.t(DevEditor.get("active")):
		if L.t(DevEditor.get("saveModalOpen")):
			if (key == "backspace"):
				DevEditor["mapNameInput"] = L.ssub(DevEditor.get("mapNameInput"), 1, (-2))
			elif (key == "return"):
				confirmSaveMapWithName()
			elif (key == "escape"):
				DevEditor["saveModalOpen"] = false
			return
		if (key == "escape"):
			exitLandscapeMapEditorToIntro()
		elif (key == "g"):
			DevEditor["snapToGrid"] = (not L.t(DevEditor.get("snapToGrid")))
			setDevMsg(("그리드 스냅: " + L.tostring(("ON" if L.t(DevEditor.get("snapToGrid")) else "OFF"))), 2.0)
		elif (key == "s"):
			openSaveMapModal()
		elif (key == "l"):
			loadDevMap()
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
		if L.t(DevMenu.get("activeSubView")):
			if (key == "escape"):
				DevMenu["activeSubView"] = null
			return
		if L.t(DevMenu.get("open")):
			if (key == "escape"):
				DevMenu["open"] = false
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
		elif (key == "f10"):
			DEV_MODE = (not L.t(DEV_MODE))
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

func getGameOverButtons(_x1 = null, _x2 = null, _x3 = null):
	var gx = (L.div(World.get("winW"), 2) - 300)
	var gy = (L.div(World.get("winH"), 2) - 190)
	var gw = 600
	var chest = {"x": (gx + 80), "y": (gy + 200), "w": (gw - 160), "h": 60}
	var back = {"x": (gx + 110), "y": (gy + 280), "w": (gw - 220), "h": 56}
	return [chest, back]

func getCardRect(index = null, _x1 = null, _x2 = null, _x3 = null):
	return [L.div((BattleW - CARD_W), 2), (CARD_TOP + ((index - 1) * (CARD_H + CARD_GAP))), CARD_W, CARD_H]

func addSummonFx(x = null, y = null, r = null, dur = null, _x1 = null, _x2 = null, _x3 = null):
	World["summonFx"] = (World.get("summonFx") if L.t(World.get("summonFx")) else {})
	if (L.length(World.get("summonFx")) < 12):
		L.tinsert(World.get("summonFx"), {"x": x, "y": y, "r": r, "t": 0, "dur": (dur if L.t(dur) else 1.4)})
	SFX.play("summon")

func riseSkeleton(sk = null, _x1 = null, _x2 = null, _x3 = null):
	sk["artKind"] = "skeleton"
	var __a101 = 0.75
	var __a102 = 0.75
	sk["riseT"] = __a101
	sk["riseDur"] = __a102
	SFX.play("summon")

func triggerAreaMagicAt(caster = null, team = null, targetX = null, targetY = null, _x1 = null, _x2 = null, _x3 = null):
	caster["skillTimer"] = caster.get("skillCd")
	caster["castTimer"] = 0.6
	caster["facing"] = (1 if (targetX >= caster.get("x")) else (-1))
	if (team == "blue"):
		vibrate(60)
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
	var __it103 = World.get("units")
	for _u in L.ipairs(__it103):
		var u = __it103[_u]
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
		var __it104 = World.get("units")
		for _u_3 in L.ipairs(__it104):
			var u_2 = __it104[_u_3]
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
	var __it105 = World.get("units")
	for _u in L.ipairs(__it105):
		var u = __it105[_u]
		if ((u.get("team") != team) and (u.get("hp") > 0)):
			var n = 0
			var __it106 = World.get("units")
			for _u_2 in L.ipairs(__it106):
				var v = __it106[_u_2]
				if ((v.get("team") == u.get("team")) and (v.get("hp") > 0)):
					var dx = (v.get("x") - u.get("x"))
					var dy = (v.get("y") - u.get("y"))
					if (((dx * dx) + (dy * dy)) <= r2):
						n = (n + 1)
			if (n > bestN):
				var __a107 = u
				var __a108 = n
				best = __a107
				bestN = __a108
	return [best, bestN]

func hitEnemiesIn(team = null, x = null, y = null, radius = null, dmg = null, slowDur = null, slowFactor = null, elem = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	var r2 = (radius * radius)
	var __it109 = World.get("units")
	for _u in L.ipairs(__it109):
		var u = __it109[_u]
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

func castDeckSkill(team = null, id = null, aimX = null, aimY = null, _x1 = null, _x2 = null, _x3 = null):
	var sd = ArmyUI.skillById(id)
	if ((not L.t(sd)) or (sd.get("cd") <= 0)):
		return false
	World["deckCd"] = (World.get("deckCd") if L.t(World.get("deckCd")) else {})
	if ((World.get("deckCd").get(L.k(id)) if L.t(World.get("deckCd").get(L.k(id))) else 0) > 0):
		return false
	if (id == "heal"):
		var n = 0
		var __it110 = World.get("units")
		for _u in L.ipairs(__it110):
			var u = __it110[_u]
			if (((u.get("team") == team) and (u.get("hp") > 0)) and (u.get("hp") < u.get("maxHp"))):
				var h = L.floor_((u.get("maxHp") * 0.22))
				u["hp"] = L.lmin(u.get("maxHp"), (u.get("hp") + h))
				spawnPopup(u.get("x"), (u.get("y") - 40), ("+" + L.tostring(h)), {1: 0.4, 2: 1, 3: 0.5})
				n = (n + 1)
		if (n == 0):
			return false
	elif (id == "warcry"):
		var n_2 = 0
		var __it111 = World.get("units")
		for _u_2 in L.ipairs(__it111):
			var u_2 = __it111[_u_2]
			if ((u_2.get("team") == team) and (u_2.get("hp") > 0)):
				u_2["frenzyTimer"] = L.lmax((u_2.get("frenzyTimer") if L.t(u_2.get("frenzyTimer")) else 0), 6.0)
				n_2 = (n_2 + 1)
		if (n_2 == 0):
			return false
		var __it112 = World.get("units")
		for _u_3 in L.ipairs(__it112):
			var u_3 = __it112[_u_3]
			if (((u_3.get("team") == team) and (u_3.get("hp") > 0)) and (L.random() < 0.3)):
				spawnPopup(u_3.get("x"), (u_3.get("y") - 44), "우와!", {1: 1, 2: 0.6, 3: 0.3})
	else:
		var tx = aimX
		var ty = aimY
		if (not L.t(tx)):
			var target = enemyCluster(team, 120)[0]
			if (not L.t(target)):
				return false
			var __a113 = target.get("x")
			var __a114 = target.get("y")
			tx = __a113
			ty = __a114
		if (id == "meteor"):
			hitEnemiesIn(team, tx, ty, 120, 110, null, null, "fire")
			spawnSpriteFx("explosion", tx, (ty - 10), 1.8, 0.7)
			spawnSpriteFx("explosion_small", (tx - 50), ty, 0.9, 0.5, 0.1)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 10)
			World["hitstop"] = 0.06
			SFX.play("boom", 0.1)
		elif (id == "freeze"):
			hitEnemiesIn(team, tx, ty, 140, 8, 2.2, 0.05, "ice")
			L.tinsert(World.get("areaEffects"), {"x": tx, "y": ty, "radius": 140, "color": {1: 0.59, 2: 0.87, 3: 0.95}, "timer": 0.9, "maxTimer": 0.9})
		elif (id == "trap"):
			hitEnemiesIn(team, tx, ty, 110, 55, 3.0, 0.4)
			L.tinsert(World.get("areaEffects"), {"x": tx, "y": ty, "radius": 110, "color": {1: 0.81, 2: 0.6, 3: 0.37}, "timer": 0.8, "maxTimer": 0.8})
			spawnSpriteFx("explosion_small", tx, ty, 1.0, 0.4)
		elif (id == "lightning"):
			var px = tx
			var py = (ty - 320)
			var stamp = L.random(1, 999999)
			for k in range(1, int(5) + 1):
				var best = null
				var bd = 999999
				var __it115 = World.get("units")
				for _u_4 in L.ipairs(__it115):
					var u_4 = __it115[_u_4]
					if (((u_4.get("team") != team) and (u_4.get("hp") > 0)) and (u_4.get("chainStamp") != stamp)):
						var dx = (u_4.get("x") - px)
						var dy = (u_4.get("y") - py)
						var d2 = ((dx * dx) + (dy * dy))
						if (d2 < bd):
							var __a116 = u_4
							var __a117 = d2
							best = __a116
							bd = __a117
				if (not L.t(best)):
					break
				best["chainStamp"] = stamp
				var d = L.lmax(5, (60 - (best.get("def") if L.t(best.get("def")) else 0)))
				best["hp"] = (best.get("hp") - d)
				onHit({"x": px, "y": py, "range": 200}, best, d, "unit")
				setElemFx(best, "shock")
				L.tinsert(World.get("attackLines"), {"x1": px, "y1": py, "x2": best.get("x"), "y2": (best.get("y") - 20), "color": {1: 1.0, 2: 0.94, 3: 0.61}, "timer": 0.32})
				var __a118 = best.get("x")
				var __a119 = (best.get("y") - 20)
				px = __a118
				py = __a119
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 6)
	World.get("deckCd")[L.k(id)] = sd.get("cd")
	if (team == "blue"):
		SFX.play("skill")
		vibrate(60)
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

func getDevMenuItemRect(idx = null, _x1 = null, _x2 = null, _x3 = null):
	var mw = 360
	var mh = 440
	var mx = L.div((PortraitW - mw), 2)
	var my = L.div((PortraitH - mh), 2)
	var bw = 312
	var bh = 42
	var gap = 8
	var bx = (mx + L.div((mw - bw), 2))
	var by = ((my + 68) + ((idx - 1) * (bh + gap)))
	return [bx, by, bw, bh, mx, my, mw, mh]

func handleDevSubViewClick(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(isInsideRect(x, y, 220, 620, 280, 44)):
		if (DevMenu.get("activeSubView") == "ai"):
			Account["aiLevel"] = (Account.get("aiLevel") + 1)
		elif (DevMenu.get("activeSubView") == "google"):
			Account["googleStoreLinked"] = (not L.t(Account.get("googleStoreLinked")))
		elif (DevMenu.get("activeSubView") == "apple"):
			Account["appleStoreLinked"] = (not L.t(Account.get("appleStoreLinked")))
		return
	if L.t(isInsideRect(x, y, 220, 678, 280, 44)):
		DevMenu["activeSubView"] = null
		return

func handleDevMenuClick(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(DevMenu.get("activeSubView")):
		handleDevSubViewClick(x, y)
		return
	var __m = getDevMenuItemRect(1)
	var _u = __m[0] if __m.size() > 0 else null
	var _u_2 = __m[1] if __m.size() > 1 else null
	var _u_3 = __m[2] if __m.size() > 2 else null
	var _u_4 = __m[3] if __m.size() > 3 else null
	var mx = __m[4] if __m.size() > 4 else null
	var my = __m[5] if __m.size() > 5 else null
	var mw = __m[6] if __m.size() > 6 else null
	var mh = __m[7] if __m.size() > 7 else null
	var __it120 = DevMenu.get("items")
	for i in L.ipairs(__it120):
		var item = __it120[i]
		var __m_2 = getDevMenuItemRect(i)
		var bx = __m_2[0] if __m_2.size() > 0 else null
		var by = __m_2[1] if __m_2.size() > 1 else null
		var bw = __m_2[2] if __m_2.size() > 2 else null
		var bh = __m_2[3] if __m_2.size() > 3 else null
		if L.t(isInsideRect(x, y, bx, by, bw, bh)):
			if (item.get("id") == "editor"):
				enterLandscapeMapEditor()
			else:
				DevMenu["activeSubView"] = item.get("id")
			return
	if L.t(isInsideRect(x, y, (mx + 90), ((my + mh) - 54), 180, 38)):
		DevMenu["open"] = false

func handleSaveMapModalClick(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var mw = 440
	var mh = 220
	var mx = L.div((World.get("winW") - mw), 2)
	var my = L.div((World.get("winH") - mh), 2)
	if L.t(isInsideRect(x, y, (mx + 44), (my + 148), 160, 44)):
		confirmSaveMapWithName()
		return
	if L.t(isInsideRect(x, y, (mx + 236), (my + 148), 160, 44)):
		DevEditor["saveModalOpen"] = false
		return

func handleLandscapeEditorClick(x = null, y = null, button = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(DevEditor.get("saveModalOpen")):
		if (button == 1):
			handleSaveMapModalClick(x, y)
		return
	var actionBtns = getDevActionButtonRects()
	if L.t(isInsideRect(x, y, actionBtns.get("save").get("x"), actionBtns.get("save").get("y"), actionBtns.get("save").get("w"), actionBtns.get("save").get("h"))):
		openSaveMapModal()
		return
	if L.t(isInsideRect(x, y, actionBtns.get("exit").get("x"), actionBtns.get("exit").get("y"), actionBtns.get("exit").get("w"), actionBtns.get("exit").get("h"))):
		exitLandscapeMapEditorToIntro()
		return
	if L.t(isInsideRect(x, y, actionBtns.get("remove").get("x"), actionBtns.get("remove").get("y"), actionBtns.get("remove").get("w"), actionBtns.get("remove").get("h"))):
		DevEditor["removeMode"] = (not L.t(DevEditor.get("removeMode")))
		setDevMsg(("제거 모드 ON — 슬롯/오브젝트를 클릭해 제거하세요." if L.t(DevEditor.get("removeMode")) else "제거 모드 OFF"), 2.4)
		return
	if L.t(isInsideRect(x, y, actionBtns.get("clear").get("x"), actionBtns.get("clear").get("y"), actionBtns.get("clear").get("w"), actionBtns.get("clear").get("h"))):
		removeAllEditorItems()
		return
	for i in range(1, int(L.length(DevEditor.get("tools"))) + 1):
		var __m = getDevToolButtonRect(i)
		var bx = __m[0] if __m.size() > 0 else null
		var by = __m[1] if __m.size() > 1 else null
		var bw = __m[2] if __m.size() > 2 else null
		var bh = __m[3] if __m.size() > 3 else null
		if L.t(isInsideRect(x, y, bx, by, bw, bh)):
			DevEditor["removeMode"] = false
			DevEditor["toolIndex"] = i
			setDevMsg(("선택 도구: " + L.tostring(DevEditor.get("tools").get(i).get("label"))), 2.0)
			return
	if (y > 76):
		var wx = (x + World.get("camX"))
		var wy = y
		if (button == 1):
			DevEditor["isPainting"] = true
			applyDevToolAt(wx, wy)
		elif (button == 2):
			DevEditor["isErasing"] = true
			eraseDevAt(wx, wy)

func openLobbyNav(nav = null, _x1 = null, _x2 = null, _x3 = null):
	if (nav == "army"):
		ArmyUI.openScreen("units", Account)
	elif (((nav == "shop") or (nav == "quest")) or (nav == "ranking")):
		MetaSys.open(nav, Account)
	elif (nav == "hero"):
		HeroInv.openScreen("hero", Account)

func handleTitleClick(x = null, y = null, button = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(DevMenu.get("open")):
		if (button == 1):
			handleDevMenuClick(x, y)
		return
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
	var hc = UI.get("introHeroCard")
	if L.t(isInsideRect(x, y, hc.get("x"), hc.get("y"), hc.get("w"), hc.get("h"))):
		LobbyUI.openProfile("player")
		return
	var sb = UI.get("settingsBtn")
	if L.t(isInsideRect(x, y, sb.get("x"), sb.get("y"), sb.get("w"), sb.get("h"))):
		LobbyUI.openProfile("settings")
		return
	var hb = UI.get("helpBtn")
	if L.t(isInsideRect(x, y, hb.get("x"), hb.get("y"), hb.get("w"), (hb.get("h") + 24))):
		SFX.play("click")
		Tut_restart()
		return
	var pg = UI.get("pillGold")
	var pm = UI.get("pillGem")
	if (L.t(isInsideRect(x, y, pg.get("x"), pg.get("y"), pg.get("w"), pg.get("h"))) or L.t(isInsideRect(x, y, pm.get("x"), pm.get("y"), pm.get("w"), pm.get("h")))):
		MetaSys.open("shop", Account)
		return
	var cb = UI.get("introChestBtn")
	if L.t(isInsideRect(x, y, (cb.get("x") - 8), cb.get("y"), (cb.get("w") + 16), (cb.get("h") + 26))):
		if ((Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0) > 0):
			UI["chestAnim"] = {"start": LOV.timer_getTime()}
			SFX.play("click")
		else:
			LobbyUI.toast((L.tostring((LobbyUI.CHEST_WINS - (Account.get("chestWins") if L.t(Account.get("chestWins")) else 0))) + "번 더 이기면 보물 상자를 받아요"))
		return
	var devB = UI.get("introDevBtn")
	if (L.t(DEV_MODE) and L.t(isInsideRect(x, y, devB.get("x"), devB.get("y"), devB.get("w"), devB.get("h")))):
		DevMenu["open"] = true
		DevMenu["activeSubView"] = null
		return
	var dep = UI.get("deployBtn")
	if L.t(isInsideRect(x, y, dep.get("x"), dep.get("y"), dep.get("w"), dep.get("h"))):
		startMatching()
		return
	var nav = LobbyUI.navClick(x, y)
	if L.t(nav):
		openLobbyNav(nav)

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
	if (not L.t(DevEditor.get("active"))):
		if (World.get("gamePhase") == "title"):
			if L.t(Tut_mousepressed(L.div(x, L.div(LG.getWidth(), PortraitW)), L.div(y, L.div(LG.getHeight(), PortraitH)), PortraitW)):
				return
		else:
			var __m = Screen_toVirtual(x, y)
			var tvx = __m[0] if __m.size() > 0 else null
			var tvy = __m[1] if __m.size() > 1 else null
			if L.t(Tut_mousepressed(tvx, tvy, BattleW)):
				return
	if ((World.get("gamePhase") == "title") and (not L.t(DevEditor.get("active")))):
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
		if L.t(MetaSys.reveal):
			if (button == 1):
				MetaSys.revealClick(Account)
			return
		if (((button == 1) and (L.t(MetaSys.isOpen()) or L.t(HeroInv.isOpen()))) and (L.div(y, sy) >= LobbyUI.NAV_HIT)):
			var nav = LobbyUI.navClick(L.div(x, sx), L.div(y, sy))
			var cur = (MetaSys.activeScreen if L.t(MetaSys.isOpen()) else "hero")
			if L.t(nav):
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
	var __m121 = Screen_toVirtual(x, y)
	x = (__m121[0] if __m121.size() > 0 else null)
	y = (__m121[1] if __m121.size() > 1 else null)
	if L.t(DevEditor.get("active")):
		handleLandscapeEditorClick(x, y, button)
		return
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
		if L.t(isInsideRect(x, y, pb.get("x"), pb.get("y"), pb.get("w"), pb.get("h"))):
			World["paused"] = true
			UI["emoteOpen"] = false
			return
		if L.t(isInsideRect(x, y, eb.get("x"), eb.get("y"), eb.get("w"), eb.get("h"))):
			UI["emoteOpen"] = (not L.t(UI.get("emoteOpen")))
			return
		if L.t(UI.get("emoteOpen")):
			for i in L.ipairs(EMOTES):
				var txt = EMOTES[i]
				var ex = ((eb.get("x") + eb.get("w")) - 104)
				var ey = (((eb.get("y") + eb.get("h")) + 8) + ((i - 1) * 50))
				if L.t(isInsideRect(x, y, ex, ey, 104, 46)):
					World["myEmote"] = {"text": txt, "t": 2.5}
					UI["emoteOpen"] = false
					if (L.random() < 0.6):
						World["oppEmote"] = {"text": EMOTE_REPLY.get(L.k(L.random(1, L.length(EMOTE_REPLY)))), "t": ((2.5 + 0.8) + (L.random() * 1.5))}
					SFX.play("click")
					return
			UI["emoteOpen"] = false
		if L.t(ClashMode.on):
			clashMousePressed(x, y)
			return
		if ((not L.t(blueState.get("heroReady"))) and (not L.t(blueState.get("kingUsed")))):
			var __m_3 = heroBtnPos()
			var hx = __m_3[0] if __m_3.size() > 0 else null
			var hy = __m_3[1] if __m_3.size() > 1 else null
			var hr = __m_3[2] if __m_3.size() > 2 else null
			var hdx = (x - hx)
			var hdy = (y - hy)
			if (((hdx * hdx) + (hdy * hdy)) <= ((hr + 6) * (hr + 6))):
				var left = L.lmax(0, (HERO_UNLOCK_SEC - (300 - World.get("gameTimer"))))
				showBanner(("영웅은 " + L.tostring(L.ceil_(left)) + "초 뒤에 출전할 수 있어요 (건물을 모두 지으면 바로)"), {1: 1, 2: 0.85, 3: 0.5}, 1.6)
				return
		if (L.t(blueState.get("heroReady")) and (not L.t(blueState.get("kingUsed")))):
			var __m_4 = heroBtnPos()
			var hx_2 = __m_4[0] if __m_4.size() > 0 else null
			var hy_2 = __m_4[1] if __m_4.size() > 1 else null
			var hr_2 = __m_4[2] if __m_4.size() > 2 else null
			var hdx_2 = (x - hx_2)
			var hdy_2 = (y - hy_2)
			if (((hdx_2 * hdx_2) + (hdy_2 * hdy_2)) <= ((hr_2 + 6) * (hr_2 + 6))):
				applyChoice("blue", {"id": "summon_king"})
				return
		var __it122 = (World.get("deck") if L.t(World.get("deck")) else {})
		for i_2 in L.ipairs(__it122):
			var sid = __it122[i_2]
			var __m_5 = deckSlotPos(i_2)
			var cx = __m_5[0] if __m_5.size() > 0 else null
			var cy = __m_5[1] if __m_5.size() > 1 else null
			var dx = (x - cx)
			var dy = (y - cy)
			if (((dx * dx) + (dy * dy)) <= ((DECK_R + 2) * (DECK_R + 2))):
				if (sid == "king"):
					if (not L.t(findKing("blue"))):
						showBanner("영웅이 전장에 없습니다 (2분 뒤 또는 건물을 모두 지으면 [영웅 출전])", {1: 0.97, 2: 0.8, 3: 0.55}, 1.5)
					elif (not L.t(useKingCharge("blue"))):
						showBanner(("[영웅의 돌격] 재사용 대기 중 (" + L.tostring(L.ceil_(blueState.get("kingChargeTimer"))) + "초)"), {1: 0.97, 2: 0.8, 3: 0.55}, 1.5)
				else:
					var sd = ArmyUI.skillById(sid)
					var rem = 0
					if (L.t(World.get("deckCd")) and L.t(World.get("deckCd").get(L.k(sid)))):
						rem = World.get("deckCd").get(L.k(sid))
					if (rem > 0):
						showBanner(("[" + L.tostring(sd.get("name")) + "] 재사용 대기 중 (" + L.tostring(L.ceil_(rem)) + "초)"), {1: 1, 2: 0.8, 3: 0.5}, 1.2)
					elif L.t(AIM_SKILLS.get(L.k(sid))):
						if (World.get("aimSkill") == sid):
							World["aimSkill"] = null
						else:
							World["aimSkill"] = sid
							hero["targetingMode"] = false
					elif (not L.t(castDeckSkill("blue", sid))):
						showBanner(("[" + L.tostring(sd.get("name")) + "] 사용할 대상이 없습니다"), {1: 0.93, 2: 0.69, 3: 0.45}, 1.2)
				World["skillTip"] = {"id": sid, "t": 2.6}
				return
	if L.t(UI.get("elementSkillModalOpen")):
		var cards = getElementDetailCards(blueState, (blueState.get("mageElement") if L.t(blueState.get("mageElement")) else "fire"))
		for i_3 in L.ipairs(cards):
			var card = cards[i_3]
			var __m_6 = getCardRect(i_3)
			var cx_2 = __m_6[0] if __m_6.size() > 0 else null
			var cy_2 = __m_6[1] if __m_6.size() > 1 else null
			var cw = __m_6[2] if __m_6.size() > 2 else null
			var ch = __m_6[3] if __m_6.size() > 3 else null
			if L.t(isInsideRect(x, y, cx_2, cy_2, cw, ch)):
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
		for i_4 in L.ipairs(elems):
			var el = elems[i_4]
			var __m_7 = getCardRect(i_4)
			var cx_3 = __m_7[0] if __m_7.size() > 0 else null
			var cy_3 = __m_7[1] if __m_7.size() > 1 else null
			var cw_2 = __m_7[2] if __m_7.size() > 2 else null
			var ch_2 = __m_7[3] if __m_7.size() > 3 else null
			if L.t(isInsideRect(x, y, cx_3, cy_3, cw_2, ch_2)):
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
		var __it123 = UI.get("currentChoices")
		for i_5 in L.ipairs(__it123):
			var choice = __it123[i_5]
			var __m_8 = getCardRect(i_5)
			var cx_4 = __m_8[0] if __m_8.size() > 0 else null
			var cy_4 = __m_8[1] if __m_8.size() > 1 else null
			var cw_3 = __m_8[2] if __m_8.size() > 2 else null
			var ch_3 = __m_8[3] if __m_8.size() > 3 else null
			if L.t(isInsideRect(x, y, cx_4, cy_4, cw_3, ch_3)):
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
		var __m_9 = getChoiceModalButtons(true)
		var closeBtn_3 = __m_9[0] if __m_9.size() > 0 else null
		var rerollBtn = __m_9[1] if __m_9.size() > 1 else null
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
		var __m_10 = World_toWorld(x, y)
		var wx = __m_10[0] if __m_10.size() > 0 else null
		var wy = __m_10[1] if __m_10.size() > 1 else null
		var worldX = L.lmax(30, L.lmin((World.get("mapW") - 30), wx))
		var worldY = L.lmax(30, L.lmin((World.get("mapH") - 30), wy))
		var sid_2 = World.get("aimSkill")
		World["aimSkill"] = null
		castDeckSkill("blue", sid_2, worldX, worldY)
		return
	if ((not L.t(ClashMode.on)) and L.t(isInsideRect(x, y, UI.get("drawBtn").get("x"), UI.get("drawBtn").get("y"), UI.get("drawBtn").get("w"), UI.get("drawBtn").get("h")))):
		if (L.t(World.get("spawnEnabled")) and (World.get("blueGold") >= UI.get("drawBtn").get("cost"))):
			var list = UI.get("pendingChoices")
			if ((not L.t(list)) or (L.length(list) == 0)):
				list = generateThreeChoices("blue", World.get("blueGold"))
				UI["pendingChoices"] = list
			if (L.length(list) > 0):
				UI["currentChoices"] = list
				UI["choiceModalOpen"] = true
			else:
				UI["pendingChoices"] = null
				showBanner("모든 건물 및 강화 항목을 최대치까지 완료했습니다!", {1: 0.75, 2: 0.95, 3: 1.0}, 2.4)
		return
	World["isDragging"] = true
	var __a124 = x
	var __a125 = y
	World["pressX"] = __a124
	World["pressY"] = __a125
	World["dragDist"] = 0

func love_mousereleased(x = null, y = null, button = null, _x1 = null, _x2 = null, _x3 = null):
	if (((L.t(ClashMode.on) and (button == 1)) and L.t(UI.get("dialPress"))) and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))):
		var __m = Screen_toVirtual(x, y)
		var vx = __m[0] if __m.size() > 0 else null
		var vy = __m[1] if __m.size() > 1 else null
		clashMouseReleased(vx, vy)
	if (((World.get("gamePhase") == "title") and L.t(ArmyUI.isOpen())) and (button == 1)):
		ArmyUI.mousereleased(L.div((x * PortraitW), LG.getWidth()), L.div((y * PortraitH), LG.getHeight()), Account)
		return
	if (button == 1):
		if (((L.t(World.get("isDragging")) and (not L.t(DevEditor.get("active")))) and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))) and (not L.t(anyModalOpen()))):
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
		DevEditor["isPainting"] = false
	elif (button == 2):
		DevEditor["isErasing"] = false

func love_wheelmoved(dx = null, dy = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") == "title") and L.t(ArmyUI.isOpen())):
		ArmyUI.wheel(dy)

func love_mousemoved(x = null, y = null, dx = null, dy = null, _x1 = null, _x2 = null, _x3 = null):
	var __m126 = Screen_toVirtual(x, y)
	x = (__m126[0] if __m126.size() > 0 else null)
	y = (__m126[1] if __m126.size() > 1 else null)
	var __a127 = L.div(dx, Screen.get("scale"))
	var __a128 = L.div(dy, Screen.get("scale"))
	dx = __a127
	dy = __a128
	if (L.t(ClashMode.on) and L.t(UI.get("dialPress"))):
		clashMouseMoved(x, y)
	if (L.t(DevEditor.get("active")) and (not L.t(DevEditor.get("saveModalOpen")))):
		if (y > 76):
			var wx = (x + World.get("camX"))
			var wy = y
			if L.t(DevEditor.get("isPainting")):
				applyDevToolAt(wx, wy, true)
			elif L.t(DevEditor.get("isErasing")):
				eraseDevAt(wx, wy)
		return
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

func clashUnitFor(team = null, b = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var map = {"warrior": st.get("warriorClass"), "archer": st.get("archerClass"), "mage": st.get("mageClass"), "griffin": st.get("griffinClass")}
	return (map.get(L.k(b.get("line"))) if L.t(map.get(L.k(b.get("line")))) else b.get("unit"))

func clashSetup(_x1 = null, _x2 = null, _x3 = null):
	World["gameTimer"] = ClashMode.MATCH_SEC
	var __a129 = 0
	var __a130 = 0
	World["blueGold"] = __a129
	World["redGold"] = __a130
	var __it131 = {1: "blue", 2: "red"}
	for _u in L.ipairs(__it131):
		var team = __it131[_u]
		var st = getTeamState(team)
		var slots = {}
		var spots = {1: (World.get("blueDefenseSpot") if (team == "blue") else World.get("redDefenseSpot")), 2: clashSpot2(team)}
		for _u_2 in L.ipairs(spots):
			var sp = spots[_u_2]
			L.tinsert(slots, {"x": sp.get("x"), "y": sp.get("y"), "building": "defense_tower", "hp": CLASH_TOWER_HP, "maxHp": CLASH_TOWER_HP, "spawnTimer": 0, "spawnInterval": 1.0, "isProducing": false, "nextType": "Knight", "crownTower": true})
		if (team == "blue"):
			World["blueSlots"] = slots
		else:
			World["redSlots"] = slots
		st["hasDefenseTower"] = true
	var bdeck = {}
	var used = {}
	for i in range(1, int(CardDeck.SIZE) + 1):
		var id = (Account.get("cardDeck").get(i) if L.t(Account.get("cardDeck")) else Account.get("cardDeck"))
		if (((L.type_(id) == "string") and (id != "")) and L.t(UnitCatalog.get_(id))):
			L.tinsert(bdeck, id)
			used[L.k(id)] = true
	var __it132 = CardDeck.DEFAULT
	for _u_3 in L.ipairs(__it132):
		var id_2 = __it132[_u_3]
		if (L.length(bdeck) >= CardDeck.SIZE):
			break
		if (not L.t(used.get(L.k(id_2)))):
			L.tinsert(bdeck, id_2)
			used[L.k(id_2)] = true
	ClashMode.start("blue", bdeck)
	Account["raceTurn"] = (L.mod((Account.get("raceTurn") if L.t(Account.get("raceTurn")) else 0), 2) + 1)
	World["redFaction"] = ("goblin" if (Account.get("raceTurn") == 1) else "skeleton")
	if (L.t(World.get("mapInfo")) and L.t(World.get("mapInfo").get("enemyRace"))):
		World["redFaction"] = World.get("mapInfo").get("enemyRace")
	var pool = UnitCatalog.ofRace(World.get("redFaction"))
	for i_2 in L.irange(L.length(pool), 2, (-1)):
		var j = L.random(1, i_2)
		var __a133 = pool.get(L.k(j))
		var __a134 = pool.get(L.k(i_2))
		pool[L.k(i_2)] = __a133
		pool[L.k(j)] = __a134
	var rdeck = {}
	for i_3 in range(1, int(L.lmin(8, L.length(pool))) + 1):
		rdeck[i_3] = pool.get(i_3)
	ClashMode.start("red", rdeck)
	UI["clashSel"] = null

func clashDeploy(team = null, handIdx = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var t = ClashMode.state(team)
	var id = (t.get("hand").get(L.k(handIdx)) if L.t(t) else t)
	if ((not L.t(id)) or (id == "")):
		return false
	var cost = clashCost(id)
	if ((not L.t(ClashMode.canPlay(team, handIdx, cost))) or (not L.t(clashCanPlace(team, x, y)))):
		return false
	ClashMode.play(team, handIdx, cost)
	var b = ClashMode.BUILDING_CARDS.get(L.k(id))
	if L.t(b):
		var sl = newSlot(x, y)
		buildOnSlot(sl, b.get("building"))
		sl["clash"] = {"t": 0, "n": 0, "unit": clashUnitFor(team, b)}
		L.tinsert((World.get("blueSlots") if (team == "blue") else World.get("redSlots")), sl)
		spawnSpriteFx("heal", x, (y - 10), 1.0, 0.6)
	else:
		var n = (ClashMode.COUNT.get(L.k(id)) if L.t(ClashMode.COUNT.get(L.k(id))) else 1)
		for k in range(1, int(n) + 1):
			spawnUnit(team, id, (x + (((k - 1) * 10) * fwdY(team))), (y + ((k - L.div((n + 1), 2)) * 26)), null, false)
		spawnSpriteFx("heal", x, (y - 10), 0.8, 0.5)
	if (team == "blue"):
		SFX.play("spawn")
	return true

func clashBuildings(team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	for i in L.irange(L.length(slots), 1, (-1)):
		var sl = slots.get(L.k(i))
		if L.t(sl.get("clash")):
			if ((not L.t(sl.get("building"))) or (sl.get("hp") <= 0)):
				L.tremove(slots, i)
			else:
				var c = sl.get("clash")
				c["t"] = (c.get("t") + dt)
				while ((c.get("n") < ClashMode.BUILDING_UNITS) and (c.get("t") >= ClashMode.spawnTime((c.get("n") + 1)))):
					c["n"] = (c.get("n") + 1)
					spawnUnit(team, c.get("unit"), (sl.get("x") + (fwdY(team) * 46)), (sl.get("y") + L.random((-10), 10)), sl)
				if (c.get("t") >= ClashMode.BUILDING_LIFE):
					spawnSpriteFx("explosion", sl.get("x"), (sl.get("y") - 10), 0.8, 0.5)
					L.tremove(slots, i)

func clashAi(team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var t = ClashMode.state(team)
	if (not L.t(t)):
		return
	var half = L.div(World.get("mapW"), 2)
	var threat = null
	var __it135 = World.get("units")
	for _u in L.ipairs(__it135):
		var u = __it135[_u]
		if (((u.get("team") != team) and (u.get("hp") > 0)) and (((team == "red") and (u.get("x") > half)) or ((team == "blue") and (u.get("x") < half)))):
			if (((not L.t(threat)) or ((team == "red") and (u.get("x") > threat.get("x")))) or ((team == "blue") and (u.get("x") < threat.get("x")))):
				threat = u
	var i = ClashMode.aiPick(team, dt, clashCost, (threat != null))
	if (not L.t(i)):
		return
	var slots = (World.get("blueSlots") if (team == "blue") else World.get("redSlots"))
	for _u_2 in range(1, int(8) + 1):
		var x = null
		var y = null
		if L.t(threat):
			x = ((threat.get("x") + (fwdY(team) * (-70))) + L.random((-20), 20))
			y = (threat.get("y") + L.random((-30), 30))
		else:
			var sp = (slots.get(L.k(L.random(1, L.lmax(1, L.length(slots))))) if L.t(slots.get(L.k(L.random(1, L.lmax(1, L.length(slots)))))) else (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos")))
			x = (sp.get("x") + (fwdY(team) * L.random(20, 70)))
			y = (sp.get("y") + L.random((-40), 40))
		if (team == "blue"):
			x = L.lmin(x, (half - 60))
		else:
			x = L.lmax(x, (half + 60))
		if L.t(clashDeploy(team, i, x, y)):
			return

func clashUpdate(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if ((World.get("gamePhase") != "prep") and (World.get("gamePhase") != "battle")):
		return
	ClashMode.tick(dt, World.get("gameTimer"))
	clashDialUpdate(dt)
	clashBuildings("blue", dt)
	clashBuildings("red", dt)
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
	var blueCrowns = (2 - alive.call(World.get("redSlots")))
	var redCrowns = (2 - alive.call(World.get("blueSlots")))
	if (blueCrowns != redCrowns):
		beginMatchEnd(("BLUE" if (blueCrowns > redCrowns) else "RED"))
		return
	var bR = L.div(World.get("blueBaseHp"), L.lmax(1, World.get("baseHpMax").get("blue")))
	var rR = L.div(World.get("redBaseHp"), L.lmax(1, World.get("baseHpMax").get("red")))
	beginMatchEnd(("BLUE" if (bR >= rR) else "RED"))

func dialGeom(_x1 = null, _x2 = null, _x3 = null):
	return {"px": DIAL_G.get("px"), "py": DIAL_G.get("py"), "r": DIAL_G.get("r")}

func dialCardW(_x1 = null, _x2 = null, _x3 = null):
	return [(CardFace.W * DIAL_CS), (CardFace.H * DIAL_CS)]

func dialCardData(id = null, i = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var bu = ArmyUI.UNIT_BY_ID.get(L.k(id))
	var isB = ((bu.get("kind") == "building") if L.t(bu) else bu)
	var spec = (HeroRoster.HEROES.get("human").get("units").get(L.k(id)) if L.t(HeroRoster.HEROES.get("human").get("units").get(L.k(id))) else {})
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	var cost = clashCost(id)
	var cat = UnitCatalog.get_(id)
	var desc = (bu.get("desc") if L.t(bu) else "")
	var hp = (spec.get("hp") if L.t(spec.get("hp")) else 0)
	var atk = (spec.get("atk") if L.t(spec.get("atk")) else 0)
	return {"name": ArmyUI.unitName(id), "level": (p.get("level") if L.t(p) else 1), "grade": CardGrade.of(Account, id), "cost": cost, "typeLine": ("건물 · 5초 동안 병사 3명" if L.t(isB) else ((("유닛 · " + L.tostring(cat.get("kind"))) if L.t(cat) else UNIT_TYPE_LINE.get(L.k(id))) if L.t((("유닛 · " + L.tostring(cat.get("kind"))) if L.t(cat) else UNIT_TYPE_LINE.get(L.k(id)))) else "유닛")), "desc": desc, "flavor": (cat.get("flavor") if L.t(cat) else cat), "race": (cat.get("race") if L.t(cat) else "human"), "atk": L.floor_(atk), "hp": L.floor_(hp), "dim": (t.get("mana") < cost), "cd": ClashMode.cdFrac("blue", i)}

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
	var __lf136 = func(x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
		dialCardArt(id, c.get("grade"), x, y, w, h)
	CardFace.draw_(c, __lf136)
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
	if ((not L.t(UI.get("dial"))) or (UI.get("dial").get("n") != L.length(t.get("hand")))):
		UI["dial"] = DeckDial.new(L.length(t.get("hand")))
	var top = (H - World.get("VIEW_BOTTOM"))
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
			var ok = ((t.get("mana") >= clashCost(id_2)) if L.t(clashCanPlace("blue", wx, wy)) else clashCanPlace("blue", wx, wy))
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
		var id = t.get("hand").get(L.k(i))
		if ((not L.t(id)) or (id == "")):
			return
		var __m_2 = World_toWorld(x, y)
		var wx = __m_2[0] if __m_2.size() > 0 else null
		var wy = __m_2[1] if __m_2.size() > 1 else null
		if (ClashMode.cdFrac("blue", i) > 0):
			showBanner("이 카드는 잠시 뒤에 다시 낼 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.0)
		elif (t.get("mana") < clashCost(id)):
			showBanner(("마나가 부족해요 (" + L.tostring(clashCost(id)) + " 필요)"), {1: 1, 2: 0.6, 3: 1}, 1.0)
		elif (not L.t(clashCanPlace("blue", wx, wy))):
			showBanner("우리 진영(강 아래)의 빈 땅에만 놓을 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.2)
		elif L.t(clashDeploy("blue", i, wx, wy)):
			vibrate(30)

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
			vibrate(15)
		else:
			pr["mode"] = "spin"
	if (pr.get("mode") == "spin"):
		DeckDial.move_(UI.get("dial"), x, (now - pr.get("lastT")))
	elif ((pr.get("mode") == "pull") and L.t(UI.get("dialDrag"))):
		var __a137 = x
		var __a138 = y
		UI.get("dialDrag")["x"] = __a137
		UI.get("dialDrag")["y"] = __a138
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
			if (ClashMode.cdFrac("blue", i) > 0):
				showBanner("이 카드는 잠시 뒤에 다시 낼 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.0)
			elif (t.get("mana") < clashCost(id)):
				showBanner(("마나가 부족해요 (" + L.tostring(clashCost(id)) + " 필요)"), {1: 1, 2: 0.6, 3: 1}, 1.0)
			elif (not L.t(clashCanPlace("blue", wx, wy))):
				showBanner("우리 진영(강 아래)의 빈 땅에만 놓을 수 있어요", {1: 1, 2: 0.75, 3: 0.5}, 1.2)
			elif L.t(clashDeploy("blue", i, wx, wy)):
				vibrate(30)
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
		vibrate(10)
		SFX.play("click", null, 0.35)

func useKingCharge(team = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var king = findKing(team)
	if ((not L.t(king)) or (st.get("kingChargeTimer") > 0)):
		return false
	st["kingChargeTimer"] = 18
	var n = 0
	var __it139 = World.get("units")
	for _u in L.ipairs(__it139):
		var a = __it139[_u]
		if (((a.get("team") == team) and (a.get("hp") > 0)) and (distBetween(a.get("x"), a.get("y"), king.get("x"), king.get("y")) <= 220)):
			a["frenzyTimer"] = L.lmax((a.get("frenzyTimer") if L.t(a.get("frenzyTimer")) else 0), 6.0)
			n = (n + 1)
	L.tinsert(World.get("areaEffects"), {"x": king.get("x"), "y": king.get("y"), "radius": 220, "color": {1: 0.98, 2: 0.8, 3: 0.31}, "timer": 0.6, "maxTimer": 0.6})
	spawnSpriteFx("heal", king.get("x"), (king.get("y") - 20), 0.9, 0.8)
	spawnPopup(king.get("x"), (king.get("y") - 50), ("영웅의 돌격! (" + L.tostring(n) + "명 광폭화)"), {1: 1, 2: 0.85, 3: 0.3})
	if (team == "blue"):
		SFX.play("skill")
		vibrate(80)
	return true

func autoKingCharge(team = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	if (st.get("kingChargeTimer") > 0):
		return
	var king = findKing(team)
	if (not L.t(king)):
		return
	var __it140 = World.get("units")
	for _u in L.ipairs(__it140):
		var o = __it140[_u]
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
	var __it141 = World.get("units")
	for _u in L.ipairs(__it141):
		var c = __it141[_u]
		if ((c.get("hp") > 0) and (distBetween(king.get("x"), king.get("y"), c.get("x"), c.get("y")) <= HERO_CAST_RANGE)):
			if ((c.get("team") != team) or ((sType == "bless") and (c.get("hp") < (c.get("maxHp") * 0.8)))):
				L.tinsert(cands, c)
	for _u_2 in L.ipairs(cands):
		var c_2 = cands[_u_2]
		var score = 0
		var __it142 = World.get("units")
		for _u_3 in L.ipairs(__it142):
			var o = __it142[_u_3]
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
			var __a143 = c_2.get("x")
			var __a144 = c_2.get("y")
			bestX = __a143
			bestY = __a144
	if ((not L.t(bestX)) or (bestScore < HERO_CAST_MIN_SCORE)):
		return
	if ((team == "red") and (L.random(1, 100) > L.lmin(90, (35 + (getEnemyTier() * 7))))):
		var alt = cands.get(L.k(L.random(1, L.length(cands))))
		if (alt.get("team") != team):
			var __a145 = alt.get("x")
			var __a146 = alt.get("y")
			bestX = __a145
			bestY = __a146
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
				var __lf147 = func(cards = null, _x1 = null, _x2 = null, _x3 = null):
					return cards.get(1)
				if L.t(tryBuyChoice("blue", picked, __lf147)):
					UI["pendingChoices"] = null
				elif (World.get("blueGold") >= getChoiceCost(picked.get("id"), "blue")):
					UI["pendingChoices"] = null

func assignLane(u = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(u.get("isAir")):
		u["lane"] = 0
		u["laneY"] = u.get("y")
		return
	var cnt = {1: 0, 2: 0, 3: 0}
	var __it148 = World.get("units")
	for _u in L.ipairs(__it148):
		var a = __it148[_u]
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

func laneMove(u = null, enemyBase = null, gather = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var fw = (1 if (u.get("team") == "blue") else (-1))
	if (L.t(u.get("isAir")) or (u.get("lane") <= 0)):
		moveTowards(u, enemyBase.get("x"), enemyBase.get("y"), dt)
		return
	var mb = (World.get("blueBasePos") if (u.get("team") == "blue") else World.get("redBasePos"))
	var rallyX = (mb.get("x") + (fw * AI_RALLY_DX))
	if ((u.get("rallyT") < 5) and ((fw * (rallyX - u.get("x"))) > (-20))):
		if (gather.get(L.k(u.get("team"))).get(L.k(u.get("lane"))) < 3):
			u["rallyT"] = (u.get("rallyT") + dt)
			if ((abs((u.get("x") - rallyX)) > 30) or (abs((u.get("y") - u.get("laneY"))) > 30)):
				moveTowards(u, rallyX, u.get("laneY"), dt)
			return
	u["rallyT"] = 99
	var distB = abs((enemyBase.get("x") - u.get("x")))
	if (distB < 320):
		moveTowards(u, enemyBase.get("x"), enemyBase.get("y"), dt)
	else:
		moveTowards(u, (u.get("x") + (fw * 160)), u.get("laneY"), dt)

func petVisStart(_x1 = null, _x2 = null, _x3 = null):
	World["petVis"] = null
	World["petPillar"] = null
	if (not L.t(MetaSys.petsUnlocked(Account))):
		return
	var __m = MetaSys.getActivePetInfo(Account)
	var pd = __m[0] if __m.size() > 0 else null
	var prog = __m[1] if __m.size() > 1 else null
	if ((not L.t(pd)) or (not L.t(prog))):
		return
	var bp = World.get("blueBasePos")
	var lv = (prog.get("level") if L.t(prog.get("level")) else 1)
	World["petVis"] = {"id": pd.get("id"), "name": pd.get("name"), "color": pd.get("color"), "unit": pd.get("unit"), "lv": lv, "x": (bp.get("x") + 60), "y": (bp.get("y") + 60), "enterT": 1.3, "fxT": 2.0, "facing": 1, "movedT": 0, "l10": (lv >= MetaSys.PET_MAX), "l10Alive": false, "bob": (L.random() * 6)}
	if (not L.t(World.get("petVis").get("l10"))):
		spawnSpriteFx("heal", (bp.get("x") + 60), (bp.get("y") + 60), 1.3, 1.0, 0.3)
		spawnPopup((bp.get("x") + 60), (bp.get("y") + 10), (L.tostring(pd.get("name")) + " 등장!"), pd.get("color"))
		SFX.play("pet", 0.6)

func petVisTarget(pv = null, _x1 = null, _x2 = null, _x3 = null):
	var bp = World.get("blueBasePos")
	var frontMost = func(test = null, _x1 = null, _x2 = null, _x3 = null):
		var best = null
		var bx = (-1000000000.0)
		var __it149 = World.get("units")
		for _u in L.ipairs(__it149):
			var u = __it149[_u]
			if ((((u.get("team") == "blue") and (u.get("hp") > 0)) and L.t(test.call(u))) and (u.get("x") > bx)):
				var __a150 = u
				var __a151 = u.get("x")
				best = __a150
				bx = __a151
		return best
	if (pv.get("id") == "mole"):
		var __it152 = World.get("workers")
		for _u in L.ipairs(__it152):
			var w = __it152[_u]
			if ((w.get("team") == "blue") and (w.get("hp") > 0)):
				return [(w.get("x") - 22), (w.get("y") + 10), w]
	elif (pv.get("id") == "boar"):
		var __lf153 = func(q = null, _x1 = null, _x2 = null, _x3 = null):
			return (((q.get("range") < 90) and (not L.t(q.get("isAir")))) and (q.get("trait") != "king"))
		var u = frontMost.call(__lf153)
		if L.t(u):
			return [(u.get("x") - 34), (u.get("y") + 12), u]
	elif (pv.get("id") == "owl"):
		var __lf154 = func(q = null, _x1 = null, _x2 = null, _x3 = null):
			return ((BT.call(q.get("type")) == "Archer") or (q.get("type") == "Special1"))
		var u_2 = frontMost.call(__lf154)
		if L.t(u_2):
			return [u_2.get("x"), (u_2.get("y") - 6), u_2]
	elif (pv.get("id") == "fox"):
		var __lf155 = func(q = null, _x1 = null, _x2 = null, _x3 = null):
			return (BT.call(q.get("type")) == "Mage")
		var u_3 = frontMost.call(__lf155)
		if L.t(u_3):
			return [(u_3.get("x") - 26), (u_3.get("y") + 14), u_3]
	elif (pv.get("id") == "turtle"):
		return [(bp.get("x") + 95), (bp.get("y") + 55), null]
	elif (pv.get("id") == "puppy"):
		var __lf156 = func(q = null, _x1 = null, _x2 = null, _x3 = null):
			return (q.get("trait") == "king")
		var k = frontMost.call(__lf156)
		if L.t(k):
			return [(k.get("x") - 30), (k.get("y") + 16), k]
		var __lf157 = func(q = null, _x1 = null, _x2 = null, _x3 = null):
			return (not L.t(q.get("isAir")))
		var u_4 = frontMost.call(__lf157)
		if L.t(u_4):
			return [(u_4.get("x") - 36), (u_4.get("y") + 14), u_4]
	return [(bp.get("x") + 70), (bp.get("y") + 75), null]

func updatePetVis(dt = null, _x1 = null, _x2 = null, _x3 = null):
	var pv = World.get("petVis")
	if (not L.t(pv)):
		return
	if L.t(World.get("petPillar")):
		World.get("petPillar")["t"] = (World.get("petPillar").get("t") + dt)
		if (World.get("petPillar").get("t") > 1.4):
			World["petPillar"] = null
	if L.t(pv.get("l10")):
		pv["l10Alive"] = false
		var __it158 = World.get("units")
		for _u in L.ipairs(__it158):
			var u = __it158[_u]
			if (((u.get("team") == "blue") and (u.get("type") == pv.get("unit"))) and (u.get("hp") > 0)):
				pv["l10Alive"] = true
				u["petLv"] = pv.get("lv")
				break
		return
	if (pv.get("enterT") > 0):
		pv["enterT"] = L.lmax(0, (pv.get("enterT") - dt))
	var __m = petVisTarget(pv)
	var tx = __m[0] if __m.size() > 0 else null
	var ty = __m[1] if __m.size() > 1 else null
	var buddy = __m[2] if __m.size() > 2 else null
	var dx = (tx - pv.get("x"))
	var dy = (ty - pv.get("y"))
	var d = sqrt(((dx * dx) + (dy * dy)))
	if (d > 6):
		var sp = (L.lmin((d * 3), 150) * dt)
		pv["x"] = (pv.get("x") + (L.div(dx, d) * sp))
		pv["y"] = (pv.get("y") + (L.div(dy, d) * sp))
		if (abs(dx) > 2):
			pv["facing"] = (1 if (dx > 0) else (-1))
		pv["movedT"] = 0.15
	else:
		pv["movedT"] = L.lmax(0, (pv.get("movedT") - dt))
	if ((pv.get("id") == "puppy") and ((pv.get("movedT") if L.t(pv.get("movedT")) else 0) > 0)):
		pv["dustT"] = ((pv.get("dustT") if L.t(pv.get("dustT")) else 0) - dt)
		if (pv.get("dustT") <= 0):
			pv["dustT"] = 0.22
			spawnSpriteFx("dust", (pv.get("x") - (pv.get("facing") * 26)), (pv.get("y") + 12), 0.32, 0.4)
	pv["fxT"] = (pv.get("fxT") - dt)
	if (pv.get("fxT") <= 0):
		pv["fxT"] = (3.2 + (L.random() * 1.2))
		var fx = pv.get("x")
		var fyy = pv.get("y")
		if L.t(buddy):
			var __a159 = buddy.get("x")
			var __a160 = buddy.get("y")
			fx = __a159
			fyy = __a160
		spawnSpriteFx((PET_ROLE_FX.get(L.k(pv.get("id"))) if L.t(PET_ROLE_FX.get(L.k(pv.get("id")))) else "heal"), fx, (fyy + 6), 0.55, 0.7)
		if (pv.get("id") == "mole"):
			spawnPopup(pv.get("x"), (pv.get("y") - 30), "+G", {1: 1, 2: 0.85, 3: 0.3})
		elif (pv.get("id") == "turtle"):
			spawnSpriteFx("heal", World.get("blueBasePos").get("x"), (World.get("blueBasePos").get("y") - 20), 0.9, 0.8)

func exIv(t = null, default = null, _x1 = null, _x2 = null, _x3 = null):
	var e = HeroRoster.EX_BY_ID.get(L.k(t))
	if (L.t(e) and L.t(e.get("iv"))):
		return e.get("iv")
	return default

func updateBuildings(slots = null, team = null, dt = null, _x1 = null, _x2 = null, _x3 = null):
	var st = getTeamState(team)
	var fy = fwdY(team)
	if (((not L.t(ClashMode.on)) and (not L.t(st.get("heroReady")))) and (not L.t(st.get("kingUsed")))):
		var mx = getMaxBuildings(team)
		var allBuilt = ((mx > 0) and (countBuildings(team) >= mx))
		var timeUp = ((300 - World.get("gameTimer")) >= HERO_UNLOCK_SEC)
		if (L.t(allBuilt) or L.t(timeUp)):
			st["heroReady"] = true
			if (team == "blue"):
				showBanner(("2분이 지났어요! [영웅 출전] 버튼으로 영웅을 불러내세요!" if L.t(timeUp) else "모든 건물 완성! [영웅 출전] 버튼으로 영웅을 불러내세요!"), {1: 1, 2: 0.85, 3: 0.3}, 3.0)
				SFX.play("coin")
				vibrate(120)
	if (((((not L.t(ClashMode.on)) and L.t(st.get("heroReady"))) and (not L.t(st.get("kingUsed")))) and ((((team == "red") and (not L.t(World.get("tutorialMatch")))) and (not L.t(newbieMatch()))) or ((team == "blue") and L.t(UI.get("autoBattle"))))) and L.t(World.get("spawnEnabled"))):
		st["heroAutoT"] = (st.get("heroAutoT") + dt)
		if (st.get("heroAutoT") > 1.5):
			applyChoice(team, {"id": "summon_king"})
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
					var __it161 = World.get("units")
					for _u_2 in L.ipairs(__it161):
						var u = __it161[_u_2]
						if ((u.get("team") != team) and (u.get("hp") > 0)):
							var d = distBetween(slot.get("x"), slot.get("y"), u.get("x"), u.get("y"))
							if (d <= bestDist):
								bestDist = d
								bestEnemy = u
					var __it162 = World.get("workers")
					for _u_3 in L.ipairs(__it162):
						var w = __it162[_u_3]
						if ((w.get("team") != team) and L.t(isWorkerAttackable(w))):
							var d_2 = distBetween(slot.get("x"), slot.get("y"), w.get("x"), w.get("y"))
							if (d_2 <= bestDist):
								bestDist = d_2
								bestEnemy = w
					if L.t(bestEnemy):
						slot["spawnTimer"] = 0
						var towerDmg = (34 + (L.lmin(30, (getEnemyTier() * 2)) if (team == "red") else 0))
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
		var __it163 = World.get("units")
		for _u_5 in L.ipairs(__it163):
			var u_2 = __it163[_u_5]
			if ((u_2.get("team") != team) and (u_2.get("hp") > 0)):
				var d_3 = distBetween(basePos.get("x"), basePos.get("y"), u_2.get("x"), u_2.get("y"))
				if (d_3 <= bestDist_2):
					bestDist_2 = d_3
					bestEnemy_2 = u_2
		var __it164 = World.get("workers")
		for _u_6 in L.ipairs(__it164):
			var w_2 = __it164[_u_6]
			if ((w_2.get("team") != team) and L.t(isWorkerAttackable(w_2))):
				var d_4 = distBetween(basePos.get("x"), basePos.get("y"), w_2.get("x"), w_2.get("y"))
				if (d_4 <= bestDist_2):
					bestDist_2 = d_4
					bestEnemy_2 = w_2
		if L.t(bestEnemy_2):
			st["castleTimer"] = 0
			var cDmg = (38 + (L.lmin(30, (getEnemyTier() * 2)) if (team == "red") else 0))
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
	if (((team == "blue") and L.t(World.get("spawnEnabled"))) and L.t(MetaSys.petsUnlocked(Account))):
		var __m_3 = MetaSys.getActivePetInfo(Account)
		var pdef = __m_3[0] if __m_3.size() > 0 else null
		var pprog = __m_3[1] if __m_3.size() > 1 else null
		if ((L.t(pdef) and L.t(pprog)) and ((pprog.get("level") if L.t(pprog.get("level")) else 1) >= MetaSys.PET_MAX)):
			var alive = false
			var __it165 = World.get("units")
			for _u_8 in L.ipairs(__it165):
				var u_3 = __it165[_u_8]
				if (((u_3.get("team") == team) and (u_3.get("type") == pdef.get("unit"))) and (u_3.get("hp") > 0)):
					alive = true
					break
			if (not L.t(alive)):
				st["petTimer"] = (st.get("petTimer") - dt)
				if (st.get("petTimer") <= 0):
					st["petTimer"] = 20
					var bp = World.get("blueBasePos")
					spawnUnit(team, pdef.get("unit"), (bp.get("x") + (fy * 100)), (bp.get("y") + 70), null)
					World.get("units").get(L.length(World.get("units")))["petLv"] = (pprog.get("level") if L.t(pprog.get("level")) else MetaSys.PET_MAX)
					if (pdef.get("id") == "puppy"):
						World.get("units").get(L.length(World.get("units")))["atk"] = HeroInv.heroStatBlock(Account).get("atk")
					var psm = MetaSys.petStarMult(pprog)
					if (psm > 1):
						var pu = World.get("units").get(L.length(World.get("units")))
						pu["maxHp"] = L.floor_(((pu.get("maxHp") * psm) + 0.5))
						pu["hp"] = pu.get("maxHp")
						pu["atk"] = L.floor_(((pu.get("atk") * psm) + 0.5))
					World["petPillar"] = {"x": (bp.get("x") + (fy * 100)), "y": (bp.get("y") + 70), "t": 0, "color": pdef.get("color")}
					spawnPopup((bp.get("x") + (fy * 100)), (bp.get("y") + 20), (L.tostring(pdef.get("name")) + " 출격!"), pdef.get("color"))
					spawnSpriteFx("heal", (bp.get("x") + (fy * 100)), (bp.get("y") + 40), 1.4, 1.0)
					spawnSpriteFx("heal", (bp.get("x") + (fy * 100)), (bp.get("y") - 10), 1.0, 0.9, 0.12)
					SFX.play("pet")
	if (L.t(World.get("spawnEnabled")) and L.t(st.get("hasBarracks"))):
		var basePos_2 = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
		var spList = {1: {"flag": st.get("special1Unlocked"), "tKey": "special1Timer", "uType": "Special1", "cap": st.get("special1Cap"), "iv": 4.2}, 2: {"flag": st.get("special2Unlocked"), "tKey": "special2Timer", "uType": "Special2", "cap": st.get("special2Cap"), "iv": 4.8}}
		for _u_9 in L.ipairs(spList):
			var sp = spList[_u_9]
			if L.t(sp.get("flag")):
				var alive_2 = 0
				var __it166 = World.get("units")
				for _u_10 in L.ipairs(__it166):
					var u_4 = __it166[_u_10]
					if (((u_4.get("team") == team) and (u_4.get("type") == sp.get("uType"))) and (u_4.get("hp") > 0)):
						alive_2 = (alive_2 + 1)
				if (alive_2 < sp.get("cap")):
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
		if (L.t(sl.get("building")) and (sl.get("hp") <= 0)):
			spawnPopup(sl.get("x"), (sl.get("y") - 30), "건물 파괴! (재건설 가능)", ({1: 0.98, 2: 0.35, 3: 0.3} if (team == "blue") else {1: 0.56, 2: 0.87, 3: 0.95}))
			SFX.play("boom")
			spawnSpriteFx("explosion", sl.get("x"), (sl.get("y") - 10), 1.5, 0.8)
			spawnSpriteFx("explosion", (sl.get("x") - 24), (sl.get("y") + 6), 0.9, 0.7, 0.12)
			spawnSpriteFx("explosion", (sl.get("x") + 22), (sl.get("y") - 20), 0.9, 0.7, 0.22)
			World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 10)
			World["hitstop"] = 0.08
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
	if (L.t(ClashMode.on) and (st.get("scene") == "battle")):
		while (L.t(Tut.get("STEPS").get(L.k(i))) and (Tut.get("STEPS").get(L.k(i)).get("scene") == "battle")):
			i = (i + 1)
		Account["tutStep"] = i
		st = Tut.get("STEPS").get(L.k(i))
		if (not L.t(st)):
			Account["tutDone"] = true
			return [null, null]
	if ((st.get("scene") == "battle") and (not L.t(inBattle))):
		return [null, null]
	if ((st.get("scene") == "lobby") and (((((((World.get("gamePhase") != "title") or L.t(UI.get("matching"))) or L.t(StudioSplash.active())) or L.t(LobbyUI.splashActive())) or L.t(MetaSys.isOpen())) or L.t(HeroInv.isOpen())) or L.t(ArmyUI.isOpen()))):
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
		var __it180 = {1: "t_atk", 2: "t_hp", 3: "t_crit", 4: "t_gold"}
		for _u in L.ipairs(__it180):
			var k = __it180[_u]
			for _u_2 in range(1, int(3) + 1):
				L.tinsert(Account.get("inventory"), HeroInv.createItem(k, "common", 1))
		for _u_3 in range(1, int(3) + 1):
			L.tinsert(Account.get("inventory"), HeroInv.createItem("t_tower", "rare", 4))
		for _u_4 in range(1, int(3) + 1):
			L.tinsert(Account.get("inventory"), HeroInv.createItem("t_all", "unique", 5))

func love_update(rawDt = null, _x1 = null, _x2 = null, _x3 = null):
	rawDt = L.lmin(rawDt, 0.1)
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
	if L.t(DevEditor.get("active")):
		if (DevEditor.get("msgTimer") > 0):
			DevEditor["msgTimer"] = L.lmax(0, (DevEditor.get("msgTimer") - rawDt))
		if (not L.t(DevEditor.get("saveModalOpen"))):
			if L.t(LOV.keyboard_isDown("right", "d")):
				World["camX"] = L.lmin((World.get("mapW") - World.get("winW")), (World.get("camX") + (460 * rawDt)))
			elif L.t(LOV.keyboard_isDown("left", "a")):
				World["camX"] = L.lmax(0, (World.get("camX") - (460 * rawDt)))
		return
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
	World["shake"] = L.lmax(0, ((World.get("shake") if L.t(World.get("shake")) else 0) - (rawDt * 28)))
	for i in L.irange(L.length(World.get("dmgNums")), 1, (-1)):
		var d = World.get("dmgNums").get(L.k(i))
		d["t"] = (d.get("t") + rawDt)
		if (d.get("t") > (1.0 if L.t(d.get("crit")) else 0.8)):
			L.tremove(World.get("dmgNums"), i)
	updateCritFx(rawDt)
	var __it181 = World.get("units")
	for _u in L.ipairs(__it181):
		var hu = __it181[_u]
		if ((hu.get("hitT") if L.t(hu.get("hitT")) else 0) > 0):
			hu["hitT"] = (hu.get("hitT") - rawDt)
	var __it182 = World.get("blueSlots")
	for _u_2 in L.ipairs(__it182):
		var sl = __it182[_u_2]
		if ((sl.get("hitT") if L.t(sl.get("hitT")) else 0) > 0):
			sl["hitT"] = (sl.get("hitT") - rawDt)
	var __it183 = World.get("redSlots")
	for _u_3 in L.ipairs(__it183):
		var sl_2 = __it183[_u_3]
		if ((sl_2.get("hitT") if L.t(sl_2.get("hitT")) else 0) > 0):
			sl_2["hitT"] = (sl_2.get("hitT") - rawDt)
	if L.t(World.get("baseHitT")):
		var __it184 = World.get("baseHitT")
		for k in L.pairs(__it184):
			var v = __it184[k]
			World.get("baseHitT")[L.k(k)] = L.lmax(0, (v - rawDt))
	updateWeather(rawDt)
	if ((L.t(World.get("redExtraWorkerAt")) and ((300 - World.get("gameTimer")) >= World.get("redExtraWorkerAt"))) and L.t(World.get("spawnEnabled"))):
		World["redExtraWorkerAt"] = null
		for k_2 in range(1, int(RED_EXTRA_WORKERS) + 1):
			spawnWorker("red", (16 * k_2), (20 * k_2))
	if (World.get("gameTimer") > 0):
		World["gameTimer"] = L.lmax(0, (World.get("gameTimer") - dt))
		if ((World.get("gameTimer") <= 0) and L.t(ClashMode.on)):
			clashResolveTime()
		elif (World.get("gameTimer") <= 0):
			World["spawnEnabled"] = false
			World["gamePhase"] = "battle"
			UI["surrenderConfirmOpen"] = false
			UI["choiceModalOpen"] = false
			UI["elementModalOpen"] = false
			UI["elementSkillModalOpen"] = false
			hero["targetingMode"] = false
			UI.get("drawBanner")["text"] = "5분 경과! 추가 생산 중단 & 2배속 진행 — 기존 병력으로 결판!"
			UI.get("drawBanner")["color"] = {1: 0.98, 2: 0.35, 3: 0.3}
			UI.get("drawBanner")["timer"] = 5.0
	var __it185 = (World.get("deckCd") if L.t(World.get("deckCd")) else {})
	for k_3 in L.pairs(__it185):
		var v_2 = __it185[k_3]
		World.get("deckCd")[L.k(k_3)] = L.lmax(0, (v_2 - dt))
	if L.t(World.get("skillTip")):
		World.get("skillTip")["t"] = (World.get("skillTip").get("t") - rawDt)
		if (World.get("skillTip").get("t") <= 0):
			World["skillTip"] = null
	if (L.t(UI.get("autoBattle")) and ((World.get("gamePhase") == "battle") or (World.get("gamePhase") == "prep"))):
		World["autoSkillT"] = ((World.get("autoSkillT") if L.t(World.get("autoSkillT")) else 0) - dt)
		if (World.get("autoSkillT") <= 0):
			World["autoSkillT"] = 1.5
			var __it186 = (World.get("deck") if L.t(World.get("deck")) else {})
			for _u_4 in L.ipairs(__it186):
				var sid = __it186[_u_4]
				var sd = ArmyUI.skillById(sid)
				if ((L.t(sd) and (sd.get("cd") > 0)) and ((World.get("deckCd").get(L.k(sid)) if L.t(World.get("deckCd").get(L.k(sid))) else 0) <= 0)):
					var __m = enemyCluster("blue", 120)
					var _u_5 = __m[0] if __m.size() > 0 else null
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
	if L.t(ClashMode.on):
		clashUpdate(dt)
	else:
		updateSlowWorkerProduction("blue", dt)
		updateSlowWorkerProduction("red", dt)
		updateWorkerRespawnQueue("blue", dt)
		updateWorkerRespawnQueue("red", dt)
	World["redAiTimer"] = (World.get("redAiTimer") - dt)
	if ((not L.t(ClashMode.on)) and (World.get("redAiTimer") <= 0)):
		World["redAiTimer"] = L.lmax(1.3, (2.2 - L.lmin(0.9, (getEnemyTier() * 0.08))))
		if (L.t(World.get("spawnEnabled")) and (World.get("redGold") >= 80)):
			performRedAiAction()
	updateBuildings(World.get("blueSlots"), "blue", dt)
	updateBuildings(World.get("redSlots"), "red", dt)
	updatePetVis(dt)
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
				var __a187 = nx
				var __a188 = ny
				hero["x"] = __a187
				hero["y"] = __a188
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
			var __it189 = World.get("units")
			for _u_6 in L.ipairs(__it189):
				var u = __it189[_u_6]
				if ((u.get("team") == "blue") and (u.get("hp") > 0)):
					if ((not L.t(foundBlue)) or (u.get("x") > frontX)):
						var __a190 = u.get("x")
						var __a191 = u.get("y")
						frontX = __a190
						frontY = __a191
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
		for i_2 in L.irange(L.length(World.get("heroShouts")), 1, (-1)):
			World.get("heroShouts").get(L.k(i_2))["t"] = (World.get("heroShouts").get(L.k(i_2)).get("t") - rawDt)
			if (World.get("heroShouts").get(L.k(i_2)).get("t") <= 0):
				L.tremove(World.get("heroShouts"), i_2)
	var __it192 = World.get("workers")
	for _u_7 in L.ipairs(__it192):
		var w = __it192[_u_7]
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
	var __it193 = World.get("units")
	for _u_8 in L.ipairs(__it193):
		var a = __it193[_u_8]
		if ((a.get("hp") > 0) and (((a.get("trait") == "def_aura") or (a.get("trait") == "atk_aura")) or (a.get("trait") == "king"))):
			L.tinsert(auraEmitters, a)
	var inRange = {}
	var gather = {"blue": {1: 0, 2: 0, 3: 0}, "red": {1: 0, 2: 0, 3: 0}}
	var __it194 = World.get("units")
	for _u_9 in L.ipairs(__it194):
		var a_2 = __it194[_u_9]
		if (((a_2.get("hp") > 0) and (a_2.get("lane") > 0)) and (not L.t(a_2.get("isAir")))):
			var mb = (World.get("blueBasePos") if (a_2.get("team") == "blue") else World.get("redBasePos"))
			var fw = (1 if (a_2.get("team") == "blue") else (-1))
			if (abs((a_2.get("x") - (mb.get("x") + (fw * AI_RALLY_DX)))) < 140):
				gather.get(L.k(a_2.get("team")))[L.k(a_2.get("lane"))] = (gather.get(L.k(a_2.get("team"))).get(L.k(a_2.get("lane"))) + 1)
	var __it195 = World.get("units")
	for _u_10 in L.ipairs(__it195):
		var u_2 = __it195[_u_10]
		if (u_2.get("hp") > 0):
			if (u_2.get("slowTimer") > 0):
				u_2["slowTimer"] = (u_2.get("slowTimer") - dt)
				if (u_2.get("slowTimer") <= 0):
					u_2["slowFactor"] = null
			if (u_2.get("burnTimer") > 0):
				u_2["burnTimer"] = (u_2.get("burnTimer") - dt)
				u_2["hp"] = (u_2.get("hp") - (u_2.get("burnDmg") * dt))
			if (L.t(u_2.get("frenzyTimer")) and (u_2.get("frenzyTimer") > 0)):
				u_2["frenzyTimer"] = (u_2.get("frenzyTimer") - dt)
			if (L.t(u_2.get("weakenTimer")) and (u_2.get("weakenTimer") > 0)):
				u_2["weakenTimer"] = (u_2.get("weakenTimer") - dt)
			if (u_2.get("atkTimer") > 0):
				u_2["atkTimer"] = (u_2.get("atkTimer") - dt)
			if (u_2.get("chargeCd") > 0):
				u_2["chargeCd"] = (u_2.get("chargeCd") - dt)
			if (u_2.get("kiteT") > 0):
				u_2["kiteT"] = (u_2.get("kiteT") - dt)
			if (u_2.get("elemFxT") > 0):
				u_2["elemFxT"] = (u_2.get("elemFxT") - dt)
			if ((u_2.get("regen") > 0) and (u_2.get("hp") < u_2.get("maxHp"))):
				u_2["hp"] = L.lmin(u_2.get("maxHp"), (u_2.get("hp") + (u_2.get("regen") * dt)))
			if (L.t(u_2.get("movedT")) and (u_2.get("movedT") > 0)):
				u_2["movedT"] = (u_2.get("movedT") - dt)
			if (L.t(u_2.get("atkAnimT")) and (u_2.get("atkAnimT") > 0)):
				u_2["atkAnimT"] = (u_2.get("atkAnimT") - dt)
			if (L.t(u_2.get("castAnimT")) and (u_2.get("castAnimT") > 0)):
				u_2["castAnimT"] = (u_2.get("castAnimT") - dt)
			if (L.t(u_2.get("shoutT")) and (u_2.get("shoutT") > 0)):
				u_2["shoutT"] = (u_2.get("shoutT") - dt)
			if (L.t(u_2.get("riseT")) and (u_2.get("riseT") > 0)):
				u_2["riseT"] = (u_2.get("riseT") - dt)
			if L.t(u_2.get("lifeTimer")):
				u_2["lifeTimer"] = (u_2.get("lifeTimer") - dt)
				if (u_2.get("lifeTimer") <= 0):
					u_2["hp"] = 0
			if ((u_2.get("trait") == "treant") and (u_2.get("hp") < u_2.get("maxHp"))):
				u_2["hp"] = L.lmin(u_2.get("maxHp"), (u_2.get("hp") + (6 * dt)))
			var auraDefBonus = 0
			var auraAtkMult = 1.0
			var auraSpeedMult = 1.0
			u_2["auraColor"] = null
			for _u_11 in L.ipairs(auraEmitters):
				var ally = auraEmitters[_u_11]
				if ((((ally != u_2) and (ally.get("team") == u_2.get("team"))) and (ally.get("hp") > 0)) and (distBetween(u_2.get("x"), u_2.get("y"), ally.get("x"), ally.get("y")) <= (144 if (ally.get("trait") == "king") else 125))):
					if (ally.get("trait") == "king"):
						u_2["auraColor"] = ally.get("heroColor")
						var ha = (ally.get("heroAura") if L.t(ally.get("heroAura")) else "king")
						var isRanged = ((u_2.get("range") if L.t(u_2.get("range")) else 0) >= 100)
						if (ha == "guard"):
							auraDefBonus = L.lmax(auraDefBonus, 5)
						elif (ha == "arcane"):
							if L.t(isRanged):
								auraAtkMult = L.lmax(auraAtkMult, 1.25)
						elif (ha == "heal"):
							if (u_2.get("hp") < u_2.get("maxHp")):
								u_2["hp"] = L.lmin(u_2.get("maxHp"), (u_2.get("hp") + ((4 + (u_2.get("maxHp") * 0.01)) * dt)))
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
			var slowCd = ((1 + ((1 - (u_2.get("slowFactor") if L.t(u_2.get("slowFactor")) else 0.55)) * 1.2)) if (u_2.get("slowTimer") > 0) else 1.0)
			var cdMult = ((slowCd * (0.72 if (L.t(u_2.get("frenzyTimer")) and (u_2.get("frenzyTimer") > 0)) else 1.0)) * auraSpeedMult)
			if L.t(u_2.get("healPulse")):
				u_2["healPulseT"] = (u_2.get("healPulseT") - dt)
				if (u_2.get("healPulseT") <= 0):
					u_2["healPulseT"] = 3.0
					var nh = 0
					var __it196 = World.get("units")
					for _u_12 in L.ipairs(__it196):
						var ally_2 = __it196[_u_12]
						if ((((ally_2.get("team") == u_2.get("team")) and (ally_2.get("hp") > 0)) and (ally_2.get("hp") < ally_2.get("maxHp"))) and (distBetween(u_2.get("x"), u_2.get("y"), ally_2.get("x"), ally_2.get("y")) <= 110)):
							ally_2["hp"] = L.lmin(ally_2.get("maxHp"), (ally_2.get("hp") + L.floor_(((u_2.get("healPulse") * u_2.get("healMult")) + 0.5))))
							if (L.length(World.get("spriteFx")) < 70):
								spawnSpriteFx("heal", ally_2.get("x"), (ally_2.get("y") - 4), 0.25, 0.5)
							nh = (nh + 1)
							if (nh >= 4):
								break
			var didSupport = false
			if ((u_2.get("trait") == "healer") and (u_2.get("atkTimer") <= 0)):
				var healed = 0
				var __it197 = World.get("units")
				for _u_13 in L.ipairs(__it197):
					var ally_3 = __it197[_u_13]
					if (((((ally_3 != u_2) and (ally_3.get("team") == u_2.get("team"))) and (ally_3.get("hp") > 0)) and (ally_3.get("hp") < ally_3.get("maxHp"))) and (distBetween(u_2.get("x"), u_2.get("y"), ally_3.get("x"), ally_3.get("y")) <= (u_2.get("range") + 20))):
						ally_3["hp"] = L.lmin(ally_3.get("maxHp"), (ally_3.get("hp") + L.floor_(((14 * u_2.get("healMult")) + 0.5))))
						L.tinsert(World.get("attackLines"), {"x1": u_2.get("x"), "y1": (u_2.get("y") - 6), "x2": ally_3.get("x"), "y2": (ally_3.get("y") - 6), "color": {1: 0.59, 2: 0.91, 3: 0.56}, "timer": 0.16})
						spawnSpriteFx("heal", ally_3.get("x"), (ally_3.get("y") - 4), 0.3, 0.55)
						healed = (healed + 1)
						if (healed >= u_2.get("areaTargets")):
							break
				if (healed > 0):
					u_2["atkTimer"] = (u_2.get("atkSpeed") * cdMult)
					startAttackAnim(u_2)
					didSupport = true
			elif ((u_2.get("trait") == "repair") and (u_2.get("atkTimer") <= 0)):
				var mySlots = (World.get("blueSlots") if (u_2.get("team") == "blue") else World.get("redSlots"))
				for _u_14 in L.ipairs(mySlots):
					var sl_3 = mySlots[_u_14]
					if (((L.t(sl_3.get("building")) and (sl_3.get("hp") > 0)) and (sl_3.get("hp") < sl_3.get("maxHp"))) and (distBetween(u_2.get("x"), u_2.get("y"), sl_3.get("x"), sl_3.get("y")) <= (u_2.get("range") + 50))):
						sl_3["hp"] = L.lmin(sl_3.get("maxHp"), (sl_3.get("hp") + 28))
						L.tinsert(World.get("attackLines"), {"x1": u_2.get("x"), "y1": (u_2.get("y") - 6), "x2": sl_3.get("x"), "y2": (sl_3.get("y") - 6), "color": {1: 1.0, 2: 0.86, 3: 0.37}, "timer": 0.16})
						startAttackAnim(u_2, sl_3.get("x"))
						u_2["atkTimer"] = (u_2.get("atkSpeed") * cdMult)
						didSupport = true
						break
				if (not L.t(didSupport)):
					var myBase = (World.get("blueBasePos") if (u_2.get("team") == "blue") else World.get("redBasePos"))
					var baseKey = ("blueBaseHp" if (u_2.get("team") == "blue") else "redBaseHp")
					if ((World.get(L.k(baseKey)) < baseMax(u_2.get("team"))) and (distBetween(u_2.get("x"), u_2.get("y"), myBase.get("x"), myBase.get("y")) <= (u_2.get("range") + 70))):
						World[L.k(baseKey)] = L.lmin(baseMax(u_2.get("team")), (World.get(L.k(baseKey)) + 20))
						L.tinsert(World.get("attackLines"), {"x1": u_2.get("x"), "y1": (u_2.get("y") - 6), "x2": myBase.get("x"), "y2": myBase.get("y"), "color": {1: 1.0, 2: 0.86, 3: 0.37}, "timer": 0.16})
						u_2["atkTimer"] = (u_2.get("atkSpeed") * cdMult)
						didSupport = true
			if ((not L.t(didSupport)) and (u_2.get("retreatT") > 0)):
				u_2["retreatT"] = (u_2.get("retreatT") - dt)
				var mb_2 = (World.get("blueBasePos") if (u_2.get("team") == "blue") else World.get("redBasePos"))
				var fw_2 = (1 if (u_2.get("team") == "blue") else (-1))
				moveTowards(u_2, (mb_2.get("x") + (fw_2 * 160)), u_2.get("laneY"), dt)
				didSupport = true
			elif (((((((not L.t(didSupport)) and (not L.t(u_2.get("retreated")))) and (u_2.get("hp") < (u_2.get("maxHp") * 0.25))) and (u_2.get("type") != "Berserker")) and (u_2.get("type") != "King")) and (L.ssub(u_2.get("type"), 1, 3) != "Pet")) and (not L.t(u_2.get("isSummon")))):
				u_2["retreated"] = true
				u_2["retreatT"] = 2.2
				didSupport = true
			if (not L.t(didSupport)):
				var isAssassin = ((u_2.get("trait") == "assassin") if L.t((u_2.get("trait") == "assassin")) else (AI_FLANKER.get(L.k(u_2.get("type"))) if L.t(AI_FLANKER.get(L.k(u_2.get("type")))) else false))
				var isSiege = (u_2.get("trait") == "siege")
				var hitRange = (u_2.get("range") + 28)
				var best = null
				var bestKey = INF
				var bestDist = INF
				var nIn = 0
				var ux = u_2.get("x")
				var uy = u_2.get("y")
				var uteam = u_2.get("team")
				var canAir = u_2.get("canHitAir")
				var __it198 = World.get("units")
				for _u_15 in L.ipairs(__it198):
					var other = __it198[_u_15]
					if (((other.get("team") != uteam) and (other.get("hp") > 0)) and ((not L.t(other.get("isAir"))) or L.t(canAir))):
						var prio = 0
						if (L.t(isAssassin) and (((BT.call(other.get("type")) == "Archer") or (BT.call(other.get("type")) == "Mage")) or (other.get("type") == "Special1"))):
							prio = (-120)
						var cdx = (other.get("x") - ux)
						var cdy = (other.get("y") - uy)
						var d_2 = sqrt(((cdx * cdx) + (cdy * cdy)))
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
				var __it199 = World.get("workers")
				for _u_16 in L.ipairs(__it199):
					var ew = __it199[_u_16]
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
				var enemySlots = (World.get("redSlots") if (u_2.get("team") == "blue") else World.get("blueSlots"))
				for _u_17 in L.ipairs(enemySlots):
					var sl_4 = enemySlots[_u_17]
					if (L.t(sl_4.get("building")) and (sl_4.get("hp") > 0)):
						var prio_3 = ((-80) if L.t(isSiege) else 0)
						var cdx_3 = (sl_4.get("x") - ux)
						var cdy_3 = (sl_4.get("y") - uy)
						var d_4 = sqrt(((cdx_3 * cdx_3) + (cdy_3 * cdy_3)))
						var key_3 = (d_4 + prio_3)
						if (key_3 < bestKey):
							best = sl_4
							bestKey = key_3
							bestDist = d_4
						if (d_4 <= hitRange):
							nIn = (nIn + 1)
							var slot_3 = inRange.get(L.k(nIn))
							if (not L.t(slot_3)):
								slot_3 = {}
								inRange[L.k(nIn)] = slot_3
							slot_3["kind"] = "building"
							slot_3["obj"] = sl_4
							slot_3["dist"] = d_4
							slot_3["sortKey"] = key_3
				var enemyBase = (World.get("redBasePos") if (u_2.get("team") == "blue") else World.get("blueBasePos"))
				var baseDist = distBetween(u_2.get("x"), u_2.get("y"), enemyBase.get("x"), enemyBase.get("y"))
				var atkMult = auraAtkMult
				if ((u_2.get("trait") == "berserk") and (u_2.get("hp") <= (u_2.get("maxHp") * 0.5))):
					atkMult = (atkMult * 1.45)
				if (L.t(u_2.get("weakenTimer")) and (u_2.get("weakenTimer") > 0)):
					atkMult = (atkMult * 0.75)
				var effAtk = L.floor_((((u_2.get("atk") * atkMult) * (World.get("UNIT_ATK_MULT") if L.t(World.get("UNIT_ATK_MULT")) else 1)) + 0.5))
				var aggro = AI_AGGRO_MELEE
				if (u_2.get("range") >= 90):
					aggro = (u_2.get("range") + AI_AGGRO_RANGED_PLUS)
				if (L.t(best) and ((bestDist <= u_2.get("range")) or ((bestDist < baseDist) and (bestDist <= aggro)))):
					if (bestDist <= u_2.get("range")):
						if (u_2.get("atkTimer") <= 0):
							u_2["atkTimer"] = (u_2.get("atkSpeed") * cdMult)
							var st = getTeamState(u_2.get("team"))
							for i_3 in L.irange((nIn + 1), L.length(inRange), 1):
								inRange.get(L.k(i_3))["sortKey"] = INF
							var __lf200 = func(a_3 = null, b = null, _x1 = null, _x2 = null, _x3 = null):
								return (a_3.get("sortKey") < b.get("sortKey"))
							L.tsort(inRange, __lf200)
							var hits = 0
							for i_4 in range(1, int(nIn) + 1):
								var item = inRange.get(i_4)
								if (hits >= u_2.get("areaTargets")):
									break
								hits = (hits + 1)
								var target = item.get("obj")
								var dmgBase = effAtk
								if ((item.get("kind") == "building") and (L.t(isSiege) or (u_2.get("trait") == "bomber"))):
									dmgBase = L.floor_((dmgBase * 1.8))
								var special = null
								if (((u_2.get("chargeMult") > 0) and (u_2.get("chargeCd") <= 0)) and (item.get("kind") == "unit")):
									dmgBase = L.floor_(((dmgBase * u_2.get("chargeMult")) + 0.5))
									u_2["chargeCd"] = 5.0
									special = "돌격!"
								if (item.get("kind") == "building"):
									dmgBase = L.floor_(((dmgBase * u_2.get("bldDmgMult")) + 0.5))
								elif ((item.get("kind") == "unit") and L.t(target.get("isAir"))):
									dmgBase = L.floor_(((dmgBase * u_2.get("airDmgMult")) + 0.5))
								var isCrit = false
								var critCh = (u_2.get("critChance") + (World.get("testCritBonus") if L.t(World.get("testCritBonus")) else 0))
								if ((critCh > 0) and (L.random() < critCh)):
									dmgBase = L.floor_(((dmgBase * u_2.get("critMult")) + 0.5))
									special = (special if L.t(special) else "치명타!")
									isCrit = true
								var targetDef = ((target.get("def") if L.t(target.get("def")) else 0) + (auraDefBonus if (item.get("kind") == "unit") else 0))
								var dealt = L.lmax(3, (dmgBase - targetDef))
								var blocked = false
								if (((item.get("kind") == "unit") and (target.get("blockChance") > 0)) and (L.random() < target.get("blockChance"))):
									dealt = L.lmax(1, L.floor_((dealt * 0.5)))
									blocked = true
								target["hp"] = (target.get("hp") - dealt)
								onHit(u_2, target, dealt, item.get("kind"))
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
								if (u_2.get("lifesteal") > 0):
									u_2["hp"] = L.lmin(u_2.get("maxHp"), (u_2.get("hp") + L.floor_(((dealt * u_2.get("lifesteal")) + 0.5))))
								if (item.get("kind") == "unit"):
									if ((u_2.get("stunChance") > 0) and (L.random() < u_2.get("stunChance"))):
										applySlow(target, 1.0, 0.05)
									if (u_2.get("burnOnHit") > 0):
										applyBurn(target, 3.0, u_2.get("burnOnHit"))
										setElemFx(target, "fire")
									if ((target.get("reflect") > 0) and ((u_2.get("range") if L.t(u_2.get("range")) else 40) < 90)):
										u_2["hp"] = (u_2.get("hp") - L.lmax(1, L.floor_(((dealt * target.get("reflect")) + 0.5))))
									if ((target.get("hp") <= 0) and (target.get("lastStand") > 0)):
										target["hp"] = 1
										target["lastStand"] = 0
										spawnPopup(target.get("x"), (target.get("y") - 60), "불굴!", {1: 1, 2: 0.85, 3: 0.3})
								if (BT.call(u_2.get("type")) == "Mage"):
									var el = st.get("mageElement")
									var fxKind = ("m_fire" if (el == "fire") else ("m_water" if (el == "ice") else ("m_wind" if (el == "wind") else "m_water")))
									if (L.length(World.get("spriteFx")) < 70):
										spawnSpriteFx(fxKind, target.get("x"), (target.get("y") - 24), (1.05 if (el == "wind") else 0.95), 0.5, 0.18)
									SFX.play(("fire" if (el == "fire") else ("wind" if (el == "wind") else "water")))
									var dn_2 = World.get("dmgNums").get(L.length(World.get("dmgNums")))
									if L.t(dn_2):
										dn_2["col"] = ({1: 0.9, 2: 0.57, 3: 0.23} if (el == "fire") else ({1: 0.54, 2: 0.84, 3: 0.93} if (el == "ice") else ({1: 0.6, 2: 0.91, 3: 0.57} if (el == "wind") else {1: 0.83, 2: 0.61, 3: 1.0})))
										dn_2["big"] = true
								elif L.t(u_2.get("projKind")):
									if ((u_2.get("projKind") == "p_water") and (L.length(World.get("spriteFx")) < 70)):
										spawnSpriteFx("m_water", target.get("x"), (target.get("y") - 24), 0.8, 0.45, 0.2)
									var dn_3 = World.get("dmgNums").get(L.length(World.get("dmgNums")))
									if (L.t(dn_3) and L.t(u_2.get("projTint"))):
										dn_3["col"] = u_2.get("projTint")
								elif (u_2.get("line") == "griffin"):
									if (u_2.get("type") == "SkyKnight"):
										spawnSpriteFx("sky_lance", target.get("x"), (target.get("y") - 30), 1.0, 0.55, 0.05)
										World["shake"] = L.lmax((World.get("shake") if L.t(World.get("shake")) else 0), 3)
									else:
										spawnSpriteFx("griffin_claw", target.get("x"), (target.get("y") - 26), 0.8, 0.4)
								elif (u_2.get("artKind") == "catapult"):
									spawnSpriteFx("stone_hit", target.get("x"), (target.get("y") - 6), 0.95, 0.45, 0.45)
									spawnSpriteFx("explosion_small", target.get("x"), (target.get("y") - 8), 0.5, 0.4, 0.45)
								if (item.get("kind") != "building"):
									if ((BT.call(u_2.get("type")) == "Mage") and L.t(st.get("mageElement"))):
										if (st.get("mageElement") == "fire"):
											applyBurn(target, 3.0, (8 + st.get("fireDotBonus")))
											setElemFx(target, "fire")
										elif (st.get("mageElement") == "ice"):
											applySlow(target, 3.0, L.lmax(0.25, (0.55 - st.get("iceSlowBonus"))))
											setElemFx(target, "ice")
										elif (st.get("mageElement") == "wind"):
											setElemFx(target, "wind")
									elif (u_2.get("trait") == "slow_shot"):
										applySlow(target, 2.5, 0.6)
										if L.t(u_2.get("exUnit")):
											setElemFx(target, "ice")
									elif (u_2.get("trait") == "flamer"):
										applyBurn(target, 3.0, 9)
										setElemFx(target, "fire")
									elif (u_2.get("trait") == "stun"):
										applySlow(target, 1.0, 0.05)
									elif (u_2.get("trait") == "lifesteal"):
										applyBurn(target, 2.5, 7)
										u_2["hp"] = L.lmin(u_2.get("maxHp"), (u_2.get("hp") + 8))
									elif ((u_2.get("trait") == "curse") and (item.get("kind") == "unit")):
										target["weakenTimer"] = L.lmax((target.get("weakenTimer") if L.t(target.get("weakenTimer")) else 0), 3.5)
								var ak = (u_2.get("artKind") if L.t(u_2.get("artKind")) else TeamArt.unitKind(u_2.get("type"), u_2.get("trait")))
								if ((ak == "monk") or (not L.t(teamSet(u_2.get("team"))))):
									L.tinsert(World.get("attackLines"), {"x1": u_2.get("x"), "y1": (u_2.get("y") - 6), "x2": target.get("x"), "y2": (target.get("y") - 6), "color": u_2.get("color"), "timer": 0.14})
							if (hits > 0):
								var first = inRange.get(1).get("obj")
								startAttackAnim(u_2, first.get("x"))
								var kind = (u_2.get("artKind") if L.t(u_2.get("artKind")) else TeamArt.unitKind(u_2.get("type"), u_2.get("trait")))
								if ((kind == "archer") or (BT.call(u_2.get("type")) == "Archer")):
									spawnProjectile("arrow", u_2.get("x"), (u_2.get("y") - 10), first.get("x"), (first.get("y") - 8), 0.22)
									SFX.play("bow")
								elif L.t(u_2.get("projKind")):
									var fx = (u_2.get("facing") if L.t(u_2.get("facing")) else 1)
									var py = (u_2.get("y") - (70 if L.t(u_2.get("isAir")) else 50))
									spawnProjectile(u_2.get("projKind"), (u_2.get("x") + (fx * 20)), py, first.get("x"), (first.get("y") - (50 if L.t(first.get("isAir")) else 24)), 0.22, u_2.get("projTint"))
								elif (kind == "catapult"):
									spawnProjectile("stone", u_2.get("x"), (u_2.get("y") - 20), first.get("x"), (first.get("y") - 4), 0.45)
								elif (BT.call(u_2.get("type")) == "Mage"):
									var mst = getTeamState(u_2.get("team"))
									var el_2 = mst.get("mageElement")
									var pk = ("p_fire" if (el_2 == "fire") else ("p_water" if (el_2 == "ice") else ("p_wind" if (el_2 == "wind") else "p_arcane")))
									var fx_2 = (u_2.get("facing") if L.t(u_2.get("facing")) else 1)
									spawnSpriteFx(("c_fire" if (el_2 == "fire") else ("c_wind" if (el_2 == "wind") else "c_water")), (u_2.get("x") + (fx_2 * 22)), (u_2.get("y") - 64), 0.55, 0.3)
									spawnProjectile(pk, (u_2.get("x") + (fx_2 * 22)), (u_2.get("y") - 62), first.get("x"), (first.get("y") - 24), 0.2)
								if ((kind != "archer") and (u_2.get("type") != "Mage")):
									if ((u_2.get("range") if L.t(u_2.get("range")) else 40) < 90):
										SFX.play("sword")
									else:
										SFX.play("hit")
							if ((u_2.get("trait") == "bomber") and (hits > 0)):
								L.tinsert(World.get("areaEffects"), {"x": u_2.get("x"), "y": u_2.get("y"), "radius": 64, "color": {1: 0.91, 2: 0.59, 3: 0.13}, "timer": 0.35, "maxTimer": 0.35})
								spawnSpriteFx("explosion", u_2.get("x"), (u_2.get("y") - 10), 0.6, 0.6)
								u_2["hp"] = 0
								SFX.play("boom", 0.1)
					else:
						moveTowards(u_2, best.get("x"), best.get("y"), dt)
					if (((((((bestDist <= u_2.get("range")) and (u_2.get("range") >= 100)) and (u_2.get("kiteT") <= 0)) and L.t(best.get("range"))) and (best.get("range") < 90)) and (bestDist < (u_2.get("range") * 0.4))) and (not L.t(u_2.get("isAir")))):
						var ddx = (u_2.get("x") - best.get("x"))
						var ddy = (u_2.get("y") - best.get("y"))
						var dd = L.lmax(1, sqrt(((ddx * ddx) + (ddy * ddy))))
						u_2["kiteT"] = 1.4
						moveTowards(u_2, (u_2.get("x") + (L.div(ddx, dd) * 70)), (u_2.get("y") + (L.div(ddy, dd) * 70)), dt)
				else:
					if (baseDist <= (u_2.get("range") + 45)):
						if (u_2.get("atkTimer") <= 0):
							u_2["atkTimer"] = (u_2.get("atkSpeed") * cdMult)
							startAttackAnim(u_2, enemyBase.get("x"))
							var akb = (u_2.get("artKind") if L.t(u_2.get("artKind")) else TeamArt.unitKind(u_2.get("type"), u_2.get("trait")))
							if ((akb == "archer") or (BT.call(u_2.get("type")) == "Archer")):
								spawnProjectile("arrow", u_2.get("x"), (u_2.get("y") - 10), enemyBase.get("x"), (enemyBase.get("y") - 20), 0.25)
								SFX.play("bow")
							elif L.t(u_2.get("projKind")):
								spawnProjectile(u_2.get("projKind"), u_2.get("x"), (u_2.get("y") - 50), enemyBase.get("x"), (enemyBase.get("y") - 20), 0.25, u_2.get("projTint"))
							elif (akb == "catapult"):
								spawnProjectile("stone", u_2.get("x"), (u_2.get("y") - 20), enemyBase.get("x"), (enemyBase.get("y") - 10), 0.5)
								spawnSpriteFx("stone_hit", (enemyBase.get("x") + L.random((-20), 20)), (enemyBase.get("y") - 10), 0.7, 0.45, 0.5)
							var baseDmg = (L.floor_((effAtk * 1.8)) if (L.t(isSiege) or (u_2.get("trait") == "bomber")) else effAtk)
							if (u_2.get("team") == "blue"):
								World["redBaseHp"] = L.lmax(0, (World.get("redBaseHp") - baseDmg))
							else:
								World["blueBaseHp"] = L.lmax(0, (World.get("blueBaseHp") - baseDmg))
							addDmgNum((enemyBase.get("x") + L.random((-40), 40)), (enemyBase.get("y") - 70), baseDmg, (u_2.get("team") == "red"), true)
							World["baseHitT"] = (World.get("baseHitT") if L.t(World.get("baseHitT")) else {})
							World.get("baseHitT")[L.k(("red" if (u_2.get("team") == "blue") else "blue"))] = 0.14
							if L.t(isSiege):
								World["shake"] = L.lmax(World.get("shake"), 4)
							if (not L.t(teamSet(u_2.get("team")))):
								L.tinsert(World.get("attackLines"), {"x1": u_2.get("x"), "y1": (u_2.get("y") - 6), "x2": enemyBase.get("x"), "y2": enemyBase.get("y"), "color": {1: 1.0, 2: 0.88, 3: 0.35}, "timer": 0.14})
							if (u_2.get("trait") == "bomber"):
								L.tinsert(World.get("areaEffects"), {"x": u_2.get("x"), "y": u_2.get("y"), "radius": 64, "color": {1: 0.91, 2: 0.59, 3: 0.13}, "timer": 0.35, "maxTimer": 0.35})
								spawnSpriteFx("explosion", u_2.get("x"), (u_2.get("y") - 10), 0.6, 0.6)
								u_2["hp"] = 0
								SFX.play("boom", 0.1)
					else:
						laneMove(u_2, enemyBase, gather, dt)
	cleanupDestroyedBuildings(World.get("blueSlots"), "blue")
	cleanupDestroyedBuildings(World.get("redSlots"), "red")
	var MS = TeamArt.SIZE_MULT
	var us = World.get("units")
	var sepList = {"blue": {}, "red": {}}
	var sepIdx = {"blue": {}, "red": {}}
	var sepRad = {"blue": {}, "red": {}}
	var sepN = {"blue": 0, "red": 0}
	var nUs = L.length(us)
	for i_5 in range(1, int(nUs) + 1):
		var a_3 = us.get(i_5)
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
			sepIdx.get(L.k(tm))[L.k(n)] = i_5
			var kingBig = ((a_3.get("trait") == "king") and (not ((a_3.get("type") == "King") and ((a_3.get("artKind") == null) or (a_3.get("artKind") == "king")))))
			sepRad.get(L.k(tm))[L.k(n)] = ((24 if L.t(kingBig) else 19) * MS)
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
				var dx = (b.get("x") - a_4.get("x"))
				var dy = (b.get("y") - a_4.get("y"))
				var d2 = ((dx * dx) + (dy * dy))
				if (d2 < (SEP * SEP)):
					var d_5 = sqrt(d2)
					if (d_5 < 0.01):
						var __a201 = 0
						var __a202 = (1 if (L.mod(j, 2) == 0) else (-1))
						var __a203 = 1
						dx = __a201
						dy = __a202
						d_5 = __a203
					var push = (((L.lmin(2.5, ((SEP - d_5) * 0.5)) * dt) * 30) * 0.6)
					var px = (L.div(dx, d_5) * push)
					var py_2 = ((L.div(dy, d_5) * push) * 0.6)
					if (not L.t(isBlockedByObstacle((b.get("x") + px), (b.get("y") + py_2), 8))):
						var __a204 = (b.get("x") + px)
						var __a205 = (b.get("y") + py_2)
						b["x"] = __a204
						b["y"] = __a205
					if (not L.t(isBlockedByObstacle((a_4.get("x") - px), (a_4.get("y") - py_2), 8))):
						var __a206 = (a_4.get("x") - px)
						var __a207 = (a_4.get("y") - py_2)
						a_4["x"] = __a206
						a_4["y"] = __a207
	for i_6 in L.irange(L.length(World.get("units")), 1, (-1)):
		var du = World.get("units").get(L.k(i_6))
		if (du.get("hp") <= 0):
			if (du.get("trait") == "death_nova"):
				var __it208 = World.get("units")
				for _u_18 in L.ipairs(__it208):
					var other_2 = __it208[_u_18]
					if (((other_2.get("team") != du.get("team")) and (other_2.get("hp") > 0)) and (distBetween(du.get("x"), du.get("y"), other_2.get("x"), other_2.get("y")) <= 92)):
						other_2["hp"] = (other_2.get("hp") - 32)
				L.tinsert(World.get("areaEffects"), {"x": du.get("x"), "y": du.get("y"), "radius": 92, "color": {1: 0.56, 2: 0.87, 3: 0.39}, "timer": 0.4, "maxTimer": 0.4})
			SFX.play("death", null, (1.0 if (du.get("team") == "red") else 0.7))
			if (du.get("team") == "red"):
				var kg = (HB().get("killGold") if L.t(HB().get("killGold")) else 0)
				if (kg > 0):
					World["blueGold"] = (World.get("blueGold") + kg)
			spawnSpriteFx("dead", du.get("x"), (du.get("y") - 6), ((0.55 * TeamArt.SIZE_MULT) * 0.7), 1.1)
			if (du.get("type") == "King"):
				spawnPopup(du.get("x"), (du.get("y") - 40), ("아군 영웅 전사!" if (du.get("team") == "blue") else "적 영웅 쓰러짐!"), {1: 0.98, 2: 0.81, 3: 0.33})
				if (du.get("heroAura") == "soul"):
					var __it209 = World.get("units")
					for _u_19 in L.ipairs(__it209):
						var sk = __it209[_u_19]
						if (((sk.get("team") == du.get("team")) and L.t(sk.get("isSummon"))) and (sk.get("hp") > 0)):
							sk["hp"] = 0
							addSummonFx(sk.get("x"), (sk.get("y") + 14), 26, 0.8)
			if ((not L.t(du.get("isSummon"))) and L.t(World.get("spawnEnabled"))):
				var __it210 = World.get("units")
				for _u_20 in L.ipairs(__it210):
					var nk = __it210[_u_20]
					if (((((nk.get("heroAura") == "soul") and (nk.get("hp") > 0)) and (nk.get("team") != du.get("team"))) and (distBetween(nk.get("x"), nk.get("y"), du.get("x"), du.get("y")) <= 170)) and (L.random() < 0.2)):
						var alive = 0
						var __it211 = World.get("units")
						for _u_21 in L.ipairs(__it211):
							var q = __it211[_u_21]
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
			L.tremove(World.get("units"), i_6)
	for i_7 in L.irange(L.length(World.get("workers")), 1, (-1)):
		if (World.get("workers").get(L.k(i_7)).get("hp") <= 0):
			var dw = World.get("workers").get(L.k(i_7))
			L.tremove(World.get("workers"), i_7)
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
	for i_8 in L.irange(L.length(World.get("attackLines")), 1, (-1)):
		World.get("attackLines").get(L.k(i_8))["timer"] = (World.get("attackLines").get(L.k(i_8)).get("timer") - dt)
		if (World.get("attackLines").get(L.k(i_8)).get("timer") <= 0):
			L.tremove(World.get("attackLines"), i_8)
	for i_9 in L.irange(L.length(World.get("areaEffects")), 1, (-1)):
		World.get("areaEffects").get(L.k(i_9))["timer"] = (World.get("areaEffects").get(L.k(i_9)).get("timer") - dt)
		if (World.get("areaEffects").get(L.k(i_9)).get("timer") <= 0):
			L.tremove(World.get("areaEffects"), i_9)
	for i_10 in L.irange(L.length(World.get("popups")), 1, (-1)):
		var p = World.get("popups").get(L.k(i_10))
		p["y"] = (p.get("y") - (35 * dt))
		p["timer"] = (p.get("timer") - dt)
		if (p.get("timer") <= 0):
			L.tremove(World.get("popups"), i_10)
	var __it212 = (World.get("sheep") if L.t(World.get("sheep")) else {})
	for _u_22 in L.ipairs(__it212):
		var sh = __it212[_u_22]
		sh["t"] = (sh.get("t") - dt)
		if (sh.get("state") == "move"):
			var dx_2 = (sh.get("tx") - sh.get("x"))
			var dy_2 = (sh.get("ty") - sh.get("y"))
			var d_6 = sqrt(((dx_2 * dx_2) + (dy_2 * dy_2)))
			if ((d_6 < 2) or (sh.get("t") <= 0)):
				sh["state"] = ("grass" if (L.random() < 0.5) else "idle")
				sh["t"] = (2 + (L.random() * 3))
			else:
				sh["x"] = (sh.get("x") + ((L.div(dx_2, d_6) * 18) * dt))
				sh["y"] = (sh.get("y") + ((L.div(dy_2, d_6) * 18) * dt))
				sh["facing"] = (1 if (dx_2 > 0) else (-1))
		elif (sh.get("t") <= 0):
			sh["state"] = "move"
			sh["t"] = 3
			sh["tx"] = (sh.get("hx") + L.random((-40), 40))
			sh["ty"] = (sh.get("hy") + L.random((-20), 20))
	var __it213 = (World.get("clouds") if L.t(World.get("clouds")) else {})
	for _u_23 in L.ipairs(__it213):
		var c = __it213[_u_23]
		c["x"] = (c.get("x") + (c.get("v") * rawDt))
		if (c.get("x") > (World.get("mapW") + 100)):
			c["x"] = (-420)
			c["y"] = L.random(80, (World.get("mapH") - 160))
	for i_11 in L.irange(L.length(World.get("projectiles")), 1, (-1)):
		var p_2 = World.get("projectiles").get(L.k(i_11))
		p_2["t"] = (p_2.get("t") + dt)
		if (p_2.get("t") >= p_2.get("dur")):
			L.tremove(World.get("projectiles"), i_11)
	for i_12 in L.irange(L.length(World.get("spriteFx")), 1, (-1)):
		var e = World.get("spriteFx").get(L.k(i_12))
		e["t"] = (e.get("t") + dt)
		if (e.get("t") >= e.get("dur")):
			L.tremove(World.get("spriteFx"), i_12)
	World["summonFx"] = (World.get("summonFx") if L.t(World.get("summonFx")) else {})
	for i_13 in L.irange(L.length(World.get("summonFx")), 1, (-1)):
		var e_2 = World.get("summonFx").get(L.k(i_13))
		e_2["t"] = (e_2.get("t") + dt)
		if (e_2.get("t") >= e_2.get("dur")):
			L.tremove(World.get("summonFx"), i_13)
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

func drawMine(gm = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	if (L.t(sh) and L.t(sh.get("goldBig"))):
		LG.setColor(1, 1, 1)
		LG.draw(sh.get("goldBig"), gm.get("x"), gm.get("y"), 0, 0.75, 0.75, 64, 64)
		if L.t(sh.get("goldSmall")):
			LG.draw(sh.get("goldSmall"), (gm.get("x") + 34), (gm.get("y") + 10), 0, 0.45, 0.45, 64, 64)
	elif L.t(Assets.get("mine")):
		LG.setColor(1, 1, 1)
		LG.draw(Assets.get("mine"), gm.get("x"), gm.get("y"), 0, 0.6, 0.6, L.div(Assets.get("mine").getWidth(), 2), L.div(Assets.get("mine").getHeight(), 2))
	else:
		LG.setColor(0.98, 0.81, 0.3, 0.55)
		LG.rectangle("fill", (gm.get("x") - 28), (gm.get("y") - 28), 56, 56, 8)

func drawPond(p = null, _x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	LG.setColor(0.32, 0.64, 0.73)
	if (L.t(sh) and L.t(sh.get("water"))):
		LG.setColor(1, 1, 1)
		var __lf214 = func(_x1 = null, _x2 = null, _x3 = null):
			LG.rectangle("fill", p.get("x"), p.get("y"), p.get("w"), p.get("h"), 22)
		LG.stencil(__lf214, "replace", 1)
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
	var __it215 = W.get("p")
	for _u in L.ipairs(__it215):
		var p = __it215[_u]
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
		var __it216 = (W.get("puddles") if L.t(W) else {})
		for _u in L.ipairs(__it216):
			var p = __it216[_u]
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
		var __it217 = W.get("p")
		for _u in L.ipairs(__it217):
			var p = __it217[_u]
			LG.line(p.get("x"), p.get("y"), (p.get("x") - (7 * p.get("s"))), (p.get("y") + (22 * p.get("s"))))
		LG.setLineWidth(1)
		LG.setColor(0.89, 0.91, 0.93, 0.6)
		for i in range(1, int(22) + 1):
			LG.ellipse("line", L.random(0, BattleW), L.random(100, BattleH), 5, 1.6)
	elif ((w == "snow") or (w == "blizzard")):
		LG.setColor(1, 1, 1, 0.92)
		var __it218 = W.get("p")
		for _u_2 in L.ipairs(__it218):
			var p_2 = __it218[_u_2]
			var s = (2 + (p_2.get("s") * 2.2))
			LG.rectangle("fill", p_2.get("x"), p_2.get("y"), s, s)
		if (w == "blizzard"):
			LG.setColor(0.93, 0.94, 0.94, 0.14)
			LG.rectangle("fill", 0, 0, BattleW, BattleH)
	elif (w == "leaves"):
		var __it219 = W.get("p")
		for i_2 in L.ipairs(__it219):
			var p_3 = __it219[i_2]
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
	var __it220 = (Account.get("unitProgress") if L.t(Account.get("unitProgress")) else {})
	for _u in L.pairs(__it220):
		var p = __it220[_u]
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
			var __a221 = q.get(L.k(j))
			var __a222 = q.get(L.k(i))
			q[L.k(i)] = __a221
			q[L.k(j)] = __a222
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
	var skins = LobbyUI.SKINS
	return {"name": oname, "country": pick.get(3), "level": lvl, "tier": tier, "strong": strong, "relief": relief, "mapIndex": mapIndex, "wins": ((lvl * 3) + L.random(2, 40)), "color": null, "skin": face, "vp": L.lmax(0, ((Account.get("vp") if L.t(Account.get("vp")) else 0) + L.random((-40), (90 if L.t(strong) else 40))))}

func startMatching(_x1 = null, _x2 = null, _x3 = null):
	if L.t(UI.get("matching")):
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
			m["foundT"] = 0
			SFX.play("coin")
	else:
		m["foundT"] = (m.get("foundT") + dt)
		if (m.get("foundT") >= 2.2):
			World["opponent"] = m.get("found")
			UI["matching"] = null
			resetGame("prep")

func drawClouds(_x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	if (not (L.t(sh) and (L.length(sh.get("clouds")) > 0))):
		return
	var hard = ((World.get("mapInfo").get("difficulty") == "hard") if L.t(World.get("mapInfo")) else World.get("mapInfo"))
	var __it223 = (World.get("clouds") if L.t(World.get("clouds")) else {})
	for _u in L.ipairs(__it223):
		var c = __it223[_u]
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
		if L.t(pim):
			LG.setColor(1, 1, 1)
			LG.draw(pim, World.get("mapW"), 0, L.div(PI, 2), L.div(World.get("mapH"), pim.getWidth()), L.div(World.get("mapW"), pim.getHeight()))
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

func drawMergedRivers(_x1 = null, _x2 = null, _x3 = null):
	var rivers = World.get("rivers")
	var count = L.length(rivers)
	if (count == 0):
		return
	var links = {}
	for i in range(1, int(count) + 1):
		var a = rivers.get(i)
		for j in range((i + 1), int(count) + 1):
			var b = rivers.get(j)
			var dx = (b.get("x") - a.get("x"))
			var dy = (b.get("y") - a.get("y"))
			if (((dx * dx) + (dy * dy)) <= (96 * 96)):
				L.tinsert(links, {1: a.get("x"), 2: a.get("y"), 3: b.get("x"), 4: b.get("y")})
	LG.setColor(0.63, 0.88, 0.96, 0.92)
	LG.setLineWidth(74)
	for _u in L.ipairs(links):
		var lk = links[_u]
		LG.line(lk.get(1), lk.get(2), lk.get(3), lk.get(4))
	for i_2 in range(1, int(count) + 1):
		var rv = rivers.get(i_2)
		LG.ellipse("fill", rv.get("x"), rv.get("y"), 56, 40)
	LG.setColor(0.19, 0.5, 0.87, 1.0)
	LG.setLineWidth(64)
	for _u_2 in L.ipairs(links):
		var lk_2 = links[_u_2]
		LG.line(lk_2.get(1), lk_2.get(2), lk_2.get(3), lk_2.get(4))
	for i_3 in range(1, int(count) + 1):
		var rv_2 = rivers.get(i_3)
		LG.ellipse("fill", rv_2.get("x"), rv_2.get("y"), 51, 35)
	LG.setColor(0.33, 0.61, 0.98, 1.0)
	LG.setLineWidth(36)
	for _u_3 in L.ipairs(links):
		var lk_3 = links[_u_3]
		LG.line(lk_3.get(1), lk_3.get(2), lk_3.get(3), lk_3.get(4))
	for i_4 in range(1, int(count) + 1):
		var rv_3 = rivers.get(i_4)
		LG.ellipse("fill", rv_3.get("x"), rv_3.get("y"), 35, 22)
	var t = LOV.timer_getTime()
	LG.setColor(0.81, 0.94, 0.94, 0.36)
	LG.setLineWidth(2)
	for i_5 in range(1, int(count) + 1):
		var rv_4 = rivers.get(i_5)
		var wave = (sin((((t * 2.4) + (rv_4.get("x") * 0.04)) + (rv_4.get("y") * 0.03))) * 6)
		LG.line(((rv_4.get("x") - 16) + wave), (rv_4.get("y") - 4), ((rv_4.get("x") + 8) + wave), (rv_4.get("y") - 4))
		LG.line(((rv_4.get("x") - 6) - (wave * 0.7)), (rv_4.get("y") + 8), ((rv_4.get("x") + 16) - (wave * 0.7)), (rv_4.get("y") + 8))
	LG.setLineWidth(1)

func drawBuildingHpBar(x = null, y = null, hp = null, maxHp = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(maxHp)) or (maxHp <= 0)):
		return
	y = L.lmax(y, 212)
	var ratio = L.lmax(0, L.div(hp, maxHp))
	LG.setColor(0, 0, 0, 0.75)
	LG.rectangle("fill", (x - 26), (y - 38), 52, 7, 2)
	LG.setColor(0.55, 0.89, 0.42)
	LG.rectangle("fill", (x - 25), (y - 37), (50 * ratio), 5, 2)
	var hs = L.tostring(L.ceil_(hp))
	LG.setColor(0, 0, 0, 0.8)
	LG.printf(hs, (x - 59), (y - 63), L.div(120, 0.75), "center", 0, 0.75, 0.75)
	LG.setColor(1, 1, 1)
	LG.printf(hs, (x - 60), (y - 64), L.div(120, 0.75), "center", 0, 0.75, 0.75)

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

func styleOf(team = null, _x1 = null, _x2 = null, _x3 = null):
	if (team == "blue"):
		return "human"
	return (World.get("mapInfo").get("enemyCastle") if L.t(World.get("mapInfo")) else "wooden")

func drawBuilding(slot = null, team = null, _x1 = null, _x2 = null, _x3 = null):
	var isBlue = (team == "blue")
	var st = getTeamState(team)
	var set = teamSet(team)
	var b = (set.get("buildings").get(L.k(slot.get("building"))) if L.t(set) else set)
	if (L.t(ClashMode.on) and L.t(slot.get("crownTower"))):
		b = (TeamArt.styleBuilding(styleOf(team), "defense_tower") if L.t(TeamArt.styleBuilding(styleOf(team), "defense_tower")) else b)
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
		drawBuildingHpBar(slot.get("x"), (top + 30), slot.get("hp"), slot.get("maxHp"))
		if (not L.t(drawProdBadges(slot, team, st, (top + ((bottom - top) * 0.42))))):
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
	drawBuildingHpBar(slot.get("x"), slot.get("y"), slot.get("hp"), slot.get("maxHp"))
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
	var __it224 = (World.get("summonFx") if L.t(World.get("summonFx")) else {})
	for _u in L.ipairs(__it224):
		var e = __it224[_u]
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
		var sc = TeamArt.kindScale(kind)
		var lift = ((18 + (sin(((LOV.timer_getTime() * 4) + u.get("bobOffset"))) * 3)) if L.t(u.get("isAir")) else 0)
		var M = TeamArt.SIZE_MULT
		lift = (lift * M)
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
		if (u.get("trait") == "king"):
			var tc = teamRGB(u.get("team"))
			LG.setColor(tc.get(1), tc.get(2), tc.get(3), 0.9)
			LG.setLineWidth(3)
			LG.ellipse("line", u.get("x"), (u.get("y") + 14), ((24 * M) * hv), ((8 * M) * hv))
			LG.setLineWidth(1)
		var anim = null
		var prog = null
		if (((u.get("castAnimT") if L.t(u.get("castAnimT")) else 0) > 0) and L.t(spr.get("cast"))):
			var __a225 = spr.get("cast")
			var __a226 = (1 - L.div(u.get("castAnimT"), (u.get("castAnimDur") if L.t(u.get("castAnimDur")) else 0.9)))
			anim = __a225
			prog = __a226
		elif (((u.get("atkAnimT") if L.t(u.get("atkAnimT")) else 0) > 0) and L.t(spr.get("attack"))):
			var __a227 = spr.get("attack")
			var __a228 = (1 - L.div(u.get("atkAnimT"), (u.get("atkAnimDur") if L.t(u.get("atkAnimDur")) else 0.4)))
			anim = __a227
			prog = __a228
		elif (((u.get("movedT") if L.t(u.get("movedT")) else 0) > 0) and L.t(spr.get("run"))):
			anim = spr.get("run")
			if (u.get("type") == "PetPuppy"):
				var nowT = LOV.timer_getTime()
				if (nowT > (u.get("dustT") if L.t(u.get("dustT")) else 0)):
					u["dustT"] = (nowT + 0.22)
					spawnSpriteFx("dust", (u.get("x") - ((u.get("facing") if L.t(u.get("facing")) else 1) * 26)), (u.get("y") + 12), 0.32, 0.4)
		elif (((kind == "catapult") and L.t(spr.get("load"))) and ((u.get("atkTimer") if L.t(u.get("atkTimer")) else 0) > 0)):
			var __a229 = spr.get("load")
			var __a230 = L.lmax(0, L.lmin(1, (1 - L.div(u.get("atkTimer"), L.lmax(0.1, u.get("atkSpeed"))))))
			anim = __a229
			prog = __a230
		else:
			anim = (spr.get("idle") if L.t(spr.get("idle")) else spr.get("run"))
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
		TeamArt.drawAnim(anim, u.get("x"), ((u.get("y") + 14) - lift), (u.get("facing") if L.t(u.get("facing")) else 1), sc, (LOV.timer_getTime() + u.get("bobOffset")), (11 if (anim == spr.get("run")) else 8), prog, ymul)
		if ((u.get("hitT") if L.t(u.get("hitT")) else 0) > 0):
			LG.setBlendMode("add")
			LG.setColor(1, 1, 1, (L.lmin(1, L.div(u.get("hitT"), 0.14)) * 0.9))
			TeamArt.drawAnim(anim, u.get("x"), ((u.get("y") + 14) - lift), (u.get("facing") if L.t(u.get("facing")) else 1), sc, (LOV.timer_getTime() + u.get("bobOffset")), (11 if (anim == spr.get("run")) else 8), prog)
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
		if (u.get("petLv") > 0):
			if (u.get("type") == "PetPuppy"):
				drawPetHearts(u.get("x"), ((((u.get("y") + 14) - lift) - bodyH) - 36), u.get("bobOffset"))
			drawPetBadge(u.get("x"), ((((u.get("y") + 14) - lift) - bodyH) - 22), u.get("petLv"), u.get("color"))
		return
	var isGriffin = (u.get("type") == "RoyalGriffin")
	var bob = (sin(((LOV.timer_getTime() * (9 if L.t(isGriffin) else 6)) + u.get("bobOffset"))) * (4 if L.t(isGriffin) else 2))
	var scale = (1.35 if (u.get("type") == "GrandMaster") else (1.22 if L.t(isGriffin) else 1.0))
	var c = teamRGB(u.get("team"))
	LG.setColor(c.get(1), c.get(2), c.get(3), 0.75)
	LG.ellipse("fill", u.get("x"), (u.get("y") + ((20 if L.t(isGriffin) else 13) * scale)), (14 * scale), (6 * scale))
	var drawY = ((u.get("y") - (8 if L.t(isGriffin) else 0)) + bob)
	LG.setColor(u.get("color").get(1), u.get("color").get(2), u.get("color").get(3))
	LG.rectangle("fill", (u.get("x") - (10 * scale)), (drawY - (8 * scale)), (20 * scale), (18 * scale), 5)
	LG.setColor(0.99, 0.84, 0.65)
	LG.circle("fill", u.get("x"), (drawY - (14 * scale)), (7 * scale))
	LG.setColor(0.1, 0.11, 0.17)
	LG.printf((u.get("mark") if L.t(u.get("mark")) else "?"), (u.get("x") - 16), (drawY - (7 * scale)), 32, "center")
	drawUnitHpBar(u, u.get("x"), (drawY - (28 * scale)))

func drawPetHearts(x = null, y = null, seed_ = null, _x1 = null, _x2 = null, _x3 = null):
	var t = (LOV.timer_getTime() + (seed_ if L.t(seed_) else 0))
	for k in range(0, int(1) + 1):
		var ph = L.mod(((t * 0.45) + (k * 0.5)), 1)
		if (ph < 0.7):
			var a = (L.div(ph, 0.15) if (ph < 0.15) else (1 - L.div((ph - 0.15), 0.55)))
			var hx = ((x + ((-14) if (k == 0) else 14)) + (sin(((t * 3) + k)) * 3))
			var hy = (y - (ph * 34))
			var r = 5
			LG.setColor(0.95, 0.42, 0.44, a)
			LG.circle("fill", (hx - (r * 0.55)), hy, r)
			LG.circle("fill", (hx + (r * 0.55)), hy, r)
			LG.polygon("fill", (hx - (r * 1.45)), (hy + 1.5), (hx + (r * 1.45)), (hy + 1.5), hx, (hy + (r * 2.1)))
			LG.setColor(1, 1, 1, (a * 0.6))
			LG.circle("fill", (hx - (r * 0.7)), (hy - 1.5), 1.6)

func drawPetBadge(x = null, y = null, lv = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.55)
	LG.rectangle("fill", (x - 19), (y - 9), 38, 18, 8)
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.rectangle("line", (x - 19), (y - 9), 38, 18, 8)
	var f = LG.getFont()
	LG.setColor(1, 1, 1)
	LG.lprint(("Lv" + L.tostring(lv)), (x - (f.getWidth(("Lv" + L.tostring(lv))) * 0.36)), (y - (f.getHeight() * 0.36)), 0, 0.72, 0.72)

func drawPetVis(_x1 = null, _x2 = null, _x3 = null):
	var pv = World.get("petVis")
	var pp = World.get("petPillar")
	if L.t(pp):
		var a = (1 - L.div(pp.get("t"), 1.4))
		var c = (pp.get("color") if L.t(pp.get("color")) else {1: 1.0, 2: 0.88, 3: 0.42})
		LG.setBlendMode("add")
		LG.setColor(c.get(1), c.get(2), c.get(3), (0.55 * a))
		LG.rectangle("fill", ((pp.get("x") - (26 * a)) - 6), (pp.get("y") - 420), (((26 * a) + 6) * 2), (420 + 10))
		LG.setColor(1.0, 1.0, 0.89, (0.7 * a))
		LG.rectangle("fill", ((pp.get("x") - (8 * a)) - 2), (pp.get("y") - 420), (((8 * a) + 2) * 2), (420 + 10))
		LG.ellipse("fill", pp.get("x"), (pp.get("y") + 10), (60 * (1.2 - (a * 0.4))), (18 * (1.2 - (a * 0.4))))
		LG.setBlendMode("alpha")
	if (not L.t(pv)):
		return
	if L.t(pv.get("l10")):
		if ((not L.t(pv.get("l10Alive"))) and (World.get("gamePhase") == "battle")):
			var left = (getTeamState("blue").get("petTimer") if L.t(getTeamState("blue").get("petTimer")) else 0)
			if (left > 0):
				var bp = World.get("blueBasePos")
				var x = (bp.get("x") + 70)
				var y = (bp.get("y") - 96)
				LG.setColor(0, 0, 0, 0.6)
				LG.circle("fill", x, y, 22)
				LG.setColor(pv.get("color").get(1), pv.get("color").get(2), pv.get("color").get(3))
				LG.setLineWidth(4)
				LG.arc("line", "open", x, y, 20, L.div((-PI), 2), (L.div((-PI), 2) + ((PI * 2) * (1 - L.div(left, 20)))))
				LG.setLineWidth(1)
				LG.setColor(1, 1, 1)
				LG.printf(L.tostring(L.ceil_(left)), (x - 22), (y - L.div(LG.getFont().getHeight(), 2)), 44, "center")
		return
	var set = teamSet("blue")
	var spr = (set.get("units").get(L.k(PET_KIND.get(L.k(pv.get("id"))))) if L.t(set) else set)
	var t = LOV.timer_getTime()
	var fly = (pv.get("id") == "owl")
	var drop = ((L.div(pv.get("enterT"), 1.3) * 160) if (pv.get("enterT") > 0) else 0)
	var lift = (((34 + (sin(((t * 4) + pv.get("bob"))) * 4)) if L.t(fly) else 0) + drop)
	var sc = (0.62 + (0.03 * L.lmin(9, pv.get("lv"))))
	LG.setColor(0, 0, 0, 0.22)
	LG.ellipse("fill", pv.get("x"), (pv.get("y") + 14), (30 if (pv.get("id") == "puppy") else 11), 3.5)
	if (pv.get("enterT") > 0):
		var a_2 = L.div(pv.get("enterT"), 1.3)
		LG.setColor(pv.get("color").get(1), pv.get("color").get(2), pv.get("color").get(3), (0.6 * a_2))
		LG.setLineWidth(3)
		LG.ellipse("line", pv.get("x"), (pv.get("y") + 14), (40 * (1.4 - a_2)), (14 * (1.4 - a_2)))
		LG.setLineWidth(1)
	var top = (((pv.get("y") + 14) - lift) - 40)
	if L.t(spr):
		var anim = ((spr.get("run") if ((pv.get("movedT") if L.t(pv.get("movedT")) else 0) > 0) else spr.get("idle")) if L.t((spr.get("run") if ((pv.get("movedT") if L.t(pv.get("movedT")) else 0) > 0) else spr.get("idle"))) else spr.get("run"))
		LG.setColor(1, 1, 1)
		TeamArt.drawAnim(anim, pv.get("x"), ((pv.get("y") + 14) - lift), pv.get("facing"), (sc * TeamArt.kindScale(PET_KIND.get(L.k(pv.get("id"))))), (t + pv.get("bob")), (11 if (anim == spr.get("run")) else 7))
		top = (((pv.get("y") + 14) - lift) - ((((spr.get("idle").get("size") if L.t(spr.get("idle")) else 192) * (0.5 if (pv.get("id") == "puppy") else 0.36)) * sc) * TeamArt.kindScale(PET_KIND.get(L.k(pv.get("id"))))))
	else:
		LG.setColor(pv.get("color").get(1), pv.get("color").get(2), pv.get("color").get(3))
		LG.circle("fill", pv.get("x"), ((pv.get("y") + 4) - lift), 9)
	if (pv.get("id") == "puppy"):
		drawPetHearts(pv.get("x"), (top - 18), pv.get("bob"))
	drawPetBadge(pv.get("x"), (top - 4), pv.get("lv"), pv.get("color"))

func drawBaseHpBar(x = null, y = null, hp = null, isBlue = null, _x1 = null, _x2 = null, _x3 = null):
	var team = ("blue" if L.t(isBlue) else "red")
	var maxHp = baseMax(team)
	var ratio = L.lmax(0, L.lmin(1, L.div(hp, maxHp)))
	var c = teamRGB(team)
	var bw = 128
	var bh = 11
	var bx = (x - L.div(bw, 2))
	var by = (y + 50)
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", (bx - 1), (by + 2), (bw + 2), (bh + 1), 5)
	LG.setColor(0.1, 0.08, 0.13, 0.85)
	LG.rectangle("fill", (bx - 2), (by - 2), (bw + 4), (bh + 4), 6)
	if (ratio > 0):
		LG.setColor((c.get(1) * 0.85), (c.get(2) * 0.85), (c.get(3) * 0.85))
		LG.rectangle("fill", bx, by, L.lmax(bh, (bw * ratio)), bh, 4)
		LG.setColor(1, 1, 1, 0.25)
		LG.rectangle("fill", (bx + 2), (by + 1), L.lmax(0, ((bw * ratio) - 4)), 3, 2)

func baseWorkerInfo(team = null, _x1 = null, _x2 = null, _x3 = null):
	var __m = getWorkerCurrentAndTotal(team)
	var alive = __m[0] if __m.size() > 0 else null
	var total = __m[1] if __m.size() > 1 else null
	var queue = getWorkerQueue(team)
	var cap = total
	var ratio = 0
	var producing = false
	if (L.length(queue) > 0):
		producing = true
		ratio = (1 - L.div(queue.get(1), L.lmax(0.01, World.get("WORKER_RESPAWN_DELAY"))))
	elif (L.t(World.get("spawnEnabled")) and ((alive + L.length(queue)) < World.get("INITIAL_AUTO_WORKERS"))):
		producing = true
		cap = L.lmin(maxWorkers(team), L.lmax(total, World.get("INITIAL_AUTO_WORKERS")))
		var tm = (World.get("blueWorkerProduceTimer") if (team == "blue") else World.get("redWorkerProduceTimer"))
		ratio = (1 - L.div((tm if L.t(tm) else 0), L.lmax(0.01, World.get("WORKER_AUTO_PRODUCE_INTERVAL"))))
	return [alive, cap, L.lmax(0, L.lmin(1, ratio)), producing]

func drawBaseWorkerBadge(team = null, cx = null, cy = null, _x1 = null, _x2 = null, _x3 = null):
	if ((team != "blue") or L.t(ClashMode.on)):
		return
	var __m = baseWorkerInfo(team)
	var alive = __m[0] if __m.size() > 0 else null
	var cap = __m[1] if __m.size() > 1 else null
	var ratio = __m[2] if __m.size() > 2 else null
	var producing = __m[3] if __m.size() > 3 else null
	var R = 17
	var full = ((alive >= cap) and (not L.t(producing)))
	var tc = teamRGB(team)
	LG.setColor(0, 0, 0, 0.35)
	LG.circle("fill", (cx + 2), (cy + 3), (R + 4))
	LG.setColor(0.12, 0.12, 0.2, 0.95)
	LG.circle("fill", cx, cy, (R + 3))
	LG.setColor((tc.get(1) * 0.55), (tc.get(2) * 0.55), (tc.get(3) * 0.55), 1)
	LG.circle("fill", cx, cy, (R - 2))
	var set = teamSet(team)
	var pawn = (set.get("units").get("pawn") if L.t(set) else set)
	var a = ((pawn.get("idle") if L.t(pawn.get("idle")) else pawn.get("run")) if L.t(pawn) else pawn)
	if L.t(a):
		var key = teamColor(team)
		var q = pawnFaceQuads.get(L.k(key))
		if (not L.t(q)):
			var __m_2 = a.get("img").getDimensions()
			var iw = __m_2[0] if __m_2.size() > 0 else null
			var ih = __m_2[1] if __m_2.size() > 1 else null
			q = LG.newQuad(66, 70, 58, 58, iw, ih)
			pawnFaceQuads[L.k(key)] = q
		if L.t(full):
			LG.setColor(1, 1, 1)
		else:
			LG.setColor(0.78, 0.77, 0.8)
		var k = L.div(((R * 2) - 4), 58)
		LG.draw(a.get("img"), q, cx, cy, 0, k, k, 29, 29)
	LG.setLineWidth(4)
	LG.setColor(0, 0, 0, 0.55)
	LG.circle("line", cx, cy, (R + 1))
	if L.t(full):
		LG.setColor(0.99, 0.82, 0.34)
		LG.circle("line", cx, cy, (R + 1))
	elif (ratio > 0.01):
		LG.setColor(0.6, 0.93, 0.44)
		LG.arc("line", cx, cy, (R + 1), L.div((-PI), 2), (L.div((-PI), 2) + ((ratio * PI) * 2)))
	LG.setLineWidth(1)
	var fh = LG.getFont().getHeight()
	var txt = (L.tostring(alive) + "/" + L.tostring(cap))
	var sc = 0.85
	var ty = ((cy + R) - ((fh * sc) * 0.45))
	LG.setColor(0, 0, 0, 0.85)
	for ox in L.irange((-2), 2, 2):
		for oy in L.irange((-2), 2, 2):
			if ((ox != 0) or (oy != 0)):
				LG.printf(txt, ((cx - 40) + ox), (ty + oy), L.div(80, sc), "center", 0, sc, sc)
	if L.t(full):
		LG.setColor(1.0, 0.88, 0.41)
	else:
		LG.setColor(1, 1, 1)
	LG.printf(txt, (cx - 40), ty, L.div(80, sc), "center", 0, sc, sc)

func drawBase(team = null, _x1 = null, _x2 = null, _x3 = null):
	var pos = (World.get("blueBasePos") if (team == "blue") else World.get("redBasePos"))
	var hp = (World.get("blueBaseHp") if (team == "blue") else World.get("redBaseHp"))
	var set = teamSet(team)
	var b = (set.get("buildings").get("base") if L.t(set) else set)
	if L.t(ClashMode.on):
		b = (TeamArt.styleBuilding(styleOf(team), "base") if L.t(TeamArt.styleBuilding(styleOf(team), "base")) else b)
	LG.setColor(1, 1, 1)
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
		drawBaseWorkerBadge(team, pos.get("x"), (top + ((bottom - top) * 0.42)))
	else:
		var img = (Assets.get("baseBlue") if (team == "blue") else Assets.get("baseRed"))
		if L.t(img):
			LG.draw(img, pos.get("x"), pos.get("y"), 0, 0.55, 0.55, L.div(img.getWidth(), 2), L.div(img.getHeight(), 2))
		drawBaseWorkerBadge(team, pos.get("x"), (pos.get("y") - 30))
	drawBaseHpBar(pos.get("x"), pos.get("y"), hp, (team == "blue"))

func drawProjectilesAndFx(_x1 = null, _x2 = null, _x3 = null):
	var sh = TeamArt.shared()
	var __it231 = (World.get("projectiles") if L.t(World.get("projectiles")) else {})
	for _u in L.ipairs(__it231):
		var p = __it231[_u]
		var t = L.lmin(1, L.div(p.get("t"), p.get("dur")))
		var x = (p.get("x1") + ((p.get("x2") - p.get("x1")) * t))
		var arc = (70 if (p.get("kind") == "stone") else (8 if (L.ssub(p.get("kind"), 1, 2) == "p_") else 18))
		var y = ((p.get("y1") + ((p.get("y2") - p.get("y1")) * t)) - (sin((t * PI)) * arc))
		LG.setColor(1, 1, 1)
		if (((p.get("kind") == "arrow") and L.t(sh)) and L.t(sh.get("arrow"))):
			var dy = ((p.get("y2") - p.get("y1")) - ((cos((t * PI)) * PI) * arc))
			var ang = atan2(dy, (p.get("x2") - p.get("x1")))
			LG.draw(sh.get("arrow"), x, y, ang, 0.5, 0.5, 32, 32)
		elif ((L.t(sh) and L.t(sh.get("proj"))) and L.t(sh.get("proj").get(L.k(p.get("kind"))))):
			var im = sh.get("proj").get(L.k(p.get("kind")))
			var ang_2 = atan2((p.get("y2") - p.get("y1")), (p.get("x2") - p.get("x1")))
			if (p.get("kind") == "p_wind"):
				ang_2 = (p.get("t") * 18)
			if (p.get("kind") == "p_arcane"):
				LG.setColor(0.81, 0.58, 1.0)
			var k = L.div(54, L.lmax(im.getWidth(), im.getHeight()))
			LG.setBlendMode("add")
			if L.t(p.get("tint")):
				LG.setColor(p.get("tint").get(1), p.get("tint").get(2), p.get("tint").get(3), 0.55)
			else:
				LG.setColor(1, 1, 1, 0.35)
			LG.draw(im, x, y, ang_2, (k * 1.35), (k * 1.35), L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
			LG.setBlendMode("alpha")
			if L.t(p.get("tint")):
				LG.setColor(p.get("tint").get(1), p.get("tint").get(2), p.get("tint").get(3))
			elif (p.get("kind") == "p_arcane"):
				LG.setColor(0.81, 0.58, 1.0)
			else:
				LG.setColor(1, 1, 1)
			LG.draw(im, x, y, ang_2, k, k, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
		elif (((p.get("kind") == "stone") and L.t(sh)) and L.t(sh.get("stone"))):
			var idx = (L.mod(L.floor_((p.get("t") * 12)), L.length(sh.get("stone").get("quads"))) + 1)
			LG.draw(sh.get("stone").get("img"), sh.get("stone").get("quads").get(L.k(idx)), x, y, 0, 0.35, 0.35, L.div(sh.get("stone").get("size"), 2), L.div(sh.get("stone").get("size"), 2))
		else:
			LG.setColor(0.97, 0.91, 0.63)
			LG.circle("fill", x, y, 3)
	var __it232 = (World.get("spriteFx") if L.t(World.get("spriteFx")) else {})
	for _u_2 in L.ipairs(__it232):
		var e = __it232[_u_2]
		var a = (sh.get("fx").get(L.k(e.get("kind"))) if L.t(sh) else sh)
		if (L.t(a) and (e.get("t") >= 0)):
			LG.setColor(1, 1, 1, (e.get("alpha") if L.t(e.get("alpha")) else 1))
			var n = L.length(a.get("quads"))
			var idx_2 = L.lmin(n, (L.floor_((L.div(e.get("t"), e.get("dur")) * n)) + 1))
			LG.draw(a.get("img"), a.get("quads").get(L.k(idx_2)), e.get("x"), e.get("y"), 0, e.get("scale"), e.get("scale"), L.div(a.get("size"), 2), L.div(a.get("size"), 2))
	drawCritFx(sh)

func drawHeroFromArt(hObj = null, isBlue = null, art = null, _x1 = null, _x2 = null, _x3 = null):
	var rows = art.get("rows")
	var isDying = (((World.get("heroDeathAnim").get("team") == "blue") if L.t(isBlue) else ((not L.t(isBlue)) and (World.get("heroDeathAnim").get("team") == "red"))) if L.t(World.get("heroDeathAnim").get("active")) else World.get("heroDeathAnim").get("active"))
	var isDead = (((World.get("winner") == "RED") if L.t(isBlue) else ((not L.t(isBlue)) and (World.get("winner") == "BLUE"))) if (World.get("gamePhase") == "gameover") else (World.get("gamePhase") == "gameover"))
	var row = null
	var idx = null
	if ((L.t(isDying) or L.t(isDead)) and L.t(rows.get(4))):
		var p = (1 if L.t(isDead) else L.lmin(1, L.div(World.get("heroDeathAnim").get("timer"), World.get("heroDeathAnim").get("duration"))))
		var __a233 = 4
		var __a234 = L.lmin(6, (L.floor_((p * 6)) + 1))
		row = __a233
		idx = __a234
		if ((idx >= 6) and L.t(isDead)):
			return
	elif ((L.t(hObj.get("castTimer")) and (hObj.get("castTimer") > 0)) and L.t(rows.get(3))):
		var __a235 = 3
		var __a236 = L.lmin(6, (L.floor_(((1 - L.div(hObj.get("castTimer"), 0.6)) * 6)) + 1))
		row = __a235
		idx = __a236
	elif (L.t(hObj.get("isMoving")) and L.t(rows.get(2))):
		var __a237 = 2
		var __a238 = Assets.get("currentFrame")
		row = __a237
		idx = __a238
	else:
		var __a239 = 1
		var __a240 = (L.mod(L.floor_(L.div((Assets.get("idleTimer") if L.t(Assets.get("idleTimer")) else 0), 0.14)), 6) + 1)
		row = __a239
		idx = __a240
	var quad = (rows.get(L.k(row)).get(L.k(idx)) if L.t(rows.get(L.k(row))) else rows.get(1).get(1))
	var __m = quad.getViewport()
	var _u = __m[0] if __m.size() > 0 else null
	var _u_2 = __m[1] if __m.size() > 1 else null
	var fw = __m[2] if __m.size() > 2 else null
	var fh = __m[3] if __m.size() > 3 else null
	if L.t(isBlue):
		LG.setColor(1, 1, 1)
	else:
		LG.setColor(1.0, 0.55, 0.45)
	LG.draw(art.get("sheet"), quad, hObj.get("x"), hObj.get("y"), 0, (hObj.get("facing") * 0.7), 0.7, L.div(fw, 2), L.div(fh, 2))
	LG.setColor((0.6 if L.t(isBlue) else 1), (0.95 if L.t(isBlue) else 0.65), (1 if L.t(isBlue) else 0.65))
	LG.printf((L.tostring(("영웅 Lv." if L.t(isBlue) else "적 영웅 Lv.")) + L.tostring(hObj.get("level"))), (hObj.get("x") - 40), (hObj.get("y") - 46), 80, "center")

func drawHeroAsKing(hObj = null, isBlue = null, _x1 = null, _x2 = null, _x3 = null):
	var team = ("blue" if L.t(isBlue) else "red")
	var set = teamSet(team)
	var k = (set.get("units").get("king") if L.t(set) else set)
	if (not (L.t(k) and L.t(k.get("idle")))):
		return false
	var isDying = ((World.get("heroDeathAnim").get("team") == team) if L.t(World.get("heroDeathAnim").get("active")) else World.get("heroDeathAnim").get("active"))
	var isDead = (((World.get("winner") == "RED") if L.t(isBlue) else ((not L.t(isBlue)) and (World.get("winner") == "BLUE"))) if (World.get("gamePhase") == "gameover") else (World.get("gamePhase") == "gameover"))
	if L.t(isDead):
		return true
	var sc = TeamArt.kindScale("king")
	var footY = (hObj.get("y") + 26)
	var M = TeamArt.SIZE_MULT
	LG.setColor(0, 0, 0, 0.25)
	LG.ellipse("fill", hObj.get("x"), footY, (18 * M), (6 * M))
	var c = teamRGB(team)
	LG.setColor(c.get(1), c.get(2), c.get(3), 0.35)
	LG.ellipse("line", hObj.get("x"), footY, (22 * M), (8 * M))
	if L.t(isDying):
		var p = L.lmin(1, L.div(World.get("heroDeathAnim").get("timer"), World.get("heroDeathAnim").get("duration")))
		var q = k.get("idle").get("quads").get(1)
		LG.setColor(1, 1, 1, (1 - p))
		LG.draw(k.get("idle").get("img"), q, hObj.get("x"), footY, L.div(((((-1) if L.t(isBlue) else 1) * p) * PI), 2), ((hObj.get("facing") if L.t(hObj.get("facing")) else 1) * sc), sc, L.div(k.get("idle").get("size"), 2), k.get("idle").get("footY"))
	else:
		LG.setColor(1, 1, 1)
		if ((L.t(hObj.get("castTimer")) and (hObj.get("castTimer") > 0)) and L.t(k.get("attack"))):
			TeamArt.drawAnim(k.get("attack"), hObj.get("x"), footY, (hObj.get("facing") if L.t(hObj.get("facing")) else 1), sc, null, null, (1 - L.div(hObj.get("castTimer"), 0.6)))
		elif (L.t(hObj.get("isMoving")) and L.t(k.get("run"))):
			TeamArt.drawAnim(k.get("run"), hObj.get("x"), footY, (hObj.get("facing") if L.t(hObj.get("facing")) else 1), sc, LOV.timer_getTime(), 11)
		else:
			TeamArt.drawAnim(k.get("idle"), hObj.get("x"), footY, (hObj.get("facing") if L.t(hObj.get("facing")) else 1), sc, LOV.timer_getTime(), 8)
	var labelY = ((footY - (((k.get("idle").get("footY") if L.t(k.get("idle").get("footY")) else (k.get("idle").get("size") * 0.7)) * sc) * 0.62)) - 18)
	LG.setColor(0, 0, 0, 0.55)
	LG.rectangle("fill", (hObj.get("x") - 40), labelY, 80, 16, 4)
	LG.setColor(((c.get(1) * 0.5) + 0.5), ((c.get(2) * 0.5) + 0.5), ((c.get(3) * 0.5) + 0.5))
	LG.printf((L.tostring(("영웅 Lv." if L.t(isBlue) else "적 영웅 Lv.")) + L.tostring(hObj.get("level"))), (hObj.get("x") - 40), (labelY + 1), 80, "center")
	return true

func drawHeroEntity(hObj = null, isBlue = null, frameQuad = null, _x1 = null, _x2 = null, _x3 = null):
	var heroId = ((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human") if L.t(isBlue) else (World.get("redHeroId") if L.t(World.get("redHeroId")) else "human"))
	if L.t(drawHeroAsKing(hObj, isBlue)):
		return
	var art = (Assets.get("heroArt").get(L.k(heroId)) if L.t(Assets.get("heroArt")) else Assets.get("heroArt"))
	if (((L.t(art) and L.t(art.get("sheet"))) and L.t(art.get("rows"))) and L.t(art.get("rows").get(1))):
		drawHeroFromArt(hObj, isBlue, art)
		return
	if ((not L.t(Assets.get("spriteSheet"))) or (not L.t(frameQuad))):
		return
	var isDyingThisHero = (((World.get("heroDeathAnim").get("team") == "blue") if L.t(isBlue) else ((not L.t(isBlue)) and (World.get("heroDeathAnim").get("team") == "red"))) if L.t(World.get("heroDeathAnim").get("active")) else World.get("heroDeathAnim").get("active"))
	if (L.t(isDyingThisHero) and (World.get("heroDeathAnim").get("timer") >= World.get("heroDeathAnim").get("duration"))):
		return
	var __m = frameQuad.getViewport()
	var _u = __m[0] if __m.size() > 0 else null
	var _u_2 = __m[1] if __m.size() > 1 else null
	var frameW = __m[2] if __m.size() > 2 else null
	var frameH = __m[3] if __m.size() > 3 else null
	var alpha = 1.0
	var rot = 0
	var scaleY = 0.7
	if L.t(isDyingThisHero):
		var p = L.lmin(1, L.div(World.get("heroDeathAnim").get("timer"), World.get("heroDeathAnim").get("duration")))
		rot = (((-1) if L.t(isBlue) else 1) * L.div((p * PI), 2))
		scaleY = (0.7 * (1 - (p * 0.45)))
		alpha = (1 - p)
	LG.setColor((0.35 if L.t(isBlue) else 1), (0.75 if L.t(isBlue) else 0.45), (1 if L.t(isBlue) else 0.45), (0.35 * alpha))
	LG.ellipse("fill", hObj.get("x"), (hObj.get("y") + 24), 24, 10)
	LG.setColor((1 if L.t(isBlue) else 1), (1 if L.t(isBlue) else 0.55), (1 if L.t(isBlue) else 0.55), alpha)
	LG.draw(Assets.get("spriteSheet"), frameQuad, hObj.get("x"), hObj.get("y"), rot, (hObj.get("facing") * 0.7), scaleY, L.div(frameW, 2), L.div(frameH, 2))
	LG.setColor((0.6 if L.t(isBlue) else 1), (0.95 if L.t(isBlue) else 0.65), (1 if L.t(isBlue) else 0.65), alpha)
	LG.printf((L.tostring(("영웅 Lv." if L.t(isBlue) else "적 영웅 Lv.")) + L.tostring(hObj.get("level"))), (hObj.get("x") - 40), (hObj.get("y") - 46), 80, "center")

func drawHeroShoutBubbles(_x1 = null, _x2 = null, _x3 = null):
	var font = LG.getFont()
	var vsc = (World.get("viewScale") if L.t(World.get("viewScale")) else 1)
	var minY = L.div((100 - (World.get("viewOY") if L.t(World.get("viewOY")) else 0)), vsc)
	var __it241 = World.get("units")
	for _u in L.ipairs(__it241):
		var u = __it241[_u]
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
	var __it242 = World.get("heroShouts")
	for i in L.ipairs(__it242):
		var sh = __it242[i]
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

func hexPoly(cx = null, cy = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	var pts = {}
	for k in range(0, int(5) + 1):
		var a = (L.div(PI, 6) + L.div((k * PI), 3))
		L.tinsert(pts, (cx + (cos(a) * r)))
		L.tinsert(pts, (cy + (sin(a) * r)))
	return pts

func deckSkillState(id = null, _x1 = null, _x2 = null, _x3 = null):
	if (id == "king"):
		var alive = (findKing("blue") != null)
		var cd = (blueState.get("kingChargeTimer") if L.t(blueState.get("kingChargeTimer")) else 0)
		return [L.lmax(0, cd), 18, ((cd <= 0) if L.t(alive) else alive)]
	var sd = ArmyUI.skillById(id)
	var rem = 0
	if (L.t(World.get("deckCd")) and L.t(World.get("deckCd").get(L.k(id)))):
		rem = World.get("deckCd").get(L.k(id))
	return [rem, (sd.get("cd") if L.t(sd) else 1), (rem <= 0)]

func drawHeroSummonBtn(_x1 = null, _x2 = null, _x3 = null):
	if L.t(blueState.get("kingUsed")):
		return
	if (not L.t(blueState.get("heroReady"))):
		var __m = heroBtnPos()
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var r = __m[2] if __m.size() > 2 else null
		var left = L.lmax(0, (HERO_UNLOCK_SEC - (300 - World.get("gameTimer"))))
		LG.setColor(0, 0, 0, 0.45)
		LG.circle("fill", (x + 2), (y + 4), (r + 4))
		LG.setColor(0.45, 0.46, 0.52)
		LG.circle("fill", x, y, (r + 4))
		LobbyUI.drawHeroFace(Account, Account.get("selectedHeroId"), teamColor("blue"), ((x - r) + 6), ((y - r) + 6), ((r * 2) - 12), {1: 0.58, 2: 0.59, 3: 0.64}, 1.05)
		LG.setColor(0, 0, 0, 0.55)
		LG.circle("fill", x, y, (r - 6))
		var ratio = (1 - L.div(left, HERO_UNLOCK_SEC))
		LG.setColor(1.0, 0.84, 0.35)
		LG.setLineWidth(5)
		LG.arc("line", x, y, (r + 4), L.div((-PI), 2), (L.div((-PI), 2) + ((PI * 2) * ratio)))
		LG.setLineWidth(1)
		LG.setColor(1, 1, 1)
		LG.printf(L.format("%d:%02d", [L.floor_(L.div(left, 60)), L.floor_(L.mod(left, 60))]), (x - 50), (y - 15), L.div(100, 1.3), "center", 0, 1.3, 1.3)
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (x - 80), ((y + r) + 8), 160, 28, 8)
		LG.setColor(0.87, 0.86, 0.87)
		LG.printf("영웅 출전 대기", (x - 80), (((y + r) + 22) - L.div((LG.getFont().getHeight() * 0.9), 2)), L.div(160, 0.9), "center", 0, 0.9, 0.9)
		return
	var __m_2 = heroBtnPos()
	var x_2 = __m_2[0] if __m_2.size() > 0 else null
	var y_2 = __m_2[1] if __m_2.size() > 1 else null
	var r_2 = __m_2[2] if __m_2.size() > 2 else null
	var t = LOV.timer_getTime()
	var pulse = (0.5 + (0.5 * sin((t * 5))))
	LG.setColor(1.0, 0.84, 0.35, (0.25 + (0.25 * pulse)))
	LG.circle("fill", x_2, y_2, ((r_2 + 14) + (pulse * 6)))
	LG.setColor(0.38, 0.22, 0.11)
	LG.circle("fill", (x_2 + 2), (y_2 + 4), (r_2 + 4))
	LG.setColor(0.99, 0.82, 0.34)
	LG.circle("fill", x_2, y_2, (r_2 + 4))
	LobbyUI.drawHeroFace(Account, Account.get("selectedHeroId"), teamColor("blue"), ((x_2 - r_2) + 6), ((y_2 - r_2) + 6), ((r_2 * 2) - 12), {1: 1.0, 2: 0.84, 3: 0.35}, 1.05)
	LG.setColor(0, 0, 0, 0.7)
	LG.rectangle("fill", (x_2 - 64), ((y_2 + r_2) + 8), 128, 28, 8)
	LG.setColor(1.0, 0.88, 0.41)
	LG.printf("영웅 출전!", (x_2 - 64), (((y_2 + r_2) + 22) - L.div(LG.getFont().getHeight(), 2)), 128, "center")

func drawDeckSkills(_x1 = null, _x2 = null, _x3 = null):
	drawHeroSummonBtn()
	var __it243 = (World.get("deck") if L.t(World.get("deck")) else {})
	for i in L.ipairs(__it243):
		var id = __it243[i]
		var __m = deckSlotPos(i)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var __m_2 = deckSkillState(id)
		var rem = __m_2[0] if __m_2.size() > 0 else null
		var total = __m_2[1] if __m_2.size() > 1 else null
		var ready = __m_2[2] if __m_2.size() > 2 else null
		var sel = (World.get("aimSkill") == id)
		LG.setColor(0, 0, 0, 0.45)
		LG.polygon("fill", hexPoly((cx + 2), (cy + 4), DECK_R))
		LG.setColor((1 if L.t(sel) else (0.98 if L.t(ready) else 0.45)), (0.95 if L.t(sel) else (0.78 if L.t(ready) else 0.48)), (0.4 if L.t(sel) else (0.25 if L.t(ready) else 0.55)))
		LG.polygon("fill", hexPoly(cx, cy, DECK_R))
		LG.setColor(0.13, 0.13, 0.22)
		LG.polygon("fill", hexPoly(cx, cy, (DECK_R - 8)))
		var ic = ArmyUI.icons.get(L.k(id))
		if L.t(ic):
			if L.t(ready):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.5, 0.5, 0.56)
			var isz = ((DECK_R - 8) * 1.55)
			var k = L.div(isz, ic.getWidth())
			LG.draw(ic, (cx - L.div(isz, 2)), (cy - L.div(isz, 2)), 0, k, k)
		if (not L.t(ready)):
			LG.setColor(0, 0, 0, 0.45)
			LG.polygon("fill", hexPoly(cx, cy, (DECK_R - 8)))
			LG.setColor(1, 1, 1)
			var txt = ("-" if ((id == "king") and (not L.t(findKing("blue")))) else L.tostring(L.ceil_(rem)))
			LG.printf(txt, (cx - 50), (cy - 20), L.div(100, 1.7), "center", 0, 1.7, 1.7)
		elif L.t(ready):
			var p = (0.5 + (0.5 * sin(((LOV.timer_getTime() * 5) + i))))
			LG.setColor(1.0, 0.88, 0.39, (0.15 + (0.2 * p)))
			LG.polygon("fill", hexPoly(cx, cy, (DECK_R - 8)))
		var ratio = (1 if L.t(ready) else L.lmax(0, L.lmin(1, (1 - L.div(rem, L.lmax(0.1, total))))))
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", (cx - 44), ((cy + DECK_R) + 6), 88, 10, 4)
		LG.setColor((1 if L.t(ready) else 0.4), (0.85 if L.t(ready) else 0.75), (0.3 if L.t(ready) else 1))
		LG.rectangle("fill", (cx - 44), ((cy + DECK_R) + 6), (88 * ratio), 10, 4)
		var sd = ArmyUI.skillById(id)
		if L.t(sd):
			var nf = LG.getFont()
			var ns = L.lmin(0.9, L.div(102, L.lmax(1, nf.getWidth(sd.get("name")))))
			LG.setColor(0, 0, 0, 0.6)
			LG.rectangle("fill", (cx - 55), ((cy - DECK_R) - 30), 110, 26, 8)
			LG.setColor(1.0, 0.95, 0.66)
			LG.printf(sd.get("name"), (cx - 55), (((cy - DECK_R) - 17) - L.div((nf.getHeight() * ns), 2)), L.div(110, ns), "center", 0, ns, ns)
	var tip = World.get("skillTip")
	if (L.t(tip) and (tip.get("t") > 0)):
		var sd_2 = ArmyUI.skillById(tip.get("id"))
		if L.t(sd_2):
			var a = L.lmin(1, L.div(tip.get("t"), 0.3))
			var how = ""
			if L.t(AIM_SKILLS.get(L.k(tip.get("id")))):
				how = "\n누른 뒤 전장을 눌러 위치 선택"
			var pw = 450
			var tf = LG.getFont()
			var __m_3 = tf.getWrap((L.tostring(sd_2.get("desc")) + L.tostring(how)), (pw - 32))
			var _u = __m_3[0] if __m_3.size() > 0 else null
			var tl = __m_3[1] if __m_3.size() > 1 else null
			var ph = (56 + (L.length(tl) * tf.getHeight()))
			var ti = 1
			var __it244 = (World.get("deck") if L.t(World.get("deck")) else {})
			for k_2 in L.ipairs(__it244):
				var did = __it244[k_2]
				if (did == tip.get("id")):
					ti = k_2
			var __m_4 = deckSlotPos(ti)
			var _u_2 = __m_4[0] if __m_4.size() > 0 else null
			var tcy = __m_4[1] if __m_4.size() > 1 else null
			var px = (((BattleW - 116) - pw) - 4)
			var py = L.lmax((World.get("VIEW_TOP") + 4), L.lmin((((BattleH - World.get("VIEW_BOTTOM")) - ph) - 4), (tcy - L.div(ph, 2))))
			UI_drawPanel(px, py, pw, ph, 12, {1: 0.08, 2: 0.1, 3: 0.16, 4: (0.94 * a)}, {1: 1.0, 2: 0.78, 3: 0.3, 4: (0.9 * a)}, 1.5)
			LG.setColor(1.0, 0.84, 0.36, a)
			LG.printf(sd_2.get("name"), (px + 16), (py + 12), L.div((pw - 32), 1.15), "left", 0, 1.15, 1.15)
			var cdTxt = ""
			if (L.t(sd_2.get("cd")) and (sd_2.get("cd") > 0)):
				cdTxt = ("재사용 " + L.tostring(sd_2.get("cd")) + "초")
			LG.setColor(0.8, 0.83, 0.88, a)
			LG.printf(cdTxt, (px + 16), (py + 14), (pw - 32), "right")
			LG.setColor(1, 1, 1, a)
			LG.printf((L.tostring(sd_2.get("desc")) + L.tostring(how)), (px + 16), (py + 44), (pw - 32), "left")

func drawHeroSkillIcon(_x1 = null, _x2 = null, _x3 = null):
	var ic = UI.get("heroSkillIcon")
	var x = ic.get("x")
	var y = ic.get("y")
	var s = ic.get("size")
	var ready = (hero.get("skillTimer") <= 0)
	var ratio = (1.0 if L.t(ready) else L.lmax(0, L.lmin(1, (1.0 - L.div(hero.get("skillTimer"), hero.get("skillCd"))))))
	var hovered = ((not L.t(anyModalOpen())) if L.t(UI_isHovered(x, y, s, s, false)) else UI_isHovered(x, y, s, s, false))
	UI_drawPanel(x, y, s, s, 12, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.96}, ({1: 1.0, 2: 0.95, 3: 0.35, 4: 1.0} if L.t(hero.get("targetingMode")) else ({1: 1.0, 2: (0.88 if L.t(hovered) else 0.72), 3: 0.25, 4: 1.0} if L.t(ready) else {1: 0.42, 2: 0.46, 3: 0.56, 4: 0.8})), (3 if (L.t(hero.get("targetingMode")) or (L.t(ready) and L.t(hovered))) else 2))
	if (not L.t(ready)):
		LG.setColor(0.91, 0.61, 0.16, 0.36)
		LG.rectangle("fill", (x + 3), (((y + s) - 3) - ((s - 6) * ratio)), (s - 6), ((s - 6) * ratio), 8)
	var cx = (x + L.div(s, 2))
	var cy = ((y + L.div(s, 2)) - 2)
	var skillArt = (Assets.get("heroArt").get(L.k((Account.get("selectedHeroId") if L.t(Account.get("selectedHeroId")) else "human"))) if L.t(Assets.get("heroArt")) else Assets.get("heroArt"))
	if (L.t(Assets.get("ui")) and L.t(Assets.get("ui").get("skill").get("aoe"))):
		skillArt = {"icon": Assets.get("ui").get("skill").get("aoe")}
	if (L.t(skillArt) and L.t(skillArt.get("icon"))):
		var iw = skillArt.get("icon").getWidth()
		var isz = (s - 8)
		if L.t(ready):
			LG.setColor(1, 1, 1)
		else:
			LG.setColor(0.54, 0.54, 0.6)
		LG.draw(skillArt.get("icon"), (x + 4), (y + 4), 0, L.div(isz, iw), L.div(isz, iw))
		if L.t(ready):
			var pulse = (0.1 + (0.1 * sin((LOV.timer_getTime() * 5))))
			LG.setColor(1.0, 0.84, 0.36, pulse)
			LG.rectangle("fill", (x + 4), (y + 4), isz, isz, 6)
	else:
		if L.t(ready):
			var pulse_2 = (0.2 + (0.12 * sin((LOV.timer_getTime() * 5))))
			LG.setColor(0.99, 0.71, 0.23, pulse_2)
			LG.circle("fill", cx, cy, 23)
		LG.setColor(((1.0 if L.t(hero.get("targetingMode")) else 0.98) if L.t(ready) else 0.38), ((0.9 if L.t(hero.get("targetingMode")) else 0.62) if L.t(ready) else 0.4), (0.2 if L.t(ready) else 0.48))
		LG.circle("fill", cx, cy, 17)
		LG.setColor(1, 1, 1, (0.35 if L.t(ready) else 0.12))
		LG.circle("fill", (cx - 4), (cy - 5), 6)
		LG.setColor(0.1, 0.06, 0.09)
		LG.printf("광역", x, (cy - 8), s, "center")
	if (not L.t(ready)):
		LG.setColor(0, 0, 0, 0.55)
		LG.rectangle("fill", (x + 2), (y + 2), (s - 4), (s - 4), 10)
		LG.setColor(1.0, 0.89, 0.41)
		LG.printf(L.format("%.1fs", [hero.get("skillTimer")]), x, ((y + L.div(s, 2)) + 7), s, "center")
	else:
		LG.setColor(0, 0, 0, 0.65)
		LG.rectangle("fill", (x - 6), ((y + s) + 4), (s + 12), 18, 5)
		LG.setColor(1.0, 0.94, 0.61)
		LG.printf(("위치선택" if L.t(hero.get("targetingMode")) else "광역 마법"), (x - 6), ((y + s) + 5), (s + 12), "center")
	var king = findKing("blue")
	if L.t(king):
		var kc = UI.get("kingSkillIcon")
		var kx = kc.get("x")
		var ky = kc.get("y")
		var ks = kc.get("size")
		var cd = blueState.get("kingChargeTimer")
		UI_drawPanel(kx, ky, ks, ks, 12, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.96}, ({1: 1.0, 2: 0.82, 3: 0.3, 4: 1} if (cd <= 0) else {1: 0.42, 2: 0.46, 3: 0.56, 4: 0.8}), 2)
		var kim = ((LobbyUI.heroFaceImage(Account.get("selectedHeroId")) if L.t(LobbyUI.heroFaceImage(Account.get("selectedHeroId"))) else (Assets.get("ui").get("skill").get("king") if L.t(Assets.get("ui")) else Assets.get("ui"))) if L.t((LobbyUI.heroFaceImage(Account.get("selectedHeroId")) if L.t(LobbyUI.heroFaceImage(Account.get("selectedHeroId"))) else (Assets.get("ui").get("skill").get("king") if L.t(Assets.get("ui")) else Assets.get("ui")))) else (teamSet("blue").get("avatar") if L.t(teamSet("blue")) else teamSet("blue")))
		if L.t(kim):
			if (cd <= 0):
				LG.setColor(1, 1, 1)
			else:
				LG.setColor(0.5, 0.5, 0.56)
			LG.draw(kim, (kx + 4), (ky + 4), 0, L.div((ks - 8), kim.getWidth()), L.div((ks - 8), kim.getHeight()))
		if (cd > 0):
			LG.setColor(1.0, 0.89, 0.41)
			LG.printf(L.format("%.0fs", [cd]), kx, ((ky + L.div(ks, 2)) - 8), ks, "center")
		LG.setColor(0, 0, 0, 0.65)
		LG.rectangle("fill", (kx - 6), ((ky + ks) + 4), (ks + 12), 18, 5)
		LG.setColor(1.0, 0.88, 0.42)
		LG.printf("영웅의 돌격", (kx - 6), ((ky + ks) + 5), (ks + 12), "center")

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
	if ((art == "King") and L.t(set.get("avatar"))):
		LG.draw(set.get("avatar"), x, y, 0, L.div(size, set.get("avatar").getWidth()), L.div(size, set.get("avatar").getHeight()))
		return true
	if (art == "Special2"):
		var sh = TeamArt.shared()
		var av = (sh.get("catapultAvatar").get(L.k((TeamArt.AVATAR_INDEX.get(L.k(teamColor("blue"))) if L.t(TeamArt.AVATAR_INDEX.get(L.k(teamColor("blue")))) else 1))) if (L.t(sh) and L.t(sh.get("catapultAvatar"))) else (sh.get("catapultAvatar") if L.t(sh) else sh))
		if L.t(av):
			LG.draw(av, x, y, 0, L.div(size, av.getWidth()), L.div(size, av.getHeight()))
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
				var __a245 = ((cx - 7) + d)
				var __a246 = (drawY - 7)
				px = __a245
				py = __a246
			elif (d < ((cw + ch) + 28)):
				var __a247 = ((cx + cw) + 7)
				var __a248 = ((drawY - 7) + ((d - cw) - 14))
				px = __a247
				py = __a248
			elif (d < (((2 * cw) + ch) + 42)):
				var __a249 = (((cx + cw) + 7) - (((d - cw) - ch) - 28))
				var __a250 = ((drawY + ch) + 7)
				px = __a249
				py = __a250
			else:
				var __a251 = (cx - 7)
				var __a252 = (((drawY + ch) + 7) - (((d - (2 * cw)) - ch) - 42))
				px = __a251
				py = __a252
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

func drawBlockCampBackground(_x1 = null, _x2 = null, _x3 = null):
	var highContrast = (Account.get("graphicsQuality") == "고대비 사각화")
	LG.clear((0.1 if L.t(highContrast) else 0.14), (0.23 if L.t(highContrast) else 0.28), (0.15 if L.t(highContrast) else 0.2))
	for gx in L.irange(24, (World.get("winW") - 84), 96):
		for gy in L.irange(210, 860, 96):
			LG.setColor(0.15, 0.4, 0.17, (0.58 if L.t(highContrast) else 0.35))
			LG.rectangle("fill", gx, gy, 88, 88, 8)
			LG.setColor(0.55, 0.82, 0.51, 0.14)
			LG.rectangle("line", gx, gy, 88, 88, 8)
	UI_drawPanel(110, 326, 500, 444, 18, {1: 0.36, 2: 0.28, 3: 0.19, 4: 0.86}, {1: 0.95, 2: 0.8, 3: 0.35, 4: 0.72}, 2)
	LG.setColor(0.48, 0.34, 0.26, 0.55)
	LG.rectangle("fill", 124, 340, 472, 416, 14)
	LG.setColor(0.1, 0.13, 0.21, 0.82)
	LG.rectangle("fill", 250, 314, 220, 26, 8)
	LG.setColor(1.0, 0.88, 0.41)
	LG.printf("아군 요새 미리보기", 250, 319, 220, "center")
	var blocks = {1: {"x": 290, "y": 470, "w": 140, "h": 110, "r": 0.25, "g": 0.65, "b": 1.0, "label": "영웅 본성", "sub": "MAIN"}, 2: {"x": 152, "y": 372, "w": 114, "h": 84, "r": 0.95, "g": 0.78, "b": 0.2, "label": "금광", "sub": "GOLD"}, 3: {"x": 152, "y": 502, "w": 114, "h": 92, "r": 0.3, "g": 0.72, "b": 0.95, "label": "병영", "sub": "UNIT"}, 4: {"x": 454, "y": 372, "w": 114, "h": 92, "r": 0.72, "g": 0.42, "b": 0.95, "label": "마법사탑", "sub": "MAGIC"}, 5: {"x": 454, "y": 502, "w": 114, "h": 92, "r": 0.35, "g": 0.85, "b": 0.58, "label": "방어용탑", "sub": "DEF"}, 6: {"x": 290, "y": 625, "w": 140, "h": 96, "r": 0.95, "g": 0.65, "b": 0.2, "label": "왕실 근위소", "sub": "ELITE"}}
	for _u in L.ipairs(blocks):
		var blk = blocks[_u]
		UI_drawPanel(blk.get("x"), blk.get("y"), blk.get("w"), blk.get("h"), 10, {1: (blk.get("r") * 0.28), 2: (blk.get("g") * 0.28), 3: (blk.get("b") * 0.28), 4: 0.92}, {1: blk.get("r"), 2: blk.get("g"), 3: blk.get("b"), 4: 0.95}, 2)
		LG.setColor(blk.get("r"), blk.get("g"), blk.get("b"), 0.32)
		LG.rectangle("fill", (blk.get("x") + 2), (blk.get("y") + 2), (blk.get("w") - 4), 22, 8)
		LG.setColor(blk.get("r"), blk.get("g"), blk.get("b"), 0.95)
		LG.printf(blk.get("sub"), blk.get("x"), (blk.get("y") + 5), blk.get("w"), "center")
		LG.setColor(1, 1, 1)
		LG.printf(blk.get("label"), (blk.get("x") + 4), ((blk.get("y") + L.div(blk.get("h"), 2)) + 2), (blk.get("w") - 8), "center")

func drawSettingsModal(_x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.74)
	LG.rectangle("fill", 0, 0, World.get("winW"), World.get("winH"))
	var P = SETTINGS.get("panel")
	UI_drawPanel(P.get("x"), P.get("y"), P.get("w"), P.get("h"), 18, {1: 0.09, 2: 0.12, 3: 0.19, 4: 0.98}, {1: 0.95, 2: 0.8, 3: 0.3, 4: 0.95}, 2)
	LG.setColor(0.95, 0.79, 0.31, 0.16)
	LG.rectangle("fill", (P.get("x") + 2), (P.get("y") + 2), (P.get("w") - 4), 62, 16)
	LG.setColor(1.0, 0.89, 0.41)
	LG.printf("게임 설정 (캐릭터 · 계정 · 그래픽 · 소리)", P.get("x"), (P.get("y") + 22), L.div(P.get("w"), 1.15), "center", 0, 1.15, 1.15)
	var R = SETTINGS.get("charRow")
	var pc = (Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue")
	var rgb = (TeamArt.RGB.get(L.k(pc)) if L.t(TeamArt.RGB.get(L.k(pc))) else {1: 1, 2: 1, 3: 1})
	UI_drawPanel(R.get("x"), R.get("y"), R.get("w"), R.get("h"), 12, {1: 0.12, 2: 0.16, 3: 0.24, 4: 0.98}, {1: rgb.get(1), 2: rgb.get(2), 3: rgb.get(3), 4: 0.95}, 2)
	var set = TeamArt.get_(pc)
	if (L.t(set) and L.t(set.get("avatar"))):
		LG.setColor(1, 1, 1)
		LG.draw(set.get("avatar"), (R.get("x") + 8), (R.get("y") + 6), 0, L.div(92, set.get("avatar").getWidth()), L.div(92, set.get("avatar").getHeight()))
	else:
		LG.setColor(rgb.get(1), rgb.get(2), rgb.get(3))
		LG.rectangle("fill", (R.get("x") + 14), (R.get("y") + 14), 76, 76, 10)
	LG.setColor(1.0, 0.95, 0.66)
	LG.lprint(("게임 캐릭터: " + L.tostring((TeamArt.NAMES.get(L.k(pc)) if L.t(TeamArt.NAMES.get(L.k(pc))) else pc)) + " 영웅"), (R.get("x") + 112), (R.get("y") + 16), 0, 1.1, 1.1)
	LG.setColor(0.8, 0.84, 0.89)
	var nextEnemy = TeamArt.enemyColorFor(pc, Account.get("stage"))
	LG.lprint(("내 군대: " + L.tostring((TeamArt.NAMES.get(L.k(pc)) if L.t(TeamArt.NAMES.get(L.k(pc))) else pc))), (R.get("x") + 112), (R.get("y") + 48))
	LG.lprint(("다음 적: " + L.tostring((TeamArt.NAMES.get(L.k(nextEnemy)) if L.t(TeamArt.NAMES.get(L.k(nextEnemy))) else nextEnemy)) + " (항상 다른 색)"), (R.get("x") + 112), (R.get("y") + 70))
	UI_drawButton(SETTINGS.get("prev").get("x"), SETTINGS.get("prev").get("y"), SETTINGS.get("prev").get("w"), SETTINGS.get("prev").get("h"), "◀", {1: 0.25, 2: 0.28, 3: 0.38}, {1: 1, 2: 1, 3: 1}, UI_isHovered(SETTINGS.get("prev").get("x"), SETTINGS.get("prev").get("y"), SETTINGS.get("prev").get("w"), SETTINGS.get("prev").get("h"), true), false, 8, 1.2)
	UI_drawButton(SETTINGS.get("nextB").get("x"), SETTINGS.get("nextB").get("y"), SETTINGS.get("nextB").get("w"), SETTINGS.get("nextB").get("h"), "▶", {1: 0.25, 2: 0.28, 3: 0.38}, {1: 1, 2: 1, 3: 1}, UI_isHovered(SETTINGS.get("nextB").get("x"), SETTINGS.get("nextB").get("y"), SETTINGS.get("nextB").get("w"), SETTINGS.get("nextB").get("h"), true), false, 8, 1.2)
	UI_drawButton(140, 474, 440, 56, ("계정 로그인: " + L.tostring(Account.get("provider")) + " (클릭 전환)"), {1: 0.12, 2: 0.36, 3: 0.58}, {1: 1, 2: 1, 3: 1}, UI_isHovered(140, 474, 440, 56, true), false, 12)
	UI_drawButton(140, 544, 440, 56, ("그래픽 설정: " + L.tostring(Account.get("graphicsQuality")) + " (클릭 전환)"), {1: 0.19, 2: 0.47, 3: 0.23}, {1: 1, 2: 1, 3: 1}, UI_isHovered(140, 544, 440, 56, true), false, 12)
	UI_drawButton(140, 614, 440, 56, ("소리 설정: " + L.tostring(("소리 켜짐 (ON)" if L.t(Account.get("soundEnabled")) else "소리 꺼짐 (OFF)")) + " (클릭 전환)"), {1: 0.49, 2: 0.32, 3: 0.19}, {1: 1, 2: 1, 3: 1}, UI_isHovered(140, 614, 440, 56, true), false, 12)
	UI_drawButton(220, 700, 280, 52, "설정 닫기", {1: 0.65, 2: 0.19, 3: 0.22}, {1: 1, 2: 1, 3: 1}, UI_isHovered(220, 700, 280, 52, true), false, 12)

func drawDevSubViewModal(_x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.76)
	LG.rectangle("fill", 0, 0, World.get("winW"), World.get("winH"))
	UI_drawPanel(140, 420, 440, 320, 16, {1: 0.09, 2: 0.12, 3: 0.19, 4: 0.98}, {1: 0.52, 2: 0.82, 3: 1.0, 4: 0.95}, 2)
	LG.setColor(0.33, 0.59, 0.96, 0.16)
	LG.rectangle("fill", 142, 422, 436, 52, 14)
	var v = DevMenu.get("activeSubView")
	if (v == "users"):
		LG.setColor(1.0, 0.88, 0.39)
		LG.printf("1. 전체사용자 조회", 140, 440, L.div(440, 1.15), "center", 0, 1.15, 1.15)
		LG.setColor(0.93, 0.93, 0.94)
		LG.printf(("총 등록 계정: 128명 (접속 중: 1명)\n• 현재 계정 Lv." + L.tostring(Account.get("level")) + " | 단계 " + L.tostring(Account.get("stage")) + "\n• 보유 골드 " + L.tostring(Account.get("gold")) + "G / 보석 " + L.tostring(Account.get("gems")) + "개"), 165, 498, 390, "left")
	elif (v == "ai"):
		LG.setColor(1.0, 0.88, 0.39)
		LG.printf("3. AI레벨 강화", 140, 440, L.div(440, 1.15), "center", 0, 1.15, 1.15)
		LG.setColor(0.93, 0.93, 0.94)
		LG.printf(("현재 적군 AI 레벨: Lv." + L.tostring(Account.get("aiLevel")) + "\n(레벨 상승 시 적군 스탯 · 판단력 · 반응속도 강화)"), 160, 512, 400, "center")
		UI_drawButton(220, 620, 280, 44, "AI 레벨 +1 강화", {1: 0.25, 2: 0.54, 3: 0.91}, {1: 1, 2: 1, 3: 1}, UI_isHovered(220, 620, 280, 44, true), false, 10)
	elif (v == "board"):
		LG.setColor(1.0, 0.88, 0.39)
		LG.printf("4. 게시판", 140, 440, L.div(440, 1.15), "center", 0, 1.15, 1.15)
		LG.setColor(0.93, 0.93, 0.94)
		LG.printf("[공지] 모바일 렐름블리츠 밸런스·UI 리뉴얼 빌드\n[팁] 5분 경과 시 추가 생산 중단 & 2배속 결판\n[맵] 아군/적군 슬롯 각 5개 + 방어탑 각 1개 필수", 165, 498, 390, "left")
	elif (v == "google"):
		LG.setColor(1.0, 0.88, 0.39)
		LG.printf("5. 구글스토어 연동", 140, 440, L.div(440, 1.15), "center", 0, 1.15, 1.15)
		LG.setColor(0.93, 0.93, 0.94)
		LG.printf(("연동 상태: " + L.tostring(("연동 완료" if L.t(Account.get("googleStoreLinked")) else "미연동"))), 165, 520, 390, "center")
		UI_drawButton(220, 620, 280, 44, ("연동 해제" if L.t(Account.get("googleStoreLinked")) else "구글스토어 연동하기"), {1: 0.28, 2: 0.6, 3: 0.31}, {1: 1, 2: 1, 3: 1}, UI_isHovered(220, 620, 280, 44, true), false, 10)
	elif (v == "apple"):
		LG.setColor(1.0, 0.88, 0.39)
		LG.printf("6. 애플스토어 연동", 140, 440, L.div(440, 1.15), "center", 0, 1.15, 1.15)
		LG.setColor(0.93, 0.93, 0.94)
		LG.printf(("연동 상태: " + L.tostring(("연동 완료" if L.t(Account.get("appleStoreLinked")) else "미연동"))), 165, 520, 390, "center")
		UI_drawButton(220, 620, 280, 44, ("연동 해제" if L.t(Account.get("appleStoreLinked")) else "애플스토어 연동하기"), {1: 0.2, 2: 0.4, 3: 0.61}, {1: 1, 2: 1, 3: 1}, UI_isHovered(220, 620, 280, 44, true), false, 10)
	UI_drawButton(220, 678, 280, 44, "뒤로 가기", {1: 0.64, 2: 0.18, 3: 0.21}, {1: 1, 2: 1, 3: 1}, UI_isHovered(220, 678, 280, 44, true), false, 10)

func drawDevMenuModal(_x1 = null, _x2 = null, _x3 = null):
	if L.t(DevMenu.get("activeSubView")):
		drawDevSubViewModal()
		return
	LG.setColor(0, 0, 0, 0.74)
	LG.rectangle("fill", 0, 0, World.get("winW"), World.get("winH"))
	var __m = getDevMenuItemRect(1)
	var _u = __m[0] if __m.size() > 0 else null
	var _u_2 = __m[1] if __m.size() > 1 else null
	var _u_3 = __m[2] if __m.size() > 2 else null
	var _u_4 = __m[3] if __m.size() > 3 else null
	var mx = __m[4] if __m.size() > 4 else null
	var my = __m[5] if __m.size() > 5 else null
	var mw = __m[6] if __m.size() > 6 else null
	var mh = __m[7] if __m.size() > 7 else null
	UI_drawPanel(mx, my, mw, mh, 16, {1: 0.09, 2: 0.12, 3: 0.19, 4: 0.98}, {1: 0.95, 2: 0.8, 3: 0.3, 4: 0.95}, 2)
	LG.setColor(0.95, 0.79, 0.31, 0.14)
	LG.rectangle("fill", (mx + 2), (my + 2), (mw - 4), 52, 14)
	LG.setColor(1.0, 0.89, 0.41)
	LG.printf("개발자 모드 선택", mx, (my + 18), L.div(mw, 1.15), "center", 0, 1.15, 1.15)
	var __it253 = DevMenu.get("items")
	for i in L.ipairs(__it253):
		var item = __it253[i]
		var __m_2 = getDevMenuItemRect(i)
		var bx = __m_2[0] if __m_2.size() > 0 else null
		var by = __m_2[1] if __m_2.size() > 1 else null
		var bw = __m_2[2] if __m_2.size() > 2 else null
		var bh = __m_2[3] if __m_2.size() > 3 else null
		var bg = ({1: 0.27, 2: 0.42, 3: 0.73} if (item.get("id") == "editor") else {1: 0.19, 2: 0.22, 3: 0.32})
		UI_drawButton(bx, by, bw, bh, item.get("label"), bg, {1: 1, 2: 1, 3: 1}, UI_isHovered(bx, by, bw, bh, true), false, 9)
	UI_drawButton((mx + 90), ((my + mh) - 54), 180, 38, "닫기", {1: 0.65, 2: 0.19, 3: 0.22}, {1: 1, 2: 1, 3: 1}, UI_isHovered((mx + 90), ((my + mh) - 54), 180, 38, true), false, 9)

func drawArmyMenu(_x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0, 0, 0, 0.72)
	LG.rectangle("fill", 0, 0, PortraitW, PortraitH)
	UI_drawPanel(70, 300, 580, 700, 18, {1: 0.09, 2: 0.12, 3: 0.19, 4: 0.98}, {1: 0.95, 2: 0.8, 3: 0.3, 4: 0.95}, 2)
	LG.setColor(1, 1, 1)
	if (not (L.t(UISkin.ready_) and L.t(UISkin.ribbon(150, 270, 420, 80, 1)))):
		UI_drawPanel(150, 280, 420, 60, 10, {1: 0.12, 2: 0.3, 3: 0.6, 4: 1}, null)
	LG.setColor(1, 1, 1)
	LG.printf("컬렉션", 150, 290, L.div(420, 1.5), "center", 0, 1.5, 1.5)
	var set = TeamArt.get_((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"))
	var __it254 = UI.get("armyBtns")
	for i in L.ipairs(__it254):
		var b = __it254[i]
		var __m = armyBtnRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		var hov = UI_isHovered(x, y, w, h, true)
		UI_drawButton(x, y, w, h, "", ({1: 0.78, 2: 0.22, 3: 0.24} if (i == 3) else {1: 0.2, 2: 0.45, 3: 0.8}), {1: 1, 2: 1, 3: 1}, hov, false, 16)
		var ix = (x + 22)
		var iy = (y + 18)
		var is_ = (h - 36)
		LG.setColor(1, 1, 1)
		if (((b.get("id") == "hero") and L.t(set)) and L.t(set.get("avatar"))):
			LG.draw(set.get("avatar"), ix, iy, 0, L.div(is_, set.get("avatar").getWidth()), L.div(is_, set.get("avatar").getHeight()))
		elif ((((b.get("id") == "units") and L.t(set)) and L.t(set.get("units").get("warrior"))) and L.t(set.get("units").get("warrior").get("idle"))):
			var a = set.get("units").get("warrior").get("idle")
			var sc = L.div(is_, (a.get("size") * 0.55))
			TeamArt.drawAnim(a, (ix + L.div(is_, 2)), (iy + (is_ * 0.98)), 1, sc, LOV.timer_getTime(), 8)
		elif (((b.get("id") == "skill") and L.t(Assets.get("ui"))) and L.t(Assets.get("ui").get("skill").get("aoe"))):
			LG.draw(Assets.get("ui").get("skill").get("aoe"), ix, iy, 0, L.div(is_, Assets.get("ui").get("skill").get("aoe").getWidth()), L.div(is_, Assets.get("ui").get("skill").get("aoe").getHeight()))
		LG.setColor(0, 0, 0, 0.45)
		LG.lprint(b.get("label"), ((ix + is_) + 26), (y + 26), 0, 1.9, 1.9)
		LG.setColor(1, 1, 1)
		LG.lprint(b.get("label"), ((ix + is_) + 24), (y + 24), 0, 1.9, 1.9)
		LG.setColor(0.93, 0.94, 0.94)
		LG.lprint(b.get("sub"), ((ix + is_) + 26), (y + 84))
	UI_drawButton(230, 924, 260, 54, "닫기", {1: 0.23, 2: 0.26, 3: 0.35}, {1: 1, 2: 1, 3: 1}, UI_isHovered(230, 924, 260, 54, true), false, 10, 1.1)

func drawMatchingScreen(_x1 = null, _x2 = null, _x3 = null):
	var m = UI.get("matching")
	if (not L.t(m)):
		return
	var W = PortraitW
	var H = PortraitH
	var t = m.get("t")
	var myColor = (Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue")
	var mySet = TeamArt.get_(myColor)
	var cx = L.div(W, 2)
	var cy = 640
	if (UI.get("vsVideo") == null):
		UI["vsVideo"] = false
		UI["vsBgImg"] = (LG.newImage("art/ui/vs_bg.png") if L.t(LG.newImage("art/ui/vs_bg.png")) else false)
		UI["vsEmblem"] = (LG.newImage("art/ui/vs_emblem.png") if L.t(LG.newImage("art/ui/vs_emblem.png")) else false)
		UI["vsPlate"] = (LG.newImage("art/ui/vs_plate.png") if L.t(LG.newImage("art/ui/vs_plate.png")) else false)
	LG.setColor(0.21, 0.29, 0.33, 1)
	LG.rectangle("fill", 0, 0, W, H)
	LG.setColor(1, 1, 1, 1)
	if L.t(UI.get("vsBgImg")):
		LG.draw(UI.get("vsBgImg"), 0, 0, 0, L.div(W, UI.get("vsBgImg").getWidth()), L.div(H, UI.get("vsBgImg").getHeight()))
	if L.t(UI.get("vsVideo")):
		UI.get("vsVideo").play()
		LG.draw(UI.get("vsVideo"), 0, 0, 0, L.div(W, UI.get("vsVideo").getWidth()), L.div(H, UI.get("vsVideo").getHeight()))
	for i in range(0, int(9) + 1):
		var a = (0.42 * (1 - L.div(i, 10)))
		LG.setColor(0.08, 0.1, 0.17, a)
		LG.rectangle("fill", 0, (i * 14), W, 14)
		LG.rectangle("fill", 0, (H - ((i + 1) * 18)), W, 18)
	var plate = func(isEnemy = null, k = null, name = null, vp = null, lv = null, skinId = null, color = null, sub = null, flick = null, _x1 = null, _x2 = null, _x3 = null):
		var pw = 640
		var ph = 265
		var by = (150 if L.t(isEnemy) else 840)
		var bx = (L.div((W - pw), 2) + (((1 if L.t(isEnemy) else (-1)) * (1 - k)) * 780))
		var sxp = L.div(pw, UI.get("vsPlate").getWidth())
		var syp = L.div(ph, UI.get("vsPlate").getHeight())
		if L.t(UI.get("vsPlate")):
			LG.setColor(0, 0, 0, 0.35)
			if L.t(isEnemy):
				LG.draw(UI.get("vsPlate"), ((bx + pw) + 6), (by + 8), 0, (-sxp), syp)
			else:
				LG.draw(UI.get("vsPlate"), (bx + 6), (by + 8), 0, sxp, syp)
		var s2 = L.div(pw, 2687)
		var asz = ((318 * s2) + 10)
		var ax = ((((bx + pw) - (750 * s2)) - 5) if L.t(isEnemy) else ((bx + (432 * s2)) - 5))
		var ay = ((by + (387 * s2)) - 5)
		if L.t(flick):
			LG.setColor(0.15, 0.15, 0.24, 1)
			LG.rectangle("fill", ax, ay, asz, asz)
			LG.setColor(0.99, 0.91, 0.6)
			LG.printf("?", ax, ((ay + L.div(asz, 2)) - 26), L.div(asz, 2.4), "center", 0, 2.4, 2.4)
		else:
			LobbyUI.drawAvatar(skinId, color, ax, ay, asz, {1: 0.32, 2: 0.19, 3: 0.15}, 1.08)
		if L.t(UI.get("vsPlate")):
			LG.setColor(1, 1, 1, 1)
			if L.t(isEnemy):
				LG.draw(UI.get("vsPlate"), (bx + pw), by, 0, (-sxp), syp)
			else:
				LG.draw(UI.get("vsPlate"), bx, by, 0, sxp, syp)
		var tx = ((bx + (0.16 * pw)) if L.t(isEnemy) else (bx + (0.33 * pw)))
		var tw = (0.5 * pw)
		LG.setColor(0.29, 0.16, 0.12)
		LG.printf(name, tx, (by + 84), L.div(tw, 1.4), "left", 0, 1.4, 1.4)
		if (not L.t(flick)):
			LobbyUI.icon("medal", tx, (by + 142), 30)
			LG.setColor(0.39, 0.23, 0.13)
			LG.printf(L.tostring(vp), (tx + 36), (by + 146), L.div(90, 1.1), "left", 0, 1.1, 1.1)
			LG.printf(("★ Lv." + L.tostring(lv)), (tx + 124), (by + 146), L.div(120, 1.1), "left", 0, 1.1, 1.1)
			if L.t(sub):
				LG.printf(sub, (tx + 236), (by + 146), L.div(70, 1.1), "left", 0, 1.1, 1.1)
	var foundK = 0
	if (not L.t(m.get("found"))):
		if L.t(UISkin.ready_):
			LG.setColor(1, 1, 1)
			UISkin.ribbon(110, 40, (W - 220), 84, 2)
		LG.setColor(1.0, 0.97, 0.88)
		var dots = L.srep(".", L.mod(L.floor_((t * 3)), 4))
		var fh = LG.getFont().getHeight()
		LG.printf(("상대를 찾는 중" + L.tostring(dots)), 110, (81 - L.div((fh * 1.35), 2)), L.div((W - 220), 1.35), "center", 0, 1.35, 1.35)
		plate.call(true, 1, (m.get("shown") if L.t(m.get("shown")) else "???"), 0, 1, "king", "Red", null, true)
		plate.call(false, 1, (Account.get("nickname") if L.t(Account.get("nickname")) else "나"), (Account.get("vp") if L.t(Account.get("vp")) else 0), (Account.get("level") if L.t(Account.get("level")) else 1), Account.get("skinId"), myColor, null, false)
		var pawn = (mySet.get("units").get("pawn") if L.t(mySet) else mySet)
		var runY = 1170
		var px = (60 + L.mod((t * 150), (W - 40)))
		if (L.t(pawn) and L.t(pawn.get("run"))):
			LG.setColor(0, 0, 0, 0.25)
			LG.ellipse("fill", px, runY, 18, 5)
			LG.setColor(1, 1, 1)
			TeamArt.drawAnim(pawn.get("run"), px, runY, 1, 0.8, t, 12)
		var sh = TeamArt.shared()
		var sheep = ((sh.get("sheep").get("move") if L.t(sh.get("sheep").get("move")) else sh.get("sheep").get("idle")) if (L.t(sh) and L.t(sh.get("sheep"))) else (sh.get("sheep") if L.t(sh) else sh))
		if L.t(sheep):
			var sx = (px - 120)
			if (sx < 40):
				sx = (sx + (W - 40))
			LG.setColor(1, 1, 1)
			TeamArt.drawAnim(sheep, sx, (runY + 4), 1, 0.85, t, 10)
		LG.setColor(0, 0, 0, 0.5)
		LG.rectangle("fill", 40, 1108, (W - 80), 30, 10)
		LG.setColor(1.0, 0.91, 0.69)
		LG.printf((MATCH_TIPS.get(L.k(m.get("tip"))) if L.t(MATCH_TIPS.get(L.k(m.get("tip")))) else ""), 40, 1112, (W - 80), "center")
		var cb = UI.get("matchCancelBtn")
		UI_drawButton(cb.get("x"), (cb.get("y") + 50), cb.get("w"), cb.get("h"), "취소", {1: 0.23, 2: 0.26, 3: 0.35}, {1: 1, 2: 1, 3: 1}, UI_isHovered(cb.get("x"), (cb.get("y") + 50), cb.get("w"), cb.get("h"), true), false, 10, 1.1)
	else:
		var f = m.get("found")
		var k = L.lmin(1, L.div(m.get("foundT"), 0.4))
		var ek = (1 - (((1 - k) * (1 - k)) * (1 - k)))
		foundK = ek
		plate.call(true, ek, f.get("name"), (f.get("vp") if L.t(f.get("vp")) else 0), f.get("level"), (f.get("skin") if L.t(f.get("skin")) else "king"), (f.get("color") if L.t(f.get("color")) else "Red"), ("[" + L.tostring(f.get("country")) + "]"), false)
		plate.call(false, ek, (Account.get("nickname") if L.t(Account.get("nickname")) else "나"), (Account.get("vp") if L.t(Account.get("vp")) else 0), (Account.get("level") if L.t(Account.get("level")) else 1), Account.get("skinId"), myColor, null, false)
		LG.setColor(1, 1, 1)
		if L.t(UISkin.ready_):
			UISkin.ribbon(130, 40, (W - 260), 84, 3)
		LG.setColor(0.28, 0.15, 0.11)
		var fh_2 = LG.getFont().getHeight()
		LG.printf("상대 발견!", 130, (81 - L.div((fh_2 * 1.4), 2)), L.div((W - 260), 1.4), "center", 0, 1.4, 1.4)
		var mi = StageMaps.load_(f.get("mapIndex"))
		LG.setColor(0, 0, 0, 0.55)
		LG.rectangle("fill", 60, 1150, (W - 120), 92, 14)
		LG.setColor(0.97, 0.96, 0.94)
		LG.printf(("맵: " + L.tostring((mi.get("name") if L.t(mi) else "?")) + "  ·  날씨: " + L.tostring((StageMaps.WEATHER_LABEL.get(L.k(StageMaps.weatherFor(f.get("mapIndex")))) if L.t(StageMaps.WEATHER_LABEL.get(L.k(StageMaps.weatherFor(f.get("mapIndex"))))) else "맑음"))), 60, 1166, (W - 120), "center")
		LG.setColor(1.0, 0.88, 0.42)
		LG.printf(("곧 전투가 시작됩니다... " + L.tostring(L.lmax(0, L.ceil_((2.2 - m.get("foundT")))))), 60, 1204, (W - 120), "center")
	var punch = (1 + (0.04 * sin((t * 3.2))))
	var rot = (0.05 * sin((t * 1.7)))
	var shakeX = 0
	var shakeY = 0
	if L.t(m.get("found")):
		var ft = m.get("foundT")
		if (ft < 0.18):
			punch = (2.2 - (L.div(ft, 0.18) * 1.35))
		elif (ft < 0.45):
			punch = ((0.85 + (0.15 * sin(((L.div((ft - 0.18), 0.27) * PI) * 1.5)))) + (L.div((ft - 0.18), 0.27) * 0.15))
		else:
			punch = (1 + (0.03 * sin((ft * 4))))
		rot = 0
		if ((ft > 0.15) and (ft < 0.5)):
			var amp = (10 * (1 - L.div((ft - 0.15), 0.35)))
			var __a255 = (sin((ft * 90)) * amp)
			var __a256 = (cos((ft * 70)) * amp)
			shakeX = __a255
			shakeY = __a256
	LG.push()
	LG.translate((cx + shakeX), (cy + shakeY))
	LG.rotate(rot)
	LG.scale(punch, punch)
	var es = 300
	if L.t(UI.get("vsEmblem")):
		LG.setColor(0, 0, 0, 0.35)
		LG.draw(UI.get("vsEmblem"), (L.div((-es), 2) + 8), (L.div((-es), 2) + 10), 0, L.div(es, UI.get("vsEmblem").getWidth()), L.div(es, UI.get("vsEmblem").getHeight()))
		LG.setColor(1, 1, 1, 1)
		LG.draw(UI.get("vsEmblem"), L.div((-es), 2), L.div((-es), 2), 0, L.div(es, UI.get("vsEmblem").getWidth()), L.div(es, UI.get("vsEmblem").getHeight()))
	else:
		LG.setColor(1.0, 0.84, 0.35)
		LG.printf("VS", (-80), (-46), L.div(160, 2.8), "center", 0, 2.8, 2.8)
	LG.pop()
	if (L.t(m.get("found")) and (m.get("foundT") < 0.35)):
		LG.setColor(1.0, 0.97, 0.87, (0.75 * (1 - L.div(m.get("foundT"), 0.35))))
		LG.rectangle("fill", 0, 0, W, H)
	var secs = (m.get("foundT") if L.t(m.get("found")) else t)
	LG.setColor(0, 0, 0, 0.6)
	LG.rectangle("fill", (cx - 64), (cy + 158), 128, 38, 12)
	LobbyUI.icon("clock", (cx - 56), (cy + 162), 30)
	LG.setColor(1, 1, 1)
	LG.lprint(L.format("%02d:%02d", [L.floor_(L.div(secs, 60)), L.floor_(L.mod(secs, 60))]), (cx - 18), (cy + 166))

func drawMobileIntroScreen(_x1 = null, _x2 = null, _x3 = null):
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LG.clear(0.26, 0.55, 0.58)
	if (IntroScene.draw_((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"), LOV.timer_getTime()) == false):
		drawBlockCampBackground()
	var U = LobbyUI.ui
	var tNow = LOV.timer_getTime()
	var noModal = ((not L.t(DevMenu.get("open"))) and (not L.t(LobbyUI.isOpen())))
	LG.setColor(1, 1, 1)
	if L.t(U.get("barTop")):
		LG.draw(U.get("barTop"), 0, (-4), 0, L.div(PortraitW, U.get("barTop").getWidth()), L.div(104, U.get("barTop").getHeight()))
	elif L.t(UISkin.ready_):
		UISkin.nine(UISkin.sheets.get("wood"), 0, 0, PortraitW, 100, 0.5)
	var p = UI.get("pillLevel")
	var expRatio = L.lmax(0, L.lmin(1, L.div(Account.get("exp"), L.lmax(1, Account.get("maxExp")))))
	if (not (L.t(UISkin.ready_) and L.t(UISkin.bar((p.get("x") + 44), (p.get("y") + 10), (p.get("w") - 46), 44, expRatio, {1: 0.35, 2: 0.82, 3: 1.0})))):
		LG.setColor(0.12, 0.13, 0.21)
		LG.rectangle("fill", (p.get("x") + 50), (p.get("y") + 24), (p.get("w") - 56), 16, 6)
		LG.setColor(0.44, 0.78, 0.96)
		LG.rectangle("fill", (p.get("x") + 50), (p.get("y") + 24), ((p.get("w") - 56) * expRatio), 16, 6)
	LG.setColor(1, 1, 1)
	LG.printf((L.tostring(Account.get("exp")) + " / " + L.tostring(Account.get("maxExp"))), (p.get("x") + 56), (p.get("y") + 22), L.div((p.get("w") - 70), 0.8), "center", 0, 0.8, 0.8)
	if L.t(U.get("level")):
		LG.setColor(1, 1, 1)
		LG.draw(U.get("level"), (p.get("x") - 4), (p.get("y") - 2), 0, L.div(66, U.get("level").getWidth()), L.div(66, U.get("level").getHeight()))
	LG.setColor(0, 0, 0, 0.7)
	LG.printf(L.tostring(Account.get("level")), ((p.get("x") - 4) + 2), ((p.get("y") + 22) + 2), L.div(66, 1.2), "center", 0, 1.2, 1.2)
	LG.setColor(1, 1, 1)
	LG.printf(L.tostring(Account.get("level")), (p.get("x") - 4), (p.get("y") + 22), L.div(66, 1.2), "center", 0, 1.2, 1.2)
	var pill = func(p_2 = null, icon = null, txt = null, col = null, _x1 = null, _x2 = null, _x3 = null):
		LG.setColor(1, 1, 1)
		if L.t(U.get("pill")):
			LG.draw(U.get("pill"), p_2.get("x"), p_2.get("y"), 0, L.div(p_2.get("w"), U.get("pill").getWidth()), L.div(p_2.get("h"), U.get("pill").getHeight()))
		else:
			UI_drawPanel(p_2.get("x"), p_2.get("y"), p_2.get("w"), p_2.get("h"), 20, {1: 0.12, 2: 0.09, 3: 0.08, 4: 0.95}, {1: 0.95, 2: 0.78, 3: 0.3, 4: 1}, 2)
		if L.t(icon):
			LG.draw(icon, (p_2.get("x") - 2), (p_2.get("y") - 4), 0, L.div(70, icon.getWidth()), L.div(70, icon.getHeight()))
		LG.setColor(col.get(1), col.get(2), col.get(3))
		var fh = LG.getFont().getHeight()
		LG.printf(txt, (p_2.get("x") + (p_2.get("w") * 0.22)), ((p_2.get("y") + L.div(p_2.get("h"), 2)) - L.div((fh * 1.15), 2)), L.div((p_2.get("w") * 0.58), 1.15), "center", 0, 1.15, 1.15)
	pill.call(UI.get("pillGold"), U.get("gold"), formatShortGold(Account.get("gold")), {1: 1.0, 2: 0.88, 3: 0.39})
	pill.call(UI.get("pillGem"), U.get("gem"), formatShortGold((Account.get("gems") if L.t(Account.get("gems")) else 0)), {1: 0.92, 2: 0.78, 3: 1.0})
	var hc = UI.get("introHeroCard")
	LobbyUI.drawProfileCard(Account, hc.get("x"), hc.get("y"), hc.get("w"), hc.get("h"), (UI_isHovered(hc.get("x"), hc.get("y"), hc.get("w"), hc.get("h"), true) if L.t(noModal) else noModal))
	var hb = UI.get("helpBtn")
	if L.t(U.get("help")):
		var hHov = (UI_isHovered(hb.get("x"), hb.get("y"), hb.get("w"), hb.get("h"), true) if L.t(noModal) else noModal)
		var hk = ((1.06 if L.t(hHov) else 1) * (1 + (0.03 * sin((LOV.timer_getTime() * 3)))))
		var iw = U.get("help").getWidth()
		var ih = U.get("help").getHeight()
		LG.setColor(0, 0, 0, 0.35)
		LG.draw(U.get("help"), (hb.get("x") + 4), (hb.get("y") + 6), 0, L.div(hb.get("w"), iw), L.div(hb.get("h"), ih))
		LG.setColor(1, 1, 1)
		LG.draw(U.get("help"), (hb.get("x") + L.div(hb.get("w"), 2)), (hb.get("y") + L.div(hb.get("h"), 2)), 0, L.div((hk * hb.get("w")), iw), L.div((hk * hb.get("h")), ih), L.div(iw, 2), L.div(ih, 2))
		LobbyUI.text("도움말", (hb.get("x") - 20), ((hb.get("y") + hb.get("h")) - 4), (hb.get("w") + 40), "center", 0.85, {1: 1, 2: 0.95, 3: 0.75})
	var sb = UI.get("settingsBtn")
	var sbHov = (UI_isHovered(sb.get("x"), sb.get("y"), sb.get("w"), sb.get("h"), true) if L.t(noModal) else noModal)
	if L.t(U.get("gear")):
		LG.setColor(0, 0, 0, 0.35)
		LG.draw(U.get("gear"), (sb.get("x") + 4), (sb.get("y") + 6), 0, L.div(sb.get("w"), U.get("gear").getWidth()), L.div(sb.get("h"), U.get("gear").getHeight()))
		LG.setColor(1, 1, 1)
		var gk = (1.06 if L.t(sbHov) else 1)
		LG.draw(U.get("gear"), (sb.get("x") + L.div(sb.get("w"), 2)), (sb.get("y") + L.div(sb.get("h"), 2)), 0, L.div((gk * sb.get("w")), U.get("gear").getWidth()), L.div((gk * sb.get("h")), U.get("gear").getHeight()), L.div(U.get("gear").getWidth(), 2), L.div(U.get("gear").getHeight(), 2))
	else:
		UI_drawButton(sb.get("x"), sb.get("y"), sb.get("w"), sb.get("h"), "", {1: 0.14, 2: 0.19, 3: 0.28}, {1: 0.94, 2: 0.96, 3: 1.0}, sbHov, false, 14)
		if L.t(UISkin.ready_):
			LG.setColor(1, 1, 1)
			UISkin.icon("gear", (sb.get("x") + 10), (sb.get("y") + 8), (sb.get("w") - 20))
	var cb = UI.get("introChestBtn")
	LobbyUI.drawChestWidget(Account, cb.get("x"), cb.get("y"), cb.get("w"), tNow, (UI_isHovered(cb.get("x"), cb.get("y"), cb.get("w"), cb.get("h"), true) if L.t(noModal) else noModal))
	var dep = UI.get("deployBtn")
	var depHov = (UI_isHovered(dep.get("x"), dep.get("y"), dep.get("w"), dep.get("h"), true) if L.t(noModal) else noModal)
	var pulse = (0.5 + (0.5 * sin((tNow * 3.2))))
	var press = (4 if (L.t(depHov) and L.t(LOV.mouse_isDown(1))) else 0)
	LG.setColor(1.0, 0.84, 0.35, (0.14 + (0.18 * pulse)))
	LG.rectangle("fill", (dep.get("x") - 8), (dep.get("y") - 6), (dep.get("w") + 16), (dep.get("h") + 12), 30)
	LG.setColor(1, 1, 1)
	if L.t(U.get("btnBattle")):
		LG.draw(U.get("btnBattle"), dep.get("x"), (dep.get("y") + press), 0, L.div(dep.get("w"), U.get("btnBattle").getWidth()), L.div(dep.get("h"), U.get("btnBattle").getHeight()))
	else:
		UI_drawButton(dep.get("x"), dep.get("y"), dep.get("w"), dep.get("h"), "", {1: 0.94, 2: 0.68, 3: 0.12}, {1: 0.12, 2: 0.07, 3: 0.01}, depHov, false, 18)
	var fh = LG.getFont().getHeight()
	var bf = LG.getFont()
	var TS = 2.9
	var gw = (bf.getWidth("전") * TS)
	var gap = 22
	var faceCx = (dep.get("x") + (dep.get("w") * 0.611))
	var tx0 = (faceCx - L.div(((gw * 2) + gap), 2))
	var ty0 = (((dep.get("y") + (dep.get("h") * 0.47)) - L.div((fh * TS), 2)) + press)
	var __it257 = {1: "전", 2: "투"}
	for gi in L.ipairs(__it257):
		var ch = __it257[gi]
		var gx = (tx0 + ((gi - 1) * (gw + gap)))
		LG.setColor(0.44, 0.25, 0.13, 0.55)
		LG.lprint(ch, (gx + 3), (ty0 + 3), 0, TS, TS)
		LG.setColor(0.29, 0.15, 0.11)
		LG.lprint(ch, gx, ty0, 0, TS, TS)
	var devB = UI.get("introDevBtn")
	if L.t(DEV_MODE):
		UI_drawButton(devB.get("x"), devB.get("y"), devB.get("w"), devB.get("h"), "개발자", {1: 0.15, 2: 0.2, 3: 0.36}, {1: 0.78, 2: 0.9, 3: 0.93}, (UI_isHovered(devB.get("x"), devB.get("y"), devB.get("w"), devB.get("h"), true) if L.t(noModal) else noModal), false, 9)
	LobbyUI.drawNav(null, {"quest": MetaSys.countClaimableQuests(Account), "army": ArmyUI.countUpgradable(Account)})
	var mySet = TeamArt.get_((Account.get("playerColor") if L.t(Account.get("playerColor")) else "Blue"))
	var sh = TeamArt.shared()
	if (not (L.t(mySet) and L.t(sh))):
		LG.setColor(0, 0, 0, 0.6)
		LG.rectangle("fill", 8, 1166, 520, 24, 4)
		LG.setColor(1.0, 0.55, 0.42)
		LG.lprint(("에셋 일부 누락" if (L.t(mySet) or L.t(sh)) else "에셋 없음 (Tiny Swords/Warfare 폴더 확인)"), 14, 1170)
	if L.t(DevMenu.get("open")):
		drawDevMenuModal()
	elif L.t(LobbyUI.isOpen()):
		LobbyUI.drawProfilePopup(Account)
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
			var sh_2 = 0
			if (not L.t(opened)):
				sh_2 = ((sin((ct * 60)) * 10) * L.div(ct, 0.7))
			var pop = 1
			if L.t(opened):
				pop = (1 + (0.25 * L.lmax(0, (1 - ((ct - 0.7) * 4)))))
			var k_3 = (L.div(size, im.getWidth()) * pop)
			LG.setColor(0, 0, 0, 0.35)
			LG.ellipse("fill", cx, ((cy + L.div(size, 2)) - 10), (size * 0.4), 18)
			LG.setColor(1, 1, 1)
			LG.draw(im, (cx + sh_2), (cy + L.div(size, 2)), (((sin((ct * 45)) * 0.06) * L.div(ct, 0.7)) if (not L.t(opened)) else 0), k_3, k_3, L.div(im.getWidth(), 2), im.getHeight())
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
	LG.pop()

func drawSaveMapModal(_x1 = null, _x2 = null, _x3 = null):
	var mw = 440
	var mh = 220
	var mx = L.div((World.get("winW") - mw), 2)
	var my = L.div((World.get("winH") - mh), 2)
	LG.setColor(0, 0, 0, 0.74)
	LG.rectangle("fill", 0, 0, World.get("winW"), World.get("winH"))
	UI_drawPanel(mx, my, mw, mh, 16, {1: 0.09, 2: 0.12, 3: 0.19, 4: 0.98}, {1: 0.35, 2: 0.86, 3: 0.56, 4: 0.95}, 2)
	LG.setColor(0.28, 0.6, 0.31, 0.16)
	LG.rectangle("fill", (mx + 2), (my + 2), (mw - 4), 52, 14)
	LG.setColor(1.0, 0.89, 0.41)
	LG.printf("맵 이름 입력 후 저장", mx, (my + 18), L.div(mw, 1.15), "center", 0, 1.15, 1.15)
	LG.setColor(0.08, 0.1, 0.18)
	LG.rectangle("fill", (mx + 36), (my + 68), (mw - 72), 44, 10)
	LG.setColor(0.61, 0.85, 0.95, 0.85)
	LG.setLineWidth(1.5)
	LG.rectangle("line", (mx + 36), (my + 68), (mw - 72), 44, 10)
	LG.setLineWidth(1)
	LG.setColor(1, 1, 1)
	LG.printf((L.tostring(DevEditor.get("mapNameInput")) + "_"), (mx + 48), (my + 82), (mw - 96), "left")
	LG.setColor(0.78, 0.82, 0.87)
	LG.printf(("파일명: map_" + L.tostring(sanitizeMapName(DevEditor.get("mapNameInput"))) + ".lua"), (mx + 36), (my + 120), (mw - 72), "center")
	UI_drawButton((mx + 44), (my + 148), 160, 44, "저장 확인", {1: 0.29, 2: 0.62, 3: 0.31}, {1: 1, 2: 1, 3: 1}, UI_isHovered((mx + 44), (my + 148), 160, 44, false), false, 10)
	UI_drawButton((mx + 236), (my + 148), 160, 44, "취소", {1: 0.44, 2: 0.26, 3: 0.22}, {1: 1, 2: 1, 3: 1}, UI_isHovered((mx + 236), (my + 148), 160, 44, false), false, 10)

func drawLandscapeMapEditorScreen(_x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.24, 0.51, 0.23)
	LG.rectangle("fill", 0, 0, LandscapeW, LandscapeH)
	LG.push()
	LG.translate((-L.floor_(World.get("camX"))), 0)
	if L.t(DevEditor.get("snapToGrid")):
		LG.setColor(1, 1, 1, 0.08)
		for gx in L.irange(0, World.get("mapW"), DevEditor.get("gridSize")):
			LG.line(gx, 76, gx, World.get("mapH"))
		for gy in L.irange(96, World.get("mapH"), DevEditor.get("gridSize")):
			LG.line(0, gy, World.get("mapW"), gy)
	LG.setColor(1, 1, 1, 0.22)
	LG.line(L.div(World.get("mapW"), 2), 90, L.div(World.get("mapW"), 2), (World.get("mapH") - 40))
	drawMergedRivers()
	if L.t(hasValidSpot(World.get("blueBasePos"))):
		LG.setColor(0.32, 0.61, 0.99, 0.45)
		LG.rectangle("fill", (World.get("blueBasePos").get("x") - 32), (World.get("blueBasePos").get("y") - 32), 64, 64, 8)
		LG.setColor(0.64, 0.89, 0.96, 0.95)
		LG.rectangle("line", (World.get("blueBasePos").get("x") - 32), (World.get("blueBasePos").get("y") - 32), 64, 64, 8)
		LG.setColor(1, 1, 1)
		LG.printf("아군본성", (World.get("blueBasePos").get("x") - 42), (World.get("blueBasePos").get("y") - 8), 84, "center")
	if L.t(hasValidSpot(World.get("redBasePos"))):
		LG.setColor(0.96, 0.33, 0.28, 0.45)
		LG.rectangle("fill", (World.get("redBasePos").get("x") - 32), (World.get("redBasePos").get("y") - 32), 64, 64, 8)
		LG.setColor(0.91, 0.66, 0.53, 0.95)
		LG.rectangle("line", (World.get("redBasePos").get("x") - 32), (World.get("redBasePos").get("y") - 32), 64, 64, 8)
		LG.setColor(1, 1, 1)
		LG.printf("적군본성", (World.get("redBasePos").get("x") - 42), (World.get("redBasePos").get("y") - 8), 84, "center")
	var __it258 = {1: World.get("blueMinePos"), 2: World.get("redMinePos")}
	for mi in L.ipairs(__it258):
		var gm = __it258[mi]
		LG.setColor(0.98, 0.81, 0.3, 0.45)
		LG.rectangle("fill", (gm.get("x") - 28), (gm.get("y") - 28), 56, 56, 8)
		LG.setColor(1.0, 0.88, 0.38, 0.95)
		LG.rectangle("line", (gm.get("x") - 28), (gm.get("y") - 28), 56, 56, 8)
		LG.setColor(1, 1, 1)
		LG.printf(("아군금광" if (mi == 1) else "적군금광"), (gm.get("x") - 42), (gm.get("y") - 8), 84, "center")
	if L.t(hasValidSpot(World.get("blueDefenseSpot"))):
		LG.setColor(0.48, 0.81, 0.48, 0.42)
		LG.rectangle("fill", (World.get("blueDefenseSpot").get("x") - 28), (World.get("blueDefenseSpot").get("y") - 28), 56, 56, 8)
		LG.setColor(0.58, 0.88, 0.56, 0.95)
		LG.rectangle("line", (World.get("blueDefenseSpot").get("x") - 28), (World.get("blueDefenseSpot").get("y") - 28), 56, 56, 8)
		LG.setColor(1, 1, 1)
		LG.printf("아군방어탑", (World.get("blueDefenseSpot").get("x") - 44), (World.get("blueDefenseSpot").get("y") - 8), 88, "center")
	if L.t(hasValidSpot(World.get("redDefenseSpot"))):
		LG.setColor(0.93, 0.41, 0.44, 0.42)
		LG.rectangle("fill", (World.get("redDefenseSpot").get("x") - 28), (World.get("redDefenseSpot").get("y") - 28), 56, 56, 8)
		LG.setColor(1.0, 0.54, 0.54, 0.95)
		LG.rectangle("line", (World.get("redDefenseSpot").get("x") - 28), (World.get("redDefenseSpot").get("y") - 28), 56, 56, 8)
		LG.setColor(1, 1, 1)
		LG.printf("적군방어탑", (World.get("redDefenseSpot").get("x") - 44), (World.get("redDefenseSpot").get("y") - 8), 88, "center")
	var __it259 = World.get("blueSlots")
	for i in L.ipairs(__it259):
		var sl = __it259[i]
		LG.setColor(0.37, 0.73, 0.93, 0.45)
		LG.rectangle("fill", (sl.get("x") - 26), (sl.get("y") - 26), 52, 52, 7)
		LG.setColor(0.78, 0.91, 0.93, 0.95)
		LG.rectangle("line", (sl.get("x") - 26), (sl.get("y") - 26), 52, 52, 7)
		LG.setColor(1, 1, 1)
		LG.printf(("아군#" + L.tostring(i)), (sl.get("x") - 36), (sl.get("y") - 8), 72, "center")
	var __it260 = World.get("redSlots")
	for i_2 in L.ipairs(__it260):
		var sl_2 = __it260[i_2]
		LG.setColor(1.0, 0.38, 0.32, 0.45)
		LG.rectangle("fill", (sl_2.get("x") - 26), (sl_2.get("y") - 26), 52, 52, 7)
		LG.setColor(0.9, 0.82, 0.8, 0.95)
		LG.rectangle("line", (sl_2.get("x") - 26), (sl_2.get("y") - 26), 52, 52, 7)
		LG.setColor(1, 1, 1)
		LG.printf(("적군#" + L.tostring(i_2)), (sl_2.get("x") - 36), (sl_2.get("y") - 8), 72, "center")
	var __it261 = World.get("trees")
	for _u in L.ipairs(__it261):
		var tr = __it261[_u]
		drawTree(tr.get("x"), tr.get("y"))
	var __it262 = World.get("rocks")
	for _u_2 in L.ipairs(__it262):
		var rk = __it262[_u_2]
		drawRock(rk)
	var __it263 = World.get("bushes")
	for _u_3 in L.ipairs(__it263):
		var bs = __it263[_u_3]
		drawBush(bs)
	var __m = UI_getMousePos(false)
	var mx = __m[0] if __m.size() > 0 else null
	var my = __m[1] if __m.size() > 1 else null
	if ((my > 76) and (not L.t(DevEditor.get("saveModalOpen")))):
		var curTool = DevEditor.get("tools").get(L.k(DevEditor.get("toolIndex")))
		var __m_2 = snapDevCoord((mx + World.get("camX")), my, (isTerrainDevTool(curTool.get("id")) if ((not L.t(DevEditor.get("removeMode"))) and L.t(curTool)) else (curTool if (not L.t(DevEditor.get("removeMode"))) else (not L.t(DevEditor.get("removeMode"))))))
		var sx = __m_2[0] if __m_2.size() > 0 else null
		var sy = __m_2[1] if __m_2.size() > 1 else null
		if L.t(DevEditor.get("removeMode")):
			LG.setColor(0.94, 0.32, 0.27, 0.85)
			LG.rectangle("line", (sx - 28), (sy - 28), 56, 56, 6)
		elif (L.t(curTool) and (curTool.get("id") == "river")):
			LG.setColor(0.55, 0.85, 0.94, 0.75)
			LG.setLineWidth(2)
			LG.ellipse("line", sx, sy, 52, 36)
			LG.setLineWidth(1)
		elif L.t(curTool):
			LG.setColor(curTool.get("color").get(1), curTool.get("color").get(2), curTool.get("color").get(3), 0.65)
			LG.rectangle("line", (sx - 24), (sy - 24), 48, 48, 6)
	LG.pop()
	var bDef = (1 if L.t(hasValidSpot(World.get("blueDefenseSpot"))) else 0)
	var rDef = (1 if L.t(hasValidSpot(World.get("redDefenseSpot"))) else 0)
	LG.setColor(0.09, 0.12, 0.2, 0.97)
	LG.rectangle("fill", 0, 0, World.get("winW"), 76)
	LG.setColor(0.45, 0.67, 0.91, 0.35)
	LG.rectangle("fill", 0, 74, World.get("winW"), 2)
	LG.setColor(1.0, 0.88, 0.39)
	LG.lprint(("가로형 맵에디터 | 아군건물:" + L.tostring(L.length(World.get("blueSlots"))) + "/5 · 적군건물:" + L.tostring(L.length(World.get("redSlots"))) + "/5 · 아군방어탑:" + L.tostring(bDef) + "/1 · 적군방어탑:" + L.tostring(rDef) + "/1 · 금광: 진영별 1개(좌/우 클릭)"), 12, 14)
	var actionBtns = getDevActionButtonRects()
	var noSaveModal = (not L.t(DevEditor.get("saveModalOpen")))
	UI_drawButton(actionBtns.get("remove").get("x"), actionBtns.get("remove").get("y"), actionBtns.get("remove").get("w"), actionBtns.get("remove").get("h"), ("제거 (ON)" if L.t(DevEditor.get("removeMode")) else "제거"), ({1: 0.82, 2: 0.22, 3: 0.24} if L.t(DevEditor.get("removeMode")) else {1: 0.2, 2: 0.24, 3: 0.34}), {1: 1, 2: 1, 3: 1}, (UI_isHovered(actionBtns.get("remove").get("x"), actionBtns.get("remove").get("y"), actionBtns.get("remove").get("w"), actionBtns.get("remove").get("h"), false) if L.t(noSaveModal) else noSaveModal), false, 7)
	UI_drawButton(actionBtns.get("clear").get("x"), actionBtns.get("clear").get("y"), actionBtns.get("clear").get("w"), actionBtns.get("clear").get("h"), "모두 제거", {1: 0.52, 2: 0.18, 3: 0.2}, {1: 1, 2: 1, 3: 1}, (UI_isHovered(actionBtns.get("clear").get("x"), actionBtns.get("clear").get("y"), actionBtns.get("clear").get("w"), actionBtns.get("clear").get("h"), false) if L.t(noSaveModal) else noSaveModal), false, 7)
	UI_drawButton(actionBtns.get("save").get("x"), actionBtns.get("save").get("y"), actionBtns.get("save").get("w"), actionBtns.get("save").get("h"), "맵 저장", {1: 0.18, 2: 0.6, 3: 0.34}, {1: 1, 2: 1, 3: 1}, (UI_isHovered(actionBtns.get("save").get("x"), actionBtns.get("save").get("y"), actionBtns.get("save").get("w"), actionBtns.get("save").get("h"), false) if L.t(noSaveModal) else noSaveModal), false, 7)
	UI_drawButton(actionBtns.get("exit").get("x"), actionBtns.get("exit").get("y"), actionBtns.get("exit").get("w"), actionBtns.get("exit").get("h"), "에디터 나가기", {1: 0.68, 2: 0.2, 3: 0.22}, {1: 1, 2: 1, 3: 1}, (UI_isHovered(actionBtns.get("exit").get("x"), actionBtns.get("exit").get("y"), actionBtns.get("exit").get("w"), actionBtns.get("exit").get("h"), false) if L.t(noSaveModal) else noSaveModal), false, 7)
	var __it264 = DevEditor.get("tools")
	for i_3 in L.ipairs(__it264):
		var t = __it264[i_3]
		var __m_3 = getDevToolButtonRect(i_3)
		var bx = __m_3[0] if __m_3.size() > 0 else null
		var by = __m_3[1] if __m_3.size() > 1 else null
		var bw = __m_3[2] if __m_3.size() > 2 else null
		var bh = __m_3[3] if __m_3.size() > 3 else null
		var sel = ((not L.t(DevEditor.get("removeMode"))) and (i_3 == DevEditor.get("toolIndex")))
		var hov = (UI_isHovered(bx, by, bw, bh, false) if L.t(noSaveModal) else noSaveModal)
		LG.setColor((t.get("color").get(1) if L.t(sel) else (0.25 if L.t(hov) else 0.16)), (t.get("color").get(2) if L.t(sel) else (0.29 if L.t(hov) else 0.2)), (t.get("color").get(3) if L.t(sel) else (0.38 if L.t(hov) else 0.28)))
		LG.rectangle("fill", bx, by, bw, bh, 6)
		if L.t(sel):
			LG.setColor(1, 1, 1, 0.18)
			LG.rectangle("fill", (bx + 2), (by + 1), (bw - 4), (bh * 0.44), 5)
		LG.setLineWidth((2 if L.t(sel) else 1))
		LG.setColor((1.0 if L.t(sel) else (0.85 if L.t(hov) else 0.45)), (0.95 if L.t(sel) else (0.9 if L.t(hov) else 0.5)), (0.65 if L.t(sel) else (1.0 if L.t(hov) else 0.58)))
		LG.rectangle("line", bx, by, bw, bh, 6)
		LG.setLineWidth(1)
		LG.setColor((0.06 if L.t(sel) else 0.93), (0.06 if L.t(sel) else 0.95), (0.08 if L.t(sel) else 0.98))
		LG.printf(t.get("label"), (bx + 2), (by + 5), (bw - 4), "center")
	if (DevEditor.get("msgTimer") > 0):
		UI_drawPanel(14, 82, 660, 28, 8, {1: 0.06, 2: 0.09, 3: 0.14, 4: 0.84}, {1: 0.45, 2: 0.9, 3: 0.65, 4: 0.6}, 1.2)
		LG.setColor(0.85, 0.97, 0.92)
		LG.printf(DevEditor.get("msg"), 24, 88, 640, "left")
	if L.t(DevEditor.get("saveModalOpen")):
		drawSaveMapModal()

func drawTreeItem(t = null, _x1 = null, _x2 = null, _x3 = null):
	drawTree(t.get("x"), t.get("y"), t.get("kind"))

func depthStaticPrepare(_x1 = null, _x2 = null, _x3 = null):
	var sig = 0
	var n = 0
	var __it265 = World.get("rocks")
	for _u in L.ipairs(__it265):
		var r = __it265[_u]
		n = (n + 1)
		sig = ((sig + (r.get("x") * 1.31)) + (r.get("y") * 0.77))
	var __it266 = (World.get("decos") if L.t(World.get("decos")) else {})
	for _u_2 in L.ipairs(__it266):
		var d = __it266[_u_2]
		n = (n + 1)
		sig = ((sig + (d.get("x") * 0.59)) + (d.get("y") * 1.43))
	var __it267 = World.get("trees")
	for _u_3 in L.ipairs(__it267):
		var t = __it267[_u_3]
		n = (n + 1)
		sig = (((sig + (t.get("x") * 1.07)) + (t.get("y") * 0.43)) + ((t.get("kind") if L.t(t.get("kind")) else 0) * 3.3))
	sig = ((sig + (n * 100003)) + (7 if L.t(World.get("viewRot")) else 0))
	if (sig == depthStatic.get("sig")):
		return
	var L2 = {}
	var k = 0
	var rot = World.get("viewRot")
	var __it268 = World.get("rocks")
	for _u_4 in L.ipairs(__it268):
		var r_2 = __it268[_u_4]
		k = (k + 1)
		L2[L.k(k)] = {"y": ((6 - r_2.get("x")) if L.t(rot) else (r_2.get("y") + 6)), "fn": drawRock, "a": r_2, "ax": r_2.get("x"), "ay": r_2.get("y")}
	var __it269 = (World.get("decos") if L.t(World.get("decos")) else {})
	for _u_5 in L.ipairs(__it269):
		var d_2 = __it269[_u_5]
		k = (k + 1)
		L2[L.k(k)] = {"y": ((-d_2.get("x")) if L.t(rot) else d_2.get("y")), "fn": drawDeco, "a": d_2, "ax": d_2.get("x"), "ay": d_2.get("y")}
	var __it270 = World.get("trees")
	for _u_6 in L.ipairs(__it270):
		var t_2 = __it270[_u_6]
		k = (k + 1)
		L2[L.k(k)] = {"y": ((16 - t_2.get("x")) if L.t(rot) else (t_2.get("y") + 16)), "fn": drawTreeItem, "a": t_2, "ax": t_2.get("x"), "ay": t_2.get("y")}
	var __lf271 = func(p = null, q = null, _x1 = null, _x2 = null, _x3 = null):
		return (p.get("y") < q.get("y"))
	L.tsort(L2, __lf271)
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

func love_draw(_x1 = null, _x2 = null, _x3 = null):
	if (L.t(DevEditor.get("active")) or (World.get("gamePhase") != "title")):
		LG.clear(0, 0, 0)
		LG.push()
		LG.translate(Screen.get("ox"), Screen.get("oy"))
		LG.scale(Screen.get("scale"), Screen.get("scale"))
		if (((Screen.get("scale") != 1) or (Screen.get("ox") != 0)) or (Screen.get("oy") != 0)):
			var VW = BattleW
			var VH = BattleH
			if L.t(DevEditor.get("active")):
				var __a272 = LandscapeW
				var __a273 = LandscapeH
				VW = __a272
				VH = __a273
			LG.setScissor(Screen.get("ox"), Screen.get("oy"), L.ceil_((VW * Screen.get("scale"))), L.ceil_((VH * Screen.get("scale"))))
		if L.t(DevEditor.get("active")):
			drawLandscapeMapEditorScreen()
		else:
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
		return

func drawBattleScreen(_x1 = null, _x2 = null, _x3 = null):
	var W = BattleW
	var H = BattleH
	LG.setColor(0.09, 0.1, 0.16)
	LG.rectangle("fill", 0, 0, W, H)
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
	var __it274 = (World.get("ponds") if L.t(World.get("ponds")) else {})
	for _u in L.ipairs(__it274):
		var p = __it274[_u]
		drawPond(p)
	var __it275 = World.get("bushes")
	for _u_2 in L.ipairs(__it275):
		var b = __it275[_u_2]
		drawBush(b)
	drawSummonFx(true)
	depthStaticPrepare()
	var __it276 = (World.get("sheep") if L.t(World.get("sheep")) else {})
	for _u_3 in L.ipairs(__it276):
		var s = __it276[_u_3]
		depthPush((s.get("y") + 4), drawSheep, s, null, s.get("x"), s.get("y"))
	var bm = World.get("blueMinePos")
	var rm = World.get("redMinePos")
	if (not L.t(ClashMode.on)):
		depthPush((bm.get("y") + 20), drawMine, bm, null, bm.get("x"), bm.get("y"))
		depthPush((rm.get("y") + 20), drawMine, rm, null, rm.get("x"), rm.get("y"))
	var bbp = World.get("blueBasePos")
	var rbp = World.get("redBasePos")
	depthPush((bbp.get("y") + 40), drawBase, "blue", null, bbp.get("x"), bbp.get("y"))
	depthPush((rbp.get("y") + 40), drawBase, "red", null, rbp.get("x"), rbp.get("y"))
	var __it277 = World.get("blueSlots")
	for _u_4 in L.ipairs(__it277):
		var slot = __it277[_u_4]
		if L.t(slot.get("building")):
			depthPush((slot.get("y") + 30), drawBuilding, slot, "blue", slot.get("x"), slot.get("y"))
	var __it278 = World.get("redSlots")
	for _u_5 in L.ipairs(__it278):
		var slot_2 = __it278[_u_5]
		if L.t(slot_2.get("building")):
			depthPush((slot_2.get("y") + 30), drawBuilding, slot_2, "red", slot_2.get("x"), slot_2.get("y"))
	var __it279 = World.get("workers")
	for _u_6 in L.ipairs(__it279):
		var w = __it279[_u_6]
		depthPush((w.get("y") + 12), drawWorker, w, null, w.get("x"), w.get("y"))
	var __it280 = World.get("units")
	for _u_7 in L.ipairs(__it280):
		var u = __it280[_u_7]
		depthPush(((u.get("y") + 14) + (40 if L.t(u.get("isAir")) else 0)), drawUnit, u, null, u.get("x"), u.get("y"))
	depthDrawAll()
	var pv = World.get("petVis")
	var pp = World.get("petPillar")
	var ax = ((pv.get("x") if L.t(pv) else (pp.get("x") if L.t(pp) else pp)) if L.t((pv.get("x") if L.t(pv) else (pp.get("x") if L.t(pp) else pp))) else 0)
	var ay = ((pv.get("y") if L.t(pv) else (pp.get("y") if L.t(pp) else pp)) if L.t((pv.get("y") if L.t(pv) else (pp.get("y") if L.t(pp) else pp))) else 0)
	World_uprightBegin(ax, ay)
	drawPetVis()
	World_uprightEnd()
	drawSummonFx(false)
	drawProjectilesAndFx()
	var __it281 = World.get("areaEffects")
	for _u_8 in L.ipairs(__it281):
		var fx = __it281[_u_8]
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
	var __it282 = World.get("attackLines")
	for _u_11 in L.ipairs(__it282):
		var line = __it282[_u_11]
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
	var __it283 = World.get("popups")
	for _u_12 in L.ipairs(__it283):
		var p_2 = __it283[_u_12]
		World_uprightBegin(p_2.get("x"), p_2.get("y"))
		LG.setColor(0, 0, 0, (0.5 * L.lmin(1, p_2.get("timer"))))
		LG.printf(p_2.get("text"), (p_2.get("x") - 69), (p_2.get("y") + 1), 140, "center")
		LG.setColor(p_2.get("color").get(1), p_2.get("color").get(2), p_2.get("color").get(3), L.lmin(1, p_2.get("timer")))
		LG.printf(p_2.get("text"), (p_2.get("x") - 70), p_2.get("y"), 140, "center")
		World_uprightEnd()
	var dnFont = LG.getFont()
	var __it284 = (World.get("dmgNums") if L.t(World.get("dmgNums")) else {})
	for _u_13 in L.ipairs(__it284):
		var d = __it284[_u_13]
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
	var __m_6 = getWorkerCurrentAndTotal("blue")
	var bCurW = __m_6[0] if __m_6.size() > 0 else null
	var bTotW = __m_6[1] if __m_6.size() > 1 else null
	var bUnits = countUnits("blue")
	var rUnits = countUnits("red")
	var hudB = teamRGB("blue")
	var hudR = teamRGB("red")
	var opp = World.get("opponent")
	var hf = LG.getFont()
	var cfh = hf.getHeight()
	var topH = (World.get("VIEW_TOP") - 6)
	var botY = ((H - World.get("VIEW_BOTTOM")) + 6)
	if L.t(UISkin.ready_):
		LG.setColor(1, 1, 1)
		UISkin.nine(UISkin.sheets.get("wood"), 0, 0, W, topH, 0.5)
		UISkin.nine(UISkin.sheets.get("wood"), 0, botY, W, (H - botY), 0.5)
	else:
		LG.setColor(0.08, 0.11, 0.19, 0.92)
		LG.rectangle("fill", 0, 0, W, topH)
		LG.rectangle("fill", 0, botY, W, (H - botY))
	var bRatio = L.lmax(0, L.div(World.get("blueBaseHp"), baseMax("blue")))
	var rRatio = L.lmax(0, L.div(World.get("redBaseHp"), baseMax("red")))
	LobbyUI.drawAvatar((opp.get("skin") if L.t(opp) else "king"), teamColor("red"), 8, 8, 58, hudR)
	var oName = (opp.get("name") if L.t(opp) else ("적군 " + L.tostring((TeamArt.NAMES.get(L.k(teamColor("red"))) if L.t(TeamArt.NAMES.get(L.k(teamColor("red")))) else ""))))
	var oNs = L.lmin(1, L.div(206, L.lmax(1, hf.getWidth(oName))))
	LG.setColor(1, 1, 1)
	LG.lprint(oName, 74, (2 + L.div(((1 - oNs) * cfh), 2)), 0, oNs, oNs)
	LobbyUI.icon("medal", 290, 2, 22)
	LG.setColor(1.0, 0.92, 0.62)
	LG.lprint(L.tostring((opp.get("vp") if L.t(opp) else 0)), 314, 2, 0, 0.9, 0.9)
	if (not (L.t(UISkin.ready_) and L.t(UISkin.bar(72, 26, 296, 40, rRatio, hudR)))):
		LG.setColor(0.11, 0.1, 0.13)
		LG.rectangle("fill", 72, 36, 296, 20, 8)
		LG.setColor(hudR.get(1), hudR.get(2), hudR.get(3))
		LG.rectangle("fill", 72, 36, (296 * rRatio), 20, 8)
	var oInfo = (L.tostring((("[" + L.tostring(opp.get("country")) + "] Lv." + L.tostring(opp.get("level")) + " · ") if L.t(opp) else "")) + "건물 " + L.tostring(countBuildings("red")) + "/" + L.tostring(getMaxBuildings("red")))
	var oIs = L.lmin(0.85, L.div(284, L.lmax(1, hf.getWidth(oInfo))))
	LG.setColor(0, 0, 0, 0.6)
	LG.rectangle("fill", 8, 72, 362, 30, 8)
	LG.setColor(0.96, 0.86, 0.81)
	LG.printf(oInfo, 74, (87 - L.div((cfh * oIs), 2)), L.div(290, oIs), "left", 0, oIs, oIs)
	var mins = L.floor_(L.div(World.get("gameTimer"), 60))
	var secs = L.floor_(L.mod(World.get("gameTimer"), 60))
	var clkX = 380
	var clkY = 6
	var clkW = 262
	var clkH = 50
	UI_drawPanel(clkX, clkY, clkW, clkH, 12, {1: 0.1, 2: 0.12, 3: 0.2, 4: 0.97}, ({1: 0.95, 2: 0.82, 3: 0.35, 4: 0.85} if L.t(World.get("spawnEnabled")) else {1: 1.0, 2: 0.32, 3: 0.32, 4: 0.98}), 1.8)
	LobbyUI.icon("clock", (clkX + 22), (clkY + 10), 30)
	LG.setColor(1, (0.95 if L.t(World.get("spawnEnabled")) else 0.4), (0.65 if L.t(World.get("spawnEnabled")) else 0.4))
	LG.printf((L.format("%02d:%02d", [mins, secs]) if L.t(World.get("spawnEnabled")) else "결판!"), (clkX + 54), ((clkY + L.div(clkH, 2)) - L.div((cfh * 1.3), 2)), L.div((clkW - 70), 1.3), "center", 0, 1.3, 1.3)
	var totU = (bUnits + rUnits)
	var blueRatio = (L.div(bUnits, totU) if (totU > 0) else 0.5)
	var ugX = clkX
	var ugY = 62
	var ugW = clkW
	var ugH = 40
	LG.setColor(0.08, 0.11, 0.19, 0.82)
	LG.rectangle("fill", ugX, ugY, ugW, ugH, 10)
	LG.setColor(hudB.get(1), hudB.get(2), hudB.get(3))
	LG.printf(L.tostring(bUnits), (ugX + 4), ((ugY + L.div(ugH, 2)) - L.div(cfh, 2)), 40, "center")
	LG.setColor(hudR.get(1), hudR.get(2), hudR.get(3))
	LG.printf(L.tostring(rUnits), ((ugX + ugW) - 44), ((ugY + L.div(ugH, 2)) - L.div(cfh, 2)), 40, "center")
	var barX = (ugX + 48)
	var barW = (ugW - 96)
	LG.setColor(hudR.get(1), hudR.get(2), hudR.get(3), 0.9)
	LG.rectangle("fill", barX, (ugY + 16), barW, 8, 4)
	LG.setColor(hudB.get(1), hudB.get(2), hudB.get(3), 0.95)
	LG.rectangle("fill", barX, (ugY + 16), (barW * blueRatio), 8, 4)
	LG.setColor(1, 1, 1)
	LG.rectangle("fill", ((barX + (barW * blueRatio)) - 2), (ugY + 12), 4, 16)
	var eb = UI.get("emoteBtn")
	var pb = UI.get("pauseBtn")
	UI_drawButton(eb.get("x"), eb.get("y"), eb.get("w"), eb.get("h"), "", {1: 0.21, 2: 0.24, 3: 0.33}, {1: 1, 2: 1, 3: 1}, UI_isHovered(eb.get("x"), eb.get("y"), eb.get("w"), eb.get("h"), false), false, 10)
	var eis = (L.lmin(eb.get("w"), eb.get("h")) - 12)
	LobbyUI.icon("chat", (eb.get("x") + L.div((eb.get("w") - eis), 2)), (eb.get("y") + L.div((eb.get("h") - eis), 2)), eis)
	UI_drawButton(pb.get("x"), pb.get("y"), pb.get("w"), pb.get("h"), "", {1: 0.21, 2: 0.24, 3: 0.33}, {1: 1, 2: 1, 3: 1}, UI_isHovered(pb.get("x"), pb.get("y"), pb.get("w"), pb.get("h"), false), false, 10)
	var pis = (L.lmin(pb.get("w"), pb.get("h")) - 12)
	LobbyUI.icon("pause", (pb.get("x") + L.div((pb.get("w") - pis), 2)), (pb.get("y") + L.div((pb.get("h") - pis), 2)), pis)
	var myY = (botY + 4)
	LobbyUI.drawAvatar(Account.get("skinId"), teamColor("blue"), 8, (myY + 2), 58, hudB)
	if L.t(World.get("petVis")):
		World["petThumbs"] = (World.get("petThumbs") if L.t(World.get("petThumbs")) else {})
		var pid = World.get("petVis").get("id")
		if (World.get("petThumbs").get(L.k(pid)) == null):
			World.get("petThumbs")[L.k(pid)] = false
			var path = ("art/pets/" + L.tostring(pid) + "_thumb.png")
			if L.t(LOV.filesystem_getInfo(path)):
				var __m_7 = L.pcall(Callable(LG, "newImage"), [path])
				var ok = __m_7[0] if __m_7.size() > 0 else null
				var im = __m_7[1] if __m_7.size() > 1 else null
				if L.t(ok):
					World.get("petThumbs")[L.k(pid)] = im
		var im_2 = World.get("petThumbs").get(L.k(pid))
		var px = 44
		var py = (myY + 34)
		var ps = 30
		var pc = World.get("petVis").get("color")
		LG.setColor(0, 0, 0, 0.5)
		LG.rectangle("fill", (px - 1), (py + 1), (ps + 2), (ps + 2), 8)
		LG.setColor(pc.get(1), pc.get(2), pc.get(3))
		LG.rectangle("fill", (px - 2), (py - 2), (ps + 4), (ps + 4), 8)
		if L.t(im_2):
			LG.setColor(1, 1, 1)
			LG.draw(im_2, px, py, 0, L.div(ps, im_2.getWidth()), L.div(ps, im_2.getHeight()))
		LG.setColor(0, 0, 0, 0.7)
		LG.rectangle("fill", ((px + ps) - 18), ((py + ps) - 10), 22, 13, 4)
		LG.setColor(1, 1, 1)
		LG.lprint(L.tostring(World.get("petVis").get("lv")), ((px + ps) - 14), ((py + ps) - 11), 0, 0.6, 0.6)
	LG.setColor(1, 1, 1)
	var myNm = (Account.get("nickname") if L.t(Account.get("nickname")) else "나")
	var myNs = L.lmin(1, L.div(206, L.lmax(1, hf.getWidth(myNm))))
	LG.lprint(myNm, 74, (myY + L.div(((1 - myNs) * cfh), 2)), 0, myNs, myNs)
	LobbyUI.icon("medal", 290, myY, 22)
	LG.setColor(1.0, 0.92, 0.62)
	LG.lprint(L.tostring((Account.get("vp") if L.t(Account.get("vp")) else 0)), 314, myY, 0, 0.9, 0.9)
	if (not (L.t(UISkin.ready_) and L.t(UISkin.bar(72, (myY + 24), 296, 40, bRatio, hudB)))):
		LG.setColor(0.11, 0.1, 0.13)
		LG.rectangle("fill", 72, (myY + 34), 296, 20, 8)
		LG.setColor(hudB.get(1), hudB.get(2), hudB.get(3))
		LG.rectangle("fill", 72, (myY + 34), (296 * bRatio), 20, 8)
	var respawnInfo = ((" (+" + L.tostring(L.format("%.0f", [World.get("blueWorkerRespawnQueue").get(1)])) + "s)") if ((L.length(World.get("blueWorkerRespawnQueue")) > 0) and L.t(World.get("spawnEnabled"))) else "")
	var myInfo = ("일꾼 " + L.tostring(bCurW) + "/" + L.tostring(bTotW) + L.tostring(respawnInfo) + " · 건물 " + L.tostring(countBuildings("blue")) + "/" + L.tostring(getMaxBuildings("blue")))
	if L.t(ClashMode.on):
		var rc = 0
		var bc = 0
		var __it285 = World.get("redSlots")
		for _u_14 in L.ipairs(__it285):
			var sl = __it285[_u_14]
			if (L.t(sl.get("crownTower")) and (sl.get("hp") > 0)):
				rc = (rc + 1)
		var __it286 = World.get("blueSlots")
		for _u_15 in L.ipairs(__it286):
			var sl_2 = __it286[_u_15]
			if (L.t(sl_2.get("crownTower")) and (sl_2.get("hp") > 0)):
				bc = (bc + 1)
		myInfo = ("무너뜨린 탑 " + L.tostring((2 - rc)) + " · 잃은 탑 " + L.tostring((2 - bc)))
	var mIs = L.lmin(0.95, L.div(318, L.lmax(1, hf.getWidth(myInfo))))
	LG.setColor(0, 0, 0, 0.6)
	LG.rectangle("fill", 380, (myY + 12), 332, 40, 8)
	LG.setColor(0.87, 0.94, 0.95)
	LG.printf(myInfo, 387, ((myY + 32) - L.div((cfh * mIs), 2)), L.div(318, mIs), "center", 0, mIs, mIs)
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
		bubble.call(12, ((World.get("VIEW_TOP") + 62) if L.t(bannerOn) else (World.get("VIEW_TOP") + 8)), World.get("oppEmote").get("text"), false, false)
	var bnY = (World.get("VIEW_TOP") + 2)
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
	if (not L.t(ClashMode.on)):
		drawDeckSkills()
	if L.t(UI.get("emoteOpen")):
		for i in L.ipairs(EMOTES):
			var txt_3 = EMOTES[i]
			var ex = ((eb.get("x") + eb.get("w")) - 104)
			var ey = (((eb.get("y") + eb.get("h")) + 8) + ((i - 1) * 50))
			UI_drawPanel(ex, ey, 104, 46, 10, {1: 0.98, 2: 0.96, 3: 0.9, 4: 0.98}, {1: 0.3, 2: 0.3, 3: 0.4, 4: 1}, 1.5)
			LG.setColor(0.15, 0.1, 0.1)
			LG.printf(txt_3, ex, ((ey + 23) - L.div(cfh, 2)), 104, "center")
	if L.t(ClashMode.on):
		clashDrawHand(W, H)
	var canToggleAuto = (((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle")) and (not L.t(anyModalOpen())))
	var ab = UI.get("autoBattleBtn")
	if (not L.t(ClashMode.on)):
		UI_drawButton(ab.get("x"), ab.get("y"), ab.get("w"), ab.get("h"), "", ({1: 0.14, 2: 0.62, 3: 0.44} if L.t(UI.get("autoBattle")) else {1: 0.18, 2: 0.23, 3: 0.34}), {1: 1, 2: 1, 3: 1}, (UI_isHovered(ab.get("x"), ab.get("y"), ab.get("w"), ab.get("h"), false) if L.t(canToggleAuto) else canToggleAuto), (not L.t(canToggleAuto)), 9)
		LobbyUI.text("자동전투", ab.get("x"), (((ab.get("y") + L.div(ab.get("h"), 2)) - (cfh * 0.95)) - 2), ab.get("w"), "center", 0.95, {1: 1, 2: 1, 3: 1})
		LobbyUI.text(("ON" if L.t(UI.get("autoBattle")) else "OFF"), ab.get("x"), ((ab.get("y") + L.div(ab.get("h"), 2)) + 2), ab.get("w"), "center", 1.05, ({1: 0.6, 2: 1, 3: 0.7} if L.t(UI.get("autoBattle")) else {1: 0.8, 2: 0.84, 3: 0.9}))
	var db = UI.get("drawBtn")
	if (not L.t(ClashMode.on)):
		var canAfford = ((not L.t(anyModalOpen())) if ((L.t(World.get("spawnEnabled")) and (World.get("blueGold") >= db.get("cost"))) and ((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle"))) else (((World.get("gamePhase") == "prep") or (World.get("gamePhase") == "battle")) if (L.t(World.get("spawnEnabled")) and (World.get("blueGold") >= db.get("cost"))) else ((World.get("blueGold") >= db.get("cost")) if L.t(World.get("spawnEnabled")) else World.get("spawnEnabled"))))
		if L.t(canAfford):
			var pulse_2 = (0.5 + (0.5 * sin((LOV.timer_getTime() * 6))))
			LG.setColor(1.0, 0.91, 0.41, (0.25 + (0.4 * pulse_2)))
			LG.rectangle("fill", (db.get("x") - 6), (db.get("y") - 6), (db.get("w") + 12), (db.get("h") + 12), 18)
		UI_drawButton(db.get("x"), db.get("y"), db.get("w"), db.get("h"), "", {1: 0.95, 2: 0.67, 3: 0.18}, {1: 0.12, 2: 0.07, 3: 0.09}, (UI_isHovered(db.get("x"), db.get("y"), db.get("w"), db.get("h"), false) if L.t(canAfford) else canAfford), (not L.t(World.get("spawnEnabled"))), 14)
		var hs = (db.get("h") - 28)
		if L.t(UISkin.ready_):
			LG.setColor(1, 1, 1)
			UISkin.icon("hammer", (db.get("x") + 16), (db.get("y") + 14), hs)
		var tx0 = ((db.get("x") + hs) + 26)
		var tw0 = ((db.get("w") - hs) - 40)
		LG.setColor(0.28, 0.15, 0.11)
		var bTxt = ("건설" if L.t(World.get("spawnEnabled")) else "건설 종료")
		var bS = L.lmin(1.6, L.div(tw0, L.lmax(1, hf.getWidth(bTxt))))
		LG.printf(bTxt, tx0, (db.get("y") + 12), L.div(tw0, bS), "center", 0, bS, bS)
		var gTxt = (L.tostring(World.get("blueGold")) + " / " + L.tostring(db.get("cost")))
		var gS = L.lmin(1.35, L.div((tw0 - 40), L.lmax(1, hf.getWidth(gTxt))))
		var gW = (36 + (hf.getWidth(gTxt) * gS))
		var gx0 = (tx0 + L.div((tw0 - gW), 2))
		if L.t(UISkin.ready_):
			LG.setColor(1, 1, 1)
			UISkin.icon("gold", gx0, (db.get("y") + 66), 30)
		if L.t(canAfford):
			LG.setColor(0.19, 0.5, 0.2)
		else:
			LG.setColor(0.61, 0.15, 0.17)
		LG.lprint(gTxt, (gx0 + 36), ((db.get("y") + 81) - L.div((cfh * gS), 2)), 0, gS, gS)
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
