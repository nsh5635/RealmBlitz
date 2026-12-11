-- Deckhold 내 전투 덱 창 (deck_view.lua) — v0.36.1
-- 로비 전투 띠 왼쪽 [덱]을 누르면 열린다. 지금 전투 덱 8장을 크게 보여 주고
-- 평균 마나 · [덱 편집](컬렉션의 덱 화면으로) · 닫기.
-- 그리기 도구(상자 · 글씨 · 그림)는 LobbyHud 것을 같이 쓴다. 자료는 main이 ctx로 넘긴다.
-- ctx: deck = { {name, art, lv, grade, cost} ... }, avgMana

local LobbyHud = require("lobby_hud")

local DeckView = {}

local P = { x = 24, y = 170, w = 672, h = 940 }
local HEAD = 84
local CLOSE = { x = P.x + P.w - 74, y = P.y + 14, w = 58, h = 56 }
local EDIT = { x = P.x + P.w / 2 - 150, y = P.y + P.h - 104, w = 300, h = 80 }
local INK = { 0.23, 0.14, 0.09 }
local PAPER = { 0.98, 0.89, 0.71 }
local WOOD = { 0.20, 0.32, 0.56 }
local DARKW = { 0.08, 0.11, 0.21 }
local GOLD = { 1.0, 0.84, 0.37 }

DeckView.open_ = false
DeckView.openT = 0
DeckView.press = nil

local box, text = LobbyHud.box, LobbyHud.text
local function col(c, a) love.graphics.setColor(c[1], c[2], c[3], a or 1) end

function DeckView.isOpen() return DeckView.open_ end
function DeckView.open(t)
    DeckView.open_ = true
    DeckView.openT = t or 0
end
function DeckView.close() DeckView.open_ = false; DeckView.press = nil end

local function inRect(r, x, y) return x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h end

local function drawCard(c, x, y, w, h)
    -- 금테 카드
    col({ 0, 0, 0 }, 0.3); love.graphics.rectangle("fill", x, y + 6, w, h, 16, 16)
    box(x, y, w, h, 16, { 0.85, 0.58, 0.16 }, INK, 4)
    box(x + 4, y + 4, w - 8, h - 14, 13, GOLD, GOLD, 1)
    local aw, ah = w - 20, h - 74
    box(x + 10, y + 10, aw, ah, 10, { 0.24, 0.44, 0.71 }, INK, 3)
    local im = c.art and LobbyHud.img(c.art)
    if im then
        love.graphics.stencil(function() love.graphics.rectangle("fill", x + 12, y + 12, aw - 4, ah - 4, 8, 8) end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        love.graphics.setColor(1, 1, 1)
        local s = (ah - 4) / im:getHeight()
        love.graphics.draw(im, x + w / 2, y + 10 + ah / 2, 0, s, s, im:getWidth() / 2, im:getHeight() / 2)
        love.graphics.setStencilTest()
    end
    -- 이름 · 레벨 · 별
    text(c.name or "", x, y + ah + 14, w, "center", 0.9, { 0.23, 0.14, 0.09 }, false)
    box(x + 10, y + h - 40, w - 20, 28, 8, DARKW, INK, 2)
    text("Lv " .. tostring(c.lv or 1), x + 16, y + h - 37, w - 30, "left", 0.72, PAPER, false)
    local stars = ""
    for k = 1, 4 do
        if k <= (c.grade or 1) then stars = stars .. "★" else stars = stars .. "☆" end
    end
    text(stars, x + 16, y + h - 35, w - 32, "right", 0.6, GOLD, false)
    -- 마나 방울
    if c.cost then
        col(INK); love.graphics.circle("fill", x + w - 8, y + 8, 22)
        col({ 0.66, 0.36, 0.92 }); love.graphics.circle("fill", x + w - 8, y + 8, 18)
        col({ 0.85, 0.65, 1 }); love.graphics.circle("fill", x + w - 13, y + 2, 6)
        text(tostring(c.cost), x + w - 30, y - 4, 44, "center", 1.0)
    end
end

function DeckView.draw(ctx, t)
    if not DeckView.open_ then return end
    local k = math.min(1, ((t or 0) - DeckView.openT) / 0.25)
    love.graphics.setColor(0.08, 0.04, 0.02, 0.72 * k)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    love.graphics.push()
    love.graphics.translate(0, (1 - k) * 60)
    box(P.x, P.y, P.w, P.h, 30, PAPER, INK, 6)
    box(P.x, P.y, P.w, HEAD, 30, WOOD, INK, 6)
    text("내 전투 덱", P.x + 30, P.y + 22, 300, "left", 1.4, PAPER, false)
    box(CLOSE.x, CLOSE.y, CLOSE.w, CLOSE.h, 14, { 0.88, 0.33, 0.24 }, INK, 4)
    love.graphics.setLineWidth(7); col({ 1, 1, 1 })
    love.graphics.line(CLOSE.x + 18, CLOSE.y + 16, CLOSE.x + 40, CLOSE.y + 38)
    love.graphics.line(CLOSE.x + 40, CLOSE.y + 16, CLOSE.x + 18, CLOSE.y + 38)
    love.graphics.setLineWidth(1)
    -- 카드 8장 (4 × 2)
    local x0, y0 = P.x + 26, P.y + HEAD + 40
    local cw, ch, gap = 146, 250, 12
    local deck = ctx.deck or {}
    for i = 1, 8 do
        local cx = x0 + ((i - 1) % 4) * (cw + gap)
        local cy = y0 + math.floor((i - 1) / 4) * (ch + 26)
        local c = deck[i]
        if c then
            drawCard(c, cx, cy, cw, ch)
        else
            box(cx, cy, cw, ch, 16, { 0.88, 0.78, 0.6 }, { 0.6, 0.42, 0.24 }, 3)
            text("빈 칸", cx, cy + ch / 2 - 12, cw, "center", 0.9, { 0.6, 0.42, 0.24 }, false)
        end
    end
    -- 평균 마나
    local my = y0 + 2 * (ch + 26) + 6
    box(P.x + 26, my, P.w - 52, 70, 22, DARKW, INK, 4)
    col({ 0.66, 0.36, 0.92 }); love.graphics.circle("fill", P.x + 70, my + 35, 20)
    text("평균 마나 " .. (ctx.avgMana or "0") .. "   ·   카드 " .. tostring(#deck) .. " / 8", P.x + 104, my + 20, P.w - 140, "left", 1.05, PAPER, false)
    -- 덱 편집
    box(EDIT.x, EDIT.y + 6, EDIT.w, EDIT.h, 22, { 0.36, 0.56, 0.16 }, INK, 4)
    box(EDIT.x, EDIT.y, EDIT.w, EDIT.h - 6, 22, { 0.55, 0.78, 0.25 }, INK, 4)
    text("덱 편집", EDIT.x, EDIT.y + 18, EDIT.w, "center", 1.4)
    love.graphics.pop()
    love.graphics.setColor(1, 1, 1)
end

function DeckView.mousepressed(x, y)
    DeckView.press = { x = x, y = y }
    return true
end

-- 반환: "close" · "edit" · nil
function DeckView.mousereleased(x, y)
    local p = DeckView.press
    DeckView.press = nil
    if not p then return nil end
    if inRect(CLOSE, x, y) then DeckView.close(); return "close" end
    if inRect(EDIT, x, y) then DeckView.close(); return "edit" end
    if not inRect(P, x, y) then DeckView.close(); return "close" end
    return nil
end

return DeckView
