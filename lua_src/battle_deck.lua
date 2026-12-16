-- 전투 덱 12장 (battle_deck.lua) · v0.40.0
-- 하는 일은 하나: "전투에 들고 가는 카드 12장"의 규칙을 정함.
--   유닛 8장(Account.cardDeck, CardDeck 담당) + 스킬 2장(Account.skillCards) + 건물 2장(Account.bldCards)
--   · 스킬 · 건물 카드 정보(이름 · 마나 · 설명 · 재사용 대기 · 수명)
--   · 덱이 다 찼는지(모자라면 전투를 시작할 수 없음)
--   · 전투 손패 만들기 (유닛 8 + 스킬 2 + 건물 2)
-- 카드를 실제로 전장에 놓는 일(소환 · 마법 · 건물 짓기)은 main.lua가 맡는다.

local BattleDeck = {}

BattleDeck.UNIT_SLOTS = 8
BattleDeck.SKILL_SLOTS = 2
BattleDeck.BLD_SLOTS = 2

-- 스킬 카드 (key = 예전 스킬 id · castDeckSkill이 그대로 씀)
BattleDeck.SKILLS = {
    meteor    = { name = "메테오",     cost = 5, cd = 12, aim = true,  desc = "운석을 떨어뜨려 넓은 범위에 큰 피해." },
    freeze    = { name = "빙결",       cost = 4, cd = 12, aim = true,  desc = "범위 안의 적을 2초 동안 얼립니다." },
    lightning = { name = "번개",       cost = 4, cd = 10, aim = true,  desc = "적 5명에게 이어지는 연쇄 번개." },
    trap      = { name = "덫",         cost = 3, cd = 10, aim = true,  desc = "가시 덫을 깔아 피해를 주고 느리게 합니다." },
    heal      = { name = "치유의 빛",  cost = 4, cd = 14, aim = false, desc = "아군 전체 체력을 22% 회복합니다." },
    warcry    = { name = "함성",       cost = 3, cd = 14, aim = false, desc = "6초 동안 아군 전체 공격력이 크게 오릅니다." },
}
BattleDeck.SKILL_ORDER = { "meteor", "freeze", "lightning", "trap", "heal", "warcry" }

-- 건물 카드 (life = 서 있는 시간(초), cd = 다시 낼 수 있을 때까지)
BattleDeck.BUILDINGS = {
    barracks = { name = "병영",   cost = 4, cd = 12, life = 10, hp = 700, spawnEvery = 2.4,
                 desc = "10초 동안 병사를 내보내는 병영. 적이 부술 수 있습니다." },
    tower    = { name = "방어탑", cost = 4, cd = 30, life = 0, hp = 1000,
                 desc = "부서질 때까지 다가오는 적에게 화살을 쏩니다. 한 번에 1개만 지을 수 있습니다." },
}
BattleDeck.BLD_ORDER = { "barracks", "tower" }

-- 기본 스킬 2장 (예전 스킬 덱에서 쓰던 것이 있으면 그걸 먼저)
BattleDeck.DEFAULT_SKILLS = { "meteor", "freeze" }

-- ───────── 카드 id ("sk_meteor" · "bd_tower") ─────────
function BattleDeck.skillId(key) return "sk_" .. key end
function BattleDeck.bldId(key) return "bd_" .. key end
function BattleDeck.isSkill(id) return type(id) == "string" and string.sub(id, 1, 3) == "sk_" end
function BattleDeck.isBuilding(id) return type(id) == "string" and string.sub(id, 1, 3) == "bd_" end
function BattleDeck.isSpecial(id) return BattleDeck.isSkill(id) or BattleDeck.isBuilding(id) end
function BattleDeck.keyOf(id) return string.sub(id, 4) end

local function infoOf(id)
    if BattleDeck.isSkill(id) then return BattleDeck.SKILLS[BattleDeck.keyOf(id)] end
    if BattleDeck.isBuilding(id) then return BattleDeck.BUILDINGS[BattleDeck.keyOf(id)] end
    return nil
end
BattleDeck.infoOf = infoOf

function BattleDeck.costOf(id)
    local d = infoOf(id)
    if d then return d.cost end
    return nil
end
function BattleDeck.cdOf(id)
    local d = infoOf(id)
    if d then return d.cd end
    return nil
end
function BattleDeck.nameOf(id)
    local d = infoOf(id)
    if d then return d.name end
    return nil
end
function BattleDeck.descOf(id)
    local d = infoOf(id)
    if d then return d.desc end
    return ""
end
function BattleDeck.typeLine(id)
    if BattleDeck.isSkill(id) then return "스킬 · 마법" end
    if BattleDeck.isBuilding(id) then return "건물" end
    return nil
end

-- ───────── 계정 덱 ─────────
local function has(list, v)
    for _, x in ipairs(list) do if x == v then return true end end
    return false
end
-- 처음 한 번: 예전 스킬 덱(Account.skillDeck)에서 쓰던 스킬로 2칸 채움 · 건물은 병영 + 방어탑
function BattleDeck.ensure(Account)
    if type(Account.skillCards) ~= "table" then
        local s = {}
        for _, k in ipairs(Account.skillDeck or {}) do
            if BattleDeck.SKILLS[k] and #s < BattleDeck.SKILL_SLOTS and not has(s, k) then table.insert(s, k) end
        end
        for _, k in ipairs(BattleDeck.DEFAULT_SKILLS) do
            if #s < BattleDeck.SKILL_SLOTS and not has(s, k) then table.insert(s, k) end
        end
        Account.skillCards = s
    end
    -- 없어진 스킬 정리 (빈칸 "" 은 그대로 = 미완성 덱)
    for i = 1, BattleDeck.SKILL_SLOTS do
        local k = Account.skillCards[i]
        if k == nil or (k ~= "" and not BattleDeck.SKILLS[k]) then Account.skillCards[i] = "" end
    end
    Account.bldCards = { "barracks", "tower" }   -- 건물 카드는 두 종류뿐이라 늘 둘 다
end

-- 스킬 칸 i에 key를 넣음 (이미 다른 칸에 있으면 자리 바꿈)
function BattleDeck.putSkill(Account, i, key)
    BattleDeck.ensure(Account)
    local cur = Account.skillCards
    for j = 1, BattleDeck.SKILL_SLOTS do
        if cur[j] == key and j ~= i then cur[j] = cur[i] or "" end
    end
    cur[i] = key
end
function BattleDeck.removeSkill(Account, i)
    BattleDeck.ensure(Account)
    Account.skillCards[i] = ""
end
function BattleDeck.skillSlotOf(Account, key)
    for i = 1, BattleDeck.SKILL_SLOTS do
        if Account.skillCards and Account.skillCards[i] == key then return i end
    end
    return nil
end

-- 모자란 장수: units · skills · blds (유닛 수는 CardDeck 쪽에서 세어 넘겨 줌)
function BattleDeck.missing(Account, unitCount)
    BattleDeck.ensure(Account)
    local s = 0
    for i = 1, BattleDeck.SKILL_SLOTS do
        if Account.skillCards[i] and Account.skillCards[i] ~= "" then s = s + 1 end
    end
    local b = #Account.bldCards
    return { units = math.max(0, BattleDeck.UNIT_SLOTS - unitCount), skills = BattleDeck.SKILL_SLOTS - s,
             blds = math.max(0, BattleDeck.BLD_SLOTS - b) }
end
function BattleDeck.isComplete(Account, unitCount)
    local m = BattleDeck.missing(Account, unitCount)
    return m.units == 0 and m.skills == 0 and m.blds == 0
end
-- 모자란 것을 한 줄 글로: "유닛 7/8 · 스킬 1/2"
function BattleDeck.missingText(Account, unitCount)
    local m = BattleDeck.missing(Account, unitCount)
    local parts = {}
    if m.units > 0 then table.insert(parts, "유닛 " .. (BattleDeck.UNIT_SLOTS - m.units) .. "/" .. BattleDeck.UNIT_SLOTS) end
    if m.skills > 0 then table.insert(parts, "스킬 " .. (BattleDeck.SKILL_SLOTS - m.skills) .. "/" .. BattleDeck.SKILL_SLOTS) end
    if m.blds > 0 then table.insert(parts, "건물 " .. (BattleDeck.BLD_SLOTS - m.blds) .. "/" .. BattleDeck.BLD_SLOTS) end
    return table.concat(parts, " · ")
end

-- 전투 손패에 덧붙일 스킬 · 건물 카드 id (유닛 8장 뒤에)
function BattleDeck.extraCards(Account)
    BattleDeck.ensure(Account)
    local out = {}
    for i = 1, BattleDeck.SKILL_SLOTS do
        local k = Account.skillCards[i]
        if k and k ~= "" then table.insert(out, BattleDeck.skillId(k)) end
    end
    for _, k in ipairs(Account.bldCards) do table.insert(out, BattleDeck.bldId(k)) end
    return out
end
-- 상대 AI의 스킬 · 건물 카드
function BattleDeck.enemyExtras()
    return { BattleDeck.skillId("meteor"), BattleDeck.skillId("lightning"), BattleDeck.bldId("barracks"), BattleDeck.bldId("tower") }
end

return BattleDeck
