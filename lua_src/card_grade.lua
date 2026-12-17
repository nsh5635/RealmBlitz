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
-- v0.43.0 모든 카드는 일반(1단계)에서 시작 (예전 테스트용 섞인 시작 등급 삭제)
CardGrade.START = {}
-- 다음 등급으로 올리는 데 필요한 것 (등급 2 · 3 · 4): 카드 레벨 · 같은 카드 장수 · 골드
CardGrade.NEED_LEVEL = { 3, 6, 9 }
CardGrade.NEED_CARDS = { 5, 15, 30 }
CardGrade.NEED_GOLD = { 2000, 10000, 50000 }
-- 등급마다 체력 · 공격 +15% (일반 1.00 · 희귀 1.15 · 영웅 1.30 · 전설 1.45)
CardGrade.STAT_STEP = 0.15

function CardGrade.info(g) return CardGrade.INFO[g] or CardGrade.INFO[1] end

-- 계정의 카드 등급 (1~4)
function CardGrade.of(Account, id)
    local p = Account and Account.unitProgress and Account.unitProgress[id]
    if p and p.grade then return math.max(1, math.min(CardGrade.MAX, p.grade)) end
    return CardGrade.START[id] or 1
end


-- 등급에 따른 체력 · 공격 배율
function CardGrade.statMult(g)
    g = math.max(1, math.min(CardGrade.MAX, g or 1))
    return 1 + (g - 1) * CardGrade.STAT_STEP
end

-- 다음 전직에 필요한 것: { level, cards, gold, to } (이미 전설이면 nil)
function CardGrade.need(Account, id)
    local g = CardGrade.of(Account, id)
    if g >= CardGrade.MAX then return nil end
    return { level = CardGrade.NEED_LEVEL[g], cards = CardGrade.NEED_CARDS[g], gold = CardGrade.NEED_GOLD[g], to = g + 1 }
end

-- 모자란 것 한 줄 (다 갖췄으면 nil)
function CardGrade.missing(Account, id)
    local nd = CardGrade.need(Account, id)
    if not nd then return "이미 전설 등급이에요" end
    local p = Account.unitProgress and Account.unitProgress[id]
    local lv = 1
    local cards = 0
    if p and p.level then lv = p.level end
    if p and p.cards then cards = p.cards end
    if lv < nd.level then return "카드 레벨 " .. lv .. "/" .. nd.level end
    if cards < nd.cards then return "같은 카드 " .. cards .. "/" .. nd.cards .. "장" end
    if (Account.gold or 0) < nd.gold then return "골드 " .. nd.gold .. " 필요" end
    return nil
end

function CardGrade.canPromote(Account, id)
    return CardGrade.missing(Account, id) == nil
end

-- 전직: 카드 · 골드를 쓰고 등급 +1 (레벨은 그대로)
function CardGrade.promote(Account, id)
    if not CardGrade.canPromote(Account, id) then return false end
    local nd = CardGrade.need(Account, id)
    Account.unitProgress[id] = Account.unitProgress[id] or { level = 1, cards = 0 }
    local p = Account.unitProgress[id]
    p.cards = (p.cards or 0) - nd.cards
    Account.gold = (Account.gold or 0) - nd.gold
    p.grade = nd.to
    return true
end

return CardGrade
