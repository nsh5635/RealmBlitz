-- Realm Blitz 전용 맵 에디터 (editor.lua)
-- 실행 방법: main.lua에서 require("editor") 하거나 독립 실행 모듈로 사용

local Editor = {}

Editor.winW = 1280
Editor.winH = 720
Editor.mapW = 1400
Editor.mapH = 720
Editor.camX = 0
Editor.gridSize = 32
Editor.snapToGrid = true
Editor.isDraggingCam = false
Editor.isPainting = false
Editor.isErasing = false
Editor.saveFileName = "map_custom.lua"
Editor.statusMsg = "준비 완료 — 좌클릭: 배치, 우클릭: 삭제, G: 그리드 스냅, S: 저장, L: 불러오기"
Editor.statusTimer = 5.0

Editor.tools = {
    { id = "blue_base",    key = "1", label = "아군 본성",     color = { 0.25, 0.65, 1.00 }, unique = true },
    { id = "red_base",     key = "2", label = "적군 본성",     color = { 1.00, 0.35, 0.35 }, unique = true },
    { id = "blue_mine",    key = "3", label = "아군 금광",     color = { 0.95, 0.80, 0.20 }, unique = true },
    { id = "red_mine",     key = "4", label = "적군 금광",     color = { 1.00, 0.55, 0.20 }, unique = true },
    { id = "blue_def_spot",key = "5", label = "아군 방어용탑",  color = { 0.35, 0.88, 0.58 }, unique = true },
    { id = "red_def_spot", key = "6", label = "적군 방어용탑",  color = { 0.95, 0.45, 0.65 }, unique = true },
    { id = "blue_slot",    key = "7", label = "아군 건물슬롯", color = { 0.30, 0.75, 1.00 }, unique = false },
    { id = "red_slot",     key = "8", label = "적군 건물슬롯", color = { 1.00, 0.40, 0.40 }, unique = false },
    { id = "tree",         key = "9", label = "나무",          color = { 0.18, 0.52, 0.22 }, unique = false },
    { id = "rock",         key = "0", label = "바위",          color = { 0.55, 0.58, 0.62 }, unique = false },
    { id = "bush",         key = "-", label = "덤불",          color = { 0.28, 0.66, 0.30 }, unique = false }
}

Editor.selectedToolIndex = 7 -- 기본: 아군 건물슬롯

Editor.mapData = {
    mapW = 1400,
    mapH = 720,
    blueBase = { x = 112, y = 416 },
    redBase  = { x = 1280, y = 416 },
    blueMine = { x = 128, y = 192 },
    redMine  = { x = 1280, y = 192 },
    blueDefenseSpot = { x = 448, y = 384 },
    redDefenseSpot  = { x = 960, y = 384 },
    blueSlots = {
        { x = 224, y = 224 },
        { x = 224, y = 384 },
        { x = 224, y = 544 },
        { x = 320, y = 256 }
    },
    redSlots = {
        { x = 1184, y = 224 },
        { x = 1184, y = 384 },
        { x = 1184, y = 544 },
        { x = 1088, y = 256 }
    },
    trees = {},
    rocks = {},
    bushes = {}
}

local function setStatus(msg, sec)
    Editor.statusMsg = msg
    Editor.statusTimer = sec or 3.0
end

local function loadFont()
    if love.filesystem.getInfo("NanumGothic.ttf") then
        local ok, font = pcall(love.graphics.newFont, "NanumGothic.ttf", 14)
        if ok and font then
            love.graphics.setFont(font)
        end
    end
end

local function snapCoord(x, y)
    local sx = math.max(48, math.min(Editor.mapW - 48, x))
    local sy = math.max(96, math.min(Editor.mapH - 72, y))
    if Editor.snapToGrid then
        local g = Editor.gridSize
        sx = math.floor((sx + g / 2) / g) * g
        sy = math.floor((sy + g / 2) / g) * g
    end
    return sx, sy
end

local function getCurrentTool()
    return Editor.tools[Editor.selectedToolIndex]
end

local function removeNearList(list, wx, wy, radius)
    for i = #list, 1, -1 do
        local dx = list[i].x - wx
        local dy = list[i].y - wy
        if math.sqrt(dx * dx + dy * dy) <= radius then
            table.remove(list, i)
            return true
        end
    end
    return false
end

local function applyToolAt(wx, wy)
    local tool = getCurrentTool()
    if not tool then return end
    local sx, sy = snapCoord(wx, wy)
    local md = Editor.mapData

    if tool.id == "blue_base" then
        md.blueBase = { x = sx, y = sy }
    elseif tool.id == "red_base" then
        md.redBase = { x = sx, y = sy }
    elseif tool.id == "blue_mine" then
        md.blueMine = { x = sx, y = sy }
    elseif tool.id == "red_mine" then
        md.redMine = { x = sx, y = sy }
    elseif tool.id == "blue_def_spot" then
        md.blueDefenseSpot = { x = sx, y = sy }
    elseif tool.id == "red_def_spot" then
        md.redDefenseSpot = { x = sx, y = sy }
    elseif tool.id == "blue_slot" then
        if not removeNearList(md.blueSlots, sx, sy, 18) then
            table.insert(md.blueSlots, { x = sx, y = sy })
        end
    elseif tool.id == "red_slot" then
        if not removeNearList(md.redSlots, sx, sy, 18) then
            table.insert(md.redSlots, { x = sx, y = sy })
        end
    elseif tool.id == "tree" then
        if not removeNearList(md.trees, sx, sy, 18) then
            table.insert(md.trees, { x = sx, y = sy })
        end
    elseif tool.id == "rock" then
        if not removeNearList(md.rocks, sx, sy, 16) then
            table.insert(md.rocks, { x = sx, y = sy })
        end
    elseif tool.id == "bush" then
        if not removeNearList(md.bushes, sx, sy, 16) then
            table.insert(md.bushes, { x = sx, y = sy })
        end
    end
end

local function eraseAt(wx, wy)
    local md = Editor.mapData
    if removeNearList(md.trees, wx, wy, 26) then return end
    if removeNearList(md.rocks, wx, wy, 24) then return end
    if removeNearList(md.bushes, wx, wy, 24) then return end
    if removeNearList(md.blueSlots, wx, wy, 28) then return end
    if removeNearList(md.redSlots, wx, wy, 28) then return end
end

local function serializePoint(pt)
    if not pt then return "nil" end
    return string.format("{ x = %d, y = %d }", pt.x, pt.y)
end

local function serializeList(list)
    local lines = { "{" }
    for _, item in ipairs(list) do
        table.insert(lines, string.format("    { x = %d, y = %d },", item.x, item.y))
    end
    table.insert(lines, "}")
    return table.concat(lines, "\n")
end

function Editor.saveMap()
    local md = Editor.mapData
    local warnings = {}
    if not md.blueBase or not md.redBase then table.insert(warnings, "양 진영 본성 필수") end
    if not md.blueMine or not md.redMine then table.insert(warnings, "양 진영 금광 필수") end
    if not md.blueDefenseSpot or not md.redDefenseSpot then table.insert(warnings, "방어용 탑 자리 권장") end

    local content = table.concat({
        "-- Realm Blitz 맵 데이터 파일",
        "return {",
        "    mapW = " .. md.mapW .. ",",
        "    mapH = " .. md.mapH .. ",",
        "    blueBase = " .. serializePoint(md.blueBase) .. ",",
        "    redBase = " .. serializePoint(md.redBase) .. ",",
        "    blueMine = " .. serializePoint(md.blueMine) .. ",",
        "    redMine = " .. serializePoint(md.redMine) .. ",",
        "    blueDefenseSpot = " .. serializePoint(md.blueDefenseSpot) .. ",",
        "    redDefenseSpot = " .. serializePoint(md.redDefenseSpot) .. ",",
        "    blueSlots = " .. serializeList(md.blueSlots) .. ",",
        "    redSlots = " .. serializeList(md.redSlots) .. ",",
        "    trees = " .. serializeList(md.trees) .. ",",
        "    rocks = " .. serializeList(md.rocks) .. ",",
        "    bushes = " .. serializeList(md.bushes),
        "}"
    }, "\n")

    local ok, err = love.filesystem.write(Editor.saveFileName, content)
    if ok then
        local warnText = (#warnings > 0) and (" (주의: " .. table.concat(warnings, ", ") .. ")") or ""
        setStatus("저장 완료: " .. Editor.saveFileName .. warnText, 4.0)
    else
        setStatus("저장 실패: " .. tostring(err), 4.0)
    end
end

function Editor.loadMap()
    if not love.filesystem.getInfo(Editor.saveFileName) then
        setStatus("불러올 파일(" .. Editor.saveFileName .. ")이 없습니다.", 3.5)
        return
    end
    local chunk, loadErr = love.filesystem.load(Editor.saveFileName)
    if not chunk then
        setStatus("맵 파싱 오류: " .. tostring(loadErr), 3.5)
        return
    end
    local ok, data = pcall(chunk)
    if ok and type(data) == "table" then
        Editor.mapData = data
        setStatus("불러오기 완료: " .. Editor.saveFileName, 3.5)
    else
        setStatus("맵 데이터 형식 오류", 3.5)
    end
end

function Editor.clearDecorAndSlots()
    Editor.mapData.blueSlots = {}
    Editor.mapData.redSlots = {}
    Editor.mapData.trees = {}
    Editor.mapData.rocks = {}
    Editor.mapData.bushes = {}
    setStatus("건물 슬롯 및 장식 오브젝트를 초기화했습니다.", 3.0)
end

function Editor.load()
    love.window.setMode(Editor.winW, Editor.winH)
    love.window.setTitle("Realm Blitz - 맵 에디터")
    love.graphics.setDefaultFilter("nearest", "nearest")
    loadFont()
end

function Editor.keypressed(key)
    for i, t in ipairs(Editor.tools) do
        if key == t.key then
            Editor.selectedToolIndex = i
            setStatus("선택된 도구: " .. t.label, 2.0)
            return
        end
    end
    if key == "g" then
        Editor.snapToGrid = not Editor.snapToGrid
        setStatus("그리드 스냅(" .. Editor.gridSize .. "px): " .. (Editor.snapToGrid and "ON" or "OFF"), 2.0)
    elseif key == "s" then
        Editor.saveMap()
    elseif key == "l" then
        Editor.loadMap()
    elseif key == "c" then
        Editor.clearDecorAndSlots()
    end
end

local function getTopButtonRect(index)
    local bw, bh, gap = 98, 28, 6
    local startX = 16 + (index - 1) * (bw + gap)
    return startX, 42, bw, bh
end

function Editor.mousepressed(x, y, button)
    if y <= 76 then
        for i = 1, #Editor.tools do
            local bx, by, bw, bh = getTopButtonRect(i)
            if x >= bx and x <= bx + bw and y >= by and y <= by + bh then
                Editor.selectedToolIndex = i
                setStatus("선택된 도구: " .. Editor.tools[i].label, 2.0)
                return
            end
        end
        return
    end

    local wx = x + Editor.camX
    local wy = y
    if button == 1 then
        Editor.isPainting = true
        applyToolAt(wx, wy)
    elseif button == 2 then
        Editor.isErasing = true
        eraseAt(wx, wy)
    elseif button == 3 then
        Editor.isDraggingCam = true
    end
end

function Editor.mousereleased(x, y, button)
    if button == 1 then Editor.isPainting = false end
    if button == 2 then Editor.isErasing = false end
    if button == 3 then Editor.isDraggingCam = false end
end

function Editor.mousemoved(x, y, dx, dy)
    if Editor.isDraggingCam then
        Editor.camX = math.max(0, math.min(Editor.mapW - Editor.winW, Editor.camX - dx))
        return
    end
    if y > 76 then
        local wx = x + Editor.camX
        local wy = y
        if Editor.isPainting then
            applyToolAt(wx, wy)
        elseif Editor.isErasing then
            eraseAt(wx, wy)
        end
    end
end

function Editor.wheelmoved(x, y)
    Editor.camX = math.max(0, math.min(Editor.mapW - Editor.winW, Editor.camX - y * 60))
end

function Editor.update(dt)
    if Editor.statusTimer > 0 then
        Editor.statusTimer = math.max(0, Editor.statusTimer - dt)
    end
    local moveSpeed = 480
    if love.keyboard.isDown("right") then
        Editor.camX = math.min(Editor.mapW - Editor.winW, Editor.camX + moveSpeed * dt)
    elseif love.keyboard.isDown("left") then
        Editor.camX = math.max(0, Editor.camX - moveSpeed * dt)
    end
end

local function drawMarker(pt, label, r, g, b)
    if not pt then return end
    love.graphics.setColor(r, g, b, 0.30)
    love.graphics.rectangle("fill", pt.x - 28, pt.y - 28, 56, 56, 8)
    love.graphics.setColor(r, g, b, 0.95)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", pt.x - 28, pt.y - 28, 56, 56, 8)
    love.graphics.setLineWidth(1)
    love.graphics.printf(label, pt.x - 42, pt.y - 8, 84, "center")
end

function Editor.draw()
    love.graphics.clear(0.28, 0.50, 0.25)
    love.graphics.push()
    love.graphics.translate(-math.floor(Editor.camX), 0)

    -- 그리드 표시
    if Editor.snapToGrid then
        love.graphics.setColor(1, 1, 1, 0.08)
        for gx = 0, Editor.mapW, Editor.gridSize do
            love.graphics.line(gx, 76, gx, Editor.mapH)
        end
        for gy = 96, Editor.mapH, Editor.gridSize do
            love.graphics.line(0, gy, Editor.mapW, gy)
        end
    end

    -- 중앙선
    love.graphics.setColor(1, 1, 1, 0.22)
    love.graphics.line(Editor.mapW / 2, 90, Editor.mapW / 2, Editor.mapH - 40)

    -- 고정/진영 요소
    local md = Editor.mapData
    drawMarker(md.blueBase, "아군본성", 0.2, 0.65, 1.0)
    drawMarker(md.redBase,  "적군본성", 1.0, 0.30, 0.30)
    drawMarker(md.blueMine, "아군금광", 0.95, 0.78, 0.15)
    drawMarker(md.redMine,  "적군금광", 1.0, 0.52, 0.18)
    drawMarker(md.blueDefenseSpot, "방어용탑", 0.35, 0.88, 0.58)
    drawMarker(md.redDefenseSpot,  "방어용탑", 0.95, 0.45, 0.65)

    for _, sl in ipairs(md.blueSlots) do
        drawMarker(sl, "아군슬롯", 0.25, 0.75, 1.0)
    end
    for _, sl in ipairs(md.redSlots) do
        drawMarker(sl, "적군슬롯", 1.0, 0.40, 0.40)
    end

    for _, tr in ipairs(md.trees) do
        love.graphics.setColor(0.16, 0.45, 0.20)
        love.graphics.circle("fill", tr.x, tr.y, 18)
        love.graphics.setColor(0.85, 1.0, 0.85)
        love.graphics.printf("나무", tr.x - 20, tr.y - 7, 40, "center")
    end
    for _, rk in ipairs(md.rocks) do
        love.graphics.setColor(0.50, 0.52, 0.56)
        love.graphics.ellipse("fill", rk.x, rk.y, 16, 12)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("바위", rk.x - 20, rk.y - 7, 40, "center")
    end
    for _, bs in ipairs(md.bushes) do
        love.graphics.setColor(0.24, 0.58, 0.26)
        love.graphics.circle("fill", bs.x, bs.y, 13)
        love.graphics.setColor(0.9, 1.0, 0.9)
        love.graphics.printf("덤불", bs.x - 20, bs.y - 7, 40, "center")
    end

    -- 커서 프리뷰
    local mx, my = love.mouse.getX(), love.mouse.getY()
    if my > 76 then
        local sx, sy = snapCoord(mx + Editor.camX, my)
        local curTool = getCurrentTool()
        love.graphics.setColor(curTool.color[1], curTool.color[2], curTool.color[3], 0.45)
        love.graphics.rectangle("line", sx - 24, sy - 24, 48, 48, 6)
    end

    love.graphics.pop()

    -- 상단 툴바
    love.graphics.setColor(0.08, 0.10, 0.14, 0.95)
    love.graphics.rectangle("fill", 0, 0, Editor.winW, 76)

    love.graphics.setColor(1.0, 0.90, 0.35)
    love.graphics.print("맵 에디터 | [1~-] 도구선택  [좌클릭] 배치/토글  [우클릭] 삭제  [휠/좌우키] 이동  [G] 그리드:" .. (Editor.snapToGrid and "ON" or "OFF") .. "  [S] 저장  [L] 불러오기  [C] 초기화", 16, 10)

    for i, t in ipairs(Editor.tools) do
        local bx, by, bw, bh = getTopButtonRect(i)
        local selected = (i == Editor.selectedToolIndex)
        love.graphics.setColor(selected and t.color[1] or 0.20, selected and t.color[2] or 0.23, selected and t.color[3] or 0.30)
        love.graphics.rectangle("fill", bx, by, bw, bh, 5)
        love.graphics.setColor(selected and 1 or 0.55, selected and 1 or 0.55, selected and 1 or 0.55)
        love.graphics.rectangle("line", bx, by, bw, bh, 5)
        love.graphics.setColor(selected and 0.05 or 0.92, selected and 0.05 or 0.92, selected and 0.05 or 0.92)
        love.graphics.printf("[" .. t.key .. "] " .. t.label, bx + 2, by + 7, bw - 4, "center")
    end

    if Editor.statusTimer > 0 then
        love.graphics.setColor(0, 0, 0, 0.80)
        love.graphics.rectangle("fill", 20, Editor.winH - 42, Editor.winW - 40, 28, 6)
        love.graphics.setColor(0.75, 1.0, 0.80)
        love.graphics.printf(Editor.statusMsg, 26, Editor.winH - 35, Editor.winW - 52, "left")
    end
end

-- 단독 실행 시에도 동작하도록 기본 LÖVE 콜백 바인딩
if not love.load then
    function love.load() Editor.load() end
    function love.update(dt) Editor.update(dt) end
    function love.draw() Editor.draw() end
    function love.keypressed(k) Editor.keypressed(k) end
    function love.mousepressed(x, y, b) Editor.mousepressed(x, y, b) end
    function love.mousereleased(x, y, b) Editor.mousereleased(x, y, b) end
    function love.mousemoved(x, y, dx, dy) Editor.mousemoved(x, y, dx, dy) end
    function love.wheelmoved(x, y) Editor.wheelmoved(x, y) end
end

return Editor