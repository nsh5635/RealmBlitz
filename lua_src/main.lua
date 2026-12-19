-- Lua 한 함수당 60개 업밸류(upvalue) 제한 방지를 위해 상태를 테이블로 구조화
local HeroRoster = require("hero_roster")
local HeroInv = require("hero_inventory")
local MetaSys = require("meta_systems")
local SaveSystem = require("save_system")
local SFX = require("sfx")
local Haptics = require("haptics")
local vibrate              -- v0.21.2 모바일 진동 (Account 아래에서 정의)
local HERO_UNLOCK_SEC = 90    -- v0.23.1 1분 30초 (v0.21.2: 2분)가 지나면 영웅 출전 가능 (건물을 모두 지어도 가능)
local Nav = require("pathfinding")
local TeamArt = require("team_art")
local StageMaps = require("stage_maps")
local Skin = require("ui_skin")          -- v0.10 Tiny Swords UI 스킨
local VillageScene = require("village_scene") -- v0.34 로비: 덱 마을
local LobbyHud = require("lobby_hud")         -- v0.35 새 로비 UI
local ProfileView = require("profile_view")   -- v0.35 프로필 창
local BadgeArt = require("badge_art")         -- v0.36.1 배지 깃발 10종
local DeckView = require("deck_view")         -- v0.36.1 내 전투 덱 창
local lobbyHudCtx, profileViewCtx            -- 아래에서 정의
local VILLAGE_DY = 24                        -- 마을을 이만큼 아래로 (위쪽 배지 띠에 성이 가리지 않게)
local LobbyUI = require("lobby_ui")       -- v0.13 프로필 · 보상 게이지 · 결과 화면
local StudioSplash = require("studio_splash") -- v0.26.0 별 스튜디오 로고 인트로 (인트로 시네마틱 앞)
local ArmyUI = require("army_ui")         -- v0.13 군대 화면 (건물 · 유닛 · 스킬 덱)
local ClashMode = require("clash_mode")   -- v0.30 카드 대전 규칙 (성 1 + 방어 타워 2 · 마나 · 덱 순환 손패)
local BattleDeck = require("battle_deck")
local VsScreen = require("vs_screen")
local PxFx = require("px_fx")
local RaceSyn = require("race_synergy")
local BuildingUp = require("building_up")   -- v0.40.0 전투 덱 12장 (유닛 8 + 스킬 2 + 건물 2)
local UnitCatalog = require("unit_catalog")   -- v0.31 카드 유닛 목록 (종족 · 그림 · 능력치)
local CardGrade = require("card_grade")     -- v0.31 카드 등급 4단계 (그림이 바뀜)
local DeckDial = require("deck_dial")       -- v0.31 손에 쥔 부채꼴 회전 덱
local CardFace = require("card_face")       -- v0.31 매직 더 개더링식 카드 앞면
local MatchNames = require("match_names") -- 매칭 상대 아이디 (한·영·중·일 각 100개)
StageMaps.setParser(SaveSystem.parse)
local buildNavGrid  -- 아래에서 정의 (resetGame에서 사용하므로 미리 선언)
local spawnSpriteFx -- 아래에서 정의 (건설 카드 적용 시 사용)
local assignLane, laneMove   -- v0.20 유닛 AI (아래에서 정의)


local Tut                    -- v0.21.2 인트로 도움말 버튼에서 사용
local deckSlotPos            -- v0.20.2 스킬 칸 위치 (튜토리얼에서도 사용)
local clashSetup, clashUpdate, clashDrawHand, clashMousePressed, clashResolveTime, clashMouseMoved, clashMouseReleased, clashDialUpdate   -- v0.30 카드 대전 (아래에서 정의)

local heroBtnPos             -- v0.20 영웅 등장 버튼 위치 (아래에서 정의)
local AI_RALLY_DX = 330          -- 본성에서 집결 지점까지 거리
local AI_AGGRO_MELEE = 230       -- 근접 유닛이 길을 벗어나 적을 쫓는 거리
local AI_AGGRO_RANGED_PLUS = 130 -- 원거리 유닛: 사거리 + 이 거리 안의 적을 쫓음
local AI_LANE_Y = { 205, 370, 535 }
local AI_FLANKER = { Horseman = true, Berserker = true, Griffin = true, SkyKnight = true, PetOwl = true }
-- v0.24.0 영웅 전용 유닛: 기본 유닛 종류 (궁수·마법사 계열 판정) · 돌격형
local BT = HeroRoster.baseType
for _, e in ipairs(HeroRoster.EXCLUSIVE) do
    if e.flanker then AI_FLANKER[e.id] = true end
end
local initWeather, updateWeather, drawWeatherGround, drawWeatherWorld, drawWeatherScreen  -- 날씨 (아래에서 정의)
local updateMatching, startMatching, drawMatchingScreen                                   -- 매칭 (아래에서 정의)

local GAME_VERSION = "v0.30.0"   -- 업데이트할 때마다 올림 (인트로 상단에 표시)
local BUILD_ID = "2026-12-01 #15 (글꼴 · 음악 · VS 화면 · 스킬 조준)"

-- 출시 빌드에서는 false 유지 (개발자 메뉴·맵에디터 숨김). 타이틀 화면에서 F10으로 토글 가능.
local Assets = {
    spriteSheet = nil, frames = {}, currentFrame = 1, animTimer = 0,
    baseBlue = nil, baseRed = nil, mine = nil,
    treeImg = nil, treeQuad = nil, rockImg = nil, bushImg = nil,
    workerBlueImg = nil, workerRedImg = nil, workerQuads = {},
    towerBlueImg = nil, barracksBlueImg = nil,
    towerRedImg = nil, barracksRedImg = nil
}

-- 신규 계정 기본값 (저장 파일이 있으면 love.load에서 덮어씀)
local Account = {
    level = 1,
    exp = 0,
    maxExp = 100,
    gold = 600,
    gems = 20,
    stage = 1,
    maxStage = 1,
    playerColor = "Blue",   -- 내 왕(캐릭터) 색상. 설정에서 변경, 적은 항상 다른 색
    loggedIn = true,
    provider = "게스트 계정",
    graphicsQuality = "사각화(블록)",
    soundEnabled = true,
    vibrateOn = true,       -- v0.21.2 스킬 사용 때 진동
    aiLevel = 1,
    googleStoreLinked = false,
    appleStoreLinked = false
}
-- v0.21.2 모바일 진동 (설정에서 끌 수 있음)
-- v0.38.3 진동 무늬는 Haptics가 담당 (이름으로 부름)
vibrate = function(name)
    Haptics.play(name)
end

local PortraitW, PortraitH = 720, 1280
local PortraitWindowScale = 1.0 -- 9:16 비율 유지(모니터 높이에 맞춰 자동 축소)
local BattleW, BattleH = 720, 1280         -- v0.25: 전투도 세로 화면 (아군 아래 / 적군 위)

local World = {
    tutorialMatch = false,   -- v0.21 튜토리얼 판 (적 아주 약하게)
    winW = PortraitW, winH = PortraitH,
    mapW = 1400, mapH = 720,
    UNIT_SPEED_SCALE = 0.8,
    ATK_INTERVAL_MULT = 1.5,   -- v0.13: 모든 공격 간격 ×1.5 (피해량은 그대로)
    UNIT_ATK_MULT = 0.85,      -- v0.15: 유닛 공격력 살짝 낮춤 (×0.85)
    weather = "clear", weatherFx = nil, shake = 0, hitstop = 0, dmgNums = {},
    HERO_FIXED = true,         -- 영웅(왕)은 전장에 나오지 않음 (스킬만 사용)
    bgPath = nil, bgScale = 1,
    camX = 0, isDragging = false,
    gameTimer = 300,
    redExtraWorkerAt = nil,
    spawnEnabled = true,
    gamePhase = "title", -- "title" -> "prep" -> "battle" -> "dying" -> "gameover"
    winner = nil,
    heroDeathAnim = { active = false, team = nil, timer = 0, duration = 1.4 },
    BASE_HP_MAIN = 1500,
    BUILDING_HP = {
        barracks = 1000,
        mage_tower = 800,
        archery = 900,
        defense_tower = 650,
        gm_tower = 900,
        royal_guard_post = 1000,
        griffin_nest = 950
    },
    ROYAL_POST_COST = 250,
    GM_TOWER_COST = 300,
    blueBaseHp = 1500, redBaseHp = 1500,
    MAX_BUILDINGS = 5, MAX_CAP_LIMIT = 6, MAX_WORKERS = 6,
    INITIAL_AUTO_WORKERS = 3,
    WORKER_RESPAWN_DELAY = 9.0,          -- v0.15: 5 → 9초 (리스폰 느리게)
    WORKER_AUTO_PRODUCE_INTERVAL = 11.0, -- v0.15: 8 → 11초
    MINE_DURATION = 2.0,                 -- v0.15: 금광 채굴 1.5 → 2.0초 (살짝 느리게)
    MAX_CLASS_SKILL_LEVEL = 3,
    MAX_HERO_SKILL_UP = 1,
    blueWorkerChance = 20, redWorkerChance = 20,
    blueWorkerProduceTimer = 8.0, redWorkerProduceTimer = 8.0,
    START_GOLD = 150, blueGold = 150, redGold = 150, blueAiTimer = 1.6, redAiTimer = 2.2,
    redHeroId = "human",
    blueBasePos = { x = 110, y = 400 },
    blueMinePos = { x = 120, y = 175 },
    redBasePos  = { x = 1290, y = 400 },
    redMinePos  = { x = 1280, y = 175 },
    goldMineSpots = {}, -- 금광 위치 슬롯(최대 1개 제한)
    blueSlots = {}, redSlots = {},
    blueDefenseSpot = { x = 455, y = 390 },
    redDefenseSpot  = { x = 945, y = 390 },
    trees = {}, rocks = {}, bushes = {}, rivers = {}, grassPatches = {},
    ponds = {}, decos = {}, sheep = {}, clouds = {}, tileColor = 1, mapInfo = nil,
    cliffs = {}, groundSpec = nil, groundCanvas = nil, groundCanvasSpec = nil,
    baseHpMax = { blue = 1500, red = 1500 },
    workers = {}, units = {}, popups = {}, attackLines = {}, areaEffects = {}, projectiles = {}, spriteFx = {},
    blueWorkerRespawnQueue = {}, redWorkerRespawnQueue = {}
}

local UI = {
    settingsBtn = { x = PortraitW - 96, y = 118, w = 82, h = 82 },
    helpBtn = { x = PortraitW - 96, y = 214, w = 82, h = 82 },              -- v0.21.2 도움말(튜토리얼 다시 하기)          -- v0.15 인트로 개편
    introHeroCard = { x = 12, y = 106, w = 452, h = 187 },
    introChestBtn = { x = 34, y = 926, w = 104, h = 104 },   -- v0.20: 내비 바와 겹치지 않게 위로
    pillLevel = { x = 8, y = 16, w = 228, h = 62 },
    pillGold = { x = 246, y = 16, w = 228, h = 62 },
    pillGem = { x = 484, y = 16, w = 228, h = 62 },
    stageUpBtn  = { x = PortraitW / 2 - 115, y = 872, w = 230, h = 44 },
    deployBtn   = { x = PortraitW / 2 - 190, y = 930, w = 380, h = 124 },  -- v0.15: Higgsfield 전투 버튼
    armyBtns    = { { id = "hero", label = "영웅", sub = "부적 · 레벨 성장" }, { id = "units", label = "병사", sub = "유닛 영구 강화" }, { id = "skill", label = "스킬", sub = "영웅의 돌격 · 메테오 · 속성" } },
    drawBtn     = { x = 172, y = 1150, w = 378, h = 116, cost = 80 },   -- v0.25 세로 전투: 아래 가운데 큰 건설 버튼    -- v0.20.2: 왼쪽 아래로    -- v0.15: 크게    -- 아래 가운데 건설 버튼 (망치 · 골드/비용)
    emoteBtn    = { x = 508, y = 62, w = 52, h = 44 },    -- v0.38 세로 전투: 남은 시간 칸 왼쪽 (일시정지 아래)
    pauseBtn    = { x = 508, y = 12, w = 52, h = 44 },    -- v0.38 세로 전투: 남은 시간 칸 왼쪽
    pauseResumeBtn = { x = BattleW / 2 - 160, y = BattleH / 2 - 50, w = 320, h = 66 },   -- v0.25 세로 화면 가운데
    pauseQuitBtn   = { x = BattleW / 2 - 160, y = BattleH / 2 + 40, w = 320, h = 66 },
    emoteOpen   = false,
    heroSkillIcon = { x = 330, y = 612, size = 76 },                    -- 아래: 영웅 광역 마법
    kingSkillIcon = { x = 418, y = 612, size = 76 },                    -- 그 옆: 왕의 돌격 (왕 생존 시)
    surrenderBtn  = { x = 1176, y = 84, w = 90, h = 40 },
    autoBattleBtn = { x = 600, y = 994, w = 106, h = 56 },   -- v0.31 카드 대전: 맵 오른쪽 아래 유리 패널 (예전 562,1166,150,84)   -- v0.25 세로 전투: 오른쪽 아래 (건설 버튼 옆)
    armyMenuOpen = false,
    matching = nil,
    matchCancelBtn = { x = PortraitW / 2 - 120, y = 1136, w = 240, h = 56 },
    autoBattle = false,
    settingsModalOpen = false,
    surrenderConfirmOpen = false,
    choiceModalOpen = false,
    elementModalOpen = false,
    elementSkillModalOpen = false,
    currentChoices = {},
    pendingChoices = nil, -- 취소해도 유지되는 현재 카드 3장 (무료 리롤 방지)
    REROLL_COST = 30,
    drawBanner = { text = "", timer = 0, color = { 1, 1, 1 } }
}


-- 설정 화면 버튼 위치 (그리기·클릭 공용)
local SETTINGS = {
    panel = { x = 95, y = 270, w = 530, h = 560 },
    charRow = { x = 140, y = 350, w = 440, h = 104 },
    prev = { x = 452, y = 380, w = 52, h = 46 },
    nextB = { x = 516, y = 380, w = 52, h = 46 },
    account = { x = 140, y = 474, w = 440, h = 56 },
    graphics = { x = 140, y = 544, w = 440, h = 56 },
    sound = { x = 140, y = 614, w = 440, h = 56 },
    close = { x = 220, y = 700, w = 280, h = 52 }
}

-- 가로형 전장/에디터 화면 스케일 (모바일 전체화면 등 1280x720이 아닌 창에서도 비율 유지)
local Screen = { scale = 1, ox = 0, oy = 0 }

function Screen.updateLandscape()
    local ww, wh = love.graphics.getWidth(), love.graphics.getHeight()
    if ww <= 0 or wh <= 0 then return end
    local VW, VH = BattleW, BattleH
    local s = math.min(ww / VW, wh / VH)
    Screen.scale = s
    Screen.ox = math.floor((ww - VW * s) / 2)
    Screen.oy = math.floor((wh - VH * s) / 2)
    -- v0.46.0 세로로 긴 화면(아이폰 17 Pro Max 등): 카드 칸은 화면 맨 아래 · 위 남는 칸까지 전장 그림을 보여 줌
    World.topExtra = 0
    if wh / ww > VH / VW + 0.01 then
        Screen.oy = math.floor(wh - VH * s)
        World.topExtra = Screen.oy / s
    end
end

function Screen.toVirtual(x, y)
    return (x - Screen.ox) / Screen.scale, (y - Screen.oy) / Screen.scale
end

-- v0.25 세로 전투: 맵(가로 1400x720)을 90도 돌려 아군(왼쪽)은 화면 아래, 적군(오른쪽)은 화면 위에 보여 줌
World.VIEW_TOP, World.VIEW_BOTTOM = 0, 214   -- v0.38 위 나무 HUD 삭제: 전장이 화면 맨 위까지 (상대 이름 · 시간은 전장 위에) / 아래 HUD 높이
function World.computeView()
    local mw, mh = World.mapW or 1400, World.mapH or 720
    local top = World.VIEW_TOP - (World.topExtra or 0)
    local availH = BattleH - top - World.VIEW_BOTTOM
    local sW, sH = BattleW / mh, availH / mw
    local s = math.min(sW, sH)
    World.viewScale = s
    World.viewOX = math.floor((BattleW - mh * s) / 2)
    World.viewOY = math.floor(top + (availH - mw * s) / 2)
    -- v0.38 세로 전장 그림 맵: 아래(손패 위)에 붙이고 위 남는 칸은 배경 그림을 거울로 이어 그림
    if World.bgPortrait then World.viewOY = math.floor(top + availH - mw * s) end
    World.viewRot = true
end
function World.toScreen(x, y)
    local s = World.viewScale or 1
    return (World.viewOX or 0) + y * s, (World.viewOY or 0) + ((World.mapW or 1400) - x) * s
end
function World.toWorld(sx, sy)
    local s = World.viewScale or 1
    return ((World.viewOY or 0) + (World.mapW or 1400) * s - sy) / s, (sx - (World.viewOX or 0)) / s
end
-- 월드 회전 안에서 그림을 똑바로 세워 그림 (기준점 ax, ay 를 중심으로 반대로 90도)
function World.uprightBegin(ax, ay)
    if not World.viewRot then return end
    love.graphics.push()
    love.graphics.translate(ax, ay)
    love.graphics.rotate(math.pi / 2)
    love.graphics.translate(-ax, -ay)
end
-- v0.43.0 세로 전장: 화면의 좌우 = 월드 y. 그래서 몸 방향(좌우 뒤집기)은 월드 dy로 정함
function World.faceBy(e, dx, dy)
    if World.viewRot then
        if dy and math.abs(dy) > 0.5 then e.facing = (dy > 0) and 1 or -1 end
        -- v0.45.0 위아래 그림: 월드 +x = 화면 위 → 뒷모습(1), -x = 화면 아래 → 앞모습(-1), 거의 옆이면 옆모습(nil)
        local ax, ay = math.abs(dx or 0), math.abs(dy or 0)
        if ax > 0.5 and ax >= ay * 0.7 then e.vface = (dx > 0) and 1 or -1
        elseif ay > 0.5 and ay > ax * 1.6 then e.vface = nil end
        -- v0.46.0 8방향 그림: 화면 오른쪽 = 월드 +y, 화면 위 = 월드 +x
        if ax > 0.5 or ay > 0.5 then e.dir8, e.dir8m = TeamArt.dir8(dy or 0, -(dx or 0)) end
    elseif dx and dx ~= 0 then
        e.facing = (dx > 0) and 1 or -1
    end
end
function World.uprightEnd()
    if World.viewRot then love.graphics.pop() end
end

-- 건설·강화 카드 가격표 (카드마다 가치에 맞게 차등)
local CHOICE_COSTS = {
    worker = 100,
    build_barracks = 100,
    build_archery = 110,
    unlock_lancer = 90,
    lancer_cap_plus = 80,
    promote_swordsman = 150,
    promote_berserker = 150,
    promote_horseman = 180,
    summon_king = 400,
    build_mage_tower = 120,
    build_defense_tower = 120,
    build_royal_guard_post = 250,
    build_griffin_nest = 140,
    griffin_cap_plus = 90,
    build_gm_tower = 300,
    tower_cap_plus = 90,
    prod_boost_30 = 130,   -- v0.20.2 생산 속도 +30%
    prod_boost_60 = 280,   -- v0.20.2 생산 속도 +60% (비쌈)
    knight_cap_plus = 80,
    archer_cap_plus = 80,
    unlock_archer = 80,
    knight_skill_def_atk = 110,
    archer_skill_range_area = 110,
    gm_skill_up = 130,
    griffin_skill_up = 120,
    unlock_special1 = 120,
    unlock_special2 = 120,
    unlock_special3 = 160,
    select_mage_element = 100,
    upgrade_chosen_element_skill = 100,
    hero_aoe_skill = 150
}

local function distBetween(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    return math.sqrt(dx * dx + dy * dy)
end

-- 팀 색상: 내부 팀 이름(blue=나, red=적)과 실제 표시 색상을 분리
World.teamColor = { blue = "Blue", red = "Red" }
local function teamColor(team) return World.teamColor[team] or ((team == "blue") and "Blue" or "Red") end
local function teamRGB(team) return TeamArt.RGB[teamColor(team)] or { 1, 1, 1 } end
local function teamSet(team) return TeamArt.get(teamColor(team)) end
-- v0.45.0 이 유닛 그림에 앞·뒷모습(위아래) 애니메이션이 있는지
local function hasVertArt(u)
    local set = teamSet(u.team)
    local kind = u.artKind or TeamArt.unitKind(u.type, u.trait)
    local spr = set and set.units[kind]
    return spr ~= nil and spr.runUp ~= nil and spr.runDown ~= nil
end
local function baseMax(team) return (World.baseHpMax and World.baseHpMax[team]) or World.BASE_HP_MAIN end
-- v0.43.0 팀 강화 마법이 걸려 있는지 (drum = 공격 · iron = 받는 피해 감소 · haste = 속도)
local function teamBuff(team, key)
    local b = World.buff and World.buff[team]
    return b ~= nil and (b[key] or 0) > 0
end
local function setBuff(team, key, sec)
    World.buff = World.buff or { blue = {}, red = {} }
    World.buff[team] = World.buff[team] or {}
    World.buff[team][key] = math.max(World.buff[team][key] or 0, sec)
end

local function refreshTeamColors()
    local pc = Account.playerColor or "Blue"
    if not TeamArt.RGB[pc] then pc = "Blue"; Account.playerColor = pc end
    World.teamColor.blue = pc
    World.teamColor.red = (World.opponent and World.opponent.color) or TeamArt.enemyColorFor(pc, Account.stage)
    local mySet = TeamArt.get(World.teamColor.blue)
    TeamArt.get(World.teamColor.red)
    -- 인간 영웅 = 왕: 영웅 메뉴(선택 목록·장비 화면)에 내 색상 왕 아바타 표시
    if mySet and mySet.avatar then
        Assets.heroAvatar = mySet.avatar
        if Assets.heroArt and Assets.heroArt.human then Assets.heroArt.human.full = mySet.avatar end
    end
end

local function hasValidSpot(pt)
    return pt and type(pt.x) == "number" and type(pt.y) == "number" and pt.x > 0 and pt.y > 0
end

local function anyModalOpen()
    return UI.settingsModalOpen
        or UI.surrenderConfirmOpen
        or UI.choiceModalOpen
        or UI.elementModalOpen
        or UI.elementSkillModalOpen
end

-- 공통 UI 스타일 헬퍼 (업밸류 증가 없이 UI 테이블에 배치)
function UI.getMousePos(isPortrait)
    local mx, my = love.mouse.getX(), love.mouse.getY()
    if isPortrait then
        local ww, wh = love.graphics.getWidth(), love.graphics.getHeight()
        if ww > 0 and wh > 0 then
            return mx * (PortraitW / ww), my * (PortraitH / wh)
        end
        return mx, my
    end
    return Screen.toVirtual(mx, my)
end

function UI.isHovered(x, y, w, h, isPortrait)
    local mx, my = UI.getMousePos(isPortrait)
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

function UI.drawPanel(x, y, w, h, r, bg, border, borderW)
    -- v0.17: 로비 화면(영웅 등)은 군대 화면과 같은 나무·금테 스타일
    if UI.lobbyStyle then
        if w >= 150 and h >= 110 then
            LobbyUI.panel(x, y, w, h, "wood")
        else
            love.graphics.setColor(0, 0, 0, 0.35); love.graphics.rectangle("fill", x + 2, y + 4, w, h, 10)
            love.graphics.setColor(0.17, 0.17, 0.34, 0.96); love.graphics.rectangle("fill", x, y, w, h, 10)
            love.graphics.setColor(0.99, 0.81, 0.34, 0.85); love.graphics.setLineWidth(2); love.graphics.rectangle("line", x, y, w, h, 10)
            if border then
                love.graphics.setColor(border[1], border[2], border[3], (border[4] or 0.9) * 0.6)
                love.graphics.rectangle("line", x + 4, y + 4, w - 8, h - 8, 7)
            end
            love.graphics.setLineWidth(1)
        end
        return
    end
    if Skin.ready and w >= 48 and h >= 34 then
        -- 어두운 종이 + 금색 모서리 (팀·선택 색은 안쪽 얇은 선으로 유지)
        love.graphics.setColor(1, 1, 1, math.min(1, (bg[4] or 0.96) + 0.1))
        Skin.nine(Skin.sheets.dark, x, y, w, h, math.min(0.5, h / 140))
        if border then
            love.graphics.setLineWidth(math.min(2, borderW or 1.5))
            love.graphics.setColor(border[1], border[2], border[3], (border[4] or 0.95) * 0.55)
            love.graphics.rectangle("line", x + 7, y + 7, w - 14, h - 14, 6)
            love.graphics.setLineWidth(1)
        end
        return
    end
    local rad = r or 12
    -- 부드러운 드롭 섀도우
    love.graphics.setColor(0, 0, 0, 0.38)
    love.graphics.rectangle("fill", x + 2, y + 4, w, h, rad)
    -- 본체 배경
    love.graphics.setColor(bg[1], bg[2], bg[3], bg[4] or 0.96)
    love.graphics.rectangle("fill", x, y, w, h, rad)
    -- 상단 미세 하이라이트 베벨
    love.graphics.setColor(1, 1, 1, 0.06)
    love.graphics.rectangle("fill", x + 2, y + 1, w - 4, math.min(18, h * 0.3), rad)
    -- 테두리
    if border then
        love.graphics.setLineWidth(borderW or 1.5)
        love.graphics.setColor(border[1], border[2], border[3], border[4] or 0.95)
        love.graphics.rectangle("line", x, y, w, h, rad)
        love.graphics.setLineWidth(1)
    end
end

function UI.drawButton(x, y, w, h, label, bg, textCol, hovered, disabled, r, textScale)
    if UI.lobbyStyle then
        local kind = "blue"
        if bg[1] > 0.75 and bg[2] > 0.45 and bg[3] < 0.35 then kind = "gold"
        elseif bg[2] > bg[1] + 0.15 and bg[2] > bg[3] then kind = "green"
        elseif bg[1] > 0.5 and bg[3] > 0.6 and bg[2] < 0.5 then kind = "purple"
        elseif bg[1] > 0.7 and bg[2] < 0.4 then kind = "red"
        elseif bg[1] < 0.3 and bg[2] < 0.3 and bg[3] < 0.4 then kind = "gray" end
        LobbyUI.button(x, y, w, h, label, kind, not disabled, (textScale or 1.0))
        return
    end
    local rad = r or 10
    local sc = textScale or 1.0
    if Skin.ready and w >= 40 and h >= 28 then
        local kind = Skin.buttonKind(bg)
        local pressed = hovered and (not disabled) and love.mouse.isDown(1)
        local sheet
        if kind == "red" then sheet = pressed and Skin.sheets.btnRedPress or Skin.sheets.btnRed
        elseif kind == "paper" then sheet = Skin.sheets.paper
        else sheet = pressed and Skin.sheets.btnBluePress or Skin.sheets.btnBlue end
        if disabled then love.graphics.setColor(0.54, 0.54, 0.60, 0.92)
        elseif hovered then love.graphics.setColor(1, 1, 1)
        else love.graphics.setColor(0.97, 0.95, 0.90) end
        local dy = pressed and 3 or 0
        Skin.nine(sheet, x, y + dy, w, h, math.min(0.5, h / 120))
        local tc = disabled and { 0.85, 0.85, 0.88, 0.9 } or (textCol or { 1, 1, 1, 1 })
        if kind == "paper" then tc = disabled and { 0.35, 0.3, 0.25, 0.9 } or { 0.20, 0.12, 0.04, 1 } end
        local ty = y + dy + (h - love.graphics.getFont():getHeight() * sc) / 2 - 1   -- v0.21.4 실제 글꼴 높이로 가운데
        if kind ~= "paper" then
            love.graphics.setColor(0, 0, 0, 0.45)
            love.graphics.printf(label, x + 5, ty + 1, (w - 8) / sc, "center", 0, sc, sc)
        end
        love.graphics.setColor(tc[1], tc[2], tc[3], tc[4] or 1)
        love.graphics.printf(label, x + 4, ty, (w - 8) / sc, "center", 0, sc, sc)
        return
    end
    local boost = (hovered and not disabled) and 0.09 or 0

    if not disabled then
        love.graphics.setColor(0, 0, 0, 0.35)
        love.graphics.rectangle("fill", x + 1, y + 3, w, h, rad)
    end

    local br = disabled and 0.24 or math.min(1, bg[1] + boost)
    local bgc = disabled and 0.26 or math.min(1, bg[2] + boost)
    local bb = disabled and 0.32 or math.min(1, bg[3] + boost)
    love.graphics.setColor(br, bgc, bb, bg[4] or 1.0)
    love.graphics.rectangle("fill", x, y, w, h, rad)

    if not disabled then
        love.graphics.setColor(1, 1, 1, hovered and 0.16 or 0.10)
        love.graphics.rectangle("fill", x + 2, y + 1, w - 4, h * 0.44, rad)
    end

    love.graphics.setLineWidth((hovered and not disabled) and 2 or 1.5)
    if disabled then
        love.graphics.setColor(0.46, 0.48, 0.55, 0.45)
    elseif hovered then
        love.graphics.setColor(1.00, 0.94, 0.63, 0.95)
    else
        love.graphics.setColor(1, 1, 1, 0.28)
    end
    love.graphics.rectangle("line", x, y, w, h, rad)
    love.graphics.setLineWidth(1)

    local tc = disabled and { 0.65, 0.68, 0.74, 0.85 } or (textCol or { 1, 1, 1, 1 })
    love.graphics.setColor(tc[1], tc[2], tc[3], tc[4] or 1)
    local textH = 16 * sc
    local ty = y + (h - textH) / 2 - 1
    love.graphics.printf(label, x + 4, ty, (w - 8) / sc, "center", 0, sc, sc)
end

local function getPortraitDisplayScale()
    local scale = PortraitWindowScale
    if love.window and love.window.getDesktopDimensions then
        local _, deskH = love.window.getDesktopDimensions()
        if deskH and deskH > 0 then
            scale = math.min(scale, (deskH * 0.92) / PortraitH)
        end
    end
    return math.max(0.45, scale)
end

local function applyResolution(w, h, displayW, displayH, tall)
    World.winW = w
    World.winH = h
    -- v0.46.0 tall = 전투: 세로로 긴 폰(아이폰 17 Pro Max)에서 위아래 검은 띠 없이 화면 높이를 다 씀 (폭 720 고정)
    love.window.setMode(displayW or w, displayH or h, { virtualW = w, virtualH = h, tallH = tall and true or false })
    Screen.updateLandscape()
end

function love.resize()
    Screen.updateLandscape()
end

local function applyPortraitResolution(tall)
    local scale = getPortraitDisplayScale()
    local units = math.max(36, math.floor((PortraitW * scale) / 9 + 0.5))
    applyResolution(PortraitW, PortraitH, units * 9, units * 16, tall)
end

local function syncWindowOrientationForPhase(phase)
    -- 인트로 = 세로 화면 / 전투 = 가로 화면 (휴대폰은 화면 방향도 자동 전환)
    applyPortraitResolution(phase ~= "title")   -- v0.25: 인트로 · 전투 모두 세로 · v0.46.0 전투는 긴 화면 전체
    Screen.updateLandscape()
end

local HERO_BASE_AOE_POWER = 28   -- v0.15: 35 → 28 (스킬 약하게)
local HERO_BASE_AOE_RADIUS = 120
local HERO_SKILL_CD = 18.0       -- v0.15: 15 → 18초

local hero = {
    x = 430, y = 400, speed = 260, facing = 1, isMoving = false,
    level = 1, aoePower = HERO_BASE_AOE_POWER, aoeRadius = HERO_BASE_AOE_RADIUS,
    skillCd = HERO_SKILL_CD, skillTimer = 0,
    targetingMode = false
}
local redHero = {
    x = 970, y = 400, facing = -1,
    level = 1, aoePower = HERO_BASE_AOE_POWER, aoeRadius = HERO_BASE_AOE_RADIUS,
    skillCd = HERO_SKILL_CD, skillTimer = HERO_SKILL_CD
}

local function newTeamState()
    return {
        hasBarracks = false,
        hasMageTower = false,
        hasGrandMasterTower = false,
        hasDefenseTower = false,
        hasRoyalGuardPost = false,
        hasGriffinNest = false,      -- v0.16 그리폰 둥지 (공중 유닛)
        griffinClass = "Griffin",    -- 그리폰 라인: Griffin → SkyKnight (군대 화면에서 전직)
        griffinTimer = 0,
        -- v0.16 출전 유닛 (군대 화면에서 고른 유닛만 전장 카드가 나옴)
        allow = { lancer = true, mage = true, special1 = true, special2 = true, griffin = true },
        prodMult = {},
        uskill = {},           -- v0.18 유닛별 스킬 레벨
        heroReady = false,     -- v0.20 건물을 모두 지으면 영웅 등장 가능
        heroAutoT = 0,
        castleTimer = 0,
        petTimer = 0,             -- v0.18 10단계 펫 재출격 대기
        prodBoost = 0,            -- v0.20.2 건설 카드로 올린 생산 속도 %
        hasArchery = false,          -- v0.9 궁술장 (궁수 생산)
        lancerUnlocked = false,      -- 병영 창병 훈련
        lancerCap = 1,
        warriorClass = "Knight",     -- 전사 라인: Knight → Swordsman / Berserker (전직)
        lancerClass = "Lancer",      -- 창병 라인: Lancer → Horseman (전직)
        -- v0.24.0 궁수 칸 · 마법 칸 유닛 (영웅 전용 유닛으로 바꿀 수 있음)
        archerClass = "Archer",
        mageClass = "Mage",
        kingUsed = false,            -- 왕은 한 판에 1회
        kingChargeTimer = 18,        -- [왕의 돌격] 재사용 대기 (v0.15: 시작부터 대기)
        archerUnlocked = false,
        special1Unlocked = false,
        special2Unlocked = false,
        special3Unlocked = false,
        special1Cap = 1,
        special2Cap = 1,
        special3Cap = 1,
        special1Timer = 0,
        special2Timer = 0,
        special3Timer = 0,
        knightCap = 1,               -- v0.18: 처음엔 1마리씩 (정원 추가로 늘어남)
        archerCap = 1,
        mageCap = 1,
        grandMasterCap = 1,
        griffinCap = 1,
        knightSkillCount = 0,
        archerSkillCount = 0,
        gmSkillCount = 0,
        griffinSkillCount = 0,
        mageSkillCount = 0,
        heroSkillUpCount = 0,
        learnedElementSkills = {},
        knightBonusAtk = 0,
        knightBonusDef = 0,
        archerBonusAtk = 0,
        archerRangeMult = 1.0,
        archerAreaMult = 1.0,
        gmBonusAtk = 0,
        gmBonusDef = 0,
        griffinBonusAtk = 0,
        griffinBonusRange = 0,
        griffinAreaTargets = 2,
        mageElement = nil,
        mageBonusAtk = 0,
        mageBonusRange = 0,
        mageBonusArea = 0,
        fireDotBonus = 0,
        iceSlowBonus = 0,
        windPowerBonus = 0,
        heroBonusPower = 0,
        heroBonusRadius = 0
    }
end

local blueState = newTeamState()
local redState = newTeamState()

-- v0.17: 기본 글꼴 메이플스토리 Bold → v0.37.0 나눔고딕 ExtraBold (OFL · 고딕체로 전체 통일)
--   글씨는 화면에 그려지는 실제 크기로 다시 그려져 선명함 (godot/runtime/LG.gd _d_text)
local UI_FONT_SIZE = 23   -- v0.21: 폰에서 잘 보이게 18 → 23 (줄바꿈 글씨는 최소 배율 0.85, LG.gd)
local function loadKoreanFont()
    local fontPath = "NanumGothicExtraBold.ttf"
    if not love.filesystem.getInfo(fontPath) then fontPath = "MaplestoryBold.otf" end
    if not love.filesystem.getInfo(fontPath) then fontPath = "NanumGothic.ttf" end
    if love.filesystem.getInfo(fontPath) then
        local ok, font = pcall(love.graphics.newFont, fontPath, UI_FONT_SIZE)
        if ok and font then
            pcall(font.setFilter, font, "linear", "linear")
            love.graphics.setFont(font)
        end
    end
end

local function formatShortGold(amount)
    if amount >= 1000000 then return string.format("%.1fM", amount / 1000000) end
    if amount >= 1000 then
        return string.format("%.2fk", amount / 1000)
    end
    return tostring(amount)
end

-- 팀별 영웅 광역 마법 수치 독립 동기화 (영웅 레벨·14슬롯 장착 장비·동행 펫 반영)
local function syncHeroStats()
    local hb = HeroInv.getHeroBonuses(Account)
    local pb = MetaSys.getPetBonuses(Account)
    hero.aoePower = HERO_BASE_AOE_POWER + blueState.heroBonusPower + hb.aoePower + pb.aoePower
    hero.aoeRadius = HERO_BASE_AOE_RADIUS + blueState.heroBonusRadius + hb.aoeRadius
    hero.speed = 260 + hb.heroSpeed + pb.heroSpeed
    hero.skillCd = math.max(9.0, HERO_SKILL_CD - hb.cdReduce - pb.cdReduce)
    hero.level = (Account.heroLevel or 1) + blueState.heroSkillUpCount
    -- 적 영웅 광역 마법도 스테이지에 따라 성장
    local tier = (World.opponent and World.opponent.tier) or math.max(0, (Account.aiLevel - 1) + ((Account.stage or 1) - 1))
    redHero.aoePower = HERO_BASE_AOE_POWER + redState.heroBonusPower + math.min(90, tier * 4)
    redHero.aoeRadius = HERO_BASE_AOE_RADIUS + redState.heroBonusRadius + math.min(30, tier * 2)
    redHero.skillCd = math.max(9.0, HERO_SKILL_CD - math.min(5, tier * 0.25))
end

local function newSlot(x, y)
    return { x = x, y = y, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" }
end

local function initSlots()
    World.goldMineSpots = {}
    World.blueBasePos = { x = 110, y = 400 }
    World.redBasePos  = { x = 1290, y = 400 }
    World.blueMinePos = { x = 120, y = 175 }
    World.redMinePos  = { x = 1280, y = 175 }
    World.blueDefenseSpot = { x = 455, y = 390 }
    World.redDefenseSpot  = { x = 945, y = 390 }
    World.blueSlots = { newSlot(235, 230), newSlot(235, 390), newSlot(235, 550), newSlot(360, 310), newSlot(360, 470) }
    World.redSlots = { newSlot(1165, 230), newSlot(1165, 390), newSlot(1165, 550), newSlot(1040, 310), newSlot(1040, 470) }
end

local function applyMapTableToWorld(data, full)
    if type(data) ~= "table" then return false end
    if full then
        -- 스테이지 맵: 지형을 통째로 교체 (이전 맵의 나무·바위가 남지 않도록)
        World.trees, World.rocks, World.bushes, World.rivers = {}, {}, {}, {}
        World.ponds, World.decos, World.sheepSpots = {}, {}, {}
        World.cliffs, World.groundSpec = {}, nil
        World.bgPath, World.bgScale = nil, 1
        World.bgPortrait = nil
        World.bgDotBottom, World.castleBaked, World.blueCastleTop, World.redBarDY = nil, false, nil, nil
        World.lanePath, World.laneBridge, World.laneLen, World.lanePaths = nil, nil, nil, nil
        World.mapW = data.mapW or 1400   -- v0.29.1 맵마다 전장 길이 (새 세로 맵 944 = 화면 꽉 참)
    end
    -- 세로 맵: 배경 그림(지형·나무 포함) + 통과 불가 사각형(바다·고원·절벽)
    if data.bgImage then World.bgPath = data.bgImage; World.bgScale = data.bgScale or 1 end
    if data.bgPortrait then World.bgPortrait = data.bgPortrait end
    -- v0.46.0 도트 맵: 그림 한 장이 화면 전체 · bgDotBottom = 월드 x 0(전장 맨 아래)에 오는 그림 줄 · 성은 그림에 들어 있음
    if data.bgDotBottom then World.bgDotBottom = data.bgDotBottom end
    if data.castleBaked then World.castleBaked = true; World.blueCastleTop = data.blueCastleTop; World.redBarDY = data.redBarDY end
    -- v0.46.1 길 경로: 유닛이 맵의 길(구불구불한 흙길 → 다리 → 적 성)을 따라 세 줄로 걸음
    -- v0.46.1 길이 둘(다리 두 개)이면 lanePath2 · 1번 줄 유닛은 두 번째 길로
    local function mkPath(src, br)
        if not src or #src < 2 then return nil end
        local P, acc = {}, 0
        for i, q in ipairs(src) do
            if i > 1 then acc = acc + distBetween(P[i - 1].x, P[i - 1].y, q.x, q.y) end
            P[i] = { x = q.x, y = q.y, s = acc }
        end
        return { P = P, len = acc, br = br }
    end
    local p1 = mkPath(data.lanePath, data.laneBridge)
    if p1 then
        World.lanePaths = { p1, mkPath(data.lanePath2, data.laneBridge2) }
        World.lanePath, World.laneLen, World.laneBridge = p1.P, p1.len, p1.br
    end   -- v0.26 세로 전장 전용 배경 그림 (위 = 적군)
    if data.blocks then World.cliffs = data.blocks end
    if data.ground then
        World.groundSpec = data.ground
        World.cliffs = TeamArt.cliffRects(data.ground)
    end
    if data.ponds then World.ponds = data.ponds end
    if data.decos then World.decos = data.decos end
    if data.sheep then World.sheepSpots = data.sheep end
    World.tileColor = data.tileColor or 1
    World.cloudCount = data.clouds or 2
    if hasValidSpot(data.blueBasePos) then World.blueBasePos = { x = data.blueBasePos.x, y = data.blueBasePos.y } end
    if hasValidSpot(data.redBasePos)  then World.redBasePos  = { x = data.redBasePos.x,  y = data.redBasePos.y } end
    if data.blueDefenseSpot then World.blueDefenseSpot = { x = data.blueDefenseSpot.x, y = data.blueDefenseSpot.y } end
    -- v0.30 방어 타워 둘째 자리 (없는 예전 맵은 첫째 자리를 좌우로 뒤집어 씀)
    World.blueDefenseSpot2 = data.blueDefenseSpot2 and { x = data.blueDefenseSpot2.x, y = data.blueDefenseSpot2.y } or nil
    World.redDefenseSpot2 = data.redDefenseSpot2 and { x = data.redDefenseSpot2.x, y = data.redDefenseSpot2.y } or nil
    if data.redDefenseSpot  then World.redDefenseSpot  = { x = data.redDefenseSpot.x,  y = data.redDefenseSpot.y } end

    -- 금광: 팀별 1개씩 (구버전 맵의 단일 공용 금광은 반대편에 대칭 복제)
    if hasValidSpot(data.blueMinePos) then World.blueMinePos = { x = data.blueMinePos.x, y = data.blueMinePos.y } end
    if hasValidSpot(data.redMinePos) then World.redMinePos = { x = data.redMinePos.x, y = data.redMinePos.y } end
    if not data.blueMinePos and not data.redMinePos and data.goldMineSpots and hasValidSpot(data.goldMineSpots[1]) then
        local pt = data.goldMineSpots[1]
        local mirrorX = World.mapW - pt.x
        if pt.x <= World.mapW / 2 then
            World.blueMinePos = { x = pt.x, y = pt.y }
            World.redMinePos = { x = mirrorX, y = pt.y }
        else
            World.redMinePos = { x = pt.x, y = pt.y }
            World.blueMinePos = { x = mirrorX, y = pt.y }
        end
    end
    World.goldMineSpots = {}

    if data.blueSlots then
        World.blueSlots = {}
        for _, pt in ipairs(data.blueSlots) do
            table.insert(World.blueSlots, { x = pt.x, y = pt.y, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" })
        end
    end
    if data.redSlots then
        World.redSlots = {}
        for _, pt in ipairs(data.redSlots) do
            table.insert(World.redSlots, { x = pt.x, y = pt.y, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" })
        end
    end
    if data.trees  then World.trees  = data.trees end
    if data.rocks  then World.rocks  = data.rocks end
    if data.bushes then World.bushes = data.bushes end
    if data.rivers then World.rivers = data.rivers end
    return true
end



local function countAliveWorkers(team)
    local c = 0
    for _, w in ipairs(World.workers) do
        if w.team == team and w.hp > 0 then c = c + 1 end
    end
    return c
end

local function getWorkerQueue(team)
    return (team == "blue") and World.blueWorkerRespawnQueue or World.redWorkerRespawnQueue
end

-- v0.20 적군 일꾼
local PROD_SLOW = 2.0          -- v0.20.2 유닛 생산 간격 ×2 (생산 속도 절반)
local PROD_BOOST_MAX = 150    -- 생산 속도 카드 합계 상한 %
local RED_EXTRA_WORKERS = 1   -- v0.20.2: 적군은 시작할 때만 일꾼 1명 더 (최대 인원은 같음)
local function maxWorkers(team)
    return World.MAX_WORKERS
end
local function getWorkerCurrentAndTotal(team)
    local alive = countAliveWorkers(team)
    local queue = getWorkerQueue(team)
    local total = math.min(maxWorkers(team), alive + #queue)
    return alive, total
end

local function spawnWorker(team, offsetX, offsetY)
    local alive = countAliveWorkers(team)
    local queue = getWorkerQueue(team)
    if alive + #queue >= maxWorkers(team) then
        return false
    end

    local base = (team == "blue") and World.blueBasePos or World.redBasePos
    table.insert(World.workers, {
        team = team,
        x = base.x + (offsetX or 0),
        y = base.y + (offsetY or 0),
        hp = 45,
        maxHp = 45,
        def = 0,
        speed = (team == "blue") and math.floor(95 * (1 + (MetaSys.getPetBonuses(Account).workerSpeedPct + HB().workerSpeedPct) / 100) + 0.5) or 95,
        slowTimer = 0,
        burnTimer = 0,
        burnDmg = 0,
        state = "to_mine",
        mineTimer = 0,
        mineDuration = World.MINE_DURATION,
        carryGold = false,
        facing = (team == "blue") and 1 or -1,
        animTimer = 0,
        frame = 1
    })
    return true
end

local function isWorkerAttackable(w)
    return w and w.hp > 0 and w.state ~= "mining"
end

-- v0.23.3 스킬 · 광역 피해 공통: 금광 안에서 캐는 중인 일꾼은 피해 없음 (나르는 중 · 걷는 중 · 나오는 중은 맞음)
local function isWorkerInMine(w)
    return w.state == "mining"
end
local function hitWorkersIn(team, x, y, radius, dmg)
    local n = 0
    if dmg <= 0 then return 0 end
    local r2 = radius * radius
    for _, w in ipairs(World.workers) do
        if w.team ~= team and w.hp > 0 and not isWorkerInMine(w) then
            local dx, dy = w.x - x, w.y - y
            if dx * dx + dy * dy <= r2 then
                w.hp = w.hp - math.max(5, dmg - (w.def or 0))
                n = n + 1
            end
        end
    end
    return n
end

local function getTeamState(team)
    return (team == "blue") and blueState or redState
end

-- 적군 난이도 단계: AI 레벨 + 스테이지에 비례 (메타 성장에 맞춰 계속 상승)
local function getEnemyTier()
    if World.opponent and World.opponent.tier then return World.opponent.tier end
    return math.max(0, (Account.aiLevel - 1) + (Account.stage - 1))
end

-- v0.20.1 적군 강화 (한곳에서 조절)
local ENEMY_BOOST = {   -- v0.21.5: "강한 상대"에게만 적용 · 값도 낮춤 (예전 hp/atk 1.05 · def 1 · mineGold 12 · startGold 30 · baseHp 1.10)
    hp = 1.0,         -- 적 유닛 체력 배수
    atk = 1.0,        -- 적 유닛 공격 배수
    def = 0,          -- 적 유닛 방어 +
    unitLv = 0,       -- 적 유닛 레벨 = 내 같은 유닛 레벨 + 이 값 (v0.21.5: 1 → 0, 같은 레벨)
    mineGold = 10,    -- 적 일꾼이 한 번에 캐는 골드 (아군 기본 10)
    startGold = 0,    -- 적 시작 골드 +
    baseHp = 1.10     -- 적 본성 체력 배수
}
-- v0.21.5 난이도 완화
--  · 초보 보호: 5승 전까지는 강한 상대 · 적 덤 · 적 영웅 · 적 전직 없음, 적 AI도 서툴게, 적 체력·공격 0.6배에서 시작(1승마다 +0.08), 적 채굴 7~9G
--  · 그 뒤에도 적 덤(ENEMY_BOOST · 일꾼 +1 · 유닛 레벨 +1)은 "강한 상대"에게만
--  · 2연패하면 다음 판은 약한 상대
--  · 적 유닛이 이미 내 레벨을 따라오므로, 단계(tier) 배수를 낮춤 (체력 +6→3%/단계 · 공격 +4.5→2.5%/단계: 내 영웅·부적 보너스가 오르는 속도와 비슷하게), 강한 상대는 내 전투력 +0~1단계 (예전 +2~3)
local NEWBIE_WINS = 5
local function winCount() return (Account.stats and Account.stats.wins) or 0 end
local function newbieMatch() return winCount() < NEWBIE_WINS end
local function enemyBoostOn()
    return (World.opponent and World.opponent.strong) and (not World.tutorialMatch) and (not newbieMatch())
end
local function getEnemyMults()
    if World.tutorialMatch then return 0.5, 0.45, 0 end   -- v0.21 튜토리얼 판: 아주 약한 적
    local tier = getEnemyTier()
    local bo = enemyBoostOn()
    local hpMult = (1.0 + math.min(1.2, tier * 0.03)) * (bo and ENEMY_BOOST.hp or 1)
    local atkMult = (1.0 + math.min(0.9, tier * 0.025)) * (bo and ENEMY_BOOST.atk or 1)
    local defBonus = math.min(5, math.floor(tier / 6)) + (bo and ENEMY_BOOST.def or 0)
    if newbieMatch() then   -- 초보 보호
        local k = 0.6 + 0.08 * winCount()   -- 0.60 → 0.92
        if (Account.lossStreak or 0) >= 2 then k = k - 0.1 end
        hpMult, atkMult = hpMult * k, atkMult * k
    elseif not bo then   -- 보통 상대는 "조금 약한 상대": 0.9배 (2연패 뒤 구제 상대는 0.8배)
        local k = (World.opponent and World.opponent.relief) and 0.8 or 0.9
        hpMult, atkMult = hpMult * k, atkMult * k
    else
        hpMult, atkMult = hpMult * 0.95, atkMult * 0.95   -- 강한 상대: 보통 상대(0.9배)보다 조금만 세게
    end
    return hpMult, atkMult, defBonus
end

-- v0.20 영웅 보너스(부적 포함) 전투 중 캐시
local function HB()
    local c = World.hbCache
    if not c then c = HeroInv.getHeroBonuses(Account); World.hbCache = c end
    return c
end

-- v0.18 유닛별 스킬 (전장 건설 카드로 Lv1~3)
local UNIT_SKILLS = {
    Knight    = { name = "방패 막기",  vals = { 0.12, 0.20, 0.28 }, fmt = "받는 피해 절반 막기 확률 %d%%" },
    Lancer    = { name = "관통 찌르기", vals = { 1, 1, 2 },          fmt = "뒤의 적 +%d명 함께 찌르기 · 공격 +3" },
    Swordsman = { name = "연속 베기",  vals = { 0.15, 0.25, 0.35 }, fmt = "치명타 확률 +%d%% (피해 1.5배)" },
    Horseman  = { name = "기병 돌격",  vals = { 2.0, 2.5, 3.0 },    fmt = "5초마다 다음 공격 피해 %s배" },
    Berserker = { name = "피의 분노",  vals = { 0.10, 0.15, 0.20 }, fmt = "준 피해의 %d%% 체력 회복" }
}
local UNIT_SKILL_MAX = 3
local function unitSkillText(uType, lv)
    local sk = UNIT_SKILLS[uType]
    if not sk then return "" end
    local v = sk.vals[math.max(1, math.min(UNIT_SKILL_MAX, lv))]
    if uType == "Horseman" then return string.format(sk.fmt, tostring(v)) end
    if uType == "Lancer" then return string.format(sk.fmt, v) end
    return string.format(sk.fmt, math.floor(v * 100 + 0.5))
end
-- 유닛 한 명에 스킬 레벨 적용 (이미 적용된 레벨과의 차이만큼)
local function applyUnitSkill(u, lv)
    local sk = UNIT_SKILLS[u.type]
    if not sk or lv <= 0 then return end
    local prev = u.uskillLv or 0
    if lv <= prev then return end
    local v = sk.vals[math.min(UNIT_SKILL_MAX, lv)]
    if u.type == "Knight" then
        u.blockChance = u.blockBase + v
    elseif u.type == "Lancer" then
        u.areaTargets = (u.baseArea or 1) + v
        u.atk = u.atk + 3 * (lv - prev)
    elseif u.type == "Swordsman" then
        u.critChance = (u.baseCrit or 0) + v
    elseif u.type == "Horseman" then
        u.chargeMult = math.max(u.chargeMult, v)
    elseif u.type == "Berserker" then
        u.lifesteal = u.lifeBase + v
    end
    u.uskillLv = lv
end

local function spawnUnit(team, unitType, customX, customY, ownerSlot, isSummon)
    local st = getTeamState(team)
    local heroId = (team == "blue") and (Account.selectedHeroId or "human") or (World.redHeroId or "human")
    local spec = HeroRoster.getUnitSpec(heroId, unitType)
    local basePos = (team == "blue") and World.blueBasePos or World.redBasePos
    local spawnX = customX or (basePos.x + ((team == "blue") and 110 or -110))
    local spawnY = customY or (basePos.y + math.random(-40, 40))
    -- v0.24.0 건물에서 병사가 나올 때 출격음 (적 팀은 작게)
    if ownerSlot and not isSummon then SFX.play("spawn", nil, (team == "blue") and 1.0 or 0.6) end

    local hpMult, atkMult, defTier = 1.0, 1.0, 0
    if team == "red" then hpMult, atkMult, defTier = getEnemyMults() end

    local hp = math.floor(spec.hp * hpMult)
    local atk = math.floor(spec.atk * atkMult + 0.5)
    local def = spec.def + defTier
    local range = spec.range
    local areaTargets = spec.area
    local atkSpeed = spec.atkSpeed * (World.ATK_INTERVAL_MULT or 1)
    local speed = spec.speed * (World.UNIT_SPEED_SCALE or 1)
    local color = spec.color
    local line = HeroRoster.CLASS_LINE and HeroRoster.CLASS_LINE[unitType]
    local canHitAir = spec.canHitAir
    local isAir = spec.isAir
    -- v0.24.0 영웅 전용 유닛은 따르는 기본 유닛(궁수·마법사)의 카드 강화를 같이 받음
    local bt = BT(unitType)
    local ex = HeroRoster.EX_BY_ID[unitType]

    if line == "warrior" or line == "lancer" then
        -- 전사·창병 라인 (전직 유닛 포함): 근접 라인 강화 카드 효과 공유
        atk = atk + st.knightBonusAtk
        def = def + st.knightBonusDef
    elseif bt == "Archer" then
        atk = atk + st.archerBonusAtk
        range = spec.range * st.archerRangeMult
        areaTargets = (st.archerAreaMult > 1.0) and 3 or areaTargets
    elseif bt == "Mage" then
        atk = atk + st.mageBonusAtk
        range = range + st.mageBonusRange
        areaTargets = areaTargets + st.mageBonusArea
        if st.mageElement == "wind" then
            atk = atk + 8 + st.windPowerBonus
            range = range + 45
            areaTargets = areaTargets + 1
            if not ex then color = { 0.58, 0.90, 0.93 } end
        elseif st.mageElement == "fire" then
            if not ex then color = { 0.99, 0.39, 0.28 } end
        elseif st.mageElement == "ice" then
            if not ex then color = { 0.54, 0.84, 0.93 } end
        end
    elseif unitType == "GrandMaster" then
        atk = atk + st.gmBonusAtk
        def = def + st.gmBonusDef
    elseif line == "griffin" then
        atk = atk + st.griffinBonusAtk
        range = range + st.griffinBonusRange
        areaTargets = math.min(3, st.griffinAreaTargets)
    end

    -- 아군 영구 유닛 레벨 + 영웅 장착 장비 + 동행 펫 전투 반영
    local unitLv = math.max(1, math.min(20, 1 + math.floor(getEnemyTier() / 2)))
    local baseCrit = 0
    local critMult, tLife, tReflect, tHeal = 1.5, 0, 0, 0
    local pt = nil
    if team == "blue" then
        -- v0.16: 전직 유닛도 군대 화면에서 따로 성장 → 자기 유닛 레벨을 그대로 사용
        local ub = HeroInv.getUnitBonuses(Account, unitType)
        local pb = MetaSys.getPetBonuses(Account)
        -- v0.18 펫: 계열별 보너스
        local pHp, pAtk = pb.armyHpPct, pb.armyAtkPct
        if line == "warrior" or line == "lancer" then pHp = pHp + pb.meleeHpPct; pAtk = pAtk + pb.meleeAtkPct
        elseif bt == "Archer" or line == "griffin" then pAtk = pAtk + pb.rangedAtkPct
        elseif bt == "Mage" then pAtk = pAtk + pb.mageAtkPct end
        if bt == "Archer" then range = range * (1 + pb.archerRangePct / 100) end
        hp = math.floor(hp * (ub.hpMult + pHp / 100) + 0.5)
        atk = math.floor((atk + ub.atkBonus) * (ub.atkMult + pAtk / 100) + 0.5)
        def = def + ub.defBonus + pb.armyDef
        if (pb.defPct or 0) > 0 then def = def + math.max(1, math.floor(def * pb.defPct / 100 + 0.5)) end   -- v0.21 강아지 펫 방어 %
        -- v0.13 건물 업그레이드: 생산 건물 레벨만큼 공격 +5%
        local bId = (line == "warrior" or line == "lancer") and "barracks" or ((bt == "Archer") and "archery" or ((bt == "Mage") and "mage_tower" or ((line == "griffin") and "griffin_nest" or nil)))
        if bId then
            local _, bAtk = ArmyUI.buildingMult(Account, bId)
            atk = math.floor(atk * bAtk + 0.5)
        end
        unitLv = ub.level or 1
        -- v0.20 부적: 계열별 보너스
        local hb = HB()
        baseCrit = (hb.critChance or 0) / 100
        critMult = 1.5 + (hb.critDmgPct or 0) / 100
        tLife = (hb.lifestealPct or 0) / 100
        tReflect = (hb.reflectPct or 0) / 100
        tHeal = (hb.healPct or 0) / 100
        local tAtk, tHp = 0, 0
        if line == "warrior" or line == "lancer" then tAtk = tAtk + hb.meleeAtkPct; tHp = tHp + hb.meleeHpPct end
        if bt == "Archer" then tAtk = tAtk + hb.archerAtkPct end
        if bt == "Mage" then tAtk = tAtk + hb.mageAtkPct end
        if unitType == "Special2" then tAtk = tAtk + hb.siegeAtkPct end
        if isAir then tHp = tHp + hb.airHpPct end
        if range >= 100 then range = range * (1 + hb.rangedRangePct / 100) end
        hp = math.floor(hp * (1 + tHp / 100) + 0.5)
        atk = math.floor(atk * (1 + tAtk / 100) + 0.5)
        speed = speed * (1 + hb.unitSpeedPct / 100)
        pt = ub.perks
    else
        -- v0.20.2 적군 유닛 레벨 = 내 같은 유닛 레벨 + ENEMY_BOOST.unitLv (최소 0 → 같거나 더 높게), 레벨 성장치도 그대로 적용
        local myProg = Account.unitProgress and Account.unitProgress[unitType]
        local myLv = (myProg and myProg.level) or 1
        if unitType == "King" then myLv = Account.heroLevel or 1 end
        -- v0.40.0 상대 종족(고블린 · 해골) 유닛 = 내 덱 평균 레벨 (예전: 늘 Lv.1이라 상대가 너무 약했음)
        local catU = UnitCatalog.get(unitType)
        if catU and catU.race ~= "human" then
            local sum, n = 0, 0
            for _, did in ipairs(Account.cardDeck or {}) do
                local dp = Account.unitProgress and Account.unitProgress[did]
                if did ~= "" and dp then sum = sum + (dp.level or 1); n = n + 1 end
            end
            if n > 0 then myLv = math.max(1, math.floor(sum / n + 0.5)) + 1 end   -- 등급 보너스가 없는 만큼 +1
        end
        -- v0.21.5 적 유닛 레벨 = 내 같은 유닛 레벨 (강한 상대만 +1). 예전: max(단계 레벨, 내 레벨+1) → 키울수록 적이 더 세졌음
        if World.tutorialMatch then unitLv = 1 else unitLv = myLv + (enemyBoostOn() and ENEMY_BOOST.unitLv or 0) end
        local ls = HeroInv.levelStats(unitType, unitLv)
        unitLv = ls.level
        hp = math.floor(hp * ls.hpMult + 0.5)
        atk = math.floor((atk + ls.atkBonus) * ls.atkMult + 0.5)
        def = def + ls.defBonus
        pt = ls.perks
    end
    -- v0.20 유닛 업그레이드 스킬 (특수 효과)
    if pt then
        atkSpeed = atkSpeed / (1 + pt.aspd)
        range = range * (1 + pt.range)
        areaTargets = areaTargets + pt.area
        speed = speed * (1 + pt.speed)
        baseCrit = baseCrit + pt.crit
    end
    -- v0.43.0 종족 시너지 (같은 종족 3 · 5 · 8장)
    local rb = {}
    if World.raceCounts and World.raceCounts[team] and UnitCatalog.get(unitType) then
        rb = RaceSyn.bonus(World.raceCounts[team], RaceSyn.raceOf(unitType))
    end
    if rb.hp then hp = math.floor(hp * (1 + rb.hp) + 0.5) end
    if rb.def then def = def + rb.def end
    if rb.aspd then atkSpeed = atkSpeed / (1 + rb.aspd) end
    if rb.speed then speed = speed * (1 + rb.speed) end
    if rb.range then range = range * (1 + rb.range) end
    if rb.atk then atk = math.floor(atk * (1 + rb.atk) + 0.5) end
    -- v0.24.0 영웅 연계: 전용 유닛의 영웅이 이 팀의 출전 영웅이면 공격 +10%
    local synergy = false
    if ex and ex.hero == heroId then
        synergy = true
        atk = math.floor(atk * (1 + HeroRoster.SYNERGY_ATK) + 0.5)
    end

    table.insert(World.units, {
        team = team,
        type = unitType,
        heroId = heroId,
        displayName = spec.name,
        mark = spec.mark,
        trait = spec.trait,
        isAir = isAir,
        canHitAir = canHitAir,
        ownerSlot = ownerSlot,
        isSummon = isSummon or false,
        line = line,
        baseRange = spec.range,
        x = spawnX,
        y = spawnY,
        hp = hp,
        maxHp = hp,
        atk = atk,
        def = def,
        range = (World.lanePath and range < 70) and math.floor(range * 1.5) or range,   -- v0.46.1 도트 맵: 근접도 살짝 떨어져 싸움
        areaTargets = areaTargets,
        atkSpeed = atkSpeed,
        atkTimer = 0,
        speed = speed,
        slowTimer = 0,
        burnTimer = 0,
        burnDmg = 0,
        frenzyTimer = 0,
        weakenTimer = 0,
        color = color,
        lv = unitLv,
        bobOffset = math.random() * 6,
        baseArea = areaTargets,
        baseCrit = baseCrit,
        critChance = baseCrit,
        critMult = critMult,
        blockBase = pt and pt.block or 0,
        blockChance = pt and pt.block or 0,
        chargeMult = pt and pt.charge or 0,
        chargeCd = 0,
        lifeBase = (pt and pt.lifesteal or 0) + tLife + (rb.life or 0),
        lifesteal = (pt and pt.lifesteal or 0) + tLife + (rb.life or 0),
        raceSlow = rb.slow or 0,   -- v0.43.0 해골 시너지: 공격하면 적 둔화
        reflect = (pt and pt.reflect or 0) + tReflect,
        stunChance = pt and pt.stun or 0,
        burnOnHit = pt and pt.burn or 0,
        airDmgMult = 1 + (pt and pt.air or 0),
        bldDmgMult = 1 + (pt and pt.bld or 0),
        lastStand = pt and pt.laststand or 0,
        regen = pt and pt.regen or 0,
        healMult = 1 + (pt and pt.heal or 0) + tHeal,
        lane = 0,
        petLv = 0,
        laneY = spawnY,
        rallyT = 0,
        retreatT = 0,
        retreated = false,
        kiteT = 0,
        elemFx = "",           -- v0.20.2 맞은 속성 효과: fire · ice · wind · shock
        elemFxT = 0,
        dustT = 0,          -- v0.21.2 강아지 펫 발밑 먼지
        uskillLv = 0,
        castAnimT = 0, castAnimDur = 0.9,   -- v0.23.3 영웅 스킬 시전 동작
        shoutT = 0, shoutText = "", headY = spawnY - 60   -- v0.23.3 영웅 외침 말풍선
    })
    local nu = World.units[#World.units]
    -- v0.24.0 영웅 전용 유닛 특성 (기존 장치 재사용: 돌격 배수 · 흡혈 · 기절 확률 · 주기 회복)
    if ex then
        nu.exUnit = true
        nu.synergy = synergy
        nu.artKind = unitType
        if ex.charge then nu.chargeMult = math.max(nu.chargeMult, ex.charge) end
        if ex.lifesteal then nu.lifeBase = nu.lifeBase + ex.lifesteal; nu.lifesteal = nu.lifesteal + ex.lifesteal end
        if ex.stun then nu.stunChance = nu.stunChance + ex.stun end
        if ex.healPulse then nu.healPulse = ex.healPulse; nu.healPulseT = 1.5 end
        if ex.proj then nu.projKind = ex.proj; nu.projTint = ex.tint end
    end
    if unitType == "King" then   -- v0.22 영웅별 전투 그림 · 주변 효과
        local hdef = HeroRoster.getHero(heroId)
        nu.heroAura = hdef.aura or "king"
        nu.heroColor = hdef.color or { 1.00, 0.84, 0.36 }   -- v0.23.2 오라 색 = 영웅 고유 색
        if heroId ~= "human" then nu.artKind = "hero_" .. heroId end
    end
    -- v0.31 카드 목록 유닛 그림 (사람 병사는 카드 등급 그림 · 상대는 등급 1)
    if not nu.artKind and UnitCatalog.get(unitType) then
        local grade = 1
        if team == "blue" then grade = CardGrade.of(Account, unitType) end
        nu.artKind = UnitCatalog.artKind(unitType, grade)
    end
    assignLane(nu)
    local slv = st.uskill[unitType] or 0
    if slv > 0 then applyUnitSkill(nu, slv) end
end

local function countAliveLine(slot, line)
    local c = 0
    for _, u in ipairs(World.units) do
        if u.ownerSlot == slot and u.hp > 0 and u.line == line then c = c + 1 end
    end
    return c
end

-- 팀 전진 방향 (가로 전장: 아군 = 오른쪽 +1, 적군 = 왼쪽 -1)
local function fwdY(team) return (team == "blue") and 1 or -1 end

local function findKing(team)
    for _, u in ipairs(World.units) do
        if u.team == team and u.type == "King" and u.hp > 0 then return u end
    end
    return nil
end

local function countAliveUnitsForSlotAndType(slot, unitType)
    local c = 0
    for _, u in ipairs(World.units) do
        if u.ownerSlot == slot and u.hp > 0 and (not unitType or u.type == unitType) then
            c = c + 1
        end
    end
    return c
end

-- 일반 건물 수 (방어 타워는 전용 자리라 건물 한도에서 제외)
local function countBuildings(team)
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    local c = 0
    for _, s in ipairs(slots) do
        if s.building and s.building ~= "defense_tower" and s.hp > 0 then c = c + 1 end
    end
    return c
end

local function getMaxBuildings(team)
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    local n = 0
    for _, s in ipairs(slots) do
        if s.building ~= "defense_tower" then n = n + 1 end
    end
    return math.min(World.MAX_BUILDINGS, n)
end

-- v0.16 → v0.20: 건물 종류별로 알맞은 자리에 자동 건설 (자리 번호 대신 본성과의 거리·높이로 고름 → 맵 배치가 달라도 맞게)
--   병영 = 가장 앞 · 궁수/마법사 = 뒤쪽 가운데 · 그리폰 둥지 = 위아래 가장자리
local function slotScore(buildingType, slot, base)
    local dist = math.abs(slot.x - base.x)
    local edge = math.abs(slot.y - base.y)
    if buildingType == "barracks" then return -dist + edge * 0.1
    elseif buildingType == "archery" then return dist + edge * 0.3
    elseif buildingType == "mage_tower" then return dist + edge * 0.15 + 5
    elseif buildingType == "griffin_nest" then return -edge * 2 + dist * 0.3
    end
    return nil
end
local function findSlotFor(slots, buildingType)
    local base = (slots == World.redSlots) and World.redBasePos or World.blueBasePos
    local best, bestS = nil, nil
    for i = 1, #slots do
        if not slots[i].building then
            local sc = slotScore(buildingType, slots[i], base)
            if sc == nil then return slots[i] end
            if bestS == nil or sc < bestS then best, bestS = slots[i], sc end
        end
    end
    return best
end

local function findAnyEmptySlot(slots)
    for i = 1, #slots do
        if not slots[i].building then
            return slots[i]
        end
    end
    return nil
end

local function buildOnSlot(slot, buildingType)
    local maxHp = World.BUILDING_HP[buildingType] or 800
    for _, bs in ipairs(World.blueSlots) do
        if bs == slot then maxHp = math.floor(maxHp * ArmyUI.buildingMult(Account, buildingType) * (1 + HB().bldHpPct / 100) + 0.5) end
    end
    slot.building = buildingType
    slot.hp = maxHp
    slot.maxHp = maxHp
    slot.spawnTimer = 0
    slot.spawnInterval = 3.0
    slot.isProducing = false
    slot.knightSpawnTimer = 0
    slot.knightSpawnInterval = 3.0
    slot.isProducingKnight = false
    slot.archerSpawnTimer = 0
    slot.archerSpawnInterval = 3.0
    slot.isProducingArcher = false
    slot.nextType = "Knight"
end

local function spawnPopup(x, y, text, color)
    table.insert(World.popups, { x = x, y = y, text = text, color = color, timer = 1.2 })
end

local function countUnits(team)
    local c = 0
    for _, u in ipairs(World.units) do
        if u.team == team and u.hp > 0 then c = c + 1 end
    end
    return c
end



local function resetGame(targetPhase)
    LobbyUI.result = nil
    World.paused = false
    World.myEmote, World.oppEmote = nil, nil
    UI.emoteOpen = false
    World.deck = {}
    World.deckCd = {}
    World.heroShouts = {}   -- v0.23.3
    local oldSkills = Account.skillDeck or {}
    if ClashMode.on then oldSkills = {} end   -- v0.40.0 카드 대전: 스킬은 덱 카드로만
    for _, sid in ipairs(oldSkills) do
        local sd = ArmyUI.skillById(sid)
        if sd then   -- v0.23.3 빈 칸 · 없어진 스킬(광역 마법)은 건너뜀
            table.insert(World.deck, sid)
            if sd.cd > 0 then World.deckCd[sid] = sd.cd end   -- v0.15: 시작할 때 모든 스킬 재사용 대기 (가득)
        end
    end
    local nextPhase = targetPhase or "prep"
    if nextPhase ~= "title" then
        HeroInv.closeScreen()
        MetaSys.close()
    end
    syncWindowOrientationForPhase(nextPhase)

    World.gameTimer = 300
    World.spawnEnabled = true
    World.gamePhase = nextPhase
    World.winner = nil
    World.heroDeathAnim = { active = false, team = nil, timer = 0, duration = 1.4 }

    World.blueBaseHp = World.BASE_HP_MAIN
    World.redBaseHp = World.BASE_HP_MAIN
    World.blueGold = World.START_GOLD
    World.redGold = World.START_GOLD
    World.blueWorkerProduceTimer = World.WORKER_AUTO_PRODUCE_INTERVAL
    World.redWorkerProduceTimer = World.WORKER_AUTO_PRODUCE_INTERVAL
    World.blueAiTimer = 1.6
    World.redAiTimer = 2.2
    -- v0.22 적 영웅: 초보 보호·튜토리얼은 기본 영웅, 그 뒤엔 7명 중 무작위
    if World.tutorialMatch or newbieMatch() then World.redHeroId = "human"
    else World.redHeroId = HeroRoster.ORDER[math.random(1, #HeroRoster.ORDER)] end
    refreshTeamColors()
    World.projectiles = {}
    World.spriteFx = {}
    PxFx.clear()
    World.buff = { blue = {}, red = {} }   -- v0.43.0
    World.curses = {}
    World.summonFx = {}
    World.camX = 0

    UI.settingsModalOpen = false
    UI.surrenderConfirmOpen = false
    UI.choiceModalOpen = false
    UI.elementModalOpen = false
    UI.elementSkillModalOpen = false
    UI.currentChoices = {}
    UI.drawBanner.timer = 0
    World.blueWorkerRespawnQueue = {}
    World.redWorkerRespawnQueue = {}
    World.workers = {}
    World.units = {}
    World.popups = {}
    World.attackLines = {}
    World.areaEffects = {}

    blueState = newTeamState()
    redState = newTeamState()
    -- v0.16: 출전 덱과 전직 상태 적용 (적은 실력에 맞춰 무작위 전직)
    ArmyUI.applyDeck(Account, blueState)
    ArmyUI.applyRandomDeck(redState, getEnemyTier(), newbieMatch() or not Account.tutMatchDone or (World.opponent and not World.opponent.strong and getEnemyTier() < 4), World.redHeroId)   -- v0.21.5 초보 보호 · 튜토리얼 판: 적 전직 없음

    hero = {
        x = 430, y = 400, speed = 260, facing = 1, isMoving = false,
        level = 1, aoePower = HERO_BASE_AOE_POWER, aoeRadius = HERO_BASE_AOE_RADIUS,
        skillCd = HERO_SKILL_CD, skillTimer = HERO_SKILL_CD,   -- v0.15: 광역 마법도 대기 시간부터 시작
        targetingMode = false
    }
    redHero = {
        x = 970, y = 400, facing = -1,
        level = 1, aoePower = HERO_BASE_AOE_POWER, aoeRadius = HERO_BASE_AOE_RADIUS,
        skillCd = HERO_SKILL_CD, skillTimer = 5.0
    }
    syncHeroStats()

    initSlots()
    -- 스테이지 맵 (1~4 쉬움 · 5~7 보통 · 8~10 어려움 · 이후 순환). 개발자 모드에선 에디터 맵 우선
    local mapIndex = (World.opponent and World.opponent.mapIndex) or StageMaps.indexForStage(Account.stage)
    local stageMap = StageMaps.load(mapIndex) or StageMaps.load(1)
    World.weather = StageMaps.weatherFor(mapIndex)
    World.mapInfo = stageMap
    if stageMap then applyMapTableToWorld(stageMap, true) end
    -- 맵 난이도 보정
    -- (맵 난이도 보정은 강한 상대와의 경기에만 적용)
    -- v0.21 튜토리얼을 아직 안 끝냈으면 아주 쉬운 판 (적 약하게 · 쉬운 맵 보정 없음)
    World.tutorialMatch = not Account.tutMatchDone   -- v0.21.4 쉬운 첫 판은 계정당 한 번만 (다시 보기 · 건너뛰기와 무관)
    if World.tutorialMatch and World.opponent then World.opponent.strong = false end
    local mi = (World.opponent and not World.opponent.strong) and {} or (World.mapInfo or {})
    World.hbCache = nil
    World.blueGold = World.blueGold + (mi.playerGoldBonus or 0) + (HB().startGold or 0)
    World.redGold = math.max(0, World.redGold + math.min(0, mi.enemyGoldBonus or 0) + (enemyBoostOn() and ENEMY_BOOST.startGold or 0))   -- v0.21.5 어려운 맵의 적 시작 골드 덤(+30) 제거
    if World.tutorialMatch then World.redGold = math.max(30, World.redGold - 80) end
    if World.opponent and not World.opponent.strong then World.redGold = math.max(60, World.redGold - 20) end
    World.baseHpMax = { blue = math.floor(World.BASE_HP_MAIN * ArmyUI.buildingMult(Account, "castle") * (1 + (MetaSys.getPetBonuses(Account).bldHpPct + HB().bldHpPct) / 100) + 0.5), red = math.floor(World.BASE_HP_MAIN * BuildingUp.mult(BuildingUp.level(Account, "castle")) * (mi.enemyBaseHpMult or 1.0) * (World.tutorialMatch and 0.6 or (enemyBoostOn() and ENEMY_BOOST.baseHp or 1)) + 0.5) }
    World.blueBaseHp = World.baseHpMax.blue
    World.redBaseHp = World.baseHpMax.red
    -- 양 (장식용으로 주변을 어슬렁거림)
    World.sheep = {}
    for i, sp in ipairs(World.sheepSpots or {}) do
        table.insert(World.sheep, { x = sp.x, y = sp.y, hx = sp.x, hy = sp.y, tx = sp.x, ty = sp.y, state = "grass", t = math.random() * 3, seed = i * 0.37, facing = (i % 2 == 0) and 1 or -1 })
    end
    -- 떠다니는 구름 (어려운 맵일수록 많고 짙음)
    World.clouds = {}
    for i = 1, (World.cloudCount or 2) do
        table.insert(World.clouds, { x = math.random(-300, World.mapW), y = math.random(80, World.mapH - 160), v = 10 + math.random() * 14, kind = math.random(1, 8), s = 0.55 + math.random() * 0.45 })
    end
    buildNavGrid()
    hero.x, hero.y = World.blueBasePos.x + 70, World.blueBasePos.y
    redHero.x, redHero.y = World.redBasePos.x - 70, World.redBasePos.y
    if nextPhase == "prep" and World.mapInfo and World.mapInfo.name then
        local mi2 = World.mapInfo
        local opp = World.opponent
        UI.drawBanner.text = (opp and ("VS " .. opp.name .. "  ·  ") or "") .. mi2.name .. "  ·  날씨: " .. (StageMaps.WEATHER_LABEL[World.weather] or "맑음")
        UI.drawBanner.color = StageMaps.DIFF_COLOR[mi2.difficulty] or { 1, 1, 1 }
        UI.drawBanner.timer = 4.0
    end
    if nextPhase == "prep" then
        -- v0.24.0 판마다 전투곡 무작위 (강한 상대 · 어려운 맵이면 어두운 결전곡 4번이 자주)
        local dark = 0
        if World.opponent and World.opponent.strong and not World.tutorialMatch then dark = dark + 1 end
        if World.mapInfo and World.mapInfo.difficulty == "hard" then dark = dark + 1 end
        SFX.pickBattleTrack(dark)
    end
    World.redExtraWorkerAt = nil
    clashSetup()   -- v0.30 카드 대전: 성 + 방어 타워 2로 시작
    World.shake, World.hitstop, World.dmgNums = 0, 0, {}
    -- v0.24.0 치명타 이펙트 · 쿨다운 초기화 (미리 만든 칸은 재사용)
    World.critJoltCd, World.critSfxCd = 0, 0
    if World.critFx then for _, cf in ipairs(World.critFx) do cf.on = false end end
    World.baseHitT = { blue = 0, red = 0 }
    if initWeather then initWeather() end
end

local function beginMatchEnd(winningTeam)
    if World.gamePhase == "gameover" or World.gamePhase == "dying" then return end
    World.winner = winningTeam
    World.gamePhase = "dying"
    Haptics.play((winningTeam == "BLUE") and "win" or "lose")   -- v0.38.3 승리 · 패배 진동
    if World.tutorialMatch then Account.tutMatchDone = true end   -- v0.21.4 쉬운 첫 판은 한 번만
    if winningTeam == "BLUE" then Account.lossStreak = 0 else Account.lossStreak = (Account.lossStreak or 0) + 1 end   -- v0.21.5 연패 구제용
    UI.surrenderConfirmOpen = false
    UI.choiceModalOpen = false
    UI.elementModalOpen = false
    UI.elementSkillModalOpen = false
    hero.targetingMode = false
    World.aimSkill = nil
    World.heroDeathAnim.active = true
    World.heroDeathAnim.team = (winningTeam == "BLUE") and "red" or "blue"
    World.heroDeathAnim.timer = 0
    local playedStage = Account.stage
    local tierR = getEnemyTier()
    local strongR = World.opponent and World.opponent.strong
    World.lastResult = { win = (winningTeam == "BLUE"), stage = playedStage, gold = 0, exp = 0, gems = 0, newStage = false }
    Account.matchStats = Account.matchStats or { wins = 0, losses = 0 }
    if winningTeam == "BLUE" then Account.matchStats.wins = Account.matchStats.wins + 1 else Account.matchStats.losses = Account.matchStats.losses + 1 end
    if winningTeam == "BLUE" then
        local goldGain = 150 + tierR * 12 + (strongR and 80 or 0)
        local expGain = 25 + tierR * 2 + (strongR and 10 or 0)
        Account.exp = Account.exp + expGain
        Account.gold = Account.gold + goldGain
        Account.gems = Account.gems + 3
        MetaSys.recordEvent(Account, "wins", 1)
        local newHero = HeroRoster.refreshUnlocks(Account)   -- v0.22 승리 수로 새 영웅 해금
        -- v0.24.0 전용 유닛 합류 안내
        if newHero then LobbyUI.toast("새 영웅 해금! [" .. newHero.name .. "] 전용 유닛 합류: " .. HeroRoster.exclusiveNames(newHero.id)) end
        -- v0.21.5 스테이지: 3승마다 +1 (예전엔 오르는 곳이 없어 1에 고정 → 상자 보상 · 스테이지 업적이 멈춰 있었음)
        local newStage = math.min(30, 1 + math.floor(winCount() / 3))
        if newStage > (Account.stage or 1) then
            Account.stage = newStage
            Account.maxStage = math.max(Account.maxStage or 1, newStage)
        end
        World.lastResult.gold, World.lastResult.exp, World.lastResult.gems = goldGain, expGain, 3
        SFX.play("win")
    else
        -- 패배 위로 보상 (소량)
        Account.exp = Account.exp + 8
        Account.gold = Account.gold + 40
        World.lastResult.gold, World.lastResult.exp = 40, 8
        SFX.play("lose")
    end
    while Account.exp >= Account.maxExp do
        Account.exp = Account.exp - Account.maxExp
        Account.level = Account.level + 1
        Account.maxExp = Account.maxExp + 20
    end
    -- v0.13 승리 포인트 · 랭크 점수 · 승리/패배 팩 → 결과 화면
    local res = LobbyUI.applyMatchResult(Account, winningTeam == "BLUE", strongR, World.lastResult.gold)
    -- v0.43.1 예전 건물 카드 대신: 건물 진화 자금(골드) — 건물 진화는 골드로 함
    if winningTeam == "BLUE" then
        res.building = { name = "건물 진화 자금", n = 300 }
        Account.gold = (Account.gold or 0) + 300
    end
    World.pendingResult = res
    SaveSystem.save(Account)
end

local function openSurrenderConfirm()
    if World.gamePhase == "gameover" or World.gamePhase == "dying" then return end
    UI.surrenderConfirmOpen = true
    hero.targetingMode = false
    World.aimSkill = nil
end

local function getElementDetailCards(st, element)
    local allCards
    if element == "fire" then
        allCards = {
            { id = "fire_dot_up", title = "작열 화상 강화 (100G)", desc = "교전 시 화상 지속 피해\n초당 +6 추가", color = { 0.98, 0.37, 0.27 } },
            { id = "fire_burst_up", title = "폭발 잉걸불 (100G)", desc = "교전 마법 공격력 +10\n화상 피해 초당 +4", color = { 0.89, 0.55, 0.22 } },
            { id = "fire_inferno_mark", title = "연쇄 작열 (100G)", desc = "화상 지속 피해 초당 +5\n마법사 공격력 +6", color = { 0.90, 0.30, 0.23 } }
        }
    elseif element == "ice" then
        allCards = {
            { id = "ice_slow_up", title = "빙결 한파 강화 (100G)", desc = "교전 시 이동·공격속도\n둔화 비율 추가 상승", color = { 0.52, 0.83, 0.93 } },
            { id = "ice_chill_area", title = "서리 파동 (100G)", desc = "둔화 효율 +8%\n교전 마법 공격력 +8", color = { 0.62, 0.89, 0.96 } },
            { id = "ice_deep_freeze", title = "혹한 결빙 (100G)", desc = "둔화 효율 +10%\n마법사 공격력 +6", color = { 0.34, 0.70, 0.90 } }
        }
    else
        allCards = {
            { id = "wind_gale_power", title = "질풍 공격 강화 (100G)", desc = "교전 바람 마법\n공격력 +10 강화", color = { 0.55, 0.87, 0.58 } },
            { id = "wind_storm_range", title = "폭풍 사거리·범위 (100G)", desc = "사정거리 +25 / 범위 +1\n바람 위력 +5", color = { 0.60, 0.91, 0.62 } },
            { id = "wind_tempest_burst", title = "선풍 돌격 (100G)", desc = "바람 마법 공격력 +8\n다중 타격 범위 +1", color = { 0.46, 0.79, 0.50 } }
        }
    end

    local result = {}
    for _, card in ipairs(allCards) do
        local alreadyLearned = st and st.learnedElementSkills and st.learnedElementSkills[card.id]
        if not alreadyLearned then
            table.insert(result, card)
        end
    end
    return result
end

local function getChoiceCost(choiceId, team)
    local base = CHOICE_COSTS[choiceId] or 100
    if string.sub(choiceId, 1, 7) == "uskill_" then base = 120 end
    if team == "blue" then
        local d = HB().buildDiscount or 0
        if d > 0 then base = math.max(10, math.floor(base * (1 - d / 100) + 0.5)) end
    end
    return base
end

local function generateThreeChoices(team, gold)
    local st = getTeamState(team)
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    local defSpot = (team == "blue") and World.blueDefenseSpot or World.redDefenseSpot
    local choices = {}
    local usedIds = {}
    local canBuildMore = (countBuildings(team) < getMaxBuildings(team)) and (findAnyEmptySlot(slots) ~= nil)
    local _, curTotalWorkers = getWorkerCurrentAndTotal(team)
    local heroId = (team == "blue") and (Account.selectedHeroId or "human") or (World.redHeroId or "human")
    local U = HeroRoster.getHero(heroId).units

    local function card(id, title, desc, color, priority, art)
        local cost = getChoiceCost(id, team)
        return { id = id, title = title .. " (" .. cost .. "G)", desc = desc, color = color, priority = priority, cost = cost, art = art }
    end
    local function pushChoice(item)
        if not usedIds[item.id] then
            usedIds[item.id] = true
            table.insert(choices, item)
        end
    end

    -- v0.20.2 생산 속도 카드 (병영이 있을 때)
    if st.hasBarracks and st.prodBoost < PROD_BOOST_MAX then
        if math.random(1, 100) <= 30 then
            pushChoice(card("prod_boost_30", "생산 속도 +30%", "모든 건물 유닛 생산 속도 +30%\n(현재 +" .. st.prodBoost .. "%)", { 0.45, 0.85, 1.0 }, 3, "tower"))
        end
        if st.prodBoost + 60 <= PROD_BOOST_MAX and math.random(1, 100) <= 20 then
            pushChoice(card("prod_boost_60", "생산 속도 +60%", "모든 건물 유닛 생산 속도 +60%\n(현재 +" .. st.prodBoost .. "%)", { 1.0, 0.75, 0.25 }, 4, "tower"))
        end
    end
    if st.hasMageTower and st.mageCap < World.MAX_CAP_LIMIT and math.random(1, 100) <= 15 then
        pushChoice(card("tower_cap_plus", "마법사 정원 추가",
            "마법사 정원 +1\n(현재 " .. st.mageCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.72, 0.35, 0.95 }, 2, "Mage"))
    end
    local workerChance = (team == "blue") and World.blueWorkerChance or World.redWorkerChance
    local tutNeedBarracks = World.tutorialMatch and team == "blue" and not st.hasBarracks   -- v0.21.5 튜토리얼: 병영 카드가 꼭 나오게
    if #choices < 3 and (not tutNeedBarracks) and curTotalWorkers < maxWorkers(team) and math.random(1, 100) <= workerChance then
        pushChoice(card("worker", "일꾼 추가 투입",
            "금광 채굴 일꾼 +1\n(현재 " .. curTotalWorkers .. "/" .. maxWorkers(team) .. "명)", { 0.95, 0.76, 0.18 }, 3, "pawn"))
    end

    local pool = {}
    local function add(item) table.insert(pool, item) end

    -- 건물
    if canBuildMore and not st.hasBarracks then
        add(card("build_barracks", "병영 건설", "체력 1000 / 전사 1명부터 생산\n다른 생산 건물의 필수 건물", { 0.25, 0.65, 0.95 }, 5, "Knight"))
    end
    if canBuildMore and not st.hasArchery and st.hasBarracks then
        add(card("build_archery", "궁술장 건설", "체력 900 / 궁수 1명부터 생산\n원거리 지원 사격", { 0.28, 0.78, 0.42 }, 4, "Archer"))
    end
    if canBuildMore and not st.hasMageTower and st.allow.mage and st.hasBarracks then
        add(card("build_mage_tower", "마법사 건물 건설", "체력 800 / 마법사 생산\n불·물·바람 속성 선택", { 0.60, 0.35, 0.90 }, 4, "Mage"))
    end
    if not st.hasDefenseTower and hasValidSpot(defSpot) then
        add(card("build_defense_tower", "방어 타워 건설", "체력 650 / 사거리 250\n자동 사격 (전용 자리)", { 0.35, 0.72, 0.55 }, 3, "tower"))
    end
    -- 최종 유닛: 왕 (한 판 1회 · 건물 2개 이상)
    -- v0.20: 영웅은 건물을 모두 지으면 나오는 [영웅 등장] 버튼으로 (카드 없음)

    -- 병영: 전사 라인 · 창병 라인
    if st.hasBarracks then
        if st.knightCap < World.MAX_CAP_LIMIT then
            add(card("knight_cap_plus", U[st.warriorClass].name .. " 정원 추가",
                "전사 라인 최대 정원 +1\n(현재 " .. st.knightCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.2, 0.75, 0.85 }, 2, st.warriorClass))
        end
        -- v0.18 유닛별 스킬 카드 (전사 · 검사 · 광전사 · 창병 · 기마병 각각 따로)
        local skTypes = { st.warriorClass }
        if st.lancerUnlocked then table.insert(skTypes, st.lancerClass) end
        for _, ut in ipairs(skTypes) do
            local sk = UNIT_SKILLS[ut]
            local lvNow = st.uskill[ut] or 0
            if sk and lvNow < UNIT_SKILL_MAX then
                add(card("uskill_" .. ut, U[ut].name .. " 스킬: " .. sk.name,
                    unitSkillText(ut, lvNow + 1) .. "\n(Lv." .. lvNow .. " → Lv." .. (lvNow + 1) .. " / 최대 " .. UNIT_SKILL_MAX .. ")", { 0.55, 0.70, 0.95 }, 3, ut))
            end
        end
        -- v0.16: 전직은 군대 화면에서 (전장 전직 카드 없음)
        if not st.lancerUnlocked then
            if st.allow.lancer then
                add(card("unlock_lancer", U[st.lancerClass].name .. " 훈련", "병영에서 " .. U[st.lancerClass].name .. " 생산 시작\n(1명부터 · 정원 추가로 늘어남)", { 0.50, 0.66, 0.95 }, 4, st.lancerClass))
            end
        else
            if st.lancerCap < World.MAX_CAP_LIMIT then
                add(card("lancer_cap_plus", U[st.lancerClass].name .. " 정원 추가",
                    "창병 라인 최대 정원 +1\n(현재 " .. st.lancerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.45, 0.62, 0.92 }, 2, st.lancerClass))
            end
        end
    end

    -- 궁술장
    if st.hasArchery then
        if st.archerCap < World.MAX_CAP_LIMIT then
            add(card("archer_cap_plus", "궁수 정원 추가",
                "궁수 최대 정원 +1\n(현재 " .. st.archerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.22, 0.80, 0.55 }, 2, "Archer"))
        end
        if st.archerSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            add(card("archer_skill_range_area", "궁수 스킬 강화",
                "사거리 +20% · 3인 관통 · 공격력 +5\n(강화 " .. st.archerSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 0.35, 0.88, 0.52 }, 3, "Archer"))
        end
    end

    -- 특수 유닛 해금 카드: 성직자 · 공성 투석기
    if st.hasBarracks and not st.special1Unlocked and st.allow.special1 then
        local sp1 = U.Special1
        add(card("unlock_special1", sp1.name .. " 해금", (sp1.traitDesc or "특수 유닛") .. "\n(본성에서 생산 · 1기부터)", sp1.color, 4, "Special1"))
    end
    if st.hasBarracks and not st.special2Unlocked and st.allow.special2 then
        local sp2 = U.Special2
        add(card("unlock_special2", sp2.name .. " 해금", (sp2.traitDesc or "특수 유닛") .. "\n(본성에서 생산 · 1기부터)", sp2.color, 4, "Special2"))
    end

    -- v0.16 그리폰 둥지: 공중 유닛 (그리폰 / 하늘기사단장)
    if canBuildMore and not st.hasGriffinNest and st.allow.griffin and st.hasBarracks then
        add(card("build_griffin_nest", "그리폰 둥지 건설", "체력 950 / " .. U[st.griffinClass].name .. " 생산\n공중 유닛 · 근접 유닛은 공격 불가", { 1.0, 0.82, 0.35 }, 4, st.griffinClass))
    end
    if st.hasGriffinNest then
        if st.griffinCap < World.MAX_CAP_LIMIT then
            add(card("griffin_cap_plus", U[st.griffinClass].name .. " 정원 추가",
                "공중 유닛 정원 +1\n(현재 " .. st.griffinCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 1.0, 0.85, 0.4 }, 2, st.griffinClass))
        end
        if st.griffinSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            add(card("griffin_skill_up", "공중 유닛 강화",
                "공격 +6 · 사거리 +15\n(강화 " .. st.griffinSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 1.0, 0.9, 0.45 }, 3, st.griffinClass))
        end
    end

    if st.hasMageTower then
        if not st.mageElement then
            add(card("select_mage_element", "마법사 속성 선택", "불 / 물 / 바람 속성 확정 후\n다음 선택에서 기술 강화 가능", { 0.75, 0.45, 1.0 }, 4, "Mage"))
        elseif st.mageSkillCount < World.MAX_CLASS_SKILL_LEVEL and #getElementDetailCards(st, st.mageElement) > 0 then
            local elemName = (st.mageElement == "fire") and "불 속성" or (st.mageElement == "ice") and "물 속성" or "바람 속성"
            add(card("upgrade_chosen_element_skill", elemName .. " 기술 업그레이드",
                "확정된 " .. elemName .. " 기술 (중복불가)\n(강화 " .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 1.0, 0.55, 0.25 }, 4, "icon_" .. st.mageElement))
        end
    end

    if st.heroSkillUpCount < World.MAX_HERO_SKILL_UP then
        add(card("hero_aoe_skill", "영웅 광역 마법", "광역 피해 +15 / 반경 +15\n(단 1회 강화 가능)", { 0.92, 0.45, 0.28 }, 2, "skill"))
    end

    if tutNeedBarracks then
        for pi, it in ipairs(pool) do
            if it.id == "build_barracks" then pushChoice(table.remove(pool, pi)); break end
        end
    end
    while #choices < 3 and #pool > 0 do
        local idx = math.random(1, #pool)
        pushChoice(table.remove(pool, idx))
    end

    -- 추천: 우선순위가 가장 높고 지금 살 수 있는 카드
    local bestIdx, bestScore = 1, -1
    for i, c in ipairs(choices) do
        local sc = (c.priority or 1) + ((gold >= c.cost) and 10 or 0)
        if sc > bestScore then bestScore = sc; bestIdx = i end
    end
    for i, c in ipairs(choices) do c.recommended = (i == bestIdx) end
    return choices
end

local function applyMageElement(team, element)
    local st = getTeamState(team)
    if st.mageElement then
        return false
    end

    st.mageElement = element
    for _, u in ipairs(World.units) do
        if u.team == team and BT(u.type) == "Mage" and u.hp > 0 then
            if element == "fire" then u.color = { 0.99, 0.39, 0.28 }
            elseif element == "ice" then u.color = { 0.54, 0.84, 0.93 }
            elseif element == "wind" then
                u.color = { 0.58, 0.90, 0.93 }
                u.atk = u.atk + 8 + st.windPowerBonus
                u.range = u.range + 45
                u.areaTargets = u.areaTargets + 1
            end
        end
    end

    local labelMap = {
        fire = "불 속성 확정! 다음 선택에서 불 속성 기술을 고를 수 있습니다.",
        ice  = "물 속성 확정! 다음 선택에서 물 속성 기술을 고를 수 있습니다.",
        wind = "바람 속성 확정! 다음 선택에서 바람 속성 기술을 고를 수 있습니다."
    }
    if team == "blue" then
        UI.drawBanner.text = labelMap[element]
        UI.drawBanner.color = { 1.00, 0.84, 0.35 }
        UI.drawBanner.timer = 2.6
    end
    return true
end

local function applyElementDetailSkill(team, skillId)
    local st = getTeamState(team)
    if st.mageSkillCount >= World.MAX_CLASS_SKILL_LEVEL then return false end
    if st.learnedElementSkills[skillId] then return false end

    st.learnedElementSkills[skillId] = true
    st.mageSkillCount = st.mageSkillCount + 1

    if skillId == "fire_dot_up" then
        st.fireDotBonus = st.fireDotBonus + 6
        if team == "blue" then UI.drawBanner.text = "불 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 작열 화상 강화!" end
    elseif skillId == "fire_burst_up" then
        st.fireDotBonus = st.fireDotBonus + 4
        st.mageBonusAtk = st.mageBonusAtk + 10
        for _, u in ipairs(World.units) do if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 10 end end
        if team == "blue" then UI.drawBanner.text = "불 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 폭발 잉걸불!" end
    elseif skillId == "fire_inferno_mark" then
        st.fireDotBonus = st.fireDotBonus + 5
        st.mageBonusAtk = st.mageBonusAtk + 6
        for _, u in ipairs(World.units) do if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 6 end end
        if team == "blue" then UI.drawBanner.text = "불 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 연쇄 작열!" end
    elseif skillId == "ice_slow_up" then
        st.iceSlowBonus = st.iceSlowBonus + 0.12
        if team == "blue" then UI.drawBanner.text = "물 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 빙결 한파 강화!" end
    elseif skillId == "ice_chill_area" then
        st.iceSlowBonus = st.iceSlowBonus + 0.08
        st.mageBonusAtk = st.mageBonusAtk + 8
        for _, u in ipairs(World.units) do if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 8 end end
        if team == "blue" then UI.drawBanner.text = "물 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 서리 파동!" end
    elseif skillId == "ice_deep_freeze" then
        st.iceSlowBonus = st.iceSlowBonus + 0.10
        st.mageBonusAtk = st.mageBonusAtk + 6
        for _, u in ipairs(World.units) do if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 6 end end
        if team == "blue" then UI.drawBanner.text = "물 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 혹한 결빙!" end
    elseif skillId == "wind_gale_power" then
        st.windPowerBonus = st.windPowerBonus + 10
        for _, u in ipairs(World.units) do if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 10 end end
        if team == "blue" then UI.drawBanner.text = "바람 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 질풍 공격 강화!" end
    elseif skillId == "wind_storm_range" then
        st.windPowerBonus = st.windPowerBonus + 5
        st.mageBonusRange = st.mageBonusRange + 25
        st.mageBonusArea = st.mageBonusArea + 1
        for _, u in ipairs(World.units) do
            if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 5; u.range = u.range + 25; u.areaTargets = u.areaTargets + 1 end
        end
        if team == "blue" then UI.drawBanner.text = "바람 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 폭풍 사거리·범위!" end
    elseif skillId == "wind_tempest_burst" then
        st.windPowerBonus = st.windPowerBonus + 8
        st.mageBonusArea = st.mageBonusArea + 1
        for _, u in ipairs(World.units) do
            if u.team == team and BT(u.type) == "Mage" then u.atk = u.atk + 8; u.areaTargets = u.areaTargets + 1 end
        end
        if team == "blue" then UI.drawBanner.text = "바람 속성 기술(" .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ") 선풍 돌격!" end
    end

    if team == "blue" then
        UI.drawBanner.color = { 0.81, 0.96, 0.91 }
        UI.drawBanner.timer = 2.4
    end
    return true
end

-- 카드 효과 적용. 실제로 적용되었으면 true를 반환 (실패 시 골드를 차감하지 않기 위함)
local function applyChoice(team, choice)
    local st = getTeamState(team)
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    local basePos = (team == "blue") and World.blueBasePos or World.redBasePos
    local isBlue = (team == "blue")
    local done = false

    local function banner(text, color)
        if isBlue then
            UI.drawBanner.text = text
            UI.drawBanner.color = color
        end
    end

    local function buildAt(buildingType, flagKey, text, color, popup)
        local slot = findSlotFor(slots, buildingType)
        if slot and countBuildings(team) < getMaxBuildings(team) then
            buildOnSlot(slot, buildingType)
            spawnSpriteFx("dust", slot.x, slot.y + 20, 1.2, 0.6)
            if team == "blue" then SFX.play("build", 0.1) end
            st[flagKey] = true
            banner(text, color)
            spawnPopup(slot.x, slot.y - 42, popup, color)
            return true
        end
        return false
    end

    local fy = fwdY(team)
    local U = HeroRoster.getHero(isBlue and (Account.selectedHeroId or "human") or (World.redHeroId or "human")).units
    if choice.id == "build_archery" then
        done = buildAt("archery", "hasArchery", "궁술장 건설(체력 900)! 궁수 생산 시작", { 0.45, 1, 0.6 }, "궁술장 건설!")
        if done then st.archerUnlocked = true end
    elseif choice.id == "unlock_lancer" then
        if st.hasBarracks and not st.lancerUnlocked then
            st.lancerUnlocked = true
            banner("창병 훈련 시작! 병영에서 " .. U[st.lancerClass].name .. " 생산 (최대 " .. st.lancerCap .. "명)", { 0.6, 0.8, 1 })
            done = true
        end
    elseif choice.id == "lancer_cap_plus" then
        if st.lancerUnlocked and st.lancerCap < World.MAX_CAP_LIMIT then
            st.lancerCap = st.lancerCap + 1
            banner("창병 라인 정원 추가! (현재 " .. st.lancerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.6, 0.8, 1 })
            done = true
        end
    elseif choice.id == "promote_swordsman" or choice.id == "promote_berserker" then
        if st.hasBarracks and st.warriorClass == "Knight" then
            st.warriorClass = (choice.id == "promote_swordsman") and "Swordsman" or "Berserker"
            banner("전직 완료! 이제부터 병영에서 [" .. U[st.warriorClass].name .. "]이(가) 생산됩니다.", { 1, 0.85, 0.4 })
            for _, sl in ipairs(slots) do
                if sl.building == "barracks" and sl.hp > 0 then spawnSpriteFx("heal", sl.x, sl.y - 10, 0.5, 0.8) end
            end
            done = true
        end
    elseif choice.id == "promote_horseman" then
        if st.lancerUnlocked and st.lancerClass == "Lancer" then
            st.lancerClass = "Horseman"
            banner("전직 완료! 이제부터 병영에서 [" .. U.Horseman.name .. "]이 생산됩니다.", { 1, 0.85, 0.4 })
            done = true
        end
    elseif choice.id == "summon_king" then
        if not st.kingUsed and st.heroReady then
            st.kingUsed = true
            spawnUnit(team, "King", basePos.x + fy * 110, basePos.y, nil)
            spawnSpriteFx("heal", basePos.x + fy * 110, basePos.y - 20, 1.6, 1.2)
            spawnSpriteFx("heal", basePos.x + fy * 110, basePos.y - 70, 1.1, 1.0, 0.15)
            World.shake = math.max(World.shake or 0, 5)
            SFX.play("hero", 0.9)
            if team == "blue" then vibrate("bigSkill") end
            local bHid = (team == "blue") and (Account.selectedHeroId or "human") or (World.redHeroId or "human")   -- v0.23.3 영웅별 오라 문구
            banner("영웅이 출격했습니다! " .. (HeroRoster.getHero(bHid).auraDesc or "") .. " · 스킬 자동 사용", { 1, 0.85, 0.3 })
            spawnPopup(basePos.x + fy * 110, basePos.y - 60, "영웅 출격!", { 1, 0.9, 0.3 })
            done = true
        end
    elseif choice.id == "worker" then
        if spawnWorker(team, math.random(-20, 20), math.random(-20, 20)) then
            banner("일꾼이 1명 추가 투입되었습니다!", { 1, 0.85, 0.2 })
            spawnPopup(basePos.x, basePos.y - 60, "+1 일꾼", { 1, 0.85, 0.2 })
            done = true
        end
    elseif choice.id == "build_barracks" then
        done = buildAt("barracks", "hasBarracks", "병영 건설(체력 1000)! 전사(최대 3명) 생산", { 0.4, 0.9, 1 }, "병영 건설!")
    elseif choice.id == "build_mage_tower" then
        done = buildAt("mage_tower", "hasMageTower", "마법사 건물 건설(체력 800)! 마법사 생산", { 0.8, 0.55, 1 }, "마법사 건물!")
    elseif choice.id == "build_griffin_nest" then
        done = buildAt("griffin_nest", "hasGriffinNest", "그리폰 둥지 건설! " .. U[st.griffinClass].name .. " 생산 (공중)", { 1.0, 0.85, 0.35 }, "그리폰 둥지!")
    elseif choice.id == "griffin_cap_plus" then
        if st.hasGriffinNest and st.griffinCap < World.MAX_CAP_LIMIT then
            st.griffinCap = st.griffinCap + 1
            banner("공중 유닛 정원 추가! (현재 " .. st.griffinCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 1.0, 0.85, 0.4 })
            done = true
        end
    elseif choice.id == "build_royal_guard_post" then
        done = buildAt("royal_guard_post", "hasRoyalGuardPost", "왕실 근위소 건설! 공중 유닛 소환", { 1.0, 0.85, 0.25 }, "왕실 근위소!")
    elseif choice.id == "build_gm_tower" then
        done = buildAt("gm_tower", "hasGrandMasterTower", "기사 타워 건설! 그랜드마스터 소환!", { 1, 0.8, 0.2 }, "기사 타워!")
    elseif choice.id == "build_defense_tower" then
        local spot = isBlue and World.blueDefenseSpot or World.redDefenseSpot
        if not st.hasDefenseTower and hasValidSpot(spot) then
            local hpMax = World.BUILDING_HP.defense_tower
            table.insert(slots, { x = spot.x, y = spot.y, building = "defense_tower", hp = hpMax, maxHp = hpMax, spawnTimer = 0, spawnInterval = 1.0, isProducing = false, nextType = "Knight" })
            st.hasDefenseTower = true
            banner("방어 타워 건설! 사거리 안 적을 자동 사격합니다.", { 0.5, 1, 0.75 })
            spawnPopup(spot.x, spot.y - 40, "방어 타워!", { 0.5, 1, 0.75 })
            done = true
        end
    elseif choice.id == "griffin_skill_up" then
        if st.hasGriffinNest and st.griffinSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            st.griffinSkillCount = st.griffinSkillCount + 1
            st.griffinBonusAtk = st.griffinBonusAtk + 6
            st.griffinBonusRange = st.griffinBonusRange + 15
            if st.griffinSkillCount >= 3 then
                st.griffinAreaTargets = math.min(3, st.griffinAreaTargets + 1)
            end
            for _, u in ipairs(World.units) do
                if u.team == team and u.line == "griffin" and u.hp > 0 then
                    u.atk = u.atk + 6
                    u.range = (u.baseRange or 130) + st.griffinBonusRange
                    u.areaTargets = math.min(3, st.griffinAreaTargets)
                end
            end
            banner("공중 유닛 강화 (" .. st.griffinSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ")! 공격+6 · 사거리+15", { 1.0, 0.88, 0.35 })
            done = true
        end
    elseif choice.id == "unlock_archer" then
        if st.hasBarracks and not st.archerUnlocked then
            st.archerUnlocked = true
            for _, slot in ipairs(slots) do
                if slot.building == "barracks" and slot.hp > 0 then
                    if countAliveUnitsForSlotAndType(slot, "Archer") < st.archerCap then
                        local dir = isBlue and 1 or -1
                        spawnUnit(team, "Archer", slot.x + dir * 45, slot.y + math.random(-18, 18), slot)
                    end
                end
            end
            banner("병영 궁수 소환(최대 2명)! 기사 정원과 분리되었습니다.", { 0.45, 1, 0.6 })
            done = true
        end
    elseif choice.id == "knight_cap_plus" then
        if st.knightCap < World.MAX_CAP_LIMIT then
            st.knightCap = st.knightCap + 1
            banner("전사 라인 정원 추가! (현재 " .. st.knightCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.4, 0.9, 1 })
            done = true
        end
    elseif choice.id == "archer_cap_plus" then
        if st.archerCap < World.MAX_CAP_LIMIT then
            st.archerCap = st.archerCap + 1
            banner("궁수 정원 추가! (현재 " .. st.archerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.45, 1, 0.65 })
            done = true
        end
    elseif choice.id == "prod_boost_30" or choice.id == "prod_boost_60" then
        if st.prodBoost < PROD_BOOST_MAX then
            local add = (choice.id == "prod_boost_60") and 60 or 30
            st.prodBoost = math.min(PROD_BOOST_MAX, st.prodBoost + add)
            banner("생산 속도 +" .. add .. "%! (지금 +" .. st.prodBoost .. "%)", { 0.55, 0.9, 1 })
            if isBlue then SFX.play("skill", 0.1) end
            done = true
        end
    elseif choice.id == "tower_cap_plus" then
        if st.mageCap < World.MAX_CAP_LIMIT then
            st.mageCap = st.mageCap + 1
            banner("타워 유닛 추가 증설! (현재 " .. st.mageCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.85, 0.6, 1 })
            done = true
        end
    elseif choice.id == "select_mage_element" then
        -- 플레이어는 속성 선택 모달로 넘어가고, 골드는 속성 확정 시 차감
        if isBlue and not st.mageElement then UI.elementModalOpen = true end
        return false
    elseif choice.id == "upgrade_chosen_element_skill" then
        if isBlue and st.mageElement and st.mageSkillCount < World.MAX_CLASS_SKILL_LEVEL then UI.elementSkillModalOpen = true end
        return false
    elseif string.sub(choice.id, 1, 7) == "uskill_" then
        local ut = string.sub(choice.id, 8)
        st.uskill = st.uskill or {}
        local lvNow = st.uskill[ut] or 0
        if UNIT_SKILLS[ut] and lvNow < UNIT_SKILL_MAX then
            st.uskill[ut] = lvNow + 1
            for _, u in ipairs(World.units) do
                if u.team == team and u.type == ut and u.hp > 0 then applyUnitSkill(u, lvNow + 1) end
            end
            banner(HeroRoster.HEROES.human.units[ut].name .. " [" .. UNIT_SKILLS[ut].name .. "] Lv." .. (lvNow + 1) .. "! " .. unitSkillText(ut, lvNow + 1), { 0.75, 0.85, 1 })
            done = true
        end
    elseif choice.id == "knight_skill_def_atk" then
        if st.knightSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            st.knightSkillCount = st.knightSkillCount + 1
            st.knightBonusDef = st.knightBonusDef + 4
            st.knightBonusAtk = st.knightBonusAtk + 5
            for _, u in ipairs(World.units) do
                if u.team == team and (u.line == "warrior" or u.line == "lancer") and u.hp > 0 then u.def = u.def + 4; u.atk = u.atk + 5 end
            end
            banner("근접 라인 강화 (" .. st.knightSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ")! 방어 +4 · 공격 +5", { 0.75, 0.85, 1 })
            done = true
        end
    elseif choice.id == "archer_skill_range_area" then
        if (st.archerUnlocked or st.hasArchery) and st.archerSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            st.archerSkillCount = st.archerSkillCount + 1
            st.archerRangeMult = st.archerRangeMult + 0.20
            st.archerAreaMult = st.archerAreaMult + 0.35
            st.archerBonusAtk = st.archerBonusAtk + 5
            for _, u in ipairs(World.units) do
                if u.team == team and BT(u.type) == "Archer" and u.hp > 0 then
                    u.range = (u.baseRange or 135) * st.archerRangeMult
                    u.atk = u.atk + 5
                    u.areaTargets = 3
                end
            end
            banner("궁수 스킬 강화 (" .. st.archerSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ")!", { 0.55, 1, 0.65 })
            done = true
        end
    elseif choice.id == "gm_skill_up" then
        if st.gmSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            st.gmSkillCount = st.gmSkillCount + 1
            st.gmBonusAtk = st.gmBonusAtk + 8
            st.gmBonusDef = st.gmBonusDef + 4
            for _, u in ipairs(World.units) do
                if u.team == team and u.type == "GrandMaster" and u.hp > 0 then u.atk = u.atk + 8; u.def = u.def + 4 end
            end
            banner("그랜드마스터 스킬 강화 (" .. st.gmSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ")!", { 1.0, 0.82, 0.2 })
            done = true
        end
    elseif choice.id == "unlock_special1" or choice.id == "unlock_special2" or choice.id == "unlock_special3" then
        local idx = choice.id:sub(-1)
        local flagKey = "special" .. idx .. "Unlocked"
        if not st[flagKey] then
            st[flagKey] = true
            spawnUnit(team, "Special" .. idx, basePos.x + fy * 120, basePos.y + math.random(-40, 40), nil)
            if isBlue then
                local sp = HeroRoster.getUnitSpec(Account.selectedHeroId, "Special" .. idx)
                banner("[" .. sp.name .. "] 해금 및 즉시 출격! (" .. (sp.traitDesc or "") .. ")", sp.color)
            end
            done = true
        end
    elseif choice.id == "hero_aoe_skill" then
        if st.heroSkillUpCount < World.MAX_HERO_SKILL_UP then
            st.heroSkillUpCount = st.heroSkillUpCount + 1
            st.heroBonusPower = st.heroBonusPower + 15
            st.heroBonusRadius = math.min(110, st.heroBonusRadius + 15)
            syncHeroStats()
            if isBlue then
                banner("영웅 광역 마법 강화 완료 (1/1)! 피해 " .. hero.aoePower .. " / 반경 " .. hero.aoeRadius, { 1, 0.65, 0.35 })
            else
                redHero.level = redHero.level + 1
            end
            done = true
        end
    end

    if done then
        if isBlue then
            UI.drawBanner.timer = 2.2
            SFX.play(choice.id:find("^build_") and "build" or "click")
        end
    end
    return done
end

-- 카드 1장을 구매 시도 (AI·자동전투 공용). 성공 시 골드 차감 후 true
local function tryBuyChoice(team, picked, pickSkillFn)
    local st = getTeamState(team)
    local goldKey = (team == "blue") and "blueGold" or "redGold"
    local cost = getChoiceCost(picked.id, team)
    if World[goldKey] < cost then return false end
    local ok = false
    if picked.id == "select_mage_element" then
        if not st.mageElement then
            local elems = { "fire", "ice", "wind" }
            ok = applyMageElement(team, elems[math.random(1, #elems)])
        end
    elseif picked.id == "upgrade_chosen_element_skill" then
        local cards = getElementDetailCards(st, st.mageElement or "fire")
        if #cards > 0 then
            local chosen = pickSkillFn and pickSkillFn(cards) or cards[math.random(1, #cards)]
            ok = applyElementDetailSkill(team, chosen.id)
        end
    else
        ok = applyChoice(team, picked)
    end
    if ok then World[goldKey] = World[goldKey] - cost end
    return ok
end




-- 지형/장애물 이동 판정: 나무·바위 통과불가(공중 제외) / 덤불 속도 -15% / 강가 속도 -30%
-- v0.23.3 렉: 나무·바위·연못·절벽을 64px 칸으로 나눠 두고, 이동 판정 때 근처 칸만 봄 (전투 갱신 중에만 사용)
-- 프레임마다 장애물 목록이 바뀌었는지(개수·좌표 합) 확인해 바뀌었을 때만 다시 나눔. 판정 결과(막힘 여부)는 원래와 같음
local OBS_CELL = 64
local obsGrid = { on = false, sig = -1, cells = {} }
local function obsGridPut(cells, cx, cy, e)
    local key = cy * 4096 + cx
    local lst = cells[key]
    if not lst then lst = { n = 0 }; cells[key] = lst end
    lst.n = lst.n + 1
    lst[lst.n] = e
end
local function obsGridAdd(cells, x, y, base)
    obsGridPut(cells, math.floor(x / OBS_CELL), math.floor(y / OBS_CELL), { x = x, y = y, base = base, rect = false, w = 0, h = 0 })
end
local function obsGridAddRect(cells, p)
    local e = { x = p.x, y = p.y, base = 0, rect = true, w = p.w, h = p.h }
    local x0, x1 = math.min(p.x, p.x + p.w), math.max(p.x, p.x + p.w)
    local y0, y1 = math.min(p.y, p.y + p.h), math.max(p.y, p.y + p.h)
    for cy = math.floor(y0 / OBS_CELL), math.floor(y1 / OBS_CELL) do
        for cx = math.floor(x0 / OBS_CELL), math.floor(x1 / OBS_CELL) do
            obsGridPut(cells, cx, cy, e)
        end
    end
end
local function obsGridPrepare()
    local trees, rocks = World.trees, World.rocks
    local ponds, cliffs = World.ponds or {}, World.cliffs or {}
    local sig = 0
    local n = 0
    for _, tr in ipairs(trees) do n = n + 1; sig = sig + tr.x * 1.37 + tr.y * 0.71 end
    for _, rk in ipairs(rocks) do n = n + 1; sig = sig + rk.x * 0.53 + rk.y * 1.91 end
    for _, p in ipairs(ponds) do n = n + 1; sig = sig + p.x * 0.29 + p.y * 1.13 + p.w * 0.61 + p.h * 1.77 end
    for _, p in ipairs(cliffs) do n = n + 1; sig = sig + p.x * 1.59 + p.y * 0.37 + p.w * 1.21 + p.h * 0.83 end
    sig = sig + n * 100003
    if obsGrid.sig ~= sig then
        local cells = {}
        for _, tr in ipairs(trees) do obsGridAdd(cells, tr.x, tr.y, 20) end
        for _, rk in ipairs(rocks) do obsGridAdd(cells, rk.x, rk.y, 18) end
        for _, p in ipairs(ponds) do obsGridAddRect(cells, p) end
        for _, p in ipairs(cliffs) do obsGridAddRect(cells, p) end
        obsGrid.cells = cells
        obsGrid.sig = sig
    end
    obsGrid.on = true
end
local function obsGridHit(nx, ny, r)
    local reach = 20 + r + 1   -- 원(나무 20·바위 18) 중심이 이 안 · 사각형은 걸친 칸마다 들어 있음
    local c0, c1 = math.floor((nx - reach) / OBS_CELL), math.floor((nx + reach) / OBS_CELL)
    local r0, r1 = math.floor((ny - reach) / OBS_CELL), math.floor((ny + reach) / OBS_CELL)
    local cells = obsGrid.cells
    for cy = r0, r1 do
        for cx = c0, c1 do
            local lst = cells[cy * 4096 + cx]
            if lst then
                for k = 1, lst.n do
                    local e = lst[k]
                    if e.rect then
                        if nx > e.x - r and nx < e.x + e.w + r and ny > e.y - r and ny < e.y + e.h + r then
                            return true
                        end
                    else
                        local dx, dy = nx - e.x, ny - e.y
                        if math.sqrt(dx * dx + dy * dy) < (e.base + r) then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function isBlockedByObstacle(nx, ny, entityRadius)
    local r = entityRadius or 12
    if obsGrid.on then   -- v0.23.3 (나무·바위·연못·절벽 모두 칸으로 확인)
        return obsGridHit(nx, ny, r)
    end
    do
        for _, tr in ipairs(World.trees) do
            local dx, dy = nx - tr.x, ny - tr.y
            if math.sqrt(dx * dx + dy * dy) < (20 + r) then
                return true
            end
        end
        for _, rk in ipairs(World.rocks) do
            local dx, dy = nx - rk.x, ny - rk.y
            if math.sqrt(dx * dx + dy * dy) < (18 + r) then
                return true
            end
        end
    end
    for _, p in ipairs(World.ponds or {}) do
        if nx > p.x - r and nx < p.x + p.w + r and ny > p.y - r and ny < p.y + p.h + r then
            return true
        end
    end
    for _, p in ipairs(World.cliffs or {}) do   -- 고원·절벽
        if nx > p.x - r and nx < p.x + p.w + r and ny > p.y - r and ny < p.y + p.h + r then
            return true
        end
    end
    return false
end

local function getTerrainSpeedMult(x, y)
    local mult = 1.0
    for _, rv in ipairs(World.rivers) do
        local dx, dy = x - rv.x, y - rv.y
        if math.sqrt(dx * dx + dy * dy) <= 52 then
            mult = math.min(mult, 0.70) -- 강가: 속도 -30%
        end
    end
    for _, bs in ipairs(World.bushes) do
        local dx, dy = x - bs.x, y - bs.y
        if math.sqrt(dx * dx + dy * dy) <= 22 then
            mult = math.min(mult, 0.85) -- 덤불: 속도 -15%
        end
    end
    return mult
end

-- 상태이상 헬퍼: 더 강한 효과가 약한 효과에 덮어써지지 않도록 처리
local function applySlow(target, duration, factor)
    factor = factor or 0.55
    if target.slowTimer and target.slowTimer > 0 and target.slowFactor then
        factor = math.min(target.slowFactor, factor)
    end
    target.slowFactor = factor
    target.slowTimer = math.max(target.slowTimer or 0, duration)
end

-- v0.20.2 속성 마법·스킬에 맞으면 1초간 불타기 / 얼음 덮임 / 바람 소용돌이 / 번개 효과
local function setElemFx(target, kind)
    if target and target.elemFxT ~= nil then
        target.elemFx = kind
        target.elemFxT = 1.0
    end
end
local function applyBurn(target, duration, dps)
    if target.burnTimer and target.burnTimer > 0 and (target.burnDmg or 0) > dps then
        -- 기존 화상이 더 강하면 피해량은 유지하고 지속시간만 갱신
        target.burnTimer = math.max(target.burnTimer, duration)
        return
    end
    target.burnDmg = dps
    target.burnTimer = math.max(target.burnTimer or 0, duration)
end

-- 한 걸음 이동 (장애물 미끄러짐 + 측면 회피). 길찾기는 아래 moveTowards가 담당
local function stepTowards(entity, tx, ty, dt)
    local dx, dy = tx - entity.x, ty - entity.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist < 6 then return true end

    local slowFactor = (entity.slowTimer and entity.slowTimer > 0) and (entity.slowFactor or 0.55) or 1.0
    local frenzyFactor = (entity.frenzyTimer and entity.frenzyTimer > 0) and 1.35 or 1.0
    if entity.team and teamBuff(entity.team, "haste") then frenzyFactor = frenzyFactor * 1.3 end   -- v0.43.0 바람의 가호
    local terrainMult = (entity.isAir or entity.trait == "treant") and 1.0 or getTerrainSpeedMult(entity.x, entity.y)
    local effectiveSpeed = math.max(12, entity.speed * slowFactor * frenzyFactor * terrainMult)
    local ux, uy = dx / dist, dy / dist
    local step = effectiveSpeed * dt
    local nextX = entity.x + ux * step
    local nextY = entity.y + uy * step

    if entity.isAir or isBlockedByObstacle(entity.x, entity.y, 12) then
        -- 공중 유닛, 또는 이미 장애물에 겹쳐 생성된 경우: 자유 이동으로 빠져나오기
        entity.x = nextX
        entity.y = nextY
    elseif not isBlockedByObstacle(nextX, nextY, 12) then
        entity.x = nextX
        entity.y = nextY
    elseif math.abs(ux) > 0.15 and not isBlockedByObstacle(nextX, entity.y, 12) then
        entity.x = nextX
    elseif math.abs(uy) > 0.15 and not isBlockedByObstacle(entity.x, nextY, 12) then
        entity.y = nextY
    else
        -- 정면 장애물 우회: 목표 방향의 수직 벡터로 회피 이동
        local sideA_x, sideA_y = entity.x - uy * step, entity.y + ux * step
        local sideB_x, sideB_y = entity.x + uy * step, entity.y - ux * step
        local aOk = sideA_y >= 110 and sideA_y <= World.mapH - 80 and not isBlockedByObstacle(sideA_x, sideA_y, 12)
        local bOk = sideB_y >= 110 and sideB_y <= World.mapH - 80 and not isBlockedByObstacle(sideB_x, sideB_y, 12)
        if aOk and bOk then
            if distBetween(sideA_x, sideA_y, tx, ty) <= distBetween(sideB_x, sideB_y, tx, ty) then
                entity.x, entity.y = sideA_x, sideA_y
            else
                entity.x, entity.y = sideB_x, sideB_y
            end
        elseif aOk then
            entity.x, entity.y = sideA_x, sideA_y
        elseif bOk then
            entity.x, entity.y = sideB_x, sideB_y
        end
    end

    World.faceBy(entity, dx, dy)
    entity.movedT = 0.15   -- 이동 애니메이션 표시용
    return false
end

-- 스프라이트 이펙트 / 투사체 생성 헬퍼
spawnSpriteFx = function(kind, x, y, scale, dur, delay)
    World.spriteFx = World.spriteFx or {}
    table.insert(World.spriteFx, { kind = kind, x = x, y = y, scale = scale or 0.5, t = -(delay or 0), dur = dur or 0.6 })
end
local function spawnProjectile(kind, x1, y1, x2, y2, dur, tint)
    World.projectiles = World.projectiles or {}
    -- v0.24.0 tint: 마법탄 색 (영웅 전용 마법 유닛)
    table.insert(World.projectiles, { kind = kind, x1 = x1, y1 = y1, x2 = x2, y2 = y2, t = 0, dur = dur or 0.25, tint = tint })
end
-- 타격감: 번쩍임 · 넉백 · 피해 숫자 · 화면 흔들림
local function addDmgNum(x, y, v, red, big)
    World.dmgNums = World.dmgNums or {}
    if #World.dmgNums >= 70 then table.remove(World.dmgNums, 1) end
    table.insert(World.dmgNums, { x = x + math.random(-8, 8), y = y, v = v, t = 0, red = red, big = big })
end
-- v0.24.0 치명타 타격감: 별 터짐 이펙트(art/fx/crit/crit.png, 없으면 그려서) · 금색 숫자 · 살짝 흔들림 · 히트스톱
-- 흔들림 · 멈칫은 전역 쿨다운(0.35초)이 있어 치명타가 연달아 터져도 계속 흔들리거나 멈추지 않음
local CRIT_FX_MAX = 12
local CRIT_FX_DUR = 0.3
local CRIT_JOLT_CD = 0.35
local function critImpact(x, y, big)
    local pool = World.critFx
    if not pool then
        pool = {}
        for i = 1, CRIT_FX_MAX do pool[i] = { on = false, x = 0, y = 0, t = 0, s = 0.6, rot = 0 } end
        World.critFx = pool
    end
    -- 빈 칸 · 없으면 가장 오래된 칸을 다시 씀 (동시에 최대 12개)
    local slot, oldest = nil, -1
    for i = 1, CRIT_FX_MAX do
        local c = pool[i]
        if not c.on then slot = c; break end
        if c.t > oldest then oldest = c.t; slot = c end
    end
    slot.on = true
    slot.x, slot.y, slot.t = x, y, 0
    slot.s = big and 0.8 or 0.62
    slot.rot = math.random() * 0.8 - 0.4
    if PxFx.count("crit") < 6 then PxFx.spawn("crit", x, y + 16, big and 1.3 or 1.0) end   -- v0.42.0 큰 별 터짐
    if (World.critJoltCd or 0) <= 0 then
        World.critJoltCd = CRIT_JOLT_CD
        World.shake = math.max(World.shake or 0, 4)
        World.hitstop = math.max(World.hitstop or 0, 0.05)
    end
    if (World.critSfxCd or 0) <= 0 then
        World.critSfxCd = 0.1
        SFX.play("crit", 0.08)
    end
end
local function updateCritFx(rdt)
    World.critJoltCd = math.max(0, (World.critJoltCd or 0) - rdt)
    World.critSfxCd = math.max(0, (World.critSfxCd or 0) - rdt)
    local pool = World.critFx
    if not pool then return end
    for i = 1, CRIT_FX_MAX do
        local c = pool[i]
        if c.on then
            c.t = c.t + rdt
            if c.t >= CRIT_FX_DUR then c.on = false end
        end
    end
end
local function drawCritFx(sh)
    local pool = World.critFx
    if not pool then return end
    local ca = sh and sh.fx.crit
    for i = 1, CRIT_FX_MAX do
        local c = pool[i]
        if c.on then
            local p = math.min(1, c.t / CRIT_FX_DUR)
            local a = 1 - math.max(0, (p - 0.6) / 0.4)
            if ca then
                local n = #ca.quads
                local idx = math.min(n, math.floor(p * n) + 1)
                if ca.additive then love.graphics.setBlendMode("add") end
                love.graphics.setColor(1, 1, 1, a)
                love.graphics.draw(ca.img, ca.quads[idx], c.x, c.y, c.rot, c.s, c.s, ca.size / 2, ca.size / 2)
                love.graphics.setBlendMode("alpha")
            else
                -- 그림 파일이 없을 때: 금색 · 흰색 별 터짐 (8갈래 빛살 + 빛 고리 · 눈 맵에서도 보이게 주황 테두리)
                local grow = 1 - (1 - p) * (1 - p)
                local R = 64 * c.s * (0.7 + 0.5 * grow)
                love.graphics.setColor(1.00, 0.84, 0.35, 0.75 * a * (1 - p))
                love.graphics.setLineWidth(3)
                love.graphics.circle("line", c.x, c.y, R * (0.45 + 0.6 * grow))
                love.graphics.setLineWidth(1)
                for k = 0, 7 do
                    local ang = c.rot + k * math.pi / 4
                    local len = R * ((k % 2 == 0) and 1 or 0.6)
                    local wdt = R * ((k % 2 == 0) and 0.16 or 0.11)
                    local cs, sn = math.cos(ang), math.sin(ang)
                    local px, py = -sn * wdt, cs * wdt
                    love.graphics.setColor(0.83, 0.50, 0.15, 0.9 * a)
                    love.graphics.polygon("fill", c.x + px * 1.35, c.y + py * 1.35, c.x + cs * (len + 4), c.y + sn * (len + 4), c.x - px * 1.35, c.y - py * 1.35)
                    love.graphics.setColor(1.00, 0.84, 0.32, a)
                    love.graphics.polygon("fill", c.x + px, c.y + py, c.x + cs * len, c.y + sn * len, c.x - px, c.y - py)
                    love.graphics.setColor(1.00, 1.00, 0.89, a)
                    love.graphics.polygon("fill", c.x + px * 0.45, c.y + py * 0.45, c.x + cs * len * 0.62, c.y + sn * len * 0.62, c.x - px * 0.45, c.y - py * 0.45)
                end
                love.graphics.setColor(1.00, 1.00, 0.91, a)
                love.graphics.circle("fill", c.x, c.y, R * 0.2 * (1.3 - p))
                love.graphics.setBlendMode("add")
                love.graphics.setColor(0.98, 0.81, 0.33, 0.4 * a)
                love.graphics.circle("fill", c.x, c.y, R * 0.5)
                love.graphics.setBlendMode("alpha")
            end
        end
    end
end
-- v0.46.1 코믹 말풍선 이모트 (도트 맵): cheer 음표 · sweat 땀 · question ? · angry 💢 · heart · zzz · excl !
local EMOTE_IDX = { cheer = 0, sweat = 1, question = 2, angry = 3, heart = 4, zzz = 5, excl = 6 }
local function unitEmote(u, id, dur, force)
    if not World.castleBaked or not u or u.isAir then return end
    local now = love.timer.getTime()
    if not force and (u.emoteCdUntil or 0) > now then return end
    dur = math.max(3.0, dur or 3.0)   -- v0.46.1 감독님: 최소 3초는 떠 있게
    u.emote = { id = id, t0 = now, dur = dur }
    u.emoteCdUntil = now + dur + 2.0 + math.random() * 2.5
end
World.unitEmote = unitEmote

local function onHit(src, target, dmg, kind)
    target.hitT = 0.14
    if kind ~= "building" and target.hp and target.maxHp then
        if target.hp <= 0 and src then unitEmote(src, (math.random() < 0.6) and "heart" or "cheer", 1.4, true)   -- 쓰러뜨리면 하트 · 음표
        elseif target.hp < target.maxHp * 0.3 and not target.lowHpEmoted then target.lowHpEmoted = true; unitEmote(target, "sweat", 1.5, true)   -- 체력 바닥: 땀
        elseif target.hp > 0 and math.random() < 0.12 then unitEmote(target, "angry", 1.2) end   -- 맞으면 가끔 💢
    end
    if src and (src.raceSlow or 0) > 0 and kind ~= "building" and target.hp then applySlow(target, 1.0, 1 - src.raceSlow) end   -- v0.43.0 해골 시너지
    if kind ~= "building" and src then
        local dx, dy = target.x - src.x, target.y - src.y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < 1 then d = 1 end
        local melee = (src.range or 40) < 70
        local kb = (src.trait == "siege") and 10 or (melee and 7 or 3)
        if World.lanePath then kb = 0 end   -- v0.46.1 클래시 로얄식: 맞아도 밀리지 않음
        local nx, ny = target.x + dx / d * kb, target.y + dy / d * kb * 0.6
        if ny > 100 and ny < World.mapH - 40 and not isBlockedByObstacle(nx, ny, 10) then target.x, target.y = nx, ny end
        if melee then
            -- v0.42.0 일반 타격: 불꽃 튐 + 아주 짧은 멈칫(쿨다운 0.22초라 계속 멈추지 않음)
            if PxFx.count("hit") < 10 then PxFx.spawn("hit", target.x + math.random(-6, 6), target.y - 12, 0.9) end
            if (World.hitCd or 0) <= 0 then
                World.hitstop = math.max(World.hitstop or 0, 0.035)
                World.hitCd = 0.22
            end
        end
    end
    addDmgNum(target.x, target.y - 34, dmg, target.team == "blue", dmg >= 40)
    if dmg >= 40 then World.shake = math.max(World.shake or 0, 3) end
end

-- 공격 모션 시작 (스프라이트 공격 애니메이션 + 목표 쪽으로 몸 돌리기)
local function startAttackAnim(u, tx, ty)
    local dur = math.min(0.55, math.max(0.3, u.atkSpeed * 0.7))
    u.atkAnimT, u.atkAnimDur = dur, dur
    if tx then World.faceBy(u, tx - u.x, (ty or u.y) - u.y) end
end

-- 내비게이션 그리드 생성 (전투 시작 시 · 맵 변경 시)
buildNavGrid = function()
    local obstacles = {}
    for _, tr in ipairs(World.trees) do table.insert(obstacles, { x = tr.x, y = tr.y, r = 20 }) end
    for _, rk in ipairs(World.rocks) do table.insert(obstacles, { x = rk.x, y = rk.y, r = 18 }) end
    for _, p in ipairs(World.ponds or {}) do table.insert(obstacles, { x = p.x, y = p.y, w = p.w, h = p.h, rect = true }) end
    for _, p in ipairs(World.cliffs or {}) do table.insert(obstacles, { x = p.x, y = p.y, w = p.w, h = p.h, rect = true }) end
    Nav.build(obstacles, World.mapW, World.mapH, 110, World.mapH - 80)
end

Nav.budget = 0          -- 프레임당 A* 탐색 허용 횟수 (love.update에서 충전)
Nav.BUDGET_PER_FRAME = 6

-- 지능형 이동: 직선으로 갈 수 있으면 직진, 막혀 있으면 A* 경로를 따라 우회.
-- 제자리에 끼면(0.5초간 거의 못 움직임) 경로를 강제로 다시 계산합니다.
local function moveTowards(entity, tx, ty, dt)
    if entity.isAir or not Nav.ready then
        return stepTowards(entity, tx, ty, dt)
    end
    local dx, dy = tx - entity.x, ty - entity.y
    if dx * dx + dy * dy < 36 then
        entity.path = nil
        return true
    end

    -- 끼임 감지
    entity.stuckT = (entity.stuckT or 0) + dt
    if entity.stuckT >= 0.5 then
        local lx, ly = entity.lastX or entity.x + 100, entity.lastY or entity.y
        local moved = distBetween(lx, ly, entity.x, entity.y)
        local expected = (entity.speed or 60) * 0.5 * 0.2
        if moved < math.max(3, expected) then
            entity.forcePathT = 1.5       -- 1.5초 동안은 직진 판정 무시하고 경로 사용
            entity.path = nil
            entity.repathT = 0
            entity.unstickSide = -(entity.unstickSide or 1)
        end
        entity.lastX, entity.lastY = entity.x, entity.y
        entity.stuckT = 0
    end
    if entity.forcePathT and entity.forcePathT > 0 then entity.forcePathT = entity.forcePathT - dt end

    local forced = entity.forcePathT and entity.forcePathT > 0
    if not forced and Nav.lineClear(entity.x, entity.y, tx, ty) then
        entity.path = nil
        return stepTowards(entity, tx, ty, dt)
    end

    -- 경로 (재)계산: 없음 / 맵 변경 / 주기 만료 / 목표가 많이 움직임
    entity.repathT = (entity.repathT or 0) - dt
    local p = entity.path
    local needPath = (not p) or entity.pathVer ~= Nav.version or entity.repathT <= 0
        or (entity.pathGX and distBetween(entity.pathGX, entity.pathGY, tx, ty) > 48)
    if needPath and Nav.budget > 0 then
        Nav.budget = Nav.budget - 1
        p = Nav.findPath(entity.x, entity.y, tx, ty)
        entity.path = p
        entity.pathIdx = 1
        entity.pathVer = Nav.version
        entity.pathGX, entity.pathGY = tx, ty
        entity.repathT = 1.0 + math.random() * 0.6
    end

    if p and p[entity.pathIdx or 1] then
        local i = entity.pathIdx or 1
        -- 다음 웨이포인트가 바로 보이면 건너뛰기 (경로 단축)
        if i < #p and Nav.lineClear(entity.x, entity.y, p[i + 1].x, p[i + 1].y) then i = i + 1 end
        local wp = p[i]
        if distBetween(entity.x, entity.y, wp.x, wp.y) < 8 then
            if i >= #p then
                -- 목표가 장애물 안이라 경로가 근처에서 끝난 경우: 도착 처리
                if p.short then entity.path = nil; return true end
                entity.path = nil
                return stepTowards(entity, tx, ty, dt)
            end
            i = i + 1
            wp = p[i]
        end
        entity.pathIdx = i
        local arrived = stepTowards(entity, wp.x, wp.y, dt)
        return arrived and i >= #p and not p.short and distBetween(entity.x, entity.y, tx, ty) < 6
    end

    -- 경로를 못 찾았거나 이번 프레임 계산 예산 소진: 한 걸음 이동 + 끼임 시 옆으로 비켜서기
    if forced and entity.unstickSide then
        local len = math.sqrt(dx * dx + dy * dy)
        local px, py = -dy / len * entity.unstickSide, dx / len * entity.unstickSide
        local s = (entity.speed or 60) * dt
        local nx, ny = entity.x + px * s, entity.y + py * s
        if ny > 110 and ny < World.mapH - 80 and not isBlockedByObstacle(nx, ny, 12) then
            entity.x, entity.y = nx, ny
            return false
        end
    end
    return stepTowards(entity, tx, ty, dt)
end





















function love.load()
    LobbyUI.account = Account   -- v0.41.0 얼굴 등급색
    love.window.setTitle("Deckhold: Eldoria Defense")
    love.graphics.setDefaultFilter("nearest", "nearest")
    loadKoreanFont()
    Skin.load()
    -- 새 UI 그림 (스킬 아이콘 · 보물 상자): art/ui/
    local function uiImg(p)
        if not love.filesystem.getInfo(p) then return nil end
        local ok, im = pcall(love.graphics.newImage, p)
        return ok and im or nil
    end
    Assets.ui = {
        chestClosed = uiImg("art/ui/chest_closed.png"), chestOpen = uiImg("art/ui/chest_open.png"),
        skill = { aoe = uiImg("art/ui/skill_aoe.png"), king = uiImg("art/ui/skill_king.png"), fire = uiImg("art/ui/skill_fire.png"),
                  ice = uiImg("art/ui/skill_water.png"), wind = uiImg("art/ui/skill_wind.png"), none = uiImg("art/ui/skill_none.png") }
    }
    HeroInv.skillIcons = Assets.ui.skill

    -- 이미지 로드: 실제 파일명(대소문자)과 정확히 일치해야 .love 패키지/안드로이드/맥에서도 로드됩니다.
    local function loadImg(...)
        for _, name in ipairs({ ... }) do
            if love.filesystem.getInfo(name) then
                local ok, img = pcall(love.graphics.newImage, name)
                if ok then return img end
            end
        end
        return nil
    end
    Assets.spriteSheet = loadImg("hero.png")
    Assets.baseBlue = loadImg("base_Blue.png", "base_blue.png")
    Assets.baseRed = loadImg("base_Red.png", "base_red.png")
    Assets.mine = loadImg("mine.png")
    Assets.treeImg = loadImg("Tree.png", "tree.png")
    if Assets.treeImg then
        local tw, th = Assets.treeImg:getDimensions()
        if tw >= 500 and th >= 400 then Assets.treeQuad = love.graphics.newQuad(0, 0, tw / 4, th / 3, tw, th) end
    end
    Assets.rockImg = loadImg("rock.png")
    Assets.bushImg = loadImg("bush.png")
    Assets.towerBlueImg = loadImg("Tower_Blue.png", "tower_blue.png")
    Assets.towerRedImg = loadImg("Tower_Red.png", "tower_red.png")
    Assets.barracksBlueImg = loadImg("barracks_blue.png")
    Assets.barracksRedImg = loadImg("barracks_red.png")
    -- 일꾼: 전용 시트가 없으면 Pawn.png(6열 시트, 2번째 줄 = 이동)를 공용으로 쓰고 적군은 붉게 틴트
    Assets.workerBlueImg = loadImg("worker_blue.png", "Pawn.png")
    Assets.workerRedImg = loadImg("worker_red.png") or Assets.workerBlueImg
    Assets.workerRedTint = not love.filesystem.getInfo("worker_red.png")
    if Assets.workerBlueImg then
        local iw, ih = Assets.workerBlueImg:getDimensions()
        local fw = iw / 6
        local rowY = (ih >= fw * 2) and fw or 0
        for i = 0, 5 do table.insert(Assets.workerQuads, love.graphics.newQuad(i * fw, rowY, fw, fw, iw, ih)) end
    end

    -- 영웅별 아트셋 (art/hero_<id>/): 전투 시트(대기·이동·시전·사망 4줄), 초상화, 전신, 스킬 이펙트, 스킬 아이콘
    Assets.heroArt = {}
    for _, hid in ipairs(HeroRoster.ORDER) do
        local dir = "art/hero_" .. hid .. "/"
        local art = {
            sheet = loadImg(dir .. "hero_" .. hid .. "_sheet.png"),
            portrait = loadImg(dir .. "hero_" .. hid .. "_portrait.png"),
            full = loadImg(dir .. "hero_" .. hid .. "_full.png"),
            fx = loadImg(dir .. "fx_skill_" .. hid .. ".png"),
            icon = loadImg(dir .. "icon_skill_" .. hid .. ".png")
        }
        if art.sheet then
            local sw, sh = art.sheet:getDimensions()
            local fw = sw / 6
            art.rows = {}
            for row = 0, math.floor(sh / fw) - 1 do
                local q = {}
                for c = 0, 5 do table.insert(q, love.graphics.newQuad(c * fw, row * fw, fw, fw, sw, sh)) end
                art.rows[row + 1] = q   -- 1 대기 · 2 이동 · 3 시전 · 4 사망
            end
        end
        if art.fx then
            local fxw, fxh = art.fx:getDimensions()
            art.fxFrames = {}
            for c = 0, math.floor(fxw / fxh) - 1 do table.insert(art.fxFrames, love.graphics.newQuad(c * fxh, 0, fxh, fxh, fxw, fxh)) end
        end
        if art.full then art.full:setFilter("linear", "linear") end
        if art.portrait then art.portrait:setFilter("linear", "nearest") end
        Assets.heroArt[hid] = art
    end

    if Assets.spriteSheet then
        local imgW, imgH = Assets.spriteSheet:getDimensions()
        local cols = 6
        local frameW = imgW / cols
        local frameH = frameW
        local runRowY = (imgH >= frameH * 2) and frameH or 0
        for i = 0, cols - 1 do
            table.insert(Assets.frames, love.graphics.newQuad(i * frameW, runRowY, frameW, frameH, imgW, imgH))
        end
    end

    math.randomseed(42)
    for x = 40, World.mapW - 40, 85 do
        if x > 220 and x < World.mapW - 220 then
            table.insert(World.trees, { x = x + math.random(-15, 15), y = 95 + math.random(-10, 15) })
        end
        table.insert(World.trees, { x = x + math.random(-15, 15), y = 665 + math.random(-15, 15) })
    end
    for i = 1, 12 do
        local rx = math.random(400, World.mapW - 400)
        local ry = (i % 2 == 0) and math.random(150, 250) or math.random(520, 610)
        table.insert(World.rocks, { x = rx, y = ry })
    end
    for i = 1, 16 do
        local bx = math.random(390, World.mapW - 390)
        local by = (i % 2 == 0) and math.random(140, 290) or math.random(490, 620)
        table.insert(World.bushes, { x = bx, y = by })
    end
    for i = 1, 35 do
        table.insert(World.grassPatches, {
            x = math.random(40, World.mapW - 40),
            y = math.random(80, World.mapH - 40),
            w = math.random(40, 100),
            h = math.random(20, 45)
        })
    end

    math.randomseed(os.time())
    SaveSystem.load(Account)
    -- v0.21.2 튜토리얼은 처음 한 번만 자동: 이미 한 번 보여 준 계정은 다시 켤 때 자동으로 이어지지 않음 (도움말 ? 버튼으로 다시 보기)
    -- v0.21.3 처음 설치(또는 이번 업데이트 첫 실행)는 무조건 튜토리얼부터
    if (Account.tutVer or 0) < 2 then
        Account.tutVer = 2
        Account.tutDone = false
        Account.tutStep = 1
        Account.tutSeen = false
    elseif Account.tutSeen and not Account.tutDone then
        -- v0.21.4 첫 판을 끝내기 전에 껐으면 처음부터 다시, 첫 판 뒤에 껐으면 끝난 것으로
        if Account.tutMatchDone then Account.tutDone = true else Account.tutStep = 1 end
    end
    Account.maxStage = math.max(Account.maxStage or 1, Account.stage or 1)
    if Account.nextItemUid then HeroInv.nextItemUid = math.max(HeroInv.nextItemUid, Account.nextItemUid) end
    for _, it in ipairs(Account.inventory or {}) do   -- v0.21.4 저장된 부적 번호보다 항상 크게 (번호 겹침 방지)
        if it.uid and it.uid > HeroInv.nextItemUid then HeroInv.nextItemUid = it.uid end
    end
    HeroInv.init(Account)
    MetaSys.init(Account)
    MetaSys.checkDailyReset(Account)
    LobbyUI.load()
    LobbyUI.init(Account)
    ArmyUI.load()
    ArmyUI.init(Account)
    SFX.init()
    SFX.setEnabled(Account.soundEnabled)
    TeamArt.shared()
    resetGame("title")
end

function love.quit()
    Account.nextItemUid = HeroInv.nextItemUid
    SaveSystem.save(Account)
    return false
end

-- 모바일: 앱이 백그라운드로 갈 때 저장
function love.focus(focused)
    if not focused then
        Account.nextItemUid = HeroInv.nextItemUid
        SaveSystem.save(Account)
    end
end

function love.textinput(t)
end

function love.keypressed(key)
    -- v0.21.4 안드로이드 뒤로 가기 버튼: 열린 창 닫기 → 전투 중엔 일시정지 → 로비 첫 화면에서 두 번 누르면 종료
    if key == "back" then
        if World.gamePhase == "title" then
            if MetaSys.reveal then MetaSys.revealClick(Account)
            elseif LobbyUI.isOpen() then LobbyUI.popup = nil
            elseif UI.matching then if not UI.matching.found then UI.matching = nil end
            elseif MetaSys.isOpen() then MetaSys.close()
            elseif HeroInv.isOpen() then HeroInv.closeScreen()
            elseif ArmyUI.isOpen() then ArmyUI.open = false
            else
                local nowB = love.timer.getTime()
                if UI.backQuitT and nowB - UI.backQuitT < 2.5 then
                    SaveSystem.save(Account)
                    love.event.quit()
                else
                    UI.backQuitT = nowB
                    LobbyUI.toast("한 번 더 누르면 게임을 끝내요")
                end
            end
        elseif World.gamePhase == "gameover" or World.gamePhase == "dying" then
            -- 결과 화면에서는 화면의 버튼으로만 진행
        elseif UI.surrenderConfirmOpen then UI.surrenderConfirmOpen = false
        elseif UI.choiceModalOpen or UI.elementModalOpen or UI.elementSkillModalOpen then
            UI.choiceModalOpen = false; UI.elementModalOpen = false; UI.elementSkillModalOpen = false
            UI.currentChoices = {}
        else
            World.paused = not World.paused
        end
        return
    end

    if World.gamePhase == "title" then
        if MetaSys.reveal then   -- v0.21.4 여는 연출 중 키 입력은 연출만 넘김
            if key == "escape" or key == "return" or key == "space" then MetaSys.revealClick(Account) end
            return
        end
        if MetaSys.isOpen() then
            MetaSys.keypressed(key)
            return
        end
        if HeroInv.isOpen() then
            HeroInv.keypressed(key)
            return
        end
        if UI.settingsModalOpen then
            if key == "escape" then UI.settingsModalOpen = false end
            return
        end
        if UI.matching then
            if key == "escape" then UI.matching = nil end
            return
        end
        if UI.armyMenuOpen then
            if key == "escape" then UI.armyMenuOpen = false end
            return
        end
        if key == "return" or key == "space" then
            startMatching()
        end
        return
    end

    if UI.surrenderConfirmOpen then
        if key == "escape" then
            UI.surrenderConfirmOpen = false
        end
        return
    end

    if UI.choiceModalOpen or UI.elementModalOpen or UI.elementSkillModalOpen then
        if key == "escape" then
            UI.choiceModalOpen = false
            UI.elementModalOpen = false
            UI.elementSkillModalOpen = false
            UI.currentChoices = {}
        end
        return
    end

    if World.gamePhase == "gameover" and (key == "return" or key == "space" or key == "escape") then
        resetGame("title")
        return
    end

    if key == "r" and World.gamePhase == "gameover" then
        resetGame("title")
    elseif key == "t" and (World.gamePhase == "prep" or World.gamePhase == "battle") then
        UI.autoBattle = not UI.autoBattle
        hero.targetingMode = false
        UI.drawBanner.text = UI.autoBattle and "아군 자동 전투 ON — 건설·강화·영웅 이동/스킬 자동 진행" or "아군 자동 전투 OFF — 수동 조작 모드"
        UI.drawBanner.color = UI.autoBattle and { 0.57, 0.90, 0.57 } or { 0.86, 0.87, 0.92 }
        UI.drawBanner.timer = 2.2
    elseif key == "escape" then   -- v0.23.3 영웅 스킬은 전장의 영웅이 스스로 사용 (q 수동 시전 제거)
        hero.targetingMode = false
        hero.moveTarget = nil
    end
end

-- 건설 카드 모달 하단 버튼 위치 (닫기 / 다시 뽑기)
-- v0.25 세로 전투: 카드 3장을 위아래로 쌓음 (카드 영역: CARD_TOP 부터, 버튼은 마지막 카드 아래)
local CARD_W, CARD_H, CARD_GAP, CARD_TOP = 620, 200, 34, 404
local function getChoiceModalButtons(withReroll)
    local y, h = CARD_TOP + CARD_H * 3 + CARD_GAP * 2 + 34, 60
    if withReroll then
        return { x = BattleW / 2 - 290, y = y, w = 270, h = h }, { x = BattleW / 2 + 20, y = y, w = 270, h = h }
    end
    return { x = BattleW / 2 - 135, y = y, w = 270, h = h }, nil
end


local function getCardRect(index)
    -- v0.25 세로 화면: 카드 3장을 위아래로 (넓은 카드 · 설명 글씨 여유)
    return (BattleW - CARD_W) / 2, CARD_TOP + (index - 1) * (CARD_H + CARD_GAP), CARD_W, CARD_H
end

-- v0.23.2 네크로맨서 소환 마법진 (바닥 마법진 + 보라 빛기둥 + 떠오르는 영혼 입자)
local function addSummonFx(x, y, r, dur)
    World.summonFx = World.summonFx or {}
    if #World.summonFx < 12 then table.insert(World.summonFx, { x = x, y = y, r = r, t = 0, dur = dur or 1.4 }) end
    -- v0.24.0 소환 마법진 소리 (간격 제한으로 여러 개가 동시에 떠도 한 번)
    SFX.play("summon")
end

local function riseSkeleton(sk)
    sk.artKind = "skeleton"
    sk.riseT, sk.riseDur = 0.75, 0.75   -- 땅에서 솟아오르는 연출
    -- v0.24.0
    SFX.play("summon")
end

local function triggerAreaMagicAt(caster, team, targetX, targetY)
    caster.skillTimer = caster.skillCd
    caster.castTimer = 0.6
    caster.facing = (targetX >= caster.x) and 1 or -1
    if team == "blue" then
        vibrate("skill")
        MetaSys.recordEvent(Account, "heroSkills", 1)
    end
    local heroId = (team == "blue") and (Account.selectedHeroId or "human") or (World.redHeroId or "human")
    local hDef = HeroRoster.getHero(heroId)
    local sType = hDef.skillType or "smite"

    local effPower = caster.aoePower
    local effRadius = caster.aoeRadius
    if sType == "warcry" then
        effPower = math.floor(caster.aoePower * 0.96)
    elseif sType == "starfall" then
        effPower = math.floor(caster.aoePower * 0.85)
        effRadius = caster.aoeRadius + 25
    elseif sType == "barrage" then
        effPower = math.floor(caster.aoePower * 1.22)
        effRadius = math.max(85, caster.aoeRadius - 10)
    elseif sType == "raise" then
        effPower = math.floor(caster.aoePower * 0.68)
    elseif sType == "bless" then        -- v0.22 성녀: 피해 약하게 + 회복
        effPower = math.floor(caster.aoePower * 0.5)
        effRadius = caster.aoeRadius + 20
    elseif sType == "quake" then        -- v0.22 오크: 강한 피해 + 기절
        effPower = math.floor(caster.aoePower * 1.15)
        effRadius = math.max(90, caster.aoeRadius - 15)
    elseif sType == "volley" then       -- v0.22 엘프: 큰 피해, 공중 1.5배
        effPower = math.floor(caster.aoePower * 1.1)
    end

    for _, u in ipairs(World.units) do
        if u.team ~= team and u.hp > 0 then
            local dx, dy = u.x - targetX, u.y - targetY
            if math.sqrt(dx * dx + dy * dy) <= effRadius then
                local dealtA = math.max(5, effPower - u.def)
                if sType == "volley" and u.isAir then dealtA = math.floor(dealtA * 1.5) end
                u.hp = u.hp - dealtA
                onHit({ x = targetX, y = targetY, range = 30 }, u, dealtA, "unit")
                if sType == "starfall" then
                    applySlow(u, 3.5, 0.55)
                elseif sType == "quake" then
                    applySlow(u, 1.0, 0.05)   -- 기절 (거의 멈춤)
                end
                local HERO_ELEM = { smite = "shock", starfall = "ice", barrage = "fire", warcry = "wind", quake = "fire", volley = "wind" }
                if HERO_ELEM[sType] then setElemFx(u, HERO_ELEM[sType]) end
            end
        elseif u.team == team and u.hp > 0 and sType == "bless" then
            local dx, dy = u.x - targetX, u.y - targetY
            if math.sqrt(dx * dx + dy * dy) <= effRadius + 40 and u.hp < u.maxHp then
                u.hp = math.min(u.maxHp, u.hp + math.floor(60 + caster.aoePower * 0.9 + u.maxHp * 0.15))
                spawnSpriteFx("heal", u.x, u.y - 6, 0.35, 0.6)
            end
        elseif u.team == team and u.hp > 0 and sType == "warcry" then
            local dx, dy = u.x - targetX, u.y - targetY
            if math.sqrt(dx * dx + dy * dy) <= effRadius + 40 then
                u.frenzyTimer = math.max(u.frenzyTimer or 0, 6.0)
            end
        end
    end
    hitWorkersIn(team, targetX, targetY, effRadius, effPower)   -- v0.23.3 공통 일꾼 피해 (금광 안 일꾼 제외)

    -- 종족 영웅 고유 부가 효과
    if sType == "barrage" or sType == "bless" then
        local mySlots = (team == "blue") and World.blueSlots or World.redSlots
        for _, sl in ipairs(mySlots) do
            if sl.building and sl.hp > 0 and sl.hp < sl.maxHp then
                sl.hp = math.min(sl.maxHp, sl.hp + 60)
            end
        end
        if team == "blue" then World.blueBaseHp = math.min(baseMax("blue"), World.blueBaseHp + 60)
        else World.redBaseHp = math.min(baseMax("red"), World.redBaseHp + 60) end
    elseif sType == "raise" then
        -- 소환 해골은 팀당 최대 4기 · 25초 후 소멸 (정원 밖 무한 누적 방지)
        local alive = 0
        for _, u in ipairs(World.units) do
            if u.team == team and u.isSummon and u.hp > 0 then alive = alive + 1 end
        end
        addSummonFx(targetX, targetY, 78, 1.7)
        addSummonFx(caster.x, caster.y + 14, 30, 1.0)
        for i = 1, math.min(2, 4 - alive) do
            spawnUnit(team, "Knight", targetX + math.random(-28, 28), targetY + math.random(-24, 24), nil, true)
            local sk = World.units[#World.units]
            sk.lifeTimer = 25
            riseSkeleton(sk)
            sk.hp = math.floor(sk.hp * 0.6); sk.maxHp = sk.hp; sk.atk = math.floor(sk.atk * 0.7)   -- v0.22 해골은 기사보다 약하게
        end
    end
    -- v0.24.0 영웅 스킬 시전음은 heroShout 의 "hero_cast" 로 옮김
    spawnSpriteFx("explosion", targetX, targetY - 10, effRadius / 70, 0.7)
    spawnSpriteFx("explosion_small", targetX - effRadius * 0.4, targetY, effRadius / 140, 0.5, 0.08)
    spawnSpriteFx("explosion_small", targetX + effRadius * 0.4, targetY - 6, effRadius / 140, 0.5, 0.14)
    World.shake = math.max(World.shake or 0, 9)
    World.hitstop = 0.06
    SFX.play("boom", 0.15)

    local fxCol = (team == "blue") and hDef.color or { 0.69, 0.38, 0.88 }
    local art = Assets.heroArt and Assets.heroArt[heroId]
    if art and art.fx and art.fxFrames and #art.fxFrames > 0 then
        -- 스프라이트 스킬 이펙트 (정사각 프레임 · 착탄점 = 가로 50%, 세로 65% · 마법진 반경 ≈ 프레임의 31%)
        table.insert(World.areaEffects, {
            x = targetX, y = targetY, radius = effRadius, color = fxCol,
            timer = 0.85, maxTimer = 0.85,
            sprite = art.fx, frames = art.fxFrames, enemyTint = (team == "red"),
            blend = (sType == "quake") and "alpha" or "add"   -- v0.24.5 대지 강타(바위·먼지)는 보통 섞기, 빛 효과는 더하기
        })
    else
        table.insert(World.areaEffects, {
            x = targetX, y = targetY, radius = effRadius,
            color = fxCol,
            timer = 0.45, maxTimer = 0.45
        })
    end
    spawnPopup(targetX, targetY - 25, hDef.skillName .. " -" .. effPower, fxCol)
end

-- ───────── v0.13 스킬 덱 (전투) ─────────
-- 적이 가장 많이 모인 곳 (반경 안 적 수가 최대인 적 유닛)
local function enemyCluster(team, radius)
    local best, bestN = nil, 0
    local r2 = radius * radius
    for _, u in ipairs(World.units) do
        if u.team ~= team and u.hp > 0 then
            local n = 0
            for _, v in ipairs(World.units) do
                if v.team == u.team and v.hp > 0 then
                    local dx, dy = v.x - u.x, v.y - u.y
                    if dx * dx + dy * dy <= r2 then n = n + 1 end
                end
            end
            if n > bestN then best, bestN = u, n end
        end
    end
    return best, bestN
end

local function hitEnemiesIn(team, x, y, radius, dmg, slowDur, slowFactor, elem)
    local n = 0
    local r2 = radius * radius
    for _, u in ipairs(World.units) do
        if u.team ~= team and u.hp > 0 then
            local dx, dy = u.x - x, u.y - y
            if dx * dx + dy * dy <= r2 then
                if dmg > 0 then
                    local d = math.max(5, dmg - (u.def or 0))
                    u.hp = u.hp - d
                    onHit({ x = x, y = y, range = 30 }, u, d, "unit")
                end
                if slowDur then applySlow(u, slowDur, slowFactor) end
                if elem then setElemFx(u, elem) end
                n = n + 1
            end
        end
    end
    hitWorkersIn(team, x, y, radius, dmg)   -- v0.23.3 덱 스킬도 밖에 나온 일꾼은 맞음 (금광 안 일꾼 제외)
    return n
end

-- v0.15: 위치를 직접 고르는 스킬 (반경) — 메테오 · 빙결 · 덫
local AIM_SKILLS = { meteor = 120, freeze = 140, trap = 110 }
-- v0.42.0 우리 편 유닛들의 가운데 (치유 · 함성 이펙트 자리)
local function skillCentroid(team)
    local sx, sy, n = 0, 0, 0
    for _, u in ipairs(World.units) do
        if u.team == team and u.hp > 0 then sx = sx + u.x; sy = sy + u.y; n = n + 1 end
    end
    if n == 0 then
        local b = World.blueBasePos
        if team == "red" then b = World.redBasePos end
        return b.x, b.y
    end
    return sx / n, sy / n
end
-- v0.43.0 1회용 마법 카드 10종 (BattleDeck.SKILLS) · 낸 순간 바로 효과
local function castDeckSkill(team, id, aimX, aimY)
    local sd = BattleDeck.SKILLS[id]
    if not sd then return false end
    local cx, cy = skillCentroid(team)
    if id == "mana" then
        local t = ClashMode.state(team)
        if t then t.manaBoostT = 20 end
        PxFx.spawn("warcry", cx, cy, 1.6)
    elseif id == "drum" then
        setBuff(team, "drum", 60)
        PxFx.spawn("warcry", cx, cy, 2.0)
        World.shake = math.max(World.shake or 0, 5)
    elseif id == "iron" then
        setBuff(team, "iron", 60)
        PxFx.spawn("freeze", cx, cy + 20, 1.2)
    elseif id == "haste" then
        setBuff(team, "haste", 30)
        PxFx.spawn("heal", cx, cy + 20, 1.6)
    elseif id == "heal" then
        for _, u in ipairs(World.units) do
            if u.team == team and u.hp > 0 and u.hp < u.maxHp then
                local h = math.floor(u.maxHp * 0.5)
                u.hp = math.min(u.maxHp, u.hp + h)
                spawnPopup(u.x, u.y - 40, "+" .. h, { 0.4, 1, 0.5 })
            end
        end
        PxFx.spawn("heal", cx, cy + 20, 2.2)
    elseif id == "repair" then
        local maxHp = baseMax(team)
        if team == "blue" then
            World.blueBaseHp = math.min(maxHp, World.blueBaseHp + maxHp * 0.25)
            PxFx.spawn("heal", World.blueBasePos.x, World.blueBasePos.y + 30, 2.2)
        else
            World.redBaseHp = math.min(maxHp, World.redBaseHp + maxHp * 0.25)
            PxFx.spawn("heal", World.redBasePos.x, World.redBasePos.y + 30, 2.2)
        end
    else
        local tx, ty = aimX, aimY
        if not tx then
            local target = enemyCluster(team, 120)
            if not target then
                local eb = World.redBasePos
                if team == "red" then eb = World.blueBasePos end
                tx, ty = eb.x, eb.y
            else
                tx, ty = target.x, target.y
            end
        end
        if id == "meteor" then
            hitEnemiesIn(team, tx, ty, 140, 260, nil, nil, "fire")
            PxFx.spawn("meteor", tx, ty + 10, 2.3, nil, 0.55)
            World.shake = math.max(World.shake or 0, 16)
            World.hitstop = 0.1
            World.flashT = 0.2
            SFX.play("boom", 0.1)
        elseif id == "freeze" then
            hitEnemiesIn(team, tx, ty, 160, 60, 4.0, 0.3, "ice")
            table.insert(World.areaEffects, { x = tx, y = ty, radius = 160, color = { 0.59, 0.87, 0.95 }, timer = 1.2, maxTimer = 1.2 })
            PxFx.spawn("freeze", tx, ty + 30, 1.5)
            PxFx.spawn("freeze", tx, ty - 30, 1.2, 0.12)
            World.shake = math.max(World.shake or 0, 6)
        elseif id == "curse" then
            World.curses = World.curses or {}
            table.insert(World.curses, { team = team, x = tx, y = ty, r = 170, t = 25, tick = 0 })
            PxFx.spawn("trap", tx, ty + 20, 1.6)
            World.shake = math.max(World.shake or 0, 5)
        elseif id == "lightning" then
            local px, py = tx, ty - 320
            local stamp = math.random(1, 999999)
            for k = 1, 6 do
                local best, bd = nil, 999999
                for _, u in ipairs(World.units) do
                    if u.team ~= team and u.hp > 0 and u.chainStamp ~= stamp then
                        local dx, dy = u.x - px, u.y - py
                        local d2 = dx * dx + dy * dy
                        if d2 < bd then best, bd = u, d2 end
                    end
                end
                if not best then break end
                best.chainStamp = stamp
                local d = math.max(10, 120 - (best.def or 0))
                best.hp = best.hp - d
                onHit({ x = px, y = py, range = 200 }, best, d, "unit")
                setElemFx(best, "shock")
                table.insert(World.attackLines, { x1 = px, y1 = py, x2 = best.x, y2 = best.y - 20, color = { 1.00, 0.94, 0.61 }, timer = 0.32 })
                if k == 1 then PxFx.spawn("lightning", best.x, best.y + 6, 1.6, nil, 0.7)
                else PxFx.spawn("zap_hit", best.x, best.y - 20, 0.9, (k - 1) * 0.06) end
                px, py = best.x, best.y - 20
            end
            World.shake = math.max(World.shake or 0, 10)
            World.hitstop = 0.07
            World.flashT = 0.14
        end
    end
    if team == "blue" then
        SFX.play("skill")
        vibrate("skill")
        UI.drawBanner.text = "[" .. sd.name .. "] 발동!"
        UI.drawBanner.color = { 1.00, 0.84, 0.37 }
        UI.drawBanner.timer = 1.6
    end
    return true
end

local function isInsideRect(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

local function getSurrenderChoiceRects()
    local boxW, boxH = 420, 250
    local bx = (World.winW - boxW) / 2
    local by = (World.winH - boxH) / 2
    local btnW, btnH, gap = 165, 50, 24
    local totalBtnW = btnW * 2 + gap
    local startBtnX = bx + (boxW - totalBtnW) / 2
    local btnY = by + boxH - 76
    return
        bx, by, boxW, boxH,
        startBtnX, btnY, btnW, btnH,
        startBtnX + btnW + gap, btnY, btnW, btnH
end






-- v0.13 하단 내비게이션 이동 (상점 · 군대 · 전투 · 퀘스트 · 랭킹)
local function openLobbyNav(nav)
    if nav == "army" then
        ArmyUI.openScreen("units", Account)
    elseif nav == "shop" or nav == "quest" or nav == "ranking" then
        MetaSys.open(nav, Account)
    end   -- v0.37.0 영웅 화면 삭제
end

local function handleTitleClick(x, y, button)
    if button ~= 1 then return end
    if StudioSplash.active() then StudioSplash.trySkip(); return end   -- v0.26.0 회사 로고 먼저
    if LobbyUI.splashActive() then LobbyUI.trySkipSplash(); return end
    if UI.chestAnim then return end

    if UI.settingsModalOpen then
        -- 캐릭터(왕) 색상: ◀ 이전 / ▶ 또는 줄 클릭 = 다음
        if isInsideRect(x, y, SETTINGS.prev.x, SETTINGS.prev.y, SETTINGS.prev.w, SETTINGS.prev.h) then
            Account.playerColor = TeamArt.nextColor(Account.playerColor or "Blue", -1)
            refreshTeamColors()
            return
        end
        local R = SETTINGS.charRow
        if isInsideRect(x, y, R.x, R.y, R.w, R.h) then
            Account.playerColor = TeamArt.nextColor(Account.playerColor or "Blue", 1)
            refreshTeamColors()
            return
        end
        if isInsideRect(x, y, 140, 474, 440, 56) then
            Account.loggedIn = not Account.loggedIn
            Account.provider = Account.loggedIn and "구글/애플 연동 계정" or "로그아웃 상태 (재로그인 필요)"
            return
        end
        if isInsideRect(x, y, 140, 544, 440, 56) then
            Account.graphicsQuality = (Account.graphicsQuality == "사각화(블록)") and "고대비 사각화" or "사각화(블록)"
            return
        end
        if isInsideRect(x, y, 140, 614, 440, 56) then
            Account.soundEnabled = not Account.soundEnabled
            SFX.setEnabled(Account.soundEnabled)
            return
        end
        if isInsideRect(x, y, 220, 700, 280, 52) then
            UI.settingsModalOpen = false
            return
        end
        return
    end

    -- v0.13 프로필 팝업이 열려 있으면 팝업이 먼저 받음
    if LobbyUI.isOpen() then
        LobbyUI.profileClick(Account, x, y)
        return
    end

    -- v0.35 새 로비 UI 버튼
    local act = LobbyHud.hit(x, y)
    if act then
        SFX.play("click")
        if act == "profile" then ProfileView.open(love.timer.getTime())
        elseif act == "gold" or act == "gem" then MetaSys.open("shop", Account)
        elseif act == "menu" then LobbyUI.openProfile("settings")
        elseif act == "help" then Tut.restart()
        elseif act == "deck" then DeckView.open(love.timer.getTime())   -- v0.36.1 내 전투 덱 창
        elseif act == "battle" then startMatching()
        elseif act == "chest" then
            if (Account.pendingChests or 0) > 0 then
                UI.chestAnim = { start = love.timer.getTime() }
            else
                LobbyUI.toast((LobbyUI.CHEST_WINS - (Account.chestWins or 0)) .. "번 더 이기면 보물 상자를 받아요")
            end
        elseif act == "friends" then LobbyUI.toast("친구 기능은 곧 열려요")
        elseif act == "pass" then LobbyUI.toast("별빛 패스는 곧 열려요")
        end
        if act ~= "level" then return end
    end

    -- 하단 아이콘 내비게이션
    local nav = LobbyUI.navClick(x, y)
    if nav then Haptics.play("nav"); openLobbyNav(nav); return end   -- v0.38.3 아래 아이콘 진동

    -- v0.34 덱 마을: 성을 누르면 성 모양 바꾸기, 주민을 누르면 깡충
    local hit, msg = VillageScene.mousepressed(x, y - VILLAGE_DY, Account, love.timer.getTime())
    if hit then
        SFX.play("click")
        if msg then LobbyUI.toast(msg); SaveSystem.markDirty() end
    end
end

local function toggleAutoBattle()
    UI.autoBattle = not UI.autoBattle
    hero.targetingMode = false
    hero.moveTarget = nil
    UI.drawBanner.text = UI.autoBattle and "아군 자동 전투 ON — 건설·강화·영웅 이동/스킬 자동 진행" or "아군 자동 전투 OFF — 수동 조작 모드"
    UI.drawBanner.color = UI.autoBattle and { 0.57, 0.90, 0.57 } or { 0.86, 0.87, 0.92 }
    UI.drawBanner.timer = 2.2
end

local function showBanner(text, color, sec)
    UI.drawBanner.text = text
    UI.drawBanner.color = color or { 1, 1, 1 }
    UI.drawBanner.timer = sec or 2.2
end

function love.mousepressed(x, y, button)
    if button ~= 1 and button ~= 2 then return end
    -- v0.20.2 튜토리얼
    if World.gamePhase == "title" then
        if Tut.mousepressed(x / (love.graphics.getWidth() / PortraitW), y / (love.graphics.getHeight() / PortraitH), PortraitW) then return end
    else
        local tvx, tvy = Screen.toVirtual(x, y)
        if Tut.mousepressed(tvx, tvy, BattleW) then return end
    end

    if World.gamePhase == "title" then
        local sx = love.graphics.getWidth() / PortraitW
        local sy = love.graphics.getHeight() / PortraitH
        if UI.matching then
            -- 매칭 중에는 취소 버튼만
            local vx, vy = x / sx, y / sy
            local mcb = UI.matchCancelBtn
            if not UI.matching.found and isInsideRect(vx, vy, mcb.x, mcb.y + 50, mcb.w, mcb.h) then UI.matching = nil; SFX.play("click") end
            return
        end
        -- v0.35 프로필 창이 열려 있으면 창이 먼저 받음 (끌면 스크롤)
        if ProfileView.isOpen() then
            if button == 1 then ProfileView.mousepressed(x / sx, y / sy) end
            return
        end
        if DeckView.isOpen() then
            if button == 1 then DeckView.mousepressed(x / sx, y / sy) end
            return
        end
        -- v0.21.3 상자 · 소환 여는 연출 중에는 화면을 누르면 다음 단계 / 닫기
        if MetaSys.reveal then
            if button == 1 then MetaSys.revealClick(Account) end
            return
        end
        -- v0.17: 상점·퀘스트·랭킹·영웅 화면에서도 하단 메뉴로 바로 이동 (같은 메뉴를 다시 누르면 로비)
        if button == 1 and (MetaSys.isOpen() or HeroInv.isOpen()) and (y / sy) >= LobbyUI.NAV_HIT then
            local nav = LobbyUI.navClick(x / sx, y / sy)
            local cur = MetaSys.isOpen() and MetaSys.activeScreen or "hero"
            if nav then
                Haptics.play("nav")   -- v0.38.3 아래 아이콘 진동
                MetaSys.close()
                HeroInv.closeScreen()
                if nav ~= cur and nav ~= "battle" then openLobbyNav(nav) end
                SFX.play("click")
            end
            return
        end
        if MetaSys.isOpen() then
            MetaSys.mousepressed(x / sx, y / sy, button, Account, HeroInv)
        elseif ArmyUI.isOpen() then
            if button == 1 then
                local nav = ArmyUI.mousepressed(x / sx, y / sy, Account)
                if nav and nav ~= "battle" then openLobbyNav(nav) end
            end
        elseif HeroInv.isOpen() then
            HeroInv.mousepressed(x / sx, y / sy, button, Account)
        else
            handleTitleClick(x / sx, y / sy, button)
        end
        if button == 1 then SFX.play("click") end
        Account.nextItemUid = HeroInv.nextItemUid
        SaveSystem.markDirty()
        return
    end

    -- 가로 화면 좌표 → 가상 1280x720 좌표
    x, y = Screen.toVirtual(x, y)


    if World.gamePhase == "gameover" then
        if button == 1 and LobbyUI.resultClick(x, y) == "continue" then
            resetGame("title")
        end
        return
    end
    if World.gamePhase == "dying" then return end
    if World.paused then
        local r1, r2 = UI.pauseResumeBtn, UI.pauseQuitBtn
        if isInsideRect(x, y, r1.x, r1.y, r1.w, r1.h) then World.paused = false
        elseif isInsideRect(x, y, r2.x, r2.y, r2.w, r2.h) then World.paused = false; openSurrenderConfirm() end
        return
    end
    if button == 2 then
        hero.moveTarget = nil
        return
    end

    if UI.surrenderConfirmOpen then
        local _, _, _, _, yesX, yesY, yesW, yesH, noX, noY, noW, noH = getSurrenderChoiceRects()
        if isInsideRect(x, y, yesX, yesY, yesW, yesH) then
            -- v0.21.4 항복은 패배로 처리 (예전엔 기록 없이 로비로 돌아가 점수가 안 깎였음)
            UI.surrenderConfirmOpen = false
            UI.pauseOpen = false
            World.paused = false
            beginMatchEnd("RED")
            return
        elseif isInsideRect(x, y, noX, noY, noW, noH) then
            UI.surrenderConfirmOpen = false
            return
        end
        return
    end

    if not anyModalOpen() then
        if isInsideRect(x, y, UI.autoBattleBtn.x, UI.autoBattleBtn.y, UI.autoBattleBtn.w, UI.autoBattleBtn.h) then
            toggleAutoBattle()
            return
        end

        -- 일시정지 · 이모트
        local pb, eb = UI.pauseBtn, UI.emoteBtn
        local tyT = y + (World.topExtra or 0)   -- v0.46.0 위 HUD 버튼은 실제 화면 맨 위
        if isInsideRect(x, tyT, pb.x, pb.y, pb.w, pb.h) then
            World.paused = true
            UI.emoteOpen = false
            return
        end
        if isInsideRect(x, tyT, eb.x, eb.y, eb.w, eb.h) then
            UI.emoteOpen = not UI.emoteOpen
            return
        end
        if UI.emoteOpen then
            for i, txt in ipairs(EMOTES) do
                local ex, ey = eb.x + eb.w - 104, eb.y + eb.h + 8 + (i - 1) * 50   -- v0.21.5 버튼 아래 세로로 (위쪽 정보 막대를 가리지 않게)
                if isInsideRect(x, y + (World.topExtra or 0), ex, ey, 104, 46) then
                    World.myEmote = { text = txt, t = 2.5 }
                    UI.emoteOpen = false
                    if math.random() < 0.6 then
                        World.oppEmote = { text = EMOTE_REPLY[math.random(1, #EMOTE_REPLY)], t = 2.5 + 0.8 + math.random() * 1.5 }
                    end
                    SFX.play("click")
                    return
                end
            end
            UI.emoteOpen = false
        end

        -- v0.30 카드 대전: 덱 카드 고르기 · 전장에 놓기
        clashMousePressed(x, y)
        return
    end

    if UI.elementSkillModalOpen then
        local cards = getElementDetailCards(blueState, blueState.mageElement or "fire")
        for i, card in ipairs(cards) do
            local cx, cy, cw, ch = getCardRect(i)
            if isInsideRect(x, y, cx, cy, cw, ch) then
                local cost = getChoiceCost("upgrade_chosen_element_skill", "blue")
                if World.blueGold < cost then
                    showBanner("골드가 부족합니다! (필요 " .. cost .. "G)", { 1, 0.45, 0.45 })
                    return
                end
                UI.elementSkillModalOpen = false
                if applyElementDetailSkill("blue", card.id) then
                    World.blueGold = World.blueGold - cost
                    UI.pendingChoices = nil
                    SFX.play("click")
                end
                return
            end
        end
        local closeBtn = getChoiceModalButtons(false)
        if isInsideRect(x, y, closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h) then
            UI.elementSkillModalOpen = false
        end
        return
    end

    if UI.elementModalOpen then
        local elems = { "fire", "ice", "wind" }
        for i, el in ipairs(elems) do
            local cx, cy, cw, ch = getCardRect(i)
            if isInsideRect(x, y, cx, cy, cw, ch) then
                local cost = getChoiceCost("select_mage_element", "blue")
                if World.blueGold < cost then
                    showBanner("골드가 부족합니다! (필요 " .. cost .. "G)", { 1, 0.45, 0.45 })
                    return
                end
                UI.elementModalOpen = false
                if not blueState.mageElement and applyMageElement("blue", el) then
                    World.blueGold = World.blueGold - cost
                    UI.pendingChoices = nil
                    SFX.play("click")
                end
                return
            end
        end
        local closeBtn = getChoiceModalButtons(false)
        if isInsideRect(x, y, closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h) then
            UI.elementModalOpen = false
        end
        return
    end

    if UI.choiceModalOpen then
        for i, choice in ipairs(UI.currentChoices) do
            local cx, cy, cw, ch = getCardRect(i)
            if isInsideRect(x, y, cx, cy, cw, ch) then
                local cost = getChoiceCost(choice.id, "blue")
                if World.blueGold < cost then
                    showBanner("골드가 부족합니다! (" .. World.blueGold .. "/" .. cost .. "G) — 카드는 유지됩니다.", { 0.94, 0.41, 0.40 })
                    return
                end
                UI.choiceModalOpen = false
                if choice.id == "select_mage_element" or choice.id == "upgrade_chosen_element_skill" then
                    -- 세부 모달에서 실제 속성/기술을 확정할 때 골드 차감
                    applyChoice("blue", choice)
                elseif tryBuyChoice("blue", choice) then
                    UI.pendingChoices = nil
                    UI.currentChoices = {}
                else
                    -- 상황 변화(건물 파괴 등)로 무효가 된 카드 → 무료로 새 카드 지급
                    local generated = generateThreeChoices("blue", World.blueGold)
                    UI.pendingChoices = (#generated > 0) and generated or nil
                    UI.currentChoices = generated
                    UI.choiceModalOpen = #generated > 0
                    showBanner("상황이 바뀌어 적용할 수 없는 카드라 새 카드로 교체했습니다.", { 1, 0.7, 0.45 })
                end
                return
            end
        end
        local closeBtn, rerollBtn = getChoiceModalButtons(true)
        if isInsideRect(x, y, closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h) then
            -- 닫아도 같은 카드가 유지되어 무료 리롤 불가
            UI.choiceModalOpen = false
            return
        end
        if rerollBtn and isInsideRect(x, y, rerollBtn.x, rerollBtn.y, rerollBtn.w, rerollBtn.h) then
            if World.blueGold >= UI.REROLL_COST then
                World.blueGold = World.blueGold - UI.REROLL_COST
                local generated = generateThreeChoices("blue", World.blueGold)
                if #generated > 0 then
                    UI.currentChoices = generated
                    UI.pendingChoices = generated
                end
                SFX.play("click")
            else
                showBanner("다시 뽑기 골드가 부족합니다! (" .. UI.REROLL_COST .. "G)", { 1, 0.45, 0.45 })
            end
        end
        return
    end

    if World.aimSkill then
        if y < World.VIEW_TOP or y > BattleH - World.VIEW_BOTTOM then return end
        -- v0.25 세로 전투: 맵 왼쪽 · 오른쪽 빈 칸(스킬 버튼 줄)을 누르면 무시
        if x < (World.viewOX or 0) or x > (World.viewOX or 0) + (World.mapH or 720) * (World.viewScale or 1) then return end
        local wx, wy = World.toWorld(x, y)
        local worldX = math.max(30, math.min(World.mapW - 30, wx))
        local worldY = math.max(30, math.min(World.mapH - 30, wy))
        local sid = World.aimSkill
        World.aimSkill = nil
        castDeckSkill("blue", sid, worldX, worldY)
        return
    end
    -- v0.23.3 영웅 광역 마법 수동 조준 제거 (전장의 영웅이 스스로 시전)


    -- 전장 드래그(카메라 이동) 또는 짧은 탭(영웅 이동) 시작
    World.isDragging = true
    World.pressX, World.pressY = x, y
    World.dragDist = 0
end

function love.mousereleased(x, y, button)
    if button == 1 and UI.dialPress and (World.gamePhase == "prep" or World.gamePhase == "battle") then
        local vx, vy = Screen.toVirtual(x, y)
        clashMouseReleased(vx, vy)
    end
    if World.gamePhase == "title" and DeckView.isOpen() and button == 1 then
        local r = DeckView.mousereleased(x * PortraitW / love.graphics.getWidth(), y * PortraitH / love.graphics.getHeight())
        if r == "edit" then ArmyUI.openScreen("units", Account) end
        if r == "changed" then SaveSystem.save(Account) end   -- v0.40.0 덱 창에서 스킬 바꿈
        if r then SFX.play("click") end
        return
    end
    if World.gamePhase == "title" and ProfileView.isOpen() and button == 1 then
        local r = ProfileView.mousereleased(x * PortraitW / love.graphics.getWidth(), y * PortraitH / love.graphics.getHeight())
        if r == "pick" and ProfileView.pickedId then   -- v0.43.0 프로필 얼굴 고르기 (배지 삭제)
            Account.skinId = ProfileView.pickedId
            SaveSystem.save(Account)
            LobbyUI.toast("프로필 얼굴을 바꿨어요")
        end
        if r then SFX.play("click") end
        return
    end
    if World.gamePhase == "title" and ArmyUI.isOpen() and button == 1 then
        ArmyUI.mousereleased(x * PortraitW / love.graphics.getWidth(), y * PortraitH / love.graphics.getHeight(), Account)
        return
    end
    if button == 1 then
        if World.isDragging and (World.gamePhase == "prep" or World.gamePhase == "battle") and not anyModalOpen() then
            -- 거의 움직이지 않은 탭이면 영웅을 해당 위치로 이동 (모바일 터치 조작)
            if (World.dragDist or 0) < 14 and not World.HERO_FIXED then
                local vx, vy = Screen.toVirtual(x, y)
                if vy > 70 then
                    local tx = math.max(40, math.min(World.mapW - 40, vx + World.camX))
                    local ty = math.max(120, math.min(World.mapH - 95, vy))
                    hero.moveTarget = { x = tx, y = ty }
                    spawnPopup(tx, ty - 10, "▼", { 0.6, 0.95, 1.0 })
                end
            end
        end
        World.isDragging = false
    elseif button == 2 then
    end
end

function love.wheelmoved(dx, dy)
    if World.gamePhase == "title" and ArmyUI.isOpen() then ArmyUI.wheel(dy) end
    if World.gamePhase == "title" and ProfileView.isOpen() then ProfileView.wheel(dy) end
end

function love.mousemoved(x, y, dx, dy)
    if World.gamePhase == "title" and ProfileView.isOpen() then
        ProfileView.mousemoved(x * PortraitW / love.graphics.getWidth(), y * PortraitH / love.graphics.getHeight())
        return
    end
    x, y = Screen.toVirtual(x, y)
    dx, dy = dx / Screen.scale, dy / Screen.scale
    if UI.dialPress then clashMouseMoved(x, y) end
    if World.isDragging and not anyModalOpen() then
        World.dragDist = (World.dragDist or 0) + math.abs(dx) + math.abs(dy)
        -- (가로 전장은 맵 전체가 한 화면이라 카메라 이동 없음)
    end
end

-- [왕의 돌격]: 왕 주변 220px 아군 6초 광폭화 (재사용 18초)
-- ───────── v0.30 카드 대전 (성 1 + 방어 타워 2 · 마나 · 덱 순서 손패) ─────────
-- 규칙(마나 · 손패 순환 · AI 카드 고르기)은 clash_mode.lua, 여기서는 전장에 놓기 · 그리기 · 터치만
local CLASH_TOWER_HP = 1000
UI.clashSel = nil   -- 고른 손패 칸 (1~4)
local function clashCost(id) return ArmyUI.costOf(id) end
local function clashSpot2(team)
    local sp = (team == "blue") and World.blueDefenseSpot2 or World.redDefenseSpot2
    if hasValidSpot(sp) then return sp end
    local s1 = (team == "blue") and World.blueDefenseSpot or World.redDefenseSpot
    return { x = s1.x, y = World.mapH - s1.y }
end
-- 우리 진영(강 앞까지)인지 + 막힌 곳이 아닌지
local function clashCanPlace(team, x, y)
    if x < 30 or x > World.mapW - 30 or y < 40 or y > World.mapH - 40 then return false end
    local half = World.mapW / 2
    if team == "blue" and x > half - 50 then return false end
    if team == "red" and x < half + 50 then return false end
    return not isBlockedByObstacle(x, y, 14)
end
-- v0.41.0 카드 방어탑이 이미 서 있는지 (방어탑은 한 번에 1개)
local function clashHasTower(team)
    local slots = World.redSlots
    if team == "blue" then slots = World.blueSlots end
    for _, sl in ipairs(slots or {}) do
        if sl.cardBld == "tower" and sl.hp > 0 then return true end
    end
    return false
end
-- v0.40.0 카드 종류별 놓을 수 있는 곳: 스킬은 전장 어디든, 유닛 · 건물은 우리 진영
local function clashCanPlaceCard(team, id, x, y)
    if BattleDeck.isSkill(id) then
        return x >= 20 and x <= World.mapW - 20 and y >= 20 and y <= World.mapH - 20
    end
    return clashCanPlace(team, x, y)
end
-- v0.38 체력 표시의 레벨 칸: 내 건물 강화 레벨 (상대도 같은 레벨로 맞춤)
local function clashBldLv(id)
    local b = Account.buildings and Account.buildings[id]
    return (b and b.level) or 1
end
-- v0.42.0 성 자리를 가운데에서 비켜서 엇갈리게 (위 = 왼쪽 · 아래 = 오른쪽, 또는 반대) · 판마다 무작위
local CASTLE_SHIFT = 130
local function clashShiftCastles()
    if World.castleBaked then World.castleSide = 1; return end   -- v0.46.1 도트 맵: 성은 그림에 고정 (옮기지 않음)
    local mid = World.mapH / 2
    local side = 1
    if math.random() < 0.5 then side = -1 end
    local by = mid + side * CASTLE_SHIFT
    local ry = mid - side * CASTLE_SHIFT
    -- 장애물(연못 · 절벽)에 걸리면 조금씩 가운데로 당김
    for k = 0, 5 do
        local d = CASTLE_SHIFT - k * 25
        by = mid + side * d
        ry = mid - side * d
        if not isBlockedByObstacle(World.blueBasePos.x, by, 40) and not isBlockedByObstacle(World.redBasePos.x, ry, 40) then break end
    end
    World.blueBasePos = { x = World.blueBasePos.x, y = by }
    World.redBasePos = { x = World.redBasePos.x, y = ry }
    World.castleSide = side
end

clashSetup = function()
    clashShiftCastles()
    World.baseLv = { blue = BuildingUp.level(Account, "castle"), red = BuildingUp.level(Account, "castle") }
    World.gameTimer = ClashMode.MATCH_SEC
    World.blueGold, World.redGold = 0, 0
    for _, team in ipairs({ "blue", "red" }) do
        local st = getTeamState(team)
        -- v0.40.0 성 하나로 시작: 방어탑 · 병영은 건물 카드로 직접 지음
        local slots = {}
        if team == "blue" then World.blueSlots = slots else World.redSlots = slots end
        st.hasDefenseTower = false
    end
    -- 덱에 빈 칸이 있으면 기본 덱에서 안 겹치는 카드로 채워 8장으로 (계정 덱은 그대로 둠)
    local bdeck, used = {}, {}
    for i = 1, CardDeck.SIZE do
        local id = Account.cardDeck and Account.cardDeck[i]
        -- v0.31 카드 목록(새 그림) 유닛만 전투에 (예전 그림 유닛 · 건물 카드는 건너뜀)
        if type(id) == "string" and id ~= "" and UnitCatalog.get(id) then table.insert(bdeck, id); used[id] = true end
    end
    for _, id in ipairs(CardDeck.DEFAULT) do
        if #bdeck >= CardDeck.SIZE then break end
        if not used[id] then table.insert(bdeck, id); used[id] = true end
    end
    -- v0.46.1 도트 맵(성만 있는 맵): 방어탑(망루) 카드는 빼고 넣음 (감독님: 성만)
    local function noTower(id) return not (World.castleBaked and BattleDeck.isBuilding(id) and BattleDeck.keyOf(id) == "tower") end
    for _, id in ipairs(BattleDeck.extraCards(Account)) do if noTower(id) then table.insert(bdeck, id) end end   -- v0.40.0 스킬 2 + 건물 2
    ClashMode.start("blue", bdeck)
    -- v0.31 적 덱: 판마다 고블린 / 해골 군대를 번갈아 (그 종족 카드 전부)
    Account.raceTurn = ((Account.raceTurn or 0) % 2) + 1
    World.redFaction = (Account.raceTurn == 1) and "goblin" or "skeleton"
    if World.opponent and World.opponent.race then World.redFaction = World.opponent.race end   -- v0.41.0 VS 화면과 같은 종족
    if World.mapInfo and World.mapInfo.enemyRace then World.redFaction = World.mapInfo.enemyRace end   -- v0.32 맵마다 상대 종족
    local pool = UnitCatalog.ofRace(World.redFaction)
    for i = #pool, 2, -1 do local j = math.random(1, i); pool[i], pool[j] = pool[j], pool[i] end
    local rdeck = {}
    for i = 1, math.min(8, #pool) do rdeck[i] = pool[i] end
    for _, id in ipairs(BattleDeck.enemyExtras()) do if noTower(id) then table.insert(rdeck, id) end end   -- v0.40.0 상대도 스킬 2 + 건물 2
    ClashMode.start("red", rdeck).ai = true   -- v0.40.0 상대 AI 표시 (마나 배율)
    -- v0.43.0 종족 시너지: 덱 유닛 8장의 종족 장수
    World.raceCounts = { blue = RaceSyn.count(bdeck), red = RaceSyn.count(rdeck) }
    UI.clashSel = nil
end
-- 손패 handIdx 카드를 (x, y)에 놓음
local function clashDeploy(team, handIdx, x, y)
    local t = ClashMode.state(team)
    local id = t and t.hand[handIdx]
    if not id or id == "" then return false end
    local cost = clashCost(id)
    -- v0.46.1 도트 맵: 성 안 · 물가에서 튀어나오지 않게 — 성 앞 땅(길 위)으로 옮겨 소환 마법진과 함께 등장
    local function landSpot(px, py)
        if not World.lanePath or not World.laneProject then return px, py end
        local base = (team == "blue") and World.blueBasePos or World.redBasePos
        local fw = (team == "blue") and 1 or -1
        local startS = (team == "blue") and 0 or World.laneLen
        local inCastle = distBetween(px, py, base.x, base.y) < 150
        if not inCastle and not isBlockedByObstacle(px, py, 16) then return px, py end
        if World.laneNearestPath then World.laneUsePath(World.laneNearestPath(px, py)) end
        startS = (team == "blue") and 0 or World.laneLen
        local sv = World.laneProject(px, py)
        if fw * (sv - startS) < 150 then sv = startS + fw * 150 end
        local lx, ly, tx, ty = World.lanePointAt(sv)
        for _, off in ipairs({ 0, 30, -30, 55, -55 }) do
            local qx, qy = lx - ty * off, ly + tx * off
            if not isBlockedByObstacle(qx, qy, 16) then return qx, qy end
        end
        return lx, ly
    end
    if not BattleDeck.isSkill(id) and not BattleDeck.isBuilding(id) and World.lanePath then
        local half = World.mapW / 2
        if (team == "blue" and x < half - 50) or (team == "red" and x > half + 50) then x, y = landSpot(x, y) end
    end
    -- v0.40.0 스킬 카드: 전장 어디든 (치유 · 함성은 아군 전체)
    if BattleDeck.isSkill(id) then
        if not ClashMode.canPlay(team, handIdx, cost) then return false end
        local key = BattleDeck.keyOf(id)
        World.deckCd = World.deckCd or {}
        World.deckCd[key] = 0
        local px = math.max(30, math.min(World.mapW - 30, x))
        local py = math.max(30, math.min(World.mapH - 30, y))
        if not castDeckSkill(team, key, px, py) then return false end
        World.deckCd[key] = 0
        ClashMode.play(team, handIdx, cost)
        return true
    end
    if not ClashMode.canPlay(team, handIdx, cost) or not clashCanPlace(team, x, y) then return false end
    -- v0.40.0 건물 카드: 병영(10초 · 병사 생산) · 방어탑(30초 · 화살) — 적이 부술 수 있음
    if BattleDeck.isBuilding(id) then
        if BattleDeck.keyOf(id) == "tower" and clashHasTower(team) then return false end
        ClashMode.play(team, handIdx, cost)
        local key = BattleDeck.keyOf(id)
        local bd = BattleDeck.BUILDINGS[key]
        local slots = (team == "blue") and World.blueSlots or World.redSlots
        local bhp = bd.hp
        if key == "tower" then bhp = math.floor(bhp * BuildingUp.mult(BuildingUp.level(Account, "defense_tower")) + 0.5) end   -- v0.43.0 방어탑 진화 단계
        local sl = { x = x, y = y, hp = bhp, maxHp = bhp, cardBld = key, life = bd.life, lifeMax = bd.life,
            spawnTimer = 0, spawnInterval = 1.0, isProducing = false, nextType = "Knight", lv = clashBldLv("defense_tower") }
        if key == "tower" then
            sl.building = "defense_tower"; sl.crownTower = true
        else
            sl.building = "barracks"; sl.clash = true; sl.spawnT = 0.6
            local race = (team == "blue") and "human" or (World.redFaction or "goblin")
            sl.unitId = (race == "skeleton") and "skel_sword" or ((race == "goblin") and "gob_warrior" or "Knight")
        end
        table.insert(slots, sl)
        spawnSpriteFx("explosion_small", x, y, 0.8, 0.4)
        if team == "blue" then SFX.play("build"); Haptics.play("deploy") end
        return true
    end
    ClashMode.play(team, handIdx, cost)
    local n = ClashMode.COUNT[id] or 1
    for k = 1, n do
        local sx, sy = landSpot(x + (k - 1) * 10 * fwdY(team), y + (k - (n + 1) / 2) * 26)
        spawnUnit(team, id, sx, sy, nil, false)
        if World.castleBaked then addSummonFx(sx, sy + 14, 52, 1.3) end   -- 유닛마다 발밑 소환 마법진
    end
    if World.castleBaked then spawnSpriteFx("explosion_small", x, y - 6, 0.7, 0.35) end   -- 펑! 하고 등장
    spawnSpriteFx("heal", x, y - 10, 0.8, 0.5)
    if team == "blue" then SFX.play("spawn") end
    return true
end
-- AI: 우리 진영에 들어온 적이 있으면 그 앞에, 없으면 탑 뒤에서 길을 따라
local function clashAi(team, dt)
    local t = ClashMode.state(team)
    if not t then return end
    local half = World.mapW / 2
    local threat = nil
    for _, u in ipairs(World.units) do
        if u.team ~= team and u.hp > 0 and ((team == "red" and u.x > half) or (team == "blue" and u.x < half)) then
            if not threat or (team == "red" and u.x > threat.x) or (team == "blue" and u.x < threat.x) then threat = u end
        end
    end
    local i = ClashMode.aiPick(team, dt, clashCost, threat ~= nil)
    if not i then return end
    local pid = t.hand[i]
    -- v0.40.0 스킬 카드: 적이 몰린 곳에 (치유 · 함성은 아군이 많을 때)
    if BattleDeck.isSkill(pid) then
        local key = BattleDeck.keyOf(pid)
        if key == "heal" or key == "warcry" then
            local mine = 0
            for _, u in ipairs(World.units) do if u.team == team and u.hp > 0 then mine = mine + 1 end end
            if mine >= 4 then clashDeploy(team, i, World.mapW / 2, World.mapH / 2) end
            return
        end
        local tgt, cnt = enemyCluster(team, 120)
        if tgt and (cnt or 0) >= 2 then clashDeploy(team, i, tgt.x, tgt.y) end
        return
    end
    -- v0.40.0 건물 카드: 우리 진영 가운데쯤 (방어탑은 성 앞 · 병영은 조금 더 앞)
    if BattleDeck.isBuilding(pid) then
        local base = (team == "blue") and World.blueBasePos or World.redBasePos
        local fw = (team == "blue") and 1 or -1
        local ahead = (BattleDeck.keyOf(pid) == "tower") and 200 or 300
        for _ = 1, 8 do
            local bx = base.x + fw * (ahead + math.random(-40, 40))
            local by = World.mapH / 2 + math.random(-220, 220)
            if threat then by = threat.y + math.random(-60, 60) end
            if clashDeploy(team, i, bx, by) then return end
        end
        return
    end
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    for _ = 1, 8 do
        local x, y
        if threat then
            x = threat.x + fwdY(team) * -70 + math.random(-20, 20)
            y = threat.y + math.random(-30, 30)
        else
            local sp = slots[math.random(1, math.max(1, #slots))] or ((team == "blue") and World.blueBasePos or World.redBasePos)
            x = sp.x + fwdY(team) * math.random(20, 70)
            y = sp.y + math.random(-40, 40)
            if World.lanePath and World.lanePointAt and #slots == 0 then   -- v0.46.1 도트 맵: 성 앞 길 위에
                local fw = (team == "blue") and 1 or -1
                local startS = (team == "blue") and 0 or World.laneLen
                x, y = World.lanePointAt(startS + fw * math.random(160, 240))
                y = y + math.random(-30, 30)
            end
        end
        if team == "blue" then x = math.min(x, half - 60) else x = math.max(x, half + 60) end
        if clashDeploy(team, i, x, y) then return end
    end
end
-- v0.40.0 카드로 지은 건물: 수명 줄이기 · 병영은 병사 내보내기
local function clashBuildings(team, dt)
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    for _, sl in ipairs(slots) do
        if sl.cardBld and sl.hp > 0 then
            -- v0.41.0 병영만 10초 뒤 사라짐 · 방어탑은 부서질 때까지 남음
            if sl.cardBld == "barracks" then
                sl.life = sl.life - dt
                if sl.life <= 0 then sl.expired = true; sl.hp = 0 end
            end
            if sl.cardBld == "barracks" and sl.hp > 0 and World.spawnEnabled then
                sl.spawnT = sl.spawnT - dt
                if sl.spawnT <= 0 then
                    sl.spawnT = BattleDeck.BUILDINGS.barracks.spawnEvery
                    spawnUnit(team, sl.unitId, sl.x + fwdY(team) * 44, sl.y + math.random(-14, 14), nil, false)
                end
            end
        end
    end
end
clashUpdate = function(dt)
    if World.gamePhase ~= "prep" and World.gamePhase ~= "battle" then return end
    ClashMode.tick(dt, World.gameTimer)
    clashBuildings("blue", dt); clashBuildings("red", dt)
    clashDialUpdate(dt)
    clashAi("red", dt)
    if UI.autoBattle then clashAi("blue", dt) end
end
-- 시간 끝: 무너뜨린 탑 수 → 성 체력 비율
clashResolveTime = function()
    local function alive(slots) local n = 0; for _, sl in ipairs(slots) do if sl.crownTower and sl.hp > 0 then n = n + 1 end end; return n end
    -- v0.40.0 탑을 부숴도 승패와 상관없음: 시간이 끝나면 성 체력이 더 많이 남은 쪽이 이김
    local bR = World.blueBaseHp / math.max(1, World.baseHpMax.blue)
    local rR = World.redBaseHp / math.max(1, World.baseHpMax.red)
    beginMatchEnd(bR >= rR and "BLUE" or "RED")
end
-- ───────── v0.31 회전 덱 (손에 쥔 부채꼴) ─────────
-- 다이얼 상태 · 기하는 deck_dial.lua, 카드 앞면은 card_face.lua. 여기서는 연결(터치 · 진동 · 소환)만.
local DIAL_CS = 0.85                                   -- 카드 크기 배율 (230×321 → 196×273)
local DIAL_G = { px = 360, py = 1534, r = 339 }        -- 부채의 축(엄지 자리) · 반지름 (아이폰 17 Pro Max 시안 비율)
local MANA_PANEL = { x = 14, y = 994, w = 230, h = 56 }
UI.dial = nil          -- DeckDial 상태
UI.dialDrag = nil      -- 카드를 끌어 전장에 놓는 중 { i, x, y }
UI.dialPress = nil     -- 누른 자리 { x, y, i, t }
local function dialGeom()
    return { px = DIAL_G.px, py = DIAL_G.py, r = DIAL_G.r }
end
local function dialCardW() return CardFace.W * DIAL_CS, CardFace.H * DIAL_CS end
local UNIT_TYPE_LINE = { Knight = "유닛 · 보병", Swordsman = "유닛 · 검사", Berserker = "유닛 · 전사", Lancer = "유닛 · 창병",
    Horseman = "유닛 · 기사 · 기병", Archer = "유닛 · 궁병", Mage = "유닛 · 마법사", Special1 = "유닛 · 성직자",
    Special2 = "유닛 · 공성", Griffin = "유닛 · 공중", SkyKnight = "유닛 · 공중 · 기사" }
-- 카드 한 장의 표시 데이터
local function dialCardData(id, i, t)
    local bu = ArmyUI.UNIT_BY_ID[id]
    local spec = HeroRoster.HEROES.human.units[id] or {}
    local p = Account.unitProgress and Account.unitProgress[id]
    local cost = clashCost(id)
    local cat = UnitCatalog.get(id)
    local desc = (bu and bu.desc) or ""
    local hp, atk = spec.hp or 0, spec.atk or 0
    if BattleDeck.isSpecial(id) then   -- v0.40.0 스킬 · 건물 카드
        desc = BattleDeck.descOf(id)
        return { name = BattleDeck.nameOf(id), level = 1, grade = 1, cost = cost, typeLine = BattleDeck.typeLine(id),
            desc = desc, race = "human", atk = 0, hp = 0, noStats = true, dim = t.mana < cost, cd = ClashMode.cdFrac("blue", i),
            oneUse = BattleDeck.isOneUse(id), usedUp = ClashMode.isUsedUp("blue", i) }
    end
    return { name = ArmyUI.unitName(id), level = (p and p.level) or 1, grade = CardGrade.of(Account, id), cost = cost,
        typeLine = (cat and ("유닛 · " .. cat.kind)) or UNIT_TYPE_LINE[id] or "유닛",
        desc = desc, flavor = cat and cat.flavor, race = cat and cat.race or "human", atk = math.floor(atk), hp = math.floor(hp),
        dim = t.mana < cost, cd = ClashMode.cdFrac("blue", i),
        oneUse = BattleDeck.isOneUse(id), usedUp = ClashMode.isUsedUp("blue", i) }
end
-- 카드 그림: 등급별 카드 그림(art/cards) → 없으면 유닛 그림 · 건물 그림
local cardArtCache = {}
local function cardArtImage(id, grade)
    local key = id .. "_" .. grade
    if cardArtCache[key] ~= nil then return cardArtCache[key] or nil end
    local path = TeamArt.cardArtPath and TeamArt.cardArtPath(id, grade)
    local img = false
    if path and love.filesystem.getInfo(path) then img = love.graphics.newImage(path) end
    cardArtCache[key] = img
    return img or nil
end
local function dialCardArt(id, grade, x, y, w, h)
    local img = cardArtImage(id, grade)
    love.graphics.setColor(1, 1, 1)
    if img then
        love.graphics.draw(img, x, y, 0, w / img:getWidth(), h / img:getHeight())
        return
    end
    local bu = ArmyUI.UNIT_BY_ID[id]
    local set = TeamArt.get(Account.playerColor or "Blue")
    if not set then return end
    if bu and bu.kind == "building" then
        local b = set.buildings[bu.bld]
        if b then
            local k = (h - 8) / b.img:getHeight()
            love.graphics.draw(b.img, x + w / 2, y + h - 4, 0, k, k, b.img:getWidth() / 2, b.img:getHeight())
        end
        return
    end
    local kind = TeamArt.unitKind(id)
    local u = set.units[kind]
    local anim = u and (u.idle or u.run)
    if anim then
        local sc = (h * 0.9) / math.max(1, anim.size * 0.55)
        love.graphics.draw(anim.img, anim.quads[1], x + w / 2, y + h + 6, 0, sc * 0.55, sc * 0.55, anim.size / 2, anim.footY)
    end
end
local function drawDialCard(id, i, t, cx, cy, ang, sc, sel)
    local c = dialCardData(id, i, t)
    c.sel = sel
    love.graphics.push()
    love.graphics.translate(cx, cy)
    love.graphics.rotate(ang)
    love.graphics.scale(sc, sc)
    love.graphics.translate(-CardFace.W / 2, -CardFace.H / 2)
    CardFace.draw(c, function(x, y, w, h) dialCardArt(id, c.grade, x, y, w, h) end)
    love.graphics.pop()
end
-- 어두운 유리 패널 (마나 · 자동 버튼)
local function glassPanel(x, y, w, h, glow)
    if glow then
        love.graphics.setColor(0.75, 0.31, 1, 0.25 + 0.15 * math.sin(love.timer.getTime() * 3))
        love.graphics.rectangle("fill", x - 6, y - 6, w + 12, h + 12, 22)
    end
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", x, y + 4, w, h, 18)
    love.graphics.setColor(0.07, 0.055, 0.13, 0.82)
    love.graphics.rectangle("fill", x, y, w, h, 18)
    love.graphics.setColor(1, 1, 1, 0.06)
    love.graphics.rectangle("fill", x + 6, y + 3, w - 12, h / 2 - 3, 14)
    if glow then love.graphics.setColor(0.86, 0.59, 1, 0.75) else love.graphics.setColor(1, 1, 1, 0.2) end
    love.graphics.setLineWidth(1.5)
    love.graphics.rectangle("line", x, y, w, h, 18)
    love.graphics.setLineWidth(1)
end
local function drawCrystal(cx, cy, s)
    love.graphics.setColor(0.93, 0.67, 1); love.graphics.polygon("fill", cx, cy - s, cx - s * 0.62, cy - s * 0.15, cx, cy - s * 0.05)
    love.graphics.setColor(0.77, 0.42, 0.96); love.graphics.polygon("fill", cx, cy - s, cx, cy - s * 0.05, cx + s * 0.62, cy - s * 0.15)
    love.graphics.setColor(0.59, 0.24, 0.84); love.graphics.polygon("fill", cx - s * 0.62, cy - s * 0.15, cx, cy + s, cx, cy - s * 0.05)
    love.graphics.setColor(0.44, 0.16, 0.69); love.graphics.polygon("fill", cx, cy - s * 0.05, cx, cy + s, cx + s * 0.62, cy - s * 0.15)
end
local function drawManaPanel(t)
    local b = MANA_PANEL
    local m = math.floor(t.mana)
    local maxed = m >= ClashMode.MANA_MAX
    glassPanel(b.x, b.y, b.w, b.h, maxed)
    drawCrystal(b.x + 28, b.y + 24, 17)
    local fh = love.graphics.getFont():getHeight()
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(tostring(m), b.x + 50, b.y + 22 - fh * 1.3 / 2, 40 / 1.3, "left", 0, 1.3, 1.3)
    love.graphics.setColor(0.75, 0.69, 0.84)
    love.graphics.printf("/" .. ClashMode.MANA_MAX, b.x + 50 + 14 * #tostring(m) + 4, b.y + 26 - fh * 0.7 / 2, 40 / 0.7, "left", 0, 0.7, 0.7)
    if maxed then
        love.graphics.setColor(0.96, 0.78, 1)
        love.graphics.printf("MAX", b.x + b.w - 70, b.y + 22 - fh * 0.8 / 2, 60 / 0.8, "right", 0, 0.8, 0.8)
    elseif ClashMode.isDouble(World.gameTimer) then
        love.graphics.setColor(1, 0.6, 1)
        love.graphics.printf("x2", b.x + b.w - 70, b.y + 22 - fh * 0.8 / 2, 60 / 0.8, "right", 0, 0.8, 0.8)
    end
    -- 10칸 눈금 (차오르는 칸은 부드럽게)
    local sx, sw, sy = b.x + 12, (b.w - 24) / ClashMode.MANA_MAX, b.y + b.h - 13
    for k = 1, ClashMode.MANA_MAX do
        local f = math.max(0, math.min(1, t.mana - (k - 1)))
        love.graphics.setColor(0.27, 0.24, 0.37)
        love.graphics.rectangle("fill", sx + (k - 1) * sw + 1.5, sy, sw - 3, 6, 3)
        if f > 0 then
            if maxed then love.graphics.setColor(0.91, 0.59, 1) else love.graphics.setColor(0.84, 0.43, 1) end
            love.graphics.rectangle("fill", sx + (k - 1) * sw + 1.5, sy, (sw - 3) * f, 6, 3)
        end
    end
end
local function drawAutoPanel()
    local ab = UI.autoBattleBtn
    glassPanel(ab.x, ab.y, ab.w, ab.h, false)
    local fh = love.graphics.getFont():getHeight()
    love.graphics.setColor(0.75, 0.69, 0.84)
    love.graphics.printf("AUTO", ab.x + 10, ab.y + 6, 60 / 0.6, "left", 0, 0.6, 0.6)
    local on = UI.autoBattle
    if on then love.graphics.setColor(0.38, 0.78, 0.43) else love.graphics.setColor(0.33, 0.31, 0.42) end
    love.graphics.rectangle("fill", ab.x + 10, ab.y + 28, 44, 20, 10)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", on and (ab.x + 44) or (ab.x + 20), ab.y + 38, 8)
    love.graphics.printf(on and "ON" or "OFF", ab.x + 58, ab.y + 38 - fh * 0.75 / 2, 50 / 0.75, "left", 0, 0.75, 0.75)
end
clashDrawHand = function(W, H)
    local t = ClashMode.state("blue")
    if not t then return end
    if not UI.dial then UI.dial = DeckDial.new(#t.hand)
    elseif UI.dial.n ~= #t.hand then
        -- v0.43.0 1회용 카드가 빠지면 장수만 줄이고 자리는 가깝게 유지
        local keep = UI.dial.pos
        UI.dial = DeckDial.new(#t.hand)
        if #t.hand > 0 then UI.dial.pos = math.floor(keep + 0.5) % #t.hand end
    end
    -- 아래 HUD 바탕: v0.38 그림 맵은 전장이 카드 뒤까지 이어짐 (아래로 갈수록 살짝 어둡게만)
    local top = H - World.VIEW_BOTTOM
    if World.bgPortrait then
        local gTop, steps = top - 60, 16
        local gh = (H - gTop) / steps
        for k = 0, steps - 1 do
            love.graphics.setColor(0.04, 0.03, 0.08, 0.42 * ((k + 1) / steps) ^ 1.4)
            love.graphics.rectangle("fill", 0, gTop + k * gh, W, gh + 1)
        end
    else
        love.graphics.setColor(0.10, 0.08, 0.13, 1)
        love.graphics.rectangle("fill", 0, top, W, World.VIEW_BOTTOM)
    end
    -- 고른/끄는 카드가 있으면 놓을 수 없는 쪽(강 건너)을 붉게
    if UI.dialDrag then
        local _, sy = World.toScreen(World.mapW / 2 - 50, 0)
        love.graphics.setColor(0.9, 0.15, 0.15, 0.18)
        love.graphics.rectangle("fill", 0, World.VIEW_TOP, W, sy - World.VIEW_TOP)
        love.graphics.setColor(1, 1, 1, 0.5)
        love.graphics.setLineWidth(3); love.graphics.line(0, sy, W, sy); love.graphics.setLineWidth(1)
    end
    -- 부채꼴 카드
    local cw, ch = dialCardW()
    local list = DeckDial.layout(UI.dial, dialGeom())
    local centerI = DeckDial.center(UI.dial)
    for _, c in ipairs(list) do
        local id = t.hand[c.i]
        if id and id ~= "" and not (UI.dialDrag and UI.dialDrag.i == c.i) then
            local sc = DIAL_CS * (0.94 + 0.06 * c.front)
            if c.i == centerI then sc = sc * 1.04 end
            drawDialCard(id, c.i, t, c.x, c.y, c.ang, sc, c.i == centerI and math.abs(c.k) < 0.25)
            -- 옆 카드일수록 살짝 그늘
            if math.abs(c.k) > 0.3 then
                love.graphics.push(); love.graphics.translate(c.x, c.y); love.graphics.rotate(c.ang)
                love.graphics.setColor(0.04, 0.02, 0.08, math.min(0.35, math.abs(c.k) * 0.09))
                love.graphics.rectangle("fill", -cw * sc / DIAL_CS / 2, -ch * sc / DIAL_CS / 2, cw * sc / DIAL_CS, ch * sc / DIAL_CS, 10)
                love.graphics.pop()
            end
        end
    end
    drawManaPanel(t)
    drawAutoPanel()
    -- 끌고 있는 카드: 손가락 위에 작게 + 전장에 놓일 자리 표시
    local dr = UI.dialDrag
    if dr then
        local id = t.hand[dr.i]
        local overMap = dr.y < H - World.VIEW_BOTTOM
        if overMap then
            local wx, wy = World.toWorld(dr.x, dr.y)
            local ok = clashCanPlaceCard("blue", id, wx, wy) and t.mana >= clashCost(id)
            if ok then love.graphics.setColor(0.5, 1, 0.6, 0.35) else love.graphics.setColor(1, 0.3, 0.3, 0.35) end
            love.graphics.ellipse("fill", dr.x, dr.y, 46, 20)
            if ok then love.graphics.setColor(0.6, 1, 0.7, 0.9) else love.graphics.setColor(1, 0.45, 0.45, 0.9) end
            love.graphics.setLineWidth(2); love.graphics.ellipse("line", dr.x, dr.y, 46, 20); love.graphics.setLineWidth(1)
            drawDialCard(id, dr.i, t, dr.x, dr.y - 110, 0, DIAL_CS * 0.42, false)
        else
            drawDialCard(id, dr.i, t, dr.x, dr.y - 40, 0, DIAL_CS * 0.9, true)
        end
    end
end
-- 마우스/터치: 카드를 누르면 → 옆으로 밀면 덱이 돌고, 위로 끌면 그 카드를 꺼내 전장에 놓음
clashMousePressed = function(x, y)
    local t = ClashMode.state("blue")
    if not t or not UI.dial then return end
    local cw, ch = dialCardW()
    local list = DeckDial.layout(UI.dial, dialGeom())
    local hi = DeckDial.hit(list, x, y, cw, ch)
    if hi or y >= BattleH - World.VIEW_BOTTOM then
        UI.dialPress = { x = x, y = y, i = hi, t = love.timer.getTime(), lastT = love.timer.getTime(), mode = nil }
        DeckDial.press(UI.dial, x)
        return
    end
    -- 전장을 눌렀을 때: 가운데 카드를 그 자리에 (예전처럼 톡 눌러 놓기)
    if y > World.VIEW_TOP and y < BattleH - World.VIEW_BOTTOM then
        local i = DeckDial.center(UI.dial)
        local id = i and t.hand[i]
        if not id or id == "" then return end
        local wx, wy = World.toWorld(x, y)
        if id == "bd_tower" and (ClashMode.isUsedUp("blue", i) or clashHasTower("blue")) then
            showBanner("방어탑 카드는 한 판에 한 번만 쓸 수 있어요", { 1, 0.75, 0.5 }, 1.2)
        elseif ClashMode.cdFrac("blue", i) > 0 then
            showBanner("이 카드는 잠시 뒤에 다시 낼 수 있어요", { 1, 0.75, 0.5 }, 1.0)
        elseif t.mana < clashCost(id) then
            showBanner("마나가 부족해요 (" .. clashCost(id) .. " 필요)", { 1, 0.6, 1 }, 1.0)
        elseif not clashCanPlaceCard("blue", id, wx, wy) then
            showBanner("우리 진영(강 아래)의 빈 땅에만 놓을 수 있어요", { 1, 0.75, 0.5 }, 1.2)
        elseif clashDeploy("blue", i, wx, wy) then
            vibrate("deploy")
        end
    end
end
clashMouseMoved = function(x, y)
    local pr = UI.dialPress
    if not pr or not UI.dial then return end
    local now = love.timer.getTime()
    local dx, dy = x - pr.x, y - pr.y
    if not pr.mode then
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist < 14 then pr.lastT = now; return end
        -- 처음 움직인 방향으로 정함: 위쪽(대각선 포함)이면 카드 꺼내기, 옆이면 덱 돌리기
        if pr.i and -dy > math.abs(dx) * 0.75 then
            pr.mode = "pull"
            local t = ClashMode.state("blue")
            UI.dialDrag = { i = pr.i, x = x, y = y }
            DeckDial.release(UI.dial)
            UI.dial.vel = 0
            vibrate("dialRelease")
        else
            pr.mode = "spin"
        end
    end
    if pr.mode == "spin" then
        DeckDial.move(UI.dial, x, now - pr.lastT)
    elseif pr.mode == "pull" and UI.dialDrag then
        UI.dialDrag.x, UI.dialDrag.y = x, y
    end
    pr.lastT = now
end
clashMouseReleased = function(x, y)
    local pr = UI.dialPress
    UI.dialPress = nil
    if not pr or not UI.dial then return end
    local t = ClashMode.state("blue")
    if pr.mode == "pull" and UI.dialDrag then
        local i = UI.dialDrag.i
        UI.dialDrag = nil
        if y < BattleH - World.VIEW_BOTTOM and y > World.VIEW_TOP then
            local id = t.hand[i]
            local wx, wy = World.toWorld(x, y)
            if id == "bd_tower" and (ClashMode.isUsedUp("blue", i) or clashHasTower("blue")) then
                showBanner("방어탑 카드는 한 판에 한 번만 쓸 수 있어요", { 1, 0.75, 0.5 }, 1.2)
            elseif ClashMode.cdFrac("blue", i) > 0 then
                showBanner("이 카드는 잠시 뒤에 다시 낼 수 있어요", { 1, 0.75, 0.5 }, 1.0)
            elseif t.mana < clashCost(id) then
                showBanner("마나가 부족해요 (" .. clashCost(id) .. " 필요)", { 1, 0.6, 1 }, 1.0)
            elseif not clashCanPlaceCard("blue", id, wx, wy) then
                showBanner("우리 진영(강 아래)의 빈 땅에만 놓을 수 있어요", { 1, 0.75, 0.5 }, 1.2)
            elseif clashDeploy("blue", i, wx, wy) then
                vibrate("deploy")
            end
        end
        return
    end
    DeckDial.release(UI.dial)
    if not pr.mode and pr.i then
        -- 톡 누르기: 그 카드를 가운데로
        DeckDial.focus(UI.dial, pr.i)
        SFX.play("click")
    end
end
-- 매 프레임: 다이얼 관성 · 칸을 넘을 때마다 짧은 진동 + 딸깍 소리
clashDialUpdate = function(dt)
    if not UI.dial then return end
    local ticks = DeckDial.update(UI.dial, dt)
    if ticks > 0 then
        vibrate("dialTick")
        SFX.play("click", nil, 0.35)
    end
end

local function useKingCharge(team)
    local st = getTeamState(team)
    local king = findKing(team)
    if not king or st.kingChargeTimer > 0 then return false end
    st.kingChargeTimer = 18
    local n = 0
    for _, a in ipairs(World.units) do
        if a.team == team and a.hp > 0 and distBetween(a.x, a.y, king.x, king.y) <= 220 then
            a.frenzyTimer = math.max(a.frenzyTimer or 0, 6.0)
            n = n + 1
        end
    end
    table.insert(World.areaEffects, { x = king.x, y = king.y, radius = 220, color = { 0.98, 0.80, 0.31 }, timer = 0.6, maxTimer = 0.6 })
    spawnSpriteFx("heal", king.x, king.y - 20, 0.9, 0.8)
    spawnPopup(king.x, king.y - 50, "영웅의 돌격! (" .. n .. "명 광폭화)", { 1, 0.85, 0.3 })
    if team == "blue" then SFX.play("skill"); vibrate("bigSkill") end
    return true
end

-- 적 AI · 자동전투: 왕 근처(200px)에 적이 오면 자동 사용
local function autoKingCharge(team)
    local st = getTeamState(team)
    if st.kingChargeTimer > 0 then return end
    local king = findKing(team)
    if not king then return end
    for _, o in ipairs(World.units) do
        if o.team ~= team and o.hp > 0 and distBetween(o.x, o.y, king.x, king.y) <= 200 then
            useKingCharge(team)
            return
        end
    end
end

-- v0.23.3 전장의 영웅(King 유닛)이 스스로 영웅 스킬 시전 (재사용 대기 · 수치는 지휘 영웅 hero/redHero 것 사용)
local HERO_CAST_RANGE = 300     -- 영웅 위치에서 이만큼 안쪽만 조준
local HERO_CAST_MIN_SCORE = 2   -- 범위 안 대상이 이 이상일 때만 시전
local function heroShout(king, team, heroId, facing)
    local hDef = HeroRoster.getHero(heroId)
    king.facing = facing
    king.shoutText = hDef.skillShout or (hDef.skillName .. "!")
    king.shoutT = 1.6
    king.castAnimT = 0.9
    king.castAnimDur = 0.9
    World.heroShouts = World.heroShouts or {}
    for i = #World.heroShouts, 1, -1 do
        if World.heroShouts[i].team == team then table.remove(World.heroShouts, i) end
    end
    table.insert(World.heroShouts, { team = team, heroId = heroId, text = (hDef.name or "") .. ": " .. (hDef.skillName or "") .. "!", t = 1.8, dur = 1.8 })
    -- v0.24.0 영웅 스킬 시전음 (적 영웅은 조금 작게)
    SFX.play("hero_cast", nil, (team == "blue") and 1.0 or 0.75)
end
local function updateKingAutoSkill(team)
    local cmd = redHero
    if team == "blue" then cmd = hero end
    if cmd.skillTimer > 0 then return end
    local king = findKing(team)
    if not king then return end   -- 영웅이 전장에 있을 때만
    local heroId = (team == "blue") and (Account.selectedHeroId or "human") or (World.redHeroId or "human")
    local sType = HeroRoster.getHero(heroId).skillType or "smite"
    local R = cmd.aoeRadius
    if sType == "bless" or sType == "starfall" then R = R + 20 end
    local R2 = R * R
    local bestX, bestY, bestScore = nil, nil, 0
    local cands = {}
    for _, c in ipairs(World.units) do
        if c.hp > 0 and distBetween(king.x, king.y, c.x, c.y) <= HERO_CAST_RANGE then
            if c.team ~= team or (sType == "bless" and c.hp < c.maxHp * 0.8) then table.insert(cands, c) end
        end
    end
    for _, c in ipairs(cands) do
        local score = 0
        for _, o in ipairs(World.units) do
            if o.hp > 0 then
                local dx, dy = o.x - c.x, o.y - c.y
                local d2 = dx * dx + dy * dy
                if o.team ~= team then
                    if d2 <= R2 then score = score + 1 end
                elseif sType == "bless" and o.hp < o.maxHp * 0.8 and d2 <= (R + 40) * (R + 40) then
                    score = score + 1   -- 성녀: 다친 아군도 점수
                end
            end
        end
        if score > bestScore then bestScore = score; bestX, bestY = c.x, c.y end
    end
    if not bestX or bestScore < HERO_CAST_MIN_SCORE then return end
    if team == "red" and math.random(1, 100) > math.min(90, 35 + getEnemyTier() * 7) then
        -- 적 영웅은 실력이 낮으면 조준이 덜 정확 (범위 안 아무 적)
        local alt = cands[math.random(1, #cands)]
        if alt.team ~= team then bestX, bestY = alt.x, alt.y end
    end
    -- 시전 위치 = 전장의 영웅 (수치 · 재사용 대기는 지휘 영웅 것)
    local caster = { x = king.x, y = king.y, facing = king.facing or 1, aoePower = cmd.aoePower, aoeRadius = cmd.aoeRadius, skillCd = cmd.skillCd, skillTimer = 0, castTimer = 0 }
    triggerAreaMagicAt(caster, team, bestX, bestY)
    cmd.skillTimer = caster.skillTimer
    heroShout(king, team, heroId, caster.facing)
end

local function updateRedHeroAutoMagic(dt)
    if redHero.skillTimer > 0 then redHero.skillTimer = math.max(0, redHero.skillTimer - dt) end
    updateKingAutoSkill("red")   -- v0.23.3 적 영웅도 전장에 나온 뒤 스스로 시전
end

local function updateBlueAutoBattle(dt)
    if not UI.autoBattle or anyModalOpen() then return end
    if World.gamePhase ~= "prep" and World.gamePhase ~= "battle" then return end

    -- 1) v0.23.3 아군 영웅 스킬은 전장의 영웅이 스스로 시전 (updateKingAutoSkill)

    -- 2) 아군 자동 건설·강화 (모달을 띄우지 않고 추천 카드 자동 선택)
    if World.spawnEnabled and World.blueGold >= 80 then
        World.blueAiTimer = World.blueAiTimer - dt
        if World.blueAiTimer <= 0 then
            World.blueAiTimer = 1.6
            local blueBld = countBuildings("blue")
            local wantSave = false
            if wantSave and math.random(1, 100) <= 25 then
                return
            end

            local list = UI.pendingChoices or generateThreeChoices("blue", World.blueGold)
            if #list > 0 then
                local picked = list[1]
                for _, c in ipairs(list) do
                    if c.recommended then picked = c; break end
                end
                if tryBuyChoice("blue", picked, function(cards) return cards[1] end) then
                    UI.pendingChoices = nil
                elseif World.blueGold >= getChoiceCost(picked.id, "blue") then
                    -- 골드가 충분한데 실패 = 상황이 바뀌어 무효가 된 카드 → 새로 뽑기
                    UI.pendingChoices = nil
                end
            end
        end
    end
end

-- v0.20 유닛 AI: 세 갈래 길 · 집결 후 진격 · 돌아 들어가기

-- 생산 시 길 배정: 사람이 적은 길로 (돌격형은 위·아래 길 우선)
assignLane = function(u)
    if u.isAir then u.lane = 0; u.laneY = u.y; return end
    local cnt = { 0, 0, 0 }
    for _, a in ipairs(World.units) do
        if a ~= u and a.team == u.team and a.hp > 0 and a.lane > 0 then cnt[a.lane] = cnt[a.lane] + 1 end
    end
    if AI_FLANKER[u.type] then cnt[2] = cnt[2] + 3 end
    local best, bc = 2, cnt[2]
    for li = 1, 3 do
        if cnt[li] < bc then best = li; bc = cnt[li] end
    end
    u.lane = best
    u.laneY = AI_LANE_Y[best] + math.random(-24, 24)
end

-- v0.46.1 길 경로 도우미: 점 s(길 위 거리)의 위치 · 진행 방향 · 다리 여부
local function lanePointAt(sv)
    local P = World.lanePath
    sv = math.max(0, math.min(World.laneLen, sv))
    for i = 2, #P do
        if sv <= P[i].s or i == #P then
            local a, b = P[i - 1], P[i]
            local L = math.max(0.01, b.s - a.s)
            local t = math.max(0, math.min(1, (sv - a.s) / L))
            local br = World.laneBridge
            return a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, (b.x - a.x) / L, (b.y - a.y) / L, br and i - 1 >= br[1] and i <= br[2]
        end
    end
end
local function laneProject(x, y)
    local P = World.lanePath
    local bestD, bestS = math.huge, 0
    for i = 2, #P do
        local a, b = P[i - 1], P[i]
        local vx, vy = b.x - a.x, b.y - a.y
        local L2 = math.max(0.01, vx * vx + vy * vy)
        local t = math.max(0, math.min(1, ((x - a.x) * vx + (y - a.y) * vy) / L2))
        local px, py = a.x + vx * t, a.y + vy * t
        local d = (x - px) ^ 2 + (y - py) ^ 2
        if d < bestD then bestD = d; bestS = a.s + (b.s - a.s) * t end
    end
    return bestS
end
-- 팀별 가장 앞선 근접 유닛 위치 (궁수 · 마법사는 그 뒤에 섬) — 한 프레임에 한 번 계산
local laneFront = { t = "", blue = nil, red = nil, onBr = { blue = 0, red = 0 } }
local function laneBridgeRange()
    local br, P = World.laneBridge, World.lanePath
    if not br or not P[br[1]] or not P[br[2]] then return nil end
    return P[br[1]].s, P[br[2]].s
end
local function laneFrontRefresh()
    local now = tostring(love.timer.getTime()) .. ":" .. tostring(World.lanePathIdx or 1)
    if laneFront.t == now then return end
    laneFront.t = now; laneFront.blue = nil; laneFront.red = nil
    laneFront.onBr.blue, laneFront.onBr.red = 0, 0
    local b0, b1 = laneBridgeRange()
    for _, a in ipairs(World.units) do
        if a.hp > 0 and not a.isAir and a.laneS and (a.pathIdx or 1) == (World.lanePathIdx or 1) then
            if (a.range or 0) < 90 then
                if a.team == "blue" then laneFront.blue = math.max(laneFront.blue or -1e9, a.laneS)
                else laneFront.red = math.min(laneFront.red or 1e9, a.laneS) end
            end
            if b0 and a.laneS > b0 + 8 and a.laneS < b1 - 8 then laneFront.onBr[a.team] = laneFront.onBr[a.team] + 1 end
        end
    end
end
local function laneFrontOf(team) laneFrontRefresh(); return laneFront[team] end
-- v0.46.1 지형 규칙: 다리 위는 한 팀 3명까지 (나머지는 다리 앞에서 퍼져 기다림)
World.BRIDGE_CAP = 3
World.laneProject, World.lanePointAt = laneProject, lanePointAt
-- 지금 쓸 길 고르기 (1 = 큰 다리 · 2 = 두 번째 다리)
local function laneUsePath(i)
    local L = World.lanePaths and (World.lanePaths[i] or World.lanePaths[1])
    if L then World.lanePath, World.laneLen, World.laneBridge = L.P, L.len, L.br end
    World.lanePathIdx = (L and World.lanePaths[2] == L) and 2 or 1
end
World.laneUsePath = laneUsePath
-- 점에서 가까운 길 번호
function World.laneNearestPath(x, y)
    if not World.lanePaths or not World.lanePaths[2] then return 1 end
    local bi, bd = 1, math.huge
    for i = 1, 2 do
        laneUsePath(i)
        local sv = laneProject(x, y)
        local px, py = lanePointAt(sv)
        local d = distBetween(x, y, px, py)
        if d < bd then bd, bi = d, i end
    end
    laneUsePath(1)
    return bi
end
local function lanePathMove(u, enemyBase, gather, dt)
    if World.lanePaths and World.lanePaths[2] then
        if not u.pathIdx then
            local ob = (u.team == "blue") and World.blueBasePos or World.redBasePos
            if distBetween(u.x, u.y, ob.x, ob.y) > 220 then u.pathIdx = World.laneNearestPath(u.x, u.y)   -- 놓은 자리에서 가까운 다리로
            else u.pathIdx = (u.lane == 1) and 2 or 1 end
        end
        laneUsePath(u.pathIdx)
    else laneUsePath(1) end
    local blue = (u.team == "blue")
    local fw = blue and 1 or -1
    u.laneS = laneProject(u.x, u.y)
    if (u.movedT or 0) > 0.1 then u.waitT = 0 end
    u.laneJit = u.laneJit or (math.random() * 2 - 1) * 10
    -- 길 끝 가까이(적 성 앞)면 성으로
    if distBetween(u.x, u.y, enemyBase.x, enemyBase.y) < 260 then
        moveTowards(u, enemyBase.x, enemyBase.y, dt)
        return
    end
    local startS = blue and 0 or World.laneLen
    local rallyS = startS + fw * 150
    if ClashMode.on then u.rallyT = 99 end
    local goalS
    if u.rallyT < 5 and fw * (rallyS - u.laneS) > -20 and gather[u.team][u.lane] < 3 then
        u.rallyT = u.rallyT + dt
        goalS = rallyS
    else
        u.rallyT = 99
        goalS = u.laneS + fw * 90
        -- 대형: 원거리는 우리 근접 맨 앞보다 60 뒤까지만
        if (u.range or 0) >= 90 then
            local front = laneFrontOf(u.team)
            if front then
                local cap = front - fw * 60
                if fw * (goalS - cap) > 0 then goalS = cap end
                if fw * (goalS - u.laneS) < 4 then u.movedT = 0; return end
            end
        end
    end
    -- v0.46.1 바로 앞(길 방향 75 안) 아군이 싸우는 중이면 밀고 들어가지 않고 그 뒤에서 기다림
    if (u.range or 0) < 90 and u.rallyT >= 99 then
        local now = love.timer.getTime()
        for _, a in ipairs(World.units) do
            if a ~= u and a.team == u.team and a.hp > 0 and a.laneS and a.engagedAt and now - a.engagedAt < 0.4 then
                local ahead = fw * (a.laneS - u.laneS)
                if ahead > 0 and ahead < 95 and distBetween(a.x, a.y, u.x, u.y) < 110 then
                    u.movedT = 0
                    u.waitT = (u.waitT or 0) + dt
                    u.cheerUntil = love.timer.getTime() + 1.2   -- 폴짝폴짝 응원 (잠깐 움직여도 끊기지 않게)
                    if u.waitT > 0.8 then
                        local r = math.random()
                        unitEmote(u, (u.waitT > 6 and r < 0.35) and "zzz" or ((r < 0.65) and "cheer" or ((r < 0.85) and "excl" or "sweat")), 3.0)
                    end
                    return
                end
            end
        end
    end
    -- 다리가 꽉 차면(우리 편 3명) 다리 입구 앞에서 넓게 퍼져 대기
    local waitWide = false
    local b0, b1 = laneBridgeRange()
    if b0 then
        local entry = blue and b0 or b1
        local onMine = u.laneS > b0 + 8 and u.laneS < b1 - 8
        local crossing = (fw * (goalS - entry) > 0) and (fw * (u.laneS - entry) <= 0)
        laneFrontRefresh()
        if crossing and not onMine and laneFront.onBr[u.team] >= World.BRIDGE_CAP then
            goalS = entry - fw * (45 + (u.laneJit + 10) * 2.5)
            waitWide = true
            u.waitT = (u.waitT or 0) + dt
            if u.waitT > 1.2 then unitEmote(u, (math.random() < 0.5) and "question" or "angry", 1.5) end   -- 다리 막힘: ? · 💢
            if math.abs(u.laneS - goalS) < 10 then u.movedT = 0; return end
        end
    end
    local gx, gy, tx, ty, onBridge = lanePointAt(goalS)
    local off = ((u.lane or 2) - 2) * (onBridge and 24 or (waitWide and 62 or 40)) + u.laneJit * (onBridge and 0.5 or 1)
    gx, gy = gx - ty * off, gy + tx * off
    moveTowards(u, gx, gy, dt)
end

-- 길을 따라 진격 (집결 지점에서 3명이 모이거나 5초가 지나면 출발)
laneMove = function(u, enemyBase, gather, dt)
    if World.lanePath and not u.isAir and (u.lane or 0) > 0 then return lanePathMove(u, enemyBase, gather, dt) end
    local fw = (u.team == "blue") and 1 or -1
    if u.isAir or u.lane <= 0 then
        moveTowards(u, enemyBase.x, enemyBase.y, dt)
        return
    end
    local mb = (u.team == "blue") and World.blueBasePos or World.redBasePos
    local rallyX = mb.x + fw * AI_RALLY_DX
    if ClashMode.on then u.rallyT = 99 end   -- v0.40.0 카드 대전: 집결 대기 없이 바로 진격
    if u.rallyT < 5 and fw * (rallyX - u.x) > -20 then
        if gather[u.team][u.lane] < 3 then
            u.rallyT = u.rallyT + dt
            if math.abs(u.x - rallyX) > 30 or math.abs(u.y - u.laneY) > 30 then moveTowards(u, rallyX, u.laneY, dt) end
            return
        end
    end
    u.rallyT = 99
    local distB = math.abs(enemyBase.x - u.x)
    if distB < 320 then
        moveTowards(u, enemyBase.x, enemyBase.y, dt)
    else
        moveTowards(u, u.x + fw * 160, u.laneY, dt)
    end
end

-- ───────── v0.20 펫이 전장에 함께 (1~9단계: 역할 따라 동행 · 10단계: 직접 참전) ─────────
local PET_ROLE_FX = { mole = "heal", boar = "dust", owl = "heal", fox = "heal", turtle = "heal" }

-- v0.24.0 영웅 전용 유닛 생산 간격 (없으면 기본값)
local function exIv(t, default)
    local e = HeroRoster.EX_BY_ID[t]
    if e and e.iv then return e.iv end
    return default
end

local function updateBuildings(slots, team, dt)
    local st = getTeamState(team)
    local fy = fwdY(team)

    -- v0.20 건물 자리를 모두 채우면 영웅 등장 가능 (한 번 열리면 유지) · v0.30 카드 대전에는 영웅 없음

    -- 생산 라인 1개: 정원 미만이면 타이머 진행 → 건물 전방(아군 위 / 적군 아래)에서 출격
    local function produce(slot, timerKey, intervalKey, alive, cap, unitType, iv, xOff)
        local pm = st.prodMult[unitType]   -- v0.16 유닛 레벨 보너스: 생산 속도
        if pm then iv = iv * pm end
        if team == "blue" then iv = iv / (1 + HB().prodSpeedPct / 100) end
        iv = iv * PROD_SLOW / (1 + st.prodBoost / 100)
        if alive < cap then
            slot[intervalKey] = iv
            slot[timerKey] = (slot[timerKey] or 0) + dt
            if slot[timerKey] >= iv then
                slot[timerKey] = 0
                spawnUnit(team, unitType, slot.x + fy * 46, slot.y + (xOff or 0) + math.random(-8, 8), slot)
            end
            return true
        end
        slot[timerKey] = 0
        return false
    end

    for _, slot in ipairs(slots) do
        slot.isProducing = false
        slot.isProducingKnight = false
        slot.isProducingArcher = false
        if slot.building and slot.hp > 0 and not slot.clash then   -- v0.30 카드로 놓은 건물은 clashUpdate가 생산
            if slot.building == "mage_tower" then
                if World.spawnEnabled and st.hasBarracks then
                    slot.isProducing = produce(slot, "spawnTimer", "spawnInterval", countAliveUnitsForSlotAndType(slot, st.mageClass), st.mageCap, st.mageClass, exIv(st.mageClass, 3.0))
                end
            elseif slot.building == "griffin_nest" then
                if World.spawnEnabled and st.hasBarracks then
                    slot.isProducing = produce(slot, "spawnTimer", "spawnInterval", countAliveLine(slot, "griffin"), st.griffinCap, st.griffinClass, exIv(st.griffinClass, (st.griffinClass == "SkyKnight") and 4.4 or 3.6))
                end
            elseif slot.building == "archery" then
                if World.spawnEnabled and st.hasBarracks then
                    slot.isProducing = produce(slot, "spawnTimer", "spawnInterval", countAliveUnitsForSlotAndType(slot, st.archerClass), st.archerCap, st.archerClass, exIv(st.archerClass, 3.0))
                end
            elseif slot.building == "barracks" then
                if World.spawnEnabled then
                    -- 전사 라인 (Knight / Swordsman / Berserker) · 창병 라인 (Lancer / Horseman) 동시 생산
                    slot.isProducingKnight = produce(slot, "knightSpawnTimer", "knightSpawnInterval", countAliveLine(slot, "warrior"), st.knightCap, st.warriorClass, exIv(st.warriorClass, 3.0), -14)
                    if st.lancerUnlocked then
                        slot.isProducingArcher = produce(slot, "archerSpawnTimer", "archerSpawnInterval", countAliveLine(slot, "lancer"), st.lancerCap, st.lancerClass, exIv(st.lancerClass, (st.lancerClass == "Horseman") and 4.0 or 3.2), 14)
                    else
                        slot.archerSpawnTimer = 0
                    end
                    slot.isProducing = slot.isProducingKnight or slot.isProducingArcher
                end
            elseif slot.building == "defense_tower" then
                slot.spawnInterval = 1.0 * (World.ATK_INTERVAL_MULT or 1)
                slot.spawnTimer = slot.spawnTimer + dt
                if slot.spawnTimer >= slot.spawnInterval then
                    local bestEnemy, bestDist = nil, 250
                    if BuildingUp.level(Account, "defense_tower") >= 4 then bestDist = 300 end   -- v0.43.0 4단계 방어탑 사거리 +20%
                    for _, u in ipairs(World.units) do
                        if u.team ~= team and u.hp > 0 then
                            local d = distBetween(slot.x, slot.y, u.x, u.y)
                            if d <= bestDist then bestDist = d; bestEnemy = u end
                        end
                    end
                    for _, w in ipairs(World.workers) do
                        if w.team ~= team and isWorkerAttackable(w) then
                            local d = distBetween(slot.x, slot.y, w.x, w.y)
                            if d <= bestDist then bestDist = d; bestEnemy = w end
                        end
                    end
                    if bestEnemy then
                        slot.spawnTimer = 0
                        local towerDmg = 34 + ((team == "red") and math.min(30, getEnemyTier() * 2) or 0)
                        if team == "red" then towerDmg = math.floor(towerDmg * BuildingUp.mult(BuildingUp.level(Account, "defense_tower")) + 0.5) end   -- 상대도 같은 단계
                        if team == "blue" then
                            local _, tAtk = ArmyUI.buildingMult(Account, "defense_tower")
                            towerDmg = math.floor(towerDmg * tAtk * (1 + (MetaSys.getPetBonuses(Account).bldAtkPct + HB().towerAtkPct) / 100) + 0.5)
                        end
                        local dealtT = math.max(6, towerDmg - (bestEnemy.def or 0))
                        bestEnemy.hp = bestEnemy.hp - dealtT
                        onHit({ x = slot.x, y = slot.y, range = 250 }, bestEnemy, dealtT, "unit")
                        spawnProjectile("arrow", slot.x, slot.y - 40, bestEnemy.x, bestEnemy.y - 8, 0.22); SFX.play("bow")
                    end
                end
            end
        end
    end

    -- v0.18 캐슬 화살 공격 (방어 타워보다 조금 강함)
    do
        local basePos = (team == "blue") and World.blueBasePos or World.redBasePos
        local hpKey = (team == "blue") and "blueBaseHp" or "redBaseHp"
        st.castleTimer = (st.castleTimer or 0) + dt
        local iv = 1.0 * (World.ATK_INTERVAL_MULT or 1)
        if basePos and (World[hpKey] or 0) > 0 and st.castleTimer >= iv then
            local bestEnemy, bestDist = nil, World.CASTLE_RANGE or 260
            for _, u in ipairs(World.units) do
                if u.team ~= team and u.hp > 0 then
                    local d = distBetween(basePos.x, basePos.y, u.x, u.y)
                    if d <= bestDist then bestDist = d; bestEnemy = u end
                end
            end
            for _, w in ipairs(World.workers) do
                if w.team ~= team and isWorkerAttackable(w) then
                    local d = distBetween(basePos.x, basePos.y, w.x, w.y)
                    if d <= bestDist then bestDist = d; bestEnemy = w end
                end
            end
            if bestEnemy then
                st.castleTimer = 0
                local cDmg = 38 + ((team == "red") and math.min(30, getEnemyTier() * 2) or 0)
                if team == "red" then cDmg = math.floor(cDmg * BuildingUp.mult(BuildingUp.level(Account, "castle")) + 0.5) end   -- 상대도 같은 단계
                if team == "blue" then
                    local _, cAtk = ArmyUI.buildingMult(Account, "castle")
                    cDmg = math.floor(cDmg * cAtk * (1 + (MetaSys.getPetBonuses(Account).bldAtkPct + HB().towerAtkPct) / 100) + 0.5)
                end
                local dealtC = math.max(6, cDmg - (bestEnemy.def or 0))
                bestEnemy.hp = bestEnemy.hp - dealtC
                onHit({ x = basePos.x, y = basePos.y, range = 260 }, bestEnemy, dealtC, "unit")
                spawnProjectile("arrow", basePos.x, basePos.y - 70, bestEnemy.x, bestEnemy.y - 8, 0.24); SFX.play("bow")
                -- v0.43.0 4단계 벽돌 성: 화살 2발 (가까운 다른 적에게 한 발 더)
                if BuildingUp.level(Account, "castle") >= 4 then
                    for _, u in ipairs(World.units) do
                        if u ~= bestEnemy and u.team ~= team and u.hp > 0 and distBetween(basePos.x, basePos.y, u.x, u.y) <= (World.CASTLE_RANGE or 260) then
                            local d2 = math.max(6, cDmg - (u.def or 0))
                            u.hp = u.hp - d2
                            onHit({ x = basePos.x, y = basePos.y, range = 260 }, u, d2, "unit")
                            spawnProjectile("arrow", basePos.x + 12, basePos.y - 70, u.x, u.y - 8, 0.24)
                            break
                        end
                    end
                end
            end
        end
    end


    -- 특수 유닛(성직자 · 공성 투석기): 해금 시 본성 전방에서 자동 생산 (v0.18: 병영이 있어야 생산)
    if World.spawnEnabled and st.hasBarracks then
        local basePos = (team == "blue") and World.blueBasePos or World.redBasePos
        local spList = {
            { flag = st.special1Unlocked, tKey = "special1Timer", uType = "Special1", cap = st.special1Cap, iv = 4.2 },
            { flag = st.special2Unlocked, tKey = "special2Timer", uType = "Special2", cap = st.special2Cap, iv = 4.8 }
        }
        for _, sp in ipairs(spList) do
            if sp.flag then
                local alive = 0
                for _, u in ipairs(World.units) do
                    if u.team == team and u.type == sp.uType and u.hp > 0 then alive = alive + 1 end
                end
                if alive < sp.cap then
                    st[sp.tKey] = (st[sp.tKey] or 0) + dt
                    local spm = st.prodMult[sp.uType] or 1
                    if st[sp.tKey] >= sp.iv * spm * PROD_SLOW / (1 + st.prodBoost / 100) then
                        st[sp.tKey] = 0
                        spawnUnit(team, sp.uType, basePos.x + fy * 120, basePos.y + math.random(-48, 48), nil)
                    end
                else
                    st[sp.tKey] = 0
                end
            end
        end
    end

    -- [왕의 돌격] 재사용 대기
    if st.kingChargeTimer > 0 then st.kingChargeTimer = math.max(0, st.kingChargeTimer - dt) end
end

local function cleanupDestroyedBuildings(slots, team)
    local st = getTeamState(team)
    for i = #slots, 1, -1 do
        local sl = slots[i]
        if sl.cardBld and sl.expired then
            -- v0.40.0 수명이 다한 카드 건물: 조용히 사라짐 (연기만)
            spawnSpriteFx("explosion_small", sl.x, sl.y - 10, 1.0, 0.5)
            table.remove(slots, i)
        elseif sl.cardBld and sl.hp <= 0 and sl.building ~= "defense_tower" then
            -- v0.40.0 부서진 병영
            Haptics.play((team == "red") and "towerDown" or "myTowerDown")   -- v0.42.0 건물이 무너지면 늘 진동
            PxFx.spawn("boom", sl.x, sl.y + 10, 0.9)
            SFX.play("boom")
            World.shake = math.max(World.shake or 0, 10)
            World.hitstop = 0.07
            table.remove(slots, i)
        elseif sl.building and sl.hp <= 0 then
            Haptics.play((team == "red") and "towerDown" or "myTowerDown")   -- v0.42.0 건물이 무너지면 늘 진동
            spawnPopup(sl.x, sl.y - 30, "건물 파괴!", team == "blue" and { 0.98, 0.35, 0.30 } or { 0.56, 0.87, 0.95 })
            SFX.play("boom")
            PxFx.spawn("boom", sl.x, sl.y + 14, 1.05)
            World.shake = math.max(World.shake or 0, 14)
            World.hitstop = 0.1
            World.flashT = 0.12
            if team == "blue" then UI.pendingChoices = nil end
            if sl.building == "barracks" then
                st.hasBarracks = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
                sl.knightSpawnTimer = 0; sl.archerSpawnTimer = 0; sl.isProducingKnight = false; sl.isProducingArcher = false
            elseif sl.building == "griffin_nest" then
                st.hasGriffinNest = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
            elseif sl.building == "royal_guard_post" then
                st.hasRoyalGuardPost = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
            elseif sl.building == "gm_tower" then
                st.hasGrandMasterTower = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
            elseif sl.building == "mage_tower" then
                st.hasMageTower = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
            elseif sl.building == "archery" then
                st.hasArchery = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
            elseif sl.building == "defense_tower" then
                st.hasDefenseTower = false
                table.remove(slots, i)
            end
        end
    end
end


-- ───────── v0.20.2 튜토리얼 (처음 하는 사람용, Account.tutDone 이면 안 나옴) ─────────
-- kind: "tap" = 화면을 누르면 다음 (전투는 잠깐 멈춤) · "act" = 표시한 곳을 직접 눌러야 다음
Tut = {}
local function tutSkillRect()
    -- v0.25 세로 전투: 오른쪽 세로 스킬 칸 전체
    local x1, y1 = deckSlotPos(1)
    local x3, y3 = deckSlotPos(3)
    return { x = x1 - 54, y = y1 - 84, w = 108, h = (y3 - y1) + 154 }   -- 육각형 반지름 52 + 이름 · 충전 막대
end
local function tutNavRect(i)
    return { x = (i - 1) * 144 + 4, y = LobbyUI.NAV_Y - 70, w = 136, h = 1280 - LobbyUI.NAV_Y + 66 }
end
Tut.STEPS = {
    -- v0.41.0 새 규칙(덱 12장 · 마나 · 카드 끌어 놓기 · 성 부수기 3분)에 맞춘 튜토리얼
    { scene = "lobby", kind = "act", text = "환영해요, 영주님!\n[전투]를 눌러 첫 전투를 시작해요.",
      rect = function() return UI.deployBtn end,
      done = function() return UI.matching ~= nil or World.gamePhase ~= "title" end },
    { scene = "battle", kind = "tap", title = "마나", text = "보라색 마나가 계속 차올라요 (최대 10).\n카드를 낼 때마다 마나를 써요.",
      rect = function() return MANA_PANEL end },
    { scene = "battle", kind = "tap", title = "손패 (덱 11장)", text = "옆으로 밀면 카드가 돌아가요.\n카드를 위로 끌어 우리 진영에 놓으면 나와요.",
      rect = function() return { x = 0, y = BattleH - World.VIEW_BOTTOM, w = 720, h = World.VIEW_BOTTOM } end },
    { scene = "battle", kind = "tap", title = "방어탑 · 우두머리", text = "방어탑과 우두머리 유닛(1회용 리본)도\n한 판에 한 번만 낼 수 있어요." },
    { scene = "battle", kind = "tap", title = "마법 카드 (1회용)", text = "마법 3장은 한 번 쓰면 사라져요.\n운석 · 저주처럼 자리를 고르거나, 강화처럼 바로 걸려요." },
    { scene = "battle", kind = "tap", title = "승리 조건", text = "상대 성을 무너뜨리면 승리!\n3분이 지나면 성 체력이 더 남은 쪽이 이겨요.",
      rect = function() return { x = 560, y = 8, w = 152, h = 96 } end },
    { scene = "battle", kind = "tap", title = "자동 전투", text = "어려우면 [AUTO]를 켜 보세요.\n카드를 알아서 내 줘요.",
      rect = function() local ab = UI.autoBattleBtn; return { x = ab.x, y = ab.y, w = ab.w, h = ab.h } end },
    -- ── 첫 판이 끝난 뒤: 로비 안내 ──
    { scene = "lobby", kind = "tap", title = "첫 전투 수고했어요!", text = "이제 군대를 키우는 방법을 알려 드릴게요.\n(오른쪽 위 [건너뛰기]로 언제든 끝낼 수 있어요)" },
    { scene = "lobby", kind = "tap", title = "컬렉션", rect = function() return tutNavRect(2) end,
      text = "유닛 카드와 골드로 카드 레벨을 올려요.\n레벨이 차면 [전직]으로 그림과 등급이 바뀌어요." },
    { scene = "lobby", kind = "tap", title = "전투 덱 11장", rect = function() return LobbyHud.R.deck end,
      text = "유닛 8장 · 스킬 2장 · 방어탑 1장을 넣어야\n전투를 시작할 수 있어요." },
    { scene = "lobby", kind = "tap", title = "보물 상자", rect = function() local c = UI.introChestBtn; return { x = c.x, y = c.y, w = c.w, h = c.h + 26 } end,
      text = "승리하면 보물 상자를 받아요.\n카드 · 골드가 들어 있어요. 눌러서 열어요!" },
    { scene = "lobby", kind = "tap", title = "상점 · 퀘스트 · 소셜", rect = function() return { x = 4, y = LobbyUI.NAV_Y - 70, w = 712, h = 1280 - LobbyUI.NAV_Y + 66 } end,
      text = "상점에서 상품을 사고, 퀘스트로 보상을 받고,\n소셜에서 순위를 확인해요." },
    { scene = "lobby", kind = "tap", title = "준비 끝!", rect = function() return UI.settingsBtn end,
      text = "도움말(?)을 누르면 튜토리얼을 다시 볼 수 있어요.\n이제 마음껏 즐겨 보세요, 영주님!" }
}
function Tut.cur()
    if Account.tutDone then return nil end
    local i = Account.tutStep or 1
    local st = Tut.STEPS[i]
    if not st then Account.tutDone = true; return nil end
    local inBattle = (World.gamePhase == "prep" or World.gamePhase == "battle")
    if st.scene == "battle" and not inBattle then return nil end
    if st.scene == "lobby" and (World.gamePhase ~= "title" or UI.matching or StudioSplash.active() or LobbyUI.splashActive() or MetaSys.isOpen() or HeroInv.isOpen() or ArmyUI.isOpen() or DeckView.isOpen()) then return nil end
    return st, i
end
function Tut.next()
    Account.tutStep = (Account.tutStep or 1) + 1
    Tut.shownT = love.timer.getTime()
    if Account.tutStep > #Tut.STEPS then Account.tutDone = true end
    SaveSystem.save(Account)
end
-- 도움말(?) 버튼: 튜토리얼을 처음부터 순서대로 다시
function Tut.restart()
    Account.tutDone = false
    Account.tutStep = 1
    Account.tutSeen = true
    Tut.shownT = love.timer.getTime()
    SaveSystem.save(Account)
end
function Tut.skip()
    Account.tutDone = true
    SaveSystem.save(Account)
end
function Tut.update()
    if Account.tutDone then return end
    local st = Tut.STEPS[Account.tutStep or 1]
    if st and st.kind == "act" and st.done and st.done() then Tut.next() end
end
-- 전투를 잠깐 멈출지 (설명을 읽는 동안)
function Tut.freeze()
    local st = Tut.cur()
    return st ~= nil and st.kind == "tap" and st.scene == "battle"
end
local TUT_SKIP = { w = 170, h = 56 }
local function tutSkipRect(W)
    if World.gamePhase ~= "title" then return W - TUT_SKIP.w - 10, 118 end   -- v0.25 세로 전투: 위 정보 막대 바로 아래 오른쪽
    if W <= 720 then return W - TUT_SKIP.w - 112, 92 end   -- v0.21.4 로비: 설정(톱니) 버튼을 가리지 않게 왼쪽으로
    return W - TUT_SKIP.w - 16, 92
end
-- 눌림 처리 (가상 좌표). true면 이 눌림은 튜토리얼이 씀
function Tut.mousepressed(vx, vy, W)
    local st = Tut.cur()
    if not st then return false end
    local sx, sy = tutSkipRect(W)
    if vx >= sx and vx <= sx + TUT_SKIP.w and vy >= sy and vy <= sy + TUT_SKIP.h then
        Tut.skip(); SFX.play("click"); return true
    end
    if st.kind == "tap" then
        if love.timer.getTime() - (Tut.shownT or 0) > 0.4 then Tut.next(); SFX.play("click") end
        return true
    end
    return false
end
function Tut.draw(W, H)
    local st = Tut.cur()
    if not st then return end
    if not Account.tutSeen then Account.tutSeen = true; SaveSystem.markDirty() end
    if not Tut.shownT then Tut.shownT = love.timer.getTime() end
    local t = love.timer.getTime()
    local r = st.rect and st.rect() or nil
    -- 어둡게 + 강조 구멍
    if st.kind == "tap" or r then
        love.graphics.setColor(0, 0, 0, (st.kind == "tap") and 0.55 or 0.35)
        if r then
            local pad = 10
            local x1, y1, x2, y2 = r.x - pad, r.y - pad, r.x + r.w + pad, r.y + r.h + pad
            love.graphics.rectangle("fill", 0, 0, W, math.max(0, y1))
            love.graphics.rectangle("fill", 0, y2, W, H - y2)
            love.graphics.rectangle("fill", 0, y1, math.max(0, x1), y2 - y1)
            love.graphics.rectangle("fill", x2, y1, W - x2, y2 - y1)
            local pulse = 0.5 + 0.5 * math.sin(t * 5)
            love.graphics.setColor(1.00, 0.84, 0.35, 0.6 + 0.4 * pulse)
            love.graphics.setLineWidth(4); love.graphics.rectangle("line", x1, y1, x2 - x1, y2 - y1, 14); love.graphics.setLineWidth(1)
            -- 손가락 화살표
            if st.kind == "act" then
                local ax, ay = (x1 + x2) / 2, y1 - 18 - pulse * 10
                love.graphics.setColor(1.00, 0.88, 0.39)
                love.graphics.polygon("fill", ax - 16, ay - 24, ax + 16, ay - 24, ax, ay)
            end
        else
            love.graphics.rectangle("fill", 0, 0, W, H)
        end
    end
    -- 말풍선 (강조 영역과 겹치지 않게 위/아래) — v0.21: 글씨 크게 · 제목 줄
    local TS, HS = 1.28, 1.5
    local bw = math.min(W - 30, 700)
    local font = love.graphics.getFont()
    local fh = font:getHeight()
    local tw = bw - 150
    local _, lines = font:getWrap(st.text, tw / TS)
    local titleH = st.title and (fh * HS + 10) or 0
    local bh = math.max(130, titleH + #lines * fh * TS + 70)
    local bx = (W - bw) / 2
    local by = H * 0.28
    if st.top then by = (World.gamePhase ~= "title") and 182 or 96 end   -- v0.25 세로 전투: 건너뛰기 버튼 아래 · 카드 제목 위
    if r and not st.top then
        if r.y + r.h / 2 > H / 2 then by = math.max(90, r.y - bh - 60) else by = math.min(H - bh - 20, r.y + r.h + 40) end
    end
    UI.drawPanel(bx, by, bw, bh, 16, { 0.10, 0.08, 0.06, 0.97 }, { 1.0, 0.82, 0.32, 1 }, 3)
    LobbyUI.drawHeroFace(Account, Account.selectedHeroId, teamColor("blue"), bx + 16, by + 20, 100, { 1.00, 0.84, 0.35 }, 1.0)
    local ty = by + 18
    if st.title then
        love.graphics.setColor(0.38, 0.22, 0.11)
        love.graphics.print(st.title, bx + 132 + 2, ty + 2, 0, HS, HS)
        love.graphics.setColor(1.00, 0.84, 0.36)
        love.graphics.print(st.title, bx + 132, ty, 0, HS, HS)
        ty = ty + titleH
    end
    love.graphics.setColor(1.00, 0.96, 0.87)
    love.graphics.printf(st.text, bx + 132, ty, tw / TS, "left", 0, TS, TS)
    if st.kind == "tap" then
        love.graphics.setColor(1.00, 0.84, 0.37, 0.6 + 0.4 * math.sin(t * 4))
        love.graphics.printf("화면을 눌러 계속 ▶", bx, by + bh - 36, (bw - 24) / 1.05, "right", 0, 1.05, 1.05)
    end
    -- 단계 · 건너뛰기
    local sx, sy = tutSkipRect(W)
    UI.drawButton(sx, sy, TUT_SKIP.w, TUT_SKIP.h, "건너뛰기", { 0.25, 0.22, 0.30 }, { 1, 1, 1 }, false, false, 10, 1.15)
    local _, idx = Tut.cur()
    love.graphics.setColor(0, 0, 0, 0.55)
    love.graphics.rectangle("fill", sx - 232, sy + 8, 224, 40, 10)
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.printf("튜토리얼 " .. idx .. " / " .. #Tut.STEPS, sx - 232, sy + 16, 224 / 1.1, "center", 0, 1.1, 1.1)
end

-- v0.20.2 테스트 기간: 골드 · 보석 무제한 (출시 전 false로)
local TEST_UNLIMITED = true
local TEST_UNLIMITED_AMOUNT = 9999999
local function testUnlimitedTick()
    if not TEST_UNLIMITED then return end
    if (Account.gold or 0) < TEST_UNLIMITED_AMOUNT then Account.gold = TEST_UNLIMITED_AMOUNT end
    if (Account.gems or 0) < TEST_UNLIMITED_AMOUNT then Account.gems = TEST_UNLIMITED_AMOUNT end
    -- 합성 확인용 부적 (한 번만): 같은 종류 · 같은 등급 3개씩
    if not Account.testTalismansV202 and Account.inventory then
        Account.testTalismansV202 = true
        for _, k in ipairs({ "t_atk", "t_hp", "t_crit", "t_gold" }) do
            for _ = 1, 3 do table.insert(Account.inventory, HeroInv.createItem(k, "common", 1)) end
        end
        for _ = 1, 3 do table.insert(Account.inventory, HeroInv.createItem("t_tower", "rare", 4)) end
        for _ = 1, 3 do table.insert(Account.inventory, HeroInv.createItem("t_all", "unique", 5)) end
    end
end

function love.update(rawDt)
    LobbyUI.account = Account   -- v0.41.0 (저장을 불러오면 표가 바뀔 수 있어 매 프레임 맞춤)
    rawDt = math.min(rawDt, 0.1) -- 프레임 급락(창 이동·백그라운드 복귀) 시 순간이동 방지
    -- v0.38.3 진동: 설정 따르기 · 예약된 진동 울리기 · 전투 중 내 탑 · 성이 맞으면 짧게
    Haptics.on = (Account.vibrateOn ~= false)
    Haptics.update()
    if World.gamePhase == "prep" or World.gamePhase == "battle" then
        local tot = World.blueBaseHp or 0
        for _, sl in ipairs(World.blueSlots or {}) do
            if sl.crownTower and sl.hp > 0 then tot = tot + sl.hp end
        end
        Haptics.watchHp(tot)
    else
        Haptics.resetWatch()
    end
    testUnlimitedTick()
    Tut.update()
    HeroInv.update(rawDt)
    MetaSys.update(rawDt)
    SaveSystem.update(Account, rawDt)
    LobbyUI.update(rawDt, Account)
    LobbyUI.updateResult(rawDt)
    if ArmyUI.isOpen() then ArmyUI.update(rawDt) end
    -- v0.15 배경음악: 로비 = 인트로 · 매칭 = 로딩 · 전투 = 전투 · 결과 화면 = 끔
    do
        local ph = World.gamePhase
        local want = nil
        if ph == "title" then
            if UI.matching then want = "loading" else want = "intro" end
            -- v0.24.1 인트로 영상이 나오는 동안은 영상 음악·음향
            if LobbyUI.isIntro and LobbyUI.splashActive() then want = "intro_cine" end
            -- v0.26.0 회사 로고 영상이 먼저 나오는 동안은 로고 소리
            if StudioSplash.active() then want = "studio_logo" end
        elseif ph == "prep" or ph == "battle" or ph == "dying" then
            want = "battle"
        end
        SFX.setMusic(want)
        if UI.vsVideo and not UI.matching then UI.vsVideo:pause() end
        SFX.updateMusic(rawDt, Account.musicVol or 0.7)
    end
    if LobbyUI.colorDirty then
        LobbyUI.colorDirty = false
        refreshTeamColors()
        SaveSystem.save(Account)
    end
    if LobbyUI.resetDirty then
        LobbyUI.resetDirty = false
        HeroInv.init(Account)
        MetaSys.init(Account)
        LobbyUI.init(Account)
        ArmyUI.init(Account)
        refreshTeamColors()
        SaveSystem.save(Account)
    end


    if UI.matching then updateMatching(rawDt) end
    if World.gamePhase == "title" or World.gamePhase == "gameover" then return end
    if World.paused and (World.gamePhase == "prep" or World.gamePhase == "battle") then return end
    if Tut.freeze() then return end   -- v0.20.2 튜토리얼 설명을 읽는 동안 전투 멈춤

    if World.gamePhase == "dying" then
        World.heroDeathAnim.timer = World.heroDeathAnim.timer + rawDt
        if World.heroDeathAnim.timer >= World.heroDeathAnim.duration then
            World.heroDeathAnim.active = false
            World.gamePhase = "gameover"
            if World.pendingResult then
                LobbyUI.openResult(World.pendingResult, World.opponent and World.opponent.name or "")
                World.pendingResult = nil
            end
        end
        return
    end

    Nav.budget = Nav.BUDGET_PER_FRAME
    obsGridPrepare()   -- v0.23.3 이번 프레임 이동 판정용 장애물 칸 (프레임 끝에서 끔)
    local speedMult = (not World.spawnEnabled) and 2.0 or 1.0
    local dt = rawDt * speedMult
    -- 타격감: 큰 타격 순간 아주 짧게 멈칫 (히트스톱) · 화면 흔들림 감쇠 · 피해 숫자
    if (World.hitstop or 0) > 0 then World.hitstop = World.hitstop - rawDt; dt = dt * 0.2 end
    World.hitCd = math.max(0, (World.hitCd or 0) - rawDt)   -- v0.42.0 일반 타격 멈칫 쿨다운
    World.flashT = math.max(0, (World.flashT or 0) - rawDt)   -- v0.42.0 스킬 · 건물 폭발 화면 번쩍
    -- v0.43.0 강화 마법 시간 · 저주받은 땅
    if World.buff then
        for _, tb in pairs(World.buff) do
            for k, v in pairs(tb) do tb[k] = math.max(0, v - dt) end
        end
    end
    if World.curses then
        for i = #World.curses, 1, -1 do
            local c = World.curses[i]
            c.t = c.t - dt
            c.tick = c.tick - dt
            if c.tick <= 0 then
                c.tick = 0.5
                for _, u in ipairs(World.units) do
                    if u.team ~= c.team and u.hp > 0 then
                        local dx, dy = u.x - c.x, u.y - c.y
                        if dx * dx + dy * dy <= c.r * c.r then
                            u.hp = u.hp - 7
                            applySlow(u, 0.8, 0.6)
                        end
                    end
                end
            end
            if c.t <= 0 then table.remove(World.curses, i) end
        end
    end
    PxFx.update(dt)
    World.shake = math.max(0, (World.shake or 0) - rawDt * 28)
    -- v0.24.0 치명타 숫자는 조금 더 오래 (1초)
    for i = #World.dmgNums, 1, -1 do
        local d = World.dmgNums[i]
        d.t = d.t + rawDt
        if d.t > (d.crit and 1.0 or 0.8) then table.remove(World.dmgNums, i) end
    end
    updateCritFx(rawDt)
    for _, hu in ipairs(World.units) do if (hu.hitT or 0) > 0 then hu.hitT = hu.hitT - rawDt end end
    for _, sl in ipairs(World.blueSlots) do if (sl.hitT or 0) > 0 then sl.hitT = sl.hitT - rawDt end end
    for _, sl in ipairs(World.redSlots) do if (sl.hitT or 0) > 0 then sl.hitT = sl.hitT - rawDt end end
    if World.baseHitT then for k, v in pairs(World.baseHitT) do World.baseHitT[k] = math.max(0, v - rawDt) end end
    updateWeather(rawDt)

    if World.redExtraWorkerAt and (300 - World.gameTimer) >= World.redExtraWorkerAt and World.spawnEnabled then
        World.redExtraWorkerAt = nil
        for k = 1, RED_EXTRA_WORKERS do spawnWorker("red", 16 * k, 20 * k) end
    end
    if World.gameTimer > 0 then
        World.gameTimer = math.max(0, World.gameTimer - dt)
        if World.gameTimer <= 0 then
            clashResolveTime()   -- v0.30 2분 끝: 무너뜨린 탑 수 → 남은 체력 비율로 승패
        end
    end

    -- v0.13 스킬 덱 재사용 대기 · 자동 전투 시 자동 시전
    for k, v in pairs(World.deckCd or {}) do World.deckCd[k] = math.max(0, v - dt) end
    if World.skillTip then World.skillTip.t = World.skillTip.t - rawDt; if World.skillTip.t <= 0 then World.skillTip = nil end end
    if UI.autoBattle and (World.gamePhase == "battle" or World.gamePhase == "prep") then   -- v0.21.4 5분 동안도 자동 시전
        World.autoSkillT = (World.autoSkillT or 0) - dt
        if World.autoSkillT <= 0 then
            World.autoSkillT = 1.5
            for _, sid in ipairs(World.deck or {}) do
                local sd = ArmyUI.skillById(sid)
                if sd and sd.cd > 0 and (World.deckCd[sid] or 0) <= 0 then
                    local _, cnt = enemyCluster("blue", 120)
                    if cnt >= 3 then castDeckSkill("blue", sid); break end
                end
            end
        end
    end
    -- 이모트 말풍선 · 상대 반응
    if World.myEmote then World.myEmote.t = World.myEmote.t - rawDt; if World.myEmote.t <= 0 then World.myEmote = nil end end
    if World.oppEmote then
        World.oppEmote.t = World.oppEmote.t - rawDt
        if World.oppEmote.t <= 0 then World.oppEmote = nil end
    end

    clashUpdate(dt)   -- v0.30 마나 · 적(자동 전투면 아군도) 카드 내기

    updateBuildings(World.blueSlots, "blue", dt); updateBuildings(World.redSlots, "red", dt)
    autoKingCharge("red")
    if UI.autoBattle then autoKingCharge("blue") end
    if UI.drawBanner.timer > 0 then UI.drawBanner.timer = UI.drawBanner.timer - rawDt end

    hero.isMoving = false
    if not World.HERO_FIXED and not anyModalOpen() then
        local hMoveX, hMoveY = 0, 0
        if love.keyboard.isDown("right", "d") then hMoveX = 1; hero.facing = 1; hero.isMoving = true
        elseif love.keyboard.isDown("left", "a") then hMoveX = -1; hero.facing = -1; hero.isMoving = true end
        if love.keyboard.isDown("down", "s") then hMoveY = 1; hero.isMoving = true
        elseif love.keyboard.isDown("up", "w") then hMoveY = -1; hero.isMoving = true end
        if hMoveX ~= 0 or hMoveY ~= 0 then
            hero.moveTarget = nil
            local len = math.sqrt(hMoveX * hMoveX + hMoveY * hMoveY)
            local hMult = getTerrainSpeedMult(hero.x, hero.y)
            local hSpd = math.max(20, hero.speed * hMult)
            local nx = hero.x + (hMoveX / len) * hSpd * dt
            local ny = hero.y + (hMoveY / len) * hSpd * dt
            if not isBlockedByObstacle(nx, ny, 14) then
                hero.x, hero.y = nx, ny
            elseif not isBlockedByObstacle(nx, hero.y, 14) then
                hero.x = nx
            elseif not isBlockedByObstacle(hero.x, ny, 14) then
                hero.y = ny
            end
        elseif hero.moveTarget then
            -- 탭 이동 (모바일): 목표 지점까지 이동 후 정지
            if moveTowards(hero, hero.moveTarget.x, hero.moveTarget.y, dt) then
                hero.moveTarget = nil
            else
                hero.isMoving = true
            end
        elseif UI.autoBattle then
            -- 아군 자동 전투 ON 시 영웅이 아군 전선 후방 지원 위치로 자동 이동
            local frontX, frontY = 500, 400
            local foundBlue = false
            for _, u in ipairs(World.units) do
                if u.team == "blue" and u.hp > 0 then
                    if not foundBlue or u.x > frontX then
                        frontX, frontY = u.x, u.y
                        foundBlue = true
                    end
                end
            end
            local goalX = foundBlue and math.max(240, math.min(World.mapW - 240, frontX - 95)) or 500
            local goalY = foundBlue and math.max(180, math.min(World.mapH - 160, frontY)) or 400
            if distBetween(hero.x, hero.y, goalX, goalY) > 22 then
                moveTowards(hero, goalX, goalY, dt)
                hero.isMoving = true
            end
        end
    end

    hero.x = math.max(40, math.min(World.mapW - 40, hero.x))
    hero.y = math.max(120, math.min(World.mapH - 95, hero.y))

    if hero.isMoving and not World.isDragging then
        local targetCamX = math.max(0, math.min(World.mapW - World.winW, hero.x - World.winW / 2))
        World.camX = World.camX + (targetCamX - World.camX) * math.min(1, rawDt * 8)
    end

    if hero.isMoving and #Assets.frames > 0 then
        Assets.animTimer = Assets.animTimer + dt
        if Assets.animTimer >= 0.09 then Assets.animTimer = 0; Assets.currentFrame = Assets.currentFrame % #Assets.frames + 1 end
    else
        Assets.currentFrame = 1
    end

    if hero.skillTimer > 0 then hero.skillTimer = math.max(0, hero.skillTimer - dt) end
    if hero.castTimer and hero.castTimer > 0 then hero.castTimer = hero.castTimer - dt end
    if redHero.castTimer and redHero.castTimer > 0 then redHero.castTimer = redHero.castTimer - dt end
    Assets.idleTimer = (Assets.idleTimer or 0) + rawDt
    updateBlueAutoBattle(dt)
    updateRedHeroAutoMagic(dt)
    updateKingAutoSkill("blue")   -- v0.23.3 아군 영웅 자동 스킬 (수동 버튼 없음)
    if World.heroShouts then   -- v0.23.3 영웅 외침 배너
        for i = #World.heroShouts, 1, -1 do
            World.heroShouts[i].t = World.heroShouts[i].t - rawDt
            if World.heroShouts[i].t <= 0 then table.remove(World.heroShouts, i) end
        end
    end

    for _, w in ipairs(World.workers) do
        if w.hp > 0 then
            if w.slowTimer > 0 then w.slowTimer = w.slowTimer - dt; if w.slowTimer <= 0 then w.slowFactor = nil end end
            if w.burnTimer > 0 and isWorkerAttackable(w) then w.burnTimer = w.burnTimer - dt; w.hp = math.max(1, w.hp - w.burnDmg * dt) end
            local basePos = (w.team == "blue") and World.blueBasePos or World.redBasePos
            local minePos = (w.team == "blue") and World.blueMinePos or World.redMinePos
            if w.state == "to_mine" then
                if moveTowards(w, minePos.x, minePos.y + 28, dt) then w.state = "mining"; w.mineTimer = 0 end
            elseif w.state == "mining" then
                w.mineTimer = w.mineTimer + dt
                if w.mineTimer >= w.mineDuration then w.carryGold = true; w.state = "to_base" end
            elseif w.state == "to_base" then
                if moveTowards(w, basePos.x, basePos.y - 25, dt) then
                    w.carryGold = false; w.state = "to_mine"
                    if w.team == "blue" then
                        local pbm = MetaSys.getPetBonuses(Account)
                        local gainG = math.floor((10 + pbm.mineGold + HB().mineGold) * (1 + (pbm.goldPct or 0) / 100) + 0.5)   -- v0.21 강아지 펫 골드 %
                        World.blueGold = World.blueGold + gainG
                        SFX.play("coin")
                        spawnPopup(basePos.x, basePos.y - 55, "+" .. gainG .. "G", { 1, 0.9, 0.2 })
                    else
                        local rg = World.tutorialMatch and 6 or (enemyBoostOn() and ENEMY_BOOST.mineGold or (newbieMatch() and (7 + math.floor(winCount() * 0.6)) or 10))
                        World.redGold = World.redGold + rg; spawnPopup(basePos.x, basePos.y - 55, "+" .. rg .. "G", { 1.00, 0.58, 0.43 })
                    end
                end
            end
            w.animTimer = w.animTimer + dt
            if w.animTimer >= 0.12 then w.animTimer = 0; w.frame = (w.frame % 6) + 1 end
        end
    end

    -- 오라 발산 유닛을 프레임당 한 번만 수집 (기존: 유닛마다 전체 순회)
    local auraEmitters = {}
    for _, a in ipairs(World.units) do
        if a.hp > 0 and (a.trait == "def_aura" or a.trait == "atk_aura" or a.trait == "king") then
            table.insert(auraEmitters, a)
        end
    end

    -- 재사용 버퍼 (매 프레임 테이블 생성 최소화)
    local inRange = {}

    -- v0.20 AI: 길별 집결 인원 (집결 지점 근처에 모인 아군 수)
    local gather = { blue = { 0, 0, 0 }, red = { 0, 0, 0 } }
    for _, a in ipairs(World.units) do
        if a.hp > 0 and a.lane > 0 and not a.isAir then
            local mb = (a.team == "blue") and World.blueBasePos or World.redBasePos
            local fw = (a.team == "blue") and 1 or -1
            if math.abs(a.x - (mb.x + fw * AI_RALLY_DX)) < 140 then
                gather[a.team][a.lane] = gather[a.team][a.lane] + 1
            end
        end
    end

    for _, u in ipairs(World.units) do
        if u.hp > 0 then
            if u.slowTimer > 0 then
                u.slowTimer = u.slowTimer - dt
                if u.slowTimer <= 0 then u.slowFactor = nil end
            end
            if u.burnTimer > 0 then u.burnTimer = u.burnTimer - dt; u.hp = u.hp - u.burnDmg * dt end
            if u.frenzyTimer and u.frenzyTimer > 0 then u.frenzyTimer = u.frenzyTimer - dt end
            if u.weakenTimer and u.weakenTimer > 0 then u.weakenTimer = u.weakenTimer - dt end
            if u.atkTimer > 0 then u.atkTimer = u.atkTimer - dt end
            if u.chargeCd > 0 then u.chargeCd = u.chargeCd - dt end
            if u.kiteT > 0 then u.kiteT = u.kiteT - dt end
            if u.elemFxT > 0 then u.elemFxT = u.elemFxT - dt end
            if u.regen > 0 and u.hp < u.maxHp then u.hp = math.min(u.maxHp, u.hp + u.regen * dt) end
            if u.movedT and u.movedT > 0 then u.movedT = u.movedT - dt end
            if u.atkAnimT and u.atkAnimT > 0 then u.atkAnimT = u.atkAnimT - dt end
            if u.castAnimT and u.castAnimT > 0 then u.castAnimT = u.castAnimT - dt end   -- v0.23.3 영웅 시전 동작
            if u.shoutT and u.shoutT > 0 then u.shoutT = u.shoutT - dt end               -- v0.23.3 영웅 외침 말풍선
            if u.riseT and u.riseT > 0 then u.riseT = u.riseT - dt end
            if u.lifeTimer then
                u.lifeTimer = u.lifeTimer - dt
                if u.lifeTimer <= 0 then u.hp = 0 end
            end

            -- 트리엔트 자가 체력 재생
            if u.trait == "treant" and u.hp < u.maxHp then
                u.hp = math.min(u.maxHp, u.hp + 6 * dt)
            end

            -- 주변 아군 오라 버프 집계 (방어 오라 / 공격 오라)
            local auraDefBonus, auraAtkMult = 0, 1.0
            local auraSpeedMult = 1.0
            u.auraColor = nil
            for _, ally in ipairs(auraEmitters) do
                if ally ~= u and ally.team == u.team and ally.hp > 0 and distBetween(u.x, u.y, ally.x, ally.y) <= ((ally.trait == "king") and 144 or 125) then
                    if ally.trait == "king" then
                        u.auraColor = ally.heroColor   -- v0.23.2 오라를 받는 유닛 표시
                        -- v0.22 영웅별 주변 효과
                        local ha = ally.heroAura or "king"
                        local isRanged = (u.range or 0) >= 100
                        if ha == "guard" then auraDefBonus = math.max(auraDefBonus, 5)
                        elseif ha == "arcane" then if isRanged then auraAtkMult = math.max(auraAtkMult, 1.25) end
                        elseif ha == "heal" then if u.hp < u.maxHp then u.hp = math.min(u.maxHp, u.hp + (4 + u.maxHp * 0.01) * dt) end
                        elseif ha == "fury" then if not isRanged then auraAtkMult = math.max(auraAtkMult, 1.20) end
                        elseif ha == "swift" then if isRanged then auraSpeedMult = 0.87 end
                                    else
                            auraDefBonus = math.max(auraDefBonus, 3)
                            auraAtkMult = math.max(auraAtkMult, 1.05)   -- v0.23.3 기본 영웅 오라 공격 +15% → +5%
                        end
                    elseif ally.trait == "def_aura" then auraDefBonus = math.max(auraDefBonus, 3)
                    else auraAtkMult = math.max(auraAtkMult, 1.15) end
                end
            end

            local slowCd = (u.slowTimer > 0) and (1 + (1 - (u.slowFactor or 0.55)) * 1.2) or 1.0
            local cdMult = slowCd * ((u.frenzyTimer and u.frenzyTimer > 0) and 0.72 or 1.0) * auraSpeedMult

            -- v0.24.0 성기사: 3초마다 주변(110) 아군 최대 4명 체력 회복 (공격과 따로 · 자기 포함)
            if u.healPulse then
                u.healPulseT = u.healPulseT - dt
                if u.healPulseT <= 0 then
                    u.healPulseT = 3.0
                    local nh = 0
                    for _, ally in ipairs(World.units) do
                        if ally.team == u.team and ally.hp > 0 and ally.hp < ally.maxHp and distBetween(u.x, u.y, ally.x, ally.y) <= 110 then
                            ally.hp = math.min(ally.maxHp, ally.hp + math.floor(u.healPulse * u.healMult + 0.5))
                            if #World.spriteFx < 70 then spawnSpriteFx("heal", ally.x, ally.y - 4, 0.25, 0.5) end
                            nh = nh + 1
                            if nh >= 4 then break end
                        end
                    end
                end
            end

            -- 성직자(힐러) / 수리 공병 지원 행동 우선 체크
            local didSupport = false
            if u.trait == "healer" and u.atkTimer <= 0 then
                local healed = 0
                for _, ally in ipairs(World.units) do
                    if ally ~= u and ally.team == u.team and ally.hp > 0 and ally.hp < ally.maxHp and distBetween(u.x, u.y, ally.x, ally.y) <= u.range + 20 then
                        ally.hp = math.min(ally.maxHp, ally.hp + math.floor(14 * u.healMult + 0.5))
                        table.insert(World.attackLines, { x1 = u.x, y1 = u.y - 6, x2 = ally.x, y2 = ally.y - 6, color = { 0.59, 0.91, 0.56 }, timer = 0.16 })
                        spawnSpriteFx("heal", ally.x, ally.y - 4, 0.3, 0.55)
                        healed = healed + 1
                        if healed >= u.areaTargets then break end
                    end
                end
                if healed > 0 then
                    u.atkTimer = u.atkSpeed * cdMult
                    startAttackAnim(u)
                    didSupport = true
                end
            elseif u.trait == "repair" and u.atkTimer <= 0 then
                local mySlots = (u.team == "blue") and World.blueSlots or World.redSlots
                for _, sl in ipairs(mySlots) do
                    if sl.building and sl.hp > 0 and sl.hp < sl.maxHp and distBetween(u.x, u.y, sl.x, sl.y) <= u.range + 50 then
                        sl.hp = math.min(sl.maxHp, sl.hp + 28)
                        table.insert(World.attackLines, { x1 = u.x, y1 = u.y - 6, x2 = sl.x, y2 = sl.y - 6, color = { 1.00, 0.86, 0.37 }, timer = 0.16 })
                        startAttackAnim(u, sl.x, sl.y)
                        u.atkTimer = u.atkSpeed * cdMult
                        didSupport = true
                        break
                    end
                end
                -- 본성 수리 (설명과 동일하게 동작)
                if not didSupport then
                    local myBase = (u.team == "blue") and World.blueBasePos or World.redBasePos
                    local baseKey = (u.team == "blue") and "blueBaseHp" or "redBaseHp"
                    if World[baseKey] < baseMax(u.team) and distBetween(u.x, u.y, myBase.x, myBase.y) <= u.range + 70 then
                        World[baseKey] = math.min(baseMax(u.team), World[baseKey] + 20)
                        table.insert(World.attackLines, { x1 = u.x, y1 = u.y - 6, x2 = myBase.x, y2 = myBase.y, color = { 1.00, 0.86, 0.37 }, timer = 0.16 })
                        u.atkTimer = u.atkSpeed * cdMult
                        didSupport = true
                    end
                end
            end

            -- v0.20 AI: 체력이 낮으면 잠깐 뒤로 빠짐 (광전사 · 펫 · 영웅 제외)
            if not didSupport and u.retreatT > 0 then
                u.retreatT = u.retreatT - dt
                -- v0.40.0 잠깐 한 걸음만 물러남 (예전: 내 성 앞까지 되돌아가서 판이 안 끝났음)
                local fw = (u.team == "blue") and 1 or -1
                moveTowards(u, u.retreatX or (u.x - fw * 110), u.laneY, dt)
                didSupport = true
            elseif not didSupport and not u.retreated and u.hp < u.maxHp * 0.25 and u.type ~= "Berserker" and u.type ~= "King"
                and string.sub(u.type, 1, 3) ~= "Pet" and not u.isSummon then
                u.retreated = true
                u.retreatT = 0.9
                u.retreatX = u.x - ((u.team == "blue") and 1 or -1) * 110
                didSupport = true
            end

            if not didSupport then
                -- 가장 가까운 목표 탐색 (정렬 없이 선형 탐색) + 공격 범위 내 후보만 수집
                local isAssassin = (u.trait == "assassin") or (AI_FLANKER[u.type] or false)
                local isSiege = (u.trait == "siege")
                local hitRange = u.range + 28
                local best, bestKey, bestDist = nil, math.huge, math.huge
                local nIn = 0
                -- v0.23.3 렉: 유닛마다 만들던 consider 함수(클로저)를 없애고 같은 계산을 바로 씀 (순서·결과 같음)
                local ux, uy, uteam = u.x, u.y, u.team
                local canAir = u.canHitAir

                for _, other in ipairs(World.units) do
                    if other.team ~= uteam and other.hp > 0 and (not other.isAir or canAir) then
                        local prio = 0
                        -- v0.24.0 전용 궁수·마법사 계열도 후방 원거리로 봄
                        if isAssassin and (BT(other.type) == "Archer" or BT(other.type) == "Mage" or other.type == "Special1") then
                            prio = -120 -- 후방 원거리/지원 유닛 우선 침투
                        end
                        local cdx, cdy = other.x - ux, other.y - uy
                        local d = math.sqrt(cdx * cdx + cdy * cdy)
                        if World.lanePath and other.maxHp then
                            -- v0.46.1 똑똑한 AI: 거의 쓰러진 적을 먼저 마무리 (최대 -70)
                            prio = prio - (1 - math.max(0, other.hp) / other.maxHp) * 70
                            -- 근접은 우리 궁수 · 마법사에게 붙은 적을 먼저 떼어냄
                            if (u.range or 0) < 90 and other.targetRef and other.targetRef.team == uteam and (other.targetRef.range or 0) >= 90 then prio = prio - 60 end
                        end
                        local key = d + prio
                        if key < bestKey then best = other; bestKey = key; bestDist = d end
                        if d <= hitRange then
                            nIn = nIn + 1
                            local slot = inRange[nIn]
                            if not slot then slot = {}; inRange[nIn] = slot end
                            slot.kind = "unit"; slot.obj = other; slot.dist = d; slot.sortKey = key
                        end
                    end
                end
                for _, ew in ipairs(World.workers) do
                    if ew.team ~= uteam and isWorkerAttackable(ew) then
                        local prio = isAssassin and -90 or 0
                        local cdx, cdy = ew.x - ux, ew.y - uy
                        local d = math.sqrt(cdx * cdx + cdy * cdy)
                        local key = d + prio
                        if key < bestKey then best = ew; bestKey = key; bestDist = d end
                        if d <= hitRange then
                            nIn = nIn + 1
                            local slot = inRange[nIn]
                            if not slot then slot = {}; inRange[nIn] = slot end
                            slot.kind = "worker"; slot.obj = ew; slot.dist = d; slot.sortKey = key
                        end
                    end
                end
                local enemySlots = (u.team == "blue") and World.redSlots or World.blueSlots
                for _, sl in ipairs(enemySlots) do
                    if sl.building and sl.hp > 0 then
                        local prio = isSiege and -80 or 0
                        local cdx, cdy = sl.x - ux, sl.y - uy
                        local d = math.sqrt(cdx * cdx + cdy * cdy)
                        local key = d + prio
                        if key < bestKey then best = sl; bestKey = key; bestDist = d end
                        if d <= hitRange then
                            nIn = nIn + 1
                            local slot = inRange[nIn]
                            if not slot then slot = {}; inRange[nIn] = slot end
                            slot.kind = "building"; slot.obj = sl; slot.dist = d; slot.sortKey = key
                        end
                    end
                end

                local enemyBase = (u.team == "blue") and World.redBasePos or World.blueBasePos
                local baseDist = distBetween(u.x, u.y, enemyBase.x, enemyBase.y)

                local atkMult = auraAtkMult
                if u.trait == "berserk" and u.hp <= u.maxHp * 0.5 then atkMult = atkMult * 1.45 end
                if u.weakenTimer and u.weakenTimer > 0 then atkMult = atkMult * 0.75 end
                if teamBuff(u.team, "drum") then atkMult = atkMult * 1.3 end   -- v0.43.0 전쟁의 북
                local effAtk = math.floor(u.atk * atkMult * (World.UNIT_ATK_MULT or 1) + 0.5)

                local aggro = AI_AGGRO_MELEE
                if u.range >= 90 then aggro = u.range + AI_AGGRO_RANGED_PLUS end
                -- v0.40.0 적 성이 가까우면(사거리 + 160 안) 사거리 밖 적은 쫓지 않고 성으로
                if World.lanePath then
                    -- v0.46.1 클래시 로얄식 목표 고정: 한번 때리기 시작한 적은 죽거나 멀어질 때까지 바꾸지 않음
                    local L = u.lockTarget
                    if L and L.hp and L.hp > 0 and L.team ~= u.team then
                        local dl = distBetween(u.x, u.y, L.x, L.y)
                        if dl <= u.range * 1.2 then best = L; bestDist = dl else u.lockTarget = nil end
                    else u.lockTarget = nil end
                end
                if ClashMode.on and best and bestDist > u.range and baseDist <= u.range + 160 then best = nil end
                if best and (bestDist <= u.range or (bestDist < baseDist and bestDist <= aggro)) then
                    -- v0.43.0 세로 전장 근접: 상대 옆(화면 좌우)으로 붙어 마주 보고 싸움 (위아래로 겹쳐 옆을 보던 것)
                    local meleeSide = World.viewRot and u.range < 70 and not u.isAir and best.type ~= nil and best.atkSpeed ~= nil and not best.isAir
                    local sideX, sideY = best.x, best.y
                    -- v0.45.0 두 유닛 모두 앞·뒷모습 그림이 있으면 화면 위아래로 마주 서서 싸움
                    local faceOff = meleeSide and hasVertArt(u) and hasVertArt(best)
                    if meleeSide and World.lanePath then
                        -- v0.46.1 도트 맵: 한 줄로 뭉치지 않고 목표 둘레(우리 쪽 반원) 5자리로 나눠 둘러쌈
                        u.ringSlot = u.ringSlot or (math.floor(u.bobOffset * 100) % 5 - 2)
                        local baseAng = (u.team == "blue") and math.pi or 0
                        local ang = baseAng + u.ringSlot * 0.6
                        local R = math.max(44, u.range * 0.95)
                        sideX, sideY = best.x + math.cos(ang) * R, best.y + math.sin(ang) * R
                        if isBlockedByObstacle(sideX, sideY, 12) then   -- 자리가 물 · 절벽이면 가까운 다른 자리 → 없으면 우리 쪽 정면
                            local found = false
                            for _, k in ipairs({ 0, -1, 1, -2, 2 }) do
                                local a2 = baseAng + k * 0.6
                                local qx, qy = best.x + math.cos(a2) * R, best.y + math.sin(a2) * R
                                if not isBlockedByObstacle(qx, qy, 12) then sideX, sideY = qx, qy; found = true; break end
                            end
                            if not found then sideX, sideY = u.x, u.y end
                        end
                    elseif faceOff then
                        local dir = (u.x <= best.x) and -1 or 1
                        sideX, sideY = best.x + dir * math.max(30, u.range * 0.85), best.y
                    elseif meleeSide then
                        local side = 1
                        if u.y < best.y then side = -1 end
                        sideX, sideY = best.x, best.y + side * math.max(30, u.range * 0.85)
                    end
                    if not u.spotted and best.atkSpeed then u.spotted = true; unitEmote(u, "excl", 1.0, true) end   -- v0.46.1 적 발견: !
                    u.targetRef = best
                    -- v0.46.1 똑똑한 AI: 원거리는 근접 적이 너무 붙으면 길을 따라 한 발 물러나서 쏨
                    if false and World.lanePath and (u.range or 0) >= 90 and best.range and best.range < 90 and bestDist < u.range * 0.45 and u.laneS and not u.isAir then   -- v0.46.1 클래시 로얄식: 원거리도 제자리에서 쏨
                        local fw = (u.team == "blue") and 1 or -1
                        local bx, by = lanePointAt(u.laneS - fw * 60)
                        if bx and not isBlockedByObstacle(bx, by, 12) then stepTowards(u, bx, by, dt * 0.9) end
                    end
                    if bestDist <= u.range * ((World.lanePath and u.lockTarget == best) and 1.2 or 1) then
                        u.engagedAt = love.timer.getTime()   -- v0.46.1 싸우는 중 (뒤 아군은 밀고 들어오지 않고 기다림)
                        if World.lanePath and best.atkSpeed then u.lockTarget = best end
                        if faceOff then
                            if math.abs(u.y - best.y) > 14 then stepTowards(u, sideX, sideY, dt * 0.7) end
                            World.faceBy(u, best.x - u.x, 0)
                        else
                            if meleeSide and World.lanePath then
                                World.faceBy(u, best.x - u.x, best.y - u.y)   -- v0.46.1 클래시 로얄식: 공격 중엔 한 발짝도 안 움직임
                            else
                            if meleeSide and math.abs(u.x - best.x) > 14 then stepTowards(u, sideX, sideY, dt * 0.7) end
                            if meleeSide then World.faceBy(u, 0, best.y - u.y) end
                            end
                        end
                        if u.atkTimer <= 0 then
                            u.atkTimer = u.atkSpeed * cdMult
                            if teamBuff(u.team, "haste") then u.atkTimer = u.atkTimer / 1.3 end   -- v0.43.0 바람의 가호
                            local st = getTeamState(u.team)
                            -- 범위 내 후보를 우선순위(거리+특성) 순으로 정렬 (보통 몇 개뿐)
                            for i = nIn + 1, #inRange do inRange[i].sortKey = math.huge end
                            table.sort(inRange, function(a, b) return a.sortKey < b.sortKey end)
                            local hits = 0
                            for i = 1, nIn do
                                local item = inRange[i]
                                if hits >= u.areaTargets then break end
                                hits = hits + 1
                                local target = item.obj
                                local dmgBase = effAtk
                                if item.kind == "building" and (isSiege or u.trait == "bomber") then
                                    dmgBase = math.floor(dmgBase * 1.8)
                                end
                                -- v0.18 기병 돌격 · 치명타 · 방패 막기 · 흡혈
                                local special = nil
                                if u.chargeMult > 0 and u.chargeCd <= 0 and item.kind == "unit" then
                                    dmgBase = math.floor(dmgBase * u.chargeMult + 0.5)
                                    u.chargeCd = 5.0
                                    special = "돌격!"
                                end
                                if item.kind == "building" then dmgBase = math.floor(dmgBase * u.bldDmgMult + 0.5)
                                elseif item.kind == "unit" and target.isAir then dmgBase = math.floor(dmgBase * u.airDmgMult + 0.5) end
                                local isCrit = false
                                local critCh = u.critChance + (World.testCritBonus or 0)   -- v0.24.0 testCritBonus = 자동 테스트용 (평소 0)
                                if critCh > 0 and math.random() < critCh then
                                    dmgBase = math.floor(dmgBase * u.critMult + 0.5)
                                    special = special or "치명타!"
                                    isCrit = true
                                end
                                local targetDef = (target.def or 0) + ((item.kind == "unit") and auraDefBonus or 0)
                                local dealt = math.max(3, dmgBase - targetDef)
                                if item.kind == "unit" and teamBuff(target.team, "iron") then dealt = math.max(1, math.floor(dealt * 0.7 + 0.5)) end   -- v0.43.0 강철 피부
                                local blocked = false
                                if item.kind == "unit" and target.blockChance > 0 and math.random() < target.blockChance then
                                    dealt = math.max(1, math.floor(dealt * 0.5))
                                    blocked = true
                                end
                                target.hp = target.hp - dealt
                                onHit(u, target, dealt, item.kind)
                                -- v0.24.0 치명타: 금색 튀는 숫자("!") + 별 터짐 · 흔들림 · 멈칫 (글자 "치명타!" 팝업 대신)
                                if isCrit and not blocked then
                                    local cdn = World.dmgNums[#World.dmgNums]
                                    if cdn then
                                        cdn.crit = true
                                        cdn.txt = tostring(math.floor(cdn.v)) .. "!"
                                    end
                                    critImpact(target.x, target.y - ((item.kind == "building") and 26 or 20), item.kind == "building")
                                    if special == "치명타!" then special = nil end
                                end
                                if special or blocked then
                                    local dn = World.dmgNums[#World.dmgNums]
                                    if dn then
                                        dn.col = blocked and { 0.51, 0.78, 0.96 } or { 0.94, 0.64, 0.17 }
                                        dn.big = true
                                    end
                                    if #World.popups < 40 then
                                        spawnPopup(target.x, target.y - 58, blocked and "막기!" or special, blocked and { 0.6, 0.8, 1.0 } or { 1.0, 0.7, 0.2 })
                                    end
                                end
                                if u.lifesteal > 0 then
                                    u.hp = math.min(u.maxHp, u.hp + math.floor(dealt * u.lifesteal + 0.5))
                                end
                                if item.kind == "unit" then
                                    if u.stunChance > 0 and math.random() < u.stunChance then applySlow(target, 1.0, 0.05) end
                                    if u.burnOnHit > 0 then applyBurn(target, 3.0, u.burnOnHit); setElemFx(target, "fire") end
                                    if target.reflect > 0 and (u.range or 40) < 90 then
                                        u.hp = u.hp - math.max(1, math.floor(dealt * target.reflect + 0.5))
                                    end
                                    if target.hp <= 0 and target.lastStand > 0 then
                                        target.hp = 1
                                        target.lastStand = 0
                                        spawnPopup(target.x, target.y - 60, "불굴!", { 1, 0.85, 0.3 })
                                    end
                                end
                                if BT(u.type) == "Mage" then
                                    -- 속성 이펙트: 불 = 폭발+불꽃 · 물 = 물보라 · 바람 = 먼지 회오리 · 속성 전 = 빛(치유 이펙트)
                                    -- v0.16: 힉스필드 속성 착탄 이펙트 (마법탄이 닿는 순간 터짐) + 속성 색 피해 숫자
                                    local el = st.mageElement
                                    local fxKind = (el == "fire") and "m_fire" or ((el == "ice") and "m_water" or ((el == "wind") and "m_wind" or "m_water"))
                                    -- v0.42.0 원소 착탄 (pixelfx): 불 = 불꽃 터짐 · 얼음/물 = 얼음 깨짐 · 바람 = 회오리 · 그 밖 = 번개 빛
                                    local pk = "zap_hit"
                                    if el == "fire" then pk = "fire_hit" elseif el == "ice" or el == "water" then pk = "ice_hit" elseif el == "wind" then pk = "wind_hit" end
                                    if PxFx.count(pk) < 8 then PxFx.spawn(pk, target.x, target.y + 6, 0.85, 0.18) end
                                    -- v0.24.0 속성별 마법 타격음 (fire · wind · water 파일 · 없으면 예전 합성음)
                                    SFX.play((el == "fire") and "fire" or ((el == "wind") and "wind" or "water"))
                                    local dn = World.dmgNums[#World.dmgNums]
                                    if dn then
                                        dn.col = (el == "fire") and { 0.90, 0.57, 0.23 } or ((el == "ice") and { 0.54, 0.84, 0.93 } or ((el == "wind") and { 0.60, 0.91, 0.57 } or { 0.83, 0.61, 1.00 }))
                                        dn.big = true
                                    end
                                elseif u.projKind then
                                    -- v0.24.0 영웅 전용 마법 유닛: 마법탄 색 피해 숫자 (서리 = 물보라 착탄)
                                    -- v0.42.0 마법 유닛 착탄 (pixelfx): 불탄 = 불꽃 터짐 · 물/서리탄 = 얼음 깨짐 · 비전탄 = 번개 빛
                                    local pk = "zap_hit"
                                    if u.projKind == "p_fire" then pk = "fire_hit" elseif u.projKind == "p_water" then pk = "ice_hit" end
                                    if PxFx.count(pk) < 8 then PxFx.spawn(pk, target.x, target.y + 6, 0.75, 0.18) end
                                    local dn = World.dmgNums[#World.dmgNums]
                                    if dn and u.projTint then dn.col = u.projTint end
                                elseif u.line == "griffin" then
                                    -- v0.16 그리폰: 발톱 할퀴기 / 하늘기사단장: 창 충격파
                                    if u.type == "SkyKnight" then
                                        spawnSpriteFx("sky_lance", target.x, target.y - 30, 1.0, 0.55, 0.05)
                                        World.shake = math.max(World.shake or 0, 3)
                                    else
                                        spawnSpriteFx("griffin_claw", target.x, target.y - 26, 0.8, 0.4)
                                    end
                                elseif (u.artKind == "catapult") then
                                    spawnSpriteFx("stone_hit", target.x, target.y - 6, 0.95, 0.45, 0.45)
                                    spawnSpriteFx("explosion_small", target.x, target.y - 8, 0.5, 0.4, 0.45)
                                end
                                if item.kind ~= "building" then
                                    if BT(u.type) == "Mage" and st.mageElement then
                                        if st.mageElement == "fire" then
                                            applyBurn(target, 3.0, 8 + st.fireDotBonus); setElemFx(target, "fire")
                                        elseif st.mageElement == "ice" then
                                            applySlow(target, 3.0, math.max(0.25, 0.55 - st.iceSlowBonus)); setElemFx(target, "ice")
                                        elseif st.mageElement == "wind" then
                                            setElemFx(target, "wind")
                                        end
                                    elseif u.trait == "slow_shot" then
                                        applySlow(target, 2.5, 0.60)
                                        -- v0.24.0 서리 유닛: 얼음 표시
                                        if u.exUnit then setElemFx(target, "ice") end
                                    elseif u.trait == "flamer" then
                                        applyBurn(target, 3.0, 9); setElemFx(target, "fire")
                                    elseif u.trait == "stun" then
                                        applySlow(target, 1.0, 0.05)
                                    elseif u.trait == "lifesteal" then
                                        applyBurn(target, 2.5, 7)
                                        u.hp = math.min(u.maxHp, u.hp + 8)
                                    elseif u.trait == "curse" and item.kind == "unit" then
                                        target.weakenTimer = math.max(target.weakenTimer or 0, 3.5)
                                    end
                                end
                                local ak = u.artKind or TeamArt.unitKind(u.type, u.trait)
                                if ak == "monk" or not teamSet(u.team) then   -- 마법 계열만 빛줄기 표시 (근접·화살은 스프라이트로)
                                    table.insert(World.attackLines, { x1 = u.x, y1 = u.y - 6, x2 = target.x, y2 = target.y - 6, color = u.color, timer = 0.14 })
                                end
                            end
                            if hits > 0 then
                                local first = inRange[1].obj
                                startAttackAnim(u, first.x, first.y)
                                local kind = u.artKind or TeamArt.unitKind(u.type, u.trait)
                                -- v0.24.0 엘프 장궁수 = 화살 · 전용 마법 유닛 = 색 마법탄
                                if kind == "archer" or BT(u.type) == "Archer" then spawnProjectile("arrow", u.x, u.y - 10, first.x, first.y - 8, 0.22); SFX.play("bow")
                                elseif u.projKind then
                                    local fx = u.facing or 1
                                    local py = u.y - (u.isAir and 70 or 50)
                                    spawnProjectile(u.projKind, u.x + fx * 20, py, first.x, first.y - (first.isAir and 50 or 24), 0.22, u.projTint)
                                elseif kind == "catapult" then spawnProjectile("stone", u.x, u.y - 20, first.x, first.y - 4, 0.45)
                                elseif BT(u.type) == "Mage" then
                                    -- v0.16 마법탄: 지팡이 끝에서 시전 빛 → 속성 마법탄이 날아감
                                    local mst = getTeamState(u.team)
                                    local el = mst.mageElement
                                    local pk = (el == "fire") and "p_fire" or ((el == "ice") and "p_water" or ((el == "wind") and "p_wind" or "p_arcane"))
                                    local fx = u.facing or 1
                                    spawnSpriteFx((el == "fire") and "c_fire" or ((el == "wind") and "c_wind" or "c_water"), u.x + fx * 22, u.y - 64, 0.55, 0.3)
                                    spawnProjectile(pk, u.x + fx * 22, u.y - 62, first.x, first.y - 24, 0.2)
                                end
                                -- v0.24.0 근접 = 칼 부딪는 소리 4종 · 궁수 = 활 · 마법사 = 착탄 때 속성음 · 그 밖 원거리 = 예전 타격음
                                if kind ~= "archer" and u.type ~= "Mage" then
                                    if (u.range or 40) < 90 then SFX.play("sword") else SFX.play("hit") end
                                end
                            end
                            -- 고블린 폭파병 자폭 광역 효과
                            if u.trait == "bomber" and hits > 0 then
                                table.insert(World.areaEffects, { x = u.x, y = u.y, radius = 64, color = { 0.91, 0.59, 0.13 }, timer = 0.35, maxTimer = 0.35 })
                                spawnSpriteFx("explosion", u.x, u.y - 10, 0.6, 0.6)
                                u.hp = 0
                                SFX.play("boom", 0.1)
                            end
                        end
                    else
                        moveTowards(u, sideX, sideY, dt)
                    end
                    -- v0.20 AI: 원거리 유닛은 적 근접 유닛이 바짝 붙으면 조금 물러나며 싸움
                    if bestDist <= u.range and u.range >= 100 and u.kiteT <= 0 and best.range and best.range < 90 and bestDist < u.range * 0.4 and not u.isAir then
                        local ddx, ddy = u.x - best.x, u.y - best.y
                        local dd = math.max(1, math.sqrt(ddx * ddx + ddy * ddy))
                        u.kiteT = 1.4
                        moveTowards(u, u.x + ddx / dd * 70, u.y + ddy / dd * 70, dt)
                    end
                else
                    if baseDist <= u.range + 45 then
                        if u.atkTimer <= 0 then
                            u.atkTimer = u.atkSpeed * cdMult
                            startAttackAnim(u, enemyBase.x, enemyBase.y)
                            local akb = u.artKind or TeamArt.unitKind(u.type, u.trait)
                            if akb == "archer" or BT(u.type) == "Archer" then spawnProjectile("arrow", u.x, u.y - 10, enemyBase.x, enemyBase.y - 20, 0.25); SFX.play("bow")
                            elseif u.projKind then
                                spawnProjectile(u.projKind, u.x, u.y - 50, enemyBase.x, enemyBase.y - 20, 0.25, u.projTint)
                            elseif akb == "catapult" then
                                spawnProjectile("stone", u.x, u.y - 20, enemyBase.x, enemyBase.y - 10, 0.5)
                                spawnSpriteFx("stone_hit", enemyBase.x + math.random(-20, 20), enemyBase.y - 10, 0.7, 0.45, 0.5)
                            end
                            local baseDmg = (isSiege or u.trait == "bomber") and math.floor(effAtk * 1.8) or effAtk
                            if u.team == "blue" then World.redBaseHp = math.max(0, World.redBaseHp - baseDmg)
                            else World.blueBaseHp = math.max(0, World.blueBaseHp - baseDmg) end
                            addDmgNum(enemyBase.x + math.random(-40, 40), enemyBase.y - 70, baseDmg, u.team == "red", true)
                            World.baseHitT = World.baseHitT or {}
                            World.baseHitT[(u.team == "blue") and "red" or "blue"] = 0.14
                            if isSiege then World.shake = math.max(World.shake, 4) end
                            if not teamSet(u.team) then
                                table.insert(World.attackLines, { x1 = u.x, y1 = u.y - 6, x2 = enemyBase.x, y2 = enemyBase.y, color = { 1.00, 0.88, 0.35 }, timer = 0.14 })
                            end
                            if u.trait == "bomber" then
                                table.insert(World.areaEffects, { x = u.x, y = u.y, radius = 64, color = { 0.91, 0.59, 0.13 }, timer = 0.35, maxTimer = 0.35 })
                                spawnSpriteFx("explosion", u.x, u.y - 10, 0.6, 0.6)
                                u.hp = 0
                                SFX.play("boom", 0.1)
                            end
                        end
                    else
                        laneMove(u, enemyBase, gather, dt)
                    end
                end
            end
        end
    end

    cleanupDestroyedBuildings(World.blueSlots, "blue")
    cleanupDestroyedBuildings(World.redSlots, "red")

    -- 같은 팀 유닛끼리 살짝 벌리기 (유닛이 2배로 커져 한 덩어리로 겹치는 것 방지)
    do
        -- v0.23.2 더 넓게 벌림: 몸 크기별 반경 (영웅은 크게) · 같은 팀끼리만
        local MS = TeamArt.SIZE_MULT
        local us = World.units
        -- v0.23.3 렉: 팀별로 (살아 있는 지상 유닛만) 먼저 골라 같은 팀끼리만 짝을 봄 — 전체 n² 대신 팀 안에서만.
        -- 이 구간에서는 위치만 바뀌고 체력·팀·공중 여부는 그대로라 결과가 같음 (두 팀은 서로 영향 없음)
        local sepList = { blue = {}, red = {} }
        local sepIdx = { blue = {}, red = {} }
        local sepRad = { blue = {}, red = {} }
        local sepN = { blue = 0, red = 0 }
        local nUs = #us
        for i = 1, nUs do
            local a = us[i]
            if a.hp > 0 and not a.isAir then
                local tm = a.team
                local L1 = sepList[tm]
                if not L1 then
                    L1 = {}; sepList[tm] = L1; sepIdx[tm] = {}; sepRad[tm] = {}; sepN[tm] = 0
                end
                local n = sepN[tm] + 1
                sepN[tm] = n
                L1[n] = a
                sepIdx[tm][n] = i
                -- v0.24.0 작아진 기본 영웅(king 그림)은 일반 유닛과 같은 밀어내기 반경
                local kingBig = (a.trait == "king") and not (a.type == "King" and (a.artKind == nil or a.artKind == "king"))
                sepRad[tm][n] = (kingBig and 24 or 19) * MS * (World.lanePath and 2.0 or 1)   -- v0.46.1 도트 맵: 덜 뭉치게
            end
        end
        for tm, L1 in pairs(sepList) do
            local cnt = sepN[tm]
            local IX = sepIdx[tm]
            local RD = sepRad[tm]
            for ii = 1, cnt do
                local a = L1[ii]
                local ra = RD[ii]
                for jj = ii + 1, cnt do
                    local b = L1[jj]
                    local j = IX[jj]
                    do
                        local SEP = (ra + RD[jj]) * 0.5
                        local dx, dy = b.x - a.x, b.y - a.y
                        local d2 = dx * dx + dy * dy
                        if d2 < SEP * SEP then
                            local d = math.sqrt(d2)
                            if d < 0.01 then dx, dy, d = 0, (j % 2 == 0) and 1 or -1, 1 end
                            local push = math.min(2.5, (SEP - d) * 0.5) * dt * 30 * 0.6
                            local px, py = dx / d * push, dy / d * push * 0.6
                            -- v0.46.1 도트 맵: 싸우는 중인 유닛은 자리를 지키고, 안 싸우는 쪽이 비켜 섬 (둘 다 싸우면 아주 조금만)
                            local ma, mb = 1, 1
                            if World.lanePath then
                                local now = love.timer.getTime()
                                local ea = a.engagedAt and now - a.engagedAt < 0.4
                                local eb = b.engagedAt and now - b.engagedAt < 0.4
                                if ea and eb then ma, mb = 0, 0 elseif ea then ma, mb = 0, 2 elseif eb then ma, mb = 2, 0
                                else   -- 둘 다 걷는 중: 무거운(큰) 쪽은 덜 밀림
                                    local wa, wb = UnitCatalog.sizeOf(a.type), UnitCatalog.sizeOf(b.type)
                                    ma, mb = 2 * wb / (wa + wb), 2 * wa / (wa + wb)
                                end
                            end
                            if mb > 0 and not isBlockedByObstacle(b.x + px * mb, b.y + py * mb, 8) then b.x, b.y = b.x + px * mb, b.y + py * mb end
                            if ma > 0 and not isBlockedByObstacle(a.x - px * ma, a.y - py * ma, 8) then a.x, a.y = a.x - px * ma, a.y - py * ma end
                        end
                    end
                end
            end
        end
    end

    -- 사망 처리 (어보미네이션 사망 시 맹독 폭발 처리 포함)
    for i = #World.units, 1, -1 do
        local du = World.units[i]
        if du.hp <= 0 then
            if du.trait == "death_nova" then
                for _, other in ipairs(World.units) do
                    if other.team ~= du.team and other.hp > 0 and distBetween(du.x, du.y, other.x, other.y) <= 92 then
                        other.hp = other.hp - 32
                    end
                end
                table.insert(World.areaEffects, { x = du.x, y = du.y, radius = 92, color = { 0.56, 0.87, 0.39 }, timer = 0.4, maxTimer = 0.4 })
            end
            -- v0.24.0 아군이 쓰러질 때도 (조금 작게)
            SFX.play("death", nil, (du.team == "red") and 1.0 or 0.7)
            if PxFx.count("poof") < 8 then PxFx.spawn("poof", du.x, du.y + 4, 1.1) end   -- v0.42.0 처치 연기
            if du.team == "red" then
                local kg = HB().killGold or 0
                if kg > 0 then World.blueGold = World.blueGold + kg end
            end
            spawnSpriteFx("dead", du.x, du.y - 6, 0.55 * TeamArt.SIZE_MULT * 0.7, 1.1)
            if du.type == "King" then
                spawnPopup(du.x, du.y - 40, (du.team == "blue") and "아군 영웅 전사!" or "적 영웅 쓰러짐!", { 0.98, 0.81, 0.33 })
                if du.heroAura == "soul" then   -- v0.23.3 네크로맨서가 쓰러지면 그 팀 해골 병사도 모두 사라짐
                    for _, sk in ipairs(World.units) do
                        if sk.team == du.team and sk.isSummon and sk.hp > 0 then
                            sk.hp = 0
                            addSummonFx(sk.x, sk.y + 14, 26, 0.8)
                        end
                    end
                end
            end
            -- v0.22 네크로맨서 주변 효과: 근처에서 쓰러진 적 20% 확률로 해골 병사(15초, 팀당 최대 3)
            if not du.isSummon and World.spawnEnabled then
                for _, nk in ipairs(World.units) do
                    if nk.heroAura == "soul" and nk.hp > 0 and nk.team ~= du.team and distBetween(nk.x, nk.y, du.x, du.y) <= 170 and math.random() < 0.20 then
                        local alive = 0
                        for _, q in ipairs(World.units) do if q.team == nk.team and q.isSummon and q.hp > 0 then alive = alive + 1 end end
                        if alive < 3 then
                            spawnUnit(nk.team, "Knight", du.x, du.y, nil, true)
                            local sk = World.units[#World.units]
                            sk.lifeTimer = 15
                            riseSkeleton(sk)
                            addSummonFx(du.x, du.y + 14, 34, 1.2)
                            sk.hp = math.floor(sk.hp * 0.6); sk.maxHp = sk.hp; sk.atk = math.floor(sk.atk * 0.7)
                        end
                        break
                    end
                end
            end
            table.remove(World.units, i)
        end
    end

    for i = #World.workers, 1, -1 do
        if World.workers[i].hp <= 0 then
            local dw = World.workers[i]
            table.remove(World.workers, i)
            spawnSpriteFx("dead", dw.x, dw.y - 4, 0.45, 1.0)
            spawnPopup(dw.x, dw.y - 25, "일꾼 사망 (" .. World.WORKER_RESPAWN_DELAY .. "초 후 복귀)", { 1, 0.45, 0.45 })
            if World.spawnEnabled then
                local q = getWorkerQueue(dw.team)
                local aliveNow = countAliveWorkers(dw.team)
                if aliveNow + #q < maxWorkers(dw.team) then
                    table.insert(q, World.WORKER_RESPAWN_DELAY)
                end
            end
        end
    end

    if World.redBaseHp <= 0 then beginMatchEnd("BLUE")
    elseif World.blueBaseHp <= 0 then beginMatchEnd("RED")
    elseif not World.spawnEnabled then
        local bLeft, rLeft = countUnits("blue"), countUnits("red")
        if rLeft <= 0 and bLeft > 0 then beginMatchEnd("BLUE")
        elseif bLeft <= 0 and rLeft > 0 then beginMatchEnd("RED")
        elseif rLeft <= 0 and bLeft <= 0 then beginMatchEnd(World.blueBaseHp >= World.redBaseHp and "BLUE" or "RED") end
    end

    for i = #World.attackLines, 1, -1 do World.attackLines[i].timer = World.attackLines[i].timer - dt; if World.attackLines[i].timer <= 0 then table.remove(World.attackLines, i) end end
    for i = #World.areaEffects, 1, -1 do World.areaEffects[i].timer = World.areaEffects[i].timer - dt; if World.areaEffects[i].timer <= 0 then table.remove(World.areaEffects, i) end end
    for i = #World.popups, 1, -1 do local p = World.popups[i]; p.y = p.y - 35 * dt; p.timer = p.timer - dt; if p.timer <= 0 then table.remove(World.popups, i) end end
    -- 양: 집 주변을 천천히 어슬렁 (장식)
    for _, sh in ipairs(World.sheep or {}) do
        sh.t = sh.t - dt
        if sh.state == "move" then
            local dx, dy = sh.tx - sh.x, sh.ty - sh.y
            local d = math.sqrt(dx * dx + dy * dy)
            if d < 2 or sh.t <= 0 then sh.state = (math.random() < 0.5) and "grass" or "idle"; sh.t = 2 + math.random() * 3
            else sh.x = sh.x + dx / d * 18 * dt; sh.y = sh.y + dy / d * 18 * dt; sh.facing = (dx > 0) and 1 or -1 end
        elseif sh.t <= 0 then
            sh.state = "move"; sh.t = 3
            sh.tx = sh.hx + math.random(-40, 40); sh.ty = sh.hy + math.random(-20, 20)
        end
    end
    for _, c in ipairs(World.clouds or {}) do
        c.x = c.x + c.v * rawDt
        if c.x > World.mapW + 100 then c.x = -420; c.y = math.random(80, World.mapH - 160) end
    end
    for i = #World.projectiles, 1, -1 do local p = World.projectiles[i]; p.t = p.t + dt; if p.t >= p.dur then table.remove(World.projectiles, i) end end
    for i = #World.spriteFx, 1, -1 do local e = World.spriteFx[i]; e.t = e.t + dt; if e.t >= e.dur then table.remove(World.spriteFx, i) end end
    World.summonFx = World.summonFx or {}
    for i = #World.summonFx, 1, -1 do local e = World.summonFx[i]; e.t = e.t + dt; if e.t >= e.dur then table.remove(World.summonFx, i) end end
    obsGrid.on = false   -- v0.23.3
end

-- 위치 기반 고정 변형 번호 (같은 나무는 항상 같은 모양)
local function variantAt(x, y, n)
    return (math.floor(x * 7 + y * 13) % n) + 1
end

local function drawRock(r)
    local sh = TeamArt.shared()
    if sh and #sh.rocks > 0 then
        local img = sh.rocks[variantAt(r.x, r.y, #sh.rocks)]
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(img, r.x, r.y, 0, 0.9, 0.9, img:getWidth() / 2, img:getHeight() / 2 + 4)
    elseif Assets.rockImg then love.graphics.setColor(1, 1, 1); love.graphics.draw(Assets.rockImg, r.x, r.y, 0, 0.7, 0.7, Assets.rockImg:getWidth()/2, Assets.rockImg:getHeight()/2)
    else love.graphics.setColor(0.48, 0.50, 0.53); love.graphics.ellipse("fill", r.x, r.y, 14, 10) end
end

local function drawBush(b)
    local sh = TeamArt.shared()
    if sh and #sh.bushes > 0 then
        local bu = sh.bushes[variantAt(b.x, b.y, #sh.bushes)]
        love.graphics.setColor(1, 1, 1)
        local n = #bu.quads
        local idx = math.floor((love.timer.getTime() + (b.x % 11) * 0.21) * 6) % n + 1
        love.graphics.draw(bu.img, bu.quads[idx], b.x, b.y, 0, 0.5, 0.5, bu.size / 2, bu.size / 2)
    elseif Assets.bushImg then love.graphics.setColor(1, 1, 1); love.graphics.draw(Assets.bushImg, b.x, b.y, 0, 0.7, 0.7, Assets.bushImg:getWidth()/2, Assets.bushImg:getHeight()/2)
    else love.graphics.setColor(0.20, 0.47, 0.20); love.graphics.circle("fill", b.x, b.y, 12) end
end


-- 연못 (통과 불가): 물 + 물가 테두리 + 물결 바위
local function drawPond(p)
    local sh = TeamArt.shared()
    love.graphics.setColor(0.32, 0.64, 0.73)
    if sh and sh.water then
        love.graphics.setColor(1, 1, 1)
        love.graphics.stencil(function() love.graphics.rectangle("fill", p.x, p.y, p.w, p.h, 22) end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        for yy = p.y, p.y + p.h, 64 do
            for xx = p.x, p.x + p.w, 64 do love.graphics.draw(sh.water, xx, yy) end
        end
        love.graphics.setStencilTest()
    else
        love.graphics.rectangle("fill", p.x, p.y, p.w, p.h, 22)
    end
    -- 물가 (모래·거품 테두리)
    love.graphics.setLineWidth(5); love.graphics.setColor(0.88, 0.82, 0.55, 0.9)
    love.graphics.rectangle("line", p.x - 2, p.y - 2, p.w + 4, p.h + 4, 24)
    love.graphics.setLineWidth(2); love.graphics.setColor(0.88, 0.97, 0.92, 0.75)
    local wob = math.sin(love.timer.getTime() * 2) * 1.5
    love.graphics.rectangle("line", p.x + 4 + wob, p.y + 4, p.w - 8 - wob * 2, p.h - 8, 18)
    love.graphics.setLineWidth(1)
    if sh and #sh.waterRocks > 0 then
        local wr = sh.waterRocks[variantAt(p.x, p.y, #sh.waterRocks)]
        local idx = math.floor(love.timer.getTime() * 6) % #wr.quads + 1
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(wr.img, wr.quads[idx], p.x + p.w * 0.25, p.y + p.h * 0.6, 0, 1, 1, wr.size / 2, wr.size / 2)
        if p.w > 150 then love.graphics.draw(wr.img, wr.quads[(idx + 3) % #wr.quads + 1], p.x + p.w * 0.75, p.y + p.h * 0.35, 0, 0.8, 0.8, wr.size / 2, wr.size / 2) end
    end
end

local function drawDeco(d)
    local sh = TeamArt.shared()
    local dd = sh and sh.decos and sh.decos[d.kind]
    if not dd then return end
    love.graphics.setColor(1, 1, 1)
    local bob = (d.kind == "duck") and math.sin(love.timer.getTime() * 3 + d.x) * 2 or 0
    local sc = (d.kind == "stump" or d.kind == "scarecrow" or d.kind:find("^sign")) and 0.6 or 0.8
    love.graphics.draw(dd.img, d.x, d.y + bob, 0, sc, sc, dd.img:getWidth() / 2, dd.footY)
end

local function drawSheep(s)
    local sh = TeamArt.shared()
    local a = sh and sh.sheep and (sh.sheep[s.state] or sh.sheep.idle)
    if not a then return end
    love.graphics.setColor(0, 0, 0, 0.18); love.graphics.ellipse("fill", s.x, s.y + 2, 14, 4)
    love.graphics.setColor(1, 1, 1)
    TeamArt.drawAnim(a, s.x, s.y + 4, s.facing or 1, 0.5, love.timer.getTime() + s.seed, (s.state == "move") and 10 or 7)
end


-- ===== 날씨 (맵마다: 맑음 · 비 · 눈 · 눈보라 · 번개 · 비+번개 · 낙엽 바람) =====
initWeather = function()
    local w = World.weather or "clear"
    local n = (w == "rain" and 230) or (w == "thunderrain" and 330) or (w == "snow" and 150) or (w == "blizzard" and 320) or (w == "leaves" and 40) or 0
    local P = {}
    for i = 1, n do P[i] = { x = math.random() * (BattleW + 200), y = math.random() * BattleH, s = 0.5 + math.random(), ph = math.random() * 6.28 } end
    World.weatherFx = { p = P, flash = 0, bolt = nil, nextBolt = 2 + math.random() * 3, puddles = {}, t = 0 }
    if w == "rain" or w == "thunderrain" then
        for i = 1, 16 do table.insert(World.weatherFx.puddles, { x = math.random(80, World.mapW - 80), y = math.random(120, World.mapH - 60), w = math.random(26, 62) }) end
    end
end

updateWeather = function(dt)
    local W = World.weatherFx
    if not W then return end
    local w = World.weather
    W.t = W.t + dt
    for _, p in ipairs(W.p) do
        if w == "rain" or w == "thunderrain" then p.y = p.y + 1000 * dt * p.s; p.x = p.x - 170 * dt * p.s
        elseif w == "snow" then p.y = p.y + 42 * dt * p.s; p.x = p.x + math.sin(W.t * 1.5 + p.ph) * 22 * dt
        elseif w == "blizzard" then p.y = p.y + 120 * dt * p.s; p.x = p.x - 280 * dt * p.s
        elseif w == "leaves" then p.y = p.y + 40 * dt * p.s; p.x = p.x + 95 * dt * p.s + math.sin(W.t * 2 + p.ph) * 30 * dt end
        if p.y > BattleH + 10 then p.y = -10; p.x = math.random() * (BattleW + 200) end
        if p.x < -30 then p.x = BattleW + 20 elseif p.x > BattleW + 220 then p.x = -20 end
    end
    if w == "lightning" or w == "thunderrain" then
        W.nextBolt = W.nextBolt - dt
        if W.nextBolt <= 0 then
            W.nextBolt = (w == "thunderrain") and (2.5 + math.random() * 3.5) or (3 + math.random() * 4)
            local gx, gy = math.random(120, World.mapW - 120), math.random(150, World.mapH - 70)
            local pts = {}
            local x, y = gx + math.random(-80, 80), 0
            table.insert(pts, { x, y })
            while y < gy - 10 do
                y = math.min(gy, y + math.random(30, 60)); x = x + math.random(-30, 30)
                table.insert(pts, { x, y })
            end
            table.insert(pts, { gx, gy })
            W.bolt = { pts = pts, t = 0.24, gx = gx, gy = gy }
            W.flash = 0.35
            World.shake = math.max(World.shake or 0, 6)
            spawnSpriteFx("explosion_small", gx, gy - 10, 0.9, 0.5)
            spawnSpriteFx("fire2", gx, gy - 4, 0.8, 1.0, 0.1)
            SFX.play("boom", 0.25)
        end
    end
    if W.bolt then W.bolt.t = W.bolt.t - dt; if W.bolt.t <= 0 then W.bolt = nil end end
    if W.flash > 0 then W.flash = math.max(0, W.flash - dt) end
end

-- 바닥 위 (월드 좌표): 눈 덮인 땅 · 물웅덩이
drawWeatherGround = function()
    local w = World.weather
    if w == "snow" or w == "blizzard" then
        love.graphics.setColor(0.95, 0.95, 0.94, (w == "blizzard") and 0.46 or 0.38)
        love.graphics.rectangle("fill", 0, 0, World.mapW, World.mapH)
        for i = 1, 46 do
            local x = (i * 173) % World.mapW
            local y = 90 + ((i * 97) % (World.mapH - 120))
            love.graphics.setColor(1, 1, 1, 0.6)
            love.graphics.ellipse("fill", x, y, 16 + (i % 5) * 7, 5 + (i % 3) * 2)
        end
    elseif w == "rain" or w == "thunderrain" then
        local W = World.weatherFx
        local now = love.timer.getTime()
        for _, p in ipairs(W and W.puddles or {}) do
            love.graphics.setColor(0.23, 0.43, 0.63, 0.38)
            love.graphics.ellipse("fill", p.x, p.y, p.w, p.w * 0.32)
            local r = (now * 1.3 + p.x * 0.01) % 1
            love.graphics.setColor(0.82, 0.91, 0.94, 0.55 * (1 - r))
            love.graphics.ellipse("line", p.x + p.w * 0.25, p.y, 4 + r * 16, (4 + r * 16) * 0.35)
        end
    end
end

-- 월드 위 (월드 좌표): 번개 줄기
drawWeatherWorld = function()
    local W = World.weatherFx
    if not (W and W.bolt) then return end
    local a = math.max(0, W.bolt.t / 0.24)
    local pts = W.bolt.pts
    love.graphics.setBlendMode("add")
    for pass = 1, 2 do
        if pass == 1 then love.graphics.setColor(0.42, 0.64, 1.00, 0.6 * a); love.graphics.setLineWidth(16)
        else love.graphics.setColor(1, 1, 1, a); love.graphics.setLineWidth(5) end
        for i = 1, #pts - 1 do love.graphics.line(pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]) end
    end
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1.00, 0.98, 0.70, 0.5 * a)
    love.graphics.circle("fill", W.bolt.gx, W.bolt.gy, 34)
    love.graphics.setBlendMode("alpha")
end

-- 화면 위 (화면 좌표): 어두움 · 빗줄기 · 눈송이 · 낙엽 · 번쩍임
drawWeatherScreen = function()
    local W = World.weatherFx
    if not W then return end
    local w = World.weather
    local dark = (w == "rain" and 0.16) or (w == "thunderrain" and 0.30) or (w == "lightning" and 0.26) or (w == "blizzard" and 0.06) or 0
    if dark > 0 then love.graphics.setColor(0.08, 0.10, 0.20, dark); love.graphics.rectangle("fill", 0, 0, BattleW, BattleH) end
    if w == "rain" or w == "thunderrain" then
        love.graphics.setLineWidth(2)
        love.graphics.setColor(0.80, 0.83, 0.88, 0.5)
        for _, p in ipairs(W.p) do love.graphics.line(p.x, p.y, p.x - 7 * p.s, p.y + 22 * p.s) end
        love.graphics.setLineWidth(1)
        love.graphics.setColor(0.89, 0.91, 0.93, 0.6)
        for i = 1, 22 do love.graphics.ellipse("line", math.random(0, BattleW), math.random(100, BattleH), 5, 1.6) end
    elseif w == "snow" or w == "blizzard" then
        love.graphics.setColor(1, 1, 1, 0.92)
        for _, p in ipairs(W.p) do local s = 2 + p.s * 2.2; love.graphics.rectangle("fill", p.x, p.y, s, s) end
        if w == "blizzard" then love.graphics.setColor(0.93, 0.94, 0.94, 0.14); love.graphics.rectangle("fill", 0, 0, BattleW, BattleH) end
    elseif w == "leaves" then
        for i, p in ipairs(W.p) do
            local c = (i % 3 == 0) and { 0.95, 0.55, 0.15 } or ((i % 3 == 1) and { 0.85, 0.3, 0.15 } or { 0.95, 0.8, 0.25 })
            love.graphics.setColor(c[1], c[2], c[3], 0.92)
            local r = W.t * 2 + p.ph
            local cx, cy = math.cos(r) * 5, math.sin(r) * 2.5
            love.graphics.polygon("fill", p.x - cx, p.y - cy, p.x - cy, p.y + cx * 0.5, p.x + cx, p.y + cy, p.x + cy, p.y - cx * 0.5)
        end
    end
    if W.flash > 0 then love.graphics.setColor(1, 1, 1, math.min(0.75, W.flash * 2.2)); love.graphics.rectangle("fill", 0, 0, BattleW, BattleH) end
end

-- ===== 매칭 (상대 찾기) =====
local MATCH_LANG = { { "ko", 50, "KR" }, { "zh", 25, "CN" }, { "ja", 25, "JP" } }   -- v0.15: 한국 50 · 중국 25 · 일본 25
local MATCH_TIPS = {
    "일꾼들이 전 세계를 뛰어다니며 상대를 찾는 중...",
    "상대가 갑옷 끈을 묶는 중...",
    "양 떼가 길을 막고 있습니다. 비켜 달라고 부탁하는 중...",
    "서버 탐색 중 · KR · CN · JP",
    "비슷한 실력의 영웅을 찾고 있습니다...",
    "상대 영웅이 투구를 고쳐 쓰는 중...",
}
local function playerPower()
    local sum, n = 0, 0
    for _, p in pairs(Account.unitProgress or {}) do sum = sum + ((p.level or 1) - 1); n = n + 1 end
    local ul = (n > 0) and (sum / n) or 0
    -- v0.21.5 계정 레벨은 내 전투력을 올리지 않으므로 적 강도 계산에서 뺌
    return ((Account.heroLevel or 1) - 1) * 0.5 + ul * 0.8
end
-- 5경기마다: 3경기 = 비슷하거나 조금 약한 상대 · 2경기 = 조금 더 강한 상대 (순서는 섞음)
local function nextMatchStrong()
    Account.matchQueue = Account.matchQueue or {}
    if #Account.matchQueue == 0 then
        local q = { false, false, false, true, true }
        for i = #q, 2, -1 do local j = math.random(1, i); q[i], q[j] = q[j], q[i] end
        Account.matchQueue = q
    end
    local v = table.remove(Account.matchQueue, 1)
    SaveSystem.markDirty()
    return v
end
-- v0.15: 최근 만난 상대 20명(아이디)·최근 얼굴 3개는 다시 안 나오게
local recentOppNames = {}
local recentOppFaces = {}
local function inList(lst, v)
    for _, x in ipairs(lst) do if x == v then return true end end
    return false
end
local function pushRecent(lst, v, maxN)
    table.insert(lst, v)
    while #lst > maxN do table.remove(lst, 1) end
end
local function pickOpponent(strong)
    local r, acc, pick = math.random(1, 100), 0, MATCH_LANG[1]
    for _, L in ipairs(MATCH_LANG) do acc = acc + L[2]; if r <= acc then pick = L; break end end
    local list = MatchNames[pick[1]]
    local oname = list[math.random(1, #list)]
    for _ = 1, 30 do
        if not inList(recentOppNames, oname) then break end
        oname = list[math.random(1, #list)]
    end
    pushRecent(recentOppNames, oname, 20)
    local faces = LobbyUI.FACE_IDS
    local face = faces[math.random(1, #faces)]
    for _ = 1, 20 do
        if not inList(recentOppFaces, face) then break end
        face = faces[math.random(1, #faces)]
    end
    pushRecent(recentOppFaces, face, 3)
    local p = math.floor(playerPower() + 0.5)
    local relief = (not strong) and (Account.lossStreak or 0) >= 2   -- v0.21.5 2연패 뒤: 더 약한 상대
    local tier = strong and (p + math.random(0, 1)) or math.max(0, p - math.random(0, 1) - (relief and 2 or 0))
    local lvl = math.max(1, (Account.level or 1) + (strong and math.random(1, 4) or math.random(-2, 1)))
    local mapIndex = strong and math.random(5, 10) or math.random(1, 7)
    if StageMaps.TEST_ONLY then
        -- v0.19: 강한 상대는 어려운 맵(20~22)이 자주 나옴
        if strong and math.random() < 0.6 then mapIndex = StageMaps.HARD_MAPS[math.random(1, #StageMaps.HARD_MAPS)]
        else mapIndex = StageMaps.TEST_MAPS[math.random(1, #StageMaps.TEST_MAPS)] end
    end
    if World.forceMap then mapIndex = World.forceMap end   -- 테스트용 맵 고정
    local skins = LobbyUI.SKINS
    return { name = oname, country = pick[3], level = lvl, tier = tier, strong = strong, relief = relief,
             mapIndex = mapIndex, wins = lvl * 3 + math.random(2, 40), color = nil,
             skin = face, vp = math.max(0, (Account.vp or 0) + math.random(-40, strong and 90 or 40)) }
end
startMatching = function()
    if UI.matching then return end
    -- v0.40.0 덱 12장(유닛 8 + 스킬 2 + 건물 2)을 다 채워야 전투 시작
    local nUnits = CardDeck.count(Account)
    if not BattleDeck.isComplete(Account, nUnits) then
        LobbyUI.toast("덱을 완성하세요 (" .. BattleDeck.missingText(Account, nUnits) .. ")")
        SFX.play("error")
        Haptics.play("lose")
        DeckView.open(love.timer.getTime())
        return
    end
    UI.matching = { t = 0, dur = 2.8 + math.random() * 2.6, found = nil, foundT = 0, shown = "?", flick = 0, tip = math.random(1, #MATCH_TIPS) }
    SFX.play("click")
end
updateMatching = function(dt)
    local m = UI.matching
    if not m then return end
    m.t = m.t + dt
    if not m.found then
        m.flick = m.flick - dt
        if m.flick <= 0 then
            m.flick = 0.08
            local L = MATCH_LANG[math.random(1, #MATCH_LANG)]
            local lst = MatchNames[L[1]]
            m.shown = lst[math.random(1, #lst)]
        end
        if math.floor(m.t / 1.6) ~= math.floor((m.t - dt) / 1.6) then m.tip = (m.tip % #MATCH_TIPS) + 1 end
        if m.t >= m.dur then
            local wantStrong = nextMatchStrong()
            if newbieMatch() or (Account.lossStreak or 0) >= 2 then wantStrong = false end   -- v0.21.5 초보 보호 · 연패 구제
            m.found = pickOpponent(wantStrong)
            m.found.color = TeamArt.enemyColorFor(Account.playerColor or "Blue", math.random(1, 4))
            -- v0.41.0 상대 종족을 여기서 정함 (VS 화면에 그 종족 유닛을 보여 주고, 전투도 같은 종족)
            local turn = ((Account.raceTurn or 0) % 2) + 1
            if turn == 1 then m.found.race = "goblin" else m.found.race = "skeleton" end
            local smap = StageMaps.load(m.found.mapIndex or 1)
            if smap and smap.enemyRace then m.found.race = smap.enemyRace end   -- 맵이 정한 종족이 먼저
            m.foundT = 0
            SFX.play("coin")
        end
    else
        local before = m.foundT
        m.foundT = m.foundT + dt
        if before < 0.7 and m.foundT >= 0.7 then Haptics.play("towerDown"); SFX.play("boom") end   -- v0.41.0 VS 쿵
        if m.foundT >= 2.4 then
            World.opponent = m.found
            UI.matching = nil
            resetGame("prep")
        end
    end
end

-- 떠다니는 구름 (그림 자체에 바닥 그림자 포함) · 어려운 맵은 많아서 시야를 가림
local function drawClouds()
    local sh = TeamArt.shared()
    if not (sh and #sh.clouds > 0) then return end
    local hard = World.mapInfo and World.mapInfo.difficulty == "hard"
    for _, c in ipairs(World.clouds or {}) do
        local img = sh.clouds[((c.kind - 1) % #sh.clouds) + 1]
        love.graphics.setColor(1, 1, 1, hard and 0.88 or 0.7)
        World.uprightBegin(c.x, c.y)
        love.graphics.draw(img, c.x, c.y, 0, c.s, c.s, img:getWidth() / 2, img:getHeight() / 2)
        World.uprightEnd()
    end
end

-- 잔디 바닥 (타일 배치를 한 번만 만들어 재사용)
local groundBatch, groundBatchColor = nil, nil
local bgImageCache = {}
local function drawGround()
    -- v0.26 세로 전장 전용 배경: 세로 그림을 월드 회전에 맞춰 눕혀 그림 (화면에서는 똑바로 보임)
    if World.viewRot and World.bgPortrait then
        if bgImageCache[World.bgPortrait] == nil then
            local im = false
            if love.filesystem.getInfo(World.bgPortrait) then
                local ok, i = pcall(love.graphics.newImage, World.bgPortrait)
                if ok then i:setFilter("nearest", "nearest"); im = i end
            end
            bgImageCache[World.bgPortrait] = im
        end
        local pim = bgImageCache[World.bgPortrait]
        if pim and World.bgDotBottom then
            -- v0.46.0 도트 맵: 폭 = 전장 폭(월드 y) · 그림 줄 bgDotBottom = 월드 x 0 · 거울 없이 위아래로 그대로 이어짐
            local k = World.mapH / pim:getWidth()
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(pim, World.bgDotBottom * k, 0, math.pi / 2, k, k)
            return true
        end
        if pim then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(pim, World.mapW, 0, math.pi / 2, World.mapH / pim:getWidth(), World.mapW / pim:getHeight())
            -- v0.38 위 나무 띠를 없앤 자리(전장 위쪽 바깥)는 그림 위쪽을 거울로 이어 그림
            love.graphics.draw(pim, World.mapW, 0, math.pi / 2, World.mapH / pim:getWidth(), -World.mapW / pim:getHeight())
            -- 카드 뒤(전장 아래쪽 바깥)도 그림 아래쪽을 거울로 이어 그림
            love.graphics.draw(pim, -World.mapW, 0, math.pi / 2, World.mapH / pim:getWidth(), -World.mapW / pim:getHeight())
            return true
        end
    end
    -- v0.17: 배경 그림 맵 (힉스필드) — 그림 한 장을 맵 크기에 맞춰 그림
    if World.bgPath then
        if bgImageCache[World.bgPath] == nil then
            local im = false
            if love.filesystem.getInfo(World.bgPath) then
                local ok, i = pcall(love.graphics.newImage, World.bgPath)
                if ok then i:setFilter("linear", "linear"); im = i end
            end
            bgImageCache[World.bgPath] = im
        end
        local bim = bgImageCache[World.bgPath]
        if bim then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(bim, 0, 0, 0, World.mapW / bim:getWidth(), World.mapH / bim:getHeight())
            return true
        end
    end
    local sh = TeamArt.shared()
    if not (sh and sh.groundImg) then return false end
    -- 타일 지형 맵 (숲길·고원): 한 번 그려둔 캔버스를 사용
    if World.groundSpec then
        if World.groundCanvasSpec ~= World.groundSpec then
            World.groundCanvas = TeamArt.buildGround(World.groundSpec, World.mapW, World.mapH)
            World.groundCanvasSpec = World.groundSpec
        end
        if World.groundCanvas then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(World.groundCanvas, 0, 0)
            return true
        end
    end
    local g = (sh.ground and sh.ground[World.tileColor or 1]) or { img = sh.groundImg, quad = sh.grassQuad }
    if not groundBatch or groundBatchColor ~= (World.tileColor or 1) then
        groundBatch = love.graphics.newSpriteBatch(g.img, 400)
        groundBatchColor = World.tileColor or 1
        for gy = 0, World.mapH, 64 do
            for gx = 0, World.mapW, 64 do groundBatch:add(g.quad, gx, gy) end
        end
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(groundBatch)
    return true
end

local function drawTree(x, y, kind)
    local sh = TeamArt.shared()
    if sh and #sh.trees > 0 then
        local tr = sh.trees[(kind and sh.trees[kind]) and kind or variantAt(x, y, #sh.trees)]
        love.graphics.setColor(1, 1, 1)
        local t = love.timer.getTime() + (x % 17) * 0.13
        -- 나무 이미지의 밑동이 (x, y+16) 지점에 오도록 (장애물 판정 중심 = 줄기 근처)
        TeamArt.drawAnim(tr, x, y + 16, 1, (tr.height == 256) and 0.52 or 0.6, t, 6)
        if World.weather == "snow" or World.weather == "blizzard" then
            love.graphics.setBlendMode("add")
            love.graphics.setColor(0.43, 0.47, 0.53)
            TeamArt.drawAnim(tr, x, y + 16, 1, (tr.height == 256) and 0.52 or 0.6, t, 6)
            love.graphics.setBlendMode("alpha")
        end
        return
    end
    if Assets.treeImg then
        love.graphics.setColor(1, 1, 1)
        if Assets.treeQuad then
            local _, _, qw, qh = Assets.treeQuad:getViewport()
            love.graphics.draw(Assets.treeImg, Assets.treeQuad, x, y, 0, 0.7, 0.7, qw / 2, qh / 2)
        else
            love.graphics.draw(Assets.treeImg, x, y, 0, 0.7, 0.7, Assets.treeImg:getWidth() / 2, Assets.treeImg:getHeight() / 2)
        end
    else
        love.graphics.setColor(0, 0, 0, 0.25); love.graphics.ellipse("fill", x, y + 18, 22, 10)
        love.graphics.setColor(0.40, 0.25, 0.19); love.graphics.rectangle("fill", x - 6, y, 12, 20)
        love.graphics.setColor(0.17, 0.44, 0.18); love.graphics.circle("fill", x, y - 10, 24)
        love.graphics.setColor(0.23, 0.52, 0.23); love.graphics.circle("fill", x - 5, y - 16, 16)
    end
end


-- v0.38 컨셉아트 체력 표시: 노란 레벨 칸 + 숫자 + 팀 색 막대 (적 빨강 · 나 파랑)
local function outlinedText(txt, x, y, w, align, sc, col)
    love.graphics.setColor(0.10, 0.06, 0.05, 0.95)
    for _, o in ipairs({ { -2, 0 }, { 2, 0 }, { 0, -2 }, { 0, 2 }, { -1.5, -1.5 }, { 1.5, 1.5 }, { -1.5, 1.5 }, { 1.5, -1.5 } }) do
        love.graphics.printf(txt, x + o[1], y + o[2], w / sc, align, 0, sc, sc)
    end
    love.graphics.setColor(col[1], col[2], col[3], col[4] or 1)
    love.graphics.printf(txt, x, y, w / sc, align, 0, sc, sc)
end
local function hpBadgeBar(cx, y, hp, maxHp, lv, team, bw)
    if not maxHp or maxHp <= 0 then return end
    local ratio = math.max(0, math.min(1, hp / maxHp))
    bw = bw or 96
    local bh, bs = 20, 26
    local total = bs + 4 + bw
    local x0 = cx - total / 2
    local fh = love.graphics.getFont():getHeight()
    -- 레벨 칸 (노란 네모)
    love.graphics.setColor(0.16, 0.10, 0.04); love.graphics.rectangle("fill", x0 - 1, y - 1, bs + 2, bs + 2, 5)
    love.graphics.setColor(1.00, 0.80, 0.20); love.graphics.rectangle("fill", x0 + 1, y + 1, bs - 2, bs - 2, 4)
    love.graphics.setColor(1, 0.93, 0.55); love.graphics.rectangle("fill", x0 + 3, y + 3, bs - 6, 5, 2)
    love.graphics.setColor(0.28, 0.16, 0.04)
    love.graphics.printf(tostring(lv or 1), x0, y + bs / 2 - fh * 0.72 / 2, bs / 0.72, "center", 0, 0.72, 0.72)
    -- 막대
    local bx, by = x0 + bs + 4, y + (bs - bh) / 2
    love.graphics.setColor(0.08, 0.06, 0.10, 0.85); love.graphics.rectangle("fill", bx - 1, by - 1, bw + 2, bh + 2, 6)
    local c = (team == "blue") and { 0.24, 0.56, 1.0 } or { 0.92, 0.22, 0.27 }
    if ratio > 0 then
        love.graphics.setColor(c[1], c[2], c[3]); love.graphics.rectangle("fill", bx, by, math.max(8, bw * ratio), bh, 5)
        love.graphics.setColor(1, 1, 1, 0.28); love.graphics.rectangle("fill", bx + 2, by + 2, math.max(0, bw * ratio - 4), 5, 2)
    end
    outlinedText(tostring(math.ceil(hp)), bx + 6, by + bh / 2 - fh * 0.78 / 2 - 1, bw - 8, "left", 0.78, { 1, 1, 1 })
end
local function drawBuildingHpBar(x, y, hp, maxHp, lv, team)
    if not maxHp or maxHp <= 0 then return end
    hpBadgeBar(x, y - 64, hp, maxHp, lv, team or "red", 92)
end

local function drawMiniProdBar(x, y, label, timer, interval, fillCol, textCol)
    local ratio = math.max(0, math.min(1, (timer or 0) / math.max(0.01, interval or 3.0)))
    local remain = math.max(0, (interval or 3.0) - (timer or 0))
    love.graphics.setColor(0, 0, 0, 0.82)
    love.graphics.rectangle("fill", x - 42, y, 84, 13, 3)
    love.graphics.setColor(fillCol[1], fillCol[2], fillCol[3], 0.92)
    love.graphics.rectangle("fill", x - 24, y + 2, 42 * ratio, 9, 2)
    love.graphics.setColor(textCol[1], textCol[2], textCol[3])
    love.graphics.printf(label, x - 42, y - 1, 18, "center")
    love.graphics.printf(string.format("%.1f", remain), x + 18, y - 1, 26, "center")
end

local function drawBuildingProductionGauge(slot)
    if slot.building == "barracks" then
        local yOff = slot.y + 42
        if slot.isProducingKnight then
            drawMiniProdBar(slot.x, yOff, "전", slot.knightSpawnTimer, slot.knightSpawnInterval, { 0.35, 0.78, 1.0 }, { 0.82, 0.95, 1.0 })
            yOff = yOff + 15
        end
        if slot.isProducingArcher then
            drawMiniProdBar(slot.x, yOff, "창", slot.archerSpawnTimer, slot.archerSpawnInterval, { 0.50, 0.70, 1.0 }, { 0.80, 0.90, 1.0 })
        end
        return
    end

    if not slot.isProducing or not slot.spawnInterval or slot.spawnInterval <= 0 then return end
    local ratio = math.max(0, math.min(1, slot.spawnTimer / slot.spawnInterval))
    local remain = math.max(0, slot.spawnInterval - slot.spawnTimer)
    local bx, by = slot.x - 28, slot.y + 42

    love.graphics.setColor(0, 0, 0, 0.80)
    love.graphics.rectangle("fill", bx, by, 56, 7, 3)
    love.graphics.setColor(0.99, 0.82, 0.32)
    love.graphics.rectangle("fill", bx + 1, by + 1, 54 * ratio, 5, 2)
    love.graphics.setColor(1.00, 0.95, 0.64)
    love.graphics.printf(string.format("%.1fs", remain), slot.x - 32, by + 7, 64, "center")
end

-- v0.16: 생산 표시 = 유닛 얼굴 동그라미 + 360도 진행 고리 + 현재/정원 숫자
local unitFaces = {}
local function unitFace(t)
    if unitFaces[t] == nil then
        local path = "art/units/faces/" .. t .. ".png"
        local im = false
        if love.filesystem.getInfo(path) then
            local ok, i = pcall(love.graphics.newImage, path)
            if ok then i:setFilter("linear", "linear"); im = i end
        end
        unitFaces[t] = im
    end
    return unitFaces[t] or nil
end

local function prodLines(slot, st)
    local L = {}
    if slot.building == "barracks" then
        table.insert(L, { t = st.warriorClass, alive = countAliveLine(slot, "warrior"), cap = st.knightCap,
                          tm = slot.knightSpawnTimer or 0, iv = slot.knightSpawnInterval or 3, on = slot.isProducingKnight })
        if st.lancerUnlocked then
            table.insert(L, { t = st.lancerClass, alive = countAliveLine(slot, "lancer"), cap = st.lancerCap,
                              tm = slot.archerSpawnTimer or 0, iv = slot.archerSpawnInterval or 3, on = slot.isProducingArcher })
        end
    elseif slot.building == "archery" then
        table.insert(L, { t = st.archerClass, alive = countAliveUnitsForSlotAndType(slot, st.archerClass), cap = st.archerCap, tm = slot.spawnTimer or 0, iv = slot.spawnInterval or 3, on = slot.isProducing })
    elseif slot.building == "mage_tower" then
        table.insert(L, { t = st.mageClass, alive = countAliveUnitsForSlotAndType(slot, st.mageClass), cap = st.mageCap, tm = slot.spawnTimer or 0, iv = slot.spawnInterval or 3, on = slot.isProducing })
    elseif slot.building == "griffin_nest" then
        table.insert(L, { t = st.griffinClass, alive = countAliveLine(slot, "griffin"), cap = st.griffinCap, tm = slot.spawnTimer or 0, iv = slot.spawnInterval or 3, on = slot.isProducing })
    end
    return L
end

local function drawProdBadges(slot, team, st, topY)
    local L = prodLines(slot, st)
    if #L == 0 then return false end
    -- v0.17: 작게 줄여 건물 지붕 가운데에 겹쳐 표시
    local R = 17
    local gap = 6
    local total = #L * R * 2 + (#L - 1) * gap
    local x0 = slot.x - total / 2 + R
    local cy = topY
    local tc = teamRGB(team)
    local fh = love.graphics.getFont():getHeight()
    for i, ln in ipairs(L) do
        local cx = x0 + (i - 1) * (R * 2 + gap)
        local full = ln.alive >= ln.cap
        -- 바탕 원
        love.graphics.setColor(0, 0, 0, 0.35)
        love.graphics.circle("fill", cx + 2, cy + 3, R + 4)
        love.graphics.setColor(0.12, 0.12, 0.20, 0.95)
        love.graphics.circle("fill", cx, cy, R + 3)
        love.graphics.setColor(tc[1] * 0.55, tc[2] * 0.55, tc[3] * 0.55, 1)
        love.graphics.circle("fill", cx, cy, R - 2)
        -- 얼굴
        local face = unitFace(ln.t)
        if face then
            if full then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.78, 0.77, 0.80) end
            local k = (R * 2 - 6) / face:getWidth()
            love.graphics.draw(face, cx, cy, 0, k, k, face:getWidth() / 2, face:getHeight() / 2)
        end
        -- 진행 고리 (12시 방향부터 시계 방향으로 360도)
        love.graphics.setLineWidth(4)
        love.graphics.setColor(0, 0, 0, 0.55)
        love.graphics.circle("line", cx, cy, R + 1)
        if full then
            love.graphics.setColor(0.99, 0.82, 0.34)
            love.graphics.circle("line", cx, cy, R + 1)
        else
            local ratio = 0
            if ln.on and ln.iv > 0 then ratio = math.max(0, math.min(1, ln.tm / ln.iv)) end
            if ratio > 0.01 then
                love.graphics.setColor(0.60, 0.93, 0.44)
                love.graphics.arc("line", cx, cy, R + 1, -math.pi / 2, -math.pi / 2 + ratio * math.pi * 2)
            end
        end
        love.graphics.setLineWidth(1)
        -- 현재 / 정원
        local txt = ln.alive .. "/" .. ln.cap
        local sc = 0.85
        love.graphics.setColor(0, 0, 0, 0.85)
        for ox = -2, 2, 2 do
            for oy = -2, 2, 2 do
                if ox ~= 0 or oy ~= 0 then love.graphics.printf(txt, cx - 40 + ox, cy + R - fh * sc * 0.45 + oy, 80 / sc, "center", 0, sc, sc) end
            end
        end
        if full then love.graphics.setColor(1.00, 0.88, 0.41) else love.graphics.setColor(1, 1, 1) end
        love.graphics.printf(txt, cx - 40, cy + R - fh * sc * 0.45, 80 / sc, "center", 0, sc, sc)
    end
    return true
end

local function drawBuildingLabels(slot, team, st)
    if slot.building == "mage_tower" then
        local alive = countAliveUnitsForSlotAndType(slot, st.mageClass)
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 28, slot.y + 34, 56, 16, 3)
        love.graphics.setColor(0.69, 0.68, 1.00); love.graphics.printf("마 " .. alive .. "/" .. st.mageCap, slot.x - 28, slot.y + 35, 56, "center")
    elseif slot.building == "barracks" then
        local kAlive, lAlive = countAliveLine(slot, "warrior"), countAliveLine(slot, "lancer")
        local txt = "전" .. kAlive .. "/" .. st.knightCap .. (st.lancerUnlocked and (" 창" .. lAlive .. "/" .. st.lancerCap) or "")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 46, slot.y + 34, 92, 16, 3)
        love.graphics.setColor(0.65, 0.92, 0.98); love.graphics.printf(txt, slot.x - 46, slot.y + 35, 92, "center")
    elseif slot.building == "archery" then
        local aAlive = countAliveUnitsForSlotAndType(slot, st.archerClass)
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 28, slot.y + 34, 56, 16, 3)
        love.graphics.setColor(0.63, 0.92, 0.58); love.graphics.printf("궁 " .. aAlive .. "/" .. st.archerCap, slot.x - 28, slot.y + 35, 56, "center")
    elseif slot.building == "griffin_nest" then
        local gAlive = countAliveLine(slot, "griffin")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 32, slot.y + 34, 64, 16, 3)
        love.graphics.setColor(1.00, 0.88, 0.41); love.graphics.printf("공중 " .. gAlive .. "/" .. st.griffinCap, slot.x - 32, slot.y + 35, 64, "center")
    elseif slot.building == "royal_guard_post" then
        local gAlive = countAliveUnitsForSlotAndType(slot, "RoyalGriffin")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 32, slot.y + 34, 64, 16, 3)
        love.graphics.setColor(1.00, 0.88, 0.41); love.graphics.printf("공중 " .. gAlive .. "/" .. st.griffinCap, slot.x - 32, slot.y + 35, 64, "center")
    elseif slot.building == "gm_tower" then
        local gmAlive = countAliveUnitsForSlotAndType(slot, "GrandMaster")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 32, slot.y + 34, 64, 16, 3)
        love.graphics.setColor(1.00, 0.84, 0.36); love.graphics.printf("정예 " .. gmAlive .. "/" .. st.grandMasterCap, slot.x - 32, slot.y + 35, 64, "center")
    end
end

-- v0.32 카드 대전: 성 · 방어 타워는 진영별 그림 (우리 = 벽돌, 상대 = 맵의 enemyCastle)
-- v0.43.0 건물 그림 = 진화 단계 그림 ("s1"~"s4") · key = "base"(캐슬) | "defense_tower"
-- 상대 건물도 내 단계와 같게 (공평)
local function styleOf(team, key)
    local id = "castle"
    if key == "defense_tower" then id = "defense_tower" end
    return "s" .. BuildingUp.level(Account, id)
end
local function drawBuilding(slot, team)
    local isBlue = (team == "blue")
    local st = getTeamState(team)
    local set = teamSet(team)
    local b = set and set.buildings[slot.building]
    if slot.crownTower then b = TeamArt.styleBuilding(styleOf(team, "defense_tower"), "defense_tower") or b end
    if slot.cardBld == "barracks" then b = TeamArt.styleBuilding("human", "barracks") or b end   -- v0.40.0
    if b then
        -- 팀 색상 건물 이미지 (밑면을 슬롯 아래쪽에 맞춤)
        local iw, ih = b.img:getDimensions()
        local bottom = slot.y + 30
        love.graphics.setColor(0, 0, 0, 0.22)
        love.graphics.ellipse("fill", slot.x, bottom - 2, iw * b.scale * 0.45, 7)
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(b.img, slot.x, bottom, 0, b.scale, b.scale, iw / 2, ih - 8)
        if (slot.hitT or 0) > 0 then
            love.graphics.setBlendMode("add")
            love.graphics.setColor(1, 1, 1, math.min(1, slot.hitT / 0.14) * 0.6)
            love.graphics.draw(b.img, slot.x, bottom, 0, b.scale, b.scale, iw / 2, ih - 8)
            love.graphics.setBlendMode("alpha")
            love.graphics.setColor(1, 1, 1)
        end
        local top = bottom - (ih - 8) * b.scale
        if isBlue then   -- v0.38 내 탑은 막대를 탑 아래에 (컨셉아트)
            hpBadgeBar(slot.x, bottom + 4, slot.hp, slot.maxHp, slot.lv, team, 92)
        else
            drawBuildingHpBar(slot.x, top + 30, slot.hp, slot.maxHp, slot.lv, team)
        end
        -- v0.16: 생산 건물은 얼굴 동그라미로 표시 (예전 글자·막대 대신)
        if slot.cardBld == "tower" then
            -- 방어탑: 남은 시간 막대 없음 (부서질 때까지)
        elseif slot.cardBld then
            -- v0.41.0 카드 건물: 예전 생산 표시(0/1) 대신 남은 시간 막대
            local fr = math.max(0, math.min(1, (slot.life or 0) / math.max(0.1, slot.lifeMax or 1)))
            local bw = 70
            love.graphics.setColor(0.05, 0.07, 0.15, 0.85)
            love.graphics.rectangle("fill", slot.x - bw / 2 - 2, top - 14, bw + 4, 10, 4, 4)
            love.graphics.setColor(1.0, 0.84, 0.43)
            love.graphics.rectangle("fill", slot.x - bw / 2, top - 12, bw * fr, 6, 3, 3)
            love.graphics.setColor(1, 1, 1)
        elseif not drawProdBadges(slot, team, st, top + (bottom - top) * 0.42) then
            drawBuildingLabels(slot, team, st)
            if slot.building ~= "defense_tower" then
                local saveY = slot.y
                slot.y = slot.y + 12
                drawBuildingProductionGauge(slot)
                slot.y = saveY
            end
        end
        return
    end

    -- (에셋 없을 때) 기존 도형 방식
    if slot.building == "mage_tower" then
        local img = isBlue and Assets.towerBlueImg or Assets.towerRedImg
        if img then love.graphics.setColor(1, 1, 1); love.graphics.draw(img, slot.x, slot.y - 6, 0, 0.55, 0.55, img:getWidth()/2, img:getHeight()/2)
        else love.graphics.setColor(0.61, 0.41, 0.91); love.graphics.rectangle("fill", slot.x - 20, slot.y - 24, 40, 48, 5) end
    elseif slot.building == "barracks" then
        local img = isBlue and Assets.barracksBlueImg or Assets.barracksRedImg
        if img then love.graphics.setColor(1, 1, 1); love.graphics.draw(img, slot.x, slot.y - 4, 0, 0.55, 0.55, img:getWidth()/2, img:getHeight()/2)
        else love.graphics.setColor(0.26, 0.55, 0.92); love.graphics.rectangle("fill", slot.x - 26, slot.y - 16, 52, 40, 5) end
    elseif slot.building == "royal_guard_post" then
        love.graphics.setColor(0.86, 0.71, 0.22); love.graphics.rectangle("fill", slot.x - 25, slot.y - 24, 50, 48, 6)
    elseif slot.building == "defense_tower" then
        love.graphics.setColor(0.35, 0.66, 0.36); love.graphics.rectangle("fill", slot.x - 20, slot.y - 22, 40, 44, 5)
    elseif slot.building == "gm_tower" then
        love.graphics.setColor(0.94, 0.66, 0.18); love.graphics.rectangle("fill", slot.x - 24, slot.y - 26, 48, 50, 6)
    end
    drawBuildingHpBar(slot.x, slot.y, slot.hp, slot.maxHp, slot.lv, team)
    drawBuildingLabels(slot, team, st)
    drawBuildingProductionGauge(slot)
end

local function drawWorker(w)
    local set = teamSet(w.team)
    local pawn = set and set.units.pawn
    local bob = 0
    if pawn then
        local anim = (w.state == "mining") and pawn.mine or (w.carryGold and pawn.carry or pawn.run) or pawn.idle
        local M = TeamArt.SIZE_MULT
        love.graphics.setColor(0, 0, 0, 0.22); love.graphics.ellipse("fill", w.x, w.y + 12, 10 * M, 4 * M)
        love.graphics.setColor(1, 1, 1)
        TeamArt.drawAnim(anim, w.x, w.y + 12, w.facing or 1, TeamArt.kindScale("pawn"), love.timer.getTime() + (w.animSeed or 0), 10)
    else
        local img = (w.team == "blue") and Assets.workerBlueImg or Assets.workerRedImg
        bob = (w.state == "mining") and math.sin(love.timer.getTime() * 14) * 2 or 0
        if img and #Assets.workerQuads > 0 then
            if w.team == "red" and Assets.workerRedTint then love.graphics.setColor(1.00, 0.55, 0.45) else love.graphics.setColor(1, 1, 1) end
            local _, _, fw, fh = Assets.workerQuads[1]:getViewport()
            local ws = 56 / fw
            love.graphics.draw(img, Assets.workerQuads[w.frame], w.x, w.y + bob, 0, w.facing * ws, ws, fw / 2, fh / 2)
        else
            local c = teamRGB(w.team)
            love.graphics.setColor(c[1], c[2], c[3]); love.graphics.rectangle("fill", w.x - 8, w.y - 4 + bob, 16, 14, 4)
            love.graphics.setColor(0.97, 0.82, 0.63); love.graphics.circle("fill", w.x, w.y - 10 + bob, 7)
        end
        if w.carryGold then love.graphics.setColor(1.00, 0.84, 0.31); love.graphics.circle("fill", w.x, w.y - 22, 6) end
    end
    local barUp = pawn and (12 - 41 * TeamArt.SIZE_MULT) or -29   -- 스프라이트 크기에 맞춘 바 높이
    if w.hp < w.maxHp then
        local ratio = math.max(0, w.hp / w.maxHp)
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", w.x - 12, w.y + barUp, 24, 4)
        love.graphics.setColor(0.98, 0.35, 0.30); love.graphics.rectangle("fill", w.x - 11, w.y + barUp + 1, 22 * ratio, 2)
    end
    if w.state == "mining" then
        local ratio = w.mineTimer / w.mineDuration
        love.graphics.setColor(0, 0, 0, 0.6); love.graphics.rectangle("fill", w.x - 14, w.y + barUp - 5, 28, 5)
        love.graphics.setColor(1.00, 0.84, 0.33); love.graphics.rectangle("fill", w.x - 13, w.y + barUp - 4, 26 * ratio, 3)
    end
end

-- v0.23.2 소환 마법진 그리기: ground = 바닥 마법진, 아니면 빛기둥 · 입자
local function drawSummonFx(ground)
    local now = love.timer.getTime()
    for _, e in ipairs(World.summonFx or {}) do
        local p = e.t / e.dur
        local a = math.min(1, p * 5) * math.min(1, (1 - p) * 3.3)
        local r = e.r * (0.55 + 0.45 * math.min(1, p * 3))
        local sq = 0.55
        if ground then
            love.graphics.setColor(0.42, 0.22, 0.70, 0.22 * a)
            love.graphics.ellipse("fill", e.x, e.y, r, r * sq)
            love.graphics.setLineWidth(3)
            love.graphics.setColor(0.73, 0.49, 0.99, 0.9 * a)
            love.graphics.ellipse("line", e.x, e.y, r, r * sq)
            love.graphics.setLineWidth(2)
            love.graphics.ellipse("line", e.x, e.y, r * 0.78, r * 0.78 * sq)
            -- 회전하는 룬 눈금
            local rot = now * 1.6
            for k = 0, 11 do
                local ang = rot + k * math.pi / 6
                local c, sn = math.cos(ang), math.sin(ang)
                love.graphics.line(e.x + c * r * 0.80, e.y + sn * r * 0.80 * sq, e.x + c * r * 0.96, e.y + sn * r * 0.96 * sq)
            end
            -- 반대로 도는 육각별
            for tri = 0, 1 do
                local pts = {}
                for k = 0, 2 do
                    local ang = -now * 1.1 + tri * math.pi / 3 + k * 2 * math.pi / 3
                    pts[#pts + 1] = e.x + math.cos(ang) * r * 0.74
                    pts[#pts + 1] = e.y + math.sin(ang) * r * 0.74 * sq
                end
                love.graphics.polygon("line", pts)
            end
            love.graphics.setLineWidth(1)
        else
            love.graphics.setBlendMode("add")
            World.uprightBegin(e.x, e.y)
            local h = e.r * 2.4 * math.min(1, p * 4)
            for k = 1, 4 do
                local w = r * (0.9 - k * 0.18)
                love.graphics.setColor(0.59, 0.35, 0.87, 0.16 * a)
                love.graphics.rectangle("fill", e.x - w / 2, e.y - h * (1 - k * 0.12), w, h * (1 - k * 0.12), w / 2)
            end
            -- 떠오르는 영혼 입자
            for k = 1, 10 do
                local seed = k * 37.1 + e.x * 0.13
                local px = e.x + math.sin(seed) * r * 0.7
                local rise = (p * 1.6 + (k % 5) * 0.17) % 1
                local py = e.y - rise * e.r * 2.2
                love.graphics.setColor(0.81, 0.58, 1.00, (1 - rise) * 0.85 * a)
                love.graphics.circle("fill", px, py, 2.5 + (k % 3))
            end
            World.uprightEnd()
            love.graphics.setBlendMode("alpha")
        end
    end
end

local function drawUnitHpBar(u, x, topY)
    local hpRatio = math.max(0, u.hp / u.maxHp)
    local c = teamRGB(u.team)
    if World.castleBaked then c = (u.team == "blue") and { 0.25, 0.62, 1.0 } or { 1.0, 0.27, 0.27 } end   -- v0.46.1 도트 맵: 발밑 고리와 같은 팀 색
    love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", x - 14, topY, 30, 6)
    love.graphics.setColor(c[1], c[2], c[3]); love.graphics.rectangle("fill", x - 13, topY + 1, 28 * hpRatio, 4)
    -- v0.13 유닛 레벨 배지
    if u.lv then
        love.graphics.setColor(c[1] * 0.6, c[2] * 0.6, c[3] * 0.6, 0.95); love.graphics.rectangle("fill", x - 27, topY - 3, 13, 12, 3)
        love.graphics.setColor(1, 1, 1); love.graphics.print(tostring(u.lv), x - 24, topY - 4, 0, 0.62, 0.62)
    end
end

local function drawUnit(u)
    local set = teamSet(u.team)
    local kind = u.artKind or TeamArt.unitKind(u.type, u.trait)
    u.artKind = kind
    local spr = set and set.units[kind]
    if set and not spr and u.exUnit then
        -- v0.24.0 전용 유닛 그림이 아직 없으면 따르는 기본 유닛 그림으로 대신 그림
        kind = TeamArt.unitKind(BT(u.type))
        spr = set.units[kind]
    end
    if spr then
        local sc = TeamArt.kindScale(kind) * UnitCatalog.sizeOf(u.type)   -- v0.40.0 큰 유닛은 크게
        local lift = u.isAir and (18 + math.sin(love.timer.getTime() * 4 + u.bobOffset) * 3) or 0
        -- 그림자 (공중 유닛은 떠 있는 만큼 작고 옅게)
        local M = TeamArt.SIZE_MULT
        lift = lift * M
        if (u.cheerUntil or 0) > love.timer.getTime() and (u.atkAnimT or 0) <= 0 then   -- v0.46.1 뒤에서 응원: 폴짝폴짝
            lift = lift + math.abs(math.sin(love.timer.getTime() * 2.0 + u.bobOffset * 3)) * 13   -- 감독님: 처음보다 3배 느리게 (1초에 0.6번)
        end
        -- v0.24.0 기본 영웅(king 그림)이 작아진 만큼 발밑 고리 · 몸 빛도 함께 줄임 (오라 범위 원은 실제 효과 범위라 그대로)
        local hv = TeamArt.heroDecoScale(kind)
        if u.trait == "king" then
            -- v0.23.2 영웅 오라: 영웅 고유 색 범위 + 퍼져 나가는 물결 + 몸 주변 빛
            local hc = u.heroColor or { 1.00, 0.84, 0.36 }
            local now = love.timer.getTime()
            local pulse = 0.5 + 0.5 * math.sin(now * 3)
            love.graphics.setColor(hc[1], hc[2], hc[3], 0.09 + 0.05 * pulse)
            love.graphics.ellipse("fill", u.x, u.y + 14, 144, 144 * 0.62)
            love.graphics.setColor(hc[1], hc[2], hc[3], 0.65)
            love.graphics.setLineWidth(2.5); love.graphics.ellipse("line", u.x, u.y + 14, 144, 144 * 0.62)
            for k = 0, 1 do
                local w = (now * 0.55 + k * 0.5) % 1
                love.graphics.setColor(hc[1], hc[2], hc[3], 0.55 * (1 - w))
                love.graphics.ellipse("line", u.x, u.y + 14, 30 * hv + (144 - 30 * hv) * w, (30 * hv + (144 - 30 * hv) * w) * 0.62)
            end
            love.graphics.setLineWidth(1)
            love.graphics.setBlendMode("add")
            love.graphics.setColor(hc[1], hc[2], hc[3], 0.30 + 0.15 * pulse)
            love.graphics.ellipse("fill", u.x, u.y + 14 - 4 * hv, 30 * M * hv, 11 * M * hv)
            love.graphics.setBlendMode("alpha")
        elseif u.auraColor then
            -- 오라를 받는 아군: 발밑에 영웅 색 빛
            local hc = u.auraColor
            love.graphics.setBlendMode("add")
            love.graphics.setColor(hc[1], hc[2], hc[3], 0.28 + 0.12 * math.sin(love.timer.getTime() * 4 + u.bobOffset))
            love.graphics.ellipse("fill", u.x, u.y + 14, 15 * M, 5 * M)
            love.graphics.setBlendMode("alpha")
        end
        love.graphics.setColor(0, 0, 0, u.isAir and 0.16 or 0.24)
        love.graphics.ellipse("fill", u.x, u.y + 14, (u.isAir and 10 or 13) * M, (u.isAir and 3 or 4) * M)
        if World.castleBaked and not u.isAir then
            -- v0.46.1 도트 맵: 발밑 팀 색 고리 (우리 = 파랑 · 상대 = 빨강) — 겹쳐도 편 구분
            local tc = (u.team == "blue") and { 0.25, 0.62, 1.0 } or { 1.0, 0.27, 0.27 }
            local rw, rh = 22 * UnitCatalog.sizeOf(u.type), 8 * UnitCatalog.sizeOf(u.type)
            love.graphics.setColor(tc[1], tc[2], tc[3], 0.28); love.graphics.ellipse("fill", u.x, u.y + 14, rw, rh)
            love.graphics.setColor(tc[1], tc[2], tc[3], 0.95); love.graphics.setLineWidth(3)
            love.graphics.ellipse("line", u.x, u.y + 14, rw, rh); love.graphics.setLineWidth(1)
        end
        if u.trait == "king" then   -- 영웅 발밑 팀 색 고리 (같은 영웅이 양쪽에 나와도 구분)
            local tc = teamRGB(u.team)
            love.graphics.setColor(tc[1], tc[2], tc[3], 0.9)
            love.graphics.setLineWidth(3); love.graphics.ellipse("line", u.x, u.y + 14, 24 * M * hv, 8 * M * hv); love.graphics.setLineWidth(1)
        end
        -- 상태별 애니메이션: 공격 > 이동 > 대기
        local anim, prog
        if (u.castAnimT or 0) > 0 and spr.cast then   -- v0.23.3 영웅 스킬 시전 동작 (그림이 있을 때만)
            anim, prog = spr.cast, 1 - u.castAnimT / (u.castAnimDur or 0.9)
        elseif (u.atkAnimT or 0) > 0 and spr.attack then
            anim, prog = spr.attack, 1 - u.atkAnimT / (u.atkAnimDur or 0.4)
        elseif (u.movedT or 0) > 0 and spr.run then
            anim = spr.run
            if u.type == "PetPuppy" then
                local nowT = love.timer.getTime()
                if nowT > (u.dustT or 0) then
                    u.dustT = nowT + 0.22
                    spawnSpriteFx("dust", u.x - (u.facing or 1) * 26, u.y + 12, 0.32, 0.4)
                end
            end
        elseif kind == "catapult" and spr.load and (u.atkTimer or 0) > 0 then
            anim, prog = spr.load, math.max(0, math.min(1, 1 - u.atkTimer / math.max(0.1, u.atkSpeed)))   -- 돌 장전
        else
            anim = spr.idle or spr.run
        end
        -- v0.45.0 세로 전장: 화면 위로 가면 뒷모습, 아래로 가면 앞모습 (그림이 있는 유닛만)
        local isRun = (anim == spr.run)
        local lungeY = 0
        local fac = u.facing or 1
        local px8 = false
        if spr.walk_s then
            -- v0.46.0 PixelLab 8방향: 방향 키(없으면 우리 편은 위, 상대는 아래를 봄) + 서쪽은 반전
            local d = u.dir8 or ((u.team == "blue") and "n" or "s")
            fac = u.dir8m and -1 or 1
            local a8
            if (u.cheerUntil or 0) > love.timer.getTime() and anim ~= spr.attack and anim ~= spr.cast and spr["atk_" .. d] then
                -- v0.46.1 응원: 무기를 들었다 내렸다 (공격 그림 앞부분을 천천히 반복)
                a8 = spr["atk_" .. d]
                local cyc = (love.timer.getTime() * 0.5 + u.bobOffset) % 1   -- 천천히 무기 흔들기 (2초에 한 번)
                prog = 0.45 * (1 - math.abs(cyc * 2 - 1))
            elseif anim == spr.attack or anim == spr.cast then a8 = spr["atk_" .. d]
            elseif anim == spr.run then a8 = spr["walk_" .. d]
            else a8 = spr["walk_" .. d]; prog = 0 end
            if a8 then
                anim = a8; px8 = true
                -- v0.46.0 도트 맵: 확정 시안(game_screen_full4)과 같은 유닛 크기 · 큰 유닛 배율만 유지
                if World.bgDotBottom then sc = (World.mapH / 512) * (128 / (a8.size or 128)) * UnitCatalog.sizeOf(u.type) / (a8.rs or 1) end   -- 시안과 같은 크기 (176칸 그림 → 128도트)
            end
        end
        if (not px8) and World.viewRot and u.vface and spr.runUp and spr.runDown then
            local up = u.vface > 0
            if anim == spr.attack then
                local a2 = spr.attackDown
                if up then a2 = spr.attackUp end   -- (한쪽만 있을 때 반대쪽 그림이 나오지 않게)
                if a2 then anim = a2
                else
                    -- 공격 그림이 없으면 걷기 그림으로 목표 쪽(위/아래)으로 찌르듯 튀어나갔다 돌아옴
                    local p = prog or 0
                    anim = up and spr.runUp or spr.runDown
                    local amt = 10
                    if (u.range or 0) >= 90 then amt = -4 end   -- 활 · 마법: 쏠 때 살짝 뒤로 반동
                    lungeY = (up and -1 or 1) * math.sin(math.min(1, p * 1.5) * math.pi) * amt * TeamArt.SIZE_MULT
                end
            elseif anim == spr.run then
                anim = up and spr.runUp or spr.runDown
            elseif anim == spr.idle then
                anim, prog = (up and spr.runUp or spr.runDown), 0
            end
        end
        -- 화상/둔화/저주/광폭화 상태를 색으로 살짝 표시
        if u.burnTimer > 0 then love.graphics.setColor(0.97, 0.79, 0.60)
        elseif u.slowTimer > 0 then love.graphics.setColor(0.79, 0.90, 0.93)
        elseif (u.weakenTimer or 0) > 0 then love.graphics.setColor(0.69, 0.70, 1.00)
        elseif (u.frenzyTimer or 0) > 0 then love.graphics.setColor(1.00, 0.84, 0.65)
        else love.graphics.setColor(1, 1, 1) end
        local ymul = nil
        if (u.riseT or 0) > 0 then   -- v0.23.2 해골이 땅에서 솟아오름
            local rp = 1 - u.riseT / (u.riseDur or 0.75)
            ymul = 0.15 + 0.85 * rp
            local r, g, b = love.graphics.getColor()
            love.graphics.setColor(r * 0.8, g * 0.6, b, 0.35 + 0.65 * rp)
        end
        local afps = isRun and 11 or 8
        if px8 then   -- v0.46.0 도트 유닛: 걸음 속도를 이동 속도에 맞춤 (6프레임 한 걸음, 너무 빠른 발 방지)
            afps = math.max(1.75, math.min(3, 2.25 * (u.speed or 56) / 56))   -- v0.46.1 감독님: 4.5 → 2.25장/초 (2배 느리게)
        end
        TeamArt.drawAnim(anim, u.x, u.y + 14 - lift + lungeY, fac, sc, love.timer.getTime() + u.bobOffset, afps, prog, ymul)
        if (u.hitT or 0) > 0 then   -- 맞는 순간 하얗게 번쩍
            love.graphics.setBlendMode("add")
            love.graphics.setColor(1, 1, 1, math.min(1, u.hitT / 0.14) * 0.9)
            TeamArt.drawAnim(anim, u.x, u.y + 14 - lift + lungeY, fac, sc, love.timer.getTime() + u.bobOffset, afps, prog)
            love.graphics.setBlendMode("alpha")
        end
        if u.burnTimer > 0 then   -- 화상: 작은 불꽃
            local sh = TeamArt.shared()
            local fa = sh and sh.fx.fire
            if fa then
                love.graphics.setColor(1, 1, 1, 0.9)
                local idx = math.floor(love.timer.getTime() * 12 + u.bobOffset) % #fa.quads + 1
                love.graphics.draw(fa.img, fa.quads[idx], u.x, u.y + 6 - lift, 0, 0.4 * M, 0.4 * M, fa.size / 2, fa.size * 0.8)
            end
        end
        if u.elemFxT > 0 then   -- v0.20.2 속성 효과 1초 (불 · 얼음 · 바람 · 번개)
            local ea = math.min(1, u.elemFxT / 0.3)
            local tt = love.timer.getTime() * 10 + u.bobOffset
            local bx, by = u.x, u.y + 14 - lift
            local bh = (spr.idle and spr.idle.size or 192) * 0.36 * sc
            if u.elemFx == "fire" then
                local sh = TeamArt.shared()
                local fa = sh and sh.fx.fire
                love.graphics.setBlendMode("add")
                love.graphics.setColor(1.00, 0.41, 0.28, 0.35 * ea)
                love.graphics.ellipse("fill", bx, by - bh * 0.45, 16 * M, bh * 0.55)
                love.graphics.setBlendMode("alpha")
                if fa then
                    for k = 0, 2 do
                        love.graphics.setColor(1, 1, 1, 0.95 * ea)
                        local idx = math.floor(tt * 1.2 + k * 3) % #fa.quads + 1
                        love.graphics.draw(fa.img, fa.quads[idx], bx + (k - 1) * 9 * M, by - bh * (0.15 + 0.2 * (k % 2)), 0, 0.5 * M, 0.5 * M, fa.size / 2, fa.size * 0.8)
                    end
                end
            elseif u.elemFx == "ice" then
                local w, h = 30 * M, bh + 6
                love.graphics.setColor(0.57, 0.85, 0.94, 0.45 * ea)
                love.graphics.rectangle("fill", bx - w / 2, by - h, w, h, 6)
                love.graphics.setColor(0.87, 0.96, 0.95, 0.9 * ea)
                love.graphics.setLineWidth(2)
                love.graphics.rectangle("line", bx - w / 2, by - h, w, h, 6)
                love.graphics.line(bx - w / 2 + 5, by - h + 6, bx - w / 2 + 12, by - h + 18)
                love.graphics.line(bx + w / 2 - 8, by - h * 0.6, bx + w / 2 - 4, by - h * 0.45)
                love.graphics.setLineWidth(1)
                love.graphics.setColor(1, 1, 1, 0.9 * ea)
                love.graphics.polygon("fill", bx - 6, by - h, bx - 2, by - h - 9, bx + 2, by - h)
                love.graphics.polygon("fill", bx + 5, by - h, bx + 8, by - h - 6, bx + 11, by - h)
            elseif u.elemFx == "wind" then
                love.graphics.setColor(0.88, 0.98, 0.93, 0.8 * ea)
                love.graphics.setLineWidth(2)
                for k = 0, 2 do
                    local r = (12 + k * 6) * M
                    local a0 = tt * 0.8 + k * 2.1
                    love.graphics.arc("line", "open", bx, by - bh * (0.25 + k * 0.22), r, a0, a0 + 2.2)
                end
                love.graphics.setLineWidth(1)
            elseif u.elemFx == "shock" then
                love.graphics.setColor(1.00, 0.91, 0.41, 0.9 * ea)
                love.graphics.setLineWidth(2)
                for k = 0, 1 do
                    local sx = bx + (k == 0 and -12 or 12) * M
                    local j = (math.floor(tt) % 2 == 0) and 4 or -4
                    love.graphics.line(sx, by - bh, sx + j, by - bh * 0.7, sx - j, by - bh * 0.45, sx + j, by - bh * 0.2)
                end
                love.graphics.setLineWidth(1)
            end
        end
        if u.trait == "healer" then
            love.graphics.setBlendMode("add")
            local g = 0.18 + 0.10 * math.sin(love.timer.getTime() * 4 + u.bobOffset)
            love.graphics.setColor(1.00, 0.94, 0.61, g)
            love.graphics.circle("fill", u.x, u.y - 6 - lift, 15 * M)
            love.graphics.setBlendMode("alpha")
        end
        if u.isSummon then   -- 소환 유닛은 반투명 오라
            love.graphics.setColor(0.70, 0.50, 1.00, 0.25); love.graphics.circle("line", u.x, u.y + 6 - lift, 16 * M)
        end
        -- v0.24.0 영웅 전용 유닛(u_)도 새 그림이라 키가 큼 → 막대를 머리 위로
        local tallArt = (string.sub(kind, 1, 5) == "hero_") or (string.sub(kind, 1, 2) == "u_")
        local bodyH = (spr.idle and spr.idle.size or 192) * (tallArt and 0.62 or 0.42) * sc   -- v0.22 새 영웅은 키가 커서 막대를 머리 위로
        drawUnitHpBar(u, u.x, u.y + 14 - lift - bodyH - 6)
        u.headY = u.y + 14 - lift - bodyH - 6   -- v0.23.3 외침 말풍선 위치
        -- v0.46.1 코믹 말풍선 (톡 튀어나왔다 사라짐)
        if u.emote then
            local e = u.emote
            local age = love.timer.getTime() - e.t0
            if age > e.dur then u.emote = nil
            else
                if World.emoteImg == nil then
                    local ok, im = pcall(love.graphics.newImage, "art/ui_px/emotes.png")
                    World.emoteImg = ok and im or false
                    if ok then im:setFilter("nearest", "nearest"); World.emoteQ = {}
                        for k = 0, 6 do World.emoteQ[k] = love.graphics.newQuad(k * 16, 0, 16, 16, im:getWidth(), im:getHeight()) end end
                end
                if World.emoteImg then
                    local pop = math.min(1, age / 0.12)
                    local out = math.max(0, math.min(1, (e.dur - age) / 0.2))
                    local k = 3.6 * (0.6 + 0.4 * pop) * (1 + 0.15 * math.max(0, 1 - age / 0.2))
                    local bob = math.sin(age * 6) * 1.5
                    love.graphics.setColor(1, 1, 1, out)
                    love.graphics.draw(World.emoteImg, World.emoteQ[EMOTE_IDX[e.id] or 0], u.x + 14, u.headY - 4 + bob, 0, k, k, 8, 16)
                    love.graphics.setColor(1, 1, 1)
                end
            end
        end
        return
    end

    -- (에셋 없을 때) 기존 도형 방식
    local isGriffin = (u.type == "RoyalGriffin")
    local bob = math.sin(love.timer.getTime() * (isGriffin and 9 or 6) + u.bobOffset) * (isGriffin and 4 or 2)
    local scale = (u.type == "GrandMaster") and 1.35 or (isGriffin and 1.22 or 1.0)
    local c = teamRGB(u.team)
    love.graphics.setColor(c[1], c[2], c[3], 0.75)
    love.graphics.ellipse("fill", u.x, u.y + (isGriffin and 20 or 13) * scale, 14 * scale, 6 * scale)
    local drawY = u.y - (isGriffin and 8 or 0) + bob
    love.graphics.setColor(u.color[1], u.color[2], u.color[3])
    love.graphics.rectangle("fill", u.x - 10 * scale, drawY - 8 * scale, 20 * scale, 18 * scale, 5)
    love.graphics.setColor(0.99, 0.84, 0.65); love.graphics.circle("fill", u.x, drawY - 14 * scale, 7 * scale)
    love.graphics.setColor(0.10, 0.11, 0.17); love.graphics.printf(u.mark or "?", u.x - 16, drawY - 7 * scale, 32, "center")
    drawUnitHpBar(u, u.x, drawY - 28 * scale)
end


-- v0.20 펫 (1~9단계 동행 그림 · 10단계 빛기둥 · 재출격 시간)
local PET_KIND = { mole = "pet_mole", boar = "pet_boar", owl = "pet_owl", fox = "pet_fox", turtle = "pet_turtle", puppy = "pet_puppy" }

local function drawBaseHpBar(x, y, hp, isBlue, topY)
    local team = isBlue and "blue" or "red"
    -- v0.38 컨셉아트: 본성도 레벨 칸 + 숫자 + 팀 색 막대 (적 성은 아래 · 내 성은 위)
    local by = y + 46
    if isBlue and topY then by = topY - 12 end
    hpBadgeBar(x, by, hp, baseMax(team), World.baseLv and World.baseLv[team] or 1, team, 140)
end

-- v0.23.3 성 위 일꾼 표시: 건물 생산 표시와 같은 모양 (일꾼 얼굴 동그라미 + 다음 일꾼까지 360도 고리 + 현재/정원)
-- 현재 = 살아 있는 일꾼 · 정원 = 가진 일꾼(부활 대기 포함, 위쪽 정보 띠의 "일꾼 n/m"과 같음).
-- 자동 생산 중(초반 3명까지)이면 정원은 그 목표 수 · 고리는 부활 대기 > 자동 생산 순으로 다음 일꾼까지의 진행
local pawnFaceQuads = {}

-- 영웅 아트셋 시트가 있으면 상태별 애니메이션(대기/이동/시전/사망)으로 그림
-- 본성 (팀 색상 성)
local function drawBase(team)
    local pos = (team == "blue") and World.blueBasePos or World.redBasePos
    local hp = (team == "blue") and World.blueBaseHp or World.redBaseHp
    local set = teamSet(team)
    local b = set and set.buildings.base
    b = TeamArt.styleBuilding(styleOf(team, "base"), "base") or b
    local baseTop = nil
    love.graphics.setColor(1, 1, 1)
    if World.castleBaked then
        -- v0.46.0 도트 맵: 성은 바닥 그림에 있음 → 체력 막대만 (내 성 = 성 위 · 적 성 = 성 아래)
        local s = World.viewScale or 1
        if team == "blue" then
            drawBaseHpBar(pos.x, pos.y, hp, true, pos.y - (World.blueCastleTop or 170) / s)
        else
            drawBaseHpBar(pos.x, pos.y + ((World.redBarDY or 46) - 46) / s, hp, false)
        end
        return
    end
    if b then
        local iw, ih = b.img:getDimensions()
        love.graphics.draw(b.img, pos.x, pos.y + 40, 0, b.scale, b.scale, iw / 2, ih - 8)
        local ht = 0
        if World.baseHitT and World.baseHitT[team] then ht = World.baseHitT[team] end
        if ht > 0 then
            love.graphics.setBlendMode("add")
            love.graphics.setColor(0.99, 0.92, 0.83, math.min(1, ht / 0.14) * 0.45)
            love.graphics.draw(b.img, pos.x, pos.y + 40, 0, b.scale, b.scale, iw / 2, ih - 8)
            love.graphics.setBlendMode("alpha")
            love.graphics.setColor(1, 1, 1)
        end
        -- v0.23.3 성 지붕 가운데에 일꾼 표시 (건물 표시와 같은 높이 비율)
        local bottom = pos.y + 40
        local top = bottom - (ih - 8) * b.scale
        baseTop = top
    else
        local img = (team == "blue") and Assets.baseBlue or Assets.baseRed
        if img then love.graphics.draw(img, pos.x, pos.y, 0, 0.55, 0.55, img:getWidth()/2, img:getHeight()/2) end
    end
    drawBaseHpBar(pos.x, pos.y, hp, team == "blue", baseTop)
end

-- 투사체(화살·돌) · 스프라이트 이펙트(폭발·회복·불꽃·먼지)
local function drawProjectilesAndFx()
    local sh = TeamArt.shared()
    for _, p in ipairs(World.projectiles or {}) do
        local t = math.min(1, p.t / p.dur)
        local x = p.x1 + (p.x2 - p.x1) * t
        local arc = (p.kind == "stone") and 70 or ((string.sub(p.kind, 1, 2) == "p_") and 8 or 18)
        local y = p.y1 + (p.y2 - p.y1) * t - math.sin(t * math.pi) * arc
        love.graphics.setColor(1, 1, 1)
        if p.kind == "arrow" and sh and sh.arrow then
            local dy = (p.y2 - p.y1) - math.cos(t * math.pi) * math.pi * arc
            local ang = math.atan2(dy, p.x2 - p.x1)
            love.graphics.draw(sh.arrow, x, y, ang, 0.5, 0.5, 32, 32)
        elseif (p.kind == "p_fire" or (p.kind == "p_water" and not p.tint)) and PxFx.DEFS.proj_fire then
            -- v0.42.0 마법탄 (pixelfx): 불 = 화염탄 · 물/얼음 = 얼음창
            local dy = (p.y2 - p.y1) - math.cos(t * math.pi) * math.pi * arc
            local ang = math.atan2(dy, p.x2 - p.x1)
            if p.kind == "p_fire" then PxFx.drawProj("proj_fire", x, y, ang, 0.75, p.t)
            else PxFx.drawProj("proj_ice", x, y, ang, 0.65, p.t) end
        elseif sh and sh.proj and sh.proj[p.kind] then
            -- v0.16 마법탄 (진행 방향으로 회전 · 바람은 빙글빙글)
            local im = sh.proj[p.kind]
            local ang = math.atan2(p.y2 - p.y1, p.x2 - p.x1)
            if p.kind == "p_wind" then ang = p.t * 18 end
            if p.kind == "p_arcane" then love.graphics.setColor(0.81, 0.58, 1.00) end
            local k = 54 / math.max(im:getWidth(), im:getHeight())
            love.graphics.setBlendMode("add")
            -- v0.24.0 색 마법탄: 빛 번짐도 같은 색
            if p.tint then love.graphics.setColor(p.tint[1], p.tint[2], p.tint[3], 0.55) else love.graphics.setColor(1, 1, 1, 0.35) end
            love.graphics.draw(im, x, y, ang, k * 1.35, k * 1.35, im:getWidth() / 2, im:getHeight() / 2)
            love.graphics.setBlendMode("alpha")
            if p.tint then love.graphics.setColor(p.tint[1], p.tint[2], p.tint[3])
            elseif p.kind == "p_arcane" then love.graphics.setColor(0.81, 0.58, 1.00) else love.graphics.setColor(1, 1, 1) end
            love.graphics.draw(im, x, y, ang, k, k, im:getWidth() / 2, im:getHeight() / 2)
        elseif p.kind == "stone" and sh and sh.stone then
            local idx = math.floor(p.t * 12) % #sh.stone.quads + 1
            love.graphics.draw(sh.stone.img, sh.stone.quads[idx], x, y, 0, 0.35, 0.35, sh.stone.size / 2, sh.stone.size / 2)
        else
            love.graphics.setColor(0.97, 0.91, 0.63); love.graphics.circle("fill", x, y, 3)
        end
    end
    for _, e in ipairs(World.spriteFx or {}) do
        local a = sh and sh.fx[e.kind]
        if a and e.t >= 0 then
            love.graphics.setColor(1, 1, 1, e.alpha or 1)
            local n = #a.quads
            local idx = math.min(n, math.floor(e.t / e.dur * n) + 1)
            love.graphics.draw(a.img, a.quads[idx], e.x, e.y, 0, e.scale, e.scale, a.size / 2, a.size / 2)
        end
    end
    -- v0.42.0 픽셀 이펙트 (스킬 · 타격 · 마법 착탄 · 처치 · 건물 폭발)
    -- v0.43.0 저주받은 땅: 보라 원 + 도는 룬
    for _, c in ipairs(World.curses or {}) do
        local a = math.min(1, c.t / 2)
        local tt = love.timer.getTime()
        love.graphics.setColor(0.45, 0.15, 0.6, 0.28 * a)
        love.graphics.circle("fill", c.x, c.y, c.r)
        love.graphics.setLineWidth(4)
        love.graphics.setColor(0.75, 0.4, 1.0, 0.7 * a)
        love.graphics.circle("line", c.x, c.y, c.r * (0.92 + 0.05 * math.sin(tt * 3)))
        for k = 0, 5 do
            local ang = tt * 0.8 + k * math.pi / 3
            love.graphics.circle("fill", c.x + math.cos(ang) * c.r * 0.7, c.y + math.sin(ang) * c.r * 0.7, 7)
        end
        love.graphics.setLineWidth(1)
    end
    local pxRot = 0
    if World.viewRot then pxRot = math.pi / 2 end
    PxFx.draw(pxRot)
    -- v0.24.0 치명타 별 터짐
    drawCritFx(sh)
end




-- v0.23.3 영웅 스킬 외침: 머리 위 말풍선 (월드 좌표)
local function drawHeroShoutBubbles()
    local font = love.graphics.getFont()
    local vsc = World.viewScale or 1
    local minY = (100 - (World.viewOY or 0)) / vsc   -- 위 HUD에 가리지 않게
    for _, u in ipairs(World.units) do
        if u.trait == "king" and u.hp > 0 and (u.shoutT or 0) > 0 and u.shoutText ~= "" then
            local a = math.min(1, u.shoutT / 0.3)
            local pop = math.min(1, (1.6 - u.shoutT) / 0.15)
            local sc = 0.85 + 0.1 * (1 - pop)   -- 글자 최소 배율(0.85) 이상 · 처음에 살짝 커졌다 줄어듦
            local tw = font:getWidth(u.shoutText) * sc
            local bw = tw + 28
            local bh = font:getHeight() * sc + 16
            local bx = math.max(8, math.min(World.mapW - bw - 8, u.x - bw / 2))
            if World.viewRot then bx = u.x - bw / 2 end
            local by = (u.headY or (u.y - 80)) - bh - 20
            -- v0.23.3 위쪽 배너(외침 띠 · 안내 배너)에 가리면 영웅 발밑 아래에 말풍선 (꼬리는 위로)
            local bannerOn = (World.heroShouts and #World.heroShouts > 0) or UI.drawBanner.timer > 0
            local topLimit = bannerOn and ((260 - (World.viewOY or 0)) / vsc) or minY
            local below = by < topLimit
            if World.viewRot then below = false end
            if below then by = u.y + 30 end
            World.uprightBegin(u.x, u.y)
            local tc = teamRGB(u.team)
            local tipX = math.max(bx + 14, math.min(bx + bw - 14, u.x))
            love.graphics.setColor(0, 0, 0, 0.3 * a)
            love.graphics.rectangle("fill", bx + 3, by + 4, bw, bh, 12)
            love.graphics.setColor(1, 1, 1, 0.97 * a)
            if below then love.graphics.polygon("fill", tipX - 10, by + 1, tipX + 10, by + 1, tipX, by - 14)
            else love.graphics.polygon("fill", tipX - 10, by + bh - 1, tipX + 10, by + bh - 1, tipX, by + bh + 14) end
            love.graphics.rectangle("fill", bx, by, bw, bh, 12)
            love.graphics.setColor(tc[1], tc[2], tc[3], 0.95 * a)
            love.graphics.setLineWidth(3)
            love.graphics.rectangle("line", bx, by, bw, bh, 12)
            love.graphics.setLineWidth(1)
            love.graphics.setColor(0.12, 0.08, 0.10, a)
            love.graphics.printf(u.shoutText, bx - 150, by + 8, (bw + 300) / sc, "center", 0, sc, sc)   -- 넉넉한 폭: 한 줄 유지
            World.uprightEnd()
        end
    end
end

-- v0.23.3 영웅 스킬 외침: 화면 위쪽 띠 배너 (내 영웅 = 파랑 · 적 영웅 = 빨강)
local function drawHeroShoutBanners(W)
    if not World.heroShouts or #World.heroShouts == 0 then return end
    local font = love.graphics.getFont()
    local fh = font:getHeight()
    local baseY = 122   -- v0.25 세로 전투: 위 정보 막대 바로 아래
    if UI.drawBanner.timer > 0 or World.aimSkill then baseY = 180 end   -- 안내 배너와 겹치지 않게
    for i, sh in ipairs(World.heroShouts) do
        local isBlue = (sh.team == "blue")
        local el = sh.dur - sh.t
        local a = math.min(1, sh.t / 0.3)
        local slide = math.min(1, el / 0.18)
        local h = 72
        local ts = math.min(1, 540 / math.max(1, font:getWidth(sh.text)))   -- v0.25 세로 화면 폭(720)에 맞춤
        local w = 96 + font:getWidth(sh.text) * ts + 32
        local x = W / 2 - w / 2 + (1 - slide) * (isBlue and -160 or 160)
        local y = baseY + (i - 1) * (h + 8)
        local fill = isBlue and { 0.00, 0.28, 0.66 } or { 0.61, 0.14, 0.17 }
        local edge = isBlue and { 0.55, 0.82, 1.0 } or { 1.0, 0.55, 0.50 }
        love.graphics.setColor(0, 0, 0, 0.35 * a)
        love.graphics.rectangle("fill", x + 4, y + 5, w, h, 14)
        love.graphics.setColor(fill[1], fill[2], fill[3], 0.9 * a)
        love.graphics.rectangle("fill", x, y, w, h, 14)
        love.graphics.setColor(1, 1, 1, 0.10 * a)
        love.graphics.rectangle("fill", x + 4, y + 4, w - 8, h * 0.42, 10)
        love.graphics.setColor(edge[1], edge[2], edge[3], a)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", x, y, w, h, 14)
        love.graphics.setLineWidth(1)
        LobbyUI.drawHeroFace(Account, sh.heroId, teamColor(sh.team), x + 8, y + 6, h - 12, edge, 1.05)
        LobbyUI.text(sh.text, x + 88, y + h / 2 - fh * ts / 2, w - 100, "left", ts, { 1, 0.95, 0.75, a })
    end
end

-- v0.13 이모트 문구
local EMOTES = { "좋아!", "하하하", "으악!", "GG" }
local EMOTE_REPLY = { "어림없지!", "하하하", "덤벼라!", "GG", "좋은 승부!", "으악!" }

-- v0.13 덱 스킬 육각형 버튼 (오른쪽 아래)
local DECK_R = 52   -- v0.25 세로 전투: 맵 오른쪽 빈 세로 칸(폭 116)에 맞춤    -- v0.15: 스킬 버튼 크게 (46 → 60)
deckSlotPos = function(i)
    -- v0.25 세로 전투: 맵 오른쪽 빈 칸에 위에서 아래로 3칸 (3번 칸이 아래 HUD 바로 위)
    return BattleW - 58, BattleH - World.VIEW_BOTTOM - 72 - (3 - i) * 156
end
heroBtnPos = function()
    -- v0.25 세로 전투: 아래 HUD 왼쪽 (건설 버튼 왼쪽 옆)
    return 84, BattleH - 88, 42
end


local function drawSurrenderConfirmModal()
    local bx, by, boxW, boxH, yesX, yesY, yesW, yesH, noX, noY, noW, noH = getSurrenderChoiceRects()

    love.graphics.setColor(0, 0, 0, 0.74)
    love.graphics.rectangle("fill", 0, 0, World.winW, World.winH)

    UI.drawPanel(bx, by, boxW, boxH, 16, { 0.10, 0.13, 0.20, 0.98 }, { 0.95, 0.42, 0.38, 0.95 }, 2)
    love.graphics.setColor(0.86, 0.25, 0.22, 0.22)
    love.graphics.rectangle("fill", bx + 2, by + 2, boxW - 4, 56, 14)

    love.graphics.setColor(1.00, 0.88, 0.42)
    love.graphics.printf("항복하시겠습니까?", bx, by + 22, boxW / 1.2, "center", 0, 1.2, 1.2)
    love.graphics.setColor(0.88, 0.89, 0.91)
    love.graphics.printf("항복하면 이 전투는 패배로 기록돼요.", bx + 16, by + 78, boxW - 32, "center")

    UI.drawButton(yesX, yesY, yesW, yesH, "항복한다", { 0.73, 0.23, 0.24 }, { 1, 1, 1 }, UI.isHovered(yesX, yesY, yesW, yesH, false), false, 10)
    UI.drawButton(noX, noY, noW, noH, "계속 싸운다", { 0.25, 0.28, 0.37 }, { 0.97, 0.96, 0.94 }, UI.isHovered(noX, noY, noW, noH, false), false, 10)
end

-- 카드 그림: 유닛 종류 / 왕 초상화 / 투석기 초상화 / 일꾼 / 방어 타워
local function drawCardArt(art, x, y, size)
    if not art then return false end
    if Assets.ui and art:sub(1, 5) == "icon_" then
        local im = Assets.ui.skill[art:sub(6)]
        if im then love.graphics.setColor(1, 1, 1); love.graphics.draw(im, x, y, 0, size / im:getWidth(), size / im:getHeight()); return true end
    end
    if art == "skill" and Assets.ui and Assets.ui.skill.aoe then
        love.graphics.setColor(1, 1, 1); love.graphics.draw(Assets.ui.skill.aoe, x, y, 0, size / Assets.ui.skill.aoe:getWidth(), size / Assets.ui.skill.aoe:getHeight()); return true
    end
    local set = teamSet("blue")
    if not set then return false end
    love.graphics.setColor(1, 1, 1)
    if art == "King" or art == "Special2" then   -- v0.41.0 Tiny Swords 왕 · 투석기 얼굴 대신 카드 그림 얼굴
        LobbyUI.drawPortrait(LobbyUI.skinUnit(Account.skinId), LobbyUI.skinGrade(Account.skinId, Account), x, y, size, nil)
        return true
    end
    if art == "tower" then
        local b = set.buildings.defense_tower
        if b then
            local iw, ih = b.img:getDimensions()
            local s = size / ih
            love.graphics.draw(b.img, x + size / 2, y, 0, s, s, iw / 2, 0)
            return true
        end
        return false
    end
    if art == "skill" then
        local sa = Assets.heroArt and Assets.heroArt[Account.selectedHeroId or "human"]
        if sa and sa.icon then love.graphics.draw(sa.icon, x, y, 0, size / sa.icon:getWidth(), size / sa.icon:getHeight()); return true end
        return Skin.ready and Skin.icon("sword", x + 8, y + 8, size - 16)
    end
    local kind = (art == "pawn") and "pawn" or TeamArt.unitKind(art, nil)
    local spr = set.units[kind]
    local a = spr and (spr.idle or spr.run)
    if not a then return false end
    -- 프레임 가운데(몸통)를 상자에 맞춤
    local fs = a.size
    local s = size / (fs * 0.55)
    love.graphics.draw(a.img, a.quads[1], x + size / 2, y + size * 0.98, 0, s, s, fs / 2, a.footY or fs * 0.72)
    return true
end

local function drawCardModal(titleText, cards, withReroll)
    love.graphics.setColor(0, 0, 0, 0.74)
    love.graphics.rectangle("fill", 0, 0, World.winW, World.winH)

    -- 제목: 노란 큰 리본
    local _, firstY = getCardRect(1)
    local titleW, titleH = 640, 64
    local titleX, titleY = (World.winW - titleW) / 2, firstY - 96
    love.graphics.setColor(1, 1, 1)
    if not (Skin.ready and Skin.ribbon(titleX, titleY, titleW, titleH, 3)) then
        UI.drawPanel(titleX, titleY + 8, titleW, 48, 12, { 0.10, 0.13, 0.22, 0.96 }, { 0.95, 0.80, 0.32, 0.85 }, 1.5)
    end
    love.graphics.setColor(0.24, 0.13, 0.10)
    love.graphics.printf(titleText, titleX + 70, titleY + 22, titleW - 140, "center")

    for i, c in ipairs(cards) do
        local cx, cy, cw, ch = getCardRect(i)
        local hovered = UI.isHovered(cx, cy, cw, ch, false)
        local drawY = hovered and (cy - 4) or cy
        if c.recommended then   -- v0.21 추천 카드: 빛나는 금색 테두리 (깜빡임)
            local tt = love.timer.getTime()
            local pulse = 0.5 + 0.5 * math.sin(tt * 5)
            love.graphics.setColor(0.98, 0.81, 0.30, 0.25 + 0.25 * pulse)
            love.graphics.rectangle("fill", cx - 14, drawY - 14, cw + 28, ch + 28, 22)
            love.graphics.setColor(1.00, 0.88, 0.37, 0.7 + 0.3 * pulse)
            love.graphics.setLineWidth(6)
            love.graphics.rectangle("line", cx - 7, drawY - 7, cw + 14, ch + 14, 18)
            love.graphics.setLineWidth(1)
            -- 테두리를 따라 도는 반짝임
            local per = 2 * (cw + ch + 28)
            local d = (tt * 360) % per
            local px, py
            if d < cw + 14 then px, py = cx - 7 + d, drawY - 7
            elseif d < cw + ch + 28 then px, py = cx + cw + 7, drawY - 7 + (d - cw - 14)
            elseif d < 2 * cw + ch + 42 then px, py = cx + cw + 7 - (d - cw - ch - 28), drawY + ch + 7
            else px, py = cx - 7, drawY + ch + 7 - (d - 2 * cw - ch - 42) end
            love.graphics.setColor(1.00, 0.99, 0.73, 0.95)
            love.graphics.circle("fill", px, py, 7)
            love.graphics.setColor(1.00, 0.91, 0.44, 0.4)
            love.graphics.circle("fill", px, py, 14)
        end
        local borderCol = hovered and { 1.0, 0.95, 0.55, 1.0 }
            or (c.recommended and { 1.0, 0.88, 0.28, 1.0 } or { c.color[1], c.color[2], c.color[3], 0.9 })
        UI.drawPanel(cx, drawY, cw, ch, 14, { 0.10, 0.13, 0.20, 0.98 }, borderCol, (hovered or c.recommended) and 2.5 or 1.8)

        -- 카드 머리띠: 카드 색 작은 리본
        local ci = Skin.colorIndex(c.color)
        love.graphics.setColor(1, 1, 1)
        if not (Skin.ready and Skin.ribbonSmall(cx + 14, drawY + 8, cw - 28, 44, ci)) then
            love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.95)
            love.graphics.rectangle("fill", cx + 2, drawY + 2, cw - 4, 42, 12)
        end
        local cts = math.max(0.72, math.min(1.05, (cw - 60) / math.max(1, love.graphics.getFont():getWidth(c.title))))   -- v0.21.5 긴 제목은 줄여서 한 줄
        local cty = drawY + 18 + (1.05 - cts) * 14
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.printf(c.title, cx + 31, cty + 1, (cw - 60) / cts, "center", 0, cts, cts)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(c.title, cx + 30, cty, (cw - 60) / cts, "center", 0, cts, cts)

        if c.recommended then   -- v0.21 큰 추천 리본
            local bob = math.sin(love.timer.getTime() * 4) * 3
            local rw, rh = 150, 40
            local rx, ry = cx + cw / 2 - rw / 2, drawY - 30 + bob
            love.graphics.setColor(0.45, 0.27, 0.14)
            love.graphics.rectangle("fill", rx + 3, ry + 4, rw, rh, 12)
            love.graphics.setColor(0.99, 0.82, 0.31)
            love.graphics.rectangle("fill", rx, ry, rw, rh, 12)
            love.graphics.setColor(1, 1, 1, 0.45)
            love.graphics.rectangle("fill", rx + 6, ry + 4, rw - 12, 10, 6)
            love.graphics.setColor(0.26, 0.13, 0.10)
            local ffh = love.graphics.getFont():getHeight()
            love.graphics.printf("★ 추천 ★", rx, ry + rh / 2 - ffh * 1.2 / 2, rw / 1.2, "center", 0, 1.2, 1.2)
        end

        -- 왼쪽 그림 상자 + 오른쪽 설명
        local artX, artY, artS = cx + 22, drawY + 58, 84
        local hasArt = drawCardArt(c.art, artX, artY, artS)
        local tx = hasArt and (cx + 120) or (cx + 20)
        love.graphics.setColor(0.96, 0.95, 0.94)
        love.graphics.printf(c.desc, tx, drawY + 66, cx + cw - 20 - tx, hasArt and "left" or "center")

        local affordable = (not c.cost) or (World.blueGold >= c.cost)
        if affordable then
            love.graphics.setColor(hovered and 1 or 0.85, hovered and 0.96 or 0.9, hovered and 0.65 or 0.75)
            love.graphics.printf(hovered and "눌러서 선택" or "선택 가능", tx, drawY + ch - 34, cx + cw - 20 - tx, "right")
        else
            love.graphics.setColor(0.98, 0.52, 0.41)
            love.graphics.printf("골드 부족 (" .. c.cost .. "G)", tx, drawY + ch - 34, cx + cw - 20 - tx, "right")
        end
    end

    local closeBtn, rerollBtn = getChoiceModalButtons(withReroll)
    UI.drawButton(closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h, "닫기", { 0.23, 0.26, 0.35 }, { 0.94, 0.94, 0.94 }, UI.isHovered(closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h, false), false, 10, 1.1)
    if rerollBtn then
        local canReroll = World.blueGold >= UI.REROLL_COST
        UI.drawButton(rerollBtn.x, rerollBtn.y, rerollBtn.w, rerollBtn.h, "다시 뽑기 (" .. UI.REROLL_COST .. "G)", { 0.70, 0.22, 0.22 }, { 1, 1, 1 },
            canReroll and UI.isHovered(rerollBtn.x, rerollBtn.y, rerollBtn.w, rerollBtn.h, false), not canReroll, 10, 1.1)
    end
end








-- ===== 매칭 화면 (코믹한 상대 찾기) =====
function drawMatchingScreen()
    -- v0.41.0 로딩(VS) 화면: 우리 에셋으로 만든 연출 (위 = 상대 빨간 판 · 아래 = 나 파란 판 · 금빛 대각선 · VS 쿵)
    local m = UI.matching
    if not m then return end
    local mine = {}
    for _, id in ipairs(Account.cardDeck or {}) do
        if id ~= "" and #mine < 3 and love.filesystem.getInfo("art/cards_cut/" .. id .. "_g1.png") then
            local g = CardGrade.of(Account, id) or 1
            table.insert(mine, id .. "_g" .. tostring(g))
        end
    end
    if #mine == 0 then mine = { "Knight_g1", "Archer_g1", "Lancer_g1" } end
    local ctx = { t = m.t, dur = 2.4, myUnits = mine, searching = "상대를 찾는 중... " .. tostring(m.shown or ""),
        myName = Account.nickname or "", myInfo = "Lv." .. tostring(Account.level or 1) .. "  ·  트로피 " .. tostring(Account.vp or 0),
        myFace = LobbyUI.skinUnit(Account.skinId), myGrade = LobbyUI.skinGrade(Account.skinId, Account) }
    local f = m.found
    if f then
        ctx.ft = m.foundT
        ctx.oppName = f.name or ""
        ctx.oppInfo = "Lv." .. tostring(f.level or 1) .. "  ·  트로피 " .. tostring(f.vp or 0)
        local pool = UnitCatalog.ofRace(f.race or "goblin")
        if not f.vsUnits then
            f.vsUnits = {}
            for k = 1, math.min(3, #pool) do
                local id = pool[((k * 3 + (f.level or 1)) % #pool) + 1]
                if love.filesystem.getInfo("art/cards_cut/" .. id .. "_g1.png") then table.insert(f.vsUnits, id .. "_g1") end
            end
        end
        ctx.oppUnits = f.vsUnits
        if f.race == "skeleton" then ctx.oppFace = "skel_sword" else ctx.oppFace = "gob_warrior" end
    end
    VsScreen.draw(ctx)
end

-- 카드 이름: 카드 목록에 이름이 있으면 그것 (고블린 · 해골 · 새 유닛), 없으면 예전 유닛 이름
local function cardNameOf(id)
    local c = UnitCatalog.get(id)
    if c and c.name then return c.name end

-- ───────── v0.35 새 로비 UI 자료 ─────────
local function deckAvgMana()
    return string.format("%.1f", CardDeck.avgCost(Account, ArmyUI.costOf))
end
lobbyHudCtx = function(t)
    local need = (LobbyUI.CHEST_WINS - (Account.chestWins or 0)) .. "승 더"
    local deckArt = nil
    local d1 = Account.cardDeck and Account.cardDeck[1]
    if type(d1) == "string" and d1 ~= "" then deckArt = TeamArt.cardArtPath(d1, CardGrade.of(Account, d1)) end
    local mapIndex = StageMaps.indexForStage(Account.stage)
    local mi = StageMaps.load(mapIndex)
    local arena = "아레나 " .. tostring(mapIndex)
    if mi and mi.name then arena = arena .. " · " .. mi.name end
    return { t = t, level = Account.level, exp = Account.exp, maxExp = Account.maxExp, gold = Account.gold, gems = Account.gems,
        vp = Account.vp, name = Account.nickname, badgeId = BadgeArt.current(Account), pendingChests = Account.pendingChests, chestNeed = need,
        faceUnit = LobbyUI.skinUnit(Account.skinId), faceGrade = LobbyUI.skinGrade(Account.skinId, Account),   -- v0.41.0
        deckArt = deckArt, arenaName = arena }
end
profileViewCtx = function()
    local deck = {}
    for i = 1, 8 do
        local id = Account.cardDeck and Account.cardDeck[i]
        if type(id) == "string" and id ~= "" then
            local g = CardGrade.of(Account, id)
            local pr = Account.unitProgress and Account.unitProgress[id]
            local lv = 1
            if pr and pr.level then lv = pr.level end
            table.insert(deck, { id = id, name = cardNameOf(id), art = TeamArt.cardArtPath(id, g), lv = lv, grade = g })
        end
    end
    local found, total = 0, 0
    for _, u in ipairs(UnitCatalog.LIST) do
        total = total + 1
        local pr = Account.unitProgress and Account.unitProgress[u.id]
        if pr and (pr.level or 0) > 0 then found = found + 1 end
    end
    local fav = "-"
    if deck[1] then fav = deck[1].name end
    local mapIndex = StageMaps.indexForStage(Account.stage)
    local mi = StageMaps.load(mapIndex)
    local arena = "아레나 " .. tostring(mapIndex)
    if mi and mi.name then arena = arena .. "\n" .. mi.name end
    local ms = Account.matchStats or {}
    return { name = Account.nickname, idText = "#" .. string.upper(string.sub(Account.uuid or "", 1, 8)), level = Account.level,
        wins = ms.wins or 0, streak = Account.winStreak or 0, vp = Account.vp or 0, maxVp = math.max(Account.vpBest or 0, Account.vp or 0),
        arena = arena, deck = deck, avgMana = deckAvgMana(), found = found, total = total, fav = fav,
        perfect = Account.perfectWins or 0, chests = Account.chestsOpened or 0, faceId = Account.skinId,
        drawAvatar = function(x, y, s) LobbyUI.drawAvatar(Account.skinId, Account.playerColor, x, y, s) end }
end

    return ArmyUI.unitName(id)
end

local function drawMobileIntroScreen()
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)

    -- v0.10.1 인트로 배경: 바다 위 섬 마을에서 성을 짓는 장면 (에셋이 없으면 예전 요새 미리보기)
    love.graphics.clear(0.26, 0.55, 0.58)
    love.graphics.push()
    love.graphics.translate(0, VILLAGE_DY)
    VillageScene.draw(Account, love.timer.getTime(), PortraitW, PortraitH, cardNameOf)   -- v0.34 덱 마을 (덱 8장 = 주민)
    love.graphics.pop()

    -- ===== v0.35 새 로비 UI (나무 · 양피지 카툰) — lobby_hud.lua =====
    local tNow = love.timer.getTime()
    LobbyHud.draw(lobbyHudCtx(tNow))
    LobbyUI.drawNav("battle", { quest = MetaSys.countClaimableQuests(Account), army = ArmyUI.countUpgradable(Account) })

    -- v0.14: 상단 버전 띠 제거 (버전은 프로필 → 설정에 표시)

    if LobbyUI.isOpen() then
        LobbyUI.drawProfilePopup(Account)
    end
    ProfileView.draw(profileViewCtx(), tNow)   -- v0.35 배지를 누르면 열리는 프로필 창
    if DeckView.isOpen() then
        local pc = profileViewCtx()
        for _, c in ipairs(pc.deck) do c.cost = ArmyUI.costOf(c.id) end
        pc.account = Account   -- v0.37.2 양피지 카드로 그림
        DeckView.draw(pc, tNow)
    end
    if UI.matching then drawMatchingScreen() end
    -- v0.15: 보물 상자 여는 연출 (흔들림 0.7초 → 번쩍 + 열림 + 빛·동전 → 1.7초에 상자 화면)
    if UI.chestAnim then
        local ct = love.timer.getTime() - UI.chestAnim.start
        local W, H = PortraitW, PortraitH
        love.graphics.setColor(0.07, 0.08, 0.15, math.min(0.8, ct * 3))
        love.graphics.rectangle("fill", 0, 0, W, H)
        local cx, cy = W / 2, H * 0.52
        local opened = ct >= 0.7
        local im = opened and LobbyUI.chestOpenImg or LobbyUI.chestImg
        if opened then
            local ot = ct - 0.7
            -- 회전하는 빛줄기
            for k = 0, 11 do
                local a = k * math.pi / 6 + ot * 0.8
                love.graphics.setColor(1.00, 0.85, 0.36, 0.22 * math.min(1, ot * 3))
                love.graphics.polygon("fill", cx, cy - 60, cx + math.cos(a - 0.12) * 520, cy - 60 + math.sin(a - 0.12) * 520, cx + math.cos(a + 0.12) * 520, cy - 60 + math.sin(a + 0.12) * 520)
            end
            -- 튀어 오르는 동전·보석
            for k = 1, 14 do
                local ang = -math.pi / 2 + (k - 7.5) * 0.16
                local sp = 420 + (k * 37) % 160
                local px = cx + math.cos(ang) * sp * ot
                local py = cy - 60 + math.sin(ang) * sp * ot + 900 * ot * ot
                local ic = (k % 3 == 0) and LobbyUI.ui.gem or LobbyUI.ui.gold
                if ic and ot < 1.0 then
                    love.graphics.setColor(1, 1, 1, 1 - ot)
                    love.graphics.draw(ic, px - 18, py - 18, ot * 6 + k, 36 / ic:getWidth(), 36 / ic:getHeight(), ic:getWidth() / 2, ic:getHeight() / 2)
                end
            end
        end
        if im then
            local size = 300
            local sh = 0
            if not opened then sh = math.sin(ct * 60) * 10 * (ct / 0.7) end
            local pop = 1
            if opened then pop = 1 + 0.25 * math.max(0, 1 - (ct - 0.7) * 4) end
            local k = size / im:getWidth() * pop
            love.graphics.setColor(0, 0, 0, 0.35)
            love.graphics.ellipse("fill", cx, cy + size / 2 - 10, size * 0.4, 18)
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(im, cx + sh, cy + size / 2, (not opened) and (math.sin(ct * 45) * 0.06 * (ct / 0.7)) or 0, k, k, im:getWidth() / 2, im:getHeight())
        end
        if opened and ct < 0.95 then
            love.graphics.setColor(1.00, 0.97, 0.87, 0.9 * (1 - (ct - 0.7) / 0.25))
            love.graphics.rectangle("fill", 0, 0, W, H)
        end
        love.graphics.setColor(1.00, 0.92, 0.60)
        love.graphics.printf(opened and "보물 상자 개봉!" or "두근두근...", 0, cy + 200, W / 1.6, "center", 0, 1.6, 1.6)
        if ct >= 1.7 then
            UI.chestAnim = nil
            HeroInv.openScreen("chest", Account)
        end
    end
    LobbyUI.drawToast(PortraitW, PortraitH)
    Tut.draw(PortraitW, PortraitH)   -- v0.20.2 튜토리얼
    -- v0.26.0 회사 로고 영상이 끝나야 인트로 시네마틱이 시작됨
    if StudioSplash.active() then
        StudioSplash.draw(PortraitW, PortraitH)
    else
        LobbyUI.drawSplash(PortraitW, PortraitH)
        LobbyUI.drawTitleScreen(PortraitW, PortraitH)   -- v0.38.1 로고 다음 타이틀 화면
    end

    love.graphics.pop()
end



local drawBattleScreen

-- v0.23.3 렉: 깊이 정렬 그리기 — 움직이지 않는 것(바위·장식·나무)은 바뀔 때만 한 번 정렬해 두고,
-- 움직이는 것(유닛·일꾼·건물·성·금광·양)만 매 프레임 정렬(함수 없이 삽입 정렬)한 뒤 둘을 y 순서로 합쳐 그림.
-- 예전: 매 프레임 나무마다 함수(클로저)를 만들고 수백 개를 비교 함수로 정렬
local depthStatic = { sig = -1, n = 0, list = {} }
local depthDyn = { n = 0, list = {} }
local function drawTreeItem(t) drawTree(t.x, t.y, t.kind) end
local function depthStaticPrepare()
    local sig, n = 0, 0
    for _, r in ipairs(World.rocks) do n = n + 1; sig = sig + r.x * 1.31 + r.y * 0.77 end
    for _, d in ipairs(World.decos or {}) do n = n + 1; sig = sig + d.x * 0.59 + d.y * 1.43 end
    for _, t in ipairs(World.trees) do n = n + 1; sig = sig + t.x * 1.07 + t.y * 0.43 + (t.kind or 0) * 3.3 end
    sig = sig + n * 100003 + (World.viewRot and 7 or 0)
    if sig == depthStatic.sig then return end
    local L2 = {}
    local k = 0
    local rot = World.viewRot
    for _, r in ipairs(World.rocks) do k = k + 1; L2[k] = { y = rot and (6 - r.x) or (r.y + 6), fn = drawRock, a = r, ax = r.x, ay = r.y } end
    for _, d in ipairs(World.decos or {}) do k = k + 1; L2[k] = { y = rot and (-d.x) or d.y, fn = drawDeco, a = d, ax = d.x, ay = d.y } end
    for _, t in ipairs(World.trees) do k = k + 1; L2[k] = { y = rot and (16 - t.x) or (t.y + 16), fn = drawTreeItem, a = t, ax = t.x, ay = t.y } end
    table.sort(L2, function(p, q) return p.y < q.y end)
    depthStatic.list = L2
    depthStatic.n = k
    depthStatic.sig = sig
end
local function depthPush(y, fn, a, b, ax, ay)
    local n = depthDyn.n + 1
    depthDyn.n = n
    local e = depthDyn.list[n]
    if not e then
        e = { y = 0, fn = false, a = false, b = false, ax = 0, ay = 0 }
        depthDyn.list[n] = e
    end
    -- v0.25 세로 전투: 화면 아래쪽(월드 x 가 작은 쪽)이 앞 → 정렬 키 = -x (+ 발밑 보정)
    if World.viewRot then y = (y - ay) - ax end
    e.y = y; e.fn = fn; e.a = a; e.b = b; e.ax = ax; e.ay = ay
end
local function depthDrawAll()
    -- 움직이는 것: 삽입 정렬 (y 오름차순)
    local D = depthDyn.list
    local nD = depthDyn.n
    for i = 2, nD do
        local e = D[i]
        local ey = e.y
        local j = i - 1
        while j >= 1 and D[j].y > ey do
            D[j + 1] = D[j]
            j = j - 1
        end
        D[j + 1] = e
    end
    local S = depthStatic.list
    local nS = depthStatic.n
    local i, j = 1, 1
    while i <= nS or j <= nD do
        local e
        if j > nD or (i <= nS and S[i].y <= D[j].y) then
            e = S[i]; i = i + 1
        else
            e = D[j]; j = j + 1
        end
        if World.viewRot then
            World.uprightBegin(e.ax, e.ay)
            e.fn(e.a, e.b)
            World.uprightEnd()
        else
            e.fn(e.a, e.b)
        end
    end
    depthDyn.n = 0
end

-- v0.37.0 섹션(로비 · 상점 · 컬렉션 · 퀘스트 · 소셜 · 컬렉션 안 탭)이 바뀌면 모든 화면 같은 전환:
--   어두운 남색 막이 0.28초 동안 걷히며, 위에서 금빛 줄이 한 번 지나감
local sectionKey, sectionT = nil, -10
local function currentSectionKey()
    if MetaSys.isOpen() then return "meta:" .. tostring(MetaSys.activeScreen) end
    if HeroInv.isOpen() then return "chest" end
    if ArmyUI.isOpen() then return "army:" .. tostring(ArmyUI.tab) end
    return "lobby"
end
local function drawSectionTransition()
    local key = currentSectionKey()
    local now = love.timer.getTime()
    if key ~= sectionKey then
        if sectionKey ~= nil then sectionT = now end
        sectionKey = key
    end
    local k = (now - sectionT) / 0.28
    if k >= 1 or k < 0 then return end
    love.graphics.push()
    love.graphics.scale(love.graphics.getWidth() / PortraitW, love.graphics.getHeight() / PortraitH)
    love.graphics.setColor(0.05, 0.07, 0.15, 0.55 * (1 - k) * (1 - k))
    love.graphics.rectangle("fill", 0, 0, PortraitW, PortraitH)
    love.graphics.setColor(1.0, 0.84, 0.37, 0.35 * (1 - k))
    love.graphics.rectangle("fill", 0, PortraitH * k - 6, PortraitW, 6)
    love.graphics.pop()
    love.graphics.setColor(1, 1, 1)
end

function love.draw()
    if World.gamePhase ~= "title" then
        -- 가로 화면: 1280x720 가상 해상도를 실제 창 크기에 맞춰 확대/축소 (레터박스)
        love.graphics.clear(0, 0, 0)
        love.graphics.push()
        love.graphics.translate(Screen.ox, Screen.oy)
        love.graphics.scale(Screen.scale, Screen.scale)
        if Screen.scale ~= 1 or Screen.ox ~= 0 or Screen.oy ~= 0 then
            local tx = math.floor((World.topExtra or 0) * Screen.scale)
            love.graphics.setScissor(Screen.ox, Screen.oy - tx, math.ceil(BattleW * Screen.scale), math.ceil(BattleH * Screen.scale) + tx)
        end
        drawBattleScreen()
        love.graphics.setScissor()
        love.graphics.pop()
        return
    end

    if World.gamePhase == "title" then
        if MetaSys.isOpen() then
            MetaSys.draw(Account, UI, HeroInv, PortraitW, PortraitH)
        elseif HeroInv.isOpen() then
            HeroInv.draw(Account, UI, Assets, PortraitW, PortraitH)
            -- v0.17: 하단 메뉴 고정
            love.graphics.push()
            love.graphics.scale(love.graphics.getWidth() / PortraitW, love.graphics.getHeight() / PortraitH)
            LobbyUI.drawNav("hero", { quest = MetaSys.countClaimableQuests(Account), army = ArmyUI.countUpgradable(Account) })
            love.graphics.pop()
        elseif ArmyUI.isOpen() then
            ArmyUI.draw(Account, PortraitW, PortraitH)
        else
            drawMobileIntroScreen()
        end
        if MetaSys.reveal then   -- v0.21.3 상자 · 소환 여는 연출 (모든 로비 화면 위)
            love.graphics.push()
            love.graphics.scale(love.graphics.getWidth() / PortraitW, love.graphics.getHeight() / PortraitH)
            MetaSys.drawReveal(PortraitW, PortraitH, Account, HeroInv)
            love.graphics.pop()
        end
        drawSectionTransition()
        return
    end

end

drawBattleScreen = function()
    local W, H = BattleW, BattleH
    local T = World.topExtra or 0   -- v0.46.0 세로로 긴 화면: 가상 화면 위로 더 보이는 칸
    love.graphics.setColor(0.09, 0.10, 0.16)
    love.graphics.rectangle("fill", 0, -T, W, H + T)
    World.computeView()
    local vs = World.viewScale
    -- 전장 둘레 어두운 테두리 (맵 바깥 여백)
    love.graphics.setColor(0.13, 0.11, 0.15)
    love.graphics.rectangle("fill", World.viewOX - 6, World.viewOY - 6, World.mapH * vs + 12, World.mapW * vs + 12, 10)
    love.graphics.push()
    local shx, shy = 0, 0
    if (World.shake or 0) > 0 then shx = (math.random() * 2 - 1) * World.shake * 0.7; shy = (math.random() * 2 - 1) * World.shake end
    -- v0.25 세로 전투: 맵 전체를 90도 돌려 세로 화면 가운데에 맞춰 보여 줌 (아군 아래 · 적군 위)
    love.graphics.translate(World.viewOX + shx, World.viewOY + World.mapW * vs + shy)
    love.graphics.rotate(-math.pi / 2)
    love.graphics.scale(vs, vs)

    -- ① 바닥 (타일 지형) + 날씨 바닥 (눈 · 물웅덩이)
    if not drawGround() then
        love.graphics.setColor(0.25, 0.52, 0.23)
        love.graphics.rectangle("fill", 0, 0, World.mapW, World.mapH)
    end
    drawWeatherGround()
    for _, p in ipairs(World.ponds or {}) do drawPond(p) end

    -- ② 바닥에 붙은 것들: 덤불, 빈 슬롯 표시
    for _, b in ipairs(World.bushes) do drawBush(b) end
    -- v0.16: 건물 자리(칸) 표시 없음 — 건물은 정해진 자리에 자동으로 지어짐

    drawSummonFx(true)   -- v0.23.2 소환 마법진 (바닥)
    -- ③ 깊이 정렬 그리기
    -- v0.23.3 렉: 고정 물체는 미리 정렬 · 움직이는 것만 매 프레임 정렬해 합쳐 그림 (위 depthDrawAll)
    depthStaticPrepare()
    for _, s in ipairs(World.sheep or {}) do depthPush(s.y + 4, drawSheep, s, nil, s.x, s.y) end
    local bm, rm = World.blueMinePos, World.redMinePos
    local bbp, rbp = World.blueBasePos, World.redBasePos
    depthPush(bbp.y + 40, drawBase, "blue", nil, bbp.x, bbp.y)
    depthPush(rbp.y + 40, drawBase, "red", nil, rbp.x, rbp.y)
    for _, slot in ipairs(World.blueSlots) do if slot.building then depthPush(slot.y + 30, drawBuilding, slot, "blue", slot.x, slot.y) end end
    for _, slot in ipairs(World.redSlots) do if slot.building then depthPush(slot.y + 30, drawBuilding, slot, "red", slot.x, slot.y) end end
    for _, w in ipairs(World.workers) do depthPush(w.y + 12, drawWorker, w, nil, w.x, w.y) end
    for _, u in ipairs(World.units) do depthPush(u.y + 14 + (u.isAir and 40 or 0), drawUnit, u, nil, u.x, u.y) end
    depthDrawAll()

    -- ④ 투사체 · 이펙트 · 번개
    drawSummonFx(false)  -- v0.23.2 소환 빛기둥 · 영혼 입자
    drawProjectilesAndFx()
    for _, fx in ipairs(World.areaEffects) do
        local ratio = fx.timer / fx.maxTimer
        if fx.sprite then
            local n = #fx.frames
            local idx = math.min(n, math.floor((1 - ratio) * n) + 1)
            local _, _, fw = fx.frames[idx]:getViewport()
            local s = fx.radius / (fw * 0.31)
            if fx.enemyTint then
                if fx.blend == "alpha" then love.graphics.setColor(0.87, 0.79, 0.81) else love.graphics.setColor(0.96, 0.42, 0.47) end   -- v0.24.5 보통 섞기는 적 색을 옅게
            else love.graphics.setColor(1, 1, 1) end
            love.graphics.setBlendMode(fx.blend or "add")
            World.uprightBegin(fx.x, fx.y)
            love.graphics.draw(fx.sprite, fx.frames[idx], fx.x, fx.y, 0, s, s, fw * 0.5, fw * 0.65)
            World.uprightEnd()
            love.graphics.setBlendMode("alpha")
        else
            love.graphics.setColor(fx.color[1], fx.color[2], fx.color[3], 0.35 * ratio); love.graphics.circle("fill", fx.x, fx.y, fx.radius)
            love.graphics.setColor(fx.color[1], fx.color[2], fx.color[3], 0.9 * ratio); love.graphics.setLineWidth(3); love.graphics.circle("line", fx.x, fx.y, fx.radius); love.graphics.setLineWidth(1)
        end
        -- 충격파 고리 (퍼져 나가며 사라짐)
        love.graphics.setColor(1, 1, 1, 0.5 * ratio); love.graphics.setLineWidth(4)
        love.graphics.circle("line", fx.x, fx.y, fx.radius * (1.25 - ratio * 0.4)); love.graphics.setLineWidth(1)
    end
    love.graphics.setLineWidth(3)
    for _, line in ipairs(World.attackLines) do
        love.graphics.setColor(line.color[1], line.color[2], line.color[3], line.timer / 0.14)
        love.graphics.line(line.x1, line.y1, line.x2, line.y2)
    end
    love.graphics.setLineWidth(1)
    drawWeatherWorld()
    drawHeroShoutBubbles()   -- v0.23.3 영웅 외침 말풍선 (유닛 · 이펙트 위에)

    if hero.targetingMode then
        local vmx, vmy = UI.getMousePos(false)
        local mx, my = World.toWorld(vmx, vmy)
        love.graphics.setColor(0.94, 0.64, 0.18, 0.25); love.graphics.circle("fill", mx, my, hero.aoeRadius)
        love.graphics.setColor(0.98, 0.70, 0.22, 0.9); love.graphics.setLineWidth(2); love.graphics.circle("line", mx, my, hero.aoeRadius); love.graphics.setLineWidth(1)
    end
    if World.aimSkill and AIM_SKILLS[World.aimSkill] then
        local vmx, vmy = UI.getMousePos(false)
        local mx, my = World.toWorld(vmx, vmy)
        local rr = AIM_SKILLS[World.aimSkill]
        local col = { 1.00, 0.41, 0.29 }
        if World.aimSkill == "freeze" then col = { 0.59, 0.87, 0.95 } elseif World.aimSkill == "trap" then col = { 0.84, 0.63, 0.39 } end
        local pulse = 0.5 + 0.5 * math.sin(love.timer.getTime() * 6)
        love.graphics.setColor(col[1], col[2], col[3], 0.18 + 0.1 * pulse); love.graphics.circle("fill", mx, my, rr)
        love.graphics.setColor(col[1], col[2], col[3], 0.95); love.graphics.setLineWidth(3); love.graphics.circle("line", mx, my, rr); love.graphics.setLineWidth(1)
        love.graphics.line(mx - 12, my, mx + 12, my); love.graphics.line(mx, my - 12, mx, my + 12)
    end
    drawClouds()

    for _, p in ipairs(World.popups) do
        World.uprightBegin(p.x, p.y)
        love.graphics.setColor(0, 0, 0, 0.5 * math.min(1, p.timer))
        love.graphics.printf(p.text, p.x - 69, p.y + 1, 140, "center")
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], math.min(1, p.timer))
        love.graphics.printf(p.text, p.x - 70, p.y, 140, "center")
        World.uprightEnd()
    end
    -- 피해 숫자 (튀어 오르며 사라짐)
    local dnFont = love.graphics.getFont()
    for _, d in ipairs(World.dmgNums or {}) do
      World.uprightBegin(d.x, d.y)
      -- v0.24.0 치명타 숫자: 금색 · 굵은 테두리 · 1.7배에서 튕기며 1배로 (살짝 지나쳤다 돌아옴)
      if d.crit then
        local t = d.t
        local pop = 1
        if t < 0.09 then pop = 1.7 - 0.82 * (t / 0.09)
        elseif t < 0.17 then pop = 0.88 + 0.12 * ((t - 0.09) / 0.08) end
        local sc = 1.5 * pop
        local a = 1 - math.max(0, (t - 0.7) / 0.3)
        local yy = d.y - 16 - math.min(t, 0.6) * 30
        local txt = d.txt or tostring(math.floor(d.v))
        local ox, oy = dnFont:getWidth(txt) / 2, dnFont:getHeight() / 2
        love.graphics.setColor(0.16, 0.09, 0.09, 0.9 * a)
        love.graphics.print(txt, d.x - 2, yy, 0, sc, sc, ox, oy)
        love.graphics.print(txt, d.x + 2, yy, 0, sc, sc, ox, oy)
        love.graphics.print(txt, d.x, yy - 2, 0, sc, sc, ox, oy)
        love.graphics.print(txt, d.x, yy + 2.5, 0, sc, sc, ox, oy)
        love.graphics.setColor(1.00, 0.84, 0.32, a)
        love.graphics.print(txt, d.x, yy, 0, sc, sc, ox, oy)
      else
        local a = 1 - math.max(0, (d.t - 0.45) / 0.35)
        local pop = 1 + math.max(0, 0.12 - d.t) * 4
        local sc = (d.big and 1.35 or 1.0) * pop
        local yy = d.y - d.t * 42
        local txt = tostring(math.floor(d.v))
        love.graphics.setColor(0, 0, 0, 0.7 * a)
        love.graphics.printf(txt, d.x - 40 + 1, yy + 1, 80 / sc, "center", 0, sc, sc)
        if d.col then love.graphics.setColor(d.col[1], d.col[2], d.col[3], a)
        elseif d.red then love.graphics.setColor(0.99, 0.37, 0.30, a) else love.graphics.setColor(0.94, 0.97, 0.57, a) end
        love.graphics.printf(txt, d.x - 40, yy, 80 / sc, "center", 0, sc, sc)
      end
      World.uprightEnd()
    end
    love.graphics.pop()

    -- 날씨 (화면 전체: 빗줄기 · 눈 · 낙엽 · 번쩍임)
    drawWeatherScreen()
    -- v0.42.0 큰 한 방(메테오 · 번개 · 건물 폭발) 화면 번쩍
    if (World.flashT or 0) > 0 then
        love.graphics.setColor(1, 0.97, 0.85, math.min(0.45, World.flashT * 2.6))
        love.graphics.rectangle("fill", 0, 0, World.winW or 720, World.winH or 1280)
        love.graphics.setColor(1, 1, 1)
    end

    -- ===== v0.13 전투 HUD =====
    -- v0.25 세로 전투 HUD: 위 막대(0~112) = 상대 정보 · 시계 · 일시정지 / 아래 막대(1072~1280) = 내 정보 · 영웅 · 건설 · 자동전투
    --                      맵 오른쪽 빈 세로 칸 = 덱 스킬 3칸
    local bUnits, rUnits = countUnits("blue"), countUnits("red")
    local hudB, hudR = teamRGB("blue"), teamRGB("red")
    local opp = World.opponent
    local hf = love.graphics.getFont()
    local cfh = hf:getHeight()
    local topH = World.VIEW_TOP - 6                  -- 위 막대 높이 (맵 테두리 바로 위까지)
    local botY = H - World.VIEW_BOTTOM + 6           -- 아래 막대 시작 (맵 테두리 바로 아래)
    -- v0.38 컨셉아트 전투 화면: 위 나무 띠 삭제 · 전장 위에 상대 이름 · 정보 / 남은 시간 칸 / 강가 점수 칸
    if not World.bgPortrait and (World.viewOY or 0) > 0 then   -- 그림 없는 맵: 위 빈 칸을 숲색으로
        love.graphics.setColor(0.13, 0.27, 0.16); love.graphics.rectangle("fill", 0, 0, W, World.viewOY)
    end
    if not Skin.ready then
        love.graphics.setColor(0.08, 0.11, 0.19, 0.92)
        love.graphics.rectangle("fill", 0, botY, W, H - botY)
    end
    local bRatio = math.max(0, World.blueBaseHp / baseMax("blue"))
    love.graphics.push(); love.graphics.translate(0, -T)   -- v0.46.0 위 HUD는 실제 화면 맨 위
    -- 위 왼쪽: 상대 이름(빨강 · 진한 외곽선) + Lv · 트로피
    local oName = opp and opp.name or ("적군 " .. (TeamArt.NAMES[teamColor("red")] or ""))
    local oNs = math.min(1.35, 300 / math.max(1, hf:getWidth(oName)))
    outlinedText(oName, 16, 14, 340, "left", oNs, { 1.0, 0.36, 0.40 })
    local trophy = tostring(opp and opp.vp or 0)
    if #trophy > 3 then trophy = string.sub(trophy, 1, #trophy - 3) .. "," .. string.sub(trophy, #trophy - 2) end
    local oInfo = "Lv." .. tostring(opp and opp.level or 1) .. "  ·  트로피 " .. trophy
    outlinedText(oInfo, 16, 16 + cfh * oNs + 2, 360, "left", 0.82, { 1, 1, 1 })
    -- 위 오른쪽: 남은 시간 칸
    local mins, secs = math.floor(World.gameTimer / 60), math.floor(World.gameTimer % 60)
    local clkX, clkY, clkW, clkH = W - 148, 12, 136, 94
    love.graphics.setColor(0, 0, 0, 0.35); love.graphics.rectangle("fill", clkX + 2, clkY + 4, clkW, clkH, 16)
    love.graphics.setColor(0.07, 0.07, 0.09, 0.92); love.graphics.rectangle("fill", clkX, clkY, clkW, clkH, 16)
    love.graphics.setColor(1, 1, 1, World.spawnEnabled and 0.85 or 1)
    love.graphics.setLineWidth(2); love.graphics.rectangle("line", clkX + 1, clkY + 1, clkW - 2, clkH - 2, 15); love.graphics.setLineWidth(1)
    love.graphics.setColor(0.86, 0.88, 0.92)
    love.graphics.printf("남은 시간", clkX, clkY + 10, clkW / 0.72, "center", 0, 0.72, 0.72)
    if World.spawnEnabled then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(1, 0.42, 0.42) end
    local tTxt = World.spawnEnabled and string.format("%d:%02d", mins, secs) or "결판!"
    love.graphics.printf(tTxt, clkX, clkY + 36, clkW / 1.75, "center", 0, 1.75, 1.75)
    love.graphics.pop()
    -- 강가 왼쪽: 점수 칸 (위 빨강 = 상대가 부순 내 탑 · 아래 파랑 = 내가 부순 상대 탑)
    do
        local rc, bc = 0, 0
        for _, sl in ipairs(World.redSlots) do if sl.crownTower and sl.hp > 0 then rc = rc + 1 end end
        for _, sl in ipairs(World.blueSlots) do if sl.crownTower and sl.hp > 0 then bc = bc + 1 end end
        local _, rvY = World.toScreen(World.mapW / 2, 0)
        local function scoreBox(y, n, fill, edge)
            local bw = 74
            love.graphics.setColor(0, 0, 0, 0.35); love.graphics.rectangle("fill", 12, y + 3, bw, 48, 9)
            love.graphics.setColor(fill[1], fill[2], fill[3], 0.95); love.graphics.rectangle("fill", 10, y, bw, 48, 9)
            love.graphics.setColor(edge[1], edge[2], edge[3]); love.graphics.setLineWidth(3)
            love.graphics.rectangle("line", 10, y, bw, 48, 9); love.graphics.setLineWidth(1)
            local ts = math.min(1.15, (bw - 10) / math.max(1, hf:getWidth(tostring(n))))
            outlinedText(tostring(n), 10, y + 24 - cfh * ts * 0.62, bw, "center", ts, { 1, 1, 1 })
        end
        -- v0.40.0 점수 칸 = 성 체력 % (위 빨강 = 상대 성 · 아래 파랑 = 내 성)
        local rp = math.floor(100 * math.max(0, World.redBaseHp) / math.max(1, baseMax("red")) + 0.5)
        local bp = math.floor(100 * math.max(0, World.blueBaseHp) / math.max(1, baseMax("blue")) + 0.5)
        scoreBox(rvY - 56, rp .. "%", { 0.38, 0.06, 0.10 }, { 0.95, 0.30, 0.34 })
        scoreBox(rvY + 8, bp .. "%", { 0.06, 0.14, 0.34 }, { 0.36, 0.62, 1.0 })
    end
    -- 위 오른쪽 구석: 일시정지 · 이모트
    local eb, pb = UI.emoteBtn, UI.pauseBtn
    love.graphics.push(); love.graphics.translate(0, -T)
    UI.drawButton(eb.x, eb.y, eb.w, eb.h, "", { 0.21, 0.24, 0.33 }, { 1, 1, 1 }, UI.isHovered(eb.x, eb.y, eb.w, eb.h, false), false, 10)
    local eis = math.min(eb.w, eb.h) - 12
    LobbyUI.icon("chat", eb.x + (eb.w - eis) / 2, eb.y + (eb.h - eis) / 2, eis)
    UI.drawButton(pb.x, pb.y, pb.w, pb.h, "", { 0.21, 0.24, 0.33 }, { 1, 1, 1 }, UI.isHovered(pb.x, pb.y, pb.w, pb.h, false), false, 10)
    local pis = math.min(pb.w, pb.h) - 12
    LobbyUI.icon("pause", pb.x + (pb.w - pis) / 2, pb.y + (pb.h - pis) / 2, pis)
    love.graphics.pop()

    -- 말풍선 (down = 꼬리가 아래로: 내 말풍선은 아래 프로필을 가리킴)
    local function bubble(x, y, txt, right, down)
        local w = 150
        local bx = right and (x - w) or x
        love.graphics.setColor(1, 1, 1, 0.97)
        love.graphics.rectangle("fill", bx, y, w, 46, 12)
        if down then
            love.graphics.polygon("fill", x + 20, y + 46, x + 36, y + 46, x + 14, y + 60)
        else
            love.graphics.polygon("fill", right and (x - 30) or (x + 20), y, right and (x - 14) or (x + 36), y, right and (x - 10) or (x + 10), y - 14)
        end
        love.graphics.setColor(0.15, 0.10, 0.10)
        love.graphics.printf(txt, bx, y + 23 - cfh / 2, w, "center")
    end
    local bannerOn = (World.aimSkill ~= nil) or hero.targetingMode or (UI.drawBanner.timer > 0)
    if World.myEmote then bubble(12, botY - 64, World.myEmote.text, false, true) end
    if World.oppEmote and World.oppEmote.t <= 2.5 then bubble(12, bannerOn and 170 or 116, World.oppEmote.text, false, false) end   -- v0.38 상대 이름 아래

    -- 안내 배너 (위 막대 바로 아래 · 폭 680 · 긴 글은 줄여서 한 줄)
    local bnY = 112   -- v0.38 이름 · 남은 시간 칸 아래
    local function bannerText(txt, col, a)
        local s = math.min(1, 650 / math.max(1, hf:getWidth(txt)))
        love.graphics.setColor(col[1], col[2], col[3], a or 1)
        love.graphics.printf(txt, W / 2 - 330, bnY + 25 - cfh * s / 2, 660 / s, "center", 0, s, s)
    end
    if World.aimSkill then
        local asd = ArmyUI.skillById(World.aimSkill)
        UI.drawPanel(W / 2 - 340, bnY, 680, 50, 10, { 0.08, 0.10, 0.16, 0.92 }, { 1.0, 0.72, 0.22, 0.9 }, 1.5)
        bannerText("[" .. (asd and asd.name or "") .. "] 전장의 목표 위치를 누르세요 (아이콘을 다시 누르면 취소)", { 1, 0.82, 0.30 })
    elseif hero.targetingMode then
        UI.drawPanel(W / 2 - 340, bnY, 680, 50, 10, { 0.08, 0.10, 0.16, 0.92 }, { 1.0, 0.72, 0.22, 0.9 }, 1.5)
        bannerText("광역 마법: 전장의 목표 위치를 누르세요 (아이콘을 다시 누르면 취소)", { 1, 0.82, 0.30 })
    elseif UI.drawBanner.timer > 0 then
        local alpha = math.min(1, UI.drawBanner.timer)
        UI.drawPanel(W / 2 - 340, bnY, 680, 50, 10, { 0.07, 0.10, 0.16, 0.90 * alpha }, { UI.drawBanner.color[1], UI.drawBanner.color[2], UI.drawBanner.color[3], 0.75 * alpha }, 1.5)
        bannerText(UI.drawBanner.text, UI.drawBanner.color, alpha)
    end

    drawHeroShoutBanners(W)   -- v0.23.3 영웅 스킬 외침 배너 (위쪽)


    -- 이모트 고르기 (v0.25 배너 · 스킬 칸보다 위에 그림)
    if UI.emoteOpen then
        for i, txt in ipairs(EMOTES) do
            local ex, ey = eb.x + eb.w - 104, eb.y + eb.h + 8 + (i - 1) * 50 - T
            UI.drawPanel(ex, ey, 104, 46, 10, { 0.98, 0.96, 0.9, 0.98 }, { 0.3, 0.3, 0.4, 1 }, 1.5)
            love.graphics.setColor(0.15, 0.10, 0.10)
            love.graphics.printf(txt, ex, ey + 23 - cfh / 2, 104, "center")
        end
    end

    -- v0.30 카드 대전: 아래 HUD 전체를 손패 4장 + 다음 카드 + 마나 막대로 (자동전투 버튼은 그 위에)
    clashDrawHand(W, H)
    -- 일시정지 창
    if World.paused then
        love.graphics.setColor(0, 0, 0, 0.6); love.graphics.rectangle("fill", 0, 0, W, H)
        UI.drawPanel(W / 2 - 220, H / 2 - 170, 440, 340, 18, { 0.08, 0.11, 0.19, 0.99 }, { 0.95, 0.78, 0.28, 1 }, 2.5)
        love.graphics.setColor(1.00, 0.92, 0.62)
        love.graphics.printf("일시정지", W / 2 - 220, H / 2 - 140, 440 / 1.5, "center", 0, 1.5, 1.5)
        local r1, r2 = UI.pauseResumeBtn, UI.pauseQuitBtn
        UI.drawButton(r1.x, r1.y, r1.w, r1.h, "계속하기", { 0.24, 0.55, 0.26 }, { 1, 1, 1 }, UI.isHovered(r1.x, r1.y, r1.w, r1.h, false), false, 12, 1.2)
        UI.drawButton(r2.x, r2.y, r2.w, r2.h, "항복", { 0.73, 0.23, 0.24 }, { 1, 1, 1 }, UI.isHovered(r2.x, r2.y, r2.w, r2.h, false), false, 12, 1.2)
    end

    if UI.choiceModalOpen then
        drawCardModal("건설 · 강화 — 1장을 고르세요 (보유 " .. World.blueGold .. "G)", UI.currentChoices, true)
    elseif UI.elementModalOpen then
        drawCardModal("마법사 속성 선택 (100G)", {
            { title = "불 속성 (100G)", desc = "교전 시 지속 피해\n(화상 도트 데미지)", color = { 0.99, 0.38, 0.28 }, art = "icon_fire" },
            { title = "물 속성 (100G)", desc = "교전 시 이동속도 및\n공격속도 둔화", color = { 0.53, 0.84, 0.93 }, art = "icon_ice" },
            { title = "바람 속성 (100G)", desc = "공격력 증가\n사정거리 +45 / 범위 +1", color = { 0.54, 0.87, 0.57 }, art = "icon_wind" }
        })
    elseif UI.elementSkillModalOpen then
        drawCardModal("속성 기술 업그레이드 (중복불가 · 100G)", getElementDetailCards(blueState, blueState.mageElement or "fire"))
    end
    if UI.surrenderConfirmOpen then drawSurrenderConfirmModal() end
    Tut.draw(BattleW, BattleH)   -- v0.20.2 튜토리얼

    if World.gamePhase == "gameover" then
        if not LobbyUI.result then
            LobbyUI.openResult(World.pendingResult or { win = World.winner == "BLUE", gold = 0, cards = {}, vpDelta = 0, rankDelta = 0 }, World.opponent and World.opponent.name or "")
            World.pendingResult = nil
        end
        LobbyUI.drawResult(Account)
    end
end
