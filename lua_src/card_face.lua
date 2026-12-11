-- Realm Blitz 카드 앞면 (card_face.lua) — v0.31.0
-- 매직 더 개더링식 배치: 이름줄(레벨 · 이름 · 마나) / 그림 / 유형줄(등급 별) / 능력 · 글귀 상자 / 공격·체력 상자.
-- 이 모듈은 카드 한 장을 (0,0)~(W,H)에 그리기만 한다. 위치 · 회전은 부르는 쪽이 love.graphics 변환으로 정한다.
-- 그림은 artFn(x, y, w, h)으로 받아서 그린다 (어떤 유닛 그림을 쓸지는 부르는 쪽이 정함).

local CardGrade = require("card_grade")
local UnitCatalog = require("unit_catalog")
local CardFace = {}

CardFace.W, CardFace.H = 230, 321   -- MTG 비율 63:88

local PAPER = { 0.96, 0.92, 0.82 }
local INK = { 0.16, 0.11, 0.08 }
local RAINBOW = { { 1, 0.35, 0.35 }, { 1, 0.75, 0.24 }, { 0.35, 0.82, 0.47 }, { 0.31, 0.63, 1 }, { 0.75, 0.43, 1 } }

local function txt(s, x, y, w, align, sc, col)
    love.graphics.setColor(col[1], col[2], col[3], col[4] or 1)
    love.graphics.printf(s, x, y, w / sc, align, 0, sc, sc)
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

-- c = { name, level, grade, race, cost, typeLine, desc, flavor, atk, hp, dim(마나 부족), cd(0~1 재사용 대기), sel }
-- 카드 바탕 색 = 종족 (인간 파랑 · 고블린 초록 · 해골 보라), 안쪽 테두리 · 별 = 등급
function CardFace.draw(c, artFn)
    local W, H = CardFace.W, CardFace.H
    local gi = CardGrade.info(c.grade)
    local ri = UnitCatalog.raceInfo(c.race)
    local col = ri.color
    local fh = love.graphics.getFont():getHeight()
    -- 그림자 + 바깥 테두리(짙은 갈색 얇게) + 등급색 판
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", 3, 7, W, H, 12)
    love.graphics.setColor(0.36, 0.28, 0.21)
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
    love.graphics.setColor(PAPER)
    love.graphics.rectangle("fill", 12, 12, W - 24, 30, 15)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", 12, 12, W - 24, 30, 15)
    love.graphics.setColor(0.24, 0.18, 0.13)
    love.graphics.rectangle("fill", 17, 16, 40, 22, 6)
    txt("Lv." .. tostring(c.level or 1), 17, 27 - fh * 0.6 / 2, 40, "center", 0.6, { 1, 0.93, 0.78 })
    txt(c.name or "", 62, 27 - fh * 0.82 / 2, W - 110, "left", 0.82, INK)
    -- 마나 (오른쪽 원)
    love.graphics.setColor(0.16, 0.08, 0.16)
    love.graphics.circle("fill", W - 30, 27, 15)
    love.graphics.setColor(0.80, 0.24, 0.84)
    love.graphics.circle("fill", W - 30, 27, 13)
    txt(tostring(c.cost or 0), W - 45, 27 - fh * 0.85 / 2, 30, "center", 0.85, { 1, 1, 1 })
    -- 그림
    local ax, ay, aw, ah = 16, 48, W - 32, 128
    love.graphics.setColor(0.31, 0.24, 0.17)
    love.graphics.rectangle("fill", ax - 2, ay - 2, aw + 4, ah + 4)
    love.graphics.setColor(gi.color[1] * 0.3 + 0.6, gi.color[2] * 0.3 + 0.6, gi.color[3] * 0.3 + 0.6)
    love.graphics.rectangle("fill", ax, ay, aw, ah)
    if artFn then
        artFn(ax, ay, aw, ah)
    end
    -- 유형줄 + 등급 별
    local ty = ay + ah + 5
    love.graphics.setColor(PAPER)
    love.graphics.rectangle("fill", 12, ty, W - 24, 24, 12)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.rectangle("line", 12, ty, W - 24, 24, 12)
    txt(c.typeLine or "유닛", 20, ty + 12 - fh * 0.6 / 2, W - 90, "left", 0.6, INK)
    for s = 1, gi.stars do star(W - 24 - (s - 1) * 13, ty + 12, 6) end
    -- 능력 · 글귀 상자
    local by = ty + 30
    love.graphics.setColor(PAPER)
    love.graphics.rectangle("fill", 16, by, W - 32, H - 16 - by)
    love.graphics.setColor(0.24, 0.18, 0.12)
    love.graphics.setLineWidth(1)
    love.graphics.rectangle("line", 16, by, W - 32, H - 16 - by)
    txt(c.desc or "", 22, by + 5, W - 44, "left", 0.56, INK)
    if c.flavor and c.flavor ~= "" then
        txt(c.flavor, 24, H - 58, W - 80, "left", 0.5, { 0.45, 0.36, 0.27 })
    end
    -- 공격 / 체력
    local pt = tostring(c.atk or 0) .. "/" .. tostring(c.hp or 0)
    love.graphics.setColor(0.91, 0.86, 0.77)
    love.graphics.rectangle("fill", W - 70, H - 32, 58, 24, 6)
    love.graphics.setColor(0.16, 0.12, 0.08)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", W - 70, H - 32, 58, 24, 6)
    love.graphics.setLineWidth(1)
    txt(pt, W - 70, H - 20 - fh * 0.68 / 2, 58, "center", 0.68, INK)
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
end

return CardFace
