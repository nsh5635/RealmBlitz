-- Realm Blitz 스테이지 맵 관리 (stage_maps.lua)
-- v0.12.0: 가로 전장 맵 10종 maps/stage_01.lua ~ stage_10.lua (숲길·고원) + 맵마다 날씨.
--   매칭 상대의 강도에 따라 맵을 고릅니다 (보통 상대 1~7 · 강한 상대 5~10).

local StageMaps = {}

StageMaps.COUNT = 45
-- 힉스필드 배경 그림 맵(11~22)만 매칭에 나오게 (false면 1~10 기본 맵)
StageMaps.TEST_ONLY = true
StageMaps.TEST_MAPS = { 41, 45, 42, 43, 44 }   -- v0.46.0 픽셀랩 도트 맵 4 (초원 폭포 · 눈 · 용암 · 사막)
StageMaps.OLD_TEST_MAPS = { 33, 34, 37, 38 }   -- v0.32 크래프트픽스 아트 맵 (보통 4: 여름 숲 · 설산 · 사막 · 가을) · 예전 23~32는 파일만
StageMaps.HARD_MAPS = { 43, 42, 41, 44 }   -- v0.46.0 도트 맵으로 (예전 35, 36, 39, 40)           -- v0.32 어려운 맵 4 (용암 · 공동묘지 · 늪 · 수정) · 강한 상대일 때 자주 나옴
StageMaps.PATH = "maps/stage_%02d.lua"
-- 맵별 날씨: clear 맑음 · leaves 낙엽 바람 · rain 비 · lightning 번개 · snow 눈 · blizzard 눈보라 · thunderrain 비+번개
StageMaps.WEATHER = { "clear", "clear", "rain", "leaves", "lightning", "snow", "rain", "thunderrain", "blizzard", "thunderrain", "clear", "snow", "leaves", "clear", "rain", "clear", "blizzard", "clear", "clear", "lightning", "thunderrain", "thunderrain",
    "clear", "leaves", "snow", "clear", "leaves", "clear", "lightning", "thunderrain", "blizzard", "rain",
    "clear", "snow", "clear", "rain", "clear", "leaves", "rain", "clear",
    "clear", "snow", "clear", "clear", "clear" }
StageMaps.WEATHER_LABEL = { clear = "맑음", leaves = "낙엽 바람", rain = "비", lightning = "번개", snow = "눈", blizzard = "눈보라", thunderrain = "비 + 번개" }
function StageMaps.weatherFor(index) return StageMaps.WEATHER[index] or "clear" end
StageMaps.DIFF_LABEL = { easy = "쉬움", normal = "보통", hard = "어려움" }
StageMaps.DIFF_COLOR = { easy = { 0.45, 1.0, 0.55 }, normal = { 1.0, 0.85, 0.35 }, hard = { 1.0, 0.42, 0.40 } }

local cache = {}

-- 데이터 파서 (save_system의 안전한 파서를 사용: 맵 파일을 코드로 실행하지 않음)
local parser = nil
function StageMaps.setParser(fn) parser = fn end

local function readFile(path)
    if love and love.filesystem then
        if not love.filesystem.getInfo(path) then return nil end
        return love.filesystem.read(path)
    end
    local f = io.open(path, "r"); if not f then return nil end
    local s = f:read("*a"); f:close(); return s
end

function StageMaps.indexForStage(stage)
    stage = math.max(1, stage or 1)
    if StageMaps.TEST_ONLY then return StageMaps.TEST_MAPS[((stage - 1) % #StageMaps.TEST_MAPS) + 1] end
    return ((stage - 1) % 10) + 1
end

function StageMaps.load(index)
    if cache[index] ~= nil then return cache[index] or nil end
    local path = string.format(StageMaps.PATH, index)
    local src = readFile(path)
    local data = src and parser and parser(src)
    cache[index] = data or false
    return data
end


-- ===== 맵 오류 검사 =====
-- Nav: pathfinding 모듈. 문제 목록(문자열 배열)을 돌려줌. 비어 있으면 정상
local TREE_R, ROCK_R = 20, 18

local function dist(ax, ay, bx, by) local dx, dy = ax - bx, ay - by; return math.sqrt(dx * dx + dy * dy) end

local function obstacleDist(o, x, y)
    if o.w then
        local cx = math.max(o.x, math.min(x, o.x + o.w))
        local cy = math.max(o.y, math.min(y, o.y + o.h))
        return dist(x, y, cx, cy)
    end
    return dist(x, y, o.x, o.y) - o.r
end

function StageMaps.obstacles(m)
    local list = {}
    for _, t in ipairs(m.trees or {}) do table.insert(list, { x = t.x, y = t.y, r = TREE_R, kind = "나무" }) end
    for _, r in ipairs(m.rocks or {}) do table.insert(list, { x = r.x, y = r.y, r = ROCK_R, kind = "바위" }) end
    for _, p in ipairs(m.ponds or {}) do table.insert(list, { x = p.x, y = p.y, w = p.w, h = p.h, rect = true, kind = "연못" }) end
    for _, p in ipairs(m.blocks or {}) do table.insert(list, { x = p.x, y = p.y, w = p.w, h = p.h, rect = true, kind = "용암·얼음" }) end
    for _, cl in ipairs((m.ground and m.ground.cliffs) or {}) do
        table.insert(list, { x = cl[1] * 64, y = cl[2] * 64, w = (cl[3] - cl[1] + 1) * 64, h = (cl[4] - cl[2] + 2) * 64, rect = true, kind = "고원" })
    end
    return list
end

function StageMaps.validate(m, Nav, mapW, mapH)
    local errs = {}
    local function err(s) table.insert(errs, s) end
    mapW, mapH = mapW or 1400, mapH or 720
    if not m then return { "맵 파일을 읽을 수 없음" } end
    if #(m.blueSlots or {}) ~= 5 or #(m.redSlots or {}) ~= 5 then err("건물 슬롯이 진영별 5개가 아님") end
    for _, k in ipairs({ "blueBasePos", "redBasePos", "blueMinePos", "redMinePos", "blueDefenseSpot", "redDefenseSpot" }) do
        if not m[k] then err(k .. " 없음") end
    end
    if #errs > 0 then return errs end

    local obs = StageMaps.obstacles(m)
    -- 1) 핵심 지점과 장애물 간격
    local keyPts = {}
    for i, s in ipairs(m.blueSlots) do table.insert(keyPts, { s.x, s.y, 38, "아군 슬롯" .. i }) end
    for i, s in ipairs(m.redSlots) do table.insert(keyPts, { s.x, s.y, 38, "적군 슬롯" .. i }) end
    table.insert(keyPts, { m.blueBasePos.x, m.blueBasePos.y, 85, "아군 본성" })
    table.insert(keyPts, { m.redBasePos.x, m.redBasePos.y, 85, "적군 본성" })
    table.insert(keyPts, { m.blueMinePos.x, m.blueMinePos.y, 42, "아군 금광" })
    table.insert(keyPts, { m.redMinePos.x, m.redMinePos.y, 42, "적군 금광" })
    table.insert(keyPts, { m.blueDefenseSpot.x, m.blueDefenseSpot.y, 36, "아군 방어탑" })
    table.insert(keyPts, { m.redDefenseSpot.x, m.redDefenseSpot.y, 36, "적군 방어탑" })
    for _, kp in ipairs(keyPts) do
        for _, o in ipairs(obs) do
            if obstacleDist(o, kp[1], kp[2]) < kp[3] then
                err(string.format("%s(%d,%d)에 %s(%d,%d)이 너무 가까움", kp[4], kp[1], kp[2], o.kind, o.x, o.y))
            end
        end
    end
    -- 2) 맵 밖 장애물
    for _, o in ipairs(obs) do
        -- 가장자리 숲(장식)은 화면 밖으로 반 칸까지 걸쳐도 허용
        if o.x < -64 or o.y < -64 or o.x > mapW + 64 or o.y > mapH + 64 then err(o.kind .. " 맵 밖에 있음") end
    end
    -- 3) 경로 확인 (A*)
    if Nav then
        Nav.build(obs, mapW, mapH, 110, mapH - 80)
        local function reach(ax, ay, bx, by, label)
            local p = Nav.findPath(ax, ay, bx, by, 6000)
            if not p and not Nav.lineClear(ax, ay, bx, by) then err(label .. " 경로 없음") end
        end
        local B, R = m.blueBasePos, m.redBasePos
        reach(B.x + 60, B.y, R.x - 60, R.y, "아군 본성→적군 본성")
        reach(m.blueMinePos.x, m.blueMinePos.y + 28, B.x, B.y - 25, "아군 금광→본성")
        reach(m.redMinePos.x, m.redMinePos.y + 28, R.x, R.y - 25, "적군 금광→본성")
        for i, s in ipairs(m.blueSlots) do reach(s.x + 45, s.y, R.x - 60, R.y, "아군 슬롯" .. i .. " 출격") end
        for i, s in ipairs(m.redSlots) do reach(s.x - 45, s.y, B.x + 60, B.y, "적군 슬롯" .. i .. " 출격") end
    end
    return errs
end

return StageMaps
