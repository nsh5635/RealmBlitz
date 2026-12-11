-- Realm Blitz 카드 대전 규칙 (clash_mode.lua) — v0.30.0
-- 진영마다 성 1 + 방어 타워 2로 시작 · 시간이 지나면 차는 마나 · 덱 8장이 순서대로 돌아가는 손패 4장 + 다음 카드 1장.
-- 이 모듈은 규칙(마나 · 손패 순환 · 적 AI가 낼 카드 고르기)만 맡고, 유닛 소환 · 그리기 · 터치는 main.lua가 맡는다.

local ClashMode = {}

ClashMode.on = true             -- false면 예전 방식(일꾼 · 건설 카드 · 병영 생산)
ClashMode.MATCH_SEC = 120       -- 한 판 2분 (상대 성이 먼저 무너지면 바로 승리 · 시간이 다 되면 무너뜨린 탑 수 → 남은 체력 비율로 승패)
ClashMode.MANA_MAX = 10
ClashMode.MANA_START = 5
ClashMode.MANA_SEC = 2.8        -- 마나 1 차는 시간 (마지막 60초는 2배 빠르게)
ClashMode.DOUBLE_LAST = 60
ClashMode.HAND = 4
-- v0.31 회전 덱: 덱 8장이 모두 손에 있고 아무 카드나 낼 수 있음. 낸 카드는 순서가 바뀌지 않고 잠시 재사용 대기
ClashMode.DIAL = true
ClashMode.CD_PER_COST = 1.2     -- 재사용 대기 = 비용 × 1.2초
-- 카드 한 장에 나오는 유닛 수 (없으면 1)
ClashMode.COUNT = { Archer = 2, Lancer = 2 }
-- 건물 카드 (방어 타워 빼고 모든 생산 건물): 놓으면 5초 동안만 서 있고, 그동안 그 건물 유닛이 3마리까지 천천히 나옴
-- line = 출전 덱에서 고른 유닛(전사 라인이면 검사 · 광전사도)을 쓰기 위한 칸 이름
ClashMode.BUILDING_LIFE = 5
ClashMode.BUILDING_UNITS = 3
ClashMode.BUILDING_CARDS = {
    BarracksCard = { building = "barracks",     line = "warrior", unit = "Knight" },
    ArcheryCard  = { building = "archery",      line = "archer",  unit = "Archer" },
    MageCard     = { building = "mage_tower",   line = "mage",    unit = "Mage" },
    GriffinCard  = { building = "griffin_nest", line = "griffin", unit = "Griffin" },
}
function ClashMode.isBuilding(id) return ClashMode.BUILDING_CARDS[id] ~= nil end
-- 건물이 i번째(1..3) 유닛을 내보낼 시각: 수명 5초 안에서 고르게 (1.2초 · 2.6초 · 4.0초)
function ClashMode.spawnTime(k)
    return 1.2 + (k - 1) * 1.4
end

ClashMode.teams = {}

-- deck = 카드 id 배열 (빈칸 "" 제외하고 순서 그대로)
function ClashMode.start(team, deck)
    local q = {}
    -- 빈 칸이 있어도 순서대로 (ipairs는 빈 칸에서 멈추므로 1~8을 직접 돎)
    for i = 1, 8 do
        local id = deck and deck[i]
        if type(id) == "string" and id ~= "" then table.insert(q, id) end
    end
    local t = { mana = ClashMode.MANA_START, hand = {}, nextCard = nil, queue = {}, cd = {}, cdMax = {}, aiWait = 2.0 + math.random() * 2 }
    if ClashMode.DIAL then
        for i = 1, #q do t.hand[i] = q[i]; t.cd[i] = 0; t.cdMax[i] = 1 end
        ClashMode.teams[team] = t
        return t
    end
    for i = 1, ClashMode.HAND do t.hand[i] = q[i] or "" end
    t.nextCard = q[ClashMode.HAND + 1]
    for i = ClashMode.HAND + 2, #q do table.insert(t.queue, q[i]) end
    ClashMode.teams[team] = t
    return t
end

function ClashMode.state(team) return ClashMode.teams[team] end

-- timeLeft: 남은 경기 시간 (마지막 60초 2배)
function ClashMode.tick(dt, timeLeft)
    local mult = (timeLeft and timeLeft <= ClashMode.DOUBLE_LAST) and 2 or 1
    for _, t in pairs(ClashMode.teams) do
        t.mana = math.min(ClashMode.MANA_MAX, t.mana + dt * mult / ClashMode.MANA_SEC)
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
    if ClashMode.DIAL and t.cd[i] and t.cd[i] > 0 then return false end
    return id ~= nil and id ~= "" and t.mana >= cost
end

-- 재사용 대기 남은 비율 (0 = 바로 낼 수 있음)
function ClashMode.cdFrac(team, i)
    local t = ClashMode.teams[team]
    if not t or not t.cd[i] or t.cd[i] <= 0 then return 0 end
    return t.cd[i] / math.max(0.01, t.cdMax[i] or 1)
end

-- 손패 i번 카드를 냄: 마나를 쓰고, 낸 카드는 덱 맨 뒤로, 다음 카드가 그 자리에 들어옴. 낸 카드 id를 돌려줌
function ClashMode.play(team, i, cost)
    local t = ClashMode.teams[team]
    if not ClashMode.canPlay(team, i, cost) then return nil end
    local id = t.hand[i]
    t.mana = t.mana - cost
    if ClashMode.DIAL then
        t.cd[i] = cost * ClashMode.CD_PER_COST
        t.cdMax[i] = t.cd[i]
        return id
    end
    table.insert(t.queue, id)
    t.hand[i] = t.nextCard or ""
    t.nextCard = table.remove(t.queue, 1)
    return id
end

-- AI: 낼 카드 고르기 (마나가 충분하면 손패 중 무작위 · 가끔 아껴 두기). 반환: 손패 번호 또는 nil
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
