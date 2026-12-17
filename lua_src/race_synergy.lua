-- 종족 특성 · 덱 시너지 (race_synergy.lua) · v0.43.0
-- 하는 일은 하나: "덱 유닛 8장 중 같은 종족이 몇 장인가"로 그 종족 유닛에게 붙는 특성 보너스를 정함.
--   3장 = 1단계 · 5장 = 2단계 · 8장(모두 같은 종족) = 3단계
-- 전투(main.lua)는 bonus()로 받은 값만 유닛에 곱하고, 화면(카드 · 덱)은 describe()/progress()로 보여 줌.

local UnitCatalog = require("unit_catalog")

local RaceSyn = {}

RaceSyn.STEPS = { 3, 5, 8 }

-- 종족마다 특성 하나 · 단계별 수치
--   hp = 체력 % · def = 방어 + · aspd = 공격 속도 % · speed = 이동 % · slow = 공격하면 적 둔화 % (1초) · life = 흡혈 % · range = 사거리 % · atk = 공격 %
RaceSyn.RACES = {
    human = { name = "사람", trait = "철벽 대열", icon = "방패",
        tiers = {
            { hp = 0.10, desc = "체력 +10%" },
            { hp = 0.20, desc = "체력 +20%" },
            { hp = 0.30, def = 3, desc = "체력 +30% · 방어 +3" },
        } },
    goblin = { name = "고블린", trait = "떼거리 돌격", icon = "도끼",
        tiers = {
            { aspd = 0.10, desc = "공격 속도 +10%" },
            { aspd = 0.20, desc = "공격 속도 +20%" },
            { aspd = 0.25, speed = 0.10, desc = "공격 속도 +25% · 이동 +10%" },
        } },
    skeleton = { name = "해골", trait = "뼈의 저주", icon = "해골",
        tiers = {
            { slow = 0.15, desc = "공격하면 적 둔화 15%" },
            { slow = 0.25, desc = "공격하면 적 둔화 25%" },
            { slow = 0.35, life = 0.10, desc = "둔화 35% · 흡혈 10%" },
        } },
    elf = { name = "엘프", trait = "숲의 축복", icon = "잎",
        tiers = {
            { range = 0.10, desc = "사거리 +10%" },
            { range = 0.15, desc = "사거리 +15%" },
            { range = 0.20, atk = 0.10, desc = "사거리 +20% · 공격 +10%" },
        } },
}
RaceSyn.ORDER = { "human", "goblin", "skeleton", "elf" }

function RaceSyn.raceOf(id)
    local c = UnitCatalog.get(id)
    if c and c.race then return c.race end
    return "human"
end

function RaceSyn.def(race)
    return RaceSyn.RACES[race] or RaceSyn.RACES.human
end

-- 유닛 id 목록 → { race = 장수 }
function RaceSyn.count(ids)
    local n = {}
    for _, id in ipairs(ids or {}) do
        if type(id) == "string" and id ~= "" and UnitCatalog.get(id) then
            local r = RaceSyn.raceOf(id)
            n[r] = (n[r] or 0) + 1
        end
    end
    return n
end

-- 장수 → 단계 (0 = 아직 없음)
function RaceSyn.level(n)
    local lv = 0
    for i, need in ipairs(RaceSyn.STEPS) do
        if (n or 0) >= need then lv = i end
    end
    return lv
end

-- 이 종족 유닛이 받는 보너스 (없으면 빈 표)
function RaceSyn.bonus(counts, race)
    local lv = RaceSyn.level(counts and counts[race])
    if lv == 0 then return {} end
    return RaceSyn.def(race).tiers[lv]
end

-- 화면용 한 줄: "사람 5/8 · 철벽 대열 2단계: 체력 +20%" (다음 단계까지 남은 장수 포함)
function RaceSyn.describe(race, n)
    local d = RaceSyn.def(race)
    local lv = RaceSyn.level(n)
    local nextNeed = RaceSyn.STEPS[lv + 1]
    local s = d.name .. " " .. tostring(n or 0) .. "장"
    if lv > 0 then s = s .. " · " .. d.trait .. " " .. lv .. "단계: " .. d.tiers[lv].desc
    else s = s .. " · " .. d.trait .. " (3장부터)" end
    if nextNeed then s = s .. "  (다음 " .. nextNeed .. "장)" end
    return s
end

-- 덱 화면용: 많은 종족부터 { race, n, lv }
function RaceSyn.progress(ids)
    local counts = RaceSyn.count(ids)
    local out = {}
    for _, r in ipairs(RaceSyn.ORDER) do
        if (counts[r] or 0) > 0 then table.insert(out, { race = r, n = counts[r], lv = RaceSyn.level(counts[r]) }) end
    end
    table.sort(out, function(a, b) return a.n > b.n end)
    return out
end

return RaceSyn
