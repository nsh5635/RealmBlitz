-- Deckhold 내 전투 덱 창 (deck_view.lua) — v0.36.1
-- 로비 전투 띠 왼쪽 [덱]을 누르면 열린다. 지금 전투 덱 8장을 크게 보여 주고
-- 평균 마나 · [덱 편집](컬렉션의 덱 화면으로) · 닫기.
-- 그리기 도구(상자 · 글씨 · 그림)는 LobbyHud 것을 같이 쓴다. 자료는 main이 ctx로 넘긴다.
-- ctx: deck = { {id, name, art, lv, grade, cost} ... }, avgMana, account
-- v0.37.2 카드는 컬렉션과 같은 양피지 카드(ArmyUI.drawDeckCard) · 한 줄 3장

local LobbyHud = require("lobby_hud")
local ArmyUI = require("army_ui")

local DeckView = {}

local P = { x = 24, y = 96, w = 672, h = 1119 }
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
    -- 카드 8장 (한 줄 3장 · 양피지 카드)
    local cw = 184
    local ch = math.floor(cw * ArmyUI.CARD_ASPECT)
    local gx, gy = (P.w - 3 * cw) / 4, 18
    local y0 = P.y + HEAD + 24
    local deck = ctx.deck or {}
    for i = 1, 8 do
        local row = math.floor((i - 1) / 3)
        local colI = (i - 1) % 3
        local cx = P.x + gx + colI * (cw + gx)
        if row == 2 then cx = P.x + (P.w - (2 * cw + gx)) / 2 + colI * (cw + gx) end   -- 마지막 줄 2장은 가운데
        local cy = y0 + row * (ch + gy)
        local c = deck[i]
        if c and c.id and ctx.account then
            ArmyUI.drawDeckCard(ctx.account, c.id, cx, cy, cw, PAPER)
        else
            box(cx, cy, cw, ch, 14, { 0.88, 0.78, 0.6 }, { 0.6, 0.42, 0.24 }, 3)
            text("빈 칸", cx, cy + ch / 2 - 12, cw, "center", 0.9, { 0.6, 0.42, 0.24 }, false)
        end
    end
    -- 평균 마나
    local my = y0 + 3 * ch + 2 * gy + 18
    box(P.x + 26, my, P.w - 52, 64, 22, DARKW, INK, 4)
    col({ 0.66, 0.36, 0.92 }); love.graphics.circle("fill", P.x + 70, my + 32, 20)
    text("평균 마나 " .. (ctx.avgMana or "0") .. "   ·   카드 " .. tostring(#deck) .. " / 8", P.x + 104, my + 17, P.w - 140, "left", 1.05, PAPER, false)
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
