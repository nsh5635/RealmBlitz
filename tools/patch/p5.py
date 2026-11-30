from util import Ed
e=Ed()
# ---------- 카드 모달 (세로 · 리본 · 유닛 그림) ----------
e.func('local function drawCardModal(titleText, cards, withReroll)', r'''-- 카드 그림: 유닛 종류 / 왕 초상화 / 투석기 초상화 / 일꾼 / 방어 타워
local function drawCardArt(art, x, y, size)
    if not art then return false end
    local set = teamSet("blue")
    if not set then return false end
    love.graphics.setColor(1, 1, 1)
    if art == "King" and set.avatar then
        love.graphics.draw(set.avatar, x, y, 0, size / set.avatar:getWidth(), size / set.avatar:getHeight())
        return true
    end
    if art == "Special2" then
        local sh = TeamArt.shared()
        local av = sh and sh.catapultAvatar and sh.catapultAvatar[TeamArt.AVATAR_INDEX[teamColor("blue")] or 1]
        if av then love.graphics.draw(av, x, y, 0, size / av:getWidth(), size / av:getHeight()); return true end
    end
    if art == "tower" then
        local b = set.buildings.defense_tower
        if b then
            local iw, ih = b.img:getDimensions()
            local s = size / ih
            love.graphics.draw(b.img, x + size / 2, y, 0, s, s, iw / 2, 0)
            return true
        end
        return false
    end
    if art == "skill" then
        local sa = Assets.heroArt and Assets.heroArt[Account.selectedHeroId or "human"]
        if sa and sa.icon then love.graphics.draw(sa.icon, x, y, 0, size / sa.icon:getWidth(), size / sa.icon:getHeight()); return true end
        return Skin.ready and Skin.icon("sword", x + 8, y + 8, size - 16)
    end
    local kind = (art == "pawn") and "pawn" or TeamArt.unitKind(art, nil)
    local spr = set.units[kind]
    local a = spr and (spr.idle or spr.run)
    if not a then return false end
    -- 프레임 가운데(몸통)를 상자에 맞춤
    local fs = a.size
    local s = size / (fs * 0.55)
    love.graphics.setScissor()
    love.graphics.draw(a.img, a.quads[1], x + size / 2, y + size * 0.98, 0, s, s, fs / 2, a.footY or fs * 0.72)
    return true
end

local function drawCardModal(titleText, cards, withReroll)
    love.graphics.setColor(0, 0, 0, 0.74)
    love.graphics.rectangle("fill", 0, 0, World.winW, World.winH)

    -- 제목: 노란 큰 리본
    local _, firstY = getCardRect(1)
    local titleW, titleH = 640, 64
    local titleX, titleY = (World.winW - titleW) / 2, firstY - 96
    if not (Skin.ready and Skin.ribbon(titleX, titleY, titleW, titleH, 3)) then
        UI.drawPanel(titleX, titleY + 8, titleW, 48, 12, { 0.10, 0.13, 0.22, 0.96 }, { 0.95, 0.80, 0.32, 0.85 }, 1.5)
    end
    love.graphics.setColor(0.22, 0.12, 0.02)
    love.graphics.printf(titleText, titleX + 70, titleY + 22, titleW - 140, "center")

    for i, c in ipairs(cards) do
        local cx, cy, cw, ch = getCardRect(i)
        local hovered = UI.isHovered(cx, cy, cw, ch, false)
        local drawY = hovered and (cy - 4) or cy
        local borderCol = hovered and { 1.0, 0.95, 0.55, 1.0 }
            or (c.recommended and { 1.0, 0.88, 0.28, 1.0 } or { c.color[1], c.color[2], c.color[3], 0.9 })
        UI.drawPanel(cx, drawY, cw, ch, 14, { 0.10, 0.13, 0.20, 0.98 }, borderCol, (hovered or c.recommended) and 2.5 or 1.8)

        -- 카드 머리띠: 카드 색 작은 리본
        local ci = Skin.colorIndex(c.color)
        if not (Skin.ready and Skin.ribbonSmall(cx + 14, drawY + 8, cw - 28, 44, ci)) then
            love.graphics.setColor(c.color[1], c.color[2], c.color[3], 0.95)
            love.graphics.rectangle("fill", cx + 2, drawY + 2, cw - 4, 42, 12)
        end
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.printf(c.title, cx + 41, drawY + 19, cw - 80, "center", 0, 1.05, 1.05)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(c.title, cx + 40, drawY + 18, cw - 80, "center", 0, 1.05, 1.05)

        if c.recommended then
            love.graphics.setColor(1.0, 0.85, 0.20)
            love.graphics.rectangle("fill", cx + cw - 104, drawY - 14, 92, 24, 8)
            love.graphics.setColor(0.12, 0.08, 0.02)
            love.graphics.printf("★ 추천", cx + cw - 104, drawY - 10, 92, "center")
        end

        -- 왼쪽 그림 상자 + 오른쪽 설명
        local artX, artY, artS = cx + 22, drawY + 58, 84
        local hasArt = drawCardArt(c.art, artX, artY, artS)
        local tx = hasArt and (cx + 120) or (cx + 20)
        love.graphics.setColor(0.94, 0.96, 1.0)
        love.graphics.printf(c.desc, tx, drawY + 66, cx + cw - 20 - tx, hasArt and "left" or "center")

        local affordable = (not c.cost) or (World.blueGold >= c.cost)
        if affordable then
            love.graphics.setColor(hovered and 1 or 0.85, hovered and 0.96 or 0.9, hovered and 0.65 or 0.75)
            love.graphics.printf(hovered and "눌러서 선택" or "선택 가능", tx, drawY + ch - 34, cx + cw - 20 - tx, "right")
        else
            love.graphics.setColor(1.0, 0.5, 0.45)
            love.graphics.printf("골드 부족 (" .. c.cost .. "G)", tx, drawY + ch - 34, cx + cw - 20 - tx, "right")
        end
    end

    local closeBtn, rerollBtn = getChoiceModalButtons(withReroll)
    UI.drawButton(closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h, "닫기", { 0.22, 0.25, 0.34 }, { 0.92, 0.95, 1.0 }, UI.isHovered(closeBtn.x, closeBtn.y, closeBtn.w, closeBtn.h, false), false, 10, 1.1)
    if rerollBtn then
        local canReroll = World.blueGold >= UI.REROLL_COST
        UI.drawButton(rerollBtn.x, rerollBtn.y, rerollBtn.w, rerollBtn.h, "다시 뽑기 (" .. UI.REROLL_COST .. "G)", { 0.70, 0.22, 0.22 }, { 1, 1, 1 },
            canReroll and UI.isHovered(rerollBtn.x, rerollBtn.y, rerollBtn.w, rerollBtn.h, false), not canReroll, 10, 1.1)
    end
end
''')
# Q 배지 제거 (터치 화면) → 아이콘 아래 이름표만
e.rep('''    -- 우상단 단축키 [Q] 키캡 배지
    love.graphics.setColor(0.05, 0.07, 0.12, 0.95)
    love.graphics.rectangle("fill", x + s - 20, y - 5, 22, 18, 5)
    love.graphics.setColor(1.0, 0.86, 0.35, 0.9)
    love.graphics.rectangle("line", x + s - 20, y - 5, 22, 18, 5)
    love.graphics.setColor(1, 0.95, 0.7)
    love.graphics.printf("Q", x + s - 20, y - 4, 22, "center")
''','')
e.rep('''        love.graphics.printf(hero.targetingMode and "위치선택" or "사용가능", x - 6, y + s + 5, s + 12, "center")
    end
end''','''        love.graphics.printf(hero.targetingMode and "위치선택" or "광역 마법", x - 6, y + s + 5, s + 12, "center")
    end

    -- [왕의 돌격] 아이콘 (왕 생존 시만)
    local king = findKing("blue")
    if king then
        local kc = UI.kingSkillIcon
        local kx, ky, ks = kc.x, kc.y, kc.size
        local cd = blueState.kingChargeTimer
        UI.drawPanel(kx, ky, ks, ks, 12, { 0.08, 0.11, 0.18, 0.96 }, (cd <= 0) and { 1.0, 0.82, 0.3, 1 } or { 0.42, 0.46, 0.56, 0.8 }, 2)
        local set = teamSet("blue")
        if set and set.avatar then
            if cd <= 0 then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.5, 0.5, 0.55) end
            love.graphics.draw(set.avatar, kx + 6, ky + 6, 0, (ks - 12) / set.avatar:getWidth(), (ks - 12) / set.avatar:getHeight())
        end
        if cd > 0 then
            love.graphics.setColor(1, 0.92, 0.45)
            love.graphics.printf(string.format("%.0fs", cd), kx, ky + ks / 2 - 8, ks, "center")
        end
        love.graphics.setColor(0, 0, 0, 0.65)
        love.graphics.rectangle("fill", kx - 6, ky + ks + 4, ks + 12, 18, 5)
        love.graphics.setColor(1, 0.9, 0.5)
        love.graphics.printf("왕의 돌격", kx - 6, ky + ks + 5, ks + 12, "center")
    end
end''')
e.done(); print("p5 ok")
