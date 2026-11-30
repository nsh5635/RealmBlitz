from util import Ed
e=Ed()
i=e.s.find('drawBattleScreen = function()')
new=r'''drawBattleScreen = function()
    local W, H = LandscapeW, LandscapeH
    love.graphics.setColor(0.28, 0.50, 0.30)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.push()
    local shx, shy = 0, 0
    if (World.shake or 0) > 0 then shx = (math.random() * 2 - 1) * World.shake; shy = (math.random() * 2 - 1) * World.shake * 0.7 end
    love.graphics.translate(-math.floor(World.camX) + shx, shy)

    -- ① 바닥 (타일 지형) + 날씨 바닥 (눈 · 물웅덩이)
    if not drawGround() then
        love.graphics.setColor(0.28, 0.51, 0.24)
        love.graphics.rectangle("fill", 0, 0, World.mapW, World.mapH)
    end
    drawWeatherGround()
    for _, p in ipairs(World.ponds or {}) do drawPond(p) end

    -- ② 바닥에 붙은 것들: 덤불, 빈 슬롯 표시
    for _, b in ipairs(World.bushes) do drawBush(b) end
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

    -- ③ 깊이 정렬 그리기
    local list = {}
    local function push(y, fn, a, b) list[#list + 1] = { y = y, fn = fn, a = a, b = b } end
    for _, r in ipairs(World.rocks) do push(r.y + 6, drawRock, r) end
    for _, d in ipairs(World.decos or {}) do push(d.y, drawDeco, d) end
    for _, t in ipairs(World.trees) do push(t.y + 16, function(tt) drawTree(tt.x, tt.y, tt.kind) end, t) end
    for _, s in ipairs(World.sheep or {}) do push(s.y + 4, drawSheep, s) end
    for _, gm in ipairs({ World.blueMinePos, World.redMinePos }) do push(gm.y + 20, drawMine, gm) end
    push(World.blueBasePos.y + 40, drawBase, "blue")
    push(World.redBasePos.y + 40, drawBase, "red")
    for _, slot in ipairs(World.blueSlots) do if slot.building then push(slot.y + 30, drawBuilding, slot, "blue") end end
    for _, slot in ipairs(World.redSlots) do if slot.building then push(slot.y + 30, drawBuilding, slot, "red") end end
    for _, w in ipairs(World.workers) do push(w.y + 12, drawWorker, w) end
    for _, u in ipairs(World.units) do push(u.y + 14 + (u.isAir and 40 or 0), drawUnit, u) end
    table.sort(list, function(p, q) return p.y < q.y end)
    for _, it in ipairs(list) do it.fn(it.a, it.b) end

    -- ④ 투사체 · 이펙트 · 번개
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
        -- 충격파 고리 (퍼져 나가며 사라짐)
        love.graphics.setColor(1, 1, 1, 0.5 * ratio); love.graphics.setLineWidth(4)
        love.graphics.circle("line", fx.x, fx.y, fx.radius * (1.25 - ratio * 0.4)); love.graphics.setLineWidth(1)
    end
    love.graphics.setLineWidth(3)
    for _, line in ipairs(World.attackLines) do
        love.graphics.setColor(line.color[1], line.color[2], line.color[3], line.timer / 0.14)
        love.graphics.line(line.x1, line.y1, line.x2, line.y2)
    end
    love.graphics.setLineWidth(1)
    drawWeatherWorld()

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
    -- 피해 숫자 (튀어 오르며 사라짐)
    for _, d in ipairs(World.dmgNums or {}) do
        local a = 1 - math.max(0, (d.t - 0.45) / 0.35)
        local pop = 1 + math.max(0, 0.12 - d.t) * 4
        local sc = (d.big and 1.35 or 1.0) * pop
        local yy = d.y - d.t * 42
        local txt = tostring(math.floor(d.v))
        love.graphics.setColor(0, 0, 0, 0.7 * a)
        love.graphics.printf(txt, d.x - 40 + 1, yy + 1, 80 / sc, "center", 0, sc, sc)
        if d.red then love.graphics.setColor(1, 0.38, 0.32, a) else love.graphics.setColor(1, 0.96, 0.55, a) end
        love.graphics.printf(txt, d.x - 40, yy, 80 / sc, "center", 0, sc, sc)
    end
    love.graphics.pop()

    -- 날씨 (화면 전체: 빗줄기 · 눈 · 낙엽 · 번쩍임)
    drawWeatherScreen()

    -- ===== 위 HUD (나무 탁자): 아군 · 타이머 · 적군(상대 아이디) =====
    local bCurW, bTotW = getWorkerCurrentAndTotal("blue")
    local bUnits, rUnits = countUnits("blue"), countUnits("red")
    local hudB, hudR = teamRGB("blue"), teamRGB("red")
    if Skin.ready then
        love.graphics.setColor(1, 1, 1)
        Skin.nine(Skin.sheets.wood, 0, 0, W, 78, 0.5)
    else
        love.graphics.setColor(0.05, 0.08, 0.13, 0.92); love.graphics.rectangle("fill", 0, 0, W, 78)
    end
    -- 아군 (왼쪽)
    love.graphics.setColor(hudB[1], hudB[2], hudB[3]); love.graphics.rectangle("fill", 18, 14, 6, 50, 3)
    love.graphics.setColor(0.8, 0.92, 1)
    love.graphics.print("나 (Lv." .. Account.level .. ")", 34, 12)
    if Skin.ready then Skin.icon("gold", 32, 34, 28) end
    love.graphics.setColor(1, 0.92, 0.4)
    love.graphics.print(World.blueGold .. "G", 64, 37, 0, 1.25, 1.25)
    love.graphics.setColor(0.82, 0.94, 1.0)
    local respawnInfo = (#World.blueWorkerRespawnQueue > 0 and World.spawnEnabled) and (" (복귀 " .. string.format("%.0f", World.blueWorkerRespawnQueue[1]) .. "s)") or ""
    love.graphics.print("일꾼 " .. bCurW .. "/" .. bTotW .. respawnInfo .. " · 건물 " .. countBuildings("blue") .. "/" .. getMaxBuildings("blue"), 170, 40)

    -- 타이머 (가운데)
    local mins, secs = math.floor(World.gameTimer / 60), math.floor(World.gameTimer % 60)
    local clkX, clkY, clkW, clkH = W / 2 - 120, 6, 240, 66
    UI.drawPanel(clkX, clkY, clkW, clkH, 12, { 0.10, 0.12, 0.20, 0.97 }, World.spawnEnabled and { 0.95, 0.82, 0.35, 0.85 } or { 1.0, 0.32, 0.32, 0.98 }, 1.8)
    love.graphics.setColor(1, World.spawnEnabled and 0.95 or 0.4, World.spawnEnabled and 0.65 or 0.4)
    love.graphics.printf(World.spawnEnabled and string.format("%02d:%02d", mins, secs) or "2배속 결판!", clkX, clkY + 10, clkW / 1.2, "center", 0, 1.2, 1.2)
    local totU = bUnits + rUnits
    local blueRatio = (totU > 0) and (bUnits / totU) or 0.5
    love.graphics.setColor(hudR[1], hudR[2], hudR[3], 0.9); love.graphics.rectangle("fill", clkX + 24, clkY + 36, clkW - 48, 8, 4)
    love.graphics.setColor(hudB[1], hudB[2], hudB[3], 0.95); love.graphics.rectangle("fill", clkX + 24, clkY + 36, (clkW - 48) * blueRatio, 8, 4)
    love.graphics.setColor(0.9, 0.95, 1.0)
    love.graphics.printf(bUnits .. "  vs  " .. rUnits, clkX, clkY + 46, clkW, "center")

    -- 적군 = 매칭 상대 (오른쪽)
    local opp = World.opponent
    love.graphics.setColor(hudR[1], hudR[2], hudR[3]); love.graphics.rectangle("fill", W - 24, 14, 6, 50, 3)
    love.graphics.setColor(1, 0.85, 0.8)
    love.graphics.printf(opp and ("[" .. opp.country .. "] " .. opp.name) or ("적군 (" .. (TeamArt.NAMES[teamColor("red")] or "") .. ")"), W - 470, 12, 436, "right", 0, 1.1, 1.1)
    love.graphics.setColor(1, 0.75, 0.7)
    local rCurW, rTotW = getWorkerCurrentAndTotal("red")
    love.graphics.printf((opp and ("Lv." .. opp.level .. " · ") or "") .. "일꾼 " .. rCurW .. "/" .. rTotW .. " · 건물 " .. countBuildings("red") .. "/" .. getMaxBuildings("red"), W - 440, 40, 406, "right")

    -- 자동전투 (왼쪽 아래) · 항복 (오른쪽 아래)
    local canToggleAuto = (World.gamePhase == "prep" or World.gamePhase == "battle") and (not anyModalOpen())
    local ab = UI.autoBattleBtn
    UI.drawButton(ab.x, ab.y, ab.w, ab.h, UI.autoBattle and "자동전투 ON" or "자동전투 OFF",
        UI.autoBattle and { 0.14, 0.62, 0.44 } or { 0.18, 0.23, 0.34 }, { 1, 1, 1 },
        canToggleAuto and UI.isHovered(ab.x, ab.y, ab.w, ab.h, false), not canToggleAuto, 9)
    local canSurrender = (World.gamePhase == "prep" or World.gamePhase == "battle") and (not anyModalOpen())
    UI.drawButton(UI.surrenderBtn.x, UI.surrenderBtn.y, UI.surrenderBtn.w, UI.surrenderBtn.h, "항복",
        { 0.78, 0.20, 0.22 }, { 1, 1, 1 }, canSurrender and UI.isHovered(UI.surrenderBtn.x, UI.surrenderBtn.y, UI.surrenderBtn.w, UI.surrenderBtn.h, false), not canSurrender, 8)

    -- 안내 배너
    if hero.targetingMode then
        UI.drawPanel(W / 2 - 330, 86, 660, 46, 10, { 0.08, 0.10, 0.16, 0.92 }, { 1.0, 0.72, 0.22, 0.9 }, 1.5)
        love.graphics.setColor(1, 0.82, 0.30); love.graphics.printf("광역 마법: 전장의 목표 위치를 누르세요 (아이콘을 다시 누르면 취소)", W / 2 - 320, 100, 640, "center")
    elseif UI.drawBanner.timer > 0 then
        local alpha = math.min(1, UI.drawBanner.timer)
        UI.drawPanel(W / 2 - 360, 84, 720, 50, 10, { 0.07, 0.10, 0.16, 0.90 * alpha }, { UI.drawBanner.color[1], UI.drawBanner.color[2], UI.drawBanner.color[3], 0.75 * alpha }, 1.5)
        love.graphics.setColor(UI.drawBanner.color[1], UI.drawBanner.color[2], UI.drawBanner.color[3], alpha)
        love.graphics.printf(UI.drawBanner.text, W / 2 - 346, 99, 692, "center")
    end

    -- 본성 체력 (아래 양쪽)
    local bRatio = math.max(0, World.blueBaseHp / baseMax("blue"))
    local rRatio = math.max(0, World.redBaseHp / baseMax("red"))
    if Skin.ready then
        Skin.bar(14, H - 64, 300, 48, bRatio, hudB)
        Skin.bar(W - 314, H - 64, 300, 48, rRatio, hudR)
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("아군 본성 " .. math.ceil(World.blueBaseHp), 14, H - 50, 300, "center")
    love.graphics.printf("적 본성 " .. math.ceil(World.redBaseHp), W - 314, H - 50, 300, "center")

    -- 영웅 광역 마법 · 왕의 돌격 아이콘 (왼쪽)
    drawHeroSkillIcon()

    -- 건설·강화 버튼 (아래 가운데, 살 수 있을 때 테두리 반짝임)
    local db = UI.drawBtn
    local canAfford = World.spawnEnabled and (World.blueGold >= db.cost) and (World.gamePhase == "prep" or World.gamePhase == "battle") and (not anyModalOpen())
    local label = (not World.spawnEnabled) and "건설 종료" or ("건설 · 강화  " .. db.cost .. "G~")
    UI.drawButton(db.x, db.y, db.w, db.h, label, { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 },
        canAfford and UI.isHovered(db.x, db.y, db.w, db.h, false), not canAfford, 14, 1.2)
    if canAfford then
        local pulse = 0.5 + 0.5 * math.sin(love.timer.getTime() * 6)
        love.graphics.setColor(1, 0.95, 0.4, 0.35 + 0.55 * pulse)
        love.graphics.setLineWidth(3); love.graphics.rectangle("line", db.x - 4, db.y - 4, db.w + 8, db.h + 8, 14); love.graphics.setLineWidth(1)
    end

    if UI.choiceModalOpen then
        drawCardModal("건설 · 강화 — 1장을 고르세요 (보유 " .. World.blueGold .. "G)", UI.currentChoices, true)
    elseif UI.elementModalOpen then
        drawCardModal("마법사 속성 선택 (100G)", {
            { title = "불 속성 (100G)", desc = "교전 시 지속 피해\n(화상 도트 데미지)", color = { 1.0, 0.4, 0.2 }, art = "icon_fire" },
            { title = "물 속성 (100G)", desc = "교전 시 이동속도 및\n공격속도 둔화", color = { 0.4, 0.85, 1.0 }, art = "icon_ice" },
            { title = "바람 속성 (100G)", desc = "공격력 증가\n사정거리 +45 / 범위 +1", color = { 0.35, 0.95, 0.8 }, art = "icon_wind" }
        })
    elseif UI.elementSkillModalOpen then
        drawCardModal("속성 기술 업그레이드 (중복불가 · 100G)", getElementDetailCards(blueState, blueState.mageElement or "fire"))
    end
    if UI.surrenderConfirmOpen then drawSurrenderConfirmModal() end

    if World.gamePhase == "gameover" then
        love.graphics.setColor(0, 0, 0, 0.78); love.graphics.rectangle("fill", 0, 0, W, H)
        local isWin = (World.winner == "BLUE")
        local gx, gy, gw, gh = W / 2 - 300, H / 2 - 190, 600, 380
        UI.drawPanel(gx, gy, gw, gh, 20, { 0.09, 0.12, 0.20, 0.98 }, isWin and { 1.0, 0.84, 0.28, 0.98 } or { 0.95, 0.32, 0.32, 0.95 }, 2.5)
        love.graphics.setColor(1, 1, 1)
        if not (Skin.ready and Skin.ribbon(gx + 60, gy - 40, gw - 120, 96, isWin and 3 or 2)) then
            love.graphics.setColor(isWin and 0.22 or 0.72, isWin and 0.52 or 0.18, isWin and 0.88 or 0.22, 0.25)
            love.graphics.rectangle("fill", gx + 2, gy + 2, gw - 4, 86, 18)
        end
        love.graphics.setColor(isWin and 0.25 or 1.0, isWin and 0.14 or 0.95, isWin and 0.02 or 0.9)
        love.graphics.printf(isWin and "승리!" or "패배", gx, gy - 8, gw / 1.8, "center", 0, 1.8, 1.8)
        love.graphics.setColor(0.88, 0.93, 1.0)
        local oppName = World.opponent and World.opponent.name or "적군"
        love.graphics.printf("VS " .. oppName .. "\n아군 본성 " .. math.ceil(World.blueBaseHp) .. "  ·  적 본성 " .. math.ceil(World.redBaseHp), gx + 20, gy + 70, gw - 40, "center")
        local res = World.lastResult or { gold = 0, exp = 0, gems = 0 }
        local chestBtn, backBtn = getGameOverButtons()
        if isWin then
            love.graphics.setColor(0.60, 1.0, 0.75)
            love.graphics.printf("보상: +" .. res.exp .. " EXP · +" .. res.gold .. "G · +" .. res.gems .. " 보석 · 보상 상자 +1", gx + 20, gy + 128, gw - 40, "center")
            UI.drawButton(chestBtn.x, chestBtn.y, chestBtn.w, chestBtn.h, "승리 보상 상자 열기",
                { 0.94, 0.68, 0.12 }, { 0.12, 0.07, 0.01 }, UI.isHovered(chestBtn.x, chestBtn.y, chestBtn.w, chestBtn.h, false), false, 12, 1.1)
        else
            love.graphics.setColor(1.0, 0.75, 0.72)
            love.graphics.printf("위로 보상 +" .. res.gold .. "G · +" .. res.exp .. " EXP\n군대를 강화해 다시 도전하세요.", gx + 20, gy + 124, gw - 40, "center")
        end
        UI.drawButton(backBtn.x, backBtn.y, backBtn.w, backBtn.h, "마을로 돌아가기",
            { 0.16, 0.22, 0.34 }, { 1, 1, 1 }, UI.isHovered(backBtn.x, backBtn.y, backBtn.w, backBtn.h, false), false, 12, 1.05)
    end
end
'''
e.s=e.s[:i]+new
e.done(); print("p10 ok")
