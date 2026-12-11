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
local CardDeck = require("card_deck")
local ArmyUI = {}

-- 테스트 기간: 승리 수 해금 · 전직 조건을 모두 열어 둠 (false로 바꾸면 정상 조건)
ArmyUI.TEST_OPEN = true

ArmyUI.open = false
ArmyUI.tab = "deck"        -- "deck" | "collection" (v0.29)
ArmyUI.picker = false      -- v0.29 덱 칸 카드 고르기 창 열림
ArmyUI.menu = nil          -- v0.29.2 카드를 눌렀을 때 작은 메뉴 { id, slot, x, y } (화면 좌표)
ArmyUI.useId = nil         -- v0.29.2 [사용]을 누른 카드: 덱에서 바꿀 카드를 누르면 교체
ArmyUI.scroll = 0
ArmyUI.maxScroll = 0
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

ArmyUI.TOP = 176           -- 스크롤 영역 위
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

function ArmyUI.skillUnlocked(Account, id)
    local s = ArmyUI.skillById(id)
    return s ~= nil and wins(Account) >= s.need
end

function ArmyUI.specialUnlocked(Account, id)
    return ArmyUI.isOwned(Account, id)
end

function ArmyUI.buildingCost(lv)
    return 2 + lv * 2, 150 + lv * 100   -- 카드, 골드
end

function ArmyUI.buildingMult(Account, id)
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
    ArmyUI.tab = (tab == "collection") and "collection" or "deck"
    ArmyUI.scroll = 0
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
    local th = ArmyUI.art and ArmyUI.art.thumbs[id]
    if dim then love.graphics.setColor(0.31, 0.32, 0.39) else love.graphics.setColor(1, 1, 1) end
    if th then
        local k = math.max(w / th:getWidth(), h / th:getHeight())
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

-- v0.30 전투 손패용 작은 카드 (그림 · 비용 · 이름). dim = 마나 부족
function ArmyUI.drawMiniCard(Account, id, x, y, w, h, dim, sel)
    ArmyUI.load()
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 2, y + 5, w, h, 12)
    love.graphics.setColor(0.12, 0.11, 0.18)
    love.graphics.rectangle("fill", x, y, w, h, 12)
    local bu = ArmyUI.UNIT_BY_ID[id]
    if bu and bu.kind == "building" then love.graphics.setColor(0.22, 0.34, 0.55) else love.graphics.setColor(0.28, 0.41, 0.74) end
    love.graphics.rectangle("fill", x + 4, y + 4, w - 8, h - 8, 10)
    drawThumb(id, x + 4, y + 4, w - 8, h - 30, Account, false)
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", x + 4, y + h - 28, w - 8, 24, 0)
    shadowText(ArmyUI.unitName(id), x, y + h - 26, w, "center", 0.78, { 1, 1, 1 })
    love.graphics.setColor(1, 1, 1)
    frame(ArmyUI.art and ArmyUI.art.card, x, y, w, h, 0.16, 16)
    if dim then
        love.graphics.setColor(0.05, 0.05, 0.1, 0.55)
        love.graphics.rectangle("fill", x, y, w, h, 12)
    end
    if sel then
        love.graphics.setColor(1.00, 0.90, 0.35)
        love.graphics.setLineWidth(4); love.graphics.rectangle("line", x - 2, y - 2, w + 4, h + 4, 13); love.graphics.setLineWidth(1)
    end
    local cr = 15
    love.graphics.setColor(0.20, 0.06, 0.30)
    love.graphics.circle("fill", x + 8, y + 10, cr + 3)
    love.graphics.setColor(0.82, 0.30, 0.95)
    love.graphics.circle("fill", x + 8, y + 8, cr)
    local fh0 = love.graphics.getFont():getHeight()
    shadowText(tostring(ArmyUI.costOf(id)), x + 8 - cr, y + 8 - fh0 * 1.0 / 2, cr * 2, "center", 1.0, { 1, 1, 1 })
end

-- ───────── 레이아웃 (병사 탭) ─────────
local function unitsOf(bid)
    local list = {}
    for _, u in ipairs(ArmyUI.UNITS) do if u.bld == bid then table.insert(list, u) end end
    return list
end

-- 반환: { {kind="bld", b, x,y,w,h, btn={x,y,w,h}} | {kind="unit", id, x,y,w,h} | {kind="line", y} }, 전체 높이
local function layoutUnits()
    local items = {}
    table.insert(items, { kind = "info", x = 16, y = 18, w = 688, h = 64 })   -- v0.23 출전 칸 n/5
    local y = 112
    for i, b in ipairs(ArmyUI.BUILDINGS) do
        table.insert(items, { kind = "bld", b = b, x = 16, y = y, w = 688, h = 168, btn = { x = 476, y = y + 82, w = 208, h = 70 } })
        y = y + 182
        local us = unitsOf(b.id)
        for k, u in ipairs(us) do
            local c = (k - 1) % 4
            local r = math.floor((k - 1) / 4)
            table.insert(items, { kind = "unit", id = u.id, x = 20 + c * 172, y = y + 10 + r * 246, w = CARD_W, h = CARD_H })
        end
        if #us > 0 then y = y + math.ceil(#us / 4) * 246 + 6 end
        if i < #ArmyUI.BUILDINGS then
            table.insert(items, { kind = "line", y = y + 4 })
            y = y + 26
        end
    end
    return items, y + 24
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
    if not frame(ArmyUI.art and ArmyUI.art.panel, x, y, w, h, 0.22, 46) then
        UI.drawPanel(x, y, w, h, 16, { 0.25, 0.16, 0.08, 0.96 }, { 0.95, 0.78, 0.28, 0.9 }, 2)
    end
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

local function drawUnitsTab(Account, oy)
    local items, total = layoutUnits()
    for _, it in ipairs(items) do
        local y = it.y + oy
        if y + (it.h or 10) > ArmyUI.TOP - 40 and y < ArmyUI.BOTTOM + 40 then
            if it.kind == "info" then
                local n = ArmyUI.deployedCount(Account)
                love.graphics.setColor(0, 0, 0, 0.45)
                love.graphics.rectangle("fill", it.x, y, it.w, it.h, 16)
                love.graphics.setColor(1.00, 0.84, 0.37, 0.8)
                love.graphics.setLineWidth(2); love.graphics.rectangle("line", it.x, y, it.w, it.h, 16); love.graphics.setLineWidth(1)
                local fh = love.graphics.getFont():getHeight()
                shadowText("출전 칸 " .. n .. " / " .. ArmyUI.MAX_LINES, it.x + 20, y + it.h / 2 - fh * 0.65, 260, "left", 1.3,
                    (n >= ArmyUI.MAX_LINES) and { 1, 0.85, 0.35 } or { 0.45, 1, 0.5 })
                shadowText("전사 · 궁수 + 3칸 선택", it.x + 280, y + it.h / 2 - fh * 0.5, it.w - 300, "right", 1.0, { 0.85, 0.85, 0.95 })
            elseif it.kind == "bld" then drawBuildingPanel(Account, it, oy)
            elseif it.kind == "unit" then drawUnitCard(Account, it.id, it.x, y, it.w, it.h)
            elseif it.kind == "line" then
                love.graphics.setColor(1.00, 0.84, 0.37, 0.35)
                love.graphics.rectangle("fill", 40, y, 640, 4, 2)
            end
        end
    end
    return total
end

-- ───────── 스킬 탭 ─────────
local function skillCard(s, x, y, w, h, state, Account)
    -- state: "deck" | "own" | "lock"
    local ic = ArmyUI.icons[s.id]
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 3, y + 6, w, h, 14)
    love.graphics.setColor(0.12, 0.11, 0.18)
    love.graphics.rectangle("fill", x, y, w, h, 14)
    local bg = (state == "deck") and { 0.28, 0.60, 0.28 } or ((state == "own") and { 0.28, 0.41, 0.74 } or { 0.15, 0.17, 0.34 })
    love.graphics.setColor(bg[1], bg[2], bg[3])
    love.graphics.rectangle("fill", x + 6, y + 6, w - 12, w - 12, 10)
    if ic then
        love.graphics.setColor(1, 1, 1, state == "lock" and 0.4 or 1)
        local k = (w - 40) / ic:getWidth()
        love.graphics.draw(ic, x + 20, y + 20, 0, k, k)
    end
    love.graphics.setColor(1, 1, 1)
    frame(ArmyUI.art and ArmyUI.art.card, x, y, w, w, 0.16, 20)
    shadowText(s.name, x, y + w + 4, w, "center", 1.1, state == "lock" and { 0.7, 0.7, 0.75 } or { 1, 1, 1 })
    love.graphics.setColor(0.81, 0.83, 0.88, state == "lock" and 0.6 or 1)
    love.graphics.printf(s.desc, x + 8, y + w + 34, (w - 16) / 0.85, "center", 0, 0.85, 0.85)
    if state == "lock" then
        LobbyUI.icon("lock", x + w / 2 - 26, y + 40, 52)
        shadowText(s.need .. "승 해금", x, y + 96, w, "center", 1.1, { 1, 0.85, 0.5 })   -- v0.21.5 설명과 겹치지 않게 그림 위로
    elseif state == "deck" then
        love.graphics.setColor(0.56, 0.89, 0.41)
        love.graphics.circle("fill", x + w - 14, y + 8, 17)
        love.graphics.setColor(1, 1, 1)
        love.graphics.setLineWidth(5)
        love.graphics.line(x + w - 23, y + 8, x + w - 16, y + 15, x + w - 5, y + 0)
        love.graphics.setLineWidth(1)
    end
end

local function deckRect(i) return 30 + (i - 1) * 226, 62, 208, 300 end
local function cardRect(i, top)
    local col = (i - 1) % 3
    local row = math.floor((i - 1) / 3)
    return 30 + col * 226, top + row * 316, 208, 300
end

local function skillLists(Account)
    local own, lock = {}, {}
    for _, s in ipairs(ArmyUI.SKILLS) do
        local inDeck = false
        for _, d in ipairs(Account.skillDeck) do if d == s.id then inDeck = true end end
        if not inDeck then
            if wins(Account) >= s.need then table.insert(own, s) else table.insert(lock, s) end
        end
    end
    return own, lock
end

local function sectionTitle(txt, y, sub)
    if UISkin.ready then
        love.graphics.setColor(1, 1, 1)
        UISkin.ribbon(20, y - 8, 240, 54, 3)
    end
    shadowText(txt, 20, y + 4, 240, "center", 1.3)
    if sub then shadowText(sub, 280, y + 10, 420, "left", 0.95, { 0.85, 0.88, 0.95 }) end
end

local function drawSkillsTab(Account, oy)
    sectionTitle("덱 (3칸)", oy + 8, "칸을 고른 뒤 아래 카드를 눌러 바꾸기")
    for i = 1, 3 do
        local x, y, w, h = deckRect(i)
        y = y + oy
        local s = ArmyUI.skillById(Account.skillDeck[i])
        if ArmyUI.selSlot == i then
            love.graphics.setColor(0.61, 0.93, 0.46, 0.5 + 0.3 * math.sin(love.timer.getTime() * 5))
            love.graphics.rectangle("fill", x - 6, y - 6, w + 12, h + 12, 18)
        end
        if s then skillCard(s, x, y, w, h, "deck", Account) end
    end
    local own, lock = skillLists(Account)
    local top = 62 + 300 + 80
    sectionTitle("카드", oy + top - 56)
    for i, s in ipairs(own) do
        local x, y, w, h = cardRect(i, top)
        skillCard(s, x, y + oy, w, h, "own", Account)
    end
    if #own == 0 then
        shadowText("덱에 넣지 않은 스킬이 없습니다", 30, oy + top + 10, 600, "left", 1.0, { 0.75, 0.8, 0.9 })
    end
    local top2 = top + math.max(1, math.ceil(#own / 3)) * 316 + 80
    if #lock > 0 then sectionTitle("미해금", oy + top2 - 56) end
    for i, s in ipairs(lock) do
        local x, y, w, h = cardRect(i, top2)
        skillCard(s, x, y + oy, w, h, "lock", Account)
    end
    return top2 + math.ceil(#lock / 3) * 316 + 20
end

-- ───────── v0.29 덱 탭 (카드 8장 + 캐슬 · 방어 타워) ─────────
local DECK_TOP = 70
local function deckSlotRect(i)
    local c = (i - 1) % 4
    local r = math.floor((i - 1) / 4)
    return 20 + c * 172, DECK_TOP + r * 262, CARD_W, CARD_H
end
local DECK_BLDS = { "castle", "defense_tower" }
local function deckBuildingItems()
    local items, y = {}, DECK_TOP + 2 * 262 + 70
    for _, bid in ipairs(DECK_BLDS) do
        for _, b in ipairs(ArmyUI.BUILDINGS) do
            if b.id == bid then
                table.insert(items, { kind = "bld", b = b, x = 16, y = y, w = 688, h = 168, btn = { x = 476, y = y + 82, w = 208, h = 70 } })
                y = y + 194
            end
        end
    end
    return items, y
end

local function emptySlot(x, y, w, h)
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", x, y, w, h - 40, 14)
    love.graphics.setColor(1, 1, 1, 0.35)
    love.graphics.setLineWidth(3); love.graphics.rectangle("line", x, y, w, h - 40, 14); love.graphics.setLineWidth(1)
    shadowText("+", x, y + (h - 40) / 2 - 30, w, "center", 2.6, { 1, 1, 1 })
end

local function divider(txt, y)
    love.graphics.setColor(1, 1, 1, 0.18)
    love.graphics.rectangle("fill", 30, y + 12, 250, 4, 2)
    love.graphics.rectangle("fill", 440, y + 12, 250, 4, 2)
    shadowText(txt, 0, y, 720, "center", 1.05, { 0.92, 0.94, 1 })
end

-- v0.29.2 덱 탭 아래 "카드 컬렉션": 덱에 없는 보유 카드(발견함) / 못 얻은 카드(미발견)
local function deckCollectionLayout(Account, top)
    local found, missing = {}, {}
    for _, id in ipairs(CardDeck.collectionOrder(ArmyUI.ALL_CARDS)) do
        if ArmyUI.isOwned(Account, id) then
            if not CardDeck.slotOf(Account, id) then table.insert(found, id) end
        else table.insert(missing, id) end
    end
    local items = {}
    local y = top + 70
    local foundY = y
    y = y + 44
    for k, id in ipairs(found) do
        local c = (k - 1) % 4
        local r = math.floor((k - 1) / 4)
        table.insert(items, { kind = "unit", id = id, x = 20 + c * 172, y = y + r * 246, w = CARD_W, h = CARD_H })
    end
    y = y + math.max(1, math.ceil(#found / 4)) * 246 + 10
    local missY = y
    y = y + 44
    for k, id in ipairs(missing) do
        local c = (k - 1) % 4
        local r = math.floor((k - 1) / 4)
        table.insert(items, { kind = "unit", id = id, x = 20 + c * 172, y = y + r * 246, w = CARD_W, h = CARD_H })
    end
    y = y + math.ceil(#missing / 4) * 246
    return items, foundY, missY, #found, y + 20
end

local function drawDeckTab(Account, oy)
    local avg = CardDeck.avgCost(Account, ArmyUI.costOf)
    sectionTitle("전투 덱", oy + 8, string.format("평균 비용 %.1f · 카드를 누르면 [정보][제거]", avg))
    local t = love.timer.getTime()
    for i = 1, CardDeck.SIZE do
        local x, y, w, h = deckSlotRect(i)
        y = y + oy
        local id = Account.cardDeck[i]
        if ArmyUI.useId then
            -- [사용] 중: 덱 카드가 흔들려 바꿀 칸을 알려 줌
            y = y + math.sin(t * 14 + i) * 3
        end
        if id and id ~= "" then drawUnitCard(Account, id, x, y, w, h) else emptySlot(x, y, w, h) end
    end
    local items, btop = deckBuildingItems()
    sectionTitle("건물", oy + items[1].y - 64)
    for _, it in ipairs(items) do drawBuildingPanel(Account, it, oy) end
    -- 카드 컬렉션
    local own, all = 0, #ArmyUI.ALL_CARDS
    for _, u in ipairs(ArmyUI.ALL_CARDS) do if ArmyUI.isOwned(Account, u.id) then own = own + 1 end end
    local citems, foundY, missY, nFound, total = deckCollectionLayout(Account, btop)
    sectionTitle("카드 컬렉션", oy + btop + 8, "찾음: " .. own .. " / " .. all)
    divider("발견함", oy + foundY)
    if nFound == 0 then shadowText("덱에 넣지 않은 카드가 없어요", 0, oy + foundY + 110, 720, "center", 1.0, { 0.75, 0.8, 0.9 }) end
    divider("미발견", oy + missY)
    for _, it in ipairs(citems) do
        local y = it.y + oy
        if y + it.h > ArmyUI.TOP - 40 and y < ArmyUI.BOTTOM + 40 then drawUnitCard(Account, it.id, it.x, y, it.w, it.h) end
    end
    return total
end

-- v0.29.2 카드 작은 메뉴 ([정보] + [제거] 또는 [사용])
local MENU_W, MENU_BH = 176, 66
local function menuRects()
    local m = ArmyUI.menu
    local x = math.max(8, math.min(720 - MENU_W - 8, m.x))
    local y = m.y
    if y + MENU_BH * 2 + 20 > ArmyUI.BOTTOM then y = ArmyUI.BOTTOM - MENU_BH * 2 - 20 end
    return { x = x, y = y, w = MENU_W, h = MENU_BH * 2 + 20 },
           { x = x + 8, y = y + 6, w = MENU_W - 16, h = MENU_BH },
           { x = x + 8, y = y + 14 + MENU_BH, w = MENU_W - 16, h = MENU_BH }
end
local function drawMenu(Account)
    local m = ArmyUI.menu
    if not m then return end
    local box, b1, b2 = menuRects()
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", 0, ArmyUI.TOP, 720, ArmyUI.BOTTOM - ArmyUI.TOP)
    UI.drawPanel(box.x, box.y, box.w, box.h, 16, { 0.16, 0.36, 0.72, 0.98 }, { 0.62, 0.84, 1.0, 1 }, 3)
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
            CardDeck.syncLines(Account, ArmyUI.UNIT_BY_ID)
            LobbyUI.toast(ArmyUI.unitName(m.id) .. " 카드를 덱에서 뺐어요 (빈 칸을 눌러 채우기)")
            SaveSystem.save(Account)
        else
            ArmyUI.useId = m.id
            ArmyUI.scroll = 0
            LobbyUI.toast("바꿀 덱 카드를 누르세요")
        end
        SFX.play("click")
    end
end

-- ───────── v0.29 카드 고르기 창 (덱 칸을 눌렀을 때) ─────────
local PK = { x = 24, y = 150, w = 672, h = 1000 }
local function pickerList(Account)
    local list = {}
    for _, id in ipairs(CardDeck.collectionOrder(ArmyUI.ALL_CARDS)) do
        if ArmyUI.isOwned(Account, id) and not CardDeck.slotOf(Account, id) then table.insert(list, id) end
    end
    return list
end
local function pickerRect(k)
    local c = (k - 1) % 4
    local r = math.floor((k - 1) / 4)
    return PK.x + 22 + c * 160, PK.y + 110 + r * 214, 144, 200
end
local function drawPicker(Account)
    if not ArmyUI.picker then return end
    love.graphics.setColor(0.05, 0.05, 0.12, 0.8)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    love.graphics.setColor(1, 1, 1)
    if not frame(ArmyUI.art and ArmyUI.art.panel, PK.x, PK.y, PK.w, PK.h, 0.22, 56) then
        UI.drawPanel(PK.x, PK.y, PK.w, PK.h, 20, { 0.25, 0.16, 0.08, 0.97 }, { 0.95, 0.78, 0.28, 1 }, 3)
    end
    local cur = Account.cardDeck[ArmyUI.picker]
    local title = ArmyUI.picker .. "번 칸" .. ((cur and cur ~= "") and (" · 지금: " .. ArmyUI.unitName(cur)) or "")
    shadowText(title, PK.x, PK.y + 30, PK.w, "center", 1.3, { 1, 0.95, 0.75 })
    shadowText("넣을 카드를 고르세요", PK.x, PK.y + 70, PK.w, "center", 0.95, { 0.85, 0.88, 0.95 })
    local list = pickerList(Account)
    for k, id in ipairs(list) do
        if k > 16 then break end
        local x, y, w, h = pickerRect(k)
        drawUnitCard(Account, id, x, y, w, h)
    end
    if #list == 0 then shadowText("덱에 넣을 수 있는 다른 카드가 없어요", PK.x, PK.y + 300, PK.w, "center", 1.1, { 1, 0.85, 0.5 }) end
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
            CardDeck.syncLines(Account, ArmyUI.UNIT_BY_ID)
            LobbyUI.toast(ArmyUI.picker .. "번 칸: " .. ArmyUI.unitName(id))
            ArmyUI.picker = false
            SFX.play("click")
            SaveSystem.save(Account)
            return
        end
    end
end

-- ───────── v0.29 컬렉션 탭 (유닛: 근접 · 활 · 마법 섞기 / 영웅: 따로) ─────────
local HERO_W, HERO_H = 208, 290
local function collectionLayout()
    local items = {}
    local order = CardDeck.collectionOrder(ArmyUI.ALL_CARDS)
    local top = 76
    for k, id in ipairs(order) do
        local c = (k - 1) % 4
        local r = math.floor((k - 1) / 4)
        table.insert(items, { kind = "unit", id = id, x = 20 + c * 172, y = top + r * 246, w = CARD_W, h = CARD_H })
    end
    local hy = top + math.ceil(#order / 4) * 246 + 80
    for k, hid in ipairs(HeroRoster.ORDER) do
        local c = (k - 1) % 3
        local r = math.floor((k - 1) / 3)
        table.insert(items, { kind = "hero", hid = hid, x = 24 + c * 226, y = hy + r * (HERO_H + 20), w = HERO_W, h = HERO_H })
    end
    return items, hy, hy + math.ceil(#HeroRoster.ORDER / 3) * (HERO_H + 20) + 20
end

local function drawHeroCard(Account, hid, x, y, w, h)
    local hdef = HeroRoster.HEROES[hid]
    if not hdef then return end
    local owned = Account.ownedHeroes ~= nil and Account.ownedHeroes[hid] == true
    local sel = Account.selectedHeroId == hid
    local col = hdef.color or { 1, 0.84, 0.37 }
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 3, y + 6, w, h, 16)
    love.graphics.setColor(0.12, 0.11, 0.18)
    love.graphics.rectangle("fill", x, y, w, h, 16)
    love.graphics.setColor(col[1] * 0.55, col[2] * 0.55, col[3] * 0.55)
    love.graphics.rectangle("fill", x + 6, y + 6, w - 12, h - 70, 12)
    local im = ArmyUI.art and ArmyUI.art.heroPort and ArmyUI.art.heroPort[hid]
    if im then
        local k = math.min((w - 20) / im:getWidth(), (h - 82) / im:getHeight())
        if owned then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.32, 0.32, 0.4) end
        love.graphics.draw(im, x + w / 2, y + 12 + (h - 82) / 2, 0, k, k, im:getWidth() / 2, im:getHeight() / 2)
    end
    love.graphics.setColor(1, 1, 1)
    if not frame(ArmyUI.art and ArmyUI.art.card, x, y, w, h - 58, 0.16, 20) then
        love.graphics.setColor(col[1], col[2], col[3]); love.graphics.setLineWidth(3); love.graphics.rectangle("line", x, y, w, h - 58, 14); love.graphics.setLineWidth(1)
    end
    shadowText(hdef.name or hid, x, y + h - 52, w, "center", 1.1, owned and { 1, 1, 1 } or { 0.7, 0.7, 0.75 })
    shadowText(hdef.title or "", x, y + h - 24, w, "center", 0.8, { 0.85, 0.85, 0.95 })
    if not owned then
        LobbyUI.icon("lock", x + w / 2 - 26, y + 70, 52)
        local txt = hdef.unlockWins and (hdef.unlockWins .. "승 해금") or "미획득"
        shadowText(txt, x, y + 128, w, "center", 1.0, { 1, 0.88, 0.5 })
    elseif sel then
        love.graphics.setColor(0.98, 0.81, 0.32)
        love.graphics.rectangle("fill", x + w / 2 - 44, y - 12, 88, 28, 14)
        local fh = love.graphics.getFont():getHeight()
        love.graphics.setColor(0.26, 0.13, 0.10)
        love.graphics.printf("출전 중", x + w / 2 - 44, y + 2 - fh / 2, 88, "center")
    end
end

local function drawCollectionTab(Account, oy)
    local items, hy, total = collectionLayout()
    local own, all = 0, 0
    for _, u in ipairs(ArmyUI.ALL_CARDS) do all = all + 1; if ArmyUI.isOwned(Account, u.id) then own = own + 1 end end
    sectionTitle("유닛", oy + 8, "보유 " .. own .. " / " .. all .. " · 근접 · 활 · 마법")
    local hown = 0
    for _, hid in ipairs(HeroRoster.ORDER) do if Account.ownedHeroes and Account.ownedHeroes[hid] then hown = hown + 1 end end
    sectionTitle("영웅", oy + hy - 64, "보유 " .. hown .. " / " .. #HeroRoster.ORDER .. " · 누르면 출전 영웅으로")
    for _, it in ipairs(items) do
        local y = it.y + oy
        if y + it.h > ArmyUI.TOP - 40 and y < ArmyUI.BOTTOM + 40 then
            if it.kind == "unit" then drawUnitCard(Account, it.id, it.x, y, it.w, it.h)
            else drawHeroCard(Account, it.hid, it.x, y, it.w, it.h) end
        end
    end
    return total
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

local function tapDeck(Account, x, y)
    -- 화면 좌표 (메뉴 위치용)
    local sy = y - ArmyUI.scroll + ArmyUI.TOP
    for i = 1, CardDeck.SIZE do
        local dx, dy, dw, dh = deckSlotRect(i)
        if inside(x, y, dx, dy, dw, dh) then
            local id = Account.cardDeck[i]
            if ArmyUI.useId then
                local nid = ArmyUI.useId
                ArmyUI.useId = nil
                CardDeck.put(Account, i, nid)
                CardDeck.syncLines(Account, ArmyUI.UNIT_BY_ID)
                LobbyUI.toast(i .. "번 칸: " .. ArmyUI.unitName(nid) .. ((id and id ~= "") and (" (" .. ArmyUI.unitName(id) .. " 대신)") or ""))
                SaveSystem.save(Account)
            elseif id and id ~= "" then
                ArmyUI.selSlot = i
                ArmyUI.menu = { id = id, slot = i, x = dx - 9, y = dy + dh - ArmyUI.scroll + ArmyUI.TOP - 60 }
            else
                ArmyUI.selSlot = i
                ArmyUI.picker = i
            end
            SFX.play("click")
            return
        end
    end
    if ArmyUI.useId then ArmyUI.useId = nil; LobbyUI.toast("교체를 취소했어요"); return end
    local items, btop = deckBuildingItems()
    for _, it in ipairs(items) do
        if inside(x, y, it.btn.x, it.btn.y, it.btn.w, it.btn.h) then tapBuilding(Account, it); return end
    end
    local citems = deckCollectionLayout(Account, btop)
    for _, it in ipairs(citems) do
        if inside(x, y, it.x, it.y, it.w, it.h) then
            if ArmyUI.isOwned(Account, it.id) then
                ArmyUI.menu = { id = it.id, slot = nil, x = it.x - 9, y = it.y + it.h - ArmyUI.scroll + ArmyUI.TOP - 60 }
                SFX.play("click")
            else
                ArmyUI.openDetail(it.id)
            end
            return
        end
    end
end

local function tapCollection(Account, x, y)
    local items = collectionLayout()
    for _, it in ipairs(items) do
        if inside(x, y, it.x, it.y, it.w, it.h) then
            if it.kind == "unit" then ArmyUI.openDetail(it.id); return end
            local hdef = HeroRoster.HEROES[it.hid]
            if Account.ownedHeroes and Account.ownedHeroes[it.hid] then
                HeroRoster.selectHero(Account, it.hid)
                LobbyUI.toast("출전 영웅: " .. (hdef and hdef.name or it.hid))
                SFX.play("click")
                SaveSystem.save(Account)
            else
                LobbyUI.toast((hdef and hdef.name or it.hid) .. ": " .. ((hdef and hdef.unlockWins) and (hdef.unlockWins .. "승을 달성하면 해금") or "아직 얻지 못한 영웅"))
            end
            return
        end
    end
end

-- ───────── 위쪽 바 (인트로와 같은 나무 바 + 자원 캡슐) ─────────
local function drawTopBar(Account)
    local U = LobbyUI.ui or {}
    love.graphics.setColor(1, 1, 1)
    if U.barTop then
        love.graphics.draw(U.barTop, 0, -4, 0, 720 / U.barTop:getWidth(), 104 / U.barTop:getHeight())
    elseif UISkin.ready then
        UISkin.nine(UISkin.sheets.wood, 0, 0, 720, 100, 0.5)
    end
    local fh = love.graphics.getFont():getHeight()
    -- 레벨 배지
    if U.level then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(U.level, 12, 14, 0, 66 / U.level:getWidth(), 66 / U.level:getHeight())
    end
    shadowText(tostring(Account.level or 1), 12, 14 + 33 - fh * 1.2 / 2, 66, "center", 1.2)
    local function pill(px, icon, txt, col)
        local w, h = 228, 62
        love.graphics.setColor(1, 1, 1)
        if U.pill then love.graphics.draw(U.pill, px, 16, 0, w / U.pill:getWidth(), h / U.pill:getHeight())
        else UI.drawPanel(px, 16, w, h, 20, { 0.12, 0.09, 0.08, 0.95 }, { 0.95, 0.78, 0.3, 1 }, 2) end
        if icon then love.graphics.draw(icon, px - 2, 12, 0, 70 / icon:getWidth(), 70 / icon:getHeight()) end
        shadowText(txt, px + w * 0.22, 16 + h / 2 - fh * 1.15 / 2, w * 0.58, "center", 1.15, col)
    end
    pill(150, U.gold, shortNum(Account.gold or 0), { 1.00, 0.88, 0.39 })
    pill(440, U.gem, tostring(Account.gems or 0), { 0.92, 0.78, 1.0 })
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

local function drawDetail(Account)
    local id = ArmyUI.detail
    if not id then return end
    local r, u = detailRects(Account, id)
    local owned, deployed, p, needC, needG, ready = cardState(Account, id)
    local appear = math.min(1, ArmyUI.detailT / 0.18)
    love.graphics.setColor(0.07, 0.07, 0.14, 0.78 * appear)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    -- 큰 일러스트 (창 위로 튀어나옴)
    local il = ArmyUI.art and ArmyUI.art.illus[id]
    local glow = 0.5 + 0.5 * math.sin(love.timer.getTime() * 2)
    love.graphics.setColor(1.00, 0.84, 0.37, 0.18 + 0.08 * glow)
    love.graphics.circle("fill", 360, 300, 230)
    if il then
        local s = 470 / math.max(il:getWidth(), il:getHeight())
        local bob = math.sin(love.timer.getTime() * 2) * 4
        if owned then love.graphics.setColor(1, 1, 1, appear) else love.graphics.setColor(0.34, 0.34, 0.42, appear) end
        love.graphics.draw(il, 360, DP.y + 40 + bob, 0, s * (0.9 + 0.1 * appear), s * (0.9 + 0.1 * appear), il:getWidth() / 2, il:getHeight())
    end
    -- 창
    love.graphics.setColor(1, 1, 1)
    if not frame(ArmyUI.art and ArmyUI.art.panel, DP.x, DP.y, DP.w, DP.h, 0.22, 56) then
        UI.drawPanel(DP.x, DP.y, DP.w, DP.h, 20, { 0.25, 0.16, 0.08, 0.97 }, { 0.95, 0.78, 0.28, 1 }, 3)
    end
    -- 왼쪽: 카드
    drawUnitCard(Account, id, DP.x + 34, DP.y + 40, 176, 246, true)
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
        if #r.promos > 0 then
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
    love.graphics.clear(0.14, 0.11, 0.20)
    -- 바탕: 어두운 보랏빛 + 비스듬한 무늬
    for i = 0, 15 do
        love.graphics.setColor(0.16 + i * 0.003, 0.13 + i * 0.003, 0.24 + i * 0.002, 1)
        love.graphics.rectangle("fill", 0, i * 80, 720, 81)
    end
    love.graphics.setColor(1, 1, 1, 0.035)
    for i = -6, 18 do
        love.graphics.polygon("fill", i * 90, 0, i * 90 + 40, 0, i * 90 - 600, 1280, i * 90 - 640, 1280)
    end
    -- 스크롤 내용
    love.graphics.setScissor(0, ArmyUI.TOP * sy, love.graphics.getWidth(), (ArmyUI.BOTTOM - ArmyUI.TOP) * sy)
    local oy = ArmyUI.TOP - ArmyUI.scroll
    local contentH
    if ArmyUI.tab == "collection" then contentH = drawCollectionTab(Account, oy) else contentH = drawDeckTab(Account, oy) end
    love.graphics.setScissor()
    ArmyUI.maxScroll = math.max(0, contentH - (ArmyUI.BOTTOM - ArmyUI.TOP))
    -- 위: 자원 바 + 탭
    love.graphics.setColor(0.11, 0.11, 0.19, 0.96)
    love.graphics.rectangle("fill", 0, 96, 720, ArmyUI.TOP - 96)
    love.graphics.setColor(0.99, 0.81, 0.34, 0.5)
    love.graphics.rectangle("fill", 0, ArmyUI.TOP - 4, 720, 4)
    drawTopBar(Account)
    local tabs = { { id = "deck", label = "덱" }, { id = "collection", label = "컬렉션" } }
    for i, tb in ipairs(tabs) do
        local tx = 80 + (i - 1) * 290
        local on = ArmyUI.tab == tb.id
        goldButton(tx, 104, 270, 62, tb.label, on and "gold" or "blue", true, 1.4)
        if not on then
            love.graphics.setColor(0, 0, 0, 0.25)
            love.graphics.rectangle("fill", tx, 104, 270, 62, 14)
        end
    end
    -- 스크롤 표시
    if ArmyUI.maxScroll > 0 then
        local trackH = ArmyUI.BOTTOM - ArmyUI.TOP - 20
        local thumb = math.max(60, trackH * (ArmyUI.BOTTOM - ArmyUI.TOP) / (ArmyUI.BOTTOM - ArmyUI.TOP + ArmyUI.maxScroll))
        local ty = ArmyUI.TOP + 10 + (trackH - thumb) * ArmyUI.scroll / ArmyUI.maxScroll
        love.graphics.setColor(1, 1, 1, 0.25)
        love.graphics.rectangle("fill", 710, ty, 6, thumb, 3)
    end
    -- 하단 내비게이션
    LobbyUI.drawNav("army", { army = ArmyUI.countUpgradable(Account) })
    drawPicker(Account)
    drawMenu(Account)
    if ArmyUI.detail then drawDetail(Account) end
    LobbyUI.drawToast(720, 1280)
    love.graphics.pop()
end

function ArmyUI.update(dt)
    if ArmyUI.detail then ArmyUI.detailT = ArmyUI.detailT + dt end
    if ArmyUI.pressY >= 0 and love.mouse.isDown(1) then
        local my = love.mouse.getY() * (1280 / math.max(1, love.graphics.getHeight()))
        local d = ArmyUI.pressY - my
        if math.abs(d) > 12 then ArmyUI.dragged = true end
        if ArmyUI.dragged then ArmyUI.scroll = math.max(0, math.min(ArmyUI.maxScroll, ArmyUI.pressScroll + d)) end
    end
end

function ArmyUI.wheel(dy)
    if ArmyUI.detail or ArmyUI.picker then return end
    ArmyUI.scroll = math.max(0, math.min(ArmyUI.maxScroll, ArmyUI.scroll - dy * 80))
end

-- 반환: nil | 내비게이션 id ("shop" | "battle" | "quest" | "ranking")
function ArmyUI.mousepressed(x, y, Account)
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
    if y >= LobbyUI.NAV_HIT then
        local nav = LobbyUI.navClick(x, y)
        if nav and nav ~= "army" then ArmyUI.open = false; return nav end
        if nav == "army" then ArmyUI.open = false end   -- v0.14: 같은 탭을 다시 누르면 로비로
        return nil
    end
    for i, id in ipairs({ "deck", "collection" }) do
        if inside(x, y, 80 + (i - 1) * 290, 104, 270, 62) then
            ArmyUI.useId = nil
            ArmyUI.tab = id; ArmyUI.scroll = 0; SFX.play("click"); return nil
        end
    end
    if y >= ArmyUI.TOP and y <= ArmyUI.BOTTOM then
        ArmyUI.pressX, ArmyUI.pressY, ArmyUI.pressScroll, ArmyUI.dragged = x, y, ArmyUI.scroll, false
    end
    return nil
end

local function tapUnits(Account, x, y)
    local items = layoutUnits()
    for _, it in ipairs(items) do
        if it.kind == "bld" and inside(x, y, it.btn.x, it.btn.y, it.btn.w, it.btn.h) then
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
            return
        elseif it.kind == "unit" and inside(x, y, it.x, it.y, it.w, it.h) then
            ArmyUI.openDetail(it.id)
            return
        end
    end
end

local function tapSkills(Account, x, y)
    for i = 1, 3 do
        local dx, dy, dw, dh = deckRect(i)
        if inside(x, y, dx, dy, dw, dh) then ArmyUI.selSlot = i; SFX.play("click"); return end
    end
    local own, lock = skillLists(Account)
    local top = 62 + 300 + 80
    for i, s in ipairs(own) do
        local cx, cy, cw, ch = cardRect(i, top)
        if inside(x, y, cx, cy, cw, ch) then
            Account.skillDeck[ArmyUI.selSlot] = s.id
            LobbyUI.toast(ArmyUI.selSlot .. "번 칸: " .. s.name)
            SFX.play("click")
            SaveSystem.save(Account)
            return
        end
    end
    local top2 = top + math.max(1, math.ceil(#own / 3)) * 316 + 80
    for i, s in ipairs(lock) do
        local cx, cy, cw, ch = cardRect(i, top2)
        if inside(x, y, cx, cy, cw, ch) then LobbyUI.toast(s.name .. ": " .. s.need .. "승을 달성하면 해금"); return end
    end
end

function ArmyUI.mousereleased(x, y, Account)
    if ArmyUI.pressY < 0 then return end
    local wasDrag = ArmyUI.dragged
    ArmyUI.pressY = -1
    ArmyUI.dragged = false
    if wasDrag or ArmyUI.detail or ArmyUI.picker or ArmyUI.menu then return end
    local cy = y - ArmyUI.TOP + ArmyUI.scroll
    if ArmyUI.tab == "collection" then tapCollection(Account, x, cy) else tapDeck(Account, x, cy) end
end

return ArmyUI
