-- Realm Blitz 카드 등급 (card_grade.lua) — v0.31.0
-- 레벨(강화 수치)과 등급(4단계)을 따로 둔다. 등급이 오르면 카드 그림과 전장 유닛 그림이 함께 바뀐다
-- (판타지 군대 킷의 Lv0~Lv3 그림 = 등급 1~4).
-- 이 모듈은 등급 데이터만 맡는다: 이름 · 색 · 별 수 · 그림 단계 · 계정의 카드 등급 읽기/올리기.

local CardGrade = {}

CardGrade.MAX = 4
-- 등급별 표시 (색 = 카드 테두리, stars = 유형줄 별 수)
CardGrade.INFO = {
    { name = "일반", color = { 0.43, 0.59, 0.78 }, stars = 1 },
    { name = "희귀", color = { 0.94, 0.59, 0.16 }, stars = 2 },
    { name = "영웅", color = { 0.64, 0.36, 0.86 }, stars = 3 },
    { name = "전설", color = { 0.98, 0.78, 0.22 }, stars = 4, rainbow = true },
}
-- 처음 등급 (계정에 기록이 없을 때). 테스트 동안 네 등급을 모두 볼 수 있게 섞어 둠
CardGrade.START = { Knight = 1, Archer = 1, Lancer = 2, Swordsman = 2, Mage = 3, Berserker = 3, Horseman = 4, Special1 = 2, Special2 = 1,
                    Griffin = 2, SkyKnight = 4 }
-- 다음 등급으로 올리는 데 필요한 카드 레벨 (등급 2 · 3 · 4)
CardGrade.NEED_LEVEL = { 3, 6, 9 }

function CardGrade.info(g) return CardGrade.INFO[g] or CardGrade.INFO[1] end

-- 계정의 카드 등급 (1~4)
function CardGrade.of(Account, id)
    local p = Account and Account.unitProgress and Account.unitProgress[id]
    if p and p.grade then return math.max(1, math.min(CardGrade.MAX, p.grade)) end
    return CardGrade.START[id] or 1
end

-- 그림 단계 (킷 폴더 Lv0~Lv3)
function CardGrade.artStep(g) return math.max(0, math.min(3, (g or 1) - 1)) end

function CardGrade.canPromote(Account, id)
    local g = CardGrade.of(Account, id)
    if g >= CardGrade.MAX then return false end
    local p = Account.unitProgress and Account.unitProgress[id]
    local lv = 1
    if p and p.level then lv = p.level end
    return lv >= CardGrade.NEED_LEVEL[g]
end

function CardGrade.promote(Account, id)
    if not CardGrade.canPromote(Account, id) then return false end
    Account.unitProgress[id] = Account.unitProgress[id] or { level = 1, cards = 0 }
    Account.unitProgress[id].grade = CardGrade.of(Account, id) + 1
    return true
end

return CardGrade
