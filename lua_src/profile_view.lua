-- Realm Blitz 프로필 창 (profile_view.lua) — v0.35.0 새 UI
-- 로비의 배지(이름 띠)를 누르면 열린다. 위아래로 끌어서 스크롤.
-- 배지 배너 · 아바타 · 이름 · ID · 레벨 / 길드 / 승리 · 연승 / 트로피 · 아레나 / 전투 덱 8장 / 전투 기록 / 곧 열리는 모드
-- 그리기 도구(상자 · 글씨 · 배너 · 문장)는 LobbyHud 것을 같이 쓴다. 자료는 main이 ctx로 넘긴다.

local LobbyHud = require("lobby_hud")
local BadgeArt = require("badge_art")

local ProfileView = {}

local P = { x = 22, y = 118, w = 676, h = 1072 }   -- 창
local HEAD = 78                                     -- 머리(나무 띠) 높이
local VIEW_Y = P.y + HEAD                           -- 스크롤 영역 시작
local VIEW_H = P.h - HEAD
local CONTENT_H = 1870
local INK = { 0.23, 0.14, 0.09 }
local PAPER = { 0.98, 0.89, 0.71 }
local WOOD = { 0.42, 0.25, 0.14 }
local DARKW = { 0.17, 0.09, 0.05 }
local GOLD = { 1.0, 0.84, 0.37 }
local CLOSE = { x = P.x + P.w - 74, y = P.y + 12, w = 58, h = 56 }

ProfileView.open_ = false
ProfileView.scroll = 0
ProfileView.press = nil
ProfileView.openT = 0
ProfileView.picking = false     -- v0.36.1 배지 고르기 창
ProfileView.pickedId = nil
ProfileView.curBadge = nil

-- 배지 고르기 창 배치 (2열 × 5줄)
local PK = { x = 36, y = 150, w = 648, h = 1000 }
local function pickCell(i)
    local c = (i - 1) % 2
    local r = math.floor((i - 1) / 2)
    return PK.x + 24 + c * 306, PK.y + 96 + r * 178, 294, 166
end

function ProfileView.isOpen() return ProfileView.open_ end
function ProfileView.open(t)
    ProfileView.open_ = true
    ProfileView.scroll = 0
    ProfileView.openT = t or 0
end
function ProfileView.close() ProfileView.open_ = false; ProfileView.press = nil; ProfileView.picking = false end

local box, text = LobbyHud.box, LobbyHud.text
local function col(c, a) love.graphics.setColor(c[1], c[2], c[3], a or 1) end

local function sectionTitle(title, y)
    col({ 0.79, 0.49, 0.09 })
    love.graphics.rectangle("fill", P.x + 40, y + 22, P.w - 80, 6, 3, 3)
    local f = love.graphics.getFont()
    local w = f:getWidth(title) * 1.1 + 48
    box(P.x + P.w / 2 - w / 2, y, w, 50, 18, WOOD, INK, 4)
    text(title, P.x + P.w / 2 - w / 2, y + 9, w, "center", 1.1, GOLD)
end

local function statTile(x, y, w, label, value, vc)
    box(x, y, w, 96, 18, WOOD, INK, 4)
    text(label, x, y + 8, w, "center", 0.9, PAPER, false)
    text(value, x, y + 40, w, "center", 1.6, vc or GOLD)
end

-- ctx: name, idText, level, wins, streak, vp, maxVp, arena, deck = { {name, art, lv, grade} ×8 }, avgMana, found, total, fav, perfect, chests
local function drawContent(ctx, oy)
    local x0 = P.x + 34
    local cw = P.w - 68
    -- 배지 배너 + 꾸미기 붓
    BadgeArt.draw(ctx.badgeId, x0 + (cw - 92 - 452) / 2, oy + 12, 452)
    box(x0 + cw - 72, oy + 46, 72, 72, 18, { 0.97, 0.65, 0.19 }, INK, 4)
    col({ 0.79, 0.58, 0.31 }); love.graphics.polygon("fill", x0 + cw - 22, oy + 58, x0 + cw - 12, oy + 68, x0 + cw - 40, oy + 96, x0 + cw - 50, oy + 86)
    col({ 0.42, 0.75, 0.23 }); love.graphics.circle("fill", x0 + cw - 52, oy + 98, 10)
    text("배지: " .. BadgeArt.nameOf(ctx.badgeId) .. "  (연필을 눌러 바꾸기)", x0, oy + 176, cw, "center", 0.8, { 0.54, 0.35, 0.17 }, false)

    -- 아바타 · 이름 · ID · 레벨
    local ay = oy + 206
    col({ 0.24, 0.44, 0.71 }); love.graphics.circle("fill", x0 + 56, ay + 56, 56)
    if ctx.drawAvatar then ctx.drawAvatar(x0 + 8, ay + 8, 96) end
    love.graphics.setLineWidth(5); col(INK); love.graphics.circle("line", x0 + 56, ay + 56, 56); love.graphics.setLineWidth(1)
    text(ctx.name or "", x0 + 132, ay + 14, 360, "left", 1.7, { 0.23, 0.14, 0.09 }, false)
    text(ctx.idText or "", x0 + 132, ay + 70, 360, "left", 0.85, { 0.54, 0.35, 0.17 }, false)
    love.graphics.push(); love.graphics.translate(x0 + cw - 44, ay + 56); love.graphics.rotate(math.pi / 4)
    box(-30, -30, 60, 60, 12, { 0.49, 0.31, 0.84 }, INK, 4)
    love.graphics.pop()
    text(tostring(ctx.level or 1), x0 + cw - 88, ay + 38, 88, "center", 1.4)

    -- 길드
    local gy = oy + 340
    box(x0, gy, cw, 92, 22, DARKW, INK, 4)
    text("길드 없음", x0 + 30, gy + 12, cw - 60, "left", 1.2, PAPER, false)
    text("길드에 들어가 동료와 함께 싸워요!", x0 + 30, gy + 52, cw - 60, "left", 0.8, { 0.97, 0.65, 0.19 }, false)

    -- 승리 · 연승
    local sy = oy + 456
    local half = (cw - 16) / 2
    statTile(x0, sy, half, "전투 승리", tostring(ctx.wins or 0))
    statTile(x0 + half + 16, sy, half, "현재 연승", tostring(ctx.streak or 0), { 1, 0.6, 0.24 })

    -- 트로피 진척도
    local ty = oy + 586
    sectionTitle("트로피 진척도", ty)
    box(x0, ty + 66, half, 90, 18, DARKW, INK, 4)
    LobbyHud.icon("nav_social", x0 + 50, ty + 110, 60)
    text(LobbyHud.shortNum(ctx.vp), x0 + 90, ty + 88, half - 100, "left", 1.5, GOLD)
    box(x0 + half + 16, ty + 66, half, 90, 18, DARKW, INK, 4)
    text(ctx.arena or "", x0 + half + 30, ty + 92, half - 30, "left", 0.95, PAPER, false)

    -- 전투 덱
    local dy = oy + 776
    sectionTitle("전투 덱", dy)
    local cwid = (cw - 36) / 4
    for i, c in ipairs(ctx.deck or {}) do
        local cx = x0 + ((i - 1) % 4) * (cwid + 12)
        local cy = dy + 66 + math.floor((i - 1) / 4) * 176
        box(cx, cy, cwid, 164, 14, { 0.24, 0.44, 0.71 }, INK, 4)
        local im = c.art and LobbyHud.img(c.art)
        if im then
            love.graphics.stencil(function() love.graphics.rectangle("fill", cx + 6, cy + 6, cwid - 12, 112, 8, 8) end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
            love.graphics.setColor(1, 1, 1)
            local s = 112 / im:getHeight()
            love.graphics.draw(im, cx + cwid / 2, cy + 62, 0, s, s, im:getWidth() / 2, im:getHeight() / 2)
            love.graphics.setStencilTest()
        end
        box(cx + 6, cy + 124, cwid - 12, 32, 8, INK, INK, 1)
        text("Lv " .. tostring(c.lv or 1), cx + 10, cy + 128, cwid - 20, "left", 0.72, PAPER, false)
        local stars = ""
        for k = 1, 4 do
            if k <= (c.grade or 1) then stars = stars .. "★" else stars = stars .. "☆" end
        end
        text(stars, cx + 10, cy + 130, cwid - 20, "right", 0.6, GOLD, false)
    end
    local my = dy + 426
    box(x0, my, cw, 70, 22, DARKW, INK, 4)
    col({ 0.61, 0.42, 0.94 }); love.graphics.circle("fill", x0 + 40, my + 35, 18)
    text("평균 마나 " .. (ctx.avgMana or "0"), x0 + 74, my + 18, 300, "left", 1.1, PAPER, false)

    -- 전투 기록
    local ry = oy + 1290
    sectionTitle("전투 기록", ry)
    box(x0, ry + 66, cw, 300, 22, { 1, 0.96, 0.86 }, INK, 4)
    local stats = { { "승리", tostring(ctx.wins or 0) }, { "완승 (탑 3개)", tostring(ctx.perfect or 0) },
                    { "최대 트로피", LobbyHud.shortNum(ctx.maxVp) }, { "찾은 카드", (ctx.found or 0) .. " / " .. (ctx.total or 0) },
                    { "자주 쓰는 카드", ctx.fav or "-" }, { "열어 본 상자", tostring(ctx.chests or 0) } }
    for i, st in ipairs(stats) do
        local sx = x0 + 22 + ((i - 1) % 2) * (half)
        local yy = ry + 84 + math.floor((i - 1) / 2) * 92
        text(st[1], sx, yy, half - 40, "left", 0.8, { 0.54, 0.35, 0.17 }, false)
        box(sx, yy + 30, half - 40, 48, 16, WOOD, WOOD, 1)
        text(st[2], sx + 16, yy + 36, half - 70, "left", 1.05, GOLD, false)
    end

    -- 곧 열리는 모드
    local my2 = oy + 1680
    sectionTitle("곧 열리는 모드", my2)
    for i, nm in ipairs({ "리그", "길드전", "도전", "토너먼트" }) do
        local by = my2 + 66
        local bx = x0 + (i - 1) * ((cw - 36) / 4 + 12)
        box(bx, by, (cw - 36) / 4, 96, 16, { 0.54, 0.42, 0.31 }, INK, 4)
        LobbyHud.icon("lock", bx + 28, by + 48, 34)
        text(nm, bx + 46, by + 20, (cw - 36) / 4 - 50, "left", 0.8, { 1, 0.96, 0.86 }, false)
        text("준비 중", bx + 46, by + 54, (cw - 36) / 4 - 50, "left", 0.62, PAPER, false)
    end
end

function ProfileView.draw(ctx, t)
    if not ProfileView.open_ then return end
    local k = math.min(1, ((t or 0) - ProfileView.openT) / 0.25)
    love.graphics.setColor(0.08, 0.04, 0.02, 0.72 * k)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    love.graphics.push()
    love.graphics.translate(0, (1 - k) * 60)
    -- 창 바탕 (양피지) + 나무 머리
    box(P.x, P.y, P.w, P.h, 30, PAPER, INK, 6)
    box(P.x, P.y, P.w, HEAD, 30, WOOD, INK, 6)
    text("프로필", P.x + 30, P.y + 20, 200, "left", 1.35, PAPER, false)
    -- 방패 문장
    local cx, cy = P.x + P.w / 2, P.y - 6
    col({ 0.97, 0.65, 0.19 }); love.graphics.polygon("fill", cx, cy - 54, cx + 46, cy - 38, cx + 46, cy + 4, cx, cy + 48, cx - 46, cy + 4, cx - 46, cy - 38)
    love.graphics.setLineWidth(5); col(INK); love.graphics.polygon("line", cx, cy - 54, cx + 46, cy - 38, cx + 46, cy + 4, cx, cy + 48, cx - 46, cy + 4, cx - 46, cy - 38); love.graphics.setLineWidth(1)
    col({ 0.24, 0.44, 0.71 }); love.graphics.polygon("fill", cx, cy - 38, cx + 30, cy - 27, cx + 30, cy + 0, cx, cy + 30, cx - 30, cy + 0, cx - 30, cy - 27)
    -- 닫기
    box(CLOSE.x, CLOSE.y, CLOSE.w, CLOSE.h, 14, { 0.88, 0.33, 0.24 }, INK, 4)
    love.graphics.setLineWidth(7); col({ 1, 1, 1 })
    love.graphics.line(CLOSE.x + 18, CLOSE.y + 16, CLOSE.x + 40, CLOSE.y + 38)
    love.graphics.line(CLOSE.x + 40, CLOSE.y + 16, CLOSE.x + 18, CLOSE.y + 38)
    love.graphics.setLineWidth(1)
    -- 내용 (스크롤)
    -- 가위(잘라 그리기)는 실제 화면 픽셀 기준
    local ssx, ssy = love.graphics.getWidth() / 720, love.graphics.getHeight() / 1280
    love.graphics.setScissor((P.x + 6) * ssx, (VIEW_Y + (1 - k) * 60) * ssy, (P.w - 12) * ssx, (VIEW_H - 8) * ssy)
    drawContent(ctx, VIEW_Y - ProfileView.scroll)
    love.graphics.setScissor()
    -- 스크롤 막대
    local maxS = CONTENT_H - VIEW_H
    local bh = VIEW_H * VIEW_H / CONTENT_H
    local by = VIEW_Y + (VIEW_H - bh) * (ProfileView.scroll / maxS)
    love.graphics.setColor(0.42, 0.25, 0.14, 0.5)
    love.graphics.rectangle("fill", P.x + P.w - 14, by, 6, bh, 3, 3)
    love.graphics.pop()
    ProfileView.curBadge = ctx.badgeId
    if ProfileView.picking then ProfileView.drawPicker(ctx.badgeId) end
    love.graphics.setColor(1, 1, 1)
end

-- 배지 고르기 창: 10종을 보여 주고, 지금 배지는 금테 + "사용 중"
function ProfileView.drawPicker(cur)
    love.graphics.setColor(0.05, 0.03, 0.01, 0.6)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    box(PK.x, PK.y, PK.w, PK.h, 30, PAPER, INK, 6)
    box(PK.x, PK.y, PK.w, 78, 30, WOOD, INK, 6)
    text("배지 고르기", PK.x + 30, PK.y + 20, 300, "left", 1.35, PAPER, false)
    box(PK.x + PK.w - 74, PK.y + 12, 58, 56, 14, { 0.88, 0.33, 0.24 }, INK, 4)
    love.graphics.setLineWidth(7); col({ 1, 1, 1 })
    love.graphics.line(PK.x + PK.w - 56, PK.y + 28, PK.x + PK.w - 34, PK.y + 50)
    love.graphics.line(PK.x + PK.w - 34, PK.y + 28, PK.x + PK.w - 56, PK.y + 50)
    love.graphics.setLineWidth(1)
    for i, b in ipairs(BadgeArt.LIST) do
        local x, y, w, h = pickCell(i)
        local on = (b.id == cur)
        if on then box(x - 4, y - 4, w + 8, h + 8, 18, GOLD, INK, 4)
        else box(x, y, w, h, 16, { 0.93, 0.82, 0.62 }, { 0.6, 0.42, 0.24 }, 3) end
        BadgeArt.draw(b.id, x + 8, y + 14, (w - 16) * BadgeArt.BANNER_W / BadgeArt.SRC_W)
        local label = b.name
        if on then label = label .. " · 사용 중" end
        text(label, x, y + h - 38, w, "center", 0.9, { 0.23, 0.14, 0.09 }, false)
    end
end

local function clampScroll()
    local maxS = CONTENT_H - VIEW_H
    if ProfileView.scroll < 0 then ProfileView.scroll = 0 end
    if ProfileView.scroll > maxS then ProfileView.scroll = maxS end
end

-- 눌렀다 → 끌면 스크롤, 거의 안 움직이고 떼면 누르기
function ProfileView.mousepressed(x, y)
    if ProfileView.picking then ProfileView.press = { x = x, y = y, s = ProfileView.scroll, moved = 0, pick = true }; return true end
    ProfileView.press = { x = x, y = y, s = ProfileView.scroll, moved = 0 }
    return true
end
function ProfileView.mousemoved(x, y)
    local p = ProfileView.press
    if not p or p.pick then return end
    p.moved = math.max(p.moved, math.abs(y - p.y))
    ProfileView.scroll = p.s - (y - p.y)
    clampScroll()
end
-- 반환: "close" · "badge"(고르기 창 열림) · "pick"(pickedId 고름) · "pick_close" · nil
function ProfileView.mousereleased(x, y)
    local p = ProfileView.press
    ProfileView.press = nil
    if not p or p.moved > 12 then return nil end
    if ProfileView.picking then
        -- 배지 칸을 누르면 고름, 닫기 · 창 밖이면 고르기 창만 닫음
        for i, b in ipairs(BadgeArt.LIST) do
            local cx, cy, w, h = pickCell(i)
            if x >= cx and x <= cx + w and y >= cy and y <= cy + h then
                ProfileView.picking = false
                ProfileView.pickedId = b.id
                return "pick"
            end
        end
        local onClose = x >= PK.x + PK.w - 74 and x <= PK.x + PK.w - 16 and y >= PK.y + 12 and y <= PK.y + 68
        local outside = x < PK.x or x > PK.x + PK.w or y < PK.y or y > PK.y + PK.h
        if onClose or outside then ProfileView.picking = false; return "pick_close" end
        return nil
    end
    if x >= CLOSE.x and x <= CLOSE.x + CLOSE.w and y >= CLOSE.y and y <= CLOSE.y + CLOSE.h then
        ProfileView.close()
        return "close"
    end
    if x < P.x or x > P.x + P.w or y < P.y or y > P.y + P.h then
        ProfileView.close()
        return "close"
    end
    local cy = y - VIEW_Y + ProfileView.scroll
    if y > VIEW_Y and cy > 46 and cy < 118 and x > P.x + P.w - 110 then ProfileView.picking = true; return "badge" end
    -- 배지 깃발을 눌러도 고르기 창
    if y > VIEW_Y and cy > 10 and cy < 160 and x < P.x + P.w - 110 then ProfileView.picking = true; return "badge" end
    return nil
end
function ProfileView.wheel(dy)
    if ProfileView.picking then return end
    ProfileView.scroll = ProfileView.scroll - dy * 60
    clampScroll()
end

return ProfileView
