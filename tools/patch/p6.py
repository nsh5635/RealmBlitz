from util import Ed
e=Ed()
i=e.s.find('drawBattleScreen = function()')
assert i>0
new=r'''drawBattleScreen = function()
    love.graphics.setColor(0.28, 0.50, 0.52)
    love.graphics.rectangle("fill", 0, 0, LandscapeW, LandscapeH)
    love.graphics.push()
    love.graphics.translate(-math.floor(World.camX), 0)

    -- ① 바닥: 세로 맵 배경 그림(지형·나무·바위 포함) → 없으면 타일 지형
    local bg = nil
    if World.bgPath then
        World.bgCache = World.bgCache or {}
        if World.bgCache[World.bgPath] == nil then
            local ok, im = false, nil
            if love.filesystem.getInfo(World.bgPath) then ok, im = pcall(love.graphics.newImage, World.bgPath) end
            World.bgCache[World.bgPath] = ok and im or false
        end
        bg = World.bgCache[World.bgPath] or nil
    end
    if bg then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(bg, 0, 0, 0, World.bgScale, World.bgScale)
    elseif not drawGround() then
        love.graphics.setColor(0.28, 0.51, 0.24)
        love.graphics.rectangle("fill", 0, 0, World.mapW, World.mapH)
    end
    local drawScenery = (bg == nil)   -- 배경 그림에 나무·바위·덤불이 이미 그려져 있음

    -- ② 바닥에 붙은 것들: 덤불, 빈 슬롯 표시
    if drawScenery then for _, b in ipairs(World.bushes) do drawBush(b) end end

    local bc, rc = teamRGB("blue"), teamRGB("red")
    if hasValidSpot(World.blueDefenseSpot) and not blueState.hasDefenseTower then
        love.graphics.setColor(bc[1], bc[2], bc[3], 0.22); love.graphics.rectangle("fill", World.blueDefenseSpot.x - 34, World.blueDefenseSpot.y - 30, 68, 60, 8)
        love.graphics.setColor(bc[1], bc[2], bc[3], 0.80); love.graphics.rectangle("line", World.blueDefenseSpot.x - 34, World.blueDefenseSpot.y - 30, 68, 60, 8)
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.printf("방어탑", World.blueDefenseSpot.x - 34, World.blueDefenseSpot.y - 8, 68, "center")
    end
    if hasValidSpot(World.redDefenseSpot) and not redState.hasDefenseTower then
        love.graphics.setColor(rc[1], rc[2], rc[3], 0.22); love.graphics.rectangle("fill", World.redDefenseSpot.x - 34, World.redDefenseSpot.y - 30, 68, 60, 8)
        love.graphics.setColor(rc[1], rc[2], rc[3], 0.75); love.graphics.rectangle("line", World.redDefenseSpot.x - 34, World.redDefenseSpot.y - 30, 68, 60, 8)
    end
    for _, pair in ipairs({ { World.blueSlots, bc }, { World.redSlots, rc } }) do
        for _, slot in ipairs(pair[1]) do
            if not slot.building then
                local c = pair[2]
                love.graphics.setColor(c[1], c[2], c[3], 0.20); love.graphics.rectangle("fill", slot.x - 30, slot.y - 30, 60, 60, 8)
                love.graphics.setColor(c[1], c[2], c[3], 0.65); love.graphics.rectangle("line", slot.x - 30, slot.y - 30, 60, 60, 8)
            end
        end
    end

    -- ③ 깊이 정렬 그리기 (발 위치 y가 작은 것부터 → 앞에 있는 것이 위에 그려짐)
    local list = {}
    local function push(y, fn, a, b) list[#list + 1] = { y = y, fn = fn, a = a, b = b } end
    if drawScenery then
        for _, r in ipairs(World.rocks) do push(r.y + 6, drawRock, r) end
        for _, d in ipairs(World.decos or {}) do push(d.y, drawDeco, d) end
        for _, t in ipairs(World.trees) do push(t.y + 16, function(tt) drawTree(tt.x, tt.y, tt.kind) end, t) end
    end
    for _, s in ipairs(World.sheep or {}) do push(s.y + 4, drawSheep, s) end
    for _, gm in ipairs({ World.blueMinePos, World.redMinePos }) do push(gm.y + 20, drawMine, gm) end
    push(World.blueBasePos.y + 40, drawBase, "blue")
    push(World.redBasePos.y + 40, drawBase, "red")
    for _, slot in ipairs(World.blueSlots) do if slot.building then push(slot.y + 30, drawBuilding, slot, "blue") end end
    for _, slot in ipairs(World.redSlots) do if slot.building then push(slot.y + 30, drawBuilding, slot, "red") end end
    for _, w in ipairs(World.workers) do push(w.y + 12, drawWorker, w) end
    for _, u in ipairs(World.units) do push(u.y + 14 + (u.isAir and 40 or 0), drawUnit, u) end
    if not World.HERO_FIXED then
        push(hero.y + 24, function() drawHeroEntity(hero, true, Assets.frames[Assets.currentFrame]); MetaSys.drawBattlePet(Account, hero) end)
        push(redHero.y + 24, function() drawHeroEntity(redHero, false, Assets.frames[1]) end)
    end
    table.sort(list, function(p, q) return p.y < q.y end)
    for _, it in ipairs(list) do it.fn(it.a, it.b) end

    -- ④ 투사체 · 스프라이트 이펙트
    drawProjectilesAndFx()

    for _, fx in ipairs(World.areaEffects) do
        local ratio = fx.timer / fx.maxTimer
        if fx.sprite then
            local n = #fx.frames
            local idx = math.min(n, math.floor((1 - ratio) * n) + 1)
            local _, _, fw = fx.frames[idx]:getViewport()
            local s = fx.radius / (fw * 0.31)
            if fx.enemyTint then love.graphics.setColor(1, 0.45, 0.7) else love.graphics.setColor(1, 1, 1) end
            love.graphics.setBlendMode("add")
            love.graphics.draw(fx.sprite, fx.frames[idx], fx.x, fx.y, 0, s, s, fw * 0.5, fw * 0.65)
            love.graphics.setBlendMode("alpha")
        else
            love.graphics.setColor(fx.color[1], fx.color[2], fx.color[3], 0.35 * ratio); love.graphics.circle("fill", fx.x, fx.y, fx.radius)
            love.graphics.setColor(fx.color[1], fx.color[2], fx.color[3], 0.9 * ratio); love.graphics.setLineWidth(3); love.graphics.circle("line", fx.x, fx.y, fx.radius); love.graphics.setLineWidth(1)
        end
    end

    love.graphics.setLineWidth(3)
    for _, line in ipairs(World.attackLines) do
        love.graphics.setColor(line.color[1], line.color[2], line.color[3], line.timer / 0.14)
        love.graphics.line(line.x1, line.y1, line.x2, line.y2)
    end
    love.graphics.setLineWidth(1)

    if hero.targetingMode then
        local vmx, vmy = UI.getMousePos(false)
        local mx, my = vmx + World.camX, vmy
        love.graphics.setColor(1, 0.6, 0.2, 0.25); love.graphics.circle("fill", mx, my, hero.aoeRadius)
        love.graphics.setColor(1, 0.7, 0.2, 0.9); love.graphics.setLineWidth(2); love.graphics.circle("line", mx, my, hero.aoeRadius); love.graphics.setLineWidth(1)
    end

    drawClouds()

    for _, p in ipairs(World.popups) do
        love.graphics.setColor(0, 0, 0, 0.5 * math.min(1, p.timer))
        love.graphics.printf(p.text, p.x - 69, p.y + 1, 140, "center")
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], math.min(1, p.timer))
        love.graphics.printf(p.text, p.x - 70, p.y, 140, "center")
    end

    love.graphics.pop()

    -- ===== 위 HUD: 적군 정보 · 타이머 · 자동전투 · 항복 (나무 탁자) =====
    local W = LandscapeW
    local bCurW, bTotW = getWorkerCurrentAndTotal("blue")
    local rCurW, rTotW = getWorkerCurrentAndTotal("red")
    local bUnits, rUnits = countUnits("blue"), countUnits("red")
    local hudB, hudR = teamRGB("blue"), teamRGB("red")
    if Skin.ready then
        love.graphics.setColor(1, 1, 1)
        Skin.nine(Skin.sheets.wood, 0, 0, W, 98, 0.5)
    else
        love.graphics.setColor(0.05, 0.08, 0.13, 0.92); love.graphics.rectangle("fill", 0, 0, W, 98)
    end
    -- 적군 카드 (왼쪽)
    love.graphics.setColor(hudR[1], hudR[2], hudR[3]); love.graphics.rectangle("fill", 18, 16, 6, 66, 3)
    love.graphics.setColor(1, 0.75, 0.72)
    love.graphics.print("적군 (" .. (TeamArt.NAMES[teamColor("red")] or "") .. ") · AI Lv." .. Account.aiLevel, 32, 14)
    if Skin.ready then Skin.icon("gold", 30, 36, 26) end
    love.graphics.setColor(1, 0.9, 0.6)
    love.graphics.print(World.redGold .. "G", 60, 40, 0, 1.1, 1.1)
    love.graphics.setColor(1, 0.86, 0.84)
    love.graphics.print("일꾼 " .. rCurW .. "/" .. rTotW .. " · 건물 " .. countBuildings("red") .. "/" .. getMaxBuildings("red"), 32, 66)

    -- 타이머 & 병력 힘겨루기 (가운데)
    local mins, secs = math.floor(World.gameTimer / 60), math.floor(World.gameTimer % 60)
    local clkX, clkY, clkW, clkH = 250, 10, 220, 78
    UI.drawPanel(clkX, clkY, clkW, clkH, 12, { 0.10, 0.12, 0.20, 0.97 }, World.spawnEnabled and { 0.95, 0.82, 0.35, 0.85 } or { 1.0, 0.32, 0.32, 0.98 }, 1.8)
    love.graphics.setColor(World.spawnEnabled and 1.0 or 1.0, World.spawnEnabled and 0.95 or 0.38, World.spawnEnabled and 0.65 or 0.38)
    love.graphics.printf(World.spawnEnabled and string.format("%02d:%02d  ·  STG %d", mins, secs, Account.stage) or "2배속 결판!", clkX, clkY + 14, clkW / 1.1, "center", 0, 1.1, 1.1)
    local totU = bUnits + rUnits
    local blueRatio = (totU > 0) and (bUnits / totU) or 0.5
    love.graphics.setColor(hudR[1], hudR[2], hudR[3], 0.9); love.graphics.rectangle("fill", clkX + 22, clkY + 40, clkW - 44, 8, 4)
    love.graphics.setColor(hudB[1], hudB[2], hudB[3], 0.95); love.graphics.rectangle("fill", clkX + 22, clkY + 40, (clkW - 44) * blueRatio, 8, 4)
    love.graphics.setColor(0.9, 0.95, 1.0)
    love.graphics.printf("아군 " .. bUnits .. "  vs  " .. rUnits .. " 적군", clkX, clkY + 52, clkW, "center")

    -- 자동전투 · 항복 (오른쪽)
    local canToggleAuto = (World.gamePhase == "prep" or World.gamePhase == "battle") and (not anyModalOpen())
    local ab = UI.autoBattleBtn
    UI.drawButton(ab.x, ab.y, ab.w, ab.h, UI.autoBattle and "자동전투 ON" or "자동전투 OFF",
        UI.autoBattle and { 0.14, 0.62, 0.44 } or { 0.18, 0.23, 0.34 }, { 1, 1, 1 },
        canToggleAuto and UI.isHovered(ab.x, ab.y, ab.w, ab.h, false), not canToggleAuto, 9)
    local canSurrender = (World.gamePhase == "prep" or World.gamePhase == "battle") and (not anyModalOpen())
    UI.drawButton(UI.surrenderBtn.x, UI.surrenderBtn.y, UI.surrenderBtn.w, UI.surrenderBtn.h, "항복",
        { 0.78, 0.20, 0.22 }, { 1, 1, 1 }, canSurrender and UI.isHovered(UI.surrenderBtn.x, UI.surrenderBtn.y, UI.surrenderBtn.w, UI.surrenderBtn.h, false), not canSurrender, 8)
    if World.mapInfo and World.mapInfo.name then
        love.graphics.setColor(0.95, 0.9, 0.75)
        love.graphics.printf(World.mapInfo.name, 480, 60, 136, "right")
    end

    -- 안내 배너 (상단 HUD 바로 아래)
    if hero.targetingMode then
        UI.drawPanel(30, 104, W - 60, 46, 10, { 0.08, 0.10, 0.16, 0.92 }, { 1.0, 0.72, 0.22, 0.9 }, 1.5)
        love.graphics.setColor(1, 0.82, 0.30); love.graphics.printf("광역 마법: 전장의 목표 위치를 누르세요 (아이콘을 다시 누르면 취소)", 40, 118, W - 80, "center")
    elseif UI.drawBanner.timer > 0 then
        local alpha = math.min(1, UI.drawBanner.timer)
        UI.drawPanel(20, 104, W - 40, 50, 10, { 0.07, 0.10, 0.16, 0.90 * alpha }, { UI.drawBanner.color[1], UI.drawBanner.color[2], UI.drawBanner.color[3], 0.75 * alpha }, 1.5)
        love.graphics.setColor(UI.drawBanner.color[1], UI.drawBanner.color[2], UI.drawBanner.color[3], alpha)
        love.graphics.printf(UI.drawBanner.text, 34, 115, W - 68, "center")
    end

    -- ===== 아래 HUD: 아군 정보 (골드 · 일꾼 · 건물 · 본성 체력) =====
    local hy = 1196
    if Skin.ready then
        love.graphics.setColor(1, 1, 1)
        Skin.nine(Skin.sheets.wood, 0, hy, W, LandscapeH - hy, 0.5)
    else
        love.graphics.setColor(0.05, 0.08, 0.13, 0.92); love.graphics.rectangle("fill", 0, hy, W, LandscapeH - hy)
    end
    love.graphics.setColor(hudB[1], hudB[2], hudB[3]); love.graphics.rectangle("fill", 18, hy + 14, 6, 56, 3)
    if Skin.ready then Skin.icon("gold", 30, hy + 12, 30) end
    love.graphics.setColor(1, 0.92, 0.4)
    love.graphics.print(World.blueGold .. "G", 64, hy + 14, 0, 1.3, 1.3)
    love.graphics.setColor(0.82, 0.94, 1.0)
    local respawnInfo = (#World.blueWorkerRespawnQueue > 0 and World.spawnEnabled) and (" (복귀 " .. string.format("%.0f", World.blueWorkerRespawnQueue[1]) .. "s)") or ""
    love.graphics.print("일꾼 " .. bCurW .. "/" .. bTotW .. respawnInfo .. " · 건물 " .. countBuildings("blue") .. "/" .. getMaxBuildings("blue"), 32, hy + 50)
    -- 아군 본성 체력 (오른쪽)
    local bRatio = math.max(0, World.blueBaseHp / baseMax("blue"))
    love.graphics.setColor(0.95, 0.9, 0.75)
    love.graphics.print("본성", 330, hy + 30)
    if not (Skin.ready and Skin.bar(372, hy + 14, 330, 52, bRatio, hudB)) then
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", 372, hy + 30, 330, 16, 4)
        love.graphics.setColor(hudB[1], hudB[2], hudB[3]); love.graphics.rectangle("fill", 374, hy + 32, 326 * bRatio, 12, 3)
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(math.ceil(World.blueBaseHp) .. " / " .. baseMax("blue"), 372, hy + 31, 330, "center")

    -- 영웅 광역 마법 · 왕의 돌격 아이콘 (왼쪽 가운데)
    drawHeroSkillIcon()

    -- 건설·강화 버튼 (오른쪽 중하단, 살 수 있을 때 테두리 반짝임)
    local db = UI.drawBtn
    local canAfford = World.spawnEnabled and (World.blueGold >= db.cost) and (World.gamePhase == "prep" or World.gamePhase == "battle") and (not anyModalOpen())
    local label = (not World.spawnEnabled) and "건설\n종료" or ("건설·강화\n" .. db.cost .. "G~")
    UI.drawButton(db.x, db.y, db.w, db.h, "", { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 },
        canAfford and UI.isHovered(db.x, db.y, db.w, db.h, false), not canAfford, 14)
    love.graphics.setColor(canAfford and 0.22 or 0.4, canAfford and 0.12 or 0.36, canAfford and 0.03 or 0.32)
    love.graphics.printf(label, db.x, db.y + 22, db.w / 1.15, "center", 0, 1.15, 1.15)
    if canAfford then
        local pulse = 0.5 + 0.5 * math.sin(love.timer.getTime() * 6)
        love.graphics.setColor(1, 0.95, 0.4, 0.35 + 0.55 * pulse)
        love.graphics.setLineWidth(3); love.graphics.rectangle("line", db.x - 4, db.y - 4, db.w + 8, db.h + 8, 14); love.graphics.setLineWidth(1)
    end

    if UI.choiceModalOpen then
        drawCardModal("건설 · 강화 — 1장을 고르세요 (보유 " .. World.blueGold .. "G)", UI.currentChoices, true)
    elseif UI.elementModalOpen then
        drawCardModal("마법사 속성 선택 (100G)", {
            { title = "불 속성 (100G)", desc = "교전 시 지속 피해\n(화상 도트 데미지)", color = { 1.0, 0.4, 0.2 }, art = "Mage" },
            { title = "물 속성 (100G)", desc = "교전 시 이동속도 및\n공격속도 둔화", color = { 0.4, 0.85, 1.0 }, art = "Mage" },
            { title = "바람 속성 (100G)", desc = "공격력 증가\n사정거리 +45 / 범위 +1", color = { 0.35, 0.95, 0.8 }, art = "Mage" }
        })
    elseif UI.elementSkillModalOpen then
        drawCardModal("속성 기술 업그레이드 (중복불가 · 100G)", getElementDetailCards(blueState, blueState.mageElement or "fire"))
    end

    if UI.surrenderConfirmOpen then
        drawSurrenderConfirmModal()
    end

    if World.gamePhase == "gameover" then
        love.graphics.setColor(0, 0, 0, 0.78); love.graphics.rectangle("fill", 0, 0, W, LandscapeH)
        local isWin = (World.winner == "BLUE")
        local gx, gy, gw, gh = W / 2 - 300, LandscapeH / 2 - 190, 600, 380
        UI.drawPanel(gx, gy, gw, gh, 20, { 0.09, 0.12, 0.20, 0.98 }, isWin and { 1.0, 0.84, 0.28, 0.98 } or { 0.95, 0.32, 0.32, 0.95 }, 2.5)
        -- 승리 = 노랑 / 패배 = 빨강 큰 리본
        if not (Skin.ready and Skin.ribbon(gx + 60, gy - 40, gw - 120, 96, isWin and 3 or 2)) then
            love.graphics.setColor(isWin and 0.22 or 0.72, isWin and 0.52 or 0.18, isWin and 0.88 or 0.22, 0.25)
            love.graphics.rectangle("fill", gx + 2, gy + 2, gw - 4, 86, 18)
        end
        love.graphics.setColor(isWin and 0.25 or 1.0, isWin and 0.14 or 0.95, isWin and 0.02 or 0.9)
        love.graphics.printf(isWin and "승리!" or "패배", gx, gy - 8, gw / 1.8, "center", 0, 1.8, 1.8)

        love.graphics.setColor(0.88, 0.93, 1.0)
        love.graphics.printf("아군 본성 " .. math.ceil(World.blueBaseHp) .. " / " .. baseMax("blue") .. "   ·   적군 본성 " .. math.ceil(World.redBaseHp) .. " / " .. baseMax("red"), gx + 20, gy + 84, gw - 40, "center")
        local res = World.lastResult or { gold = 0, exp = 0, gems = 0 }
        local chestBtn, backBtn = getGameOverButtons()
        if isWin then
            love.graphics.setColor(0.60, 1.0, 0.75)
            local stageMsg = res.newStage and ("\n스테이지 " .. (Account.maxStage or 1) .. " 해금!") or ""
            love.graphics.printf("보상: +" .. res.exp .. " EXP · +" .. res.gold .. "G · +" .. res.gems .. " 보석 · 보상 상자 +1" .. stageMsg, gx + 20, gy + 120, gw - 40, "center")
            UI.drawButton(chestBtn.x, chestBtn.y, chestBtn.w, chestBtn.h, "승리 보상 상자 열기",
                { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 }, UI.isHovered(chestBtn.x, chestBtn.y, chestBtn.w, chestBtn.h, false), false, 12, 1.1)
        else
            love.graphics.setColor(1.0, 0.75, 0.72)
            love.graphics.printf("위로 보상 +" .. res.gold .. "G · +" .. res.exp .. " EXP\n영웅 장비와 유닛을 강화해 다시 도전하세요.", gx + 20, gy + 120, gw - 40, "center")
        end
        UI.drawButton(backBtn.x, backBtn.y, backBtn.w, backBtn.h, "인트로로 돌아가기",
            { 0.16, 0.22, 0.34 }, { 1, 1, 1 }, UI.isHovered(backBtn.x, backBtn.y, backBtn.w, backBtn.h, false), false, 12, 1.05)
    end
end
'''
e.s=e.s[:i]+new
e.rep('''local function getGameOverButtons()
    local gx, gy, gw = World.winW / 2 - 260, World.winH / 2 - 155, 520
    local chest = { x = gx + 70, y = gy + 186, w = gw - 140, h = 44 }
    local back = { x = gx + 100, y = gy + 246, w = gw - 200, h = 44 }''','''local function getGameOverButtons()
    local gx, gy, gw = World.winW / 2 - 300, World.winH / 2 - 190, 600
    local chest = { x = gx + 80, y = gy + 200, w = gw - 160, h = 60 }
    local back = { x = gx + 110, y = gy + 280, w = gw - 220, h = 56 }''')
# 인트로 배경: 섬 마을 + 나무 탁자 바
e.rep('''    drawBlockCampBackground()

    -- 상단 리소스 헤더 바 (버전 표시는 맨 아래에서 헤더 위에 덧그림)
    love.graphics.setColor(0.05, 0.08, 0.13, 0.94)
    love.graphics.rectangle("fill", 0, 0, World.winW, 76)
    love.graphics.setColor(0.95, 0.78, 0.30, 0.45)
    love.graphics.rectangle("fill", 0, 74, World.winW, 2)''','''    -- v0.10.1 인트로 배경: 바다 위 섬 마을에서 성을 짓는 장면 (에셋이 없으면 예전 요새 미리보기)
    love.graphics.clear(0.26, 0.55, 0.58)
    if IntroScene.draw(Account.playerColor or "Blue", love.timer.getTime()) == false then
        drawBlockCampBackground()
    end

    -- 상단 리소스 헤더 바 (나무 탁자)
    if Skin.ready then
        love.graphics.setColor(1, 1, 1)
        Skin.nine(Skin.sheets.wood, 0, 0, PortraitW, 78, 0.5)
    else
        love.graphics.setColor(0.05, 0.08, 0.13, 0.94)
        love.graphics.rectangle("fill", 0, 0, World.winW, 76)
    end''')
e.rep('''    love.graphics.setColor(1.0, 0.84, 0.18)
    love.graphics.circle("fill", 252, 37, 9)
    love.graphics.setColor(0.45, 0.30, 0.04)
    love.graphics.printf("G", 244, 29, 16, "center")''','''    if not (Skin.ready and Skin.icon("gold", 238, 22, 30)) then
        love.graphics.setColor(1.0, 0.84, 0.18)
        love.graphics.circle("fill", 252, 37, 9)
        love.graphics.setColor(0.45, 0.30, 0.04)
        love.graphics.printf("G", 244, 29, 16, "center")
    end''')
e.rep('''    love.graphics.setColor(0.05, 0.07, 0.12, 0.98)
    love.graphics.rectangle("fill", 0, 1204, World.winW, 76)
    love.graphics.setColor(0.95, 0.78, 0.30, 0.45)
    love.graphics.rectangle("fill", 0, 1204, World.winW, 2)''','''    if Skin.ready then
        love.graphics.setColor(1, 1, 1)
        Skin.nine(Skin.sheets.wood, 0, 1200, PortraitW, 80, 0.5)
    else
        love.graphics.setColor(0.05, 0.07, 0.12, 0.98)
        love.graphics.rectangle("fill", 0, 1204, World.winW, 76)
    end''')
e.done(); print("p6 ok")
