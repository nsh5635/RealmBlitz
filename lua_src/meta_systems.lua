-- Realm Blitz 메타 시스템 모듈 (meta_systems.lua)
-- 포함 시스템: 상점(Shop) · 랭킹(Ranking) · 퀘스트(Quest) · 펫(Pet)
-- 720x1280 세로(9:16) 모바일 RPG 레이아웃 기준

local HeroRoster = require("hero_roster")
local MetaSys = {}

MetaSys.activeScreen = nil -- nil | "shop" | "ranking" | "quest" | "pet"
MetaSys.shopTab = "daily"  -- "daily" | "chest" | "hero_shop"
MetaSys.questTab = "daily" -- "daily" | "achieve"
MetaSys.rankTab = "power"  -- "power" | "stage" | "wins"
MetaSys.selectedPetId = nil
MetaSys.toastMsg = ""
MetaSys.toastTimer = 0
MetaSys.toastColor = { 0.78, 1.0, 0.84 }

-- === 1. 펫(Pet) 데이터 정의 ===
MetaSys.PET_DEFS = {
    {
        id = "gold_slime", name = "황금 슬라임", rarity = "common",
        role = "경제 지원", desc = "일꾼 채굴 시 추가 골드 +3G (레벨당 +1G)",
        color = { 1.00, 0.84, 0.22 },
        bonusType = "mineGold", baseVal = 3, perLv = 1, unit = "G"
    },
    {
        id = "flame_wolf", name = "불꽃 늑대", rarity = "rare",
        role = "화력 지원", desc = "영웅 광역 피해 +8 · 아군 공격력 +4% (레벨당 상승)",
        color = { 1.00, 0.44, 0.22 },
        bonusType = "atkPower", baseVal = 8, perLv = 4, unit = ""
    },
    {
        id = "guard_turtle", name = "수호 거북", rarity = "rare",
        role = "방어 지원", desc = "아군 전체 체력 +6% · 방어력 +2 (레벨당 상승)",
        color = { 0.34, 0.88, 0.60 },
        bonusType = "hpDef", baseVal = 6, perLv = 3, unit = "%"
    },
    {
        id = "wind_hawk", name = "질풍 매", rarity = "epic",
        role = "기동 지원", desc = "영웅 이속 +18 · 스킬 쿨타임 -0.8s (레벨당 상승)",
        color = { 0.36, 0.92, 0.96 },
        bonusType = "speedCd", baseVal = 18, perLv = 6, unit = ""
    },
    {
        id = "holy_dragon", name = "성광 드래곤", rarity = "legendary",
        role = "올스탯 신수", desc = "광역 피해 +15 · 아군 공/체 +8% · 채굴 +4G",
        color = { 1.00, 0.78, 0.20 },
        bonusType = "allStats", baseVal = 15, perLv = 5, unit = ""
    }
}

MetaSys.PET_BY_ID = {}
for _, pd in ipairs(MetaSys.PET_DEFS) do
    MetaSys.PET_BY_ID[pd.id] = pd
end

MetaSys.RARITY = {
    common    = { label = "일반", color = { 0.68, 0.75, 0.84 }, bg = { 0.14, 0.17, 0.24 } },
    rare      = { label = "희귀", color = { 0.34, 0.74, 1.00 }, bg = { 0.10, 0.20, 0.34 } },
    epic      = { label = "영웅", color = { 0.78, 0.46, 1.00 }, bg = { 0.20, 0.12, 0.32 } },
    legendary = { label = "전설", color = { 1.00, 0.82, 0.22 }, bg = { 0.28, 0.20, 0.08 } }
}

-- === 2. 상점(Shop) 데이터 정의 ===
-- 일일/일반 상품
MetaSys.SHOP_DAILY_ITEMS = {
    { id = "buy_gold_pack",    title = "왕실 골드 주머니",     desc = "골드 +800G 즉시 지급",                  currency = "gems", cost = 15,  color = { 1.00, 0.82, 0.20 }, kind = "gold",      amount = 800 },
    { id = "buy_hero_cards",   title = "영웅 카드 5장 묶음",   desc = "영웅 레벨업용 영웅 카드 +5장",          currency = "gold", cost = 450, color = { 0.34, 0.80, 1.00 }, kind = "heroCards", amount = 5 },
    { id = "buy_unit_bundle",  title = "5종 유닛 훈련 세트",   desc = "5종 유닛 전체 카드 각 +3장 지급",        currency = "gold", cost = 550, color = { 0.36, 0.90, 0.54 }, kind = "allUnits",  amount = 3 },
    { id = "buy_pet_food",     title = "고급 펫 먹이 5개",     desc = "펫 레벨업에 필요한 펫 먹이 +5개",       currency = "gold", cost = 350, color = { 0.96, 0.58, 0.30 }, kind = "petFood",   amount = 5 }
}

-- 상자 & 소환 상품
MetaSys.SHOP_CHEST_ITEMS = {
    { id = "buy_victory_chest", title = "승리 보상 상자 (1개)", desc = "골드·영웅카드·유닛카드2종·장비 (5종 보상)", currency = "gold", cost = 600, color = { 1.00, 0.80, 0.22 }, kind = "chest",     amount = 1 },
    { id = "buy_epic_gear",     title = "영웅~전설 장비 소환",  desc = "14부위 중 영웅(75%) / 전설(25%) 장비 1개",  currency = "gems", cost = 25,  color = { 0.78, 0.46, 1.00 }, kind = "epicGear",  amount = 1 },
    { id = "buy_pet_egg",       title = "신비한 펫 알 부화",    desc = "랜덤 펫 1마리 획득 (중복 시 펫 먹이 +6)",   currency = "gems", cost = 20,  color = { 0.36, 0.92, 0.86 }, kind = "petEgg",    amount = 1 },
    -- 교환비 주의: 보석→골드(약 53G/개)보다 골드→보석(150G/개)이 항상 비싸야 무한 증식이 불가능
    { id = "buy_gem_pack",      title = "보석 지원 상자",       desc = "보석 +20개 지급 (골드 교환 상품)",          currency = "gold", cost = 3000, color = { 0.86, 0.52, 1.00 }, kind = "gems",     amount = 20 }
}

-- 영웅 상점 쇼케이스 (추후 영웅 추가 확장용)
MetaSys.HERO_SHOP_CATALOG = {
    { id = "human",       name = "인간 영웅 (보유 중)",     desc = "성광 폭격 · 기사/궁수/매지션/그리핀/그랜드마스터", status = "owned",  color = { 0.32, 0.74, 1.00 } },
    { id = "orc",         name = "오크 영웅 (출시 예정)",   desc = "전쟁의 함성 · 오크전사/도끼병/주술사/와이번/워치프", status = "coming", color = { 0.96, 0.42, 0.28 } },
    { id = "elf",         name = "엘프 영웅 (출시 예정)",   desc = "별빛 화살비 · 파수병/장궁수/드루이드/히포그리프",   status = "coming", color = { 0.34, 0.90, 0.56 } },
    { id = "dwarf",       name = "드워프 영웅 (출시 예정)", desc = "룬 포격 · 방패병/소총수/대장장이/자이로콥터/전차",  status = "coming", color = { 0.95, 0.74, 0.26 } },
    { id = "necromancer", name = "네크로맨서 (출시 예정)",  desc = "망자의 부름 · 해골병/저주술사/본드래곤/데스나이트", status = "coming", color = { 0.76, 0.44, 1.00 } }
}

-- === 3. 퀘스트(Quest) 정의 ===
MetaSys.QUEST_DEFS = {
    -- 일일 퀘스트
    { id = "dq_win_1",      tab = "daily",   title = "오늘의 첫 승리",       desc = "전투에서 1회 승리하기",             statKey = "wins",           target = 1,  rewardType = "gold",      rewardAmt = 300, rewardLabel = "+300G" },
    { id = "dq_skill_3",    tab = "daily",   title = "지휘관의 일격",        desc = "영웅 광역 마법 3회 시전하기",        statKey = "heroSkills",     target = 3,  rewardType = "heroCards", rewardAmt = 3,   rewardLabel = "영웅카드 +3" },
    { id = "dq_chest_1",    tab = "daily",   title = "보물 상자 개봉",       desc = "승리 보상 상자 1회 열기",            statKey = "chestsOpened",   target = 1,  rewardType = "gems",      rewardAmt = 15,  rewardLabel = "보석 +15" },
    { id = "dq_shop_1",     tab = "daily",   title = "상점 첫 거래",         desc = "상점에서 상품 1회 구매하기",         statKey = "shopBuys",       target = 1,  rewardType = "petFood",   rewardAmt = 4,   rewardLabel = "펫먹이 +4" },
    -- 업적 퀘스트
    { id = "aq_win_5",      tab = "achieve", title = "백전노장 지휘관",      desc = "누적 전투 5회 승리 달성",            statKey = "wins",           target = 5,  rewardType = "chest",     rewardAmt = 1,   rewardLabel = "보상상자 +1" },
    { id = "aq_equip_up_3", tab = "achieve", title = "대장간의 달인",        desc = "장비 업그레이드 누적 3회 달성",       statKey = "equipUpgrades",  target = 3,  rewardType = "gems",      rewardAmt = 25,  rewardLabel = "보석 +25" },
    { id = "aq_pet_lv_3",   tab = "achieve", title = "든든한 동반자",        desc = "펫 레벨업 누적 2회 달성",            statKey = "petUpgrades",    target = 2,  rewardType = "gold",      rewardAmt = 600, rewardLabel = "+600G" },
    { id = "aq_stage_8",    tab = "achieve", title = "왕국 정복자",          desc = "스테이지 8단계 이상 도달",           statKey = "stage",          target = 8,  rewardType = "heroCards", rewardAmt = 6,   rewardLabel = "영웅카드 +6" }
}

-- === 4. 가상 랭커 데이터 (플레이어 실시간 순위 비교용) ===
MetaSys.RANK_NPCS = {
    { name = "태양왕 아서",    hero = "인간 영웅", power = 4850, stage = 24, wins = 68 },
    { name = "강철군주 발드",  hero = "인간 영웅", power = 3920, stage = 19, wins = 52 },
    { name = "성광기사 루나",  hero = "인간 영웅", power = 3180, stage = 16, wins = 41 },
    { name = "폭풍마도사 카인", hero = "인간 영웅", power = 2540, stage = 13, wins = 30 },
    { name = "황금그리핀단",   hero = "인간 영웅", power = 1980, stage = 10, wins = 21 },
    { name = "초원수호자 레오", hero = "인간 영웅", power = 1420, stage = 8,  wins = 12 },
    { name = "신입사령관 민수", hero = "인간 영웅", power = 980,  stage = 5,  wins = 5  },
    { name = "견습기사 하루",  hero = "인간 영웅", power = 620,  stage = 3,  wins = 2  }
}

local function isInside(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

local function setToast(msg, col, sec)
    MetaSys.toastMsg = msg
    MetaSys.toastColor = col or { 0.78, 1.0, 0.84 }
    MetaSys.toastTimer = sec or 2.6
end

function MetaSys.init(Account)
    if Account.metaSystemsInitialized then return end
    Account.metaSystemsInitialized = true

    -- 펫 데이터 초기화 (초기 동행 펫 1마리 지급 + 먹이 지급)
    Account.petFood = Account.petFood or 6
    Account.equippedPetId = Account.equippedPetId or "gold_slime"
    Account.pets = Account.pets or {
        gold_slime = { owned = true, level = 1 },
        flame_wolf = { owned = true, level = 1 }
    }

    -- 퀘스트 통계 & 수령 상태
    Account.stats = Account.stats or {
        wins = 0,
        heroSkills = 0,
        chestsOpened = 0,
        shopBuys = 0,
        equipUpgrades = 0,
        petUpgrades = 0
    }
    Account.claimedQuests = Account.claimedQuests or {}
    Account.rankRewardClaimed = Account.rankRewardClaimed or false
end

-- 일일 퀘스트: 날짜가 바뀌면 진행도와 수령 기록 초기화
function MetaSys.checkDailyReset(Account)
    MetaSys.init(Account)
    local today = os.date("%Y-%m-%d")
    if Account.dailyDate ~= today then
        Account.dailyDate = today
        Account.dailyStats = {}
        for _, q in ipairs(MetaSys.QUEST_DEFS) do
            if q.tab == "daily" then Account.claimedQuests[q.id] = nil end
        end
    end
    Account.dailyStats = Account.dailyStats or {}
end

function MetaSys.recordEvent(Account, statKey, delta)
    MetaSys.init(Account)
    MetaSys.checkDailyReset(Account)
    Account.stats[statKey] = (Account.stats[statKey] or 0) + (delta or 1)
    Account.dailyStats[statKey] = (Account.dailyStats[statKey] or 0) + (delta or 1)
end

function MetaSys.getQuestProgress(Account, qDef)
    MetaSys.init(Account)
    if qDef.statKey == "stage" then
        return Account.maxStage or Account.stage or 1
    end
    if qDef.tab == "daily" then
        MetaSys.checkDailyReset(Account)
        return Account.dailyStats[qDef.statKey] or 0
    end
    return Account.stats[qDef.statKey] or 0
end

function MetaSys.countClaimableQuests(Account)
    MetaSys.init(Account)
    local cnt = 0
    for _, q in ipairs(MetaSys.QUEST_DEFS) do
        if not Account.claimedQuests[q.id] and MetaSys.getQuestProgress(Account, q) >= q.target then
            cnt = cnt + 1
        end
    end
    return cnt
end

function MetaSys.claimQuest(Account, qDef, HeroInv)
    MetaSys.init(Account)
    if Account.claimedQuests[qDef.id] then return false end
    if MetaSys.getQuestProgress(Account, qDef) < qDef.target then
        setToast("아직 퀘스트 목표를 달성하지 못했습니다.", { 1.0, 0.62, 0.48 }, 2.2)
        return false
    end

    Account.claimedQuests[qDef.id] = true
    if qDef.rewardType == "gold" then
        Account.gold = (Account.gold or 0) + qDef.rewardAmt
    elseif qDef.rewardType == "gems" then
        Account.gems = (Account.gems or 0) + qDef.rewardAmt
    elseif qDef.rewardType == "heroCards" then
        Account.heroCards = (Account.heroCards or 0) + qDef.rewardAmt
    elseif qDef.rewardType == "petFood" then
        Account.petFood = (Account.petFood or 0) + qDef.rewardAmt
    elseif qDef.rewardType == "chest" and HeroInv then
        HeroInv.grantVictoryChest(Account)
    end
    setToast("[" .. qDef.title .. "] 보상 수령 완료! (" .. qDef.rewardLabel .. ")", { 0.48, 1.0, 0.72 }, 2.8)
    return true
end

-- === 펫 보너스 계산 (실제 전투 반영) ===
function MetaSys.getActivePetInfo(Account)
    MetaSys.init(Account)
    local pid = Account.equippedPetId
    if not pid or not Account.pets[pid] or not Account.pets[pid].owned then return nil, nil end
    return MetaSys.PET_BY_ID[pid], Account.pets[pid]
end

function MetaSys.getPetBonuses(Account)
    local b = { mineGold = 0, aoePower = 0, armyAtkPct = 0, armyHpPct = 0, armyDef = 0, heroSpeed = 0, cdReduce = 0 }
    local pd, prog = MetaSys.getActivePetInfo(Account)
    if not pd or not prog then return b end
    local extra = (prog.level or 1) - 1
    if pd.bonusType == "mineGold" then
        b.mineGold = pd.baseVal + extra * pd.perLv
    elseif pd.bonusType == "atkPower" then
        b.aoePower = pd.baseVal + extra * pd.perLv
        b.armyAtkPct = 4 + extra * 2
    elseif pd.bonusType == "hpDef" then
        b.armyHpPct = pd.baseVal + extra * pd.perLv
        b.armyDef = 2 + extra
    elseif pd.bonusType == "speedCd" then
        b.heroSpeed = pd.baseVal + extra * pd.perLv
        b.cdReduce = math.min(2.5, 0.8 + extra * 0.2)
    elseif pd.bonusType == "allStats" then
        b.aoePower = pd.baseVal + extra * pd.perLv
        b.armyAtkPct = 8 + extra * 2
        b.armyHpPct = 8 + extra * 2
        b.mineGold = 4 + extra
    end
    return b
end

function MetaSys.getPetUpgradeCost(prog)
    local lv = (prog and prog.level) or 1
    return 1 + lv, 120 + lv * 80 -- 필요 펫 먹이, 필요 골드
end

function MetaSys.equipPet(Account, petId)
    MetaSys.init(Account)
    if not Account.pets[petId] or not Account.pets[petId].owned then
        setToast("보유하지 않은 펫입니다. 상점의 [펫 알 부화]에서 획득하세요!", { 1.0, 0.62, 0.48 }, 2.5)
        return false
    end
    Account.equippedPetId = petId
    local pd = MetaSys.PET_BY_ID[petId]
    setToast("[" .. (pd and pd.name or petId) .. "] 동행 펫으로 장착했습니다! 전투에 함께 출격합니다.", pd and pd.color or { 0.48, 1.0, 0.72 }, 2.6)
    return true
end

function MetaSys.levelUpPet(Account, petId)
    MetaSys.init(Account)
    local prog = Account.pets[petId]
    local pd = MetaSys.PET_BY_ID[petId]
    if not prog or not prog.owned or not pd then return false end
    local reqFood, reqGold = MetaSys.getPetUpgradeCost(prog)
    if (Account.petFood or 0) < reqFood then
        setToast("펫 먹이가 부족합니다! (" .. (Account.petFood or 0) .. "/" .. reqFood .. "개)", { 1.0, 0.50, 0.45 }, 2.4)
        return false
    end
    if (Account.gold or 0) < reqGold then
        setToast("골드가 부족합니다! (필요: " .. reqGold .. "G)", { 1.0, 0.50, 0.45 }, 2.4)
        return false
    end
    Account.petFood = Account.petFood - reqFood
    Account.gold = Account.gold - reqGold
    prog.level = prog.level + 1
    MetaSys.recordEvent(Account, "petUpgrades", 1)
    setToast("[" .. pd.name .. "] Lv." .. prog.level .. " 성장 완료!", pd.color, 2.6)
    return true
end

-- === 상점 구매 처리 ===
function MetaSys.buyShopItem(Account, item, HeroInv)
    MetaSys.init(Account)
    if item.currency == "gold" then
        if (Account.gold or 0) < item.cost then
            setToast("골드가 부족합니다! (필요: " .. item.cost .. "G)", { 1.0, 0.45, 0.45 }, 2.4)
            return false
        end
        Account.gold = Account.gold - item.cost
    else
        if (Account.gems or 0) < item.cost then
            setToast("보석이 부족합니다! (필요: " .. item.cost .. "개)", { 1.0, 0.45, 0.45 }, 2.4)
            return false
        end
        Account.gems = Account.gems - item.cost
    end

    MetaSys.recordEvent(Account, "shopBuys", 1)

    if item.kind == "gold" then
        Account.gold = (Account.gold or 0) + item.amount
        setToast("골드 +" .. item.amount .. "G 구매 완료!", { 1.0, 0.88, 0.28 }, 2.5)
    elseif item.kind == "gems" then
        Account.gems = (Account.gems or 0) + item.amount
        setToast("보석 +" .. item.amount .. "개 교환 완료!", { 0.88, 0.58, 1.0 }, 2.5)
    elseif item.kind == "heroCards" then
        Account.heroCards = (Account.heroCards or 0) + item.amount
        setToast("영웅 카드 +" .. item.amount .. "장 구매 완료!", { 0.42, 0.86, 1.0 }, 2.5)
    elseif item.kind == "allUnits" and HeroInv then
        HeroInv.init(Account)
        for _, ud in ipairs(HeroInv.UNIT_DEFS) do
            Account.unitProgress[ud.id].cards = Account.unitProgress[ud.id].cards + item.amount
        end
        setToast("5종 유닛 카드 각 +" .. item.amount .. "장 획득 완료!", { 0.45, 1.0, 0.65 }, 2.6)
    elseif item.kind == "petFood" then
        Account.petFood = (Account.petFood or 0) + item.amount
        setToast("고급 펫 먹이 +" .. item.amount .. "개 구매 완료!", { 1.0, 0.72, 0.38 }, 2.5)
    elseif item.kind == "chest" and HeroInv then
        HeroInv.grantVictoryChest(Account)
        setToast("승리 보상 상자 +1개 획득! 인벤토리 [보상 상자]에서 개봉하세요.", { 1.0, 0.90, 0.35 }, 2.8)
    elseif item.kind == "epicGear" and HeroInv then
        HeroInv.init(Account)
        local kind = HeroInv.KIND_ORDER[math.random(1, #HeroInv.KIND_ORDER)]
        local rar = (math.random(1, 100) <= 25) and "legendary" or "epic"
        local newGear = HeroInv.createItem(kind, rar, 1)
        table.insert(Account.inventory, newGear)
        local rInfo = HeroInv.RARITY[rar]
        setToast("[" .. rInfo.label .. "] " .. newGear.name .. " 소환 성공! 가방에 보관됨.", rInfo.color, 3.0)
    elseif item.kind == "petEgg" then
        local roll = math.random(1, 100)
        local chosenId = "gold_slime"
        if roll <= 10 then chosenId = "holy_dragon"
        elseif roll <= 30 then chosenId = "wind_hawk"
        elseif roll <= 60 then chosenId = "guard_turtle"
        elseif roll <= 85 then chosenId = "flame_wolf"
        else chosenId = "gold_slime" end
        local pd = MetaSys.PET_BY_ID[chosenId]
        if Account.pets[chosenId] and Account.pets[chosenId].owned then
            Account.petFood = (Account.petFood or 0) + 6
            setToast("중복 펫 [" .. pd.name .. "] 부화! → 고급 펫 먹이 +6개 자동 전환!", pd.color, 3.0)
        else
            Account.pets[chosenId] = { owned = true, level = 1 }
            setToast("신규 펫 [" .. pd.name .. "] 부화 성공! 펫 메뉴에서 장착해 보세요!", pd.color, 3.2)
        end
    end
    return true
end

function MetaSys.buyOrSelectHero(Account, heroId)
    HeroRoster.initAccount(Account)
    local h = HeroRoster.getHero(heroId)
    if not h then return false end
    if Account.ownedHeroes[heroId] then
        HeroRoster.selectHero(Account, heroId)
        setToast("[" .. h.name .. "] 출전 영웅으로 선택했습니다!", h.color, 2.6)
        return true
    end
    if h.unlockCurrency == "gold" then
        if (Account.gold or 0) < h.unlockCost then
            setToast("골드가 부족합니다! (필요: " .. h.unlockCost .. "G)", { 1.0, 0.45, 0.45 }, 2.4)
            return false
        end
        Account.gold = Account.gold - h.unlockCost
    elseif h.unlockCurrency == "gems" then
        if (Account.gems or 0) < h.unlockCost then
            setToast("보석이 부족합니다! (필요: " .. h.unlockCost .. "개)", { 1.0, 0.45, 0.45 }, 2.4)
            return false
        end
        Account.gems = Account.gems - h.unlockCost
    end
    Account.ownedHeroes[heroId] = true
    HeroRoster.selectHero(Account, heroId)
    MetaSys.recordEvent(Account, "shopBuys", 1)
    setToast("[" .. h.name .. "] 해금 & 출전 장착 완료! 전용 유닛 8종과 [" .. h.skillName .. "]이 활성화됩니다.", h.color, 3.2)
    return true
end

-- === 랭킹 전투력 & 순위 계산 ===
function MetaSys.computeCombatPower(Account, HeroInv)
    MetaSys.init(Account)
    local power = 450 + (Account.level or 1) * 35 + (Account.heroLevel or 1) * 140 + (Account.stage or 1) * 40
    if HeroInv then
        HeroInv.init(Account)
        local hb = HeroInv.getHeroBonuses(Account)
        power = power + hb.aoePower * 12 + hb.aoeRadius * 4 + hb.armyAtkPct * 15 + hb.armyHpPct * 12 + hb.armyDef * 25
        for _, ud in ipairs(HeroInv.UNIT_DEFS) do
            local prog = Account.unitProgress[ud.id]
            if prog then power = power + prog.level * 65 end
        end
    end
    local _, petProg = MetaSys.getActivePetInfo(Account)
    if petProg then power = power + petProg.level * 110 end
    return math.floor(power)
end

function MetaSys.buildRankingList(Account, HeroInv)
    MetaSys.init(Account)
    local myPower = MetaSys.computeCombatPower(Account, HeroInv)
    local curH = HeroRoster.getSelectedHero(Account)
    local myEntry = {
        name = Account.nickname or "내 계정 (사령관)",
        hero = curH.name .. " Lv." .. (Account.heroLevel or 1),
        power = myPower,
        stage = Account.maxStage or Account.stage or 1,
        wins = Account.stats.wins or 0,
        rank = Account.rankScore or 0,
        isPlayer = true
    }
    local list = { myEntry }
    for _, npc in ipairs(MetaSys.RANK_NPCS) do
        if not npc.rank then npc.rank = math.floor(npc.wins * 0.8) end
        table.insert(list, npc)
    end

    local key = MetaSys.rankTab
    table.sort(list, function(a, b)
        if a[key] == b[key] then return a.power > b.power end
        return a[key] > b[key]
    end)

    local myRank = 1
    for i, entry in ipairs(list) do
        if entry.isPlayer then myRank = i; break end
    end
    return list, myRank, myEntry
end

-- === 화면 제어 ===
function MetaSys.open(screenName, Account)
    if Account then MetaSys.init(Account); MetaSys.checkDailyReset(Account) end
    MetaSys.activeScreen = screenName
end

function MetaSys.close()
    MetaSys.activeScreen = nil
end

function MetaSys.isOpen()
    return MetaSys.activeScreen ~= nil
end

function MetaSys.update(dt)
    if MetaSys.toastTimer > 0 then
        MetaSys.toastTimer = math.max(0, MetaSys.toastTimer - dt)
    end
end

-- === 전투 중 동행 펫 렌더링 ===
function MetaSys.drawBattlePet(Account, heroObj)
    local pd, prog = MetaSys.getActivePetInfo(Account)
    if not pd or not prog then return end
    local t = love.timer.getTime()
    local px = heroObj.x - heroObj.facing * 36
    local py = heroObj.y - 16 + math.sin(t * 5.2) * 5

    -- 바닥 그림자
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.ellipse("fill", px, heroObj.y + 22, 12, 5)
    -- 펫 오라
    love.graphics.setColor(pd.color[1], pd.color[2], pd.color[3], 0.28)
    love.graphics.circle("fill", px, py, 16)
    -- 펫 본체
    love.graphics.setColor(pd.color[1], pd.color[2], pd.color[3])
    love.graphics.circle("fill", px, py, 11)
    love.graphics.setColor(1, 1, 1, 0.85)
    love.graphics.circle("fill", px - 3, py - 3, 3)
    love.graphics.circle("fill", px + 3, py - 3, 3)
    love.graphics.setColor(0.08, 0.08, 0.12)
    love.graphics.circle("fill", px - 3, py - 3, 1.5)
    love.graphics.circle("fill", px + 3, py - 3, 1.5)
    love.graphics.setColor(1, 0.96, 0.72)
    love.graphics.printf("펫 Lv." .. prog.level, px - 28, py - 24, 56, "center")
end

-- === UI 렌더링 ===

local function drawCommonHeader(title, Account, UI, PortraitW)
    love.graphics.setColor(0.05, 0.07, 0.12, 0.98)
    love.graphics.rectangle("fill", 0, 0, PortraitW, 70)
    love.graphics.setColor(0.95, 0.78, 0.28, 0.50)
    love.graphics.rectangle("fill", 0, 68, PortraitW, 2)

    UI.drawButton(16, 15, 108, 40, "← 인트로", { 0.20, 0.26, 0.38 }, { 1, 1, 1 }, UI.isHovered(16, 15, 108, 40, true), false, 10)
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.print(title, 138, 22, 0, 1.25, 1.25)

    UI.drawPanel(378, 14, 160, 42, 10, { 0.20, 0.15, 0.06, 0.96 }, { 0.96, 0.78, 0.22, 0.85 }, 1.2)
    love.graphics.setColor(1.0, 0.90, 0.35)
    love.graphics.printf("골드 " .. (Account.gold or 0) .. "G", 382, 26, 152, "center")

    UI.drawPanel(548, 14, 156, 42, 10, { 0.22, 0.10, 0.30, 0.96 }, { 0.82, 0.48, 1.0, 0.85 }, 1.2)
    love.graphics.setColor(0.95, 0.76, 1.0)
    love.graphics.printf("보석 " .. (Account.gems or 0) .. "개", 552, 26, 148, "center")
end

local function drawShopScreen(Account, UI)
    local tabs = {
        { id = "daily",     label = "일일 상점" },
        { id = "chest",     label = "소환 · 상자" },
        { id = "hero_shop", label = "영웅 상점" }
    }
    for i, tb in ipairs(tabs) do
        local tx = 18 + (i - 1) * 232
        local active = (MetaSys.shopTab == tb.id)
        UI.drawButton(tx, 82, 220, 42, tb.label,
            active and { 0.22, 0.54, 0.88 } or { 0.13, 0.17, 0.26 },
            { 1, 1, 1 }, UI.isHovered(tx, 82, 220, 42, true), false, 10, 1.05)
    end

    if MetaSys.shopTab == "hero_shop" then
        HeroRoster.initAccount(Account)
        UI.drawPanel(18, 140, 684, 70, 14, { 0.08, 0.12, 0.20, 0.95 }, { 1.0, 0.80, 0.28, 0.8 }, 1.5)
        love.graphics.setColor(1.0, 0.92, 0.45)
        love.graphics.printf("영웅 — 인간 왕국 (적도 같은 인간 진영, 팀 색으로 구분)", 28, 152, 664, "center", 0, 1.08, 1.08)
        love.graphics.setColor(0.78, 0.88, 0.98)
        love.graphics.printf("보유한 영웅은 이곳 또는 [영웅 인벤토리 → 영웅 선택]에서 언제든 교체할 수 있습니다.", 28, 182, 664, "center")

        for i, hid in ipairs(HeroRoster.ORDER) do
            local h = HeroRoster.HEROES[hid]
            local y = 226 + (i - 1) * 188
            local owned = Account.ownedHeroes[hid] == true
            local selected = (Account.selectedHeroId == hid)
            local canBuy = (h.unlockCurrency == "gold" and (Account.gold or 0) >= h.unlockCost)
                or (h.unlockCurrency == "gems" and (Account.gems or 0) >= h.unlockCost)
            local u = h.units

            UI.drawPanel(18, y, 684, 172, 16, { 0.08, 0.11, 0.18, 0.96 },
                selected and { 1.0, 0.92, 0.35, 1.0 } or { h.color[1], h.color[2], h.color[3], owned and 0.95 or 0.65 },
                selected and 2.5 or 1.8)
            love.graphics.setColor(h.color[1], h.color[2], h.color[3], 0.24)
            love.graphics.rectangle("fill", 32, y + 18, 104, 136, 12)
            love.graphics.setColor(h.color[1], h.color[2], h.color[3])
            love.graphics.printf(selected and "출전" or (owned and "보유" or "해금"), 32, y + 72, 104, "center", 0, 1.2, 1.2)
            love.graphics.print(h.name .. "  (" .. h.skillName .. ")", 152, y + 20, 0, 1.15, 1.15)
            love.graphics.setColor(0.84, 0.92, 0.98)
            love.graphics.printf(h.skillDesc, 152, y + 54, 346, "left")
            love.graphics.setColor(0.60, 1.0, 0.80)
            love.graphics.printf("특수 유닛: " .. u.Special1.name .. " · " .. u.Special2.name, 152, y + 114, 346, "left")

            if selected then
                UI.drawButton(512, y + 54, 170, 64, "출전 중 ★", { 0.18, 0.56, 0.36 }, { 1, 1, 1 }, false, true, 12)
            elseif owned then
                UI.drawButton(512, y + 54, 170, 64, "출전 선택", { 0.20, 0.52, 0.86 }, { 1, 1, 1 }, UI.isHovered(512, y + 54, 170, 64, true), false, 12)
            else
                local label = (h.unlockCurrency == "gems") and ("보석 " .. h.unlockCost .. " 해금") or (h.unlockCost .. "G 해금")
                UI.drawButton(512, y + 54, 170, 64, label,
                    h.unlockCurrency == "gems" and { 0.62, 0.30, 0.86 } or { 0.92, 0.66, 0.14 },
                    h.unlockCurrency == "gems" and { 1, 1, 1 } or { 0.12, 0.07, 0.01 },
                    canBuy and UI.isHovered(512, y + 54, 170, 64, true), not canBuy, 12)
            end
        end
        return
    end

    local items = (MetaSys.shopTab == "daily") and MetaSys.SHOP_DAILY_ITEMS or MetaSys.SHOP_CHEST_ITEMS
    UI.drawPanel(18, 140, 684, 58, 12, { 0.08, 0.12, 0.20, 0.94 }, { 0.45, 0.78, 1.0, 0.65 }, 1.5)
    love.graphics.setColor(0.86, 0.94, 1.0)
    love.graphics.printf(
        MetaSys.shopTab == "daily" and "보유 골드·보석으로 영웅 카드, 5종 유닛 카드, 펫 먹이를 바로 구매할 수 있습니다."
            or "승리 보상 상자, 영웅~전설 장비 소환, 신비한 펫 알 부화를 이용할 수 있습니다.",
        26, 160, 668, "center"
    )

    for i, it in ipairs(items) do
        local y = 216 + (i - 1) * 234
        local canAfford = (it.currency == "gold") and ((Account.gold or 0) >= it.cost) or ((Account.gems or 0) >= it.cost)
        local costText = (it.currency == "gold") and (it.cost .. "G 구매") or ("보석 " .. it.cost .. "개 구매")

        UI.drawPanel(18, y, 684, 214, 18, { 0.08, 0.11, 0.18, 0.97 }, { it.color[1], it.color[2], it.color[3], 0.88 }, 2)
        love.graphics.setColor(it.color[1], it.color[2], it.color[3], 0.22)
        love.graphics.rectangle("fill", 34, y + 22, 130, 170, 14)
        love.graphics.setColor(it.color[1], it.color[2], it.color[3])
        love.graphics.rectangle("line", 34, y + 22, 130, 170, 14)
        love.graphics.printf(it.currency == "gold" and "GOLD" or "GEM", 34, y + 88, 130, "center", 0, 1.3, 1.3)

        love.graphics.setColor(1, 1, 1)
        love.graphics.print(it.title, 184, y + 34, 0, 1.25, 1.25)
        love.graphics.setColor(0.82, 0.90, 0.98)
        love.graphics.printf(it.desc, 184, y + 82, 490, "left")

        UI.drawButton(184, y + 132, 488, 56, costText,
            it.currency == "gold" and { 0.92, 0.66, 0.14 } or { 0.62, 0.30, 0.86 },
            it.currency == "gold" and { 0.12, 0.07, 0.01 } or { 1, 1, 1 },
            canAfford and UI.isHovered(184, y + 132, 488, 56, true),
            not canAfford, 12, 1.1)
    end
end

local function drawPetScreen(Account, UI)
    local activeDef, activeProg = MetaSys.getActivePetInfo(Account)
    local pb = MetaSys.getPetBonuses(Account)

    -- 상단 동행 펫 프리뷰 & 펫 먹이 보유 현황
    UI.drawPanel(18, 82, 684, 210, 18, { 0.08, 0.12, 0.20, 0.96 }, { 0.40, 0.92, 0.84, 0.85 }, 2)
    love.graphics.setColor(1.0, 0.92, 0.45)
    love.graphics.print("현재 동행 펫 (전투 시 영웅과 함께 출격)", 36, 98, 0, 1.15, 1.15)
    UI.drawPanel(524, 94, 160, 34, 9, { 0.26, 0.16, 0.08, 0.95 }, { 0.98, 0.68, 0.32, 0.85 }, 1.2)
    love.graphics.setColor(1.0, 0.85, 0.48)
    love.graphics.printf("펫 먹이: " .. (Account.petFood or 0) .. "개", 528, 103, 152, "center")

    if activeDef and activeProg then
        local t = love.timer.getTime()
        local py = 198 + math.sin(t * 4) * 5
        love.graphics.setColor(activeDef.color[1], activeDef.color[2], activeDef.color[3], 0.24)
        love.graphics.circle("fill", 104, py, 44)
        love.graphics.setColor(activeDef.color[1], activeDef.color[2], activeDef.color[3])
        love.graphics.circle("fill", 104, py, 30)
        love.graphics.setColor(1, 1, 1)
        love.graphics.circle("fill", 96, py - 7, 5); love.graphics.circle("fill", 112, py - 7, 5)
        love.graphics.setColor(0.08, 0.08, 0.12)
        love.graphics.circle("fill", 96, py - 7, 2.5); love.graphics.circle("fill", 112, py - 7, 2.5)

        love.graphics.setColor(activeDef.color[1], activeDef.color[2], activeDef.color[3])
        love.graphics.print(activeDef.name .. "  Lv." .. activeProg.level .. "  (" .. activeDef.role .. ")", 174, 144, 0, 1.2, 1.2)
        love.graphics.setColor(0.88, 0.95, 1.0)
        love.graphics.printf(activeDef.desc, 174, 180, 504, "left")
        love.graphics.setColor(0.55, 1.0, 0.78)
        love.graphics.printf(
            string.format("적용 중: 채굴+%dG · 광역피해+%d · 아군공+%d%% · 아군체+%d%% · 방어+%d · 이속+%d",
                pb.mineGold, pb.aoePower, pb.armyAtkPct, pb.armyHpPct, pb.armyDef, pb.heroSpeed),
            174, 232, 504, "left"
        )
    end

    -- 5종 펫 리스트 카드
    for i, pd in ipairs(MetaSys.PET_DEFS) do
        local y = 308 + (i - 1) * 176
        local prog = Account.pets[pd.id]
        local owned = prog and prog.owned
        local equipped = (Account.equippedPetId == pd.id)
        local rar = MetaSys.RARITY[pd.rarity] or MetaSys.RARITY.common

        UI.drawPanel(18, y, 684, 162, 16, owned and rar.bg or { 0.07, 0.09, 0.14, 0.92 },
            equipped and { 1.0, 0.92, 0.35, 1.0 } or { rar.color[1], rar.color[2], rar.color[3], owned and 0.85 or 0.35 },
            equipped and 2.5 or 1.6)

        -- 펫 아바타 원
        love.graphics.setColor(pd.color[1], pd.color[2], pd.color[3], owned and 0.95 or 0.28)
        love.graphics.circle("fill", 78, y + 81, 30)
        love.graphics.setColor(1, 1, 1, owned and 0.9 or 0.35)
        love.graphics.printf(owned and ("Lv." .. prog.level) or "미보유", 42, y + 73, 72, "center")

        love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3])
        love.graphics.print("[" .. rar.label .. "] " .. pd.name .. (equipped and "  ★ 동행 중" or ""), 130, y + 20, 0, 1.15, 1.15)
        love.graphics.setColor(0.84, 0.92, 0.98)
        love.graphics.printf(pd.desc, 130, y + 54, 340, "left")

        if owned then
            local reqFood, reqGold = MetaSys.getPetUpgradeCost(prog)
            local canUp = (Account.petFood or 0) >= reqFood and (Account.gold or 0) >= reqGold
            love.graphics.setColor(0.75, 0.88, 0.98)
            love.graphics.print("성장 필요: 먹이 " .. reqFood .. "개 + " .. reqGold .. "G", 130, y + 114)

            UI.drawButton(484, y + 22, 198, 50, equipped and "동행 중" or "동행 장착",
                equipped and { 0.18, 0.56, 0.36 } or { 0.20, 0.50, 0.84 }, { 1, 1, 1 },
                (not equipped) and UI.isHovered(484, y + 22, 198, 50, true), equipped, 10)
            UI.drawButton(484, y + 86, 198, 54, "레벨업 (" .. reqGold .. "G)",
                { 0.92, 0.66, 0.14 }, { 0.12, 0.07, 0.01 },
                canUp and UI.isHovered(484, y + 86, 198, 54, true), not canUp, 10)
        else
            UI.drawButton(484, y + 52, 198, 58, "상점 펫알로 획득", { 0.22, 0.25, 0.34 }, { 0.78, 0.84, 0.94 }, false, true, 10)
        end
    end
end

local function drawQuestScreen(Account, UI)
    local tabs = {
        { id = "daily",   label = "일일 퀘스트" },
        { id = "achieve", label = "업적 퀘스트" }
    }
    for i, tb in ipairs(tabs) do
        local tx = 18 + (i - 1) * 348
        local active = (MetaSys.questTab == tb.id)
        UI.drawButton(tx, 82, 336, 44, tb.label,
            active and { 0.22, 0.54, 0.88 } or { 0.13, 0.17, 0.26 },
            { 1, 1, 1 }, UI.isHovered(tx, 82, 336, 44, true), false, 10, 1.1)
    end

    local rowIdx = 0
    for _, q in ipairs(MetaSys.QUEST_DEFS) do
        if q.tab == MetaSys.questTab then
            rowIdx = rowIdx + 1
            local y = 148 + (rowIdx - 1) * 246
            local cur = math.min(q.target, MetaSys.getQuestProgress(Account, q))
            local done = (cur >= q.target)
            local claimed = Account.claimedQuests[q.id] == true

            UI.drawPanel(18, y, 684, 224, 18, { 0.08, 0.11, 0.18, 0.96 },
                claimed and { 0.38, 0.45, 0.55, 0.55 } or (done and { 0.38, 0.95, 0.62, 0.95 } or { 0.42, 0.68, 0.95, 0.65 }), 2)

            love.graphics.setColor(1.0, 0.92, 0.45)
            love.graphics.print(q.title, 38, y + 26, 0, 1.25, 1.25)
            love.graphics.setColor(0.84, 0.92, 0.98)
            love.graphics.print(q.desc, 38, y + 66)

            -- 보상 배지
            UI.drawPanel(484, y + 22, 196, 44, 10, { 0.22, 0.16, 0.06, 0.95 }, { 1.0, 0.82, 0.25, 0.85 }, 1.2)
            love.graphics.setColor(1.0, 0.92, 0.42)
            love.graphics.printf("보상: " .. q.rewardLabel, 488, y + 34, 188, "center")

            -- 진행도 바
            local ratio = math.max(0, math.min(1, cur / math.max(1, q.target)))
            love.graphics.setColor(0.05, 0.08, 0.14)
            love.graphics.rectangle("fill", 38, y + 114, 420, 26, 10)
            love.graphics.setColor(done and 0.32 or 0.28, done and 0.92 or 0.68, done and 0.56 or 0.98)
            love.graphics.rectangle("fill", 38, y + 114, 420 * ratio, 26, 10)
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf("진행도  " .. cur .. " / " .. q.target, 38, y + 119, 420, "center")

            -- 수령 버튼
            local canClaim = done and (not claimed)
            UI.drawButton(484, y + 104, 196, 56,
                claimed and "수령 완료" or (done and "보상 받기!" or "진행 중"),
                claimed and { 0.22, 0.26, 0.34 } or { 0.18, 0.68, 0.42 },
                { 1, 1, 1 },
                canClaim and UI.isHovered(484, y + 104, 196, 56, true),
                not canClaim, 12, 1.1)
        end
    end
end

local function drawRankingScreen(Account, UI, HeroInv)
    local tabs = {
        { id = "power", label = "전투력 랭킹" },
        { id = "rank",  label = "랭크 점수" },
        { id = "wins",  label = "승수 랭킹" }
    }
    for i, tb in ipairs(tabs) do
        local tx = 18 + (i - 1) * 232
        local active = (MetaSys.rankTab == tb.id)
        UI.drawButton(tx, 82, 220, 42, tb.label,
            active and { 0.22, 0.54, 0.88 } or { 0.13, 0.17, 0.26 },
            { 1, 1, 1 }, UI.isHovered(tx, 82, 220, 42, true), false, 10, 1.05)
    end

    local list, myRank, myEntry = MetaSys.buildRankingList(Account, HeroInv)

    -- 상단 내 순위 요약 카드 & 시즌 보상 버튼
    UI.drawPanel(18, 138, 684, 128, 16, { 0.10, 0.15, 0.25, 0.97 }, { 1.0, 0.84, 0.28, 0.95 }, 2)
    love.graphics.setColor(1.0, 0.92, 0.42)
    love.graphics.print("내 현재 순위:  " .. myRank .. "위", 38, 156, 0, 1.35, 1.35)
    love.graphics.setColor(0.86, 0.94, 1.0)
    love.graphics.print(
        string.format("전투력 %d   ·   랭크 점수 %d   ·   누적 %d승", myEntry.power, myEntry.rank, myEntry.wins),
        38, 206
    )

    local canSeasonClaim = not Account.rankRewardClaimed
    UI.drawButton(470, 164, 212, 74,
        canSeasonClaim and "시즌 랭킹 보상\n(보석 +20 / +300G)" or "시즌 보상 수령 완료",
        { 0.92, 0.66, 0.14 }, { 0.12, 0.07, 0.01 },
        canSeasonClaim and UI.isHovered(470, 164, 212, 74, true),
        not canSeasonClaim, 12)

    -- 랭킹 리더보드 리스트
    for i, entry in ipairs(list) do
        local y = 282 + (i - 1) * 100
        if y + 88 <= 1208 then
            local medalCol = (i == 1) and { 1.0, 0.84, 0.20 }
                or (i == 2) and { 0.80, 0.86, 0.94 }
                or (i == 3) and { 0.88, 0.56, 0.28 }
                or { 0.50, 0.60, 0.74 }
            UI.drawPanel(18, y, 684, 88, 14,
                entry.isPlayer and { 0.12, 0.22, 0.36, 0.98 } or { 0.08, 0.11, 0.18, 0.95 },
                entry.isPlayer and { 0.40, 0.88, 1.0, 1.0 } or { medalCol[1], medalCol[2], medalCol[3], 0.55 },
                entry.isPlayer and 2.5 or 1.4)

            love.graphics.setColor(medalCol[1], medalCol[2], medalCol[3])
            love.graphics.printf(i .. "위", 28, y + 30, 68, "center", 0, 1.25, 1.25)

            love.graphics.setColor(entry.isPlayer and 1.0 or 0.95, entry.isPlayer and 0.95 or 0.96, entry.isPlayer and 0.45 or 1.0)
            love.graphics.print(entry.name, 114, y + 18, 0, 1.15, 1.15)
            love.graphics.setColor(0.74, 0.84, 0.96)
            love.graphics.print(entry.hero, 114, y + 52)

            local metricTxt = (MetaSys.rankTab == "power") and ("전투력 " .. entry.power)
                or (MetaSys.rankTab == "rank") and ("랭크 점수 " .. entry.rank)
                or ("누적 " .. entry.wins .. "승")
            love.graphics.setColor(1.0, 0.92, 0.45)
            love.graphics.printf(metricTxt, 450, y + 30, 232, "right", 0, 1.15, 1.15)
        end
    end
end

function MetaSys.draw(Account, UI, HeroInv, PortraitW, PortraitH)
    MetaSys.init(Account)
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)

    love.graphics.clear(0.06, 0.08, 0.13)

    local titles = {
        shop    = "왕국 상점",
        pet     = "동행 펫 관리",
        quest   = "일일 · 업적 퀘스트",
        ranking = "시즌 랭킹"
    }
    drawCommonHeader(titles[MetaSys.activeScreen] or "메뉴", Account, UI, PortraitW)

    if MetaSys.activeScreen == "shop" then
        drawShopScreen(Account, UI)
    elseif MetaSys.activeScreen == "pet" then
        drawPetScreen(Account, UI)
    elseif MetaSys.activeScreen == "quest" then
        drawQuestScreen(Account, UI)
    elseif MetaSys.activeScreen == "ranking" then
        drawRankingScreen(Account, UI, HeroInv)
    end

    if MetaSys.toastTimer > 0 then
        local a = math.min(1, MetaSys.toastTimer)
        UI.drawPanel(24, PortraitH - 64, PortraitW - 48, 44, 12, { 0.05, 0.08, 0.14, 0.94 * a }, { MetaSys.toastColor[1], MetaSys.toastColor[2], MetaSys.toastColor[3], 0.85 * a }, 1.5)
        love.graphics.setColor(MetaSys.toastColor[1], MetaSys.toastColor[2], MetaSys.toastColor[3], a)
        love.graphics.printf(MetaSys.toastMsg, 34, PortraitH - 50, PortraitW - 68, "center")
    end

    love.graphics.pop()
end

-- === 입력 처리 ===

function MetaSys.mousepressed(x, y, button, Account, HeroInv)
    if button ~= 1 then return end
    MetaSys.init(Account)

    if isInside(x, y, 16, 15, 108, 40) then
        MetaSys.close()
        return
    end

    if MetaSys.activeScreen == "shop" then
        local tabIds = { "daily", "chest", "hero_shop" }
        for i, tid in ipairs(tabIds) do
            if isInside(x, y, 18 + (i - 1) * 232, 82, 220, 42) then
                MetaSys.shopTab = tid
                return
            end
        end
        if MetaSys.shopTab == "hero_shop" then
            for i, hid in ipairs(HeroRoster.ORDER) do
                local yRow = 226 + (i - 1) * 188
                if isInside(x, y, 512, yRow + 54, 170, 64) then
                    MetaSys.buyOrSelectHero(Account, hid)
                    return
                end
            end
        elseif MetaSys.shopTab == "daily" or MetaSys.shopTab == "chest" then
            local items = (MetaSys.shopTab == "daily") and MetaSys.SHOP_DAILY_ITEMS or MetaSys.SHOP_CHEST_ITEMS
            for i, it in ipairs(items) do
                local yRow = 216 + (i - 1) * 234
                if isInside(x, y, 184, yRow + 132, 488, 56) then
                    MetaSys.buyShopItem(Account, it, HeroInv)
                    return
                end
            end
        end
    elseif MetaSys.activeScreen == "pet" then
        for i, pd in ipairs(MetaSys.PET_DEFS) do
            local yRow = 308 + (i - 1) * 176
            local prog = Account.pets[pd.id]
            if prog and prog.owned then
                if isInside(x, y, 484, yRow + 22, 198, 50) then
                    MetaSys.equipPet(Account, pd.id)
                    return
                elseif isInside(x, y, 484, yRow + 86, 198, 54) then
                    MetaSys.levelUpPet(Account, pd.id)
                    return
                end
            end
        end
    elseif MetaSys.activeScreen == "quest" then
        if isInside(x, y, 18, 82, 336, 44) then MetaSys.questTab = "daily"; return end
        if isInside(x, y, 366, 82, 336, 44) then MetaSys.questTab = "achieve"; return end
        local rowIdx = 0
        for _, q in ipairs(MetaSys.QUEST_DEFS) do
            if q.tab == MetaSys.questTab then
                rowIdx = rowIdx + 1
                local yRow = 148 + (rowIdx - 1) * 246
                if isInside(x, y, 484, yRow + 104, 196, 56) then
                    MetaSys.claimQuest(Account, q, HeroInv)
                    return
                end
            end
        end
    elseif MetaSys.activeScreen == "ranking" then
        local tabIds = { "power", "rank", "wins" }
        for i, tid in ipairs(tabIds) do
            if isInside(x, y, 18 + (i - 1) * 232, 82, 220, 42) then
                MetaSys.rankTab = tid
                return
            end
        end
        if isInside(x, y, 470, 164, 212, 74) and not Account.rankRewardClaimed then
            Account.rankRewardClaimed = true
            Account.gems = (Account.gems or 0) + 20
            Account.gold = (Account.gold or 0) + 300
            setToast("시즌 랭킹 보상 수령 완료! (보석 +20개, +300G)", { 1.0, 0.90, 0.35 }, 2.8)
            return
        end
    end
end

function MetaSys.keypressed(key)
    if key == "escape" then
        MetaSys.close()
        return true
    end
    return false
end

return MetaSys
