-- Realm Blitz UI 스킨 (ui_skin.lua)
-- Tiny Swords (Free Pack) UI Elements로 패널·버튼·리본·막대·아이콘을 그립니다.
-- 9조각 시트: 320px 시트는 64px 조각이 [0,128,256] 위치, 448px 시트는 [0,192,320] 위치(모서리 128 · 가운데 64).
-- 에셋이 없으면 UISkin.ready = false → main.lua의 기존 도형 그리기를 그대로 사용합니다.

local UISkin = {}
UISkin.ready = false

local UIP = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/UI Elements/UI Elements/"

local function img(path)
    if not love.filesystem.getInfo(path) then return nil end
    local ok, i = pcall(love.graphics.newImage, path)
    if ok then i:setFilter("nearest", "nearest"); return i end
end

-- 9조각 정의: bands = {{x, w}, {x, w}, {x, w}} (가로·세로 같음), pad = 조각 안 투명 여백(원본 px)
local function nine(path, big, pad)
    local i = img(UIP .. path)
    if not i then return nil end
    local W, H = i:getDimensions()
    local b = big and { { 0, 128 }, { 192, 64 }, { 320, 128 } } or { { 0, 64 }, { 128, 64 }, { 256, 64 } }
    local q = {}
    for r = 1, 3 do
        q[r] = {}
        for c = 1, 3 do q[r][c] = love.graphics.newQuad(b[c][1], b[r][1], b[c][2], b[r][2], W, H) end
    end
    return { img = i, q = q, band = b, pad = pad or 0 }
end

function UISkin.load()
    UISkin.sheets = {
        btnBlue = nine("Buttons/BigBlueButton_Regular.png", false, 20),
        btnBluePress = nine("Buttons/BigBlueButton_Pressed.png", false, 20),
        btnRed = nine("Buttons/BigRedButton_Regular.png", false, 20),
        btnRedPress = nine("Buttons/BigRedButton_Pressed.png", false, 20),
        paper = nine("Papers/RegularPaper.png", false, 14),        -- 밝은 종이 (금색 계열 버튼)
        dark = nine("Papers/SpecialPaper.png", false, 14),         -- 어두운 종이 + 금색 모서리 (기본 패널)
        wood = nine("Wood Table/WoodTable.png", true, 44),         -- 나무 탁자 (HUD 바)
        scroll = nine("Banners/Banner.png", true, 40),             -- 두루마리 (결과·설정 창)
    }
    UISkin.ribbonBig = img(UIP .. "Ribbons/BigRibbons.png")      -- 5색 x 128px 줄 (파랑·빨강·노랑·보라·회색)
    UISkin.ribbonSmallImg = img(UIP .. "Ribbons/SmallRibbons.png")  -- 10줄 x 64px (색마다 갈래형·둥근형)
    UISkin.barBig = img(UIP .. "Bars/BigBar_Base.png")
    UISkin.barSmall = img(UIP .. "Bars/SmallBar_Base.png")
    UISkin.icons = {}
    for i = 1, 12 do UISkin.icons[i] = img(UIP .. string.format("Icons/Icon_%02d.png", i)) end
    -- 아이콘 이름 (Icon_01 망치 · 02 나무 · 03 금화 · 04 고기 · 05 검 · 06 방패 · 07 위 화살표 · 08 뒤로 · 09 X · 10 톱니 · 11 정보 · 12 음표)
    UISkin.ICON = { hammer = 1, wood = 2, gold = 3, meat = 4, sword = 5, shield = 6, up = 7, back = 8, close = 9, gear = 10, info = 11, music = 12 }
    UISkin.ready = UISkin.sheets.btnBlue ~= nil and UISkin.sheets.dark ~= nil
    return UISkin.ready
end

-- 9조각 그리기. k = 모서리 배율(원본 대비), 투명 여백만큼 바깥으로 넓혀 실제 그림이 (x,y,w,h)에 맞게
function UISkin.nine(s, x, y, w, h, k)
    if not s then return false end
    k = k or 0.5
    local p = s.pad * k
    x, y, w, h = x - p, y - p, w + p * 2, h + p * 2
    local b = s.band
    local cl, cr, ct, cb = b[1][2] * k, b[3][2] * k, b[1][2] * k, b[3][2] * k
    local fx = math.min(1, w / (cl + cr)); cl, cr = cl * fx, cr * fx
    local fy = math.min(1, h / (ct + cb)); ct, cb = ct * fy, cb * fy
    local mw, mh = math.max(0, w - cl - cr), math.max(0, h - ct - cb)
    local xs = { x, x + cl, x + cl + mw }
    local ys = { y, y + ct, y + ct + mh }
    local ws = { cl, mw, cr }
    local hs = { ct, mh, cb }
    for r = 1, 3 do
        for c = 1, 3 do
            if ws[c] > 0 and hs[r] > 0 then
                love.graphics.draw(s.img, s.q[r][c], xs[c], ys[r], 0, ws[c] / b[c][2], hs[r] / b[r][2])
            end
        end
    end
    return true
end

-- 색 → 리본 색 번호 (1 파랑 · 2 빨강 · 3 노랑 · 4 보라 · 5 회색)
function UISkin.colorIndex(c)
    if not c then return 1 end
    local r, g, bl = c[1], c[2], c[3]
    local mx, mn = math.max(r, g, bl), math.min(r, g, bl)
    if mx - mn < 0.12 then return 5 end
    if r > 0.75 and g > 0.6 and bl < 0.5 then return 3 end
    if r >= g and r >= bl then return (bl > 0.6) and 4 or 2 end
    if bl >= r and bl >= g then return (r > 0.55) and 4 or 1 end
    return 1   -- 초록 계열 → 파랑 리본
end

-- 큰 리본 (가로 폭 w, 세로 h) — 제목용
function UISkin.ribbon(x, y, w, h, colorIdx)
    local im = UISkin.ribbonBig
    if not im then return false end
    local W, H = im:getDimensions()
    local row = ((colorIdx or 1) - 1) * 128
    local k = h / 128
    local endW = 128 * k
    if w < endW * 2 then k = w / 256; endW = 128 * k end
    local mid = w - endW * 2
    love.graphics.draw(im, love.graphics.newQuad(0, row, 128, 128, W, H), x, y, 0, k, k)
    if mid > 0 then love.graphics.draw(im, love.graphics.newQuad(192, row, 64, 128, W, H), x + endW, y, 0, mid / 64, k) end
    love.graphics.draw(im, love.graphics.newQuad(320, row, 128, 128, W, H), x + endW + mid, y, 0, k, k)
    return true
end

-- 작은 리본 (카드 머리띠) — rounded = 둥근형
function UISkin.ribbonSmall(x, y, w, h, colorIdx, rounded)
    local im = UISkin.ribbonSmallImg
    if not im then return false end
    local W, H = im:getDimensions()
    local row = (((colorIdx or 1) - 1) * 2 + (rounded and 1 or 0)) * 64
    local k = h / 64
    local endW = 64 * k
    local mid = math.max(0, w - endW * 2)
    love.graphics.draw(im, love.graphics.newQuad(0, row, 64, 64, W, H), x, y, 0, k, k)
    if mid > 0 then love.graphics.draw(im, love.graphics.newQuad(128, row, 64, 64, W, H), x + endW, y, 0, mid / 64, k) end
    love.graphics.draw(im, love.graphics.newQuad(256, row, 64, 64, W, H), x + endW + mid, y, 0, k, k)
    return true
end

-- 막대: 나무 테두리(에셋) + 안쪽 색 채움. ratio 0~1, rgb = 채움 색
-- v0.15: 게이지 막대 — 나무 틀 없이 깔끔한 둥근 막대 (어두운 바탕 + 팀 색 채움 + 윗부분 밝은 줄)
function UISkin.bar(x, y, w, h, ratio, rgb, small)
    local bh = math.max(10, h * 0.5)
    local by = y + (h - bh) / 2
    local rad = bh / 2
    local r = math.max(0, math.min(1, ratio))
    love.graphics.setColor(0.08, 0.10, 0.17, 0.9)
    love.graphics.rectangle("fill", x - 2, by - 2, w + 4, bh + 4, rad + 2)
    love.graphics.setColor(0.18, 0.20, 0.29, 1)
    love.graphics.rectangle("fill", x, by, w, bh, rad)
    if r > 0 then
        local fw = math.max(bh, w * r)
        love.graphics.setColor(rgb[1] * 0.72, rgb[2] * 0.72, rgb[3] * 0.72, 1)
        love.graphics.rectangle("fill", x, by, fw, bh, rad)
        love.graphics.setColor(rgb[1], rgb[2], rgb[3], 1)
        love.graphics.rectangle("fill", x, by, fw, bh * 0.62, rad)
        love.graphics.setColor(1, 1, 1, 0.35)
        love.graphics.rectangle("fill", x + rad * 0.6, by + bh * 0.14, math.max(0, fw - rad * 1.2), math.max(1, bh * 0.16), 2)
    end
    love.graphics.setColor(1, 1, 1, 1)
    return true
end

function UISkin.icon(name, x, y, size)
    local im = UISkin.icons and UISkin.icons[UISkin.ICON[name] or name]
    if not im then return false end
    love.graphics.draw(im, x, y, 0, size / im:getWidth(), size / im:getHeight())
    return true
end

-- 버튼 배경색으로 스킨 고르기: 빨강 → 빨간 버튼 · 금색/노랑 → 밝은 종이 · 그 외 → 파란 버튼
function UISkin.buttonKind(bg)
    local r, g, b = bg[1], bg[2], bg[3]
    if r > 0.55 and g < 0.45 and b < 0.45 then return "red" end
    if r > 0.75 and g > 0.5 and b < 0.35 then return "paper" end
    return "blue"
end

return UISkin
