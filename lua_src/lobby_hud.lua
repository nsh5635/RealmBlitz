-- Realm Blitz 로비 화면 UI (lobby_hud.lua) — v0.35.0 새 UI (나무 · 양피지 카툰)
-- 위: 레벨 · 골드 · 보석 자원 바 / 왼쪽 배지 깃발 + 이름 띠(누르면 프로필) / 오른쪽 친구 · 도움말 · 메뉴 + 별빛 패스 + 이벤트 원
-- 아래: 상자 칸 4개 + 전투 띠(덱 · 전투 · 모드). 가운데는 덱 마을(village_scene)이 그린다.
-- 이 모듈은 그리기와 "어디를 눌렀나(행동 이름)"만 맡고, 행동은 main이 처리한다.

local BadgeArt = require("badge_art")

local LobbyHud = {}

-- 공통 색
local INK = { 0.23, 0.14, 0.09 }
local WOOD = { 0.20, 0.32, 0.56 }
local DARK = { 0.13, 0.22, 0.45 }   -- v0.41.0 밝게 (예전 0.08, 0.11, 0.21)
local PAPER = { 0.98, 0.89, 0.71 }
local ORANGE = { 0.97, 0.65, 0.19 }
local GREEN = { 0.55, 0.78, 0.25 }
local GOLD = { 1.0, 0.84, 0.37 }

-- 화면 영역 (720 × 1280)
LobbyHud.R = {
    level = { x = 16, y = 44, w = 221, h = 50 }, gold = { x = 249, y = 44, w = 221, h = 50 }, gem = { x = 482, y = 44, w = 221, h = 50 },
    profile = { x = 0, y = 100, w = 470, h = 160 },
    friends = { x = 492, y = 104, w = 64, h = 64 }, menu = { x = 564, y = 104, w = 64, h = 64 }, help = { x = 636, y = 104, w = 64, h = 64 },   -- v0.39.0 도움말은 오른쪽 끝
    pass = { x = 492, y = 180, w = 212, h = 112 },
    event = { x = 598, y = 302, w = 104, h = 130 },
    chest = { x = 175, y = 866, w = 370, h = 74 },
    deck = { x = 36, y = 966, w = 130, h = 130 }, battle = { x = 178, y = 972, w = 364, h = 120 }, mode = { x = 554, y = 966, w = 130, h = 130 },
}
LobbyHud.ORDER = { "level", "gold", "gem", "profile", "friends", "help", "menu", "pass", "event", "chest", "deck", "battle", "mode" }

local imgs = {}
local function img(name)
    if imgs[name] ~= nil then return imgs[name] or nil end
    local path = name
    if not string.find(name, "/", 1, true) then path = "art/ui_kit/" .. name .. ".png" end
    local im = false
    if love.filesystem.getInfo(path) then
        local ok, r = pcall(love.graphics.newImage, path)
        if ok and r then im = r end
    end
    imgs[name] = im
    return im or nil
end
LobbyHud.img = img

local function col(c, a) love.graphics.setColor(c[1], c[2], c[3], a or 1) end

-- 테두리 있는 둥근 상자
function LobbyHud.box(x, y, w, h, r, fill, line, lw)
    col(fill); love.graphics.rectangle("fill", x, y, w, h, r, r)
    love.graphics.setLineWidth(lw or 4)
    col(line or INK); love.graphics.rectangle("line", x, y, w, h, r, r)
    love.graphics.setLineWidth(1)
end

-- 외곽선 글씨 (카툰)
function LobbyHud.text(s, x, y, w, align, sc, c, outline)
    sc = sc or 1
    -- v0.41.0 한 줄 글씨는 칸 폭을 넘으면 줄여서 칸 안에 (위아래 가운데는 그대로)
    if not string.find(s, "\n", 1, true) then
        local f = love.graphics.getFont()
        local tw = f:getWidth(s) * sc
        if tw > w - 4 and tw > 0 then
            local ns = sc * (w - 4) / tw
            y = y + f:getHeight() * (sc - ns) / 2
            sc = ns
        end
    end
    if outline ~= false then
        col(INK)
        for _, d in ipairs({ { -2, 0 }, { 2, 0 }, { 0, -2 }, { 0, 2 }, { -2, -2 }, { 2, 2 }, { -2, 2 }, { 2, -2 } }) do
            love.graphics.printf(s, x + d[1], y + d[2], w / sc, align or "left", 0, sc, sc)
        end
    end
    col(c or { 1, 1, 1 })
    love.graphics.printf(s, x, y, w / sc, align or "left", 0, sc, sc)
end
local text = LobbyHud.text
-- v0.39.0 위아래 가운데 맞춤 글씨: cy = 글자가 보이는 높이의 한가운데
function LobbyHud.textMid(s, x, cy, w, align, sc, c, outline)
    sc = sc or 1
    local f = love.graphics.getFont()
    LobbyHud.text(s, x, cy - f:getAscent() * 0.65 * sc, w, align, sc, c, outline)
end
local textMid = LobbyHud.textMid
-- v0.41.0 칸 맞춤 글씨: 한 줄 글씨가 폭 w를 넘으면 배율을 줄이고 cy(가운데 높이)에 맞춤
function LobbyHud.textFit(s, x, cy, w, align, sc, c, outlineCol)
    sc = sc or 1
    local f = love.graphics.getFont()
    local tw = f:getWidth(s) * sc
    if tw > w and tw > 0 then sc = sc * w / tw end
    LobbyHud.textMid(s, x, cy, w, align, sc, c, true)
end

local function icon(name, cx, cy, size)
    local im = img(name)
    if not im then return end
    love.graphics.setColor(1, 1, 1)
    local s = size / math.max(im:getWidth(), im:getHeight())
    love.graphics.draw(im, cx, cy, 0, s, s, im:getWidth() / 2, im:getHeight() / 2)
end
LobbyHud.icon = icon

local function plusBtn(x, y)
    LobbyHud.box(x, y, 34, 34, 10, GREEN, INK, 3)
    col({ 1, 1, 1 })
    love.graphics.rectangle("fill", x + 9, y + 15, 16, 5)
    love.graphics.rectangle("fill", x + 14.5, y + 9, 5, 17)
end

local function shortNum(n)
    n = math.floor(n or 0)
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
    local s = tostring(n)
    if n >= 1000 then s = string.format("%d,%03d", math.floor(n / 1000), n % 1000) end
    return s
end
LobbyHud.shortNum = shortNum

-- v0.36.1 자원 바 (레벨 · 골드 · 보석) — 로비와 모든 탭 화면이 같이 씀
function LobbyHud.drawResourceBar(level, exp, maxExp, gold, gems)
    local R = LobbyHud.R
    local lv = R.level
    LobbyHud.box(lv.x, lv.y, lv.w, lv.h, 25, DARK, INK, 4)
    love.graphics.push(); love.graphics.translate(lv.x + 24, lv.y + 25); love.graphics.rotate(math.pi / 4)
    LobbyHud.box(-24, -24, 48, 48, 10, { 0.49, 0.31, 0.84 }, INK, 4)
    love.graphics.pop()
    textMid(tostring(level or 1), lv.x, lv.y + 25, 48, "center", 1.15)
    local ratio = math.max(0, math.min(1, (exp or 0) / math.max(1, maxExp or 1)))
    col({ 0.1, 0.05, 0.03 }); love.graphics.rectangle("fill", lv.x + 60, lv.y + 16, lv.w - 76, 18, 9, 9)
    col({ 0.61, 0.42, 0.94 }); love.graphics.rectangle("fill", lv.x + 60, lv.y + 16, (lv.w - 76) * ratio, 18, 9, 9)
    for _, k in ipairs({ "gold", "gem" }) do
        local r = R[k]
        LobbyHud.box(r.x, r.y, r.w, r.h, 25, DARK, INK, 4)
        local ic, v, vc = "gem", gems, { 0.71, 0.95, 0.48 }
        if k == "gold" then ic = "coin"; v = gold; vc = { 1, 0.88, 0.4 } end
        icon(ic, r.x + 18, r.y + 25, 52)
        textMid(shortNum(v), r.x + 44, r.y + 25, r.w - 92, "right", 1.25, vc)
        plusBtn(r.x + r.w - 42, r.y + 8)
    end

end

-- ───────── v0.37.0 화면 공통 스타일 (모든 탭 화면이 같이 씀) ─────────
-- 바탕: 로열 블루 문장 천 (마름모 무늬 + 가장자리 어둡게) — v0.37.0 나무 느낌은 컨셉에서 뺌
function LobbyHud.drawScreenBg()
    -- v0.41.0 밝게: 짙은 남색 → 밝은 로열 블루 + 위쪽 하늘빛
    love.graphics.clear(0.22, 0.36, 0.66)
    for k = 0, 15 do
        local u = k / 15
        col({ 0.36 - u * 0.15, 0.53 - u * 0.18, 0.84 - u * 0.20 })
        love.graphics.rectangle("fill", 0, k * 80, 720, 81)
    end
    -- 마름모 격자 (가는 금빛 실)
    love.graphics.setLineWidth(2)
    col({ 1.0, 0.90, 0.55 }, 0.10)
    for k = -10, 20 do
        love.graphics.line(k * 90, 0, k * 90 + 1280, 1280)
        love.graphics.line(k * 90, 0, k * 90 - 1280, 1280)
    end
    love.graphics.setLineWidth(1)
    -- 격자 교차점 작은 별점
    col({ 1.0, 0.90, 0.60 }, 0.10)
    for gy = 0, 28 do
        for gx = 0, 8 do
            local x = gx * 90 + (gy % 2) * 45
            love.graphics.circle("fill", x, gy * 45, 3)
        end
    end
    for k = 0, 5 do
        col({ 0.05, 0.08, 0.20 }, 0.08 - k * 0.012)
        love.graphics.rectangle("fill", k * 10, 0, 10, 1280)
        love.graphics.rectangle("fill", 710 - k * 10, 0, 10, 1280)
    end
end

-- 천 패널 (남색 + 금테) — 상점 · 퀘스트 · 순위 · 건물 칸 공통. tone: nil | "hi" | "dark"
function LobbyHud.clothPanel(x, y, w, h, tone)
    local r = math.min(18, h / 4)
    local c = { 0.22, 0.35, 0.64 }   -- v0.41.0 밝게
    if tone == "hi" then c = { 0.30, 0.46, 0.80 } end
    if tone == "dark" then c = { 0.18, 0.25, 0.42 } end
    col({ 0, 0, 0 }, 0.35); love.graphics.rectangle("fill", x + 2, y + 6, w, h, r, r)
    LobbyHud.box(x, y, w, h, r, c, INK, 4)
    col({ c[1] + 0.06, c[2] + 0.07, c[3] + 0.10 }); love.graphics.rectangle("fill", x + 5, y + 5, w - 10, math.min(40, h * 0.3), r - 3, r - 3)
    love.graphics.setLineWidth(2)
    if tone == "dark" then col({ 0.6, 0.6, 0.7 }, 0.5) else col(GOLD, 0.8) end
    love.graphics.rectangle("line", x + 6, y + 6, w - 12, h - 12, r - 4, r - 4)
    love.graphics.setLineWidth(1)
end

-- 리본 제목 (붉은 천 + 금 줄 + 양옆 꼬리)
function LobbyHud.ribbon(txt, cx, y, w, sc)
    w = w or 300
    local h = 54
    for side = -1, 1, 2 do
        local x0 = cx + side * (w / 2 - 14)
        local x1 = x0 + side * 56
        local x2 = x0 + side * 40
        col(INK)
        love.graphics.polygon("fill", x0, y + 8, x1, y + 8, x2, y + h / 2 + 6, x1, y + h + 6, x0, y + h + 6)
        col({ 0.55, 0.17, 0.12 })
        love.graphics.polygon("fill", x0, y + 12, x1 - side * 6, y + 12, x2 - side * 4, y + h / 2 + 6, x1 - side * 6, y + h + 2, x0, y + h + 2)
    end
    col({ 0, 0, 0 }, 0.3); love.graphics.rectangle("fill", cx - w / 2, y + 6, w, h, 12, 12)
    LobbyHud.box(cx - w / 2, y, w, h, 12, { 0.72, 0.22, 0.16 }, INK, 4)
    col({ 0.86, 0.33, 0.24 }); love.graphics.rectangle("fill", cx - w / 2 + 4, y + 4, w - 8, h * 0.45, 9, 9)
    col(GOLD); love.graphics.rectangle("fill", cx - w / 2 + 12, y + 7, w - 24, 3)
    text(txt, cx - w / 2, y + 11, w, "center", sc or 1.25)
end

-- 탭 (고른 탭은 양피지로 솟고 금테 · 안 고른 탭은 남색) — 글씨 또는 아이콘은 부르는 쪽이 그림
function LobbyHud.tab(x, y, w, h, on)
    if on then
        col({ 0, 0, 0 }, 0.35); love.graphics.rectangle("fill", x, y - 2, w, h + 6, 16, 16)
        LobbyHud.box(x, y - 8, w, h + 6, 16, { 0.97, 0.91, 0.76 }, INK, 4)
        col({ 1.00, 0.96, 0.86 }); love.graphics.rectangle("fill", x + 5, y - 3, w - 10, (h + 6) * 0.4, 11, 11)
        love.graphics.setLineWidth(3); col(GOLD); love.graphics.rectangle("line", x + 4, y - 4, w - 8, h - 2, 12, 12); love.graphics.setLineWidth(1)
    else
        LobbyHud.box(x, y, w, h, 16, { 0.20, 0.33, 0.60 }, INK, 3)
        col({ 0.28, 0.43, 0.74 }); love.graphics.rectangle("fill", x + 4, y + 4, w - 8, h * 0.4, 10, 10)
    end
end

-- v0.36.1 탭 화면(상점 · 컬렉션 · 퀘스트 · 소셜 · 영웅) 위쪽: 어두운 띠 + 로비와 같은 자원 바
function LobbyHud.drawTopBand(Account)
    col(DARK, 0.96); love.graphics.rectangle("fill", 0, 0, 720, 100)
    col(GOLD, 0.45); love.graphics.rectangle("fill", 0, 98, 720, 3)
    LobbyHud.drawResourceBar(Account.level, Account.exp, Account.maxExp, Account.gold, Account.gems)
end

-- ctx: { t, vp, level, exp, maxExp, gold, gems, name, guild, badgeId, pendingChests, chestWins, chestNeed, eventArt }
function LobbyHud.draw(ctx)
    local R = LobbyHud.R
    local t = ctx.t or 0
    -- 위쪽 어둡게 (글씨가 잘 보이게)
    for k = 0, 9 do
        love.graphics.setColor(0.08, 0.04, 0.02, 0.5 * (1 - k / 10))
        love.graphics.rectangle("fill", 0, k * 32, 720, 32)
    end

    -- 자원 바
    LobbyHud.drawResourceBar(ctx.level, ctx.exp, ctx.maxExp, ctx.gold, ctx.gems)

    -- 배지 깃발 + 이름 띠
    local p = R.profile
    -- v0.37.0 배지 깃발 안 왼쪽에 이름 · 길드 · 트로피 칸 (메달은 깃발 오른쪽)
    -- v0.41.0 로비 A안: 일자 이름판(로열 블루 + 금테) · 왼쪽 둥근 메달 = 내 얼굴 (펄럭이는 깃발 배지 삭제)
    local pl = img("art/ui_kit/lobbyA/plate_blue.png")
    local px, py, pw = 8, p.y + 14, 452
    local ph = 126
    if pl then
        ph = pw * pl:getHeight() / pl:getWidth()
        col({ 0, 0, 0 }, 0.3); love.graphics.draw(pl, px + 4, py + 8, 0, pw / pl:getWidth(), ph / pl:getHeight())
        love.graphics.setColor(1, 1, 1); love.graphics.draw(pl, px, py, 0, pw / pl:getWidth(), ph / pl:getHeight())
    end
    local face = img("art/avatars/av_" .. (ctx.faceUnit or "Knight") .. "_g" .. tostring(ctx.faceGrade or 1) .. ".png")
    local fs = ph * 0.80
    if face then love.graphics.setColor(1, 1, 1); love.graphics.draw(face, px + pw * 0.135 - fs / 2, py + ph / 2 - fs / 2, 0, fs / face:getWidth(), fs / face:getHeight()) end
    local tx = px + pw * 0.33
    local tw = pw * 0.60
    LobbyHud.textFit(ctx.name or "", tx, py + ph * 0.38, tw, "left", 1.15, PAPER, INK)
    local guild = ctx.guild
    if not guild then guild = "길드 없음" end
    LobbyHud.textFit(guild .. "  ·  트로피 " .. shortNum(ctx.vp), tx, py + ph * 0.70, tw, "left", 0.72, GOLD, INK)

    -- 오른쪽: 친구 · 도움말 · 메뉴
    for _, k in ipairs({ "friends", "menu", "help" }) do
        local r = R[k]
        LobbyHud.box(r.x, r.y + 4, r.w, r.h, 16, { 0.79, 0.49, 0.09 }, INK, 4)
        LobbyHud.box(r.x, r.y, r.w, r.h - 6, 16, ORANGE, INK, 4)
        local cx, cy = r.x + r.w / 2, r.y + r.h / 2 - 3
        col(PAPER)
        if k == "friends" then
            love.graphics.circle("fill", cx - 7, cy - 8, 8); love.graphics.circle("fill", cx + 9, cy - 5, 6)
            love.graphics.arc("fill", cx - 7, cy + 14, 15, math.pi, math.pi * 2); love.graphics.arc("fill", cx + 10, cy + 14, 11, math.pi, math.pi * 2)
        elseif k == "help" then
            textMid("?", r.x, cy, r.w, "center", 1.6, PAPER)
        else
            for j = -1, 1 do love.graphics.rectangle("fill", cx - 15, cy - 3 + j * 11, 30, 6, 3, 3) end
        end
    end
    -- 별빛 패스
    local ps = R.pass
    LobbyHud.box(ps.x, ps.y + 28, ps.w, ps.h - 28, 16, GOLD, INK, 4)
    LobbyHud.box(ps.x + 10, ps.y, 150, 38, 12, { 0.79, 0.49, 0.09 }, INK, 4)
    text("별빛 패스", ps.x + 10, ps.y + 6, 150, "center", 0.95, PAPER)
    icon("lock", ps.x + 56, ps.y + 70, 46)
    local sx, sy = ps.x + 150, ps.y + 70
    local pts = {}
    for k = 0, 9 do
        local a = -math.pi / 2 + k * math.pi / 5
        local rr = 28
        if k % 2 == 1 then rr = 12 end
        table.insert(pts, sx + math.cos(a) * rr); table.insert(pts, sy + math.sin(a) * rr)
    end
    col({ 0.49, 0.31, 0.84 }); love.graphics.polygon("fill", pts)
    love.graphics.setLineWidth(3); col(INK); love.graphics.polygon("line", pts); love.graphics.setLineWidth(1)

    -- 이벤트 원 (반짝)
    local ev = R.event
    local ecx, ecy = ev.x + ev.w / 2, ev.y + 50
    local g = (math.sin(t * 2.6) + 1) / 2
    col(GOLD, 0.35 * g); love.graphics.circle("fill", ecx, ecy, 58)
    col({ 0.31, 0.6, 0.23 }); love.graphics.circle("fill", ecx, ecy, 48)
    local ea = ctx.eventArt and img(ctx.eventArt)
    if ea then
        love.graphics.stencil(function() love.graphics.circle("fill", ecx, ecy, 46) end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        love.graphics.setColor(1, 1, 1)
        local s = 110 / ea:getHeight()
        love.graphics.draw(ea, ecx, ecy + 8, 0, s, s, ea:getWidth() / 2, ea:getHeight() / 2)
        love.graphics.setStencilTest()
    end
    love.graphics.setLineWidth(5); col(INK); love.graphics.circle("line", ecx, ecy, 48); love.graphics.setLineWidth(1)
    text(ctx.eventTime or "", ev.x - 20, ev.y + 102, ev.w + 40, "center", 0.8)

    -- 상자 칸 4개
    local ch = R.chest
    LobbyHud.box(ch.x, ch.y, ch.w, ch.h, 22, { 0.08, 0.11, 0.21, 0.88 }, ORANGE, 4)
    local n = ctx.pendingChests or 0
    for i = 0, 3 do
        local bx = ch.x + 8 + i * 90
        if i < n then
            if i == 0 then col(GOLD, 0.4 + 0.4 * g); love.graphics.rectangle("fill", bx - 3, ch.y + 5, 86, 64, 14, 14) end
            LobbyHud.box(bx, ch.y + 8, 80, 58, 12, PAPER, INK, 3)
            icon("chest", bx + 40, ch.y + 37, 62)
        else
            col({ 0.35, 0.25, 0.17 }); love.graphics.rectangle("fill", bx, ch.y + 8, 80, 58, 12, 12)
            if i == n and ctx.chestNeed then
                text(ctx.chestNeed, bx, ch.y + 26, 80, "center", 0.62, PAPER, false)
            end
        end
    end

    -- 전투 띠: 덱 · 전투 · 모드
    -- v0.41.0 아래 버튼 줄: 로열 블루 받침 + 금테 (나무 띠 삭제)
    LobbyHud.box(16, 958, 688, 150, 40, { 0.13, 0.25, 0.55 }, INK, 5)
    col({ 0.27, 0.44, 0.77 }, 0.6); love.graphics.rectangle("fill", 24, 966, 672, 46, 30, 30)
    love.graphics.setLineWidth(3); col(GOLD, 0.85); love.graphics.rectangle("line", 24, 966, 672, 134, 32, 32); love.graphics.setLineWidth(1)
    local d = R.deck
    local di = img("art/ui_kit/lobbyA/deck_icon.png")
    if di then
        local dh = 112
        local dw = dh * di:getWidth() / di:getHeight()
        love.graphics.setColor(1, 1, 1); love.graphics.draw(di, d.x + d.w / 2 - dw / 2, d.y + 2, 0, dh / di:getHeight(), dh / di:getHeight())
    end
    LobbyHud.textMid("덱", d.x, d.y + 116, d.w, "center", 0.95, PAPER)
    local b = R.battle
    local pulse = 1 + 0.02 * math.sin(t * 4)
    love.graphics.push(); love.graphics.translate(b.x + b.w / 2, b.y + b.h / 2); love.graphics.scale(pulse, pulse)
    local bp = img("art/ui_kit/lobbyA/plate_blue.png")
    local bw = b.w + 30
    local bh = bw * 0.28
    if bp then
        bh = bw * bp:getHeight() / bp:getWidth()
        col({ 0, 0, 0 }, 0.3); love.graphics.draw(bp, -bw / 2 + 4, -bh / 2 + 8, 0, bw / bp:getWidth(), bh / bp:getHeight())
        love.graphics.setColor(1, 1, 1); love.graphics.draw(bp, -bw / 2, -bh / 2, 0, bw / bp:getWidth(), bh / bp:getHeight())
    end
    local sw = img("art/ui_kit/lobbyA/swords.png")
    if sw then
        local sh2 = bh * 0.56
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(sw, -bw / 2 + bw * 0.138 - sh2 * sw:getWidth() / sw:getHeight() / 2, -sh2 / 2, 0, sh2 / sw:getHeight(), sh2 / sw:getHeight())
    end
    LobbyHud.textFit("전투", -bw / 2 + bw * 0.30, -bh * 0.10, bw * 0.62, "center", 2.0, PAPER, INK)
    LobbyHud.textFit(ctx.arenaName or "", -bw / 2 + bw * 0.30, bh * 0.25, bw * 0.62, "center", 0.72, GOLD, INK)
    love.graphics.pop()
    local m = R.mode
    col({ 0.79, 0.49, 0.09 }); love.graphics.circle("fill", m.x + 65, m.y + 69, 62)
    col(ORANGE); love.graphics.circle("fill", m.x + 65, m.y + 63, 62)
    love.graphics.setLineWidth(5); col(INK); love.graphics.circle("line", m.x + 65, m.y + 65, 62); love.graphics.setLineWidth(1)
    icon("nav_social", m.x + 65, m.y + 52, 72)
    text("모드", m.x, m.y + 88, m.w, "center", 0.85, PAPER)
    love.graphics.setColor(1, 1, 1)
end

-- (x, y)에 있는 로비 버튼 이름 (없으면 nil)
function LobbyHud.hit(x, y)
    for _, k in ipairs(LobbyHud.ORDER) do
        local r = LobbyHud.R[k]
        if x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h then return k end
    end
    return nil
end

return LobbyHud
