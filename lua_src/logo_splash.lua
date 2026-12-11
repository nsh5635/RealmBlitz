-- Deckhold: Eldoria Defense 시작 로고 화면 (logo_splash.lua)
-- v0.36.0: 게임을 켤 때 나오는 로고. 방패 엠블럼 그림(art/ui/logo_deckhold.png)은 고정,
--   그 앞뒤의 병사·몬스터는 게임 스프라이트(art/units_fa)를 그대로 돌려서 움직임.
--   유닛 자리·크기는 uiconcept/gen/export_splash.py가 로고 시안에서 뽑아 아래 DATA에 넣음.
-- 하는 일은 "로고 화면 한 장 그리기" 하나뿐 (시간·건너뛰기는 LobbyUI 담당).

local LogoSplash = {}

LogoSplash.IMG = "art/ui/logo_deckhold.png"
LogoSplash.FPS = 12
LogoSplash.DATA = {
    W = 1100, H = 886,
    units = {
        { name = "fa_mage_4", anim = "Attack", frames = 10, fh = 246, x = 27.7, y = 450.8, s = 0.9543, flip = false, layer = "back", phase = 0 },
        { name = "fa_pikeman_3", anim = "Idle", frames = 10, fh = 314, x = 156.4, y = 433.6, s = 0.8927, flip = false, layer = "back", phase = 3 },
        { name = "en_e8", anim = "Walk", frames = 10, fh = 356, x = 875.2, y = 469.0, s = 0.6133, flip = true, layer = "back", phase = 2 },
        { name = "en_e10", anim = "Idle", frames = 10, fh = 242, x = 673.5, y = 435.2, s = 1.1653, flip = true, layer = "back", phase = 5 },
        { name = "fa_paladin_4", anim = "Idle", frames = 10, fh = 240, x = -26.2, y = 555.0, s = 1.1356, flip = false, layer = "front", phase = 1 },
        { name = "fa_archer_4", anim = "Attack", frames = 9, fh = 106, x = 157.7, y = 679.5, s = 1.7403, flip = false, layer = "front", phase = 4 },
        { name = "fa_warrior_4", anim = "Attack", frames = 10, fh = 312, x = 186.8, y = 464.4, s = 1.3010, flip = false, layer = "front", phase = 0 },
        { name = "en_e3", anim = "Attack", frames = 10, fh = 196, x = 578.0, y = 600.0, s = 1.4157, flip = true, layer = "front", phase = 5 },
        { name = "en_e12", anim = "Idle", frames = 10, fh = 199, x = 731.6, y = 599.8, s = 1.3010, flip = true, layer = "front", phase = 2 },
        { name = "en_e2", anim = "Attack", frames = 10, fh = 108, x = 916.2, y = 660.8, s = 1.5953, flip = true, layer = "front", phase = 7 },
    },
}

LogoSplash.img = nil
LogoSplash.sheets = {}
LogoSplash.quads = {}

local function easeOutBack(x)
    local c1 = 1.70158
    local c3 = c1 + 1
    return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function sheetOf(u)
    local key = u.name .. "/" .. u.anim
    if LogoSplash.sheets[key] == nil then
        LogoSplash.sheets[key] = false
        local path = "art/units_fa/" .. key .. ".png"
        if love.filesystem.getInfo(path) then
            local im = love.graphics.newImage(path)
            if im then
                LogoSplash.sheets[key] = im
                local qs = {}
                for i = 0, u.frames - 1 do
                    qs[i + 1] = love.graphics.newQuad(i * u.fh, 0, u.fh, u.fh, im:getWidth(), im:getHeight())
                end
                LogoSplash.quads[key] = qs
            end
        end
    end
    return LogoSplash.sheets[key], LogoSplash.quads[key]
end

-- 뒤에서 천천히 도는 햇살
local function drawRays(cx, cy, R, t, a)
    love.graphics.setColor(0.98, 0.94, 0.80, 0.55 * a)
    local n = 16
    local spin = t * 0.12
    for i = 0, n - 1 do
        local a0 = spin + i * math.pi * 2 / n
        local a1 = a0 + math.pi / n
        love.graphics.polygon("fill", cx, cy, cx + math.cos(a0) * R, cy + math.sin(a0) * R, cx + math.cos(a1) * R, cy + math.sin(a1) * R)
    end
end

local function drawUnits(layer, ox, oy, sc, t, a)
    local frameNo = math.floor(t * LogoSplash.FPS)
    for _, u in ipairs(LogoSplash.DATA.units) do
        if u.layer == layer then
            local im, qs = sheetOf(u)
            if im then
                -- 양옆에서 살짝 밀려 들어오며 나타남
                local p = math.max(0, math.min(1, (t - 0.25) / 0.5))
                local side = 1
                if u.x < LogoSplash.DATA.W / 2 then side = -1 end
                local slide = (1 - p) * (1 - p) * 120 * side
                local q = qs[(frameNo + u.phase) % u.frames + 1]
                local us = u.s * sc
                local x0 = ox + u.x * sc + slide
                local y0 = oy + u.y * sc
                love.graphics.setColor(1, 1, 1, a * p)
                if u.flip then
                    love.graphics.draw(im, q, x0 + u.fh * us, y0, 0, -us, us)
                else
                    love.graphics.draw(im, q, x0, y0, 0, us, us)
                end
            end
        end
    end
end

-- t: 로고 화면이 열린 뒤 지난 초 · a: 전체 투명도(끝날 때 어두워짐)
function LogoSplash.draw(W, H, t, a)
    if LogoSplash.img == nil then
        LogoSplash.img = false
        if love.filesystem.getInfo(LogoSplash.IMG) then LogoSplash.img = love.graphics.newImage(LogoSplash.IMG) or false end
    end
    -- 바탕: 부드러운 초록 들판 + 햇살
    love.graphics.setColor(0.55, 0.74, 0.40, a)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(0.47, 0.66, 0.33, a)
    love.graphics.rectangle("fill", 0, H * 0.72, W, H * 0.28)
    local D = LogoSplash.DATA
    local sc = (W * 0.98) / D.W
    local ox = (W - D.W * sc) / 2
    local oy = H * 0.44 - D.H * sc / 2
    drawRays(W / 2, oy + D.H * sc * 0.32, H * 0.9, t, a)
    drawUnits("back", ox, oy, sc, t, a)
    local im = LogoSplash.img
    if im then
        local p = math.min(1, t / 0.5)
        local k = 0.6 + 0.4 * easeOutBack(p)
        local bob = math.sin(t * 2.0) * 4
        local iw, ih = im:getWidth(), im:getHeight()
        local s2 = sc * D.W / iw * k
        local cx, cy = ox + D.W * sc / 2, oy + D.H * sc / 2
        love.graphics.setColor(1, 1, 1, a * math.min(1, t / 0.2))
        love.graphics.draw(im, cx - iw * s2 / 2, cy - ih * s2 / 2 + bob, 0, s2, s2)
    end
    drawUnits("front", ox, oy, sc, t, a)
end

return LogoSplash
