from util import Ed
e=Ed()
S=e
# ============ A. 가로 전투 ============
e.rep('local GAME_VERSION = "v0.11.0"','local GAME_VERSION = "v0.12.0"')
e.rep('local BUILD_ID = "2026-11-30 #11 (Godot · 세로 전장)"','local BUILD_ID = "2026-11-30 #12 (가로 전장 · 매칭 · 날씨)"')
e.rep('local LandscapeW, LandscapeH = 720, 1280   -- v0.11: 전투 화면도 세로 720x1280 가상 화면 (적 위 / 아군 아래)',
      'local LandscapeW, LandscapeH = 1280, 720   -- v0.12: 전투 화면은 다시 가로 (아군 왼쪽 / 적군 오른쪽)')
e.rep('''    mapW = 720, mapH = 1280,
    UNIT_SPEED_SCALE = 0.65,   -- 세로 전장은 본성 사이가 짧아 이동 속도 보정''','''    mapW = 1400, mapH = 720,
    UNIT_SPEED_SCALE = 0.8,
    weather = "clear", weatherFx = nil, shake = 0, hitstop = 0, dmgNums = {},''')
e.rep('''    drawBtn     = { x = 552, y = 1084, w = 156, h = 92, cost = 80 },   -- 오른쪽 중하단 떠 있는 건설 버튼
    heroSkillIcon = { x = 12, y = 566, size = 76 },                     -- 왼쪽 가운데: 영웅 광역 마법
    kingSkillIcon = { x = 12, y = 690, size = 76 },                     -- 그 아래: 왕의 돌격 (왕 생존 시)
    surrenderBtn  = { x = 622, y = 52, w = 88, h = 38 },
    autoBattleBtn = { x = 510, y = 8, w = 200, h = 40 },''','''    drawBtn     = { x = 510, y = 640, w = 260, h = 70, cost = 80 },    -- 아래 가운데 건설 버튼
    heroSkillIcon = { x = 14, y = 250, size = 80 },                     -- 왼쪽: 영웅 광역 마법
    kingSkillIcon = { x = 14, y = 380, size = 80 },                     -- 그 아래: 왕의 돌격 (왕 생존 시)
    surrenderBtn  = { x = 1176, y = 84, w = 90, h = 40 },
    autoBattleBtn = { x = 14, y = 84, w = 190, h = 40 },
    armyMenuOpen = false,
    matching = nil,''')
e.rep('''local function syncWindowOrientationForPhase(phase)
    -- v0.11: 인트로·전투 모두 세로 화면 (휴대폰을 돌리지 않아도 됨)
    applyPortraitResolution()
    World.winW, World.winH = LandscapeW, LandscapeH
    Screen.updateLandscape()
end''','''local function syncWindowOrientationForPhase(phase)
    -- 인트로 = 세로 화면 / 전투 = 가로 화면 (휴대폰은 화면 방향도 자동 전환)
    if phase == "title" then
        applyPortraitResolution()
    else
        local s = 1.0
        if love.window and love.window.getDesktopDimensions then
            local dw, dh = love.window.getDesktopDimensions()
            if dw and dh and dw > 0 and dh > 0 then s = math.min(1.0, dw * 0.92 / LandscapeW, dh * 0.86 / LandscapeH) end
        end
        applyResolution(LandscapeW, LandscapeH, math.floor(LandscapeW * s), math.floor(LandscapeH * s))
    end
    Screen.updateLandscape()
end''')
e.rep('''    World.blueBasePos = { x = 360, y = 1085 }
    World.redBasePos  = { x = 360, y = 188 }
    World.blueMinePos = { x = 145, y = 1115 }
    World.redMinePos  = { x = 575, y = 222 }
    World.blueDefenseSpot = { x = 360, y = 824 }
    World.redDefenseSpot  = { x = 360, y = 478 }
    World.blueSlots = { newSlot(201, 1004), newSlot(201, 931), newSlot(519, 1004), newSlot(519, 931), newSlot(360, 914) }
    World.redSlots = { newSlot(201, 291), newSlot(201, 363), newSlot(519, 291), newSlot(519, 363), newSlot(360, 381) }''','''    World.blueBasePos = { x = 110, y = 400 }
    World.redBasePos  = { x = 1290, y = 400 }
    World.blueMinePos = { x = 120, y = 175 }
    World.redMinePos  = { x = 1280, y = 175 }
    World.blueDefenseSpot = { x = 455, y = 390 }
    World.redDefenseSpot  = { x = 945, y = 390 }
    World.blueSlots = { newSlot(235, 230), newSlot(235, 390), newSlot(235, 550), newSlot(335, 245), newSlot(335, 535) }
    World.redSlots = { newSlot(1165, 230), newSlot(1165, 390), newSlot(1165, 550), newSlot(1065, 245), newSlot(1065, 535) }''')
e.rep('''    hero.x, hero.y = World.blueBasePos.x, World.blueBasePos.y - 60
    redHero.x, redHero.y = World.redBasePos.x, World.redBasePos.y + 60''','''    hero.x, hero.y = World.blueBasePos.x + 70, World.blueBasePos.y
    redHero.x, redHero.y = World.redBasePos.x - 70, World.redBasePos.y''')
# 전진 방향: 아군 = 오른쪽(+x), 적군 = 왼쪽(-x)
e.rep('''-- 팀 전진 방향 (아군 = 위쪽 -1, 적군 = 아래쪽 +1)
local function fwdY(team) return (team == "blue") and -1 or 1 end''','''-- 팀 전진 방향 (가로 전장: 아군 = 오른쪽 +1, 적군 = 왼쪽 -1)
local function fwdY(team) return (team == "blue") and 1 or -1 end''')
e.rep('''    local spawnX = customX or (basePos.x + math.random(-30, 30))
    local spawnY = customY or (basePos.y + ((team == "blue") and -90 or 90))''','''    local spawnX = customX or (basePos.x + ((team == "blue") and 110 or -110))
    local spawnY = customY or (basePos.y + math.random(-40, 40))''')
e.rep('''                spawnUnit(team, unitType, slot.x + (xOff or 0) + math.random(-8, 8), slot.y + fy * 46, slot)''','''                spawnUnit(team, unitType, slot.x + fy * 46, slot.y + (xOff or 0) + math.random(-8, 8), slot)''')
e.rep('''                        spawnUnit(team, sp.uType, basePos.x + math.random(-48, 48), basePos.y + fy * 100, nil)''','''                        spawnUnit(team, sp.uType, basePos.x + fy * 120, basePos.y + math.random(-48, 48), nil)''')
e.rep('''            spawnUnit(team, "Special" .. idx, basePos.x + math.random(-40, 40), basePos.y + fy * 100, nil)''','''            spawnUnit(team, "Special" .. idx, basePos.x + fy * 120, basePos.y + math.random(-40, 40), nil)''')
e.rep('''            spawnUnit(team, "King", basePos.x, basePos.y + fy * 95, nil)
            spawnSpriteFx("heal", basePos.x, basePos.y + fy * 95 - 20, 0.9, 1.0)''','''            spawnUnit(team, "King", basePos.x + fy * 110, basePos.y, nil)
            spawnSpriteFx("heal", basePos.x + fy * 110, basePos.y - 20, 0.9, 1.0)''')
e.rep('''            spawnPopup(basePos.x, basePos.y + fy * 60, "왕 출격!", { 1, 0.9, 0.3 })''','''            spawnPopup(basePos.x + fy * 110, basePos.y - 60, "왕 출격!", { 1, 0.9, 0.3 })''')
e.rep('''        if y < 100 or y > 1190 then return end   -- 위·아래 HUD를 누르면 시전 안 함
        local worldX = math.max(30, math.min(World.mapW - 30, x + World.camX))
        local worldY = math.max(110, math.min(World.mapH - 90, y))''','''        if y < 78 then return end   -- 위 HUD를 누르면 시전 안 함
        local worldX = math.max(30, math.min(World.mapW - 30, x + World.camX))
        local worldY = math.max(100, math.min(World.mapH - 50, y))''')
e.rep('''    -- 세로 화면: 카드 3장을 위에서 아래로 쌓음
    local cardW, cardH = 560, 158
    local gap = 26
    local totalH = cardH * 3 + gap * 2
    local startY = (World.winH - totalH) / 2 + 10
    return (World.winW - cardW) / 2, startY + (index - 1) * (cardH + gap), cardW, cardH''','''    -- 가로 화면: 카드 3장을 나란히
    local cardW, cardH = 384, 230
    local gap = 22
    local totalW = cardW * 3 + gap * 2
    local startX = (World.winW - totalW) / 2
    return startX + (index - 1) * (cardW + gap), World.winH / 2 - cardH / 2 + 4, cardW, cardH''')
e.rep('''    local y, h = World.winH / 2 + 300, 56''','''    local y, h = World.winH / 2 + 140, 54''')
e.rep('''    local by = isBlue and (y - 142) or (y + 50)''','''    local by = y - 142''')
e.rep('''    love.graphics.printf(math.ceil(hp) .. " / " .. maxHp, x - 70 + 1, by + (isBlue and -14 or 37) + 1, 140, "center")
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(math.ceil(hp) .. " / " .. maxHp, x - 70, by + (isBlue and -14 or 37), 140, "center")''','''    love.graphics.printf(math.ceil(hp) .. " / " .. maxHp, x - 70 + 1, by - 13, 140, "center")
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(math.ceil(hp) .. " / " .. maxHp, x - 70, by - 14, 140, "center")''')
e.done(); print("p7 A ok")
