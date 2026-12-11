-- Realm Blitz 로비 화면 UI (lobby_hud.lua) — v0.35.0 새 UI (나무 · 양피지 카툰)
-- 위: 레벨 · 골드 · 보석 자원 바 / 왼쪽 배지 깃발 + 이름 띠(누르면 프로필) / 오른쪽 친구 · 도움말 · 메뉴 + 별빛 패스 + 이벤트 원
-- 아래: 상자 칸 4개 + 전투 띠(덱 · 전투 · 모드). 가운데는 덱 마을(village_scene)이 그린다.
-- 이 모듈은 그리기와 "어디를 눌렀나(행동 이름)"만 맡고, 행동은 main이 처리한다.

local LobbyHud = {}

-- 공통 색
local INK = { 0.23, 0.14, 0.09 }
local WOOD = { 0.42, 0.25, 0.14 }
local DARK = { 0.17, 0.09, 0.05 }
local PAPER = { 0.98, 0.89, 0.71 }
local ORANGE = { 0.97, 0.65, 0.19 }
local GREEN = { 0.55, 0.78, 0.25 }
local GOLD = { 1.0, 0.84, 0.37 }

-- 화면 영역 (720 × 1280)
LobbyHud.R = {
    level = { x = 16, y = 44, w = 221, h = 50 }, gold = { x = 249, y = 44, w = 221, h = 50 }, gem = { x = 482, y = 44, w = 221, h = 50 },
    profile = { x = 0, y = 100, w = 470, h = 202 },
    friends = { x = 492, y = 104, w = 64, h = 64 }, help = { x = 564, y = 104, w = 64, h = 64 }, menu = { x = 636, y = 104, w = 64, h = 64 },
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

-- 사과 명사수 배지 문장 (원 · 사과 · 화살)
function LobbyHud.drawEmblem(cx, cy, r)
    col({ 0, 0, 0 }, 0.25); love.graphics.circle("fill", cx, cy + 6, r)
    col({ 0.62, 0.38, 0.18 }); love.graphics.circle("fill", cx, cy, r)
    col({ 0.79, 0.58, 0.31 }); love.graphics.circle("fill", cx - r * 0.12, cy - r * 0.12, r * 0.78)
    love.graphics.setLineWidth(5); col(INK); love.graphics.circle("line", cx, cy, r); love.graphics.setLineWidth(1)
    col({ 0.88, 0.33, 0.24 }); love.graphics.circle("fill", cx, cy + r * 0.12, r * 0.45)
    love.graphics.setLineWidth(4); col(INK); love.graphics.circle("line", cx, cy + r * 0.12, r * 0.45); love.graphics.setLineWidth(1)
    col({ 0.42, 0.75, 0.23 }); love.graphics.ellipse("fill", cx + r * 0.15, cy - r * 0.42, r * 0.18, r * 0.1)
    love.graphics.setLineWidth(5); col({ 0.54, 0.35, 0.17 })
    love.graphics.line(cx - r * 0.85, cy + r * 0.5, cx + r * 0.85, cy - r * 0.25)
    love.graphics.setLineWidth(1)
    col({ 0.91, 0.88, 0.82 })
    love.graphics.polygon("fill", cx - r * 0.85, cy + r * 0.5, cx - r * 0.6, cy + r * 0.28, cx - r * 0.62, cy + r * 0.52)
end

-- 깃발 배너 (오른쪽이 제비꼬리)
function LobbyHud.drawBanner(x, y, w, h)
    local cut = w * 0.11
    col(INK)
    love.graphics.polygon("fill", x, y, x + w, y, x + w - cut, y + h / 2, x + w, y + h, x, y + h)
    local i = 6
    col({ 0.24, 0.44, 0.71 })
    love.graphics.polygon("fill", x, y + i, x + w - 12, y + i, x + w - cut - 6, y + h / 2, x + w - 12, y + h - i, x, y + h - i)
    col({ 0.29, 0.49, 0.77 })
    for k = 0, math.floor(w / 36) do
        local sx = x + k * 36
        love.graphics.polygon("fill", sx, y + i, sx + 18, y + i, sx + 18 - (h - 2 * i) * 0.5, y + h - i, sx - (h - 2 * i) * 0.5, y + h - i)
    end
    col(ORANGE, 0.9)
    love.graphics.rectangle("fill", x, y + 16, w - cut - 14, 8)
    love.graphics.rectangle("fill", x, y + h - 24, w - cut - 14, 8)
end

-- ctx: { t, vp, level, exp, maxExp, gold, gems, name, guild, pendingChests, chestWins, chestNeed, eventArt }
function LobbyHud.draw(ctx)
    local R = LobbyHud.R
    local t = ctx.t or 0
    -- 위쪽 어둡게 (글씨가 잘 보이게)
    for k = 0, 9 do
        love.graphics.setColor(0.08, 0.04, 0.02, 0.5 * (1 - k / 10))
        love.graphics.rectangle("fill", 0, k * 32, 720, 32)
    end

    -- 자원 바
    local lv = R.level
    LobbyHud.box(lv.x, lv.y, lv.w, lv.h, 25, DARK, INK, 4)
    love.graphics.push(); love.graphics.translate(lv.x + 24, lv.y + 25); love.graphics.rotate(math.pi / 4)
    LobbyHud.box(-24, -24, 48, 48, 10, { 0.49, 0.31, 0.84 }, INK, 4)
    love.graphics.pop()
    text(tostring(ctx.level or 1), lv.x, lv.y + 9, 48, "center", 1.15)
    local ratio = math.max(0, math.min(1, (ctx.exp or 0) / math.max(1, ctx.maxExp or 1)))
    col({ 0.1, 0.05, 0.03 }); love.graphics.rectangle("fill", lv.x + 60, lv.y + 16, lv.w - 76, 18, 9, 9)
    col({ 0.61, 0.42, 0.94 }); love.graphics.rectangle("fill", lv.x + 60, lv.y + 16, (lv.w - 76) * ratio, 18, 9, 9)
    for _, k in ipairs({ "gold", "gem" }) do
        local r = R[k]
        LobbyHud.box(r.x, r.y, r.w, r.h, 25, DARK, INK, 4)
        local ic, v, vc = "gem", ctx.gems, { 0.71, 0.95, 0.48 }
        if k == "gold" then ic = "coin"; v = ctx.gold; vc = { 1, 0.88, 0.4 } end
        icon(ic, r.x + 18, r.y + 25, 52)
        text(shortNum(v), r.x + 44, r.y + 10, r.w - 92, "right", 1.25, vc)
        plusBtn(r.x + r.w - 42, r.y + 8)
    end

    -- 배지 깃발 + 이름 띠
    local p = R.profile
    LobbyHud.drawBanner(0, p.y + 4, 452, 132)
    LobbyHud.drawEmblem(196, p.y + 70, 70)
    LobbyHud.box(-20, p.y + 142, 480, 58, 29, { 0.17, 0.09, 0.05, 0.9 }, INK, 4)
    text(ctx.name or "", 18, p.y + 147, 220, "left", 1.25)
    local guild = ctx.guild
    if not guild then guild = "길드 없음" end
    text(guild, 18, p.y + 175, 220, "left", 0.72, PAPER, false)
    icon("nav_social", 300, p.y + 168, 46)
    text(shortNum(ctx.vp), 326, p.y + 152, 120, "left", 1.35, GOLD)

    -- 오른쪽: 친구 · 도움말 · 메뉴
    for _, k in ipairs({ "friends", "help", "menu" }) do
        local r = R[k]
        LobbyHud.box(r.x, r.y + 4, r.w, r.h, 16, { 0.79, 0.49, 0.09 }, INK, 4)
        LobbyHud.box(r.x, r.y, r.w, r.h - 6, 16, ORANGE, INK, 4)
        local cx, cy = r.x + r.w / 2, r.y + r.h / 2 - 3
        col(PAPER)
        if k == "friends" then
            love.graphics.circle("fill", cx - 7, cy - 8, 8); love.graphics.circle("fill", cx + 9, cy - 5, 6)
            love.graphics.arc("fill", cx - 7, cy + 14, 15, math.pi, math.pi * 2); love.graphics.arc("fill", cx + 10, cy + 14, 11, math.pi, math.pi * 2)
        elseif k == "help" then
            text("?", r.x, r.y + 8, r.w, "center", 1.6, PAPER)
        else
            for j = -1, 1 do love.graphics.rectangle("fill", cx - 15, cy - 3 + j * 11, 30, 6, 3, 3) end
        end
    end
    -- 별빛 패스
    local ps = R.pass
    LobbyHud.box(ps.x, ps.y, 124, 34, 12, { 0.79, 0.49, 0.09 }, INK, 4)
    text("별빛 패스", ps.x, ps.y + 5, 124, "center", 0.8, PAPER, false)
    LobbyHud.box(ps.x, ps.y + 28, ps.w, ps.h - 28, 16, GOLD, INK, 4)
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
    LobbyHud.box(ch.x, ch.y, ch.w, ch.h, 22, { 0.17, 0.09, 0.05, 0.88 }, ORANGE, 4)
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
    LobbyHud.box(20, 956, 680, 152, 76, WOOD, INK, 6)
    col({ 0.3, 0.17, 0.09 }); love.graphics.rectangle("fill", 26, 1080, 668, 22, 11, 11)
    local d = R.deck
    col({ 0.17, 0.32, 0.57 }); love.graphics.circle("fill", d.x + 65, d.y + 69, 62)
    col({ 0.24, 0.44, 0.71 }); love.graphics.circle("fill", d.x + 65, d.y + 63, 62)
    love.graphics.setLineWidth(5); col(INK); love.graphics.circle("line", d.x + 65, d.y + 65, 62); love.graphics.setLineWidth(1)
    local da = ctx.deckArt and img(ctx.deckArt)
    if da then
        love.graphics.push(); love.graphics.translate(d.x + 62, d.y + 62); love.graphics.rotate(-0.14)
        LobbyHud.box(-34, -44, 68, 88, 8, PAPER, INK, 3)
        love.graphics.setColor(1, 1, 1)
        love.graphics.stencil(function() love.graphics.rectangle("fill", -30, -40, 60, 80, 6, 6) end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        local s = 80 / da:getHeight()
        love.graphics.draw(da, 0, 0, 0, s, s, da:getWidth() * 0.38, da:getHeight() / 2)
        love.graphics.setStencilTest()
        love.graphics.pop()
    end
    text("덱", d.x, d.y + 104, d.w, "center", 0.85)
    local b = R.battle
    local pulse = 1 + 0.02 * math.sin(t * 4)
    love.graphics.push(); love.graphics.translate(b.x + b.w / 2, b.y + b.h / 2); love.graphics.scale(pulse, pulse)
    LobbyHud.box(-b.w / 2, -b.h / 2 + 8, b.w, b.h, 28, { 0.37, 0.6, 0.16 }, INK, 5)
    LobbyHud.box(-b.w / 2, -b.h / 2, b.w, b.h - 8, 28, GREEN, INK, 5)
    icon("battle", -b.w / 2 + 58, -6, 74)
    text("전투", -b.w / 2 + 90, -48, b.w - 100, "center", 2.0)
    text(ctx.arenaName or "", -b.w / 2 + 90, 14, b.w - 100, "center", 0.72, { 0.18, 0.35, 0.07 }, false)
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
