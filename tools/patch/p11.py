from util import Ed
e=Ed()
e.rep('''    introChestBtn = { x = PortraitW - 154, y = 192, w = 136, h = 42 },''','''    introChestBtn = { x = PortraitW - 128, y = 176, w = 110, h = 110 },''')
e.rep('''    deployBtn   = { x = PortraitW / 2 - 150, y = 1002, w = 300, h = 72 },''','''    deployBtn   = { x = PortraitW / 2 - 230, y = 968, w = 460, h = 132 },
    armyBtns    = { { id = "hero", label = "영웅", sub = "장비 · 레벨 성장" }, { id = "units", label = "병사", sub = "유닛 영구 강화" }, { id = "skill", label = "스킬", sub = "광역 마법 · 왕의 돌격 · 속성" } },''')
# 군대 카드
e.rep('''    love.graphics.print(curHeroDef.name .. " Lv." .. (Account.heroLevel or 1) .. "  (계정 Lv." .. Account.level .. ")", 138, 108)
    love.graphics.setColor(Account.loggedIn and 0.30 or 0.95, Account.loggedIn and 0.92 or 0.35, Account.loggedIn and 0.52 or 0.35)
    love.graphics.circle("fill", 144, 144, 5)
    love.graphics.setColor(0.86, 0.92, 1.0)
    love.graphics.print("영웅 카드 " .. (Account.heroCards or 0) .. "장 · 스테이지 " .. Account.stage, 155, 135)
    love.graphics.setColor(heroCardHov and 0.24 or 0.16, heroCardHov and 0.46 or 0.30, heroCardHov and 0.72 or 0.50)
    love.graphics.rectangle("fill", 138, 168, 224, 30, 8)
    love.graphics.setColor(1.0, 0.95, 0.60)
    love.graphics.printf("클릭: 영웅 인벤토리 · 강화 ▶", 142, 175, 216, "center")''','''    love.graphics.setColor(1.0, 0.9, 0.5)
    love.graphics.print("나의 군대", 138, 106, 0, 1.15, 1.15)
    love.graphics.setColor(0.86, 0.92, 1.0)
    local ms = Account.matchStats or { wins = 0, losses = 0 }
    love.graphics.print("왕 Lv." .. (Account.heroLevel or 1) .. " · 계정 Lv." .. Account.level .. " · " .. ms.wins .. "승 " .. ms.losses .. "패", 138, 135)
    love.graphics.setColor(heroCardHov and 0.24 or 0.16, heroCardHov and 0.46 or 0.30, heroCardHov and 0.72 or 0.50)
    love.graphics.rectangle("fill", 138, 168, 224, 30, 8)
    love.graphics.setColor(1.0, 0.95, 0.60)
    love.graphics.printf("영웅 · 병사 · 스킬 ▶", 142, 175, 216, "center")''')
# 보물 상자 버튼
e.rep('''    local cb = UI.introChestBtn
    local chests = Account.pendingChests or 0
    UI.drawButton(cb.x, cb.y, cb.w, cb.h,
        "보상 상자 (" .. chests .. ")",
        chests > 0 and { 0.88, 0.62, 0.12 } or { 0.16, 0.20, 0.28 },
        chests > 0 and { 0.12, 0.07, 0.01 } or { 0.78, 0.84, 0.94 },
        noModal and UI.isHovered(cb.x, cb.y, cb.w, cb.h, true), false, 11)''','''    -- 보물 상자 (받을 보상이 있으면 열린 상자가 빛나며 통통 튐)
    local cb = UI.introChestBtn
    local chests = Account.pendingChests or 0
    local cim = Assets.ui and ((chests > 0) and Assets.ui.chestOpen or Assets.ui.chestClosed)
    if cim then
        local hov = noModal and UI.isHovered(cb.x, cb.y, cb.w, cb.h, true)
        local bounce = (chests > 0) and math.abs(math.sin(love.timer.getTime() * 3)) * 6 or 0
        love.graphics.setColor(0, 0, 0, 0.25); love.graphics.ellipse("fill", cb.x + cb.w / 2, cb.y + cb.h - 6, cb.w * 0.42, 8)
        love.graphics.setColor(1, 1, 1)
        local s = (cb.w / cim:getWidth()) * (hov and 1.06 or 1)
        love.graphics.draw(cim, cb.x + cb.w / 2, cb.y + cb.h - bounce, 0, s, s, cim:getWidth() / 2, cim:getHeight())
        if chests > 0 then
            love.graphics.setColor(0.95, 0.22, 0.22); love.graphics.circle("fill", cb.x + cb.w - 12, cb.y + 14, 15)
            love.graphics.setColor(1, 1, 1); love.graphics.printf(tostring(chests), cb.x + cb.w - 27, cb.y + 6, 30, "center")
        end
        love.graphics.setColor(0, 0, 0, 0.55); love.graphics.rectangle("fill", cb.x + 4, cb.y + cb.h + 2, cb.w - 8, 20, 6)
        love.graphics.setColor(1, 0.92, 0.6); love.graphics.printf("보물 상자", cb.x, cb.y + cb.h + 3, cb.w, "center")
    else
        UI.drawButton(cb.x, cb.y, cb.w, 42, "보상 상자 (" .. chests .. ")", { 0.88, 0.62, 0.12 }, { 0.12, 0.07, 0.01 }, false, false, 11)
    end''')
# 출전 버튼만
i=e.s.index('''    -- 하단 메인 스테이지 & 출전 패널''')
j=e.s.index('''    -- 개발자 모드 버튼''')
e.s=e.s[:i]+'''    -- 출전 버튼 하나만 크게 (누르면 상대 찾기)
    local dep = UI.deployBtn
    local depHov = noModal and UI.isHovered(dep.x, dep.y, dep.w, dep.h, true)
    local pulse = 0.5 + 0.5 * math.sin(love.timer.getTime() * 3.2)
    love.graphics.setColor(1, 0.85, 0.3, 0.18 + 0.22 * pulse)
    love.graphics.rectangle("fill", dep.x - 12, dep.y - 12, dep.w + 24, dep.h + 24, 26)
    UI.drawButton(dep.x, dep.y, dep.w, dep.h, "", { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 }, depHov, false, 22)
    if Skin.ready then Skin.icon("sword", dep.x + 34, dep.y + 30, 72) end
    love.graphics.setColor(0.28, 0.14, 0.03)
    love.graphics.printf("출전!", dep.x + 90, dep.y + 22, (dep.w - 110) / 2.1, "center", 0, 2.1, 2.1)
    love.graphics.setColor(0.42, 0.25, 0.08)
    love.graphics.printf("1:1 대전 · 상대 찾기", dep.x + 90, dep.y + 84, dep.w - 110, "center")

'''+e.s[j:]
e.rep('''        { id = "hero",    label = "영웅",   bg = { 0.16, 0.42, 0.74 } },''','''        { id = "hero",    label = "군대",   bg = { 0.16, 0.42, 0.74 } },''')
# 매칭 화면 · 군대 메뉴는 인트로 맨 위에 덧그림
e.rep('''    if DevMenu.open then
        drawDevMenuModal()
    elseif UI.settingsModalOpen then
        drawSettingsModal()
    end

    love.graphics.pop()''','''    if DevMenu.open then
        drawDevMenuModal()
    elseif UI.settingsModalOpen then
        drawSettingsModal()
    elseif UI.armyMenuOpen then
        drawArmyMenu()
    end
    if UI.matching then drawMatchingScreen() end

    love.graphics.pop()''')
# 그리기 함수들: drawMobileIntroScreen 앞에
DRAW=r'''
-- ===== 군대 메뉴 (영웅 / 병사 / 스킬) =====
local function armyBtnRect(i) return 110, 420 + (i - 1) * 168, 500, 140 end
function drawArmyMenu()
    love.graphics.setColor(0, 0, 0, 0.72); love.graphics.rectangle("fill", 0, 0, PortraitW, PortraitH)
    UI.drawPanel(70, 300, 580, 700, 18, { 0.09, 0.12, 0.19, 0.98 }, { 0.95, 0.80, 0.30, 0.95 }, 2)
    love.graphics.setColor(1, 1, 1)
    if not (Skin.ready and Skin.ribbon(150, 270, 420, 80, 1)) then UI.drawPanel(150, 280, 420, 60, 10, { 0.12, 0.3, 0.6, 1 }, nil) end
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("군대", 150, 290, 420 / 1.5, "center", 0, 1.5, 1.5)
    local set = TeamArt.get(Account.playerColor or "Blue")
    for i, b in ipairs(UI.armyBtns) do
        local x, y, w, h = armyBtnRect(i)
        local hov = UI.isHovered(x, y, w, h, true)
        UI.drawButton(x, y, w, h, "", (i == 3) and { 0.78, 0.22, 0.24 } or { 0.20, 0.45, 0.80 }, { 1, 1, 1 }, hov, false, 16)
        local ix, iy, is = x + 22, y + 18, h - 36
        love.graphics.setColor(1, 1, 1)
        if b.id == "hero" and set and set.avatar then
            love.graphics.draw(set.avatar, ix, iy, 0, is / set.avatar:getWidth(), is / set.avatar:getHeight())
        elseif b.id == "units" and set and set.units.warrior and set.units.warrior.idle then
            local a = set.units.warrior.idle
            local sc = is / (a.size * 0.55)
            TeamArt.drawAnim(a, ix + is / 2, iy + is * 0.98, 1, sc, love.timer.getTime(), 8)
        elseif b.id == "skill" and Assets.ui and Assets.ui.skill.aoe then
            love.graphics.draw(Assets.ui.skill.aoe, ix, iy, 0, is / Assets.ui.skill.aoe:getWidth(), is / Assets.ui.skill.aoe:getHeight())
        end
        love.graphics.setColor(0, 0, 0, 0.45)
        love.graphics.print(b.label, ix + is + 26, y + 26, 0, 1.9, 1.9)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(b.label, ix + is + 24, y + 24, 0, 1.9, 1.9)
        love.graphics.setColor(0.9, 0.95, 1)
        love.graphics.print(b.sub, ix + is + 26, y + 84)
    end
    UI.drawButton(230, 924, 260, 54, "닫기", { 0.22, 0.25, 0.34 }, { 1, 1, 1 }, UI.isHovered(230, 924, 260, 54, true), false, 10, 1.1)
end

-- ===== 매칭 화면 (코믹한 상대 찾기) =====
function drawMatchingScreen()
    local m = UI.matching
    if not m then return end
    local W, H = PortraitW, PortraitH
    local t = m.t
    love.graphics.setColor(0.04, 0.05, 0.09, 0.86); love.graphics.rectangle("fill", 0, 0, W, H)
    UI.drawPanel(40, 210, W - 80, 820, 20, { 0.10, 0.12, 0.20, 0.98 }, { 0.95, 0.8, 0.3, 0.95 }, 2)
    love.graphics.setColor(1, 1, 1)
    local myColor = Account.playerColor or "Blue"
    local mySet = TeamArt.get(myColor)
    if not m.found then
        if Skin.ready then Skin.ribbon(110, 176, W - 220, 84, 3) end
        love.graphics.setColor(0.25, 0.14, 0.03)
        local dots = string.rep(".", math.floor(t * 3) % 4)
        love.graphics.printf("상대를 찾는 중" .. dots, 110, 198, (W - 220) / 1.35, "center", 0, 1.35, 1.35)
        -- 가운데: 레이더 + 두리번거리는 왕
        local cx, cy = W / 2, 520
        love.graphics.setColor(0.2, 0.55, 0.35, 0.35); love.graphics.circle("fill", cx, cy, 170)
        love.graphics.setColor(0.4, 1, 0.6, 0.55); love.graphics.setLineWidth(2)
        love.graphics.circle("line", cx, cy, 170); love.graphics.circle("line", cx, cy, 115); love.graphics.circle("line", cx, cy, 60)
        local ang = t * 2.6
        for k = 0, 10 do
            local a2 = ang - k * 0.05
            love.graphics.setColor(0.5, 1, 0.65, 0.5 - k * 0.045)
            love.graphics.line(cx, cy, cx + math.cos(a2) * 170, cy + math.sin(a2) * 170)
        end
        love.graphics.setLineWidth(1)
        -- 레이더에 잡혔다 사라지는 점들
        for k = 1, 5 do
            local ph = (t * 0.7 + k * 0.37) % 1
            local r = 40 + (k * 31) % 120
            local a3 = k * 1.9 + math.floor(t * 0.7 + k * 0.37) * 2.3
            love.graphics.setColor(1, 0.4, 0.35, 1 - ph)
            love.graphics.circle("fill", cx + math.cos(a3) * r, cy + math.sin(a3) * r, 6)
        end
        if mySet and mySet.avatar then
            local s = 120 / mySet.avatar:getWidth()
            local look = (math.floor(t * 1.3) % 2 == 0) and 1 or -1
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(mySet.avatar, cx, cy, math.sin(t * 5) * 0.06, s * look, s, mySet.avatar:getWidth() / 2, mySet.avatar:getHeight() / 2)
            -- 머리 위 물음표
            love.graphics.setColor(1, 0.95, 0.5)
            local qy = cy - 92 - math.abs(math.sin(t * 4)) * 10
            love.graphics.print("?", cx + 40, qy, 0, 2.4, 2.4)
            love.graphics.print("?", cx - 64, qy + 10, 0, 1.6, 1.6)
        end
        -- 아래: 일꾼이 돋보기 들고 뛰어다니고, 양이 쫓아감
        local pawn = mySet and mySet.units.pawn
        local runY = 790
        local px = 60 + ((t * 150) % (W - 40))
        if pawn and pawn.run then
            love.graphics.setColor(0, 0, 0, 0.25); love.graphics.ellipse("fill", px, runY, 18, 5)
            love.graphics.setColor(1, 1, 1)
            TeamArt.drawAnim(pawn.run, px, runY, 1, 0.55, t, 12)
            -- 돋보기
            love.graphics.setColor(0.45, 0.28, 0.12); love.graphics.setLineWidth(5)
            love.graphics.line(px + 22, runY - 46, px + 38, runY - 62); love.graphics.setLineWidth(3)
            love.graphics.setColor(0.85, 0.95, 1, 0.45); love.graphics.circle("fill", px + 46, runY - 70, 13)
            love.graphics.setColor(0.95, 0.8, 0.3); love.graphics.circle("line", px + 46, runY - 70, 13); love.graphics.setLineWidth(1)
        end
        local sh = TeamArt.shared()
        local sheep = sh and sh.sheep and (sh.sheep.move or sh.sheep.idle)
        if sheep then
            local sx = px - 120
            if sx < 40 then sx = sx + (W - 40) end
            love.graphics.setColor(1, 1, 1)
            TeamArt.drawAnim(sheep, sx, runY + 4, 1, 0.55, t, 10)
            love.graphics.setColor(1, 1, 1)
            love.graphics.print("메에~", sx - 20, runY - 70)
        end
        -- 스쳐 지나가는 아이디 (슬롯머신)
        UI.drawPanel(110, 846, W - 220, 64, 12, { 0.05, 0.07, 0.12, 0.98 }, { 0.4, 0.8, 1, 0.8 }, 1.5)
        love.graphics.setColor(0.7, 0.9, 1)
        love.graphics.printf("탐색: " .. (m.shown or "?"), 120, 866, W - 240, "center")
        love.graphics.setColor(0.85, 0.9, 1)
        love.graphics.printf(MATCH_TIPS[m.tip] or "", 60, 928, W - 120, "center")
        love.graphics.setColor(0.7, 0.75, 0.85)
        love.graphics.printf(string.format("경과 %02d:%02d", math.floor(t / 60), math.floor(t % 60)), 60, 956, W - 120, "center")
        UI.drawButton(W / 2 - 110, 986, 220, 52, "취소", { 0.22, 0.25, 0.34 }, { 1, 1, 1 }, UI.isHovered(W / 2 - 110, 986, 220, 52, true), false, 10)
    else
        -- 상대 발견! VS 화면
        local f = m.found
        local k = math.min(1, m.foundT / 0.35)
        if Skin.ready then Skin.ribbon(90, 176, W - 180, 90, 2) end
        love.graphics.setColor(1, 0.97, 0.9)
        love.graphics.printf("상대 발견!", 90, 196, (W - 180) / 1.7, "center", 0, 1.7, 1.7)
        local enemyColor = TeamArt.enemyColorFor(myColor, math.random(1, 4))
        World.matchEnemyColor = World.matchEnemyColor or enemyColor
        local eSet = TeamArt.get(World.matchEnemyColor)
        local function card(x, avatar, name, sub, col, dir)
            local ox = (1 - k) * 300 * dir
            UI.drawPanel(x + ox, 330, 280, 420, 16, { 0.08, 0.10, 0.16, 0.98 }, col, 2.5)
            if avatar then
                love.graphics.setColor(1, 1, 1)
                love.graphics.draw(avatar, x + ox + 40, 360, 0, 200 / avatar:getWidth(), 200 / avatar:getHeight())
            end
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(name, x + ox + 10, 590, 260 / 1.2, "center", 0, 1.2, 1.2)
            love.graphics.setColor(0.85, 0.9, 1)
            love.graphics.printf(sub, x + ox + 10, 636, 260, "center")
        end
        local ms = Account.matchStats or { wins = 0, losses = 0 }
        card(60, mySet and mySet.avatar, "나", "Lv." .. Account.level .. "\n" .. ms.wins .. "승 " .. ms.losses .. "패", { 0.4, 0.7, 1, 1 }, -1)
        card(W - 340, eSet and eSet.avatar, f.name, "[" .. f.country .. "]  Lv." .. f.level .. "\n" .. f.wins .. "승", { 1, 0.45, 0.4, 1 }, 1)
        local vs = 1 + math.max(0, 0.4 - m.foundT) * 2
        love.graphics.setColor(1, 0.85, 0.25)
        love.graphics.printf("VS", W / 2 - 60, 500, 120 / (2.6 * vs), "center", 0, 2.6 * vs, 2.6 * vs)
        love.graphics.setColor(0.9, 0.95, 1)
        local mi = StageMaps.load(f.mapIndex)
        love.graphics.printf("맵: " .. ((mi and mi.name) or "?") .. "  ·  날씨: " .. (StageMaps.WEATHER_LABEL[StageMaps.weatherFor(f.mapIndex)] or "맑음"), 60, 800, W - 120, "center")
        love.graphics.setColor(1, 0.9, 0.5)
        love.graphics.printf("곧 전투가 시작됩니다... " .. math.max(0, math.ceil(2.2 - m.foundT)), 60, 840, W - 120, "center")
    end
end
'''
e.rep('''local function drawMobileIntroScreen()''',DRAW+'''
local function drawMobileIntroScreen()''')
# ---------- 입력 ----------
e.rep('''    local hc = UI.introHeroCard
    if isInsideRect(x, y, hc.x, hc.y, hc.w, hc.h) then
        HeroInv.openScreen("hero", Account)
        return
    end''','''    if UI.armyMenuOpen then
        for i, b in ipairs(UI.armyBtns) do
            local bx, by, bw, bh = armyBtnRect(i)
            if isInsideRect(x, y, bx, by, bw, bh) then
                UI.armyMenuOpen = false
                HeroInv.openScreen(b.id, Account)
                return
            end
        end
        if isInsideRect(x, y, 230, 924, 260, 54) or not isInsideRect(x, y, 70, 300, 580, 700) then UI.armyMenuOpen = false end
        return
    end

    local hc = UI.introHeroCard
    if isInsideRect(x, y, hc.x, hc.y, hc.w, hc.h) then
        UI.armyMenuOpen = true
        return
    end''')
e.rep('''    local stg = UI.stageUpBtn
    if isInsideRect(x, y, stg.x, stg.y, stg.w, stg.h) then
        onStageUp()
        return
    end

    local dep = UI.deployBtn
    if isInsideRect(x, y, dep.x, dep.y, dep.w, dep.h) then
        resetGame("prep")
        return
    end''','''    local dep = UI.deployBtn
    if isInsideRect(x, y, dep.x, dep.y, dep.w, dep.h) then
        startMatching()
        return
    end''')
e.rep('''            if nid == "hero" then
                HeroInv.openScreen("hero", Account)''','''            if nid == "hero" then
                UI.armyMenuOpen = true''')
e.rep('''        if key == "return" or key == "space" then
            resetGame("prep")''','''        if UI.matching then
            if key == "escape" then UI.matching = nil end
            return
        end
        if UI.armyMenuOpen then
            if key == "escape" then UI.armyMenuOpen = false end
            return
        end
        if key == "return" or key == "space" then
            startMatching()''')
e.rep('''    if World.gamePhase == "title" and not DevEditor.active then
        local sx = love.graphics.getWidth() / PortraitW
        local sy = love.graphics.getHeight() / PortraitH''','''    if World.gamePhase == "title" and not DevEditor.active then
        local sx = love.graphics.getWidth() / PortraitW
        local sy = love.graphics.getHeight() / PortraitH
        if UI.matching then
            -- 매칭 중에는 취소 버튼만
            local vx, vy = x / sx, y / sy
            if not UI.matching.found and isInsideRect(vx, vy, PortraitW / 2 - 110, 986, 220, 52) then UI.matching = nil; SFX.play("click") end
            return
        end''')
e.done(); print("p11 ok")
