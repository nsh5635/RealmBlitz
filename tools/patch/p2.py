from util import Ed
e=Ed()
# ---------- 팀 상태 ----------
e.rep('''        hasRoyalGuardPost = false,
        archerUnlocked = false,''','''        hasRoyalGuardPost = false,
        hasArchery = false,          -- v0.9 궁술장 (궁수 생산)
        lancerUnlocked = false,      -- 병영 창병 훈련
        lancerCap = 2,
        warriorClass = "Knight",     -- 전사 라인: Knight → Swordsman / Berserker (전직)
        lancerClass = "Lancer",      -- 창병 라인: Lancer → Horseman (전직)
        kingUsed = false,            -- 왕은 한 판에 1회
        kingChargeTimer = 0,         -- [왕의 돌격] 재사용 대기
        archerUnlocked = false,''')
# ---------- 가격표 ----------
e.rep('''    worker = 100,
    build_barracks = 100,''','''    worker = 100,
    build_barracks = 100,
    build_archery = 110,
    unlock_lancer = 90,
    lancer_cap_plus = 80,
    promote_swordsman = 150,
    promote_berserker = 150,
    promote_horseman = 180,
    summon_king = 400,''')
e.rep('''        mage_tower = 800,
        defense_tower = 650,''','''        mage_tower = 800,
        archery = 900,
        defense_tower = 650,''')
# ---------- 얼음 → 물, 매지션 → 마법사 ----------
e.s=e.s.replace("얼음","물").replace("매지션","마법사")
# ---------- spawnUnit: 전진 방향·라인 보너스·속도 ----------
e.rep('''    local spawnX = customX or ((team == "blue") and 390 or 1010)
    local spawnY = customY or math.random(280, 500)''','''    local basePos = (team == "blue") and World.blueBasePos or World.redBasePos
    local spawnX = customX or (basePos.x + math.random(-30, 30))
    local spawnY = customY or (basePos.y + ((team == "blue") and -90 or 90))''')
e.rep('''    local speed = spec.speed
    local color = spec.color''','''    local speed = spec.speed * (World.UNIT_SPEED_SCALE or 1)
    local color = spec.color
    local line = HeroRoster.CLASS_LINE and HeroRoster.CLASS_LINE[unitType]''')
e.rep('''    if unitType == "Knight" then
        atk = atk + st.knightBonusAtk
        def = def + st.knightBonusDef
    elseif unitType == "Archer" then''','''    if line == "warrior" or line == "lancer" then
        -- 전사·창병 라인 (전직 유닛 포함): 근접 라인 강화 카드 효과 공유
        atk = atk + st.knightBonusAtk
        def = def + st.knightBonusDef
    elseif unitType == "Archer" then''')
e.rep('''        local ub = HeroInv.getUnitBonuses(Account, unitType)''','''        local lineBase = line and HeroRoster.LINE_BASE and HeroRoster.LINE_BASE[line]
        local ub = HeroInv.getUnitBonuses(Account, lineBase or unitType)''')
e.rep('''        isSummon = isSummon or false,
        baseRange = spec.range,''','''        isSummon = isSummon or false,
        line = line,
        baseRange = spec.range,''')
# 라인 단위 생존 수
e.rep('''local function countAliveUnitsForSlotAndType(slot, unitType)''','''local function countAliveLine(slot, line)
    local c = 0
    for _, u in ipairs(World.units) do
        if u.ownerSlot == slot and u.hp > 0 and u.line == line then c = c + 1 end
    end
    return c
end

-- 팀 전진 방향 (아군 = 위쪽 -1, 적군 = 아래쪽 +1)
local function fwdY(team) return (team == "blue") and -1 or 1 end

local function findKing(team)
    for _, u in ipairs(World.units) do
        if u.team == team and u.type == "King" and u.hp > 0 then return u end
    end
    return nil
end

local function countAliveUnitsForSlotAndType(slot, unitType)''')
e.done(); print("p2a ok")
