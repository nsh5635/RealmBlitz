from util import Ed
e=Ed()
# ---------- 모듈 ----------
e.rep('''local IntroScene = require("intro_scene") -- v0.10.1 인트로: 성을 짓는 섬 마을''','''local IntroScene = require("intro_scene") -- 인트로: 섬 마을
local MatchNames = require("match_names") -- 매칭 상대 아이디 (한·영·중·일 각 100개)''')
# ---------- 적 강도: 매칭 상대 기준 ----------
e.rep('''    local tier = math.max(0, (Account.aiLevel - 1) + ((Account.stage or 1) - 1))''','''    local tier = (World.opponent and World.opponent.tier) or math.max(0, (Account.aiLevel - 1) + ((Account.stage or 1) - 1))''')
e.rep('''    return math.max(0, (Account.aiLevel - 1) + (Account.stage - 1))''','''    if World.opponent and World.opponent.tier then return World.opponent.tier end
    return math.max(0, (Account.aiLevel - 1) + (Account.stage - 1))''')
e.rep('''        local smartChance = math.min(90, 45 + (Account.aiLevel - 1) * 10 + (Account.stage - 1) * 2)''','''        local smartChance = math.min(92, 45 + getEnemyTier() * 6 + ((World.opponent and World.opponent.strong) and 15 or 0))''')
e.rep('''            if math.random(1, 100) <= math.min(90, 35 + (Account.aiLevel - 1) * 10 + (Account.stage - 1) * 3) then''','''            if math.random(1, 100) <= math.min(90, 35 + getEnemyTier() * 7) then''')
e.rep('''        World.redAiTimer = math.max(1.3, 2.2 - (Account.aiLevel - 1) * 0.15)''','''        World.redAiTimer = math.max(1.3, 2.2 - math.min(0.9, getEnemyTier() * 0.08))''')
# ---------- 리셋: 매칭 맵 · 날씨 ----------
e.rep('''    local stageMap = StageMaps.forStage(Account.stage)''','''    local mapIndex = (World.opponent and World.opponent.mapIndex) or StageMaps.indexForStage(Account.stage)
    local stageMap = StageMaps.load(mapIndex)
    World.weather = StageMaps.weatherFor(mapIndex)''')
e.rep('''    local mi = World.mapInfo or {}
    World.blueGold = World.blueGold + (mi.playerGoldBonus or 0)
    World.redGold = math.max(0, World.redGold + (mi.enemyGoldBonus or 0))
    World.baseHpMax = { blue = World.BASE_HP_MAIN, red = math.floor(World.BASE_HP_MAIN * (mi.enemyBaseHpMult or 1.0) + 0.5) }''','''    -- (맵 난이도 보정은 강한 상대와의 경기에만 적용)
    local mi = (World.opponent and not World.opponent.strong) and {} or (World.mapInfo or {})
    World.blueGold = World.blueGold + (mi.playerGoldBonus or 0)
    World.redGold = math.max(0, World.redGold + (mi.enemyGoldBonus or 0))
    if World.opponent and not World.opponent.strong then World.redGold = math.max(60, World.redGold - 20) end
    World.baseHpMax = { blue = World.BASE_HP_MAIN, red = math.floor(World.BASE_HP_MAIN * (mi.enemyBaseHpMult or 1.0) + 0.5) }''')
e.rep('''        UI.drawBanner.text = "스테이지 " .. Account.stage .. " · " .. mi2.name .. " [" .. (StageMaps.DIFF_LABEL[mi2.difficulty] or "") .. "]" .. ((mi2.enemyGoldBonus or 0) > 0 and ("  적 시작 골드 +" .. mi2.enemyGoldBonus) or "")''','''        local opp = World.opponent
        UI.drawBanner.text = (opp and ("VS " .. opp.name .. "  ·  ") or "") .. mi2.name .. "  ·  날씨: " .. (StageMaps.WEATHER_LABEL[World.weather] or "맑음")''')
e.rep('''    spawnWorker("blue", 0, 0)
    spawnWorker("red", 0, 0)
end''','''    spawnWorker("blue", 0, 0)
    spawnWorker("red", 0, 0)
    World.shake, World.hitstop, World.dmgNums = 0, 0, {}
    if initWeather then initWeather() end
end''')
# ---------- 보상 (매칭 상대 강도 기준) ----------
e.rep('''    local playedStage = Account.stage
    World.lastResult = { win = (winningTeam == "BLUE"), stage = playedStage, gold = 0, exp = 0, gems = 0, newStage = false }
    if winningTeam == "BLUE" then
        local goldGain = 150 + playedStage * 10
        local expGain = 25 + playedStage * 2''','''    local playedStage = Account.stage
    local tierR = getEnemyTier()
    local strongR = World.opponent and World.opponent.strong
    World.lastResult = { win = (winningTeam == "BLUE"), stage = playedStage, gold = 0, exp = 0, gems = 0, newStage = false }
    Account.matchStats = Account.matchStats or { wins = 0, losses = 0 }
    if winningTeam == "BLUE" then Account.matchStats.wins = Account.matchStats.wins + 1 else Account.matchStats.losses = Account.matchStats.losses + 1 end
    if winningTeam == "BLUE" then
        local goldGain = 150 + tierR * 12 + (strongR and 80 or 0)
        local expGain = 25 + tierR * 2 + (strongR and 10 or 0)''')
e.rep('''        -- 최고 스테이지를 클리어하면 다음 스테이지 해금 & 자동 진행
        if playedStage >= (Account.maxStage or 1) then
            Account.maxStage = playedStage + 1
            Account.stage = Account.maxStage
            World.lastResult.newStage = true
        end
''','')
# ---------- 이펙트 · 타격감 · 날씨 함수 ----------
e.rep('''-- 공격 모션 시작 (스프라이트 공격 애니메이션 + 목표 쪽으로 몸 돌리기)''','''-- 타격감: 번쩍임 · 넉백 · 피해 숫자 · 화면 흔들림
local function addDmgNum(x, y, v, red, big)
    World.dmgNums = World.dmgNums or {}
    if #World.dmgNums >= 70 then table.remove(World.dmgNums, 1) end
    table.insert(World.dmgNums, { x = x + math.random(-8, 8), y = y, v = v, t = 0, red = red, big = big })
end
local function onHit(src, target, dmg, kind)
    target.hitT = 0.14
    if kind ~= "building" and src then
        local dx, dy = target.x - src.x, target.y - src.y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < 1 then d = 1 end
        local melee = (src.range or 40) < 70
        local kb = (src.trait == "siege") and 10 or (melee and 7 or 3)
        local nx, ny = target.x + dx / d * kb, target.y + dy / d * kb * 0.6
        if ny > 100 and ny < World.mapH - 40 and not isBlockedByObstacle(nx, ny, 10) then target.x, target.y = nx, ny end
        if melee then spawnSpriteFx("explosion_small", target.x + math.random(-6, 6), target.y - 14, 0.24, 0.25) end
    end
    addDmgNum(target.x, target.y - 34, dmg, target.team == "blue", dmg >= 40)
    if dmg >= 40 then World.shake = math.max(World.shake or 0, 3) end
end

-- 공격 모션 시작 (스프라이트 공격 애니메이션 + 목표 쪽으로 몸 돌리기)''')
e.rep('''                                local targetDef = (target.def or 0) + ((item.kind == "unit") and auraDefBonus or 0)
                                target.hp = target.hp - math.max(3, dmgBase - targetDef)''','''                                local targetDef = (target.def or 0) + ((item.kind == "unit") and auraDefBonus or 0)
                                local dealt = math.max(3, dmgBase - targetDef)
                                target.hp = target.hp - dealt
                                onHit(u, target, dealt, item.kind)''')
e.rep('''                                if u.team == "blue" then SFX.play("hit", 0.15) end''','''                                SFX.play("hit", 0.25)''')
e.rep('''                            if u.team == "blue" then World.redBaseHp = math.max(0, World.redBaseHp - baseDmg)
                            else World.blueBaseHp = math.max(0, World.blueBaseHp - baseDmg) end''','''                            if u.team == "blue" then World.redBaseHp = math.max(0, World.redBaseHp - baseDmg)
                            else World.blueBaseHp = math.max(0, World.blueBaseHp - baseDmg) end
                            addDmgNum(enemyBase.x + math.random(-40, 40), enemyBase.y - 70, baseDmg, u.team == "red", true)
                            World.baseHitT = World.baseHitT or {}
                            World.baseHitT[(u.team == "blue") and "red" or "blue"] = 0.14
                            if isSiege then World.shake = math.max(World.shake, 4) end''')
e.rep('''                        bestEnemy.hp = bestEnemy.hp - math.max(6, towerDmg - (bestEnemy.def or 0))''','''                        local dealtT = math.max(6, towerDmg - (bestEnemy.def or 0))
                        bestEnemy.hp = bestEnemy.hp - dealtT
                        onHit({ x = slot.x, y = slot.y, range = 250 }, bestEnemy, dealtT, "unit")''')
# 광역 마법: 더 크게
e.rep('''            if math.sqrt(dx * dx + dy * dy) <= effRadius then
                u.hp = u.hp - math.max(5, effPower - u.def)''','''            if math.sqrt(dx * dx + dy * dy) <= effRadius then
                local dealtA = math.max(5, effPower - u.def)
                u.hp = u.hp - dealtA
                onHit({ x = targetX, y = targetY, range = 30 }, u, dealtA, "unit")''')
e.rep('''    if team == "blue" then SFX.play("skill") end

    local fxCol''','''    if team == "blue" then SFX.play("skill") end
    spawnSpriteFx("explosion", targetX, targetY - 10, effRadius / 70, 0.7)
    spawnSpriteFx("explosion_small", targetX - effRadius * 0.4, targetY, effRadius / 140, 0.5, 0.08)
    spawnSpriteFx("explosion_small", targetX + effRadius * 0.4, targetY - 6, effRadius / 140, 0.5, 0.14)
    World.shake = math.max(World.shake or 0, 9)
    World.hitstop = 0.06
    SFX.play("boom", 0.15)

    local fxCol''')
# 건물 파괴: 큰 폭발 + 흔들림
e.rep('''            spawnSpriteFx("explosion", sl.x, sl.y - 10, 0.9, 0.7)''','''            spawnSpriteFx("explosion", sl.x, sl.y - 10, 1.5, 0.8)
            spawnSpriteFx("explosion", sl.x - 24, sl.y + 6, 0.9, 0.7, 0.12)
            spawnSpriteFx("explosion", sl.x + 22, sl.y - 20, 0.9, 0.7, 0.22)
            World.shake = math.max(World.shake or 0, 10)
            World.hitstop = 0.08''')
# 마법사 속성 이펙트 확대
e.rep('''                                        spawnSpriteFx("explosion_small", target.x, target.y - 10, 0.55, 0.45)
                                        spawnSpriteFx("fire2", target.x, target.y - 6, 0.45, 0.6)
                                    elseif el == "ice" then spawnSpriteFx("water", target.x, target.y - 8, 0.6, 0.5)
                                    elseif el == "wind" then spawnSpriteFx("dust", target.x, target.y - 8, 0.7, 0.5)
                                    else spawnSpriteFx("heal", target.x, target.y - 10, 0.35, 0.45) end
                                elseif (u.artKind == "catapult") then
                                    spawnSpriteFx("stone_hit", target.x, target.y - 6, 0.6, 0.45, 0.45)''','''                                        spawnSpriteFx("explosion_small", target.x, target.y - 10, 0.8, 0.45)
                                        spawnSpriteFx("fire2", target.x, target.y - 6, 0.7, 0.6)
                                    elseif el == "ice" then spawnSpriteFx("water", target.x, target.y - 8, 0.85, 0.5)
                                    elseif el == "wind" then spawnSpriteFx("dust", target.x, target.y - 8, 1.0, 0.5)
                                    else spawnSpriteFx("heal", target.x, target.y - 10, 0.5, 0.45) end
                                elseif (u.artKind == "catapult") then
                                    spawnSpriteFx("stone_hit", target.x, target.y - 6, 0.95, 0.45, 0.45)
                                    spawnSpriteFx("explosion_small", target.x, target.y - 8, 0.5, 0.4, 0.45)''')
# ---------- 업데이트: 타격감 · 날씨 · 매칭 ----------
e.rep('''    if World.gamePhase == "title" or World.gamePhase == "gameover" then return end''','''    if UI.matching then updateMatching(rawDt) end
    if World.gamePhase == "title" or World.gamePhase == "gameover" then return end''')
e.rep('''    Nav.budget = Nav.BUDGET_PER_FRAME
    local speedMult = (not World.spawnEnabled) and 2.0 or 1.0
    local dt = rawDt * speedMult''','''    Nav.budget = Nav.BUDGET_PER_FRAME
    local speedMult = (not World.spawnEnabled) and 2.0 or 1.0
    local dt = rawDt * speedMult
    -- 타격감: 큰 타격 순간 아주 짧게 멈칫 (히트스톱) · 화면 흔들림 감쇠 · 피해 숫자
    if (World.hitstop or 0) > 0 then World.hitstop = World.hitstop - rawDt; dt = dt * 0.2 end
    World.shake = math.max(0, (World.shake or 0) - rawDt * 28)
    for i = #World.dmgNums, 1, -1 do local d = World.dmgNums[i]; d.t = d.t + rawDt; if d.t > 0.8 then table.remove(World.dmgNums, i) end end
    for _, hu in ipairs(World.units) do if (hu.hitT or 0) > 0 then hu.hitT = hu.hitT - rawDt end end
    for _, sl in ipairs(World.blueSlots) do if (sl.hitT or 0) > 0 then sl.hitT = sl.hitT - rawDt end end
    for _, sl in ipairs(World.redSlots) do if (sl.hitT or 0) > 0 then sl.hitT = sl.hitT - rawDt end end
    if World.baseHitT then for k, v in pairs(World.baseHitT) do World.baseHitT[k] = math.max(0, v - rawDt) end end
    updateWeather(rawDt)''')
# ---------- 유닛·건물 번쩍임 ----------
e.rep('''        TeamArt.drawAnim(anim, u.x, u.y + 14 - lift, u.facing or 1, sc, love.timer.getTime() + u.bobOffset, (anim == spr.run) and 11 or 8, prog)''','''        TeamArt.drawAnim(anim, u.x, u.y + 14 - lift, u.facing or 1, sc, love.timer.getTime() + u.bobOffset, (anim == spr.run) and 11 or 8, prog)
        if (u.hitT or 0) > 0 then   -- 맞는 순간 하얗게 번쩍
            love.graphics.setBlendMode("add")
            love.graphics.setColor(1, 1, 1, math.min(1, u.hitT / 0.14) * 0.9)
            TeamArt.drawAnim(anim, u.x, u.y + 14 - lift, u.facing or 1, sc, love.timer.getTime() + u.bobOffset, (anim == spr.run) and 11 or 8, prog)
            love.graphics.setBlendMode("alpha")
        end''')
e.rep('''        love.graphics.draw(b.img, slot.x, bottom, 0, b.scale, b.scale, iw / 2, ih - 8)''','''        love.graphics.draw(b.img, slot.x, bottom, 0, b.scale, b.scale, iw / 2, ih - 8)
        if (slot.hitT or 0) > 0 then
            love.graphics.setBlendMode("add")
            love.graphics.setColor(1, 1, 1, math.min(1, slot.hitT / 0.14) * 0.6)
            love.graphics.draw(b.img, slot.x, bottom, 0, b.scale, b.scale, iw / 2, ih - 8)
            love.graphics.setBlendMode("alpha")
            love.graphics.setColor(1, 1, 1)
        end''')
e.rep('''    if b then
        local iw, ih = b.img:getDimensions()
        love.graphics.draw(b.img, pos.x, pos.y + 40, 0, b.scale, b.scale, iw / 2, ih - 8)''','''    if b then
        local iw, ih = b.img:getDimensions()
        love.graphics.draw(b.img, pos.x, pos.y + 40, 0, b.scale, b.scale, iw / 2, ih - 8)
        local ht = World.baseHitT and World.baseHitT[team] or 0
        if ht > 0 then
            love.graphics.setBlendMode("add")
            love.graphics.setColor(1, 0.9, 0.8, math.min(1, ht / 0.14) * 0.45)
            love.graphics.draw(b.img, pos.x, pos.y + 40, 0, b.scale, b.scale, iw / 2, ih - 8)
            love.graphics.setBlendMode("alpha")
            love.graphics.setColor(1, 1, 1)
        end''')
# 눈 맵: 나무에 서리
e.rep('''        TeamArt.drawAnim(tr, x, y + 16, 1, (tr.height == 256) and 0.52 or 0.6, t, 6)
        return''','''        TeamArt.drawAnim(tr, x, y + 16, 1, (tr.height == 256) and 0.52 or 0.6, t, 6)
        if World.weather == "snow" or World.weather == "blizzard" then
            love.graphics.setBlendMode("add")
            love.graphics.setColor(0.42, 0.46, 0.52)
            TeamArt.drawAnim(tr, x, y + 16, 1, (tr.height == 256) and 0.52 or 0.6, t, 6)
            love.graphics.setBlendMode("alpha")
        end
        return''')
# ---------- 아이콘 이미지 (art/ui) ----------
e.rep('''    loadKoreanFont()
    Skin.load()''','''    loadKoreanFont()
    Skin.load()
    -- 새 UI 그림 (스킬 아이콘 · 보물 상자): art/ui/
    local function uiImg(p)
        if not love.filesystem.getInfo(p) then return nil end
        local ok, im = pcall(love.graphics.newImage, p)
        return ok and im or nil
    end
    Assets.ui = {
        chestClosed = uiImg("art/ui/chest_closed.png"), chestOpen = uiImg("art/ui/chest_open.png"),
        skill = { aoe = uiImg("art/ui/skill_aoe.png"), king = uiImg("art/ui/skill_king.png"), fire = uiImg("art/ui/skill_fire.png"),
                  ice = uiImg("art/ui/skill_water.png"), wind = uiImg("art/ui/skill_wind.png"), none = uiImg("art/ui/skill_none.png") }
    }
    HeroInv.skillIcons = Assets.ui.skill''')
e.rep('''    local skillArt = Assets.heroArt and Assets.heroArt[Account.selectedHeroId or "human"]''','''    local skillArt = Assets.heroArt and Assets.heroArt[Account.selectedHeroId or "human"]
    if Assets.ui and Assets.ui.skill.aoe then skillArt = { icon = Assets.ui.skill.aoe } end''')
e.rep('''        local set = teamSet("blue")
        if set and set.avatar then
            if cd <= 0 then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.5, 0.5, 0.55) end
            love.graphics.draw(set.avatar, kx + 6, ky + 6, 0, (ks - 12) / set.avatar:getWidth(), (ks - 12) / set.avatar:getHeight())
        end''','''        local kim = (Assets.ui and Assets.ui.skill.king) or (teamSet("blue") and teamSet("blue").avatar)
        if kim then
            if cd <= 0 then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.5, 0.5, 0.55) end
            love.graphics.draw(kim, kx + 4, ky + 4, 0, (ks - 8) / kim:getWidth(), (ks - 8) / kim:getHeight())
        end''')
e.rep('''local function drawCardArt(art, x, y, size)
    if not art then return false end''','''local function drawCardArt(art, x, y, size)
    if not art then return false end
    if Assets.ui and art:sub(1, 5) == "icon_" then
        local im = Assets.ui.skill[art:sub(6)]
        if im then love.graphics.setColor(1, 1, 1); love.graphics.draw(im, x, y, 0, size / im:getWidth(), size / im:getHeight()); return true end
    end
    if art == "skill" and Assets.ui and Assets.ui.skill.aoe then
        love.graphics.setColor(1, 1, 1); love.graphics.draw(Assets.ui.skill.aoe, x, y, 0, size / Assets.ui.skill.aoe:getWidth(), size / Assets.ui.skill.aoe:getHeight()); return true
    end''')
e.rep('''            add(card("upgrade_chosen_element_skill", elemName .. " 기술 업그레이드",
                "확정된 " .. elemName .. " 기술 (중복불가)\\n(강화 " .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 1.0, 0.55, 0.25 }, 4, "Mage"))''','''            add(card("upgrade_chosen_element_skill", elemName .. " 기술 업그레이드",
                "확정된 " .. elemName .. " 기술 (중복불가)\\n(강화 " .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 1.0, 0.55, 0.25 }, 4, "icon_" .. st.mageElement))''')
e.rep('''            { title = "불 속성 (100G)", desc = "교전 시 지속 피해\\n(화상 도트 데미지)", color = { 1.0, 0.4, 0.2 }, art = "Mage" },
            { title = "물 속성 (100G)", desc = "교전 시 이동속도 및\\n공격속도 둔화", color = { 0.4, 0.85, 1.0 }, art = "Mage" },
            { title = "바람 속성 (100G)", desc = "공격력 증가\\n사정거리 +45 / 범위 +1", color = { 0.35, 0.95, 0.8 }, art = "Mage" }''','''            { title = "불 속성 (100G)", desc = "교전 시 지속 피해\\n(화상 도트 데미지)", color = { 1.0, 0.4, 0.2 }, art = "icon_fire" },
            { title = "물 속성 (100G)", desc = "교전 시 이동속도 및\\n공격속도 둔화", color = { 0.4, 0.85, 1.0 }, art = "icon_ice" },
            { title = "바람 속성 (100G)", desc = "공격력 증가\\n사정거리 +45 / 범위 +1", color = { 0.35, 0.95, 0.8 }, art = "icon_wind" }''')
e.done(); print("p8 ok")
