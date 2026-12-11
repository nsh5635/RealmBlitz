-- Realm Blitz 회전 덱 (deck_dial.lua) — v0.31.0
-- 카드 8장을 손에 쥔 부채꼴로 둘러 놓고 손가락으로 돌린다. 이 모듈은 다이얼의 상태와 기하만 맡는다:
-- 회전 위치 · 관성 · 칸 맞춤 · 칸을 넘을 때의 "딸깍"(진동 신호) · 카드 배치 계산 · 터치한 카드 찾기.
-- 카드 그리기(card_face) · 진동 · 유닛 소환(main)은 다른 곳이 맡는다.

local DeckDial = {}

DeckDial.STEP = 13          -- 이웃 카드 사이 각도(도)
DeckDial.SHOW = 3           -- 가운데에서 양옆으로 보이는(집을 수 있는) 카드 수
DeckDial.PX_PER_CARD = 110  -- 손가락을 이만큼 옆으로 밀면 한 칸
DeckDial.FRICTION = 6.0     -- 관성 줄어드는 빠르기
DeckDial.SNAP = 14.0        -- 놓았을 때 가까운 칸으로 붙는 힘

function DeckDial.new(n)
    return { n = n, pos = 0, vel = 0, drag = nil, tickIdx = 0 }
end

local function wrap(k, n)
    if n <= 0 then return 0 end   -- v0.33 빈 덱 보호 (0으로 나누기)
    k = k % n
    if k >= n / 2 then k = k - n end
    return k
end

-- 가운데 카드 번호 (1부터)
function DeckDial.center(d)
    if d.n <= 0 then return nil end
    return (math.floor(d.pos + 0.5) % d.n) + 1
end

function DeckDial.press(d, x)
    d.drag = { x0 = x, pos0 = d.pos }
    d.vel = 0
end

-- 손가락 이동 (dt: 지난 이동 이후 시간)
function DeckDial.move(d, x, dt)
    if not d.drag then return end
    local np = d.drag.pos0 - (x - d.drag.x0) / DeckDial.PX_PER_CARD
    if dt and dt > 0 then d.vel = (np - d.pos) / dt * 0.6 + d.vel * 0.4 end
    d.pos = np
end

function DeckDial.release(d)
    d.drag = nil
    d.vel = math.max(-12, math.min(12, d.vel))
end

-- 가운데로 돌려 놓기 (카드를 톡 눌렀을 때)
function DeckDial.focus(d, i)
    local k = wrap((i - 1) - d.pos, d.n)
    d.target = d.pos + k
    d.vel = 0
end

-- 매 프레임. 반환: 이번 프레임에 넘은 칸 수 (진동 횟수)
function DeckDial.update(d, dt)
    if not d.drag then
        if d.target then
            d.pos = d.pos + (d.target - d.pos) * math.min(1, dt * DeckDial.SNAP)
            if math.abs(d.target - d.pos) < 0.002 then d.pos = d.target; d.target = nil end
        else
            d.pos = d.pos + d.vel * dt
            d.vel = d.vel * math.max(0, 1 - DeckDial.FRICTION * dt)
            if math.abs(d.vel) < 1.5 then
                local goal = math.floor(d.pos + 0.5)
                d.pos = d.pos + (goal - d.pos) * math.min(1, dt * DeckDial.SNAP)
                d.vel = d.vel * 0.5
            end
        end
    end
    local idx = math.floor(d.pos + 0.5)
    local ticks = math.abs(idx - d.tickIdx)
    d.tickIdx = idx
    return ticks
end

-- 카드 배치. g = { px, py (부채의 축: 손으로 쥔 점), r (축에서 카드 가운데까지), cw, ch }
-- 반환: 뒤 → 앞 순서 목록 { i, k(가운데에서 떨어진 칸, 실수), ang(라디안), x, y(카드 가운데), front(0~1) }
function DeckDial.layout(d, g)
    local list = {}
    for i = 1, d.n do
        local k = wrap((i - 1) - d.pos, d.n)
        if math.abs(k) <= DeckDial.SHOW + 0.6 then
            local a = ((k * DeckDial.STEP) * math.pi / 180)
            table.insert(list, { i = i, k = k, ang = a,
                x = g.px + math.sin(a) * g.r, y = g.py - math.cos(a) * g.r,
                front = math.max(0, 1 - math.abs(k) / (DeckDial.SHOW + 0.6)) })
        end
    end
    table.sort(list, function(a, b) return math.abs(a.k) > math.abs(b.k) end)
    return list
end

-- (x, y)를 덮는 맨 앞 카드 번호 (없으면 nil)
function DeckDial.hit(list, x, y, cw, ch)
    for j = #list, 1, -1 do
        local c = list[j]
        local dx, dy = x - c.x, y - c.y
        local ca, sa = math.cos(-c.ang), math.sin(-c.ang)
        local lx, ly = dx * ca - dy * sa, dx * sa + dy * ca
        if math.abs(lx) <= cw / 2 and math.abs(ly) <= ch / 2 then return c.i end
    end
    return nil
end

return DeckDial
