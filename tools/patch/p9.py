from util import Ed
e=Ed()
e.rep('''local spawnSpriteFx -- 아래에서 정의 (건설 카드 적용 시 사용)''','''local spawnSpriteFx -- 아래에서 정의 (건설 카드 적용 시 사용)
local initWeather, updateWeather, drawWeatherGround, drawWeatherWorld, drawWeatherScreen  -- 날씨 (아래에서 정의)
local updateMatching, startMatching, drawMatchingScreen                                   -- 매칭 (아래에서 정의)''')
# 날씨 · 매칭 정의: drawClouds 앞에 삽입
WEATHER=r'''
-- ===== 날씨 (맵마다: 맑음 · 비 · 눈 · 눈보라 · 번개 · 비+번개 · 낙엽 바람) =====
initWeather = function()
    local w = World.weather or "clear"
    local n = (w == "rain" and 230) or (w == "thunderrain" and 330) or (w == "snow" and 150) or (w == "blizzard" and 320) or (w == "leaves" and 40) or 0
    local P = {}
    for i = 1, n do P[i] = { x = math.random() * (LandscapeW + 200), y = math.random() * LandscapeH, s = 0.5 + math.random(), ph = math.random() * 6.28 } end
    World.weatherFx = { p = P, flash = 0, bolt = nil, nextBolt = 2 + math.random() * 3, puddles = {}, t = 0 }
    if w == "rain" or w == "thunderrain" then
        for i = 1, 16 do table.insert(World.weatherFx.puddles, { x = math.random(80, World.mapW - 80), y = math.random(120, World.mapH - 60), w = math.random(26, 62) }) end
    end
end

updateWeather = function(dt)
    local W = World.weatherFx
    if not W then return end
    local w = World.weather
    W.t = W.t + dt
    for _, p in ipairs(W.p) do
        if w == "rain" or w == "thunderrain" then p.y = p.y + 1000 * dt * p.s; p.x = p.x - 170 * dt * p.s
        elseif w == "snow" then p.y = p.y + 42 * dt * p.s; p.x = p.x + math.sin(W.t * 1.5 + p.ph) * 22 * dt
        elseif w == "blizzard" then p.y = p.y + 120 * dt * p.s; p.x = p.x - 280 * dt * p.s
        elseif w == "leaves" then p.y = p.y + 40 * dt * p.s; p.x = p.x + 95 * dt * p.s + math.sin(W.t * 2 + p.ph) * 30 * dt end
        if p.y > LandscapeH + 10 then p.y = -10; p.x = math.random() * (LandscapeW + 200) end
        if p.x < -30 then p.x = LandscapeW + 20 elseif p.x > LandscapeW + 220 then p.x = -20 end
    end
    if w == "lightning" or w == "thunderrain" then
        W.nextBolt = W.nextBolt - dt
        if W.nextBolt <= 0 then
            W.nextBolt = (w == "thunderrain") and (2.5 + math.random() * 3.5) or (3 + math.random() * 4)
            local gx, gy = math.random(120, World.mapW - 120), math.random(150, World.mapH - 70)
            local pts = {}
            local x, y = gx + math.random(-80, 80), 0
            table.insert(pts, { x, y })
            while y < gy - 10 do
                y = math.min(gy, y + math.random(30, 60)); x = x + math.random(-30, 30)
                table.insert(pts, { x, y })
            end
            table.insert(pts, { gx, gy })
            W.bolt = { pts = pts, t = 0.24, gx = gx, gy = gy }
            W.flash = 0.35
            World.shake = math.max(World.shake or 0, 6)
            spawnSpriteFx("explosion_small", gx, gy - 10, 0.9, 0.5)
            spawnSpriteFx("fire2", gx, gy - 4, 0.8, 1.0, 0.1)
            SFX.play("boom", 0.25)
        end
    end
    if W.bolt then W.bolt.t = W.bolt.t - dt; if W.bolt.t <= 0 then W.bolt = nil end end
    if W.flash > 0 then W.flash = math.max(0, W.flash - dt) end
end

-- 바닥 위 (월드 좌표): 눈 덮인 땅 · 물웅덩이
drawWeatherGround = function()
    local w = World.weather
    if w == "snow" or w == "blizzard" then
        love.graphics.setColor(0.93, 0.96, 1.0, (w == "blizzard") and 0.46 or 0.38)
        love.graphics.rectangle("fill", 0, 0, World.mapW, World.mapH)
        for i = 1, 46 do
            local x = (i * 173) % World.mapW
            local y = 90 + ((i * 97) % (World.mapH - 120))
            love.graphics.setColor(1, 1, 1, 0.6)
            love.graphics.ellipse("fill", x, y, 16 + (i % 5) * 7, 5 + (i % 3) * 2)
        end
    elseif w == "rain" or w == "thunderrain" then
        local W = World.weatherFx
        local now = love.timer.getTime()
        for _, p in ipairs(W and W.puddles or {}) do
            love.graphics.setColor(0.32, 0.42, 0.58, 0.38)
            love.graphics.ellipse("fill", p.x, p.y, p.w, p.w * 0.32)
            local r = (now * 1.3 + p.x * 0.01) % 1
            love.graphics.setColor(0.8, 0.9, 1, 0.55 * (1 - r))
            love.graphics.ellipse("line", p.x + p.w * 0.25, p.y, 4 + r * 16, (4 + r * 16) * 0.35)
        end
    end
end

-- 월드 위 (월드 좌표): 번개 줄기
drawWeatherWorld = function()
    local W = World.weatherFx
    if not (W and W.bolt) then return end
    local a = math.max(0, W.bolt.t / 0.24)
    local pts = W.bolt.pts
    love.graphics.setBlendMode("add")
    for pass = 1, 2 do
        if pass == 1 then love.graphics.setColor(0.45, 0.65, 1, 0.55 * a); love.graphics.setLineWidth(10)
        else love.graphics.setColor(1, 1, 1, a); love.graphics.setLineWidth(3) end
        for i = 1, #pts - 1 do love.graphics.line(pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]) end
    end
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 0.8, 0.5 * a)
    love.graphics.circle("fill", W.bolt.gx, W.bolt.gy, 34)
    love.graphics.setBlendMode("alpha")
end

-- 화면 위 (화면 좌표): 어두움 · 빗줄기 · 눈송이 · 낙엽 · 번쩍임
drawWeatherScreen = function()
    local W = World.weatherFx
    if not W then return end
    local w = World.weather
    local dark = (w == "rain" and 0.16) or (w == "thunderrain" and 0.30) or (w == "lightning" and 0.26) or (w == "blizzard" and 0.06) or 0
    if dark > 0 then love.graphics.setColor(0.05, 0.07, 0.15, dark); love.graphics.rectangle("fill", 0, 0, LandscapeW, LandscapeH) end
    if w == "rain" or w == "thunderrain" then
        love.graphics.setLineWidth(2)
        love.graphics.setColor(0.75, 0.85, 1, 0.5)
        for _, p in ipairs(W.p) do love.graphics.line(p.x, p.y, p.x - 7 * p.s, p.y + 22 * p.s) end
        love.graphics.setLineWidth(1)
        love.graphics.setColor(0.85, 0.92, 1, 0.6)
        for i = 1, 22 do love.graphics.ellipse("line", math.random(0, LandscapeW), math.random(100, LandscapeH), 5, 1.6) end
    elseif w == "snow" or w == "blizzard" then
        love.graphics.setColor(1, 1, 1, 0.92)
        for _, p in ipairs(W.p) do local s = 2 + p.s * 2.2; love.graphics.rectangle("fill", p.x, p.y, s, s) end
        if w == "blizzard" then love.graphics.setColor(0.9, 0.95, 1, 0.14); love.graphics.rectangle("fill", 0, 0, LandscapeW, LandscapeH) end
    elseif w == "leaves" then
        for i, p in ipairs(W.p) do
            local c = (i % 3 == 0) and { 0.95, 0.55, 0.15 } or ((i % 3 == 1) and { 0.85, 0.3, 0.15 } or { 0.95, 0.8, 0.25 })
            love.graphics.setColor(c[1], c[2], c[3], 0.92)
            local r = W.t * 2 + p.ph
            local cx, cy = math.cos(r) * 5, math.sin(r) * 2.5
            love.graphics.polygon("fill", p.x - cx, p.y - cy, p.x - cy, p.y + cx * 0.5, p.x + cx, p.y + cy, p.x + cy, p.y - cx * 0.5)
        end
    end
    if W.flash > 0 then love.graphics.setColor(1, 1, 1, math.min(0.75, W.flash * 2.2)); love.graphics.rectangle("fill", 0, 0, LandscapeW, LandscapeH) end
end

-- ===== 매칭 (상대 찾기) =====
local MATCH_LANG = { { "ko", 40, "KR" }, { "en", 25, "US" }, { "ja", 20, "JP" }, { "zh", 15, "CN" } }
local MATCH_TIPS = {
    "일꾼들이 전 세계를 뛰어다니며 상대를 찾는 중...",
    "상대가 갑옷 끈을 묶는 중...",
    "양 떼가 길을 막고 있습니다. 비켜 달라고 부탁하는 중...",
    "서버 탐색 중 · KR · US · JP · CN",
    "비슷한 실력의 왕을 찾고 있습니다...",
    "상대 왕이 왕관을 고쳐 쓰는 중...",
}
local function playerPower()
    local sum, n = 0, 0
    for _, p in pairs(Account.unitProgress or {}) do sum = sum + ((p.level or 1) - 1); n = n + 1 end
    local ul = (n > 0) and (sum / n) or 0
    return ((Account.level or 1) - 1) * 0.5 + ((Account.heroLevel or 1) - 1) * 0.5 + ul * 0.8
end
-- 5경기마다: 3경기 = 비슷하거나 조금 약한 상대 · 2경기 = 조금 더 강한 상대 (순서는 섞음)
local function nextMatchStrong()
    Account.matchQueue = Account.matchQueue or {}
    if #Account.matchQueue == 0 then
        local q = { false, false, false, true, true }
        for i = #q, 2, -1 do local j = math.random(1, i); q[i], q[j] = q[j], q[i] end
        Account.matchQueue = q
    end
    local v = table.remove(Account.matchQueue, 1)
    SaveSystem.markDirty()
    return v
end
local function pickOpponent(strong)
    local r, acc, pick = math.random(1, 100), 0, MATCH_LANG[1]
    for _, L in ipairs(MATCH_LANG) do acc = acc + L[2]; if r <= acc then pick = L; break end end
    local list = MatchNames[pick[1]] or MatchNames.ko
    local p = math.floor(playerPower() + 0.5)
    local tier = strong and (p + 2 + math.random(0, 1)) or math.max(0, p - math.random(0, 1))
    local lvl = math.max(1, (Account.level or 1) + (strong and math.random(1, 4) or math.random(-2, 1)))
    local mapIndex = strong and math.random(5, 10) or math.random(1, 7)
    return { name = list[math.random(1, #list)], country = pick[3], level = lvl, tier = tier, strong = strong,
             mapIndex = mapIndex, wins = lvl * 3 + math.random(2, 40), color = nil }
end
startMatching = function()
    if UI.matching then return end
    UI.matching = { t = 0, dur = 2.8 + math.random() * 2.6, found = nil, foundT = 0, shown = "?", flick = 0, tip = math.random(1, #MATCH_TIPS) }
    SFX.play("click")
end
updateMatching = function(dt)
    local m = UI.matching
    if not m then return end
    m.t = m.t + dt
    if not m.found then
        m.flick = m.flick - dt
        if m.flick <= 0 then
            m.flick = 0.08
            local L = MATCH_LANG[math.random(1, #MATCH_LANG)]
            local lst = MatchNames[L[1]]
            m.shown = lst[math.random(1, #lst)]
        end
        if math.floor(m.t / 1.6) ~= math.floor((m.t - dt) / 1.6) then m.tip = (m.tip % #MATCH_TIPS) + 1 end
        if m.t >= m.dur then
            m.found = pickOpponent(nextMatchStrong())
            m.foundT = 0
            SFX.play("coin")
        end
    else
        m.foundT = m.foundT + dt
        if m.foundT >= 2.2 then
            World.opponent = m.found
            UI.matching = nil
            resetGame("prep")
        end
    end
end
'''
e.rep('''-- 떠다니는 구름 (그림 자체에 바닥 그림자 포함) · 어려운 맵은 많아서 시야를 가림''',WEATHER+'''
-- 떠다니는 구름 (그림 자체에 바닥 그림자 포함) · 어려운 맵은 많아서 시야를 가림''')
e.done(); print("p9 ok")
