-- Realm Blitz 카드 대전 규칙 (clash_mode.lua) — v0.30.0 · v0.33.0 정리
-- v0.40.0 진영마다 성 1개로 시작 (방어탑은 건물 카드) · 예전: 성 1 + 방어 타워 2로 시작 · 시간이 지나면 차는 마나 · 덱 8장을 회전 덱으로 모두 손에 듦.
-- 낸 카드는 덱 순서가 바뀌지 않고 잠시 재사용 대기. (v0.33: 예전 손패 4장 순환 · 건물 카드 규칙 삭제)
-- 이 모듈은 규칙(마나 · 재사용 대기 · 적 AI가 낼 카드 고르기)만 맡고, 유닛 소환 · 그리기 · 터치는 main.lua가 맡는다.

local ClashMode = {}
local BattleDeck = require("battle_deck")

ClashMode.on = true             -- 카드 대전 (예전 일꾼 · 건설 방식은 v0.33에서 삭제)
ClashMode.MATCH_SEC = 180       -- v0.39.0 한 판 3분 (예전 2분) (상대 성이 먼저 무너지면 바로 승리 · 시간이 다 되면 무너뜨린 탑 수 → 남은 체력 비율로 승패)
ClashMode.MANA_MAX = 10
ClashMode.MANA_START = 5
ClashMode.MANA_SEC = 2.8        -- 마나 1 차는 시간 (마지막 60초는 2배 빠르게)
ClashMode.DOUBLE_LAST = 60
ClashMode.CD_PER_COST = 1.2
ClashMode.AI_MANA_MULT = 1.15   -- v0.40.0 상대(빨강) 마나 차는 속도 배율     -- 재사용 대기 = 비용 × 1.2초
-- 카드 한 장에 나오는 유닛 수 (없으면 1)
ClashMode.COUNT = { Archer = 2, Lancer = 2 }

ClashMode.teams = {}

-- deck = 카드 id 배열 (빈칸 "" 제외하고 순서 그대로)
function ClashMode.start(team, deck)
    local t = { mana = ClashMode.MANA_START, hand = {}, cd = {}, cdMax = {}, aiWait = 2.0 + math.random() * 2 }
    -- 빈 칸이 있어도 순서대로 (ipairs는 빈 칸에서 멈추므로 1~8을 직접 돎)
    for i = 1, 12 do   -- v0.40.0 덱 12장 (유닛 8 + 스킬 2 + 건물 2)
        local id = deck and deck[i]
        if type(id) == "string" and id ~= "" then
            table.insert(t.hand, id)
            t.cd[#t.hand] = 0
            t.cdMax[#t.hand] = 1
        end
    end
    ClashMode.teams[team] = t
    return t
end

function ClashMode.state(team) return ClashMode.teams[team] end

-- timeLeft: 남은 경기 시간 (마지막 60초 2배)
function ClashMode.tick(dt, timeLeft)
    local mult = (timeLeft and timeLeft <= ClashMode.DOUBLE_LAST) and 2 or 1
    for _, t in pairs(ClashMode.teams) do
        local rate = mult / ClashMode.MANA_SEC
        if t.ai then rate = rate * ClashMode.AI_MANA_MULT end   -- v0.40.0 상대 AI 마나 조금 빠르게
        if (t.manaBoostT or 0) > 0 then rate = rate * 2; t.manaBoostT = t.manaBoostT - dt end   -- v0.43.0 마나 폭주
        t.mana = math.min(ClashMode.MANA_MAX, t.mana + dt * rate)
        for i, c in pairs(t.cd) do
            if c > 0 then t.cd[i] = math.max(0, c - dt) end
        end
    end
end

function ClashMode.isDouble(timeLeft) return timeLeft ~= nil and timeLeft <= ClashMode.DOUBLE_LAST end

function ClashMode.canPlay(team, i, cost)
    local t = ClashMode.teams[team]
    if not t then return false end
    local id = t.hand[i]
    if t.cd[i] and t.cd[i] > 0 then return false end
    return id ~= nil and id ~= "" and t.mana >= cost
end

-- 재사용 대기 남은 비율 (0 = 바로 낼 수 있음)
function ClashMode.cdFrac(team, i)
    local t = ClashMode.teams[team]
    if not t or not t.cd[i] or t.cd[i] <= 0 then return 0 end
    return t.cd[i] / math.max(0.01, t.cdMax[i] or 1)
end

-- i번 카드를 냄: 마나를 쓰고 재사용 대기를 걸고, 낸 카드 id를 돌려줌
function ClashMode.play(team, i, cost)
    if not ClashMode.canPlay(team, i, cost) then return nil end
    local t = ClashMode.teams[team]
    t.mana = t.mana - cost
    t.cd[i] = BattleDeck.cdOf(t.hand[i]) or (cost * ClashMode.CD_PER_COST)   -- v0.40.0 스킬 · 건물은 정해 둔 재사용 대기
    t.cdMax[i] = t.cd[i]
    -- v0.43.0 1회용 카드(마법 · 방어탑 · 우두머리)는 쓰면 손패에서 빠짐 (이번 판에 다시 안 나옴)
    if BattleDeck.isOneUse(t.hand[i]) then
        local id = t.hand[i]
        table.remove(t.hand, i)
        table.remove(t.cd, i)
        table.remove(t.cdMax, i)
        t.usedIds = t.usedIds or {}
        table.insert(t.usedIds, id)
        return id
    end
    return t.hand[i]
end

-- 이 카드를 이번 판에 이미 다 썼는지 (방어탑)
function ClashMode.isUsedUp(team, i)
    local t = ClashMode.teams[team]
    return t ~= nil and t.used ~= nil and t.used[i] == true
end

-- AI: 낼 카드 고르기 (마나가 충분하면 손패 중 무작위 · 가끔 아껴 두기). 반환: 카드 번호 또는 nil
function ClashMode.aiPick(team, dt, costFn, urgent)
    local t = ClashMode.teams[team]
    if not t then return nil end
    t.aiWait = t.aiWait - dt
    if t.aiWait > 0 and not urgent then return nil end
    local options = {}
    for i, id in ipairs(t.hand) do
        if id ~= "" and t.mana >= costFn(id) and not (t.cd[i] and t.cd[i] > 0) then table.insert(options, i) end
    end
    if #options == 0 then return nil end
    -- 마나가 많이 남았거나 급하면 바로, 아니면 조금 모아서
    if not urgent and t.mana < 7 and math.random() < 0.5 then t.aiWait = 1.0; return nil end
    t.aiWait = 1.5 + math.random() * 2.5
    return options[math.random(1, #options)]
end

return ClashMode
