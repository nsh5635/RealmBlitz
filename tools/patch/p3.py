from util import Ed
e=Ed()
# 모듈
e.rep('''local StageMaps = require("stage_maps")
StageMaps.setParser(SaveSystem.parse)''','''local StageMaps = require("stage_maps")
local Skin = require("ui_skin")          -- v0.10 Tiny Swords UI 스킨
local IntroScene = require("intro_scene") -- v0.10.1 인트로: 성을 짓는 섬 마을
StageMaps.setParser(SaveSystem.parse)''')
# ---------- 스킨 패널 / 버튼 ----------
e.rep('''function UI.drawPanel(x, y, w, h, r, bg, border, borderW)
    local rad = r or 12''','''function UI.drawPanel(x, y, w, h, r, bg, border, borderW)
    if Skin.ready and w >= 48 and h >= 34 then
        -- 어두운 종이 + 금색 모서리 (팀·선택 색은 안쪽 얇은 선으로 유지)
        love.graphics.setColor(1, 1, 1, math.min(1, (bg[4] or 0.96) + 0.1))
        Skin.nine(Skin.sheets.dark, x, y, w, h, math.min(0.5, h / 140))
        if border then
            love.graphics.setLineWidth(math.min(2, borderW or 1.5))
            love.graphics.setColor(border[1], border[2], border[3], (border[4] or 0.95) * 0.55)
            love.graphics.rectangle("line", x + 7, y + 7, w - 14, h - 14, 6)
            love.graphics.setLineWidth(1)
        end
        return
    end
    local rad = r or 12''')
e.rep('''function UI.drawButton(x, y, w, h, label, bg, textCol, hovered, disabled, r, textScale)
    local rad = r or 10
    local sc = textScale or 1.0''','''function UI.drawButton(x, y, w, h, label, bg, textCol, hovered, disabled, r, textScale)
    local rad = r or 10
    local sc = textScale or 1.0
    if Skin.ready and w >= 40 and h >= 28 then
        local kind = Skin.buttonKind(bg)
        local pressed = hovered and (not disabled) and love.mouse.isDown(1)
        local sheet
        if kind == "red" then sheet = pressed and Skin.sheets.btnRedPress or Skin.sheets.btnRed
        elseif kind == "paper" then sheet = Skin.sheets.paper
        else sheet = pressed and Skin.sheets.btnBluePress or Skin.sheets.btnBlue end
        if disabled then love.graphics.setColor(0.55, 0.55, 0.6, 0.92)
        elseif hovered then love.graphics.setColor(1, 1, 1)
        else love.graphics.setColor(0.94, 0.94, 0.94) end
        local dy = pressed and 3 or 0
        Skin.nine(sheet, x, y + dy, w, h, math.min(0.5, h / 120))
        local tc = disabled and { 0.85, 0.85, 0.88, 0.9 } or (textCol or { 1, 1, 1, 1 })
        if kind == "paper" then tc = disabled and { 0.35, 0.3, 0.25, 0.9 } or { 0.20, 0.12, 0.04, 1 } end
        local ty = y + dy + (h - 16 * sc) / 2 - 3
        if kind ~= "paper" then
            love.graphics.setColor(0, 0, 0, 0.45)
            love.graphics.printf(label, x + 5, ty + 1, (w - 8) / sc, "center", 0, sc, sc)
        end
        love.graphics.setColor(tc[1], tc[2], tc[3], tc[4] or 1)
        love.graphics.printf(label, x + 4, ty, (w - 8) / sc, "center", 0, sc, sc)
        return
    end''')
# Skin 로드: 폰트 로드 직후
e.rep('''    loadKoreanFont()''','''    loadKoreanFont()
    pcall(Skin.load)''')
e.done(); print("p3 ok")
