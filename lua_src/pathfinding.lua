-- Realm Blitz 지상 유닛 길찾기 모듈 (pathfinding.lua)
-- 나무·바위를 격자(내비게이션 그리드)로 변환하고, 직선 경로가 막혔을 때 A*로 우회 경로를 찾습니다.
-- 사용법:
--   Nav.build(obstacles, mapW, mapH, minY, maxY)  -- 전투 시작/맵 변경 시 1회
--   Nav.lineClear(x1, y1, x2, y2)                 -- 직선 이동 가능 여부
--   Nav.findPath(sx, sy, tx, ty)                  -- {{x,y}, ...} 웨이포인트 목록 (스무딩 완료)

local Nav = {}

Nav.CELL = 16          -- 격자 한 칸 크기(px). 작을수록 정밀하지만 계산량 증가
Nav.UNIT_RADIUS = 12   -- 지상 유닛 충돌 반경 (main.lua isBlockedByObstacle과 동일)
Nav.cols, Nav.rows = 0, 0
Nav.blocked = {}       -- [idx] = true
Nav.ready = false
Nav.version = 0        -- 맵이 바뀔 때마다 증가 → 유닛이 가진 옛 경로 무효화

local floor, sqrt, abs, min, max = math.floor, math.sqrt, math.abs, math.min, math.max

local function idx(c, r) return r * Nav.cols + c end

function Nav.toCell(x, y)
    return floor(x / Nav.CELL), floor(y / Nav.CELL)
end

function Nav.cellCenter(c, r)
    return (c + 0.5) * Nav.CELL, (r + 0.5) * Nav.CELL
end

function Nav.isBlockedCell(c, r)
    if c < 0 or r < 0 or c >= Nav.cols or r >= Nav.rows then return true end
    return Nav.blocked[idx(c, r)] == true
end

-- obstacles: { {x=, y=, r=}, ... } (원형, r = 장애물 반경) 또는 { {x=, y=, w=, h=, rect=true} } (사각형 연못)
function Nav.build(obstacles, mapW, mapH, minY, maxY)
    Nav.cols = math.ceil(mapW / Nav.CELL)
    Nav.rows = math.ceil(mapH / Nav.CELL)
    Nav.blocked = {}
    local cs = Nav.CELL
    -- 셀 중심이 (장애물 반경 + 유닛 반경) 안이면 막힘. 셀 대각선 절반만큼 여유를 줘 모서리 끼임 방지
    local pad = Nav.UNIT_RADIUS + cs * 0.35
    for _, o in ipairs(obstacles) do
        if o.rect then
            -- 사각형(연못): 유닛 반경만큼 넓혀서 막음
            local c0, r0 = Nav.toCell(o.x - pad, o.y - pad)
            local c1, r1 = Nav.toCell(o.x + o.w + pad, o.y + o.h + pad)
            for r = max(0, r0), min(Nav.rows - 1, r1) do
                for c = max(0, c0), min(Nav.cols - 1, c1) do
                    local cx, cy = Nav.cellCenter(c, r)
                    if cx > o.x - pad and cx < o.x + o.w + pad and cy > o.y - pad and cy < o.y + o.h + pad then
                        Nav.blocked[idx(c, r)] = true
                    end
                end
            end
            goto continue
        end
        local rr = o.r + pad
        local c0, r0 = Nav.toCell(o.x - rr, o.y - rr)
        local c1, r1 = Nav.toCell(o.x + rr, o.y + rr)
        for r = max(0, r0), min(Nav.rows - 1, r1) do
            for c = max(0, c0), min(Nav.cols - 1, c1) do
                local cx, cy = Nav.cellCenter(c, r)
                local dx, dy = cx - o.x, cy - o.y
                if dx * dx + dy * dy < rr * rr then Nav.blocked[idx(c, r)] = true end
            end
        end
        ::continue::
    end
    -- 이동 가능한 세로 범위 밖은 막음
    for r = 0, Nav.rows - 1 do
        local _, cy = Nav.cellCenter(0, r)
        if cy < minY or cy > maxY then
            for c = 0, Nav.cols - 1 do Nav.blocked[idx(c, r)] = true end
        end
    end
    Nav.ready = true
    Nav.version = Nav.version + 1
end

-- 직선 경로 검사 (격자를 반 칸 간격으로 샘플링)
function Nav.lineClear(x1, y1, x2, y2)
    if not Nav.ready then return true end
    local dx, dy = x2 - x1, y2 - y1
    local dist = sqrt(dx * dx + dy * dy)
    local steps = math.ceil(dist / (Nav.CELL * 0.5))
    if steps < 1 then return true end
    -- v0.23.3 렉: toCell · isBlockedCell 호출을 풀어 씀 (같은 계산 · 함수 호출 비용만 줄임)
    local CELL, cols, rows, blocked = Nav.CELL, Nav.cols, Nav.rows, Nav.blocked
    for i = 1, steps do
        local t = i / steps
        local c, r = floor((x1 + dx * t) / CELL), floor((y1 + dy * t) / CELL)
        if c < 0 or r < 0 or c >= cols or r >= rows then return false end
        if blocked[r * cols + c] == true then return false end
    end
    return true
end

-- 막힌 칸이면 가장 가까운 빈 칸 찾기 (나선형 탐색)
function Nav.nearestOpen(c, r, maxRing)
    if not Nav.isBlockedCell(c, r) then return c, r end
    for ring = 1, (maxRing or 12) do
        local best, bestD
        for dr = -ring, ring do
            for dc = -ring, ring do
                if max(abs(dc), abs(dr)) == ring and not Nav.isBlockedCell(c + dc, r + dr) then
                    local d = dc * dc + dr * dr
                    if not bestD or d < bestD then bestD = d; best = { c + dc, r + dr } end
                end
            end
        end
        if best then return best[1], best[2] end
    end
    return nil
end

-- === 이진 힙 (A* 열린 목록) ===
-- v0.23.3 렉: 힙 크기를 h.n에 따로 기억 (고도 변환에서 #h는 매번 처음부터 세어 A*가 매우 느렸음 · 순서·결과는 같음)
local function heapPush(h, node, f)
    local n = h.n + 1
    h.n = n
    h[n] = { node, f }
    while n > 1 do
        local p = floor(n / 2)
        if h[p][2] <= h[n][2] then break end
        h[p], h[n] = h[n], h[p]
        n = p
    end
end

local function heapPop(h)
    local top = h[1]
    local cnt = h.n
    local last = h[cnt]
    h[cnt] = nil
    cnt = cnt - 1
    h.n = cnt
    if cnt > 0 then
        h[1] = last
        local n = 1
        while true do
            local l, r = n * 2, n * 2 + 1
            local s = n
            if l <= cnt and h[l][2] < h[s][2] then s = l end
            if r <= cnt and h[r][2] < h[s][2] then s = r end
            if s == n then break end
            h[s], h[n] = h[n], h[s]
            n = s
        end
    end
    return top[1]
end

local DIRS = {
    { 1, 0, 1 }, { -1, 0, 1 }, { 0, 1, 1 }, { 0, -1, 1 },
    { 1, 1, 1.4142 }, { 1, -1, 1.4142 }, { -1, 1, 1.4142 }, { -1, -1, 1.4142 }
}

-- A* 길찾기. 성공 시 스무딩된 웨이포인트 목록(마지막 = 실제 목표 좌표), 실패 시 nil
function Nav.findPath(sx, sy, tx, ty, maxNodes)
    if not Nav.ready then return nil end
    local sc, sr = Nav.toCell(sx, sy)
    sc, sr = Nav.nearestOpen(sc, sr, 4)
    if not sc then return nil end
    local gc, gr = Nav.toCell(tx, ty)
    local goalBlocked = Nav.isBlockedCell(gc, gr)
    gc, gr = Nav.nearestOpen(gc, gr, 10)
    if not gc then return nil end

    local cols = Nav.cols
    local startI, goalI = idx(sc, sr), idx(gc, gr)
    local open = { n = 0 }   -- v0.23.3 크기 = open.n
    local g = { [startI] = 0 }
    local came = {}
    local closed = {}
    local function h(c, r)
        local dc, dr = abs(c - gc), abs(r - gr)
        return (dc + dr) + (1.4142 - 2) * min(dc, dr)   -- 옥타일 거리
    end
    heapPush(open, startI, h(sc, sr))
    local limit = maxNodes or 2500
    local expanded = 0
    local found = false
    while open.n > 0 do
        local cur = heapPop(open)
        if cur == goalI then found = true; break end
        if not closed[cur] then
            closed[cur] = true
            expanded = expanded + 1
            if expanded > limit then break end
            local c, r = cur % cols, floor(cur / cols)
            local gcur = g[cur]
            for _, d in ipairs(DIRS) do
                local nc, nr = c + d[1], r + d[2]
                if not Nav.isBlockedCell(nc, nr) then
                    -- 대각선 이동 시 모서리 끼임 방지: 양옆 칸이 모두 열려 있어야 함
                    if d[3] == 1 or (not Nav.isBlockedCell(c + d[1], r) and not Nav.isBlockedCell(c, r + d[2])) then
                        local ni = idx(nc, nr)
                        local ng = gcur + d[3]
                        if not closed[ni] and (not g[ni] or ng < g[ni]) then
                            g[ni] = ng
                            came[ni] = cur
                            heapPush(open, ni, ng + h(nc, nr))
                        end
                    end
                end
            end
        end
    end
    if not found then return nil end

    -- 셀 경로 복원
    -- v0.23.3 렉: 맨 앞에 끼워 넣기(매번 전체 밀기) 대신 거꾸로 모은 뒤 뒤에서부터 읽음 (결과 같음)
    local rev = {}
    local nRev = 0
    local cur = goalI
    while cur do
        nRev = nRev + 1
        rev[nRev] = cur
        cur = came[cur]
    end
    local pts = {}
    local nPts = 0
    for k = nRev, 1, -1 do
        local ci = rev[k]
        local cx, cy = Nav.cellCenter(ci % cols, floor(ci / cols))
        nPts = nPts + 1
        pts[nPts] = { x = cx, y = cy }
    end
    -- 실제 목표 좌표로 마무리 (목표가 장애물 안이면 가장 가까운 빈 칸까지만)
    if not goalBlocked then pts[nPts] = { x = tx, y = ty } end

    -- 스무딩 (string pulling): 직선으로 갈 수 있는 웨이포인트는 건너뜀
    local smooth = {}
    local ax, ay = sx, sy
    local i = 1
    while i <= nPts do
        local j = nPts
        while j > i and not Nav.lineClear(ax, ay, pts[j].x, pts[j].y) do j = j - 1 end
        table.insert(smooth, pts[j])
        ax, ay = pts[j].x, pts[j].y
        i = j + 1
    end
    smooth.short = goalBlocked
    return smooth
end

return Nav
