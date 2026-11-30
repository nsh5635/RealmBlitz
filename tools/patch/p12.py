import sys
P='/home/claude/rb/hero_inventory.lua'
s=open(P,encoding='utf-8').read()
def rep(a,b):
    global s
    if s.count(a)!=1: print("MISMATCH",s.count(a),a[:120]); sys.exit(1)
    s=s.replace(a,b)
rep('''local function drawChestTab(Account, UI)''','''-- 스킬 탭: 영웅 광역 마법 · 왕의 돌격 · 마법사 속성 3종 (아이콘은 main.lua가 HeroInv.skillIcons에 넣어 줌)
local function drawSkillTab(Account, UI)
    local hb = HeroInv.getHeroBonuses(Account)
    local icons = HeroInv.skillIcons or {}
    local rows = {
        { icon = icons.aoe, name = "영웅 광역 마법", color = { 1.0, 0.82, 0.35 },
          desc = "전장 아무 곳이나 눌러 범위 피해\\n피해 " .. (35 + hb.aoePower) .. " · 반경 " .. (120 + hb.aoeRadius) .. " · 재사용 " .. string.format("%.1f", math.max(9, 15 - hb.cdReduce)) .. "초" },
        { icon = icons.king, name = "왕의 돌격", color = { 1.0, 0.55, 0.4 },
          desc = "왕 출격(400G) 후 사용 · 왕 주변 아군 6초 광폭화\\n공격 속도·이동 속도 증가 · 재사용 18초" },
        { icon = icons.fire, name = "마법사: 불 속성", color = { 1.0, 0.5, 0.25 },
          desc = "적중한 적에게 화상 지속 피해\\n폭발 + 불꽃 이펙트" },
        { icon = icons.ice, name = "마법사: 물 속성", color = { 0.45, 0.8, 1.0 },
          desc = "적중한 적의 이동·공격 속도 둔화\\n물보라 이펙트" },
        { icon = icons.wind, name = "마법사: 바람 속성", color = { 0.4, 0.95, 0.8 },
          desc = "공격력 증가 · 사거리 +45 · 범위 +1\\n회오리 이펙트" },
    }
    for i, r in ipairs(rows) do
        local y = 146 + (i - 1) * 166
        UI.drawPanel(24, y, 672, 150, 14, { 0.08, 0.11, 0.18, 0.96 }, { r.color[1], r.color[2], r.color[3], 0.85 }, 1.6)
        if r.icon then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(r.icon, 44, y + 17, 0, 116 / r.icon:getWidth(), 116 / r.icon:getHeight())
        end
        love.graphics.setColor(r.color[1], r.color[2], r.color[3])
        love.graphics.print(r.name, 182, y + 22, 0, 1.3, 1.3)
        love.graphics.setColor(0.88, 0.93, 1.0)
        love.graphics.printf(r.desc, 182, y + 64, 490, "left")
    end
end

local function drawChestTab(Account, UI)''')
rep('''    love.graphics.print("영웅 인벤토리", 138, 22, 0, 1.25, 1.25)''','''    love.graphics.print("군대", 138, 22, 0, 1.25, 1.25)''')
rep('''    local tabs = {
        { id = "select", label = "영웅 선택" },
        { id = "hero",   label = "장비 & 성장" },
        { id = "units",  label = "유닛 강화" },
        { id = "chest",  label = "보상 상자 (" .. chests .. ")" }
    }''','''    local tabs = {
        { id = "hero",   label = "영웅" },
        { id = "units",  label = "병사" },
        { id = "skill",  label = "스킬" },
        { id = "chest",  label = "보상 상자 (" .. chests .. ")" }
    }''')
rep('''    elseif HeroInv.activeTab == "units" then
        drawUnitsTab(Account, UI)
    else''','''    elseif HeroInv.activeTab == "units" then
        drawUnitsTab(Account, UI)
    elseif HeroInv.activeTab == "skill" then
        drawSkillTab(Account, UI)
    else''')
rep('''    local tabIds = { "select", "hero", "units", "chest" }''','''    local tabIds = { "hero", "units", "skill", "chest" }''')
rep('''    UI.drawButton(16, 15, 108, 40, "← 인트로",''','''    UI.drawButton(16, 15, 108, 40, "← 마을",''')
open(P,'w',encoding='utf-8').write(s); print("p12 ok")
