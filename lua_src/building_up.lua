-- 건물 진화 (building_up.lua) · v0.43.0
-- 하는 일은 하나: 캐슬 · 방어탑의 진화 단계(1~4)와 그 값을 정함.
--   1 나무 요새 → 2 돌 기초 요새 → 3 돌성 → 4 벽돌 성 (방어탑도 같은 흐름)
--   단계마다 그림 · 체력/공격 배율 · 특별 능력이 바뀜. 재료는 골드.
-- 전투(main.lua)는 mult() · art()만 쓰고, 화면(army_ui)은 need() · up()으로 진화시킴.

local BuildingUp = {}

BuildingUp.MAX = 4
BuildingUp.IDS = { "castle", "defense_tower" }
BuildingUp.INFO = {
    castle = { name = "캐슬", art = "art/buildings_fa/up/castle_", widths = { 140, 150, 165, 178 },
        stageNames = { "나무 요새", "돌 기초 요새", "돌성", "벽돌 성" },
        perks = { "기본", "체력 · 화살 +20%", "체력 · 화살 +45%", "체력 · 화살 +75% · 화살 2발" } },
    defense_tower = { name = "방어탑", art = "art/buildings_fa/up/tower_", widths = { 92, 96, 100, 106 },
        stageNames = { "나무 망루", "돌 기초 망루", "돌탑", "벽돌 석궁탑" },
        perks = { "기본", "체력 · 공격 +20%", "체력 · 공격 +45%", "체력 · 공격 +75% · 사거리 +20%" } },
}
-- 다음 단계로 가는 골드 (2 · 3 · 4단계)
BuildingUp.COST = { 6000, 25000, 90000 }
-- 단계별 체력 · 공격 배율
BuildingUp.MULT = { 1.0, 1.2, 1.45, 1.75 }

function BuildingUp.level(Account, id)
    local b = Account and Account.buildings and Account.buildings[id]
    local lv = 1
    if b and b.level then lv = b.level end
    return math.max(1, math.min(BuildingUp.MAX, lv))
end

function BuildingUp.mult(lv)
    return BuildingUp.MULT[math.max(1, math.min(BuildingUp.MAX, lv or 1))]
end

function BuildingUp.art(id, lv)
    local d = BuildingUp.INFO[id]
    if not d then return nil end
    return d.art .. tostring(math.max(1, math.min(BuildingUp.MAX, lv or 1))) .. ".png"
end

function BuildingUp.width(id, lv)
    local d = BuildingUp.INFO[id]
    if not d then return 120 end
    return d.widths[math.max(1, math.min(BuildingUp.MAX, lv or 1))]
end

-- 다음 진화에 필요한 골드 (이미 4단계면 nil)
function BuildingUp.need(Account, id)
    local lv = BuildingUp.level(Account, id)
    if lv >= BuildingUp.MAX then return nil end
    return BuildingUp.COST[lv]
end

-- 진화: 골드를 쓰고 단계 +1. 반환: 성공 여부, 모자란 이유
function BuildingUp.up(Account, id)
    local cost = BuildingUp.need(Account, id)
    if not cost then return false, "이미 최고 단계예요" end
    if (Account.gold or 0) < cost then return false, "골드 " .. cost .. " 필요" end
    Account.gold = Account.gold - cost
    Account.buildings = Account.buildings or {}
    Account.buildings[id] = Account.buildings[id] or { level = 1, cards = 0 }
    Account.buildings[id].level = BuildingUp.level(Account, id) + 1
    return true, nil
end

return BuildingUp
