-- 전직 연출 (promo_fx.lua) · v0.43.0
-- 하는 일은 하나: 카드가 합쳐지며 다음 등급으로 바뀌는 장면을 화면 맨 위에 그림.
-- 흐름 (약 3.4초): 어두워짐 → 같은 카드 3장이 날아와 합쳐짐(쿵 · 쿵 · 쿵) → 빛 모으기 → 번쩍 + 카드 뒤집힘
--                  → 새 등급 그림 · 테두리 · 빛살 · 금가루 → "전직 완료!" → 화면을 누르면 닫힘
-- 진동 · 소리는 장면 안의 정해진 순간에 한 번씩만 냄.

local CardGrade = require("card_grade")
local Haptics = require("haptics")
local SFX = require("sfx")

local PromoFx = {}

local W, H = 720, 1280
local CX, CY = 360, 560
local CW, CH = 300, 420          -- 가운데 카드 크기
local T_FLY = { 0.55, 0.75, 0.95 } -- 날아온 카드가 닿는 때
local T_CHARGE = 1.05
local T_FLASH = 1.75
local T_DONE = 2.9

PromoFx.state = nil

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
local function cardImg(id, g)
    local p = "art/cards/" .. id .. "_g" .. tostring(g) .. ".png"
    if not love.filesystem.getInfo(p) then p = "art/cards/" .. id .. "_g1.png" end
    return img(p)
end
local function clamp(x) return math.max(0, math.min(1, x)) end
local function easeOut(t) t = clamp(t); return 1 - (1 - t) * (1 - t) * (1 - t) end
local function easeIn(t) t = clamp(t); return t * t * t end

-- 전직 장면 시작: id = 유닛 · fromG → toG · name = 화면에 쓸 이름
function PromoFx.start(id, fromG, toG, name)
    local parts = {}
    for k = 1, 46 do
        local a = (k / 46) * math.pi * 2 + math.random() * 0.3
        local sp = 260 + math.random() * 520
        table.insert(parts, { a = a, sp = sp, r = 3 + math.random() * 6, life = 0.8 + math.random() * 0.9, spin = math.random() * 6 })
    end
    PromoFx.state = { id = id, from = fromG, to = toG, name = name or id, t = 0, hit = {}, flashed = false, parts = parts }
end

-- v0.43.0 건물 진화 장면: 같은 흐름(모으기 → 번쩍 → 새 모습) · 카드 대신 건물 그림 · 날아오는 것은 금빛 벽돌
function PromoFx.startBuilding(pathFrom, pathTo, name, toLv, stageName)
    PromoFx.start("", 4, 4, name)   -- 금빛 빛살
    local st = PromoFx.state
    st.bld = true
    st.pathFrom = pathFrom
    st.pathTo = pathTo
    st.toLv = toLv
    st.stageName = stageName or ""
end

function PromoFx.active()
    return PromoFx.state ~= nil
end

-- 화면을 눌렀을 때: 끝났으면 닫고 true (연출 중이면 끝 장면으로 건너뜀)
function PromoFx.tap()
    local s = PromoFx.state
    if not s then return false end
    if s.t < T_DONE then
        if s.t < T_FLASH then s.t = T_FLASH - 0.01 else s.t = T_DONE end
        return true
    end
    PromoFx.state = nil
    return true
end

function PromoFx.update(dt)
    local s = PromoFx.state
    if not s then return end
    local before = s.t
    s.t = s.t + dt
    for i = 1, 3 do
        if before < T_FLY[i] and s.t >= T_FLY[i] then
            Haptics.play("scrollEdge")
            SFX.play("hit")
        end
    end
    if before < T_CHARGE and s.t >= T_CHARGE then SFX.play("click") end
    if before < T_FLASH and s.t >= T_FLASH then
        Haptics.play("towerDown")
        SFX.play("boom")
        SFX.play("coin")
    end
end

local function frameCard(im, g, x, y, w, h, rot, sx, glow)
    local gi = CardGrade.info(g)
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.rotate(rot or 0)
    love.graphics.scale(sx or 1, 1)
    -- 테두리 (등급색) · 안쪽 종이
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", -w / 2 + 8, -h / 2 + 12, w, h, 22)
    love.graphics.setColor(gi.color[1], gi.color[2], gi.color[3])
    love.graphics.rectangle("fill", -w / 2, -h / 2, w, h, 22)
    love.graphics.setColor(1.0, 0.84, 0.43)
    love.graphics.setLineWidth(5)
    love.graphics.rectangle("line", -w / 2 + 4, -h / 2 + 4, w - 8, h - 8, 18)
    love.graphics.setLineWidth(1)
    love.graphics.setColor(0.96, 0.91, 0.80)
    love.graphics.rectangle("fill", -w / 2 + 14, -h / 2 + 14, w - 28, h - 28, 14)
    if im then
        love.graphics.setColor(1, 1, 1)
        local aw = w - 36
        local ah = h - 36
        local s = math.min(aw / im:getWidth(), ah / im:getHeight())
        love.graphics.draw(im, 0, 0, 0, s, s, im:getWidth() / 2, im:getHeight() / 2)
    end
    if glow and glow > 0 then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(1, 0.97, 0.8, glow)
        love.graphics.rectangle("fill", -w / 2, -h / 2, w, h, 22)
        love.graphics.setBlendMode("alpha")
    end
    love.graphics.pop()
end

local function bldImg(path, x, y, maxW, maxH, glow)
    local im = img(path)
    if not im then return end
    local k = math.min(maxW / im:getWidth(), maxH / im:getHeight())
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(im, x, y + maxH / 2, 0, k, k, im:getWidth() / 2, im:getHeight())
    if glow and glow > 0 then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(1, 0.95, 0.7, glow)
        love.graphics.draw(im, x, y + maxH / 2, 0, k, k, im:getWidth() / 2, im:getHeight())
        love.graphics.setBlendMode("alpha")
    end
end

local function rays(t, g, alpha)
    local gi = CardGrade.info(g)
    love.graphics.setBlendMode("add")
    for k = 0, 15 do
        local a = k / 16 * math.pi * 2 + t * 0.6
        local a2 = a + 0.10
        local r = 900
        love.graphics.setColor(gi.color[1], gi.color[2], gi.color[3], alpha * (0.22 + 0.12 * (k % 2)))
        love.graphics.polygon("fill", CX, CY, CX + math.cos(a) * r, CY + math.sin(a) * r, CX + math.cos(a2) * r, CY + math.sin(a2) * r)
    end
    love.graphics.setColor(1, 0.95, 0.75, alpha * 0.35)
    love.graphics.circle("fill", CX, CY, 260)
    love.graphics.setBlendMode("alpha")
end

local function textC(s, y, sc, col)
    local f = love.graphics.getFont()
    local w = f:getWidth(s) * sc
    local x = CX - w / 2
    love.graphics.setColor(0.08, 0.06, 0.12)
    love.graphics.print(s, x - 3, y, 0, sc, sc); love.graphics.print(s, x + 3, y, 0, sc, sc)
    love.graphics.print(s, x, y - 3, 0, sc, sc); love.graphics.print(s, x, y + 3, 0, sc, sc)
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.print(s, x, y, 0, sc, sc)
end

function PromoFx.draw()
    local s = PromoFx.state
    if not s then return end
    local t = s.t
    -- 어두운 막
    love.graphics.setColor(0.03, 0.04, 0.10, 0.82 * easeOut(t / 0.35))
    love.graphics.rectangle("fill", 0, 0, W, H)
    local oldIm = cardImg(s.id, s.from)
    local newIm = cardImg(s.id, s.to)
    local shake = 0
    for i = 1, 3 do
        local d = t - T_FLY[i]
        if d > 0 and d < 0.12 then shake = shake + (1 - d / 0.12) * 10 end
    end
    if t < T_FLASH then
        -- 빛 모으기: 빛살이 점점 세짐
        local ch = clamp((t - T_CHARGE) / (T_FLASH - T_CHARGE))
        if ch > 0 then rays(t * 3, s.to, ch * 0.8) end
        -- 날아오는 카드 3장 (왼쪽 · 오른쪽 · 아래)
        local from = { { -420, -120, -0.5 }, { 420, -80, 0.5 }, { 0, 760, 0 } }
        for i = 1, 3 do
            local k = clamp((t - (T_FLY[i] - 0.42)) / 0.42)
            if k > 0 and k < 1 then
                local e = easeIn(k)
                local fx = CX + from[i][1] * (1 - e)
                local fy = CY + from[i][2] * (1 - e)
                -- 꼬리 빛
                love.graphics.setBlendMode("add")
                love.graphics.setColor(1, 0.9, 0.55, 0.35)
                love.graphics.circle("fill", fx, fy, 60 + 40 * e)
                love.graphics.setBlendMode("alpha")
                if s.bld then
                    love.graphics.setColor(0.95, 0.72, 0.25)
                    love.graphics.push(); love.graphics.translate(fx, fy); love.graphics.rotate(from[i][3] * 3 * (1 - e))
                    love.graphics.rectangle("fill", -40, -20, 80, 40, 6)
                    love.graphics.setColor(1, 0.92, 0.6); love.graphics.rectangle("fill", -34, -16, 68, 10, 4)
                    love.graphics.pop()
                else
                    frameCard(oldIm, s.from, fx, fy, CW * 0.55, CH * 0.55, from[i][3] * (1 - e), 1, 0.3 * e)
                end
            end
        end
        -- 가운데 카드 (합쳐질 때마다 움찔 · 점점 하얗게)
        local sc = easeOut(t / 0.35)
        local pulse = 1 + 0.05 * math.sin(t * 30) * ch
        local glow = 0
        for i = 1, 3 do
            local d = t - T_FLY[i]
            if d > 0 and d < 0.25 then glow = math.max(glow, 0.7 * (1 - d / 0.25)) end
        end
        glow = math.max(glow, ch * 0.9)
        if s.bld then
            bldImg(s.pathFrom, CX + (math.random() - 0.5) * shake, CY + (math.random() - 0.5) * shake, 380 * sc * pulse, 420 * sc * pulse, glow)
        else
            frameCard(oldIm, s.from, CX + (math.random() - 0.5) * shake, CY + (math.random() - 0.5) * shake, CW * sc * pulse, CH * sc * pulse, 0, 1, glow)
        end
        local cnt = 0
        for i = 1, 3 do if t >= T_FLY[i] then cnt = cnt + 1 end end
        if cnt > 0 then
            if s.bld then textC("건물 진화 중 " .. cnt .. "/3", CY + CH / 2 + 40, 1.3, { 1, 0.9, 0.6 })
            else textC("카드 합치는 중 " .. cnt .. "/3", CY + CH / 2 + 40, 1.3, { 1, 0.9, 0.6 }) end
        end
    else
        local d = t - T_FLASH
        rays(t, s.to, 1)
        -- 금가루 터짐
        local gi = CardGrade.info(s.to)
        love.graphics.setBlendMode("add")
        for _, p in ipairs(s.parts) do
            local u = d / p.life
            if u < 1 then
                local r = p.sp * easeOut(u)
                love.graphics.setColor(1, 0.85 + 0.15 * (1 - u), 0.45, 1 - u)
                love.graphics.circle("fill", CX + math.cos(p.a) * r, CY + math.sin(p.a) * r + 120 * u * u, p.r * (1 - u * 0.5))
            end
        end
        -- 퍼지는 고리
        if d < 0.6 then
            love.graphics.setLineWidth(10 * (1 - d / 0.6) + 2)
            love.graphics.setColor(gi.color[1], gi.color[2], gi.color[3], 1 - d / 0.6)
            love.graphics.circle("line", CX, CY, 80 + 620 * easeOut(d / 0.6))
            love.graphics.setLineWidth(1)
        end
        love.graphics.setBlendMode("alpha")
        -- 카드 뒤집힘: 0~0.3초 동안 가로 폭 0 → 1, 살짝 커졌다 돌아옴
        local fl = easeOut(d / 0.3)
        local pop = 1 + 0.12 * math.max(0, 1 - d / 0.45)
        local bob = math.sin(t * 2.2) * 6
        if s.bld then
            love.graphics.push(); love.graphics.translate(CX, CY + bob); love.graphics.scale(math.max(0.02, fl), 1)
            bldImg(s.pathTo, 0, 0, 400 * pop, 440 * pop, math.max(0, 1 - d / 0.35))
            love.graphics.pop()
        else
            frameCard(newIm, s.to, CX, CY + bob, CW * pop, CH * pop, 0, math.max(0.02, fl), math.max(0, 1 - d / 0.35))
        end
        -- 글씨
        local kt = easeOut((d - 0.25) / 0.35)
        if kt > 0 then
            if s.bld then
                textC("진화 완료!", CY - CH / 2 - 130 + (1 - kt) * 40, 2.4, { 1, 0.95, 0.7 })
                textC(s.name .. "  →  " .. tostring(s.toLv) .. "단계 · " .. s.stageName, CY + CH / 2 + 40, 1.3, { 1, 0.88, 0.5 })
            else
                textC("전직 완료!", CY - CH / 2 - 130 + (1 - kt) * 40, 2.4, { 1, 0.95, 0.7 })
                textC(s.name .. "  →  " .. gi.name .. " 등급", CY + CH / 2 + 40, 1.4, { gi.color[1] * 0.6 + 0.4, gi.color[2] * 0.6 + 0.4, gi.color[3] * 0.6 + 0.4 })
                textC("체력 · 공격 +" .. math.floor(CardGrade.STAT_STEP * 100 + 0.5) .. "%", CY + CH / 2 + 100, 1.15, { 1, 1, 1 })
            end
        end
        -- 첫 순간 번쩍
        if d < 0.22 then
            love.graphics.setColor(1, 1, 0.95, 0.9 * (1 - d / 0.22))
            love.graphics.rectangle("fill", 0, 0, W, H)
        end
        if t >= T_DONE then
            local a = 0.55 + 0.45 * math.sin(t * 4)
            textC("화면을 눌러 계속", H - 170, 1.0, { a, a, a })
        end
    end
    love.graphics.setColor(1, 1, 1)
end

return PromoFx
