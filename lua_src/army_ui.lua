-- Realm Blitz 컬렉션 화면 (army_ui.lua) — v0.29.0 하단 메뉴 [컬렉션]
-- [덱] 탭: 전투에 데려갈 유닛 카드 8장 (칸을 누르면 카드 고르기 창) + 아래에 캐슬 · 방어 타워 업그레이드
-- [컬렉션] 탭: 모든 유닛 카드 (근접 · 활 · 마법을 섞어서) + 영웅은 따로 · 카드를 누르면 유닛 상세 창
--            상세 창: 큰 일러스트 · 능력치 · 레벨 보너스 · [덱에 넣기] · [업그레이드] · [전직]
-- 덱 데이터는 card_deck.lua (CardDeck)가 맡고, 이 파일은 그리기 · 터치만 맡음
-- 전직은 전장 카드가 아니라 여기서 영구로 진행 (v0.16)
-- 세로 720x1280 기준 · 가운데 내용은 위아래로 끌어서 스크롤

local HeroInv = require("hero_inventory")
local HeroRoster = require("hero_roster")
local TeamArt = require("team_art")
local SaveSystem = require("save_system")
local SFX = require("sfx")
local UISkin = require("ui_skin")
local LobbyUI = require("lobby_ui")
local LobbyHud = require("lobby_hud")
local CardDeck = require("card_deck")
local CardGrade = require("card_grade")
local CardFace = require("card_face")
local BadgeArt = require("badge_art")
local VillageScene = require("village_scene")
local KineticScroll = require("kinetic_scroll")
local Haptics = require("haptics")
local PromoFx = require("promo_fx")
local BattleDeck = require("battle_deck")
local RaceSyn = require("race_synergy")
local BuildingUp = require("building_up")
local ArmyUI = {}

-- 테스트 기간: 승리 수 해금 · 전직 조건을 모두 열어 둠 (false로 바꾸면 정상 조건)
ArmyUI.TEST_OPEN = true

ArmyUI.open = false
ArmyUI.tab = "cards"       -- v0.37.0 "cards" | "magic" | "emote" | "tower" | "badge"
ArmyUI.picker = false      -- v0.29 덱 칸 카드 고르기 창 열림
ArmyUI.menu = nil          -- v0.29.2 카드를 눌렀을 때 작은 메뉴 { id, slot, x, y } (화면 좌표)
ArmyUI.useId = nil         -- v0.29.2 [사용]을 누른 카드: 덱에서 바꿀 카드를 누르면 교체
ArmyUI.scroll = 0
ArmyUI.maxScroll = 0
ArmyUI.ks = KineticScroll.new()   -- v0.39.0 관성 스크롤 (휴대폰처럼 미끄러지고 끝에서 살짝 튕김)
ArmyUI.SCROLL_ROW = 330            -- 카드 한 줄 높이 (지날 때마다 "톡" 진동)
ArmyUI.pressY = -1
ArmyUI.pressX = -1
ArmyUI.pressScroll = 0
ArmyUI.dragged = false
ArmyUI.selSlot = 1         -- 스킬 덱에서 바꿀 칸
ArmyUI.icons = {}
ArmyUI.loaded = false
ArmyUI.detail = nil        -- 열린 유닛 상세 창의 유닛 id
ArmyUI.detailT = 0
ArmyUI.perkRects = {}

ArmyUI.TOP = 196           -- 스크롤 영역 위 (v0.37.0 아이콘 탭 5칸)
ArmyUI.BOTTOM = 1126       -- 스크롤 영역 아래 (하단 내비)

-- 건물: 레벨마다 건물 체력 +10% · 공격 +5% (방어 타워 공격 +8% · 캐슬 체력 +8%)
ArmyUI.BUILDINGS = {
    { id = "castle",        name = "캐슬",        art = "base",          hp = 1500, atk = 38, hpPct = 8,  atkPct = 8, stat2 = "공격", stat2Desc = "화살 공격" },
    { id = "defense_tower", name = "방어 타워",   art = "defense_tower", hp = 650,  atk = 34, hpPct = 10, atkPct = 8 },
    { id = "barracks",      name = "병영",        art = "barracks",      hp = 1000, atk = 19, hpPct = 10, atkPct = 5 },
    { id = "archery",       name = "궁술장",      art = "archery",       hp = 900,  atk = 16, hpPct = 10, atkPct = 5 },
    { id = "mage_tower",    name = "마법사 건물", art = "mage_tower",    hp = 800,  atk = 26, hpPct = 10, atkPct = 5 },
    { id = "griffin_nest",  name = "그리폰 둥지", art = "griffin_nest",  hp = 950,  atk = 20, hpPct = 10, atkPct = 5 }
}

-- 유닛: 생산 건물 · 라인(출전 칸) · 기본 유닛 · 플레이어 레벨 해금 (v0.23: 전직 없음 · 같은 칸 안에서 골라 출전)
ArmyUI.UNITS = {
    { id = "Knight",    bld = "barracks",     line = "warrior",  basic = true, tags = { "근접", "지상" },
      desc = "병영의 주력 보병. 방패로 버티며 앞줄을 지킵니다." },
    { id = "Swordsman", bld = "barracks",     line = "warrior",  lvl = 8, tags = { "근접", "방어형" },
      desc = "두꺼운 갑옷을 입은 전사. 오래 버티며 전선을 붙잡습니다." },
    { id = "Berserker", bld = "barracks",     line = "warrior",  lvl = 15, tags = { "근접", "공격형" },
      desc = "광폭한 전사. 체력이 절반 아래로 떨어지면 공격력이 크게 오릅니다." },
    { id = "Lancer",    bld = "barracks",     line = "lancer",   tags = { "근접", "중거리" },
      desc = "긴 창으로 한 걸음 뒤에서 찌르는 보병." },
    { id = "Horseman",  bld = "barracks",     line = "lancer",   lvl = 20, tags = { "근접", "기병" },
      desc = "빠른 정예 기병. 한 번에 두 명을 공격합니다." },
    { id = "Special2",  bld = "barracks",     line = "special2", lvl = 7, tags = { "원거리", "공성" },
      desc = "건물과 본성에 큰 피해를 주는 공성 병기." },
    { id = "Archer",    bld = "archery",      line = "archer",   basic = true, tags = { "원거리", "대공" },
      desc = "멀리서 화살을 쏘는 사수. 공중 유닛도 맞힐 수 있습니다." },
    { id = "Mage",      bld = "mage_tower",   line = "mage",     lvl = 7, tags = { "원거리", "광역", "대공" },
      desc = "불·물·바람 속성 마법으로 여러 적을 한 번에 공격합니다." },
    { id = "Special1",  bld = "mage_tower",   line = "special1", lvl = 10, tags = { "원거리", "치유" },
      desc = "주변 아군의 체력을 주기적으로 회복합니다." },
    { id = "Griffin",   bld = "griffin_nest", line = "griffin",  tags = { "공중", "근접" },
      desc = "빠르게 날아가 발톱으로 할퀴는 공중 유닛. 근접 유닛은 그리폰을 공격할 수 없습니다." },
    { id = "SkyKnight", bld = "griffin_nest", line = "griffin",  lvl = 25, tags = { "공중", "광역" },
      desc = "그리폰을 탄 왕실 기사. 하늘에서 창을 내리꽂아 충격파를 일으킵니다." }
}
-- v0.24.0 영웅 전용 유닛 12종 (영웅을 해금하면 보유 · 같은 칸의 다른 유닛 대신 출전)
for _, e in ipairs(HeroRoster.EXCLUSIVE) do
    table.insert(ArmyUI.UNITS, { id = e.id, bld = e.bld, line = e.line, hero = e.hero, tags = e.tags, desc = e.desc })
end
-- v0.30 건물 카드 (방어 타워 빼고 생산 건물 4종): 덱에 넣어 전장에 놓으면 5초 동안 유닛 3마리
ArmyUI.BLD_CARDS = {
    { id = "BarracksCard", kind = "building", bld = "barracks", name = "병영", tags = { "건물", "근접" },
      desc = "놓으면 5초 동안 서 있으며 전사 라인 유닛을 3마리까지 천천히 내보냅니다." },
    { id = "ArcheryCard", kind = "building", bld = "archery", name = "궁술장", tags = { "건물", "원거리" },
      desc = "놓으면 5초 동안 서 있으며 궁수 라인 유닛을 3마리까지 천천히 내보냅니다." },
    { id = "MageCard", kind = "building", bld = "mage_tower", name = "마법사 건물", tags = { "건물", "광역" },
      desc = "놓으면 5초 동안 서 있으며 마법사를 3마리까지 천천히 내보냅니다." },
    { id = "GriffinCard", kind = "building", bld = "griffin_nest", name = "그리폰 둥지", tags = { "건물", "공중" },
      desc = "놓으면 5초 동안 서 있으며 그리폰을 3마리까지 천천히 내보냅니다." },
}
-- v0.31 카드 목록(unit_catalog)의 새 유닛 (암살자 · 검투사 · 척후병 · 고블린 · 해골)
local UnitCatalog = require("unit_catalog")
local BASE_BLD = { Archer = "archery", Mage = "mage_tower" }
local BASE_LINE = { Knight = "warrior", Swordsman = "warrior", Berserker = "warrior", Lancer = "lancer", Horseman = "lancer",
                    Archer = "archer", Mage = "mage", Special1 = "special1" }
local BASE_TAGS = { Knight = { "근접" }, Swordsman = { "근접", "방어형" }, Berserker = { "근접", "공격형" }, Lancer = { "근접", "중거리" },
                    Horseman = { "근접", "기병" }, Archer = { "원거리", "대공" }, Mage = { "원거리", "광역", "대공" }, Special1 = { "원거리", "치유" } }
local inUnits = {}
for _, u in ipairs(ArmyUI.UNITS) do inUnits[u.id] = true end
for _, c in ipairs(UnitCatalog.LIST) do
    if not inUnits[c.id] then
        table.insert(ArmyUI.UNITS, { id = c.id, bld = BASE_BLD[c.base] or "barracks", line = BASE_LINE[c.base] or "warrior", basic = true,
            race = c.race, tags = BASE_TAGS[c.base] or { "근접" }, desc = c.desc })
    end
end
ArmyUI.UNIT_BY_ID = {}
for _, u in ipairs(ArmyUI.UNITS) do ArmyUI.UNIT_BY_ID[u.id] = u end
for _, u in ipairs(ArmyUI.BLD_CARDS) do ArmyUI.UNIT_BY_ID[u.id] = u end
-- 컬렉션 · 덱에 보이는 카드 = 카드 목록 유닛만 (예전 그림을 쓰는 유닛 · 건물 카드는 v0.31부터 빼 둠)
ArmyUI.ALL_CARDS = {}
for _, c in ipairs(UnitCatalog.LIST) do
    if ArmyUI.UNIT_BY_ID[c.id] then table.insert(ArmyUI.ALL_CARDS, ArmyUI.UNIT_BY_ID[c.id]) end
end

-- 전직 조건: 전직 전 유닛 레벨 + 골드
ArmyUI.PROMO = {
    Swordsman = { lv = 5, gold = 1500 },
    Berserker = { lv = 5, gold = 1500 },
    Horseman  = { lv = 5, gold = 1800 },
    SkyKnight = { lv = 5, gold = 2000 }
}
-- 빼면 안 되는 라인 (기본 유닛)
ArmyUI.FIXED_LINE = { warrior = true, archer = true, king = true }
-- v0.23 한 판에 출전할 수 있는 칸 수 (전사 · 궁수 포함). 영웅 전용 칸이 생기면 영웅 칸 1 + 일반 4
ArmyUI.MAX_LINES = 8   -- v0.29 카드 덱 8장: 칸(라인) 수 제한 없음
-- 칸이 넘칠 때 먼저 빼는 순서
ArmyUI.TRIM_ORDER = { "special1", "special2", "griffin", "mage", "lancer" }
ArmyUI.LINE_NAMES = { warrior = "전사", lancer = "창병", special2 = "공성", archer = "궁수", mage = "마법", special1 = "치유", griffin = "공중" }
ArmyUI.DEFAULT_DECK = { warrior = "Knight", lancer = "Lancer", special2 = "Special2", archer = "Archer",
                        mage = "Mage", special1 = "Special1", griffin = "Griffin" }

-- 스킬 8종 (기본 2 + 새 스킬 6). need = 해금에 필요한 누적 승리 수
ArmyUI.SKILLS = {
    -- v0.23.3 "광역 마법"(aoe) 제거: 영웅이 전장에서 고유 스킬을 스스로 사용
    { id = "king",      name = "영웅의 돌격",  icon = "skill_king",      need = 0,  cd = 0,  desc = "영웅이 돌진해 적을 쓸어버림" },
    { id = "meteor",    name = "메테오",     icon = "skill_meteor",    need = 1,  cd = 28, desc = "운석을 떨어뜨려 큰 범위 피해" },
    { id = "heal",      name = "치유의 빛",  icon = "skill_heal",      need = 3,  cd = 30, desc = "아군 전체 체력 22% 회복" },
    { id = "warcry",    name = "함성",       icon = "skill_warcry",    need = 5,  cd = 32, desc = "6초 동안 아군 공격력 +35%" },
    { id = "freeze",    name = "빙결",       icon = "skill_freeze",    need = 8,  cd = 30, desc = "범위 안의 적을 2초 동안 얼림" },
    { id = "lightning", name = "번개",       icon = "skill_lightning", need = 12, cd = 26, desc = "적 5명에게 연쇄 번개" },
    { id = "trap",      name = "덫",         icon = "skill_trap",      need = 16, cd = 28, desc = "가시 덫을 깔아 피해 + 이동 둔화" }
}

-- v0.23.3 스킬 덱 정리: 항상 3칸 ("" = 빈 칸). 없어진 스킬(광역 마법 등)은 덱에 없는 해금 스킬로 바꾸고, 없으면 빈 칸
local function deckHas(deck, id)
    for _, d in ipairs(deck) do if d == id then return true end end
    return false
end
function ArmyUI.fixSkillDeck(Account)
    local wcount = (Account.matchStats and Account.matchStats.wins) or 0
    if type(Account.skillDeck) ~= "table" or #Account.skillDeck == 0 then
        Account.skillDeck = { "king", "meteor", "" }
    end
    local deck = Account.skillDeck
    -- 중복 · 알 수 없는 스킬 정리
    for i = 1, 3 do
        local id = deck[i]
        local known = false
        if type(id) == "string" and id ~= "" then
            for _, s in ipairs(ArmyUI.SKILLS) do if s.id == id then known = true end end
            for j = 1, i - 1 do if deck[j] == id then known = false end end
        end
        if not known then deck[i] = "" end
    end
    -- 빈 칸은 덱에 없는 해금 스킬로 채움 (없으면 빈 칸 그대로)
    for i = 1, 3 do
        if deck[i] == "" then
            for _, s in ipairs(ArmyUI.SKILLS) do
                if wcount >= s.need and not deckHas(deck, s.id) then deck[i] = s.id; break end
            end
        end
    end
    while #deck > 3 do table.remove(deck, #deck) end
end

-- 예전 코드 호환 (특수 유닛 해금 조회)
ArmyUI.SPECIALS = { { id = "Special1", need = 5 }, { id = "Special2", need = 10 } }
ArmyUI.BASIC = { Knight = true, Archer = true, King = true }

local function img(path)
    if not love.filesystem.getInfo(path) then return nil end
    local ok, i = pcall(love.graphics.newImage, path)
    if ok then i:setFilter("linear", "linear"); return i end
    return nil
end

local function inside(px, py, x, y, w, h)
    return px >= x and px <= x + w and py >= y and py <= y + h
end

local function shortNum(n)
    n = n or 0
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end   -- v0.21: 백만 이상은 M
    if n >= 10000 then return string.format("%.1fk", n / 1000) end
    if n >= 1000 then return string.format("%.2fk", n / 1000) end
    return tostring(math.floor(n))
end

function ArmyUI.load()
    if ArmyUI.loaded then return end
    ArmyUI.loaded = true
    for _, s in ipairs(ArmyUI.SKILLS) do ArmyUI.icons[s.id] = img("art/ui/" .. s.icon .. ".png") end
    ArmyUI.art = {
        panel = img("art/ui/army_panel.png"),
        card = img("art/ui/army_card.png"),
        atk = img("art/ui/st_atk.png"), hp = img("art/ui/st_hp.png"),
        def = img("art/ui/st_def.png"), time = img("art/ui/st_time.png"),
        thumbs = {}, illus = {}
    }
    ArmyUI.art.heroPort = {}
    for _, hid in ipairs(HeroRoster.ORDER) do
        ArmyUI.art.heroPort[hid] = img("art/hero_" .. hid .. "/hero_" .. hid .. "_portrait.png")
    end
    for _, u in ipairs(ArmyUI.UNITS) do
        ArmyUI.art.thumbs[u.id] = img("art/units/thumbs/" .. u.id .. ".png")
        ArmyUI.art.illus[u.id] = img("art/units/illust/" .. u.id .. ".png")
    end
end

local function wins(Account) return (Account.matchStats and Account.matchStats.wins) or 0 end

-- ───────── 보유 · 출전 · 전직 ─────────
function ArmyUI.isOwned(Account, id)
    local u = ArmyUI.UNIT_BY_ID[id]
    if not u then return false end
    if u.kind == "building" then return true end   -- v0.30 건물 카드는 처음부터 보유
    -- v0.24.0 영웅 전용 유닛: 그 영웅을 보유하면 보유 (예전 저장도 그대로 적용)
    if u.hero then
        return Account.ownedHeroes ~= nil and Account.ownedHeroes[u.hero] == true
    end
    if u.lvl then return ArmyUI.TEST_OPEN or (Account.level or 1) >= u.lvl or (Account.promoted ~= nil and Account.promoted[id] == true) end   -- v0.18 레벨 해금 (v0.23: 예전에 전직한 유닛은 그대로 보유)
    if u.from then
        if Account.promoted and Account.promoted[id] then return true end
        return false
    end
    if u.need then return ArmyUI.TEST_OPEN or wins(Account) >= u.need end
    return true
end

function ArmyUI.isDeployed(Account, id)
    return CardDeck.slotOf(Account, id) ~= nil   -- v0.29 카드 덱 8장에 들어 있으면 출전
end

function ArmyUI.deployedCount(Account)
    local n = 0
    for _, id in pairs(Account.armyDeck or {}) do
        if type(id) == "string" and id ~= "" then n = n + 1 end
    end
    return n
end

function ArmyUI.costOf(id)
    return CardDeck.costOf(id, ArmyUI.UNIT_BY_ID[id], HeroRoster.baseType)
end

function ArmyUI.unitName(id)
    local bu = ArmyUI.UNIT_BY_ID[id]
    if bu and bu.kind == "building" then return bu.name end
    local spec = HeroRoster.HEROES.human.units[id]
    return spec and spec.name or id
end

-- v0.24.0 영웅 전용 유닛 도우미: 영웅 짧은 이름 · 전체 이름 · 영웅 연계(출전 영웅 = 유닛의 영웅)
local HERO_SHORT = { leo = "레오", ella = "엘라", sera = "세라", grom = "그롬", sylva = "실바", morg = "모르그" }
function ArmyUI.heroShort(hid)
    return HERO_SHORT[hid] or hid
end
function ArmyUI.heroFull(hid)
    local h = HeroRoster.HEROES[hid]
    return h and h.name or hid
end
function ArmyUI.hasSynergy(Account, id)
    local e = HeroRoster.EX_BY_ID[id]
    return e ~= nil and Account.selectedHeroId == e.hero
end


function ArmyUI.init(Account)
    Account.buildings = Account.buildings or {}
    for _, b in ipairs(ArmyUI.BUILDINGS) do
        if not Account.buildings[b.id] then Account.buildings[b.id] = { level = 1, cards = 2 } end
    end
    ArmyUI.fixSkillDeck(Account)   -- v0.23.3 기본 덱 · 광역 마법 제거 이전 저장 이전
    Account.promoted = Account.promoted or {}
    Account.armyDeck = Account.armyDeck or {}
    for line, id in pairs(ArmyUI.DEFAULT_DECK) do
        if Account.armyDeck[line] == nil then Account.armyDeck[line] = id end
    end
    -- 보유하지 않은 유닛이 출전 칸에 있으면 기본 유닛으로 되돌림
    for line, id in pairs(Account.armyDeck) do
        if type(id) ~= "string" then Account.armyDeck[line] = ""; id = "" end
        if id ~= "" and not ArmyUI.isOwned(Account, id) then
            local base = ArmyUI.DEFAULT_DECK[line]
            if base and ArmyUI.isOwned(Account, base) then Account.armyDeck[line] = base else Account.armyDeck[line] = "" end
        end
    end
    -- v0.23 출전 칸이 최대보다 많으면 덜 중요한 칸부터 뺌
    for _, line in ipairs(ArmyUI.TRIM_ORDER) do
        if ArmyUI.deployedCount(Account) <= ArmyUI.MAX_LINES then break end
        if Account.armyDeck[line] and Account.armyDeck[line] ~= "" then Account.armyDeck[line] = "" end
    end
    HeroInv.init(Account)
    -- v0.29 카드 덱 8장 → 전투용 라인 덱
    local allIds = {}
    for _, u in ipairs(ArmyUI.ALL_CARDS) do table.insert(allIds, u.id) end
    CardDeck.ensure(Account, function(id) return ArmyUI.isOwned(Account, id) end, allIds)
    CardDeck.syncLines(Account, ArmyUI.UNIT_BY_ID)
    -- 상자에서 카드가 나오는 유닛: 보유한 유닛만
    local owned = {}
    for _, u in ipairs(ArmyUI.UNITS) do
        if ArmyUI.isOwned(Account, u.id) then table.insert(owned, u.id) end
    end
    Account.ownedUnits = owned
end

-- 전투 시작: 출전 덱 → 팀 상태 (생산 유닛 · 전장 카드 허용)
function ArmyUI.applyDeck(Account, st)
    ArmyUI.init(Account)
    local d = Account.armyDeck
    local function pick(line, fallback)
        local id = d[line]
        if id and id ~= "" and ArmyUI.isOwned(Account, id) then return id end
        return fallback
    end
    st.warriorClass = pick("warrior", "Knight")
    local lancer = pick("lancer", nil)
    st.allow = st.allow or {}
    st.allow.lancer = lancer ~= nil
    st.lancerClass = lancer or "Lancer"
    local mg = pick("mage", nil)
    st.allow.mage = mg ~= nil
    -- v0.24.0 궁수 칸 · 마법 칸에도 영웅 전용 유닛을 넣을 수 있음
    st.mageClass = mg or "Mage"
    st.archerClass = pick("archer", "Archer")
    st.allow.special1 = pick("special1", nil) ~= nil
    st.allow.special2 = pick("special2", nil) ~= nil
    local gr = pick("griffin", nil)
    st.allow.griffin = gr ~= nil
    st.griffinClass = gr or "Griffin"
    st.prodMult = {}
    for _, u in ipairs(ArmyUI.UNITS) do
        st.prodMult[u.id] = HeroInv.getUnitBonuses(Account, u.id).prodMult or 1
    end
end

-- 적(AI): 실력(tier)이 높을수록 전직 유닛이 자주 나옴
function ArmyUI.applyRandomDeck(st, tier, noPromo, heroId)
    local p = math.min(0.75, 0.15 + (tier or 0) * 0.08)
    if noPromo then p = 0 end   -- v0.21.5 초보 보호: 적 전직 유닛 없음
    st.allow = { lancer = false, mage = false, special1 = false, special2 = false, griffin = false }
    -- v0.23 적도 출전 칸 5개: 전사 · 궁수 + 나머지에서 3칸 (창병 · 마법 · 공중이 조금 더 자주)
    local pool = { { "lancer", 3 }, { "mage", 3 }, { "griffin", 3 }, { "special1", 1.5 }, { "special2", 1.5 } }
    for _ = 1, ArmyUI.MAX_LINES - 2 do
        local tot = 0
        for _, e in ipairs(pool) do tot = tot + e[2] end
        local r = math.random() * tot
        for i, e in ipairs(pool) do
            r = r - e[2]
            if r <= 0 or i == #pool then
                st.allow[e[1]] = true
                table.remove(pool, i)
                break
            end
        end
    end
    st.warriorClass = (math.random() < p) and ((math.random() < 0.5) and "Swordsman" or "Berserker") or "Knight"
    st.lancerClass = (math.random() < p) and "Horseman" or "Lancer"
    st.griffinClass = (math.random() < p) and "SkyKnight" or "Griffin"
    st.archerClass = "Archer"
    st.mageClass = "Mage"
    -- v0.24.0 적 영웅의 전용 유닛을 가끔 출전 (실력이 높을수록 자주 · 초보 보호 판엔 없음)
    local exList = heroId and HeroRoster.EX_OF_HERO[heroId]
    if exList and not noPromo then
        local pe = math.min(0.65, 0.35 + (tier or 0) * 0.04)
        local KEY = { warrior = "warriorClass", lancer = "lancerClass", griffin = "griffinClass", archer = "archerClass", mage = "mageClass" }
        for _, eid in ipairs(exList) do
            local e = HeroRoster.EX_BY_ID[eid]
            local open = (e.line == "warrior" or e.line == "archer") or st.allow[e.line] == true
            if open and math.random() < pe then st[KEY[e.line]] = eid end
        end
    end
    st.prodMult = {}
end

function ArmyUI.promoteState(Account, id)
    local u = ArmyUI.UNIT_BY_ID[id]
    local pr = ArmyUI.PROMO[id]
    if not u or not u.from or not pr then return nil end
    local baseLv = 1
    local bp = Account.unitProgress[u.from]
    if bp then baseLv = bp.level or 1 end
    local gold = ArmyUI.TEST_OPEN and 0 or pr.gold
    return { from = u.from, lv = pr.lv, gold = gold, baseLv = baseLv,
             ok = ArmyUI.TEST_OPEN or (baseLv >= pr.lv and (Account.gold or 0) >= pr.gold) }
end

function ArmyUI.promote(Account, id)
    local ps = ArmyUI.promoteState(Account, id)
    if not ps then return false end
    if not ps.ok then
        if ps.baseLv < ps.lv then LobbyUI.toast(ArmyUI.unitName(ps.from) .. " Lv." .. ps.lv .. "이 되어야 전직할 수 있어요")
        else LobbyUI.toast("골드가 부족합니다 (필요 " .. ps.gold .. "G)") end
        return false
    end
    Account.gold = (Account.gold or 0) - ps.gold
    Account.promoted[id] = true
    local u = ArmyUI.UNIT_BY_ID[id]
    Account.armyDeck[u.line] = id
    ArmyUI.init(Account)
    LobbyUI.toast("전직 완료! " .. ArmyUI.unitName(id) .. " 출전")
    SFX.play("coin")
    SaveSystem.save(Account)
    return true
end

function ArmyUI.toggleDeploy(Account, id)
    local u = ArmyUI.UNIT_BY_ID[id]
    if not u or not ArmyUI.isOwned(Account, id) then return end
    if ArmyUI.isDeployed(Account, id) then
        if ArmyUI.FIXED_LINE[u.line] then
            LobbyUI.toast("기본 유닛은 뺄 수 없어요 (같은 계열의 다른 유닛으로 바꿀 수 있어요)")
            return
        end
        Account.armyDeck[u.line] = ""
        LobbyUI.toast(ArmyUI.unitName(id) .. " 출전 해제")
    else
        local cur = Account.armyDeck[u.line]
        if (cur == nil or cur == "") and ArmyUI.deployedCount(Account) >= ArmyUI.MAX_LINES then
            LobbyUI.toast("출전 칸은 최대 " .. ArmyUI.MAX_LINES .. "개예요. 다른 칸을 먼저 해제해 주세요")
            SFX.play("click")
            return
        end
        Account.armyDeck[u.line] = id
        LobbyUI.toast(ArmyUI.unitName(id) .. " 출전! (" .. ArmyUI.deployedCount(Account) .. "/" .. ArmyUI.MAX_LINES .. "칸)")
    end
    SFX.play("click")
    SaveSystem.save(Account)
end

-- ───────── 예전 함수 (main.lua에서 사용) ─────────
function ArmyUI.skillById(id)
    for _, s in ipairs(ArmyUI.SKILLS) do if s.id == id then return s end end
    return nil
end



function ArmyUI.buildingCost(lv)
    return 2 + lv * 2, 150 + lv * 100   -- 카드, 골드
end

function ArmyUI.buildingMult(Account, id)
    -- v0.43.0 캐슬 · 방어탑은 진화 단계 배율 (체력 = 공격)
    if id == "castle" or id == "defense_tower" then
        local m = BuildingUp.mult(BuildingUp.level(Account, id))
        return m, m
    end
    local bd = nil
    for _, b in ipairs(ArmyUI.BUILDINGS) do if b.id == id then bd = b end end
    local st = Account.buildings and Account.buildings[id]
    if not bd or not st then return 1, 1 end
    local ex = (st.level or 1) - 1
    return 1 + ex * bd.hpPct / 100, 1 + ex * bd.atkPct / 100
end

function ArmyUI.grantBuildingCard(Account)
    ArmyUI.init(Account)
    local b = ArmyUI.BUILDINGS[math.random(1, #ArmyUI.BUILDINGS)]
    local n = math.random(1, 2)
    Account.buildings[b.id].cards = Account.buildings[b.id].cards + n
    return { id = b.id, name = b.name, n = n }
end

function ArmyUI.openScreen(tab, Account)
    ArmyUI.load()
    ArmyUI.init(Account)
    ArmyUI.open = true
    ArmyUI.tab = "cards"   -- v0.37.0 컬렉션 탭은 언제나 카드 컬렉션부터
    ArmyUI.deckMenu = false
    ArmyUI.scroll = 0; KineticScroll.reset(ArmyUI.ks)
    ArmyUI.detail = nil
    ArmyUI.picker = false
    ArmyUI.menu = nil
    ArmyUI.useId = nil
end

function ArmyUI.isOpen() return ArmyUI.open end

function ArmyUI.countUpgradable(Account)
    ArmyUI.init(Account)
    local n = 0
    for _, b in ipairs(ArmyUI.BUILDINGS) do
        local st = Account.buildings[b.id]
        local c, g = ArmyUI.buildingCost(st.level)
        if st.cards >= c and (Account.gold or 0) >= g then n = n + 1 end
    end
    for _, u in ipairs(ArmyUI.UNITS) do
        local p = Account.unitProgress[u.id]
        if p and ArmyUI.isOwned(Account, u.id) then
            local c, g = HeroInv.getUnitLevelUpCost(p)
            if p.level < HeroInv.MAX_UNIT_LEVEL and p.cards >= c and (Account.gold or 0) >= g then n = n + 1 end
        end
    end
    return n
end

-- ───────── 그리기 도구 ─────────
-- 9조각 그리기 (이미지 모서리 cs 비율 → 화면 모서리 d 픽셀)
local function frame(im, x, y, w, h, cs, d)
    if not im then return false end
    local iw, ih = im:getDimensions()
    local c = math.floor(math.min(iw, ih) * cs)
    d = math.min(d, w / 2, h / 2)
    local k = d / c
    local mw, mh = iw - c * 2, ih - c * 2
    local sx, sy = (w - d * 2) / mw, (h - d * 2) / mh
    local q = ArmyUI._q or {}
    ArmyUI._q = q
    local key = tostring(iw) .. "x" .. tostring(ih) .. ":" .. c
    if not q[key] then
        local t = {}
        local xs = { { 0, c }, { c, mw }, { iw - c, c } }
        local ys = { { 0, c }, { c, mh }, { ih - c, c } }
        for r = 1, 3 do
            t[r] = {}
            for cc = 1, 3 do t[r][cc] = love.graphics.newQuad(xs[cc][1], ys[r][1], xs[cc][2], ys[r][2], iw, ih) end
        end
        q[key] = t
    end
    local t = q[key]
    local dx = { x, x + d, x + w - d }
    local dy = { y, y + d, y + h - d }
    local scx = { k, sx, k }
    local scy = { k, sy, k }
    for r = 1, 3 do
        for cc = 1, 3 do
            love.graphics.draw(im, t[r][cc], dx[cc], dy[r], 0, scx[cc], scy[r])
        end
    end
    return true
end

local function shadowText(txt, x, y, w, align, sc, col)
    sc = sc or 1
    love.graphics.setColor(0, 0, 0, 0.75)
    love.graphics.printf(txt, x + 2, y + 2, w / sc, align or "left", 0, sc, sc)
    love.graphics.setColor(col and col[1] or 1, col and col[2] or 1, col and col[3] or 1, col and col[4] or 1)
    love.graphics.printf(txt, x, y, w / sc, align or "left", 0, sc, sc)
end

local function bar(x, y, w, h, ratio, col)
    love.graphics.setColor(0.08, 0.09, 0.17, 0.95)
    love.graphics.rectangle("fill", x, y, w, h, h / 2)
    local r = math.max(0, math.min(1, ratio))
    if r > 0 then
        love.graphics.setColor(col[1], col[2], col[3])
        love.graphics.rectangle("fill", x + 2, y + 2, math.max(h - 4, (w - 4) * r), h - 4, (h - 4) / 2)
        love.graphics.setColor(1, 1, 1, 0.25)
        love.graphics.rectangle("fill", x + 4, y + 3, math.max(0, (w - 8) * r), (h - 4) * 0.35, 3)
    end
end

-- 위 화살표 (레벨업 가능 표시)
local function upArrow(x, y, s, ready)
    love.graphics.setColor(0.03, 0.10, 0.25, 0.8)
    love.graphics.polygon("fill", x + s / 2, y - 2, x + s + 2, y + s * 0.58, x - 2, y + s * 0.58)
    love.graphics.rectangle("fill", x + s * 0.27, y + s * 0.5, s * 0.46, s * 0.54)
    if ready then love.graphics.setColor(0.60, 0.93, 0.44) else love.graphics.setColor(0.41, 0.65, 0.90) end
    love.graphics.polygon("fill", x + s / 2, y + 1, x + s - 1, y + s * 0.55, x + 1, y + s * 0.55)
    love.graphics.rectangle("fill", x + s * 0.31, y + s * 0.5, s * 0.38, s * 0.48)
end

local function goldButton(x, y, w, h, label, kind, enabled, sc)
    -- kind: "gold" | "green" | "gray" | "blue" | "purple"
    local cols = {
        gold = { 1.00, 0.74, 0.25 }, green = { 0.44, 0.76, 0.31 }, gray = { 0.54, 0.56, 0.61 },
        blue = { 0.31, 0.58, 0.96 }, purple = { 0.68, 0.45, 0.95 }, red = { 0.91, 0.29, 0.24 }
    }
    local c = cols[kind] or cols.gold
    if not enabled then c = { c[1] * 0.55, c[2] * 0.55, c[3] * 0.55 } end
    local hov = enabled and UI.isHovered(x, y, w, h, true)
    local press = hov and love.mouse.isDown(1)
    local oy = press and 3 or 0
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 2, y + 6, w, h, 14)
    love.graphics.setColor(c[1] * 0.6, c[2] * 0.6, c[3] * 0.6)
    love.graphics.rectangle("fill", x, y + oy, w, h, 14)
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.rectangle("fill", x + 3, y + 3 + oy, w - 6, h - 9, 12)
    love.graphics.setColor(1, 1, 1, hov and 0.38 or 0.28)
    love.graphics.rectangle("fill", x + 8, y + 6 + oy, w - 16, (h - 12) * 0.38, 8)
    love.graphics.setColor(0.27, 0.15, 0.11, 0.9)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y + oy, w, h, 14)
    love.graphics.setLineWidth(1)
    local fh = love.graphics.getFont():getHeight()
    sc = sc or 1.25
    local lines = 1
    local nl = string.find(label, "\n", 1, true)
    if nl then lines = 2 end
    shadowText(label, x, y + oy + h / 2 - fh * sc * lines / 2 - 2, w, "center", sc, enabled and { 1, 1, 1 } or { 0.85, 0.85, 0.85 })
end

local function chip(x, y, w, h, label, col)
    love.graphics.setColor(col[1] * 0.55, col[2] * 0.55, col[3] * 0.55)
    love.graphics.rectangle("fill", x, y + 3, w, h, h / 2)
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.rectangle("fill", x, y, w, h, h / 2)
    local fh = love.graphics.getFont():getHeight()
    shadowText(label, x, y + h / 2 - fh / 2 - 1, w, "center", 1.0)
end

local function drawBuildingArt(art, color, x, y, size)
    local set = TeamArt.get(color or "Blue")
    local b = set and set.buildings[art]
    if b then
        love.graphics.setColor(1, 1, 1)
        local k = size / math.max(b.img:getWidth(), b.img:getHeight())
        love.graphics.draw(b.img, x + size / 2, y + size, 0, k, k, b.img:getWidth() / 2, b.img:getHeight())
    end
end

-- 유닛 썸네일 (없으면 전장 스프라이트)
local function drawThumb(id, x, y, w, h, Account, dim)
    local bu = ArmyUI.UNIT_BY_ID[id]
    if bu and bu.kind == "building" then   -- v0.30 건물 카드: 우리 팀 색 건물 그림
        local sz = math.min(w, h) * 0.95
        drawBuildingArt(bu.bld, Account.playerColor, x + (w - sz) / 2, y + (h - sz) / 2 - 8, sz)
        return
    end
    local th = TeamArt.cardArtImage(id, CardGrade.of(Account, id))   -- v0.38.2 카드와 같은 그림
    if dim then love.graphics.setColor(0.31, 0.32, 0.39) else love.graphics.setColor(1, 1, 1) end
    if th then
        local k = math.min(w / th:getWidth(), h / th:getHeight())
        love.graphics.draw(th, x + w / 2, y + h, 0, k, k, th:getWidth() / 2, th:getHeight())
        return
    end
    local set = TeamArt.get(Account.playerColor or "Blue")
    if not set then return end
    local spec = HeroRoster.HEROES.human.units[id]
    local kind = TeamArt.unitKind(id, spec and spec.trait)
    if not set.units[kind] then
        -- v0.24.0 전용 유닛 그림이 없으면 따르는 기본 유닛 그림
        kind = TeamArt.unitKind(HeroRoster.baseType(id))
    end
    local u = set.units[kind]
    local anim = u and (u.idle or u.run)
    if anim then TeamArt.drawAnim(anim, x + w / 2, y + h - 8, 1, TeamArt.kindScale(kind) * 0.8, love.timer.getTime(), 7) end
end

-- 유닛 카드 (w 158 · h 222 기준)
local CARD_W, CARD_H = 158, 222
local function cardState(Account, id)
    local owned = ArmyUI.isOwned(Account, id)
    local deployed = owned and ArmyUI.isDeployed(Account, id)
    local p = Account.unitProgress[id] or { level = 1, cards = 0 }
    local needC, needG = HeroInv.getUnitLevelUpCost(p)
    local ready = owned and p.level < HeroInv.MAX_UNIT_LEVEL and p.cards >= needC and (Account.gold or 0) >= needG   -- v0.21.4 최대 레벨은 레벨업 표시 안 함
    return owned, deployed, p, needC, needG, ready
end

local function drawUnitCard(Account, id, x, y, w, h, big)
    local u = ArmyUI.UNIT_BY_ID[id]
    local owned, deployed, p, needC, needG, ready = cardState(Account, id)
    local ph = h - 44          -- 초상 영역 높이
    -- 바탕 (출전 = 초록 · 보유 = 파랑 · 잠김 = 어두운 보라)
    local bg = deployed and { 0.28, 0.60, 0.28 } or (owned and { 0.28, 0.41, 0.74 } or { 0.15, 0.17, 0.34 })
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 3, y + 6, w, h, 14)
    love.graphics.setColor(0.12, 0.11, 0.18)
    love.graphics.rectangle("fill", x, y, w, h, 14)
    love.graphics.setColor(bg[1], bg[2], bg[3])
    love.graphics.rectangle("fill", x + 6, y + 6, w - 12, ph - 10, 10)
    love.graphics.setColor(1, 1, 1, 0.12)
    love.graphics.circle("fill", x + w / 2, y + ph * 0.42, w * 0.38)
    drawThumb(id, x + 6, y + 6, w - 12, ph - 10, Account, not owned)
    -- 금테
    love.graphics.setColor(1, 1, 1)
    if not frame(ArmyUI.art and ArmyUI.art.card, x, y, w, ph, 0.16, 20) then
        love.graphics.setColor(0.98, 0.81, 0.33); love.graphics.setLineWidth(3); love.graphics.rectangle("line", x, y, w, ph, 12); love.graphics.setLineWidth(1)
    end
    local sc = big and 1.25 or 1.05
    -- v0.29.2 이름 + 레벨 (카드 아래쪽 띠) · 왼쪽 위 비용 물방울
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 6, y + ph - 62, w - 12, 52, 0)
    shadowText(ArmyUI.unitName(id), x, y + ph - 60, w, "center", big and 1.1 or 0.92, owned and { 1, 1, 1 } or { 0.7, 0.7, 0.75 })
    shadowText(owned and ("레벨 " .. p.level) or "", x, y + ph - 34, w, "center", sc * 0.95, { 1.00, 0.88, 0.45 })
    local cost = ArmyUI.costOf(id)
    local cx, cy, cr = x + 10, y + 10, big and 24 or 20
    love.graphics.setColor(0.20, 0.06, 0.30)
    love.graphics.circle("fill", cx, cy + 2, cr + 3)
    love.graphics.setColor(0.82, 0.30, 0.95)
    love.graphics.circle("fill", cx, cy, cr)
    love.graphics.setColor(1, 1, 1, 0.35)
    love.graphics.circle("fill", cx - cr * 0.35, cy - cr * 0.35, cr * 0.35)
    local fh0 = love.graphics.getFont():getHeight()
    shadowText(tostring(cost), cx - cr, cy - fh0 * 1.15 / 2, cr * 2, "center", 1.15, { 1, 1, 1 })
    -- 출전 체크 / 기본 배지
    if deployed then
        love.graphics.setColor(0.08, 0.34, 0.11)
        love.graphics.circle("fill", x + w - 14, y + 10, 19)
        love.graphics.setColor(0.56, 0.89, 0.41)
        love.graphics.circle("fill", x + w - 14, y + 8, 17)
        love.graphics.setColor(1, 1, 1)
        love.graphics.setLineWidth(5)
        love.graphics.line(x + w - 23, y + 8, x + w - 16, y + 15, x + w - 5, y + 0)
        love.graphics.setLineWidth(1)
    end
    if u and u.kind == "building" then
        love.graphics.setColor(0.20, 0.28, 0.45)
        love.graphics.rectangle("fill", x + w / 2 - 34, y - 12, 68, 28, 14)
        love.graphics.setColor(0.55, 0.80, 1.00)
        love.graphics.rectangle("fill", x + w / 2 - 32, y - 10, 64, 24, 12)
        local fhb = love.graphics.getFont():getHeight()
        love.graphics.setColor(0.10, 0.16, 0.30)
        love.graphics.printf("건물", x + w / 2 - 32, y + 2 - fhb / 2, 64, "center")
    end
    if u and u.basic then
        love.graphics.setColor(0.39, 0.23, 0.12)
        love.graphics.rectangle("fill", x + w / 2 - 34, y - 12, 68, 28, 14)
        love.graphics.setColor(1.00, 0.85, 0.36)
        love.graphics.rectangle("fill", x + w / 2 - 32, y - 10, 64, 24, 12)
        local fh = love.graphics.getFont():getHeight()
        love.graphics.setColor(0.40, 0.23, 0.12)
        love.graphics.printf("기본", x + w / 2 - 32, y + 2 - fh / 2, 64, "center")
    end
    -- v0.24.0 영웅 전용 유닛: 위쪽 리본 (출전 영웅이 같으면 "영웅 연계" 금색)
    if u and u.hero then
        local syn = owned and ArmyUI.hasSynergy(Account, id)
        local rw = syn and 96 or 84
        local fh = love.graphics.getFont():getHeight()
        local hc = (HeroRoster.HEROES[u.hero] and HeroRoster.HEROES[u.hero].color) or { 1.00, 0.84, 0.37 }
        love.graphics.setColor(0.17, 0.10, 0.10)
        love.graphics.rectangle("fill", x + w / 2 - rw / 2 - 2, y - 12, rw + 4, 28, 14)
        if syn then love.graphics.setColor(0.98, 0.81, 0.32) else love.graphics.setColor(hc[1] * 0.75, hc[2] * 0.75, hc[3] * 0.75) end
        love.graphics.rectangle("fill", x + w / 2 - rw / 2, y - 10, rw, 24, 12)
        love.graphics.setColor(0.26, 0.13, 0.10)
        love.graphics.printf(syn and "영웅 연계" or ArmyUI.heroShort(u.hero), x + w / 2 - rw / 2, y + 2 - fh * 0.9 / 2, rw / 0.9, "center", 0, 0.9, 0.9)
    end
    -- 아래: 카드 진행 / 잠김 표시
    local by = y + ph + 8
    if owned then
        bar(x + 34, by, w - 42, 28, p.cards / needC, ready and { 0.35, 0.95, 0.4 } or { 0.30, 0.62, 1.0 })
        upArrow(x + 6, by - 4, 32, ready)
        local fh = love.graphics.getFont():getHeight()
        shadowText(p.cards .. "/" .. needC, x + 34, by + 14 - fh / 2 - 1, w - 42, "center", 1.0)
    else
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", x + 6, y + 6, w - 12, ph - 10, 10)
        LobbyUI.icon("lock", x + w / 2 - 22, y + ph * 0.22, 44)
        -- v0.29.2 잠긴 카드: 이름 띠 자리에 "잠금 해제: 조건" (클래시식, 이름과 겹치지 않게)
        local txt
        if u.hero then
            txt = ArmyUI.heroShort(u.hero) .. " 영웅"
        elseif u.lvl then
            txt = "플레이어 Lv." .. u.lvl
        elseif u.from then
            local pr = ArmyUI.PROMO[id]
            txt = ArmyUI.unitName(u.from) .. " Lv." .. (pr and pr.lv or 5)
        else
            txt = (u.need or 0) .. "승"
        end
        love.graphics.setColor(0.05, 0.05, 0.10, 0.9)
        love.graphics.rectangle("fill", x + 6, y + ph - 62, w - 12, 52, 0)
        shadowText("잠금 해제:", x, y + ph - 60, w, "center", 0.8, { 0.9, 0.9, 0.95 })
        shadowText(txt, x, y + ph - 36, w, "center", 0.9, { 0.86, 0.55, 1.0 })
        love.graphics.setColor(0.09, 0.09, 0.15, 0.9)
        love.graphics.rectangle("fill", x + 14, by, w - 28, 28, 14)
        local fh = love.graphics.getFont():getHeight()
        shadowText(u.hero and "영웅 전용" or ((u.from and not u.lvl) and "전직 가능" or "미획득"), x + 14, by + 14 - fh / 2 - 1, w - 28, "center", 0.95, { 0.65, 0.65, 0.7 })
    end
    if ready and math.sin(love.timer.getTime() * 5) > 0 then
        love.graphics.setColor(0.61, 0.93, 0.46, 0.5)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", x - 2, y - 2, w + 4, h + 4, 15)
        love.graphics.setLineWidth(1)
    end
end


-- ───────── 레이아웃 (병사 탭) ─────────
local function unitsOf(bid)
    local list = {}
    for _, u in ipairs(ArmyUI.UNITS) do if u.bld == bid then table.insert(list, u) end end
    return list
end


local function statLine(x, y, label, cur, nxt)
    shadowText(label, x, y, 80, "left", 1.15, { 1, 0.92, 0.7 })
    shadowText(tostring(cur), x + 70, y, 110, "left", 1.15)
    love.graphics.setColor(0.56, 0.89, 0.41)
    love.graphics.polygon("fill", x + 172, y + 3, x + 172, y + 21, x + 186, y + 12)
    shadowText(tostring(nxt), x + 192, y, 110, "left", 1.15, { 0.45, 1, 0.5 })
end

local function drawBuildingPanel(Account, it, oy)
    local b = it.b
    local x, y, w, h = it.x, it.y + oy, it.w, it.h
    local st = Account.buildings[b.id]
    local lv = st.level
    local needC, needG = ArmyUI.buildingCost(lv)
    local can = st.cards >= needC and (Account.gold or 0) >= needG
    local producer = #unitsOf(b.id) > 0 and b.id ~= "castle"
    love.graphics.setColor(0, 0, 0, 0.4)
    love.graphics.rectangle("fill", x + 3, y + 8, w, h, 18)
    if producer then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.80, 0.78, 0.85) end
    LobbyHud.clothPanel(x, y, w, h)   -- v0.37.0 남색 천 + 금테 (나무 액자 대신)
    -- 건물 그림 (패널 위로 살짝 튀어나옴) + Lv
    drawBuildingArt(b.art, Account.playerColor, x + 8, y - 22, 158)
    love.graphics.setColor(0, 0, 0, 0.55)
    love.graphics.rectangle("fill", x + 22, y + h - 46, 78, 32, 10)
    shadowText("Lv." .. lv, x + 22, y + h - 42, 78, "center", 1.2, { 1, 0.9, 0.4 })
    -- 이름 · 능력치
    shadowText(b.name, x + 168, y + 22, 300, "left", 1.4, { 1, 0.95, 0.8 })
    local ex = lv - 1
    local hpNow = math.floor(b.hp * (1 + ex * b.hpPct / 100))
    local hpNext = math.floor(b.hp * (1 + (ex + 1) * b.hpPct / 100))
    statLine(x + 168, y + 66, "HP", shortNum(hpNow), shortNum(hpNext))
    if b.atk > 0 then
        local aNow = math.floor(b.atk * (1 + ex * b.atkPct / 100) + 0.5)
        local aNext = math.floor(b.atk * (1 + (ex + 1) * b.atkPct / 100) + 0.5)
        statLine(x + 168, y + 104, "공격", aNow, aNext)
    else
        shadowText("본성 체력 · 화살 공격", x + 168, y + 106, 300, "left", 1.0, { 0.85, 0.85, 0.95 })
    end
    -- 카드 진행 + 업그레이드
    local bx = it.btn.x
    love.graphics.setColor(1, 1, 1)
    LobbyUI.icon("card", bx - 6, y + 22, 44)
    bar(bx + 36, y + 30, it.btn.w - 36, 30, st.cards / needC, can and { 0.35, 0.95, 0.4 } or { 0.3, 0.75, 1 })
    local fh = love.graphics.getFont():getHeight()
    shadowText(st.cards .. "/" .. needC, bx + 36, y + 45 - fh / 2 - 1, it.btn.w - 36, "center", 1.0)
    goldButton(bx, it.btn.y + oy, it.btn.w, it.btn.h, "업그레이드\n" .. shortNum(needG) .. "G", "gold", can, 1.05)
end





local function sectionTitle(txt, y, sub)
    if UISkin.ready then
        love.graphics.setColor(1, 1, 1)
        UISkin.ribbon(20, y - 8, 240, 54, 3)
    end
    shadowText(txt, 20, y + 4, 240, "center", 1.3)
    if sub then shadowText(sub, 280, y + 10, 420, "left", 0.95, { 0.85, 0.88, 0.95 }) end
end


local function tapBuilding(Account, it)
    local b = it.b
    local st = Account.buildings[b.id]
    local c, g = ArmyUI.buildingCost(st.level)
    if st.cards < c then LobbyUI.toast(b.name .. " 카드가 부족합니다 (" .. st.cards .. "/" .. c .. ")")
    elseif (Account.gold or 0) < g then LobbyUI.toast("골드가 부족합니다 (필요 " .. g .. "G)")
    else
        st.cards = st.cards - c
        Account.gold = Account.gold - g
        st.level = st.level + 1
        LobbyUI.toast(b.name .. " Lv." .. st.level .. " 업그레이드!")
        SFX.play("coin")
        SaveSystem.save(Account)
    end
end


-- ───────── v0.37.0 컬렉션 탭 5칸 (아이콘만 · 들어가면 리본 제목으로 이름) ─────────
-- 카드 컬렉션: 덱 칸 1~4 + 덱 메뉴 + 지금 전투 덱 8장(실물 카드) + 해금된 카드 / 미발견 카드(봉인 씰)
-- 마법 스킬 · 이모티콘(곧 열림) · 타워 컬렉션(성 모양 + 건물 강화) · 배지(10종)
ArmyUI.TABS = {
    { id = "cards", name = "카드 컬렉션", icon = "nav2_army" },
    { id = "magic", name = "마법 스킬", icon = "col_magic" },
    { id = "emote", name = "이모티콘", icon = "col_emote" },
    { id = "tower", name = "타워 컬렉션", icon = "col_tower" },
}   -- v0.43.0 배지 탭 삭제
ArmyUI.deckMenu = false     -- 덱 메뉴(☰) 열림
ArmyUI.SHOW_NAME = true     -- v0.37.1 카드에 이름 표시
local TAB_Y, TAB_H, TAB_W, TAB_GAP = 110, 76, 128, 9
local function colTabRect(i)
    local n = #ArmyUI.TABS
    local x0 = (720 - (n * TAB_W + (n - 1) * TAB_GAP)) / 2   -- v0.43.0 탭 수에 맞춰 가운데 정렬
    return x0 + (i - 1) * (TAB_W + TAB_GAP), TAB_Y, TAB_W, TAB_H
end

-- ── 실물 카드 ──
local RC_W, RC_H = 208, 290          -- 카드 앞면 (v0.37.0 한 줄 3장 · 실제 카드 비율)
local RC_CELL = 350                  -- 줄 간격 (카드 + 진행 막대)
local RC_COLS = 3
local COL_X = { 24, 256, 488 }       -- 3열
local GRADE_COL = { { 0.80, 0.52, 0.28 }, { 0.80, 0.84, 0.90 }, { 1.00, 0.80, 0.30 }, { 0.72, 0.47, 0.96 } }
local INK = { 0.23, 0.14, 0.09 }
local PAPER = { 0.98, 0.89, 0.71 }

local function cardGrade(Account, id)
    local g = CardGrade.of(Account, id) or 1
    if g < 1 then g = 1 end
    if g > 4 then g = 4 end
    return g
end

-- 오른쪽 위 마나 젬 (보라 마름모 + 숫자)
local function manaGem(cx, cy, n)
    love.graphics.setColor(INK[1], INK[2], INK[3])
    love.graphics.polygon("fill", cx, cy - 24, cx + 21, cy, cx, cy + 24, cx - 21, cy)
    love.graphics.setColor(0.62, 0.30, 0.90)
    love.graphics.polygon("fill", cx, cy - 19, cx + 16, cy, cx, cy + 19, cx - 16, cy)
    love.graphics.setColor(0.80, 0.58, 1.00)
    love.graphics.polygon("fill", cx, cy - 19, cx + 16, cy, cx, cy - 2, cx - 16, cy)
    love.graphics.setColor(1, 1, 1, 0.6)
    love.graphics.polygon("fill", cx - 4, cy - 14, cx + 1, cy - 9, cx - 7, cy - 4)
    LobbyHud.text(tostring(n), cx - 20, cy - 12, 40, "center", 1.0)
end

-- 봉인: 사슬 두 줄 + 붉은 밀랍 씰 + 금 자물쇠
local function drawSeal(x, y, w, h)
    local cx, cy = x + w / 2, y + h / 2
    for side = -1, 1, 2 do
        local x1, y1 = x + 10, y + h / 2 - side * h * 0.34
        local x2, y2 = x + w - 10, y + h / 2 + side * h * 0.34
        love.graphics.setLineWidth(9); love.graphics.setColor(INK[1], INK[2], INK[3])
        love.graphics.line(x1, y1, x2, y2)
        love.graphics.setLineWidth(5); love.graphics.setColor(0.62, 0.62, 0.68)
        love.graphics.line(x1, y1, x2, y2)
        love.graphics.setLineWidth(1)
        for k = 1, 6 do
            local t = k / 7
            love.graphics.setColor(0.78, 0.78, 0.84)
            love.graphics.circle("fill", x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, 4)
        end
    end
    love.graphics.setColor(INK[1], INK[2], INK[3]); love.graphics.circle("fill", cx, cy, 34)
    love.graphics.setColor(0.70, 0.15, 0.12); love.graphics.circle("fill", cx, cy, 30)
    love.graphics.setColor(0.55, 0.10, 0.08); love.graphics.circle("fill", cx, cy, 23)
    love.graphics.setColor(0.86, 0.30, 0.24); love.graphics.circle("fill", cx - 10, cy - 12, 6)
    love.graphics.setLineWidth(4); love.graphics.setColor(1.0, 0.80, 0.30)
    local sh = {}
    for k = 0, 8 do
        local t = math.pi + math.pi * k / 8
        table.insert(sh, cx + math.cos(t) * 8)
        table.insert(sh, cy - 3 + math.sin(t) * 8)
    end
    love.graphics.line(sh)   -- 자물쇠 고리 (반원)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("fill", cx - 11, cy - 3, 22, 16, 3, 3)
    love.graphics.setColor(INK[1], INK[2], INK[3]); love.graphics.circle("fill", cx, cy + 4, 2.5)
end

-- 양피지 종이 결 (작은 얼룩 · 섬유 줄)
local function paperGrain(x, y, w, h, seed)
    for k = 1, 7 do
        local px = x + ((seed * 37 + k * 53) % 100) / 100 * w
        local py = y + ((seed * 71 + k * 29) % 100) / 100 * h
        love.graphics.setColor(0.55, 0.40, 0.20, 0.07)
        love.graphics.ellipse("fill", px, py, 10 + (k % 3) * 6, 5 + (k % 2) * 4)
    end
    love.graphics.setColor(0.45, 0.32, 0.16, 0.10)
    for k = 1, 4 do
        local ly = y + h * k / 5
        love.graphics.rectangle("fill", x + 4, ly, w - 8, 1)
    end
end

-- 등급 별 (1~4)
local function gradeStars(x, y, g, n)
    for k = 1, n do
        local cx = x + (k - 1) * 15
        local pts = {}
        for j = 0, 9 do
            local a = -math.pi / 2 + j * math.pi / 5
            local r = 6.5
            if j % 2 == 1 then r = 2.8 end
            table.insert(pts, cx + math.cos(a) * r); table.insert(pts, y + math.sin(a) * r)
        end
        if k <= g then love.graphics.setColor(0.90, 0.62, 0.12) else love.graphics.setColor(0.62, 0.52, 0.40, 0.6) end
        love.graphics.polygon("fill", pts)
    end
end

-- mode: "deck" | "owned" | "sealed" · lifted: 눌린 카드는 살짝 들림
-- v0.37.1 컨셉아트(전투 손패)와 같은 카드 앞면(CardFace: 매직 더 개더링식 · 종족색 판 · 등급 별 · 양피지 칸)을
--   컬렉션에서도 그대로 씀. 이름은 카드에 안 씀(감독님 지시) · 미발견은 어둡게 + 봉인.
local function drawRealCard(Account, id, x, y, mode, lifted)
    if lifted then y = y - 10 end
    local g = cardGrade(Account, id)
    local cat = UnitCatalog.get(id)
    local bu = ArmyUI.UNIT_BY_ID[id]
    local spec = HeroRoster.HEROES.human.units[id] or {}
    local p = Account.unitProgress[id] or { level = 1 }
    local c = { name = "", level = p.level or 1, grade = g, cost = ArmyUI.costOf(id), typeLine = "유닛", desc = "",
        race = "human", atk = math.floor(spec.atk or 0), hp = math.floor(spec.hp or 0), gradeFrame = true, curl = true, oldPaper = true, bg = ArmyUI.curlBg }
    if ArmyUI.SHOW_NAME then c.name = ArmyUI.unitName(id) end
    c.oneUse = BattleDeck.isOneUse(id)   -- v0.43.0 우두머리 유닛 "1회용" 표시
    if cat then
        c.typeLine = "유닛 · " .. (cat.kind or "")   -- 글귀(flavor)는 작은 카드에서 설명과 겹쳐 뺌
        c.race = cat.race or "human"
    end
    if bu and bu.desc then c.desc = bu.desc end
    if mode == "sealed" then
        c.dim = true
        c.desc = "아직 발견하지 못한 카드"
        c.flavor = nil
    end
    local s = RC_W / CardFace.W
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.scale(s, s)
    CardFace.draw(c, function(ax, ay, aw, ah)
        local path = TeamArt.cardArtPath(id, g)
        local im = nil
        if path then im = LobbyHud.img(path) end
        if im then
            if mode == "sealed" then love.graphics.setColor(0.13, 0.11, 0.16) else love.graphics.setColor(1, 1, 1) end
            love.graphics.draw(im, ax, ay, 0, aw / im:getWidth(), ah / im:getHeight())
        end
    end)
    love.graphics.pop()
    if mode == "sealed" then
        drawSeal(x + 16 * s, y + 48 * s, (CardFace.W - 32) * s, 128 * s)
        return
    end
    if lifted then
        love.graphics.setLineWidth(4); love.graphics.setColor(1, 0.84, 0.37)
        love.graphics.rectangle("line", x - 4, y - 4, RC_W + 8, RC_H + 8, 14, 14); love.graphics.setLineWidth(1)
    end
end

-- v0.37.2 다른 화면(내 전투 덱 창)에서도 같은 양피지 카드를 그림: (x, y)에 폭 w
ArmyUI.CARD_ASPECT = RC_H / RC_W
ArmyUI.curlBg = nil   -- 말린 모서리 뒤 바탕색 (nil = 컬렉션 남색)
function ArmyUI.drawDeckCard(Account, id, x, y, w, bg)
    ArmyUI.curlBg = bg
    local k = w / RC_W
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.scale(k, k)
    drawRealCard(Account, id, 0, 0, "deck", false)
    love.graphics.pop()
    ArmyUI.curlBg = nil
end

-- 카드 아래 진행 막대 (카드 수 / 레벨업에 필요한 수)
local function drawCardProgress(Account, id, x, y)
    local owned, deployed, p, needC, needG, ready = cardState(Account, id)
    local c = { 0.30, 0.62, 1.0 }
    if ready then c = { 0.35, 0.95, 0.4 } end
    bar(x + 30, y, RC_W - 32, 26, p.cards / math.max(1, needC), c)
    upArrow(x + 2, y - 4, 30, ready)
    local fh = love.graphics.getFont():getHeight()
    shadowText(p.cards .. "/" .. needC, x + 30, y + 13 - fh * 0.9 / 2 - 1, RC_W - 32, "center", 0.9)
end

-- 빈 덱 칸
local function drawEmptyCard(x, y)
    love.graphics.setColor(0, 0, 0, 0.3)
    love.graphics.rectangle("fill", x, y, RC_W, RC_H, 14, 14)
    love.graphics.setLineWidth(3); love.graphics.setColor(1, 0.85, 0.6, 0.45)
    love.graphics.rectangle("line", x + 4, y + 4, RC_W - 8, RC_H - 8, 12, 12); love.graphics.setLineWidth(1)
    shadowText("+", x, y + RC_H / 2 - 34, RC_W, "center", 2.6, { 1, 0.9, 0.7 })
end

-- 소제목 (양옆 금 줄)
local function subTitle(txt, y)
    love.graphics.setColor(1, 0.84, 0.37, 0.7)
    love.graphics.rectangle("fill", 30, y + 13, 220, 3)
    love.graphics.rectangle("fill", 470, y + 13, 220, 3)
    LobbyHud.text(txt, 250, y, 220, "center", 1.05, { 1, 0.88, 0.5 })
end

-- ── 카드 컬렉션 배치 ──
local CT_BAR, CT_DECK = 84, 176
local function deckCardPos(i)
    local c = (i - 1) % RC_COLS
    local r = math.floor((i - 1) / RC_COLS)
    return COL_X[c + 1], CT_DECK + r * RC_CELL
end
local CT_COL = CT_DECK + 3 * RC_CELL + 10    -- "내 카드 컬렉션" 리본 (덱 8장 = 3 · 3 · 2)
local function slotTabRect(i) return 104 + (i - 1) * 84, CT_BAR, 76, 64 end
local MENU_BTN = { x = 20, y = CT_BAR, w = 72, h = 64 }

local function collectionItems(Account)
    local owned, sealed = {}, {}
    for _, id in ipairs(CardDeck.collectionOrder(ArmyUI.ALL_CARDS)) do
        if ArmyUI.isOwned(Account, id) then
            if not CardDeck.slotOf(Account, id) then table.insert(owned, id) end
        else
            table.insert(sealed, id)
        end
    end
    local items = {}
    local y = CT_COL + 100
    local ownY = y
    y = y + 44
    for k, id in ipairs(owned) do
        local c = (k - 1) % RC_COLS
        local r = math.floor((k - 1) / RC_COLS)
        table.insert(items, { id = id, x = COL_X[c + 1], y = y + r * RC_CELL, mode = "owned" })
    end
    y = y + math.max(1, math.ceil(#owned / RC_COLS)) * RC_CELL
    local sealY = y
    y = y + 44
    for k, id in ipairs(sealed) do
        local c = (k - 1) % RC_COLS
        local r = math.floor((k - 1) / RC_COLS)
        table.insert(items, { id = id, x = COL_X[c + 1], y = y + r * (RC_H + 34), mode = "sealed" })
    end
    y = y + math.ceil(#sealed / RC_COLS) * (RC_H + 34)
    -- v0.43.1 엘프 카드 8종 (전투 그림 준비 중 · 4단계 그림이 번갈아 보임)
    local elfY = y
    y = y + 44
    for k, e in ipairs(ArmyUI.ELF_CARDS) do
        local c = (k - 1) % RC_COLS
        local r = math.floor((k - 1) / RC_COLS)
        table.insert(items, { id = e.id, x = COL_X[c + 1], y = y + r * (RC_H + 34), mode = "elf", elf = e })
    end
    y = y + math.ceil(#ArmyUI.ELF_CARDS / RC_COLS) * (RC_H + 34)
    return items, ownY, sealY, #owned, y + 30, elfY
end

-- v0.43.1 엘프 카드 미리보기 (덱에는 아직 못 넣음)
ArmyUI.ELF_CARDS = {
    { id = "elf_sword", name = "엘프 검사", kind = "검사" }, { id = "elf_guard", name = "엘프 수호자", kind = "방패병" },
    { id = "elf_spear", name = "엘프 창병", kind = "창병" }, { id = "elf_archer", name = "엘프 궁수", kind = "궁병" },
    { id = "elf_druid", name = "드루이드", kind = "치유사" }, { id = "elf_assassin", name = "엘프 암살자", kind = "암살자" },
    { id = "elf_rider", name = "사슴 기수", kind = "기병" }, { id = "elf_ent", name = "엔트", kind = "거목" },
}
local function drawElfCard(e, x, y)
    local g = (math.floor(love.timer.getTime() / 1.4) % 4) + 1
    local c = { name = e.name, level = 1, grade = g, cost = 0, typeLine = "엘프 · " .. e.kind, desc = "전투 그림을 만드는 중이에요.",
        race = "elf", atk = 0, hp = 0, noStats = true, gradeFrame = true, curl = true, oldPaper = true, bg = ArmyUI.curlBg }
    local s = RC_W / CardFace.W
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.scale(s, s)
    CardFace.draw(c, function(ax, ay, aw, ah)
        local im = TeamArt.cardArtImage(e.id, g)
        if im then
            love.graphics.setColor(1, 1, 1)
            local kk = math.min(aw / im:getWidth(), ah / im:getHeight())
            love.graphics.draw(im, ax + aw / 2, ay + ah, 0, kk, kk, im:getWidth() / 2, im:getHeight())
        end
    end)
    love.graphics.pop()
    LobbyHud.box(x + RC_W / 2 - 60, y - 10, 120, 30, 15, { 0.20, 0.55, 0.30 }, INK, 2)
    LobbyHud.text("준비 중", x + RC_W / 2 - 60, y - 6, 120, "center", 0.8)
end

local function drawCardsTab(Account, oy)
    CardDeck.initSlots(Account)
    LobbyHud.ribbon("카드 컬렉션", 360, oy + 10, 330)
    -- 덱 메뉴 ☰ + 덱 칸 1~4 + 평균 마나
    LobbyHud.tab(MENU_BTN.x, MENU_BTN.y + oy, MENU_BTN.w, MENU_BTN.h, ArmyUI.deckMenu)
    love.graphics.setColor(PAPER[1], PAPER[2], PAPER[3])
    for k = 0, 2 do love.graphics.rectangle("fill", MENU_BTN.x + 18, MENU_BTN.y + oy + 17 + k * 12, 36, 6, 3, 3) end
    for i = 1, #Account.decks do
        local x, y, w, h = slotTabRect(i)
        local on = (i == Account.deckIndex)
        LobbyHud.tab(x, y + oy, w, h, on)
        local c = PAPER
        local ty = y + oy + 12
        if on then c = { 1, 0.84, 0.37 }; ty = ty - 4 end
        LobbyHud.text(tostring(i), x, ty, w, "center", 1.5, c)
    end
    local avg = CardDeck.avgCost(Account, ArmyUI.costOf)
    LobbyHud.box(476, CT_BAR + oy + 6, 224, 54, 27, { 0.08, 0.11, 0.21 }, INK, 4)
    manaGem(506, CT_BAR + oy + 33, "")
    LobbyHud.text(string.format("평균 %.1f", avg), 528, CT_BAR + oy + 18, 164, "center", 1.05, { 0.85, 0.65, 1 })
    -- 지금 전투 덱 8장
    for i = 1, CardDeck.SIZE do
        local x, y = deckCardPos(i)
        y = y + oy
        local id = Account.cardDeck[i]
        if ArmyUI.useId then y = y + math.sin(love.timer.getTime() * 14 + i) * 3 end
        if id and id ~= "" then
            local lifted = ArmyUI.menu ~= nil and ArmyUI.menu.slot == i
            drawRealCard(Account, id, x, y, "deck", lifted)
            drawCardProgress(Account, id, x, y + RC_H + 14)
        else
            drawEmptyCard(x, y)
        end
    end
    -- 내 카드 컬렉션
    local items, ownY, sealY, nOwn, total, elfY = collectionItems(Account)
    local own, all = 0, #ArmyUI.ALL_CARDS
    for _, u in ipairs(ArmyUI.ALL_CARDS) do
        if ArmyUI.isOwned(Account, u.id) then own = own + 1 end
    end
    LobbyHud.ribbon("내 카드 컬렉션", 360, CT_COL + oy, 360)
    LobbyHud.text("모은 카드 " .. own .. " / " .. all, 0, CT_COL + oy + 62, 720, "center", 0.95, PAPER)
    subTitle("해금된 카드", ownY + oy)
    if nOwn == 0 then LobbyHud.text("덱에 넣지 않은 카드가 없어요", 0, ownY + oy + 110, 720, "center", 0.95, PAPER) end
    subTitle("미발견 카드", sealY + oy)
    subTitle("엘프 (전투 그림 준비 중)", elfY + oy)
    for _, it in ipairs(items) do
        local y = it.y + oy
        if y + RC_CELL > ArmyUI.TOP - 40 and y < ArmyUI.BOTTOM + 40 then
            local lifted = ArmyUI.menu ~= nil and ArmyUI.menu.slot == nil and ArmyUI.menu.id == it.id
            if it.mode == "elf" then drawElfCard(it.elf, it.x, y)
            else drawRealCard(Account, it.id, it.x, y, it.mode, lifted) end
            if it.mode == "owned" then drawCardProgress(Account, it.id, it.x, y + RC_H + 14)
            end
        end
    end
    return total
end

-- ── 덱 메뉴 (☰) ──
local DECK_MENU = {
    { id = "add", label = "덱 추가", kind = "green" },
    { id = "del", label = "삭제", kind = "red", gapAfter = true },
    { id = "auto", label = "자동 채우기", kind = "green" },
    { id = "copy", label = "복사", kind = "blue" },
    { id = "paste", label = "붙여넣기", kind = "gray", gapAfter = true },
    { id = "link", label = "링크", kind = "blue" },
}
local function deckMenuRects()
    local x = 20
    local y = math.max(ArmyUI.TOP + 6, ArmyUI.TOP + CT_BAR - ArmyUI.scroll + 70)
    local rects = {}
    local by = y + 16
    for i, it in ipairs(DECK_MENU) do
        rects[i] = { x = x + 16, y = by, w = 248, h = 58 }
        by = by + 68
        if it.gapAfter then by = by + 14 end
    end
    return { x = x, y = y, w = 280, h = by - y + 6 }, rects
end
local function drawDeckMenu()
    if not ArmyUI.deckMenu then return end
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", 0, ArmyUI.TOP, 720, ArmyUI.BOTTOM - ArmyUI.TOP)
    local panel, rects = deckMenuRects()
    LobbyHud.box(panel.x, panel.y, panel.w, panel.h, 20, PAPER, INK, 5)
    for i, it in ipairs(DECK_MENU) do
        local r = rects[i]
        goldButton(r.x, r.y, r.w, r.h, it.label, it.kind, true, 1.15)
        if it.gapAfter then
            love.graphics.setColor(0.6, 0.45, 0.3, 0.6)
            love.graphics.rectangle("fill", r.x + 20, r.y + r.h + 9, r.w - 40, 3)
        end
    end
end
local function afterDeckChange(Account)
    CardDeck.syncLines(Account, ArmyUI.UNIT_BY_ID)
    SaveSystem.save(Account)
end
local function deckMenuClick(Account, x, y)
    local panel, rects = deckMenuRects()
    ArmyUI.deckMenu = false
    local act = nil
    for i, it in ipairs(DECK_MENU) do
        local r = rects[i]
        if inside(x, y, r.x, r.y, r.w, r.h) then act = it.id end
    end
    if not act then return end
    SFX.play("click")
    if act == "add" then
        local n = CardDeck.addSlot(Account)
        if n then LobbyUI.toast(n .. "번 덱을 만들었어요 (지금 덱을 본떠 시작)")
        else LobbyUI.toast("덱은 " .. CardDeck.MAX_DECKS .. "개까지 만들 수 있어요") end
    elseif act == "del" then
        if CardDeck.deleteSlot(Account) then LobbyUI.toast("덱을 지웠어요")
        else LobbyUI.toast("마지막 덱은 지울 수 없어요") end
    elseif act == "auto" then
        local n = CardDeck.autoFill(Account, function(id) return ArmyUI.isOwned(Account, id) end, CardDeck.collectionOrder(ArmyUI.ALL_CARDS))
        if n > 0 then LobbyUI.toast("빈 칸 " .. n .. "개를 채웠어요")
        else LobbyUI.toast("채울 빈 칸이 없어요") end
    elseif act == "copy" then
        CardDeck.copyDeck(Account)
        LobbyUI.toast("덱을 복사했어요")
    elseif act == "paste" then
        if CardDeck.pasteDeck(Account, function(id) return ArmyUI.isOwned(Account, id) end) then LobbyUI.toast("복사한 덱을 붙여넣었어요")
        else LobbyUI.toast("먼저 덱을 복사하세요") end
    elseif act == "link" then
        local code = CardDeck.linkCode(Account)
        love.system.setClipboardText(code)
        LobbyUI.toast("덱 코드를 복사했어요")
    end
    afterDeckChange(Account)
end

-- ── 카드 작은 메뉴 ([정보] + [제거] 또는 [사용]) ──
local MENU_W, MENU_BH = 176, 62
local function menuRects()
    local m = ArmyUI.menu
    local x = math.max(8, math.min(720 - MENU_W - 8, m.x))
    local y = m.y
    if y + MENU_BH * 2 + 26 > ArmyUI.BOTTOM then y = ArmyUI.BOTTOM - MENU_BH * 2 - 26 end
    if y < ArmyUI.TOP + 4 then y = ArmyUI.TOP + 4 end
    return { x = x, y = y, w = MENU_W, h = MENU_BH * 2 + 26 },
           { x = x + 10, y = y + 8, w = MENU_W - 20, h = MENU_BH },
           { x = x + 10, y = y + 16 + MENU_BH, w = MENU_W - 20, h = MENU_BH }
end
local function drawMenu(Account)
    local m = ArmyUI.menu
    if not m then return end
    local panel, b1, b2 = menuRects()
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.rectangle("fill", 0, ArmyUI.TOP, 720, ArmyUI.BOTTOM - ArmyUI.TOP)
    LobbyHud.box(panel.x, panel.y, panel.w, panel.h, 16, PAPER, INK, 4)
    goldButton(b1.x, b1.y, b1.w, b1.h, "정보", "blue", true, 1.15)
    if m.slot then goldButton(b2.x, b2.y, b2.w, b2.h, "제거", "red", true, 1.15)
    else goldButton(b2.x, b2.y, b2.w, b2.h, "사용", "green", true, 1.15) end
end
local function menuClick(Account, x, y)
    local m = ArmyUI.menu
    local _, b1, b2 = menuRects()
    ArmyUI.menu = nil
    if inside(x, y, b1.x, b1.y, b1.w, b1.h) then ArmyUI.openDetail(m.id); return end
    if inside(x, y, b2.x, b2.y, b2.w, b2.h) then
        if m.slot then
            CardDeck.removeAt(Account, m.slot)
            afterDeckChange(Account)
            LobbyUI.toast(ArmyUI.unitName(m.id) .. " 카드를 덱에서 뺐어요 (빈 칸을 눌러 채우기)")
        else
            ArmyUI.useId = m.id
            ArmyUI.scroll = 0; KineticScroll.reset(ArmyUI.ks)
            LobbyUI.toast("바꿀 덱 카드를 누르세요")
        end
        SFX.play("click")
    end
end

-- ── 카드 고르기 창 (빈 덱 칸을 눌렀을 때) ──
local PK = { x = 24, y = 150, w = 672, h = 1000 }
local function pickerList(Account)
    local list = {}
    for _, id in ipairs(CardDeck.collectionOrder(ArmyUI.ALL_CARDS)) do
        if ArmyUI.isOwned(Account, id) and not CardDeck.slotOf(Account, id) then table.insert(list, id) end
    end
    return list
end
local PICK_S = 0.68   -- 고르기 창 카드 배율
local function pickerRect(k)
    local c = (k - 1) % 4
    local r = math.floor((k - 1) / 4)
    return PK.x + 22 + c * 160, PK.y + 110 + r * 212, RC_W * PICK_S, RC_H * PICK_S
end
local function drawPicker(Account)
    if not ArmyUI.picker then return end
    love.graphics.setColor(0.05, 0.03, 0.01, 0.75)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    LobbyHud.box(PK.x, PK.y, PK.w, PK.h, 26, { 0.20, 0.32, 0.56 }, INK, 6)
    LobbyHud.ribbon(ArmyUI.picker .. "번 칸에 넣을 카드", PK.x + PK.w / 2, PK.y + 24, 420, 1.1)
    local list = pickerList(Account)
    for k, id in ipairs(list) do
        if k > 16 then break end
        local x, y = pickerRect(k)
        love.graphics.push(); love.graphics.translate(x, y); love.graphics.scale(PICK_S, PICK_S)
        drawRealCard(Account, id, 0, 0, "owned", false)
        love.graphics.pop()
    end
    if #list == 0 then LobbyHud.text("덱에 넣을 수 있는 다른 카드가 없어요", PK.x, PK.y + 300, PK.w, "center", 1.1, { 1, 0.85, 0.5 }) end
    goldButton(PK.x + PK.w / 2 - 110, PK.y + PK.h - 90, 220, 66, "닫기", "gray", true, 1.2)
end
local function pickerClick(Account, x, y)
    if inside(x, y, PK.x + PK.w / 2 - 110, PK.y + PK.h - 90, 220, 66) or not inside(x, y, PK.x, PK.y, PK.w, PK.h) then
        ArmyUI.picker = false; SFX.play("click"); return
    end
    for k, id in ipairs(pickerList(Account)) do
        if k > 16 then break end
        local cx, cy, cw, ch = pickerRect(k)
        if inside(x, y, cx, cy, cw, ch) then
            CardDeck.put(Account, ArmyUI.picker, id)
            afterDeckChange(Account)
            LobbyUI.toast(ArmyUI.picker .. "번 칸: " .. ArmyUI.unitName(id))
            ArmyUI.picker = false
            SFX.play("click")
            return
        end
    end
end

local function tapCards(Account, x, y)
    CardDeck.initSlots(Account)
    if inside(x, y, MENU_BTN.x, MENU_BTN.y, MENU_BTN.w, MENU_BTN.h) then
        ArmyUI.deckMenu = true; SFX.play("click"); return
    end
    for i = 1, #Account.decks do
        local sx, sy, sw, sh = slotTabRect(i)
        if inside(x, y, sx, sy, sw, sh) then
            if i ~= Account.deckIndex then
                CardDeck.selectSlot(Account, i)
                afterDeckChange(Account)
                LobbyUI.toast(i .. "번 덱으로 바꿨어요 (전투에 이 덱이 나가요)")
            end
            SFX.play("click")
            return
        end
    end
    for i = 1, CardDeck.SIZE do
        local dx, dy = deckCardPos(i)
        if inside(x, y, dx, dy, RC_W, RC_H) then
            local id = Account.cardDeck[i]
            if ArmyUI.useId then
                local nid = ArmyUI.useId
                ArmyUI.useId = nil
                CardDeck.put(Account, i, nid)
                afterDeckChange(Account)
                LobbyUI.toast(i .. "번 칸: " .. ArmyUI.unitName(nid))
            elseif id and id ~= "" then
                ArmyUI.menu = { id = id, slot = i, x = dx - 12, y = dy + RC_H - ArmyUI.scroll + ArmyUI.TOP - 70 }
            else
                ArmyUI.picker = i
            end
            SFX.play("click")
            return
        end
    end
    if ArmyUI.useId then ArmyUI.useId = nil; LobbyUI.toast("교체를 취소했어요"); return end
    local items = collectionItems(Account)
    for _, it in ipairs(items) do
        if inside(x, y, it.x, it.y, RC_W, RC_H) then
            if it.mode == "owned" then
                ArmyUI.menu = { id = it.id, slot = nil, x = it.x - 12, y = it.y + RC_H - ArmyUI.scroll + ArmyUI.TOP - 70 }
            elseif it.mode == "elf" then
                LobbyUI.toast(it.elf.name .. ": 엘프 종족은 전투 그림을 만드는 중이에요 (4단계 진화 카드 완성)")
            else
                LobbyUI.toast("아직 발견하지 못한 카드예요 · 보상 상자와 상점에서 얻을 수 있어요")
            end
            SFX.play("click")
            return
        end
    end
end

-- ── 마법 스킬 ──
local MAGIC_W, MAGIC_H, MAGIC_CELL = 208, 214, 270
local function magicList()
    local list = {}
    for _, s in ipairs(ArmyUI.SKILLS) do
        if s.id ~= "king" then table.insert(list, s) end   -- v0.37.0 영웅 삭제: 영웅의 돌격 빼기
    end
    return list
end
local function magicPos(k)
    local c = (k - 1) % 3
    local r = math.floor((k - 1) / 3)
    return 24 + c * 232, 96 + r * MAGIC_CELL
end
local function magicUnlocked(Account, s)
    if ArmyUI.TEST_OPEN then return true end
    return wins(Account) >= (s.need or 0)
end
-- v0.43.1 마법 탭 = 1회용 마법 카드 10종 (카드 그림 · 마나 · 설명). 덱에 든 마법은 금테 "덱 n번"
--   누르면 덱의 마법 칸(1~3)에 넣음 (이미 있으면 그 칸 설명만)
local function drawMagicTab(Account, oy)
    LobbyHud.ribbon("마법 카드 (1회용)", 360, oy + 10, 360)
    BattleDeck.ensure(Account)
    for k, key in ipairs(BattleDeck.SKILL_ORDER) do
        local sd = BattleDeck.SKILLS[key]
        local x, y = magicPos(k)
        y = y + oy
        local slot = nil
        for i = 1, BattleDeck.SKILL_SLOTS do if Account.skillCards[i] == key then slot = i end end
        local fc = { 0.72, 0.47, 0.96 }
        if slot then fc = { 1.0, 0.84, 0.43 } end
        love.graphics.setColor(0, 0, 0, 0.35); love.graphics.ellipse("fill", x + MAGIC_W / 2, y + MAGIC_H + 12, MAGIC_W * 0.45, 9)
        love.graphics.setColor(fc[1] * 0.45, fc[2] * 0.45, fc[3] * 0.45); love.graphics.rectangle("fill", x, y + 7, MAGIC_W, MAGIC_H, 14, 14)
        LobbyHud.box(x, y, MAGIC_W, MAGIC_H, 14, fc, INK, 4)
        local ax, ay, aw, ah = x + 9, y + 9, MAGIC_W - 18, MAGIC_H - 60
        local im = TeamArt.cardArtImage(BattleDeck.skillId(key), 1)
        if im then
            love.graphics.setColor(1, 1, 1)
            local kk = math.min(aw / im:getWidth(), ah / im:getHeight())
            love.graphics.draw(im, ax + aw / 2, ay + ah / 2, 0, kk, kk, im:getWidth() / 2, im:getHeight() / 2)
        end
        -- 마나 방울
        love.graphics.setColor(0.45, 0.25, 0.85); love.graphics.circle("fill", ax + 18, ay + 18, 16)
        LobbyHud.text(tostring(sd.cost), ax + 2, ay + 6, 32, "center", 0.9)
        LobbyHud.text(sd.name, x, y + MAGIC_H - 44, MAGIC_W, "center", 0.95, PAPER)
        if slot then LobbyHud.text("덱 " .. slot .. "번", x, y + MAGIC_H + 18, MAGIC_W, "center", 0.8, { 1, 0.88, 0.5 })
        else LobbyHud.text("눌러서 덱에 넣기", x, y + MAGIC_H + 18, MAGIC_W, "center", 0.72, { 0.85, 0.85, 0.95 }) end
    end
    return 96 + math.ceil(#BattleDeck.SKILL_ORDER / 3) * MAGIC_CELL + 40
end
ArmyUI.magicNext = 1   -- 다음에 바꿀 마법 칸 (1 → 2 → 3 → 1)
local function tapMagic(Account, x, y)
    BattleDeck.ensure(Account)
    for k, key in ipairs(BattleDeck.SKILL_ORDER) do
        local mx, my = magicPos(k)
        if inside(x, y, mx, my, MAGIC_W, MAGIC_H) then
            local sd = BattleDeck.SKILLS[key]
            local slot = nil
            for i = 1, BattleDeck.SKILL_SLOTS do if Account.skillCards[i] == key then slot = i end end
            if slot then
                LobbyUI.toast(sd.name .. " (덱 " .. slot .. "번): " .. sd.desc)
            else
                local i = ArmyUI.magicNext
                BattleDeck.putSkill(Account, i, key)
                ArmyUI.magicNext = (i % BattleDeck.SKILL_SLOTS) + 1
                LobbyUI.toast("마법 " .. i .. "번 칸: " .. sd.name .. " — " .. sd.desc)
                SaveSystem.save(Account)
            end
            SFX.play("click")
            return
        end
    end
end

-- ── 이모티콘 (곧 열림) ──
local function drawEmoteTab(Account, oy)
    LobbyHud.ribbon("이모티콘", 360, oy + 10, 280)
    LobbyHud.box(40, oy + 96, 640, 120, 22, PAPER, INK, 4)
    LobbyHud.text("곧 열려요", 40, oy + 116, 640, "center", 1.4, { 0.20, 0.32, 0.56 }, false)
    LobbyHud.text("전투 중에 쓸 이모티콘을 모을 수 있어요", 40, oy + 166, 640, "center", 0.95, { 0.54, 0.35, 0.17 }, false)
    for k = 1, 8 do
        local c = (k - 1) % 4
        local r = math.floor((k - 1) / 4)
        local cx, cy = 104 + c * 170, oy + 330 + r * 190
        love.graphics.setColor(0, 0, 0, 0.3); love.graphics.circle("fill", cx, cy + 8, 66)
        love.graphics.setColor(INK[1], INK[2], INK[3]); love.graphics.circle("fill", cx, cy, 66)
        love.graphics.setColor(0.36, 0.30, 0.30); love.graphics.circle("fill", cx, cy, 60)
        love.graphics.polygon("fill", cx - 30, cy + 40, cx - 46, cy + 76, cx - 4, cy + 54)
        drawSeal(cx - 60, cy - 60, 120, 120)
    end
    return 760
end

-- ── 타워 컬렉션 (성 모양 + 건물 강화) ──
local TW_W, TW_H = 320, 250
local function towerPos(k)
    local c = (k - 1) % 2
    local r = math.floor((k - 1) / 2)
    return 26 + c * 348, 96 + r * (TW_H + 30)
end
local function towerBuildingItems(top)
    local items, y = {}, top
    for _, bid in ipairs({ "castle", "defense_tower" }) do
        for _, b in ipairs(ArmyUI.BUILDINGS) do
            if b.id == bid then
                table.insert(items, { kind = "bld", b = b, x = 16, y = y, w = 688, h = 168, btn = { x = 476, y = y + 82, w = 208, h = 70 } })
                y = y + 194
            end
        end
    end
    return items, y
end
local TW_BLD_TOP = 96 + 2 * (TW_H + 30) + 110
-- v0.43.0 건물 진화 (캐슬 · 방어탑 4단계): 큰 그림 + 4단계 줄 + 다음 단계 능력 + [진화] 버튼
local EV_TOP, EV_H = 96, 470
local function evoRect(k)
    local y = EV_TOP + (k - 1) * (EV_H + 24)
    return { x = 16, y = y, w = 688, h = EV_H, btn = { x = 400, y = y + EV_H - 96, w = 280, h = 76 } }
end
local function drawTowerTab(Account, oy)
    LobbyHud.ribbon("건물 진화", 360, oy + 10, 300)
    for k, id in ipairs(BuildingUp.IDS) do
        local r = evoRect(k)
        local x, y, w, h = r.x, r.y + oy, r.w, r.h
        local info = BuildingUp.INFO[id]
        local lv = BuildingUp.level(Account, id)
        love.graphics.setColor(0, 0, 0, 0.4)
        love.graphics.rectangle("fill", x + 3, y + 8, w, h, 18)
        love.graphics.setColor(1, 1, 1)
        LobbyHud.clothPanel(x, y, w, h)
        -- 큰 그림 (지금 단계)
        local im = LobbyHud.img(BuildingUp.art(id, lv))
        if im then
            love.graphics.setColor(1, 1, 1, 0.25)
            love.graphics.circle("fill", x + 170, y + 200, 140)
            love.graphics.setColor(1, 1, 1)
            local kk = math.min(300 / im:getWidth(), 300 / im:getHeight())
            love.graphics.draw(im, x + 170, y + 352, 0, kk, kk, im:getWidth() / 2, im:getHeight())
        end
        shadowText(info.name .. "  " .. lv .. "단계", x + 340, y + 26, 330, "left", 1.5, { 1, 0.95, 0.8 })
        shadowText(info.stageNames[lv], x + 340, y + 74, 330, "left", 1.1, { 1, 0.84, 0.43 })
        shadowText("지금: " .. info.perks[lv], x + 340, y + 118, 330, "left", 0.9, { 0.9, 0.92, 1 })
        if lv < BuildingUp.MAX then
            shadowText("다음: " .. info.perks[lv + 1], x + 340, y + 152, 330, "left", 0.9, { 0.55, 1, 0.55 })
        end
        -- 4단계 작은 그림 줄
        for st = 1, BuildingUp.MAX do
            local tx = x + 340 + (st - 1) * 84
            local ty = y + 196
            if st == lv then LobbyHud.box(tx - 4, ty - 4, 80, 108, 12, { 1.0, 0.84, 0.43 }, INK, 3)
            else LobbyHud.box(tx, ty, 72, 100, 10, { 0.16, 0.22, 0.42 }, INK, 2) end
            local ti = LobbyHud.img(BuildingUp.art(id, st))
            if ti then
                local tk = math.min(64 / ti:getWidth(), 88 / ti:getHeight())
                if st <= lv then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.15, 0.15, 0.25, 0.9) end
                love.graphics.draw(ti, tx + 36, ty + 96, 0, tk, tk, ti:getWidth() / 2, ti:getHeight())
            end
        end
        -- 진화 버튼
        local cost = BuildingUp.need(Account, id)
        if cost then
            local can = (Account.gold or 0) >= cost
            goldButton(r.btn.x, r.btn.y + oy, r.btn.w, r.btn.h, "진화!  " .. shortNum(cost) .. "G", "gold", can, 1.15)
        else
            goldButton(r.btn.x, r.btn.y + oy, r.btn.w, r.btn.h, "최고 단계", "gray", false, 1.15)
        end
    end
    return EV_TOP + #BuildingUp.IDS * (EV_H + 24) + 30
end
local function tapTower(Account, x, y)
    for k, id in ipairs(BuildingUp.IDS) do
        local r = evoRect(k)
        if inside(x, y, r.btn.x, r.btn.y, r.btn.w, r.btn.h) then
            local lv0 = BuildingUp.level(Account, id)
            local ok, why = BuildingUp.up(Account, id)
            if ok then
                PromoFx.startBuilding(BuildingUp.art(id, lv0), BuildingUp.art(id, lv0 + 1), BuildingUp.INFO[id].name, lv0 + 1, BuildingUp.INFO[id].stageNames[lv0 + 1])
                SaveSystem.save(Account)
            else
                LobbyUI.toast(why or "진화할 수 없어요")
                SFX.play("click")
            end
            return
        end
    end
end

-- ── 배지 ──
local BG_W, BG_H = 320, 170
local function badgePos(k)
    local c = (k - 1) % 2
    local r = math.floor((k - 1) / 2)
    return 26 + c * 348, 96 + r * (BG_H + 24)
end
local function drawBadgeTab(Account, oy)
    LobbyHud.ribbon("배지", 360, oy + 10, 240)
    local cur = BadgeArt.current(Account)
    for k, b in ipairs(BadgeArt.LIST) do
        local x, y = badgePos(k)
        y = y + oy
        local on = (b.id == cur)
        if on then LobbyHud.box(x - 4, y - 4, BG_W + 8, BG_H + 8, 18, { 1, 0.84, 0.37 }, INK, 4)
        else LobbyHud.box(x, y, BG_W, BG_H, 16, { 0.93, 0.82, 0.62 }, { 0.6, 0.42, 0.24 }, 3) end
        BadgeArt.draw(b.id, x + 8, y + 16, (BG_W - 16) * BadgeArt.BANNER_W / BadgeArt.SRC_W)
        local label = b.name
        if on then label = label .. " · 사용 중" end
        LobbyHud.text(label, x, y + BG_H - 38, BG_W, "center", 0.9, { 0.23, 0.14, 0.09 }, false)
    end
    return 96 + math.ceil(#BadgeArt.LIST / 2) * (BG_H + 24) + 30
end
local function tapBadge(Account, x, y)
    for k, b in ipairs(BadgeArt.LIST) do
        local bx, by = badgePos(k)
        if inside(x, y, bx, by, BG_W, BG_H) then
            Account.badgeId = b.id
            SaveSystem.save(Account)
            LobbyUI.toast("배지를 '" .. b.name .. "'(으)로 바꿨어요")
            SFX.play("click")
            return
        end
    end
end

local function drawTabContent(Account, oy)
    local t = ArmyUI.tab
    if t == "magic" then return drawMagicTab(Account, oy) end
    if t == "emote" then return drawEmoteTab(Account, oy) end
    if t == "tower" then return drawTowerTab(Account, oy) end
    return drawCardsTab(Account, oy)
end
local function tapTabContent(Account, x, cy)
    local t = ArmyUI.tab
    if t == "magic" then tapMagic(Account, x, cy)
    elseif t == "tower" then tapTower(Account, x, cy)
    elseif t == "badge" then tapBadge(Account, x, cy)
    elseif t == "cards" then tapCards(Account, x, cy) end
end

-- 위쪽 아이콘 탭 5칸
local function drawColTabs()
    for i, tb in ipairs(ArmyUI.TABS) do
        local x, y, w, h = colTabRect(i)
        local on = (ArmyUI.tab == tb.id)
        LobbyHud.tab(x, y, w, h, on)
        local s = 58
        local cy = y + h / 2
        if on then s = 68; cy = cy - 4 end
        LobbyHud.icon(tb.icon, x + w / 2, cy, s)
    end
end

-- ───────── 위쪽 바 (로비와 같은 자원 바) ─────────
local function drawTopBar(Account)
    LobbyHud.drawTopBand(Account)   -- v0.36.1 로비와 같은 자원 바로 통일
end

-- ───────── 유닛 상세 창 ─────────
local DP = { x = 36, y = 396, w = 648, h = 846 }
local function detailRects(Account, id)
    local u = ArmyUI.UNIT_BY_ID[id]
    local r = {
        close = { x = DP.x + DP.w - 58, y = DP.y - 24, w = 72, h = 72 },
        b1 = { x = DP.x + 30, y = DP.y + DP.h - 100, w = 180, h = 76 },
        b2 = { x = DP.x + 228, y = DP.y + DP.h - 100, w = 236, h = 76 },
        b3 = { x = DP.x + 482, y = DP.y + DP.h - 100, w = 136, h = 76 },
        promos = {}
    }
    -- 전직 전 유닛: 전직 후보 (세 번째 버튼)
    for _, v in ipairs(ArmyUI.UNITS) do
        if v.from == id and not v.lvl then table.insert(r.promos, v.id) end
    end
    return r, u
end

local PROD_IV = { Knight = 3.0, Swordsman = 3.0, Berserker = 3.0, Lancer = 3.2, Horseman = 4.0, Archer = 3.0, Mage = 3.0,
                  Special1 = 4.2, Special2 = 4.8, Griffin = 3.6, SkyKnight = 4.4 }
-- v0.24.0
for _, e in ipairs(HeroRoster.EXCLUSIVE) do PROD_IV[e.id] = e.iv end
local function unitStats(Account, id)
    local spec = HeroRoster.HEROES.human.units[id] or {}
    local ub = HeroInv.getUnitBonuses(Account, id)
    local p = Account.unitProgress[id] or { level = 1 }
    local ud = HeroInv.UNIT_BY_ID[id]
    local atk = math.floor(((spec.atk or 0) + ub.atkBonus) * ub.atkMult + 0.5)
    local hp = math.floor((spec.hp or 0) * ub.hpMult + 0.5)
    local def = (spec.def or 0) + ub.defBonus
    local ivBase = PROD_IV[id]
    local iv = ivBase and (ivBase * (ub.prodMult or 1)) or nil
    local nAtk = math.floor((ud and ud.atkPerLv or 2) * ub.atkMult + 0.5)
    local nHp = math.floor((spec.hp or 0) * (ud and ud.hpPctPerLv or 7) / 100 + 0.5)
    return { atk = atk, hp = hp, def = def, iv = iv, nAtk = nAtk, nHp = nHp, nDef = (ud and ud.defPerLv or 0), level = p.level }
end

-- v0.41.0 전직 4단계 그림 줄 (상세 창 위): 지금 단계 = 금테 · 다음 단계 = 실루엣 + "Lv.N에 전직" · 지난 단계 = 밝게
function ArmyUI.drawGradeStrip(Account, id, appear)
    local cur = CardGrade.of(Account, id)
    local tw, th, gap = 104, 80, 14
    local x0 = 360 - (tw * 4 + gap * 3) / 2
    local y0 = 72
    love.graphics.setColor(0.06, 0.09, 0.22, 0.85 * appear)
    love.graphics.rectangle("fill", x0 - 14, y0 - 40, tw * 4 + gap * 3 + 28, th + 82, 18)
    love.graphics.setColor(1.0, 0.84, 0.43, appear)
    love.graphics.printf("전직 단계", x0, y0 - 34, (tw * 4 + gap * 3) / 0.9, "center", 0, 0.9, 0.9)
    for g = 1, 4 do
        local x = x0 + (g - 1) * (tw + gap)
        local gi = CardGrade.info(g)
        love.graphics.setColor(gi.color[1], gi.color[2], gi.color[3], appear)
        love.graphics.rectangle("fill", x - 4, y0 - 4, tw + 8, th + 8, 10)
        love.graphics.setColor(0.95, 0.89, 0.76, appear)
        love.graphics.rectangle("fill", x, y0, tw, th, 7)
        local im = TeamArt.cardArtImage(id, g)
        if im then
            if g <= cur then love.graphics.setColor(1, 1, 1, appear)
            elseif g == cur + 1 then love.graphics.setColor(0.18, 0.16, 0.26, 0.9 * appear)
            else love.graphics.setColor(0.10, 0.10, 0.16, 0.8 * appear) end
            love.graphics.draw(im, x, y0, 0, tw / im:getWidth(), th / im:getHeight())
        end
        if g == cur then
            love.graphics.setColor(1.0, 0.84, 0.43, appear)
            love.graphics.setLineWidth(4); love.graphics.rectangle("line", x - 6, y0 - 6, tw + 12, th + 12, 12); love.graphics.setLineWidth(1)
        end
        local label = gi.name
        if g > cur then label = "Lv." .. tostring(CardGrade.NEED_LEVEL[g - 1] or 0) .. " 전직" end
        if g == cur then label = gi.name .. " (지금)" end
        love.graphics.setColor(1, 1, 1, appear)
        love.graphics.printf(label, x - 10, y0 + th + 10, (tw + 20) / 0.72, "center", 0, 0.72, 0.72)
    end
    love.graphics.setColor(1, 1, 1)
end

local function drawDetail(Account)
    local id = ArmyUI.detail
    if not id then return end
    local r, u = detailRects(Account, id)
    local owned, deployed, p, needC, needG, ready = cardState(Account, id)
    local appear = math.min(1, ArmyUI.detailT / 0.18)
    love.graphics.setColor(0.07, 0.07, 0.14, 0.78 * appear)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    -- 큰 카드 그림 (창 위 금테 액자) · v0.38.2 옛 일러스트 대신 카드와 같은 그림
    local il = TeamArt.cardArtImage(id, CardGrade.of(Account, id))
    local glow = 0.5 + 0.5 * math.sin(love.timer.getTime() * 2)
    love.graphics.setColor(1.00, 0.84, 0.37, 0.18 + 0.08 * glow)
    love.graphics.circle("fill", 360, DP.y - 110, 150)
    if il then
        local bob = math.sin(love.timer.getTime() * 2) * 4
        local aw = 260 * (0.9 + 0.1 * appear)   -- v0.41.0 위에 전직 단계 줄이 들어가서 작게
        local ah = aw * il:getHeight() / il:getWidth()
        local ax, ay = 360 - aw / 2, DP.y - 18 - ah + bob
        local gc = CardGrade.info(CardGrade.of(Account, id)).color
        love.graphics.setColor(0, 0, 0, 0.35 * appear)
        love.graphics.rectangle("fill", ax - 8, ay - 2, aw + 16, ah + 18, 16)
        love.graphics.setColor(gc[1], gc[2], gc[3], appear)
        love.graphics.rectangle("fill", ax - 10, ay - 10, aw + 20, ah + 20, 16)
        love.graphics.setColor(0.99, 0.84, 0.40, appear)
        love.graphics.setLineWidth(3); love.graphics.rectangle("line", ax - 10, ay - 10, aw + 20, ah + 20, 16); love.graphics.setLineWidth(1)
        local pa = LobbyHud.img("art/ui_kit/card/parch_art.png")   -- 카드와 같은 낡은 양피지 바탕
        if pa then
            love.graphics.setColor(1, 1, 1, appear)
            love.graphics.draw(pa, ax, ay, 0, aw / pa:getWidth(), ah / pa:getHeight())
        else
            love.graphics.setColor(0.95, 0.89, 0.76, appear)
            love.graphics.rectangle("fill", ax, ay, aw, ah)
        end
        if owned then love.graphics.setColor(1, 1, 1, appear) else love.graphics.setColor(0.34, 0.34, 0.42, appear) end
        love.graphics.draw(il, ax, ay, 0, aw / il:getWidth(), ah / il:getHeight())
    end
    ArmyUI.drawGradeStrip(Account, id, appear)
    -- 창
    love.graphics.setColor(1, 1, 1)
    LobbyHud.clothPanel(DP.x, DP.y, DP.w, DP.h, "hi")   -- v0.37.0 남색 천 + 금테
    -- 왼쪽: 카드 (양피지 실물 카드)
    local dmode = "deck"
    if not ArmyUI.isOwned(Account, id) then dmode = "sealed" end
    love.graphics.push(); love.graphics.translate(DP.x + 34, DP.y + 40); love.graphics.scale(0.85, 0.85)
    drawRealCard(Account, id, 0, 0, dmode, false)
    love.graphics.pop()
    -- 오른쪽: 이름 · 설명 · 태그
    local nx, ny, nw = DP.x + 232, DP.y + 40, DP.w - 266
    love.graphics.setColor(0.10, 0.12, 0.30, 0.95)
    love.graphics.rectangle("fill", nx, ny, nw, 60, 14)
    love.graphics.setColor(0.99, 0.82, 0.35)
    love.graphics.setLineWidth(3); love.graphics.rectangle("line", nx, ny, nw, 60, 14); love.graphics.setLineWidth(1)
    local fh = love.graphics.getFont():getHeight()
    shadowText(ArmyUI.unitName(id), nx, ny + 30 - fh * 1.5 / 2, nw, "center", 1.5, { 1, 0.95, 0.75 })
    love.graphics.setColor(0.09, 0.10, 0.18, 0.75)
    love.graphics.rectangle("fill", nx, ny + 72, nw, 174, 12)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(u.desc or "", nx + 14, ny + 84, (nw - 28) / 1.05, "left", 0, 1.05, 1.05)
    if u.hero then
        -- v0.24.0 영웅 연계 안내 (출전 영웅이 같으면 초록 "적용 중")
        local syn = ArmyUI.hasSynergy(Account, id)
        local pct = math.floor(HeroRoster.SYNERGY_ATK * 100 + 0.5)
        local stxt = syn and ("영웅 연계 적용 중: 공격 +" .. pct .. "%") or ("영웅 연계: " .. ArmyUI.heroShort(u.hero) .. " 출전 시 공격 +" .. pct .. "%")
        shadowText(stxt, nx + 14, ny + 168, nw - 28, "left", 0.85, syn and { 0.45, 1, 0.5 } or { 1, 0.82, 0.4 })
    end
    local tx = nx + 14
    local TAGC = { ["공중"] = { 0.62, 0.40, 0.95 }, ["지상"] = { 0.25, 0.68, 0.30 }, ["근접"] = { 0.85, 0.45, 0.25 },
                   ["원거리"] = { 0.25, 0.62, 0.90 }, ["광역"] = { 0.90, 0.55, 0.15 }, ["치유"] = { 0.30, 0.78, 0.55 },
                   ["공성"] = { 0.65, 0.48, 0.30 }, ["대공"] = { 0.35, 0.55, 0.95 } }
    for _, tg in ipairs(u.tags or {}) do
        local tw = 30 + love.graphics.getFont():getWidth(tg)
        chip(tx, ny + 200, tw, 34, tg, TAGC[tg] or { 0.5, 0.5, 0.6 })
        tx = tx + tw + 10
    end
    -- 능력치 4칸
    local s = unitStats(Account, id)
    local cells = {
        { ic = "atk",  label = "공격", v = s.atk, n = s.nAtk },
        { ic = "hp",   label = "HP",   v = s.hp,  n = s.nHp },
        { ic = "def",  label = "방어", v = s.def, n = s.nDef },
        { ic = "time", label = "생산 시간", v = s.iv and string.format("%.1f초", s.iv) or "1회", n = nil }
    }
    local sy = DP.y + 300
    love.graphics.setColor(0.09, 0.10, 0.18, 0.7)
    love.graphics.rectangle("fill", DP.x + 28, sy, DP.w - 56, 196, 14)
    for i, c in ipairs(cells) do
        local cx = DP.x + 40 + ((i - 1) % 2) * 292
        local cy = sy + 12 + math.floor((i - 1) / 2) * 92
        love.graphics.setColor(0.16, 0.16, 0.25)
        love.graphics.rectangle("fill", cx, cy, 280, 80, 12)
        love.graphics.setColor(0.28, 0.56, 0.95)
        love.graphics.rectangle("fill", cx + 4, cy + 4, 72, 72, 10)
        local im = ArmyUI.art and ArmyUI.art[c.ic]
        if im then love.graphics.setColor(1, 1, 1); love.graphics.draw(im, cx + 8, cy + 8, 0, 64 / im:getWidth(), 64 / im:getHeight()) end
        shadowText(c.label, cx + 88, cy + 10, 180, "left", 1.1, { 1, 0.92, 0.7 })
        shadowText(tostring(c.v), cx + 88, cy + 42, 100, "left", 1.25)
        if c.n and c.n > 0 and owned then
            shadowText("+" .. c.n, cx + 88 + love.graphics.getFont():getWidth(tostring(c.v)) * 1.25 + 10, cy + 42, 100, "left", 1.25, { 0.45, 1, 0.5 })
        end
    end
    -- v0.20 업그레이드 스킬 10개 (짝수 레벨마다 하나 · 최대 Lv20) — 칸을 누르면 설명
    local ky = sy + 206
    local perks = HeroInv.perksFor(id)
    shadowText("스킬 " .. #perks .. "개  (최대 Lv." .. HeroInv.MAX_UNIT_LEVEL .. ")", DP.x + 30, ky, DP.w, "left", 1.15, { 1, 0.9, 0.55 })
    local nextPk = nil
    for _, pk in ipairs(perks) do if p.level < pk.lv and not nextPk then nextPk = pk end end
    if nextPk then
        shadowText("다음 Lv." .. nextPk.lv .. " " .. nextPk.name .. ": " .. nextPk.desc, DP.x + 30, ky + 30, DP.w - 60, "left", 0.82, { 0.6, 1, 0.65 })
    else
        shadowText("모든 스킬을 열었어요!", DP.x + 30, ky + 30, DP.w - 60, "left", 0.85, { 1, 0.85, 0.4 })
    end
    ArmyUI.perkRects = {}
    for i2, pk in ipairs(perks) do
        local col = (i2 - 1) % 2
        local row = math.floor((i2 - 1) / 2)
        local rx = DP.x + 28 + col * 298
        local ry = ky + 58 + row * 35
        local on = (p.level >= pk.lv) and owned
        love.graphics.setColor(on and 0.20 or 0.12, on and 0.17 or 0.10, on and 0.30 or 0.16, 0.95)
        love.graphics.rectangle("fill", rx, ry, 290, 31, 8)
        if on then love.graphics.setColor(0.99, 0.82, 0.35, 0.9) else love.graphics.setColor(0.37, 0.37, 0.47, 0.6) end
        love.graphics.rectangle("line", rx, ry, 290, 31, 8)
        love.graphics.setColor(on and 1 or 0.35, on and 0.82 or 0.33, on and 0.3 or 0.4)
        love.graphics.rectangle("fill", rx + 3, ry + 3, 56, 25, 6)
        shadowText("Lv." .. pk.lv, rx + 3, ry + 15 - fh * 0.8 / 2, 56, "center", 0.8, on and { 0.25, 0.12, 0.02 } or { 0.8, 0.8, 0.85 })
        shadowText(pk.name, rx + 66, ry + 15 - fh * 0.88 / 2, 220, "left", 0.88, on and { 1, 1, 1 } or { 0.55, 0.55, 0.62 })
        table.insert(ArmyUI.perkRects, { x = rx, y = ry, w = 290, h = 31, pk = pk })
    end
    -- 버튼
    if owned then
        -- v0.29 덱 8장: 덱에 있으면 표시만, 없으면 고른 칸(selSlot)에 넣기
        if deployed then
            goldButton(r.b1.x, r.b1.y, r.b1.w, r.b1.h, "덱 " .. CardDeck.slotOf(Account, id) .. "번", "gray", false, 1.2)
        else
            goldButton(r.b1.x, r.b1.y, r.b1.w, r.b1.h, "덱에 넣기\n(" .. ArmyUI.selSlot .. "번 칸)", "blue", true, 1.0)
        end
        local canUp = p.cards >= needC and (Account.gold or 0) >= needG
        if p.level >= HeroInv.MAX_UNIT_LEVEL then
            goldButton(r.b2.x, r.b2.y, r.b2.w, r.b2.h, "최대 레벨", "gray", false, 1.15)
        else
            goldButton(r.b2.x, r.b2.y, r.b2.w, r.b2.h, shortNum(needG) .. "G\n업그레이드", "green", canUp, 1.15)
        end
        -- v0.43.0 카드 전직 (등급 4단계): 다 갖추면 보라 버튼 · 모자라면 무엇이 모자란지
        if UnitCatalog.get(id) then
            local miss = CardGrade.missing(Account, id)
            if miss == nil then goldButton(r.b3.x, r.b3.y, r.b3.w, r.b3.h, "전직!", "purple", true, 1.3)
            elseif CardGrade.need(Account, id) == nil then goldButton(r.b3.x, r.b3.y, r.b3.w, r.b3.h, "전설", "gray", false, 1.2)
            else goldButton(r.b3.x, r.b3.y, r.b3.w, r.b3.h, "전직\n" .. miss, "gray", false, 0.72) end
        elseif #r.promos > 0 then
            goldButton(r.b3.x, r.b3.y, r.b3.w, r.b3.h, "전직", "purple", true, 1.3)
        end
    elseif u.hero then
        -- v0.24.0
        shadowText("[" .. ArmyUI.heroFull(u.hero) .. "] 영웅을 해금하면 함께 합류합니다", DP.x, r.b2.y + 20, DP.w, "center", 1.1, { 1, 0.85, 0.5 })
    elseif u.lvl then
        shadowText("플레이어 Lv." .. u.lvl .. "에 해금됩니다 (지금 Lv." .. (Account.level or 1) .. ")", DP.x, r.b2.y + 20, DP.w, "center", 1.2, { 1, 0.85, 0.5 })
    elseif u.from then
        local ps = ArmyUI.promoteState(Account, id)
        -- v0.21.5 조건 글씨를 버튼 안 둘째 줄로 (스킬 칸과 겹치던 것)
        goldButton(r.b2.x - 100, r.b2.y, r.b2.w + 200, r.b2.h, "전직하기" .. ((ps.gold > 0) and ("  " .. shortNum(ps.gold) .. "G") or "") .. "\n" ..
            ArmyUI.unitName(u.from) .. " Lv." .. ps.lv .. " 필요 (지금 Lv." .. ps.baseLv .. ")", "purple", ps.ok, 0.95)
    else
        shadowText((u.need or 0) .. "승을 달성하면 해금됩니다", DP.x, r.b2.y + 20, DP.w, "center", 1.2, { 1, 0.85, 0.5 })
    end
    -- 닫기
    local c = r.close
    love.graphics.setColor(0.30, 0.13, 0.11)
    love.graphics.circle("fill", c.x + c.w / 2, c.y + c.h / 2 + 3, c.w / 2)
    love.graphics.setColor(0.90, 0.28, 0.24)
    love.graphics.circle("fill", c.x + c.w / 2, c.y + c.h / 2, c.w / 2 - 3)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setLineWidth(7)
    love.graphics.line(c.x + 22, c.y + 22, c.x + c.w - 22, c.y + c.h - 22)
    love.graphics.line(c.x + c.w - 22, c.y + 22, c.x + 22, c.y + c.h - 22)
    love.graphics.setLineWidth(1)
end

function ArmyUI.openDetail(id)
    local bu = ArmyUI.UNIT_BY_ID[id]
    if bu and bu.kind == "building" then   -- v0.30 건물 카드는 설명만
        LobbyUI.toast(bu.name .. " (비용 " .. ArmyUI.costOf(id) .. "): " .. bu.desc)
        SFX.play("click")
        return
    end
    ArmyUI.detail = id
    ArmyUI.detailT = 0
    SFX.play("click")
end

local function detailClick(Account, x, y)
    local id = ArmyUI.detail
    local r, u = detailRects(Account, id)
    if inside(x, y, r.close.x, r.close.y, r.close.w, r.close.h) or not inside(x, y, DP.x, DP.y - 380, DP.w, DP.h + 380) then
        ArmyUI.detail = nil
        SFX.play("click")
        return
    end
    local owned = ArmyUI.isOwned(Account, id)
    for _, pr in ipairs(ArmyUI.perkRects or {}) do
        if inside(x, y, pr.x, pr.y, pr.w, pr.h) then
            LobbyUI.toast("Lv." .. pr.pk.lv .. " " .. pr.pk.name .. ": " .. pr.pk.desc)
            SFX.play("click")
            return
        end
    end
    if owned then
        if inside(x, y, r.b1.x, r.b1.y, r.b1.w, r.b1.h) then
            if not CardDeck.slotOf(Account, id) then
                local old = Account.cardDeck[ArmyUI.selSlot]
                CardDeck.put(Account, ArmyUI.selSlot, id)
                CardDeck.syncLines(Account, ArmyUI.UNIT_BY_ID)
                LobbyUI.toast(ArmyUI.selSlot .. "번 칸: " .. ArmyUI.unitName(id) .. ((old and old ~= "") and (" (" .. ArmyUI.unitName(old) .. " 대신)") or ""))
                SFX.play("click")
                SaveSystem.save(Account)
            end
        elseif inside(x, y, r.b2.x, r.b2.y, r.b2.w, r.b2.h) then
            local ok = HeroInv.levelUpUnit(Account, id)
            LobbyUI.toast(HeroInv.toastMsg)
            if ok then SFX.play("coin"); SaveSystem.save(Account) end
        elseif UnitCatalog.get(id) and inside(x, y, r.b3.x, r.b3.y, r.b3.w, r.b3.h) then
            -- v0.43.0 카드 전직: 카드 합체 연출
            local miss = CardGrade.missing(Account, id)
            if miss then
                LobbyUI.toast("전직 조건: " .. miss)
                SFX.play("click")
            else
                local g0 = CardGrade.of(Account, id)
                if CardGrade.promote(Account, id) then
                    PromoFx.start(id, g0, g0 + 1, ArmyUI.unitName(id))
                    SaveSystem.save(Account)
                end
            end
        elseif #r.promos > 0 and inside(x, y, r.b3.x, r.b3.y, r.b3.w, r.b3.h) then
            -- 아직 전직하지 않은 후보를 먼저 보여줌
            local nextId = r.promos[1]
            for _, pid in ipairs(r.promos) do
                if not ArmyUI.isOwned(Account, pid) then nextId = pid; break end
            end
            ArmyUI.openDetail(nextId)
        end
    elseif u.from and not u.lvl then
        if inside(x, y, r.b2.x - 100, r.b2.y, r.b2.w + 200, r.b2.h) then
            ArmyUI.promote(Account, id)
        end
    end
end

-- ───────── 화면 그리기 ─────────
function ArmyUI.draw(Account, PortraitW, PortraitH)
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)
    LobbyHud.drawScreenBg()   -- v0.37.0 로열 블루 바탕
    -- 스크롤 내용
    love.graphics.setScissor(0, ArmyUI.TOP * sy, love.graphics.getWidth(), (ArmyUI.BOTTOM - ArmyUI.TOP) * sy)
    local oy = ArmyUI.TOP - ArmyUI.scroll
    local contentH
    contentH = drawTabContent(Account, oy)
    love.graphics.setScissor()
    ArmyUI.maxScroll = math.max(0, contentH - (ArmyUI.BOTTOM - ArmyUI.TOP))
    ArmyUI.ks.max = ArmyUI.maxScroll
    -- 위: 자원 바 + 아이콘 탭 5칸
    love.graphics.setColor(0.14, 0.25, 0.50, 0.97)   -- v0.41.0 밝게
    love.graphics.rectangle("fill", 0, 96, 720, ArmyUI.TOP - 96)
    love.graphics.setColor(1.0, 0.84, 0.37, 0.5)
    love.graphics.rectangle("fill", 0, ArmyUI.TOP - 4, 720, 4)
    drawTopBar(Account)
    drawColTabs()
    -- 스크롤 표시
    if ArmyUI.maxScroll > 0 then
        local trackH = ArmyUI.BOTTOM - ArmyUI.TOP - 20
        local thumb = math.max(60, trackH * (ArmyUI.BOTTOM - ArmyUI.TOP) / (ArmyUI.BOTTOM - ArmyUI.TOP + ArmyUI.maxScroll))
        local sp = math.max(0, math.min(ArmyUI.maxScroll, ArmyUI.scroll))
        local ty = ArmyUI.TOP + 10 + (trackH - thumb) * sp / ArmyUI.maxScroll
        love.graphics.setColor(1, 1, 1, 0.25)
        love.graphics.rectangle("fill", 710, ty, 6, thumb, 3)
    end
    -- 하단 내비게이션
    LobbyUI.drawNav("army", { army = ArmyUI.countUpgradable(Account) })
    drawPicker(Account)
    drawMenu(Account)
    drawDeckMenu()
    if ArmyUI.detail then drawDetail(Account) end
    PromoFx.draw()   -- v0.43.0 전직 연출 (맨 위)
    LobbyUI.drawToast(720, 1280)
    love.graphics.pop()
end

function ArmyUI.update(dt)
    PromoFx.update(dt)
    if ArmyUI.detail then ArmyUI.detailT = ArmyUI.detailT + dt end
    local ks = ArmyUI.ks
    if ArmyUI.pressY >= 0 and love.mouse.isDown(1) then
        local my = love.mouse.getY() * (1280 / math.max(1, love.graphics.getHeight()))
        KineticScroll.move(ks, my)
        if ks.dragged then ArmyUI.dragged = true end
    end
    local crossed, hitEdge = KineticScroll.update(ks, dt, ArmyUI.SCROLL_ROW)
    -- v0.39.0 스크롤 손맛: 카드 한 줄 지날 때 "톡", 맨 끝에 닿을 때 "툭"
    if crossed > 0 then Haptics.play("scrollTick") end
    if hitEdge then Haptics.play("scrollEdge") end
    ArmyUI.scroll = KineticScroll.offset(ks)
end

function ArmyUI.wheel(dy)
    if ArmyUI.detail or ArmyUI.picker or ArmyUI.deckMenu then return end
    KineticScroll.wheel(ArmyUI.ks, dy)
end

-- 반환: nil | 내비게이션 id ("shop" | "battle" | "quest" | "ranking")
function ArmyUI.mousepressed(x, y, Account)
    if PromoFx.active() then PromoFx.tap(); return nil end   -- v0.43.0 전직 연출 중엔 화면 누름 = 건너뛰기/닫기
    if ArmyUI.detail then
        detailClick(Account, x, y)
        return nil
    end
    if ArmyUI.picker then
        pickerClick(Account, x, y)
        return nil
    end
    if ArmyUI.menu then
        menuClick(Account, x, y)
        return nil
    end
    if ArmyUI.deckMenu then
        deckMenuClick(Account, x, y)
        return nil
    end
    if y >= LobbyUI.NAV_HIT then
        local nav = LobbyUI.navClick(x, y)
        if nav and nav ~= "army" then ArmyUI.open = false; return nav end
        if nav == "army" then ArmyUI.open = false end   -- v0.14: 같은 탭을 다시 누르면 로비로
        return nil
    end
    for i, tb in ipairs(ArmyUI.TABS) do
        local tx, ty, tw, th = colTabRect(i)
        if inside(x, y, tx, ty - 8, tw, th + 8) then
            ArmyUI.useId = nil
            ArmyUI.menu = nil
            ArmyUI.tab = tb.id; ArmyUI.scroll = 0; KineticScroll.reset(ArmyUI.ks); SFX.play("click"); return nil
        end
    end
    if y >= ArmyUI.TOP and y <= ArmyUI.BOTTOM then
        ArmyUI.pressX, ArmyUI.pressY, ArmyUI.pressScroll, ArmyUI.dragged = x, y, ArmyUI.scroll, false
        KineticScroll.press(ArmyUI.ks, y)
    end
    return nil
end



function ArmyUI.mousereleased(x, y, Account)
    if ArmyUI.pressY < 0 then return end
    local wasDrag = KineticScroll.release(ArmyUI.ks)
    if ArmyUI.dragged then wasDrag = true end
    ArmyUI.pressY = -1
    ArmyUI.dragged = false
    if wasDrag or ArmyUI.detail or ArmyUI.picker or ArmyUI.menu or ArmyUI.deckMenu then return end
    local cy = y - ArmyUI.TOP + ArmyUI.scroll
    tapTabContent(Account, x, cy)
end

return ArmyUI
