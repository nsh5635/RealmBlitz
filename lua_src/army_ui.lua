-- Realm Blitz v0.13 군대 화면 (army_ui.lua)
-- [병사] 탭: 건물 5종 업그레이드 (골드 + 건물 카드) · 유닛 카드 (레벨 · 카드 진행 · 덱 표시 · 해금)
-- [스킬] 탭: 스킬 덱 3칸 + 보유 카드 + 미해금 스킬 (새 스킬 6종)
-- 세로 720x1280 기준 · 가운데 내용은 위아래로 끌어서 스크롤

local HeroInv = require("hero_inventory")
local HeroRoster = require("hero_roster")
local TeamArt = require("team_art")
local SaveSystem = require("save_system")
local SFX = require("sfx")
local UISkin = require("ui_skin")
local LobbyUI = require("lobby_ui")
local ArmyUI = {}

ArmyUI.open = false
ArmyUI.tab = "units"       -- "units" | "skills"
ArmyUI.scroll = 0
ArmyUI.maxScroll = 0
ArmyUI.pressY = -1
ArmyUI.pressX = -1
ArmyUI.pressScroll = 0
ArmyUI.dragged = false
ArmyUI.selSlot = 1         -- 스킬 덱에서 바꿀 칸
ArmyUI.icons = {}
ArmyUI.loaded = false

ArmyUI.TOP = 172           -- 스크롤 영역 위
ArmyUI.BOTTOM = 1126       -- 스크롤 영역 아래 (v0.15: 하단 내비가 커짐)

-- 건물 5종: 레벨마다 건물 체력 +10% · 공격 +5% (방어 타워 공격 +8% · 캐슬 체력 +8%)
ArmyUI.BUILDINGS = {
    { id = "barracks",      name = "병영",        art = "barracks",      units = "전사 · 창병", hp = 1000, atk = 19, hpPct = 10, atkPct = 5 },
    { id = "archery",       name = "궁술장",      art = "archery",       units = "궁수",        hp = 900,  atk = 16, hpPct = 10, atkPct = 5 },
    { id = "mage_tower",    name = "마법사 건물", art = "mage_tower",    units = "마법사",      hp = 800,  atk = 26, hpPct = 10, atkPct = 5 },
    { id = "defense_tower", name = "방어 타워",   art = "defense_tower", units = "타워 공격",   hp = 650,  atk = 34, hpPct = 10, atkPct = 8 },
    { id = "castle",        name = "캐슬",        art = "base",          units = "본성",        hp = 1500, atk = 0,  hpPct = 8,  atkPct = 0 }
}

-- 스킬 8종 (기본 2 + 새 스킬 6). need = 해금에 필요한 누적 승리 수
ArmyUI.SKILLS = {
    { id = "aoe",       name = "광역 마법",  icon = "skill_aoe",       need = 0,  cd = 0,  desc = "영웅의 광역 마법으로 범위 피해" },
    { id = "king",      name = "왕의 돌격",  icon = "skill_king",      need = 0,  cd = 0,  desc = "왕이 돌진해 적을 쓸어버림" },
    { id = "meteor",    name = "메테오",     icon = "skill_meteor",    need = 1,  cd = 28, desc = "운석을 떨어뜨려 큰 범위 피해" },
    { id = "heal",      name = "치유의 빛",  icon = "skill_heal",      need = 3,  cd = 30, desc = "아군 전체 체력 22% 회복" },
    { id = "warcry",    name = "함성",       icon = "skill_warcry",    need = 5,  cd = 32, desc = "6초 동안 아군 공격력 +35%" },
    { id = "freeze",    name = "빙결",       icon = "skill_freeze",    need = 8,  cd = 30, desc = "범위 안의 적을 2초 동안 얼림" },
    { id = "lightning", name = "번개",       icon = "skill_lightning", need = 12, cd = 26, desc = "적 5명에게 연쇄 번개" },
    { id = "trap",      name = "덫",         icon = "skill_trap",      need = 16, cd = 28, desc = "가시 덫을 깔아 피해 + 이동 둔화" }
}

-- 유닛 카드 (기본 5종 + 특수 2종은 승리 수로 해금)
ArmyUI.SPECIALS = {
    { id = "Special1", need = 5 },
    { id = "Special2", need = 10 }
}
ArmyUI.BASIC = { Knight = true, Archer = true }

local function img(path)
    if not love.filesystem.getInfo(path) then return nil end
    local ok, i = pcall(love.graphics.newImage, path)
    if ok then i:setFilter("nearest", "nearest"); return i end
    return nil
end

local function inside(px, py, x, y, w, h)
    return px >= x and px <= x + w and py >= y and py <= y + h
end

function ArmyUI.load()
    if ArmyUI.loaded then return end
    ArmyUI.loaded = true
    for _, s in ipairs(ArmyUI.SKILLS) do ArmyUI.icons[s.id] = img("art/ui/" .. s.icon .. ".png") end
end

function ArmyUI.init(Account)
    Account.buildings = Account.buildings or {}
    for _, b in ipairs(ArmyUI.BUILDINGS) do
        if not Account.buildings[b.id] then Account.buildings[b.id] = { level = 1, cards = 2 } end
    end
    if not Account.skillDeck or #Account.skillDeck < 3 then Account.skillDeck = { "aoe", "king", "meteor" } end
end

local function wins(Account) return (Account.matchStats and Account.matchStats.wins) or 0 end

function ArmyUI.skillById(id)
    for _, s in ipairs(ArmyUI.SKILLS) do if s.id == id then return s end end
    return nil
end

function ArmyUI.skillUnlocked(Account, id)
    local s = ArmyUI.skillById(id)
    return s ~= nil and wins(Account) >= s.need
end

function ArmyUI.specialUnlocked(Account, id)
    for _, sp in ipairs(ArmyUI.SPECIALS) do
        if sp.id == id then return wins(Account) >= sp.need end
    end
    return true
end

function ArmyUI.buildingCost(lv)
    return 2 + lv * 2, 150 + lv * 100   -- 카드, 골드
end

-- 전투에서 쓰는 배율: 건물 체력 배율 · 공격 배율
function ArmyUI.buildingMult(Account, id)
    local bd = nil
    for _, b in ipairs(ArmyUI.BUILDINGS) do if b.id == id then bd = b end end
    local st = Account.buildings and Account.buildings[id]
    if not bd or not st then return 1, 1 end
    local ex = (st.level or 1) - 1
    return 1 + ex * bd.hpPct / 100, 1 + ex * bd.atkPct / 100
end

function ArmyUI.grantBuildingCard(Account)
    ArmyUI.init(Account)
    local b = ArmyUI.BUILDINGS[math.random(1, #ArmyUI.BUILDINGS)]
    local n = math.random(1, 2)
    Account.buildings[b.id].cards = Account.buildings[b.id].cards + n
    return { id = b.id, name = b.name, n = n }
end

function ArmyUI.openScreen(tab, Account)
    ArmyUI.load()
    ArmyUI.init(Account)
    ArmyUI.open = true
    ArmyUI.tab = tab or "units"
    ArmyUI.scroll = 0
end

function ArmyUI.isOpen() return ArmyUI.open end

function ArmyUI.countUpgradable(Account)
    ArmyUI.init(Account)
    local n = 0
    for _, b in ipairs(ArmyUI.BUILDINGS) do
        local st = Account.buildings[b.id]
        local c, g = ArmyUI.buildingCost(st.level)
        if st.cards >= c and (Account.gold or 0) >= g then n = n + 1 end
    end
    for _, ud in ipairs(HeroInv.UNIT_DEFS) do
        local p = Account.unitProgress[ud.id]
        local c, g = HeroInv.getUnitLevelUpCost(p)
        if p.cards >= c and (Account.gold or 0) >= g then n = n + 1 end
    end
    return n
end

-- ───────── 그리기 ─────────
local function drawTopBar(Account)
    if UISkin.ready then
        love.graphics.setColor(1, 1, 1)
        UISkin.nine(UISkin.sheets.wood, 0, 0, 720, 78, 0.5)
    else
        love.graphics.setColor(0.2, 0.13, 0.08)
        love.graphics.rectangle("fill", 0, 0, 720, 78)
    end
    local items = {
        { x = 18,  w = 220, ic = "gold",  txt = tostring(Account.gold or 0), col = { 1, 0.9, 0.4 } },
        { x = 250, w = 200, ic = "gem",   txt = tostring(Account.gems or 0), col = { 0.9, 0.75, 1 } },
        { x = 462, w = 240, ic = "medal", txt = tostring(Account.vp or 0),   col = { 1, 1, 1 } }
    }
    for _, it in ipairs(items) do
        love.graphics.setColor(0, 0, 0, 0.45)
        love.graphics.rectangle("fill", it.x, 16, it.w, 46, 12)
        if it.ic == "gold" then
            if UISkin.ready then love.graphics.setColor(1, 1, 1); UISkin.icon("gold", it.x + 4, 18, 42) end
        else
            LobbyUI.icon(it.ic, it.x + 6, 20, 38)
        end
        love.graphics.setColor(it.col[1], it.col[2], it.col[3])
        love.graphics.printf(it.txt, it.x + 50, 27, it.w - 60, "center", 0, 1.0, 1.0)
    end
end

local function drawBuildingArt(art, color, x, y, size)
    local set = TeamArt.get(color or "Blue")
    local b = set and set.buildings[art]
    if b then
        love.graphics.setColor(1, 1, 1)
        local k = size / math.max(b.img:getWidth(), b.img:getHeight())
        love.graphics.draw(b.img, x + size / 2, y + size, 0, k, k, b.img:getWidth() / 2, b.img:getHeight())
    end
end

local function statLine(x, y, label, cur, nxt)
    love.graphics.setColor(0.75, 0.82, 0.95)
    love.graphics.print(label, x, y)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(tostring(cur), x + 62, y)
    love.graphics.setColor(0.35, 1, 0.45)
    love.graphics.print("▶ " .. nxt, x + 140, y)
end

local function bar(x, y, w, h, ratio, col)
    love.graphics.setColor(0.04, 0.05, 0.10)
    love.graphics.rectangle("fill", x, y, w, h, h / 2)
    love.graphics.setColor(col[1], col[2], col[3])
    love.graphics.rectangle("fill", x, y, w * math.max(0, math.min(1, ratio)), h, h / 2)
end

local function drawUnitSprite(unitId, color, cx, cy, sc, trait)
    local set = TeamArt.get(color or "Blue")
    if not set then return end
    local kind = TeamArt.unitKind(unitId, trait)
    local u = set.units[kind]
    local anim = u and (u.idle or u.run)
    if anim then
        love.graphics.setColor(1, 1, 1)
        TeamArt.drawAnim(anim, cx, cy, 1, TeamArt.kindScale(kind) * sc, love.timer.getTime(), 7)
    end
end

-- 병사 탭 레이아웃 (스크롤 좌표 기준)
local function buildingRect(i) return 18, (i - 1) * 168 + 52, 684, 156 end
local function unitRect(i)
    local col = (i - 1) % 3
    local row = math.floor((i - 1) / 3)
    return 18 + col * 232, 5 * 168 + 110 + row * 316, 220, 300
end

local function drawUnitsTab(Account, oy)
    love.graphics.setColor(1, 0.9, 0.55)
    love.graphics.print("건물", 24, oy + 10, 0, 1.3, 1.3)
    love.graphics.setColor(0.7, 0.78, 0.9)
    love.graphics.print("골드와 건물 카드로 업그레이드 · 전장 건물이 강해집니다", 110, oy + 16)
    for i, b in ipairs(ArmyUI.BUILDINGS) do
        local x, y, w, h = buildingRect(i)
        y = y + oy
        local st = Account.buildings[b.id]
        local lv = st.level
        local needC, needG = ArmyUI.buildingCost(lv)
        local can = st.cards >= needC and (Account.gold or 0) >= needG
        UI.drawPanel(x, y, w, h, 16, { 0.08, 0.11, 0.18, 0.96 }, can and { 0.4, 1, 0.5, 0.9 } or { 0.95, 0.78, 0.28, 0.7 }, 2)
        love.graphics.setColor(0.14, 0.22, 0.34)
        love.graphics.rectangle("fill", x + 14, y + 14, 128, 128, 12)
        drawBuildingArt(b.art, Account.playerColor, x + 18, y + 14, 118)
        love.graphics.setColor(0.1, 0.1, 0.15, 0.85)
        love.graphics.rectangle("fill", x + 14, y + 112, 60, 30, 8)
        love.graphics.setColor(1, 0.9, 0.4)
        love.graphics.print("Lv." .. lv, x + 20, y + 118)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(b.name, x + 158, y + 14, 0, 1.25, 1.25)
        love.graphics.setColor(0.65, 0.75, 0.9)
        love.graphics.print(b.units, x + 300, y + 20)
        local ex = lv - 1
        local hpNow = math.floor(b.hp * (1 + ex * b.hpPct / 100))
        local hpNext = math.floor(b.hp * (1 + (ex + 1) * b.hpPct / 100))
        statLine(x + 158, y + 52, "체력", hpNow, hpNext)
        if b.atk > 0 then
            local aNow = math.floor(b.atk * (1 + ex * b.atkPct / 100) + 0.5)
            local aNext = math.floor(b.atk * (1 + (ex + 1) * b.atkPct / 100) + 0.5)
            statLine(x + 158, y + 80, "공격", aNow, aNext)
        else
            love.graphics.setColor(0.75, 0.82, 0.95)
            love.graphics.print("본성 체력이 오릅니다", x + 158, y + 80)
        end
        bar(x + 158, y + 114, 250, 24, st.cards / needC, { 0.35, 0.75, 1 })
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(st.cards .. " / " .. needC, x + 158, y + 117, 250, "center")
        local bx, by = x + 428, y + 46
        UI.drawButton(bx, by, 238, 88, "업그레이드\n" .. needG .. "G", can and { 0.2, 0.62, 0.3 } or { 0.25, 0.3, 0.4 }, { 1, 1, 1 }, can and UI.isHovered(bx, by, 238, 88, true), not can, 12, 1.0)
    end
    -- 유닛 카드
    local hy = oy + 5 * 168 + 62
    love.graphics.setColor(1, 0.9, 0.55)
    love.graphics.print("덱 · 유닛", 24, hy, 0, 1.3, 1.3)
    love.graphics.setColor(0.7, 0.78, 0.9)
    love.graphics.print("카드를 눌러 레벨업 (카드 + 골드)", 160, hy + 6)
    local list = {}
    for _, ud in ipairs(HeroInv.UNIT_DEFS) do table.insert(list, { id = ud.id, ud = ud }) end
    for _, sp in ipairs(ArmyUI.SPECIALS) do table.insert(list, { id = sp.id, special = sp }) end
    local heroDef = HeroRoster.getSelectedHero(Account)
    for i, it in ipairs(list) do
        local x, y, w, h = unitRect(i)
        y = y + oy
        local spec = heroDef.units[it.id]
        local nm = spec and spec.name or it.id
        if it.ud then
            local p = Account.unitProgress[it.id]
            local needC, needG = HeroInv.getUnitLevelUpCost(p)
            local can = p.cards >= needC and (Account.gold or 0) >= needG
            UI.drawPanel(x, y, w, h, 14, { 0.10, 0.12, 0.22, 0.96 }, can and { 0.4, 1, 0.5, 1 } or { it.ud.color[1], it.ud.color[2], it.ud.color[3], 0.8 }, 2)
            love.graphics.setColor(it.ud.color[1] * 0.35, it.ud.color[2] * 0.35, it.ud.color[3] * 0.35, 0.9)
            love.graphics.rectangle("fill", x + 10, y + 40, w - 20, 160, 10)
            drawUnitSprite(it.id, Account.playerColor, x + w / 2, y + 186, 1.0, spec and spec.trait)
            love.graphics.setColor(0.1, 0.1, 0.15, 0.9)
            love.graphics.rectangle("fill", x + 10, y + 8, 76, 28, 8)
            love.graphics.setColor(1, 0.9, 0.4)
            love.graphics.print("Lv." .. p.level, x + 18, y + 13)
            LobbyUI.icon("check", x + w - 44, y + 4, 36)
            if ArmyUI.BASIC[it.id] then
                love.graphics.setColor(0.25, 0.45, 0.75)
                love.graphics.rectangle("fill", x + 92, y + 8, 62, 28, 8)
                love.graphics.setColor(1, 1, 1)
                love.graphics.printf("기본", x + 92, y + 13, 62, "center")
            end
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(nm, x, y + 210, w, "center", 0, 1.0, 1.0)
            bar(x + 14, y + 240, w - 28, 22, p.cards / needC, can and { 0.4, 1, 0.5 } or { 0.35, 0.75, 1 })
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(p.cards .. "/" .. needC, x + 14, y + 243, w - 28, "center")
            love.graphics.setColor(can and 0.5 or 0.7, can and 1 or 0.75, can and 0.6 or 0.85)
            love.graphics.printf(can and ("레벨업 " .. needG .. "G") or ("다음 " .. needG .. "G"), x, y + 270, w, "center")
        else
            local open = ArmyUI.specialUnlocked(Account, it.id)
            UI.drawPanel(x, y, w, h, 14, { 0.08, 0.09, 0.14, 0.96 }, open and { 0.95, 0.78, 0.28, 0.8 } or { 0.4, 0.42, 0.5, 0.7 }, 2)
            love.graphics.setColor(0.12, 0.13, 0.2)
            love.graphics.rectangle("fill", x + 10, y + 40, w - 20, 160, 10)
            drawUnitSprite(it.id, open and Account.playerColor or "Black", x + w / 2, y + 186, 1.0, spec and spec.trait)
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(nm, x, y + 210, w, "center")
            if open then
                love.graphics.setColor(0.6, 1, 0.7)
                love.graphics.printf("해금됨 · 전장 카드로 생산", x + 6, y + 244, w - 12, "center", 0, 0.9, 0.9)
            else
                love.graphics.setColor(0, 0, 0, 0.55)
                love.graphics.rectangle("fill", x + 10, y + 40, w - 20, 160, 10)
                LobbyUI.icon("lock", x + w / 2 - 28, y + 80, 56)
                love.graphics.setColor(1, 0.85, 0.5)
                love.graphics.printf("미획득 · " .. it.special.need .. "승 해금", x, y + 248, w, "center")
            end
        end
    end
    local rows = math.ceil(#list / 3)
    return 5 * 168 + 110 + rows * 316 + 20
end

local function skillCard(s, x, y, w, h, state, Account)
    -- state: "deck" | "own" | "lock"
    local ic = ArmyUI.icons[s.id]
    UI.drawPanel(x, y, w, h, 14, { 0.10, 0.12, 0.22, 0.96 }, (state == "lock") and { 0.4, 0.42, 0.5, 0.7 } or { 0.95, 0.78, 0.28, 0.9 }, 2)
    if ic then
        love.graphics.setColor(1, 1, 1, state == "lock" and 0.45 or 1)
        local k = (w - 40) / ic:getWidth()
        love.graphics.draw(ic, x + 20, y + 16, 0, k, k)
    end
    love.graphics.setColor(1, 1, 1, state == "lock" and 0.7 or 1)
    love.graphics.printf(s.name, x, y + w - 14, w, "center")
    love.graphics.setColor(0.75, 0.82, 0.95, state == "lock" and 0.6 or 1)
    love.graphics.printf(s.desc, x + 8, y + w + 14, (w - 16) / 0.8, "center", 0, 0.8, 0.8)
    if state == "lock" then
        LobbyUI.icon("lock", x + w / 2 - 26, y + 40, 52)
        love.graphics.setColor(1, 0.85, 0.5)
        love.graphics.printf(s.need .. "승 해금", x, y + h - 30, w, "center")
    elseif state == "deck" then
        LobbyUI.icon("check", x + w - 40, y + 4, 34)
    end
end

local function deckRect(i) return 30 + (i - 1) * 226, 52, 208, 300 end
local function cardRect(i, top)
    local col = (i - 1) % 3
    local row = math.floor((i - 1) / 3)
    return 30 + col * 226, top + row * 316, 208, 300
end

local function skillLists(Account)
    local own, lock = {}, {}
    for _, s in ipairs(ArmyUI.SKILLS) do
        local inDeck = false
        for _, d in ipairs(Account.skillDeck) do if d == s.id then inDeck = true end end
        if not inDeck then
            if wins(Account) >= s.need then table.insert(own, s) else table.insert(lock, s) end
        end
    end
    return own, lock
end

local function drawSkillsTab(Account, oy)
    love.graphics.setColor(1, 0.9, 0.55)
    love.graphics.print("덱 (3칸)", 24, oy + 10, 0, 1.3, 1.3)
    love.graphics.setColor(0.7, 0.78, 0.9)
    love.graphics.print("칸을 고른 뒤 아래 카드를 눌러 바꾸기", 170, oy + 16)
    for i = 1, 3 do
        local x, y, w, h = deckRect(i)
        y = y + oy
        local s = ArmyUI.skillById(Account.skillDeck[i])
        if ArmyUI.selSlot == i then
            love.graphics.setColor(0.4, 1, 0.5, 0.5 + 0.3 * math.sin(love.timer.getTime() * 5))
            love.graphics.rectangle("fill", x - 6, y - 6, w + 12, h + 12, 18)
        end
        if s then skillCard(s, x, y, w, h, "deck", Account)
        else UI.drawPanel(x, y, w, h, 14, { 0.06, 0.07, 0.1, 0.9 }, { 0.4, 0.4, 0.5, 0.6 }, 2) end
    end
    local own, lock = skillLists(Account)
    local top = 52 + 300 + 70
    love.graphics.setColor(1, 0.9, 0.55)
    love.graphics.print("카드", 24, oy + top - 46, 0, 1.3, 1.3)
    for i, s in ipairs(own) do
        local x, y, w, h = cardRect(i, top)
        skillCard(s, x, y + oy, w, h, "own", Account)
    end
    if #own == 0 then
        love.graphics.setColor(0.7, 0.75, 0.85)
        love.graphics.print("덱에 넣지 않은 스킬이 없습니다", 30, oy + top + 10)
    end
    local top2 = top + math.max(1, math.ceil(#own / 3)) * 316 + 70
    love.graphics.setColor(1, 0.9, 0.55)
    love.graphics.print("미해금", 24, oy + top2 - 46, 0, 1.3, 1.3)
    for i, s in ipairs(lock) do
        local x, y, w, h = cardRect(i, top2)
        skillCard(s, x, y + oy, w, h, "lock", Account)
    end
    return top2 + math.ceil(#lock / 3) * 316 + 20
end

function ArmyUI.draw(Account, PortraitW, PortraitH)
    local sx = love.graphics.getWidth() / PortraitW
    local sy = love.graphics.getHeight() / PortraitH
    love.graphics.push()
    love.graphics.scale(sx, sy)
    love.graphics.clear(0.10, 0.13, 0.22)
    for i = 0, 15 do
        love.graphics.setColor(0.13 + i * 0.004, 0.17 + i * 0.004, 0.28, 1)
        love.graphics.rectangle("fill", 0, i * 80, 720, 81)
    end
    -- 스크롤 내용
    love.graphics.setScissor(0, ArmyUI.TOP * sy, love.graphics.getWidth(), (ArmyUI.BOTTOM - ArmyUI.TOP) * sy)
    local oy = ArmyUI.TOP - ArmyUI.scroll
    local contentH
    if ArmyUI.tab == "units" then contentH = drawUnitsTab(Account, oy) else contentH = drawSkillsTab(Account, oy) end
    love.graphics.setScissor()
    ArmyUI.maxScroll = math.max(0, contentH - (ArmyUI.BOTTOM - ArmyUI.TOP))
    -- 위: 자원 바 + 탭
    drawTopBar(Account)
    love.graphics.setColor(0.08, 0.1, 0.17, 0.97)
    love.graphics.rectangle("fill", 0, 78, 720, 94)
    local tabs = { { id = "units", label = "병사" }, { id = "skills", label = "스킬" } }
    for i, tb in ipairs(tabs) do
        local tx = 24 + (i - 1) * 236
        local on = ArmyUI.tab == tb.id
        UI.drawButton(tx, 92, 224, 66, tb.label, on and { 0.95, 0.70, 0.15 } or { 0.18, 0.26, 0.42 }, on and { 0.2, 0.1, 0 } or { 1, 1, 1 }, UI.isHovered(tx, 92, 224, 66, true), false, 10, 1.25)
    end
    love.graphics.setColor(1, 0.92, 0.6)
    love.graphics.printf("덱", 520, 104, 180 / 1.6, "center", 0, 1.6, 1.6)
    -- 스크롤 표시
    if ArmyUI.maxScroll > 0 then
        local trackH = ArmyUI.BOTTOM - ArmyUI.TOP - 20
        local thumb = math.max(60, trackH * (ArmyUI.BOTTOM - ArmyUI.TOP) / (ArmyUI.BOTTOM - ArmyUI.TOP + ArmyUI.maxScroll))
        local ty = ArmyUI.TOP + 10 + (trackH - thumb) * ArmyUI.scroll / ArmyUI.maxScroll
        love.graphics.setColor(1, 1, 1, 0.25)
        love.graphics.rectangle("fill", 708, ty, 6, thumb, 3)
    end
    -- 하단 내비게이션
    LobbyUI.drawNav("army", { army = ArmyUI.countUpgradable(Account) })
    LobbyUI.drawToast(720, 1280)
    love.graphics.pop()
end

function ArmyUI.update(dt)
    if ArmyUI.pressY >= 0 and love.mouse.isDown(1) then
        local my = love.mouse.getY() * (1280 / math.max(1, love.graphics.getHeight()))
        local d = ArmyUI.pressY - my
        if math.abs(d) > 12 then ArmyUI.dragged = true end
        if ArmyUI.dragged then ArmyUI.scroll = math.max(0, math.min(ArmyUI.maxScroll, ArmyUI.pressScroll + d)) end
    end
end

function ArmyUI.wheel(dy)
    ArmyUI.scroll = math.max(0, math.min(ArmyUI.maxScroll, ArmyUI.scroll - dy * 80))
end

-- 반환: nil | 내비게이션 id ("shop" | "battle" | "quest" | "ranking")
function ArmyUI.mousepressed(x, y, Account)
    if y >= LobbyUI.NAV_HIT then
        local nav = LobbyUI.navClick(x, y)
        if nav and nav ~= "army" then ArmyUI.open = false; return nav end
        if nav == "army" then ArmyUI.open = false end   -- v0.14: 같은 탭을 다시 누르면 로비로
        return nil
    end
    for i, id in ipairs({ "units", "skills" }) do
        if inside(x, y, 24 + (i - 1) * 236, 92, 224, 66) then
            ArmyUI.tab = id; ArmyUI.scroll = 0; SFX.play("click"); return nil
        end
    end
    if y >= ArmyUI.TOP and y <= ArmyUI.BOTTOM then
        ArmyUI.pressX, ArmyUI.pressY, ArmyUI.pressScroll, ArmyUI.dragged = x, y, ArmyUI.scroll, false
    end
    return nil
end

local function tapUnits(Account, x, y)
    for i, b in ipairs(ArmyUI.BUILDINGS) do
        local bx, by, bw, bh = buildingRect(i)
        if inside(x, y, bx + 428, by + 46, 238, 88) then
            local st = Account.buildings[b.id]
            local c, g = ArmyUI.buildingCost(st.level)
            if st.cards < c then LobbyUI.toast(b.name .. " 카드가 부족합니다 (" .. st.cards .. "/" .. c .. ")")
            elseif (Account.gold or 0) < g then LobbyUI.toast("골드가 부족합니다 (필요 " .. g .. "G)")
            else
                st.cards = st.cards - c
                Account.gold = Account.gold - g
                st.level = st.level + 1
                LobbyUI.toast(b.name .. " Lv." .. st.level .. " 업그레이드!")
                SFX.play("coin")
                SaveSystem.save(Account)
            end
            return
        end
    end
    for i, ud in ipairs(HeroInv.UNIT_DEFS) do
        local ux, uy, uw, uh = unitRect(i)
        if inside(x, y, ux, uy, uw, uh) then
            local ok = HeroInv.levelUpUnit(Account, ud.id)
            LobbyUI.toast(HeroInv.toastMsg)
            if ok then SFX.play("coin"); SaveSystem.save(Account) end
            return
        end
    end
    for k, sp in ipairs(ArmyUI.SPECIALS) do
        local ux, uy, uw, uh = unitRect(#HeroInv.UNIT_DEFS + k)
        if inside(x, y, ux, uy, uw, uh) then
            if ArmyUI.specialUnlocked(Account, sp.id) then LobbyUI.toast("전장에서 해금 카드를 고르면 생산할 수 있어요")
            else LobbyUI.toast(sp.need .. "승을 달성하면 해금됩니다") end
            return
        end
    end
end

local function tapSkills(Account, x, y)
    for i = 1, 3 do
        local dx, dy, dw, dh = deckRect(i)
        if inside(x, y, dx, dy, dw, dh) then ArmyUI.selSlot = i; SFX.play("click"); return end
    end
    local own, lock = skillLists(Account)
    local top = 52 + 300 + 70
    for i, s in ipairs(own) do
        local cx, cy, cw, ch = cardRect(i, top)
        if inside(x, y, cx, cy, cw, ch) then
            Account.skillDeck[ArmyUI.selSlot] = s.id
            LobbyUI.toast(ArmyUI.selSlot .. "번 칸: " .. s.name)
            SFX.play("click")
            SaveSystem.save(Account)
            return
        end
    end
    local top2 = top + math.max(1, math.ceil(#own / 3)) * 316 + 70
    for i, s in ipairs(lock) do
        local cx, cy, cw, ch = cardRect(i, top2)
        if inside(x, y, cx, cy, cw, ch) then LobbyUI.toast(s.name .. ": " .. s.need .. "승을 달성하면 해금"); return end
    end
end

function ArmyUI.mousereleased(x, y, Account)
    if ArmyUI.pressY < 0 then return end
    local wasDrag = ArmyUI.dragged
    ArmyUI.pressY = -1
    ArmyUI.dragged = false
    if wasDrag then return end
    local cy = y - ArmyUI.TOP + ArmyUI.scroll
    if ArmyUI.tab == "units" then tapUnits(Account, x, cy) else tapSkills(Account, x, cy) end
end

return ArmyUI
