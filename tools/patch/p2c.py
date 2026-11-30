from util import Ed
e=Ed()
e.func('local function updateBuildings(slots, team, dt)', r'''local function updateBuildings(slots, team, dt)
    local st = getTeamState(team)
    local fy = fwdY(team)

    -- 생산 라인 1개: 정원 미만이면 타이머 진행 → 건물 전방(아군 위 / 적군 아래)에서 출격
    local function produce(slot, timerKey, intervalKey, alive, cap, unitType, iv, xOff)
        if alive < cap then
            slot[intervalKey] = iv
            slot[timerKey] = (slot[timerKey] or 0) + dt
            if slot[timerKey] >= iv then
                slot[timerKey] = 0
                spawnUnit(team, unitType, slot.x + (xOff or 0) + math.random(-8, 8), slot.y + fy * 46, slot)
            end
            return true
        end
        slot[timerKey] = 0
        return false
    end

    for _, slot in ipairs(slots) do
        slot.isProducing = false
        slot.isProducingKnight = false
        slot.isProducingArcher = false
        if slot.building and slot.hp > 0 then
            if slot.building == "mage_tower" then
                if World.spawnEnabled then
                    slot.isProducing = produce(slot, "spawnTimer", "spawnInterval", countAliveUnitsForSlotAndType(slot, "Mage"), st.mageCap, "Mage", 3.0)
                end
            elseif slot.building == "archery" then
                if World.spawnEnabled then
                    slot.isProducing = produce(slot, "spawnTimer", "spawnInterval", countAliveUnitsForSlotAndType(slot, "Archer"), st.archerCap, "Archer", 3.0)
                end
            elseif slot.building == "barracks" then
                if World.spawnEnabled then
                    -- 전사 라인 (Knight / Swordsman / Berserker) · 창병 라인 (Lancer / Horseman) 동시 생산
                    slot.isProducingKnight = produce(slot, "knightSpawnTimer", "knightSpawnInterval", countAliveLine(slot, "warrior"), st.knightCap, st.warriorClass, 3.0, -14)
                    if st.lancerUnlocked then
                        slot.isProducingArcher = produce(slot, "archerSpawnTimer", "archerSpawnInterval", countAliveLine(slot, "lancer"), st.lancerCap, st.lancerClass, (st.lancerClass == "Horseman") and 4.0 or 3.2, 14)
                    else
                        slot.archerSpawnTimer = 0
                    end
                    slot.isProducing = slot.isProducingKnight or slot.isProducingArcher
                end
            elseif slot.building == "defense_tower" then
                slot.spawnInterval = 1.0
                slot.spawnTimer = slot.spawnTimer + dt
                if slot.spawnTimer >= slot.spawnInterval then
                    local bestEnemy, bestDist = nil, 250
                    for _, u in ipairs(World.units) do
                        if u.team ~= team and u.hp > 0 then
                            local d = distBetween(slot.x, slot.y, u.x, u.y)
                            if d <= bestDist then bestDist = d; bestEnemy = u end
                        end
                    end
                    for _, w in ipairs(World.workers) do
                        if w.team ~= team and isWorkerAttackable(w) then
                            local d = distBetween(slot.x, slot.y, w.x, w.y)
                            if d <= bestDist then bestDist = d; bestEnemy = w end
                        end
                    end
                    if bestEnemy then
                        slot.spawnTimer = 0
                        local towerDmg = 34 + ((team == "red") and math.min(30, getEnemyTier() * 2) or 0)
                        bestEnemy.hp = bestEnemy.hp - math.max(6, towerDmg - (bestEnemy.def or 0))
                        spawnProjectile("arrow", slot.x, slot.y - 40, bestEnemy.x, bestEnemy.y - 8, 0.22)
                    end
                end
            end
        end
    end

    -- 특수 유닛(성직자 · 공성 투석기): 해금 시 본성 전방에서 자동 생산
    if World.spawnEnabled then
        local basePos = (team == "blue") and World.blueBasePos or World.redBasePos
        local spList = {
            { flag = st.special1Unlocked, tKey = "special1Timer", uType = "Special1", cap = st.special1Cap, iv = 4.2 },
            { flag = st.special2Unlocked, tKey = "special2Timer", uType = "Special2", cap = st.special2Cap, iv = 4.8 }
        }
        for _, sp in ipairs(spList) do
            if sp.flag then
                local alive = 0
                for _, u in ipairs(World.units) do
                    if u.team == team and u.type == sp.uType and u.hp > 0 then alive = alive + 1 end
                end
                if alive < sp.cap then
                    st[sp.tKey] = (st[sp.tKey] or 0) + dt
                    if st[sp.tKey] >= sp.iv then
                        st[sp.tKey] = 0
                        spawnUnit(team, sp.uType, basePos.x + math.random(-48, 48), basePos.y + fy * 100, nil)
                    end
                else
                    st[sp.tKey] = 0
                end
            end
        end
    end

    -- [왕의 돌격] 재사용 대기
    if st.kingChargeTimer > 0 then st.kingChargeTimer = math.max(0, st.kingChargeTimer - dt) end
end
''')
e.rep('''            elseif sl.building == "mage_tower" then
                st.hasMageTower = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false''','''            elseif sl.building == "mage_tower" then
                st.hasMageTower = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false
            elseif sl.building == "archery" then
                st.hasArchery = false
                sl.building = nil; sl.hp = 0; sl.maxHp = 0; sl.isProducing = false''')
# AI: 왕(400G)을 위해 저축
e.rep('''    local wantSave = (redBld >= 2 and redBld < getMaxBuildings("red"))
        and (not redState.hasRoyalGuardPost or not redState.hasGrandMasterTower)
        and World.redGold < getChoiceCost("build_gm_tower")''','''    local wantSave = (redBld >= 2) and (not redState.kingUsed) and World.redGold < getChoiceCost("summon_king")''')
e.rep('''            local wantSave = (blueBld >= 2 and blueBld < getMaxBuildings("blue"))
                and (not blueState.hasRoyalGuardPost or not blueState.hasGrandMasterTower)
                and World.blueGold < getChoiceCost("build_gm_tower")''','''            local wantSave = (blueBld >= 2) and (not blueState.kingUsed) and World.blueGold < getChoiceCost("summon_king")''')
# 오라: 왕
e.rep('''        if a.hp > 0 and (a.trait == "def_aura" or a.trait == "atk_aura") then''','''        if a.hp > 0 and (a.trait == "def_aura" or a.trait == "atk_aura" or a.trait == "king") then''')
e.rep('''                if ally ~= u and ally.team == u.team and ally.hp > 0 and distBetween(u.x, u.y, ally.x, ally.y) <= 125 then
                    if ally.trait == "def_aura" then auraDefBonus = math.max(auraDefBonus, 3)
                    else auraAtkMult = math.max(auraAtkMult, 1.15) end
                end''','''                if ally ~= u and ally.team == u.team and ally.hp > 0 and distBetween(u.x, u.y, ally.x, ally.y) <= ((ally.trait == "king") and 144 or 125) then
                    if ally.trait == "king" then
                        auraDefBonus = math.max(auraDefBonus, 3)
                        auraAtkMult = math.max(auraAtkMult, 1.15)
                    elseif ally.trait == "def_aura" then auraDefBonus = math.max(auraDefBonus, 3)
                    else auraAtkMult = math.max(auraAtkMult, 1.15) end
                end''')
# 마법사 속성 이펙트 + 투석기 착탄
e.rep('''                                if item.kind ~= "building" then
                                    if u.type == "Mage" and st.mageElement then''','''                                if u.type == "Mage" then
                                    -- 속성 이펙트: 불 = 폭발+불꽃 · 물 = 물보라 · 바람 = 먼지 회오리 · 속성 전 = 빛(치유 이펙트)
                                    local el = st.mageElement
                                    if el == "fire" then
                                        spawnSpriteFx("explosion_small", target.x, target.y - 10, 0.55, 0.45)
                                        spawnSpriteFx("fire2", target.x, target.y - 6, 0.45, 0.6)
                                    elseif el == "ice" then spawnSpriteFx("water", target.x, target.y - 8, 0.6, 0.5)
                                    elseif el == "wind" then spawnSpriteFx("dust", target.x, target.y - 8, 0.7, 0.5)
                                    else spawnSpriteFx("heal", target.x, target.y - 10, 0.35, 0.45) end
                                elseif (u.artKind == "catapult") then
                                    spawnSpriteFx("stone_hit", target.x, target.y - 6, 0.6, 0.45, 0.45)
                                end
                                if item.kind ~= "building" then
                                    if u.type == "Mage" and st.mageElement then''')
e.rep('''                            elseif akb == "catapult" then spawnProjectile("stone", u.x, u.y - 20, enemyBase.x, enemyBase.y - 10, 0.5) end''','''                            elseif akb == "catapult" then
                                spawnProjectile("stone", u.x, u.y - 20, enemyBase.x, enemyBase.y - 10, 0.5)
                                spawnSpriteFx("stone_hit", enemyBase.x + math.random(-20, 20), enemyBase.y - 10, 0.7, 0.45, 0.5)
                            end''')
# 사망 해골 연출
e.rep('''            if du.team == "red" then SFX.play("death", 0.2) end
            table.remove(World.units, i)''','''            if du.team == "red" then SFX.play("death", 0.2) end
            spawnSpriteFx("dead", du.x, du.y - 6, 0.55 * TeamArt.SIZE_MULT * 0.7, 1.1)
            if du.type == "King" then
                spawnPopup(du.x, du.y - 40, (du.team == "blue") and "아군 왕 전사!" or "적 왕 쓰러짐!", { 1, 0.8, 0.3 })
            end
            table.remove(World.units, i)''')
e.rep('''            local dw = World.workers[i]
            table.remove(World.workers, i)''','''            local dw = World.workers[i]
            table.remove(World.workers, i)
            spawnSpriteFx("dead", dw.x, dw.y - 4, 0.45, 1.0)''')
# 스프라이트 이펙트 지연(착탄 시점) 지원
e.rep('''spawnSpriteFx = function(kind, x, y, scale, dur)
    World.spriteFx = World.spriteFx or {}
    table.insert(World.spriteFx, { kind = kind, x = x, y = y, scale = scale or 0.5, t = 0, dur = dur or 0.6 })
end''','''spawnSpriteFx = function(kind, x, y, scale, dur, delay)
    World.spriteFx = World.spriteFx or {}
    table.insert(World.spriteFx, { kind = kind, x = x, y = y, scale = scale or 0.5, t = -(delay or 0), dur = dur or 0.6 })
end''')
e.rep('''    for _, e in ipairs(World.spriteFx or {}) do
        local a = sh and sh.fx[e.kind]
        if a then''','''    for _, e in ipairs(World.spriteFx or {}) do
        local a = sh and sh.fx[e.kind]
        if a and e.t >= 0 then''')
e.done(); print("p2c ok")
