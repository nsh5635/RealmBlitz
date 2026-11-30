from util import Ed
e=Ed()
e.func('local function generateThreeChoices(team, gold)', r'''local function generateThreeChoices(team, gold)
    local st = getTeamState(team)
    local slots = (team == "blue") and World.blueSlots or World.redSlots
    local defSpot = (team == "blue") and World.blueDefenseSpot or World.redDefenseSpot
    local choices = {}
    local usedIds = {}
    local canBuildMore = (countBuildings(team) < getMaxBuildings(team)) and (findAnyEmptySlot(slots) ~= nil)
    local _, curTotalWorkers = getWorkerCurrentAndTotal(team)
    local heroId = (team == "blue") and (Account.selectedHeroId or "human") or (World.redHeroId or "human")
    local U = HeroRoster.getHero(heroId).units

    local function card(id, title, desc, color, priority, art)
        local cost = getChoiceCost(id)
        return { id = id, title = title .. " (" .. cost .. "G)", desc = desc, color = color, priority = priority, cost = cost, art = art }
    end
    local function pushChoice(item)
        if not usedIds[item.id] then
            usedIds[item.id] = true
            table.insert(choices, item)
        end
    end

    if st.hasMageTower and st.mageCap < World.MAX_CAP_LIMIT and math.random(1, 100) <= 15 then
        pushChoice(card("tower_cap_plus", "마법사 정원 추가",
            "마법사 정원 +1\n(현재 " .. st.mageCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.72, 0.35, 0.95 }, 2, "Mage"))
    end
    local workerChance = (team == "blue") and World.blueWorkerChance or World.redWorkerChance
    if #choices < 3 and curTotalWorkers < World.MAX_WORKERS and math.random(1, 100) <= workerChance then
        pushChoice(card("worker", "일꾼 추가 투입",
            "금광 채굴 일꾼 +1\n(현재 " .. curTotalWorkers .. "/" .. World.MAX_WORKERS .. "명)", { 0.95, 0.76, 0.18 }, 3, "pawn"))
    end

    local pool = {}
    local function add(item) table.insert(pool, item) end

    -- 건물
    if canBuildMore and not st.hasBarracks then
        add(card("build_barracks", "병영 건설", "체력 1000 / 전사 최대 3명 생산\n(창병 훈련·전직은 별도 카드)", { 0.25, 0.65, 0.95 }, 5, "Knight"))
    end
    if canBuildMore and not st.hasArchery then
        add(card("build_archery", "궁술장 건설", "체력 900 / 궁수 최대 2명 생산\n원거리 지원 사격", { 0.28, 0.78, 0.42 }, 4, "Archer"))
    end
    if canBuildMore and not st.hasMageTower then
        add(card("build_mage_tower", "마법사 건물 건설", "체력 800 / 마법사 생산\n불·물·바람 속성 선택", { 0.60, 0.35, 0.90 }, 4, "Mage"))
    end
    if not st.hasDefenseTower and hasValidSpot(defSpot) then
        add(card("build_defense_tower", "방어 타워 건설", "체력 650 / 사거리 250\n자동 사격 (전용 자리)", { 0.35, 0.72, 0.55 }, 3, "tower"))
    end
    -- 최종 유닛: 왕 (한 판 1회 · 건물 2개 이상)
    if not st.kingUsed and countBuildings(team) >= 2 and gold >= getChoiceCost("summon_king") then
        add(card("summon_king", "왕 출격 (최종 유닛)", "체력 480 · 공격 46 · 한 판 1회\n주변 아군 공격 +15% · 방어 +3", { 1.0, 0.80, 0.25 }, 6, "King"))
    end

    -- 병영: 전사 라인 · 창병 라인
    if st.hasBarracks then
        if st.knightCap < World.MAX_CAP_LIMIT then
            add(card("knight_cap_plus", U[st.warriorClass].name .. " 정원 추가",
                "전사 라인 최대 정원 +1\n(현재 " .. st.knightCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.2, 0.75, 0.85 }, 2, st.warriorClass))
        end
        if st.knightSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            add(card("knight_skill_def_atk", "근접 라인 강화",
                "전사·창병 라인 방어 +4 · 공격 +5\n(강화 " .. st.knightSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 0.55, 0.62, 0.78 }, 3, st.warriorClass))
        end
        if st.warriorClass == "Knight" then
            add(card("promote_swordsman", "전직: 검사", "전사 → 검사 (체력 262 · 방어 8)\n단단한 방어형 근접", { 0.55, 0.70, 1.0 }, 4, "Swordsman"))
            add(card("promote_berserker", "전직: 광전사", "전사 → 광전사 (공격 30)\n체력 50% 이하 공격 +45%", { 0.95, 0.45, 0.35 }, 4, "Berserker"))
        end
        if not st.lancerUnlocked then
            add(card("unlock_lancer", "창병 훈련", "병영에서 창병 생산 시작\n(창병 최대 2명 · 사거리 50)", { 0.50, 0.66, 0.95 }, 4, "Lancer"))
        else
            if st.lancerCap < World.MAX_CAP_LIMIT then
                add(card("lancer_cap_plus", U[st.lancerClass].name .. " 정원 추가",
                    "창병 라인 최대 정원 +1\n(현재 " .. st.lancerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.45, 0.62, 0.92 }, 2, st.lancerClass))
            end
            if st.lancerClass == "Lancer" then
                add(card("promote_horseman", "전직: 기마병", "창병 → 기마병 (체력 300 · 속도 100)\n빠른 정예 기병 · 2명 동시 공격", { 1.0, 0.78, 0.30 }, 5, "Horseman"))
            end
        end
    end

    -- 궁술장
    if st.hasArchery then
        if st.archerCap < World.MAX_CAP_LIMIT then
            add(card("archer_cap_plus", "궁수 정원 추가",
                "궁수 최대 정원 +1\n(현재 " .. st.archerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.22, 0.80, 0.55 }, 2, "Archer"))
        end
        if st.archerSkillCount < World.MAX_CLASS_SKILL_LEVEL then
            add(card("archer_skill_range_area", "궁수 스킬 강화",
                "사거리 +20% · 3인 관통 · 공격력 +5\n(강화 " .. st.archerSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 0.35, 0.88, 0.52 }, 3, "Archer"))
        end
    end

    -- 특수 유닛 해금 카드: 성직자 · 공성 투석기
    if (st.hasBarracks or st.hasArchery) and not st.special1Unlocked then
        local sp1 = U.Special1
        add(card("unlock_special1", sp1.name .. " 해금", (sp1.traitDesc or "특수 유닛") .. "\n(본성에서 생산 · 최대 2기)", sp1.color, 4, "Special1"))
    end
    if (st.hasBarracks or st.hasMageTower) and not st.special2Unlocked then
        local sp2 = U.Special2
        add(card("unlock_special2", sp2.name .. " 해금", (sp2.traitDesc or "특수 유닛") .. "\n(본성에서 생산 · 최대 2기)", sp2.color, 4, "Special2"))
    end

    if st.hasMageTower then
        if not st.mageElement then
            add(card("select_mage_element", "마법사 속성 선택", "불 / 물 / 바람 속성 확정 후\n다음 선택에서 기술 강화 가능", { 0.75, 0.45, 1.0 }, 4, "Mage"))
        elseif st.mageSkillCount < World.MAX_CLASS_SKILL_LEVEL and #getElementDetailCards(st, st.mageElement) > 0 then
            local elemName = (st.mageElement == "fire") and "불 속성" or (st.mageElement == "ice") and "물 속성" or "바람 속성"
            add(card("upgrade_chosen_element_skill", elemName .. " 기술 업그레이드",
                "확정된 " .. elemName .. " 기술 (중복불가)\n(강화 " .. st.mageSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. "회)", { 1.0, 0.55, 0.25 }, 4, "Mage"))
        end
    end

    if st.heroSkillUpCount < World.MAX_HERO_SKILL_UP then
        add(card("hero_aoe_skill", "영웅 광역 마법", "광역 피해 +15 / 반경 +15\n(단 1회 강화 가능)", { 0.92, 0.45, 0.28 }, 2, "skill"))
    end

    while #choices < 3 and #pool > 0 do
        local idx = math.random(1, #pool)
        pushChoice(table.remove(pool, idx))
    end

    -- 추천: 우선순위가 가장 높고 지금 살 수 있는 카드
    local bestIdx, bestScore = 1, -1
    for i, c in ipairs(choices) do
        local sc = (c.priority or 1) + ((gold >= c.cost) and 10 or 0)
        if sc > bestScore then bestScore = sc; bestIdx = i end
    end
    for i, c in ipairs(choices) do c.recommended = (i == bestIdx) end
    return choices
end
''')
# applyChoice: 새 카드 처리 (worker 분기 앞에 추가)
e.rep('''    if choice.id == "worker" then
        if spawnWorker(team, math.random(-20, 20), math.random(-20, 20)) then''','''    local fy = fwdY(team)
    local U = HeroRoster.getHero(isBlue and (Account.selectedHeroId or "human") or (World.redHeroId or "human")).units
    if choice.id == "build_archery" then
        done = buildAt("archery", "hasArchery", "궁술장 건설(체력 900)! 궁수 생산 시작", { 0.45, 1, 0.6 }, "궁술장 건설!")
        if done then st.archerUnlocked = true end
    elseif choice.id == "unlock_lancer" then
        if st.hasBarracks and not st.lancerUnlocked then
            st.lancerUnlocked = true
            banner("창병 훈련 시작! 병영에서 " .. U[st.lancerClass].name .. " 생산 (최대 " .. st.lancerCap .. "명)", { 0.6, 0.8, 1 })
            done = true
        end
    elseif choice.id == "lancer_cap_plus" then
        if st.lancerUnlocked and st.lancerCap < World.MAX_CAP_LIMIT then
            st.lancerCap = st.lancerCap + 1
            banner("창병 라인 정원 추가! (현재 " .. st.lancerCap .. "/" .. World.MAX_CAP_LIMIT .. "명)", { 0.6, 0.8, 1 })
            done = true
        end
    elseif choice.id == "promote_swordsman" or choice.id == "promote_berserker" then
        if st.hasBarracks and st.warriorClass == "Knight" then
            st.warriorClass = (choice.id == "promote_swordsman") and "Swordsman" or "Berserker"
            banner("전직 완료! 이제부터 병영에서 [" .. U[st.warriorClass].name .. "]이(가) 생산됩니다.", { 1, 0.85, 0.4 })
            for _, sl in ipairs(slots) do
                if sl.building == "barracks" and sl.hp > 0 then spawnSpriteFx("heal", sl.x, sl.y - 10, 0.5, 0.8) end
            end
            done = true
        end
    elseif choice.id == "promote_horseman" then
        if st.lancerUnlocked and st.lancerClass == "Lancer" then
            st.lancerClass = "Horseman"
            banner("전직 완료! 이제부터 병영에서 [" .. U.Horseman.name .. "]이 생산됩니다.", { 1, 0.85, 0.4 })
            done = true
        end
    elseif choice.id == "summon_king" then
        if not st.kingUsed and countBuildings(team) >= 2 then
            st.kingUsed = true
            spawnUnit(team, "King", basePos.x, basePos.y + fy * 95, nil)
            spawnSpriteFx("heal", basePos.x, basePos.y + fy * 95 - 20, 0.9, 1.0)
            banner("왕이 출격했습니다! 주변 아군 공격 +15% · 방어 +3 · [왕의 돌격] 사용 가능", { 1, 0.85, 0.3 })
            spawnPopup(basePos.x, basePos.y + fy * 60, "왕 출격!", { 1, 0.9, 0.3 })
            done = true
        end
    elseif choice.id == "worker" then
        if spawnWorker(team, math.random(-20, 20), math.random(-20, 20)) then''')
e.rep('''        done = buildAt("barracks", "hasBarracks", "병영 건설(체력 1000)! 기본 기사(최대 3명) 소환", { 0.4, 0.9, 1 }, "병영 건설!")
    elseif choice.id == "build_mage_tower" then
        done = buildAt("mage_tower", "hasMageTower", "타워 건설(체력 800)! 마법사 소환", { 0.8, 0.55, 1 }, "타워 건설!")''','''        done = buildAt("barracks", "hasBarracks", "병영 건설(체력 1000)! 전사(최대 3명) 생산", { 0.4, 0.9, 1 }, "병영 건설!")
    elseif choice.id == "build_mage_tower" then
        done = buildAt("mage_tower", "hasMageTower", "마법사 건물 건설(체력 800)! 마법사 생산", { 0.8, 0.55, 1 }, "마법사 건물!")''')
e.rep('''            for _, u in ipairs(World.units) do
                if u.team == team and u.type == "Knight" and u.hp > 0 then u.def = u.def + 4; u.atk = u.atk + 5 end
            end
            banner("기사 스킬 강화 (" .. st.knightSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ")!", { 0.75, 0.85, 1 })''','''            for _, u in ipairs(World.units) do
                if u.team == team and (u.line == "warrior" or u.line == "lancer") and u.hp > 0 then u.def = u.def + 4; u.atk = u.atk + 5 end
            end
            banner("근접 라인 강화 (" .. st.knightSkillCount .. "/" .. World.MAX_CLASS_SKILL_LEVEL .. ")! 방어 +4 · 공격 +5", { 0.75, 0.85, 1 })''')
e.rep('''            banner("기사 정원 추가! (현재 " .. st.knightCap''','''            banner("전사 라인 정원 추가! (현재 " .. st.knightCap''')
e.rep('''        if st.archerUnlocked and st.archerSkillCount < World.MAX_CLASS_SKILL_LEVEL then''','''        if (st.archerUnlocked or st.hasArchery) and st.archerSkillCount < World.MAX_CLASS_SKILL_LEVEL then''')
e.rep('''            local dir = isBlue and 1 or -1
            spawnUnit(team, "Special" .. idx, basePos.x + dir * 130, basePos.y + math.random(-35, 35), nil)''','''            spawnUnit(team, "Special" .. idx, basePos.x + math.random(-40, 40), basePos.y + fy * 100, nil)''')
e.rep('''                banner(((idx == "3") and "정예 특수 유닛 [" or "[") .. sp.name .. "] 해금 및 즉시 출격! (" .. (sp.traitDesc or "") .. ")", sp.color)''','''                banner("[" .. sp.name .. "] 해금 및 즉시 출격! (" .. (sp.traitDesc or "") .. ")", sp.color)''')
e.done(); print("p2b ok")
