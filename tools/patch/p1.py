from util import Ed
e=Ed()
e.rep('local GAME_VERSION = "v0.8.0"','local GAME_VERSION = "v0.11.0"')
e.rep('local BUILD_ID = "2026-11-30 #8 (Godot 전환)"','local BUILD_ID = "2026-11-30 #11 (Godot · 세로 전장)"')
e.rep('local LandscapeW, LandscapeH = 1280, 720','local LandscapeW, LandscapeH = 720, 1280   -- v0.11: 전투 화면도 세로 720x1280 가상 화면 (적 위 / 아군 아래)')
e.rep('    mapW = 1400, mapH = 720,','    mapW = 720, mapH = 1280,\n    UNIT_SPEED_SCALE = 0.65,   -- 세로 전장은 본성 사이가 짧아 이동 속도 보정\n    HERO_FIXED = true,         -- 영웅(왕)은 전장에 나오지 않음 (스킬만 사용)\n    bgPath = nil, bgScale = 1,')
# UI 위치 (세로 전장)
e.rep('''    drawBtn     = { x = LandscapeW / 2 - 160, y = LandscapeH - 76, w = 320, h = 56, cost = 80 },
    heroSkillIcon = { x = 22, y = LandscapeH - 156, size = 62 },
    surrenderBtn  = { x = LandscapeW - 310, y = 16, w = 66, h = 34 },
    autoBattleBtn = { x = 396, y = 16, w = 136, h = 34 },''','''    drawBtn     = { x = 552, y = 1084, w = 156, h = 92, cost = 80 },   -- 오른쪽 중하단 떠 있는 건설 버튼
    heroSkillIcon = { x = 12, y = 566, size = 76 },                     -- 왼쪽 가운데: 영웅 광역 마법
    kingSkillIcon = { x = 12, y = 690, size = 76 },                     -- 그 아래: 왕의 돌격 (왕 생존 시)
    surrenderBtn  = { x = 622, y = 52, w = 88, h = 38 },
    autoBattleBtn = { x = 510, y = 8, w = 200, h = 40 },''')
e.rep('''    UI.drawBtn.x = World.winW / 2 - UI.drawBtn.w / 2
    UI.drawBtn.y = World.winH - 76
    UI.heroSkillIcon.x = 22
    UI.heroSkillIcon.y = World.winH - 156
    UI.surrenderBtn.x = World.winW - 310
    UI.surrenderBtn.y = 16
    Screen.updateLandscape()''','''    Screen.updateLandscape()''')
e.rep('''local function syncWindowOrientationForPhase(phase)
    if phase == "title" then
        applyPortraitResolution()
    else
        applyResolution(LandscapeW, LandscapeH)
    end
end''','''local function syncWindowOrientationForPhase(phase)
    -- v0.11: 인트로·전투 모두 세로 화면 (휴대폰을 돌리지 않아도 됨)
    applyPortraitResolution()
    World.winW, World.winH = LandscapeW, LandscapeH
    Screen.updateLandscape()
end''')
# 기본 슬롯 (맵 파일이 없을 때) — 세로 배치
e.rep('''    World.blueBasePos = { x = 110, y = 400 }
    World.redBasePos  = { x = 1290, y = 400 }
    World.blueMinePos = { x = 120, y = 175 }
    World.redMinePos  = { x = 1280, y = 175 }
    World.blueDefenseSpot = { x = 455, y = 390 }
    World.redDefenseSpot  = { x = 945, y = 390 }
    World.blueSlots = {
        { x = 235, y = 230, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        { x = 235, y = 390, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        { x = 235, y = 550, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        { x = 335, y = 245, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        newSlot(335, 535)
    }
    World.redSlots = {
        { x = 1165, y = 230, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        { x = 1165, y = 390, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        { x = 1165, y = 550, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        { x = 1065, y = 245, building = nil, hp = 0, maxHp = 0, spawnTimer = 0, spawnInterval = 3.0, isProducing = false, nextType = "Knight" },
        newSlot(1065, 535)
    }''','''    World.blueBasePos = { x = 360, y = 1085 }
    World.redBasePos  = { x = 360, y = 188 }
    World.blueMinePos = { x = 145, y = 1115 }
    World.redMinePos  = { x = 575, y = 222 }
    World.blueDefenseSpot = { x = 360, y = 824 }
    World.redDefenseSpot  = { x = 360, y = 478 }
    World.blueSlots = { newSlot(201, 1004), newSlot(201, 931), newSlot(519, 1004), newSlot(519, 931), newSlot(360, 914) }
    World.redSlots = { newSlot(201, 291), newSlot(201, 363), newSlot(519, 291), newSlot(519, 363), newSlot(360, 381) }''')
e.rep('''        World.cliffs, World.groundSpec = {}, nil
    end''','''        World.cliffs, World.groundSpec = {}, nil
        World.bgPath, World.bgScale = nil, 1
    end
    -- 세로 맵: 배경 그림(지형·나무 포함) + 통과 불가 사각형(바다·고원·절벽)
    if data.bgImage then World.bgPath = data.bgImage; World.bgScale = data.bgScale or 1 end
    if data.blocks then World.cliffs = data.blocks end''')
# 영웅은 전장에 나오지 않음 → 이동 처리 끔
e.rep('''    hero.isMoving = false
    if not anyModalOpen() then
        local hMoveX, hMoveY = 0, 0''','''    hero.isMoving = false
    if not World.HERO_FIXED and not anyModalOpen() then
        local hMoveX, hMoveY = 0, 0''')
# 리셋 후 영웅 위치 = 본성 (스킬 시전 기준점)
e.rep('''    buildNavGrid()
    if nextPhase == "prep" and World.mapInfo''','''    buildNavGrid()
    hero.x, hero.y = World.blueBasePos.x, World.blueBasePos.y - 60
    redHero.x, redHero.y = World.redBasePos.x, World.redBasePos.y + 60
    if nextPhase == "prep" and World.mapInfo''')
# 탭 이동 제거 (영웅 고정)
e.rep('''            if (World.dragDist or 0) < 14 then
                local vx, vy = Screen.toVirtual(x, y)''','''            if (World.dragDist or 0) < 14 and not World.HERO_FIXED then
                local vx, vy = Screen.toVirtual(x, y)''')
# 광역 마법 조준: 카메라 없음, 세로 범위
e.rep('''        local worldX = math.max(60, math.min(World.mapW - 60, x + World.camX))
        local worldY = math.max(130, math.min(World.mapH - 100, y))
        hero.targetingMode = false''','''        if y < 100 or y > 1190 then return end   -- 위·아래 HUD를 누르면 시전 안 함
        local worldX = math.max(30, math.min(World.mapW - 30, x + World.camX))
        local worldY = math.max(110, math.min(World.mapH - 90, y))
        hero.targetingMode = false''')
# 카드 3장 세로 배치
e.rep('''local function getCardRect(index)
    local cardW, cardH = 235, 155
    local gap = 24
    local totalW = cardW * 3 + gap * 2
    local startX = (World.winW - totalW) / 2
    local y = World.winH / 2 - cardH / 2
    return startX + (index - 1) * (cardW + gap), y, cardW, cardH
end''','''local function getCardRect(index)
    -- 세로 화면: 카드 3장을 위에서 아래로 쌓음
    local cardW, cardH = 560, 158
    local gap = 26
    local totalH = cardH * 3 + gap * 2
    local startY = (World.winH - totalH) / 2 + 10
    return (World.winW - cardW) / 2, startY + (index - 1) * (cardH + gap), cardW, cardH
end''')
e.rep('''local function getChoiceModalButtons(withReroll)
    local y, h = World.winH / 2 + 112, 38''','''local function getChoiceModalButtons(withReroll)
    local y, h = World.winH / 2 + 300, 56''')
e.rep('''        return { x = World.winW / 2 - 200, y = y, w = 180, h = h }, { x = World.winW / 2 + 20, y = y, w = 200, h = h }
    end
    return { x = World.winW / 2 - 90, y = y, w = 180, h = h }, nil''','''        return { x = World.winW / 2 - 270, y = y, w = 250, h = h }, { x = World.winW / 2 + 20, y = y, w = 250, h = h }
    end
    return { x = World.winW / 2 - 125, y = y, w = 250, h = h }, nil''')
e.done()
print("p1 ok")
