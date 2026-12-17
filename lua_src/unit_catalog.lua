-- Realm Blitz 유닛 카드 목록 (unit_catalog.lua) — v0.31.0
-- 카드로 쓰는 모든 유닛을 한곳에 적는다: 종족(카드 색) · 그림(크래프트픽스 판타지 군대 킷) · 능력치 · 비용 · 설명.
-- 새 유닛은 이 표에 한 줄 추가하면 카드 · 전투 · 그림이 모두 따라온다 (전투는 base 유닛의 동작을 그대로 씀).
--   art: 사람 병사는 킷 폴더 이름(등급 1~4 그림이 따로 있음), 고블린 · 해골은 적 그림 번호(그림 1장)
--   base: 공격 방식이 같은 기본 유닛 (Knight 근접 · Lancer 창 · Archer 화살 · Mage 마법 · Horseman 기병 · Special1 치유)
--   hp · atk ...: 비어 있으면 base 유닛 능력치를 그대로 씀 (예전 유닛 Knight 등은 원래 능력치)

local UnitCatalog = {}

-- 종족: 카드 바탕 색 · 이름
UnitCatalog.RACES = {
    human    = { name = "인간 왕국", color = { 0.36, 0.55, 0.82 }, dark = { 0.18, 0.28, 0.48 } },
    goblin   = { name = "고블린",   color = { 0.42, 0.66, 0.27 }, dark = { 0.20, 0.34, 0.12 } },
    skeleton = { name = "해골 군단", color = { 0.55, 0.42, 0.70 }, dark = { 0.26, 0.19, 0.36 } },
    elf      = { name = "엘프",     color = { 0.36, 0.72, 0.45 }, dark = { 0.15, 0.32, 0.20 } },   -- v0.43.1 카드만 (전투 그림 준비 중)
}

UnitCatalog.LIST = {
    -- 인간 왕국 (예전 유닛 id 그대로 + 새 유닛 3종)
    { id = "Knight",    race = "human", art = "guard",      base = "Knight",   cost = 3, kind = "보병",
      flavor = "\"이 문은 내가 지킨다.\"" },
    { id = "Swordsman", race = "human", art = "swordman",   base = "Swordsman", cost = 4, kind = "검사",
      flavor = "\"검 한 자루면 충분하다.\"" },
    { id = "Berserker", race = "human", art = "warrior",    base = "Berserker", cost = 4, kind = "전사",
      flavor = "\"피가 끓는다!\"" },
    { id = "Lancer",    race = "human", art = "pikeman",    base = "Lancer",   cost = 3, kind = "창병",
      flavor = "\"말이 빠르면 창은 길면 된다.\"" },
    { id = "Horseman",  race = "human", art = "paladin",    base = "Horseman", cost = 4, kind = "기사 · 기병",
      flavor = "\"왕의 깃발이 서는 곳에 내 창이 먼저 닿는다.\"" },
    { id = "Archer",    race = "human", art = "archer",     base = "Archer",   cost = 3, kind = "궁병",
      flavor = "\"바람을 읽는 자가 과녁을 얻는다.\"" },
    { id = "Mage",      race = "human", art = "mage",       base = "Mage",     cost = 4, kind = "마법사",
      flavor = "\"불꽃은 거짓말을 하지 않는다.\"" },
    { id = "Assassin",  race = "human", art = "assasin",    base = "Knight",   cost = 3, kind = "암살자",
      name = "암살자", hp = 120, atk = 30, def = 1, range = 32, area = 1, atkSpeed = 0.75, speed = 100, flanker = true,
      desc = "날쌘 단검으로 적 뒤쪽의 궁수와 마법사를 먼저 노립니다.", flavor = "\"그림자는 소리를 내지 않는다.\"" },
    { id = "Gladiator", race = "human", art = "gladiator",  base = "Knight",   cost = 4, kind = "검투사",
      name = "검투사", hp = 280, atk = 24, def = 7, range = 36, area = 2, atkSpeed = 1.05, speed = 70,
      desc = "철퇴를 휘둘러 한 번에 두 명을 때리는 투기장의 챔피언.", flavor = "\"함성이 들리는가!\"" },
    { id = "Skirmisher", race = "human", art = "skirmisher", base = "Archer",  cost = 3, kind = "척후병",
      name = "척후병", hp = 110, atk = 18, def = 1, range = 110, area = 1, atkSpeed = 1.00, speed = 80,
      desc = "가벼운 투창을 멀리 던지는 날쌘 척후병. 공중 유닛도 맞힙니다.", flavor = "\"먼저 보고, 먼저 던진다.\"" },
    { id = "Special1",  race = "human", art = "mage",       base = "Special1", cost = 4, kind = "성직자",
      flavor = "\"빛이 너를 지키리라.\"" },
    -- 고블린 (적 그림 E1~E8)
    { id = "gob_boar",   race = "goblin", art = "e1", base = "Horseman", cost = 4, kind = "기병",
      name = "멧돼지 기수", hp = 270, atk = 30, def = 6, range = 46, area = 2, atkSpeed = 0.90, speed = 104,
      desc = "멧돼지를 타고 들이받는 고블린 대장. 두 명을 함께 공격합니다.", flavor = "\"꾸익! 밀어붙여!\"" },
    { id = "gob_archer", race = "goblin", art = "e2", base = "Archer",   cost = 3, kind = "궁병",
      name = "고블린 궁수", hp = 80, atk = 17, def = 0, range = 130, area = 1, atkSpeed = 1.00, speed = 72,
      desc = "덤불 뒤에서 화살을 쏘는 고블린. 공중 유닛도 맞힙니다.", flavor = "\"맞았다! 맞았지?\"" },
    { id = "gob_shaman", race = "goblin", art = "e3", base = "Mage",     cost = 4, kind = "주술사",
      name = "고블린 주술사", hp = 95, atk = 24, def = 0, range = 130, area = 3, atkSpeed = 1.35, speed = 64,
      desc = "해골 지팡이로 저주의 불꽃을 날려 여러 적을 태웁니다.", flavor = "\"뼈가 말해 준다...\"" },
    { id = "gob_warrior", race = "goblin", art = "e4", base = "Knight",  cost = 3, kind = "보병",
      name = "고블린 전사", hp = 150, atk = 20, def = 2, range = 34, area = 1, atkSpeed = 0.90, speed = 80,
      desc = "낡은 방패와 굽은 칼을 든 고블린 보병.", flavor = "\"반짝이는 건 다 내 거!\"" },
    { id = "gob_spike", race = "goblin", art = "e5", base = "Swordsman", cost = 4, kind = "방패병",
      name = "가시방패 고블린", hp = 270, atk = 22, def = 9, range = 36, area = 1, atkSpeed = 1.00, speed = 70,
      desc = "가시 박힌 방패로 앞줄을 막는 고블린 탱커.", flavor = "\"찔리면 아프지롱.\"" },
    { id = "gob_brute", race = "goblin", art = "e6", base = "Berserker", cost = 5, kind = "거한",
      name = "고블린 거한", hp = 380, atk = 34, def = 4, range = 40, area = 2, atkSpeed = 1.20, speed = 66,
      desc = "뼈 몽둥이를 휘두르는 덩치 큰 고블린. 두 명을 함께 날려 버립니다.", flavor = "\"크와아아!\"" },
    { id = "gob_hammer", race = "goblin", art = "e7", base = "Berserker", cost = 4, kind = "전사",
      name = "고블린 망치병", hp = 200, atk = 29, def = 3, range = 38, area = 1, atkSpeed = 0.95, speed = 80,
      desc = "큰 나무망치로 내려찍는 고블린. 체력이 낮아지면 더 사나워집니다.", flavor = "\"쾅! 쾅! 쾅!\"" },
    { id = "gob_raptor", race = "goblin", art = "e8", base = "Horseman", cost = 5, kind = "기병",
      name = "랩터 기수", hp = 300, atk = 33, def = 5, range = 48, area = 2, atkSpeed = 0.85, speed = 112, flanker = true,
      desc = "랩터를 탄 고블린 정찰병. 아주 빠르게 적 뒤쪽으로 파고듭니다.", flavor = "\"이 녀석은 날 안 물어. 아마도.\"" },
    -- 해골 군단 (적 그림 E9~E15)
    { id = "skel_boar",   race = "skeleton", art = "e9",  base = "Horseman", cost = 4, kind = "기병",
      name = "해골 멧돼지 기수", hp = 280, atk = 30, def = 7, range = 48, area = 2, atkSpeed = 0.90, speed = 100,
      desc = "죽은 멧돼지를 탄 해골 기사. 두 명을 함께 공격합니다.", flavor = "\"...\"" },
    { id = "skel_pike",   race = "skeleton", art = "e10", base = "Lancer",  cost = 3, kind = "창병",
      name = "해골 창방패병", hp = 190, atk = 21, def = 5, range = 46, area = 1, atkSpeed = 1.05, speed = 70,
      desc = "방패 뒤에서 긴 창을 찌르는 해골 병사.", flavor = "\"딸그락.\"" },
    { id = "skel_sword",  race = "skeleton", art = "e11", base = "Knight",  cost = 3, kind = "검사",
      name = "해골 검사", hp = 160, atk = 22, def = 2, range = 34, area = 1, atkSpeed = 0.90, speed = 76,
      desc = "녹슨 칼을 든 해골 검사. 쓰러져도 다시 일어날 것 같습니다.", flavor = "\"딸그락 딸그락.\"" },
    { id = "skel_mage",   race = "skeleton", art = "e12", base = "Mage",    cost = 4, kind = "마법사",
      name = "해골 마법사", hp = 90, atk = 26, def = 0, range = 135, area = 3, atkSpeed = 1.35, speed = 62,
      desc = "보랏빛 죽음의 마법으로 여러 적을 한 번에 공격합니다.", flavor = "\"영원히 잠들어라.\"" },
    { id = "skel_archer", race = "skeleton", art = "e13", base = "Archer",  cost = 3, kind = "궁병",
      name = "해골 궁수", hp = 85, atk = 17, def = 0, range = 135, area = 1, atkSpeed = 1.05, speed = 68,
      desc = "뼈 활로 멀리서 쏘는 해골 궁수. 공중 유닛도 맞힙니다.", flavor = "\"눈은 없어도 잘 맞힌다.\"" },
    { id = "skel_spear",  race = "skeleton", art = "e14", base = "Archer",  cost = 3, kind = "투창병",
      name = "해골 투창병", hp = 100, atk = 19, def = 1, range = 110, area = 1, atkSpeed = 1.00, speed = 78,
      desc = "뼈 창을 던지는 해골 척후병.", flavor = "\"받아라!\"" },
    { id = "skel_guard",  race = "skeleton", art = "e15", base = "Swordsman", cost = 4, kind = "방패병",
      name = "해골 방패병", hp = 290, atk = 23, def = 9, range = 36, area = 1, atkSpeed = 1.00, speed = 68,
      desc = "큰 방패와 굽은 칼을 든 해골 탱커. 앞줄을 오래 버팁니다.", flavor = "\"지나갈 수 없다.\"" },
}

UnitCatalog.BY_ID = {}
for _, u in ipairs(UnitCatalog.LIST) do UnitCatalog.BY_ID[u.id] = u end

function UnitCatalog.get(id) return UnitCatalog.BY_ID[id] end
function UnitCatalog.raceInfo(race) return UnitCatalog.RACES[race] or UnitCatalog.RACES.human end
-- 종족의 카드 id 목록 (순서대로)
function UnitCatalog.ofRace(race)
    local t = {}
    for _, u in ipairs(UnitCatalog.LIST) do
        if u.race == race then table.insert(t, u.id) end
    end
    return t
end
-- 그림 종류 이름 (TeamArt 매니페스트 키): 사람 = fa_<병사>_<등급>, 고블린 · 해골 = en_<번호>
function UnitCatalog.artKind(id, grade)
    local u = UnitCatalog.BY_ID[id]
    if not u then return nil end
    if u.race == "human" then return "fa_" .. u.art .. "_" .. tostring(math.max(1, math.min(4, grade or 1))) end
    return "en_" .. u.art
end
-- 사람 병사만 등급마다 그림이 바뀜
-- v0.40.0 덩치 큰 유닛은 전장에서 더 크게 (그림 배율 · 능력치는 그대로)
UnitCatalog.SIZE = { Horseman = 1.25, Gladiator = 1.12, gob_boar = 1.25, gob_raptor = 1.35, gob_brute = 1.30, gob_spike = 1.10,
                     skel_boar = 1.25, skel_guard = 1.10 }
function UnitCatalog.sizeOf(id)
    return UnitCatalog.SIZE[id] or 1
end
function UnitCatalog.gradeArt(id)
    if type(id) == "string" and string.sub(id, 1, 4) == "elf_" then return true end   -- v0.43.1 엘프 카드 4단계 그림
    local u = UnitCatalog.BY_ID[id]
    return u ~= nil and u.race == "human"
end

return UnitCatalog
