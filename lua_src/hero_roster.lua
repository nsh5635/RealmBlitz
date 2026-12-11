-- Realm Blitz 영웅 & 유닛 로스터 (hero_roster.lua)
-- v0.9.0: 인간 진영 하나만 사용 (적도 인간, 팀 색으로만 구분). 에셋 1종 = 유닛 1종.
--   병영: 전사(→ 전직: 검사 또는 광전사) · 창병(→ 전직: 기마병)
--   궁술장: 궁수 / 마법사 건물: 마법사(불·물·바람) / 캐슬(본성): 왕(최종 · 1회)
--   특수 유닛(해금 카드): 성직자(치유) · 공성 투석기
-- 내부 키: Knight = 전사 라인 기본 유닛 (기존 저장 데이터·성장 시스템 호환을 위해 키 유지)

local HeroRoster = {}

HeroRoster.ORDER = { "human", "leo", "ella", "sera", "grom", "sylva", "morg" }   -- v0.22 영웅 6명 추가

-- 전직: 기본 유닛 → 전직 유닛 (전직 후엔 새로 생산되는 유닛부터 바뀜)
HeroRoster.CLASS_LINE = { Knight = "warrior", Swordsman = "warrior", Berserker = "warrior", Lancer = "lancer", Horseman = "lancer", Griffin = "griffin", SkyKnight = "griffin" }
HeroRoster.LINE_BASE = { warrior = "Knight", lancer = "Lancer", griffin = "Griffin" }   -- 성장(영구 레벨업) 보너스는 라인 기본 유닛 기준

HeroRoster.HEROES = {
    human = {
        id = "human",
        name = "인간 왕국",
        title = "왕국 기사단",
        color = { 0.36, 0.71, 0.92 },
        unlockCurrency = "free",
        unlockCost = 0,
        skillName = "성광 폭격",
        skillType = "smite",
        skillShout = "성광이여, 쏟아져라!",   -- v0.23.3 스킬 외침
        skillDesc = "지정 범위에 강력한 성광 광역 마법 피해",
        units = {
            -- 병영
            Knight    = { name = "전사",   mark = "전", hp = 166, atk = 19, def = 2,  range = 34,  area = 1, atkSpeed = 0.95, speed = 76,  color = { 0.84, 0.84, 0.88 } },
            Lancer    = { name = "창병",   mark = "창", hp = 150, atk = 21, def = 2,  range = 44,  area = 1, atkSpeed = 1.05, speed = 74,  color = { 0.75, 0.79, 0.85 } },
            -- 전직 유닛 (전사 → 검사/광전사, 창병 → 기마병)
            Swordsman = { name = "검사",   mark = "검", hp = 262, atk = 25, def = 8,  range = 38,  area = 1, atkSpeed = 0.95, speed = 72,  color = { 0.81, 0.84, 0.89 }, traitDesc = "단단한 방어형 근접" },
            Berserker = { name = "광전사", mark = "광", hp = 205, atk = 30, def = 3,  range = 36,  area = 1, atkSpeed = 0.80, speed = 84,  color = { 0.98, 0.54, 0.40 }, trait = "berserk", traitDesc = "체력 50% 이하 시 공격력 +45%" },
            Horseman  = { name = "기마병", mark = "기", hp = 300, atk = 34, def = 9,  range = 50,  area = 2, atkSpeed = 0.90, speed = 100, color = { 0.99, 0.82, 0.34 }, traitDesc = "빠른 정예 기병 · 2명 동시 공격" },
            -- 궁술장 / 마법사 건물
            Archer    = { name = "궁수",   mark = "궁", hp = 86,  atk = 16, def = 0,  range = 135, area = 1, atkSpeed = 1.05, speed = 68,  color = { 0.53, 0.85, 0.40 }, canHitAir = true },
            Mage      = { name = "마법사", mark = "마", hp = 90,  atk = 26, def = 0,  range = 135, area = 3, atkSpeed = 1.35, speed = 64,  color = { 0.67, 0.41, 0.93 }, canHitAir = true },
            -- 캐슬: 최종 유닛 (한 판에 1회 · 주변 아군 공격·방어 오라)
            King      = { name = "영웅",   mark = "영", hp = 480, atk = 38, def = 15, range = 42,  area = 2, atkSpeed = 0.90, speed = 70,  color = { 1.00, 0.85, 0.35 }, trait = "king", traitDesc = "주변 아군 공격력 +5% · 방어력 +3" },   -- v0.23.3 기본 영웅 약화 (공격 46 → 38, 오라 +15% → +5%)
            -- 특수 유닛 (해금 카드)
            Special1  = { name = "성직자",     mark = "성", hp = 104, atk = 12, def = 1, range = 128, area = 2, atkSpeed = 1.30, speed = 66, color = { 1.00, 0.95, 0.66 }, trait = "healer", traitDesc = "주변 아군 체력 주기적 회복" },
            -- 그리폰 둥지 (공중 · 근접 유닛은 공격 불가 · v0.16)
            Griffin   = { name = "그리폰",       mark = "그", hp = 150, atk = 20, def = 2, range = 42, area = 1, atkSpeed = 0.85, speed = 98, color = { 1.00, 0.85, 0.39 }, isAir = true, canHitAir = true, traitDesc = "빠른 공중 돌격 · 근접 유닛은 공격 불가" },
            SkyKnight = { name = "하늘기사단장", mark = "하", hp = 290, atk = 33, def = 6, range = 62, area = 2, atkSpeed = 0.95, speed = 92, color = { 0.42, 0.74, 0.93 }, isAir = true, canHitAir = true, traitDesc = "하늘에서 창 돌격 · 충격파로 2명 동시 공격" },
            Special2  = { name = "공성 투석기", mark = "투", hp = 134, atk = 29, def = 2, range = 182, area = 2, atkSpeed = 1.60, speed = 50, color = { 0.76, 0.56, 0.33 }, trait = "siege",  traitDesc = "건물·본성에 1.8배 추가 피해" },
            -- v0.18 펫 (10단계부터 전투 참여 · 성 옆에서 출격, 쓰러지면 20초 뒤 다시 나옴)
            PetMole   = { name = "금광 두더지", mark = "두", hp = 420, atk = 30, def = 6,  range = 40,  area = 1, atkSpeed = 1.00, speed = 92, color = { 0.96, 0.80, 0.32 }, trait = "stun",     traitDesc = "맞은 적 잠깐 기절" },
            PetBoar   = { name = "전투 멧돼지", mark = "멧", hp = 720, atk = 36, def = 12, range = 40,  area = 2, atkSpeed = 1.05, speed = 86, color = { 0.95, 0.53, 0.38 }, traitDesc = "돌진 탱커 · 2명 동시 공격" },
            PetOwl    = { name = "정찰 부엉이", mark = "부", hp = 300, atk = 30, def = 2,  range = 150, area = 1, atkSpeed = 0.95, speed = 92, color = { 0.46, 0.74, 0.94 }, isAir = true, canHitAir = true, traitDesc = "공중 · 깃털 화살" },
            PetFox    = { name = "불꽃 여우",   mark = "여", hp = 330, atk = 32, def = 2,  range = 140, area = 3, atkSpeed = 1.25, speed = 80, color = { 0.98, 0.52, 0.36 }, canHitAir = true, trait = "flamer", traitDesc = "여우불 범위 공격 · 불태우기" },
            -- v0.21 강아지 형제 펫 (한 펫 안에 강아지 2마리) · 공격력은 출격할 때 영웅 공격력으로 맞춤
            PetPuppy  = { name = "나홍준·나승준", mark = "강", hp = 620, atk = 46, def = 8,  range = 40,  area = 2, atkSpeed = 0.90, speed = 96, color = { 0.97, 0.80, 0.56 }, traitDesc = "영웅과 같은 공격력 · 2명 동시 공격" },
            PetTurtle = { name = "수호 거북",   mark = "거", hp = 950, atk = 20, def = 18, range = 40,  area = 1, atkSpeed = 1.10, speed = 55, color = { 0.48, 0.79, 0.48 }, trait = "def_aura", traitDesc = "주변 아군 방어 +3" },
        }
    },
}

-- v0.24.0 ===== 영웅 전용 유닛 12종 (능력치 · 특성 · 생산 건물 · 출전 칸을 모두 여기 한 곳에서 정함) =====
--   hero: 이 영웅을 해금하면 보유 (예전 저장의 해금 영웅도 바로 보유) · line: 들어가는 출전 칸 (같은 칸의 기본 유닛 대신 출전)
--   bld: 생산 건물 · base: 성장(레벨 스킬)·카드 강화를 따르는 기본 유닛 · iv: 생산 간격(초)
--   특성: def_aura(주변 아군 방어+3) · slow_shot(맞으면 둔화) · curse(맞으면 공격 약화) · healPulse(주변 아군 주기 회복)
--         charge(5초마다 돌격 피해 배수) · lifesteal(흡혈) · stun(맞으면 확률로 잠깐 묶기) · flanker(후방 원거리 우선)
--   proj: 마법탄 모양 · tint: 마법탄 색 · 영웅 연계: 자기 영웅이 출전 영웅이면 공격 +SYNERGY_ATK
HeroRoster.SYNERGY_ATK = 0.10
HeroRoster.EXCLUSIVE = {
    { id = "u_lionshield", hero = "leo", line = "warrior", bld = "barracks", base = "Knight", iv = 3.2,
      name = "사자 방패기사", mark = "방", hp = 270, atk = 20, def = 10, range = 36, area = 1, atkSpeed = 1.00, speed = 70,
      color = { 0.98, 0.70, 0.25 }, trait = "def_aura", traitDesc = "단단한 방패 · 주변 아군 방어 +3",
      tags = { "근접", "탱커" }, desc = "사자 문장의 큰 방패로 앞줄을 막습니다. 곁에 있는 아군의 방어도 올려 줍니다." },
    { id = "u_lionhalberd", hero = "leo", line = "lancer", bld = "barracks", base = "Lancer", iv = 3.4,
      name = "사자 미늘창병", mark = "미", hp = 210, atk = 26, def = 5, range = 58, area = 2, atkSpeed = 1.05, speed = 74,
      color = { 0.95, 0.65, 0.20 }, traitDesc = "긴 미늘창 · 2명 동시 공격",
      tags = { "근접", "중거리" }, desc = "창병보다 긴 미늘창으로 한 번에 두 명을 베어 넘깁니다." },
    { id = "u_frostmage", hero = "ella", line = "mage", bld = "mage_tower", base = "Mage", iv = 3.2,
      name = "서리 마법사", mark = "서", hp = 100, atk = 24, def = 1, range = 140, area = 3, atkSpeed = 1.35, speed = 64,
      color = { 0.54, 0.84, 0.93 }, canHitAir = true, trait = "slow_shot", traitDesc = "서리 광역 마법 · 맞은 적 둔화",
      proj = "p_water", tint = { 0.64, 0.89, 0.96 },
      tags = { "원거리", "광역", "대공" }, desc = "얼음 결정을 터뜨려 여러 적을 한 번에 얼리고 느리게 만듭니다." },
    { id = "u_frosthawk", hero = "ella", line = "griffin", bld = "griffin_nest", base = "Griffin", iv = 3.6,
      name = "서리 매 기수", mark = "매", hp = 165, atk = 22, def = 2, range = 42, area = 1, atkSpeed = 0.80, speed = 112,
      color = { 0.61, 0.87, 0.95 }, isAir = true, canHitAir = true, trait = "slow_shot", flanker = true, traitDesc = "아주 빠른 공중 기수 · 맞은 적 둔화",
      tags = { "공중", "근접" }, desc = "서리 매를 탄 정찰 기수. 빠르게 날아가 차가운 발톱으로 적을 느리게 만듭니다." },
    { id = "u_paladin", hero = "sera", line = "warrior", bld = "barracks", base = "Knight", iv = 3.3,
      name = "성기사", mark = "성", hp = 250, atk = 22, def = 7, range = 36, area = 1, atkSpeed = 1.00, speed = 70,
      color = { 1.00, 0.92, 0.60 }, healPulse = 10, traitDesc = "근접 · 3초마다 주변 아군 체력 회복",
      tags = { "근접", "치유" }, desc = "빛의 망치를 든 기사. 싸우면서 곁에 있는 아군을 조금씩 치유합니다." },
    { id = "u_angel", hero = "sera", line = "griffin", bld = "griffin_nest", base = "Griffin", iv = 4.0,
      name = "빛의 천사", mark = "천", hp = 170, atk = 22, def = 3, range = 120, area = 2, atkSpeed = 1.15, speed = 90,
      color = { 1.00, 0.86, 0.38 }, isAir = true, canHitAir = true, traitDesc = "공중 · 성광탄으로 2명 동시 공격",
      proj = "p_arcane", tint = { 1.00, 0.86, 0.38 },
      tags = { "공중", "원거리", "대공" }, desc = "하늘에서 성스러운 빛의 화살을 쏘아 두 적을 함께 공격합니다." },
    { id = "u_orcaxe", hero = "grom", line = "warrior", bld = "barracks", base = "Knight", iv = 3.3,
      name = "오크 도끼전사", mark = "도", hp = 230, atk = 30, def = 4, range = 38, area = 2, atkSpeed = 0.95, speed = 82,
      color = { 0.55, 0.82, 0.36 }, charge = 1.6, traitDesc = "돌격 · 2명 동시 베기 · 5초마다 강타 1.6배",
      tags = { "근접", "공격형" }, desc = "거대한 도끼를 휘두르며 돌진하는 오크 전사. 한 번에 두 명을 벱니다." },
    { id = "u_wolfrider", hero = "grom", line = "lancer", bld = "barracks", base = "Lancer", iv = 3.6,
      name = "늑대 기수", mark = "늑", hp = 240, atk = 27, def = 5, range = 44, area = 1, atkSpeed = 0.85, speed = 112,
      color = { 0.74, 0.82, 0.45 }, flanker = true, traitDesc = "아주 빠른 기병 · 뒤쪽 원거리 유닛 먼저 노림",
      tags = { "근접", "기병" }, desc = "늑대를 탄 날쌘 기수. 적진 뒤쪽의 궁수와 마법사를 먼저 노립니다." },
    { id = "u_elflongbow", hero = "sylva", line = "archer", bld = "archery", base = "Archer", iv = 3.3,
      name = "엘프 장궁수", mark = "장", hp = 95, atk = 20, def = 0, range = 185, area = 1, atkSpeed = 1.15, speed = 68,
      color = { 0.61, 0.90, 0.43 }, canHitAir = true, traitDesc = "아주 긴 사거리 · 공중 유닛도 공격",
      tags = { "원거리", "대공" }, desc = "숲의 장궁으로 누구보다 멀리서 활을 쏘는 엘프 명사수." },
    { id = "u_elfdruid", hero = "sylva", line = "mage", bld = "mage_tower", base = "Mage", iv = 3.4,
      name = "엘프 숲 마법사", mark = "숲", hp = 105, atk = 20, def = 1, range = 130, area = 2, atkSpeed = 1.40, speed = 64,
      color = { 0.59, 0.89, 0.44 }, canHitAir = true, stun = 0.30, traitDesc = "자연 마법 · 30% 확률로 덩굴이 묶음",
      proj = "p_arcane", tint = { 0.63, 0.93, 0.45 },
      tags = { "원거리", "광역", "대공" }, desc = "덩굴 마법으로 두 적을 공격하고, 가끔 땅에 묶어 잠깐 멈춰 세웁니다." },
    { id = "u_skelknight", hero = "morg", line = "warrior", bld = "barracks", base = "Knight", iv = 3.2,
      name = "해골 기사", mark = "해", hp = 250, atk = 24, def = 8, range = 36, area = 1, atkSpeed = 0.95, speed = 70,
      color = { 0.64, 0.67, 0.99 }, lifesteal = 0.20, traitDesc = "단단한 근접 · 준 피해 20% 흡혈",
      tags = { "근접", "탱커" }, desc = "죽음에서 돌아온 기사. 벨 때마다 생명력을 빨아들여 오래 버팁니다." },
    { id = "u_wraith", hero = "morg", line = "griffin", bld = "griffin_nest", base = "Griffin", iv = 4.0,
      name = "망령", mark = "망", hp = 150, atk = 26, def = 1, range = 110, area = 2, atkSpeed = 1.25, speed = 92,
      color = { 0.70, 0.48, 0.98 }, isAir = true, canHitAir = true, trait = "curse", traitDesc = "공중 · 저주탄 2명 · 맞은 적 공격 약화",
      proj = "p_arcane", tint = { 0.65, 0.41, 0.92 },
      tags = { "공중", "원거리", "대공" }, desc = "떠도는 망령. 보랏빛 저주를 날려 적의 공격력을 떨어뜨립니다." },
}
HeroRoster.EX_BY_ID = {}
HeroRoster.EX_OF_HERO = {}
HeroRoster.BASE_TYPE = {}
for _, e in ipairs(HeroRoster.EXCLUSIVE) do
    HeroRoster.EX_BY_ID[e.id] = e
    HeroRoster.EX_OF_HERO[e.hero] = HeroRoster.EX_OF_HERO[e.hero] or {}
    table.insert(HeroRoster.EX_OF_HERO[e.hero], e.id)
    HeroRoster.BASE_TYPE[e.id] = e.base
    if e.line == "warrior" or e.line == "lancer" or e.line == "griffin" then HeroRoster.CLASS_LINE[e.id] = e.line end
    HeroRoster.HEROES.human.units[e.id] = { name = e.name, mark = e.mark, hp = e.hp, atk = e.atk, def = e.def, range = e.range,
        area = e.area, atkSpeed = e.atkSpeed, speed = e.speed, color = e.color, trait = e.trait, traitDesc = e.traitDesc,
        isAir = e.isAir, canHitAir = e.canHitAir, hero = e.hero }
end
-- v0.31 카드 목록(unit_catalog)의 새 유닛 등록: 능력치가 적힌 유닛만, 공격 방식은 base 유닛을 따름
local UnitCatalog = require("unit_catalog")
for _, c in ipairs(UnitCatalog.LIST) do
    if c.hp and not HeroRoster.HEROES.human.units[c.id] then
        local b = HeroRoster.HEROES.human.units[c.base] or HeroRoster.HEROES.human.units.Knight
        local rc = UnitCatalog.raceInfo(c.race).color
        HeroRoster.HEROES.human.units[c.id] = { name = c.name, mark = string.sub(c.name, 1, 3), hp = c.hp, atk = c.atk, def = c.def,
            range = c.range, area = c.area, atkSpeed = c.atkSpeed, speed = c.speed, color = rc, trait = b.trait,
            traitDesc = c.desc, isAir = false, canHitAir = b.canHitAir }
        HeroRoster.BASE_TYPE[c.id] = c.base
        if HeroRoster.CLASS_LINE[c.base] then HeroRoster.CLASS_LINE[c.id] = HeroRoster.CLASS_LINE[c.base] end
    end
end
-- 영웅 전용 유닛 이름 ("사자 방패기사 · 사자 미늘창병") · 해금 안내 문구에 사용
function HeroRoster.exclusiveNames(heroId)
    local names = {}
    for _, eid in ipairs(HeroRoster.EX_OF_HERO[heroId] or {}) do table.insert(names, HeroRoster.EX_BY_ID[eid].name) end
    return table.concat(names, " · ")
end
-- 기본 유닛 종류 (전용 유닛 → 따르는 기본 유닛, 나머지는 그대로)
function HeroRoster.baseType(t)
    return HeroRoster.BASE_TYPE[t] or t
end

-- v0.22 새 영웅 6명 · 영웅만 다르고 이끄는 군대(유닛)는 인간 왕국과 같음
--   skillShout: 영웅이 스킬을 쓸 때 외치는 말 (v0.23.3)
--   aura: 영웅 주변(144) 아군 효과 · skillType: 영웅 광역 스킬 종류 · unlockWins 승리 수 또는 unlockGems 보석으로 해금
local NEW_HEROES = {
    { id = "leo", skillShout = "전군, 돌격하라!", auraShort = "방어 +5", name = "사자 장군 레오", title = "근접 탱커", color = { 0.95, 0.65, 0.19 },
      skillName = "전쟁 함성", skillType = "warcry", skillDesc = "범위 피해 + 주변 아군 6초 광폭화(공격 속도↑)",
      aura = "guard", auraDesc = "주변 아군 방어 +5", unlockWins = 10, unlockGems = 300,
      king = { hp = 640, atk = 40, def = 20, range = 42, area = 2, atkSpeed = 0.95, speed = 70 } },
    { id = "ella", skillShout = "별빛이여, 얼어붙어라!", auraShort = "원거리 공격+25%", name = "서리 마녀 엘라", title = "원거리 마법", color = { 0.49, 0.78, 0.96 },
      skillName = "별빛 낙하", skillType = "starfall", skillDesc = "넓은 범위 피해 + 3.5초 얼려서 느리게",
      aura = "arcane", auraDesc = "주변 아군 원거리 유닛 공격 +25%", unlockWins = 20, unlockGems = 450,
      king = { hp = 400, atk = 46, def = 8, range = 140, area = 3, atkSpeed = 1.30, speed = 64, canHitAir = true } },
    { id = "sera", skillShout = "빛이여, 우리를 지켜주소서!", auraShort = "체력 회복", name = "새벽의 성녀 세라", title = "지원 · 회복", color = { 1.00, 0.88, 0.41 },
      skillName = "치유의 빛", skillType = "bless", skillDesc = "약한 범위 피해 + 범위 안 아군 회복 · 건물과 본성 수리",
      aura = "heal", auraDesc = "주변 아군 체력 천천히 회복", unlockWins = 30, unlockGems = 600,
      king = { hp = 440, atk = 26, def = 10, range = 120, area = 2, atkSpeed = 1.20, speed = 66, canHitAir = true } },
    { id = "grom", skillShout = "대지여, 갈라져라!", auraShort = "근접 공격+20%", name = "오크 대족장 그롬", title = "근접 돌격", color = { 0.52, 0.82, 0.35 },
      skillName = "대지 강타", skillType = "quake", skillDesc = "강한 범위 피해 + 1초 기절",
      aura = "fury", auraDesc = "주변 아군 근접 유닛 공격 +20%", unlockWins = 45, unlockGems = 750,
      king = { hp = 560, atk = 56, def = 12, range = 42, area = 2, atkSpeed = 0.95, speed = 76 } },
    { id = "sylva", skillShout = "화살비를 퍼부어라!", auraShort = "원거리 속도+15%", name = "숲의 엘프 실바", title = "장거리 사수", color = { 0.61, 0.90, 0.43 },
      skillName = "화살비", skillType = "volley", skillDesc = "범위 안 적에게 큰 피해 · 공중 유닛은 1.5배",
      aura = "swift", auraDesc = "주변 아군 원거리 유닛 공격 속도 +15%", unlockWins = 60, unlockGems = 900,
      king = { hp = 360, atk = 40, def = 6, range = 170, area = 1, atkSpeed = 0.80, speed = 74, canHitAir = true } },
    { id = "morg", skillShout = "망자여, 일어나라!", auraShort = "해골 부활", name = "네크로맨서 모르그", title = "소환사", color = { 0.72, 0.50, 1.00 },
      skillName = "망자 소환", skillType = "raise", skillDesc = "범위 피해 + 해골 병사 2기 소환(25초)",
      aura = "soul", auraDesc = "주변에서 적이 쓰러지면 가끔 해골 병사가 일어남", unlockWins = 80, unlockGems = 1000,
      king = { hp = 420, atk = 34, def = 8, range = 120, area = 2, atkSpeed = 1.10, speed = 66, canHitAir = true } },
}
HeroRoster.HEROES.human.title = "균형형"
HeroRoster.HEROES.human.aura = "king"
HeroRoster.HEROES.human.auraDesc = "주변 아군 공격 +5% · 방어 +3"   -- v0.23.3 +15% → +5%
HeroRoster.HEROES.human.auraShort = "공격+5%"
HeroRoster.HEROES.human.name = "왕국의 영웅"
for _, d in ipairs(NEW_HEROES) do
    local units = {}
    for k, v in pairs(HeroRoster.HEROES.human.units) do units[k] = v end
    local base = HeroRoster.HEROES.human.units.King
    local kg = d.king
    units.King = { name = d.name, mark = "영", hp = kg.hp, atk = kg.atk, def = kg.def, range = kg.range, area = kg.area,
        atkSpeed = kg.atkSpeed, speed = kg.speed, color = d.color, trait = "king", traitDesc = d.auraDesc,
        canHitAir = kg.canHitAir or base.canHitAir }
    HeroRoster.HEROES[d.id] = { id = d.id, name = d.name, title = d.title, color = d.color,
        unlockCurrency = "gems", unlockCost = d.unlockGems, unlockWins = d.unlockWins,
        skillName = d.skillName, skillType = d.skillType, skillDesc = d.skillDesc, skillShout = d.skillShout,   -- v0.23.3
        aura = d.aura, auraDesc = d.auraDesc, auraShort = d.auraShort, units = units }
end

-- 승리 수를 채운 영웅은 자동으로 보유 처리
function HeroRoster.refreshUnlocks(Account)
    Account.ownedHeroes = Account.ownedHeroes or { human = true }
    local wins = (Account.stats and Account.stats.wins) or 0
    local newly = nil
    for _, hid in ipairs(HeroRoster.ORDER) do
        local h = HeroRoster.HEROES[hid]
        if h.unlockWins and wins >= h.unlockWins and not Account.ownedHeroes[hid] then
            Account.ownedHeroes[hid] = true
            newly = h
        end
    end
    return newly
end

function HeroRoster.initAccount(Account)
    Account.ownedHeroes = Account.ownedHeroes or { human = true }   -- v0.22 보유 영웅 유지 (예전엔 매번 초기화)
    Account.ownedHeroes.human = true
    if not Account.selectedHeroId or not HeroRoster.HEROES[Account.selectedHeroId] then
        Account.selectedHeroId = "human"
    end
end

function HeroRoster.getHero(heroId)
    return HeroRoster.HEROES[heroId] or HeroRoster.HEROES.human
end

function HeroRoster.getSelectedHero(Account)
    HeroRoster.initAccount(Account)
    return HeroRoster.getHero(Account.selectedHeroId)
end

function HeroRoster.getUnitSpec(heroId, unitType)
    local h = HeroRoster.getHero(heroId)
    return h.units[unitType] or HeroRoster.HEROES.human.units[unitType] or HeroRoster.HEROES.human.units.Knight
end

function HeroRoster.selectHero(Account, heroId)
    HeroRoster.initAccount(Account)
    if not Account.ownedHeroes[heroId] then return false end
    Account.selectedHeroId = heroId
    return true
end

return HeroRoster
