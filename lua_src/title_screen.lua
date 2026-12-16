-- Deckhold: Eldoria Defense 타이틀 화면 (title_screen.lua)
-- v0.38.1: 시작 로고 화면 다음, 로비 전에 나오는 엘도리아 왕국 키아트 한 장.
--   배경 그림(art/ui/title_bg.jpg · ComfyUI Z-Image로 만든 인트로 B 노을 시안) 위에
--   게임 로고(art/ui/logo_deckhold.png)와 "화면을 터치하세요".
-- 하는 일은 "타이틀 화면 한 장 그리기" 하나뿐 (언제 열고 닫는지는 LobbyUI 담당).

local TitleScreen = {}

TitleScreen.BG = "art/ui/title_bg.jpg"
TitleScreen.LOGO = "art/ui/logo_deckhold.png"
TitleScreen.bgImg = nil
TitleScreen.logoImg = nil

local function loadImg(path)
    if love.filesystem.getInfo(path) then
        local ok, im = pcall(love.graphics.newImage, path)
        if ok and im then return im end
    end
    return false
end

local function easeOutBack(x)
    local c1 = 1.70158
    local c3 = c1 + 1
    return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

-- 외곽선 글씨 (가운데 정렬)
local function outlined(txt, y, W, sc, a)
    love.graphics.setColor(0.08, 0.12, 0.30, 0.9 * a)
    for _, o in ipairs({ { -3, 0 }, { 3, 0 }, { 0, -3 }, { 0, 3 }, { -2, -2 }, { 2, 2 }, { -2, 2 }, { 2, -2 } }) do
        love.graphics.printf(txt, o[1], y + o[2], W / sc, "center", 0, sc, sc)
    end
    love.graphics.setColor(1, 1, 1, a)
    love.graphics.printf(txt, 0, y, W / sc, "center", 0, sc, sc)
end

-- t: 타이틀 화면이 열린 뒤 지난 초 · a: 전체 투명도(열릴 때 · 닫힐 때)
function TitleScreen.draw(W, H, t, a)
    if TitleScreen.bgImg == nil then TitleScreen.bgImg = loadImg(TitleScreen.BG) end
    if TitleScreen.logoImg == nil then TitleScreen.logoImg = loadImg(TitleScreen.LOGO) end
    love.graphics.setColor(0, 0, 0, a)
    love.graphics.rectangle("fill", 0, 0, W, H)
    -- 배경: 화면을 꽉 채우고 아주 천천히 다가감
    local bg = TitleScreen.bgImg
    if bg then
        local iw, ih = bg:getWidth(), bg:getHeight()
        local zoom = 1 + math.min(1, t / 24) * 0.05
        local s = math.max(W / iw, H / ih) * zoom
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.draw(bg, (W - iw * s) / 2, (H - ih * s) * 0.55, 0, s, s)
    end
    -- 하늘의 반짝이
    for i = 1, 9 do
        local x = (i * 173) % W
        local y = 40 + (i * 97) % math.floor(H * 0.30)
        local tw = (math.sin(t * 2.2 + i * 1.7) + 1) / 2
        love.graphics.setColor(1, 0.97, 0.80, 0.55 * tw * a)
        love.graphics.circle("fill", x, y, 2 + 2 * tw)
    end
    -- 아래쪽 글씨 읽기 좋게 살짝 어둡게
    local steps = 10
    for k = 0, steps - 1 do
        love.graphics.setColor(0.02, 0.04, 0.12, 0.30 * ((k + 1) / steps) * a)
        love.graphics.rectangle("fill", 0, H * 0.80 + k * H * 0.02, W, H * 0.02 + 1)
    end
    -- 로고: 튀어나오며 등장 → 살랑살랑
    local lg = TitleScreen.logoImg
    if lg then
        local p = math.min(1, math.max(0, (t - 0.15) / 0.6))
        local k = 0.55 + 0.45 * easeOutBack(p)
        local lw = W * 0.74
        local s = lw / lg:getWidth() * k
        local cx, cy = W / 2, H * 0.135 + math.sin(t * 1.8) * 5
        love.graphics.setColor(1, 1, 1, a * p)
        love.graphics.draw(lg, cx - lg:getWidth() * s / 2, cy - lg:getHeight() * s / 2, 0, s, s)
    end
    -- 화면을 터치하세요 (깜빡)
    if t > 0.8 then
        local blink = 0.55 + 0.45 * math.sin(t * 3.2)
        outlined("화면을 터치하세요", H * 0.885, W, 1.25, a * blink)
    end
end

return TitleScreen
