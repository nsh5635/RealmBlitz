-- Realm Blitz 카드 앞면 (card_face.lua) — v0.31.0
-- 매직 더 개더링식 배치: 이름줄(레벨 · 이름 · 마나) / 그림 / 유형줄(등급 별) / 능력 · 글귀 상자 / 공격·체력 상자.
-- 이 모듈은 카드 한 장을 (0,0)~(W,H)에 그리기만 한다. 위치 · 회전은 부르는 쪽이 love.graphics 변환으로 정한다.
-- 그림은 artFn(x, y, w, h)으로 받아서 그린다 (어떤 유닛 그림을 쓸지는 부르는 쪽이 정함).

local CardGrade = require("card_grade")
local UnitCatalog = require("unit_catalog")
local RaceSyn = require("race_synergy")
local CardFace = {}

CardFace.W, CardFace.H = 230, 321   -- MTG 비율 63:88
CardFace.fontPath = "NanumMyeongjoExtraBold.ttf"   -- v0.37.1 카드 전용 글꼴 나눔명조 (없으면 게임 기본 글꼴)
CardFace.curl = false     -- v0.37.1 양피지 오른쪽 아래 모서리 말림 (카드마다 c.curl로도 켬 · 전투 손패는 끔)
CardFace.FONT_SIZE = 23
local fontCache = {}
local function cardFont()
    local p = CardFace.fontPath
    if not p then return nil end
    if fontCache[p] == nil then
        fontCache[p] = false
        if love.filesystem.getInfo(p) then
            local ok, f = pcall(love.graphics.newFont, p, CardFace.FONT_SIZE)
            if ok and f then
                pcall(f.setFilter, f, "linear", "linear")
                fontCache[p] = f
            end
        end
    end
    return fontCache[p] or nil
end

local PAPER = { 0.96, 0.92, 0.82 }
-- v0.37.1 낡은 양피지 질감 (c.oldPaper일 때 종이 판을 이 그림으로 그림)
local parchImgs = {}
local function parch(name)
    if parchImgs[name] == nil then
        parchImgs[name] = false
        local path = "art/ui_kit/card/parch_" .. name .. ".png"
        if love.filesystem.getInfo(path) then
            local ok, im = pcall(love.graphics.newImage, path)
            if ok and im then parchImgs[name] = im end
        end
    end
    return parchImgs[name] or nil
end
-- 종이 판: 질감 그림이 있으면 그것을, 없으면 단색
local function paperRect(old, name, x, y, w, h, r)
    local im = nil
    if old then im = parch(name) end
    if im then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(im, x, y, 0, w / im:getWidth(), h / im:getHeight())
    else
        love.graphics.setColor(PAPER)
        love.graphics.rectangle("fill", x, y, w, h, r)
    end
end
local INK = { 0.16, 0.11, 0.08 }
local RAINBOW = { { 1, 0.35, 0.35 }, { 1, 0.75, 0.24 }, { 0.35, 0.82, 0.47 }, { 0.31, 0.63, 1 }, { 0.75, 0.43, 1 } }

local function txt(s, x, y, w, align, sc, col)
    love.graphics.setColor(col[1], col[2], col[3], col[4] or 1)
    love.graphics.printf(s, x, y, w / sc, align, 0, sc, sc)
end

-- 한 줄 글씨: 칸(x~x+w) 안에 맞춰 줄이고 cy에 세로 가운데 맞춤
--   printf는 작은 배율을 최소 0.85로 키우므로(폰 가독성) 짧은 꼬리표에는 print로 정확한 크기를 씀
local function txt1(s, x, cy, w, align, sc, col)
    local f = love.graphics.getFont()
    local tw = f:getWidth(s) * sc
    if tw > w then
        sc = sc * w / tw
        tw = w
    end
    local dx = 0
    if align == "center" then dx = (w - tw) / 2 end
    if align == "right" then dx = w - tw end
    -- v0.39.0 글자 눈높이 가운데: 글꼴 높이(아래 여백 포함)의 반이 아니라 글자 윗선(ascent)의 65% 지점을 cy에 맞춤
    local top = cy - f:getAscent() * 0.65 * sc
    love.graphics.setColor(col[1], col[2], col[3], col[4] or 1)
    love.graphics.print(s, x + dx, top, 0, sc, sc)
end

local function star(cx, cy, r)
    local pts = {}
    for q = 0, 9 do
        local rr = r
        if q % 2 == 1 then rr = r * 0.45 end
        local a = ((-90 + q * 36) * math.pi / 180)
        table.insert(pts, cx + math.cos(a) * rr)
        table.insert(pts, cy + math.sin(a) * rr)
    end
    love.graphics.setColor(1, 0.83, 0.24)
    love.graphics.polygon("fill", pts)
    love.graphics.setColor(0.43, 0.27, 0.06)
    love.graphics.setLineWidth(1)
    love.graphics.polygon("line", pts)
end

-- 오른쪽 아래 모서리만 살짝 말려 올라간 종이 (모서리 끝이 접혀 뒷면이 보이는 강아지 귀 모양)
--   bg = 카드 뒤 바탕색 (잘린 모서리 자리)
local function drawCornerCurl(W, H, col, bg)
    local r = 30
    local ax, ay = W - r, H        -- 접힌 선 아래 끝
    local bx, by = W, H - r        -- 접힌 선 위 끝
    local tx, ty = W - r * 0.62, H - r * 0.62   -- 접힌 끝 (안쪽으로 말려 들어옴)
    -- 1) 잘린 모서리 자리를 바탕색으로
    love.graphics.setColor(bg[1], bg[2], bg[3])
    love.graphics.polygon("fill", ax, ay, W + 1, H + 1, bx, by)
    -- 2) 접힌 조각 그림자
    love.graphics.setColor(0, 0, 0, 0.28)
    love.graphics.polygon("fill", ax - 2, ay, bx, by - 2, tx - 5, ty - 1)
    -- 3) 접힌 조각 (안쪽 두 변은 살짝 둥글게)
    local pts = { ax, ay }
    for k = 1, 6 do
        local t = k / 6
        local x = ax + (tx - ax) * t + math.sin(t * math.pi) * 2
        local y = ay + (ty - ay) * t + math.sin(t * math.pi) * 2
        table.insert(pts, x); table.insert(pts, y)
    end
    for k = 1, 6 do
        local t = k / 6
        local x = tx + (bx - tx) * t + math.sin(t * math.pi) * 2
        local y = ty + (by - ty) * t + math.sin(t * math.pi) * 2
        table.insert(pts, x); table.insert(pts, y)
    end
    love.graphics.setColor(col[1] * 0.86, col[2] * 0.80, col[3] * 0.70)
    love.graphics.polygon("fill", pts)
    -- 접힌 선 쪽은 밝게 (말려서 빛 받는 면)
    love.graphics.setColor(1, 0.98, 0.92, 0.55)
    love.graphics.polygon("fill", ax, ay, bx, by, bx - r * 0.22, by + r * 0.10, ax + r * 0.10, ay - r * 0.22)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.setLineWidth(1.5)
    love.graphics.polygon("line", pts)
    love.graphics.setLineWidth(1)
end

-- v0.43.0 c.oneUse = 1회용 표시(빨간 리본 "1회") · c.usedUp = 이번 판에 다 씀("사용 완료" 도장)
-- c = { name, level, grade, race, cost, typeLine, desc, flavor, atk, hp, dim(마나 부족), cd(0~1 재사용 대기), sel, gradeFrame(판 색 = 등급) }
function CardFace.draw(c, artFn)
    local W, H = CardFace.W, CardFace.H
    local prevFont = love.graphics.getFont()
    local cf = cardFont()
    if cf then love.graphics.setFont(cf) end
    local gi = CardGrade.info(c.grade)
    local ri = UnitCatalog.raceInfo(c.race)
    local col = ri.color
    if c.gradeFrame then col = gi.color end   -- v0.37.1 컨셉아트처럼 판 색 = 등급 색 (전설 금 · 영웅 보라 · 희귀 주황 · 일반 파랑)
    local fh = love.graphics.getFont():getHeight()
    -- 그림자 + 바깥 테두리(짙은 갈색 얇게) + 등급색 판
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", 3, 7, W, H, 12)
    if c.gradeFrame then love.graphics.setColor(0.10, 0.08, 0.07) else love.graphics.setColor(0.36, 0.28, 0.21) end
    love.graphics.rectangle("fill", 0, 0, W, H, 12)
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.rectangle("fill", 3, 3, W - 6, H - 6, 10)
    love.graphics.setColor(1, 1, 1, 0.18)
    love.graphics.rectangle("fill", 3, 3, W - 6, H * 0.45, 10)
    -- 등급 테두리 (안쪽 선)
    love.graphics.setColor(gi.color[1], gi.color[2], gi.color[3])
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", 7, 7, W - 14, H - 14, 8)
    love.graphics.setLineWidth(1)
    if gi.rainbow then
        for k, rc in ipairs(RAINBOW) do
            love.graphics.setColor(rc[1], rc[2], rc[3])
            local y0 = 10 + (k - 1) * (H - 20) / 5
            love.graphics.rectangle("fill", 3, y0, 4, (H - 20) / 5)
            love.graphics.rectangle("fill", W - 7, y0, 4, (H - 20) / 5)
        end
    end
    -- 이름줄
    local old = c.oldPaper
    paperRect(old, "name", 12, 12, W - 24, 30, 15)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", 12, 12, W - 24, 30, 15)
    love.graphics.setColor(0.24, 0.18, 0.13)
    love.graphics.rectangle("fill", 17, 16, 40, 22, 6)
    txt1("Lv." .. tostring(c.level or 1), 19, 27, 36, "center", 0.62, { 1, 0.93, 0.78 })
    txt1(c.name or "", 62, 27, W - 110, "left", 0.82, INK)
    -- 마나 (오른쪽 원)
    love.graphics.setColor(0.16, 0.08, 0.16)
    love.graphics.circle("fill", W - 30, 27, 15)
    love.graphics.setColor(0.80, 0.24, 0.84)
    love.graphics.circle("fill", W - 30, 27, 13)
    txt1(tostring(c.cost or 0), W - 42, 27, 24, "center", 0.85, { 1, 1, 1 })
    -- 그림
    local ax, ay, aw, ah = 16, 48, W - 32, 128
    love.graphics.setColor(0.31, 0.24, 0.17)
    love.graphics.rectangle("fill", ax - 2, ay - 2, aw + 4, ah + 4)
    if c.gradeFrame then love.graphics.setColor(0.99, 0.95, 0.80) else love.graphics.setColor(gi.color[1] * 0.3 + 0.6, gi.color[2] * 0.3 + 0.6, gi.color[3] * 0.3 + 0.6) end
    love.graphics.rectangle("fill", ax, ay, aw, ah)
    if old then paperRect(old, "art", ax, ay, aw, ah, 0) end
    if artFn then
        artFn(ax, ay, aw, ah)
    end
    -- v0.41.0 전직 단계 표시: 그림 왼쪽 위 등급 띠 (일반 · 희귀 · 영웅 · 전설) + 전설은 빛줄기
    if not c.noStats and not c.dim then
        local tw = 54
        love.graphics.setColor(0.10, 0.08, 0.07, 0.85)
        love.graphics.rectangle("fill", ax + 3, ay + 3, tw + 4, 22, 6)
        love.graphics.setColor(gi.color[1], gi.color[2], gi.color[3])
        love.graphics.rectangle("fill", ax + 5, ay + 5, tw, 18, 5)
        txt1(gi.name, ax + 5, ay + 14, tw, "center", 0.55, { 1, 1, 1 })
        -- v0.43.0 종족 표시: 그림 오른쪽 위 둥근 띠 (같은 종족끼리 덱에 넣으면 특성 보너스)
        local rn = RaceSyn.def(c.race).name
        local rc = UnitCatalog.raceInfo(c.race).color
        local rw = 54
        love.graphics.setColor(0.10, 0.08, 0.07, 0.85)
        love.graphics.rectangle("fill", ax + aw - rw - 7, ay + 3, rw + 4, 22, 11)
        love.graphics.setColor(rc[1], rc[2], rc[3])
        love.graphics.rectangle("fill", ax + aw - rw - 5, ay + 5, rw, 18, 9)
        txt1(rn, ax + aw - rw - 5, ay + 14, rw, "center", 0.55, { 1, 1, 1 })
        if gi.rainbow then
            local tt = love.timer.getTime()
            local sx = ax + ((tt * 0.5) % 1.6) * aw - aw * 0.3
            if sx - 40 >= ax and sx + 26 <= ax + aw then
                love.graphics.setColor(1, 1, 0.9, 0.22)
                love.graphics.polygon("fill", sx, ay, sx + 26, ay, sx - 14, ay + ah, sx - 40, ay + ah)
            end
        end
    end
    -- v0.43.0 1회용 카드(마법 · 방어탑 · 우두머리): 그림 아래 가운데 빨간 리본 · 다 쓰면 "사용 완료" 도장
    if c.oneUse then
        local rw2 = 70
        local rx = ax + aw / 2 - rw2 / 2
        local ry = ay + ah - 26
        love.graphics.setColor(0.10, 0.04, 0.04, 0.85)
        love.graphics.rectangle("fill", rx - 2, ry - 2, rw2 + 4, 24, 6)
        love.graphics.setColor(0.86, 0.18, 0.16)
        love.graphics.rectangle("fill", rx, ry, rw2, 20, 5)
        txt1("1회용", rx, ry + 10, rw2, "center", 0.55, { 1, 0.95, 0.8 })
    end
    if c.usedUp then
        love.graphics.setColor(0.05, 0.04, 0.06, 0.55)
        love.graphics.rectangle("fill", ax, ay, aw, ah)
        love.graphics.push()
        love.graphics.translate(ax + aw / 2, ay + ah / 2)
        love.graphics.rotate(-0.25)
        love.graphics.setLineWidth(4)
        love.graphics.setColor(0.9, 0.2, 0.18)
        love.graphics.rectangle("line", -70, -22, 140, 44, 8)
        love.graphics.setLineWidth(1)
        txt1("사용 완료", -70, 0, 140, "center", 0.9, { 1, 0.35, 0.3 })
        love.graphics.pop()
    end
    -- 유형줄 + 등급 별
    local ty = ay + ah + 5
    paperRect(old, "type", 12, ty, W - 24, 24, 12)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.rectangle("line", 12, ty, W - 24, 24, 12)
    txt1(c.typeLine or "유닛", 20, ty + 12, W - 30 - gi.stars * 13 - 14, "left", 0.66, INK)
    for s = 1, gi.stars do star(W - 24 - (s - 1) * 13, ty + 12, 6) end
    -- 능력 · 글귀 상자
    local by = ty + 30
    paperRect(old, "desc", 16, by, W - 32, H - 16 - by, 0)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", 16, by, W - 32, H - 16 - by)
    txt(c.desc or "", 22, by + 5, W - 44, "left", 0.56, INK)
    if c.flavor and c.flavor ~= "" then
        txt(c.flavor, 24, H - 58, W - 80, "left", 0.5, { 0.45, 0.36, 0.27 })
    end
    if not c.noStats then   -- v0.40.0 스킬 · 건물 카드는 공격/체력 칸 없음
        -- 공격 / 체력
        local pt = tostring(c.atk or 0) .. "/" .. tostring(c.hp or 0)
        local px = W - 70
        if CardFace.curl or c.curl then px = W - 100 end   -- 말린 모서리에 가리지 않게
        if old and parch("pt") then
            paperRect(old, "pt", px, H - 32, 58, 24, 6)
        else
            love.graphics.setColor(0.91, 0.86, 0.77)
            love.graphics.rectangle("fill", px, H - 32, 58, 24, 6)
        end
        love.graphics.setColor(0.16, 0.12, 0.08)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", px, H - 32, 58, 24, 6)
        love.graphics.setLineWidth(1)
        txt1(pt, px + 4, H - 20, 50, "center", 0.68, INK)
    end
    -- 양피지 오른쪽 아래 모서리만 살짝 말림
    local curl = CardFace.curl or c.curl
    local curlCol = PAPER
    if old then curlCol = { 0.86, 0.76, 0.58 } end
    if curl then drawCornerCurl(W, H, curlCol, c.bg or { 0.13, 0.19, 0.35 }) end
    -- 마나 부족 · 재사용 대기
    if c.dim then
        love.graphics.setColor(0.05, 0.04, 0.10, 0.45)
        love.graphics.rectangle("fill", 0, 0, W, H, 12)
    end
    if c.cd and c.cd > 0 then
        love.graphics.setColor(0.05, 0.04, 0.10, 0.55)
        love.graphics.rectangle("fill", 0, H * (1 - c.cd), W, H * c.cd, 12)
    end
    if c.sel then
        love.graphics.setColor(1, 0.92, 0.45)
        love.graphics.setLineWidth(4)
        love.graphics.rectangle("line", -3, -3, W + 6, H + 6, 14)
        love.graphics.setLineWidth(1)
    end
    if cf then love.graphics.setFont(prevFont) end
end

return CardFace
