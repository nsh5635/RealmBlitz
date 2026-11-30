from util import Ed
e=Ed()
# ---------- 왕의 돌격 ----------
e.rep('''local function updateRedHeroAutoMagic(dt)''','''-- [왕의 돌격]: 왕 주변 220px 아군 6초 광폭화 (재사용 18초)
local function useKingCharge(team)
    local st = getTeamState(team)
    local king = findKing(team)
    if not king or st.kingChargeTimer > 0 then return false end
    st.kingChargeTimer = 18
    local n = 0
    for _, a in ipairs(World.units) do
        if a.team == team and a.hp > 0 and distBetween(a.x, a.y, king.x, king.y) <= 220 then
            a.frenzyTimer = math.max(a.frenzyTimer or 0, 6.0)
            n = n + 1
        end
    end
    table.insert(World.areaEffects, { x = king.x, y = king.y, radius = 220, color = { 1.0, 0.78, 0.25 }, timer = 0.6, maxTimer = 0.6 })
    spawnSpriteFx("heal", king.x, king.y - 20, 0.9, 0.8)
    spawnPopup(king.x, king.y - 50, "왕의 돌격! (" .. n .. "명 광폭화)", { 1, 0.85, 0.3 })
    if team == "blue" then SFX.play("skill") end
    return true
end

-- 적 AI · 자동전투: 왕 근처(200px)에 적이 오면 자동 사용
local function autoKingCharge(team)
    local st = getTeamState(team)
    if st.kingChargeTimer > 0 then return end
    local king = findKing(team)
    if not king then return end
    for _, o in ipairs(World.units) do
        if o.team ~= team and o.hp > 0 and distBetween(o.x, o.y, king.x, king.y) <= 200 then
            useKingCharge(team)
            return
        end
    end
end

local function updateRedHeroAutoMagic(dt)''')
e.rep('''    updateBuildings(World.blueSlots, "blue", dt); updateBuildings(World.redSlots, "red", dt)''','''    updateBuildings(World.blueSlots, "blue", dt); updateBuildings(World.redSlots, "red", dt)
    autoKingCharge("red")
    if UI.autoBattle then autoKingCharge("blue") end''')
# 왕 스킬 아이콘 클릭
e.rep('''        local ic = UI.heroSkillIcon
        if isInsideRect(x, y, ic.x, ic.y, ic.size, ic.size) then''','''        local kc = UI.kingSkillIcon
        if findKing("blue") and isInsideRect(x, y, kc.x, kc.y, kc.size, kc.size) then
            if not useKingCharge("blue") then showBanner("[왕의 돌격] 재사용 대기 중 (" .. math.ceil(blueState.kingChargeTimer) .. "초)", { 1, 0.8, 0.5 }, 1.5) end
            return
        end
        local ic = UI.heroSkillIcon
        if isInsideRect(x, y, ic.x, ic.y, ic.size, ic.size) then''')
# ---------- 유닛 그리기: 왕 오라 · 투석기 장전 ----------
e.rep('''        love.graphics.setColor(0, 0, 0, u.isAir and 0.16 or 0.24)
        love.graphics.ellipse("fill", u.x, u.y + 14, (u.isAir and 10 or 13) * M, (u.isAir and 3 or 4) * M)''','''        if u.trait == "king" then
            -- 왕 오라 범위 (바닥)
            local kc = teamRGB(u.team)
            local pulse = 0.5 + 0.5 * math.sin(love.timer.getTime() * 3)
            love.graphics.setColor(kc[1], kc[2], kc[3], 0.10 + 0.05 * pulse)
            love.graphics.ellipse("fill", u.x, u.y + 14, 144, 144 * 0.62)
            love.graphics.setColor(1, 0.85, 0.35, 0.45)
            love.graphics.setLineWidth(2); love.graphics.ellipse("line", u.x, u.y + 14, 144, 144 * 0.62); love.graphics.setLineWidth(1)
        end
        love.graphics.setColor(0, 0, 0, u.isAir and 0.16 or 0.24)
        love.graphics.ellipse("fill", u.x, u.y + 14, (u.isAir and 10 or 13) * M, (u.isAir and 3 or 4) * M)''')
e.rep('''        elseif (u.movedT or 0) > 0 and spr.run then
            anim = spr.run
        else''','''        elseif (u.movedT or 0) > 0 and spr.run then
            anim = spr.run
        elseif kind == "catapult" and spr.load and (u.atkTimer or 0) > 0 then
            anim, prog = spr.load, math.max(0, math.min(1, 1 - u.atkTimer / math.max(0.1, u.atkSpeed)))   -- 돌 장전
        else''')
# 성직자: 몸이 빛나는 이펙트
e.rep('''        if u.isSummon then   -- 소환 유닛은 반투명 오라''','''        if u.trait == "healer" then
            love.graphics.setBlendMode("add")
            local g = 0.18 + 0.10 * math.sin(love.timer.getTime() * 4 + u.bobOffset)
            love.graphics.setColor(1.0, 0.95, 0.55, g)
            love.graphics.circle("fill", u.x, u.y - 6 - lift, 15 * M)
            love.graphics.setBlendMode("alpha")
        end
        if u.isSummon then   -- 소환 유닛은 반투명 오라''')
# ---------- 건물 라벨 ----------
e.rep('''    elseif slot.building == "barracks" then
        local kAlive, aAlive = countAliveUnitsForSlotAndType(slot, "Knight"), countAliveUnitsForSlotAndType(slot, "Archer")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 42, slot.y + 34, 84, 16, 3)
        love.graphics.setColor(0.6, 0.95, 1); love.graphics.printf("기" .. kAlive .. "/" .. st.knightCap .. " 궁" .. aAlive .. "/" .. (st.archerUnlocked and st.archerCap or 0), slot.x - 42, slot.y + 35, 84, "center")''','''    elseif slot.building == "barracks" then
        local kAlive, lAlive = countAliveLine(slot, "warrior"), countAliveLine(slot, "lancer")
        local txt = "전" .. kAlive .. "/" .. st.knightCap .. (st.lancerUnlocked and (" 창" .. lAlive .. "/" .. st.lancerCap) or "")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 46, slot.y + 34, 92, 16, 3)
        love.graphics.setColor(0.6, 0.95, 1); love.graphics.printf(txt, slot.x - 46, slot.y + 35, 92, "center")
    elseif slot.building == "archery" then
        local aAlive = countAliveUnitsForSlotAndType(slot, "Archer")
        love.graphics.setColor(0, 0, 0, 0.7); love.graphics.rectangle("fill", slot.x - 28, slot.y + 34, 56, 16, 3)
        love.graphics.setColor(0.6, 1, 0.7); love.graphics.printf("궁 " .. aAlive .. "/" .. st.archerCap, slot.x - 28, slot.y + 35, 56, "center")''')
e.rep('''            drawMiniProdBar(slot.x, yOff, "기", slot.knightSpawnTimer''','''            drawMiniProdBar(slot.x, yOff, "전", slot.knightSpawnTimer''')
e.rep('''            drawMiniProdBar(slot.x, yOff, "궁", slot.archerSpawnTimer, slot.archerSpawnInterval, { 0.32, 0.90, 0.50 }, { 0.80, 1.0, 0.85 })''','''            drawMiniProdBar(slot.x, yOff, "창", slot.archerSpawnTimer, slot.archerSpawnInterval, { 0.50, 0.70, 1.0 }, { 0.80, 0.90, 1.0 })''')
# ---------- 본성 체력 바 (아군: 성 위 / 적군: 성 아래) ----------
e.func('local function drawBaseHpBar(x, y, hp, isBlue)', r'''local function drawBaseHpBar(x, y, hp, isBlue)
    local team = isBlue and "blue" or "red"
    local maxHp = baseMax(team)
    local ratio = math.max(0, math.min(1, hp / maxHp))
    local c = teamRGB(team)
    local by = isBlue and (y - 142) or (y + 50)
    if not (Skin.ready and Skin.bar(x - 84, by, 168, 40, ratio, c)) then
        love.graphics.setColor(0, 0, 0, 0.75); love.graphics.rectangle("fill", x - 70, by + 12, 140, 14, 4)
        love.graphics.setColor(c[1], c[2], c[3]); love.graphics.rectangle("fill", x - 68, by + 14, 136 * ratio, 10, 3)
    end
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.printf(math.ceil(hp) .. " / " .. maxHp, x - 70 + 1, by + (isBlue and -14 or 37) + 1, 140, "center")
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(math.ceil(hp) .. " / " .. maxHp, x - 70, by + (isBlue and -14 or 37), 140, "center")
end
''')
e.done(); print("p4 ok")
