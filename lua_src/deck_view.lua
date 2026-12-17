-- Deckhold 내 전투 덱 창 (deck_view.lua) — v0.36.1
-- 로비 전투 띠 왼쪽 [덱]을 누르면 열린다. 지금 전투 덱 8장을 크게 보여 주고
-- 평균 마나 · [덱 편집](컬렉션의 덱 화면으로) · 닫기.
-- 그리기 도구(상자 · 글씨 · 그림)는 LobbyHud 것을 같이 쓴다. 자료는 main이 ctx로 넘긴다.
-- ctx: deck = { {id, name, art, lv, grade, cost} ... }, avgMana, account
-- v0.37.2 카드는 컬렉션과 같은 양피지 카드(ArmyUI.drawDeckCard) · 한 줄 3장

local LobbyHud = require("lobby_hud")
local ArmyUI = require("army_ui")
local BattleDeck = require("battle_deck")
local CardFace = require("card_face")
local TeamArt = require("team_art")
local SFX = require("sfx")
local RaceSyn = require("race_synergy")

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
    -- v0.40.0 덱 12장: 유닛 8장(한 줄 4장 · 두 줄) + 스킬 2장 · 건물 2장(셋째 줄)
    local cw = 150
    local ch = math.floor(cw * ArmyUI.CARD_ASPECT)
    local gx, gy = (P.w - 4 * cw) / 5, 16
    local y0 = P.y + HEAD + 20
    local deck = ctx.deck or {}
    for i = 1, 8 do
        local row = math.floor((i - 1) / 4)
        local colI = (i - 1) % 4
        local cx = P.x + gx + colI * (cw + gx)
        local cy = y0 + row * (ch + gy)
        local c = deck[i]
        if c and c.id and ctx.account then
            ArmyUI.drawDeckCard(ctx.account, c.id, cx, cy, cw, PAPER)
        else
            box(cx, cy, cw, ch, 14, { 0.88, 0.78, 0.6 }, { 0.6, 0.42, 0.24 }, 3)
            text("빈 칸", cx, cy + ch / 2 - 12, cw, "center", 0.9, { 0.6, 0.42, 0.24 }, false)
        end
    end
    -- 스킬 · 건물 줄 제목
    local sy = y0 + 2 * (ch + gy) + 6
    text("마법 3장(1회용) · 방어탑 1장  (마법 카드를 누르면 바뀝니다)", P.x + 24, sy, P.w - 48, "center", 0.78, { 0.45, 0.3, 0.16 }, false)
    sy = sy + 30
    DeckView.specialRects = {}
    local acc = ctx.account
    DeckView.acc = acc
    if acc then BattleDeck.ensure(acc) end
    local list = {}
    for i = 1, BattleDeck.SKILL_SLOTS do
        local k = ""
        if acc and acc.skillCards[i] then k = acc.skillCards[i] end
        table.insert(list, { kind = "skill", slot = i, key = k })
    end
    for i, k in ipairs((acc and acc.bldCards) or {}) do table.insert(list, { kind = "bld", slot = i, key = k }) end
    for n, it in ipairs(list) do
        local cx = P.x + gx + (n - 1) * (cw + gx)
        local r = { x = cx, y = sy, w = cw, h = ch, it = it }
        table.insert(DeckView.specialRects, r)
        if it.key == "" then
            box(cx, sy, cw, ch, 14, { 0.88, 0.78, 0.6 }, { 0.6, 0.42, 0.24 }, 3)
            text("빈 스킬 칸\n(눌러서 고르기)", cx, sy + ch / 2 - 24, cw, "center", 0.8, { 0.6, 0.42, 0.24 }, false)
        else
            local id = BattleDeck.bldId(it.key)
            if it.kind == "skill" then id = BattleDeck.skillId(it.key) end
            DeckView.drawSpecial(id, cx, sy, cw)
        end
    end
    -- 평균 마나 · 덱 완성 여부
    local my = sy + ch + 18
    box(P.x + 26, my, P.w - 52, 64, 22, DARKW, INK, 4)
    col({ 0.66, 0.36, 0.92 }); love.graphics.circle("fill", P.x + 70, my + 32, 20)
    local nUnits = 0
    for i = 1, 8 do if deck[i] and deck[i].id then nUnits = nUnits + 1 end end
    local done = acc and BattleDeck.isComplete(acc, nUnits)
    local msg = "덱 완성 · 평균 마나 " .. (ctx.avgMana or "0")
    if not done then msg = "덱 미완성 · " .. ((acc and BattleDeck.missingText(acc, nUnits)) or "") end
    local mc = PAPER
    if not done then mc = { 1.0, 0.55, 0.45 } end
    LobbyHud.textMid(msg, P.x + 104, my + 32, P.w - 140, "left", 1.0, mc, false)
    -- v0.43.0 종족 시너지: 덱 유닛 8장 중 같은 종족 장수 → 특성 단계 (많은 종족 2개까지)
    local ids = {}
    for i = 1, 8 do if deck[i] and deck[i].id then table.insert(ids, deck[i].id) end end
    local prog = RaceSyn.progress(ids)
    local sy2 = my + 72
    for k = 1, math.min(2, #prog) do
        local pr = prog[k]
        local d = RaceSyn.def(pr.race)
        local on = pr.lv > 0
        local bg = { 0.20, 0.16, 0.12, 0.85 }
        if on then bg = { 0.13, 0.30, 0.18, 0.92 } end
        box(P.x + 26, sy2, P.w - 52, 34, 14, bg, INK, 2)
        -- 3 · 5 · 8 칸 표시
        for j, need in ipairs(RaceSyn.STEPS) do
            if pr.n >= need then col({ 1.0, 0.84, 0.37 }) else col({ 0.45, 0.40, 0.35 }) end
            love.graphics.circle("fill", P.x + 46 + (j - 1) * 18, sy2 + 17, 6)
        end
        local mc2 = { 0.85, 0.80, 0.72 }
        if on then mc2 = { 1.0, 0.95, 0.75 } end
        LobbyHud.textMid(RaceSyn.describe(pr.race, pr.n), P.x + 110, sy2 + 17, P.w - 150, "left", 0.72, mc2, false)
        sy2 = sy2 + 40
    end
    -- 덱 편집
    box(EDIT.x, EDIT.y + 6, EDIT.w, EDIT.h, 22, { 0.36, 0.56, 0.16 }, INK, 4)
    box(EDIT.x, EDIT.y, EDIT.w, EDIT.h - 6, 22, { 0.55, 0.78, 0.25 }, INK, 4)
    text("덱 편집", EDIT.x, EDIT.y + 18, EDIT.w, "center", 1.4)
    love.graphics.pop()
    love.graphics.setColor(1, 1, 1)
end

-- v0.40.0 스킬 · 건물 카드 (CardFace 카드 앞면을 cw 폭으로)
function DeckView.drawSpecial(id, x, y, w)
    local k = w / CardFace.W
    local c = { name = BattleDeck.nameOf(id), level = 1, grade = 1, cost = BattleDeck.costOf(id), typeLine = BattleDeck.typeLine(id),
        desc = BattleDeck.descOf(id), race = "human", noStats = true }
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.scale(k, k)
    CardFace.draw(c, function(ax, ay, aw, ah)
        local im = TeamArt.cardArtImage(id, 1)
        if im then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(im, ax, ay, 0, aw / im:getWidth(), ah / im:getHeight())
        end
    end)
    love.graphics.pop()
end

-- v0.40.0 스킬 칸을 누르면 다른 칸에 없는 다음 스킬로 바뀜
local function nextSkill(acc, slot)
    local cur = acc.skillCards[slot] or ""
    local other = acc.skillCards[3 - slot] or ""
    local order = BattleDeck.SKILL_ORDER
    local start = 0
    for i, k in ipairs(order) do if k == cur then start = i end end
    for step = 1, #order do
        local k = order[(start + step - 1) % #order + 1]
        if k ~= other then return k end
    end
    return cur
end
function DeckView.tapSpecial(acc, x, y)
    for _, r in ipairs(DeckView.specialRects or {}) do
        if inRect(r, x, y) and r.it.kind == "skill" then
            local k = nextSkill(acc, r.it.slot)
            BattleDeck.putSkill(acc, r.it.slot, k)
            SFX.play("click")
            return true
        end
    end
    return false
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
    if DeckView.acc and DeckView.tapSpecial(DeckView.acc, x, y) then return "changed" end   -- v0.40.0 스킬 바꾸기
    if not inRect(P, x, y) then DeckView.close(); return "close" end
    return nil
end

return DeckView
