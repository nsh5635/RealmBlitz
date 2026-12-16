-- 전투 시작 로딩(VS) 화면 (vs_screen.lua) · v0.41.0
-- 하는 일은 하나: 매칭 화면을 그림. AI 장면 그림 없이 우리 에셋만 씀.
--   위 = 상대(빨간 판) · 아래 = 나(로열 블루 판) · 가운데 대각선 금빛 띠
--   상대를 찾으면: 위 판이 내려와 맞물림 → 상대 유닛이 들어옴 → VS가 "쿵" → 로고 · 이름판 → 로딩 바
-- ctx = { t(전체 시간), ft(찾은 뒤 시간 · 못 찾았으면 nil), dur(찾은 뒤 전투까지), myName, myInfo, myFace, myGrade,
--         myUnits = {id,...}, oppName, oppInfo, oppRace("goblin"|"skeleton"), oppUnits = {id,...}, searching(글) }

local VsScreen = {}

local W, H = 720, 1280
local SLOPE = 100
local imgs = {}
local function img(path)
    if imgs[path] == nil then
        imgs[path] = false
        if love.filesystem.getInfo(path) then
            local ok, im = pcall(love.graphics.newImage, path)
            if ok and im then im:setFilter("linear", "linear"); imgs[path] = im end
        end
    end
    return imgs[path] or nil
end
local function clamp(x) return math.max(0, math.min(1, x)) end
local function easeOut(t) t = clamp(t); return 1 - (1 - t) * (1 - t) * (1 - t) end
local function easeBack(t, s)
    t = clamp(t) - 1
    return t * t * ((s + 1) * t + s) + 1
end
local function unitImg(id)   -- id 예: "Knight_g2" (배경 없는 카드 그림)
    return img("art/cards_cut/" .. id .. ".png")
end

-- 대각선 경계 아래/위로 자른 다각형 (스텐실 없이): top = 경계 위쪽(상대 판)
local function bnd(x, oy) return oy + H / 2 + SLOPE / 2 - SLOPE * x / W end
local function clipPoly(pts, top, oy)
    local out = {}
    local n = #pts / 2
    local function inside(x, y)
        if top then return y <= bnd(x, oy) end
        return y >= bnd(x, oy)
    end
    for k = 1, n do
        local x1, y1 = pts[k * 2 - 1], pts[k * 2]
        local j = (k % n) + 1
        local x2, y2 = pts[j * 2 - 1], pts[j * 2]
        local in1 = inside(x1, y1)
        local in2 = inside(x2, y2)
        if in1 then table.insert(out, x1); table.insert(out, y1) end
        if in1 ~= in2 then
            -- 선분과 경계의 교점: y - bnd(x) = 0 (일차식)
            local f1 = y1 - bnd(x1, oy)
            local f2 = y2 - bnd(x2, oy)
            local u = f1 / (f1 - f2)
            table.insert(out, x1 + (x2 - x1) * u); table.insert(out, y1 + (y2 - y1) * u)
        end
    end
    return out
end
-- 판 (위 = 빨강 · 아래 = 파랑): 세로 그라데이션 + 마름모 금실
local function panel(top, oy)
    for k = 0, 31 do
        local u = k / 31
        if top then love.graphics.setColor(0.47 + u * 0.30, 0.09 + u * 0.12, 0.11 + u * 0.06)
        else love.graphics.setColor(0.17 + (1 - u) * 0.12, 0.33 + (1 - u) * 0.12, 0.72 - u * 0.20) end
        local y0 = oy + k * H / 32
        local y1 = y0 + H / 32 + 1
        local p = clipPoly({ 0, y0, W, y0, W, y1, 0, y1 }, top, oy)
        if #p >= 6 then love.graphics.polygon("fill", p) end
    end
    love.graphics.setColor(1.0, 0.85, 0.45, 0.13)
    for k = -16, 24 do
        for _, d in ipairs({ 1, -1 }) do
            local x0 = k * 80
            local x1 = x0 + d * H
            -- 얇은 띠(폭 2)로 그려서 같은 방식으로 자름
            local p = clipPoly({ x0, oy, x0 + 2, oy, x1 + 2, oy + H, x1, oy + H }, top, oy)
            if #p >= 6 then love.graphics.polygon("fill", p) end
        end
    end
end

local function drawOneUnit(id, i, baseY, fromLeft, t0, t, flip)
    local im = unitImg(id)
    if not im then return end
    local k = easeBack((t - t0 - i * 0.06) / 0.35, 1.3)
    local w = 300
    if i == 2 then w = 380 end
    local s = w / im:getWidth()
    local x = 0
    if i == 2 then x = W / 2 - w / 2 end
    if i == 3 then x = W - w end
    local dir = 1
    if fromLeft then dir = -1 end
    local off = dir * W * (1 - k)
    local bob = math.sin(t * 3.2 + i * 1.7) * 4
    local y = baseY - im:getHeight() * s + bob
    local sx = s
    local ox = 0
    if flip then sx = -s; ox = im:getWidth() end
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.draw(im, x + off + 6, y + 10, 0, sx, s, ox, 0)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(im, x + off, y, 0, sx, s, ox, 0)
end
local function drawUnits(list, baseY, fromLeft, t0, t, flip)
    if list[1] then drawOneUnit(list[1], 1, baseY, fromLeft, t0, t, flip) end
    if list[3] then drawOneUnit(list[3], 3, baseY, fromLeft, t0, t, flip) end
    if list[2] then drawOneUnit(list[2], 2, baseY, fromLeft, t0, t, flip) end
end

local function plateLine(s, tx, tw, cy, sc, col)
    local f = love.graphics.getFont()
    local w = f:getWidth(s) * sc
    if w > tw then sc = sc * tw / w end
    local yy = cy - f:getAscent() * 0.65 * sc
    love.graphics.setColor(0.08, 0.06, 0.12)
    love.graphics.print(s, tx - 2, yy, 0, sc, sc); love.graphics.print(s, tx + 2, yy, 0, sc, sc)
    love.graphics.print(s, tx, yy - 2, 0, sc, sc); love.graphics.print(s, tx, yy + 2, 0, sc, sc)
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.print(s, tx, yy, 0, sc, sc)
end

local function namePlate(x, y, name, info, faceUnit, faceGrade, red)
    local pl = img("art/ui_kit/lobbyA/plate_blue.png")
    local pw = 470
    local ph = 130
    if pl then
        ph = pw * pl:getHeight() / pl:getWidth()
        love.graphics.setColor(0, 0, 0, 0.3); love.graphics.draw(pl, x + 4, y + 8, 0, pw / pl:getWidth(), ph / pl:getHeight())
        if red then love.graphics.setColor(1.0, 0.62, 0.62) else love.graphics.setColor(1, 1, 1) end
        love.graphics.draw(pl, x, y, 0, pw / pl:getWidth(), ph / pl:getHeight())
    end
    local face = img("art/avatars/av_" .. (faceUnit or "Knight") .. "_g" .. tostring(faceGrade or 1) .. ".png")
    local fs = ph * 0.80
    if face then love.graphics.setColor(1, 1, 1); love.graphics.draw(face, x + pw * 0.135 - fs / 2, y + ph / 2 - fs / 2, 0, fs / face:getWidth(), fs / face:getHeight()) end
    local tx = x + pw * 0.33
    local tw = pw * 0.60
    plateLine(name or "", tx, tw, y + ph * 0.38, 1.2, { 1, 1, 1 })
    plateLine(info or "", tx, tw, y + ph * 0.70, 0.75, { 1.0, 0.88, 0.55 })
end

function VsScreen.draw(ctx)
    local t = ctx.t or 0
    local ft = ctx.ft
    love.graphics.setColor(0.05, 0.06, 0.12)
    love.graphics.rectangle("fill", 0, 0, W, H)
    -- 아래(나): 처음부터 들어와 있음
    local kb = easeOut(t / 0.45)
    local by = (1 - kb) * H / 2
    panel(false, by)
    drawUnits(ctx.myUnits or {}, by + H - 330, true, 0.15, t, false)
    -- 위(상대): 찾은 뒤 내려옴
    local cy = H / 2
    local shake = 0
    if ft then
        local kt = easeOut(ft / 0.35)
        local ty = -(1 - kt) * H / 2
        panel(true, ty)
        drawUnits(ctx.oppUnits or {}, ty + H / 2 - SLOPE / 2 + 10, false, 0.2, ft, true)
        if ft > 0.7 and ft < 1.0 then shake = math.sin(ft * 90) * 8 * (1.0 - ft) / 0.3 end
    else
        -- 찾는 중: 위는 어두운 판 + 깜빡이는 이름
        love.graphics.setColor(0.10, 0.10, 0.18)
        love.graphics.polygon("fill", 0, 0, W, 0, W, H / 2 - SLOPE / 2, 0, H / 2 + SLOPE / 2)
        local f = love.graphics.getFont()
        local s = ctx.searching or "상대를 찾는 중..."
        local a = 0.6 + 0.4 * math.sin(t * 5)
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.printf(s, 0, 360, W / 1.5, "center", 0, 1.5, 1.5)
    end
    -- 가운데 금빛 띠
    local gk = 1
    if ft then gk = easeOut((ft - 0.3) / 0.25) end
    if gk > 0 then
        local th = 15 * gk
        love.graphics.setColor(1.0, 0.84, 0.43)
        love.graphics.polygon("fill", 0, cy + SLOPE / 2 - th, W, cy - SLOPE / 2 - th, W, cy - SLOPE / 2 + th, 0, cy + SLOPE / 2 + th)
        local sx = ((t * 0.6) % 1.0) * (W + 300) - 150
        local y0 = cy + SLOPE / 2 - SLOPE * sx / W
        local y1 = cy + SLOPE / 2 - SLOPE * (sx + 50) / W
        local y2 = cy + SLOPE / 2 - SLOPE * (sx + 30) / W
        local y3 = cy + SLOPE / 2 - SLOPE * (sx - 20) / W
        love.graphics.setColor(1, 1, 0.92, 0.65)
        love.graphics.polygon("fill", sx, y0 - th, sx + 50, y1 - th, sx + 30, y2 + th, sx - 20, y3 + th)
    end
    -- 내 이름판 (아래)
    local kn = easeOut((t - 0.25) / 0.35)
    namePlate(24 - W * (1 - kn), H - 380, ctx.myName, ctx.myInfo, ctx.myFace, ctx.myGrade, false)
    if ft then
        -- VS 쿵
        if ft >= 0.7 then
            local vs = img("art/ui/vs_emblem.png")
            if vs then
                local kv = easeBack((ft - 0.7) / 0.3, 2.4)
                local vw = 320 * kv * (1 + 0.03 * math.sin(t * 4))
                if vw > 4 then
                    local s = vw / vs:getWidth()
                    love.graphics.setColor(0, 0, 0, 0.35)
                    love.graphics.draw(vs, W / 2 + shake + 8, cy + 12, 0, s, s, vs:getWidth() / 2, vs:getHeight() / 2)
                    love.graphics.setColor(1, 1, 1)
                    love.graphics.draw(vs, W / 2 + shake, cy, 0, s, s, vs:getWidth() / 2, vs:getHeight() / 2)
                end
            end
            if ft < 0.82 then
                love.graphics.setColor(1, 0.98, 0.86, 0.6 * (1 - (ft - 0.7) / 0.12))
                love.graphics.rectangle("fill", 0, 0, W, H)
            end
        end
        -- 로고 · 상대 이름판
        local lg = img("art/ui/logo_deckhold.png")
        if lg and ft >= 0.8 then
            local kl = easeBack((ft - 0.8) / 0.35, 1.7)
            local lw = 260
            local s = lw / lg:getWidth()
            local lh = lg:getHeight() * s
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(lg, W / 2 - lw / 2, -lh + (lh + 20) * kl, 0, s, s)
        end
        local ko = easeOut((ft - 0.85) / 0.35)
        namePlate(W - 494 + W * (1 - ko), 190, ctx.oppName, ctx.oppInfo, ctx.oppFace, 1, true)
        -- 로딩 바
        local p = clamp((ft - 0.9) / math.max(0.1, (ctx.dur or 2.2) - 1.0))
        local bx, byy, bw, bh = 100, H - 110, W - 200, 28
        love.graphics.setColor(1.0, 0.84, 0.43); love.graphics.rectangle("fill", bx - 4, byy - 4, bw + 8, bh + 8, 18)
        love.graphics.setColor(0.06, 0.10, 0.25); love.graphics.rectangle("fill", bx, byy, bw, bh, 14)
        love.graphics.setColor(0.43, 0.80, 0.96); love.graphics.rectangle("fill", bx + 3, byy + 3, (bw - 6) * p, bh - 6, 11)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("상대를 찾았습니다! 전장으로 이동 중... " .. math.floor(p * 100) .. "%", 0, H - 64, W / 1.05, "center", 0, 1.05, 1.05)
    end
    love.graphics.setColor(1, 1, 1)
end

return VsScreen
