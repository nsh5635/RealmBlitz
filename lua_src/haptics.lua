-- 손맛 진동 (haptics.lua) · v0.38.3
-- 하는 일은 하나: "이런 일이 일어났다"(이름) → 정해 둔 진동 무늬를 울림.
--   · 설정의 진동 켜기/끄기(Haptics.on)를 따름
--   · 같은 진동이 너무 자주 울리지 않게 간격 제한(GAP)
--   · 여러 번 울리는 무늬(승리 · 탑 부숨 등)는 시간 순서대로 큐에 넣고 update에서 울림
-- 어디서 울릴지는 부르는 쪽(main · lobby · sfx …)이 정하고, 어떻게 울릴지는 여기서만 정함.

local Haptics = {}

Haptics.on = true          -- main이 매 프레임 Account.vibrateOn 값으로 맞춤
Haptics.queue = {}         -- { at = 울릴 시각, ms = 길이 }
Haptics.last = {}          -- 이름 → 마지막으로 울린 시각
Haptics.count = {}         -- 이름 → 울린 횟수 (자동 테스트 확인용)

-- 무늬: { { 몇 초 뒤, 몇 ms } ... }
Haptics.PATTERNS = {
    -- v0.39.0 진동 최대: 세기 1.0(LOV) + 짧은 진동 길이 2~3배
    tap         = { { 0, 25 } },                                  -- 버튼 · 탭
    nav         = { { 0, 35 } },                                  -- 로비 아래 아이콘
    deploy      = { { 0, 70 } },                                  -- 카드를 전장에 내려놓음
    dialTick    = { { 0, 25 } },                                  -- 손패 다이얼 한 칸 "딸깍"
    dialRelease = { { 0, 40 } },                                  -- 다이얼에서 손 뗌
    scrollTick  = { { 0, 22 } },                                  -- 컬렉션 스크롤: 카드 한 줄 지날 때 "톡"
    scrollEdge  = { { 0, 60 } },                                  -- 컬렉션 스크롤: 맨 끝에 닿을 때 "툭"
    skill       = { { 0, 130 } },                                 -- 마법 스킬
    bigSkill    = { { 0, 180 } },                                 -- 큰 스킬
    hit         = { { 0, 45 } },                                  -- 내 탑 · 성이 맞음
    towerDown   = { { 0, 180 }, { 0.20, 300 } },                  -- 상대 탑을 부숨: 쿵-쿵!
    myTowerDown = { { 0, 350 } },                                 -- 내 탑이 부서짐: 길게 한 번
    win         = { { 0, 110 }, { 0.18, 110 }, { 0.36, 450 } },   -- 승리: 따-따-따앙
    lose        = { { 0, 500 }, { 0.65, 150 } },                  -- 패배: 쿠웅- 툭
    chest       = { { 0, 180 } },                                 -- 상자 열기
    chestBig    = { { 0, 250 }, { 0.30, 500 } },                  -- 신화 상자
    toggle      = { { 0, 200 } },                                 -- 설정에서 진동 켬 (확인용)
}

-- 같은 이름이 이 간격(초) 안에 또 오면 무시
Haptics.GAP = { tap = 0.06, nav = 0.06, dialTick = 0.04, hit = 0.35, deploy = 0.08, scrollTick = 0.05, scrollEdge = 0.3 }

local function pulse(ms)
    love.system.vibrate(ms / 1000)
end

function Haptics.play(name)
    if not Haptics.on then return end
    local p = Haptics.PATTERNS[name]
    if not p then return end
    local now = love.timer.getTime()
    local gap = Haptics.GAP[name]
    if gap and Haptics.last[name] and now - Haptics.last[name] < gap then return end
    Haptics.last[name] = now
    Haptics.count[name] = (Haptics.count[name] or 0) + 1
    for _, step in ipairs(p) do
        if step[1] <= 0 then
            pulse(step[2])
        else
            table.insert(Haptics.queue, { at = now + step[1], ms = step[2] })
        end
    end
end

-- 매 프레임: 때가 된 진동 울리기
function Haptics.update()
    if #Haptics.queue == 0 then return end
    local now = love.timer.getTime()
    for i = #Haptics.queue, 1, -1 do
        local q = Haptics.queue[i]
        if q.at <= now then
            if Haptics.on then pulse(q.ms) end
            table.remove(Haptics.queue, i)
        end
    end
end

-- 전투 지켜보기: 내 탑 · 성 체력 합이 줄면 짧게 (간격 제한으로 0.35초에 한 번까지)
Haptics.prevHp = nil
function Haptics.watchHp(total)
    if Haptics.prevHp and total < Haptics.prevHp then Haptics.play("hit") end
    Haptics.prevHp = total
end
function Haptics.resetWatch()
    Haptics.prevHp = nil
end

return Haptics
