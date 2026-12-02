-- Realm Blitz 절차적 효과음 모듈 (sfx.lua)
-- 외부 음원 파일 없이 코드로 짧은 효과음을 합성합니다.
-- 추후 실제 음원(.ogg/.wav)이 준비되면 SFX.FILES 경로에 넣기만 하면 자동으로 대체됩니다.

local SFX = {}

SFX.enabled = true
SFX.sources = {}
SFX.cooldowns = {}
SFX.volume = 0.55

-- 실제 음원 파일이 있으면 우선 사용 (예: sfx/hit.ogg)
SFX.FILES = {
    hit = "sfx/hit.ogg", build = "sfx/build.ogg", skill = "sfx/skill.ogg",
    click = "sfx/click.ogg", win = "sfx/win.ogg", lose = "sfx/lose.ogg",
    coin = "sfx/coin.ogg", death = "sfx/death.ogg", boom = "sfx/boom.ogg",
    arrow = "sfx/arrow.ogg", hero = "sfx/hero.ogg", pet = "sfx/pet.ogg"   -- v0.20 Higgsfield 효과음 (Mirelo · ElevenLabs)
}

-- 최소 재생 간격 (같은 효과음이 프레임마다 겹쳐 시끄러워지는 것 방지)
SFX.MIN_GAP = { arrow = 0.09, skill = 0.15, hit = 0.07, coin = 0.12, death = 0.08, boom = 0.12, m_fire = 0.1, m_wind = 0.1, m_water = 0.1 }

-- 효과음별 크기 (자주 나는 소리는 작게)
SFX.VOL = { hit = 0.55, arrow = 0.45, death = 0.6, click = 0.8, win = 1.8, lose = 1.8, hero = 1.5, pet = 1.4 }

local RATE = 22050

local function synth(duration, fn)
    local count = math.floor(duration * RATE)
    local sd = love.sound.newSoundData(count, RATE, 16, 1)
    for i = 0, count - 1 do
        local t = i / RATE
        local p = i / count
        local v = fn(t, p)
        if v > 1 then v = 1 elseif v < -1 then v = -1 end
        sd:setSample(i, v)
    end
    return love.audio.newSource(sd, "static")
end

local function sq(x) return (math.sin(x) >= 0) and 1 or -1 end

local function makeDefaults()
    local twoPi = math.pi * 2
    return {
        hit = function()
            return synth(0.06, function(t, p)
                return (math.random() * 2 - 1) * (1 - p) * 0.45 + math.sin(twoPi * 180 * t) * (1 - p) * 0.3
            end)
        end,
        click = function()
            return synth(0.05, function(t, p) return sq(twoPi * 880 * t) * (1 - p) * 0.25 end)
        end,
        coin = function()
            return synth(0.14, function(t, p)
                local f = (p < 0.35) and 988 or 1319
                return sq(twoPi * f * t) * (1 - p) * 0.22
            end)
        end,
        build = function()
            return synth(0.28, function(t, p)
                local thud = math.sin(twoPi * (110 - 60 * p) * t) * (1 - p) * 0.7
                local noise = (math.random() * 2 - 1) * math.max(0, 1 - p * 4) * 0.25
                return thud + noise
            end)
        end,
        skill = function()
            return synth(0.55, function(t, p)
                local f = 240 + 520 * p
                return (math.sin(twoPi * f * t) * 0.45 + (math.random() * 2 - 1) * 0.25) * (1 - p) ^ 1.4
            end)
        end,
        boom = function()
            return synth(0.40, function(t, p)
                return ((math.random() * 2 - 1) * 0.8 + math.sin(twoPi * 55 * t) * 0.5) * (1 - p) ^ 2
            end)
        end,
        -- v0.16 마법사 속성 타격음
        m_fire = function()
            return synth(0.30, function(t, p)
                local crack = (math.random() * 2 - 1) * (1 - p) ^ 1.5 * 0.6
                local body = math.sin(twoPi * (90 - 40 * p) * t) * (1 - p) * 0.45
                return crack + body
            end)
        end,
        m_wind = function()
            local f = { lp = 0 }
            return synth(0.32, function(t, p)
                local n = math.random() * 2 - 1
                local a = 0.08 + 0.5 * math.sin(math.pi * p)
                f.lp = f.lp + (n - f.lp) * a
                return f.lp * math.sin(math.pi * p) * 0.9
            end)
        end,
        m_water = function()
            return synth(0.28, function(t, p)
                local f = 300 + 900 * (1 - p) + math.sin(twoPi * 22 * t) * 180
                return math.sin(twoPi * f * t) * (1 - p) ^ 2 * 0.35 + (math.random() * 2 - 1) * (1 - p) ^ 3 * 0.25
            end)
        end,
        death = function()
            return synth(0.16, function(t, p) return math.sin(twoPi * (420 - 300 * p) * t) * (1 - p) * 0.35 end)
        end,
        win = function()
            local notes = { 523, 659, 784, 1047 }
            return synth(0.9, function(t, p)
                local idx = math.min(4, math.floor(p * 4) + 1)
                local local_p = (p * 4) % 1
                return sq(twoPi * notes[idx] * t) * (1 - local_p * 0.6) * 0.22
            end)
        end,
        lose = function()
            local notes = { 392, 330, 262, 196 }
            return synth(1.0, function(t, p)
                local idx = math.min(4, math.floor(p * 4) + 1)
                return math.sin(twoPi * notes[idx] * t) * (1 - p) * 0.4
            end)
        end
    }
end

function SFX.init()
    if not love.audio or not love.sound then return end
    local defaults = makeDefaults()
    for name, builder in pairs(defaults) do
        local src
        local path = SFX.FILES[name]
        if path and love.filesystem.getInfo(path) then
            local ok, s = pcall(love.audio.newSource, path, "static")
            if ok then src = s end
        end
        if not src then
            local ok, s = pcall(builder)
            if ok then src = s end
        end
        if src then SFX.sources[name] = src end
    end
    -- 합성 효과음이 없는 이름도 파일이 있으면 사용 (v0.20: arrow · hero · pet)
    for name, path in pairs(SFX.FILES) do
        if not SFX.sources[name] and love.filesystem.getInfo(path) then
            local ok, s = pcall(love.audio.newSource, path, "static")
            if ok then SFX.sources[name] = s end
        end
    end
end

function SFX.setEnabled(on)
    SFX.enabled = on and true or false
end

function SFX.play(name, pitchVar)
    if not SFX.enabled then return end
    local src = SFX.sources[name]
    if not src then return end
    local now = love.timer.getTime()
    local gap = SFX.MIN_GAP[name]
    if gap and SFX.cooldowns[name] and now - SFX.cooldowns[name] < gap then return end
    SFX.cooldowns[name] = now
    local inst = src:clone()
    inst:setVolume(math.min(1, SFX.volume * (SFX.VOL[name] or 1)))
    if pitchVar then
        inst:setPitch(1 + (math.random() * 2 - 1) * pitchVar)
    end
    inst:play()
end

-- ───────── v0.15 배경음악 (인트로 · 로딩 · 전투, 바뀔 때 1초 겹쳐 넘어감) ─────────
SFX.MUSIC = {
    intro = "music/intro_bgm.mp3",
    loading = "music/loading_bgm.mp3",
    battle = "music/intro_bgm.mp3"   -- v0.20.2: 전투도 처음(로비) 음악으로 (원래 전투곡: music/battle_bgm.mp3)
}
SFX.MUSIC_FADE = 1.0
SFX.tracks = {}
SFX.trackNames = {}
SFX.wantMusic = nil

function SFX.setMusic(name)
    SFX.wantMusic = name
end

function SFX.updateMusic(dt, vol)
    local want = SFX.wantMusic
    if want and not SFX.tracks[want] then
        local path = SFX.MUSIC[want]
        local src = nil
        if path and love.filesystem.getInfo(path) then
            local ok, s = pcall(love.audio.newSource, path, "stream")
            if ok then src = s end
        end
        if src then
            src:setLooping(true)
            src:setVolume(0)
            src:play()
            SFX.tracks[want] = { src = src, f = 0 }
            table.insert(SFX.trackNames, want)
        else
            SFX.tracks[want] = { src = nil, f = 0 }
            table.insert(SFX.trackNames, want)
        end
    end
    local step = dt / SFX.MUSIC_FADE
    local keep = {}
    for _, n in ipairs(SFX.trackNames) do
        local t = SFX.tracks[n]
        if n == want then
            t.f = math.min(1, t.f + step)
        else
            t.f = math.max(0, t.f - step)
        end
        if t.src then t.src:setVolume(t.f * vol * 0.8) end
        if t.f <= 0 and n ~= want then
            if t.src then t.src:stop() end
            SFX.tracks[n] = nil
        else
            table.insert(keep, n)
        end
    end
    SFX.trackNames = keep
end

return SFX
