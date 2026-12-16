-- 관성 스크롤 (kinetic_scroll.lua) · v0.39.0
-- 하는 일은 하나: 손가락으로 끄는 세로 스크롤을 휴대폰처럼 자연스럽게 움직이게 함.
--   · 끄는 동안: 손가락을 그대로 따라감 (끝을 넘으면 고무줄처럼 덜 따라감)
--   · 손을 떼면: 마지막 속도로 미끄러지다 천천히 멈춤 (관성)
--   · 끝을 넘으면: 부드럽게 제자리로 돌아옴
--   · 진동은 부르는 쪽이 정하도록 "지나간 줄 수 · 끝에 닿음"만 알려 줌
-- 상태는 KineticScroll.new()가 만든 표 하나에 담고, 함수는 그 표만 바꿈.

local KineticScroll = {}

KineticScroll.FRICTION = 4.2      -- 클수록 빨리 멈춤 (초당 감속 비율)
KineticScroll.MIN_SPEED = 18      -- 이보다 느리면 멈춤 (px/초)
KineticScroll.MAX_SPEED = 5200    -- 너무 세게 튕겨도 이 속도까지만
KineticScroll.RUBBER = 0.38       -- 끝을 넘어 끌 때 따라가는 비율
KineticScroll.MAX_OVER = 140      -- 끝을 넘을 수 있는 최대 거리
KineticScroll.SPRING = 14         -- 넘친 만큼 돌아오는 빠르기
KineticScroll.DRAG_START = 10     -- 이만큼 움직여야 끌기로 봄 (그 전엔 누르기)

function KineticScroll.new()
    return { pos = 0, vel = 0, max = 0, down = false, dragged = false,
             pressY = 0, pressPos = 0, lastY = 0, lastT = 0,
             row = 0, atEdge = false, ticks = 0, edges = 0 }
end

function KineticScroll.reset(s)
    s.pos = 0; s.vel = 0; s.down = false; s.dragged = false
    s.row = 0; s.atEdge = true
end

local function now() return love.timer.getTime() end

-- 끝을 넘은 위치를 고무줄처럼 줄여 줌
local function rubber(over)
    local k = KineticScroll.MAX_OVER
    return k * (1 - 1 / (over * KineticScroll.RUBBER / k + 1))
end

function KineticScroll.press(s, y)
    s.down = true; s.dragged = false
    s.pressY = y; s.pressPos = s.pos; s.lastY = y; s.lastT = now()
    s.vel = 0
end

function KineticScroll.move(s, y)
    if not s.down then return end
    if not s.dragged and math.abs(s.pressY - y) > KineticScroll.DRAG_START then s.dragged = true end
    if not s.dragged then return end
    local t = now()
    local dt = t - s.lastT
    if dt > 0.001 then
        local v = (s.lastY - y) / dt
        -- 최근 속도를 더 크게 반영 (손 떼는 순간의 빠르기)
        s.vel = s.vel * 0.35 + v * 0.65
        s.lastY = y; s.lastT = t
    end
    local raw = s.pressPos + (s.pressY - y)
    if raw < 0 then
        s.pos = -rubber(-raw)
    elseif raw > s.max then
        s.pos = s.max + rubber(raw - s.max)
    else
        s.pos = raw
    end
end

-- 돌려줌: 끌기였는지 (끌기였으면 누르기로 처리하지 않음)
function KineticScroll.release(s)
    local was = s.dragged
    if s.down and s.dragged then
        -- 손을 멈췄다가 떼면 미끄러지지 않음
        if now() - s.lastT > 0.08 then s.vel = 0 end
        s.vel = math.max(-KineticScroll.MAX_SPEED, math.min(KineticScroll.MAX_SPEED, s.vel))
    else
        s.vel = 0
    end
    s.down = false; s.dragged = false
    return was
end

-- 마우스 휠 · PC
function KineticScroll.wheel(s, dy)
    s.vel = s.vel - dy * 900
end

-- rowH: 한 줄 높이 (지나간 줄 수 세기용). 돌려줌: 이번에 지나간 줄 수, 끝에 새로 닿았는지
function KineticScroll.update(s, dt, rowH)
    dt = math.min(dt, 0.05)
    if not s.down then
        if s.pos < 0 or s.pos > s.max then
            -- 넘친 상태: 미끄러짐을 빨리 죽이고 제자리로
            local target = 0
            if s.pos > s.max then target = s.max end
            s.vel = s.vel * math.exp(-18 * dt)
            s.pos = s.pos + s.vel * dt
            s.pos = s.pos + (target - s.pos) * math.min(1, KineticScroll.SPRING * dt)
            if math.abs(target - s.pos) < 0.5 and math.abs(s.vel) < KineticScroll.MIN_SPEED then
                s.pos = target; s.vel = 0
            end
        elseif s.vel ~= 0 then
            s.pos = s.pos + s.vel * dt
            s.vel = s.vel * math.exp(-KineticScroll.FRICTION * dt)
            if math.abs(s.vel) < KineticScroll.MIN_SPEED then s.vel = 0 end
            -- 미끄러지다 끝을 넘으면 조금만 넘치게
            if s.pos < -KineticScroll.MAX_OVER * 0.5 then s.pos = -KineticScroll.MAX_OVER * 0.5 end
            if s.pos > s.max + KineticScroll.MAX_OVER * 0.5 then s.pos = s.max + KineticScroll.MAX_OVER * 0.5 end
        end
    end
    -- 지나간 줄 · 끝에 닿음
    local crossed = 0
    local h = rowH or 0
    if h > 0 then
        local inside = math.max(0, math.min(s.max, s.pos))
        local r = math.floor(inside / h + 0.5)
        if r ~= s.row then
            crossed = math.abs(r - s.row)
            s.row = r
            s.ticks = s.ticks + crossed
        end
    end
    local edge = false
    if s.max > 0 and (s.pos <= 0 or s.pos >= s.max) then edge = true end
    local hitEdge = false
    if edge and not s.atEdge then hitEdge = true; s.edges = s.edges + 1 end
    s.atEdge = edge
    return crossed, hitEdge
end

-- 그릴 때 쓰는 위치 (정수로 맞춰 글씨가 흔들리지 않게)
function KineticScroll.offset(s)
    return math.floor(s.pos + 0.5)
end

return KineticScroll
