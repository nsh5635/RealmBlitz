-- Realm Blitz 인트로 배경 장면 (intro_scene.lua)
-- 바다 위 섬 마을: 완성된 성 + 크게 그린 건물들 + 경비병·일꾼·양·숲·구름.
-- Tiny Swords (Free Pack) 에셋만 사용 (건설 중인 성은 구판 Update 010의 Castle_Construction).
-- IntroScene.draw(color, t) — color = 플레이어 팀 색 ("Blue" 등), t = 시간(초)

local IntroScene = {}

local TS = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/"
local OLD = "Tiny Swords/Tiny Swords (Update 010)/"
local W, H = 720, 1280
local T = 48                      -- 타일 크기 (64px 타일 x 0.75)
local S = T / 64                  -- 에셋 배율
local COLS, ROWS = 15, 27

local cache = {}
local function img(path)
    if cache[path] ~= nil then return cache[path] or nil end
    local ok, i = false, nil
    if love.filesystem.getInfo(path) then ok, i = pcall(love.graphics.newImage, path) end
    cache[path] = ok and i or false
    if ok then i:setFilter("nearest", "nearest") end
    return ok and i or nil
end
-- 가로 스트립 애니메이션 (프레임 폭 fw, 기본 = 높이)
local function strip(path, fw)
    local key = path .. "#strip"
    if cache[key] ~= nil then return cache[key] or nil end
    local i = img(path)
    if not i then cache[key] = false; return nil end
    local iw, ih = i:getDimensions()
    fw = fw or ih
    local q = {}
    for k = 0, math.floor(iw / fw) - 1 do q[#q + 1] = love.graphics.newQuad(k * fw, 0, fw, ih, iw, ih) end
    local a = { img = i, quads = q, fw = fw, fh = ih }
    cache[key] = a
    return a
end
local function anim(a, x, y, scale, t, fps, flip, footY)
    if not a then return end
    local n = #a.quads
    local idx = math.floor(t * (fps or 8)) % n + 1
    love.graphics.draw(a.img, a.quads[idx], x, y, 0, (flip and -1 or 1) * scale, scale, a.fw / 2, footY or a.fh)
end
local function still(i, x, y, scale, footY)
    if not i then return end
    love.graphics.draw(i, x, y, 0, scale, scale, i:getWidth() / 2, footY or i:getHeight())
end

-- ===== 지형: 섬(풀밭) + 뒤쪽 숲 고원 =====
local land, high = {}, {}
local function fill(g, c0, r0, c1, r1, v)
    for c = c0, c1 do g[c] = g[c] or {}; for r = r0, r1 do g[c][r] = v end end
end
local function isLand(c, r) return land[c] and land[c][r] or false end
local function isHigh(c, r) return high[c] and high[c][r] or false end
local function buildGrid()
    land, high = {}, {}
    fill(land, 0, 0, COLS - 1, ROWS - 1, false); fill(high, 0, 0, COLS - 1, ROWS - 1, false)
    fill(land, 1, 4, 13, 17, true)                                  -- 섬 본체 (y ≈ 192 ~ 864) · v0.13 아래로 1줄 확장
    for _, cr in ipairs({ { 1, 4 }, { 13, 4 }, { 1, 17 }, { 13, 17 }, { 1, 5 }, { 13, 16 } }) do land[cr[1]][cr[2]] = false end
    fill(high, 2, 4, 12, 5, true)                                   -- 뒤쪽 숲 고원 (절벽 면 = 6행)
    high[2][4], high[12][4] = false, false
end
local function autoIdx(test, c, r)
    local w, e, n, s = test(c - 1, r), test(c + 1, r), test(c, r - 1), test(c, r + 1)
    return (w and e) and 1 or ((not w and e) and 0 or ((w and not e) and 2 or 3)), (n and s) and 1 or ((not n and s) and 0 or ((n and not s) and 2 or 3))
end

local staticCanvas, staticColor
local function buildStatic(tileImg)
    buildGrid()
    local cv = love.graphics.newCanvas(W, H)
    love.graphics.push("all")
    love.graphics.setCanvas(cv); love.graphics.clear(0, 0, 0, 0); love.graphics.origin()
    love.graphics.setColor(1, 1, 1)
    local tw, th = tileImg:getDimensions()
    local function tile(sx, sy, c, r) love.graphics.draw(tileImg, love.graphics.newQuad(sx, sy, 64, 64, tw, th), c * T, r * T, 0, S, S) end
    for c = 0, COLS - 1 do for r = 0, ROWS - 1 do
        if isLand(c, r) then local cx, ry = autoIdx(isLand, c, r); tile(cx * 64, ry * 64, c, r) end
    end end
    -- 고원 그림자 · 윗면 · 절벽
    local shadow = img(TS .. "Terrain/Tileset/Shadow.png")
    if shadow then
        love.graphics.setColor(1, 1, 1, 0.45)
        for c = 0, COLS - 1 do for r = 0, ROWS - 1 do
            if isHigh(c, r) and not isHigh(c, r + 1) then love.graphics.draw(shadow, c * T + T / 2, (r + 1) * T + T / 2 + 6, 0, S, S, 96, 96) end
        end end
        love.graphics.setColor(1, 1, 1)
    end
    for c = 0, COLS - 1 do for r = 0, ROWS - 1 do
        if isHigh(c, r) then local cx, ry = autoIdx(isHigh, c, r); tile((5 + cx) * 64, ry * 64, c, r)
        elseif isHigh(c, r - 1) then
            local w, e = isHigh(c - 1, r - 1) and not isHigh(c - 1, r), isHigh(c + 1, r - 1) and not isHigh(c + 1, r)
            tile((5 + ((w and e) and 1 or ((not w and e) and 0 or ((w and not e) and 2 or 3)))) * 64, isLand(c, r) and 256 or 320, c, r)
        end
    end end
    love.graphics.pop()
    return cv
end

-- ===== 장면 오브젝트 (발 위치 기준 · y 순서로 그림) =====
local function treeAt(list, x, y, k, sc) list[#list + 1] = { kind = "tree", x = x, y = y, k = k, s = sc or 1 } end
local function sceneList(t, color)
    local L = {}
    -- 고원 위 숲 (뒤쪽 배경)
    local k = 0
    for x = 130, 590, 46 do k = k + 1; treeAt(L, x + (k % 3) * 6, 232 + (k % 2) * 10, (k % 4) + 1, 0.95) end
    -- 양옆 해안 숲
    for i, p in ipairs({ { 70, 360 }, { 60, 420 }, { 650, 360 }, { 662, 430 }, { 82, 780 }, { 640, 772 }, { 30, 560 }, { 690, 590 } }) do treeAt(L, p[1], p[2], (i % 4) + 1, 1.0) end
    -- 내 마을 (팀 색 · 크게): 가운데 완성된 성 + 주변 건물
    local B = TS .. "Buildings/" .. color .. " Buildings/"
    L[#L + 1] = { kind = "img", path = B .. "House1.png", x = 175, y = 445, s = 0.82 }
    L[#L + 1] = { kind = "img", path = B .. "House2.png", x = 300, y = 410, s = 0.7 }
    L[#L + 1] = { kind = "img", path = B .. "House3.png", x = 545, y = 445, s = 0.82 }
    L[#L + 1] = { kind = "img", path = B .. "Monastery.png", x = 112, y = 630, s = 0.66 }
    L[#L + 1] = { kind = "img", path = B .. "Tower.png", x = 612, y = 618, s = 0.78 }
    L[#L + 1] = { kind = "img", path = B .. "Barracks.png", x = 168, y = 800, s = 0.78 }
    L[#L + 1] = { kind = "img", path = B .. "Archery.png", x = 556, y = 800, s = 0.78 }
    L[#L + 1] = { kind = "castle", x = 360, y = 690 }
    -- 성문 경비병 2명
    local Wr = TS .. "Units/" .. color .. " Units/Warrior/Warrior_Idle.png"
    L[#L + 1] = { kind = "anim", path = Wr, x = 292, y = 712, s = 0.5, fps = 7, flip = false, foot = 132 }
    L[#L + 1] = { kind = "anim", path = Wr, x = 428, y = 712, s = 0.5, fps = 7.4, flip = true, foot = 132 }
    -- 일꾼: 나무 나르기 (왼쪽 나무 더미 ↔ 성) / 금 캐기 (오른쪽 금광)
    local P = TS .. "Units/" .. color .. " Units/Pawn/"
    local u = (t * 0.12) % 2; local p = (u < 1) and u or (2 - u)
    L[#L + 1] = { kind = "anim", path = (u < 1) and (P .. "Pawn_Run Wood.png") or (P .. "Pawn_Run.png"), x = 110 + p * 140, y = 720 + p * 12, s = 0.6, fps = 10, flip = (u >= 1) }
    L[#L + 1] = { kind = "anim", path = P .. "Pawn_Interact Pickaxe.png", x = 560, y = 690, s = 0.6, fps = 8, flip = true }
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Resources/Gold/Gold Stones/Gold Stone 4.png", x = 612, y = 702, s = 0.7, foot = 100 }
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Resources/Gold/Gold Stones/Gold Stone 2.png", x = 648, y = 712, s = 0.45, foot = 100 }
    for i, q in ipairs({ { 78, 712 }, { 96, 726 }, { 66, 730 } }) do
        L[#L + 1] = { kind = "img", path = TS .. "Terrain/Resources/Wood/Wood Resource/Wood Resource.png", x = q[1], y = q[2], s = 0.7 }
    end
    -- v0.13 섬 아래쪽: 밭 · 양 우리 · 나무 베는 일꾼 · 금광
    L[#L + 1] = { kind = "farm", x = 126, y = 826 }
    L[#L + 1] = { kind = "pen", x = 360, y = 822 }
    L[#L + 1] = { kind = "anim", path = TS .. "Terrain/Resources/Meat/Sheep/Sheep_Grass.png", x = 300, y = 846, s = 0.45, fps = 6, flip = false, foot = 92 }
    L[#L + 1] = { kind = "anim", path = TS .. "Terrain/Resources/Meat/Sheep/Sheep_Idle.png", x = 352, y = 856, s = 0.45, fps = 6, flip = true, foot = 92 }
    L[#L + 1] = { kind = "anim", path = TS .. "Terrain/Resources/Meat/Sheep/Sheep_Grass.png", x = 412, y = 848, s = 0.45, fps = 5, flip = true, foot = 92 }
    treeAt(L, 506, 852, 2, 0.85)
    L[#L + 1] = { kind = "anim", path = P .. "Pawn_Interact Axe.png", x = 552, y = 856, s = 0.55, fps = 9, flip = true }
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Resources/Wood/Wood Resource/Wood Resource.png", x = 588, y = 858, s = 0.55 }
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Resources/Gold/Gold Resource/Gold_Resource.png", x = 640, y = 846, s = 0.55, foot = 110 }
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Resources/Gold/Gold Stones/Gold Stone 1.png", x = 610, y = 852, s = 0.5, foot = 100 }
    -- 양 · 덤불 · 바위
    L[#L + 1] = { kind = "anim", path = TS .. "Terrain/Resources/Meat/Sheep/Sheep_Idle.png", x = 455, y = 790, s = 0.5, fps = 5, flip = true, foot = 92 }
    for i, q in ipairs({ { 205, 470 }, { 520, 470 }, { 60, 690 }, { 660, 690 }, { 236, 790 }, { 520, 800 } }) do
        L[#L + 1] = { kind = "anim", path = TS .. "Terrain/Decorations/Bushes/Bushe" .. ((i % 4) + 1) .. ".png", x = q[1], y = q[2], s = 0.5, fps = 6, foot = 92 }
    end
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Decorations/Rocks/Rock2.png", x = 680, y = 470, s = 0.6, foot = 50 }
    L[#L + 1] = { kind = "img", path = TS .. "Terrain/Decorations/Rocks/Rock3.png", x = 44, y = 488, s = 0.6, foot = 50 }
    table.sort(L, function(a, b) return a.y < b.y end)
    return L
end

-- v0.17: 힉스필드 섬 바닥 그림 (해안선·모래·광장·연못·텃밭) 위에 기본 에셋(건물·일꾼·양·나무)을 올림
local BG_PATH = "art/intro/island_bg.png"
local function drawExtras(t)
    -- 바다 반짝임
    for i = 1, 14 do
        local x = (i * 137) % 720
        local y = 880 + ((i * 89) % 380)
        local a = math.max(0, math.sin(t * 2.2 + i * 1.7))
        if a > 0.6 then
            love.graphics.setColor(1.00, 0.95, 0.66, (a - 0.6) * 2.2)
            love.graphics.rectangle("fill", x - 1, y - 5, 2, 10)
            love.graphics.rectangle("fill", x - 5, y - 1, 10, 2)
        end
    end
    -- 날아가는 새 3마리
    for i = 1, 3 do
        local bx = ((t * (26 + i * 5) + i * 260) % 900) - 90
        local by = 120 + i * 46 + math.sin(t * 1.3 + i) * 10
        local f = math.sin(t * 9 + i * 2) * 4
        love.graphics.setColor(0.15, 0.11, 0.13, 0.75)
        love.graphics.setLineWidth(2)
        love.graphics.line(bx - 7, by - f, bx, by, bx + 7, by - f)
        love.graphics.setLineWidth(1)
    end
end

local function drawChimneySmoke(x, y, t)
    for k = 0, 3 do
        local p = (t * 0.35 + k * 0.25) % 1
        love.graphics.setColor(0.98, 0.96, 0.91, 0.35 * (1 - p))
        love.graphics.circle("fill", x + math.sin(p * 5 + k) * 6, y - p * 60, 5 + p * 9)
    end
end

-- 장면 오브젝트 (건물·성·일꾼·양·나무 …) — 그림 배경일 때는 밭(그림에 있음)을 빼고 아래쪽을 조금 올림
function IntroScene.drawObjects(color, t, painted)
    local trees = { strip(TS .. "Terrain/Resources/Wood/Trees/Tree1.png", 192), strip(TS .. "Terrain/Resources/Wood/Trees/Tree2.png", 192),
                    strip(TS .. "Terrain/Resources/Wood/Trees/Tree3.png", 192), strip(TS .. "Terrain/Resources/Wood/Trees/Tree4.png", 192) }
    for _, o in ipairs(sceneList(t, color)) do
        love.graphics.setColor(1, 1, 1)
        if painted and o.y >= 816 then o.y = o.y - 30 end
        if painted and o.kind == "farm" then o.kind = "skip" end
        if o.kind == "tree" then
            local a = trees[o.k]
            if a then anim(a, o.x, o.y, 0.55 * o.s, t + o.x * 0.013, 6, false, (a.fh == 256) and 205 or 165) end
        elseif o.kind == "img" then
            local i = img(o.path)
            if i then
                love.graphics.setColor(0, 0, 0, 0.18); love.graphics.ellipse("fill", o.x, o.y - 2, i:getWidth() * o.s * 0.4, 6)
                love.graphics.setColor(1, 1, 1); still(i, o.x, o.y, o.s, o.foot)
            end
        elseif o.kind == "castle" then
            local castle = img(TS .. "Buildings/" .. color .. " Buildings/Castle.png")
            love.graphics.setColor(0, 0, 0, 0.22); love.graphics.ellipse("fill", o.x, o.y - 2, 150, 12)
            love.graphics.setColor(1, 1, 1)
            if castle then still(castle, o.x, o.y + 8, 1.05, 248) end
        elseif o.kind == "farm" then
            -- 밭: 갈아 놓은 흙 이랑 + 새싹
            love.graphics.setColor(0.47, 0.30, 0.18); love.graphics.rectangle("fill", o.x - 64, o.y - 18, 128, 44, 6)
            for r = 0, 3 do
                love.graphics.setColor(0.36, 0.22, 0.16); love.graphics.rectangle("fill", o.x - 60, o.y - 14 + r * 11, 120, 4, 2)
                for k = 0, 6 do
                    local sway = math.sin(t * 2 + k + r) * 1.5
                    love.graphics.setColor(0.43, 0.73, 0.28); love.graphics.rectangle("fill", o.x - 54 + k * 17 + sway, o.y - 20 + r * 11, 4, 7, 2)
                    love.graphics.setColor(0.58, 0.86, 0.38); love.graphics.rectangle("fill", o.x - 56 + k * 17 + sway, o.y - 19 + r * 11, 3, 3, 1)
                end
            end
        elseif o.kind == "pen" then
            -- 양 우리: 나무 울타리
            local x0, x1, y0, y1 = o.x - 92, o.x + 92, o.y - 14, o.y + 40
            love.graphics.setColor(0.44, 0.27, 0.15)
            love.graphics.rectangle("fill", x0, y0, x1 - x0, 4); love.graphics.rectangle("fill", x0, y0 + 12, x1 - x0, 3)
            love.graphics.rectangle("fill", x0, y1, 70, 4); love.graphics.rectangle("fill", x1 - 70, y1, 70, 4)
            love.graphics.rectangle("fill", x0, y1 + 10, 70, 3); love.graphics.rectangle("fill", x1 - 70, y1 + 10, 70, 3)
            for k = 0, 8 do
                local px = x0 + k * ((x1 - x0) / 8)
                love.graphics.setColor(0.55, 0.36, 0.21); love.graphics.rectangle("fill", px - 3, y0 - 8, 6, 26, 2)
                if k <= 3 or k >= 5 then love.graphics.rectangle("fill", px - 3, y1 - 8, 6, 26, 2) end
            end
            love.graphics.rectangle("fill", x0 - 3, y0, 6, y1 - y0 + 14); love.graphics.rectangle("fill", x1 - 3, y0, 6, y1 - y0 + 14)
        elseif o.kind == "anim" then
            local a = strip(o.path)
            if a then
                love.graphics.setColor(0, 0, 0, 0.18); love.graphics.ellipse("fill", o.x, o.y - 2, 14, 4)
                love.graphics.setColor(1, 1, 1); anim(a, o.x, o.y, o.s, t, o.fps, o.flip, o.foot or 132)
            end
        end
    end
end

function IntroScene.draw(color, t, tileColor)
    color = color or "Blue"
    local bg = img(BG_PATH)
    if bg then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(bg, 0, 0, 0, W / bg:getWidth(), H / bg:getHeight())
        drawExtras(t)
        IntroScene.drawObjects(color, t, true)
        drawChimneySmoke(175, 360, t); drawChimneySmoke(545, 360, t + 1.3)
        return true
    end
    local water = img(TS .. "Terrain/Tileset/Water Background color.png")
    local tiles = img(TS .. "Terrain/Tileset/Tilemap_color" .. (tileColor or 1) .. ".png")
    if not (water and tiles) then return false end
    -- 바다
    love.graphics.setColor(1, 1, 1)
    local ww = water:getWidth()
    for x = 0, W, ww * S do for y = 0, H, ww * S do love.graphics.draw(water, x, y, 0, S, S) end end
    if not staticCanvas or staticColor ~= tileColor then staticCanvas = buildStatic(tiles); staticColor = tileColor end
    -- 해안 거품 (움직임)
    local foam = strip(TS .. "Terrain/Tileset/Water Foam.png", 192)
    if foam then
        local fi = math.floor(t * 10) % #foam.quads + 1
        for c = 0, COLS - 1 do for r = 0, ROWS - 1 do
            if isLand(c, r) and (not isLand(c - 1, r) or not isLand(c + 1, r) or not isLand(c, r - 1) or not isLand(c, r + 1)) then
                love.graphics.draw(foam.img, foam.quads[fi], c * T + T / 2, r * T + T / 2, 0, S, S, 96, 96)
            end
        end end
    end
    love.graphics.draw(staticCanvas, 0, 0)
    -- 물속 바위
    local wr = strip(TS .. "Terrain/Decorations/Rocks in the Water/Water Rocks_01.png")
    if wr then
        for _, q in ipairs({ { 30, 250 }, { 690, 300 }, { 22, 850 }, { 700, 860 } }) do anim(wr, q[1], q[2], 0.7, t + q[1] * 0.01, 8, false) end
    end
    IntroScene.drawObjects(color, t, false)
    -- v0.13 바다: 나무 부두 · 고무 오리 · 물 위 바위 · 뛰어오르는 물고기 (아래쪽 빈 바다)
    local dx, dy = 556, 1070
    love.graphics.setColor(0, 0, 0, 0.18); love.graphics.rectangle("fill", dx + 6, dy + 8, 164, 46)
    for k = 0, 2 do
        love.graphics.setColor(0.36, 0.22, 0.16); love.graphics.rectangle("fill", dx + 8 + k * 70, dy + 28, 8, 40)
    end
    for k = 0, 9 do
        love.graphics.setColor((k % 2 == 0) and 0.66 or 0.58, (k % 2 == 0) and 0.45 or 0.39, (k % 2 == 0) and 0.24 or 0.20)
        love.graphics.rectangle("fill", dx + k * 16, dy, 15, 36)
    end
    love.graphics.setColor(0.36, 0.22, 0.16); love.graphics.rectangle("fill", dx, dy - 2, 162, 4)
    -- 부두 끝 낚시하는 일꾼
    local fp = strip(TS .. "Units/" .. color .. " Units/Pawn/Pawn_Idle.png")
    if fp then love.graphics.setColor(1, 1, 1); anim(fp, dx + 132, dy + 22, 0.45, t, 6, false, 140) end
    love.graphics.setColor(0.32, 0.19, 0.15); love.graphics.setLineWidth(2)
    love.graphics.line(dx + 142, dy - 18, dx + 188, dy - 46); love.graphics.line(dx + 188, dy - 46, dx + 196, dy + 48 + math.sin(t * 2) * 3)
    love.graphics.setLineWidth(1)
    -- 고무 오리 (3프레임)
    local duck = strip(TS .. "Terrain/Decorations/Rubber Duck/Rubber duck.png", 32)
    if duck then
        love.graphics.setColor(1, 1, 1)
        anim(duck, 640 + math.sin(t * 0.6) * 30, 1150 + math.sin(t * 2) * 2, 1.3, t, 4, math.cos(t * 0.6) < 0, 26)
    end
    -- 물 위 바위
    local wr2 = strip(TS .. "Terrain/Decorations/Rocks in the Water/Water Rocks_03.png")
    local wr3 = strip(TS .. "Terrain/Decorations/Rocks in the Water/Water Rocks_04.png")
    if wr2 then anim(wr2, 520, 1168, 0.6, t, 8, false) end
    if wr3 then anim(wr3, 700, 1040, 0.55, t + 1, 8, false); anim(wr3, 18, 1180, 0.5, t + 2, 8, true) end
    -- 뛰어오르는 물고기 (포물선 + 물보라)
    for i = 1, 2 do
        local period = 3.2 + i * 0.9
        local ph = ((t + i * 1.7) % period) / 1.1
        local fx0 = (i == 1) and 520 or 0
        local fy0 = (i == 1) and 1186 or 886
        if ph < 1 then
            local fx = fx0 + ph * 60
            local fy = fy0 - math.sin(ph * math.pi) * 46
            local ang = (ph - 0.5) * 2.2
            love.graphics.push(); love.graphics.translate(fx, fy); love.graphics.rotate(ang)
            love.graphics.setColor(0.90, 0.57, 0.23); love.graphics.ellipse("fill", 0, 0, 11, 5)
            love.graphics.polygon("fill", -9, 0, -17, -6, -17, 6)
            love.graphics.setColor(1, 1, 1); love.graphics.circle("fill", 6, -1, 1.6)
            love.graphics.pop()
        elseif ph < 1.35 then
            local k = (ph - 1) / 0.35
            love.graphics.setColor(1, 1, 1, 0.8 * (1 - k))
            love.graphics.ellipse("line", fx0 + 60, fy0, 6 + k * 16, 2 + k * 5)
            love.graphics.ellipse("line", fx0, fy0, 4 + k * 10, 1 + k * 3)
        end
    end
    -- 흘러가는 구름 (그림자 포함 이미지)
    for i = 1, 3 do
        local cl = img(TS .. "Terrain/Decorations/Clouds/Clouds_0" .. (i + 2) .. ".png")
        if cl then
            local x = ((t * (8 + i * 3) + i * 300) % (W + 500)) - 300
            love.graphics.setColor(1, 1, 1, 0.55)
            love.graphics.draw(cl, x, 250 + i * 150, 0, 0.6, 0.6, cl:getWidth() / 2, cl:getHeight() / 2)
        end
    end
    love.graphics.setColor(1, 1, 1)
    return true
end

return IntroScene
