-- Realm Blitz 덱 마을 (village_scene.lua) — v0.34.0
-- 로비 배경: 지금 덱 8장의 유닛이 마을 주민이 되어 각자 자기 집(건물) 앞에서 논다.
-- 덱을 바꾸면 주민이 바뀌고, 성 모양(Account.castleStyle)을 바꾸면 마을의 성 · 탑도 바뀐다.
-- 이 모듈은 마을 배치(LAYOUT) · 주민 배정(assign) · 놀이 동작(ACTS) · 그리기 · 터치만 맡는다.
-- 유닛 그림은 TeamArt(킷 스프라이트), 카드 정보는 UnitCatalog · CardGrade에서 받는다.

local TeamArt = require("team_art")
local UnitCatalog = require("unit_catalog")
local CardGrade = require("card_grade")

local VillageScene = {}

VillageScene.STYLES = { "human", "wooden", "dark", "ice" }
VillageScene.STYLE_NAMES = { human = "벽돌 성", wooden = "나무 요새", dark = "어둠의 마탑", ice = "얼음 성" }
VillageScene.UNIT_SCALE = 1.0   -- 전투 크기 대비 마을 주민 크기

-- ── 배치 (720 × 1280 화면 좌표) ─────────────────────────────
local CASTLE = { x = 381, y = 439, w = 112 }                  -- 성: 아래 가운데 기준
local TOWERS = { { x = 312, y = 446 }, { x = 466, y = 446 } }  -- 성 양옆 탑
local PATHS = { { 357, 440, 49, 223 }, { 60, 615, 600, 45 }, { 589, 546, 46, 95 } }
-- 소품: 이름, 왼쪽 위 x, y, 배율 (art/village/<이름>.png)
local PROPS = {
    { "windmill", 0, 260, 0.445 }, { "magic_stone_tower", 158, 255, 0.795 }, { "house", 583, 393, 0.530 },
    { "well", 436, 517, 0.657 }, { "watchtower_tall", 16, 435, 0.901 }, { "campfire", 180, 552, 1.007 },
    { "tree_large", -44, 552, 0.636 }, { "tent", 491, 568, 0.848 },
    { "wooden_fence_horizontal", 480, 716, 0.848 }, { "wooden_fence_horizontal", 567, 716, 0.848 },
    { "tree_medium", 638, 531, 0.636 }, { "watchtower_short", 16, 668, 0.795 }, { "red_banner", 107, 684, 0.530 },
    { "wooden_fence_horizontal", 229, 687, 0.848 }, { "wooden_fence_horizontal", 311, 687, 0.848 },
    { "wooden_fence_vertical", 223, 700, 0.848 }, { "wooden_fence_vertical", 396, 700, 0.848 },
    { "wooden_fence_horizontal", 229, 790, 0.848 }, { "wooden_fence_horizontal", 311, 790, 0.848 },
    { "wooden_cart", 431, 769, 0.657 }, { "wooden_barrel", 523, 806, 0.742 }, { "bushes_large", 572, 801, 0.901 },
    { "tree_small", 654, 716, 0.530 }, { "rock_01", 136, 833, 0.636 }, { "tree_stump_short", 469, 663, 0.530 },
    { "bushes_medium", -11, 769, 0.742 },
}
-- 집 8곳: 놀이(act) · 좋아하는 역할(want) · 자리
local HOMES_TILE = {
    { id = "tower",  act = "shoot",  want = "ranged",  x = 72,  y = 454, tx = 171, ty = 543 },          -- 큰 망루 위 → 과녁
    { id = "magic",  act = "cast",   want = "magic",   x = 273, y = 411, tx = 199, ty = 266 },          -- 마탑 옆 → 수정
    { id = "gate",   act = "patrol", want = "shield",  x = 501, y = 472, x1 = 470, x2 = 545 },          -- 성문 순찰
    { id = "stable", act = "trot",   want = "cavalry", x = 550, y = 708, x1 = 500, x2 = 640 },          -- 텐트 마구간
    { id = "fire",   act = "circle", want = "heavy",   x = 220, y = 583, rx = 58, ry = 22 },            -- 모닥불 둘레 춤
    { id = "march",  act = "march",  want = "lancer",  x = 164, y = 769, x2 = 330, y2 = 640 },          -- 작은 망루 ↔ 갈림길
    { id = "arena",  act = "spar",   want = "melee",   x = 316, y = 745, x1 = 255, x2 = 380 },          -- 울타리 결투장
    { id = "bush",   act = "peek",   want = "sneaky",  x = 616, y = 846, up = 24 },                     -- 수풀 뒤 숨기
}

VillageScene.HOMES = HOMES_TILE

-- ── v0.38.1 새 마을 그림 (art/village/lobby_bg.jpg · ComfyUI로 만든 로비 A 시안) ──
--   그림에 길 · 텐트 · 과녁 · 우물 · 울타리가 들어 있어, 예전 소품은 빼고 성 · 탑 · 모닥불만 올림.
--   주민 놀이 자리도 그림 속 소품에 맞춤 (그림은 화면 폭에 맞춰 위에서부터 깔림)
VillageScene.BG = "art/village/lobby_bg.jpg"
local HOMES_BG = {
    { id = "tower",  act = "shoot",  want = "ranged",  x = 150, y = 522, tx = 62,  ty = 640 },          -- 활 받침 옆 → 그림 속 과녁
    { id = "magic",  act = "cast",   want = "magic",   x = 598, y = 668, tx = 657, ty = 560 },          -- 우물에 마법
    { id = "gate",   act = "patrol", want = "shield",  x = 480, y = 586, x1 = 424, x2 = 536 },          -- 두 탑 사이 순찰 (v0.39.0 성 삭제)
    { id = "stable", act = "trot",   want = "cavalry", x = 500, y = 772, x1 = 420, x2 = 600 },          -- 오른쪽 길 달리기
    { id = "fire",   act = "circle", want = "heavy",   x = 540, y = 812, rx = 58, ry = 20 },            -- 모닥불 둘레 춤
    { id = "march",  act = "march",  want = "lancer",  x = 44,  y = 378, x2 = 205, y2 = 715 },          -- 큰길 행진
    { id = "arena",  act = "spar",   want = "melee",   x = 334, y = 622, x1 = 284, x2 = 392 },          -- 갈림길 대련
    { id = "bush",   act = "peek",   want = "sneaky",  x = 428, y = 398, up = 24 },                     -- 나무통 뒤 숨기
}
local LAYOUT_TILE = { castle = CASTLE, towers = TOWERS, props = PROPS, target = true,
    smokes = { { 598, 392 }, { 210, 560 } }, glow = { 199, 266 }, homes = HOMES_TILE }
local LAYOUT_BG = { castle = { x = 480, y = 562, w = 112 }, hideCastle = true, towers = { { x = 404, y = 568 }, { x = 556, y = 568 } },
    props = { { "campfire", 506, 776, 1.0 } }, target = false,
    smokes = { { 540, 790 } }, glow = nil, homes = HOMES_BG }

-- ── 그림 불러오기 ───────────────────────────────────────────
local imgs = {}
local function img(path)
    if imgs[path] ~= nil then return imgs[path] or nil end
    local im = false
    if love.filesystem.getInfo(path) then
        local ok, r = pcall(love.graphics.newImage, path)
        if ok and r then im = r end
    end
    imgs[path] = im
    return im or nil
end

-- ── 주민 배정: 덱 카드 → 집 ─────────────────────────────────
-- 카드 역할: ranged(활 · 투창) · magic · cavalry · lancer · heavy(광전사 · 거한) · sneaky(암살자) · shield · melee
function VillageScene.roleOf(id)
    local c = UnitCatalog.get(id)
    if not c then return "melee" end
    if c.flanker then return "sneaky" end
    local b = c.base
    if b == "Archer" then return "ranged" end
    if b == "Mage" or b == "Special1" then return "magic" end
    if b == "Horseman" then return "cavalry" end
    if b == "Lancer" then return "lancer" end
    if b == "Berserker" then return "heavy" end
    if b == "Swordsman" then return "shield" end
    if id == "Knight" then return "shield" end
    return "melee"
end

-- 덱(카드 id 배열) → { [집 번호] = 카드 id }. 역할이 맞는 집부터, 남은 카드는 빈 집에 차례로
function VillageScene.assign(deck)
    local ids = {}
    for i = 1, 8 do
        local id = deck and deck[i]
        if type(id) == "string" and id ~= "" and UnitCatalog.get(id) then table.insert(ids, id) end
    end
    local used, out = {}, {}
    for h, home in ipairs(VillageScene.HOMES) do
        for k, id in ipairs(ids) do
            if not used[k] and VillageScene.roleOf(id) == home.want then
                used[k] = true; out[h] = id
                break
            end
        end
    end
    local h = 1
    for k, id in ipairs(ids) do
        if not used[k] then
            while out[h] do h = h + 1 end
            if h > #VillageScene.HOMES then break end
            out[h] = id; used[k] = true
        end
    end
    return out
end

-- ── 놀이 동작: 시각 t(초) → 자세 { x, y, face, anim, prog(공격 진행도), hop } ──
local function attackPose(p, t, every, len)
    local c = t % every
    if c < len then p.anim = "attack"; p.prog = c / len end
    return c
end

-- 망루 위에서 과녁 쏘기 (공격이 60%쯤일 때 화살이 날아감)
local function act_shoot(home, t)
    local p = { x = home.x, y = home.y, face = 1, anim = "idle" }
    local c = attackPose(p, t, 3.2, 0.9)
    if c >= 0.55 and c < 1.25 then p.shot = (c - 0.55) / 0.7 end
    return p
end
-- 마탑 옆에서 주문 (수정 쪽으로 반짝이)
local function act_cast(home, t)
    local p = { x = home.x, y = home.y, face = -1, anim = "idle" }
    local c = attackPose(p, t, 4.0, 1.0)
    if c >= 0.5 and c < 1.8 then p.spark = (c - 0.5) / 1.3 end
    return p
end
-- 성문 앞을 왔다 갔다, 끝에서 잠깐 쉼
local function act_patrol(home, t)
    local span = home.x2 - home.x1
    local walk = span / 40
    local cyc = (walk + 1.2) * 2
    local c = t % cyc
    local p = { y = home.y, anim = "run" }
    if c < walk then p.x = home.x1 + span * c / walk; p.face = 1
    elseif c < walk + 1.2 then p.x = home.x2; p.face = 1; p.anim = "idle"
    elseif c < walk * 2 + 1.2 then p.x = home.x2 - span * (c - walk - 1.2) / walk; p.face = -1
    else p.x = home.x1; p.face = -1; p.anim = "idle" end
    return p
end
-- 마구간 울타리 안을 경쾌하게 오가며 가끔 깡충
local function act_trot(home, t)
    local span = home.x2 - home.x1
    local s = (math.sin(t * 0.9) + 1) / 2
    local p = { x = home.x1 + span * s, y = home.y, anim = "run", face = 1 }
    if math.cos(t * 0.9) < 0 then p.face = -1 end
    p.hop = math.max(0, math.sin(t * 6)) * 4
    return p
end
-- 모닥불 둘레를 빙글빙글 (가끔 멈춰 만세)
local function act_circle(home, t)
    local a = t * 0.8
    local p = { x = home.x + math.cos(a) * home.rx, y = home.y + math.sin(a) * home.ry, anim = "run", face = 1 }
    if -math.sin(a) < 0 then p.face = -1 end
    if t % 7 < 1.0 then p.anim = "attack"; p.prog = (t % 7) / 1.0 end
    return p
end
-- 작은 망루에서 갈림길까지 행진하고 경례
local function act_march(home, t)
    local dur = 4.0
    local cyc = dur * 2 + 2.0
    local c = t % cyc
    local p = { anim = "run", face = 1 }
    local k
    if c < dur then k = c / dur
    elseif c < dur + 1.0 then k = 1; p.anim = "attack"; p.prog = (c - dur) / 1.0
    elseif c < dur * 2 + 1.0 then k = 1 - (c - dur - 1.0) / dur; p.face = -1
    else k = 0; p.anim = "idle" end
    p.x = home.x + (home.x2 - home.x) * k
    p.y = home.y + (home.y2 - home.y) * k
    return p
end
-- 결투장 안에서 껑충 뛰며 허수아비 치기
local function act_spar(home, t)
    local span = home.x2 - home.x1
    local s = (math.sin(t * 0.7) + 1) / 2
    local p = { x = home.x1 + span * s, y = home.y, anim = "run", face = 1 }
    if math.cos(t * 0.7) < 0 then p.face = -1 end
    local c = t % 2.6
    if c < 0.8 then p.anim = "attack"; p.prog = c / 0.8; p.hop = math.sin(p.prog * math.pi) * 10 end
    return p
end
-- 수풀 뒤에 숨었다가 고개를 내밀고 두리번
local function act_peek(home, t)
    local c = t % 6
    local p = { x = home.x, y = home.y, anim = "idle", face = -1 }
    if c > 2 and c < 4.4 then
        local k = math.min(1, (c - 2) / 0.4, (4.4 - c) / 0.4)
        p.y = home.y - home.up * k
        if c > 3.1 then p.face = 1 end
    end
    return p
end

-- 놀이 이름 → 동작
local function runAct(name, home, t)
    if name == "shoot" then return act_shoot(home, t)
    elseif name == "cast" then return act_cast(home, t)
    elseif name == "patrol" then return act_patrol(home, t)
    elseif name == "trot" then return act_trot(home, t)
    elseif name == "circle" then return act_circle(home, t)
    elseif name == "march" then return act_march(home, t)
    elseif name == "spar" then return act_spar(home, t)
    elseif name == "peek" then return act_peek(home, t)
    end
    return { x = home.x, y = home.y, face = 1, anim = "idle" }
end

-- ── 상태 ────────────────────────────────────────────────────
VillageScene.tap = nil   -- { home = 번호, t = 누른 시각 }

local function unitArt(id, Account)
    local grade = CardGrade.of(Account, id)
    local kind = UnitCatalog.artKind(id, grade)
    local set = TeamArt.get("Blue")
    local anims = set and set.units[kind]
    return anims, kind
end

local function levelOf(Account, id)
    local p = Account.unitProgress and Account.unitProgress[id]
    if p and p.level then return p.level end
    return 1
end

-- ── 그리기 ──────────────────────────────────────────────────
-- 지금 쓸 배치: 새 마을 그림이 있으면 그 배치 (주민 자리도 함께 바꿈)
local function layout()
    local L = LAYOUT_TILE
    if img(VillageScene.BG) then L = LAYOUT_BG end
    VillageScene.HOMES = L.homes
    return L
end

local function drawGround(W, H, t)
    local bg = img(VillageScene.BG)
    if bg then
        local s = W / bg:getWidth()
        love.graphics.setColor(0.44, 0.62, 0.27)
        love.graphics.rectangle("fill", 0, 0, W, H)
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(bg, 0, 0, 0, s, s)
        return
    end
    love.graphics.setColor(0.48, 0.69, 0.29)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(1, 1, 0.9, 0.10)
    love.graphics.ellipse("fill", 180, 520, 230, 140)
    love.graphics.ellipse("fill", 330, 760, 210, 130)
    love.graphics.setColor(0.15, 0.35, 0.08, 0.12)
    love.graphics.ellipse("fill", 580, 650, 260, 160)
    for _, r in ipairs(PATHS) do
        love.graphics.setColor(0.86, 0.75, 0.54)
        love.graphics.rectangle("fill", r[1], r[2], r[3], r[4], 24, 24)
        love.graphics.setColor(0.63, 0.47, 0.24, 0.35)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", r[1] + 2, r[2] + 2, r[3] - 4, r[4] - 4, 22, 22)
    end
    love.graphics.setLineWidth(1)
end

local function propItem(p)
    local im = img("art/village/" .. p[1] .. ".png")
    if not im then return nil end
    local s = p[4]
    return { y = p[3] + im:getHeight() * s, paint = function()
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(im, p[2], p[3], 0, s, s)
    end }
end

-- 연기 한 줄기 (굴뚝 · 모닥불)
local function smoke(x, y, t)
    for i = 0, 2 do
        local k = ((t * 0.3) + i / 3) % 1
        love.graphics.setColor(0.94, 0.94, 0.94, 0.6 * (1 - k))
        love.graphics.circle("fill", x + k * 14 + math.sin(t + i) * 3, y - k * 60, 6 + k * 10)
    end
end

-- 과녁 (맞으면 흔들림)
local function drawTarget(x, y, wob)
    love.graphics.push()
    love.graphics.translate(x, y + 24)
    love.graphics.rotate(wob)
    love.graphics.setColor(0.36, 0.22, 0.12); love.graphics.rectangle("fill", -4, -10, 8, 34)
    local cols = { { 0.88, 0.33, 0.24 }, { 1, 0.96, 0.86 }, { 0.88, 0.33, 0.24 }, { 1, 0.96, 0.86 } }
    for i, c in ipairs(cols) do
        love.graphics.setColor(c[1], c[2], c[3])
        love.graphics.circle("fill", 0, -24, 24 - (i - 1) * 6)
    end
    love.graphics.setColor(0.23, 0.14, 0.09); love.graphics.setLineWidth(3)
    love.graphics.circle("line", 0, -24, 24)
    love.graphics.setLineWidth(1)
    love.graphics.pop()
end

local function nameTag(x, y, text)
    local f = love.graphics.getFont()
    local s = 0.55
    local w = f:getWidth(text) * s + 16
    love.graphics.setColor(0.98, 0.89, 0.71, 0.92)
    love.graphics.rectangle("fill", x - w / 2, y + 2, w, f:getHeight() * s + 6, 8, 8)
    love.graphics.setColor(0.23, 0.14, 0.09)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x - w / 2, y + 2, w, f:getHeight() * s + 6, 8, 8)
    love.graphics.setLineWidth(1)
    love.graphics.print(text, x - w / 2 + 8, y + 5, 0, s, s)
end

-- Account: 덱 · 성 모양 · 카드 레벨/등급, t: 시간(초), nameOf: 카드 id → 이름 (밖에서 넣어 줌)
function VillageScene.draw(Account, t, W, H, nameOf)
    W = W or 720; H = H or 1280
    local L = layout()
    local CASTLE, TOWERS = L.castle, L.towers
    drawGround(W, H, t)

    local items = {}
    for _, p in ipairs(L.props) do
        local it = propItem(p)
        if it then table.insert(items, it) end
    end
    -- 성 · 탑 (고른 성 모양)
    local style = Account.castleStyle or "human"
    local base = TeamArt.styleBuilding(style, "base")
    -- v0.39.0 로비 그림 마을에서는 성을 그리지 않음 (작은 탑 2개만 · 두 탑 사이를 병사가 순찰)
    if base and not L.hideCastle then
        local s = CASTLE.w / base.img:getWidth()
        table.insert(items, { y = CASTLE.y, paint = function()
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(base.img, CASTLE.x - CASTLE.w / 2, CASTLE.y - base.img:getHeight() * s, 0, s, s)
        end })
    end
    local tw = TeamArt.styleBuilding(style, "defense_tower")
    if tw and not L.hideCastle then   -- v0.39.1 로비 그림 마을: 작은 탑 2개도 없앰
        local s = 52 / tw.img:getWidth()
        for _, q in ipairs(TOWERS) do
            table.insert(items, { y = q.y, paint = function()
                love.graphics.setColor(1, 1, 1)
                love.graphics.draw(tw.img, q.x - 26, q.y - tw.img:getHeight() * s, 0, s, s)
            end })
        end
    end

    -- 주민
    local res = VillageScene.assign(Account.cardDeck)
    local tags = {}
    VillageScene.lastPos = {}
    for h, home in ipairs(VillageScene.HOMES) do
        local id = res[h]
        if id then
            local anims, kind = unitArt(id, Account)
            local pose = runAct(home.act, home, t + h * 1.37)
            -- 눌렀을 때: 깡충 + 이름표
            local tap = VillageScene.tap
            local jump = 0
            if tap and tap.home == h then
                local e = t - tap.t
                if e < 0.5 then jump = math.sin(e / 0.5 * math.pi) * 26 end
            end
            local y = pose.y - (pose.hop or 0) - jump
            VillageScene.lastPos[h] = { x = pose.x, y = y }
            if anims then
                local a = anims[pose.anim] or anims.idle
                local sc = TeamArt.kindScale(kind) * VillageScene.UNIT_SCALE
                table.insert(items, { y = pose.y, paint = function()
                    love.graphics.setColor(0, 0, 0, 0.18)
                    love.graphics.ellipse("fill", pose.x, pose.y, 16, 6)
                    love.graphics.setColor(1, 1, 1)
                    TeamArt.drawAnim(a, pose.x, y, pose.face, sc, t + h, 9, pose.prog)
                end })
            end
            -- 놀이 소품: 과녁 · 화살 · 반짝이
            if home.act == "shoot" then
                local wob = 0
                if pose.shot and pose.shot > 0.85 then wob = math.sin((pose.shot - 0.85) * 40) * 0.25 end
                if L.target then table.insert(items, { y = home.ty + 24, paint = function() drawTarget(home.tx, home.ty, wob) end }) end
                if pose.shot and pose.shot < 0.9 then
                    local k = pose.shot / 0.9
                    local ax = home.x + 20 + (home.tx - home.x - 20) * k
                    local ay = home.y - 40 + (home.ty - home.y + 40) * k - math.sin(k * math.pi) * 30
                    table.insert(items, { y = 2000, paint = function()
                        love.graphics.setColor(0.54, 0.35, 0.17); love.graphics.setLineWidth(3)
                        love.graphics.line(ax - 16, ay - 3, ax, ay)
                        love.graphics.setColor(0.8, 0.84, 0.86); love.graphics.circle("fill", ax, ay, 3)
                        love.graphics.setLineWidth(1)
                    end })
                end
            elseif home.act == "cast" and pose.spark then
                local k = pose.spark
                table.insert(items, { y = 2000, paint = function()
                    for i = 0, 5 do
                        local a = i * math.pi / 3 + k * 2
                        local r = 10 + k * 34
                        love.graphics.setColor(0.6, 0.85, 1, 1 - k)
                        love.graphics.circle("fill", home.tx + math.cos(a) * r, home.ty + math.sin(a) * r * 0.6, 4 * (1 - k) + 1)
                    end
                end })
            end
            local nm = id
            if nameOf then nm = nameOf(id) end
            table.insert(tags, { x = pose.x, y = pose.y, text = nm .. " Lv" .. levelOf(Account, id) })
        end
    end

    table.sort(items, function(a, b) return a.y < b.y end)
    for _, it in ipairs(items) do it.paint() end
    for i, sm in ipairs(L.smokes) do smoke(sm[1], sm[2], t + i * 1.4) end
    -- 수정 빛
    if L.glow then
        local g = (math.sin(t * 2) + 1) / 2
        love.graphics.setColor(0.55, 0.85, 1, 0.25 + 0.35 * g)
        love.graphics.circle("fill", L.glow[1], L.glow[2], 10 + 6 * g)
    end
    for _, tg in ipairs(tags) do nameTag(tg.x, tg.y, tg.text) end
    love.graphics.setColor(1, 1, 1)
end

-- 터치: 성을 누르면 다음 성 모양, 주민을 누르면 깡충. 처리했으면 true와 안내 문구
function VillageScene.mousepressed(x, y, Account, t)
    local L = layout()
    local CASTLE = L.castle
    if not L.hideCastle and x > CASTLE.x - CASTLE.w / 2 and x < CASTLE.x + CASTLE.w / 2 and y > CASTLE.y - 190 and y < CASTLE.y then
        local cur = Account.castleStyle or "human"
        local nextI = 1
        for i, s in ipairs(VillageScene.STYLES) do
            if s == cur then nextI = i % #VillageScene.STYLES + 1 end
        end
        Account.castleStyle = VillageScene.STYLES[nextI]
        return true, "성 모양: " .. VillageScene.STYLE_NAMES[Account.castleStyle]
    end
    for h, p in pairs(VillageScene.lastPos or {}) do
        if math.abs(x - p.x) < 30 and y < p.y + 6 and y > p.y - 70 then
            VillageScene.tap = { home = h, t = t }
            return true, nil
        end
    end
    return false, nil
end

return VillageScene
