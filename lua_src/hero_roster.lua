-- Realm Blitz 영웅 & 유닛 로스터 (hero_roster.lua)
-- v0.9.0: 인간 진영 하나만 사용 (적도 인간, 팀 색으로만 구분). 에셋 1종 = 유닛 1종.
--   병영: 전사(→ 전직: 검사 또는 광전사) · 창병(→ 전직: 기마병)
--   궁술장: 궁수 / 마법사 건물: 마법사(불·물·바람) / 캐슬(본성): 왕(최종 · 1회)
--   특수 유닛(해금 카드): 성직자(치유) · 공성 투석기
-- 내부 키: Knight = 전사 라인 기본 유닛 (기존 저장 데이터·성장 시스템 호환을 위해 키 유지)

local HeroRoster = {}

HeroRoster.ORDER = { "human" }

-- 전직: 기본 유닛 → 전직 유닛 (전직 후엔 새로 생산되는 유닛부터 바뀜)
HeroRoster.CLASS_LINE = { Knight = "warrior", Swordsman = "warrior", Berserker = "warrior", Lancer = "lancer", Horseman = "lancer", Griffin = "griffin", SkyKnight = "griffin" }
HeroRoster.LINE_BASE = { warrior = "Knight", lancer = "Lancer", griffin = "Griffin" }   -- 성장(영구 레벨업) 보너스는 라인 기본 유닛 기준

HeroRoster.HEROES = {
    human = {
        id = "human",
        name = "인간 왕국",
        title = "왕국 기사단",
        color = { 0.30, 0.72, 1.00 },
        unlockCurrency = "free",
        unlockCost = 0,
        skillName = "성광 폭격",
        skillType = "smite",
        skillDesc = "지정 범위에 강력한 성광 광역 마법 피해",
        units = {
            -- 병영
            Knight    = { name = "전사",   mark = "전", hp = 166, atk = 19, def = 2,  range = 34,  area = 1, atkSpeed = 0.95, speed = 76,  color = { 0.84, 0.86, 0.94 } },
            Lancer    = { name = "창병",   mark = "창", hp = 150, atk = 21, def = 2,  range = 44,  area = 1, atkSpeed = 1.05, speed = 74,  color = { 0.70, 0.80, 0.95 } },
            -- 전직 유닛 (전사 → 검사/광전사, 창병 → 기마병)
            Swordsman = { name = "검사",   mark = "검", hp = 262, atk = 25, def = 8,  range = 38,  area = 1, atkSpeed = 0.95, speed = 72,  color = { 0.78, 0.86, 1.00 }, traitDesc = "단단한 방어형 근접" },
            Berserker = { name = "광전사", mark = "광", hp = 205, atk = 30, def = 3,  range = 36,  area = 1, atkSpeed = 0.80, speed = 84,  color = { 0.95, 0.55, 0.40 }, trait = "berserk", traitDesc = "체력 50% 이하 시 공격력 +45%" },
            Horseman  = { name = "기마병", mark = "기", hp = 300, atk = 34, def = 9,  range = 50,  area = 2, atkSpeed = 0.90, speed = 100, color = { 1.00, 0.82, 0.30 }, traitDesc = "빠른 정예 기병 · 2명 동시 공격" },
            -- 궁술장 / 마법사 건물
            Archer    = { name = "궁수",   mark = "궁", hp = 86,  atk = 16, def = 0,  range = 135, area = 1, atkSpeed = 1.05, speed = 68,  color = { 0.35, 0.90, 0.45 }, canHitAir = true },
            Mage      = { name = "마법사", mark = "마", hp = 90,  atk = 26, def = 0,  range = 135, area = 3, atkSpeed = 1.35, speed = 64,  color = { 0.75, 0.40, 1.00 }, canHitAir = true },
            -- 캐슬: 최종 유닛 (한 판에 1회 · 주변 아군 공격·방어 오라)
            King      = { name = "영웅",   mark = "영", hp = 480, atk = 46, def = 15, range = 42,  area = 2, atkSpeed = 0.90, speed = 70,  color = { 1.00, 0.86, 0.30 }, trait = "king", traitDesc = "주변 아군 공격력 +15% · 방어력 +3" },
            -- 특수 유닛 (해금 카드)
            Special1  = { name = "성직자",     mark = "성", hp = 104, atk = 12, def = 1, range = 128, area = 2, atkSpeed = 1.30, speed = 66, color = { 1.00, 0.96, 0.70 }, trait = "healer", traitDesc = "주변 아군 체력 주기적 회복" },
            -- 그리폰 둥지 (공중 · 근접 유닛은 공격 불가 · v0.16)
            Griffin   = { name = "그리폰",       mark = "그", hp = 150, atk = 20, def = 2, range = 42, area = 1, atkSpeed = 0.85, speed = 98, color = { 1.00, 0.86, 0.45 }, isAir = true, canHitAir = true, traitDesc = "빠른 공중 돌격 · 근접 유닛은 공격 불가" },
            SkyKnight = { name = "하늘기사단장", mark = "하", hp = 290, atk = 33, def = 6, range = 62, area = 2, atkSpeed = 0.95, speed = 92, color = { 0.45, 0.75, 1.00 }, isAir = true, canHitAir = true, traitDesc = "하늘에서 창 돌격 · 충격파로 2명 동시 공격" },
            Special2  = { name = "공성 투석기", mark = "투", hp = 134, atk = 29, def = 2, range = 182, area = 2, atkSpeed = 1.60, speed = 50, color = { 0.76, 0.56, 0.34 }, trait = "siege",  traitDesc = "건물·본성에 1.8배 추가 피해" },
            -- v0.18 펫 (10단계부터 전투 참여 · 성 옆에서 출격, 쓰러지면 20초 뒤 다시 나옴)
            PetMole   = { name = "금광 두더지", mark = "두", hp = 420, atk = 30, def = 6,  range = 40,  area = 1, atkSpeed = 1.00, speed = 92, color = { 0.95, 0.80, 0.30 }, trait = "stun",     traitDesc = "맞은 적 잠깐 기절" },
            PetBoar   = { name = "전투 멧돼지", mark = "멧", hp = 720, atk = 36, def = 12, range = 40,  area = 2, atkSpeed = 1.05, speed = 86, color = { 0.90, 0.55, 0.35 }, traitDesc = "돌진 탱커 · 2명 동시 공격" },
            PetOwl    = { name = "정찰 부엉이", mark = "부", hp = 300, atk = 30, def = 2,  range = 150, area = 1, atkSpeed = 0.95, speed = 92, color = { 0.55, 0.75, 1.00 }, isAir = true, canHitAir = true, traitDesc = "공중 · 깃털 화살" },
            PetFox    = { name = "불꽃 여우",   mark = "여", hp = 330, atk = 32, def = 2,  range = 140, area = 3, atkSpeed = 1.25, speed = 80, color = { 1.00, 0.50, 0.25 }, canHitAir = true, trait = "flamer", traitDesc = "여우불 범위 공격 · 불태우기" },
            -- v0.21 강아지 형제 펫 (한 펫 안에 강아지 2마리) · 공격력은 출격할 때 영웅 공격력으로 맞춤
            PetPuppy  = { name = "나홍준·나승준", mark = "강", hp = 620, atk = 46, def = 8,  range = 40,  area = 2, atkSpeed = 0.90, speed = 96, color = { 1.00, 0.80, 0.55 }, traitDesc = "영웅과 같은 공격력 · 2명 동시 공격" },
            PetTurtle = { name = "수호 거북",   mark = "거", hp = 950, atk = 20, def = 18, range = 40,  area = 1, atkSpeed = 1.10, speed = 55, color = { 0.40, 0.85, 0.60 }, trait = "def_aura", traitDesc = "주변 아군 방어 +3" },
        }
    },
}

function HeroRoster.initAccount(Account)
    Account.ownedHeroes = { human = true }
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
