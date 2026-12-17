-- 전투 덱 12장 (battle_deck.lua) · v0.40.0
-- 하는 일은 하나: "전투에 들고 가는 카드 12장"의 규칙을 정함.
--   유닛 8장(Account.cardDeck, CardDeck 담당) + 마법 3장(Account.skillCards · 1회용) + 건물 1장(Account.bldCards · 방어탑, v0.43.0 병영 뺌)
--   · 스킬 · 건물 카드 정보(이름 · 마나 · 설명 · 재사용 대기 · 수명)
--   · 덱이 다 찼는지(모자라면 전투를 시작할 수 없음)
--   · 전투 손패 만들기 (유닛 8 + 스킬 2 + 건물 2)
-- 카드를 실제로 전장에 놓는 일(소환 · 마법 · 건물 짓기)은 main.lua가 맡는다.

local BattleDeck = {}

BattleDeck.UNIT_SLOTS = 8
BattleDeck.SKILL_SLOTS = 3   -- v0.43.0 마법 카드 3장 (1회용)
BattleDeck.BLD_SLOTS = 1   -- v0.43.0 병영은 덱에서 뺌 · 방어탑 1장

-- v0.43.0 마법 카드 10종 · 모두 1회용 (한 판에 한 번 쓰면 사라짐) · 덱에 3장
--   aim = 전장의 자리를 골라 씀 · buff = 우리 팀 전체에 시간 동안 걸림
BattleDeck.SKILLS = {
    mana      = { name = "마나 폭주",   cost = 1, aim = false, desc = "20초 동안 마나가 2배 빨리 찹니다." },
    drum      = { name = "전쟁의 북",   cost = 3, aim = false, desc = "60초 동안 아군 공격력 +30%." },
    iron      = { name = "강철 피부",   cost = 3, aim = false, desc = "60초 동안 아군이 받는 피해 -30%." },
    haste     = { name = "바람의 가호", cost = 3, aim = false, desc = "30초 동안 아군 이동 · 공격 속도 +30%." },
    curse     = { name = "저주받은 땅", cost = 4, aim = true,  desc = "25초 동안 그 땅의 적은 느려지고 계속 피해를 입습니다." },
    meteor    = { name = "운석 낙하",   cost = 5, aim = true,  desc = "거대한 운석으로 넓은 범위에 큰 피해." },
    freeze    = { name = "눈보라",      cost = 4, aim = true,  desc = "범위 피해 + 4초 동안 적을 꽁꽁 얼립니다." },
    lightning = { name = "천둥 사슬",   cost = 4, aim = true,  desc = "적 6명에게 이어지는 강한 연쇄 번개." },
    heal      = { name = "치유의 비",   cost = 3, aim = false, desc = "아군 전체 체력을 50% 회복합니다." },
    repair    = { name = "성벽 보수",   cost = 4, aim = false, desc = "내 성 체력을 25% 되살립니다." },
}
BattleDeck.SKILL_ORDER = { "mana", "drum", "iron", "haste", "curse", "meteor", "freeze", "lightning", "heal", "repair" }
-- 1회용 우두머리 유닛 (한 판에 한 번만 낼 수 있음 · 카드에 "1회" 표시)
BattleDeck.BOSS = { Horseman = true, gob_raptor = true, skel_boar = true, gob_brute = true }

-- 건물 카드 (life = 서 있는 시간(초), cd = 다시 낼 수 있을 때까지)
BattleDeck.BUILDINGS = {
    barracks = { name = "병영",   cost = 4, cd = 12, life = 10, hp = 700, spawnEvery = 2.4,
                 desc = "10초 동안 병사를 내보내는 병영. 적이 부술 수 있습니다." },
    tower    = { name = "방어탑", cost = 4, cd = 30, life = 0, hp = 1000,
                 desc = "부서질 때까지 다가오는 적에게 화살을 쏩니다. 한 번에 1개만 지을 수 있습니다." },
}
BattleDeck.BLD_ORDER = { "barracks", "tower" }

-- 기본 스킬 2장 (예전 스킬 덱에서 쓰던 것이 있으면 그걸 먼저)
BattleDeck.DEFAULT_SKILLS = { "meteor", "drum", "mana" }

-- ───────── 카드 id ("sk_meteor" · "bd_tower") ─────────
function BattleDeck.skillId(key) return "sk_" .. key end
function BattleDeck.bldId(key) return "bd_" .. key end
function BattleDeck.isSkill(id) return type(id) == "string" and string.sub(id, 1, 3) == "sk_" end
function BattleDeck.isBuilding(id) return type(id) == "string" and string.sub(id, 1, 3) == "bd_" end
function BattleDeck.isSpecial(id) return BattleDeck.isSkill(id) or BattleDeck.isBuilding(id) end
function BattleDeck.keyOf(id) return string.sub(id, 4) end
-- 한 판에 한 번만 낼 수 있는 카드: 마법 카드 전부 · 방어탑 · 우두머리 유닛
function BattleDeck.isOneUse(id)
    if type(id) ~= "string" then return false end
    if BattleDeck.isSkill(id) then return true end
    if BattleDeck.isBuilding(id) and BattleDeck.keyOf(id) == "tower" then return true end
    return BattleDeck.BOSS[id] == true
end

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
    if BattleDeck.isSkill(id) then return "마법 · 1회용" end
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
    -- 없어진 마법 · 새로 생긴 칸(v0.43.0 3칸)은 안 겹치는 기본 마법으로 채움 (빈칸 "" 은 그대로 = 미완성 덱)
    for i = 1, BattleDeck.SKILL_SLOTS do
        local k = Account.skillCards[i]
        if k == nil or (k ~= "" and not BattleDeck.SKILLS[k]) then
            Account.skillCards[i] = ""
            for _, d in ipairs(BattleDeck.DEFAULT_SKILLS) do
                if not has(Account.skillCards, d) then Account.skillCards[i] = d; break end
            end
        end
    end
    Account.bldCards = { "tower" }   -- v0.43.0 병영은 덱에서 뺌 · 건물 카드는 방어탑 1장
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
    return { BattleDeck.skillId("meteor"), BattleDeck.skillId("lightning"), BattleDeck.skillId("drum"), BattleDeck.bldId("tower") }
end

return BattleDeck
