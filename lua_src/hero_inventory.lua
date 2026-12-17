-- Realm Blitz 영웅 인벤토리 · 장비 강화 · 영웅/유닛 성장 · 승리 보상 상자 모듈
-- 720x1280 세로(9:16) 모바일 RPG 레이아웃 기준

local HeroRoster = require("hero_roster")
local LobbyUI = require("lobby_ui")
local MetaSys = require("meta_systems")
local SFX = require("sfx")
local UnitCatalog = require("unit_catalog")
local CardGrade = require("card_grade")
local HeroInv = {}

HeroInv.open = false
HeroInv.activeTab = "hero" -- "select" | "hero" | "units" | "chest"
HeroInv.bagFilter = "all"  -- "all" | "gear" | "accessory" | "talisman"
HeroInv.bagPage = 1
-- v0.21 부적 가방: 한 화면에 5개 · 큰 칸 (글씨가 겹치지 않게)
HeroInv.BAG_PER_PAGE = 5
local function bagCellRect(cell)
    return 16 + cell * 139, 842, 131, 190
end
HeroInv.selectedSlotKey = nil
HeroInv.selectedBagIndex = nil
HeroInv.toastMsg = ""
HeroInv.toastTimer = 0
HeroInv.toastColor = { 0.85, 0.97, 0.92 }
HeroInv.lastOpenedRewards = nil
HeroInv.chestAnimTimer = 0
HeroInv.nextItemUid = 100
HeroInv.targetSlotKey = nil
HeroInv.migrateMsg = nil
HeroInv.petSel = nil

-- v0.18: 장비 칸은 부적 3칸만 (화면 좌표 · 변환 없이 그림)
HeroInv.SLOT_DEFS = {
    { key = "talisman1", label = "부적 1", short = "부적 1", kind = "talisman", group = "talisman", x = 16,  y = 672, w = 222, h = 112 },
    { key = "talisman2", label = "부적 2", short = "부적 2", kind = "talisman", group = "talisman", x = 249, y = 672, w = 222, h = 112 },
    { key = "talisman3", label = "부적 3", short = "부적 3", kind = "talisman", group = "talisman", x = 482, y = 672, w = 222, h = 112 }
}

HeroInv.SLOT_BY_KEY = {}
for _, sd in ipairs(HeroInv.SLOT_DEFS) do
    HeroInv.SLOT_BY_KEY[sd.key] = sd
end

-- 장비 종류별 기본 스탯 템플릿 (영웅 특성 & 아군 지원 반영)
-- 밸런스: 강화 최대 +10, 비율 스탯은 완만하게 성장 (총합 상한은 getHeroBonuses에서 적용)
HeroInv.MAX_ITEM_LEVEL = 10
-- v0.20: 부적 30종 (종이 부적 · 반지 · 목걸이 · 팔찌 · 토템 · 문장 …) · 등급 5단계 · 아이콘 art/talismans/<종류>.png
HeroInv.KIND_META = {
    t_atk = { label = "용맹의 부적", mark = "공", group = "talisman", names = { "용맹의 부적", "용맹의 부적", "용맹의 부적", "용맹의 부적", "용맹의 부적" }, statKey = "armyAtkPct", statLabel = "아군 공격력", baseVal = 3, perLv = 1, unit = "%", col = { 1.00, 0.40, 0.32 } },
    t_hp = { label = "수호의 부적", mark = "수", group = "talisman", names = { "수호의 부적", "수호의 부적", "수호의 부적", "수호의 부적", "수호의 부적" }, statKey = "armyHpPct", statLabel = "아군 체력", baseVal = 4, perLv = 1.5, unit = "%", col = { 0.54, 0.85, 0.41 } },
    t_def = { label = "철벽 문장", mark = "철", group = "talisman", names = { "철벽 문장", "철벽 문장", "철벽 문장", "철벽 문장", "철벽 문장" }, statKey = "armyDef", statLabel = "아군 방어력", baseVal = 1, perLv = 0.5, unit = "", col = { 0.71, 0.74, 0.81 } },
    t_crit = { label = "매의 눈 반지", mark = "치", group = "talisman", names = { "매의 눈 반지", "매의 눈 반지", "매의 눈 반지", "매의 눈 반지", "매의 눈 반지" }, statKey = "critChance", statLabel = "치명타 확률", baseVal = 3, perLv = 0.8, unit = "%", col = { 0.98, 0.70, 0.21 } },
    t_critdmg = { label = "사자 송곳니 목걸이", mark = "사", group = "talisman", names = { "사자 송곳니 목걸이", "사자 송곳니 목걸이", "사자 송곳니 목걸이", "사자 송곳니 목걸이", "사자 송곳니 목걸이" }, statKey = "critDmgPct", statLabel = "치명타 피해", baseVal = 10, perLv = 4, unit = "%", col = { 0.90, 0.57, 0.23 } },
    t_skill = { label = "태양 메달", mark = "성", group = "talisman", names = { "태양 메달", "태양 메달", "태양 메달", "태양 메달", "태양 메달" }, statKey = "aoePower", statLabel = "광역 마법 피해", baseVal = 8, perLv = 3, unit = "", col = { 1.00, 0.89, 0.41 } },
    t_radius = { label = "폭풍 룬 돌", mark = "룬", group = "talisman", names = { "폭풍 룬 돌", "폭풍 룬 돌", "폭풍 룬 돌", "폭풍 룬 돌", "폭풍 룬 돌" }, statKey = "aoeRadius", statLabel = "광역 마법 범위", baseVal = 6, perLv = 2, unit = "", col = { 0.70, 0.50, 1.00 } },
    t_cd = { label = "모래시계 펜던트", mark = "시", group = "talisman", names = { "모래시계 펜던트", "모래시계 펜던트", "모래시계 펜던트", "모래시계 펜던트", "모래시계 펜던트" }, statKey = "cdReduce", statLabel = "스킬 재사용 단축", baseVal = 0.3, perLv = 0.1, unit = "초", col = { 0.49, 0.69, 1.00 } },
    t_herospd = { label = "바람 깃털 장식", mark = "풍", group = "talisman", names = { "바람 깃털 장식", "바람 깃털 장식", "바람 깃털 장식", "바람 깃털 장식", "바람 깃털 장식" }, statKey = "heroSpeed", statLabel = "영웅 이동 속도", baseVal = 10, perLv = 4, unit = "", col = { 0.76, 0.92, 0.89 } },
    t_melee = { label = "늑대 이빨 팔찌", mark = "늑", group = "talisman", names = { "늑대 이빨 팔찌", "늑대 이빨 팔찌", "늑대 이빨 팔찌", "늑대 이빨 팔찌", "늑대 이빨 팔찌" }, statKey = "meleeAtkPct", statLabel = "근접 유닛 공격", baseVal = 4, perLv = 1.5, unit = "%", col = { 1.00, 0.57, 0.42 } },
    t_meleehp = { label = "곰 토템", mark = "곰", group = "talisman", names = { "곰 토템", "곰 토템", "곰 토템", "곰 토템", "곰 토템" }, statKey = "meleeHpPct", statLabel = "근접 유닛 체력", baseVal = 5, perLv = 2, unit = "%", col = { 0.73, 0.51, 0.29 } },
    t_range = { label = "독수리 깃털 귀걸이", mark = "독", group = "talisman", names = { "독수리 깃털 귀걸이", "독수리 깃털 귀걸이", "독수리 깃털 귀걸이", "독수리 깃털 귀걸이", "독수리 깃털 귀걸이" }, statKey = "rangedRangePct", statLabel = "원거리 사거리", baseVal = 3, perLv = 1, unit = "%", col = { 0.55, 0.83, 0.39 } },
    t_archer = { label = "화살촉 목걸이", mark = "화", group = "talisman", names = { "화살촉 목걸이", "화살촉 목걸이", "화살촉 목걸이", "화살촉 목걸이", "화살촉 목걸이" }, statKey = "archerAtkPct", statLabel = "궁수 공격", baseVal = 4, perLv = 1.5, unit = "%", col = { 0.52, 0.82, 0.37 } },
    t_mage = { label = "마나 수정 반지", mark = "마", group = "talisman", names = { "마나 수정 반지", "마나 수정 반지", "마나 수정 반지", "마나 수정 반지", "마나 수정 반지" }, statKey = "mageAtkPct", statLabel = "마법사 공격", baseVal = 4, perLv = 1.5, unit = "%", col = { 0.43, 0.62, 1.00 } },
    t_air = { label = "구름 날개 브로치", mark = "구", group = "talisman", names = { "구름 날개 브로치", "구름 날개 브로치", "구름 날개 브로치", "구름 날개 브로치", "구름 날개 브로치" }, statKey = "airHpPct", statLabel = "공중 유닛 체력", baseVal = 5, perLv = 2, unit = "%", col = { 0.86, 0.87, 0.92 } },
    t_heal = { label = "생명의 나무 토템", mark = "생", group = "talisman", names = { "생명의 나무 토템", "생명의 나무 토템", "생명의 나무 토템", "생명의 나무 토템", "생명의 나무 토템" }, statKey = "healPct", statLabel = "성직자 치유량", baseVal = 8, perLv = 3, unit = "%", col = { 0.59, 0.90, 0.45 } },
    t_siege = { label = "전쟁 망치 문장", mark = "망", group = "talisman", names = { "전쟁 망치 문장", "전쟁 망치 문장", "전쟁 망치 문장", "전쟁 망치 문장", "전쟁 망치 문장" }, statKey = "siegeAtkPct", statLabel = "투석기 공격", baseVal = 6, perLv = 2, unit = "%", col = { 0.80, 0.59, 0.35 } },
    t_gold = { label = "황금 동전 목걸이", mark = "금", group = "talisman", names = { "황금 동전 목걸이", "황금 동전 목걸이", "황금 동전 목걸이", "황금 동전 목걸이", "황금 동전 목걸이" }, statKey = "mineGold", statLabel = "일꾼 채굴 골드", baseVal = 1, perLv = 0.5, unit = "G", col = { 1.00, 0.84, 0.34 } },
    t_start = { label = "상인의 주머니", mark = "상", group = "talisman", names = { "상인의 주머니", "상인의 주머니", "상인의 주머니", "상인의 주머니", "상인의 주머니" }, statKey = "startGold", statLabel = "시작 골드", baseVal = 15, perLv = 6, unit = "G", col = { 0.94, 0.77, 0.33 } },
    t_bldhp = { label = "성벽 돌 토템", mark = "벽", group = "talisman", names = { "성벽 돌 토템", "성벽 돌 토템", "성벽 돌 토템", "성벽 돌 토템", "성벽 돌 토템" }, statKey = "bldHpPct", statLabel = "건물·캐슬 체력", baseVal = 5, perLv = 2, unit = "%", col = { 0.71, 0.70, 0.74 } },
    t_tower = { label = "불화살 문장", mark = "불", group = "talisman", names = { "불화살 문장", "불화살 문장", "불화살 문장", "불화살 문장", "불화살 문장" }, statKey = "towerAtkPct", statLabel = "캐슬·타워 공격", baseVal = 5, perLv = 2, unit = "%", col = { 1.00, 0.41, 0.29 } },
    t_discount = { label = "장인의 인장 반지", mark = "장", group = "talisman", names = { "장인의 인장 반지", "장인의 인장 반지", "장인의 인장 반지", "장인의 인장 반지", "장인의 인장 반지" }, statKey = "buildDiscount", statLabel = "건설 비용 할인", baseVal = 3, perLv = 1, unit = "%", col = { 0.86, 0.74, 0.54 } },
    t_kill = { label = "해골 부적", mark = "해", group = "talisman", names = { "해골 부적", "해골 부적", "해골 부적", "해골 부적", "해골 부적" }, statKey = "killGold", statLabel = "적 처치 골드", baseVal = 2, perLv = 0.6, unit = "G", col = { 0.86, 0.94, 0.59 } },
    t_life = { label = "흡혈 박쥐 펜던트", mark = "흡", group = "talisman", names = { "흡혈 박쥐 펜던트", "흡혈 박쥐 펜던트", "흡혈 박쥐 펜던트", "흡혈 박쥐 펜던트", "흡혈 박쥐 펜던트" }, statKey = "lifestealPct", statLabel = "아군 흡혈", baseVal = 2, perLv = 0.6, unit = "%", col = { 0.88, 0.25, 0.24 } },
    t_reflect = { label = "가시 덩굴 팔찌", mark = "가", group = "talisman", names = { "가시 덩굴 팔찌", "가시 덩굴 팔찌", "가시 덩굴 팔찌", "가시 덩굴 팔찌", "가시 덩굴 팔찌" }, statKey = "reflectPct", statLabel = "받은 피해 반사", baseVal = 4, perLv = 1.5, unit = "%", col = { 0.44, 0.74, 0.29 } },
    t_pet = { label = "동물 친구 방울", mark = "펫", group = "talisman", names = { "동물 친구 방울", "동물 친구 방울", "동물 친구 방울", "동물 친구 방울", "동물 친구 방울" }, statKey = "petBoostPct", statLabel = "펫 보너스 강화", baseVal = 6, perLv = 2.5, unit = "%", col = { 0.95, 0.77, 0.55 } },
    t_prod = { label = "대장간 톱니 부적", mark = "톱", group = "talisman", names = { "대장간 톱니 부적", "대장간 톱니 부적", "대장간 톱니 부적", "대장간 톱니 부적", "대장간 톱니 부적" }, statKey = "prodSpeedPct", statLabel = "유닛 생산 속도", baseVal = 3, perLv = 1, unit = "%", col = { 0.88, 0.82, 0.51 } },
    t_speed = { label = "질풍 발찌", mark = "질", group = "talisman", names = { "질풍 발찌", "질풍 발찌", "질풍 발찌", "질풍 발찌", "질풍 발찌" }, statKey = "unitSpeedPct", statLabel = "유닛 이동 속도", baseVal = 3, perLv = 1, unit = "%", col = { 0.62, 0.88, 0.96 } },
    t_worker = { label = "곡괭이 토템", mark = "곡", group = "talisman", names = { "곡괭이 토템", "곡괭이 토템", "곡괭이 토템", "곡괭이 토템", "곡괭이 토템" }, statKey = "workerSpeedPct", statLabel = "일꾼 이동 속도", baseVal = 5, perLv = 2, unit = "%", col = { 0.86, 0.71, 0.48 } },
    t_all = { label = "왕관 문장", mark = "왕", group = "talisman", names = { "왕관 문장", "왕관 문장", "왕관 문장", "왕관 문장", "왕관 문장" }, statKey = "allPct", statLabel = "아군 공격·체력", baseVal = 2, perLv = 0.8, unit = "%", col = { 1.00, 0.84, 0.35 } },
}

-- 장비·영웅 레벨 보너스 총합 상한 (메타 성장이 전투를 완전히 압도하지 않도록)
HeroInv.BONUS_CAPS = {
    aoePower = 150, aoeRadius = 70, heroSpeed = 120, cdReduce = 4.0,
    armyAtkPct = 80, armyHpPct = 80, armyDef = 10, critChance = 30,
    critDmgPct = 150, meleeAtkPct = 80, meleeHpPct = 80, rangedRangePct = 40, archerAtkPct = 80, mageAtkPct = 80,
    airHpPct = 80, healPct = 150, siegeAtkPct = 120, mineGold = 20, startGold = 400, bldHpPct = 100, towerAtkPct = 100,
    buildDiscount = 40, killGold = 30, lifestealPct = 25, reflectPct = 50, petBoostPct = 150, prodSpeedPct = 40,
    unitSpeedPct = 40, workerSpeedPct = 80, allPct = 40
}

HeroInv.KIND_ORDER = { "t_atk", "t_hp", "t_def", "t_crit", "t_critdmg", "t_skill", "t_radius", "t_cd", "t_herospd", "t_melee", "t_meleehp", "t_range", "t_archer", "t_mage", "t_air", "t_heal", "t_siege", "t_gold", "t_start", "t_bldhp", "t_tower", "t_discount", "t_kill", "t_life", "t_reflect", "t_pet", "t_prod", "t_speed", "t_worker", "t_all" }

HeroInv.RARITY = {
    common = { label = "일반",   mult = 1.00, color = { 0.73, 0.74, 0.78 }, bg = { 0.16, 0.17, 0.25 }, sell = 40,  order = 1 },
    rare   = { label = "레어",   mult = 1.25, color = { 0.54, 0.85, 0.40 }, bg = { 0.19, 0.18, 0.16 }, sell = 85,  order = 2 },
    epic   = { label = "희귀",   mult = 1.55, color = { 0.40, 0.66, 1.00 }, bg = { 0.11, 0.17, 0.34 }, sell = 150, order = 3 },
    unique = { label = "유니크", mult = 1.90, color = { 0.73, 0.49, 0.99 }, bg = { 0.13, 0.15, 0.33 }, sell = 280, order = 4 },
    mythic = { label = "신화",   mult = 2.40, color = { 0.95, 0.65, 0.18 }, bg = { 0.31, 0.17, 0.13 }, sell = 500, order = 5 }
}
HeroInv.RARITY_ORDER = { "common", "rare", "epic", "unique", "mythic" }


-- 5종 유닛 성장 정의 (v0.9.0: 전사·창병 라인은 전직 유닛도 같은 레벨 보너스를 받음)
HeroInv.UNIT_DEFS = {
    { id = "Knight", name = "전사 (검사·광전사)", role = "근접 전위", color = { 0.43, 0.75, 0.94 }, hpPctPerLv = 8, atkPerLv = 2, defPerLv = 1 },
    { id = "Lancer", name = "창병 (기마병)",      role = "중거리 근접", color = { 0.50, 0.68, 0.92 }, hpPctPerLv = 8, atkPerLv = 3, defPerLv = 1 },
    { id = "Archer", name = "궁수",              role = "원거리 사수",          color = { 0.53, 0.85, 0.41 }, hpPctPerLv = 7, atkPerLv = 2, defPerLv = 0 },
    { id = "Mage",   name = "마법사",            role = "속성 광역 마법",        color = { 0.73, 0.50, 1.00 }, hpPctPerLv = 7, atkPerLv = 3, defPerLv = 0 },
    { id = "King",   name = "영웅",              role = "최종 유닛 · 아군 오라",  color = { 1.00, 0.84, 0.34 }, hpPctPerLv = 9, atkPerLv = 4, defPerLv = 1 }
}

-- v0.16: 군대 화면에서 따로 성장하는 유닛 (전직 유닛 · 특수 유닛 · 그리폰 라인)
HeroInv.EXTRA_UNITS = {
    { id = "Swordsman", name = "검사",        role = "방어형 근접 · 전사 칸",   color = { 0.49, 0.69, 1.00 }, hpPctPerLv = 8, atkPerLv = 2, defPerLv = 1 },
    { id = "Berserker", name = "광전사",      role = "공격형 근접 · 전사 칸",   color = { 0.94, 0.48, 0.36 }, hpPctPerLv = 7, atkPerLv = 3, defPerLv = 0 },
    { id = "Horseman",  name = "기마병",      role = "정예 기병 · 창병 칸",     color = { 0.98, 0.80, 0.32 }, hpPctPerLv = 8, atkPerLv = 3, defPerLv = 1 },
    { id = "Special1",  name = "성직자",      role = "아군 치유",                color = { 1.00, 0.95, 0.66 }, hpPctPerLv = 7, atkPerLv = 1, defPerLv = 0 },
    { id = "Special2",  name = "공성 투석기", role = "건물 공성",                color = { 0.76, 0.56, 0.33 }, hpPctPerLv = 7, atkPerLv = 3, defPerLv = 0 },
    { id = "Griffin",   name = "그리폰",      role = "공중 돌격",                color = { 1.00, 0.85, 0.39 }, hpPctPerLv = 8, atkPerLv = 2, defPerLv = 0 },
    { id = "SkyKnight", name = "하늘기사단장", role = "공중 창 돌격 · 공중 칸", color = { 0.42, 0.74, 0.93 }, hpPctPerLv = 8, atkPerLv = 3, defPerLv = 1 }
}

-- v0.24.0 영웅 전용 유닛 12종도 군대 화면에서 따로 성장 (레벨당 성장치는 따르는 기본 유닛과 같음)
do
    local baseDef = {}
    for _, ud in ipairs(HeroInv.UNIT_DEFS) do baseDef[ud.id] = ud end
    for _, ud in ipairs(HeroInv.EXTRA_UNITS) do baseDef[ud.id] = ud end
    for _, e in ipairs(HeroRoster.EXCLUSIVE) do
        local b = baseDef[e.base] or baseDef.Knight
        local h = HeroRoster.HEROES[e.hero]
        table.insert(HeroInv.EXTRA_UNITS, { id = e.id, name = e.name, role = ((h and h.name) or "영웅") .. " 전용", color = e.color,
            hpPctPerLv = b.hpPctPerLv, atkPerLv = b.atkPerLv, defPerLv = b.defPerLv })
    end
end

-- v0.39.0 레벨업 버그: 카드 목록(UnitCatalog)의 새 유닛(척후병 · 암살자 · 검투사 · 고블린 · 해골 …)이 여기 없어서
--   레벨업 · 레벨 능력치 · 진행 저장이 모두 안 됐음 → 기본 유닛(base)의 레벨당 성장치를 이어받아 함께 등록
do
    local known = {}
    for _, ud in ipairs(HeroInv.UNIT_DEFS) do known[ud.id] = ud end
    for _, ud in ipairs(HeroInv.EXTRA_UNITS) do known[ud.id] = ud end
    for _, c in ipairs(UnitCatalog.LIST) do
        if not known[c.id] then
            local b = known[c.base] or known.Knight
            local ne = { id = c.id, name = c.name or c.id, role = c.kind or "유닛", color = b.color,
                hpPctPerLv = b.hpPctPerLv, atkPerLv = b.atkPerLv, defPerLv = b.defPerLv }
            table.insert(HeroInv.EXTRA_UNITS, ne)
            known[c.id] = ne
        end
    end
end

HeroInv.UNIT_BY_ID = {}
for _, ud in ipairs(HeroInv.UNIT_DEFS) do
    HeroInv.UNIT_BY_ID[ud.id] = ud
end
for _, ud in ipairs(HeroInv.EXTRA_UNITS) do
    HeroInv.UNIT_BY_ID[ud.id] = ud
end
-- 상자에서 카드가 나오는 유닛: Account.ownedUnits (군대 화면이 보유 유닛 id 목록을 채움)

-- v0.38.2 보상 카드(상자 · 전투 승리/패배 팩)에 나올 수 있는 유닛 = 컬렉션 카드(UnitCatalog · 에셋 그림 있음) 중 가진 것.
--   그리폰 · 하늘기사단장 · 투석기 · 영웅 · 영웅 연계 유닛처럼 에셋에 없는 옛 유닛은 나오지 않음.
--   돌려주는 칸: { id, name(컬렉션과 같은 이름), role, color }
function HeroInv.rewardPool(Account)
    local function entry(id)
        local ud = HeroInv.UNIT_BY_ID[id]
        local spec = HeroRoster.HEROES.human.units[id]
        return { id = id, name = (spec and spec.name) or (ud and ud.name) or id, role = (ud and ud.role) or "유닛",
                 color = (ud and ud.color) or { 0.62, 0.78, 1.0 } }
    end
    local pool, seen = {}, {}
    for _, uid in ipairs(Account.ownedUnits or {}) do
        if UnitCatalog.get(uid) and not seen[uid] then seen[uid] = true; table.insert(pool, entry(uid)) end
    end
    if #pool < 2 then
        pool = {}
        for _, c in ipairs(UnitCatalog.LIST) do
            if c.race == "human" then table.insert(pool, entry(c.id)) end
        end
    end
    for _, e in ipairs(pool) do
        Account.unitProgress[e.id] = Account.unitProgress[e.id] or { level = 1, cards = 0 }
    end
    return pool
end

local function isInside(px, py, rx, ry, rw, rh)
    return px >= rx and px <= rx + rw and py >= ry and py <= ry + rh
end

local function setToast(msg, col, sec)
    HeroInv.toastMsg = msg
    HeroInv.toastColor = col or { 0.85, 0.97, 0.92 }
    HeroInv.toastTimer = sec or 2.6
end

function HeroInv.createItem(kind, rarityKey, level)
    local meta = HeroInv.KIND_META[kind] or HeroInv.KIND_META.t_atk
    local rKey = HeroInv.RARITY[rarityKey] and rarityKey or "common"
    local rIdx = HeroInv.RARITY[rKey].order
    HeroInv.nextItemUid = HeroInv.nextItemUid + 1
    return {
        uid = HeroInv.nextItemUid,
        kind = kind,
        rarity = rKey,
        name = meta.names[1],
        level = level or 1
    }
end

function HeroInv.getItemStatValue(item)
    if not item then return 0 end
    local meta = HeroInv.KIND_META[item.kind]
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    if not meta then return 0 end
    local raw = (meta.baseVal + (item.level - 1) * meta.perLv) * rar.mult
    if item.synth then raw = raw * HeroInv.SYNTH_BONUS end   -- v0.20.2 합성 부적: 효과 +10%
    if meta.statKey == "cdReduce" then
        return math.floor(raw * 10 + 0.5) / 10
    end
    return math.floor(raw + 0.5)
end

-- v0.20.2 강화: +5부터 실패하면 부적이 깨져 1단계 내려감
HeroInv.SYNTH_BONUS = 1.10
HeroInv.BREAK_FROM = 5
HeroInv.BREAK_CHANCE = { [5] = 15, [6] = 22, [7] = 30, [8] = 38, [9] = 45 }   -- 현재 단계 → 실패(깨짐) 확률 %
function HeroInv.breakChance(item)
    if not item or item.level < HeroInv.BREAK_FROM then return 0 end
    return HeroInv.BREAK_CHANCE[item.level] or 45
end
-- v0.20.2 합성: 같은 종류 · 같은 등급 부적 3개 → 한 등급 위 1개 (강화 단계는 셋 중 가장 높은 것 유지, 효과 +10%)
HeroInv.SYNTH_NEED = 3
function HeroInv.synthCost(item)
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    return 150 * rar.order
end
function HeroInv.nextRarity(rKey)
    for i, k in ipairs(HeroInv.RARITY_ORDER) do
        if k == rKey then return HeroInv.RARITY_ORDER[i + 1] end
    end
    return nil
end
-- 가방에서 함께 쓸 재료 (선택한 것 제외, 낮은 강화 단계부터)
function HeroInv.synthMaterials(Account, bagIdx)
    local item = Account.inventory[bagIdx]
    if not item then return {} end
    local list = {}
    for i, it in ipairs(Account.inventory) do
        if i ~= bagIdx and it.kind == item.kind and it.rarity == item.rarity then table.insert(list, i) end
    end
    table.sort(list, function(a, b) return Account.inventory[a].level < Account.inventory[b].level end)
    local out = {}
    for i = 1, math.min(#list, HeroInv.SYNTH_NEED - 1) do out[#out + 1] = list[i] end
    return out
end
function HeroInv.canSynth(Account, bagIdx)
    local item = Account.inventory[bagIdx]
    if not item or not HeroInv.nextRarity(item.rarity) then return false end
    return #HeroInv.synthMaterials(Account, bagIdx) >= HeroInv.SYNTH_NEED - 1
end
function HeroInv.synthSelected(Account)
    local bagIdx = HeroInv.selectedBagIndex
    local item = bagIdx and Account.inventory[bagIdx]
    if not item then return false end
    local ni = HeroInv.fuseItem(Account, item)
    if not ni then return false end
    HeroInv.selectedBagIndex = nil
    for i, it in ipairs(Account.inventory) do
        if it == ni then HeroInv.selectedBagIndex = i end
    end
    HeroInv.synthFx = { t = love.timer.getTime(), rarity = ni.rarity }
    return true
end

-- v0.24.0 대장간: 같은 부적인지 (uid 우선)
local function sameItem(a, b)
    if a == nil or b == nil then return false end
    if a.uid ~= nil and b.uid ~= nil then return a.uid == b.uid end
    return a == b
end
HeroInv.sameItem = sameItem
-- v0.24.0 장착 칸 key (없으면 nil) · 가방 번호 (없으면 nil)
function HeroInv.equippedSlotOf(Account, item)
    for _, sd in ipairs(HeroInv.SLOT_DEFS) do
        if sameItem(Account.equipped[sd.key], item) then return sd.key end
    end
    return nil
end
function HeroInv.bagIndexOf(Account, item)
    for i, it in ipairs(Account.inventory or {}) do
        if sameItem(it, item) then return i end
    end
    return nil
end
-- v0.24.0 합성 재료 (가방에서만 · 같은 종류 · 같은 등급 · 낮은 강화 단계부터 · 자기 자신 제외)
function HeroInv.fuseMaterialsFor(Account, item)
    local list = {}
    if not item then return list end
    for i, it in ipairs(Account.inventory or {}) do
        if not sameItem(it, item) and it.kind == item.kind and it.rarity == item.rarity then table.insert(list, i) end
    end
    table.sort(list, function(a, b) return Account.inventory[a].level < Account.inventory[b].level end)
    local out = {}
    for i = 1, math.min(#list, HeroInv.SYNTH_NEED - 1) do out[#out + 1] = list[i] end
    return out
end
-- 같은 부적 개수 (자기 포함 · 가방 재료만 셈)
function HeroInv.fuseCopies(Account, item)
    if not item then return 0 end
    local n = 1
    for _, it in ipairs(Account.inventory or {}) do
        if not sameItem(it, item) and it.kind == item.kind and it.rarity == item.rarity then n = n + 1 end
    end
    return n
end
-- v0.24.0 합성 (v0.20.2 규칙 그대로: 3개 → 한 등급 위 1개 · 강화 단계는 셋 중 최고 · 효과 +10%)
--   장착 중인 부적을 고르면 결과도 그 칸에 장착. 반환: 새 부적 | nil
function HeroInv.fuseItem(Account, item)
    if not item then return nil end
    local nr = HeroInv.nextRarity(item.rarity)
    if not nr then setToast("신화 부적은 더 합성할 수 없어요.", { 1.0, 0.85, 0.35 }, 2.2); return nil end
    local mats = HeroInv.fuseMaterialsFor(Account, item)
    if #mats < HeroInv.SYNTH_NEED - 1 then
        setToast("같은 종류 · 같은 등급 부적이 " .. HeroInv.SYNTH_NEED .. "개 필요해요. (지금 " .. (#mats + 1) .. "개)", { 1.0, 0.6, 0.45 }, 2.4)
        return nil
    end
    local cost = HeroInv.synthCost(item)
    if (Account.gold or 0) < cost then setToast("골드가 부족합니다! (필요: " .. cost .. "G)", { 0.94, 0.41, 0.40 }, 2.4); return nil end
    Account.gold = Account.gold - cost
    local lv = item.level
    local slotKey = HeroInv.equippedSlotOf(Account, item)
    local idxs = {}
    if not slotKey then
        local bi = HeroInv.bagIndexOf(Account, item)
        if bi then idxs[#idxs + 1] = bi end
    end
    for _, mi in ipairs(mats) do
        idxs[#idxs + 1] = mi
        if Account.inventory[mi].level > lv then lv = Account.inventory[mi].level end
    end
    table.sort(idxs, function(a, b) return a > b end)
    for _, ri in ipairs(idxs) do table.remove(Account.inventory, ri) end
    local ni = HeroInv.createItem(item.kind, nr, lv)
    ni.synth = true
    if slotKey then
        Account.equipped[slotKey] = ni
    else
        table.insert(Account.inventory, ni)
    end
    setToast("합성 성공! [" .. HeroInv.RARITY[nr].label .. "] " .. ni.name .. " +" .. lv .. " (효과 +10%)", HeroInv.RARITY[nr].color, 2.8)
    return ni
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
    -- v0.18: 부적만 남김 (예전 장비는 골드로 바꿔 줌 · 예전 부적은 공격 부적으로)
    if not Account.talismanV18 then
        Account.talismanV18 = true
        local refund = 0
        local keep = {}
        local function conv(it)
            if not it then return nil end
            if HeroInv.KIND_META[it.kind] then return it end
            if it.kind == "talisman" then
                it.kind = "t_atk"
                local rIdx = (it.rarity == "rare") and 2 or (it.rarity == "epic") and 3 or (it.rarity == "legendary") and 4 or 1
                it.name = HeroInv.KIND_META.t_atk.names[rIdx]
                return it
            end
            local rar = HeroInv.RARITY[it.rarity] or HeroInv.RARITY.common
            refund = refund + rar.sell + ((it.level or 1) - 1) * 25
            return nil
        end
        local eq = Account.equipped or {}
        local newEq = {}
        local slots = { "talisman1", "talisman2", "talisman3" }
        for _, k in ipairs(slots) do
            local it = conv(eq[k])
            if it then newEq[k] = it end
        end
        for k, it in pairs(eq) do
            if k ~= "talisman1" and k ~= "talisman2" and k ~= "talisman3" then
                local c = conv(it)
                if c then table.insert(keep, c) end
            end
        end
        for _, it in ipairs(Account.inventory or {}) do
            local c = conv(it)
            if c then table.insert(keep, c) end
        end
        Account.equipped = newEq
        Account.inventory = keep
        if refund > 0 then
            Account.gold = (Account.gold or 0) + refund
            HeroInv.migrateMsg = "장비가 부적 3칸으로 바뀌었어요! 예전 장비는 +" .. refund .. "G로 바꿔 드렸어요."
        end
    end
    -- v0.20: 등급 5단계 (예전 영웅 → 유니크, 전설 → 신화)
    if not Account.talismanV20 then
        Account.talismanV20 = true
        local function fix(it)
            if not it then return end
            if it.rarity == "epic" then it.rarity = "unique"
            elseif it.rarity == "legendary" then it.rarity = "mythic" end
            local meta = HeroInv.KIND_META[it.kind]
            if meta then it.name = meta.names[1] end
        end
        for _, k in ipairs({ "talisman1", "talisman2", "talisman3" }) do fix(Account.equipped[k]) end
        for _, it in ipairs(Account.inventory or {}) do fix(it) end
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
        Account.equipped.talisman1 = HeroInv.createItem("t_atk", "common", 1)
        table.insert(Account.inventory, HeroInv.createItem("t_hp", "common", 1))
        table.insert(Account.inventory, HeroInv.createItem("t_crit", "rare", 1))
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
        armyDef = 0,
        critChance = 0,
        critDmgPct = 0, meleeAtkPct = 0, meleeHpPct = 0, rangedRangePct = 0, archerAtkPct = 0, mageAtkPct = 0,
        airHpPct = 0, healPct = 0, siegeAtkPct = 0, mineGold = 0, startGold = 0, bldHpPct = 0, towerAtkPct = 0,
        buildDiscount = 0, killGold = 0, lifestealPct = 0, reflectPct = 0, petBoostPct = 0, prodSpeedPct = 0,
        unitSpeedPct = 0, workerSpeedPct = 0, allPct = 0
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
    b.armyAtkPct = b.armyAtkPct + b.allPct
    b.armyHpPct = b.armyHpPct + b.allPct
    Account.petBoostCache = b.petBoostPct
    return b
end

-- v0.20: 유닛 업그레이드 스킬 (유닛마다 10개 · 짝수 레벨에 하나씩 · 레벨 상한 20)
--   공통 4개: Lv2 생산 · Lv6 공격 · Lv10 체력 · Lv14 방어 / 유닛 전용 6개: Lv4 · 8 · 12 · 16 · 18 · 20
HeroInv.MAX_UNIT_LEVEL = 20
HeroInv.UNIT_PERKS = {}
local COMMON_PERKS = {
    { lv = 2,  key = "prod", val = 10, name = "생산", desc = "생산 속도 +10%" },
    { lv = 6,  key = "atk",  val = 12, name = "힘",   desc = "공격 피해 +12%" },
    { lv = 10, key = "hp",   val = 15, name = "체력", desc = "HP +15%" },
    { lv = 14, key = "def",  val = 3,  name = "방어", desc = "방어 +3" }
}
local SPECIAL_PERKS = {
    Knight = {
        { lv = 4, key = "block", val = 0.1, name = "방패 막기", desc = "받는 피해 절반 막기 확률 +10%" },
        { lv = 8, key = "regen", val = 2, name = "재생", desc = "초당 체력 2 회복" },
        { lv = 12, key = "reflect", val = 0.15, name = "가시 방패", desc = "받은 근접 피해 15% 반사" },
        { lv = 16, key = "def", val = 4, name = "강철 갑옷", desc = "방어 +4" },
        { lv = 18, key = "block", val = 0.1, name = "철벽", desc = "방패 막기 확률 +10%" },
        { lv = 20, key = "laststand", val = 1, name = "불굴", desc = "한 번 죽을 때 체력 1로 버팀" },
    },
    Swordsman = {
        { lv = 4, key = "crit", val = 0.1, name = "날카로운 검", desc = "치명타 확률 +10%" },
        { lv = 8, key = "block", val = 0.08, name = "검 막기", desc = "받는 피해 절반 막기 +8%" },
        { lv = 12, key = "crit", val = 0.1, name = "급소 베기", desc = "치명타 확률 +10%" },
        { lv = 16, key = "aspd", val = 0.1, name = "연속 베기", desc = "공격 속도 +10%" },
        { lv = 18, key = "lifesteal", val = 0.08, name = "생명 흡수", desc = "준 피해 8% 회복" },
        { lv = 20, key = "laststand", val = 1, name = "검성의 의지", desc = "한 번 죽을 때 체력 1로 버팀" },
    },
    Berserker = {
        { lv = 4, key = "lifesteal", val = 0.08, name = "피의 갈증", desc = "준 피해 8% 회복" },
        { lv = 8, key = "aspd", val = 0.1, name = "광란", desc = "공격 속도 +10%" },
        { lv = 12, key = "speed", val = 0.1, name = "돌진 본능", desc = "이동 속도 +10%" },
        { lv = 16, key = "lifesteal", val = 0.07, name = "피의 축제", desc = "흡혈 +7%" },
        { lv = 18, key = "crit", val = 0.15, name = "분노의 일격", desc = "치명타 확률 +15%" },
        { lv = 20, key = "laststand", val = 1, name = "죽지 않는 전사", desc = "한 번 죽을 때 체력 1로 버팀" },
    },
    Lancer = {
        { lv = 4, key = "area", val = 1, name = "관통 창", desc = "뒤의 적 1명 함께 찌르기" },
        { lv = 8, key = "stun", val = 0.1, name = "창대 치기", desc = "10% 확률로 잠깐 기절" },
        { lv = 12, key = "range", val = 0.1, name = "긴 창", desc = "사거리 +10%" },
        { lv = 16, key = "crit", val = 0.1, name = "정확한 찌르기", desc = "치명타 확률 +10%" },
        { lv = 18, key = "aspd", val = 0.1, name = "빠른 창술", desc = "공격 속도 +10%" },
        { lv = 20, key = "area", val = 1, name = "창의 벽", desc = "뒤의 적 1명 더 찌르기" },
    },
    Horseman = {
        { lv = 4, key = "charge", val = 2.0, name = "기병 돌격", desc = "5초마다 다음 공격 피해 2배" },
        { lv = 8, key = "speed", val = 0.15, name = "준마", desc = "이동 속도 +15%" },
        { lv = 12, key = "stun", val = 0.15, name = "짓밟기", desc = "15% 확률로 잠깐 기절" },
        { lv = 16, key = "charge", val = 2.5, name = "강습", desc = "돌격 피해 2.5배" },
        { lv = 18, key = "area", val = 1, name = "휩쓸기", desc = "1명 더 동시 공격" },
        { lv = 20, key = "charge", val = 3.5, name = "질풍 기병대", desc = "돌격 피해 3.5배" },
    },
    Archer = {
        { lv = 4, key = "range", val = 0.1, name = "긴 활", desc = "사거리 +10%" },
        { lv = 8, key = "crit", val = 0.1, name = "명사수", desc = "치명타 확률 +10%" },
        { lv = 12, key = "air", val = 0.3, name = "대공 사격", desc = "공중 유닛 피해 +30%" },
        { lv = 16, key = "aspd", val = 0.12, name = "속사", desc = "공격 속도 +12%" },
        { lv = 18, key = "area", val = 1, name = "2연발", desc = "1명 더 동시 공격" },
        { lv = 20, key = "area", val = 1, name = "화살비", desc = "1명 더 동시 공격" },
    },
    Mage = {
        { lv = 4, key = "area", val = 1, name = "확산 마법", desc = "1명 더 동시 공격" },
        { lv = 8, key = "aspd", val = 0.1, name = "빠른 영창", desc = "공격 속도 +10%" },
        { lv = 12, key = "crit", val = 0.1, name = "마력 폭주", desc = "치명타 확률 +10%" },
        { lv = 16, key = "range", val = 0.1, name = "원거리 마법", desc = "사거리 +10%" },
        { lv = 18, key = "area", val = 1, name = "연쇄 마법", desc = "1명 더 동시 공격" },
        { lv = 20, key = "crit", val = 0.2, name = "대마법", desc = "치명타 확률 +20%" },
    },
    Special1 = {
        { lv = 4, key = "heal", val = 0.2, name = "치유 강화", desc = "치유량 +20%" },
        { lv = 8, key = "area", val = 1, name = "광역 치유", desc = "1명 더 치유" },
        { lv = 12, key = "range", val = 0.15, name = "넓은 기도", desc = "치유 거리 +15%" },
        { lv = 16, key = "heal", val = 0.2, name = "축복", desc = "치유량 +20%" },
        { lv = 18, key = "regen", val = 3, name = "자기 치유", desc = "초당 체력 3 회복" },
        { lv = 20, key = "area", val = 2, name = "성스러운 빛", desc = "2명 더 치유" },
    },
    Special2 = {
        { lv = 4, key = "bld", val = 0.25, name = "공성 탄", desc = "건물 피해 +25%" },
        { lv = 8, key = "range", val = 0.1, name = "장거리 투석", desc = "사거리 +10%" },
        { lv = 12, key = "stun", val = 0.1, name = "충격탄", desc = "10% 확률로 잠깐 기절" },
        { lv = 16, key = "bld", val = 0.25, name = "성벽 파괴", desc = "건물 피해 +25%" },
        { lv = 18, key = "area", val = 1, name = "파편 탄", desc = "1명 더 동시 공격" },
        { lv = 20, key = "burn", val = 8, name = "화염탄", desc = "맞은 적 불태우기" },
    },
    Griffin = {
        { lv = 4, key = "speed", val = 0.1, name = "빠른 날개", desc = "이동 속도 +10%" },
        { lv = 8, key = "crit", val = 0.1, name = "날카로운 발톱", desc = "치명타 확률 +10%" },
        { lv = 12, key = "lifesteal", val = 0.08, name = "사냥 본능", desc = "준 피해 8% 회복" },
        { lv = 16, key = "aspd", val = 0.1, name = "연속 할퀴기", desc = "공격 속도 +10%" },
        { lv = 18, key = "area", val = 1, name = "회오리 발톱", desc = "1명 더 동시 공격" },
        { lv = 20, key = "crit", val = 0.15, name = "하늘의 포식자", desc = "치명타 확률 +15%" },
    },
    SkyKnight = {
        { lv = 4, key = "area", val = 1, name = "충격파", desc = "1명 더 동시 공격" },
        { lv = 8, key = "stun", val = 0.1, name = "낙하 창", desc = "10% 확률로 잠깐 기절" },
        { lv = 12, key = "crit", val = 0.1, name = "기사의 일격", desc = "치명타 확률 +10%" },
        { lv = 16, key = "aspd", val = 0.1, name = "연속 강하", desc = "공격 속도 +10%" },
        { lv = 18, key = "lifesteal", val = 0.1, name = "천공의 가호", desc = "준 피해 10% 회복" },
        { lv = 20, key = "area", val = 1, name = "하늘의 심판", desc = "1명 더 동시 공격" },
    },
}
for uid, list in pairs(SPECIAL_PERKS) do
    local all = {}
    for _, p in ipairs(COMMON_PERKS) do table.insert(all, p) end
    for _, p in ipairs(list) do table.insert(all, p) end
    table.sort(all, function(a, b) return a.lv < b.lv end)
    HeroInv.UNIT_PERKS[uid] = all
end
HeroInv.PERKS = COMMON_PERKS
-- v0.24.0 영웅 전용 유닛: 따르는 기본 유닛과 같은 레벨 스킬
for _, e in ipairs(HeroRoster.EXCLUSIVE) do
    HeroInv.UNIT_PERKS[e.id] = HeroInv.UNIT_PERKS[e.base]
end
function HeroInv.perksFor(unitType)
    local l = HeroInv.UNIT_PERKS[unitType]
    if l then return l end
    return COMMON_PERKS
end

-- 레벨까지 열린 스킬 합계 (전투에서 사용 · 적 AI도 같은 표 사용)
function HeroInv.perkTotals(unitType, lv)
    local t = { prod = 0, atk = 0, hp = 0, def = 0, block = 0, regen = 0, reflect = 0, crit = 0, aspd = 0, lifesteal = 0,
                speed = 0, area = 0, stun = 0, range = 0, charge = 0, air = 0, heal = 0, bld = 0, burn = 0, laststand = 0 }
    for _, p in ipairs(HeroInv.perksFor(unitType)) do
        if lv >= p.lv then
            if p.key == "charge" then t.charge = math.max(t.charge, p.val)
            else t[p.key] = t[p.key] + p.val end
        end
    end
    return t
end

function HeroInv.getUnitBonuses(Account, unitType)
    HeroInv.init(Account)
    local ud = HeroInv.UNIT_BY_ID[unitType]
    local prog = Account.unitProgress and Account.unitProgress[unitType]
    local lv = (prog and prog.level) or 1
    if unitType == "King" then lv = Account.heroLevel or 1 end   -- v0.18: 영웅(전장의 왕 유닛) = 영웅 레벨
    lv = math.min(HeroInv.MAX_UNIT_LEVEL, lv)
    local hb = HeroInv.getHeroBonuses(Account)
    local extraLv = lv - 1
    local hpPct = extraLv * (ud and ud.hpPctPerLv or 7) + hb.armyHpPct
    local atkBonus = extraLv * (ud and ud.atkPerLv or 2)
    local defBonus = extraLv * (ud and ud.defPerLv or 0) + hb.armyDef
    local pt = HeroInv.perkTotals(unitType, lv)
    hpPct = hpPct + pt.hp
    -- v0.43.0 전직 등급 배율 (희귀 +15% · 영웅 +30% · 전설 +45%)
    local gm = 1
    if unitType ~= "King" then gm = CardGrade.statMult(CardGrade.of(Account, unitType)) end
    return {
        level = lv,
        grade = CardGrade.of(Account, unitType),
        hpMult = (1.0 + hpPct / 100) * gm,
        atkMult = (1.0 + hb.armyAtkPct / 100) * (1 + pt.atk / 100) * gm,
        atkBonus = atkBonus,
        defBonus = defBonus + pt.def,
        prodMult = 1 / (1 + pt.prod / 100),
        perks = pt
    }
end

-- v0.20.2 적군용: 영웅·부적 없이 유닛 레벨만으로 계산한 성장치
function HeroInv.levelStats(unitType, lv)
    local ud = HeroInv.UNIT_BY_ID[unitType]
    lv = math.max(1, math.min(HeroInv.MAX_UNIT_LEVEL, lv))
    local extraLv = lv - 1
    local pt = HeroInv.perkTotals(unitType, lv)
    return {
        level = lv,
        hpMult = 1.0 + (extraLv * (ud and ud.hpPctPerLv or 7) + pt.hp) / 100,
        atkMult = 1 + pt.atk / 100,
        atkBonus = extraLv * (ud and ud.atkPerLv or 2),
        defBonus = extraLv * (ud and ud.defPerLv or 0) + pt.def,
        perks = pt
    }
end

function HeroInv.grantVictoryChest(Account)
    HeroInv.init(Account)
    Account.pendingChests = (Account.pendingChests or 0) + 1
end

local function rollRarity(stage)
    local st = stage or 1
    local r = math.random(1, 1000)
    local myth = math.min(40, 12 + st * 2)          -- 1.2% ~ 4%
    local uniq = math.min(140, 60 + st * 5)         -- 6% ~ 14%
    local epic = 170
    local rare = 280
    if r <= myth then return "mythic"
    elseif r <= myth + uniq then return "unique"
    elseif r <= myth + uniq + epic then return "epic"
    elseif r <= myth + uniq + epic + rare then return "rare"
    else return "common" end
end
HeroInv.rollRarity = rollRarity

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
    local goldReward = 160 + math.min(stage, 12) * 25 + math.random(20, 90)   -- v0.21.5 상한 (상점 상자 값 600G보다 항상 적게)
    Account.gold = (Account.gold or 0) + goldReward

    -- v0.37.0 영웅 · 부적(장비) 삭제: 영웅 카드 · 부적 보상 없음

    -- 3~4) 유닛 업그레이드 카드 2종 (기사/궁수/매지션/그랜드마스터/그리핀 중 서로 다른 2종)
    local pool = {}
    pool = HeroInv.rewardPool(Account)   -- v0.38.2 에셋 카드만
    local uIdx1 = math.random(1, #pool)
    local uIdx2 = math.random(1, #pool - 1)
    if uIdx2 >= uIdx1 then uIdx2 = uIdx2 + 1 end
    local ud1, ud2 = pool[uIdx1], pool[uIdx2]
    local uCnt1 = math.random(3, 6)
    local uCnt2 = math.random(3, 6)
    Account.unitProgress[ud1.id] = Account.unitProgress[ud1.id] or { level = 1, cards = 0 }
    Account.unitProgress[ud2.id] = Account.unitProgress[ud2.id] or { level = 1, cards = 0 }
    Account.unitProgress[ud1.id].cards = Account.unitProgress[ud1.id].cards + uCnt1
    Account.unitProgress[ud2.id].cards = Account.unitProgress[ud2.id].cards + uCnt2


    HeroInv.lastOpenedRewards = {
        { tag = "보상 1 · 골드",      title = "+" .. goldReward .. "G",               desc = "유닛 강화 재화",                    color = { 1.00, 0.84, 0.33 } },
        { tag = "보상 2\n유닛 카드", title = ud1.name .. " +" .. uCnt1 .. "장",      desc = ud1.role .. " 레벨업 카드",          color = ud1.color, unitId = ud1.id },
        { tag = "보상 3\n유닛 카드", title = ud2.name .. " +" .. uCnt2 .. "장",      desc = ud2.role .. " 레벨업 카드",          color = ud2.color, unitId = ud2.id }
    }
    HeroInv.chestAnimTimer = 0.65
    if Account.stats then
        Account.stats.chestsOpened = (Account.stats.chestsOpened or 0) + 1
        Account.dailyStats = Account.dailyStats or {}
        Account.dailyStats.chestsOpened = (Account.dailyStats.chestsOpened or 0) + 1
    end
    setToast("승리 보상 상자 개봉! 3가지 보상을 모두 획득했습니다.", { 1.0, 0.92, 0.42 }, 3.2)
    return HeroInv.lastOpenedRewards
end

function HeroInv.openScreen(tabName, Account)
    if Account then HeroInv.init(Account) end
    HeroInv.open = true
    HeroInv.activeTab = "chest"   -- v0.37.0 영웅 · 부적 · 대장간 삭제: 보상 상자만
    HeroInv.forgeAnim = nil   -- v0.24.0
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
    HeroInv.updateForgeAnim(dt)   -- v0.24.0
end

HeroInv.bagSort = "rarity"   -- v0.20 가방 정렬: "rarity" 등급 순 | "kind" 종류 순
local KIND_IDX = {}
for i2, k in ipairs(HeroInv.KIND_ORDER) do KIND_IDX[k] = i2 end
local function getFilteredBag(Account)
    local out = {}
    for idx, item in ipairs(Account.inventory or {}) do
        local meta = HeroInv.KIND_META[item.kind]
        if meta then
            table.insert(out, { bagIdx = idx, item = item })
        end
    end
    table.sort(out, function(a, b)
        local ra = (HeroInv.RARITY[a.item.rarity] or HeroInv.RARITY.common).order
        local rb = (HeroInv.RARITY[b.item.rarity] or HeroInv.RARITY.common).order
        local ka, kb = KIND_IDX[a.item.kind] or 99, KIND_IDX[b.item.kind] or 99
        if HeroInv.bagSort == "kind" then
            if ka ~= kb then return ka < kb end
            if ra ~= rb then return ra > rb end
        else
            if ra ~= rb then return ra > rb end
            if ka ~= kb then return ka < kb end
        end
        if a.item.level ~= b.item.level then return a.item.level > b.item.level end
        return a.bagIdx < b.bagIdx
    end)
    return out
end

local function findTargetSlotForItem(Account, item)
    local k = item.kind
    if HeroInv.targetSlotKey and HeroInv.SLOT_BY_KEY[HeroInv.targetSlotKey] then return HeroInv.targetSlotKey end
    if not Account.equipped.talisman1 then return "talisman1" end
    if not Account.equipped.talisman2 then return "talisman2" end
    if not Account.equipped.talisman3 then return "talisman3" end
    return "talisman1"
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

-- v0.24.0 테스트용 강제 결과 ("success" | "fail" | nil) · 깨짐 확률이 0%인 단계는 항상 성공 (예전 규칙 그대로)
HeroInv.forceRoll = nil
-- v0.24.0 부적 강화 (v0.20.2 규칙 그대로: +5부터 실패하면 1단계 내려감). 반환: "ok" | "fail" | nil(조건 부족)
function HeroInv.enhanceItem(Account, item)
    if not item then return nil end
    if item.level >= HeroInv.MAX_ITEM_LEVEL then
        setToast("이미 최대 강화 단계(+" .. HeroInv.MAX_ITEM_LEVEL .. ")에 도달한 부적입니다.", { 1.0, 0.85, 0.35 }, 2.4)
        return nil
    end
    local cost = HeroInv.getItemUpgradeCost(item)
    if (Account.gold or 0) < cost then
        setToast("골드가 부족합니다! (필요: " .. cost .. "G)", { 1.0, 0.45, 0.45 }, 2.4)
        return nil
    end
    Account.gold = Account.gold - cost
    local bc = HeroInv.breakChance(item)
    local broke = false
    if bc > 0 then
        if HeroInv.forceRoll == "fail" then broke = true
        elseif HeroInv.forceRoll == "success" then broke = false
        else broke = math.random(1, 100) <= bc end
    end
    if broke then
        item.level = math.max(1, item.level - 1)
        setToast("[" .. item.name .. "] 강화 실패! 부적이 깨져 +" .. item.level .. "(으)로 내려갔어요. (-" .. cost .. "G)", { 1.0, 0.45, 0.40 }, 2.8)
        return "fail"
    end
    item.level = item.level + 1
    if Account.stats then
        Account.stats.equipUpgrades = (Account.stats.equipUpgrades or 0) + 1
        Account.dailyStats = Account.dailyStats or {}
        Account.dailyStats.equipUpgrades = (Account.dailyStats.equipUpgrades or 0) + 1
    end
    setToast("[" .. item.name .. "] +" .. item.level .. " 강화 성공! (-" .. cost .. "G)", { 1.0, 0.90, 0.35 }, 2.5)
    return "ok"
end

function HeroInv.upgradeSelectedItem(Account)
    local item = nil
    if HeroInv.selectedSlotKey then
        item = Account.equipped[HeroInv.selectedSlotKey]
    elseif HeroInv.selectedBagIndex then
        item = Account.inventory[HeroInv.selectedBagIndex]
    end
    if not item then return false end
    local r = HeroInv.enhanceItem(Account, item)
    if r == "fail" then HeroInv.breakFx = { t = love.timer.getTime() } end
    return r == "ok"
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
    if Account.unitProgress and Account.unitProgress.King then Account.unitProgress.King.level = Account.heroLevel end
    setToast("영웅 레벨업! Lv." .. Account.heroLevel .. " 달성 (광역 피해·반경·아군 버프 상승!)", { 0.45, 1.0, 0.72 }, 3.0)
    return true
end

function HeroInv.levelUpUnit(Account, unitId)
    HeroInv.init(Account)
    local prog = Account.unitProgress and Account.unitProgress[unitId]
    local ud = HeroInv.UNIT_BY_ID[unitId]
    if not prog or not ud then return false end
    if prog.level >= HeroInv.MAX_UNIT_LEVEL then
        setToast(ud.name .. " 이미 최대 레벨(Lv." .. HeroInv.MAX_UNIT_LEVEL .. ")입니다!", { 1.0, 0.85, 0.35 }, 2.4)
        return false
    end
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
    local newPerk = nil
    for _, pk in ipairs(HeroInv.perksFor(unitId)) do if pk.lv == prog.level then newPerk = pk end end
    if newPerk then
        setToast(ud.name .. " Lv." .. prog.level .. "! 새 스킬 [" .. newPerk.name .. "] " .. newPerk.desc, ud.color, 3.0)
    else
        setToast(ud.name .. " Lv." .. prog.level .. " 강화 성공! 전장 능력치가 영구 상승합니다.", ud.color, 2.8)
    end
    return true
end

-- === UI 렌더링 ===

-- ───────── v0.18 영웅 · 부적 탭 (화면 좌표로 바로 그림) ─────────
HeroInv.statIc = nil
local function statIcons()
    if not HeroInv.statIc then
        HeroInv.statIc = {}
        for _, n in ipairs({ "atk", "hp", "def", "time" }) do
            local path = "art/ui/st_" .. n .. ".png"
            if love.filesystem.getInfo(path) then
                local ok, im = pcall(love.graphics.newImage, path)
                if ok then im:setFilter("linear", "linear"); HeroInv.statIc[n] = im end
            end
        end
    end
    return HeroInv.statIc
end

local function fmtNum(v)
    if math.floor(v) == v then return tostring(math.floor(v)) end
    return string.format("%.1f", v)
end

-- 능력치 한 칸: 아이콘(선택) · 이름 · 값 · 초록 보너스
local function statCell(x, y, w, label, value, bonus, ic, col)
    love.graphics.setColor(0.11, 0.11, 0.19, 0.78)
    love.graphics.rectangle("fill", x, y, w, 30, 8)
    local tx = x + 8
    local icons = statIcons()
    if ic and icons[ic] then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(icons[ic], x + 3, y + 1, 0, 28 / icons[ic]:getWidth(), 28 / icons[ic]:getHeight())
        tx = x + 34
    end
    local fh = love.graphics.getFont():getHeight()
    local ty = y + 15 - fh * 0.92 / 2
    LobbyUI.text(label, tx, ty, w - (tx - x), "left", 0.92, col or { 0.99, 0.91, 0.62 })
    local vtxt = tostring(value)
    local f = love.graphics.getFont()
    local bw = 0
    if bonus ~= nil and bonus ~= "" then bw = f:getWidth(bonus) * 0.85 + 6 end
    LobbyUI.text(vtxt, x, ty, w - 8 - bw, "right", 0.92, { 1, 1, 1 })
    if bw > 0 then
        LobbyUI.text(bonus, x, ty + 1, w - 6, "right", 0.85, { 0.45, 1, 0.5 })
    end
end

local function sectionHead(txt, x, y, w)
    love.graphics.setColor(0.99, 0.82, 0.35, 0.9)
    love.graphics.rectangle("fill", x, y + 13, 6, 6, 2)
    LobbyUI.text(txt, x + 12, y + 2, w, "left", 1.0, { 1, 0.86, 0.45 })
end

-- 부적 그림 (v0.20: Higgsfield 아이콘 + 등급 테두리, 신화는 무지개빛)
HeroInv.talImgs = {}
local function talImg(kind)
    local im = HeroInv.talImgs[kind]
    if im == nil then
        im = false
        local path = "art/talismans/" .. kind .. ".png"
        if love.filesystem.getInfo(path) then
            local ok, i2 = pcall(love.graphics.newImage, path)
            if ok then i2:setFilter("linear", "linear"); im = i2 end
        end
        HeroInv.talImgs[kind] = im
    end
    if im then return im end
    return nil
end
local function drawTalismanIcon(item, cx, cy, r)
    local meta = HeroInv.KIND_META[item.kind]
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    local t = love.timer.getTime()
    local col = rar.color
    if item.rarity == "mythic" then
        local h = (t * 0.6) % 1
        col = { 0.6 + 0.4 * math.sin(h * 6.28), 0.6 + 0.4 * math.sin(h * 6.28 + 2.1), 0.6 + 0.4 * math.sin(h * 6.28 + 4.2) }
        love.graphics.setColor(0.98, 0.70, 0.22, 0.25 + 0.15 * math.sin(t * 4))
        love.graphics.circle("fill", cx, cy, r * 1.25)
    end
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", cx - r + 2, cy - r + 3, r * 2, r * 2, r * 0.35)
    love.graphics.setColor(rar.bg[1], rar.bg[2], rar.bg[3])
    love.graphics.rectangle("fill", cx - r, cy - r, r * 2, r * 2, r * 0.35)
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.setLineWidth(math.max(2, r * 0.12))
    love.graphics.rectangle("line", cx - r, cy - r, r * 2, r * 2, r * 0.35)
    love.graphics.setLineWidth(1)
    local im = talImg(item.kind)
    if im then
        love.graphics.setColor(1, 1, 1)
        local sc = (r * 2 - 6) / im:getWidth()
        love.graphics.draw(im, cx, cy, 0, sc, sc, im:getWidth() / 2, im:getHeight() / 2)
    else
        local c = meta and meta.col or { 1, 1, 1 }
        love.graphics.setColor(c[1], c[2], c[3])
        love.graphics.circle("fill", cx, cy, r - 6)
        local fh = love.graphics.getFont():getHeight()
        local sc = r / 22
        LobbyUI.text(meta and meta.mark or "?", cx - r, cy - fh * sc / 2, r * 2, "center", sc, { 0.2, 0.1, 0.05 })
    end
end
HeroInv.drawTalismanIcon = drawTalismanIcon

-- 영웅 능력치 계산 (전장의 영웅 유닛 + 지휘 보너스 + 스킬)
function HeroInv.heroStatBlock(Account)
    local hb = HeroInv.getHeroBonuses(Account)
    local pb = MetaSys.getPetBonuses(Account)
    local spec = HeroRoster.getSelectedHero(Account).units.King   -- v0.22 고른 영웅 기준
    local ub = HeroInv.getUnitBonuses(Account, "King")
    local hp = math.floor(spec.hp * ub.hpMult + 0.5)
    local atk = math.floor((spec.atk + ub.atkBonus) * ub.atkMult + 0.5)
    local def = spec.def + ub.defBonus
    return {
        hp = hp, hpB = hp - spec.hp, atk = atk, atkB = atk - spec.atk, def = def, defB = def - spec.def,
        range = spec.range, speed = spec.speed, aspd = spec.atkSpeed,
        armyAtk = hb.armyAtkPct + pb.armyAtkPct, armyHp = hb.armyHpPct + pb.armyHpPct, armyDef = hb.armyDef + pb.armyDef,
        aoe = 35 + hb.aoePower + pb.aoePower, aoeB = hb.aoePower + pb.aoePower,
        rad = 120 + hb.aoeRadius, radB = hb.aoeRadius,
        cd = math.max(9.0, 15.0 - hb.cdReduce - pb.cdReduce), cdB = hb.cdReduce + pb.cdReduce,
        crit = hb.critChance or 0
    }
end

-- v0.24.0 영웅 메뉴 ◀ ▶ : 보유 영웅 목록 (HeroRoster.ORDER 순서)
function HeroInv.ownedHeroList(Account)
    HeroRoster.initAccount(Account)
    local out = {}
    for _, hid in ipairs(HeroRoster.ORDER) do
        if Account.ownedHeroes[hid] == true then out[#out + 1] = hid end
    end
    return out
end
HeroInv.HERO_ARROW_L = { x = 18, y = 252, w = 66, h = 104 }
HeroInv.HERO_ARROW_R = { x = 184, y = 252, w = 66, h = 104 }
-- dir: -1 이전 · +1 다음 → 그 영웅을 출전 영웅으로 선택 (상점 · 영웅 선택과 같은 효과)
function HeroInv.cycleHero(Account, dir)
    local list = HeroInv.ownedHeroList(Account)
    if #list < 2 then return false end
    local cur = 1
    for i, hid in ipairs(list) do
        if hid == Account.selectedHeroId then cur = i end
    end
    local ni = ((cur - 1 + dir + #list) % #list) + 1   -- 음수 나머지 피함 (GDScript)
    local hid = list[ni]
    HeroRoster.selectHero(Account, hid)
    local h = HeroRoster.getHero(hid)
    setToast("출전 영웅: [" .. h.name .. "] (" .. ni .. " / " .. #list .. ")", h.color, 2.2)
    return true
end

local function drawHeroGearTab(Account, UI, Assets)
    local S = HeroInv.heroStatBlock(Account)
    -- 1) 영웅 판 (왼쪽: 스킨 모습 · 레벨업 / 오른쪽: 능력치)
    LobbyUI.panel(12, 190, 696, 470)
    local t = love.timer.getTime()
    local curH = HeroRoster.getSelectedHero(Account)   -- v0.22 고른 영웅 얼굴 · 이름
    local heroList = HeroInv.ownedHeroList(Account)
    if #heroList >= 2 then
        -- v0.24.0 보유 영웅 2명 이상: 얼굴 조금 작게 + 양옆 ◀ ▶ + "2 / 4"
        love.graphics.setColor(1.00, 0.84, 0.37, 0.14 + 0.05 * math.sin(t * 2))
        love.graphics.circle("fill", 134, 296, 92)
        LobbyUI.drawHeroFace(Account, curH.id, Account.playerColor, 62, 222, 144, nil, 1.0)
        local AL, AR = HeroInv.HERO_ARROW_L, HeroInv.HERO_ARROW_R
        LobbyUI.button(AL.x, AL.y, AL.w, AL.h, "◀", "blue", true, 1.5)
        LobbyUI.button(AR.x, AR.y, AR.w, AR.h, "▶", "blue", true, 1.5)
        local idx = 1
        for i, hid in ipairs(heroList) do
            if hid == curH.id then idx = i end
        end
        love.graphics.setColor(0.09, 0.09, 0.18, 0.85)
        love.graphics.rectangle("fill", 94, 372, 80, 32, 12)
        love.graphics.setColor(0.99, 0.82, 0.35, 0.9)
        love.graphics.setLineWidth(2); love.graphics.rectangle("line", 94, 372, 80, 32, 12); love.graphics.setLineWidth(1)
        local fh0 = love.graphics.getFont():getHeight()
        LobbyUI.text(idx .. " / " .. #heroList, 94, 388 - fh0 * 0.9 / 2, 80, "center", 0.9, { 1, 0.95, 0.7 })
    else
        love.graphics.setColor(1.00, 0.84, 0.37, 0.14 + 0.05 * math.sin(t * 2))
        love.graphics.circle("fill", 134, 318, 112)
        LobbyUI.drawHeroFace(Account, curH.id, Account.playerColor, 38, 214, 192, nil, 1.0)
    end
    local hnS = math.min(1.15, 206 / math.max(1, love.graphics.getFont():getWidth(curH.name)))
    LobbyUI.text(curH.name, 30, 414 + (1.15 - hnS) * 14, 208, "center", hnS, { curH.color[1] * 0.4 + 0.6, curH.color[2] * 0.4 + 0.6, curH.color[3] * 0.4 + 0.6 })
    LobbyUI.text("Lv." .. (Account.heroLevel or 1) .. " · " .. (curH.title or ""), 30, 454, 208, "center", 0.9, { 1, 0.95, 0.7 })
    local reqCards, reqGold = HeroInv.getHeroLevelUpCost(Account)
    local canHeroUp = (Account.heroCards or 0) >= reqCards and (Account.gold or 0) >= reqGold
    LobbyUI.icon("card", 34, 488, 34)
    LobbyUI.bar(72, 494, 164, 24, (Account.heroCards or 0) / math.max(1, reqCards), canHeroUp and { 0.35, 0.95, 0.4 } or { 0.30, 0.70, 1.0 })
    local fh = love.graphics.getFont():getHeight()
    LobbyUI.text((Account.heroCards or 0) .. " / " .. reqCards, 72, 506 - fh * 0.85 / 2, 164, "center", 0.85)
    LobbyUI.button(32, 532, 206, 62, "레벨업  " .. reqGold .. "G", "green", canHeroUp, 1.05)
    if #heroList >= 2 then
        LobbyUI.text("◀ ▶ 로 출전 영웅 바꾸기", 24, 598, 220, "center", 0.85, { 0.85, 0.80, 0.70 })
    else
        LobbyUI.text("영웅 바꾸기: 상점 → 영웅", 24, 598, 220, "center", 0.85, { 0.85, 0.80, 0.70 })
    end

    -- 오른쪽 능력치
    local x0, cw = 258, 213
    local x1 = x0 + cw + 8
    sectionHead("영웅 능력치", x0, 206, 400)
    statCell(x0, 238, cw, "체력", S.hp, (S.hpB > 0) and ("+" .. S.hpB) or "", "hp")
    statCell(x1, 238, cw, "공격", S.atk, (S.atkB > 0) and ("+" .. S.atkB) or "", "atk")
    statCell(x0, 274, cw, "방어", S.def, (S.defB > 0) and ("+" .. S.defB) or "", "def")
    statCell(x1, 274, cw, "사거리", S.range, "")
    statCell(x0, 310, cw, "이동 속도", S.speed, "")
    statCell(x1, 310, cw, "공격 간격", string.format("%.2f초", S.aspd), "", "time")

    sectionHead("지휘 · 오라", x0, 350, 400)
    statCell(x0, 382, cw, "아군 공격", "+" .. fmtNum(S.armyAtk) .. "%", "")
    statCell(x1, 382, cw, "아군 체력", "+" .. fmtNum(S.armyHp) .. "%", "")
    statCell(x0, 418, cw, "아군 방어", "+" .. fmtNum(S.armyDef), "")
    statCell(x1, 418, cw, "오라 (주변)", HeroRoster.getSelectedHero(Account).auraShort or "공격+5%", "", nil, { 1, 0.80, 0.50 })

    sectionHead("스킬 · 확률", x0, 458, 400)
    statCell(x0, 490, cw, "광역 피해", S.aoe, (S.aoeB > 0) and ("+" .. S.aoeB) or "")
    statCell(x1, 490, cw, "광역 범위", S.rad, (S.radB > 0) and ("+" .. S.radB) or "")
    statCell(x0, 526, cw, "재사용", string.format("%.1f초", S.cd), (S.cdB > 0) and string.format("-%.1f", S.cdB) or "", "time")
    statCell(x1, 526, cw, "치명타 확률", fmtNum(S.crit) .. "%", "", nil, { 1, 0.75, 0.35 })
    statCell(x0, 562, cw, "치명타 피해", "150%", "", nil, { 1, 0.75, 0.35 })
    statCell(x1, 562, cw, "영웅의 돌격", "6초 광폭화", "", nil, { 1, 0.80, 0.50 })
    LobbyUI.text("초록 = 레벨·부적·펫 보너스 · 치명타는 아군 전체 적용", x0, 598, 440, "left", 0.74, { 0.85, 0.80, 0.70 })

    -- 2) 부적 3칸
    for _, sd in ipairs(HeroInv.SLOT_DEFS) do
        local item = Account.equipped[sd.key]
        local sel = (HeroInv.selectedSlotKey == sd.key) or (HeroInv.targetSlotKey == sd.key)
        LobbyUI.panel(sd.x, sd.y, sd.w, sd.h, sel and "hi" or "dark")
        if sel then
            love.graphics.setColor(1.00, 0.91, 0.43, 0.6 + 0.3 * math.sin(t * 5))
            love.graphics.setLineWidth(3); love.graphics.rectangle("line", sd.x + 2, sd.y + 2, sd.w - 4, sd.h - 4, 14); love.graphics.setLineWidth(1)
        end
        if item then
            local meta = HeroInv.KIND_META[item.kind]
            local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
            drawTalismanIcon(item, sd.x + 50, sd.y + sd.h / 2, 30)
            -- v0.21: 칸 안에 들어가게 3줄 (효과 · 수치 · 단계/등급)
            LobbyUI.text(meta.statLabel, sd.x + 88, sd.y + 14, sd.w - 96, "left", 0.85, rar.color)
            LobbyUI.text("+" .. fmtNum(HeroInv.getItemStatValue(item)) .. meta.unit, sd.x + 88, sd.y + 42, sd.w - 96, "left", 1.0, { 0.45, 1, 0.5 })
            LobbyUI.text("+" .. item.level .. " · " .. rar.label, sd.x + 88, sd.y + 72, sd.w - 96, "left", 0.85, { 0.9, 0.9, 0.95 })
        else
            love.graphics.setColor(1, 1, 1, 0.12)
            love.graphics.circle("line", sd.x + 50, sd.y + sd.h / 2, 30)
            LobbyUI.text(sd.short, sd.x + 88, sd.y + 30, sd.w - 96, "left", 1.0, { 0.85, 0.85, 0.95 })
            LobbyUI.text("비어 있음", sd.x + 88, sd.y + 62, sd.w - 96, "left", 0.85, { 0.6, 0.6, 0.7 })
        end
    end

    -- 3) 부적 가방 (5 x 2)
    local filtered = getFilteredBag(Account)
    local perPage = HeroInv.BAG_PER_PAGE
    local maxPage = math.max(1, math.ceil(#filtered / perPage))
    HeroInv.bagPage = math.max(1, math.min(maxPage, HeroInv.bagPage))
    LobbyUI.text("부적 가방 (" .. #filtered .. ")", 24, 800, 220, "left", 1.0, { 1.00, 0.87, 0.41 })
    LobbyUI.button(236, 794, 132, 38, "등급 순", (HeroInv.bagSort == "rarity") and "gold" or "gray", true, 0.82)
    LobbyUI.button(376, 794, 132, 38, "종류 순", (HeroInv.bagSort == "kind") and "gold" or "gray", true, 0.82)
    LobbyUI.button(520, 794, 52, 38, "◀", "blue", HeroInv.bagPage > 1, 0.9)
    LobbyUI.text(HeroInv.bagPage .. "/" .. maxPage, 574, 803, 76, "center", 0.95)
    LobbyUI.button(652, 794, 52, 38, "▶", "blue", HeroInv.bagPage < maxPage, 0.9)
    local startIdx = (HeroInv.bagPage - 1) * perPage + 1
    for cell = 0, perPage - 1 do
        local cx, cy, cw, ch = bagCellRect(cell)
        local entry = filtered[startIdx + cell]
        love.graphics.setColor(0.11, 0.11, 0.19, 0.85)
        love.graphics.rectangle("fill", cx, cy, cw, ch, 14)
        if entry then
            local item = entry.item
            local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
            local sel = (HeroInv.selectedBagIndex == entry.bagIdx)
            love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3], sel and 1 or 0.7)
            love.graphics.setLineWidth(sel and 4 or 2); love.graphics.rectangle("line", cx, cy, cw, ch, 14); love.graphics.setLineWidth(1)
            -- v0.21: 큰 부적 그림 + 강화 단계 배지
            local icx, icy = cx + cw / 2, cy + 52
            drawTalismanIcon(item, icx, icy, 40)
            if item.synth then   -- 합성 표시
                love.graphics.setColor(0.98, 0.81, 0.32); love.graphics.circle("fill", cx + 16, cy + 16, 9)
                love.graphics.setColor(0.40, 0.23, 0.11); love.graphics.circle("line", cx + 16, cy + 16, 9)
            end
            love.graphics.setColor(0, 0, 0, 0.75)
            love.graphics.rectangle("fill", icx + 14, icy + 24, 46, 26, 8)
            LobbyUI.text("+" .. item.level, icx + 14, icy + 26, 46, "center", 0.9, { 1, 0.95, 0.6 })
            local meta = HeroInv.KIND_META[item.kind]
            LobbyUI.text(rar.label, cx, cy + 98, cw, "center", 0.92, rar.color)
            LobbyUI.text("+" .. fmtNum(HeroInv.getItemStatValue(item)) .. meta.unit, cx, cy + 124, cw, "center", 0.95, { 0.45, 1, 0.5 })
            LobbyUI.text(meta.statLabel, cx + 4, cy + 150, cw - 8, "center", 0.8, { 0.88, 0.88, 0.94 })
        else
            love.graphics.setColor(1, 1, 1, 0.08)
            love.graphics.rectangle("line", cx, cy, cw, ch, 14)
        end
    end

    -- 4) 선택한 부적: 장착 · 강화 · 판매
    local selItem, isEquippedSel = nil, false
    if HeroInv.selectedSlotKey then
        selItem = Account.equipped[HeroInv.selectedSlotKey]
        isEquippedSel = (selItem ~= nil)
    elseif HeroInv.selectedBagIndex then
        selItem = Account.inventory[HeroInv.selectedBagIndex]
    end
    love.graphics.setColor(0.11, 0.11, 0.19, 0.9)
    love.graphics.rectangle("fill", 12, 1040, 696, 82, 14)
    if selItem then
        local rar = HeroInv.RARITY[selItem.rarity] or HeroInv.RARITY.common
        local meta = HeroInv.KIND_META[selItem.kind]
        local cur = HeroInv.getItemStatValue(selItem)
        local nxt = HeroInv.getItemStatValue({ kind = selItem.kind, rarity = selItem.rarity, level = selItem.level + 1, synth = selItem.synth })   -- v0.21.4 합성 보너스 포함 (예전엔 다음 단계가 더 낮게 보였음)
        -- v0.21.4 이름은 한 줄로 (길면 줄여서) · 합성 표시는 이름 뒤에
        local nmTxt = "[" .. rar.label .. "] " .. selItem.name .. " +" .. selItem.level .. (selItem.synth and " (합성)" or "")
        local nmS = math.max(0.66, math.min(0.95, 292 / math.max(1, love.graphics.getFont():getWidth(nmTxt))))
        love.graphics.setColor(0, 0, 0, 0.6); love.graphics.print(nmTxt, 27, 1051 + (0.95 - nmS) * 14, 0, nmS, nmS)
        love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3]); love.graphics.print(nmTxt, 26, 1050 + (0.95 - nmS) * 14, 0, nmS, nmS)
        local eff = meta.statLabel .. " +" .. fmtNum(cur) .. meta.unit   -- v0.24.0 다음 단계는 대장간에서
        LobbyUI.text(eff, 26, 1082, 300, "left", 0.85, { 0.45, 1, 0.5 })
        -- v0.24.0 강화 · 합성은 대장간 탭으로 옮김 (여기는 장착 · 판매 + 대장간 바로가기)
        LobbyUI.button(324, 1044, 86, 46, isEquippedSel and "해제" or "장착", isEquippedSel and "gray" or "blue", true, 0.9)
        LobbyUI.button(416, 1044, isEquippedSel and 286 or 208, 46, "대장간 (강화·합성)", "gold", true, 0.8)
        if not isEquippedSel then
            LobbyUI.button(630, 1044, 72, 46, "판매", "red", true, 0.85)
        end
        LobbyUI.text("강화 · 합성은 대장간 탭에서", 324, 1094, 378, "center", 0.78, { 0.85, 0.80, 0.70 })
    else
        LobbyUI.text("부적을 누르면 장착 · 판매 · 강화와 합성은 [대장간] 탭", 20, 1068, 680, "center", 0.88, { 0.85, 0.85, 0.95 })
    end
    -- v0.20.2 합성 성공 · 강화 실패(깨짐) 번쩍임
    local now = love.timer.getTime()
    if HeroInv.synthFx and now - HeroInv.synthFx.t < 0.9 then
        local a2 = 1 - (now - HeroInv.synthFx.t) / 0.9
        local rc = HeroInv.RARITY[HeroInv.synthFx.rarity].color
        love.graphics.setColor(rc[1], rc[2], rc[3], 0.45 * a2)
        love.graphics.rectangle("fill", 12, 1040, 696, 82, 14)
        love.graphics.setColor(1.00, 0.98, 0.70, a2)
        love.graphics.setLineWidth(4); love.graphics.rectangle("line", 12 - 6 * (1 - a2), 1040 - 6 * (1 - a2), 696 + 12 * (1 - a2), 82 + 12 * (1 - a2), 14); love.graphics.setLineWidth(1)
    end
    if HeroInv.breakFx and now - HeroInv.breakFx.t < 0.8 then
        local a2 = 1 - (now - HeroInv.breakFx.t) / 0.8
        love.graphics.setColor(0.91, 0.29, 0.23, 0.45 * a2)
        love.graphics.rectangle("fill", 12, 1040, 696, 82, 14)
        love.graphics.setColor(1, 1, 1, a2)
        love.graphics.setLineWidth(3)
        love.graphics.line(300, 1044, 330, 1075, 312, 1088, 345, 1118)
        love.graphics.setLineWidth(1)
    end
end

-- 영웅 · 부적 탭 입력 (화면 좌표)
local function heroTabClick(Account, x, y)
    if isInside(x, y, 32, 532, 206, 62) then
        HeroInv.levelUpHero(Account)
        return
    end
    -- v0.24.0 ◀ ▶ 영웅 바꾸기 (보유 2명 이상)
    if #HeroInv.ownedHeroList(Account) >= 2 then
        local AL, AR = HeroInv.HERO_ARROW_L, HeroInv.HERO_ARROW_R
        if isInside(x, y, AL.x, AL.y, AL.w, AL.h) then HeroInv.cycleHero(Account, -1); return end
        if isInside(x, y, AR.x, AR.y, AR.w, AR.h) then HeroInv.cycleHero(Account, 1); return end
    end
    for _, sd in ipairs(HeroInv.SLOT_DEFS) do
        if isInside(x, y, sd.x, sd.y, sd.w, sd.h) then
            -- 가방 부적을 고른 상태에서 칸을 누르면 그 칸에 장착
            if HeroInv.selectedBagIndex and Account.inventory[HeroInv.selectedBagIndex] then
                HeroInv.targetSlotKey = sd.key
                HeroInv.equipFromBag(Account, HeroInv.selectedBagIndex)
                HeroInv.targetSlotKey = nil
                return
            end
            local cur = Account.equipped[sd.key]
            if cur then HeroInv.selectedSlotKey = sd.key else HeroInv.selectedSlotKey = nil end
            HeroInv.targetSlotKey = sd.key
            HeroInv.selectedBagIndex = nil
            return
        end
    end
    local filtered = getFilteredBag(Account)
    local maxPage = math.max(1, math.ceil(#filtered / HeroInv.BAG_PER_PAGE))
    if isInside(x, y, 236, 794, 132, 38) then HeroInv.bagSort = "rarity"; HeroInv.selectedBagIndex = nil; return end
    if isInside(x, y, 376, 794, 132, 38) then HeroInv.bagSort = "kind"; HeroInv.selectedBagIndex = nil; return end
    if isInside(x, y, 520, 794, 52, 38) then
        if HeroInv.bagPage > 1 then HeroInv.bagPage = HeroInv.bagPage - 1 end
        return
    end
    if isInside(x, y, 652, 794, 52, 38) then
        if HeroInv.bagPage < maxPage then HeroInv.bagPage = HeroInv.bagPage + 1 end
        return
    end
    local startIdx = (HeroInv.bagPage - 1) * HeroInv.BAG_PER_PAGE + 1
    for cell = 0, HeroInv.BAG_PER_PAGE - 1 do
        local cx, cy, cw, ch = bagCellRect(cell)
        if isInside(x, y, cx, cy, cw, ch) then
            local entry = filtered[startIdx + cell]
            if entry then
                HeroInv.selectedBagIndex = entry.bagIdx
                HeroInv.selectedSlotKey = nil
            end
            return
        end
    end
    local hasSlotItem = HeroInv.selectedSlotKey and Account.equipped[HeroInv.selectedSlotKey] ~= nil
    local hasBagItem = HeroInv.selectedBagIndex and Account.inventory[HeroInv.selectedBagIndex] ~= nil
    if hasSlotItem or hasBagItem then
        if isInside(x, y, 324, 1044, 86, 46) then
            if hasSlotItem then HeroInv.unequipSlot(Account, HeroInv.selectedSlotKey)
            else HeroInv.equipFromBag(Account, HeroInv.selectedBagIndex) end
            HeroInv.targetSlotKey = nil
        elseif isInside(x, y, 416, 1044, hasSlotItem and 286 or 208, 46) then
            -- v0.24.0 대장간 탭으로 (고른 부적 그대로)
            local it = nil
            if hasSlotItem then it = Account.equipped[HeroInv.selectedSlotKey] else it = Account.inventory[HeroInv.selectedBagIndex] end
            HeroInv.openForge(Account, it)
        elseif hasBagItem and isInside(x, y, 630, 1044, 72, 46) then
            HeroInv.sellSelectedBagItem(Account)
        end
    end
end

-- ───────── v0.18 펫 탭 ─────────
HeroInv.petImgs = nil
local function petImgs()
    if not HeroInv.petImgs then
        HeroInv.petImgs = { il = {}, th = {} }
        for _, pd in ipairs(MetaSys.PET_DEFS) do
            for _, k in ipairs({ "il", "th" }) do
                local path = "art/pets/" .. pd.id .. ((k == "th") and "_thumb" or "") .. ".png"
                if love.filesystem.getInfo(path) then
                    local ok, im = pcall(love.graphics.newImage, path)
                    if ok then im:setFilter("linear", "linear"); HeroInv.petImgs[k][pd.id] = im end
                end
            end
        end
    end
    return HeroInv.petImgs
end

local PET_CARD_Y = 600
-- v0.21 펫 6종 → 카드 6장
local function petCardRect(i) return 12 + (i - 1) * 117, PET_CARD_Y, 111, 182 end
local PET_BTN1 = { x = 286, y = 484, w = 196, h = 58 }
local PET_BTN2 = { x = 494, y = 484, w = 200, h = 58 }

local function selectedPetId(Account)
    if HeroInv.petSel and MetaSys.PET_BY_ID[HeroInv.petSel] then return HeroInv.petSel end
    local eq = Account.equippedPetId or ""
    if MetaSys.PET_BY_ID[eq] then return eq end
    return MetaSys.PET_DEFS[1].id
end

local function drawPetTab(Account, UI)
    MetaSys.init(Account)
    MetaSys.migratePets(Account)
    local imgs = petImgs()
    local unlocked = MetaSys.petsUnlocked(Account)
    local ownsAny = MetaSys.ownsAnyPet(Account)
    local pid = selectedPetId(Account)
    local pd = MetaSys.PET_BY_ID[pid]
    local prog = Account.pets[pid]
    local owned = (prog ~= nil) and prog.owned
    local lv = 0
    if owned then lv = prog.level or 1 end
    local t = love.timer.getTime()
    local fh = love.graphics.getFont():getHeight()

    -- 1) 선택한 펫 크게
    LobbyUI.panel(12, 190, 696, 390)
    love.graphics.setColor(pd.color[1], pd.color[2], pd.color[3], 0.20 + 0.06 * math.sin(t * 2))
    love.graphics.circle("fill", 150, 380, 128)
    local il = imgs.il[pid]
    if il then
        local sc = 300 / il:getHeight()
        if owned or not ownsAny then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.45, 0.46, 0.53) end
        local bob = math.sin(t * 2) * 3
        love.graphics.draw(il, 150, 386 + bob, 0, sc, sc, il:getWidth() / 2, il:getHeight() / 2)
        love.graphics.setColor(0.99, 0.82, 0.35)
        love.graphics.setLineWidth(4)
        love.graphics.rectangle("line", 150 - il:getWidth() * sc / 2, 386 + bob - 150, il:getWidth() * sc, 300, 10)
        love.graphics.setLineWidth(1)
    end
    LobbyUI.text(pd.name .. "  \"" .. pd.nick .. "\"", 286, 206, 410, "left", 1.3, { 1, 0.95, 0.75 })
    LobbyUI.text(pd.role, 286, 248, 410, "left", 0.95, pd.color)
    -- 단계 표시 (10칸)
    for k = 1, MetaSys.PET_MAX do
        local px = 286 + (k - 1) * 40
        local on = k <= lv
        love.graphics.setColor(0.10, 0.09, 0.17)
        love.graphics.rectangle("fill", px, 282, 34, 22, 6)
        if on then
            if k == MetaSys.PET_MAX then love.graphics.setColor(0.90, 0.57, 0.23) else love.graphics.setColor(pd.color[1], pd.color[2], pd.color[3]) end
            love.graphics.rectangle("fill", px + 2, 284, 30, 18, 5)
        end
    end
    LobbyUI.text(owned and (lv .. " / " .. MetaSys.PET_MAX .. " 단계") or "아직 없는 펫", 286, 310, 400, "left", 0.95, { 0.9, 0.9, 0.95 })
    if owned then   -- v0.24.0 ★ 승급 (대장간)
        local stv = MetaSys.petStar(prog)
        LobbyUI.text("★" .. stv .. " (+" .. MetaSys.petStarBonusPct(prog) .. "%)", 286, 312, 386, "right", 0.85, { 1, 0.82, 0.3 })
    end
    -- 효과 (지금 → 다음 단계)
    local showLv = math.max(1, lv)
    local cur = MetaSys.petEffectLines(pid, showLv)
    for k = 1, 2 do
        love.graphics.setColor(0.11, 0.11, 0.19, 0.8)
        love.graphics.rectangle("fill", 286, 340 + (k - 1) * 38, 408, 32, 8)
        LobbyUI.text(cur[k], 296, 356 + (k - 1) * 38 - fh * 0.88 / 2, 260, "left", 0.88, { 1, 1, 1 })
        if owned and lv < MetaSys.PET_MAX then
            local nv = MetaSys.petEffectNext(pid, lv + 1)
            LobbyUI.text("다음 " .. nv[k], 296, 356 + (k - 1) * 38 - fh * 0.82 / 2, 392, "right", 0.82, { 0.45, 1, 0.5 })
        end
    end
    -- 10단계 전투 참여
    local ready10 = owned and lv >= MetaSys.PET_MAX
    love.graphics.setColor(ready10 and 0.35 or 0.20, ready10 and 0.18 or 0.12, ready10 and 0.06 or 0.18, 0.9)
    love.graphics.rectangle("fill", 286, 420, 408, 56, 10)
    love.graphics.setColor(0.94, 0.64, 0.18, ready10 and (0.6 + 0.4 * math.sin(t * 4)) or 0.5)
    love.graphics.setLineWidth(2); love.graphics.rectangle("line", 286, 420, 408, 56, 10); love.graphics.setLineWidth(1)
    do   -- v0.21: 두 줄이 되면 위로 올려 상자 안에
        local lvTxt = (ready10 and "★ 전투 참여 중: " or "10단계 전투 참여: ") .. pd.lv10
        local _, wl = love.graphics.getFont():getWrap(lvTxt, 392 / 0.85)
        local nl = math.max(1, #wl)
        LobbyUI.text(lvTxt, 296, 448 - fh * 0.85 * nl / 2, 392, "left", 0.82, ready10 and { 1, 0.85, 0.4 } or { 0.8, 0.75, 0.85 })
    end

    -- 버튼
    if not unlocked then
        LobbyUI.button(PET_BTN1.x, PET_BTN1.y, PET_BTN1.w + PET_BTN2.w + 12, PET_BTN1.h, "영웅 Lv." .. MetaSys.PET_UNLOCK_HERO_LV .. "에 해금", "gray", false, 1.0)
    elseif not ownsAny then
        LobbyUI.button(PET_BTN1.x, PET_BTN1.y, PET_BTN1.w + PET_BTN2.w + 12, PET_BTN1.h, "이 펫 데려오기 (무료 1마리)", "green", true, 1.05)
    elseif owned then
        local isEq = (Account.equippedPetId == pid)
        LobbyUI.button(PET_BTN1.x, PET_BTN1.y, PET_BTN1.w, PET_BTN1.h, isEq and "함께하는 중" or "데려가기", isEq and "gray" or "blue", not isEq, 1.0)
        if lv >= MetaSys.PET_MAX then
            LobbyUI.button(PET_BTN2.x, PET_BTN2.y, PET_BTN2.w, PET_BTN2.h, "최고 단계", "purple", false, 1.0)
        else
            local rf, rg = MetaSys.getPetUpgradeCost(prog)
            local can = (Account.petFood or 0) >= rf and (Account.gold or 0) >= rg
            LobbyUI.button(PET_BTN2.x, PET_BTN2.y, PET_BTN2.w, PET_BTN2.h, "먹이 " .. rf .. "개 · " .. rg .. "G", "gold", can, 0.88)
        end
    else
        LobbyUI.button(PET_BTN1.x, PET_BTN1.y, PET_BTN1.w + PET_BTN2.w + 12, PET_BTN1.h, "상점의 펫 알에서 얻을 수 있어요", "gray", false, 0.9)
    end
    LobbyUI.text("펫 먹이 " .. (Account.petFood or 0) .. "개", 286, 252, 408, "right", 0.85, { 1, 0.85, 0.5 })

    -- 2) 펫 5종 카드
    for i, p in ipairs(MetaSys.PET_DEFS) do
        local cx, cy, cw, ch = petCardRect(i)
        local pr = Account.pets[p.id]
        local has = (pr ~= nil) and pr.owned
        local sel = (p.id == pid)
        love.graphics.setColor(0, 0, 0, 0.4)
        love.graphics.rectangle("fill", cx + 2, cy + 5, cw, ch, 14)
        love.graphics.setColor(0.12, 0.13, 0.28)
        love.graphics.rectangle("fill", cx, cy, cw, ch, 14)
        love.graphics.setColor(p.color[1] * 0.6, p.color[2] * 0.6, p.color[3] * 0.6)
        love.graphics.rectangle("fill", cx + 6, cy + 6, cw - 12, 118, 10)
        local th = imgs.th[p.id]
        if th then
            if has or not ownsAny then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.34, 0.34, 0.42) end
            love.graphics.draw(th, cx + 8, cy + 8, 0, (cw - 16) / th:getWidth(), 114 / th:getHeight())
        end
        love.graphics.setColor(sel and 1 or 0.85, sel and 0.9 or 0.65, sel and 0.4 or 0.25)
        love.graphics.setLineWidth(sel and 4 or 2); love.graphics.rectangle("line", cx, cy, cw, ch, 14); love.graphics.setLineWidth(1)
        LobbyUI.text(p.cardName or p.name, cx, cy + 128, cw, "center", 0.8, { 1, 1, 1 })
        local sub = "미보유"
        if has then sub = (pr.level or 1) .. "단계" end
        LobbyUI.text(sub, cx, cy + 152, cw, "center", 0.8, has and { 0.45, 1, 0.5 } or { 0.6, 0.6, 0.68 })
        if has and Account.equippedPetId == p.id then
            LobbyUI.icon("check", cx + cw - 32, cy - 6, 34)
        end
        if has and (pr.level or 1) >= MetaSys.PET_MAX then
            love.graphics.setColor(0.90, 0.57, 0.23)
            love.graphics.rectangle("fill", cx + 8, cy + 8, 54, 22, 8)
            LobbyUI.text("전투", cx + 8, cy + 19 - fh * 0.72 / 2, 54, "center", 0.72)
        end
    end

    -- 3) 안내
    LobbyUI.panel(12, 800, 696, 312, "dark")
    LobbyUI.text("펫 안내", 40, 826, 640, "left", 1.1, { 1, 0.86, 0.45 })
    if pd.desc then   -- v0.21 펫 소개글 (강아지 형제)
        LobbyUI.text("소개", 40, 870, 640, "left", 1.0, { 1, 0.78, 0.55 })
        LobbyUI.text(pd.name .. " — " .. pd.desc, 40, 906, 640, "left", 0.95, { 1, 0.95, 0.85 })
        LobbyUI.text("· 처음부터 아군 공격 · 골드 획득 · 방어 +10% (단계마다 +2%)", 40, 990, 640, "left", 0.88, { 0.92, 0.9, 0.95 })
        LobbyUI.text("· 10단계: 영웅과 똑같은 공격력으로 전장에 함께 나가요", 40, 1030, 640, "left", 0.88, { 0.92, 0.9, 0.95 })
        return
    end
    local lines = {
        "· 데려간 펫 1마리의 보너스가 전투에 적용돼요.",
        "· 1~9단계: 일꾼이나 특정 유닛을 강하게 만들어요.",
        "· 10단계: 보너스는 그대로, 펫이 전투에 직접 나가요.",
        "   (성 옆에서 출격 · 쓰러지면 20초 뒤 다시 나와요)",
        "· 단계를 올리려면 펫 먹이와 골드가 필요해요.",
        "· 펫 먹이와 펫 알은 상점에서 살 수 있어요."
    }
    for k, ln in ipairs(lines) do
        LobbyUI.text(ln, 40, 866 + (k - 1) * 36, 640, "left", 0.88, { 0.92, 0.9, 0.95 })
    end
    if not unlocked then
        LobbyUI.text("지금 영웅 Lv." .. (Account.heroLevel or 1) .. " → Lv." .. MetaSys.PET_UNLOCK_HERO_LV .. "가 되면 펫 1마리를 무료로 골라요!", 40, 1086, 640, "left", 0.85, { 1, 0.75, 0.4 })
    end
end

local function petTabClick(Account, x, y)
    for i, p in ipairs(MetaSys.PET_DEFS) do
        local cx, cy, cw, ch = petCardRect(i)
        if isInside(x, y, cx, cy, cw, ch) then HeroInv.petSel = p.id; return end
    end
    if not MetaSys.petsUnlocked(Account) then
        if isInside(x, y, PET_BTN1.x, PET_BTN1.y, PET_BTN1.w + PET_BTN2.w + 12, PET_BTN1.h) then
            setToast("펫은 영웅 Lv." .. MetaSys.PET_UNLOCK_HERO_LV .. "에 해금돼요!", { 1, 0.65, 0.45 }, 2.4)
        end
        return
    end
    local pid = selectedPetId(Account)
    local prog = Account.pets[pid]
    if not MetaSys.ownsAnyPet(Account) then
        if isInside(x, y, PET_BTN1.x, PET_BTN1.y, PET_BTN1.w + PET_BTN2.w + 12, PET_BTN1.h) then
            MetaSys.claimFreePet(Account, pid)
            HeroInv.toastMsg = MetaSys.toastMsg or HeroInv.toastMsg
            HeroInv.toastColor = MetaSys.toastColor or HeroInv.toastColor
            HeroInv.toastTimer = 3.0
        end
        return
    end
    if prog and prog.owned then
        if isInside(x, y, PET_BTN1.x, PET_BTN1.y, PET_BTN1.w, PET_BTN1.h) and Account.equippedPetId ~= pid then
            MetaSys.equipPet(Account, pid)
        elseif isInside(x, y, PET_BTN2.x, PET_BTN2.y, PET_BTN2.w, PET_BTN2.h) then
            MetaSys.levelUpPet(Account, pid)
        else
            return
        end
        HeroInv.toastMsg = MetaSys.toastMsg or HeroInv.toastMsg
        HeroInv.toastColor = MetaSys.toastColor or HeroInv.toastColor
        HeroInv.toastTimer = 2.8
    end
end

local function drawHeroSelectTab(Account, UI)
    local curHero = HeroRoster.getSelectedHero(Account)
    UI.drawPanel(18, 136, 684, 70, 14, { 0.08, 0.12, 0.20, 0.95 }, { curHero.color[1], curHero.color[2], curHero.color[3], 0.85 }, 1.8)
    love.graphics.setColor(1.00, 0.89, 0.41)
    love.graphics.printf("보유 영웅 선택 — 현재 출전: " .. curHero.name .. " (" .. curHero.skillName .. ")", 26, 148, 668, "center", 0, 1.08, 1.08)
    love.graphics.setColor(0.82, 0.90, 0.93)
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
            if owned then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.34, 0.34, 0.41) end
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
        love.graphics.setColor(1.00, 0.89, 0.43)
        love.graphics.print("고유 스킬 [" .. h.skillName .. "]: " .. h.skillDesc, 150, y + 48)
        love.graphics.setColor(0.85, 0.92, 0.94)
        love.graphics.printf(
            "기본: " .. u.Knight.name .. "(→" .. u.Swordsman.name .. "/" .. u.Berserker.name .. ") · " .. u.Lancer.name .. "(→" .. u.Horseman.name .. ") · " .. u.Archer.name .. " · " .. u.Mage.name .. " · " .. u.King.name,
            150, y + 76, 354, "left"
        )
        love.graphics.setColor(0.63, 0.92, 0.60)
        love.graphics.printf(
            "특수: " .. u.Special1.name .. " · " .. u.Special2.name,
            150, y + 122, 354, "left"
        )

        -- 우측 선택 버튼
        if selected then
            UI.drawButton(516, y + 54, 168, 72, "출전 중 ★", { 0.18, 0.58, 0.36 }, { 1, 1, 1 }, false, true, 12, 1.1)
        elseif owned then
            UI.drawButton(516, y + 54, 168, 72, "영웅 선택", { 0.23, 0.53, 0.90 }, { 1, 1, 1 }, UI.isHovered(516, y + 54, 168, 72, true), false, 12, 1.1)
        else
            local costTxt = (h.unlockCurrency == "gems") and ("상점 " .. h.unlockCost .. "보석") or ("상점 " .. h.unlockCost .. "G")
            UI.drawButton(516, y + 54, 168, 72, "미보유\n(" .. costTxt .. ")", { 0.22, 0.25, 0.34 }, { 0.78, 0.84, 0.94 }, false, true, 12)
        end
    end
end

local function drawUnitsTab(Account, UI)
    local curHero = HeroRoster.getSelectedHero(Account)
    UI.drawPanel(18, 136, 684, 64, 14, { 0.08, 0.12, 0.20, 0.95 }, { curHero.color[1], curHero.color[2], curHero.color[3], 0.75 }, 1.5)
    love.graphics.setColor(1.00, 0.89, 0.41)
    love.graphics.printf(curHero.name .. " 병력 영구 레벨업 (전투 승리 보상 상자에서 유닛 카드 획득)", 26, 148, 668, "center", 0, 1.02, 1.02)
    love.graphics.setColor(0.78, 0.89, 0.92)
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
        love.graphics.setColor(0.92, 0.94, 0.94)
        love.graphics.print(
            string.format("현재 보너스: 체력 +%d%%  |  공격력 +%d  |  방어력 +%d",
                extra * ud.hpPctPerLv, extra * ud.atkPerLv, extra * ud.defPerLv),
            158, y + 58
        )
        love.graphics.setColor(0.64, 0.92, 0.60)
        love.graphics.print(
            string.format("다음 레벨업: 체력 +%d%%  ·  공격력 +%d  ·  방어력 +%d",
                ud.hpPctPerLv, ud.atkPerLv, ud.defPerLv),
            158, y + 84
        )

        local ratio = math.max(0, math.min(1, prog.cards / math.max(1, reqCards)))
        love.graphics.setColor(0.08, 0.11, 0.19)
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
        { icon = icons.aoe, name = "영웅 광역 마법", color = { 0.99, 0.82, 0.35 },
          desc = "전장 아무 곳이나 눌러 범위 피해\n피해 " .. (35 + hb.aoePower) .. " · 반경 " .. (120 + hb.aoeRadius) .. " · 재사용 " .. string.format("%.1f", math.max(9, 15 - hb.cdReduce)) .. "초" },
        { icon = icons.king, name = "영웅의 돌격", color = { 1.00, 0.55, 0.41 },
          desc = "영웅 출격 후 사용 · 영웅 주변 아군 6초 광폭화\n공격 속도·이동 속도 증가 · 재사용 18초" },
        { icon = icons.fire, name = "마법사: 불 속성", color = { 0.98, 0.52, 0.36 },
          desc = "적중한 적에게 화상 지속 피해\n폭발 + 불꽃 이펙트" },
        { icon = icons.ice, name = "마법사: 물 속성", color = { 0.45, 0.77, 0.95 },
          desc = "적중한 적의 이동·공격 속도 둔화\n물보라 이펙트" },
        { icon = icons.wind, name = "마법사: 바람 속성", color = { 0.55, 0.87, 0.57 },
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
        love.graphics.setColor(0.91, 0.92, 0.94)
        love.graphics.printf(r.desc, 182, y + 64, 490, "left")
    end
end

local function drawChestTab(Account, UI)
    local chests = Account.pendingChests or 0
    UI.drawPanel(18, 136, 684, 340, 18, { 0.09, 0.12, 0.20, 0.96 }, { 1.0, 0.82, 0.25, 0.90 }, 2)

    -- 상자 그래픽 (우리 보물 상자 에셋: 닫힘 / 여는 중이면 열림)
    local tnow = love.timer.getTime()
    local pulse = (chests > 0) and (0.22 + 0.12 * math.sin(tnow * 4)) or 0.06
    love.graphics.setColor(0.98, 0.81, 0.31, pulse)
    love.graphics.circle("fill", 360, 238, 92)
    local cimg = LobbyUI.chestImg
    if HeroInv.chestAnimTimer > 0 and LobbyUI.chestOpenImg then cimg = LobbyUI.chestOpenImg end
    if cimg then
        local iw = cimg:getWidth()
        local sc = 170 / iw
        local bob = (chests > 0 and HeroInv.chestAnimTimer <= 0) and (math.sin(tnow * 3) * 4) or 0
        if HeroInv.chestAnimTimer > 0 then sc = sc * (1 + 0.12 * (HeroInv.chestAnimTimer / 0.65)) end
        if chests > 0 or HeroInv.chestAnimTimer > 0 then love.graphics.setColor(1, 1, 1, 1)
        else love.graphics.setColor(0.62, 0.62, 0.63, 1) end
        love.graphics.draw(cimg, 360, 236 + bob, 0, sc, sc, iw / 2, cimg:getHeight() / 2)
    end

    love.graphics.setColor(1.00, 0.89, 0.41)
    love.graphics.printf("보유 승리 보상 상자: " .. chests .. "개", 36, 318, 648 / 1.25, "center", 0, 1.25, 1.25)
    love.graphics.setColor(0.85, 0.92, 0.93)
    love.graphics.printf("승리하면 상자 1개 · 열면 골드 + 영웅카드 + 유닛카드 2종 + 부적", 36, 356, 648, "center")

    UI.drawButton(200, 396, 320, 62,
        chests > 0 and ("상자 열기 (5가지 보상 획득!)") or "상자 없음 (승리하면 획득)",
        { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 },
        chests > 0 and UI.isHovered(200, 396, 320, 62, true),
        chests <= 0, 14, 1.15)

    -- 최근 개봉한 5가지 보상 카드 표시
    UI.drawPanel(18, 496, 684, 700, 18, { 0.07, 0.10, 0.16, 0.95 }, { 0.48, 0.78, 1.0, 0.65 }, 1.5)
    love.graphics.setColor(1.00, 0.89, 0.41)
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
            love.graphics.printf(rw.tag, 50, ry + ((string.find(rw.tag, "\n", 1, true)) and 18 or 34), 156, "center")
            love.graphics.setColor(1, 1, 1)
            love.graphics.print(rw.title, 230, ry + 24, 0, 1.25, 1.25)
            love.graphics.setColor(0.82, 0.90, 0.93)
            love.graphics.print(rw.desc, 230, ry + 62)
        end
    else
        love.graphics.setColor(0.72, 0.77, 0.83)
        love.graphics.printf("위의 [상자 열기] 버튼을 누르면\n골드 · 영웅 카드 · 유닛 카드 2종 · 부적 1개 등\n총 5가지 보상이 이곳에 공개됩니다!", 48, 780, 624, "center", 0, 1.1, 1.1)
    end
end

-- ───────── v0.24.0 대장간 탭 (부적 강화 · 부적 합성 · 펫 조각 승급) ─────────
HeroInv.forgeMode = "amulet"      -- "amulet" | "pet"
HeroInv.forgeSel = nil            -- 고른 부적 (표 그대로)
HeroInv.forgePetSel = nil         -- 고른 펫 id
HeroInv.forgePage = 1
HeroInv.forgeAnim = nil           -- 망치질 연출 (진행 중에는 입력 막음)
HeroInv.FORGE_PER_PAGE = 10
HeroInv.FORGE_HIT_T = { 0.18, 0.46, 0.74 }   -- 망치가 모루를 치는 때
HeroInv.FORGE_REVEAL_T = 0.92                -- 결과가 나오는 때
HeroInv.FORGE_DUR = 1.55                     -- 전체 길이 (초)
local FORGE_MODE_A = { x = 24, y = 190, w = 330, h = 64 }
local FORGE_MODE_P = { x = 366, y = 190, w = 330, h = 64 }
local FORGE_PREV = { x = 488, y = 262, w = 64, h = 52 }
local FORGE_NEXT = { x = 636, y = 262, w = 64, h = 52 }
local FORGE_ENH_BTN = { x = 40, y = 1028, w = 300, h = 72 }
local FORGE_FUSE_BTN = { x = 380, y = 1028, w = 300, h = 72 }
local FORGE_PET_BTN = { x = 210, y = 1028, w = 300, h = 72 }
local function forgeCellRect(cell)
    local c = cell % 5
    local r = math.floor(cell / 5)
    return 16 + c * 139, 322 + r * 158, 131, 150
end
local function forgePetCellRect(i)
    local c = (i - 1) % 3
    local r = math.floor((i - 1) / 3)
    return 16 + c * 232, 266 + r * 186, 224, 176
end

HeroInv.forgeImgs = nil
local function forgeImgs()
    if not HeroInv.forgeImgs then
        HeroInv.forgeImgs = {}
        for _, n in ipairs({ "anvil", "hammer", "spark" }) do
            local path = "art/ui/forge/" .. n .. ".png"
            if love.filesystem.getInfo(path) then
                local ok, im = pcall(love.graphics.newImage, path)
                if ok and im then im:setFilter("linear", "linear"); HeroInv.forgeImgs[n] = im end
            end
        end
    end
    return HeroInv.forgeImgs
end

-- 대장간 부적 목록: 장착 3칸 먼저, 그다음 가방 (등급 순)
function HeroInv.forgeAmuletList(Account)
    local out = {}
    for _, sd in ipairs(HeroInv.SLOT_DEFS) do
        local it = Account.equipped[sd.key]
        if it then out[#out + 1] = { item = it, slot = sd.key } end
    end
    for _, e in ipairs(getFilteredBag(Account)) do
        out[#out + 1] = { item = e.item, bagIdx = e.bagIdx }
    end
    return out
end

local function forgeSelItem(Account)
    local it = HeroInv.forgeSel
    if not it then return nil end
    if HeroInv.equippedSlotOf(Account, it) or HeroInv.bagIndexOf(Account, it) then return it end
    HeroInv.forgeSel = nil
    return nil
end

local function forgePetId(Account)
    if HeroInv.forgePetSel and MetaSys.PET_BY_ID[HeroInv.forgePetSel] then return HeroInv.forgePetSel end
    for _, pd in ipairs(MetaSys.PET_DEFS) do
        local pr = Account.pets[pd.id]
        if pr and pr.owned then return pd.id end
    end
    return MetaSys.PET_DEFS[1].id
end

function HeroInv.openForge(Account, item)
    HeroInv.activeTab = "forge"
    if item then
        HeroInv.forgeMode = "amulet"
        HeroInv.forgeSel = item
        local list = HeroInv.forgeAmuletList(Account)
        for i, e in ipairs(list) do
            if sameItem(e.item, item) then HeroInv.forgePage = math.floor((i - 1) / HeroInv.FORGE_PER_PAGE) + 1 end
        end
    end
end

-- 연출 시작 (결과는 이미 적용된 상태 · 연출은 보여 주기만)
function HeroInv.startForgeAnim(kind, ok, title, sub, item, petId, col)
    HeroInv.toastTimer = 0   -- 결과는 연출이 크게 보여 줌
    HeroInv.forgeAnim = { t = 0, kind = kind, ok = ok, title = title, sub = sub or "", item = item, petId = petId,
                          col = col or { 1.00, 0.84, 0.35 }, hits = 0, revealed = false }
end

function HeroInv.updateForgeAnim(dt)
    local A = HeroInv.forgeAnim
    if not A then return end
    A.t = A.t + dt
    while A.hits < #HeroInv.FORGE_HIT_T and A.t >= HeroInv.FORGE_HIT_T[A.hits + 1] do
        A.hits = A.hits + 1
        if A.t < HeroInv.FORGE_REVEAL_T then SFX.play("forge_hammer", 0.08) end
    end
    if not A.revealed and A.t >= HeroInv.FORGE_REVEAL_T then
        A.revealed = true
        A.hits = #HeroInv.FORGE_HIT_T
        if A.ok then SFX.play("forge_success") else SFX.play("forge_fail") end
    end
    if A.t >= HeroInv.FORGE_DUR then HeroInv.forgeAnim = nil end
end

-- 연출 중 누르면: 망치질 중 → 결과로 건너뜀 / 결과 중 → 닫기
function HeroInv.forgeAnimTap()
    local A = HeroInv.forgeAnim
    if not A then return end
    if A.t < HeroInv.FORGE_REVEAL_T then
        A.t = HeroInv.FORGE_REVEAL_T
        HeroInv.updateForgeAnim(0)
    elseif A.t > HeroInv.FORGE_REVEAL_T + 0.25 then
        HeroInv.forgeAnim = nil
    end
end

-- 실행 (버튼): 성공/실패 연출까지
function HeroInv.forgeEnhance(Account, item)
    if HeroInv.forgeAnim or not item then return nil end
    local before = item.level
    local r = HeroInv.enhanceItem(Account, item)
    if not r then return nil end
    local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
    if r == "ok" then
        HeroInv.startForgeAnim("enh", true, "강화 성공! +" .. item.level, "[" .. rar.label .. "] " .. item.name .. "  +" .. before .. " → +" .. item.level, item, nil, { 1, 0.85, 0.3 })
    else
        HeroInv.startForgeAnim("enh", false, "실패…", "부적이 깨져 +" .. before .. " → +" .. item.level, item, nil, { 0.7, 0.7, 0.74 })
    end
    return r
end

function HeroInv.forgeFuse(Account, item)
    if HeroInv.forgeAnim or not item then return nil end
    local ni = HeroInv.fuseItem(Account, item)
    if not ni then return nil end
    HeroInv.forgeSel = ni
    local rar = HeroInv.RARITY[ni.rarity] or HeroInv.RARITY.common
    HeroInv.startForgeAnim("fuse", true, "합성 성공!", "[" .. rar.label .. "] " .. ni.name .. " +" .. ni.level .. " (효과 +10%)", ni, nil, rar.color)
    -- 새 부적이 있는 쪽으로 쪽 넘김
    local list = HeroInv.forgeAmuletList(Account)
    for i, e in ipairs(list) do
        if sameItem(e.item, ni) then HeroInv.forgePage = math.floor((i - 1) / HeroInv.FORGE_PER_PAGE) + 1 end
    end
    return ni
end

function HeroInv.forgePetStar(Account, petId)
    if HeroInv.forgeAnim then return nil end
    local pr = Account.pets[petId]
    local before = MetaSys.petStar(pr)
    local r = MetaSys.starUpPet(Account, petId)
    HeroInv.toastMsg = MetaSys.toastMsg or HeroInv.toastMsg
    HeroInv.toastColor = MetaSys.toastColor or HeroInv.toastColor
    HeroInv.toastTimer = 2.8
    if not r then return nil end
    local pd = MetaSys.PET_BY_ID[petId]
    if r == "ok" then
        HeroInv.startForgeAnim("pet", true, "승급 성공! ★" .. MetaSys.petStar(pr), pd.name .. "  ★" .. before .. " → ★" .. MetaSys.petStar(pr) .. "  (능력치 +" .. MetaSys.petStarBonusPct(pr) .. "%)", nil, petId, pd.color)
    else
        local st = MetaSys.PET_STAR.steps[before]
        HeroInv.startForgeAnim("pet", false, "실패…", "조각 " .. st.lose .. "개를 잃었어요 (펫 · ★ 유지)", nil, petId, { 0.7, 0.7, 0.74 })
    end
    return r
end

local function starRow(x, y, n, maxN, size, col)
    for k = 1, maxN do
        local on = k <= n
        if on then love.graphics.setColor(col[1], col[2], col[3]) else love.graphics.setColor(0.33, 0.33, 0.40) end
        local cx, cy, r1, r2 = x + (k - 1) * size * 1.1 + size / 2, y + size / 2, size / 2, size / 4.6
        local pts = {}
        for j = 0, 9 do
            local a = -math.pi / 2 + j * math.pi / 5
            local rr = r1
            if j % 2 == 1 then rr = r2 end
            pts[#pts + 1] = cx + math.cos(a) * rr
            pts[#pts + 1] = cy + math.sin(a) * rr
        end
        love.graphics.polygon("fill", pts)
    end
end

local function infoLine(txt, x, y, w, col, sc)
    LobbyUI.text(txt, x, y, w, "left", sc or 0.85, col or { 0.93, 0.90, 0.91 })
end

local function drawForgeAmulet(Account)
    local fh = love.graphics.getFont():getHeight()
    local list = HeroInv.forgeAmuletList(Account)
    local maxPage = math.max(1, math.ceil(#list / HeroInv.FORGE_PER_PAGE))
    HeroInv.forgePage = math.max(1, math.min(maxPage, HeroInv.forgePage))
    LobbyUI.text("내 부적 (" .. #list .. ")", 24, 276, 300, "left", 1.0, { 1, 0.88, 0.5 })
    LobbyUI.button(FORGE_PREV.x, FORGE_PREV.y, FORGE_PREV.w, FORGE_PREV.h, "◀", "blue", HeroInv.forgePage > 1, 1.1)
    LobbyUI.text(HeroInv.forgePage .. "/" .. maxPage, FORGE_PREV.x + FORGE_PREV.w, 288 - fh * 0.95 / 2, FORGE_NEXT.x - FORGE_PREV.x - FORGE_PREV.w, "center", 0.95)
    LobbyUI.button(FORGE_NEXT.x, FORGE_NEXT.y, FORGE_NEXT.w, FORGE_NEXT.h, "▶", "blue", HeroInv.forgePage < maxPage, 1.1)
    local sel = forgeSelItem(Account)
    local startIdx = (HeroInv.forgePage - 1) * HeroInv.FORGE_PER_PAGE + 1
    for cell = 0, HeroInv.FORGE_PER_PAGE - 1 do
        local cx, cy, cw, ch = forgeCellRect(cell)
        local e = list[startIdx + cell]
        love.graphics.setColor(0.11, 0.11, 0.19, 0.85)
        love.graphics.rectangle("fill", cx, cy, cw, ch, 14)
        if e then
            local item = e.item
            local rar = HeroInv.RARITY[item.rarity] or HeroInv.RARITY.common
            local isSel = sameItem(sel, item)
            love.graphics.setColor(rar.color[1], rar.color[2], rar.color[3], isSel and 1 or 0.7)
            love.graphics.setLineWidth(isSel and 4 or 2); love.graphics.rectangle("line", cx, cy, cw, ch, 14); love.graphics.setLineWidth(1)
            if isSel then
                love.graphics.setColor(1.00, 0.91, 0.44, 0.18)
                love.graphics.rectangle("fill", cx, cy, cw, ch, 14)
            end
            local icx, icy = cx + cw / 2, cy + 50
            drawTalismanIcon(item, icx, icy, 36)
            love.graphics.setColor(0, 0, 0, 0.75)
            love.graphics.rectangle("fill", icx + 10, icy + 20, 48, 26, 8)
            LobbyUI.text("+" .. item.level, icx + 10, icy + 22, 48, "center", 0.9, { 1, 0.95, 0.6 })
            if e.slot then
                love.graphics.setColor(0.28, 0.56, 0.95, 0.95)
                love.graphics.rectangle("fill", cx + 4, cy + 4, 50, 24, 8)
                LobbyUI.text("장착", cx + 4, cy + 16 - fh * 0.72 / 2, 50, "center", 0.72)
            end
            LobbyUI.text(rar.label, cx, cy + 96, cw, "center", 0.88, rar.color)
            local meta = HeroInv.KIND_META[item.kind]
            LobbyUI.text(meta.statLabel, cx + 4, cy + 122, cw - 8, "center", 0.72, { 0.88, 0.88, 0.94 })
        else
            love.graphics.setColor(1, 1, 1, 0.08)
            love.graphics.rectangle("line", cx, cy, cw, ch, 14)
        end
    end

    -- 고른 부적: 강화 · 합성
    LobbyUI.panel(12, 644, 696, 476)
    if not sel then
        LobbyUI.text("위에서 부적을 고르면\n강화 · 합성을 할 수 있어요", 40, 820, 640, "center", 1.1, { 0.92, 0.88, 0.80 })
        LobbyUI.text("강화: 골드로 +1 (최대 +" .. HeroInv.MAX_ITEM_LEVEL .. " · +" .. HeroInv.BREAK_FROM .. "부터 실패하면 1단계 내려감)", 40, 930, 640, "center", 0.8, { 0.85, 0.80, 0.70 })
        LobbyUI.text("합성: 같은 종류 · 같은 등급 " .. HeroInv.SYNTH_NEED .. "개 → 한 등급 위 1개", 40, 966, 640, "center", 0.8, { 0.85, 0.80, 0.70 })
        return
    end
    local rar = HeroInv.RARITY[sel.rarity] or HeroInv.RARITY.common
    local meta = HeroInv.KIND_META[sel.kind]
    drawTalismanIcon(sel, 96, 730, 50)
    local slotKey = HeroInv.equippedSlotOf(Account, sel)
    local nmTxt = "[" .. rar.label .. "] " .. sel.name .. " +" .. sel.level .. (sel.synth and " (합성)" or "")
    local nmS = math.max(0.7, math.min(1.1, 520 / math.max(1, love.graphics.getFont():getWidth(nmTxt))))
    LobbyUI.text(nmTxt, 164, 678, 530, "left", nmS, rar.color)
    LobbyUI.text(meta.statLabel .. " +" .. fmtNum(HeroInv.getItemStatValue(sel)) .. meta.unit, 164, 716, 530, "left", 0.95, { 0.45, 1, 0.5 })
    LobbyUI.text(slotKey and ("장착 중 · " .. HeroInv.SLOT_BY_KEY[slotKey].label) or "가방에 있음", 164, 752, 530, "left", 0.8, { 0.80, 0.80, 0.88 })

    -- 강화 상자
    local bx, by, bw, bh = 28, 796, 324, 312
    love.graphics.setColor(0.11, 0.11, 0.19, 0.88)
    love.graphics.rectangle("fill", bx, by, bw, bh, 14)
    love.graphics.setColor(0.99, 0.81, 0.34, 0.6)
    love.graphics.setLineWidth(2); love.graphics.rectangle("line", bx, by, bw, bh, 14); love.graphics.setLineWidth(1)
    LobbyUI.text("강화", bx + 14, by + 10, bw - 28, "left", 1.05, { 1, 0.86, 0.45 })
    local maxed = sel.level >= HeroInv.MAX_ITEM_LEVEL
    local upCost = HeroInv.getItemUpgradeCost(sel)
    local bc = HeroInv.breakChance(sel)
    if maxed then
        infoLine("최대 강화 단계 (+" .. HeroInv.MAX_ITEM_LEVEL .. ")", bx + 14, by + 56, bw - 28, { 1, 0.85, 0.4 }, 0.9)
        LobbyUI.button(FORGE_ENH_BTN.x, FORGE_ENH_BTN.y, FORGE_ENH_BTN.w, FORGE_ENH_BTN.h, "최대 강화", "gray", false, 1.0)
    else
        local nxt = HeroInv.getItemStatValue({ kind = sel.kind, rarity = sel.rarity, level = sel.level + 1, synth = sel.synth })
        infoLine("+" .. sel.level .. "  →  +" .. (sel.level + 1), bx + 14, by + 52, bw - 28, { 1, 1, 1 }, 1.0)
        infoLine("효과 +" .. fmtNum(HeroInv.getItemStatValue(sel)) .. meta.unit .. " → +" .. fmtNum(nxt) .. meta.unit, bx + 14, by + 92, bw - 28, { 0.45, 1, 0.5 })
        local okGold = (Account.gold or 0) >= upCost
        infoLine("비용 " .. upCost .. "G" .. (okGold and "" or "  (골드 부족)"), bx + 14, by + 126, bw - 28, okGold and { 1, 0.9, 0.5 } or { 1, 0.5, 0.45 })
        infoLine("성공 " .. (100 - bc) .. "%", bx + 14, by + 160, bw - 28, (bc > 0) and { 1, 0.75, 0.45 } or { 0.6, 1, 0.6 })
        infoLine((bc > 0) and ("실패 " .. bc .. "%: 1단계 내려감") or "실패 없음", bx + 14, by + 192, bw - 28, (bc > 0) and { 1, 0.5, 0.45 } or { 0.75, 0.75, 0.8 })
        LobbyUI.button(FORGE_ENH_BTN.x, FORGE_ENH_BTN.y, FORGE_ENH_BTN.w, FORGE_ENH_BTN.h, "강화하기", (bc > 0) and "red" or "gold", okGold, 1.1)
    end

    -- 합성 상자
    bx = 368
    love.graphics.setColor(0.11, 0.11, 0.19, 0.88)
    love.graphics.rectangle("fill", bx, by, bw, bh, 14)
    love.graphics.setColor(0.57, 0.86, 0.42, 0.6)
    love.graphics.setLineWidth(2); love.graphics.rectangle("line", bx, by, bw, bh, 14); love.graphics.setLineWidth(1)
    LobbyUI.text("합성 (같은 부적 " .. HeroInv.SYNTH_NEED .. "개)", bx + 14, by + 10, bw - 28, "left", 1.0, { 0.6, 1, 0.6 })
    local nr = HeroInv.nextRarity(sel.rarity)
    if not nr then
        infoLine("신화는 더 합성할 수 없어요", bx + 14, by + 56, bw - 28, { 1, 0.85, 0.4 }, 0.9)
        LobbyUI.button(FORGE_FUSE_BTN.x, FORGE_FUSE_BTN.y, FORGE_FUSE_BTN.w, FORGE_FUSE_BTN.h, "최고 등급", "gray", false, 1.0)
    else
        local copies = HeroInv.fuseCopies(Account, sel)
        local okCopies = copies >= HeroInv.SYNTH_NEED
        local nRar = HeroInv.RARITY[nr]
        -- 재료 칸 3개
        for k = 1, HeroInv.SYNTH_NEED do
            local mx = bx + 14 + (k - 1) * 58
            love.graphics.setColor(0.19, 0.19, 0.28)
            love.graphics.rectangle("fill", mx, by + 46, 50, 50, 10)
            if k <= copies then
                drawTalismanIcon(sel, mx + 25, by + 71, 20)
            else
                love.graphics.setColor(1, 1, 1, 0.25)
                love.graphics.rectangle("line", mx, by + 46, 50, 50, 10)
                LobbyUI.text("?", mx, by + 56, 50, "center", 1.0, { 0.6, 0.6, 0.7 })
            end
        end
        infoLine(math.min(copies, 99) .. "/" .. HeroInv.SYNTH_NEED, bx + 196, by + 56, 110, okCopies and { 0.6, 1, 0.6 } or { 1, 0.5, 0.45 }, 1.0)
        local nCur = HeroInv.getItemStatValue(sel)
        local nNext = HeroInv.getItemStatValue({ kind = sel.kind, rarity = nr, level = sel.level, synth = true })
        infoLine(rar.label .. " → " .. nRar.label, bx + 14, by + 104, bw - 28, nRar.color, 0.95)
        infoLine("효과 +" .. fmtNum(nCur) .. meta.unit .. " → +" .. fmtNum(nNext) .. meta.unit .. " 이상", bx + 14, by + 136, bw - 28, { 0.45, 1, 0.5 })
        local fCost = HeroInv.synthCost(sel)
        local okGold = (Account.gold or 0) >= fCost
        infoLine("비용 " .. fCost .. "G" .. (okGold and "" or "  (골드 부족)") .. " · 성공 100%", bx + 14, by + 166, bw - 28, okGold and { 1, 0.9, 0.5 } or { 1, 0.5, 0.45 })
        infoLine(okCopies and "강화 단계는 셋 중 가장 높은 것" or ("같은 부적이 " .. (HeroInv.SYNTH_NEED - copies) .. "개 더 필요해요"), bx + 14, by + 196, bw - 28, okCopies and { 0.75, 0.75, 0.8 } or { 1, 0.6, 0.45 }, 0.78)
        LobbyUI.button(FORGE_FUSE_BTN.x, FORGE_FUSE_BTN.y, FORGE_FUSE_BTN.w, FORGE_FUSE_BTN.h, "합성하기", "green", okCopies and okGold, 1.1)
    end
end

local function drawForgePet(Account)
    local fh = love.graphics.getFont():getHeight()
    local imgs = petImgs()
    local pid = forgePetId(Account)
    local pd = MetaSys.PET_BY_ID[pid]
    local ST = MetaSys.PET_STAR
    for i, p in ipairs(MetaSys.PET_DEFS) do
        local cx, cy, cw, ch = forgePetCellRect(i)
        local pr = Account.pets[p.id]
        local has = (pr ~= nil) and pr.owned
        local isSel = (p.id == pid)
        love.graphics.setColor(0.11, 0.11, 0.19, 0.88)
        love.graphics.rectangle("fill", cx, cy, cw, ch, 14)
        local th = imgs.th[p.id]
        if th then
            if has then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.34, 0.34, 0.42) end
            love.graphics.draw(th, cx + 8, cy + 8, 0, 96 / th:getWidth(), 96 / th:getHeight())
        else
            love.graphics.setColor(p.color[1], p.color[2], p.color[3], has and 0.8 or 0.3)
            love.graphics.rectangle("fill", cx + 8, cy + 8, 96, 96, 10)
        end
        love.graphics.setColor(isSel and 1 or 0.85, isSel and 0.9 or 0.65, isSel and 0.4 or 0.25)
        love.graphics.setLineWidth(isSel and 4 or 2); love.graphics.rectangle("line", cx, cy, cw, ch, 14); love.graphics.setLineWidth(1)
        LobbyUI.text(p.cardName or p.name, cx + 110, cy + 12, cw - 116, "left", 0.82, { 1, 1, 1 })
        if has then
            starRow(cx + 110, cy + 46, MetaSys.petStar(pr), ST.max, 20, { 1, 0.82, 0.25 })
            LobbyUI.text("조각 " .. (pr.shards or 0), cx + 110, cy + 76, cw - 116, "left", 0.8, { 0.6, 0.9, 1 })
            LobbyUI.text((pr.level or 1) .. "단계", cx + 110, cy + 104, cw - 116, "left", 0.74, { 0.75, 0.75, 0.82 })
        else
            LobbyUI.text("미보유", cx + 110, cy + 50, cw - 116, "left", 0.8, { 0.6, 0.6, 0.68 })
        end
        LobbyUI.text(p.role, cx + 8, cy + 136, cw - 16, "center", 0.72, { p.color[1], p.color[2], p.color[3] })
    end

    LobbyUI.panel(12, 644, 696, 476)
    local pr = Account.pets[pid]
    local has = (pr ~= nil) and pr.owned
    local il = imgs.th[pid]
    if il then
        if has then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.38, 0.39, 0.45) end
        love.graphics.draw(il, 40, 672, 0, 150 / il:getWidth(), 150 / il:getHeight())
    end
    love.graphics.setColor(0.99, 0.82, 0.35); love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", 40, 672, 150, 150, 12); love.graphics.setLineWidth(1)
    LobbyUI.text(pd.name, 210, 676, 480, "left", 1.15, { 1, 0.95, 0.75 })
    if not has then
        LobbyUI.text("아직 없는 펫이에요", 210, 724, 480, "left", 0.95, { 0.7, 0.7, 0.78 })
        LobbyUI.text("상점의 펫 알에서 얻을 수 있어요.\n같은 펫이 또 나오면 그 펫의 조각이 돼요.", 40, 860, 640, "center", 0.95, { 0.9, 0.88, 0.8 })
        LobbyUI.button(FORGE_PET_BTN.x, FORGE_PET_BTN.y, FORGE_PET_BTN.w, FORGE_PET_BTN.h, "★ 승급", "gray", false, 1.1)
        return
    end
    local star = MetaSys.petStar(pr)
    starRow(210, 718, star, ST.max, 34, { 1, 0.82, 0.25 })
    LobbyUI.text("★" .. star, 410, 722, 120, "left", 1.0, { 1, 0.85, 0.35 })
    local cur = MetaSys.petStarBonusPct(pr)
    local st = MetaSys.petStarStep(pr)
    local bx, by, bw = 28, 846, 664
    love.graphics.setColor(0.11, 0.11, 0.19, 0.88)
    love.graphics.rectangle("fill", bx, by, bw, 168, 14)
    if not st then
        LobbyUI.text("펫 효과 · 전투 펫 체력/공격 +" .. cur .. "%", 210, 770, 480, "left", 0.85, { 0.45, 1, 0.5 })
        LobbyUI.text("최고 ★" .. ST.max .. " 달성!", bx, by + 60, bw, "center", 1.2, { 1, 0.85, 0.35 })
        LobbyUI.button(FORGE_PET_BTN.x, FORGE_PET_BTN.y, FORGE_PET_BTN.w, FORGE_PET_BTN.h, "최고 ★", "purple", false, 1.1)
        return
    end
    local nxtPct = cur + ST.bonusPerStar
    LobbyUI.text("펫 효과 · 전투 펫 체력/공격", 210, 766, 480, "left", 0.8, { 0.85, 0.85, 0.9 })
    LobbyUI.text("+" .. cur .. "%  →  +" .. nxtPct .. "%", 210, 794, 480, "left", 0.95, { 0.45, 1, 0.5 })
    local sh = pr.shards or 0
    local okSh = sh >= st.need
    local okGold = (Account.gold or 0) >= st.gold
    LobbyUI.text("★" .. star .. " → ★" .. (star + 1) .. " 승급", bx + 16, by + 12, bw - 32, "left", 1.0, { 1, 0.86, 0.45 })
    LobbyUI.bar(bx + 16, by + 52, 380, 30, sh / math.max(1, st.need), okSh and { 0.35, 0.95, 0.4 } or { 0.30, 0.70, 1.0 })
    LobbyUI.text("조각 " .. sh .. " / " .. st.need, bx + 16, by + 67 - fh * 0.85 / 2, 380, "center", 0.85)
    LobbyUI.text("비용 " .. st.gold .. "G", bx + 412, by + 67 - fh * 0.9 / 2, 236, "left", 0.9, okGold and { 1.00, 0.88, 0.42 } or { 0.98, 0.52, 0.41 })
    LobbyUI.text("성공 " .. st.rate .. "%", bx + 16, by + 98, 200, "left", 0.9, (st.rate >= 100) and { 0.6, 1, 0.6 } or { 1, 0.75, 0.45 })
    local failTxt = "실패 없음"
    if st.rate < 100 then failTxt = "실패하면 조각 " .. st.lose .. "개 잃음 (펫 · ★ 유지)" end
    LobbyUI.text(failTxt, bx + 180, by + 100, bw - 196, "left", 0.8, (st.rate < 100) and { 1, 0.55, 0.45 } or { 0.75, 0.75, 0.8 })
    local why = ""
    if not okSh then why = "조각이 " .. (st.need - sh) .. "개 더 필요해요 (펫 알에서 중복 펫 → 조각)"
    elseif not okGold then why = "골드가 부족해요" end
    if why ~= "" then LobbyUI.text(why, bx + 16, by + 134, bw - 32, "left", 0.78, { 1, 0.6, 0.45 }) end
    LobbyUI.button(FORGE_PET_BTN.x, FORGE_PET_BTN.y, FORGE_PET_BTN.w, FORGE_PET_BTN.h, "★ 승급", "gold", okSh and okGold, 1.1)
end

local function drawForgeTab(Account)
    MetaSys.init(Account)
    MetaSys.migratePets(Account)
    LobbyUI.button(FORGE_MODE_A.x, FORGE_MODE_A.y, FORGE_MODE_A.w, FORGE_MODE_A.h, "부적 강화 · 합성", (HeroInv.forgeMode == "amulet") and "gold" or "gray", true, 1.0)
    if MetaSys.PETS_ENABLED then
        LobbyUI.button(FORGE_MODE_P.x, FORGE_MODE_P.y, FORGE_MODE_P.w, FORGE_MODE_P.h, "펫 조각 승급", (HeroInv.forgeMode == "pet") and "gold" or "gray", true, 1.0)
    else HeroInv.forgeMode = "amulet" end
    if HeroInv.forgeMode == "pet" then drawForgePet(Account) else drawForgeAmulet(Account) end
end

local function forgeTabClick(Account, x, y)
    if isInside(x, y, FORGE_MODE_A.x, FORGE_MODE_A.y, FORGE_MODE_A.w, FORGE_MODE_A.h) then HeroInv.forgeMode = "amulet"; return end
    if MetaSys.PETS_ENABLED and isInside(x, y, FORGE_MODE_P.x, FORGE_MODE_P.y, FORGE_MODE_P.w, FORGE_MODE_P.h) then HeroInv.forgeMode = "pet"; return end
    if HeroInv.forgeMode == "pet" then
        for i, p in ipairs(MetaSys.PET_DEFS) do
            local cx, cy, cw, ch = forgePetCellRect(i)
            if isInside(x, y, cx, cy, cw, ch) then HeroInv.forgePetSel = p.id; return end
        end
        if isInside(x, y, FORGE_PET_BTN.x, FORGE_PET_BTN.y, FORGE_PET_BTN.w, FORGE_PET_BTN.h) then
            local pid = forgePetId(Account)
            local pr = Account.pets[pid]
            if pr and pr.owned then HeroInv.forgePetStar(Account, pid)
            else setToast("아직 없는 펫이에요. 상점의 펫 알에서 얻을 수 있어요!", { 1, 0.65, 0.45 }, 2.4) end
        end
        return
    end
    local list = HeroInv.forgeAmuletList(Account)
    local maxPage = math.max(1, math.ceil(#list / HeroInv.FORGE_PER_PAGE))
    if isInside(x, y, FORGE_PREV.x, FORGE_PREV.y, FORGE_PREV.w, FORGE_PREV.h) then
        if HeroInv.forgePage > 1 then HeroInv.forgePage = HeroInv.forgePage - 1 end
        return
    end
    if isInside(x, y, FORGE_NEXT.x, FORGE_NEXT.y, FORGE_NEXT.w, FORGE_NEXT.h) then
        if HeroInv.forgePage < maxPage then HeroInv.forgePage = HeroInv.forgePage + 1 end
        return
    end
    local startIdx = (HeroInv.forgePage - 1) * HeroInv.FORGE_PER_PAGE + 1
    for cell = 0, HeroInv.FORGE_PER_PAGE - 1 do
        local cx, cy, cw, ch = forgeCellRect(cell)
        if isInside(x, y, cx, cy, cw, ch) then
            local e = list[startIdx + cell]
            if e then HeroInv.forgeSel = e.item end
            return
        end
    end
    local sel = forgeSelItem(Account)
    if not sel then return end
    if isInside(x, y, FORGE_ENH_BTN.x, FORGE_ENH_BTN.y, FORGE_ENH_BTN.w, FORGE_ENH_BTN.h) then
        HeroInv.forgeEnhance(Account, sel)
    elseif isInside(x, y, FORGE_FUSE_BTN.x, FORGE_FUSE_BTN.y, FORGE_FUSE_BTN.w, FORGE_FUSE_BTN.h) then
        HeroInv.forgeFuse(Account, sel)
    end
end

-- 망치질 연출 (화면 전체 위에)
local function drawForgeAnim(Account)
    local A = HeroInv.forgeAnim
    if not A then return end
    local t = A.t
    local REV = HeroInv.FORGE_REVEAL_T
    local fh = love.graphics.getFont():getHeight()
    local IM = forgeImgs()
    love.graphics.setColor(0.06, 0.03, 0.10, math.min(0.86, t * 5))
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    LobbyUI.panel(30, 236, 660, 784, "dark")
    love.graphics.setColor(0.09, 0.09, 0.15, 0.80)
    love.graphics.rectangle("fill", 62, 268, 596, 720, 16)
    local cx, cy = 360, 640
    -- 실패 흔들림
    local shake = 0
    if not A.ok and t >= REV and t < REV + 0.35 then shake = math.sin(t * 90) * 10 * (1 - (t - REV) / 0.35) end
    -- 마지막 망치 이후 (흔들림)
    local hitShake = 0
    for _, ht in ipairs(HeroInv.FORGE_HIT_T) do
        if t >= ht and t < ht + 0.08 and t < REV then hitShake = math.sin(t * 120) * 4 end
    end
    local ax = cx + shake + hitShake
    -- 성공: 금빛 번쩍 + 빛줄기
    if A.ok and t >= REV then
        local k = t - REV
        local rc = A.col
        love.graphics.setColor(rc[1], rc[2], rc[3], 0.22 + 0.08 * math.sin(t * 8))
        love.graphics.circle("fill", cx, cy - 90 - math.min(1, k * 3) * 60, 150 + 30 * math.min(1, k * 3))
        love.graphics.setColor(1.00, 0.94, 0.63, 0.35)
        for j = 0, 11 do
            local a = j * math.pi / 6 + t * 0.8
            local ry = cy - 90 - math.min(1, k * 3) * 60
            love.graphics.polygon("fill", cx, ry, cx + math.cos(a - 0.08) * 260, ry + math.sin(a - 0.08) * 260, cx + math.cos(a + 0.08) * 260, ry + math.sin(a + 0.08) * 260)
        end
    end
    -- 모루
    local anvilY = cy + 70
    if IM.anvil then
        love.graphics.setColor(1, 1, 1)
        local sc = 320 / IM.anvil:getWidth()
        love.graphics.draw(IM.anvil, ax, anvilY, 0, sc, sc, IM.anvil:getWidth() / 2, IM.anvil:getHeight() * 0.35)
    else
        love.graphics.setColor(0.23, 0.23, 0.29)
        love.graphics.polygon("fill", ax - 150, anvilY - 30, ax + 110, anvilY - 30, ax + 170, anvilY - 60, ax + 130, anvilY + 10, ax - 110, anvilY + 10, ax - 150, anvilY - 10)
        love.graphics.setColor(0.31, 0.32, 0.37)
        love.graphics.rectangle("fill", ax - 140, anvilY - 50, 250, 24, 6)
        love.graphics.setColor(0.19, 0.20, 0.26)
        love.graphics.polygon("fill", ax - 60, anvilY + 10, ax + 40, anvilY + 10, ax + 70, anvilY + 110, ax - 90, anvilY + 110)
        love.graphics.setColor(0.16, 0.16, 0.22)
        love.graphics.rectangle("fill", ax - 120, anvilY + 104, 220, 26, 8)
    end
    -- 모루 위 물건 (부적 / 펫)
    local iy = anvilY - 96
    if t >= REV then
        local k = math.min(1, (t - REV) * 3)
        if A.ok then iy = iy - k * 90 end
    end
    local function drawThing(x, y, r)
        if A.item then
            drawTalismanIcon(A.item, x, y, r)
        elseif A.petId then
            local th = petImgs().th[A.petId]
            if th then
                if A.ok or t < REV then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.54, 0.54, 0.60) end
                love.graphics.draw(th, x - r, y - r, 0, r * 2 / th:getWidth(), r * 2 / th:getHeight())
            else
                local pc = MetaSys.PET_BY_ID[A.petId].color
                love.graphics.setColor(pc[1], pc[2], pc[3]); love.graphics.circle("fill", x, y, r)
            end
        end
    end
    local thingR = 54
    if A.ok and t >= REV then thingR = 54 + math.min(1, (t - REV) * 3) * 20 end
    drawThing(ax, iy, thingR)
    if not A.ok and t >= REV then
        love.graphics.setColor(0.30, 0.30, 0.35, 0.45)
        love.graphics.rectangle("fill", ax - thingR, iy - thingR, thingR * 2, thingR * 2, thingR * 0.35)
    end
    -- 망치 (오른쪽 위에서 내려침)
    if t < REV + 0.1 then
        local ang = -1.1
        for _, ht in ipairs(HeroInv.FORGE_HIT_T) do
            local d = t - ht
            if d >= -0.12 and d < 0 then ang = -1.1 + (1 + d / 0.12) * 1.25 end
            if d >= 0 and d < 0.14 then ang = 0.15 - (d / 0.14) * 1.25 end
        end
        local px, py = cx + 250, cy - 10
        love.graphics.push()
        love.graphics.translate(px, py)
        love.graphics.rotate(ang)
        if IM.hammer then
            love.graphics.setColor(1, 1, 1)
            local sc = 230 / IM.hammer:getWidth()
            love.graphics.draw(IM.hammer, -230, -IM.hammer:getHeight() * sc * 0.5, 0, sc, sc)
        else
            love.graphics.setColor(0.51, 0.32, 0.19)
            love.graphics.rectangle("fill", -170, -9, 180, 18, 6)
            love.graphics.setColor(0.45, 0.47, 0.51)
            love.graphics.rectangle("fill", -230, -40, 72, 80, 10)
            love.graphics.setColor(0.66, 0.67, 0.71)
            love.graphics.rectangle("fill", -226, -36, 20, 72, 6)
        end
        love.graphics.pop()
    end
    -- 불꽃 (망치가 칠 때마다)
    for hi, ht in ipairs(HeroInv.FORGE_HIT_T) do
        local d = t - ht
        if d >= 0 and d < 0.4 and t < REV + 0.2 then
            for j = 1, 12 do
                local a = -math.pi / 2 + ((j * 37 + hi * 53) % 100) / 100 * 2.6 - 1.3
                local sp = 180 + ((j * 71 + hi * 13) % 60) * 3
                local sxp = ax - 10 + math.cos(a) * sp * d
                local syp = iy + 40 + math.sin(a) * sp * d + 400 * d * d
                local al = 1 - d / 0.4
                if IM.spark then
                    love.graphics.setColor(1, 1, 1, al)
                    local ssc = 26 / IM.spark:getWidth()
                    love.graphics.draw(IM.spark, sxp, syp, 0, ssc, ssc, IM.spark:getWidth() / 2, IM.spark:getHeight() / 2)
                else
                    love.graphics.setColor(1.00, 0.88, 0.37, al)
                    love.graphics.circle("fill", sxp, syp, 5)
                    love.graphics.setColor(1.00, 0.98, 0.70, al)
                    love.graphics.circle("fill", sxp, syp, 2.5)
                end
            end
        end
    end
    -- 실패: 회색 연기
    if not A.ok and t >= REV then
        local k = t - REV
        for j = 1, 7 do
            local a = j * 0.9
            local d = 30 + k * 120
            local r = 26 + k * 70 + (j % 3) * 8
            love.graphics.setColor(0.54, 0.54, 0.58, math.max(0, 0.55 - k * 0.6))
            love.graphics.circle("fill", ax + math.cos(a) * d, iy + 10 - k * 80 + math.sin(a) * d * 0.5, r)
        end
    end
    -- 결과 글씨
    if t >= REV then
        local k = math.min(1, (t - REV) * 5)
        local sc = 2.2 * (0.6 + 0.4 * k)
        if A.ok then
            if t < REV + 0.25 then
                love.graphics.setColor(1.00, 0.89, 0.43, 0.6 * (1 - (t - REV) / 0.25))
                love.graphics.rectangle("fill", 0, 0, 720, 1280)
            end
            LobbyUI.text(A.title, 0, 300 - fh * sc / 2, 720, "center", sc, { 1, 0.88, 0.3 })
        else
            LobbyUI.text(A.title, 0, 300 - fh * sc / 2, 720, "center", sc, { 0.72, 0.72, 0.76 })
        end
        LobbyUI.text(A.sub, 30, 900, 660, "center", 1.0, A.ok and { 1, 0.95, 0.8 } or { 0.8, 0.8, 0.84 })
        LobbyUI.text("눌러서 닫기", 0, 960, 720, "center", 0.8, { 0.7, 0.7, 0.75 })
    else
        LobbyUI.text("두드리는 중...", 0, 300, 720, "center", 1.3, { 1, 0.85, 0.5 })
        LobbyUI.text("눌러서 건너뛰기", 0, 960, 720, "center", 0.8, { 0.7, 0.7, 0.75 })
    end
end

-- v0.17: 내용 영역 변환 (예전 y 130~1200 → 화면 y 186~1120)
HeroInv.CS = 0.873
HeroInv.CX = (720 - 720 * 0.873) / 2
HeroInv.CY = 186
function HeroInv.tabList(Account)
    if true then   -- v0.37.0 영웅 · 부적 · 대장간 삭제: 보상 상자 탭만
        return { { id = "chest", label = "보상 상자 (" .. (Account.pendingChests or 0) .. ")" } }
    end
    local petLabel = "펫"
    if not MetaSys.petsUnlocked(Account) then petLabel = "펫 (Lv." .. MetaSys.PET_UNLOCK_HERO_LV .. ")" end
    if not MetaSys.PETS_ENABLED then   -- v0.32.1 펫 시스템 삭제: 펫 탭 없음
        return { { id = "hero", label = "영웅 · 부적" }, { id = "chest", label = "보상 상자 (" .. (Account.pendingChests or 0) .. ")" }, { id = "forge", label = "대장간" } }
    end
    return { { id = "hero", label = "영웅 · 부적" }, { id = "pet", label = petLabel }, { id = "chest", label = "보상 상자 (" .. (Account.pendingChests or 0) .. ")" }, { id = "forge", label = "대장간" } }   -- v0.24.0 대장간 탭
end

function HeroInv.draw(Account, UI, Assets, PortraitW, PortraitH)
    HeroInv._assets = Assets
    HeroInv.init(Account)
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)

    -- v0.17: 군대 화면과 같은 바탕 · 위 바 · 탭 + 내용은 위 바와 하단 메뉴 사이에 맞춰 축소
    LobbyUI.drawScreenBg()
    if HeroInv.migrateMsg then
        setToast(HeroInv.migrateMsg, { 1.0, 0.88, 0.4 }, 4.0)
        HeroInv.migrateMsg = nil
    end
    UI.lobbyStyle = true
    -- v0.18: 영웅 · 펫 탭은 화면 좌표로 바로 그림 (상자 탭만 예전 축소 좌표)
    if HeroInv.activeTab == "hero" then
        drawHeroGearTab(Account, UI, Assets)
    elseif HeroInv.activeTab == "pet" then
        drawPetTab(Account, UI)
    elseif HeroInv.activeTab == "forge" then   -- v0.24.0
        drawForgeTab(Account)
    end
    love.graphics.push()
    love.graphics.translate(HeroInv.CX, HeroInv.CY)
    love.graphics.scale(HeroInv.CS, HeroInv.CS)
    love.graphics.translate(0, -130)
    if HeroInv.activeTab == "select" then
        drawHeroSelectTab(Account, UI)
    elseif HeroInv.activeTab == "hero" or HeroInv.activeTab == "pet" or HeroInv.activeTab == "forge" then
        -- 위에서 그림
    elseif HeroInv.activeTab == "units" then
        drawUnitsTab(Account, UI)
    elseif HeroInv.activeTab == "skill" then
        drawSkillTab(Account, UI)
    else
        drawChestTab(Account, UI)
    end
    love.graphics.pop()
    UI.lobbyStyle = false
    LobbyUI.drawTopBar(Account)
    local at = HeroInv.activeTab
    if at ~= "chest" and at ~= "pet" and at ~= "forge" then at = "hero" end
    if at == "pet" and not MetaSys.PETS_ENABLED then at = "hero" end
    LobbyUI.drawTabs(HeroInv.tabList(Account), at)

    -- 하단 안내 토스트 바
    if HeroInv.toastTimer > 0 then
        local a = math.min(1, HeroInv.toastTimer)
        love.graphics.setColor(0.09, 0.10, 0.18, 0.92 * a)
        -- v0.21.4 아래 버튼(장착·강화·합성·판매)을 가리지 않게 탭 바로 아래로
        love.graphics.rectangle("fill", 40, 178, 640, 56, 14)
        love.graphics.setColor(0.99, 0.82, 0.35, 0.8 * a)
        love.graphics.setLineWidth(2); love.graphics.rectangle("line", 40, 178, 640, 56, 14); love.graphics.setLineWidth(1)
        local fh = love.graphics.getFont():getHeight()
        LobbyUI.text(HeroInv.toastMsg, 52, 206 - fh / 2, 616, "center", 1.0, { HeroInv.toastColor[1], HeroInv.toastColor[2], HeroInv.toastColor[3], a })
    end
    -- v0.24.0 대장간 망치질 연출 (맨 위)
    drawForgeAnim(Account)

    love.graphics.pop()
end

-- === 입력 처리 ===

function HeroInv.mousepressed(x, y, button, Account)
    if button ~= 1 then return end
    HeroInv.init(Account)
    -- v0.24.0 대장간 연출 중에는 다른 입력 막음 (누르면 건너뛰기 / 닫기)
    if HeroInv.forgeAnim then
        HeroInv.forgeAnimTap()
        return
    end

    -- v0.17: 위 탭 → 그 아래 내용은 축소 좌표를 예전 좌표로 되돌려 처리
    local t = LobbyUI.tabHit(HeroInv.tabList(Account), x, y)
    if t then
        if t ~= HeroInv.activeTab then HeroInv.toastTimer = 0 end   -- v0.24.0 다른 탭 알림이 남아 가리지 않게
        HeroInv.activeTab = t
        return
    end
    if y < LobbyUI.SCREEN_TOP then return end
    if HeroInv.activeTab == "hero" then heroTabClick(Account, x, y); return end
    if HeroInv.activeTab == "pet" then petTabClick(Account, x, y); return end
    if HeroInv.activeTab == "forge" then forgeTabClick(Account, x, y); return end
    x = (x - HeroInv.CX) / HeroInv.CS
    y = (y - HeroInv.CY) / HeroInv.CS + 130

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
            local rws = HeroInv.openOneChest(Account)
            if rws then MetaSys.revealVictoryChest(Account, HeroInv, rws) end   -- v0.21.3 여는 연출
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
