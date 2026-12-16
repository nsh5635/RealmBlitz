-- Realm Blitz 절차적 효과음 모듈 (sfx.lua)
-- 외부 음원 파일 없이 코드로 짧은 효과음을 합성합니다.
-- 추후 실제 음원(.ogg/.wav)이 준비되면 SFX.FILES 경로에 넣기만 하면 자동으로 대체됩니다.

local Haptics = require("haptics")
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
    arrow = "sfx/arrow.ogg", hero = "sfx/hero.ogg", pet = "sfx/pet.ogg",
    -- v0.24.0 전투 효과음 (Higgsfield 자연음) · 파일이 없으면 FALLBACK 으로 대체 · 없으면 무음
    spawn = "sfx/spawn.ogg", bow = "sfx/bow.ogg",
    sword1 = "sfx/sword1.ogg", sword2 = "sfx/sword2.ogg", sword3 = "sfx/sword3.ogg", sword4 = "sfx/sword4.ogg",
    fire = "sfx/fire.ogg", wind = "sfx/wind.ogg", water = "sfx/water.ogg",
    summon = "sfx/summon.ogg", hero_cast = "sfx/hero_cast.ogg",
    crit1 = "sfx/crit1.ogg", crit2 = "sfx/crit2.ogg",
    forge_hammer = "sfx/forge_hammer.ogg", forge_success = "sfx/forge_success.ogg", forge_fail = "sfx/forge_fail.ogg"
}

-- v0.24.0 여러 변형 중 무작위 (같은 변형이 두 번 연달아 나지 않게)
SFX.VARIANTS = {
    sword = { "sword1", "sword2", "sword3", "sword4" },
    crit = { "crit1", "crit2" }
}
SFX.lastVariant = {}

-- v0.24.0 새 파일이 아직 없을 때 대신 낼 소리 (없으면 무음 · 절대 오류 없음)
SFX.FALLBACK = {
    sword = "hit", bow = "arrow", crit = "hit",
    fire = "m_fire", wind = "m_wind", water = "m_water",
    summon = "skill", hero_cast = "skill",
    forge_hammer = "build", forge_success = "coin", forge_fail = "click"
}

-- v0.24.0 합성 마법음은 진짜 파일이 있으면 만들지 않음
SFX.SYNTH_REPLACED_BY = { m_fire = "fire", m_wind = "wind", m_water = "water" }

-- 최소 재생 간격 (같은 효과음이 프레임마다 겹쳐 시끄러워지는 것 방지)
SFX.MIN_GAP = {
    arrow = 0.09, skill = 0.15, hit = 0.07, coin = 0.12, death = 0.08, boom = 0.12, m_fire = 0.1, m_wind = 0.1, m_water = 0.1,
    -- v0.24.0
    sword = 0.06, bow = 0.08, spawn = 0.25, fire = 0.1, wind = 0.1, water = 0.1, summon = 0.3, hero_cast = 0.5,
    crit = 0.1, forge_hammer = 0.06
}

-- 효과음별 크기 (자주 나는 소리는 작게)
SFX.VOL = {
    hit = 0.55, arrow = 0.45, death = 0.25, click = 0.8, win = 1.8, lose = 1.8, hero = 1.5, pet = 1.4,
    -- v0.24.0 전투가 시끄럽지 않게 (파일 평균 음량 측정값으로 맞춤 · 잦은 소리 · 큰 소리일수록 작게)
    sword = 0.28, bow = 0.28, spawn = 0.4, fire = 0.18, wind = 0.16, water = 0.55,
    summon = 0.22, hero_cast = 0.18, boom = 0.15, crit = 0.18,
    forge_hammer = 0.6, forge_success = 1.0, forge_fail = 0.9
}

-- v0.24.0 전투 효과음: 재생마다 음높이를 살짝(0.92~1.08) 바꿔 기계음처럼 들리지 않게
SFX.BATTLE = {
    hit = true, sword = true, bow = true, arrow = true, fire = true, wind = true, water = true,
    m_fire = true, m_wind = true, m_water = true, summon = true, hero_cast = true, boom = true,
    death = true, crit = true, spawn = true, build = true, skill = true, hero = true, pet = true
}
SFX.PITCH_VAR = 0.08
-- v0.24.0 같은 소리 동시 재생 최대 수 · 전투 효과음 전체 최대 수 (대규모 전투에서 소음 방지)
SFX.MAX_ACTIVE = { sword = 3, hit = 3, bow = 3, arrow = 3, death = 3, boom = 2, spawn = 2, fire = 2, wind = 2, water = 2, crit = 2, summon = 1, hero_cast = 1 }
SFX.MAX_BATTLE_ACTIVE = 10
SFX.live = {}
SFX.liveTotal = 0
SFX.lastKey = nil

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

local function loadFile(path)
    if not path or not love.filesystem.getInfo(path) then return nil end
    local ok, s = pcall(love.audio.newSource, path, "static")
    if ok and s then return s end
    return nil
end

function SFX.init()
    if not love.audio or not love.sound then return end
    local defaults = makeDefaults()
    for name, builder in pairs(defaults) do
        local src = loadFile(SFX.FILES[name])
        -- v0.24.0 m_fire · m_wind · m_water: 진짜 fire/wind/water.ogg 가 있으면 합성하지 않음
        local realKey = SFX.SYNTH_REPLACED_BY[name]
        local hasReal = false
        if realKey and SFX.FILES[realKey] and love.filesystem.getInfo(SFX.FILES[realKey]) then hasReal = true end
        if not src and not hasReal then
            local ok, s = pcall(builder)
            if ok then src = s end
        end
        if src then SFX.sources[name] = src end
    end
    -- 합성 효과음이 없는 이름도 파일이 있으면 사용 (v0.20: arrow · hero · pet · v0.24.0 새 전투음)
    for name, path in pairs(SFX.FILES) do
        if not SFX.sources[name] then
            local src = loadFile(path)
            if src then SFX.sources[name] = src end
        end
    end
end

function SFX.setEnabled(on)
    SFX.enabled = on and true or false
end

-- v0.24.0 변형 고르기 (있는 파일 중 무작위 · 직전과 다른 것)
local function pickVariant(name)
    local vars = SFX.VARIANTS[name]
    if not vars then return nil end
    local avail = {}
    for _, v in ipairs(vars) do
        if SFX.sources[v] then table.insert(avail, v) end
    end
    if #avail == 0 then return nil end
    local cand = {}
    for _, v in ipairs(avail) do
        if #avail == 1 or v ~= SFX.lastVariant[name] then table.insert(cand, v) end
    end
    local pick = cand[math.random(1, #cand)]
    SFX.lastVariant[name] = pick
    return pick
end

-- v0.24.0 실제로 낼 소리 이름 (변형 → 자기 파일 → 대체음 순서 · 없으면 nil = 무음)
function SFX.resolve(name)
    local key = name
    for _ = 1, 4 do
        if key == nil then return nil end
        local v = pickVariant(key)
        if v then return v end
        if SFX.sources[key] then return key end
        key = SFX.FALLBACK[key]
    end
    return nil
end

-- v0.24.0 지금 재생 중인 같은 소리 수 (끝난 것은 목록에서 정리 · 3초 넘은 것도 끝난 것으로 봄)
local function countActive(name, now)
    local n = 0
    local keep = {}
    for _, e in ipairs(SFX.live) do
        if now - e.t < 3.0 and e.inst:isPlaying() then
            table.insert(keep, e)
            if e.name == name then n = n + 1 end
        end
    end
    SFX.live = keep
    SFX.liveTotal = #keep
    return n
end

-- name: 효과음 이름 · pitchVar: 음높이 흔들림 (전투음은 최대 0.08) · volMul: 추가 크기 배율 (예: 적 팀 소리 작게)
function SFX.play(name, pitchVar, volMul)
    if name == "click" then Haptics.play("tap") end   -- v0.38.3 버튼 · 탭 누름 = 소리 + 아주 약한 진동
    if not SFX.enabled then return false end
    local key = SFX.resolve(name)
    if not key then return false end
    local src = SFX.sources[key]
    if not src then return false end
    local now = love.timer.getTime()
    local gap = SFX.MIN_GAP[name]
    if gap and SFX.cooldowns[name] and now - SFX.cooldowns[name] < gap then return false end
    local battle = SFX.BATTLE[name]
    if battle then
        local maxN = SFX.MAX_ACTIVE[name]
        local n = countActive(name, now)
        if maxN and n >= maxN then return false end
        if SFX.liveTotal >= SFX.MAX_BATTLE_ACTIVE then return false end
    end
    SFX.cooldowns[name] = now
    local inst = src:clone()
    inst:setVolume(math.min(1, SFX.volume * (SFX.VOL[name] or 1) * (volMul or 1)))
    local pv = pitchVar
    if battle then
        pv = SFX.PITCH_VAR
        if pitchVar and pitchVar < pv then pv = pitchVar end
    end
    if pv then
        inst:setPitch(1 + (math.random() * 2 - 1) * pv)
    end
    inst:play()
    if battle then
        table.insert(SFX.live, { name = name, inst = inst, t = now })
        SFX.liveTotal = SFX.liveTotal + 1
    end
    SFX.lastKey = key
    return true
end

-- ───────── v0.15 배경음악 (인트로 · 로딩 · 전투, 바뀔 때 1초 겹쳐 넘어감) ─────────
SFX.MUSIC = {
    intro = "music/intro_bgm.mp3",
    loading = "music/loading_bgm.mp3",
    -- v0.24.0 전투곡 4곡 (판마다 무작위) · 새 곡이 하나도 없으면 예전 전투곡
    battle_1 = "music/battle_1.mp3",   -- 웅장한 행진 (기본)
    battle_2 = "music/battle_2.mp3",   -- 빠르고 긴박한 현악
    battle_3 = "music/battle_3.mp3",   -- 숲 모험 (플루트 · 류트)
    battle_4 = "music/battle_4.mp3",   -- 어두운 최종 결전 (합창) · 강한 상대 · 어려운 맵에서 자주
    battle_old = "music/battle_bgm.mp3",
    -- v0.24.1 인트로 영상 음악·음향 (영상과 함께 시작 · 반복 없음 · 건너뛰면 자연스럽게 줄어듦)
    intro_cine = "music/intro_cinematic.ogg",
    -- v0.26.0 별 스튜디오 로고 소리 (로고 영상과 함께 · 반복 없음)
    studio_logo = "music/studio_logo.ogg"
}
-- v0.26.0 한 번만 재생하고 처음부터 최대 음량으로 시작하는 음악 (영상과 맞춰 나오는 소리)
SFX.ONESHOT = { intro_cine = true, studio_logo = true }
SFX.BATTLE_TRACKS = { "battle_1", "battle_2", "battle_3", "battle_4" }
-- v0.24.0 곡별 뽑기 가중치: 보통 판 / 강한 상대 또는 어려운 맵 / 강한 상대 + 어려운 맵
SFX.BATTLE_WEIGHTS = {
    { 1.0, 1.0, 1.0, 0.5 },
    { 1.0, 1.0, 0.6, 2.4 },
    { 0.8, 1.0, 0.4, 4.0 }
}
SFX.battleKey = nil
SFX.lastBattleKey = nil
SFX.MUSIC_FADE = 1.0
SFX.tracks = {}
SFX.trackNames = {}
SFX.wantMusic = nil

-- v0.24.0 판 시작 때 전투곡 고르기. dark: 0 = 보통 · 1 = 강한 상대나 어려운 맵 · 2 = 둘 다
-- 직전 판과 같은 곡은 피함. 고른 음악 이름을 돌려줌 (없으면 nil)
function SFX.pickBattleTrack(dark)
    local lvl = math.max(0, math.min(2, math.floor(dark or 0)))
    local wt = SFX.BATTLE_WEIGHTS[lvl + 1]
    local avail = {}
    local ws = {}
    for i, k in ipairs(SFX.BATTLE_TRACKS) do
        local path = SFX.MUSIC[k]
        if path and love.filesystem.getInfo(path) then
            table.insert(avail, k)
            table.insert(ws, wt[i] or 1)
        end
    end
    if #avail == 0 then
        SFX.battleKey = "battle_old"
        if not love.filesystem.getInfo(SFX.MUSIC.battle_old) then SFX.battleKey = nil end
        return SFX.battleKey
    end
    local total = 0
    for i, k in ipairs(avail) do
        if #avail > 1 and k == SFX.lastBattleKey then ws[i] = 0 end
        total = total + ws[i]
    end
    local pick = avail[1]
    if total > 0 then
        local r = math.random() * total
        for i, k in ipairs(avail) do
            r = r - ws[i]
            if r <= 0 then
                pick = k
                break
            end
        end
    end
    SFX.battleKey = pick
    SFX.lastBattleKey = pick
    return pick
end

function SFX.setMusic(name)
    -- v0.24.0 "battle" = 이번 판에 고른 전투곡 (아직 안 골랐으면 지금 고름)
    if name == "battle" then
        if not SFX.battleKey then SFX.pickBattleTrack(0) end
        name = SFX.battleKey
    end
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
            -- v0.24.1 인트로 영상 소리는 반복 없이 바로 최대 음량으로 시작 (첫 칼 부딪힘 소리가 묻히지 않게)
            local cine = (SFX.ONESHOT[want] == true)
            src:setLooping(not cine)
            src:setVolume(0)
            src:play()
            SFX.tracks[want] = { src = src, f = cine and 1 or 0 }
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
