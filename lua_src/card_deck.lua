-- Realm Blitz 카드 덱 (card_deck.lua) — v0.29.0
-- 전투에 데려갈 유닛 카드 8장 (Account.cardDeck) + 컬렉션 순서(근접 · 활 · 마법 섞기).
-- 이 모듈은 "덱 데이터"만 책임진다 (화면 그리기는 army_ui.lua). 전투는 아직 예전 칸(라인) 방식이라
-- syncLines()로 덱 → Account.armyDeck(라인별 유닛)를 만들어 기존 전투 코드가 그대로 쓰게 한다.

local CardDeck = {}

CardDeck.SIZE = 8
-- v0.29.2 카드 비용 (가안 — 새 전투 방식의 충전 자원에 씀, 지금은 덱 평균 비용 표시만)
CardDeck.COST = { Knight = 3, Swordsman = 4, Berserker = 4, Lancer = 3, Horseman = 4, Special2 = 5,
                  Archer = 3, Mage = 4, Special1 = 4, Griffin = 4, SkyKnight = 6,
                  -- v0.30 건물 카드 (5초 동안 유닛 3마리)
                  BarracksCard = 4, ArcheryCard = 4, MageCard = 5, GriffinCard = 5 }
-- u = 유닛 정의 (영웅 전용 유닛은 따르는 기본 유닛 비용 + 1)
local UnitCatalog = require("unit_catalog")
local BattleDeck = require("battle_deck")
function CardDeck.costOf(id, u, baseOf)
    local bc = BattleDeck.costOf(id)   -- v0.40.0 스킬 · 건물 카드
    if bc then return bc end
    local c = UnitCatalog.get(id)
    if c and c.cost then return c.cost end
    if CardDeck.COST[id] then return CardDeck.COST[id] end
    local b = baseOf and baseOf(id)
    if b and CardDeck.COST[b] then return CardDeck.COST[b] + 1 end
    return 4
end
function CardDeck.avgCost(Account, costFn)
    local sum, n = 0, 0
    for _, id in ipairs(Account.cardDeck or {}) do
        if id ~= "" then sum = sum + costFn(id); n = n + 1 end
    end
    if n == 0 then return 0 end
    return sum / n
end
function CardDeck.removeAt(Account, i)
    if Account.cardDeck and Account.cardDeck[i] then Account.cardDeck[i] = "" end
    CardDeck.storeSlot(Account)
end
-- 새 계정 기본 덱 (보유한 것만 들어감, 모자라면 보유 유닛으로 채움)
CardDeck.DEFAULT = { "Knight", "Archer", "Horseman", "Mage", "Lancer", "Swordsman", "Assassin", "Skirmisher" }   -- v0.31 카드 목록 유닛만

-- 유닛 역할: 근접 · 활(원거리 물리) · 마법
function CardDeck.roleOf(u)
    if not u then return "melee" end
    if u.kind == "building" then return "building" end
    if u.line == "mage" or u.line == "special1" then return "magic" end
    if u.line == "archer" or u.line == "special2" then return "ranged" end
    return "melee"
end
CardDeck.ROLE_NAME = { melee = "근접", ranged = "활", magic = "마법", building = "건물" }

-- 컬렉션 순서: 근접 · 활 · 마법을 번갈아 섞음 (같은 역할끼리 몰리지 않게)
function CardDeck.collectionOrder(units)
    local by = { melee = {}, ranged = {}, magic = {}, building = {} }
    for _, u in ipairs(units) do table.insert(by[CardDeck.roleOf(u)], u.id) end
    local out, i = {}, 1
    local n = #units - #by.building
    while #out < n do
        for _, r in ipairs({ "melee", "ranged", "magic" }) do
            if by[r][i] then table.insert(out, by[r][i]) end
        end
        i = i + 1
    end
    for _, id in ipairs(by.building) do table.insert(out, id) end   -- 건물 카드는 맨 뒤
    return out
end

-- isOwned(id) -> bool, allIds = 보유 판정에 쓸 전체 유닛 id 목록
function CardDeck.ensure(Account, isOwned, allIds)
    local deck = Account.cardDeck
    local fresh = type(deck) ~= "table"   -- v0.29.2 처음 한 번만 기본 덱으로 채움 (그 뒤 [제거]한 빈칸은 그대로)
    if fresh then deck = {} end
    local clean, seen = {}, {}
    for i = 1, CardDeck.SIZE do
        local id = deck[i]
        if type(id) == "string" and id ~= "" and not seen[id] and isOwned(id) then
            clean[i] = id; seen[id] = true
        else
            clean[i] = ""
        end
    end
    -- 빈 칸 채우기: 기본 덱 → 나머지 보유 유닛
    local function fill(id)
        if seen[id] or not isOwned(id) then return end
        for i = 1, CardDeck.SIZE do
            if clean[i] == "" then clean[i] = id; seen[id] = true; return end
        end
    end
    if fresh then
        for _, id in ipairs(CardDeck.DEFAULT) do fill(id) end
        for _, id in ipairs(allIds) do fill(id) end
    end
    Account.cardDeck = clean
    CardDeck.initSlots(Account)   -- v0.37.0 덱 칸
    CardDeck.storeSlot(Account)
    return clean
end

function CardDeck.slotOf(Account, id)
    for i, d in ipairs(Account.cardDeck or {}) do if d == id then return i end end
    return nil
end

function CardDeck.count(Account)
    local n = 0
    for _, d in ipairs(Account.cardDeck or {}) do if d ~= "" then n = n + 1 end end
    return n
end

-- 칸 i에 카드 넣기. 이미 덱에 있던 카드면 두 칸을 맞바꿈
function CardDeck.put(Account, i, id)
    local deck = Account.cardDeck
    if not deck or i < 1 or i > CardDeck.SIZE then return false end
    local j = CardDeck.slotOf(Account, id)
    if j then deck[i], deck[j] = deck[j], deck[i]
    else deck[i] = id end
    CardDeck.storeSlot(Account)
    return true
end

-- 덱 → 라인별 출전 유닛 (전투 호환). 같은 라인 카드가 여러 장이면 덱 앞쪽 카드
function CardDeck.syncLines(Account, unitById)
    local lines = {}
    for _, id in ipairs(Account.cardDeck or {}) do
        local u = unitById[id]
        if u and u.line and lines[u.line] == nil then lines[u.line] = id end
    end
    local ad = Account.armyDeck or {}
    for line, _ in pairs(ad) do ad[line] = lines[line] or "" end
    for line, id in pairs(lines) do ad[line] = id end
    Account.armyDeck = ad
end

-- ───────── v0.37.0 덱 칸 1~4 (Account.decks · Account.deckIndex) ─────────
-- 전투는 언제나 Account.cardDeck(지금 고른 덱)을 쓴다. 덱 칸은 cardDeck 사본을 보관하고,
-- 칸을 바꾸면 그 칸의 덱을 cardDeck으로 옮겨 온다. 덱을 고칠 때마다 storeSlot으로 지금 칸에 저장.
CardDeck.MAX_DECKS = 4
CardDeck.clip = nil   -- 복사한 덱 (붙여넣기용, 저장 안 함)

local function copy8(src)
    local t = {}
    for i = 1, CardDeck.SIZE do
        local v = src and src[i]
        if type(v) ~= "string" then v = "" end
        t[i] = v
    end
    return t
end

function CardDeck.initSlots(Account)
    if type(Account.decks) ~= "table" or #Account.decks == 0 then
        Account.decks = { copy8(Account.cardDeck) }
        Account.deckIndex = 1
    end
    if type(Account.deckIndex) ~= "number" or Account.deckIndex < 1 or Account.deckIndex > #Account.decks then
        Account.deckIndex = 1
    end
end

function CardDeck.storeSlot(Account)
    if type(Account.decks) ~= "table" then return end
    local i = Account.deckIndex or 1
    if Account.decks[i] then Account.decks[i] = copy8(Account.cardDeck) end
end

function CardDeck.slotCount(Account)
    CardDeck.initSlots(Account)
    return #Account.decks
end

-- 덱 칸 i로 바꾸기 (지금 덱은 먼저 저장)
function CardDeck.selectSlot(Account, i)
    CardDeck.initSlots(Account)
    if i < 1 or i > #Account.decks then return false end
    CardDeck.storeSlot(Account)
    Account.deckIndex = i
    Account.cardDeck = copy8(Account.decks[i])
    return true
end

-- 덱 추가: 지금 덱을 본뜬 새 칸을 만들고 그 칸으로 (최대 4칸). 새 칸 번호 또는 nil
function CardDeck.addSlot(Account)
    CardDeck.initSlots(Account)
    if #Account.decks >= CardDeck.MAX_DECKS then return nil end
    CardDeck.storeSlot(Account)
    table.insert(Account.decks, copy8(Account.cardDeck))
    Account.deckIndex = #Account.decks
    return Account.deckIndex
end

-- 지금 덱 칸 삭제 (마지막 한 칸은 못 지움)
function CardDeck.deleteSlot(Account)
    CardDeck.initSlots(Account)
    if #Account.decks <= 1 then return false end
    table.remove(Account.decks, Account.deckIndex)
    if Account.deckIndex > #Account.decks then Account.deckIndex = #Account.decks end
    Account.cardDeck = copy8(Account.decks[Account.deckIndex])
    return true
end

-- 자동 채우기: 빈 칸을 덱에 없는 보유 카드로 (orderIds 순서). 채운 장 수
function CardDeck.autoFill(Account, isOwned, orderIds)
    local n = 0
    for i = 1, CardDeck.SIZE do
        if Account.cardDeck[i] == "" then
            for _, id in ipairs(orderIds) do
                if isOwned(id) and not CardDeck.slotOf(Account, id) then
                    Account.cardDeck[i] = id
                    n = n + 1
                    break
                end
            end
        end
    end
    CardDeck.storeSlot(Account)
    return n
end

function CardDeck.copyDeck(Account)
    CardDeck.clip = copy8(Account.cardDeck)
end

-- 붙여넣기: 복사한 덱 중 보유한 카드만. 성공 여부
function CardDeck.pasteDeck(Account, isOwned)
    if not CardDeck.clip then return false end
    local t = {}
    for i = 1, CardDeck.SIZE do
        local id = CardDeck.clip[i]
        if id ~= "" and isOwned(id) then t[i] = id else t[i] = "" end
    end
    Account.cardDeck = t
    CardDeck.storeSlot(Account)
    return true
end

-- 덱 공유 코드 ("DH1:" + 카드 id 8개)
function CardDeck.linkCode(Account)
    local parts = {}
    for i = 1, CardDeck.SIZE do parts[i] = Account.cardDeck[i] or "" end
    return "DH1:" .. table.concat(parts, ",")
end

return CardDeck
