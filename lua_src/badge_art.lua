-- Deckhold 배지 깃발 10종 (badge_art.lua) — v0.36.1
-- 로비 왼쪽 위 이름 띠 위의 깃발 + 메달. 그림은 art/ui_kit/badges/badge_NN.png
-- (uiconcept/gen/badges10.py가 킷 병사 초상으로 만듦 · 깃발 + 메달이 한 장).
-- 그림 한 장의 논리 크기는 470 × 162, 그중 깃발 본체 폭이 452, 깃발 윗선이 y = 8.
-- 하는 일: 배지 목록 · 고른 배지 찾기 · 배지 그리기 (고르는 화면은 ProfileView 담당).

local BadgeArt = {}

BadgeArt.LIST = {
    { id = "b01", name = "왕국 기사" },
    { id = "b02", name = "숲의 명궁" },
    { id = "b03", name = "대마법사" },
    { id = "b04", name = "그림자 단검" },
    { id = "b05", name = "철벽 창병" },
    { id = "b06", name = "투기장 챔피언" },
    { id = "b07", name = "성기사단" },
    { id = "b08", name = "붉은 광전사" },
    { id = "b09", name = "바다 검객" },
    { id = "b10", name = "북방 창기병" },
}
BadgeArt.DEFAULT = "b01"
BadgeArt.SRC_W = 470      -- 그림 한 장의 논리 폭
BadgeArt.SRC_H = 162
BadgeArt.BANNER_W = 452   -- 그중 깃발 본체 폭
BadgeArt.TOP = 8          -- 깃발 윗선

BadgeArt.imgs = {}

local function indexOf(id)
    for i, b in ipairs(BadgeArt.LIST) do
        if b.id == id then return i end
    end
    return 1
end

-- 계정에 저장된 배지 (없거나 모르는 값이면 기본)
function BadgeArt.current(Account)
    local id = Account and Account.badgeId
    local i = indexOf(id)
    return BadgeArt.LIST[i].id
end

function BadgeArt.nameOf(id)
    return BadgeArt.LIST[indexOf(id)].name
end

local function imageOf(id)
    local i = indexOf(id)
    if BadgeArt.imgs[i] == nil then
        BadgeArt.imgs[i] = false
        local path = string.format("art/ui_kit/badges/badge_%02d.png", i)
        if love.filesystem.getInfo(path) then
            local ok, im = pcall(love.graphics.newImage, path)
            if ok and im then BadgeArt.imgs[i] = im end
        end
    end
    return BadgeArt.imgs[i]
end

-- 깃발 본체 왼쪽 위가 (x, y), 본체 폭이 bannerW가 되게 그림. 그린 배율을 돌려줌.
function BadgeArt.draw(id, x, y, bannerW, alpha)
    local im = imageOf(id)
    if not im then return 1 end
    local s = bannerW / BadgeArt.BANNER_W
    local k = s * BadgeArt.SRC_W / im:getWidth()
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(im, x, y - BadgeArt.TOP * s, 0, k, k)
    return s
end

return BadgeArt
