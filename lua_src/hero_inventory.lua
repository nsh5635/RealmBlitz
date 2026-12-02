-- Realm Blitz 영웅 인벤토리 · 장비 강화 · 영웅/유닛 성장 · 승리 보상 상자 모듈
-- 720x1280 세로(9:16) 모바일 RPG 레이아웃 기준

local HeroRoster = require("hero_roster")
local HeroInv = {}

HeroInv.open = false
HeroInv.activeTab = "hero" -- "select" | "hero" | "units" | "chest"
HeroInv.bagFilter = "all"  -- "all" | "gear" | "accessory" | "talisman"
HeroInv.bagPage = 1
HeroInv.selectedSlotKey = nil
HeroInv.selectedBagIndex = nil
HeroInv.toastMsg = ""
HeroInv.toastTimer = 0
HeroInv.toastColor = { 0.78, 1.0, 0.84 }
HeroInv.lastOpenedRewards = nil
HeroInv.chestAnimTimer = 0
HeroInv.nextItemUid = 100

-- 총 14개 장비 장착 슬롯 정의
HeroInv.SLOT_DEFS = {
    -- 좌측 방어구 (4)
    { key = "helmet",    label = "헬멧",   short = "투구", kind = "helmet",   group = "gear",      x = 22,  y = 136, w = 86, h = 84 },
    { key = "armor",     label = "갑옷",   short = "갑옷", kind = "armor",    group = "gear",      x = 22,  y = 228, w = 86, h = 84 },
    { key = "gloves",    label = "장갑",   short = "장갑", kind = "gloves",   group = "gear",      x = 22,  y = 320, w = 86, h = 84 },
    { key = "pants",     label = "바지",   short = "바지", kind = "pants",    group = "gear",      x = 22,  y = 412, w = 86, h = 84 },
    -- 하단 핵심 장비 (무기 / 신발 / 방패) (3)
    { key = "weapon",    label = "무기",   short = "무기", kind = "weapon",   group = "gear",      x = 138, y = 416, w = 136, h = 76 },
    { key = "boots",     label = "신발",   short = "신발", kind = "boots",    group = "gear",      x = 292, y = 416, w = 136, h = 76 },
    { key = "shield",    label = "방패",   short = "방패", kind = "shield",   group = "gear",      x = 446, y = 416, w = 136, h = 76 },
    -- 우측 악세사리: 귀걸이 2개 + 반지 양쪽 2개 (4)
    { key = "earring1",  label = "귀걸이(좌)", short = "귀걸이1", kind = "earring", group = "accessory", x = 612, y = 136, w = 86, h = 84 },
    { key = "earring2",  label = "귀걸이(우)", short = "귀걸이2", kind = "earring", group = "accessory", x = 612, y = 228, w = 86, h = 84 },
    { key = "ring1",     label = "반지(좌)",   short = "반지1",   kind = "ring",    group = "accessory", x = 612, y = 320, w = 86, h = 84 },
    { key = "ring2",     label = "반지(우)",   short = "반지2",   kind = "ring",    group = "accessory", x = 612, y = 412, w = 86, h = 84 },
    -- 부적 전용 칸 3개 (3)
    { key = "talisman1", label = "부적 1", short = "부적1", kind = "talisman", group = "talisman", x = 138, y = 504, w = 136, h = 68 },
    { key = "talisman2", label = "부적 2", short = "부적2", kind = "talisman", group = "talisman", x = 292, y = 504, w = 136, h = 68 },
    { key = "talisman3", label = "부적 3", short = "부적3", kind = "talisman", group = "talisman", x = 446, y = 504, w = 136, h = 68 }
}

HeroInv.SLOT_BY_KEY = {}
for _, sd in ipairs(HeroInv.SLOT_DEFS) do
    HeroInv.SLOT_BY_KEY[sd.key] = sd
end

-- 장비 종류별 기본 스탯 템플릿 (영웅 특성 & 아군 지원 반영)
-- 밸런스: 강화 최대 +10, 비율 스탯은 완만하게 성장 (총합 상한은 getHeroBonuses에서 적용)
HeroInv.MAX_ITEM_LEVEL = 10
HeroInv.KIND_META = {
    helmet   = { label = "헬멧",   group = "gear",      names = { "철제 투구", "수호자의 투구", "왕실 강철 헬멧", "태양왕의 왕관" },         statKey = "armyHpPct",  statLabel = "아군 체력",   baseVal = 3,  perLv = 1,   unit = "%" },
    armor    = { label = "갑옷",   group = "gear",      names = { "가죽 흉갑", "기사의 판금갑", "용비늘 갑옷", "불멸의 성갑" },               statKey = "armyHpPct",  statLabel = "아군 체력",   baseVal = 4,  perLv = 1.5, unit = "%" },
    gloves   = { label = "장갑",   group = "gear",      names = { "전투 장갑", "강철 건틀릿", "폭풍의 장갑", "파괴자의 건틀릿" },             statKey = "armyAtkPct", statLabel = "아군 공격력", baseVal = 3,  perLv = 1,   unit = "%" },
    pants    = { label = "바지",   group = "gear",      names = { "천 경갑바지", "철판 각반", "성기사의 바지", "신성의 전투바지" },           statKey = "aoeRadius",  statLabel = "광역 반경",   baseVal = 5,  perLv = 2,   unit = "" },
    boots    = { label = "신발",   group = "gear",      names = { "가죽 장화", "질풍의 부츠", "기마대의 군화", "번개걸음 신발" },             statKey = "heroSpeed",  statLabel = "영웅 이속",   baseVal = 10, perLv = 4,   unit = "" },
    weapon   = { label = "무기",   group = "gear",      names = { "강철 장검", "룬 마법검", "영웅의 대검", "성광의 엑스칼리버" },             statKey = "aoePower",   statLabel = "광역 피해",   baseVal = 8,  perLv = 3,   unit = "" },
    shield   = { label = "방패",   group = "gear",      names = { "참나무 방패", "철벽 방패", "왕실 문장방패", "이지스의 수호방패" },         statKey = "armyDef",    statLabel = "아군 방어력", baseVal = 1,  perLv = 0.5, unit = "" },
    earring  = { label = "귀걸이", group = "accessory", names = { "은빛 귀걸이", "마력 수정귀걸이", "청풍의 귀걸이", "현자의 성석귀걸이" },   statKey = "cdReduce",   statLabel = "쿨타임 단축", baseVal = 0.3, perLv = 0.1, unit = "s" },
    ring     = { label = "반지",   group = "accessory", names = { "구리 반지", "루비 전투반지", "왕의 인장반지", "불사조의 반지" },           statKey = "aoePower",   statLabel = "광역 피해",   baseVal = 5,  perLv = 2,   unit = "" },
    talisman = { label = "부적",   group = "talisman",  names = { "수호 부적", "전승의 부적", "용맹의 성부적", "고대 신수의 부적" },          statKey = "armyAtkPct", statLabel = "아군 공격력", baseVal = 3,  perLv = 1,   unit = "%" }
}

-- 장비·영웅 레벨 보너스 총합 상한 (메타 성장이 전투를 완전히 압도하지 않도록)
HeroInv.BONUS_CAPS = {
    aoePower = 150, aoeRadius = 70, heroSpeed = 120, cdReduce = 4.0,
    armyAtkPct = 80, armyHpPct = 80, armyDef = 10
}

HeroInv.KIND_ORDER = { "helmet", "armor", "gloves", "pants", "boots", "weapon", "shield", "earring", "ring", "talisman" }

HeroInv.RARITY = {
    common    = { label = "일반", mult = 1.00, color = { 0.65, 0.72, 0.80 }, bg = { 0.14, 0.17, 0.24 }, sell = 40 },
    rare      = { label = "희귀", mult = 1.25, color = { 0.32, 0.72, 1.00 }, bg = { 0.10, 0.20, 0.34 }, sell = 85 },
    epic      = { label = "영웅", mult = 1.55, color = { 0.78, 0.44, 1.00 }, bg = { 0.20, 0.12, 0.32 }, sell = 150 },
    legendary = { label = "전설", mult = 1.90, color = { 1.00, 0.82, 0.22 }, bg = { 0.28, 0.20, 0.08 }, sell = 280 }
}

-- 5종 유닛 성장 정의 (v0.9.0: 전사·창병 라인은 전직 유닛도 같은 레벨 보너스를 받음)
HeroInv.UNIT_DEFS = {
    { id = "Knight", name = "전사 (검사·광전사)", role = "근접 전위 · 전직 가능", color = { 0.42, 0.78, 1.00 }, hpPctPerLv = 8, atkPerLv = 2, defPerLv = 1 },
    { id = "Lancer", name = "창병 (기마병)",      role = "중거리 근접 · 전직 가능", color = { 0.60, 0.72, 0.98 }, hpPctPerLv = 8, atkPerLv = 3, defPerLv = 1 },
    { id = "Archer", name = "궁수",              role = "원거리 사수",          color = { 0.34, 0.90, 0.50 }, hpPctPerLv = 7, atkPerLv = 2, defPerLv = 0 },
    { id = "Mage",   name = "마법사",            role = "속성 광역 마법",        color = { 0.78, 0.48, 1.00 }, hpPctPerLv = 7, atkPerLv = 3, defPerLv = 0 },
    { id = "King",   name = "왕",                role = "최종 유닛 · 아군 오라",  color = { 1.00, 0.84, 0.28 }, hpPctPerLv = 9, atkPerLv = 4, defPerLv = 1 }
}

-- v0.16: 군대 화면에서 따로 성장하는 유닛 (전직 유닛 · 특수 유닛 · 그리폰 라인)
HeroInv.EXTRA_UNITS = {
    { id = "Swordsman", name = "검사",        role = "방어형 근접 · 전사 전직",   color = { 0.55, 0.70, 1.00 }, hpPctPerLv = 8, atkPerLv = 2, defPerLv = 1 },
    { id = "Berserker", name = "광전사",      role = "공격형 근접 · 전사 전직",   color = { 0.95, 0.45, 0.35 }, hpPctPerLv = 7, atkPerLv = 3, defPerLv = 0 },
    { id = "Horseman",  name = "기마병",      role = "정예 기병 · 창병 전직",     color = { 1.00, 0.78, 0.30 }, hpPctPerLv = 8, atkPerLv = 3, defPerLv = 1 },
    { id = "Special1",  name = "성직자",      role = "아군 치유",                color = { 1.00, 0.96, 0.70 }, hpPctPerLv = 7, atkPerLv = 1, defPerLv = 0 },
    { id = "Special2",  name = "공성 투석기", role = "건물 공성",                color = { 0.76, 0.56, 0.34 }, hpPctPerLv = 7, atkPerLv = 3, defPerLv = 0 },
    { id = "Griffin",   name = "그리폰",      role = "공중 돌격",                color = { 1.00, 0.86, 0.45 }, hpPctPerLv = 8, atkPerLv = 2, defPerLv = 0 },
    { id = "SkyKnight", name = "하늘기사단장", role = "공중 창 돌격 · 그리폰 전직", color = { 0.45, 0.75, 1.00 }, hpPctPerLv = 8, atkPerLv = 3, defPerLv = 1 }
}

HeroInv.UNIT_BY_ID = {}
for _, ud in ipairs(HeroInv.UNIT_DEFS) do
    HeroInv.UNIT_BY_ID[ud.id] = ud
end
for _, ud in ipairs(HeroInv.EXTRA_UNITS) do
    HeroInv.UNIT_BY_ID[ud.id] = ud
end
-- 상자에서 카드가 나오는 유닛: Account.ownedUnits (군대 화면이 보유 유닛 id 목록을 채움)

local function isInside(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

local function setToast(msg, col, sec)
    HeroInv.toastMsg = msg
    HeroInv.toastColor = col or { 0.78, 1.0, 0.84 }
    HeroInv.toastTimer = sec or 2.6
end

function HeroInv.createItem(kind, rarityKey, level)
    local meta = HeroInv.KIND_META[kind] or HeroInv.KIND_META.weapon
    local rKey = HeroInv.RARITY[rarityKey] and rarityKey or "common"
    local rIdx = (rKey == "common") and 1 or (rKey == "rare") and 2 or (rKey == "epic") and 3 or 4
    HeroInv.nextItemUid = HeroInv.nextItemUid + 1
    return {
        uid = HeroInv.nextItemUid,
        kind = kind,
        rarity = rKey,
        name = meta.names[rIdx] or meta.names[1],
        level = level or 1
    }
end

function HeroInv.getItemStatValue(item)
    if not item then return 0 end
    local meta = HeroInv.KIND_META[item.kind]
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    if not meta then return 0 end
    local raw = (meta.baseVal + (item.level - 1) * meta.perLv) * rar.mult
    if meta.statKey == "cdReduce" then
        return math.floor(raw * 10 + 0.5) / 10
    end
    return math.floor(raw + 0.5)
end

function HeroInv.getItemUpgradeCost(item)
    if not item then return 999999 end
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    return math.floor((80 + item.level * 60) * rar.mult)
end

function HeroInv.getHeroLevelUpCost(Account)
    local lv = Account.heroLevel or 1
    return 2 + lv, 120 + lv * 80 -- 필요 카드 수, 필요 골드
end

function HeroInv.getUnitLevelUpCost(unitProg)
    local lv = (unitProg and unitProg.level) or 1
    return 3 + lv * 2, 100 + lv * 75 -- 필요 카드 수, 필요 골드
end

function HeroInv.init(Account)
    HeroRoster.initAccount(Account)
    -- 새로 추가된 유닛(창병·왕)도 기존 계정에 채워 넣음 (이미 초기화된 계정 포함 · 매번 확인)
    Account.unitProgress = Account.unitProgress or {}
    for _, ud in ipairs(HeroInv.UNIT_DEFS) do
        if not Account.unitProgress[ud.id] then Account.unitProgress[ud.id] = { level = 1, cards = 5 } end
    end
    for _, ud in ipairs(HeroInv.EXTRA_UNITS) do
        if not Account.unitProgress[ud.id] then Account.unitProgress[ud.id] = { level = 1, cards = 0 } end
    end
    if Account.heroInventoryInitialized then return end
    Account.heroInventoryInitialized = true
    Account.heroLevel = Account.heroLevel or 1
    Account.heroCards = Account.heroCards or 4
    Account.pendingChests = Account.pendingChests or 1 -- 첫 실행 시 바로 체험할 수 있는 웰컴 상자 1개
    Account.equipped = Account.equipped or {}
    Account.inventory = Account.inventory or {}

    -- 초기 스타터 장비 세팅 (장착 및 인벤토리 체험용)
    if #Account.inventory == 0 and next(Account.equipped) == nil then
        -- 신규 계정 스타터 장비 (일반 등급 위주, 성장 동기 유지)
        Account.equipped.weapon = HeroInv.createItem("weapon", "common", 1)
        Account.equipped.armor  = HeroInv.createItem("armor", "common", 1)
        Account.equipped.boots  = HeroInv.createItem("boots", "common", 1)

        table.insert(Account.inventory, HeroInv.createItem("helmet", "common", 1))
        table.insert(Account.inventory, HeroInv.createItem("gloves", "common", 1))
        table.insert(Account.inventory, HeroInv.createItem("talisman", "common", 1))
        table.insert(Account.inventory, HeroInv.createItem("ring", "rare", 1))
    end
end

function HeroInv.getHeroBonuses(Account)
    HeroInv.init(Account)
    local hLv = Account.heroLevel or 1
    local b = {
        aoePower = (hLv - 1) * 6,
        aoeRadius = (hLv - 1) * 4,
        heroSpeed = (hLv - 1) * 4,
        cdReduce = math.min(3.0, (hLv - 1) * 0.25),
        armyAtkPct = (hLv - 1) * 2,
        armyHpPct = (hLv - 1) * 2,
        armyDef = 0
    }
    for _, sd in ipairs(HeroInv.SLOT_DEFS) do
        local item = Account.equipped[sd.key]
        if item then
            local meta = HeroInv.KIND_META[item.kind]
            local val = HeroInv.getItemStatValue(item)
            if meta and b[meta.statKey] ~= nil then
                b[meta.statKey] = b[meta.statKey] + val
            end
        end
    end
    for k, cap in pairs(HeroInv.BONUS_CAPS) do
        if b[k] and b[k] > cap then b[k] = cap end
    end
    b.cdReduce = math.floor(b.cdReduce * 10 + 0.5) / 10
    return b
end

-- v0.16: 유닛 레벨 보너스 (해당 레벨에 도달하면 영구 적용)
HeroInv.PERKS = {
    { lv = 3, key = "prod", pct = 15, label = "생산", desc = "생산 속도" },
    { lv = 6, key = "atk",  pct = 15, label = "힘",   desc = "공격 피해" },
    { lv = 9, key = "hp",   pct = 20, label = "체력", desc = "HP" }
}

function HeroInv.getUnitBonuses(Account, unitType)
    HeroInv.init(Account)
    local ud = HeroInv.UNIT_BY_ID[unitType]
    local prog = Account.unitProgress and Account.unitProgress[unitType]
    local lv = (prog and prog.level) or 1
    local hb = HeroInv.getHeroBonuses(Account)
    local extraLv = lv - 1
    local hpPct = extraLv * (ud and ud.hpPctPerLv or 7) + hb.armyHpPct
    local atkBonus = extraLv * (ud and ud.atkPerLv or 2)
    local defBonus = extraLv * (ud and ud.defPerLv or 0) + hb.armyDef
    local prodMult, atkPerk = 1.0, 0
    for _, pk in ipairs(HeroInv.PERKS) do
        if lv >= pk.lv then
            if pk.key == "prod" then prodMult = prodMult / (1 + pk.pct / 100)
            elseif pk.key == "atk" then atkPerk = atkPerk + pk.pct
            elseif pk.key == "hp" then hpPct = hpPct + pk.pct end
        end
    end
    return {
        level = lv,
        hpMult = 1.0 + hpPct / 100,
        atkMult = (1.0 + hb.armyAtkPct / 100) * (1 + atkPerk / 100),
        atkBonus = atkBonus,
        defBonus = defBonus,
        prodMult = prodMult
    }
end

function HeroInv.grantVictoryChest(Account)
    HeroInv.init(Account)
    Account.pendingChests = (Account.pendingChests or 0) + 1
end

local function rollRarity(stage)
    local st = stage or 1
    local r = math.random(1, 100)
    local legChance = math.min(18, 5 + math.floor(st / 2))
    local epicChance = math.min(35, 18 + st)
    local rareChance = 42
    if r <= legChance then return "legendary"
    elseif r <= legChance + epicChance then return "epic"
    elseif r <= legChance + epicChance + rareChance then return "rare"
    else return "common" end
end

-- 승리 상자 개봉: 한 게임당 정확히 5가지 보상 지급
function HeroInv.openOneChest(Account)
    HeroInv.init(Account)
    if (Account.pendingChests or 0) <= 0 then
        setToast("열 수 있는 보상 상자가 없습니다. 전투에서 승리해 상자를 획득하세요!", { 1.0, 0.65, 0.55 }, 2.8)
        return nil
    end

    Account.pendingChests = Account.pendingChests - 1
    local stage = Account.stage or 1

    -- 1) 골드 보상
    local goldReward = 160 + stage * 25 + math.random(20, 90)
    Account.gold = (Account.gold or 0) + goldReward

    -- 2) 영웅 카드 보상
    local heroCardReward = math.random(2, 4) + math.floor(stage / 4)
    Account.heroCards = (Account.heroCards or 0) + heroCardReward

    -- 3~4) 유닛 업그레이드 카드 2종 (기사/궁수/매지션/그랜드마스터/그리핀 중 서로 다른 2종)
    local pool = {}
    for _, uid in ipairs(Account.ownedUnits or {}) do
        if HeroInv.UNIT_BY_ID[uid] and Account.unitProgress[uid] then table.insert(pool, HeroInv.UNIT_BY_ID[uid]) end
    end
    if #pool < 2 then pool = HeroInv.UNIT_DEFS end
    local uIdx1 = math.random(1, #pool)
    local uIdx2 = math.random(1, #pool - 1)
    if uIdx2 >= uIdx1 then uIdx2 = uIdx2 + 1 end
    local ud1, ud2 = pool[uIdx1], pool[uIdx2]
    local uCnt1 = math.random(3, 6)
    local uCnt2 = math.random(3, 6)
    Account.unitProgress[ud1.id].cards = Account.unitProgress[ud1.id].cards + uCnt1
    Account.unitProgress[ud2.id].cards = Account.unitProgress[ud2.id].cards + uCnt2

    -- 5) 신규 장비 아이템 1개 (14개 부위 유형 중 랜덤)
    local kind = HeroInv.KIND_ORDER[math.random(1, #HeroInv.KIND_ORDER)]
    local rarity = rollRarity(stage)
    local newItem = HeroInv.createItem(kind, rarity, 1)
    table.insert(Account.inventory, newItem)
    local rarInfo = HeroInv.RARITY[rarity]
    local kMeta = HeroInv.KIND_META[kind]

    HeroInv.lastOpenedRewards = {
        { tag = "보상 1 · 골드",      title = "+" .. goldReward .. "G",               desc = "영웅·유닛·장비 강화 재화",          color = { 1.00, 0.84, 0.22 } },
        { tag = "보상 2 · 영웅 카드", title = "영웅 카드 +" .. heroCardReward .. "장", desc = "영웅 레벨업에 사용",                color = { 0.35, 0.82, 1.00 } },
        { tag = "보상 3 · 유닛 카드", title = ud1.name .. " +" .. uCnt1 .. "장",      desc = ud1.role .. " 레벨업 카드",          color = ud1.color },
        { tag = "보상 4 · 유닛 카드", title = ud2.name .. " +" .. uCnt2 .. "장",      desc = ud2.role .. " 레벨업 카드",          color = ud2.color },
        { tag = "보상 5 · 장비 획득", title = "[" .. rarInfo.label .. "] " .. newItem.name, desc = kMeta.label .. " · " .. kMeta.statLabel .. " +" .. HeroInv.getItemStatValue(newItem) .. kMeta.unit, color = rarInfo.color }
    }
    HeroInv.chestAnimTimer = 0.65
    if Account.stats then
        Account.stats.chestsOpened = (Account.stats.chestsOpened or 0) + 1
        Account.dailyStats = Account.dailyStats or {}
        Account.dailyStats.chestsOpened = (Account.dailyStats.chestsOpened or 0) + 1
    end
    setToast("승리 보상 상자 개봉! 5가지 보상을 모두 획득했습니다.", { 1.0, 0.92, 0.42 }, 3.2)
    return HeroInv.lastOpenedRewards
end

function HeroInv.openScreen(tabName, Account)
    if Account then HeroInv.init(Account) end
    HeroInv.open = true
    HeroInv.activeTab = tabName or "hero"
    HeroInv.selectedSlotKey = nil
    HeroInv.selectedBagIndex = nil
end

function HeroInv.closeScreen()
    HeroInv.open = false
end

function HeroInv.isOpen()
    return HeroInv.open
end

function HeroInv.update(dt)
    if HeroInv.toastTimer > 0 then
        HeroInv.toastTimer = math.max(0, HeroInv.toastTimer - dt)
    end
    if HeroInv.chestAnimTimer > 0 then
        HeroInv.chestAnimTimer = math.max(0, HeroInv.chestAnimTimer - dt)
    end
end

local function getFilteredBag(Account)
    local out = {}
    for idx, item in ipairs(Account.inventory or {}) do
        local meta = HeroInv.KIND_META[item.kind]
        if HeroInv.bagFilter == "all" or (meta and meta.group == HeroInv.bagFilter) then
            table.insert(out, { bagIdx = idx, item = item })
        end
    end
    return out
end

local function findTargetSlotForItem(Account, item)
    local k = item.kind
    if k == "earring" then
        if not Account.equipped.earring1 then return "earring1" end
        if not Account.equipped.earring2 then return "earring2" end
        return "earring1"
    elseif k == "ring" then
        if not Account.equipped.ring1 then return "ring1" end
        if not Account.equipped.ring2 then return "ring2" end
        return "ring1"
    elseif k == "talisman" then
        if not Account.equipped.talisman1 then return "talisman1" end
        if not Account.equipped.talisman2 then return "talisman2" end
        if not Account.equipped.talisman3 then return "talisman3" end
        return "talisman1"
    end
    return k
end

function HeroInv.equipFromBag(Account, bagIdx)
    local item = Account.inventory[bagIdx]
    if not item then return false end
    local slotKey = findTargetSlotForItem(Account, item)
    local prev = Account.equipped[slotKey]
    Account.equipped[slotKey] = item
    table.remove(Account.inventory, bagIdx)
    if prev then
        table.insert(Account.inventory, prev)
    end
    HeroInv.selectedBagIndex = nil
    HeroInv.selectedSlotKey = slotKey
    local sd = HeroInv.SLOT_BY_KEY[slotKey]
    setToast((sd and sd.label or slotKey) .. " 슬롯에 [" .. item.name .. "] 장착!", { 0.48, 0.95, 0.72 }, 2.4)
    return true
end

function HeroInv.unequipSlot(Account, slotKey)
    local item = Account.equipped[slotKey]
    if not item then return false end
    Account.equipped[slotKey] = nil
    table.insert(Account.inventory, item)
    HeroInv.selectedSlotKey = nil
    HeroInv.selectedBagIndex = #Account.inventory
    setToast("[" .. item.name .. "] 장착을 해제해 가방으로 이동했습니다.", { 0.78, 0.90, 1.0 }, 2.2)
    return true
end

function HeroInv.upgradeSelectedItem(Account)
    local item = nil
    if HeroInv.selectedSlotKey then
        item = Account.equipped[HeroInv.selectedSlotKey]
    elseif HeroInv.selectedBagIndex then
        item = Account.inventory[HeroInv.selectedBagIndex]
    end
    if not item then return false end
    if item.level >= HeroInv.MAX_ITEM_LEVEL then
        setToast("이미 최대 강화 단계(+" .. HeroInv.MAX_ITEM_LEVEL .. ")에 도달한 장비입니다.", { 1.0, 0.85, 0.35 }, 2.4)
        return false
    end
    local cost = HeroInv.getItemUpgradeCost(item)
    if (Account.gold or 0) < cost then
        setToast("골드가 부족합니다! (필요: " .. cost .. "G)", { 1.0, 0.45, 0.45 }, 2.4)
        return false
    end
    Account.gold = Account.gold - cost
    item.level = item.level + 1
    if Account.stats then
        Account.stats.equipUpgrades = (Account.stats.equipUpgrades or 0) + 1
        Account.dailyStats = Account.dailyStats or {}
        Account.dailyStats.equipUpgrades = (Account.dailyStats.equipUpgrades or 0) + 1
    end
    setToast("[" .. item.name .. "] +" .. item.level .. " 강화 성공! (-" .. cost .. "G)", { 1.0, 0.90, 0.35 }, 2.5)
    return true
end

function HeroInv.sellSelectedBagItem(Account)
    if not HeroInv.selectedBagIndex then return false end
    local item = Account.inventory[HeroInv.selectedBagIndex]
    if not item then return false end
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    local gain = rar.sell + (item.level - 1) * 25
    table.remove(Account.inventory, HeroInv.selectedBagIndex)
    HeroInv.selectedBagIndex = nil
    Account.gold = (Account.gold or 0) + gain
    setToast("[" .. item.name .. "] 판매 완료 (+" .. gain .. "G)", { 1.0, 0.86, 0.28 }, 2.2)
    return true
end

function HeroInv.levelUpHero(Account)
    HeroInv.init(Account)
    local reqCards, reqGold = HeroInv.getHeroLevelUpCost(Account)
    if (Account.heroCards or 0) < reqCards then
        setToast("영웅 카드가 부족합니다! (" .. (Account.heroCards or 0) .. "/" .. reqCards .. "장)", { 1.0, 0.50, 0.45 }, 2.5)
        return false
    end
    if (Account.gold or 0) < reqGold then
        setToast("골드가 부족합니다! (필요: " .. reqGold .. "G)", { 1.0, 0.50, 0.45 }, 2.5)
        return false
    end
    Account.heroCards = Account.heroCards - reqCards
    Account.gold = Account.gold - reqGold
    Account.heroLevel = (Account.heroLevel or 1) + 1
    setToast("영웅 레벨업! Lv." .. Account.heroLevel .. " 달성 (광역 피해·반경·아군 버프 상승!)", { 0.45, 1.0, 0.72 }, 3.0)
    return true
end

function HeroInv.levelUpUnit(Account, unitId)
    HeroInv.init(Account)
    local prog = Account.unitProgress and Account.unitProgress[unitId]
    local ud = HeroInv.UNIT_BY_ID[unitId]
    if not prog or not ud then return false end
    local reqCards, reqGold = HeroInv.getUnitLevelUpCost(prog)
    if prog.cards < reqCards then
        setToast(ud.name .. " 카드가 부족합니다! (" .. prog.cards .. "/" .. reqCards .. "장)", { 1.0, 0.50, 0.45 }, 2.4)
        return false
    end
    if (Account.gold or 0) < reqGold then
        setToast("골드가 부족합니다! (필요: " .. reqGold .. "G)", { 1.0, 0.50, 0.45 }, 2.4)
        return false
    end
    prog.cards = prog.cards - reqCards
    Account.gold = Account.gold - reqGold
    prog.level = prog.level + 1
    setToast(ud.name .. " Lv." .. prog.level .. " 강화 성공! 전장 능력치가 영구 상승합니다.", ud.color, 2.8)
    return true
end

-- === UI 렌더링 ===

local function drawEquipSlotCard(sd, item, selected, UI)
    local rar = item and (HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common) or nil
    local bg = rar and rar.bg or { 0.08, 0.11, 0.17, 0.92 }
    local border = selected and { 1.0, 0.95, 0.45, 1.0 }
        or (rar and { rar.color[1], rar.color[2], rar.color[3], 0.95 } or { 0.32, 0.40, 0.54, 0.65 })
    local hov = UI.isHovered(sd.x, sd.y, sd.w, sd.h, true)
    UI.drawPanel(sd.x, sd.y, sd.w, sd.h, 10, bg, hov and { 1, 0.94, 0.62, 1 } or border, selected and 2.5 or 1.6)

    -- 슬롯 상단 라벨 바
    love.graphics.setColor(rar and rar.color[1] or 0.35, rar and rar.color[2] or 0.45, rar and rar.color[3] or 0.60, rar and 0.28 or 0.18)
    love.graphics.rectangle("fill", sd.x + 2, sd.y + 2, sd.w - 4, 20, 8)
    love.graphics.setColor(rar and rar.color[1] or 0.72, rar and rar.color[2] or 0.80, rar and rar.color[3] or 0.90)
    love.graphics.printf(sd.short, sd.x + 2, sd.y + 4, sd.w - 4, "center")

    if item then
        local meta = HeroInv.KIND_META[item.kind]
        local val = HeroInv.getItemStatValue(item)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(item.name, sd.x + 4, sd.y + 25, sd.w - 8, "center")
        love.graphics.setColor(1.0, 0.92, 0.45)
        love.graphics.printf("+" .. item.level .. "  (" .. meta.statLabel:sub(1, 6) .. "+" .. val .. meta.unit .. ")", sd.x + 2, sd.y + sd.h - 21, sd.w - 4, "center")
    else
        love.graphics.setColor(0.48, 0.54, 0.64, 0.75)
        love.graphics.printf("비어 있음", sd.x + 4, sd.y + sd.h / 2 + 2, sd.w - 8, "center")
    end
end

local function drawHeroGearTab(Account, UI, Assets)
    local bonuses = HeroInv.getHeroBonuses(Account)

    -- 1) 중앙 영웅 전신 스테이지 & 영웅 레벨업 카드
    UI.drawPanel(122, 136, 476, 268, 16, { 0.08, 0.12, 0.20, 0.96 }, { 0.45, 0.78, 1.0, 0.72 }, 2)
    local curHero = HeroRoster.getSelectedHero(Account)
    -- 영웅 배경 빛무리
    love.graphics.setColor(curHero.color[1], curHero.color[2], curHero.color[3], 0.22)
    love.graphics.circle("fill", 252, 242, 72)
    love.graphics.setColor(curHero.color[1], curHero.color[2], curHero.color[3], 0.45)
    love.graphics.circle("line", 252, 242, 72)

    if Assets and Assets.heroAvatar and (Account.selectedHeroId or "human") == "human" then
        local av = Assets.heroAvatar
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(av, 252, 236, 0, 150 / av:getWidth(), 150 / av:getHeight(), av:getWidth() / 2, av:getHeight() / 2)
    elseif Assets and Assets.spriteSheet and Assets.frames and Assets.frames[1] then
        local _, _, fw, fh = Assets.frames[1]:getViewport()
        love.graphics.setColor(curHero.color[1] * 0.4 + 0.6, curHero.color[2] * 0.4 + 0.6, curHero.color[3] * 0.4 + 0.6)
        love.graphics.draw(Assets.spriteSheet, Assets.frames[1], 252, 236, 0, 1.35, 1.35, fw / 2, fh / 2)
    else
        love.graphics.setColor(curHero.color[1], curHero.color[2], curHero.color[3])
        love.graphics.rectangle("fill", 214, 186, 76, 98, 12)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("영웅", 214, 226, 76, "center")
    end

    -- 영웅 타이틀 & 레벨 배지
    love.graphics.setColor(curHero.color[1], curHero.color[2], curHero.color[3])
    love.graphics.printf(curHero.name .. "  Lv." .. (Account.heroLevel or 1), 130, 144, 236, "center", 0, 1.05, 1.05)
    love.graphics.setColor(0.84, 0.92, 1.0)
    love.graphics.printf("스킬: " .. curHero.skillName, 130, 168, 236, "center")

    -- 우측 실시간 스탯 요약 카드
    UI.drawPanel(370, 148, 214, 152, 12, { 0.06, 0.09, 0.15, 0.94 }, { 0.95, 0.80, 0.30, 0.55 }, 1.2)
    love.graphics.setColor(1.0, 0.90, 0.45)
    love.graphics.printf("적용 전투 능력치", 374, 154, 206, "center")
    love.graphics.setColor(0.88, 0.95, 1.0)
    local statsTxt = string.format(
        "광역 피해: %d (+%d)\n광역 반경: %d (+%d)\n스킬 쿨: %.1fs (-%.1fs)\n영웅 이속: %d (+%d)\n아군 공/체: +%d%% / +%d%%",
        35 + bonuses.aoePower, bonuses.aoePower,
        120 + bonuses.aoeRadius, bonuses.aoeRadius,
        math.max(9.0, 15.0 - bonuses.cdReduce), bonuses.cdReduce,
        260 + bonuses.heroSpeed, bonuses.heroSpeed,
        bonuses.armyAtkPct, bonuses.armyHpPct
    )
    love.graphics.printf(statsTxt, 382, 178, 194, "left")

    -- 영웅 레벨업 바 (영웅 카드 + 골드 소모)
    local reqCards, reqGold = HeroInv.getHeroLevelUpCost(Account)
    local canHeroUp = (Account.heroCards or 0) >= reqCards and (Account.gold or 0) >= reqGold
    love.graphics.setColor(0.76, 0.92, 1.0)
    love.graphics.printf("영웅 카드: " .. (Account.heroCards or 0) .. " / " .. reqCards .. "장", 136, 314, 224, "center")
    local cardRatio = math.max(0, math.min(1, (Account.heroCards or 0) / math.max(1, reqCards)))
    love.graphics.setColor(0.05, 0.08, 0.14)
    love.graphics.rectangle("fill", 148, 336, 200, 10, 5)
    love.graphics.setColor(0.32, 0.86, 1.0)
    love.graphics.rectangle("fill", 148, 336, 200 * cardRatio, 10, 5)

    UI.drawButton(370, 310, 214, 46,
        "영웅 레벨업 (" .. reqGold .. "G)",
        { 0.18, 0.62, 0.42 }, { 1, 1, 1 },
        canHeroUp and UI.isHovered(370, 310, 214, 46, true),
        not canHeroUp, 10)
    love.graphics.setColor(0.75, 0.84, 0.94)
    love.graphics.printf("레벨당 광역피해+6 · 반경+4 · 아군+2%", 136, 368, 448, "center")

    -- 2) 14개 장비 슬롯 렌더링 (좌4 + 하단3 + 우4 + 부적3)
    for _, sd in ipairs(HeroInv.SLOT_DEFS) do
        drawEquipSlotCard(sd, Account.equipped[sd.key], HeroInv.selectedSlotKey == sd.key, UI)
    end

    -- 3) 가방(인벤토리) 그리드 영역
    UI.drawPanel(18, 584, 684, 378, 16, { 0.07, 0.10, 0.16, 0.95 }, { 0.42, 0.68, 0.95, 0.55 }, 1.5)

    -- 필터 탭 (전체 / 무기·방어 / 악세사리 / 부적)
    local filters = {
        { id = "all",       label = "전체" },
        { id = "gear",      label = "무기·방어" },
        { id = "accessory", label = "악세사리" },
        { id = "talisman",  label = "부적" }
    }
    for i, f in ipairs(filters) do
        local fx = 30 + (i - 1) * 118
        local active = (HeroInv.bagFilter == f.id)
        UI.drawButton(fx, 594, 110, 30, f.label,
            active and { 0.22, 0.54, 0.88 } or { 0.14, 0.18, 0.28 },
            { 1, 1, 1 }, UI.isHovered(fx, 594, 110, 30, true), false, 8)
    end

    local filtered = getFilteredBag(Account)
    local perPage = 15 -- 5열 x 3행
    local maxPage = math.max(1, math.ceil(#filtered / perPage))
    HeroInv.bagPage = math.max(1, math.min(maxPage, HeroInv.bagPage))

    -- 페이지 이동 버튼
    UI.drawButton(524, 594, 42, 30, "◀", { 0.16, 0.21, 0.32 }, { 1, 1, 1 }, UI.isHovered(524, 594, 42, 30, true), HeroInv.bagPage <= 1, 7)
    love.graphics.setColor(0.88, 0.94, 1.0)
    love.graphics.printf(HeroInv.bagPage .. "/" .. maxPage, 570, 601, 70, "center")
    UI.drawButton(644, 594, 42, 30, "▶", { 0.16, 0.21, 0.32 }, { 1, 1, 1 }, UI.isHovered(644, 594, 42, 30, true), HeroInv.bagPage >= maxPage, 7)

    -- 가방 5x3 셀 렌더링
    local startIdx = (HeroInv.bagPage - 1) * perPage + 1
    for cell = 0, perPage - 1 do
        local col = cell % 5
        local row = math.floor(cell / 5)
        local cx = 30 + col * 134
        local cy = 636 + row * 104
        local cw, ch = 124, 94
        local entry = filtered[startIdx + cell]
        if entry then
            local item = entry.item
            local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
            local meta = HeroInv.KIND_META[item.kind]
            local sel = (HeroInv.selectedBagIndex == entry.bagIdx)
            local hov = UI.isHovered(cx, cy, cw, ch, true)
            UI.drawPanel(cx, cy, cw, ch, 10, rar.bg,
                sel and { 1.0, 0.95, 0.42, 1.0 } or (hov and { 1, 1, 1, 0.9 } or { rar.color[1], rar.color[2], rar.color[3], 0.9 }),
                sel and 2.5 or 1.5)
            love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3], 0.28)
            love.graphics.rectangle("fill", cx + 2, cy + 2, cw - 4, 22, 8)
            love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3])
            love.graphics.printf("[" .. rar.label .. "] " .. meta.label, cx + 2, cy + 5, cw - 4, "center")
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(item.name, cx + 4, cy + 30, cw - 8, "center")
            love.graphics.setColor(1.0, 0.92, 0.45)
            love.graphics.printf("+" .. item.level .. "  " .. meta.statLabel:sub(1, 6) .. "+" .. HeroInv.getItemStatValue(item) .. meta.unit, cx + 2, cy + 68, cw - 4, "center")
        else
            love.graphics.setColor(0.05, 0.08, 0.13, 0.72)
            love.graphics.rectangle("fill", cx, cy, cw, ch, 10)
            love.graphics.setColor(0.25, 0.32, 0.44, 0.35)
            love.graphics.rectangle("line", cx, cy, cw, ch, 10)
        end
    end

    -- 4) 하단 선택 장비 상세 & 업그레이드/장착/판매 패널
    UI.drawPanel(18, 974, 684, 224, 16, { 0.08, 0.11, 0.18, 0.97 }, { 0.95, 0.80, 0.30, 0.78 }, 2)
    local selItem = nil
    local isEquippedSel = false
    if HeroInv.selectedSlotKey then
        selItem = Account.equipped[HeroInv.selectedSlotKey]
        isEquippedSel = (selItem ~= nil)
    elseif HeroInv.selectedBagIndex then
        selItem = Account.inventory[HeroInv.selectedBagIndex]
    end

    if selItem then
        local rar = HeroInv.RARITY[selItem.rarity] or HeroInv.RARITY.common
        local meta = HeroInv.KIND_META[selItem.kind]
        local curVal = HeroInv.getItemStatValue(selItem)
        local nextDummy = { kind = selItem.kind, rarity = selItem.rarity, level = selItem.level + 1 }
        local nextVal = HeroInv.getItemStatValue(nextDummy)
        local upCost = HeroInv.getItemUpgradeCost(selItem)
        local canUp = selItem.level < HeroInv.MAX_ITEM_LEVEL and (Account.gold or 0) >= upCost

        love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3])
        love.graphics.print("[" .. rar.label .. "] " .. selItem.name .. "  (+" .. selItem.level .. ")", 36, 992, 0, 1.2, 1.2)
        love.graphics.setColor(0.78, 0.88, 0.98)
        love.graphics.print("부위: " .. meta.label .. (isEquippedSel and "  (현재 장착 중)" or "  (가방 보관 중)"), 36, 1028)
        love.graphics.setColor(0.55, 1.0, 0.78)
        love.graphics.print("현재 효과: " .. meta.statLabel .. " +" .. curVal .. meta.unit .. "   →   강화 시 +" .. nextVal .. meta.unit, 36, 1058)

        -- 액션 버튼 (장착/해제, 장비 업그레이드, 판매)
        if isEquippedSel then
            UI.drawButton(36, 1112, 200, 58, "장착 해제", { 0.34, 0.38, 0.50 }, { 1, 1, 1 }, UI.isHovered(36, 1112, 200, 58, true), false, 12, 1.1)
        else
            UI.drawButton(36, 1112, 200, 58, "장비 장착", { 0.18, 0.56, 0.88 }, { 1, 1, 1 }, UI.isHovered(36, 1112, 200, 58, true), false, 12, 1.1)
        end

        UI.drawButton(254, 1112, 250, 58,
            selItem.level >= HeroInv.MAX_ITEM_LEVEL and ("최대 강화 (+" .. HeroInv.MAX_ITEM_LEVEL .. ")") or ("장비 업그레이드 (" .. upCost .. "G)"),
            { 0.92, 0.66, 0.14 }, { 0.12, 0.07, 0.01 },
            canUp and UI.isHovered(254, 1112, 250, 58, true), not canUp, 12, 1.05)

        if not isEquippedSel then
            local gain = rar.sell + (selItem.level - 1) * 25
            UI.drawButton(522, 1112, 162, 58, "판매 (+" .. gain .. "G)", { 0.62, 0.22, 0.24 }, { 1, 1, 1 }, UI.isHovered(522, 1112, 162, 58, true), false, 12)
        else
            UI.drawButton(522, 1112, 162, 58, "장착 중", { 0.20, 0.24, 0.32 }, { 0.7, 0.75, 0.82 }, false, true, 12)
        end
    else
        love.graphics.setColor(0.82, 0.90, 0.98)
        love.graphics.printf("상단 장착 슬롯 또는 가방의 장비를 클릭하면\n장착 · 해제 · 골드 업그레이드를 진행할 수 있습니다.", 36, 1052, 648, "center", 0, 1.05, 1.05)
    end
end

local function drawHeroSelectTab(Account, UI)
    local curHero = HeroRoster.getSelectedHero(Account)
    UI.drawPanel(18, 136, 684, 70, 14, { 0.08, 0.12, 0.20, 0.95 }, { curHero.color[1], curHero.color[2], curHero.color[3], 0.85 }, 1.8)
    love.graphics.setColor(1.0, 0.92, 0.45)
    love.graphics.printf("보유 영웅 선택 — 현재 출전: " .. curHero.name .. " (" .. curHero.skillName .. ")", 26, 148, 668, "center", 0, 1.08, 1.08)
    love.graphics.setColor(0.80, 0.90, 0.98)
    love.graphics.printf("영웅을 교체하면 전장 유닛 8종(기본 5종 + 특수 3종)과 영웅 고유 스킬이 모두 변경됩니다!", 26, 178, 668, "center")

    for i, hid in ipairs(HeroRoster.ORDER) do
        local h = HeroRoster.HEROES[hid]
        local y = 222 + (i - 1) * 194
        local owned = Account.ownedHeroes and Account.ownedHeroes[hid] == true
        local selected = (Account.selectedHeroId == hid)
        local u = h.units

        UI.drawPanel(18, y, 684, 180, 16,
            selected and { 0.11, 0.16, 0.26, 0.98 } or { 0.08, 0.11, 0.17, 0.94 },
            selected and { 1.0, 0.92, 0.35, 1.0 } or { h.color[1], h.color[2], h.color[3], owned and 0.85 or 0.35 },
            selected and 2.5 or 1.6)

        -- 좌측 종족 엠블럼 (영웅 전신 일러스트가 있으면 표시)
        local art = HeroInv._assets and HeroInv._assets.heroArt and HeroInv._assets.heroArt[hid]
        if art and art.full then
            local iw, ih = art.full:getDimensions()
            local sc = math.max(102 / iw, 144 / ih)
            love.graphics.stencil(function() love.graphics.rectangle("fill", 32, y + 18, 102, 144, 12) end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
            if owned then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.35, 0.35, 0.4) end
            love.graphics.draw(art.full, 32 + 51 - iw * sc / 2, y + 18, 0, sc, sc)
            love.graphics.setStencilTest()
            love.graphics.setColor(0, 0, 0, 0.6)
            love.graphics.rectangle("fill", 32, y + 136, 102, 26, 0)
            love.graphics.setColor(h.color[1], h.color[2], h.color[3], owned and 1.0 or 0.45)
            love.graphics.rectangle("line", 32, y + 18, 102, 144, 12)
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(selected and "출전 중" or (owned and "보유" or "잠김"), 32, y + 141, 102, "center")
        else
            love.graphics.setColor(h.color[1], h.color[2], h.color[3], owned and 0.26 or 0.12)
            love.graphics.rectangle("fill", 32, y + 18, 102, 144, 12)
            love.graphics.setColor(h.color[1], h.color[2], h.color[3], owned and 1.0 or 0.45)
            love.graphics.rectangle("line", 32, y + 18, 102, 144, 12)
            love.graphics.printf(selected and "출전 중" or (owned and "보유" or "잠김"), 32, y + 74, 102, "center", 0, 1.1, 1.1)
        end

        -- 중앙 영웅 스킬 & 8종 유닛 안내
        love.graphics.setColor(h.color[1], h.color[2], h.color[3])
        love.graphics.print(h.name .. "  ·  " .. h.title, 150, y + 16, 0, 1.15, 1.15)
        love.graphics.setColor(1.0, 0.92, 0.50)
        love.graphics.print("고유 스킬 [" .. h.skillName .. "]: " .. h.skillDesc, 150, y + 48)
        love.graphics.setColor(0.84, 0.92, 1.0)
        love.graphics.printf(
            "기본: " .. u.Knight.name .. "(→" .. u.Swordsman.name .. "/" .. u.Berserker.name .. ") · " .. u.Lancer.name .. "(→" .. u.Horseman.name .. ") · " .. u.Archer.name .. " · " .. u.Mage.name .. " · " .. u.King.name,
            150, y + 76, 354, "left"
        )
        love.graphics.setColor(0.58, 1.0, 0.80)
        love.graphics.printf(
            "특수: " .. u.Special1.name .. " · " .. u.Special2.name,
            150, y + 122, 354, "left"
        )

        -- 우측 선택 버튼
        if selected then
            UI.drawButton(516, y + 54, 168, 72, "출전 중 ★", { 0.18, 0.58, 0.36 }, { 1, 1, 1 }, false, true, 12, 1.1)
        elseif owned then
            UI.drawButton(516, y + 54, 168, 72, "영웅 선택", { 0.20, 0.52, 0.86 }, { 1, 1, 1 }, UI.isHovered(516, y + 54, 168, 72, true), false, 12, 1.1)
        else
            local costTxt = (h.unlockCurrency == "gems") and ("상점 " .. h.unlockCost .. "보석") or ("상점 " .. h.unlockCost .. "G")
            UI.drawButton(516, y + 54, 168, 72, "미보유\n(" .. costTxt .. ")", { 0.22, 0.25, 0.34 }, { 0.78, 0.84, 0.94 }, false, true, 12)
        end
    end
end

local function drawUnitsTab(Account, UI)
    local curHero = HeroRoster.getSelectedHero(Account)
    UI.drawPanel(18, 136, 684, 64, 14, { 0.08, 0.12, 0.20, 0.95 }, { curHero.color[1], curHero.color[2], curHero.color[3], 0.75 }, 1.5)
    love.graphics.setColor(1.0, 0.92, 0.45)
    love.graphics.printf(curHero.name .. " 병력 영구 레벨업 (전투 승리 보상 상자에서 유닛 카드 획득)", 26, 148, 668, "center", 0, 1.02, 1.02)
    love.graphics.setColor(0.75, 0.88, 0.98)
    love.graphics.printf("특수 유닛(" .. curHero.units.Special1.name .. " · " .. curHero.units.Special2.name .. ")과 전직은 전장 건설 카드로 해금됩니다.", 26, 174, 668, "center")

    for i, ud in ipairs(HeroInv.UNIT_DEFS) do
        local y = 216 + (i - 1) * 192
        local prog = Account.unitProgress[ud.id]
        local fSpec = curHero.units[ud.id]
        local displayName = fSpec and fSpec.name or ud.name
        local reqCards, reqGold = HeroInv.getUnitLevelUpCost(prog)
        local canUp = prog.cards >= reqCards and (Account.gold or 0) >= reqGold

        UI.drawPanel(18, y, 684, 176, 16, { 0.08, 0.11, 0.18, 0.96 }, { ud.color[1], ud.color[2], ud.color[3], 0.85 }, 2)
        -- 좌측 컬러 배지
        love.graphics.setColor(ud.color[1], ud.color[2], ud.color[3], 0.24)
        love.graphics.rectangle("fill", 32, y + 18, 108, 140, 12)
        love.graphics.setColor(ud.color[1], ud.color[2], ud.color[3])
        love.graphics.rectangle("line", 32, y + 18, 108, 140, 12)
        love.graphics.printf("Lv." .. prog.level, 32, y + 48, 108, "center", 0, 1.4, 1.4)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(displayName, 34, y + 102, 104, "center")

        -- 중앙 스탯 및 카드 게이지
        love.graphics.setColor(ud.color[1], ud.color[2], ud.color[3])
        love.graphics.print(displayName .. "  (" .. ud.role .. ")", 158, y + 22, 0, 1.15, 1.15)
        local extra = prog.level - 1
        love.graphics.setColor(0.88, 0.95, 1.0)
        love.graphics.print(
            string.format("현재 보너스: 체력 +%d%%  |  공격력 +%d  |  방어력 +%d",
                extra * ud.hpPctPerLv, extra * ud.atkPerLv, extra * ud.defPerLv),
            158, y + 58
        )
        love.graphics.setColor(0.62, 1.0, 0.78)
        love.graphics.print(
            string.format("다음 레벨업: 체력 +%d%%  ·  공격력 +%d  ·  방어력 +%d",
                ud.hpPctPerLv, ud.atkPerLv, ud.defPerLv),
            158, y + 84
        )

        local ratio = math.max(0, math.min(1, prog.cards / math.max(1, reqCards)))
        love.graphics.setColor(0.05, 0.08, 0.14)
        love.graphics.rectangle("fill", 158, y + 122, 290, 22, 8)
        love.graphics.setColor(ud.color[1], ud.color[2], ud.color[3], 0.90)
        love.graphics.rectangle("fill", 158, y + 122, 290 * ratio, 22, 8)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("카드  " .. prog.cards .. " / " .. reqCards .. "장", 158, y + 125, 290, "center")

        -- 우측 업그레이드 버튼
        UI.drawButton(470, y + 56, 212, 86,
            "레벨업\n(" .. reqGold .. "G)",
            { 0.92, 0.66, 0.14 }, { 0.12, 0.07, 0.01 },
            canUp and UI.isHovered(470, y + 56, 212, 86, true),
            not canUp, 14, 1.1)
    end
end

-- 스킬 탭: 영웅 광역 마법 · 왕의 돌격 · 마법사 속성 3종 (아이콘은 main.lua가 HeroInv.skillIcons에 넣어 줌)
local function drawSkillTab(Account, UI)
    local hb = HeroInv.getHeroBonuses(Account)
    local icons = HeroInv.skillIcons or {}
    local rows = {
        { icon = icons.aoe, name = "영웅 광역 마법", color = { 1.0, 0.82, 0.35 },
          desc = "전장 아무 곳이나 눌러 범위 피해\n피해 " .. (35 + hb.aoePower) .. " · 반경 " .. (120 + hb.aoeRadius) .. " · 재사용 " .. string.format("%.1f", math.max(9, 15 - hb.cdReduce)) .. "초" },
        { icon = icons.king, name = "왕의 돌격", color = { 1.0, 0.55, 0.4 },
          desc = "왕 출격(400G) 후 사용 · 왕 주변 아군 6초 광폭화\n공격 속도·이동 속도 증가 · 재사용 18초" },
        { icon = icons.fire, name = "마법사: 불 속성", color = { 1.0, 0.5, 0.25 },
          desc = "적중한 적에게 화상 지속 피해\n폭발 + 불꽃 이펙트" },
        { icon = icons.ice, name = "마법사: 물 속성", color = { 0.45, 0.8, 1.0 },
          desc = "적중한 적의 이동·공격 속도 둔화\n물보라 이펙트" },
        { icon = icons.wind, name = "마법사: 바람 속성", color = { 0.4, 0.95, 0.8 },
          desc = "공격력 증가 · 사거리 +45 · 범위 +1\n회오리 이펙트" },
    }
    for i, r in ipairs(rows) do
        local y = 146 + (i - 1) * 166
        UI.drawPanel(24, y, 672, 150, 14, { 0.08, 0.11, 0.18, 0.96 }, { r.color[1], r.color[2], r.color[3], 0.85 }, 1.6)
        if r.icon then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(r.icon, 44, y + 17, 0, 116 / r.icon:getWidth(), 116 / r.icon:getHeight())
        end
        love.graphics.setColor(r.color[1], r.color[2], r.color[3])
        love.graphics.print(r.name, 182, y + 22, 0, 1.3, 1.3)
        love.graphics.setColor(0.88, 0.93, 1.0)
        love.graphics.printf(r.desc, 182, y + 64, 490, "left")
    end
end

local function drawChestTab(Account, UI)
    local chests = Account.pendingChests or 0
    UI.drawPanel(18, 136, 684, 340, 18, { 0.09, 0.12, 0.20, 0.96 }, { 1.0, 0.82, 0.25, 0.90 }, 2)

    -- 상자 그래픽
    local pulse = (chests > 0) and (0.25 + 0.15 * math.sin(love.timer.getTime() * 4)) or 0.08
    love.graphics.setColor(1.0, 0.80, 0.20, pulse)
    love.graphics.circle("fill", 360, 250, 82)
    UI.drawPanel(284, 188, 152, 114, 14, { 0.56, 0.34, 0.12, 0.98 }, { 1.0, 0.84, 0.28, 1.0 }, 3)
    love.graphics.setColor(1.0, 0.84, 0.26)
    love.graphics.rectangle("fill", 284, 232, 152, 18)
    love.graphics.rectangle("fill", 346, 224, 28, 34, 5)
    love.graphics.setColor(0.20, 0.12, 0.02)
    love.graphics.circle("fill", 360, 241, 6)

    love.graphics.setColor(1.0, 0.92, 0.45)
    love.graphics.printf("보유 승리 보상 상자: " .. chests .. "개", 36, 318, 648 / 1.25, "center", 0, 1.25, 1.25)
    love.graphics.setColor(0.84, 0.92, 0.98)
    love.graphics.printf("전투 승리 시 상자 1개 획득 · 개봉 시 5가지 보상(골드 + 영웅카드 + 유닛카드 2종 + 장비) 지급", 36, 356, 648, "center")

    UI.drawButton(200, 396, 320, 62,
        chests > 0 and ("상자 열기 (5가지 보상 획득!)") or "보유 상자 없음 (전투 승리 필요)",
        { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 },
        chests > 0 and UI.isHovered(200, 396, 320, 62, true),
        chests <= 0, 14, 1.15)

    -- 최근 개봉한 5가지 보상 카드 표시
    UI.drawPanel(18, 496, 684, 700, 18, { 0.07, 0.10, 0.16, 0.95 }, { 0.48, 0.78, 1.0, 0.65 }, 1.5)
    love.graphics.setColor(1.0, 0.92, 0.45)
    love.graphics.printf("획득 보상 내역 (1상자 · 총 5가지 보상)", 28, 514, 664 / 1.15, "center", 0, 1.15, 1.15)

    if HeroInv.lastOpenedRewards then
        for i, rw in ipairs(HeroInv.lastOpenedRewards) do
            local ry = 562 + (i - 1) * 118
            local glow = (HeroInv.chestAnimTimer > 0) and (HeroInv.chestAnimTimer / 0.65) or 0
            UI.drawPanel(42, ry, 636, 102, 14,
                { 0.10 + glow * 0.12, 0.14 + glow * 0.12, 0.22 + glow * 0.10, 0.96 },
                { rw.color[1], rw.color[2], rw.color[3], 0.95 }, 2)
            love.graphics.setColor(rw.color[1], rw.color[2], rw.color[3], 0.25)
            love.graphics.rectangle("fill", 44, ry + 2, 168, 98, 12)
            love.graphics.setColor(rw.color[1], rw.color[2], rw.color[3])
            love.graphics.printf(rw.tag, 50, ry + 42, 156, "center")
            love.graphics.setColor(1, 1, 1)
            love.graphics.print(rw.title, 230, ry + 24, 0, 1.25, 1.25)
            love.graphics.setColor(0.80, 0.90, 0.98)
            love.graphics.print(rw.desc, 230, ry + 62)
        end
    else
        love.graphics.setColor(0.68, 0.78, 0.90)
        love.graphics.printf("위의 [상자 열기] 버튼을 누르면\n골드 · 영웅 카드 · 유닛 카드 2종 · 장비 1개 등\n총 5가지 보상이 이곳에 공개됩니다!", 48, 780, 624, "center", 0, 1.1, 1.1)
    end
end

function HeroInv.draw(Account, UI, Assets, PortraitW, PortraitH)
    HeroInv._assets = Assets
    HeroInv.init(Account)
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)

    love.graphics.clear(0.06, 0.08, 0.13)

    -- 상단 헤더 바
    love.graphics.setColor(0.05, 0.07, 0.12, 0.98)
    love.graphics.rectangle("fill", 0, 0, PortraitW, 70)
    love.graphics.setColor(0.95, 0.78, 0.28, 0.50)
    love.graphics.rectangle("fill", 0, 68, PortraitW, 2)

    UI.drawButton(16, 15, 108, 40, "← 마을", { 0.20, 0.26, 0.38 }, { 1, 1, 1 }, UI.isHovered(16, 15, 108, 40, true), false, 10)

    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.print("군대", 138, 22, 0, 1.25, 1.25)

    -- 우상단 재화 요약 (골드 / 영웅카드)
    UI.drawPanel(370, 14, 168, 42, 10, { 0.20, 0.15, 0.06, 0.96 }, { 0.96, 0.78, 0.22, 0.85 }, 1.2)
    love.graphics.setColor(1.0, 0.90, 0.35)
    love.graphics.printf("골드 " .. (Account.gold or 0) .. "G", 374, 26, 160, "center")

    UI.drawPanel(548, 14, 156, 42, 10, { 0.10, 0.20, 0.34, 0.96 }, { 0.40, 0.80, 1.0, 0.85 }, 1.2)
    love.graphics.setColor(0.75, 0.94, 1.0)
    love.graphics.printf("영웅카드 " .. (Account.heroCards or 0) .. "장", 552, 26, 148, "center")

    -- 메인 4탭 바 (영웅 선택 / 장비 & 성장 / 유닛 강화 / 보상 상자)
    local chests = Account.pendingChests or 0
    local tabs = {
        { id = "hero",   label = "영웅" },
        { id = "units",  label = "병사" },
        { id = "skill",  label = "스킬" },
        { id = "chest",  label = "보상 상자 (" .. chests .. ")" }
    }
    for i, tb in ipairs(tabs) do
        local tx = 16 + (i - 1) * 174
        local active = (HeroInv.activeTab == tb.id)
        UI.drawButton(tx, 80, 166, 42, tb.label,
            active and { 0.22, 0.54, 0.88 } or { 0.13, 0.17, 0.26 },
            { 1, 1, 1 }, UI.isHovered(tx, 80, 166, 42, true), false, 10, 1.0)
    end

    if HeroInv.activeTab == "select" then
        drawHeroSelectTab(Account, UI)
    elseif HeroInv.activeTab == "hero" then
        drawHeroGearTab(Account, UI, Assets)
    elseif HeroInv.activeTab == "units" then
        drawUnitsTab(Account, UI)
    elseif HeroInv.activeTab == "skill" then
        drawSkillTab(Account, UI)
    else
        drawChestTab(Account, UI)
    end

    -- 하단 안내 토스트 바
    if HeroInv.toastTimer > 0 then
        local a = math.min(1, HeroInv.toastTimer)
        UI.drawPanel(24, PortraitH - 64, PortraitW - 48, 44, 12, { 0.05, 0.08, 0.14, 0.94 * a }, { HeroInv.toastColor[1], HeroInv.toastColor[2], HeroInv.toastColor[3], 0.85 * a }, 1.5)
        love.graphics.setColor(HeroInv.toastColor[1], HeroInv.toastColor[2], HeroInv.toastColor[3], a)
        love.graphics.printf(HeroInv.toastMsg, 34, PortraitH - 50, PortraitW - 68, "center")
    end

    love.graphics.pop()
end

-- === 입력 처리 ===

function HeroInv.mousepressed(x, y, button, Account)
    if button ~= 1 then return end
    HeroInv.init(Account)

    -- 뒤로가기 버튼
    if isInside(x, y, 16, 15, 108, 40) then
        HeroInv.closeScreen()
        return
    end

    -- 상단 메인 4탭 전환
    local tabIds = { "hero", "units", "skill", "chest" }
    for i, tid in ipairs(tabIds) do
        local tx = 16 + (i - 1) * 174
        if isInside(x, y, tx, 80, 166, 42) then
            HeroInv.activeTab = tid
            return
        end
    end

    if HeroInv.activeTab == "select" then
        for i, hid in ipairs(HeroRoster.ORDER) do
            local yRow = 222 + (i - 1) * 194
            if isInside(x, y, 516, yRow + 54, 168, 72) then
                if Account.ownedHeroes and Account.ownedHeroes[hid] then
                    HeroRoster.selectHero(Account, hid)
                    local h = HeroRoster.getHero(hid)
                    setToast("출전 영웅을 [" .. h.name .. "]으로 변경했습니다! 전용 유닛·스킬이 적용됩니다.", h.color, 2.8)
                else
                    setToast("미보유 영웅입니다. 하단 [상점 → 영웅 상점]에서 먼저 해금해 주세요!", { 1.0, 0.65, 0.45 }, 2.6)
                end
                return
            end
        end
    elseif HeroInv.activeTab == "hero" then
        -- 영웅 레벨업 버튼
        if isInside(x, y, 370, 310, 214, 46) then
            HeroInv.levelUpHero(Account)
            return
        end

        -- 14개 장비 슬롯 클릭
        for _, sd in ipairs(HeroInv.SLOT_DEFS) do
            if isInside(x, y, sd.x, sd.y, sd.w, sd.h) then
                HeroInv.selectedSlotKey = sd.key
                HeroInv.selectedBagIndex = nil
                return
            end
        end

        -- 가방 필터 탭
        local filterIds = { "all", "gear", "accessory", "talisman" }
        for i, fid in ipairs(filterIds) do
            local fx = 30 + (i - 1) * 118
            if isInside(x, y, fx, 594, 110, 30) then
                HeroInv.bagFilter = fid
                HeroInv.bagPage = 1
                return
            end
        end

        -- 가방 페이지 이동
        local filtered = getFilteredBag(Account)
        local maxPage = math.max(1, math.ceil(#filtered / 15))
        if isInside(x, y, 524, 594, 42, 30) and HeroInv.bagPage > 1 then
            HeroInv.bagPage = HeroInv.bagPage - 1
            return
        end
        if isInside(x, y, 644, 594, 42, 30) and HeroInv.bagPage < maxPage then
            HeroInv.bagPage = HeroInv.bagPage + 1
            return
        end

        -- 가방 5x3 셀 클릭
        local startIdx = (HeroInv.bagPage - 1) * 15 + 1
        for cell = 0, 14 do
            local col = cell % 5
            local row = math.floor(cell / 5)
            local cx = 30 + col * 134
            local cy = 636 + row * 104
            if isInside(x, y, cx, cy, 124, 94) then
                local entry = filtered[startIdx + cell]
                if entry then
                    HeroInv.selectedBagIndex = entry.bagIdx
                    HeroInv.selectedSlotKey = nil
                end
                return
            end
        end

        -- 하단 상세 패널 액션 버튼
        local hasSlotItem = HeroInv.selectedSlotKey and Account.equipped[HeroInv.selectedSlotKey] ~= nil
        local hasBagItem = HeroInv.selectedBagIndex and Account.inventory[HeroInv.selectedBagIndex] ~= nil
        if hasSlotItem or hasBagItem then
            if isInside(x, y, 36, 1112, 200, 58) then
                if hasSlotItem then
                    HeroInv.unequipSlot(Account, HeroInv.selectedSlotKey)
                else
                    HeroInv.equipFromBag(Account, HeroInv.selectedBagIndex)
                end
                return
            elseif isInside(x, y, 254, 1112, 250, 58) then
                HeroInv.upgradeSelectedItem(Account)
                return
            elseif hasBagItem and isInside(x, y, 522, 1112, 162, 58) then
                HeroInv.sellSelectedBagItem(Account)
                return
            end
        end
    elseif HeroInv.activeTab == "units" then
        for i, ud in ipairs(HeroInv.UNIT_DEFS) do
            local yRow = 216 + (i - 1) * 192
            if isInside(x, y, 470, yRow + 56, 212, 86) then
                HeroInv.levelUpUnit(Account, ud.id)
                return
            end
        end
    elseif HeroInv.activeTab == "chest" then
        if isInside(x, y, 200, 396, 320, 62) then
            HeroInv.openOneChest(Account)
            return
        end
    end
end

function HeroInv.keypressed(key)
    if key == "escape" then
        HeroInv.closeScreen()
        return true
    end
    return false
end

return HeroInv
