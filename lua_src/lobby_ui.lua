-- Realm Blitz v0.13 로비 UI (lobby_ui.lua)
-- 플레이어 프로필 카드·팝업(플레이어/설정 탭) · 승리 포인트 보상 게이지 · 보물 상자 위젯
-- 승리/패배 결과 화면 · 아바타(스킨 5종) · 하단 아이콘 내비게이션 · 픽셀 아이콘
-- 세로 화면 720x1280 (v0.25: 결과 화면도 세로)

local TeamArt = require("team_art")
local SaveSystem = require("save_system")
local SFX = require("sfx")
local HeroInv = require("hero_inventory")
local UISkin = require("ui_skin")
local LobbyUI = {}

LobbyUI.loaded = false
LobbyUI.ic = {}
LobbyUI.ui = { nav = {} }
LobbyUI.NAV_Y = 1167        -- v0.15: 하단 내비 바 위쪽 (아이콘은 바 위로 튀어나옴)
LobbyUI.NAV_HIT = 1132      -- 이 y 아래를 누르면 내비
LobbyUI.avatars = {}
LobbyUI.popup = nil          -- 프로필 팝업 상태
LobbyUI.viewTier = 0         -- 보상 게이지에서 보고 있는 단계 (0 = 현재 단계)
LobbyUI.result = nil         -- 결과 화면 상태
LobbyUI.toastMsg = ""
LobbyUI.toastT = 0
LobbyUI.promptFor = ""       -- 텍스트 입력 대기 중인 항목 ("nick" | "code")
LobbyUI.gaugeFx = 0
LobbyUI.version = "v0.30.0"
LobbyUI.colorDirty = false   -- 종족 색이 바뀜 (main.lua가 확인 후 팀 색 갱신)
LobbyUI.resetDirty = false   -- 계정 삭제됨 (main.lua가 확인 후 초기화)
LobbyUI.chestImg = nil
LobbyUI.chestOpenImg = nil

-- 스킨 5종: 왕(기본) · 기사(무료) · 경비병 · 창기병 · 수도승 (보석 구매)
LobbyUI.SKINS = {
    { id = "king",   name = "영웅",     col = 0, price = 0 },
    { id = "knight", name = "기사",   col = 1, price = 0 },
    { id = "guard",  name = "경비병", col = 2, price = 30 },
    { id = "lancer", name = "창기병", col = 3, price = 50 },
    { id = "monk",   name = "수도승", col = 4, price = 80 }
}
-- 칭호 6개 (누적 승리 수로 해금)
LobbyUI.TITLES = {
    { id = "t1", name = "신병",          need = 0,   col = { 0.81, 0.84, 0.88 } },
    { id = "t2", name = "견습 기사",     need = 3,   col = { 0.57, 0.85, 0.94 } },
    { id = "t3", name = "용맹한 전사",   need = 10,  col = { 0.63, 0.93, 0.49 } },
    { id = "t4", name = "요새의 수호자", need = 25,  col = { 0.98, 0.81, 0.33 } },
    { id = "t5", name = "전장의 군주",   need = 50,  col = { 0.98, 0.52, 0.40 } },
    { id = "t6", name = "전설의 영웅",     need = 100, col = { 0.83, 0.59, 1.00 } }
}
LobbyUI.COLOR_ROW = { Blue = 1, Red = 2, Yellow = 3, Purple = 4, Black = 5 }
-- v0.15: 초상 그림에서 캐릭터(머리)가 차지하는 영역 (x1, y1, x2, y2) — 칸 가운데에 맞춰 확대할 때 사용
LobbyUI.AV_BOX = { { 22, 31, 219, 213 }, { 52, 58, 201, 187 }, { 64, 29, 204, 189 }, { 57, 44, 201, 199 }, { 56, 47, 212, 191 }, { 22, 31, 219, 213 }, { 52, 58, 201, 187 }, { 64, 29, 204, 189 }, { 57, 44, 201, 199 }, { 56, 47, 212, 191 }, { 22, 31, 219, 213 }, { 52, 58, 201, 187 }, { 64, 29, 204, 189 }, { 57, 44, 201, 199 }, { 56, 47, 212, 191 }, { 22, 31, 219, 213 }, { 52, 58, 201, 187 }, { 64, 29, 204, 189 }, { 57, 44, 201, 199 }, { 56, 47, 212, 191 }, { 22, 31, 219, 213 }, { 52, 58, 201, 187 }, { 64, 29, 204, 189 }, { 57, 44, 201, 199 }, { 56, 47, 212, 191 } }
LobbyUI.KING_BOX = { { 45, 42, 217, 202 }, { 45, 42, 217, 202 }, { 45, 42, 217, 202 }, { 45, 42, 217, 202 }, { 45, 42, 217, 202 } }
LobbyUI.AV_BOXMAP = {}
-- v0.15: AI 상대 얼굴 = Tiny Swords 사람 초상 25종 + 왕 초상 5종 (아무 색이나)
LobbyUI.AV_IDX = {}
for i = 1, 25 do LobbyUI.AV_IDX["av" .. i] = i end
LobbyUI.KING_SKIN = { kingBlue = "Blue", kingRed = "Red", kingYellow = "Yellow", kingPurple = "Purple", kingBlack = "Black" }
LobbyUI.FACE_IDS = { "kingBlue", "kingRed", "kingYellow", "kingPurple", "kingBlack" }
for i = 1, 25 do table.insert(LobbyUI.FACE_IDS, "av" .. i) end
LobbyUI.TRIBE = {
    { id = "Blue",   rgb = { 0.28, 0.56, 0.95 } },
    { id = "Red",    rgb = { 0.90, 0.29, 0.25 } },
    { id = "Yellow", rgb = { 0.98, 0.81, 0.31 } },
    { id = "Purple", rgb = { 0.61, 0.38, 0.88 } },
    { id = "Black",  rgb = { 0.30, 0.32, 0.39 } }
}
-- 쿠폰 코드 (사용자가 목록을 주면 교체)
LobbyUI.CODES = {
    REALM2026 = { gold = 500, gems = 10, label = "500 골드 · 보석 10개" },
    BLITZ = { gold = 300, gems = 0, label = "300 골드" }
}
LobbyUI.NEWS = {
    "v0.30.0",
    "· 카드 대전: 처음부터 캐슬 + 방어 타워 2개, 덱 순서대로 손패 4장 · 마나로 카드 놓기",
    "· 건물도 카드: 놓으면 5초 동안 병사 3명을 천천히 내보내고 사라짐 · 경기 2분",
    "",
    "v0.29.2",
    "· 덱 화면: 카드 비용 · 평균 비용 · [정보][제거][사용] · 카드 컬렉션(발견함/미발견)",
    "",
    "v0.29.1",
    "· 전투 맵이 화면에 꽉 차게 (전장 길이를 줄이고 맵 10종 새로 그림)",
    "",
    "v0.29.0",
    "· 컬렉션 화면: [덱] 카드 8장 + 캐슬·방어 타워 / [컬렉션] 모든 유닛 + 영웅",
    "",
    "v0.28.0",
    "· 새 세로 맵 10종 (가운데 강 + 다리) · 보통 6 · 어려움 4",
    "",
    "v0.27.1",
    "· 아래 메뉴: 군대 → 컬렉션 · 랭킹 → 소셜, 이름은 누른 칸만 보이게",
    "",
    "v0.27.0",
    "· 게임 전체 색감 통일 (그림 1,261장 · 영상 · 화면 색)",
    "",
    "v0.26.0",
    "· 게임 시작 때 별 스튜디오(BYEOL STUDIO) 로고 영상 · 소리",
    "",
    "v0.25.0",
    "· 전투 화면도 세로로! (아군 아래 · 적군 위)",
    "· 전투 화면 버튼 · 카드 · 결과 화면 세로 배치",
    "",
    "v0.24.5",
    "· 영웅 6명 스킬 이펙트 · 스킬 아이콘 새로",
    "",
    "v0.24.4",
    "· 오프닝 영상: 맨 앞 칼·도끼 장면 삭제 (16초)",
    "",
    "v0.24.3",
    "· 오프닝 영상 배경음악을 웅장한 곡(Epic Journey)으로",
    "",
    "v0.24.2",
    "· 오프닝 영상 끝에 RealmBlitz 로고 등장",
    "",
    "v0.24.1",
    "· 오프닝 영상 새로 (19초 · 결연한 음악과 전투 소리)",
    "",
    "v0.24.0",
    "· 영웅 전용 유닛 12종 · 대장간 탭 (부적 강화·합성 · 펫 승급)",
    "· 새 오프닝 영상 · 전투 음악 4곡 · 자연스러운 효과음 · 치명타 연출",
    "",
    "v0.23.3",
    "· 영웅이 스킬을 스스로 사용 · 외침 연출",
    "· 영웅 동작 새로 · 캐슬 일꾼 표시 · 렉 줄임",
    "",
    "v0.23.2",
    "· 영웅 오라 이펙트 · 네크로맨서 소환 마법진",
    "· 유닛 겹침 줄임",
    "",
    "v0.23.1",
    "· 영웅 1분 30초에 출전 · 영웅 크기 키움",
    "· 네크로맨서 소환이 해골 병사 모습으로",
    "",
    "v0.23.0",
    "· 출전 칸 최대 5개 (전사 · 궁수 + 3칸 선택)",
    "· 전직 없음: 검사 · 광전사 · 기마병 · 하늘기사는 레벨 해금",
    "",
    "v0.22.0",
    "· 새 영웅 6명: 레오 · 엘라 · 세라 · 그롬 · 실바 · 모르그",
    "· 상점 → 영웅에서 승리 수 또는 보석으로 열기",
    "",
    "v0.21.5",
    "· 난이도 완화: 5승까지 초보 보호 · 연패하면 약한 상대",
    "· 글씨가 단어 중간에서 끊기지 않게 · 군대 화면 겹침 수정",
    "",
    "v0.21.4",
    "· 전체 점검: 글씨 겹침 · 정렬 · 버그 수정",
    "· 항복은 패배 처리 · 뒤로 가기 버튼 지원",
    "",
    "v0.21.3",
    "· 상자 · 부적 소환 · 펫 알 · 보석 상자 여는 연출",
    "· 영웅 출전 버튼을 스킬 줄 오른쪽으로 · 처음 설치하면 튜토리얼",
    "",
    "v0.21.2",
    "· 설정 화면 새 디자인 · 인트로 도움말(?) 버튼",
    "· 튜토리얼은 처음 한 번만 자동 · 강아지 형제 새 움직임",
    "· 영웅은 전투 2분 뒤 출전 가능 · 스킬 쓸 때 진동",
    "",
    "v0.21.1",
    "· 부적 가방: 한 화면에 5개 · 큰 부적 그림",
    "",
    "v0.21.0",
    "· 새 펫: 강아지 형제 나홍준·나승준",
    "· 튜토리얼: 쉬운 첫 판 · 시스템 안내 · 전투 꿀팁 · 다시 보기",
    "· 글씨 크게 · 추천 카드 강조",
    "",
    "v0.20.3",
    "· 시작 로딩 영상 (8초) · 처음 하는 분을 위한 튜토리얼",
    "",
    "v0.20.2",
    "· 부적 합성 (같은 부적 3개 → 한 등급 위) · +5부터 강화 실패",
    "· 마법·스킬 속성 효과 (불 · 얼음 · 바람 · 번개)",
    "· 생산 속도 카드 +30% / +60% · 새 전투 버튼 · 건물 배치",
    "",
    "v0.20.1",
    "· 적군이 더 강해졌어요 (체력 · 공격 · 골드 · 본성)",
    "",
    "v0.20.0",
    "· 펫이 전장에 함께 (역할별 동행 · 10단계 빛기둥 출격)",
    "· 건물을 모두 지으면 [영웅 등장] 버튼 · 더 똑똑한 유닛",
    "· 부적 30종 · 5등급 · 유닛 스킬 10개 (최대 Lv20)",
    "· 새 효과음 · 승리/패배 음악",
    "",
    "v0.19.0",
    "· 새 맵 10개: 산 · 바다 · 묘지 · 유적 · 설산 · 유황 · 신전",
    "· 어려운 맵 3개 (협곡 · 유황 지옥 · 망자의 신전)",
    "",
    "v0.18.0",
    "· 펫 5종 (10단계에 전투 참여) · 영웅 화면 새 능력치판",
    "· 장비 → 부적 3칸 · 캐슬 화살 공격 · 유닛별 스킬 카드",
    "· 유닛 해금 레벨 · 병영이 있어야 다른 건물 생산",
    "",
    "v0.17.0",
    "· 새 글꼴 (메이플스토리) · 선명한 글씨",
    "· 화산 · 설원 테스트 맵 · 하단 메뉴 항상 표시",
    "· 상점 · 영웅 · 퀘스트 · 랭킹 화면 새 디자인",
    "· 생산 표시 건물 안으로 · 유닛·건물 크기 조정",
    "",
    "v0.15.0",
    "· 새 글꼴 (갈무리11) · 게임 로고 · 시작 화면",
    "· 배경음악 (로비 · 매칭 · 전투)",
    "· 새 VS 매칭 화면 · 전 세계 상대 아이디",
    "· 메테오 · 빙결 · 덫 직접 조준 · 스킬 설명",
    "· 성 체력 게이지 수정 · 캐릭터 30% 크게",
    "",
    "v0.13.0",
    "· 플레이어 프로필 · 닉네임 · 칭호 · 스킨 5종",
    "· 승리 포인트 보상 게이지 · 새 결과 화면",
    "· 군대 화면 개편 (건물 업그레이드 · 스킬 덱)",
    "· 새 스킬 6종 · VS 매칭 화면 · 전투 HUD",
    "",
    "v0.12.0",
    "· 가로 전장 · 매칭 · 맵 10개와 날씨 · 타격감"
}

local function img(path)
    if not love.filesystem.getInfo(path) then return nil end
    local ok, i = pcall(love.graphics.newImage, path)
    if ok then i:setFilter("nearest", "nearest"); return i end
    return nil
end

local function inside(px, py, x, y, w, h)
    return px >= x and px <= x + w and py >= y and py <= y + h
end

function LobbyUI.load()
    if LobbyUI.loaded then return end
    LobbyUI.loaded = true
    local names = { "medal", "trophy", "pencil", "check", "clock", "pause", "chat", "lock", "gem", "excl", "card", "bag" }
    for _, n in ipairs(names) do LobbyUI.ic[n] = img("art/ui/ic_" .. n .. ".png") end
    local AV = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/UI Elements/UI Elements/Human Avatars/"
    for i = 1, 25 do
        LobbyUI.avatars[i] = img(AV .. string.format("Avatars_%02d.png", i))
        if LobbyUI.avatars[i] then LobbyUI.AV_BOXMAP[LobbyUI.avatars[i]] = LobbyUI.AV_BOX[i] end
    end
    LobbyUI.chestImg = img("art/ui/chest_closed.png")
    LobbyUI.chestOpenImg = img("art/ui/chest_open.png")
    LobbyUI.logoImg = img("art/ui/logo.png")
    -- v0.15: Higgsfield 인트로 UI 에셋
    LobbyUI.ui = {
        barTop = img("art/ui/bar_top.png"), barNav = img("art/ui/bar_nav.png"), pill = img("art/ui/pill_res.png"),
        btnBattle = img("art/ui/btn_battle_v20.png"), battle = img("art/ui/ic_battle.png"), gold = img("art/ui/ic_gold2.png"),
        gem = img("art/ui/ic_gem2.png"), gear = img("art/ui/ic_gear.png"), help = img("art/ui/ic_help.png"), level = img("art/ui/ic_level.png"),
        plate = img("art/ui/vs_plate.png"),
        nav = { shop = img("art/ui/nav_shop.png"), army = img("art/ui/nav_army.png"), hero = img("art/ui/nav_hero.png"),
                quest = img("art/ui/nav_quest.png"), ranking = img("art/ui/nav_rank.png") }
    }
end

-- v0.14: 게임 시작 시 로고 스플래시 (약 2.4초, 누르면 바로 닫힘)
-- v0.20.2 시작 로딩 화면: Higgsfield 8초 영상 (video/loading.ogv) + 아래 로딩 바 · 영상이 없으면 예전 로고 화면 2.4초
LobbyUI.SPLASH_VIDEO_LEN = 8.0
-- v0.24.0 인트로 시네마틱 (video/intro_cinematic.ogv · 세로 720x1280 · v0.24.1 약 19초 + 음악 music/intro_cinematic.ogg · 한 번만 재생 · 누르면 건너뛰기)
LobbyUI.INTRO_VIDEO = "video/intro_cinematic.ogv"
LobbyUI.INTRO_LEN = 16.4
LobbyUI.INTRO_FADE = 0.8
LobbyUI.splashT = LobbyUI.SPLASH_VIDEO_LEN
LobbyUI.splashEnd = nil
LobbyUI.splashLen = nil
LobbyUI.splashStart = nil
LobbyUI.loadVideo = nil
LobbyUI.isIntro = false
LobbyUI.introStarted = false
LobbyUI.introLenFixed = false
LobbyUI.splashSkipped = false
function LobbyUI.splashActive() return LobbyUI.splashT > 0 end
function LobbyUI.skipSplash()
    LobbyUI.splashT = 0
    if LobbyUI.loadVideo then LobbyUI.loadVideo:pause() end
end
-- 눌러서 건너뛰기 (예전 로딩 영상: 처음 2초는 무시 · v0.24.0 인트로: 0.3초 뒤부터 · 짧게 어두워지며 넘어감)
function LobbyUI.trySkipSplash()
    if LobbyUI.isIntro and LobbyUI.splashEnd then
        local now = love.timer.getTime()
        if now - (LobbyUI.splashStart or now) < 0.3 then return end
        LobbyUI.splashSkipped = true
        -- v0.24.1 건너뛰어도 로고를 잠깐 보여주고 넘어감
        LobbyUI.introLogoAt = LobbyUI.introLogoAt or now
        if LobbyUI.splashEnd - now > 0.8 then LobbyUI.splashEnd = now + 0.8 end
        return
    end
    if LobbyUI.splashLen and LobbyUI.splashT < LobbyUI.splashLen - 2.0 then LobbyUI.skipSplash() end
end
-- v0.24.1 인트로 영상 끝에 게임 로고 (투석기 발사 · 음악이 커지는 16.3초에 튀어오르며 등장 → 금빛 섬광 → 빛줄기 → 함께 사라짐)
LobbyUI.INTRO_LOGO_T = 13.6   -- v0.24.4 맨 앞 칼·도끼 장면 삭제 → 배경음악 큰 타격(13.6초)에 맞춤
LobbyUI.introLogoImg = nil
LobbyUI.introLogoAt = nil
LobbyUI.introLogoLast = nil
local function easeOutBack(x)
    local c1 = 1.70158
    local c3 = c1 + 1
    return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end
local function drawIntroLogo(W, H, t, a)
    if t < 0 then return end
    if LobbyUI.introLogoImg == nil then
        LobbyUI.introLogoImg = false
        if love.filesystem.getInfo("art/ui/logo.png") then
            LobbyUI.introLogoImg = love.graphics.newImage("art/ui/logo.png") or false
        end
    end
    local im = LobbyUI.introLogoImg
    if not im then return end
    local iw, ih = im:getWidth(), im:getHeight()
    local base = (W * 0.84) / iw
    local p = math.min(1, t / 0.45)
    local sc = base * (0.55 + 0.45 * easeOutBack(p))
    local cx, cy = W / 2, H * 0.2
    local la = a * math.min(1, t / 0.15)
    -- 하늘에 깔리는 은은한 빛
    love.graphics.setBlendMode("add")
    for i = 1, 6 do
        local r = (iw * base) * (0.28 + i * 0.09)
        love.graphics.setColor(0.99, 0.71, 0.26, 0.05 * la)
        love.graphics.circle("fill", cx, cy, r)
    end
    -- 등장 순간 금빛 섬광
    if t < 0.4 then
        local fa = (1 - t / 0.4) * a
        love.graphics.setColor(0.96, 0.88, 0.56, 0.55 * fa)
        love.graphics.rectangle("fill", 0, 0, W, H)
    end
    love.graphics.setBlendMode("alpha")
    -- 로고
    love.graphics.setColor(1, 1, 1, la)
    love.graphics.draw(im, cx - iw * sc / 2, cy - ih * sc / 2, 0, sc, sc)
    -- 로고 위로 지나가는 빛줄기 (0.6초 뒤 0.8초 동안)
    local st = (t - 0.6) / 0.8
    if st > 0 and st < 1 then
        local lw, lx0 = iw * sc, cx - iw * sc / 2
        local bx = lx0 - lw * 0.2 + st * lw * 1.4
        love.graphics.setBlendMode("add")
        local bands = { { 70, 0.35 }, { 34, 0.55 } }
        for _, b in ipairs(bands) do
            love.graphics.setScissor(math.floor(bx - b[1] / 2), 0, b[1], H)
            love.graphics.setColor(1, 1, 1, b[2] * la)
            love.graphics.draw(im, cx - iw * sc / 2, cy - ih * sc / 2, 0, sc, sc)
        end
        love.graphics.setScissor()
        love.graphics.setBlendMode("alpha")
    end
end
-- v0.24.0 인트로 시네마틱 그리기 (꽉 차게 · 아래 얇은 로딩 바 · 1초 뒤 건너뛰기 안내)
local function drawIntroVideo(vid, W, H, now)
    local el = now - (LobbyUI.splashStart or now)
    if not LobbyUI.introStarted then
        vid:play()   -- 첫 프레임에는 아직 재생 준비가 안 될 수 있어 시작될 때까지 확인 (끝난 뒤 다시 틀지 않음)
        if vid:isPlaying() then LobbyUI.introStarted = true end
    elseif not vid:isPlaying() and LobbyUI.splashEnd - now > LobbyUI.INTRO_FADE then
        LobbyUI.splashEnd = now + LobbyUI.INTRO_FADE   -- 영상이 먼저 끝나면 바로 넘어감
    end
    if not LobbyUI.introLenFixed and not LobbyUI.splashSkipped then
        local d = vid:getDuration()
        if d and d > 1 then
            LobbyUI.introLenFixed = true
            LobbyUI.splashLen = math.min(20, d)
            LobbyUI.splashEnd = LobbyUI.splashStart + LobbyUI.splashLen
        end
    end
    -- v0.24.1 느린 기기에서도 영상(과 끝 로고)을 끝까지 보여줌: 재생 중이면 끝 시간을 늦춤 (최대 30초)
    if LobbyUI.introStarted and vid:isPlaying() and not LobbyUI.splashSkipped and now - LobbyUI.splashStart < 30 then
        if LobbyUI.splashEnd < now + LobbyUI.INTRO_FADE + 0.1 then LobbyUI.splashEnd = now + LobbyUI.INTRO_FADE + 0.1 end
    end
    LobbyUI.splashT = LobbyUI.splashEnd - now
    local a = math.min(1, LobbyUI.splashT / LobbyUI.INTRO_FADE)
    if LobbyUI.splashSkipped then a = math.min(1, LobbyUI.splashT / 0.45) end
    local vt = el
    if LobbyUI.introStarted then vt = vid:tell() end
    local fin = math.min(1, el / 0.35)   -- 처음엔 검은 화면에서 살짝 밝아짐
    love.graphics.setColor(0, 0, 0, a)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(fin, fin, fin, a)
    local vw, vh = vid:getWidth(), vid:getHeight()
    local sc = math.max(W / vw, H / vh)   -- 화면을 꽉 채움 (검은 띠 없음)
    love.graphics.draw(vid, (W - vw * sc) / 2, (H - vh * sc) / 2, 0, sc, sc)
    -- v0.24.1 게임 로고 (영상 끝 · 건너뛰면 바로)
    local lt = vt - LobbyUI.INTRO_LOGO_T
    if not LobbyUI.introStarted then lt = -1 end
    -- 영상이 끝나면 tell()이 0으로 돌아갈 수 있어 마지막 값에서 이어서 셈
    -- (로고가 이미 나온 뒤에만 이어서 셈 · v0.24.4 영상 시작 전 값 때문에 로고가 일찍 나오던 문제 수정)
    if LobbyUI.introLogoLast and lt < LobbyUI.introLogoLast.t then
        lt = LobbyUI.introLogoLast.t + (now - LobbyUI.introLogoLast.at)
    elseif lt >= 0 then
        LobbyUI.introLogoLast = { t = lt, at = now }
    end
    if LobbyUI.introLogoAt then lt = math.max(lt, now - LobbyUI.introLogoAt) end
    drawIntroLogo(W, H, lt, a)
    -- 아래 얇은 로딩 바
    local p = math.max(0, math.min(1, el / LobbyUI.splashLen))
    if LobbyUI.splashSkipped then p = 1 end
    local bh = 6
    love.graphics.setColor(0, 0, 0, 0.45 * a)
    love.graphics.rectangle("fill", 0, H - bh - 4, W, bh + 4)
    love.graphics.setColor(0.99, 0.82, 0.35, 0.9 * a)
    love.graphics.rectangle("fill", 0, H - bh - 2, W * p, bh)
    -- 1초 뒤 건너뛰기 안내
    if el > 1.0 and not LobbyUI.splashSkipped then
        local ha = math.min(1, (el - 1.0) / 0.4) * a * (0.75 + 0.25 * math.sin(now * 3))
        local tx, ty, tw = W - 300, H - 64, 280
        love.graphics.setColor(0, 0, 0, 0.45 * ha)
        love.graphics.rectangle("fill", tx, ty - 6, tw, 40, 20)
        love.graphics.setColor(1, 1, 1, ha)
        love.graphics.printf("화면을 누르면 건너뛰기", tx, ty, tw, "center")
    end
end
function LobbyUI.drawSplash(W, H)
    if LobbyUI.splashT <= 0 then return end
    local now = love.timer.getTime()
    if LobbyUI.loadVideo == nil then
        LobbyUI.loadVideo = false
        if love.filesystem.getInfo(LobbyUI.INTRO_VIDEO) then
            LobbyUI.loadVideo = love.graphics.newVideo(LobbyUI.INTRO_VIDEO) or false
            if LobbyUI.loadVideo then
                LobbyUI.isIntro = true
                LobbyUI.loadVideo:setLooping(false)
            end
        end
        if not LobbyUI.loadVideo and love.filesystem.getInfo("video/loading.ogv") then
            LobbyUI.loadVideo = love.graphics.newVideo("video/loading.ogv") or false
        end
    end
    if not LobbyUI.splashEnd then
        LobbyUI.splashLen = LobbyUI.loadVideo and LobbyUI.SPLASH_VIDEO_LEN or 2.4
        if LobbyUI.isIntro then LobbyUI.splashLen = LobbyUI.INTRO_LEN end
        LobbyUI.splashStart = now
        LobbyUI.splashEnd = now + LobbyUI.splashLen
        if LobbyUI.loadVideo then LobbyUI.loadVideo:play() end
    end
    if LobbyUI.isIntro and LobbyUI.loadVideo then
        drawIntroVideo(LobbyUI.loadVideo, W, H, now)
        if LobbyUI.splashT <= 0 then LobbyUI.loadVideo:pause() end
        return
    end
    LobbyUI.splashT = LobbyUI.splashEnd - now
    if LobbyUI.splashT <= 0 then
        if LobbyUI.loadVideo then LobbyUI.loadVideo:pause() end
        return
    end
    local a = math.min(1, LobbyUI.splashT / 0.5)
    local vid = LobbyUI.loadVideo
    if vid then
        vid:play()   -- 첫 프레임에는 아직 재생 준비가 안 될 수 있어 매 프레임 확인
        love.graphics.setColor(0, 0, 0, a)
        love.graphics.rectangle("fill", 0, 0, W, H)
        love.graphics.setColor(1, 1, 1, a)
        local vw, vh = vid:getWidth(), vid:getHeight()
        local sc = math.max(W / vw, H / vh)
        love.graphics.draw(vid, (W - vw * sc) / 2, (H - vh * sc) / 2, 0, sc, sc)
        -- 영상 아래쪽 로딩 바 틀 안을 채움
        local p = math.min(1, 1 - LobbyUI.splashT / LobbyUI.splashLen)
        local bx, by, bw, bh = W * 0.176, H * 0.9095, W * 0.648, H * 0.0205
        love.graphics.setColor(0.11, 0.14, 0.24, a)   -- 영상 속 바 안쪽을 덮는 빈 칸
        love.graphics.rectangle("fill", bx - 2, by - 1, bw + 4, bh + 2, bh / 2)
        love.graphics.setColor(0.52, 0.83, 0.93, 0.95 * a)
        love.graphics.rectangle("fill", bx, by, bw * p, bh, bh / 2)
        love.graphics.setColor(1, 1, 1, 0.45 * a)
        love.graphics.rectangle("fill", bx, by, bw * p, bh * 0.35, bh / 2)
        love.graphics.setColor(0, 0, 0, 0.55 * a)
        love.graphics.printf("로딩 중... " .. math.floor(p * 100) .. "%", 2, H * 0.944 + 2, W / 1.1, "center", 0, 1.1, 1.1)
        love.graphics.setColor(1.00, 0.95, 0.66, a)
        love.graphics.printf("로딩 중... " .. math.floor(p * 100) .. "%", 0, H * 0.944, W / 1.1, "center", 0, 1.1, 1.1)
        return
    end
    love.graphics.setColor(0.08, 0.10, 0.19, 0.92 * a)
    love.graphics.rectangle("fill", 0, 0, W, H)
    local im = LobbyUI.logoImg
    if im then
        local w = W * 0.86
        local sc = w / im:getWidth()
        local bob = math.sin(love.timer.getTime() * 2.2) * 6
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.draw(im, (W - w) / 2, H * 0.36 - im:getHeight() * sc / 2 + bob, 0, sc, sc)
    else
        love.graphics.setColor(1.00, 0.85, 0.35, a)
        love.graphics.printf("REALM BLITZ", 0, H * 0.34, W / 3, "center", 0, 3, 3)
    end
    love.graphics.setColor(1, 1, 1, 0.75 * a)
    love.graphics.printf("화면을 눌러 시작", 0, H * 0.62, W / 1.2, "center", 0, 1.2, 1.2)
end

function LobbyUI.toast(msg)
    LobbyUI.toastMsg = msg
    LobbyUI.toastT = 2.4
end

local function newUuid()
    local hex = "0123456789abcdef"
    local parts = {}
    local lens = { 8, 4, 4, 4, 12 }
    for _, n in ipairs(lens) do
        local s = ""
        for _ = 1, n do
            local k = math.random(1, 16)
            s = s .. hex:sub(k, k)
        end
        table.insert(parts, s)
    end
    return table.concat(parts, "-")
end

function LobbyUI.init(Account)
    if not Account.nickname or Account.nickname == "" then Account.nickname = "용사" .. math.random(1000, 9999) end
    Account.skinId = Account.skinId or "king"
    Account.ownedSkins = Account.ownedSkins or { king = true, knight = true }
    Account.titleId = Account.titleId or "t1"
    Account.vp = Account.vp or 0
    Account.vpBest = Account.vpBest or Account.vp
    Account.rankScore = Account.rankScore or ((Account.matchStats and Account.matchStats.wins) or 0)
    Account.rankBest = Account.rankBest or Account.rankScore
    Account.rewardClaimed = Account.rewardClaimed or {}
    Account.chestWins = Account.chestWins or 0
    Account.uuid = Account.uuid or newUuid()
    Account.sfxVol = Account.sfxVol or 1.0
    Account.musicVol = Account.musicVol or 0.7
    Account.redeemedCodes = Account.redeemedCodes or {}
    if not Account.cardsCollected then
        local n = 0
        for _, p in pairs(Account.unitProgress or {}) do n = n + (p.cards or 0) + ((p.level or 1) - 1) * 5 end
        Account.cardsCollected = n
    end
    SFX.volume = 0.55 * Account.sfxVol
end

-- ───────── 아이콘 · 아바타 ─────────
function LobbyUI.icon(name, x, y, size, a)
    local im = LobbyUI.ic[name]
    if not im then return false end
    love.graphics.setColor(1, 1, 1, a or 1)
    love.graphics.draw(im, x, y, 0, size / im:getWidth(), size / im:getHeight())
    return true
end

function LobbyUI.skinById(id)
    for _, s in ipairs(LobbyUI.SKINS) do if s.id == id then return s end end
    return LobbyUI.SKINS[1]
end

function LobbyUI.titleById(id)
    for _, t in ipairs(LobbyUI.TITLES) do if t.id == id then return t end end
    return LobbyUI.TITLES[1]
end

local function kingAvatar(color)
    local set = TeamArt.get(color or "Blue")
    local im = set and set.avatar
    if im and not LobbyUI.AV_BOXMAP[im] then
        LobbyUI.AV_BOXMAP[im] = LobbyUI.KING_BOX[LobbyUI.COLOR_ROW[color or "Blue"] or 1]
    end
    return im
end

function LobbyUI.avatarImage(skinId, color)
    local ai = LobbyUI.AV_IDX[skinId]
    if ai then return LobbyUI.avatars[ai] end
    local kc = LobbyUI.KING_SKIN[skinId]
    if kc then return kingAvatar(kc) end
    local sk = LobbyUI.skinById(skinId)
    if sk.col == 0 then
        return kingAvatar(color or "Blue")
    end
    local row = LobbyUI.COLOR_ROW[color or "Blue"] or 1
    return LobbyUI.avatars[(row - 1) * 5 + sk.col]
end

-- 아바타 (금테 액자 + 그림). frame = 테두리 색
-- v0.22 영웅 얼굴: 기본 영웅은 프로필 스킨, 새 영웅은 전용 초상
LobbyUI.heroFaceCache = {}
function LobbyUI.heroFaceImage(heroId)
    if not heroId or heroId == "human" then return nil end
    local c = LobbyUI.heroFaceCache[heroId]
    if c == nil then
        c = false
        local path = "art/hero_" .. heroId .. "/hero_" .. heroId .. "_portrait.png"
        if love.filesystem.getInfo(path) then
            local ok, im = pcall(love.graphics.newImage, path)
            if ok and im then c = im end
        end
        LobbyUI.heroFaceCache[heroId] = c
    end
    return c or nil
end
function LobbyUI.drawHeroFace(Account, heroId, color, x, y, size, frame, zoom)
    local im = LobbyUI.heroFaceImage(heroId)
    if not im then
        LobbyUI.drawAvatar(Account.skinId, color, x, y, size, frame, zoom)
        return
    end
    local fr = frame or { 0.95, 0.78, 0.28 }
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", x + 3, y + 4, size, size, 10)
    love.graphics.setColor(0.17, 0.22, 0.39)
    love.graphics.rectangle("fill", x, y, size, size, 10)
    love.graphics.setColor(1, 1, 1)
    local k = (size - 6) / math.max(im:getWidth(), im:getHeight())
    love.graphics.draw(im, x + 3, y + 3, 0, k, k)
    love.graphics.setLineWidth(3)
    love.graphics.setColor(fr[1], fr[2], fr[3])
    love.graphics.rectangle("line", x, y, size, size, 10)
    love.graphics.setLineWidth(1)
end

function LobbyUI.drawAvatar(skinId, color, x, y, size, frame, zoom)
    local fr = frame or { 0.95, 0.78, 0.28 }
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", x + 3, y + 4, size, size, 10)
    love.graphics.setColor(0.17, 0.22, 0.39)
    love.graphics.rectangle("fill", x, y, size, size, 10)
    local im = LobbyUI.avatarImage(skinId, color)
    if im then
        love.graphics.setColor(1, 1, 1)
        local iw, ih = im:getWidth(), im:getHeight()
        local box = LobbyUI.AV_BOXMAP[im]
        if zoom and box then
            -- v0.15: 칸 크기는 그대로, 캐릭터 머리 영역을 칸 정가운데에 맞춰 확대
            local bw, bh = box[3] - box[1], box[4] - box[2]
            local side = math.max(bw, bh) / zoom
            local cxm, cym = (box[1] + box[3]) / 2, (box[2] + box[4]) / 2
            local qx = math.max(0, math.min(iw - side, cxm - side / 2))
            local qy = math.max(0, math.min(ih - side, cym - side / 2))
            local k = (size - 6) / side
            love.graphics.draw(im, love.graphics.newQuad(qx, qy, side, side, iw, ih), x + 3, y + 3, 0, k, k)
        else
            local k = (size - 6) / math.max(iw, ih)
            love.graphics.draw(im, x + size / 2, y + size / 2, 0, k, k, iw / 2, ih / 2)
        end
    end
    love.graphics.setLineWidth(3)
    love.graphics.setColor(fr[1], fr[2], fr[3])
    love.graphics.rectangle("line", x, y, size, size, 10)
    love.graphics.setLineWidth(1)
end

-- 승리 포인트 단계: 1단계 목표 200, 단계마다 +100
function LobbyUI.tierInfo(vp)
    local t, start, target = 1, 0, 200
    while vp >= start + target do
        start = start + target
        t = t + 1
        target = 200 + (t - 1) * 100
    end
    return t, start, target
end

function LobbyUI.tierRange(t)
    local start = 0
    for i = 1, t - 1 do start = start + 200 + (i - 1) * 100 end
    return start, 200 + (t - 1) * 100
end

-- 보상 칸 4개: 상자 · 골드 · 상자 · 골드 (25% · 50% · 75% · 100%)
function LobbyUI.nodeReward(t, i)
    if i == 1 or i == 3 then return "chest", 1 end
    return "gold", 100 + t * 50 + (i == 4 and 100 or 0)
end

function LobbyUI.countClaimable(Account)
    local cur = LobbyUI.tierInfo(Account.vp or 0)
    local n = 0
    for t = 1, cur do
        local start, target = LobbyUI.tierRange(t)
        for i = 1, 4 do
            local need = start + math.floor(target * i / 4)
            if (Account.vp or 0) >= need and not Account.rewardClaimed[t .. "-" .. i] then n = n + 1 end
        end
    end
    return n
end

-- ───────── 인트로: 프로필 카드 ─────────
function LobbyUI.drawProfileCard(Account, x, y, w, h, hov)
    local pl = LobbyUI.ui.plate
    local tt = LobbyUI.titleById(Account.titleId)
    if pl then
        -- v0.15: 나무 이름판 + 금색 초상 칸 (VS 화면과 같은 판)
        local sxp, syp = w / pl:getWidth(), h / pl:getHeight()
        local s2 = w / 2687
        local asz = 318 * s2 + 10
        LobbyUI.drawAvatar(Account.skinId, Account.playerColor, x + 432 * s2 - 5, y + 387 * (h / 1113) - 5, asz, { 0.32, 0.19, 0.15 }, 1.08)
        love.graphics.setColor(0, 0, 0, 0.3)
        love.graphics.draw(pl, x + 4, y + 6, 0, sxp, syp)
        love.graphics.setColor(1, 1, 1)
        if hov then love.graphics.setColor(1.08, 1.08, 1.0) end
        love.graphics.draw(pl, x, y, 0, sxp, syp)
        local tx, tw = x + w * 0.355, w * 0.50
        love.graphics.setColor(0.29, 0.16, 0.12)
        local pf = love.graphics.getFont()
        local nks = math.min(1.3, tw / math.max(1, pf:getWidth(Account.nickname)))   -- v0.21.4 긴 닉네임은 한 줄로 줄여서
        love.graphics.print(Account.nickname, tx, y + h * 0.31 + (1.3 - nks) * 12, 0, nks, nks)
        -- 둘째 줄: 칭호 · ★ 레벨 · 메달 점수 (양피지 안에 한 줄로)
        local ry = y + h * 0.50
        love.graphics.setColor(tt.col[1] * 0.55, tt.col[2] * 0.55, tt.col[3] * 0.55)
        local tts = math.min(1, 74 / math.max(1, pf:getWidth(tt.name)))
        love.graphics.print(tt.name, tx, ry + (1 - tts) * 14, 0, tts, tts)
        love.graphics.setColor(0.46, 0.29, 0.15)
        local lvTxt = "★Lv." .. (Account.level or 1)
        local lvs = math.min(1, 78 / math.max(1, pf:getWidth(lvTxt)))
        love.graphics.print(lvTxt, tx + 78, ry + (1 - lvs) * 14, 0, lvs, lvs)
        LobbyUI.icon("medal", tx + 158, ry - 4, 24)
        love.graphics.setColor(0.39, 0.23, 0.13)
        local vpTxt = tostring(Account.vp or 0)
        local vps = math.min(1, 62 / math.max(1, pf:getWidth(vpTxt)))
        love.graphics.print(vpTxt, tx + 184, ry + (1 - vps) * 14, 0, vps, vps)
        return
    end
    UI.drawPanel(x, y, w, h, 16, { 0.08, 0.12, 0.19, 0.96 }, hov and { 1.0, 0.95, 0.55, 1.0 } or { 0.95, 0.78, 0.28, 0.90 }, hov and 2.5 or 2)
    LobbyUI.drawAvatar(Account.skinId, Account.playerColor, x + 14, y + 12, h - 24)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(Account.nickname, x + h + 2, y + 12, 0, 1.25, 1.25)
end

-- ───────── 인트로: 보상 게이지 ─────────
LobbyUI.gaugeRect = { x = 30, y = 896, w = 660, h = 128 }

local function gaugeNodePos(i)
    local g = LobbyUI.gaugeRect
    local bx, bw = g.x + 40, g.w - 80
    return bx + bw * i / 4, g.y + 86
end

function LobbyUI.drawGauge(Account, t)
    local g = LobbyUI.gaugeRect
    local curT = LobbyUI.tierInfo(Account.vp or 0)
    local vt = (LobbyUI.viewTier > 0) and LobbyUI.viewTier or curT
    local start, target = LobbyUI.tierRange(vt)
    local cur = math.max(0, math.min(target, (Account.vp or 0) - start))
    UI.drawPanel(g.x, g.y, g.w, g.h, 16, { 0.08, 0.10, 0.18, 0.92 }, { 0.95, 0.78, 0.28, 0.9 }, 2)
    -- 단계 표시 ◀ 단계 n ▶
    love.graphics.setColor(vt > 1 and 1 or 0.4, vt > 1 and 0.9 or 0.4, vt > 1 and 0.5 or 0.4)
    love.graphics.print("◀", g.x + 22, g.y + 14, 0, 1.3, 1.3)
    love.graphics.setColor(1.00, 0.92, 0.60)
    love.graphics.printf("단계 " .. vt .. (vt == curT and "" or (vt < curT and " (지남)" or " (잠김)")), g.x + 50, g.y + 16, 180, "center", 0, 1.0, 1.0)
    love.graphics.setColor(1.00, 0.88, 0.42)
    love.graphics.print("▶", g.x + 236, g.y + 14, 0, 1.3, 1.3)
    -- 🏅 현재 / 목표
    LobbyUI.icon("medal", g.x + g.w - 210, g.y + 8, 34)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(cur .. " / " .. target, g.x + g.w - 172, g.y + 16, 150, "left", 0, 1.15, 1.15)
    -- 막대
    local bx, by, bw = g.x + 40, g.y + 76, g.w - 80
    love.graphics.setColor(0.07, 0.09, 0.16)
    love.graphics.rectangle("fill", bx, by, bw, 20, 10)
    love.graphics.setColor(0.98, 0.71, 0.22)
    love.graphics.rectangle("fill", bx, by, bw * cur / target, 20, 10)
    love.graphics.setColor(1, 1, 1, 0.25)
    love.graphics.rectangle("fill", bx + 4, by + 3, math.max(0, bw * cur / target - 8), 5, 3)
    -- 보상 칸 4개
    for i = 1, 4 do
        local nx, ny = gaugeNodePos(i)
        local need = start + math.floor(target * i / 4)
        local key = vt .. "-" .. i
        local claimed = Account.rewardClaimed[key]
        local ready = (not claimed) and (Account.vp or 0) >= need
        if ready then
            local p = 0.5 + 0.5 * math.sin(t * 5 + i)
            love.graphics.setColor(1.00, 0.88, 0.37, 0.35 + 0.35 * p)
            love.graphics.circle("fill", nx, ny, 34 + p * 6)
        end
        love.graphics.setColor(claimed and 0.25 or 0.16, claimed and 0.32 or 0.20, claimed and 0.22 or 0.30)
        love.graphics.circle("fill", nx, ny, 28)
        love.graphics.setLineWidth(3)
        love.graphics.setColor(ready and 1 or 0.75, ready and 0.85 or 0.62, ready and 0.3 or 0.3)
        love.graphics.circle("line", nx, ny, 28)
        love.graphics.setLineWidth(1)
        local kind, amt = LobbyUI.nodeReward(vt, i)
        if kind == "chest" then
            local cim = LobbyUI.chestImg
            if cim then
                love.graphics.setColor(1, 1, 1, claimed and 0.5 or 1)
                local k = 44 / cim:getWidth()
                love.graphics.draw(cim, nx, ny + 18, 0, k, k, cim:getWidth() / 2, cim:getHeight())
            end
        else
            love.graphics.setColor(1, 1, 1, claimed and 0.5 or 1)
            if not (UISkin.ready and UISkin.icon("gold", nx - 20, ny - 22, 40)) then LobbyUI.icon("bag", nx - 20, ny - 22, 40, claimed and 0.5 or 1) end
            love.graphics.setColor(1.00, 0.95, 0.65)
            love.graphics.printf(tostring(amt), nx - 30, ny + 12, 60, "center", 0, 0.8, 0.8)
        end
        if claimed then LobbyUI.icon("check", nx + 4, ny - 30, 30) end
    end
end

function LobbyUI.gaugeClick(Account, x, y)
    local g = LobbyUI.gaugeRect
    if not inside(x, y, g.x, g.y, g.w, g.h) then return false end
    local curT = LobbyUI.tierInfo(Account.vp or 0)
    local vt = (LobbyUI.viewTier > 0) and LobbyUI.viewTier or curT
    if inside(x, y, g.x + 10, g.y + 4, 40, 44) then
        LobbyUI.viewTier = math.max(1, vt - 1); SFX.play("click"); return true
    end
    if inside(x, y, g.x + 226, g.y + 4, 40, 44) then
        LobbyUI.viewTier = math.min(curT + 1, vt + 1); SFX.play("click"); return true
    end
    local start, target = LobbyUI.tierRange(vt)
    for i = 1, 4 do
        local nx, ny = gaugeNodePos(i)
        if inside(x, y, nx - 34, ny - 34, 68, 68) then
            local need = start + math.floor(target * i / 4)
            local key = vt .. "-" .. i
            if Account.rewardClaimed[key] then
                LobbyUI.toast("이미 받은 보상입니다")
            elseif (Account.vp or 0) < need then
                LobbyUI.toast("승리 포인트 " .. need .. "점이 되면 받을 수 있어요")
            else
                Account.rewardClaimed[key] = true
                local kind, amt = LobbyUI.nodeReward(vt, i)
                if kind == "chest" then
                    HeroInv.grantVictoryChest(Account)
                    LobbyUI.toast("보물 상자 +1 (출전 버튼 왼쪽에서 열기)")
                else
                    Account.gold = (Account.gold or 0) + amt
                    LobbyUI.toast("골드 +" .. amt)
                end
                SFX.play("coin")
                SaveSystem.save(Account)
            end
            return true
        end
    end
    return true
end

-- ───────── 인트로: 보물 상자 위젯 (출전 왼쪽) ─────────
LobbyUI.CHEST_WINS = 3
function LobbyUI.drawChestWidget(Account, x, y, size, t, hov)
    local chests = Account.pendingChests or 0
    local cim = (chests > 0) and LobbyUI.chestOpenImg or LobbyUI.chestImg
    local bounce = (chests > 0) and math.abs(math.sin(t * 3)) * 6 or 0
    if chests > 0 then
        love.graphics.setColor(1.00, 0.84, 0.35, 0.25 + 0.2 * math.sin(t * 4))
        love.graphics.circle("fill", x + size / 2, y + size / 2, size * 0.6)
    end
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.ellipse("fill", x + size / 2, y + size - 4, size * 0.42, 8)
    if cim then
        love.graphics.setColor(1, 1, 1)
        local k = (size / cim:getWidth()) * (hov and 1.06 or 1)
        love.graphics.draw(cim, x + size / 2, y + size - bounce, 0, k, k, cim:getWidth() / 2, cim:getHeight())
    end
    if chests > 0 then   -- v0.20: 숫자 배지를 상자 오른쪽 위 모서리에 맞춤
        local fh = love.graphics.getFont():getHeight()
        love.graphics.setColor(0.59, 0.12, 0.16); love.graphics.circle("fill", x + size - 12, y + 16, 16)
        love.graphics.setColor(0.91, 0.29, 0.24); love.graphics.circle("fill", x + size - 12, y + 14, 15)
        love.graphics.setColor(1, 1, 1); love.graphics.printf(tostring(chests), x + size - 27, y + 14 - fh / 2, 30, "center")
    end
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", x - 6, y + size + 2, size + 12, 22, 6)
    love.graphics.setColor(1.00, 0.92, 0.62)
    local left = LobbyUI.CHEST_WINS - (Account.chestWins or 0)
    love.graphics.printf((chests > 0) and "열기!" or (left .. "승 후 받기"), x - 6, y + size + 4, size + 12, "center")
end

-- 승리 시 상자 진행 (3승마다 상자 1개)
function LobbyUI.addChestWin(Account)
    Account.chestWins = (Account.chestWins or 0) + 1
    if Account.chestWins >= LobbyUI.CHEST_WINS then
        Account.chestWins = 0
        HeroInv.grantVictoryChest(Account)
        return true
    end
    return false
end

-- ───────── 하단 아이콘 내비게이션 (상점 · 컬렉션 · 영웅 · 퀘스트 · 소셜) ─────────
-- v0.27.1: 이름은 평소에 숨기고, 누른(선택된) 칸만 이름을 보여 줌
-- v0.14: 가운데 [전투] 칸 제거 → [영웅] (전투는 인트로의 큰 [전투!] 버튼으로)
LobbyUI.NAV = {
    { id = "shop",    label = "상점" },
    { id = "army",    label = "컬렉션" },
    { id = "hero",    label = "영웅" },
    { id = "quest",   label = "퀘스트" },
    { id = "ranking", label = "소셜" }
}
local function drawNavGlyph(id, cx, cy, s)
    if id == "shop" then
        love.graphics.setColor(0.94, 0.48, 0.36); love.graphics.rectangle("fill", cx - s * 0.5, cy - s * 0.42, s, s * 0.22)
        love.graphics.setColor(1.00, 0.96, 0.86); love.graphics.rectangle("fill", cx - s * 0.42, cy - s * 0.2, s * 0.84, s * 0.58)
        love.graphics.setColor(0.46, 0.29, 0.16); love.graphics.rectangle("fill", cx - s * 0.12, cy + s * 0.05, s * 0.24, s * 0.33)
    elseif id == "army" then
        love.graphics.setColor(0.44, 0.62, 0.85); love.graphics.polygon("fill", cx - s * 0.4, cy - s * 0.4, cx + s * 0.4, cy - s * 0.4, cx + s * 0.4, cy, cx, cy + s * 0.45, cx - s * 0.4, cy)
        love.graphics.setColor(1.00, 0.84, 0.35); love.graphics.polygon("fill", cx - s * 0.18, cy - s * 0.28, cx + s * 0.18, cy - s * 0.28, cx + s * 0.18, cy - s * 0.02, cx, cy + s * 0.2, cx - s * 0.18, cy - s * 0.02)
    elseif id == "battle" then
        love.graphics.setLineWidth(s * 0.12)
        love.graphics.setColor(0.86, 0.87, 0.92)
        love.graphics.line(cx - s * 0.38, cy - s * 0.38, cx + s * 0.38, cy + s * 0.38)
        love.graphics.line(cx + s * 0.38, cy - s * 0.38, cx - s * 0.38, cy + s * 0.38)
        love.graphics.setColor(0.76, 0.49, 0.16)
        love.graphics.line(cx - s * 0.42, cy + s * 0.2, cx - s * 0.2, cy + s * 0.42)
        love.graphics.line(cx + s * 0.42, cy + s * 0.2, cx + s * 0.2, cy + s * 0.42)
        love.graphics.setLineWidth(1)
    elseif id == "hero" then
        local av = LobbyUI.avatars[1]
        if av then
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(av, cx - s * 0.55, cy - s * 0.55, 0, s * 1.1 / av:getWidth(), s * 1.1 / av:getHeight())
        else
            love.graphics.setColor(0.99, 0.82, 0.33); love.graphics.circle("fill", cx, cy, s * 0.4)
        end
    elseif id == "quest" then
        love.graphics.setColor(0.96, 0.89, 0.61); love.graphics.rectangle("fill", cx - s * 0.32, cy - s * 0.42, s * 0.64, s * 0.84, 4)
        love.graphics.setColor(0.44, 0.30, 0.23)
        for k = 0, 2 do love.graphics.rectangle("fill", cx - s * 0.2, cy - s * 0.24 + k * s * 0.2, s * 0.4, s * 0.06) end
    else
        LobbyUI.icon("trophy", cx - s * 0.5, cy - s * 0.5, s)
    end
end

function LobbyUI.drawNav(active, badges)
    -- v0.15: Higgsfield 나무 바 + 아이콘 2.5배 (바 위로 튀어나옴)
    local U = LobbyUI.ui
    local ny = LobbyUI.NAV_Y
    love.graphics.setColor(1, 1, 1)
    if U.barNav then
        love.graphics.draw(U.barNav, 0, ny, 0, 720 / U.barNav:getWidth(), (1280 - ny + 4) / U.barNav:getHeight())
    elseif UISkin.ready then
        UISkin.nine(UISkin.sheets.wood, 0, ny, 720, 1280 - ny, 0.5)
    end
    local t = love.timer.getTime()
    for i, nv in ipairs(LobbyUI.NAV) do
        local nx = (i - 1) * 144
        local on = (nv.id == active)
        local hov = UI.isHovered(nx, LobbyUI.NAV_HIT, 144, 1280 - LobbyUI.NAV_HIT, true)
        local s = on and 100 or 90
        if hov and not on then s = 94 end
        local cx, cy = nx + 72, ny + 10 + (on and -4 + math.sin(t * 4) * 2 or 0)
        if on then
            love.graphics.setColor(1.00, 0.84, 0.36, 0.35)
            love.graphics.circle("fill", cx, cy, 56)
            love.graphics.setColor(1.00, 0.92, 0.60, 0.5)
            love.graphics.circle("line", cx, cy, 56)
        end
        local im = U.nav and U.nav[nv.id]
        if im then
            love.graphics.setColor(0, 0, 0, 0.35)
            love.graphics.draw(im, cx - s / 2 + 4, cy - s / 2 + 6, 0, s / im:getWidth(), s / im:getHeight())
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(im, cx - s / 2, cy - s / 2, 0, s / im:getWidth(), s / im:getHeight())
        else
            drawNavGlyph(nv.id, cx, cy, s * 0.5)
        end
        -- 이름: 선택된 칸이거나 지금 누르고 있는 칸만
        if on or (hov and love.mouse.isDown(1)) then
            love.graphics.setColor(0, 0, 0, 0.7)
            love.graphics.printf(nv.label, nx + 2, ny + 66 + 2, 144 / 1.05, "center", 0, 1.05, 1.05)
            love.graphics.setColor(1, 0.88, 0.45)
            love.graphics.printf(nv.label, nx, ny + 66, 144 / 1.05, "center", 0, 1.05, 1.05)
        end
        local b = badges and badges[nv.id]
        if b and b > 0 then LobbyUI.icon("excl", cx + 26, cy - 50, 34) end
    end
end

function LobbyUI.navClick(x, y)
    if y < LobbyUI.NAV_HIT then return nil end
    local i = math.floor(x / 144) + 1
    local nv = LobbyUI.NAV[i]
    if nv then SFX.play("click"); return nv.id end
    return nil
end

-- ───────── 프로필 팝업 (플레이어 / 설정) ─────────
LobbyUI.PP = { x = 40, y = 150, w = 640, h = 980 }

function LobbyUI.openProfile(tab)
    LobbyUI.popup = { tab = tab or "player", sub = nil, delStep = 0 }
    SFX.play("click")
end

function LobbyUI.isOpen() return LobbyUI.popup ~= nil end

local function winsOf(Account) return (Account.matchStats and Account.matchStats.wins) or 0 end
local function lossesOf(Account) return (Account.matchStats and Account.matchStats.losses) or 0 end

local function editBtn(x, y)
    love.graphics.setColor(0.25, 0.43, 0.85)
    love.graphics.rectangle("fill", x, y, 40, 40, 8)
    love.graphics.setColor(0.51, 0.78, 0.96)
    love.graphics.rectangle("line", x, y, 40, 40, 8)
    LobbyUI.icon("pencil", x + 4, y + 4, 32)
end

local function drawPlayerTab(Account, p)
    local P = LobbyUI.PP
    local x, y = P.x + 30, P.y + 130
    local tt = LobbyUI.titleById(Account.titleId)
    -- 아바타 + 닉네임 + 칭호 배너
    LobbyUI.drawAvatar(Account.skinId, Account.playerColor, x, y, 150)
    editBtn(x + 118, y + 118)
    love.graphics.setColor(1, 1, 1)
    local pns = math.min(1.6, 326 / math.max(1, love.graphics.getFont():getWidth(Account.nickname)))
    love.graphics.print(Account.nickname, x + 180, y + 6 + (1.6 - pns) * 14, 0, pns, pns)
    editBtn(x + 520, y + 4)
    love.graphics.setColor(0.75, 0.79, 0.85)
    love.graphics.print("ID " .. string.sub(Account.uuid or "", 1, 8), x + 182, y + 50)
    -- 칭호 배너
    love.graphics.setColor(1, 1, 1)
    if UISkin.ready and UISkin.ribbon(x + 176, y + 80, 330, 64, 3) then
        love.graphics.setColor(0.29, 0.16, 0.12)
    else
        love.graphics.setColor(0.65, 0.41, 0.09)
        love.graphics.rectangle("fill", x + 176, y + 86, 330, 52, 10)
        love.graphics.setColor(1.00, 0.95, 0.66)
    end
    love.graphics.printf(tt.name, x + 176, y + 98, 330, "center", 0, 1.0, 1.0)
    editBtn(x + 520, y + 92)
    -- ★ 레벨 · 🏅
    love.graphics.setColor(1.00, 0.85, 0.34)
    love.graphics.print("★ Lv." .. (Account.level or 1), x + 186, y + 150, 0, 1.1, 1.1)
    LobbyUI.icon("medal", x + 320, y + 144, 34)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(tostring(Account.vp or 0), x + 358, y + 150, 0, 1.1, 1.1)

    -- 통계 6칸
    local w, l = winsOf(Account), lossesOf(Account)
    local rate = (w + l > 0) and math.floor(w * 100 / (w + l) + 0.5) or 0
    local stats = {
        { "승리", tostring(w) }, { "패배", tostring(l) }, { "승률", rate .. "%" },
        { "최고 점수", tostring(Account.vpBest or 0) }, { "수집한 카드", tostring(Account.cardsCollected or 0) }, { "최고 랭크 점수", tostring(Account.rankBest or 0) }
    }
    love.graphics.setColor(0.99, 0.91, 0.60)
    love.graphics.print("통계", x, y + 210, 0, 1.2, 1.2)
    for i, s in ipairs(stats) do
        local cx = x + ((i - 1) % 3) * 196
        local cy = y + 250 + math.floor((i - 1) / 3) * 104
        love.graphics.setColor(0.10, 0.15, 0.30, 0.96)
        love.graphics.rectangle("fill", cx, cy, 184, 92, 12)
        love.graphics.setColor(0.74, 0.77, 0.84)
        love.graphics.printf(s[1], cx, cy + 12, 184, "center")
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(s[2], cx, cy + 40, 184 / 1.5, "center", 0, 1.5, 1.5)
    end

    -- 서브 선택창: 스킨 / 칭호
    if p.sub == "skin" then
        local sy = y + 470
        love.graphics.setColor(0.99, 0.91, 0.60)
        love.graphics.print("스킨 선택", x, sy, 0, 1.2, 1.2)
        for i, sk in ipairs(LobbyUI.SKINS) do
            local cx = x + (i - 1) * 116
            local owned = Account.ownedSkins[sk.id]
            local sel = Account.skinId == sk.id
            LobbyUI.drawAvatar(sk.id, Account.playerColor, cx, sy + 40, 104, sel and { 0.61, 0.93, 0.46 } or { 0.58, 0.59, 0.67 })
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(sk.name, cx, sy + 150, 104, "center")
            if sel then
                LobbyUI.icon("check", cx + 70, sy + 36, 34)
            elseif not owned then
                love.graphics.setColor(0, 0, 0, 0.55)
                love.graphics.rectangle("fill", cx, sy + 40, 104, 104, 10)
                LobbyUI.icon("gem", cx + 10, sy + 172, 26)
                love.graphics.setColor(0.71, 0.71, 1.00)
                love.graphics.print(tostring(sk.price), cx + 40, sy + 176)
            else
                love.graphics.setColor(0.63, 0.92, 0.58)
                love.graphics.printf("보유", cx, sy + 176, 104, "center")
            end
        end
    elseif p.sub == "title" then
        local sy = y + 470
        love.graphics.setColor(0.99, 0.91, 0.60)
        love.graphics.print("칭호 선택 (승리하면 해금)", x, sy, 0, 1.2, 1.2)
        for i, tl in ipairs(LobbyUI.TITLES) do
            local cx = x + ((i - 1) % 2) * 292
            local cy = sy + 40 + math.floor((i - 1) / 2) * 62
            local open = winsOf(Account) >= tl.need
            local sel = Account.titleId == tl.id
            love.graphics.setColor(sel and 0.2 or 0.12, sel and 0.4 or 0.16, sel and 0.25 or 0.26)
            love.graphics.rectangle("fill", cx, cy, 280, 52, 10)
            love.graphics.setColor(open and tl.col[1] or 0.5, open and tl.col[2] or 0.5, open and tl.col[3] or 0.55)
            love.graphics.print(tl.name, cx + 14, cy + 15, 0, 1.1, 1.1)
            if sel then LobbyUI.icon("check", cx + 236, cy + 8, 34)
            elseif not open then
                LobbyUI.icon("lock", cx + 180, cy + 10, 30)
                love.graphics.setColor(0.87, 0.86, 0.87)
                love.graphics.print(tl.need .. "승", cx + 214, cy + 16)
            end
        end
    else
        love.graphics.setColor(0.78, 0.80, 0.87)
        love.graphics.printf("연필 버튼을 눌러 닉네임 · 스킨 · 칭호를 바꿀 수 있습니다.", x, y + 480, 580, "center")
    end
    love.graphics.setColor(0.56, 0.60, 0.69)
    love.graphics.printf(LobbyUI.version, P.x, P.y + P.h - 40, P.w - 30, "right")
end

-- v0.21.2 설정 화면 새 디자인: 나무 판 · 금색 손잡이 슬라이더
local SET_TRACK_X, SET_TRACK_W = 170, 330   -- 판 왼쪽(P.x) 기준
local function slider(P, y, v, label)
    LobbyUI.text(label, P.x + 44, y - 14, 120, "left", 1.05, { 1, 0.92, 0.7 })
    local tx, tw = P.x + SET_TRACK_X, SET_TRACK_W
    love.graphics.setColor(0.12, 0.07, 0.09)
    love.graphics.rectangle("fill", tx - 3, y - 3, tw + 6, 22, 11)
    love.graphics.setColor(0.32, 0.19, 0.15)
    love.graphics.rectangle("fill", tx, y, tw, 16, 8)
    love.graphics.setColor(1.00, 0.73, 0.24)
    love.graphics.rectangle("fill", tx, y, tw * v, 16, 8)
    love.graphics.setColor(1, 1, 1, 0.35)
    love.graphics.rectangle("fill", tx + 4, y + 2, math.max(0, tw * v - 8), 5, 3)
    local kx = tx + tw * v
    love.graphics.setColor(0, 0, 0, 0.4); love.graphics.circle("fill", kx + 2, y + 11, 18)
    love.graphics.setColor(0.56, 0.36, 0.16); love.graphics.circle("fill", kx, y + 8, 18)
    love.graphics.setColor(1.00, 0.84, 0.36); love.graphics.circle("fill", kx, y + 8, 14)
    love.graphics.setColor(1, 1, 1, 0.55); love.graphics.circle("fill", kx - 4, y + 3, 5)
    LobbyUI.text(math.floor(v * 100 + 0.5) .. "%", tx + tw + 24, y - 6, 70, "left", 0.95, { 1, 1, 1 })
end

LobbyUI.SET_BTNS = {
    { id = "tutorial", label = "튜토리얼 다시 보기" },   -- v0.21
    { id = "terms",  label = "이용약관" },
    { id = "privacy", label = "개인정보 처리방침" },
    { id = "news",   label = "새로운 소식" },
    { id = "code",   label = "코드 교환" },
    { id = "logout", label = "로그아웃" }
}
local function setBtnRect(i)
    local P = LobbyUI.PP
    return P.x + 20 + ((i - 1) % 2) * 306, P.y + 482 + math.floor((i - 1) / 2) * 76, 294, 62
end
local function setTribeRect(P, i)
    return P.x + SET_TRACK_X + (i - 1) * 84, P.y + 380, 60, 60
end

local function drawSettingsTab(Account, p)
    local P = LobbyUI.PP
    -- 소리
    LobbyUI.panel(P.x + 20, P.y + 108, P.w - 40, 240, "dark")
    LobbyUI.text("소리", P.x + 62, P.y + 134, 200, "left", 1.1, { 1, 0.85, 0.4 })
    slider(P, P.y + 186, Account.sfxVol or 1, "효과음")
    slider(P, P.y + 242, Account.musicVol or 0.7, "음악")
    -- v0.21.2 진동 켜기/끄기
    LobbyUI.text("진동", P.x + 44, P.y + 286, 120, "left", 1.05, { 1, 0.92, 0.7 })
    local vOn = Account.vibrateOn ~= false
    LobbyUI.button(P.x + SET_TRACK_X, P.y + 276, 170, 46, vOn and "켜짐" or "꺼짐", vOn and "green" or "gray", true, 1.0)
    LobbyUI.text("스킬 쓸 때 휴대폰 진동", P.x + SET_TRACK_X + 186, P.y + 286, 250, "left", 0.85, { 0.9, 0.85, 0.75 })
    -- 종족 색
    LobbyUI.panel(P.x + 20, P.y + 354, P.w - 40, 112, "dark")
    LobbyUI.text("종족 색", P.x + 44, P.y + 392, 120, "left", 1.05, { 1, 0.92, 0.7 })
    local t = love.timer.getTime()
    for i, tr in ipairs(LobbyUI.TRIBE) do
        local cx, cy, cw, ch = setTribeRect(P, i)
        local on = (Account.playerColor == tr.id)
        if on then
            love.graphics.setColor(1.00, 0.84, 0.35, 0.35 + 0.2 * math.sin(t * 4))
            love.graphics.circle("fill", cx + cw / 2, cy + ch / 2, cw / 2 + 9)
        end
        love.graphics.setColor(0, 0, 0, 0.45); love.graphics.circle("fill", cx + cw / 2 + 2, cy + ch / 2 + 4, cw / 2)
        love.graphics.setColor(on and 1 or 0.55, on and 0.82 or 0.40, on and 0.30 or 0.18)
        love.graphics.circle("fill", cx + cw / 2, cy + ch / 2, cw / 2)
        love.graphics.setColor(tr.rgb[1], tr.rgb[2], tr.rgb[3])
        love.graphics.circle("fill", cx + cw / 2, cy + ch / 2, cw / 2 - 6)
        love.graphics.setColor(1, 1, 1, 0.35)
        love.graphics.circle("fill", cx + cw / 2 - 9, cy + ch / 2 - 10, 8)
        if on then LobbyUI.icon("check", cx + 12, cy + 11, 36) end
    end
    -- 버튼
    for i, b in ipairs(LobbyUI.SET_BTNS) do
        local bx, by, bw, bh = setBtnRect(i)
        local label = b.label
        if b.id == "logout" then label = Account.loggedIn and "로그아웃 (게스트)" or "로그인 (게스트)" end
        local kind = (b.id == "logout") and "red" or ((b.id == "tutorial") and "green" or "blue")
        LobbyUI.button(bx, by, bw, bh, label, kind, true, 1.0)
    end
    -- 삭제
    local dx, dy = P.x + 20, P.y + 714
    local dl = (p.delStep == 0) and "계정 삭제" or ((p.delStep == 1) and "정말 삭제할까요? (한 번 더)" or "모든 기록이 지워집니다! 마지막 확인")
    LobbyUI.button(dx, dy, P.w - 40, 62, dl, "red", true, 1.0)
    -- UUID + 복사
    LobbyUI.panel(dx, dy + 84, P.w - 40, 120, "dark")
    LobbyUI.text("플레이어 UUID", dx + 20, dy + 98, 300, "left", 0.9, { 0.8, 0.86, 1 })
    love.graphics.setColor(0.09, 0.06, 0.09, 0.9)
    love.graphics.rectangle("fill", dx + 18, dy + 134, 430, 50, 10)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(Account.uuid or "", dx + 26, dy + 148, 414 / 0.85, "left", 0, 0.85, 0.85)
    LobbyUI.button(dx + 460, dy + 132, 120, 54, "복사", "blue", true, 1.0)
    LobbyUI.text(LobbyUI.version, P.x, P.y + P.h - 44, P.w - 30, "right", 0.9, { 1, 0.9, 0.6 })
    -- 새로운 소식 창
    if p.sub == "news" then
        UI.drawPanel(P.x + 40, P.y + 200, P.w - 80, 560, 16, { 0.06, 0.08, 0.14, 0.99 }, { 0.95, 0.78, 0.28, 1 }, 2)
        love.graphics.setColor(0.99, 0.91, 0.60)
        love.graphics.printf("새로운 소식", P.x + 40, P.y + 222, P.w - 80, "center", 0, 1.0, 1.0)
        -- v0.21.4 창에 들어가는 만큼만 (최근 소식 12줄) · 긴 줄은 창 폭에 맞춰 줄임
        local nf = love.graphics.getFont()
        for i, ln in ipairs(LobbyUI.NEWS) do
            if i > 12 then break end
            local isVer = string.sub(ln, 1, 1) == "v"
            love.graphics.setColor(isVer and 1 or 0.88, isVer and 0.85 or 0.92, isVer and 0.4 or 1)
            local ns = math.min(0.9, (P.w - 130) / math.max(1, nf:getWidth(ln)))
            love.graphics.print(ln, P.x + 64, P.y + 266 + (i - 1) * 36, 0, ns, ns)
        end
        love.graphics.setColor(0.72, 0.75, 0.81)
        love.graphics.printf("아무 곳이나 눌러 닫기", P.x + 40, P.y + 720, P.w - 80, "center")
    end
end

function LobbyUI.drawProfilePopup(Account)
    local p = LobbyUI.popup
    if not p then return end
    local P = LobbyUI.PP
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, 0, 720, 1280)
    -- v0.21.2: 다른 화면처럼 나무 판 · 금색/파란 탭 버튼
    LobbyUI.panel(P.x, P.y, P.w, P.h)
    local tabs = { { id = "player", label = "플레이어" }, { id = "settings", label = "설정" } }
    for i, tb in ipairs(tabs) do
        local tx = P.x + 30 + (i - 1) * 230
        local on = p.tab == tb.id
        LobbyUI.button(tx, P.y + 30, 220, 66, tb.label, on and "gold" or "blue", true, 1.2)
    end
    local cx, cy = P.x + P.w - 84, P.y + 26
    LobbyUI.button(cx, cy, 64, 64, "X", "red", true, 1.4)
    if p.tab == "player" then drawPlayerTab(Account, p) else drawSettingsTab(Account, p) end
    if LobbyUI.promptFor ~= "" then
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", P.x, P.y, P.w, P.h, 20)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(LobbyUI.promptFor == "nick" and "닉네임을 입력하세요 (2~12자)" or "쿠폰 코드를 입력하세요", P.x, P.y + 170, P.w, "center")   -- v0.21.4 입력창(화면 30% 높이)에 가려지지 않게 위로
    end
end

local function applyColor(Account, color)
    Account.playerColor = color
    LobbyUI.colorDirty = true
end

local function resetAccount(Account)
    local keep = { uuid = Account.uuid }
    local keys = {}
    for k in pairs(Account) do table.insert(keys, k) end
    for _, k in ipairs(keys) do Account[k] = nil end
    Account.level, Account.exp, Account.maxExp, Account.gold, Account.gems = 1, 0, 100, 600, 20
    Account.stage, Account.maxStage, Account.playerColor = 1, 1, "Blue"
    Account.loggedIn, Account.provider, Account.graphicsQuality, Account.soundEnabled, Account.aiLevel = true, "게스트 계정", "사각화(블록)", true, 1
    Account.uuid = keep.uuid
    LobbyUI.resetDirty = true
end

function LobbyUI.profileClick(Account, x, y)
    local p = LobbyUI.popup
    if not p then return false end
    if LobbyUI.promptFor ~= "" then return true end
    local P = LobbyUI.PP
    if p.sub == "news" then p.sub = nil; return true end
    if inside(x, y, P.x + P.w - 84, P.y + 26, 64, 64) or not inside(x, y, P.x, P.y, P.w, P.h) then
        LobbyUI.popup = nil
        SaveSystem.save(Account)
        SFX.play("click")
        return true
    end
    for i, id in ipairs({ "player", "settings" }) do
        if inside(x, y, P.x + 30 + (i - 1) * 230, P.y + 30, 220, 66) then p.tab = id; p.sub = nil; p.delStep = 0; SFX.play("click"); return true end
    end
    local bx, by = P.x + 30, P.y + 130
    if p.tab == "player" then
        if inside(x, y, bx + 520, by + 4, 40, 40) then
            LobbyUI.promptFor = "nick"
            love.system.textPrompt(Account.nickname, 12)
            return true
        end
        if inside(x, y, bx, by, 160, 160) then p.sub = (p.sub == "skin") and nil or "skin"; SFX.play("click"); return true end
        if inside(x, y, bx + 520, by + 92, 40, 40) or inside(x, y, bx + 176, by + 80, 330, 64) then p.sub = (p.sub == "title") and nil or "title"; SFX.play("click"); return true end
        local sy = by + 470
        if p.sub == "skin" then
            for i, sk in ipairs(LobbyUI.SKINS) do
                local cx = bx + (i - 1) * 116
                if inside(x, y, cx, sy + 40, 104, 160) then
                    if Account.ownedSkins[sk.id] then
                        Account.skinId = sk.id
                        LobbyUI.toast(sk.name .. " 스킨 적용")
                    elseif (Account.gems or 0) >= sk.price then
                        Account.gems = Account.gems - sk.price
                        Account.ownedSkins[sk.id] = true
                        Account.skinId = sk.id
                        LobbyUI.toast(sk.name .. " 스킨 구매! (보석 -" .. sk.price .. ")")
                        SFX.play("coin")
                    else
                        LobbyUI.toast("보석이 부족합니다 (필요 " .. sk.price .. "개)")
                    end
                    SaveSystem.save(Account)
                    return true
                end
            end
        elseif p.sub == "title" then
            for i, tl in ipairs(LobbyUI.TITLES) do
                local cx = bx + ((i - 1) % 2) * 292
                local cy = sy + 40 + math.floor((i - 1) / 2) * 62
                if inside(x, y, cx, cy, 280, 52) then
                    if winsOf(Account) >= tl.need then
                        Account.titleId = tl.id
                        LobbyUI.toast("칭호 변경: " .. tl.name)
                        SaveSystem.save(Account)
                    else
                        LobbyUI.toast(tl.need .. "승을 달성하면 해금됩니다")
                    end
                    return true
                end
            end
        end
        return true
    end
    -- 설정 탭
    for k, key in ipairs({ "sfxVol", "musicVol" }) do
        local sy = P.y + 186 + (k - 1) * 56
        if inside(x, y, P.x + SET_TRACK_X - 20, sy - 20, SET_TRACK_W + 40, 50) then
            local v = math.max(0, math.min(1, (x - (P.x + SET_TRACK_X)) / SET_TRACK_W))
            Account[key] = math.floor(v * 20 + 0.5) / 20
            if key == "sfxVol" then SFX.volume = 0.55 * Account.sfxVol; SFX.play("click") end
            return true
        end
    end
    if inside(x, y, P.x + SET_TRACK_X, P.y + 276, 170, 46) then
        Account.vibrateOn = (Account.vibrateOn == false)
        SFX.play("click")
        if Account.vibrateOn then love.system.vibrate(0.08) end
        return true
    end
    for i, tr in ipairs(LobbyUI.TRIBE) do
        local tx, ty, tw, th = setTribeRect(P, i)
        if inside(x, y, tx, ty, tw, th) then applyColor(Account, tr.id); SFX.play("click"); return true end
    end
    for i, b in ipairs(LobbyUI.SET_BTNS) do
        local rx, ry, rw, rh = setBtnRect(i)
        if inside(x, y, rx, ry, rw, rh) then
            SFX.play("click")
            if b.id == "tutorial" then
                Account.tutDone = false
                Account.tutStep = 1
                LobbyUI.popup = nil
                LobbyUI.toast("튜토리얼을 처음부터 다시 보여 드려요")
            elseif b.id == "lang" then LobbyUI.toast("다른 언어는 준비 중입니다")
            elseif b.id == "terms" or b.id == "privacy" then LobbyUI.toast(b.label .. " — 준비 중입니다")
            elseif b.id == "news" then p.sub = "news"
            elseif b.id == "code" then LobbyUI.promptFor = "code"; love.system.textPrompt("", 16)
            elseif b.id == "logout" then
                Account.loggedIn = not Account.loggedIn
                LobbyUI.toast(Account.loggedIn and "게스트로 로그인했습니다" or "로그아웃했습니다 (게스트)")
            end
            return true
        end
    end
    local dx, dy = P.x + 20, P.y + 714
    if inside(x, y, dx, dy, P.w - 40, 62) then
        p.delStep = p.delStep + 1
        if p.delStep >= 3 then
            resetAccount(Account)
            LobbyUI.popup = nil
            LobbyUI.toast("계정을 초기화했습니다")
        end
        SFX.play("click")
        return true
    end
    if inside(x, y, dx + 460, dy + 132, 120, 54) then
        love.system.setClipboardText(Account.uuid or "")
        LobbyUI.toast("UUID를 복사했습니다")
        return true
    end
    return true
end

function LobbyUI.update(dt, Account)
    if LobbyUI.toastT > 0 then LobbyUI.toastT = LobbyUI.toastT - dt end
    if LobbyUI.promptFor ~= "" then
        local st = love.system.textPromptState()
        if st ~= 0 then
            local what = LobbyUI.promptFor
            LobbyUI.promptFor = ""
            if st == 1 then
                local s = love.system.textPromptResult()
                if what == "nick" then
                    local n = love.system.charLen(s)   -- v0.21.4 한글도 글자 수로 (예전엔 바이트 수라 한글 5자부터 거부)
                    if n < 2 or n > 12 then
                        LobbyUI.toast("닉네임은 2~12자여야 합니다")
                    else
                        Account.nickname = s
                        LobbyUI.toast("닉네임 변경: " .. s)
                        SaveSystem.save(Account)
                    end
                else
                    local key = string.upper(s)
                    local c = LobbyUI.CODES[key]
                    if not c then
                        LobbyUI.toast("올바르지 않은 코드입니다")
                    elseif Account.redeemedCodes[key] then
                        LobbyUI.toast("이미 사용한 코드입니다")
                    else
                        Account.redeemedCodes[key] = true
                        Account.gold = (Account.gold or 0) + c.gold
                        Account.gems = (Account.gems or 0) + c.gems
                        LobbyUI.toast("코드 교환 완료: " .. c.label)
                        SFX.play("coin")
                        SaveSystem.save(Account)
                    end
                end
            end
        end
    end
    if LobbyUI.result then LobbyUI.result.t = LobbyUI.result.t + dt end
end

function LobbyUI.drawToast(W, H)
    if LobbyUI.toastT <= 0 then return end
    local a = math.min(1, LobbyUI.toastT * 2)
    local w = 560
    love.graphics.setColor(0.08, 0.10, 0.18, 0.92 * a)
    love.graphics.rectangle("fill", (W - w) / 2, H * 0.42, w, 56, 14)
    love.graphics.setColor(1.00, 0.84, 0.36, a)
    love.graphics.rectangle("line", (W - w) / 2, H * 0.42, w, 56, 14)
    love.graphics.setColor(1, 1, 1, a)
    love.graphics.printf(LobbyUI.toastMsg, (W - w) / 2 + 10, H * 0.42 + 17, w - 20, "center")
end

-- ───────── 전투 결과 처리 · 결과 화면 ─────────
-- 승리: 🏅 +10~20 · 랭크 🏆 +1 · 승리 팩 (유닛 카드 2종 + 골드 주머니)
-- 패배: 🏅 -3~-8 · 패배 팩 (유닛 카드 소량 + 골드)
function LobbyUI.applyMatchResult(Account, win, strong, gold)
    LobbyUI.init(Account)
    local res = { win = win, gold = gold or 0, cards = {}, vpDelta = 0, rankDelta = 0, chest = false }
    if win then
        res.vpDelta = math.random(10, 20) + (strong and 4 or 0)
        res.rankDelta = 1
        Account.rankScore = (Account.rankScore or 0) + 1
        Account.rankBest = math.max(Account.rankBest or 0, Account.rankScore)
        res.chest = LobbyUI.addChestWin(Account)
    else
        res.vpDelta = -math.random(3, 8)
    end
    local before = Account.vp or 0
    Account.vp = math.max(0, before + res.vpDelta)
    res.vpDelta = Account.vp - before
    Account.vpBest = math.max(Account.vpBest or 0, Account.vp)
    res.vpAfter = Account.vp
    -- 유닛 카드 2종
    local defs = HeroInv.UNIT_DEFS
    local i1 = math.random(1, #defs)
    local i2 = math.random(1, #defs - 1)
    if i2 >= i1 then i2 = i2 + 1 end
    for _, idx in ipairs({ i1, i2 }) do
        local ud = defs[idx]
        local n = win and math.random(3, 6) or math.random(1, 2)
        local prog = Account.unitProgress[ud.id]
        prog.cards = prog.cards + n
        Account.cardsCollected = (Account.cardsCollected or 0) + n
        local need = HeroInv.getUnitLevelUpCost(prog)
        table.insert(res.cards, { id = ud.id, name = ud.name, n = n, cards = prog.cards, need = need, level = prog.level, color = ud.color })
    end
    return res
end

function LobbyUI.openResult(res, oppName)
    LobbyUI.result = { res = res, t = 0, claimed = false, claimT = 0, opp = oppName or "" }
end

local function laurel(cx, cy, r, col)
    love.graphics.setColor(col[1], col[2], col[3])
    for side = -1, 1, 2 do
        for k = 0, 6 do
            local ang = math.pi / 2 + side * (0.35 + k * 0.36)
            local lx, ly = cx + math.cos(ang) * r, cy + math.sin(ang) * r * 0.92
            love.graphics.push()
            love.graphics.translate(lx, ly)
            love.graphics.rotate(ang + side * 0.9)
            love.graphics.ellipse("fill", 0, 0, 16, 7)
            love.graphics.pop()
        end
    end
end

local function drawUnitMini(unitId, cx, cy, color)
    local set = TeamArt.get(color or "Blue")
    if not set then return end
    local kind = TeamArt.unitKind(unitId)
    local u = set.units[kind]
    local anim = u and (u.idle or u.run)
    if anim then
        love.graphics.setColor(1, 1, 1)
        TeamArt.drawAnim(anim, cx, cy, 1, TeamArt.kindScale(kind) * 0.9, love.timer.getTime(), 8)
    end
end

-- 결과 화면 버튼 위치 (v0.25 세로 720x1280)
LobbyUI.RES_CLAIM = { x = 190, y = 1120, w = 340, h = 84 }
LobbyUI.RES_CONT = { x = 240, y = 1126, w = 240, h = 70 }

function LobbyUI.drawResult(Account)
    local R = LobbyUI.result
    if not R then return end
    local res = R.res
    local W, H = 720, 1280   -- v0.25 세로 전투 결과 화면
    local win = res.win
    local t = R.t
    -- 배경 (v0.27.0 공통 팔레트: 승리 = 브랜드 남색 panel_1 #24397a → panel_0 #14214a / 패배 = 빨강 red_0 계열)
    for i = 0, 31 do
        local k = i / 31
        if win then love.graphics.setColor(0.14 - k * 0.06, 0.22 - k * 0.09, 0.48 - k * 0.19, 0.97)
        else love.graphics.setColor(0.66 - k * 0.26, 0.16 - k * 0.06, 0.18 - k * 0.06, 0.97) end
        love.graphics.rectangle("fill", 0, i * 40, W, 41)
    end
    -- 빛줄기
    love.graphics.setColor(1, 1, 1, 0.05)
    for k = 0, 11 do
        local a = t * 0.2 + k * math.pi / 6
        love.graphics.polygon("fill", W / 2, 200, W / 2 + math.cos(a) * 1300, 200 + math.sin(a) * 1300, W / 2 + math.cos(a + 0.18) * 1300, 200 + math.sin(a + 0.18) * 1300)
    end
    -- 상단 자원 바
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.rectangle("fill", 0, 0, W, 56)
    love.graphics.setColor(1, 1, 1)
    if UISkin.ready then UISkin.icon("gold", 24, 10, 36) end
    love.graphics.setColor(1.00, 0.88, 0.39)
    love.graphics.print(tostring(Account.gold or 0), 66, 18, 0, 1.1, 1.1)
    LobbyUI.icon("gem", 220, 12, 32)
    love.graphics.setColor(0.71, 0.71, 1.00)
    love.graphics.print(tostring(Account.gems or 0), 258, 18, 0, 1.1, 1.1)
    LobbyUI.icon("medal", W - 300 + 20, 10, 36)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(tostring(Account.vp or 0), W - 258 + 20, 18, 0, 1.1, 1.1)
    LobbyUI.icon("trophy", W - 160 + 20, 10, 36)
    love.graphics.print(tostring(Account.rankScore or 0), W - 118 + 20, 18, 0, 1.1, 1.1)
    -- 큰 제목
    local pop = math.min(1, t * 3)
    local sc = 3.4 * (0.6 + 0.4 * pop) + 0.15 * math.max(0, 1 - math.abs(t * 3 - 1))
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.printf(win and "승리" or "패배", 0 + 4, 100 + 5, W / sc, "center", 0, sc, sc)
    love.graphics.setColor(win and 1 or 1, win and 0.88 or 0.55, win and 0.3 or 0.5)
    love.graphics.printf(win and "승리" or "패배", 0, 100, W / sc, "center", 0, sc, sc)
    if R.opp ~= "" then
        love.graphics.setColor(0.92, 0.90, 0.93, 0.8)
        love.graphics.printf("VS " .. R.opp, 40, 232, (W - 80) / 1.0, "center", 0, 1.0, 1.0)   -- v0.25 세로: 제목 아래 가운데
    end
    -- 월계관 + 🏅 변화
    local cx, cy = W / 2, 370
    laurel(cx, cy, 70, win and { 0.95, 0.78, 0.25 } or { 0.6, 0.55, 0.5 })
    LobbyUI.icon("medal", cx - 40, cy - 52, 80)
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", cx - 70, cy + 72, 140, 46, 14)
    love.graphics.setColor(res.vpDelta >= 0 and 0.5 or 1, res.vpDelta >= 0 and 1 or 0.45, res.vpDelta >= 0 and 0.6 or 0.45)
    love.graphics.printf((res.vpDelta >= 0 and "+" or "") .. res.vpDelta, cx - 70, cy + 76, 140 / 1.6, "center", 0, 1.6, 1.6)
    love.graphics.setColor(1, 1, 1, 0.85)
    love.graphics.printf("승리 포인트 " .. (res.vpAfter or 0), cx - 120, cy + 126, 240, "center")
    -- 골드 · 랭크
    love.graphics.setColor(1, 1, 1)
    if UISkin.ready then UISkin.icon("gold", cx - 120, cy + 160, 40) end
    love.graphics.setColor(1.00, 0.88, 0.39)
    love.graphics.print("+" .. res.gold, cx - 74, cy + 168, 0, 1.2, 1.2)
    if win then
        LobbyUI.icon("trophy", cx + 30, cy + 158, 40)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("+" .. res.rankDelta, cx + 76, cy + 168, 0, 1.2, 1.2)
    end
    -- 승리 팩 / 패배 팩
    local px, py, pw, ph = 40, 640, 640, 420   -- v0.25 세로: 아래쪽 넓은 칸
    UI.drawPanel(px, py, pw, ph, 18, { 0.08, 0.06, 0.14, 0.85 }, win and { 0.85, 0.65, 1.0, 0.9 } or { 1.0, 0.5, 0.5, 0.9 }, 2)
    love.graphics.setColor(1.00, 0.92, 0.62)
    love.graphics.printf(win and "승리 팩" or "패배 팩", px, py + 18, pw / 1.3, "center", 0, 1.3, 1.3)
    local items = {}
    for _, c in ipairs(res.cards) do table.insert(items, c) end
    for i, c in ipairs(items) do
        local delay = 0.4 + i * 0.25
        local a = math.max(0, math.min(1, (t - delay) * 3))
        local ix, iy = px + 30 + (i - 1) * 200, py + 70
        love.graphics.setColor(c.color[1] * 0.5, c.color[2] * 0.5, c.color[3] * 0.5, 0.95 * a)
        love.graphics.rectangle("fill", ix, iy + (1 - a) * 30, 180, 230, 14)
        love.graphics.setColor(c.color[1], c.color[2], c.color[3], a)
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", ix, iy + (1 - a) * 30, 180, 230, 14)
        love.graphics.setLineWidth(1)
        if a > 0.5 then drawUnitMini(c.id, ix + 90, iy + 140, Account.playerColor) end
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.printf("Lv." .. c.level, ix + 8, iy + 8, 80, "left")
        love.graphics.setColor(0.61, 0.93, 0.46, a)
        love.graphics.printf("+" .. c.n, ix + 90, iy + 6, 80 / 1.3, "right", 0, 1.3, 1.3)
        love.graphics.setColor(0.08, 0.09, 0.17, a)
        love.graphics.rectangle("fill", ix + 10, iy + 196, 160, 22, 8)
        love.graphics.setColor(0.42, 0.77, 0.95, a)
        love.graphics.rectangle("fill", ix + 10, iy + 196, 160 * math.min(1, c.cards / math.max(1, c.need)), 22, 8)
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.printf(c.cards .. "/" .. c.need, ix + 10, iy + 199, 160, "center")
        love.graphics.printf(c.name, ix, iy + 238, 180 / 0.85, "center", 0, 0.85, 0.85)
    end
    -- 골드 주머니
    local ga = math.max(0, math.min(1, (t - 1.0) * 3))
    local gx, gy = px + 450, py + 90
    LobbyUI.icon("bag", gx + 10, gy + (1 - ga) * 30, 140, ga)
    love.graphics.setColor(1.00, 0.88, 0.39, ga)
    love.graphics.printf("+" .. res.gold, gx, gy + 150, 160 / 1.3, "center", 0, 1.3, 1.3)
    if res.chest then
        love.graphics.setColor(1.00, 0.84, 0.37, ga)
        love.graphics.printf("보물 상자 +1", gx - 20, gy + 196, 200, "center")
    end
    if res.building then
        love.graphics.setColor(0.62, 0.88, 0.96, ga)
        love.graphics.printf(res.building.name .. " 카드 +" .. res.building.n, gx - 30, gy + 222, 220, "center")
    end
    -- 버튼: 받기 → 계속
    if not R.claimed then
        local b = LobbyUI.RES_CLAIM
        local p = 0.5 + 0.5 * math.sin(t * 4)
        love.graphics.setColor(0.64, 0.41, 0.92, 0.25 + 0.2 * p)
        love.graphics.rectangle("fill", b.x - 10, b.y - 10, b.w + 20, b.h + 20, 24)
        love.graphics.setColor(0.13, 0.16, 0.42)
        love.graphics.rectangle("fill", b.x, b.y + 6, b.w, b.h, 18)
        love.graphics.setColor(0.57, 0.34, 0.85)
        love.graphics.rectangle("fill", b.x, b.y, b.w, b.h, 18)
        love.graphics.setColor(0.79, 0.57, 1.00)
        love.graphics.rectangle("fill", b.x + 8, b.y + 6, b.w - 16, 14, 8)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("받기", b.x, b.y + 22, b.w / 1.8, "center", 0, 1.8, 1.8)
    else
        local b = LobbyUI.RES_CONT
        UI.drawButton(b.x, b.y, b.w, b.h, "계속", { 0.25, 0.43, 0.85 }, { 1, 1, 1 }, UI.isHovered(b.x, b.y, b.w, b.h, false), false, 14, 1.4)
        -- 받은 보상이 위로 날아가는 연출
        local k = math.min(1, R.claimT * 2)
        if k < 1 then
            for i = 1, 8 do
                local sx, sy = px + 530 + math.cos(i) * 60, py + 170 + math.sin(i * 2) * 40
                local ex, ey = 66, 28
                love.graphics.setColor(1.00, 0.84, 0.35, 1 - k)
                love.graphics.circle("fill", sx + (ex - sx) * k, sy + (ey - sy) * k, 10)
            end
        end
    end
end

function LobbyUI.resultClick(x, y)
    local R = LobbyUI.result
    if not R then return nil end
    if R.t < 0.6 then return "wait" end
    if not R.claimed then
        local b = LobbyUI.RES_CLAIM
        if inside(x, y, b.x, b.y, b.w, b.h) then
            R.claimed = true
            R.claimT = 0
            SFX.play("coin")
        end
        return "wait"
    end
    local b = LobbyUI.RES_CONT
    if inside(x, y, b.x, b.y, b.w, b.h) then
        LobbyUI.result = nil
        return "continue"
    end
    return "wait"
end

function LobbyUI.updateResult(dt)
    if LobbyUI.result and LobbyUI.result.claimed then LobbyUI.result.claimT = LobbyUI.result.claimT + dt end
end

-- ───────── v0.17 로비 공통 UI (군대 화면과 같은 나무·금테 스타일) ─────────
-- 상점·영웅·퀘스트·랭킹 화면이 함께 씀
LobbyUI.SCREEN_TOP = 176
LobbyUI.kitImg = nil
function LobbyUI.kit()
    if not LobbyUI.kitImg then
        LobbyUI.kitImg = { panel = img("art/ui/army_panel.png"), card = img("art/ui/army_card.png"), icons = {} }
        for _, n in ipairs({ "gold_pack", "hero_cards", "unit_kit", "pet_food", "chest", "epic_gear", "pet_egg", "gems",
                             "medal1", "medal2", "medal3", "trophy" }) do
            LobbyUI.kitImg.icons[n] = img("art/ui/shop_" .. n .. ".png")
        end
        if LobbyUI.kitImg.panel then LobbyUI.kitImg.panel:setFilter("linear", "linear") end
        if LobbyUI.kitImg.card then LobbyUI.kitImg.card:setFilter("linear", "linear") end
        for _, im in pairs(LobbyUI.kitImg.icons) do im:setFilter("linear", "linear") end
    end
    return LobbyUI.kitImg
end

local frameQuads = {}
function LobbyUI.frame(im, x, y, w, h, cs, d)
    if not im then return false end
    local iw, ih = im:getDimensions()
    local c = math.floor(math.min(iw, ih) * cs)
    d = math.min(d, w / 2, h / 2)
    local k = d / c
    local mw, mh = iw - c * 2, ih - c * 2
    local sxm, sym = (w - d * 2) / mw, (h - d * 2) / mh
    local key = tostring(iw) .. "x" .. tostring(ih) .. ":" .. c
    if not frameQuads[key] then
        local t = {}
        local xs = { { 0, c }, { c, mw }, { iw - c, c } }
        local ys = { { 0, c }, { c, mh }, { ih - c, c } }
        for r = 1, 3 do
            t[r] = {}
            for cc = 1, 3 do t[r][cc] = love.graphics.newQuad(xs[cc][1], ys[r][1], xs[cc][2], ys[r][2], iw, ih) end
        end
        frameQuads[key] = t
    end
    local t = frameQuads[key]
    local dx = { x, x + d, x + w - d }
    local dy = { y, y + d, y + h - d }
    local scx = { k, sxm, k }
    local scy = { k, sym, k }
    for r = 1, 3 do
        for cc = 1, 3 do love.graphics.draw(im, t[r][cc], dx[cc], dy[r], 0, scx[cc], scy[r]) end
    end
    return true
end

function LobbyUI.text(txt, x, y, w, align, sc, col)
    sc = sc or 1
    love.graphics.setColor(0, 0, 0, 0.75)
    love.graphics.printf(txt, x + 2, y + 2, w / sc, align or "left", 0, sc, sc)
    love.graphics.setColor(col and col[1] or 1, col and col[2] or 1, col and col[3] or 1, col and col[4] or 1)
    love.graphics.printf(txt, x, y, w / sc, align or "left", 0, sc, sc)
end

-- 나무 패널 (tone: "wood" 기본 · "dark" 어둡게 · "hi" 강조)
function LobbyUI.panel(x, y, w, h, tone)
    local K = LobbyUI.kit()
    love.graphics.setColor(0, 0, 0, 0.4)
    love.graphics.rectangle("fill", x + 3, y + 7, w, h, 18)
    if tone == "dark" then love.graphics.setColor(0.71, 0.69, 0.77)
    elseif tone == "hi" then love.graphics.setColor(1.00, 1.00, 0.89)
    else love.graphics.setColor(1, 1, 1) end
    local d = math.min(46, h * 0.32)
    if w < 420 or h < 200 then d = math.min(d, 26) end   -- 작은 패널은 테두리를 얇게 (안쪽 글씨가 가리지 않게)
    if not LobbyUI.frame(K.panel, x, y, w, h, 0.22, d) then
        love.graphics.setColor(0.31, 0.19, 0.14); love.graphics.rectangle("fill", x, y, w, h, 14)
        love.graphics.setColor(0.95, 0.79, 0.31); love.graphics.setLineWidth(3); love.graphics.rectangle("line", x, y, w, h, 14); love.graphics.setLineWidth(1)
    end
end

-- 입체 버튼 (kind: gold · green · blue · purple · gray · red)
LobbyUI.BTN = { gold = { 1.00, 0.74, 0.25 }, green = { 0.44, 0.76, 0.31 }, gray = { 0.54, 0.56, 0.61 },
                blue = { 0.31, 0.58, 0.96 }, purple = { 0.68, 0.45, 0.95 }, red = { 0.90, 0.30, 0.25 } }
function LobbyUI.button(x, y, w, h, label, kind, enabled, sc)
    local c = LobbyUI.BTN[kind] or LobbyUI.BTN.gold
    if enabled == false then c = { c[1] * 0.55, c[2] * 0.55, c[3] * 0.55 } end
    local hov = enabled ~= false and UI.isHovered(x, y, w, h, true)
    local oy = (hov and love.mouse.isDown(1)) and 3 or 0
    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x + 2, y + 6, w, h, 14)
    love.graphics.setColor(c[1] * 0.6, c[2] * 0.6, c[3] * 0.6)
    love.graphics.rectangle("fill", x, y + oy, w, h, 14)
    love.graphics.setColor(c[1], c[2], c[3])
    love.graphics.rectangle("fill", x + 3, y + 3 + oy, w - 6, h - 9, 12)
    love.graphics.setColor(1, 1, 1, hov and 0.38 or 0.28)
    love.graphics.rectangle("fill", x + 8, y + 6 + oy, w - 16, (h - 12) * 0.38, 8)
    love.graphics.setColor(0.27, 0.15, 0.11, 0.9)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y + oy, w, h, 14)
    love.graphics.setLineWidth(1)
    local fh = love.graphics.getFont():getHeight()
    sc = sc or 1.2
    local lines = 1
    local nl = string.find(label, "\n", 1, true)
    if nl then lines = 2 end
    LobbyUI.text(label, x, y + oy + h / 2 - fh * sc * lines / 2 - 2, w, "center", sc, (enabled == false) and { 0.85, 0.85, 0.85 } or { 1, 1, 1 })
end

function LobbyUI.bar(x, y, w, h, ratio, col)
    love.graphics.setColor(0.08, 0.09, 0.17, 0.95)
    love.graphics.rectangle("fill", x, y, w, h, h / 2)
    local r = math.max(0, math.min(1, ratio))
    if r > 0 then
        love.graphics.setColor(col[1], col[2], col[3])
        love.graphics.rectangle("fill", x + 2, y + 2, math.max(h - 4, (w - 4) * r), h - 4, (h - 4) / 2)
        love.graphics.setColor(1, 1, 1, 0.25)
        love.graphics.rectangle("fill", x + 4, y + 3, math.max(0, (w - 8) * r), (h - 4) * 0.35, 3)
    end
end

-- 화면 바탕 (어두운 보랏빛 + 비스듬한 무늬)
function LobbyUI.drawScreenBg()
    love.graphics.clear(0.14, 0.11, 0.20)
    for i = 0, 15 do
        love.graphics.setColor(0.16 + i * 0.003, 0.13 + i * 0.003, 0.24 + i * 0.002, 1)
        love.graphics.rectangle("fill", 0, i * 80, 720, 81)
    end
    love.graphics.setColor(1, 1, 1, 0.035)
    for i = -6, 18 do
        love.graphics.polygon("fill", i * 90, 0, i * 90 + 40, 0, i * 90 - 600, 1280, i * 90 - 640, 1280)
    end
end

local function shortNum(n)
    n = n or 0
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end   -- v0.21: 백만 이상은 M
    if n >= 10000 then return string.format("%.1fk", n / 1000) end
    if n >= 1000 then return string.format("%.2fk", n / 1000) end
    return tostring(math.floor(n))
end

-- 위: 나무 바 + 레벨 배지 + 골드·보석 캡슐, 그 아래 탭/제목 띠
function LobbyUI.drawTopBar(Account)
    local U = LobbyUI.ui or {}
    love.graphics.setColor(0.11, 0.11, 0.19, 0.96)
    love.graphics.rectangle("fill", 0, 96, 720, LobbyUI.SCREEN_TOP - 96)
    love.graphics.setColor(0.99, 0.81, 0.34, 0.5)
    love.graphics.rectangle("fill", 0, LobbyUI.SCREEN_TOP - 4, 720, 4)
    love.graphics.setColor(1, 1, 1)
    if U.barTop then
        love.graphics.draw(U.barTop, 0, -4, 0, 720 / U.barTop:getWidth(), 104 / U.barTop:getHeight())
    end
    local fh = love.graphics.getFont():getHeight()
    if U.level then
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(U.level, 12, 14, 0, 66 / U.level:getWidth(), 66 / U.level:getHeight())
    end
    LobbyUI.text(tostring(Account.level or 1), 12, 14 + 33 - fh * 1.2 / 2, 66, "center", 1.2)
    local function pill(px, icon, txt, col)
        local w, h = 228, 62
        love.graphics.setColor(1, 1, 1)
        if U.pill then love.graphics.draw(U.pill, px, 16, 0, w / U.pill:getWidth(), h / U.pill:getHeight()) end
        if icon then love.graphics.draw(icon, px - 2, 12, 0, 70 / icon:getWidth(), 70 / icon:getHeight()) end
        LobbyUI.text(txt, px + w * 0.22, 16 + h / 2 - fh * 1.15 / 2, w * 0.58, "center", 1.15, col)
    end
    pill(150, U.gold, shortNum(Account.gold or 0), { 1.00, 0.88, 0.39 })
    pill(440, U.gem, shortNum(Account.gems or 0), { 0.92, 0.78, 1.0 })
end

-- 탭 줄 (y 104~166). tabs = { {id, label}, ... } → 눌린 탭 id
local function tabRect(n, i)
    local gap = 12
    local w = math.min(290, (680 - (n - 1) * gap) / n)
    local x0 = 360 - (n * w + (n - 1) * gap) / 2
    return x0 + (i - 1) * (w + gap), 104, w, 62
end
function LobbyUI.drawTabs(tabs, active)
    for i, tb in ipairs(tabs) do
        local x, y, w, h = tabRect(#tabs, i)
        local on = (tb.id == active)
        -- v0.24.0 탭 4개면 글씨가 칸을 넘지 않게 줄임
        local tsc = (#tabs >= 3) and 1.15 or 1.35
        local lw = love.graphics.getFont():getWidth(tb.label)
        if lw * tsc > w - 16 then tsc = (w - 16) / math.max(1, lw) end
        LobbyUI.button(x, y, w, h, tb.label, on and "gold" or "blue", true, tsc)
        if not on then
            love.graphics.setColor(0, 0, 0, 0.25)
            love.graphics.rectangle("fill", x, y, w, h, 14)
        end
    end
end
function LobbyUI.tabHit(tabs, x, y)
    for i, tb in ipairs(tabs) do
        local tx, ty, tw, th = tabRect(#tabs, i)
        if x >= tx and x <= tx + tw and y >= ty and y <= ty + th then return tb.id end
    end
    return nil
end
-- 탭 없는 화면의 제목 리본
function LobbyUI.drawTitle(txt)
    if UISkin.ready then
        love.graphics.setColor(1, 1, 1)
        UISkin.ribbon(160, 100, 400, 70, 3)
    end
    local fh = love.graphics.getFont():getHeight()
    LobbyUI.text(txt, 160, 135 - fh * 1.45 / 2 - 4, 400, "center", 1.45)
end

return LobbyUI
