-- Realm Blitz 팀 컬러 아트 모듈 (team_art.lua)
-- Tiny Swords (Free Pack) + Warfare 에셋을 팀 색상별로 불러와 유닛·영웅·건물·지형·이펙트를 그립니다.
-- 에셋 폴더가 없으면 각 함수가 nil/false를 돌려주므로 기존 도형 그리기로 자동 대체됩니다.

local Manifest = require("sprite_manifest")
local TeamArt = {}

TeamArt.COLORS = { "Blue", "Red", "Yellow", "Purple", "Black" }
TeamArt.NAMES = { Blue = "파랑", Red = "빨강", Yellow = "노랑", Purple = "보라", Black = "검정" }
TeamArt.RGB = {
    Blue   = { 0.30, 0.64, 1.00 },
    Red    = { 1.00, 0.38, 0.36 },
    Yellow = { 1.00, 0.82, 0.25 },
    Purple = { 0.74, 0.48, 1.00 },
    Black  = { 0.62, 0.66, 0.76 }
}
TeamArt.AVATAR_INDEX = { Blue = 1, Red = 2, Yellow = 3, Purple = 4, Black = 5 }

local TS = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/"
local WF = "Warfare/Warfare/"

-- 건물 종류 → Free Pack 건물 이미지, 화면 표시 너비(px)
-- v0.9.0: 병영(전사·창병) · 궁술장(궁수) · 마법사 건물(수도원 그림) · 방어 타워. 공중 유닛 건물·기사 타워 삭제
TeamArt.BUILDINGS = {
    base          = { file = "Castle",    width = 212 },
    -- v0.17: 건물 20% 축소 (캐슬은 그대로 212)
    barracks      = { file = "Barracks",  width = 147 },
    archery       = { file = "Archery",   width = 147 },
    mage_tower    = { file = "Monastery", width = 122 },
    defense_tower = { file = "Tower",     width = 104 },
    griffin_nest  = { path = "art/buildings/griffin_nest/{C}.png", width = 138 }   -- v0.16 힉스필드
}

-- 유닛 종류 → 스프라이트 (에셋 1종 = 유닛 1종)
local TYPE_KIND = {
    Knight = "warrior", Lancer = "lancer", Archer = "archer", Mage = "mage",
    Griffin = "griffin", SkyKnight = "skyknight",
    Swordsman = "swordsman", Berserker = "berserker", Horseman = "horseman", King = "king",
    Special1 = "monk", Special2 = "catapult",
    PetMole = "pet_mole", PetBoar = "pet_boar", PetOwl = "pet_owl", PetFox = "pet_fox", PetTurtle = "pet_turtle", PetPuppy = "pet_puppy"
}
local TRAIT_KIND = { healer = "monk", siege = "catapult" }
function TeamArt.unitKind(unitType, trait)
    if TYPE_KIND[unitType] then return TYPE_KIND[unitType] end
    -- v0.24.0 영웅 전용 유닛: 종류 id = 그림 폴더 이름 (art/units/u_*/)
    if type(unitType) == "string" and string.sub(unitType, 1, 2) == "u_" then return unitType end
    return (trait and TRAIT_KIND[trait]) or "warrior"
end

-- 종류별 화면 크기 배율 (원본 픽셀 밀도가 같아 공통 배율을 기준으로 사용)
-- 전체 유닛 크기 배율 (1.5 = 기존의 1.5배)
TeamArt.SIZE_MULT = 1.68   -- v0.17: 2.4 → 1.68 (30% 축소 · 그리폰 계열은 KIND_SCALE로 크기 유지)
TeamArt.UNIT_SCALE = 0.48
-- v0.23.2 영웅 크기: v0.23.1의 2배에서 40% 줄임(처음의 1.2배) · 해골 병사(네크로맨서 소환)
-- v0.24.0 기본 영웅(왕국의 영웅 · king 그림)만 40% 축소: 0.74 → 0.44 (hero_* 영웅은 그대로)
-- v0.24.0 영웅 전용 유닛 12종 크기 (실제 그림 Idle 0 몸 높이 측정 · C_tools/fit_scale.py)
TeamArt.KIND_SCALE_EX = { u_lionshield = 0.36, u_lionhalberd = 0.34, u_paladin = 0.36, u_orcaxe = 0.37, u_skelknight = 0.35,
    u_wolfrider = 0.40, u_frostmage = 0.33, u_elflongbow = 0.33, u_elfdruid = 0.32,
    u_frosthawk = 0.34, u_angel = 0.33, u_wraith = 0.35 }
TeamArt.KIND_SCALE = { hero_leo = 0.43, hero_ella = 0.43, hero_sera = 0.43, hero_grom = 0.44, hero_sylva = 0.43, hero_morg = 0.43, king = 0.44, skeleton = 0.30, pawn = 0.42, catapult = 0.42, horseman = 0.46, lancer = 0.46, swordsman = 0.44, griffin = 0.40, skyknight = 0.414 }

for k, v in pairs(TeamArt.KIND_SCALE_EX) do TeamArt.KIND_SCALE[k] = v end
-- v0.31 판타지 군대 킷 크기 (Idle 몸 높이 → 화면 약 70px, 기병·큰 몸 84~88px)
-- v0.36.0 창병·지팡이 마법사·큰 모자 적은 창/지팡이까지 키로 재서 몸이 작았음 → 몸통 높이 기준으로 다시 맞춤
TeamArt.KIND_SCALE_FA = { en_e1 = 0.365, en_e10 = 0.439, en_e11 = 0.527, en_e12 = 0.405, en_e13 = 0.508, en_e14 = 0.487, en_e15 = 0.514, en_e2 = 0.496, en_e3 = 0.389, en_e4 = 0.514, en_e5 = 0.521, en_e6 = 0.31, en_e7 = 0.521, en_e8 = 0.219, en_e9 = 0.338, fa_archer_1 = 0.541, fa_archer_2 = 0.541, fa_archer_3 = 0.541, fa_archer_4 = 0.541, fa_assasin_1 = 0.49, fa_assasin_2 = 0.49, fa_assasin_3 = 0.49, fa_assasin_4 = 0.49, fa_gladiator_1 = 0.484, fa_gladiator_2 = 0.484, fa_gladiator_3 = 0.484, fa_gladiator_4 = 0.479, fa_guard_1 = 0.514, fa_guard_2 = 0.514, fa_guard_3 = 0.496, fa_guard_4 = 0.479, fa_mage_1 = 0.417, fa_mage_2 = 0.458, fa_mage_3 = 0.458, fa_mage_4 = 0.359, fa_paladin_1 = 0.455, fa_paladin_2 = 0.459, fa_paladin_3 = 0.431, fa_paladin_4 = 0.424, fa_pikeman_1 = 0.507, fa_pikeman_2 = 0.507, fa_pikeman_3 = 0.463, fa_pikeman_4 = 0.409, fa_skirmisher_1 = 0.49, fa_skirmisher_2 = 0.49, fa_skirmisher_3 = 0.496, fa_skirmisher_4 = 0.479, fa_swordman_1 = 0.508, fa_swordman_2 = 0.508, fa_swordman_3 = 0.468, fa_swordman_4 = 0.417, fa_warrior_1 = 0.479, fa_warrior_2 = 0.479, fa_warrior_3 = 0.448, fa_warrior_4 = 0.405 }
TeamArt.FA_SIZE = 1.35   -- 킷 유닛 전체 크기 (시안처럼 조금 크게)
for k, v in pairs(TeamArt.KIND_SCALE_FA) do TeamArt.KIND_SCALE[k] = v * TeamArt.FA_SIZE end

-- v0.31 유닛 그림 고르기: 우리 편 = 킷 병사(등급 1~4 그림), 상대 = 진영(고블린 · 해골)별 적
-- 게임 유닛 → 킷 병사 폴더 이름
TeamArt.FA_TROOP = { Knight = "guard", Swordsman = "swordman", Berserker = "warrior", Lancer = "pikeman", Horseman = "paladin",
    Archer = "archer", Mage = "mage", Assassin = "assasin", Gladiator = "gladiator", Skirmisher = "skirmisher",
    Special1 = "mage" }
-- 상대 진영별 게임 유닛 → 적 그림 (E1~E8 고블린 · E9~E15 해골)
TeamArt.FA_ENEMY = {
    goblin = { Knight = "e4", Swordsman = "e7", Berserker = "e5", Lancer = "e6", Horseman = "e1", Archer = "e2", Mage = "e3",
               Assassin = "e4", Gladiator = "e6", Skirmisher = "e2", Special1 = "e3", King = "e8" },
    skeleton = { Knight = "e15", Swordsman = "e11", Berserker = "e10", Lancer = "e14", Horseman = "e9", Archer = "e13", Mage = "e12",
                 Assassin = "e11", Gladiator = "e15", Skirmisher = "e13", Special1 = "e12", King = "e9" },
}
TeamArt.FACTIONS = { "goblin", "skeleton" }

local cache = {}
local shared = nil

local function exists(path) return love.filesystem.getInfo(path) ~= nil end

-- v0.23.3 렉: 경로별로 한 번만 읽음 (성공·실패 모두 기억) — 판이 시작될 때마다(색상 세트·대체 경로 등)
-- 같은 PNG를 다시 읽거나, 가져오기 캐시가 없는 PC에서 실패·오류 기록을 반복하지 않게
local imageCache = {}
local function loadImage(path)
    local c = imageCache[path]
    if c ~= nil then return c or nil end
    local img = false
    if exists(path) then
        local ok, im = pcall(love.graphics.newImage, path)
        if ok and im then im:setFilter("nearest", "nearest"); img = im end
    end
    imageCache[path] = img
    return img or nil
end

-- 가로 스트립(정사각 프레임) → 쿼드 목록
local function stripQuads(img, size)
    local w, h = img:getDimensions()
    size = size or h
    local q = {}
    -- v0.45.0 여러 줄(격자)로 담은 그림도 읽음: 왼쪽→오른쪽, 위→아래 순서
    for r = 0, math.max(1, math.floor(h / size)) - 1 do
        for i = 0, math.floor(w / size) - 1 do
            table.insert(q, love.graphics.newQuad(i * size, r * size, size, size, w, h))
        end
    end
    return q
end

local function loadAnim(def, color)
    local path = def.path:gsub("{C}", color)
    local img = loadImage(path)
    if not img then
        -- 원본 팩의 파일명 오타 대응 (예: Berserker_Attac_Red.png)
        img = loadImage((path:gsub("_Attack_", "_Attac_")))
    end
    if not img then return nil end
    return { img = img, quads = stripQuads(img, def.size), size = def.size, frames = def.frames, footY = def.footY, flip = def.flip, rs = def.rs }
end

-- 색상별 유닛·건물 세트 (처음 사용할 때 한 번만 로드)
function TeamArt.get(color)
    color = color or "Blue"
    if cache[color] ~= nil then return cache[color] or nil end
    local set = { color = color, units = {}, buildings = {}, any = false }
    local pxSet = {}
    for kind, anims in pairs(Manifest) do
        if kind == "_px" then pxSet = anims
        else
            local k = {}
            for an, def in pairs(anims) do
                local a = loadAnim(def, color)
                if a then k[an] = a; set.any = true end
            end
            if next(k) then set.units[kind] = k end
        end
    end
    -- v0.46.0 PixelLab 8방향 그림을 같은 유닛 그림 묶음에 더함 (walk_s · atk_n …)
    for kind, anims in pairs(pxSet) do
        local k = set.units[kind] or {}
        for an, def in pairs(anims) do
            local a = loadAnim(def, color)
            if a then k[an] = a; set.any = true end
        end
        set.units[kind] = k
    end
    for key, b in pairs(TeamArt.BUILDINGS) do
        local img
        if b.path then
            local bpath = b.path:gsub("{C}", color)
            img = loadImage(bpath)
        else
            img = loadImage(TS .. "Buildings/" .. color .. " Buildings/" .. b.file .. ".png")
        end
        if img then
            set.buildings[key] = { img = img, scale = b.width / img:getWidth() }
            set.any = true
        end
    end
    local idx = TeamArt.AVATAR_INDEX[color] or 1
    set.avatar = loadImage(WF .. "King/King Avatar/King_Avatar_0" .. idx .. ".png")
    cache[color] = set.any and set or false
    return set.any and set or nil
end

-- 색상과 관계없는 공용 에셋 (지형·자원·이펙트·투사체)
function TeamArt.shared()
    if shared ~= nil then return shared or nil end
    local s = { trees = {}, rocks = {}, bushes = {}, fx = {} }
    for i = 1, 4 do
        local img = loadImage(TS .. "Terrain/Resources/Wood/Trees/Tree" .. i .. ".png")
        if img then
            -- 나무 시트는 프레임 폭이 192px (Tree1·2는 192x256 세로형 프레임) → 정사각으로 자르면 나무가 뒤섞여 움직여 보임
            local w, h = img:getDimensions()
            local q = {}
            for k = 0, math.floor(w / 192) - 1 do table.insert(q, love.graphics.newQuad(k * 192, 0, 192, h, w, h)) end
            table.insert(s.trees, { img = img, quads = q, size = 192, height = h, footY = (h == 256) and 245 or 169 })
        end
        local r = loadImage(TS .. "Terrain/Decorations/Rocks/Rock" .. i .. ".png")
        if r then table.insert(s.rocks, r) end
        local b = loadImage(TS .. "Terrain/Decorations/Bushes/Bushe" .. i .. ".png")
        if b then table.insert(s.bushes, { img = b, quads = stripQuads(b, b:getHeight()), size = b:getHeight() }) end
    end
    s.goldBig = loadImage(TS .. "Terrain/Resources/Gold/Gold Stones/Gold Stone 6.png")
    s.goldSmall = loadImage(TS .. "Terrain/Resources/Gold/Gold Stones/Gold Stone 4.png")
    -- 바닥 잔디 5색 (맵 테마)
    s.ground = {}
    for c = 1, 5 do
        local tiles = loadImage(TS .. "Terrain/Tileset/Tilemap_color" .. c .. ".png")
        if tiles then
            s.ground[c] = { img = tiles, quad = love.graphics.newQuad(64, 64, 64, 64, tiles:getDimensions()) }   -- 이음매 없는 잔디 칸
        end
    end
    if s.ground[1] then s.groundImg = s.ground[1].img; s.grassQuad = s.ground[1].quad end
    -- 구름 (그림자 포함 576x256)
    s.clouds = {}
    for c = 1, 8 do
        local img = loadImage(TS .. "Terrain/Decorations/Clouds/Clouds_0" .. c .. ".png")
        if img then table.insert(s.clouds, img) end
    end
    -- 물
    s.water = loadImage(TS .. "Terrain/Tileset/Water Background color.png")
    s.waterRocks = {}
    for c = 1, 4 do
        local img = loadImage(TS .. "Terrain/Decorations/Rocks in the Water/Water Rocks_0" .. c .. ".png")
        if img then table.insert(s.waterRocks, { img = img, quads = stripQuads(img, img:getHeight()), size = img:getHeight() }) end
    end
    -- 양 (대기·이동·풀 뜯기)
    local function anim(path)
        local img = loadImage(path)
        if img then return { img = img, quads = stripQuads(img, img:getHeight()), size = img:getHeight(), footY = img:getHeight() * 0.66 } end
    end
    s.sheep = {
        idle = anim(TS .. "Terrain/Resources/Meat/Sheep/Sheep_Idle.png"),
        move = anim(TS .. "Terrain/Resources/Meat/Sheep/Sheep_Move.png"),
        grass = anim(TS .. "Terrain/Resources/Meat/Sheep/Sheep_Grass.png")
    }
    -- 장식물 (옛 팩 Deco 01~18 + 그루터기·통나무·오리)
    local OLD = "Tiny Swords/Tiny Swords (Update 010)/Deco/"
    local decoFile = {
        mushroom_s = OLD .. "01.png", mushroom_m = OLD .. "02.png", mushroom_l = OLD .. "03.png",
        pebble = OLD .. "05.png", shrub = OLD .. "08.png", grass_tuft = OLD .. "11.png",
        pumpkin_s = OLD .. "12.png", pumpkin_l = OLD .. "13.png", bone_1 = OLD .. "14.png", bone_2 = OLD .. "15.png",
        sign_skull = OLD .. "16.png", sign_arrow = OLD .. "17.png", scarecrow = OLD .. "18.png",
        stump = TS .. "Terrain/Resources/Wood/Trees/Stump 1.png", log = TS .. "Terrain/Resources/Wood/Wood Resource/Wood Resource.png",
        duck = TS .. "Terrain/Decorations/Rubber Duck/Rubber duck.png"
    }
    s.decos = {}
    for k, p in pairs(decoFile) do
        local img = loadImage(p)
        if img then
            -- 그림의 실제 밑면(불투명 픽셀 최하단)을 발 위치로 사용
            local ok, data = pcall(love.image.newImageData, p)
            local foot = img:getHeight()
            if ok and data then
                local w, h = data:getDimensions()
                for yy = h - 1, 0, -1 do
                    local found = false
                    for xx = 0, w - 1, 2 do
                        local _, _, _, a = data:getPixel(xx, yy)
                        if a > 0.5 then found = true; break end
                    end
                    if found then foot = yy + 1; break end
                end
            end
            s.decos[k] = { img = img, footY = foot }
        end
    end
    local function fx(name, file)
        local img = loadImage(TS .. "Particle FX/" .. file .. ".png")
        if img then s.fx[name] = { img = img, quads = stripQuads(img, img:getHeight()), size = img:getHeight() } end
    end
    fx("explosion", "Explosion_02"); fx("explosion_small", "Explosion_01")
    fx("fire", "Fire_01"); fx("fire2", "Fire_02"); fx("fire3", "Fire_03")
    fx("dust", "Dust_02")              -- 마법사 바람 속성 이펙트 (사용자 지정)
    fx("water", "Water Splash")        -- 마법사 물 속성 이펙트 (사용자 지정)
    -- v0.16 힉스필드 이펙트: 마법사 속성 착탄 · 그리폰 · 하늘기사단장 (가로 스트립 · 정사각 칸)
    local function fx2(name, file)
        local img = loadImage("art/fx/" .. file .. ".png")
        if img then s.fx[name] = { img = img, quads = stripQuads(img, img:getHeight()), size = img:getHeight() } end
    end
    fx2("m_fire", "mage_fire"); fx2("m_wind", "mage_wind"); fx2("m_water", "mage_water")
    fx2("griffin_claw", "griffin_claw"); fx2("sky_lance", "sky_lance")
    -- v0.24.0 치명타 별 터짐: 128x128 x 6장 가로 스트립 (없으면 main.lua에서 그려서 대신)
    fx2("crit", "crit/crit")
    if s.fx.crit then
        -- 배경이 검은(불투명) 그림이면 더하기 섞기, 투명 배경이면 보통 섞기
        local ok, data = pcall(love.image.newImageData, "art/fx/crit/crit.png")
        s.fx.crit.additive = false
        if ok and data then
            local _, _, _, ca = data:getPixel(1, 1)
            if ca > 0.5 then s.fx.crit.additive = true end
        end
    end
    -- 시전 빛 (한 장짜리)
    local function one(name, file)
        local img = loadImage("art/fx/" .. file .. ".png")
        if img then s.fx[name] = { img = img, quads = { love.graphics.newQuad(0, 0, img:getWidth(), img:getHeight(), img:getWidth(), img:getHeight()) }, size = img:getHeight() } end
    end
    one("c_fire", "cast_fire"); one("c_wind", "cast_wind"); one("c_water", "cast_water")
    s.proj = {
        p_fire = loadImage("art/fx/proj_fire.png"), p_wind = loadImage("art/fx/proj_wind.png"),
        p_water = loadImage("art/fx/proj_water.png"), p_arcane = loadImage("art/fx/proj_water.png")
    }
    local heal = loadImage(TS .. "Units/Blue Units/Monk/Heal_Effect.png")
    if heal then s.fx.heal = { img = heal, quads = stripQuads(heal, heal:getHeight()), size = heal:getHeight() } end
    s.arrow = loadImage(TS .. "Units/Blue Units/Archer/Arrow.png")
    local stone = loadImage(WF .. "Catapult/Stone Projectile/Stone_Spinning.png")
    if stone then s.stone = { img = stone, quads = stripQuads(stone, stone:getHeight()), size = stone:getHeight() } end
    -- 투석기 착탄: 돌이 부서지는 6프레임 (Stone Projectile.png)
    local hit = loadImage(WF .. "Catapult/Stone Projectile/Stone Projectile.png")
    if hit then s.fx.stone_hit = { img = hit, quads = stripQuads(hit, hit:getHeight()), size = hit:getHeight() } end
    -- 유닛 사망: 구판 Dead.png (128px 프레임 7x2 = 해골이 나타났다 사라짐)
    local dead = loadImage("Tiny Swords/Tiny Swords (Update 010)/Factions/Knights/Troops/Dead/Dead.png")
    if dead then
        local dw, dh = dead:getDimensions()
        local q = {}
        for row = 0, math.floor(dh / 128) - 1 do
            for c = 0, math.floor(dw / 128) - 1 do table.insert(q, love.graphics.newQuad(c * 128, row * 128, 128, 128, dw, dh)) end
        end
        s.fx.dead = { img = dead, quads = q, size = 128 }
    end
    -- 투석기 초상화 (팀 색 5종) — 해금 카드·UI용
    s.catapultAvatar = {}
    for i = 1, 5 do s.catapultAvatar[i] = loadImage(WF .. "Catapult/Catapult Avatar/Cataput_Avatar_0" .. i .. ".png") end
    local any = (#s.trees > 0) or s.groundImg ~= nil
    shared = any and s or false
    return any and s or nil
end

-- 애니메이션 한 프레임 그리기. x,y = 발 위치. progress(0~1)가 있으면 그 진행도의 프레임, 없으면 t로 반복 재생
-- v0.46.0 8방향: 화면 속 이동 방향(sx 오른쪽+, sy 아래+) → 그림 방향 키와 좌우 반전 여부
-- 그림은 남·남동·동·북동·북 다섯 방향만 있고 서쪽 셋은 반전해서 씀
function TeamArt.dir8(sx, sy)
    local ang = math.atan2(sy, sx)   -- 0 = 오른쪽, +pi/2 = 아래
    local sec = math.floor((ang / (math.pi / 4)) + 0.5) % 8   -- 0 동 1 남동 2 남 3 남서 4 서 5 북서 6 북 7 북동
    if sec == 0 then return "e", false
    elseif sec == 1 then return "se", false
    elseif sec == 2 then return "s", false
    elseif sec == 3 then return "se", true
    elseif sec == 4 then return "e", true
    elseif sec == 5 then return "ne", true
    elseif sec == 6 then return "n", false
    end
    return "ne", false
end

function TeamArt.drawAnim(anim, x, y, facing, scale, t, fps, progress, ymul)
    if not anim then return false end
    local n = #anim.quads
    local idx
    if progress then idx = math.min(n, math.floor(progress * n) + 1)
    else idx = math.floor((t or 0) * (fps or 8)) % n + 1 end
    local f = facing or 1
    if anim.flip then f = -f end   -- v0.31 왼쪽을 보는 그림(상대 킷 적)
    local rs = anim.rs or 1   -- v0.45.0 고해상도 그림(앞·뒷모습)은 rs배로 줄여 같은 크기로
    love.graphics.draw(anim.img, anim.quads[idx], x, y, 0, f * scale * rs, scale * rs * (ymul or 1), anim.size / 2, anim.footY)
    return true
end

-- v0.24.0 영웅 발밑 고리 · 몸 빛 등 장식 배율 (예전 king 0.74 기준으로 맞춘 값 → 지금 크기 비율)
TeamArt.KING_OLD_SCALE = 0.74
function TeamArt.heroDecoScale(kind)
    if kind == "king" then return TeamArt.KIND_SCALE.king / TeamArt.KING_OLD_SCALE end
    return 1
end

-- v0.32 진영별 성 · 탑 그림 (크래프트픽스): 우리 = human(벽돌), 상대 = 맵 데이터 enemyCastle(wooden · dark · ice)
TeamArt.STYLE_BUILDINGS = {
    human  = { base = { path = "art/buildings_fa/human_castle.png", width = 150 },  defense_tower = { path = "art/buildings_fa/human_tower.png", width = 108 },
               barracks = { path = "art/buildings_fa/kit_barracks.png", width = 112 } },   -- v0.40.0 병영 카드 (킷 탑 그림)
    wooden = { base = { path = "art/buildings_fa/wooden_castle.png", width = 150 }, defense_tower = { path = "art/buildings_fa/wooden_tower.png", width = 100 } },
    dark   = { base = { path = "art/buildings_fa/dark_castle.png", width = 160 },   defense_tower = { path = "art/buildings_fa/dark_tower.png", width = 86 } },
    ice    = { base = { path = "art/buildings_fa/ice_castle.png", width = 200 },    defense_tower = { path = "art/buildings_fa/ice_tower.png", width = 92 } },
}
-- v0.43.0 건물 진화 단계 그림: 스타일 "s1"~"s4" (캐슬 · 방어탑 각각 단계 그림)
local BuildingUp = require("building_up")
for n = 1, BuildingUp.MAX do
    TeamArt.STYLE_BUILDINGS["s" .. n] = {
        base = { path = BuildingUp.art("castle", n), width = BuildingUp.width("castle", n) },
        defense_tower = { path = BuildingUp.art("defense_tower", n), width = BuildingUp.width("defense_tower", n) },
    }
end
local styleCache = {}
function TeamArt.styleBuilding(style, key)
    local st = TeamArt.STYLE_BUILDINGS[style or "human"]
    local def = st and st[key]
    if not def then return nil end
    local ck = style .. "/" .. key
    if styleCache[ck] ~= nil then return styleCache[ck] or nil end
    local img = loadImage(def.path)
    local b = false
    if img then b = { img = img, scale = def.width / img:getWidth() } end
    styleCache[ck] = b
    return b or nil
end

-- v0.31 카드 그림 (등급별): art/cards/<카드 id>_g<등급>.png
local UnitCatalog = require("unit_catalog")
function TeamArt.cardArtPath(id, grade)
    if not UnitCatalog.gradeArt(id) then grade = 1 end   -- 고블린 · 해골은 그림 1장
    return "art/cards/" .. id .. "_g" .. tostring(grade or 1) .. ".png"
end

-- v0.38.2 카드 그림 이미지 (카드 · 카드 정보 창 · 보상 화면 공용, 부드럽게 확대)
local cardArtCache = {}
function TeamArt.cardArtImage(id, grade)
    local path = TeamArt.cardArtPath(id, grade)
    local c = cardArtCache[path]
    if c ~= nil then return c or nil end
    local img = false
    if exists(path) then
        local ok, im = pcall(love.graphics.newImage, path)
        if ok and im then im:setFilter("linear", "linear"); img = im end
    end
    cardArtCache[path] = img
    return img or nil
end

function TeamArt.kindScale(kind)
    return (TeamArt.KIND_SCALE[kind] or TeamArt.UNIT_SCALE) * TeamArt.SIZE_MULT
end

-- 플레이어 색상과 겹치지 않는 적 색상 (스테이지마다 순환)
function TeamArt.enemyColorFor(playerColor, stage)
    local others = {}
    for _, c in ipairs(TeamArt.COLORS) do
        if c ~= playerColor then table.insert(others, c) end
    end
    -- 기본 적 색상: 플레이어가 빨강이 아니면 1스테이지는 빨강부터
    if playerColor ~= "Red" then
        for i, c in ipairs(others) do
            if c == "Red" then table.remove(others, i); table.insert(others, 1, "Red"); break end
        end
    end
    return others[((math.max(1, stage or 1) - 1) % #others) + 1]
end

function TeamArt.nextColor(color, dir)
    for i, c in ipairs(TeamArt.COLORS) do
        if c == color then
            local n = #TeamArt.COLORS
            return TeamArt.COLORS[((i - 1 + (dir or 1)) % n) + 1]
        end
    end
    return "Blue"
end

-- ───────── 타일 지형 (숲길 · 고원 스타일 맵) ─────────
-- 타일맵의 물가 거품(연한 민트색)을 지운 버전: 풀밭 위에 풀밭 층을 겹칠 때 사용
local cleanTiles = {}
local function cleanTilemap(color)
    if cleanTiles[color] ~= nil then return cleanTiles[color] or nil end
    local path = TS .. "Terrain/Tileset/Tilemap_color" .. color .. ".png"
    if not exists(path) then cleanTiles[color] = false; return nil end
    local ok, data = pcall(love.image.newImageData, path)
    if not ok then cleanTiles[color] = false; return nil end
    data:mapPixel(function(x, y, r, g, b, a)
        if a > 0 and g > 0.84 and b > 0.74 then return 0, 0, 0, 0 end
        return r, g, b, a
    end)
    local img = love.graphics.newImage(data)
    img:setFilter("nearest", "nearest")
    cleanTiles[color] = img
    return img
end

-- mask[r][c] 기준 3x3 + 1칸폭 자동 타일 선택 (baseCol 0 = 평지, 5 = 고원 윗면)
local function autotile(mask, c, r, rows, cols, baseCol)
    local function m(cc, rr)
        if rr < 1 or rr > rows or cc < 1 or cc > cols then return true end
        return mask[rr][cc]
    end
    local L, R, U, D = m(c - 1, r), m(c + 1, r), m(c, r - 1), m(c, r + 1)
    local col = (not L and not R) and 3 or ((not L) and 0 or ((not R) and 2 or 1))
    local row = (not U and not D) and 3 or ((not U) and 0 or ((not D) and 2 or 1))
    return baseCol + col, row
end

local function rectMask(rects, rows, cols)
    local mask = {}
    for r = 1, rows do mask[r] = {} for c = 1, cols do mask[r][c] = false end end
    for _, rc in ipairs(rects or {}) do
        for r = rc[2] + 1, rc[4] + 1 do
            for c = rc[1] + 1, rc[3] + 1 do
                if mask[r] and c >= 1 and c <= cols then mask[r][c] = true end
            end
        end
    end
    return mask
end

-- spec = { base = 색, layers = { { color = 색, rects = {{c1,r1,c2,r2},...} }, ... }, cliffs = { {c1,r1,c2,r2, color = 색}, ... } }
-- 좌표는 0부터 시작하는 64px 타일 칸. 결과: 지형 전체를 미리 그린 Canvas (매 프레임 한 번만 그림)
function TeamArt.buildGround(spec, W, H)
    if not spec then return nil end
    local baseImg = cleanTilemap(spec.base or 3)
    if not baseImg then return nil end
    local T = 64
    local cols, rows = math.ceil(W / T), math.ceil(H / T)
    local tw, th = baseImg:getDimensions()
    local function quad(c, r) return love.graphics.newQuad(c * T, r * T, T, T, tw, th) end
    local canvas = love.graphics.newCanvas(cols * T, rows * T)
    love.graphics.push("all")
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.origin()
    love.graphics.setColor(1, 1, 1)
    -- 바탕 풀밭
    local center = quad(1, 1)
    for r = 0, rows - 1 do for c = 0, cols - 1 do love.graphics.draw(baseImg, center, c * T, r * T) end end
    -- 밝은 풀밭 길 · 꽃밭 층
    for _, layer in ipairs(spec.layers or {}) do
        local img = cleanTilemap(layer.color or 1)
        if img then
            local mask = rectMask(layer.rects, rows, cols)
            for r = 1, rows do for c = 1, cols do
                if mask[r][c] then
                    local qc, qr = autotile(mask, c, r, rows, cols, 0)
                    love.graphics.draw(img, quad(qc, qr), (c - 1) * T, (r - 1) * T)
                end
            end end
        end
    end
    -- 고원 (그림자 → 절벽 → 윗면)
    local shadowImg = loadImage(TS .. "Terrain/Tileset/Shadow.png")
    for _, cl in ipairs(spec.cliffs or {}) do
        local img = cleanTilemap(cl.color or 1)
        if img then
            local mask = rectMask({ cl }, rows, cols)
            if shadowImg then
                love.graphics.setColor(1, 1, 1, 0.8)
                for r = 1, rows do for c = 1, cols do
                    if mask[r][c] and not (mask[r + 1] and mask[r + 1][c]) then
                        love.graphics.draw(shadowImg, (c - 1) * T - T / 2, r * T - T / 2 + 10, 0, (T * 2) / shadowImg:getWidth())
                    end
                end end
                love.graphics.setColor(1, 1, 1)
            end
            for r = 1, rows do for c = 1, cols do
                if mask[r][c] and r < rows and not mask[r + 1][c] then
                    local L = c > 1 and mask[r][c - 1]; local R = c < cols and mask[r][c + 1]
                    local col = (not L and not R) and 8 or ((not L) and 5 or ((not R) and 7 or 6))
                    love.graphics.draw(img, quad(col, 4), (c - 1) * T, r * T)
                end
            end end
            for r = 1, rows do for c = 1, cols do
                if mask[r][c] then
                    local qc, qr = autotile(mask, c, r, rows, cols, 5)
                    love.graphics.draw(img, quad(qc, qr), (c - 1) * T, (r - 1) * T)
                end
            end end
        end
    end
    love.graphics.pop()
    return canvas
end

-- 고원 칸 → 통행 불가 사각형(px, 아래 절벽 한 줄 포함)
function TeamArt.cliffRects(spec)
    local out = {}
    for _, cl in ipairs((spec and spec.cliffs) or {}) do
        table.insert(out, { x = cl[1] * 64, y = cl[2] * 64, w = (cl[3] - cl[1] + 1) * 64, h = (cl[4] - cl[2] + 2) * 64 })
    end
    return out
end

return TeamArt
