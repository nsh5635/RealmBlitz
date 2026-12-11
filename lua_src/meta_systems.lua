-- Realm Blitz 메타 시스템 모듈 (meta_systems.lua)
-- 포함 시스템: 상점(Shop) · 랭킹(Ranking) · 퀘스트(Quest) · 펫(Pet)
-- 720x1280 세로(9:16) 모바일 RPG 레이아웃 기준

local HeroRoster = require("hero_roster")
local LobbyUI = require("lobby_ui")
local SFX = require("sfx")
local petThumb   -- v0.21.4 아래(여는 연출)에서 정의 · 구매 처리에서 먼저 씀
local MetaSys = {}

MetaSys.activeScreen = nil -- nil | "shop" | "ranking" | "quest" | "pet"
MetaSys.shopTab = "daily"  -- "daily" | "chest" | "hero_shop"
MetaSys.questTab = "daily" -- "daily" | "achieve"
MetaSys.rankTab = "power"  -- "power" | "stage" | "wins"
MetaSys.selectedPetId = nil
MetaSys.toastMsg = ""
MetaSys.toastTimer = 0
MetaSys.toastColor = { 0.85, 0.97, 0.92 }

-- === 1. 펫(Pet) 데이터 정의 ===
-- v0.18: 펫 5종 · 1~10단계 · 10단계가 되면 전투에 직접 참여 (영웅 Lv10에 해금)
MetaSys.TEST_OPEN = true   -- 테스트 기간: 영웅 레벨과 관계없이 펫 탭 열림
MetaSys.PET_MAX = 10
MetaSys.PET_UNLOCK_HERO_LV = 10
MetaSys.PET_DEFS = {
    { id = "mole",   name = "금광 두더지", nick = "두디",   role = "일꾼 지원", color = { 0.96, 0.80, 0.32 }, unit = "PetMole",
      lv10 = "땅속으로 이동해 기습 · 맞은 적 잠깐 기절" },
    { id = "boar",   name = "전투 멧돼지", nick = "부르",   role = "근접 지원", color = { 0.95, 0.53, 0.38 }, unit = "PetBoar",
      lv10 = "돌진해 적을 밀쳐내는 탱커" },
    { id = "owl",    name = "정찰 부엉이", nick = "호루",   role = "원거리 · 공중 지원", color = { 0.46, 0.74, 0.94 }, unit = "PetOwl",
      lv10 = "공중에서 깃털 화살 · 공중 유닛도 공격" },
    { id = "fox",    name = "불꽃 여우",   nick = "루나",   role = "마법 지원", color = { 0.98, 0.52, 0.36 }, unit = "PetFox",
      lv10 = "여우불 범위 공격 · 불태우기" },
    { id = "turtle", name = "수호 거북",   nick = "단단이", role = "방어 지원", color = { 0.48, 0.79, 0.48 }, unit = "PetTurtle",
      lv10 = "성 앞에서 버티며 주변 아군 방어 +3" },
    -- v0.21 한 펫 안에 강아지 2마리 (나홍준 · 나승준)
    { id = "puppy",  name = "나홍준·나승준", cardName = "홍준·승준", nick = "강아지 형제", role = "영웅의 삶의 이유", color = { 0.97, 0.80, 0.56 }, unit = "PetPuppy",
      desc = "게임 개발자의 아들들로, 영웅에게 삶의 이유가 된다.",
      lv10 = "영웅과 같은 공격력으로 함께 싸워요" }
}

MetaSys.PET_BY_ID = {}
for _, pd in ipairs(MetaSys.PET_DEFS) do
    MetaSys.PET_BY_ID[pd.id] = pd
end

-- v0.24.0 펫 조각 승급 (★) : 알에서 같은 펫이 또 나오면 그 펫의 조각이 됨 → 대장간에서 ★ 승급
--   steps[n] = ★n → ★n+1 : need 조각 · gold 골드 · rate 성공 % · lose 실패 시 잃는 조각 (펫 · ★는 절대 잃지 않음)
--   bonusPerStar : ★1 위로 한 단계마다 펫 효과 · 전투 펫 체력/공격 +% (★5 = +32%)
MetaSys.PET_STAR = {
    max = 5,
    dupShards = 1,
    bonusPerStar = 8,
    steps = {
        { need = 2, gold = 200,  rate = 100, lose = 0 },
        { need = 3, gold = 400,  rate = 85,  lose = 1 },
        { need = 4, gold = 700,  rate = 70,  lose = 2 },
        { need = 6, gold = 1000, rate = 55,  lose = 3 }
    }
}
-- v0.24.0 테스트용 강제 결과 ("success" | "fail" | nil)
MetaSys.forceRoll = nil
function MetaSys.rollPct(pct)
    if MetaSys.forceRoll == "success" then return true end
    if MetaSys.forceRoll == "fail" then return false end
    if pct >= 100 then return true end
    if pct <= 0 then return false end
    return math.random(1, 100) <= pct
end
function MetaSys.petStar(prog)
    if not prog then return 1 end
    local s = prog.star or 1
    if s < 1 then s = 1 end
    if s > MetaSys.PET_STAR.max then s = MetaSys.PET_STAR.max end
    return s
end
function MetaSys.petStarBonusPct(prog)
    return (MetaSys.petStar(prog) - 1) * MetaSys.PET_STAR.bonusPerStar
end
function MetaSys.petStarMult(prog)
    return 1 + MetaSys.petStarBonusPct(prog) / 100
end
function MetaSys.petStarStep(prog)
    local s = MetaSys.petStar(prog)
    if s >= MetaSys.PET_STAR.max then return nil end
    return MetaSys.PET_STAR.steps[s]
end
function MetaSys.petShards(Account, petId)
    local pr = Account.pets and Account.pets[petId]
    if not pr then return 0 end
    return pr.shards or 0
end
-- 승급 시도. 반환: "ok" | "fail" | nil(조건 부족)
function MetaSys.starUpPet(Account, petId)
    MetaSys.init(Account)
    local prog = Account.pets[petId]
    local pd = MetaSys.PET_BY_ID[petId]
    if not prog or not prog.owned or not pd then return nil end
    local st = MetaSys.petStarStep(prog)
    if not st then
        setToast("[" .. pd.name .. "] 이미 최고 ★" .. MetaSys.PET_STAR.max .. "이에요!", pd.color, 2.4)
        return nil
    end
    local sh = prog.shards or 0
    if sh < st.need then
        setToast("펫 조각이 부족해요! (" .. sh .. "/" .. st.need .. "개)", { 1.0, 0.50, 0.45 }, 2.4)
        return nil
    end
    if (Account.gold or 0) < st.gold then
        setToast("골드가 부족합니다! (필요: " .. st.gold .. "G)", { 0.98, 0.52, 0.41 }, 2.4)
        return nil
    end
    Account.gold = Account.gold - st.gold
    if MetaSys.rollPct(st.rate) then
        prog.shards = sh - st.need
        prog.star = MetaSys.petStar(prog) + 1
        setToast("[" .. pd.name .. "] ★" .. prog.star .. " 승급 성공! 능력치 +" .. MetaSys.petStarBonusPct(prog) .. "%", pd.color, 2.8)
        return "ok"
    end
    prog.shards = math.max(0, sh - st.lose)
    setToast("[" .. pd.name .. "] 승급 실패… 조각 " .. st.lose .. "개를 잃었어요. (펫 · ★ 유지)", { 0.75, 0.75, 0.80 }, 2.8)
    return "fail"
end

MetaSys.RARITY = {
    common    = { label = "일반", color = { 0.70, 0.74, 0.80 }, bg = { 0.16, 0.19, 0.27 } },
    rare      = { label = "희귀", color = { 0.38, 0.72, 0.92 }, bg = { 0.12, 0.18, 0.35 } },
    epic      = { label = "영웅", color = { 0.72, 0.49, 0.99 }, bg = { 0.12, 0.14, 0.32 } },
    legendary = { label = "전설", color = { 0.99, 0.82, 0.32 }, bg = { 0.31, 0.19, 0.14 } }
}

-- === 2. 상점(Shop) 데이터 정의 ===
-- 일일/일반 상품
MetaSys.SHOP_DAILY_ITEMS = {
    { id = "buy_gold_pack",    title = "왕실 골드 주머니",     desc = "골드 +800G 즉시 지급",                  currency = "gems", cost = 15,  color = { 0.99, 0.82, 0.31 }, kind = "gold",      amount = 800 },
    { id = "buy_hero_cards",   title = "영웅 카드 5장 묶음",   desc = "영웅 레벨업용 영웅 카드 +5장",          currency = "gold", cost = 450, color = { 0.42, 0.76, 0.95 }, kind = "heroCards", amount = 5 },
    { id = "buy_unit_bundle",  title = "5종 유닛 훈련 세트",   desc = "5종 유닛 전체 카드 각 +3장 지급",        currency = "gold", cost = 550, color = { 0.49, 0.83, 0.48 }, kind = "allUnits",  amount = 3 },
    { id = "buy_pet_food",     title = "고급 펫 먹이 5개",     desc = "펫 레벨업에 필요한 펫 먹이 +5개",       currency = "gold", cost = 350, color = { 0.89, 0.58, 0.25 }, kind = "petFood",   amount = 5 }
}

-- 상자 & 소환 상품
MetaSys.SHOP_CHEST_ITEMS = {
    { id = "buy_victory_chest", title = "승리 보상 상자 (1개)", desc = "골드·영웅카드·유닛카드2종·부적 (5종 보상)", currency = "gold", cost = 600, color = { 0.98, 0.81, 0.31 }, kind = "chest",     amount = 1 },
    { id = "buy_epic_gear",     title = "유니크~신화 부적 소환",  desc = "부적 30종 중 유니크(80%) / 신화(20%) 1개",  currency = "gems", cost = 25,  color = { 0.72, 0.49, 0.99 }, kind = "epicGear",  amount = 1 },
    { id = "buy_pet_egg",       title = "신비한 펫 알 부화",    desc = "랜덤 펫 1마리 획득 (중복 시 펫 조각)",   currency = "gems", cost = 20,  color = { 0.56, 0.88, 0.92 }, kind = "petEgg",    amount = 1 },
    -- 교환비 주의: 보석→골드(약 53G/개)보다 골드→보석(150G/개)이 항상 비싸야 무한 증식이 불가능
    { id = "buy_gem_pack",      title = "보석 지원 상자",       desc = "보석 +20개 지급 (골드 교환 상품)",          currency = "gold", cost = 3000, color = { 0.78, 0.53, 1.00 }, kind = "gems",     amount = 20 }
}

-- 영웅 상점 쇼케이스 (추후 영웅 추가 확장용)
MetaSys.HERO_SHOP_CATALOG = {
    { id = "human",       name = "인간 영웅 (보유 중)",     desc = "성광 폭격 · 기사/궁수/매지션/그리핀/그랜드마스터", status = "owned",  color = { 0.38, 0.72, 0.92 } },
    { id = "orc",         name = "오크 영웅 (출시 예정)",   desc = "전쟁의 함성 · 오크전사/도끼병/주술사/와이번/워치프", status = "coming", color = { 0.98, 0.38, 0.29 } },
    { id = "elf",         name = "엘프 영웅 (출시 예정)",   desc = "별빛 화살비 · 파수병/장궁수/드루이드/히포그리프",   status = "coming", color = { 0.49, 0.83, 0.48 } },
    { id = "dwarf",       name = "드워프 영웅 (출시 예정)", desc = "룬 포격 · 방패병/소총수/대장장이/자이로콥터/전차",  status = "coming", color = { 0.94, 0.76, 0.28 } },
    { id = "necromancer", name = "네크로맨서 (출시 예정)",  desc = "망자의 부름 · 해골병/저주술사/본드래곤/데스나이트", status = "coming", color = { 0.71, 0.48, 0.98 } }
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
    { id = "aq_equip_up_3", tab = "achieve", title = "대장간의 달인",        desc = "부적 강화 누적 3회 달성",       statKey = "equipUpgrades",  target = 3,  rewardType = "gems",      rewardAmt = 25,  rewardLabel = "보석 +25" },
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
    MetaSys.toastColor = col or { 0.85, 0.97, 0.92 }
    MetaSys.toastTimer = sec or 2.6
end

function MetaSys.init(Account)
    -- v0.21.4 빠진 칸 채우기는 항상 (예전 저장에 칸이 없으면 매 프레임 오류가 났음)
    if Account.metaSystemsInitialized then
        Account.pets = Account.pets or {}
        Account.stats = Account.stats or { wins = 0, heroSkills = 0, chestsOpened = 0, shopBuys = 0, equipUpgrades = 0, petUpgrades = 0 }
        Account.claimedQuests = Account.claimedQuests or {}
        return
    end
    Account.metaSystemsInitialized = true

    -- 펫 데이터 초기화 (초기 동행 펫 1마리 지급 + 먹이 지급)
    Account.petFood = Account.petFood or 6
    Account.pets = Account.pets or {}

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
-- v0.18 예전 펫(슬라임·늑대 등) → 새 펫 5종으로 (예전 펫 1마리당 먹이 +6)
function MetaSys.migratePets(Account)
    -- v0.24.0 예전 저장: 펫마다 ★1 · 조각 0 (펫은 id별로 1마리만 저장되므로 중복 펫은 없음)
    if not Account.petsV24 and Account.petsV18 then
        Account.petsV24 = true
        for pid, pr in pairs(Account.pets or {}) do
            if type(pr) == "table" then
                if pr.star == nil then pr.star = 1 end
                if pr.shards == nil then pr.shards = 0 end
            end
        end
    end
    if Account.petsV18 then return end
    Account.petsV18 = true
    local food = 0
    for pid, pr in pairs(Account.pets or {}) do
        if not MetaSys.PET_BY_ID[pid] and pr and pr.owned then food = food + 6 + ((pr.level or 1) - 1) * 2 end
    end
    local newPets = {}
    for pid, pr in pairs(Account.pets or {}) do
        if MetaSys.PET_BY_ID[pid] then newPets[pid] = pr end
    end
    Account.pets = newPets
    Account.petFood = (Account.petFood or 0) + food
    if not MetaSys.PET_BY_ID[Account.equippedPetId or ""] then Account.equippedPetId = "" end
end

MetaSys.PETS_ENABLED = false   -- v0.32.1 펫 시스템 삭제 (전투 · 영웅 탭 · 대장간 · 상점에서 모두 뺌)
function MetaSys.petsUnlocked(Account)
    if not MetaSys.PETS_ENABLED then return false end
    return MetaSys.TEST_OPEN or (Account.heroLevel or 1) >= MetaSys.PET_UNLOCK_HERO_LV
end

function MetaSys.ownsAnyPet(Account)
    for _, pd in ipairs(MetaSys.PET_DEFS) do
        local pr = Account.pets[pd.id]
        if pr and pr.owned then return true end
    end
    return false
end

-- 해금 후 첫 펫 1마리 무료
function MetaSys.claimFreePet(Account, petId)
    MetaSys.init(Account)
    MetaSys.migratePets(Account)
    if not MetaSys.petsUnlocked(Account) or MetaSys.ownsAnyPet(Account) then return false end
    local pd = MetaSys.PET_BY_ID[petId]
    if not pd then return false end
    Account.pets[petId] = { owned = true, level = 1, star = 1, shards = 0 }
    Account.equippedPetId = petId
    setToast("[" .. pd.name .. "] 펫을 데려왔어요! 먹이로 10단계까지 키워 보세요.", pd.color, 3.0)
    return true
end

function MetaSys.getActivePetInfo(Account)
    MetaSys.init(Account)
    MetaSys.migratePets(Account)
    local pid = Account.equippedPetId
    if not pid or not Account.pets[pid] or not Account.pets[pid].owned then return nil, nil end
    return MetaSys.PET_BY_ID[pid], Account.pets[pid]
end

function MetaSys.getPetBonuses(Account)
    local b = { mineGold = 0, aoePower = 0, armyAtkPct = 0, armyHpPct = 0, armyDef = 0, heroSpeed = 0, cdReduce = 0,
                meleeHpPct = 0, meleeAtkPct = 0, archerRangePct = 0, rangedAtkPct = 0, mageAtkPct = 0, bldHpPct = 0, bldAtkPct = 0, workerSpeedPct = 0, goldPct = 0, defPct = 0 }
    if not MetaSys.petsUnlocked(Account) then return b end
    local pd, prog = MetaSys.getActivePetInfo(Account)
    if not pd or not prog then return b end
    local lv = prog.level or 1
    if pd.id == "mole" then
        b.mineGold = 2 + lv
        b.workerSpeedPct = 3 * lv
    elseif pd.id == "boar" then
        b.meleeHpPct = 3 + 2 * lv
        b.meleeAtkPct = 2 + 2 * lv
    elseif pd.id == "owl" then
        b.archerRangePct = 2 + lv
        b.rangedAtkPct = 2 + 2 * lv
    elseif pd.id == "fox" then
        b.mageAtkPct = 3 + 2 * lv
        b.aoePower = 2 + 3 * lv
    elseif pd.id == "turtle" then
        b.bldHpPct = 3 + 2 * lv
        b.bldAtkPct = 3 + 2 * lv
    elseif pd.id == "puppy" then   -- v0.21 공격 · 골드 · 방어 10%부터 (단계마다 +2%)
        b.armyAtkPct = 10 + 2 * (lv - 1)
        b.goldPct = 10 + 2 * (lv - 1)
        b.defPct = 10 + 2 * (lv - 1)
    end
    -- v0.20 부적 '동물 친구 방울': 펫 보너스 % 강화 (getHeroBonuses가 Account.petBoostCache에 기록)
    local boost = Account.petBoostCache or 0
    -- v0.24.0 펫 ★ 승급 보너스 (★마다 +8%)
    local starPct = MetaSys.petStarBonusPct(prog)
    boost = boost + starPct
    if boost > 0 then
        for k, v in pairs(b) do b[k] = math.floor(v * (1 + boost / 100) * 10 + 0.5) / 10 end
    end
    return b
end

-- 다음 단계 수치만 (짧게)
function MetaSys.petEffectNext(petId, lv)
    if petId == "mole" then return { "+" .. (2 + lv) .. "G", "+" .. (3 * lv) .. "%" }
    elseif petId == "boar" then return { "+" .. (3 + 2 * lv) .. "%", "+" .. (2 + 2 * lv) .. "%" }
    elseif petId == "owl" then return { "+" .. (2 + lv) .. "%", "+" .. (2 + 2 * lv) .. "%" }
    elseif petId == "fox" then return { "+" .. (3 + 2 * lv) .. "%", "+" .. (2 + 3 * lv) }
    elseif petId == "turtle" then return { "+" .. (3 + 2 * lv) .. "%", "+" .. (3 + 2 * lv) .. "%" }
    elseif petId == "puppy" then return { "+" .. (10 + 2 * (lv - 1)) .. "%", "+" .. (10 + 2 * (lv - 1)) .. "%" } end
    return { "", "" }
end

-- 펫 효과 설명 (그 단계 기준)
function MetaSys.petEffectLines(petId, lv)
    if petId == "mole" then
        return { "일꾼 채굴 +" .. (2 + lv) .. "G", "일꾼 이동 속도 +" .. (3 * lv) .. "%" }
    elseif petId == "boar" then
        return { "전사·창병 계열 체력 +" .. (3 + 2 * lv) .. "%", "전사·창병 계열 공격 +" .. (2 + 2 * lv) .. "%" }
    elseif petId == "owl" then
        return { "궁수 사거리 +" .. (2 + lv) .. "%", "궁수·그리폰 계열 공격 +" .. (2 + 2 * lv) .. "%" }
    elseif petId == "fox" then
        return { "마법사 공격 +" .. (3 + 2 * lv) .. "%", "영웅 광역 마법 피해 +" .. (2 + 3 * lv) }
    elseif petId == "turtle" then
        return { "캐슬·방어 타워 체력 +" .. (3 + 2 * lv) .. "%", "캐슬·방어 타워 공격 +" .. (3 + 2 * lv) .. "%" }
    elseif petId == "puppy" then
        local v = 10 + 2 * (lv - 1)
        return { "아군 공격 · 골드 획득 +" .. v .. "%", "아군 방어 +" .. v .. "%" }
    end
    return { "", "" }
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
    setToast("[" .. (pd and pd.name or petId) .. "] 동행 펫으로 장착했습니다! 전투에 함께 출격합니다.", pd and pd.color or { 0.60, 0.91, 0.58 }, 2.6)
    return true
end

function MetaSys.levelUpPet(Account, petId)
    MetaSys.init(Account)
    local prog = Account.pets[petId]
    local pd = MetaSys.PET_BY_ID[petId]
    if not prog or not prog.owned or not pd then return false end
    if (prog.level or 1) >= MetaSys.PET_MAX then
        setToast("[" .. pd.name .. "] 이미 최고 단계(10)예요! 전투에 직접 참여합니다.", pd.color, 2.4)
        return false
    end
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
    if prog.level >= MetaSys.PET_MAX then
        setToast("[" .. pd.name .. "] 10단계 달성! 이제 전투에 직접 참여합니다!", pd.color, 3.2)
    else
        setToast("[" .. pd.name .. "] " .. prog.level .. "단계 성장 완료!", pd.color, 2.6)
    end
    return true
end

-- === 상점 구매 처리 ===
function MetaSys.buyShopItem(Account, item, HeroInv)
    MetaSys.init(Account)
    if (item.kind == "petFood" or item.kind == "petEgg") and not MetaSys.petsUnlocked(Account) then
        setToast("펫은 영웅 Lv." .. MetaSys.PET_UNLOCK_HERO_LV .. "에 해금돼요!", { 1.0, 0.65, 0.45 }, 2.4)
        return false
    end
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
        MetaSys.startReveal("gems", "보석 상자를 여는 중...", { { title = "보석 +" .. item.amount .. "개", sub = "보석은 부적 소환 · 펫 알 부화에 써요", color = { 0.81, 0.57, 1.00 }, icon = LobbyUI.ui.gem } }, Account)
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
        -- v0.21.3: 사자마자 상자를 열고 5가지 보상 연출
        HeroInv.grantVictoryChest(Account)
        local rws = HeroInv.openOneChest(Account)
        MetaSys.revealVictoryChest(Account, HeroInv, rws)
    elseif item.kind == "epicGear" and HeroInv then
        HeroInv.init(Account)
        local kind = HeroInv.KIND_ORDER[math.random(1, #HeroInv.KIND_ORDER)]
        local rar = "unique"
        if math.random(1, 100) <= 20 then rar = "mythic" end
        local newGear = HeroInv.createItem(kind, rar, 1)
        table.insert(Account.inventory, newGear)
        local rInfo = HeroInv.RARITY[rar]
        setToast("[" .. rInfo.label .. "] " .. newGear.name .. " 소환 성공! 가방에 보관됨.", rInfo.color, 3.0)
        local km = HeroInv.KIND_META[newGear.kind]
        MetaSys.startReveal("epicGear", "부적 소환 중...", { { title = "[" .. rInfo.label .. "] " .. newGear.name, sub = km.statLabel .. " +" .. HeroInv.getItemStatValue(newGear) .. km.unit .. " · 가방에 보관됨", color = rInfo.color, item = newGear, big = (rar == "mythic") } }, Account)
    elseif item.kind == "petEgg" then
        MetaSys.migratePets(Account)
        local pd = MetaSys.PET_DEFS[math.random(1, #MetaSys.PET_DEFS)]
        local chosenId = pd.id
        local have = Account.pets[chosenId]
        if have and have.owned then
            -- v0.24.0 중복 펫 → 그 펫의 조각 (대장간에서 ★ 승급)
            local add = MetaSys.PET_STAR.dupShards
            have.shards = (have.shards or 0) + add
            setToast("중복 펫 [" .. pd.name .. "] 부화! → " .. pd.name .. " 조각 +" .. add .. "개 (대장간에서 ★ 승급)", pd.color, 3.0)
            MetaSys.startReveal("petEgg", "알이 꿈틀꿈틀...", { { title = pd.name .. " 조각 +" .. add, sub = "이미 있는 펫이라 조각으로 바꿨어요 · 대장간에서 ★ 승급", color = pd.color, icon = petThumb(pd.id) } }, Account)
        else
            Account.pets[chosenId] = { owned = true, level = 1, star = 1, shards = 0 }
            if (Account.equippedPetId or "") == "" then Account.equippedPetId = chosenId end
            setToast("새 펫 [" .. pd.name .. "] 부화 성공! 영웅 → 펫 탭에서 확인하세요", pd.color, 3.2)
            MetaSys.startReveal("petEgg", "알이 꿈틀꿈틀...", { { title = "새 펫! " .. pd.name, sub = "영웅 → 펫 탭에서 함께할 수 있어요", color = pd.color, icon = petThumb(pd.id), big = true } }, Account)
        end
    end
    return true
end

function MetaSys.buyOrSelectHero(Account, heroId)
    HeroRoster.initAccount(Account)
    local h = HeroRoster.getHero(heroId)
    if not h then return false end
    HeroRoster.refreshUnlocks(Account)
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
    setToast("[" .. h.name .. "] 해금! 출전 영웅으로 골랐어요. 스킬: " .. h.skillName, h.color, 3.2)
    -- v0.24.0 영웅 전용 유닛 2종도 함께 합류 (군대 화면에서 출전)
    MetaSys.startReveal("epicGear", "새 영웅 합류...", { { title = h.name, sub = h.title .. " · 스킬: " .. h.skillName, color = h.color, icon = LobbyUI.heroFaceImage(heroId), big = true },
        { title = "전용 유닛 합류!", sub = HeroRoster.exclusiveNames(heroId) .. " · 군대 화면에서 출전", color = h.color } }, Account)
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
    love.graphics.setColor(0.10, 0.11, 0.18)
    love.graphics.circle("fill", px - 3, py - 3, 1.5)
    love.graphics.circle("fill", px + 3, py - 3, 1.5)
    love.graphics.setColor(1.00, 0.95, 0.66)
    love.graphics.printf("펫 Lv." .. prog.level, px - 28, py - 24, 56, "center")
end

-- === UI 렌더링 ===

-- v0.18: 펫 화면은 영웅 → [펫] 탭으로 옮김 (HeroInv)
local function drawPetScreen(Account, UI)
end

local SHOP_ICON = { buy_gold_pack = "gold_pack", buy_hero_cards = "hero_cards", buy_unit_bundle = "unit_kit", buy_pet_food = "pet_food",
                    buy_victory_chest = "chest", buy_epic_gear = "epic_gear", buy_pet_egg = "pet_egg", buy_gem_pack = "gems" }
local REWARD_ICON = { gold = "gold_pack", gems = "gems", heroCards = "hero_cards", petFood = "pet_food", chest = "chest" }
-- v0.32.1 펫 상품(먹이 · 알) 빼기
for _, list in ipairs({ MetaSys.SHOP_DAILY_ITEMS, MetaSys.SHOP_CHEST_ITEMS }) do
    for i = #list, 1, -1 do
        if list[i].kind == "petFood" or list[i].kind == "petEgg" then table.remove(list, i) end
    end
end
MetaSys.SHOP_TABS = { { id = "daily", label = "일일 상점" }, { id = "chest", label = "소환·상자" }, { id = "hero_shop", label = "영웅" } }
MetaSys.QUEST_TABS = { { id = "daily", label = "일일 퀘스트" }, { id = "achieve", label = "업적" } }
MetaSys.RANK_TABS = { { id = "power", label = "전투력" }, { id = "rank", label = "랭크 점수" }, { id = "wins", label = "승수" } }

local function icon(name, x, y, size, dim)
    local K = LobbyUI.kit()
    local im = K.icons[name]
    if not im then return end
    if dim then love.graphics.setColor(0.45, 0.46, 0.52) else love.graphics.setColor(1, 1, 1) end
    local k = size / math.max(im:getWidth(), im:getHeight())
    love.graphics.draw(im, x + size / 2, y + size / 2, 0, k, k, im:getWidth() / 2, im:getHeight() / 2)
end

-- 상점 카드 칸 (2열)
local function shopCardRect(i)
    local c = (i - 1) % 2
    local r = math.floor((i - 1) / 2)
    return 18 + c * 346, 196 + r * 452, 338, 438
end
local function shopBuyRect(i)
    local x, y, w, h = shopCardRect(i)
    return x + 26, y + h - 96, w - 52, 70
end
local HERO_BTN = { x = 450, y = 380, w = 230, h = 78 }
-- v0.22 영웅 카드 (2열 × 4줄)
local function heroCardRect(i)
    local c = (i - 1) % 2
    local r = math.floor((i - 1) / 2)
    return 18 + c * 346, 194 + r * 222, 338, 212
end
local function heroBtnRect(i)
    local x, y, w, h = heroCardRect(i)
    return x + 12, y + 142, w - 24, 56
end

local function drawShopScreen(Account, UI)
    local LB = LobbyUI
    if MetaSys.shopTab == "hero_shop" then
        -- v0.22 영웅 7명: 2열 카드 (얼굴 · 이름 · 역할 · 스킬 · 주변 효과 · 버튼)
        HeroRoster.initAccount(Account)
        HeroRoster.refreshUnlocks(Account)
        local wins = (Account.stats and Account.stats.wins) or 0
        local f = love.graphics.getFont()
        for i, hid in ipairs(HeroRoster.ORDER) do
            local h = HeroRoster.HEROES[hid]
            local x, y, w, hh = heroCardRect(i)
            local owned = Account.ownedHeroes[hid] == true
            local selected = (Account.selectedHeroId == hid)
            LB.panel(x, y, w, hh, selected and "hi" or (owned and "wood" or "dark"))
            LobbyUI.drawHeroFace(Account, hid, Account.playerColor, x + 12, y + 14, 112, selected and { 1.00, 0.84, 0.35 } or (owned and { 0.82, 0.62, 0.37 } or { 0.45, 0.46, 0.52 }), 1.0)
            if not owned then
                love.graphics.setColor(0, 0, 0, 0.45); love.graphics.rectangle("fill", x + 12, y + 14, 112, 112, 10)
                LB.icon("lock", x + 48, y + 50, 40)
            end
            local nmS = math.min(1.0, 192 / math.max(1, f:getWidth(h.name)))
            LB.text(h.name, x + 134, y + 16 + (1 - nmS) * 14, 196, "left", nmS, { h.color[1] * 0.4 + 0.6, h.color[2] * 0.4 + 0.6, h.color[3] * 0.4 + 0.6 })
            LB.text(h.title or "", x + 134, y + 50, 196, "left", 0.85, { 0.9, 0.9, 0.95 })
            LB.text("스킬: " .. h.skillName, x + 134, y + 78, 196, "left", 0.85, { 1, 0.85, 0.45 })
            LB.text("주변: " .. (h.auraShort or ""), x + 134, y + 106, 196, "left", 0.85, { 0.6, 1, 0.75 })
            local bx, by, bw, bh = heroBtnRect(i)
            if selected then LB.button(bx, by, bw, bh, "출전 중 ★", "green", false, 1.0)
            elseif owned then LB.button(bx, by, bw, bh, "출전하기", "blue", true, 1.0)
            else
                local can = (Account.gems or 0) >= (h.unlockCost or 0)
                LB.button(bx, by, bw, bh, "보석 " .. (h.unlockCost or 0) .. "  ·  " .. (h.unlockWins or 0) .. "승(지금 " .. wins .. ")", can and "purple" or "gray", true, 0.85)
            end
        end
        LB.text("카드를 누르면 스킬 설명 · " .. "승리 수를 채우면 무료로 열려요", 18, 1090, 684, "center", 0.85, { 0.9, 0.85, 0.7 })
        return
    end
    local items = (MetaSys.shopTab == "daily") and MetaSys.SHOP_DAILY_ITEMS or MetaSys.SHOP_CHEST_ITEMS
    for i, it in ipairs(items) do
        local x, y, w, h = shopCardRect(i)
        local canAfford = (it.currency == "gold") and ((Account.gold or 0) >= it.cost) or ((Account.gems or 0) >= it.cost)
        LB.panel(x, y, w, h, "wood")
        -- 상품 그림 + 빛
        love.graphics.setColor(it.color[1], it.color[2], it.color[3], 0.22)
        love.graphics.circle("fill", x + w / 2, y + 128, 92)
        icon(SHOP_ICON[it.id] or "chest", x + w / 2 - 88, y + 40, 176)
        LB.text(it.title, x + 14, y + 232, w - 28, "center", 1.15, { 1, 0.95, 0.75 })
        LB.text(it.desc, x + 24, y + 270, w - 48, "center", 0.9, { 0.95, 0.9, 0.82 })
        local bx, by, bw, bh = shopBuyRect(i)
        local costText = (it.currency == "gold") and (it.cost .. " 골드") or ("보석 " .. it.cost)
        LB.button(bx, by, bw, bh, costText, (it.currency == "gold") and "gold" or "purple", canAfford, 1.2)
    end
end

-- 퀘스트 줄
local function questRows(Account)
    local rows = {}
    for _, q in ipairs(MetaSys.QUEST_DEFS) do
        if q.tab == MetaSys.questTab then table.insert(rows, q) end
    end
    return rows
end
local function questRect(i) return 18, 196 + (i - 1) * 222, 684, 206 end
local function questBtnRect(i)
    local x, y, w, h = questRect(i)
    return x + w - 206, y + h - 92, 182, 70
end

local function drawQuestScreen(Account, UI)
    local LB = LobbyUI
    for i, q in ipairs(questRows(Account)) do
        local x, y, w, h = questRect(i)
        local cur = math.min(q.target, MetaSys.getQuestProgress(Account, q))
        local done = (cur >= q.target)
        local claimed = Account.claimedQuests[q.id] == true
        LB.panel(x, y, w, h, claimed and "dark" or (done and "hi" or "wood"))
        -- 보상 그림
        love.graphics.setColor(0, 0, 0, 0.3)
        love.graphics.circle("fill", x + 92, y + h / 2, 66)
        icon(REWARD_ICON[q.rewardType] or "chest", x + 32, y + h / 2 - 60, 120, claimed)
        LB.text(q.title, x + 176, y + 34, w - 200, "left", 1.3, claimed and { 0.7, 0.7, 0.72 } or { 1, 0.95, 0.75 })
        LB.text(q.desc, x + 176, y + 78, w - 200, "left", 0.95, { 0.95, 0.9, 0.82 })
        local ratio = math.max(0, math.min(1, cur / math.max(1, q.target)))
        LB.bar(x + 176, y + h - 78, 270, 34, ratio, done and { 0.35, 0.95, 0.45 } or { 0.3, 0.7, 1.0 })
        local fh = love.graphics.getFont():getHeight()
        LB.text(cur .. " / " .. q.target, x + 176, y + h - 61 - fh / 2, 270, "center", 1.0)
        LB.text("보상 " .. q.rewardLabel, x + w - 210, y + 34, 190, "center", 0.95, { 1, 0.88, 0.45 })
        local bx, by, bw, bh = questBtnRect(i)
        LB.button(bx, by, bw, bh, claimed and "완료" or (done and "받기!" or "진행 중"), claimed and "gray" or (done and "green" or "blue"), done and not claimed, 1.2)
    end
end

-- 랭킹
local SEASON_BTN = { x = 476, y = 222, w = 206, h = 80 }
local function drawRankingScreen(Account, UI, HeroInv)
    local LB = LobbyUI
    local list, myRank, myEntry = MetaSys.buildRankingList(Account, HeroInv)
    LB.panel(18, 196, 684, 132, "hi")
    icon("trophy", 34, 208, 108)
    LB.text("내 순위  " .. myRank .. "위", 152, 216, 320, "left", 1.45, { 1, 0.92, 0.5 })
    LB.text(string.format("전투력 %d · 랭크 %d · %d승", myEntry.power, myEntry.rank, myEntry.wins), 152, 272, 320, "left", 0.95, { 0.95, 0.92, 0.85 })
    local canSeasonClaim = not Account.rankRewardClaimed
    LB.button(SEASON_BTN.x, SEASON_BTN.y, SEASON_BTN.w, SEASON_BTN.h, canSeasonClaim and "시즌 보상\n보석 20 · 300G" or "보상 받음", canSeasonClaim and "gold" or "gray", canSeasonClaim, 1.0)
    local fh = love.graphics.getFont():getHeight()
    for i, entry in ipairs(list) do
        local y = 346 + (i - 1) * 86
        if y + 78 <= 1120 then
            love.graphics.setColor(0, 0, 0, 0.35)
            love.graphics.rectangle("fill", 21, y + 5, 684, 76, 14)
            if entry.isPlayer then love.graphics.setColor(0.16, 0.40, 0.62) else love.graphics.setColor(0.17, 0.17, 0.34) end
            love.graphics.rectangle("fill", 18, y, 684, 76, 14)
            love.graphics.setColor(0.99, 0.81, 0.34, entry.isPlayer and 0.95 or 0.45)
            love.graphics.setLineWidth(2); love.graphics.rectangle("line", 18, y, 684, 76, 14); love.graphics.setLineWidth(1)
            if i <= 3 then icon("medal" .. i, 30, y + 4, 68)
            else LB.text(i .. "", 30, y + 38 - fh * 1.3 / 2, 68, "center", 1.3, { 0.85, 0.85, 0.95 }) end
            LB.text(entry.name, 112, y + 12, 330, "left", 1.1, entry.isPlayer and { 1, 0.95, 0.5 } or { 1, 1, 1 })
            LB.text(entry.hero, 112, y + 44, 330, "left", 0.85, { 0.8, 0.82, 0.92 })
            local metricTxt = (MetaSys.rankTab == "power") and ("전투력 " .. entry.power)
                or (MetaSys.rankTab == "rank") and ("랭크 " .. entry.rank) or (entry.wins .. "승")
            LB.text(metricTxt, 440, y + 38 - fh * 1.15 / 2, 246, "right", 1.15, { 1, 0.9, 0.45 })
        end
    end
end

function MetaSys.draw(Account, UI, HeroInv, PortraitW, PortraitH)
    MetaSys.init(Account)
    local LB = LobbyUI
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)
    LB.drawScreenBg()
    if MetaSys.activeScreen == "shop" then
        drawShopScreen(Account, UI)
    elseif MetaSys.activeScreen == "pet" then
        drawPetScreen(Account, UI)
    elseif MetaSys.activeScreen == "quest" then
        drawQuestScreen(Account, UI)
    elseif MetaSys.activeScreen == "ranking" then
        drawRankingScreen(Account, UI, HeroInv)
    end
    LB.drawTopBar(Account)
    if MetaSys.activeScreen == "shop" then LB.drawTabs(MetaSys.SHOP_TABS, MetaSys.shopTab)
    elseif MetaSys.activeScreen == "quest" then LB.drawTabs(MetaSys.QUEST_TABS, MetaSys.questTab)
    elseif MetaSys.activeScreen == "ranking" then LB.drawTabs(MetaSys.RANK_TABS, MetaSys.rankTab)
    else LB.drawTitle("동행 펫") end
    LB.drawNav(MetaSys.activeScreen, { quest = MetaSys.countClaimableQuests(Account) })
    if MetaSys.toastTimer > 0 then
        local a = math.min(1, MetaSys.toastTimer)
        love.graphics.setColor(0.09, 0.10, 0.18, 0.92 * a)
        love.graphics.rectangle("fill", 40, 1040, 640, 56, 14)
        love.graphics.setColor(0.99, 0.82, 0.35, 0.8 * a)
        love.graphics.setLineWidth(2); love.graphics.rectangle("line", 40, 1040, 640, 56, 14); love.graphics.setLineWidth(1)
        local fh = love.graphics.getFont():getHeight()
        LB.text(MetaSys.toastMsg, 52, 1068 - fh / 2, 616, "center", 1.0, { MetaSys.toastColor[1], MetaSys.toastColor[2], MetaSys.toastColor[3], a })
    end
    love.graphics.pop()
end

-- === 입력 처리 ===

local function inRect(x, y, rx, ry, rw, rh) return x >= rx and x <= rx + rw and y >= ry and y <= ry + rh end

function MetaSys.mousepressed(x, y, button, Account, HeroInv)
    if button ~= 1 then return end
    MetaSys.init(Account)
    local LB = LobbyUI
    if MetaSys.activeScreen == "shop" then
        local t = LB.tabHit(MetaSys.SHOP_TABS, x, y)
        if t then MetaSys.shopTab = t; return end
        if MetaSys.shopTab == "hero_shop" then
            for i, hid in ipairs(HeroRoster.ORDER) do
                local bx, by, bw, bh = heroBtnRect(i)
                if inRect(x, y, bx, by, bw, bh) then
                    MetaSys.buyOrSelectHero(Account, hid)
                    return
                end
                local cx, cy, cw, ch = heroCardRect(i)
                if inRect(x, y, cx, cy, cw, ch) then   -- 카드 누르면 설명
                    local h = HeroRoster.HEROES[hid]
                    setToast("[" .. h.skillName .. "] " .. h.skillDesc .. " · 주변: " .. (h.auraDesc or ""), h.color, 3.6)
                    return
                end
            end
        else
            local items = (MetaSys.shopTab == "daily") and MetaSys.SHOP_DAILY_ITEMS or MetaSys.SHOP_CHEST_ITEMS
            for i, it in ipairs(items) do
                local bx, by, bw, bh = shopBuyRect(i)
                if inRect(x, y, bx, by, bw, bh) then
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
        local t = LB.tabHit(MetaSys.QUEST_TABS, x, y)
        if t then MetaSys.questTab = t; return end
        for i, q in ipairs(questRows(Account)) do
            local bx, by, bw, bh = questBtnRect(i)
            if inRect(x, y, bx, by, bw, bh) then
                MetaSys.claimQuest(Account, q, HeroInv)
                return
            end
        end
    elseif MetaSys.activeScreen == "ranking" then
        local t = LB.tabHit(MetaSys.RANK_TABS, x, y)
        if t then MetaSys.rankTab = t; return end
        if inRect(x, y, SEASON_BTN.x, SEASON_BTN.y, SEASON_BTN.w, SEASON_BTN.h) and not Account.rankRewardClaimed then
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

-- ───────── v0.21.3 상자 · 소환 여는 연출 (상자 흔들림 → 번쩍 열림 → 아이템 등장) ─────────
MetaSys.reveal = nil
MetaSys.revealImgs = nil
local REVEAL_OPEN_T = 1.0      -- 열리는 순간
local REVEAL_STEP = 0.22       -- 보상 여러 개일 때 하나씩 나오는 간격
local function revealImg(path)
    if love.filesystem.getInfo(path) then
        local ok, im = pcall(love.graphics.newImage, path)
        if ok and im then return im end
    end
    return nil
end
local function revealArt(kind)
    if not MetaSys.revealImgs then
        MetaSys.revealImgs = {
            chest = { revealImg("art/ui/chest_closed.png"), revealImg("art/ui/chest_open.png") },
            epicGear = { revealImg("art/ui/reveal_scroll.png"), revealImg("art/ui/reveal_scroll_open.png") },
            petEgg = { revealImg("art/ui/reveal_egg.png"), revealImg("art/ui/reveal_egg_open.png") },
            gems = { revealImg("art/ui/reveal_gembox.png"), revealImg("art/ui/reveal_gembox_open.png") }
        }
    end
    return MetaSys.revealImgs[kind] or MetaSys.revealImgs.chest
end

-- rewards: { { title, sub, color, icon = 이미지, item = 부적, glow = 색, big = 신화 여부 } ... }
function MetaSys.startReveal(kind, headline, rewards, Account)
    MetaSys.reveal = { kind = kind, start = love.timer.getTime(), headline = headline, rewards = rewards, sfxOpen = false, shown = 0 }
    MetaSys.toastTimer = 0
    SFX.play("click")
end

function MetaSys.revealActive() return MetaSys.reveal ~= nil end

local revealPetThumbs = {}
petThumb = function(id)
    if revealPetThumbs[id] == nil then
        revealPetThumbs[id] = revealImg("art/pets/" .. id .. "_thumb.png") or false
    end
    return revealPetThumbs[id] or nil
end

-- 승리 보상 상자 5가지 보상 → 연출 (상점 · 보상 상자 탭 공용)
function MetaSys.revealVictoryChest(Account, HeroInv, rws)
    if not rws then return end
    local item = Account.inventory[#Account.inventory]
    local list = {}
    for i, rw in ipairs(rws) do
        local e = { title = rw.title, sub = rw.desc, color = rw.color }
        if i == 1 then e.icon = LobbyUI.ui.gold
        elseif i == 5 then
            e.item = item
            e.big = item and item.rarity == "mythic"
        else
            e.icon = LobbyUI.ic.card
            e.tint = rw.color
        end
        table.insert(list, e)
    end
    MetaSys.startReveal("chest", "승리 보상 상자 개봉!", list, Account)
end

local function revealSlot(i, n, W, H)
    if n == 1 then return W / 2, H * 0.34 end
    -- 5개: 위 3개 · 아래 2개
    local row = (i <= 3) and 0 or 1
    local col = (i <= 3) and (i - 1) or (i - 4)
    local cnt = (row == 0) and math.min(3, n) or (n - 3)
    local gap = 224
    local x0 = W / 2 - (cnt - 1) * gap / 2
    return x0 + col * gap, H * 0.25 + row * 250
end

function MetaSys.revealClick(Account)
    local r = MetaSys.reveal
    if not r then return end
    local t = love.timer.getTime() - r.start
    local n = #r.rewards
    local doneT = REVEAL_OPEN_T + 0.35 + (n - 1) * REVEAL_STEP + 0.4
    if t < REVEAL_OPEN_T then
        r.start = love.timer.getTime() - REVEAL_OPEN_T      -- 바로 열기
    elseif t < doneT then
        r.start = love.timer.getTime() - doneT              -- 모두 보여 주기
    else
        MetaSys.reveal = nil
        SFX.play("click")
    end
end

local function easeOutBack(x)
    local c1, c3 = 1.70158, 2.70158
    local m = x - 1
    return 1 + c3 * m * m * m + c1 * m * m
end

function MetaSys.drawReveal(W, H, Account, HeroInv)
    local r = MetaSys.reveal
    if not r then return end
    local now = love.timer.getTime()
    local t = now - r.start
    local n = #r.rewards
    local art = revealArt(r.kind)
    local opened = t >= REVEAL_OPEN_T
    local mythic = false
    for _, rw in ipairs(r.rewards) do if rw.big then mythic = true end end
    if opened and not r.sfxOpen then
        r.sfxOpen = true
        SFX.play(mythic and "hero" or "coin")
        if Account and Account.vibrateOn ~= false then love.system.vibrate(mythic and 0.25 or 0.08) end
    end
    -- 어두운 배경
    love.graphics.setColor(0.07, 0.08, 0.15, math.min(0.92, t * 3))
    love.graphics.rectangle("fill", 0, 0, W, H)
    local cx = W / 2
    local cy = H * 0.62
    if opened then cy = H * 0.82 end   -- 열리면 상자는 아래로, 보상은 위에
    local glowCol = (r.rewards[1] and r.rewards[1].color) or { 1.00, 0.84, 0.36 }
    if mythic then glowCol = { 0.95, 0.65, 0.18 } end
    -- 회전 빛줄기 (열린 뒤)
    if opened then
        local ot = t - REVEAL_OPEN_T
        local by = (n == 1) and H * 0.34 or cy - 60
        for k = 0, 13 do
            local a = k * math.pi / 7 + ot * 0.6
            love.graphics.setColor(glowCol[1], glowCol[2], glowCol[3], 0.16 * math.min(1, ot * 3))
            love.graphics.polygon("fill", cx, by, cx + math.cos(a - 0.1) * 700, by + math.sin(a - 0.1) * 700, cx + math.cos(a + 0.1) * 700, by + math.sin(a + 0.1) * 700)
        end
    else
        -- 열리기 전: 빛이 상자로 빨려 들어감
        for k = 1, 16 do
            local ph = ((t * 1.3) + k / 16) % 1
            local ang = k * 2.4
            local d = 260 * (1 - ph)
            love.graphics.setColor(glowCol[1], glowCol[2], glowCol[3], 0.7 * ph)
            love.graphics.circle("fill", cx + math.cos(ang) * d, cy - 90 + math.sin(ang) * d * 0.7, 3 + 4 * ph)
        end
        local gr = 120 + 60 * (t / REVEAL_OPEN_T)
        love.graphics.setColor(glowCol[1], glowCol[2], glowCol[3], 0.10 + 0.25 * (t / REVEAL_OPEN_T))
        love.graphics.circle("fill", cx, cy - 90, gr)
    end
    -- 상자(알 · 두루마리) 그림
    local im = opened and (art[2] or art[1]) or art[1]
    local size = opened and 220 or 300
    if im then
        local sh, rot = 0, 0
        local pop = 1
        if not opened then
            local p = t / REVEAL_OPEN_T
            if t < 0.25 then pop = easeOutBack(t / 0.25) end
            sh = math.sin(t * 55) * 9 * p
            rot = math.sin(t * 40) * 0.07 * p
        else
            pop = 1 + 0.22 * math.max(0, 1 - (t - REVEAL_OPEN_T) * 4)
        end
        local k = size / math.max(im:getWidth(), im:getHeight()) * pop
        love.graphics.setColor(0, 0, 0, 0.35)
        love.graphics.ellipse("fill", cx, cy + 6, size * 0.38, 16)
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(im, cx + sh, cy, rot, k, k, im:getWidth() / 2, im:getHeight())
    end
    -- 열리는 순간 번쩍
    if opened and t < REVEAL_OPEN_T + 0.3 then
        love.graphics.setColor(1.00, 0.98, 0.88, 0.9 * (1 - (t - REVEAL_OPEN_T) / 0.3))
        love.graphics.rectangle("fill", 0, 0, W, H)
    end
    -- 보상 등장
    if opened then
        for i, rw in ipairs(r.rewards) do
            local st = REVEAL_OPEN_T + 0.12 + (i - 1) * REVEAL_STEP
            if t >= st then
                local p = math.min(1, (t - st) / 0.45)
                local tx, ty = revealSlot(i, n, W, H)
                local fx, fy = cx, cy - size * 0.45
                local e = easeOutBack(p)
                local x = fx + (tx - fx) * math.min(1, p * 1.4)
                local y = fy + (ty - fy) * math.min(1, p * 1.4)
                local sc = 0.2 + 0.8 * e
                local c = rw.color or { 1, 1, 1 }
                local R = ((n == 1) and 130 or 76) * sc
                -- 등급 색 빛
                local pulse = 0.5 + 0.5 * math.sin(now * 4 + i)
                if rw.big then
                    for k = 0, 5 do
                        local hue = (now * 0.6 + k / 6) % 1
                        local rr = 0.5 + 0.5 * math.cos(hue * 6.283)
                        local gg = 0.5 + 0.5 * math.cos((hue - 0.333) * 6.283)
                        local bb = 0.5 + 0.5 * math.cos((hue - 0.667) * 6.283)
                        love.graphics.setColor(rr, gg, bb, 0.22)
                        love.graphics.circle("fill", x + math.cos(now * 2 + k) * 10, y + math.sin(now * 2 + k) * 10, R * 1.15)
                    end
                end
                love.graphics.setColor(c[1], c[2], c[3], 0.28 + 0.18 * pulse)
                love.graphics.circle("fill", x, y, R * 1.25)
                love.graphics.setColor(0.09, 0.10, 0.18, 0.92)
                love.graphics.circle("fill", x, y, R)
                love.graphics.setColor(c[1], c[2], c[3])
                love.graphics.setLineWidth(4); love.graphics.circle("line", x, y, R); love.graphics.setLineWidth(1)
                if rw.item and HeroInv and HeroInv.drawTalismanIcon then
                    love.graphics.setColor(1, 1, 1)
                    HeroInv.drawTalismanIcon(rw.item, x, y, R * 0.78)
                elseif rw.icon then
                    local ic = rw.icon
                    local kk = (R * 1.5) / math.max(ic:getWidth(), ic:getHeight())
                    if rw.tint then love.graphics.setColor(rw.tint[1], rw.tint[2], rw.tint[3]) else love.graphics.setColor(1, 1, 1) end
                    love.graphics.draw(ic, x, y, 0, kk, kk, ic:getWidth() / 2, ic:getHeight() / 2)
                end
                -- 반짝이 터짐
                local bt = t - st
                if bt < 0.6 then
                    for k = 1, 10 do
                        local a = k * 0.628 + i
                        local d = R + 120 * bt
                        love.graphics.setColor(1.00, 0.94, 0.63, 1 - bt / 0.6)
                        love.graphics.circle("fill", x + math.cos(a) * d, y + math.sin(a) * d, 4)
                    end
                end
                -- 글씨
                if p >= 0.6 then
                    local ta = math.min(1, (p - 0.6) / 0.3)
                    if n == 1 then
                        LobbyUI.text(rw.title, 20, y + R + 36, W - 40, "center", 1.5, { c[1], c[2], c[3], ta })
                        if rw.sub then LobbyUI.text(rw.sub, 20, y + R + 90, W - 40, "center", 1.0, { 1, 1, 1, ta }) end
                    else
                        LobbyUI.text(rw.title, x - 110, y + R + 12, 220, "center", 0.85, { c[1], c[2], c[3], ta })
                    end
                end
            end
        end
    end
    -- 제목 · 안내
    local fh = love.graphics.getFont():getHeight()
    if not opened then
        LobbyUI.text(r.headline or "두근두근...", 0, H * 0.70, W, "center", 1.5, { 1, 0.92, 0.55 })
    else
        if mythic and n == 1 then
            local s2 = 1.7 + 0.15 * math.sin(now * 6)
            LobbyUI.text((r.kind == "petEgg") and "★ 새 친구 등장! ★" or "★ 신화 등장! ★", 0, H * 0.10, W, "center", s2, { 1, 0.75, 0.25 })
        elseif n > 1 then
            LobbyUI.text(r.headline or "", 0, H * 0.12, W, "center", 1.4, { 1, 0.92, 0.55 })
        end
        local doneT = REVEAL_OPEN_T + 0.35 + (n - 1) * REVEAL_STEP + 0.4
        if t >= doneT then
            local a = 0.55 + 0.45 * math.sin(now * 4)
            LobbyUI.text("화면을 눌러 닫기", 0, H - 200, W, "center", 1.0, { 1, 1, 1, a })
        end
    end
end

return MetaSys
