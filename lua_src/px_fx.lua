-- 픽셀 이펙트 (px_fx.lua) · v0.42.0
-- 하는 일은 하나: pixelfx로 뽑은 이펙트 그림 묶음(스프라이트 시트)을 전장 위에 재생.
-- B안: 부드럽게 확대(선형 필터) · 빛 이펙트는 한 번 더 "더하기 섞기"로 그려 밝은 바닥에서도 번쩍이게.
-- 이펙트 출처: pixelfx (MIT, Patch · Hugo Duprez)

local PxFx = {}

PxFx.DEFS = {
    meteor = { glow = true, file = "art/fx/px/meteor.png", fw = 261, fh = 224, cols = 7, n = 40, fps = 15, px = 150, py = 198 },
    freeze = { glow = true, center = true, file = "art/fx/px/freeze.png", fw = 261, fh = 103, cols = 7, n = 37, fps = 15, px = 22, py = 86 },
    lightning = { glow = true, file = "art/fx/px/lightning.png", fw = 235, fh = 265, cols = 8, n = 34, fps = 15, px = 117, py = 228 },
    trap = { center = true, file = "art/fx/px/trap.png", fw = 197, fh = 80, cols = 10, n = 34, fps = 15, px = 22, py = 65 },
    heal = { glow = true, file = "art/fx/px/heal.png", fw = 238, fh = 119, cols = 8, n = 37, fps = 15, px = 119, py = 86 },
    warcry = { glow = true, file = "art/fx/px/warcry.png", fw = 174, fh = 150, cols = 11, n = 28, fps = 15, px = 87, py = 123 },
    poof = { file = "art/fx/px/poof.png", fw = 95, fh = 80, cols = 21, n = 22, fps = 15, px = 45, py = 67 },
    hit = { file = "art/fx/px/hit.png", fw = 125, fh = 75, cols = 16, n = 16, fps = 30, px = 36, py = 58 },
    crit = { glow = true, file = "art/fx/px/crit.png", fw = 178, fh = 135, cols = 11, n = 25, fps = 30, px = 79, py = 104 },
    fire_hit = { glow = true, file = "art/fx/px/fire_hit.png", fw = 178, fh = 135, cols = 11, n = 22, fps = 30, px = 79, py = 104 },
    ice_hit = { file = "art/fx/px/ice_hit.png", fw = 190, fh = 112, cols = 10, n = 14, fps = 15, px = 60, py = 89 },
    zap_hit = { glow = true, file = "art/fx/px/zap_hit.png", fw = 132, fh = 108, cols = 15, n = 28, fps = 30, px = 76, py = 54 },
    wind_hit = { file = "art/fx/px/wind_hit.png", fw = 147, fh = 151, cols = 13, n = 16, fps = 15, px = 78, py = 135 },
    proj_fire = { glow = true, loop = true, file = "art/fx/px/proj_fire.png", fw = 121, fh = 57, cols = 16, n = 18, fps = 15, px = 96, py = 28 },
    proj_ice = { glow = true, loop = true, file = "art/fx/px/proj_ice.png", fw = 146, fh = 54, cols = 12, n = 12, fps = 15, px = 131, py = 27 },
    boom = { glow = true, file = "art/fx/px/boom.png", fw = 309, fh = 260, cols = 6, n = 37, fps = 15, px = 158, py = 226 },
}
PxFx.MAX = 40        -- 동시에 재생하는 이펙트 수 (넘으면 가장 오래된 것부터 지움)
PxFx.list = {}

local cache = {}
local function sheet(kind)
    local d = PxFx.DEFS[kind]
    if not d then return nil end
    if cache[kind] == nil then
        cache[kind] = false
        if love.filesystem.getInfo(d.file) then
            local ok, im = pcall(love.graphics.newImage, d.file)
            if ok and im then
                im:setFilter("linear", "linear")
                local quads = {}
                for i = 0, d.n - 1 do
                    local cx = i % d.cols
                    local cy = math.floor(i / d.cols)
                    quads[i + 1] = love.graphics.newQuad(cx * d.fw, cy * d.fh, d.fw, d.fh, im:getWidth(), im:getHeight())
                end
                cache[kind] = { img = im, quads = quads }
            end
        end
    end
    return cache[kind] or nil
end

-- 이펙트 하나 재생: kind = DEFS 이름 · (x, y) = 바닥 기준점(월드 좌표) · scale = 크기 · delay = 늦게 시작(초)
-- startT: 처음 몇 초를 건너뛰고 시작 (예: 메테오는 떨어지는 장면을 건너뛰고 바로 부딪히는 순간부터)
function PxFx.spawn(kind, x, y, scale, delay, startT)
    if not PxFx.DEFS[kind] then return end
    if #PxFx.list >= PxFx.MAX then table.remove(PxFx.list, 1) end
    local t = startT or 0
    if delay and delay > 0 then t = -delay end
    table.insert(PxFx.list, { kind = kind, x = x, y = y, scale = scale or 2, t = t })
end

-- 날아가는 마법탄 한 장 그리기 (반복 그림): ang = 날아가는 방향(라디안), t = 날아간 시간
function PxFx.drawProj(kind, x, y, ang, scale, t)
    local d = PxFx.DEFS[kind]
    local s = sheet(kind)
    if not d or not s then return false end
    local idx = (math.floor(t * d.fps) % d.n) + 1
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(s.img, s.quads[idx], x, y, ang, scale, scale, d.px, d.py)
    if d.glow then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(1, 1, 1, 0.45)
        love.graphics.draw(s.img, s.quads[idx], x, y, ang, scale, scale, d.px, d.py)
        love.graphics.setBlendMode("alpha")
    end
    love.graphics.setColor(1, 1, 1, 1)
    return true
end

-- 지금 재생 중인 같은 종류 이펙트 수 (자주 나오는 타격 불꽃이 너무 쌓이지 않게)
function PxFx.count(kind)
    local n = 0
    for _, e in ipairs(PxFx.list) do if e.kind == kind then n = n + 1 end end
    return n
end

function PxFx.clear()
    PxFx.list = {}
end

function PxFx.update(dt)
    for i = #PxFx.list, 1, -1 do
        local e = PxFx.list[i]
        e.t = e.t + dt
        local d = PxFx.DEFS[e.kind]
        if e.t >= d.n / d.fps then table.remove(PxFx.list, i) end
    end
end

-- rot: 전장이 돌아가 있으면(세로 화면) 이펙트를 똑바로 세우는 각도
function PxFx.draw(rot)
    rot = rot or 0
    for _, e in ipairs(PxFx.list) do
        if e.t >= 0 then
            local d = PxFx.DEFS[e.kind]
            local s = sheet(e.kind)
            if s then
                local idx = math.min(d.n, math.floor(e.t * d.fps) + 1)
                local ox = d.px
                if d.center then ox = d.fw / 2 end
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(s.img, s.quads[idx], e.x, e.y, rot, e.scale, e.scale, ox, d.py)
                if d.glow then
                    love.graphics.setBlendMode("add")
                    love.graphics.setColor(1, 1, 1, 0.45)
                    love.graphics.draw(s.img, s.quads[idx], e.x, e.y, rot, e.scale, e.scale, ox, d.py)
                    love.graphics.setBlendMode("alpha")
                end
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return PxFx
