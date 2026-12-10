extends Node
## lobby_ui.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var loaded
var ic
var ui
var NAV_Y
var NAV_HIT
var avatars
var popup
var viewTier
var result
var toastMsg
var toastT
var promptFor
var gaugeFx
var version
var colorDirty
var resetDirty
var chestImg
var chestOpenImg
var SKINS
var TITLES
var COLOR_ROW
var AV_BOX
var KING_BOX
var AV_BOXMAP
var AV_IDX
var KING_SKIN
var FACE_IDS
var TRIBE
var CODES
var NEWS
var SPLASH_VIDEO_LEN
var INTRO_VIDEO
var INTRO_LEN
var INTRO_FADE
var splashT
var splashEnd
var splashLen
var splashStart
var loadVideo
var isIntro
var introStarted
var introLenFixed
var splashSkipped
var INTRO_LOGO_T
var introLogoImg
var introLogoAt
var introLogoLast
var heroFaceCache
var gaugeRect
var CHEST_WINS
var NAV
var PP
var SET_TRACK_X
var SET_TRACK_W
var SET_BTNS
var RES_CLAIM
var RES_CONT
var SCREEN_TOP
var kitImg
var frameQuads
var BTN
var logoImg


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	loaded = false
	ic = {}
	ui = {"nav": {}}
	NAV_Y = 1167
	NAV_HIT = 1132
	avatars = {}
	popup = null
	viewTier = 0
	result = null
	toastMsg = ""
	toastT = 0
	promptFor = ""
	gaugeFx = 0
	version = "v0.30.0"
	colorDirty = false
	resetDirty = false
	chestImg = null
	chestOpenImg = null
	SKINS = {1: {"id": "king", "name": "영웅", "col": 0, "price": 0}, 2: {"id": "knight", "name": "기사", "col": 1, "price": 0}, 3: {"id": "guard", "name": "경비병", "col": 2, "price": 30}, 4: {"id": "lancer", "name": "창기병", "col": 3, "price": 50}, 5: {"id": "monk", "name": "수도승", "col": 4, "price": 80}}
	TITLES = {1: {"id": "t1", "name": "신병", "need": 0, "col": {1: 0.81, 2: 0.84, 3: 0.88}}, 2: {"id": "t2", "name": "견습 기사", "need": 3, "col": {1: 0.57, 2: 0.85, 3: 0.94}}, 3: {"id": "t3", "name": "용맹한 전사", "need": 10, "col": {1: 0.63, 2: 0.93, 3: 0.49}}, 4: {"id": "t4", "name": "요새의 수호자", "need": 25, "col": {1: 0.98, 2: 0.81, 3: 0.33}}, 5: {"id": "t5", "name": "전장의 군주", "need": 50, "col": {1: 0.98, 2: 0.52, 3: 0.4}}, 6: {"id": "t6", "name": "전설의 영웅", "need": 100, "col": {1: 0.83, 2: 0.59, 3: 1.0}}}
	COLOR_ROW = {"Blue": 1, "Red": 2, "Yellow": 3, "Purple": 4, "Black": 5}
	AV_BOX = {1: {1: 22, 2: 31, 3: 219, 4: 213}, 2: {1: 52, 2: 58, 3: 201, 4: 187}, 3: {1: 64, 2: 29, 3: 204, 4: 189}, 4: {1: 57, 2: 44, 3: 201, 4: 199}, 5: {1: 56, 2: 47, 3: 212, 4: 191}, 6: {1: 22, 2: 31, 3: 219, 4: 213}, 7: {1: 52, 2: 58, 3: 201, 4: 187}, 8: {1: 64, 2: 29, 3: 204, 4: 189}, 9: {1: 57, 2: 44, 3: 201, 4: 199}, 10: {1: 56, 2: 47, 3: 212, 4: 191}, 11: {1: 22, 2: 31, 3: 219, 4: 213}, 12: {1: 52, 2: 58, 3: 201, 4: 187}, 13: {1: 64, 2: 29, 3: 204, 4: 189}, 14: {1: 57, 2: 44, 3: 201, 4: 199}, 15: {1: 56, 2: 47, 3: 212, 4: 191}, 16: {1: 22, 2: 31, 3: 219, 4: 213}, 17: {1: 52, 2: 58, 3: 201, 4: 187}, 18: {1: 64, 2: 29, 3: 204, 4: 189}, 19: {1: 57, 2: 44, 3: 201, 4: 199}, 20: {1: 56, 2: 47, 3: 212, 4: 191}, 21: {1: 22, 2: 31, 3: 219, 4: 213}, 22: {1: 52, 2: 58, 3: 201, 4: 187}, 23: {1: 64, 2: 29, 3: 204, 4: 189}, 24: {1: 57, 2: 44, 3: 201, 4: 199}, 25: {1: 56, 2: 47, 3: 212, 4: 191}}
	KING_BOX = {1: {1: 45, 2: 42, 3: 217, 4: 202}, 2: {1: 45, 2: 42, 3: 217, 4: 202}, 3: {1: 45, 2: 42, 3: 217, 4: 202}, 4: {1: 45, 2: 42, 3: 217, 4: 202}, 5: {1: 45, 2: 42, 3: 217, 4: 202}}
	AV_BOXMAP = {}
	AV_IDX = {}
	for i in range(1, int(25) + 1):
		AV_IDX[L.k(("av" + L.tostring(i)))] = i
	KING_SKIN = {"kingBlue": "Blue", "kingRed": "Red", "kingYellow": "Yellow", "kingPurple": "Purple", "kingBlack": "Black"}
	FACE_IDS = {1: "kingBlue", 2: "kingRed", 3: "kingYellow", 4: "kingPurple", 5: "kingBlack"}
	for i_2 in range(1, int(25) + 1):
		L.tinsert(FACE_IDS, ("av" + L.tostring(i_2)))
	TRIBE = {1: {"id": "Blue", "rgb": {1: 0.28, 2: 0.56, 3: 0.95}}, 2: {"id": "Red", "rgb": {1: 0.9, 2: 0.29, 3: 0.25}}, 3: {"id": "Yellow", "rgb": {1: 0.98, 2: 0.81, 3: 0.31}}, 4: {"id": "Purple", "rgb": {1: 0.61, 2: 0.38, 3: 0.88}}, 5: {"id": "Black", "rgb": {1: 0.3, 2: 0.32, 3: 0.39}}}
	CODES = {"REALM2026": {"gold": 500, "gems": 10, "label": "500 골드 · 보석 10개"}, "BLITZ": {"gold": 300, "gems": 0, "label": "300 골드"}}
	NEWS = {1: "v0.30.0", 2: "· 카드 대전: 처음부터 캐슬 + 방어 타워 2개, 덱 순서대로 손패 4장 · 마나로 카드 놓기", 3: "· 건물도 카드: 놓으면 5초 동안 병사 3명을 천천히 내보내고 사라짐 · 경기 2분", 4: "", 5: "v0.29.2", 6: "· 덱 화면: 카드 비용 · 평균 비용 · [정보][제거][사용] · 카드 컬렉션(발견함/미발견)", 7: "", 8: "v0.29.1", 9: "· 전투 맵이 화면에 꽉 차게 (전장 길이를 줄이고 맵 10종 새로 그림)", 10: "", 11: "v0.29.0", 12: "· 컬렉션 화면: [덱] 카드 8장 + 캐슬·방어 타워 / [컬렉션] 모든 유닛 + 영웅", 13: "", 14: "v0.28.0", 15: "· 새 세로 맵 10종 (가운데 강 + 다리) · 보통 6 · 어려움 4", 16: "", 17: "v0.27.1", 18: "· 아래 메뉴: 군대 → 컬렉션 · 랭킹 → 소셜, 이름은 누른 칸만 보이게", 19: "", 20: "v0.27.0", 21: "· 게임 전체 색감 통일 (그림 1,261장 · 영상 · 화면 색)", 22: "", 23: "v0.26.0", 24: "· 게임 시작 때 별 스튜디오(BYEOL STUDIO) 로고 영상 · 소리", 25: "", 26: "v0.25.0", 27: "· 전투 화면도 세로로! (아군 아래 · 적군 위)", 28: "· 전투 화면 버튼 · 카드 · 결과 화면 세로 배치", 29: "", 30: "v0.24.5", 31: "· 영웅 6명 스킬 이펙트 · 스킬 아이콘 새로", 32: "", 33: "v0.24.4", 34: "· 오프닝 영상: 맨 앞 칼·도끼 장면 삭제 (16초)", 35: "", 36: "v0.24.3", 37: "· 오프닝 영상 배경음악을 웅장한 곡(Epic Journey)으로", 38: "", 39: "v0.24.2", 40: "· 오프닝 영상 끝에 RealmBlitz 로고 등장", 41: "", 42: "v0.24.1", 43: "· 오프닝 영상 새로 (19초 · 결연한 음악과 전투 소리)", 44: "", 45: "v0.24.0", 46: "· 영웅 전용 유닛 12종 · 대장간 탭 (부적 강화·합성 · 펫 승급)", 47: "· 새 오프닝 영상 · 전투 음악 4곡 · 자연스러운 효과음 · 치명타 연출", 48: "", 49: "v0.23.3", 50: "· 영웅이 스킬을 스스로 사용 · 외침 연출", 51: "· 영웅 동작 새로 · 캐슬 일꾼 표시 · 렉 줄임", 52: "", 53: "v0.23.2", 54: "· 영웅 오라 이펙트 · 네크로맨서 소환 마법진", 55: "· 유닛 겹침 줄임", 56: "", 57: "v0.23.1", 58: "· 영웅 1분 30초에 출전 · 영웅 크기 키움", 59: "· 네크로맨서 소환이 해골 병사 모습으로", 60: "", 61: "v0.23.0", 62: "· 출전 칸 최대 5개 (전사 · 궁수 + 3칸 선택)", 63: "· 전직 없음: 검사 · 광전사 · 기마병 · 하늘기사는 레벨 해금", 64: "", 65: "v0.22.0", 66: "· 새 영웅 6명: 레오 · 엘라 · 세라 · 그롬 · 실바 · 모르그", 67: "· 상점 → 영웅에서 승리 수 또는 보석으로 열기", 68: "", 69: "v0.21.5", 70: "· 난이도 완화: 5승까지 초보 보호 · 연패하면 약한 상대", 71: "· 글씨가 단어 중간에서 끊기지 않게 · 군대 화면 겹침 수정", 72: "", 73: "v0.21.4", 74: "· 전체 점검: 글씨 겹침 · 정렬 · 버그 수정", 75: "· 항복은 패배 처리 · 뒤로 가기 버튼 지원", 76: "", 77: "v0.21.3", 78: "· 상자 · 부적 소환 · 펫 알 · 보석 상자 여는 연출", 79: "· 영웅 출전 버튼을 스킬 줄 오른쪽으로 · 처음 설치하면 튜토리얼", 80: "", 81: "v0.21.2", 82: "· 설정 화면 새 디자인 · 인트로 도움말(?) 버튼", 83: "· 튜토리얼은 처음 한 번만 자동 · 강아지 형제 새 움직임", 84: "· 영웅은 전투 2분 뒤 출전 가능 · 스킬 쓸 때 진동", 85: "", 86: "v0.21.1", 87: "· 부적 가방: 한 화면에 5개 · 큰 부적 그림", 88: "", 89: "v0.21.0", 90: "· 새 펫: 강아지 형제 나홍준·나승준", 91: "· 튜토리얼: 쉬운 첫 판 · 시스템 안내 · 전투 꿀팁 · 다시 보기", 92: "· 글씨 크게 · 추천 카드 강조", 93: "", 94: "v0.20.3", 95: "· 시작 로딩 영상 (8초) · 처음 하는 분을 위한 튜토리얼", 96: "", 97: "v0.20.2", 98: "· 부적 합성 (같은 부적 3개 → 한 등급 위) · +5부터 강화 실패", 99: "· 마법·스킬 속성 효과 (불 · 얼음 · 바람 · 번개)", 100: "· 생산 속도 카드 +30% / +60% · 새 전투 버튼 · 건물 배치", 101: "", 102: "v0.20.1", 103: "· 적군이 더 강해졌어요 (체력 · 공격 · 골드 · 본성)", 104: "", 105: "v0.20.0", 106: "· 펫이 전장에 함께 (역할별 동행 · 10단계 빛기둥 출격)", 107: "· 건물을 모두 지으면 [영웅 등장] 버튼 · 더 똑똑한 유닛", 108: "· 부적 30종 · 5등급 · 유닛 스킬 10개 (최대 Lv20)", 109: "· 새 효과음 · 승리/패배 음악", 110: "", 111: "v0.19.0", 112: "· 새 맵 10개: 산 · 바다 · 묘지 · 유적 · 설산 · 유황 · 신전", 113: "· 어려운 맵 3개 (협곡 · 유황 지옥 · 망자의 신전)", 114: "", 115: "v0.18.0", 116: "· 펫 5종 (10단계에 전투 참여) · 영웅 화면 새 능력치판", 117: "· 장비 → 부적 3칸 · 캐슬 화살 공격 · 유닛별 스킬 카드", 118: "· 유닛 해금 레벨 · 병영이 있어야 다른 건물 생산", 119: "", 120: "v0.17.0", 121: "· 새 글꼴 (메이플스토리) · 선명한 글씨", 122: "· 화산 · 설원 테스트 맵 · 하단 메뉴 항상 표시", 123: "· 상점 · 영웅 · 퀘스트 · 랭킹 화면 새 디자인", 124: "· 생산 표시 건물 안으로 · 유닛·건물 크기 조정", 125: "", 126: "v0.15.0", 127: "· 새 글꼴 (갈무리11) · 게임 로고 · 시작 화면", 128: "· 배경음악 (로비 · 매칭 · 전투)", 129: "· 새 VS 매칭 화면 · 전 세계 상대 아이디", 130: "· 메테오 · 빙결 · 덫 직접 조준 · 스킬 설명", 131: "· 성 체력 게이지 수정 · 캐릭터 30% 크게", 132: "", 133: "v0.13.0", 134: "· 플레이어 프로필 · 닉네임 · 칭호 · 스킨 5종", 135: "· 승리 포인트 보상 게이지 · 새 결과 화면", 136: "· 군대 화면 개편 (건물 업그레이드 · 스킬 덱)", 137: "· 새 스킬 6종 · VS 매칭 화면 · 전투 HUD", 138: "", 139: "v0.12.0", 140: "· 가로 전장 · 매칭 · 맵 10개와 날씨 · 타격감"}
	SPLASH_VIDEO_LEN = 8.0
	INTRO_VIDEO = "video/intro_cinematic.ogv"
	INTRO_LEN = 16.4
	INTRO_FADE = 0.8
	splashT = SPLASH_VIDEO_LEN
	splashEnd = null
	splashLen = null
	splashStart = null
	loadVideo = null
	isIntro = false
	introStarted = false
	introLenFixed = false
	splashSkipped = false
	INTRO_LOGO_T = 13.6
	introLogoImg = null
	introLogoAt = null
	introLogoLast = null
	heroFaceCache = {}
	gaugeRect = {"x": 30, "y": 896, "w": 660, "h": 128}
	CHEST_WINS = 3
	NAV = {1: {"id": "shop", "label": "상점"}, 2: {"id": "army", "label": "컬렉션"}, 3: {"id": "hero", "label": "영웅"}, 4: {"id": "quest", "label": "퀘스트"}, 5: {"id": "ranking", "label": "소셜"}}
	PP = {"x": 40, "y": 150, "w": 640, "h": 980}
	SET_TRACK_X = 170
	SET_TRACK_W = 330
	SET_BTNS = {1: {"id": "tutorial", "label": "튜토리얼 다시 보기"}, 2: {"id": "terms", "label": "이용약관"}, 3: {"id": "privacy", "label": "개인정보 처리방침"}, 4: {"id": "news", "label": "새로운 소식"}, 5: {"id": "code", "label": "코드 교환"}, 6: {"id": "logout", "label": "로그아웃"}}
	RES_CLAIM = {"x": 190, "y": 1120, "w": 340, "h": 84}
	RES_CONT = {"x": 240, "y": 1126, "w": 240, "h": 70}
	SCREEN_TOP = 176
	kitImg = null
	frameQuads = {}
	BTN = {"gold": {1: 1.0, 2: 0.74, 3: 0.25}, "green": {1: 0.44, 2: 0.76, 3: 0.31}, "gray": {1: 0.54, 2: 0.56, 3: 0.61}, "blue": {1: 0.31, 2: 0.58, 3: 0.96}, "purple": {1: 0.68, 2: 0.45, 3: 0.95}, "red": {1: 0.9, 2: 0.3, 3: 0.25}}

func img(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(LOV.filesystem_getInfo(path))):
		return null
	var __m = L.pcall(Callable(LG, "newImage"), [path])
	var ok = __m[0] if __m.size() > 0 else null
	var i = __m[1] if __m.size() > 1 else null
	if L.t(ok):
		i.setFilter("nearest", "nearest")
		return i
	return null

func inside(px = null, py = null, x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((px >= x) and (px <= (x + w))) and (py >= y)) and (py <= (y + h)))

func load_(_x1 = null, _x2 = null, _x3 = null):
	if L.t(loaded):
		return
	loaded = true
	var names = {1: "medal", 2: "trophy", 3: "pencil", 4: "check", 5: "clock", 6: "pause", 7: "chat", 8: "lock", 9: "gem", 10: "excl", 11: "card", 12: "bag"}
	for _u in L.ipairs(names):
		var n = names[_u]
		ic[L.k(n)] = img(("art/ui/ic_" + L.tostring(n) + ".png"))
	var AV = "Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/UI Elements/UI Elements/Human Avatars/"
	for i in range(1, int(25) + 1):
		avatars[i] = img((L.tostring(AV) + L.tostring(L.format("Avatars_%02d.png", [i]))))
		if L.t(avatars.get(i)):
			AV_BOXMAP[L.k(avatars.get(i))] = AV_BOX.get(i)
	chestImg = img("art/ui/chest_closed.png")
	chestOpenImg = img("art/ui/chest_open.png")
	logoImg = img("art/ui/logo.png")
	ui = {"barTop": img("art/ui/bar_top.png"), "barNav": img("art/ui/bar_nav.png"), "pill": img("art/ui/pill_res.png"), "btnBattle": img("art/ui/btn_battle_v20.png"), "battle": img("art/ui/ic_battle.png"), "gold": img("art/ui/ic_gold2.png"), "gem": img("art/ui/ic_gem2.png"), "gear": img("art/ui/ic_gear.png"), "help": img("art/ui/ic_help.png"), "level": img("art/ui/ic_level.png"), "plate": img("art/ui/vs_plate.png"), "nav": {"shop": img("art/ui/nav_shop.png"), "army": img("art/ui/nav_army.png"), "hero": img("art/ui/nav_hero.png"), "quest": img("art/ui/nav_quest.png"), "ranking": img("art/ui/nav_rank.png")}}

func splashActive(_x1 = null, _x2 = null, _x3 = null):
	return (splashT > 0)

func skipSplash(_x1 = null, _x2 = null, _x3 = null):
	splashT = 0
	if L.t(loadVideo):
		loadVideo.pause()

func trySkipSplash(_x1 = null, _x2 = null, _x3 = null):
	if (L.t(isIntro) and L.t(splashEnd)):
		var now = LOV.timer_getTime()
		if ((now - (splashStart if L.t(splashStart) else now)) < 0.3):
			return
		splashSkipped = true
		introLogoAt = (introLogoAt if L.t(introLogoAt) else now)
		if ((splashEnd - now) > 0.8):
			splashEnd = (now + 0.8)
		return
	if (L.t(splashLen) and (splashT < (splashLen - 2.0))):
		skipSplash()

func easeOutBack(x = null, _x1 = null, _x2 = null, _x3 = null):
	var c1 = 1.70158
	var c3 = (c1 + 1)
	return ((1 + (c3 * pow((x - 1), 3))) + (c1 * pow((x - 1), 2)))

func drawIntroLogo(W = null, H = null, t = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	if (t < 0):
		return
	if (introLogoImg == null):
		introLogoImg = false
		if L.t(LOV.filesystem_getInfo("art/ui/logo.png")):
			introLogoImg = (LG.newImage("art/ui/logo.png") if L.t(LG.newImage("art/ui/logo.png")) else false)
	var im = introLogoImg
	if (not L.t(im)):
		return
	var iw = im.getWidth()
	var ih = im.getHeight()
	var base = L.div((W * 0.84), iw)
	var p = L.lmin(1, L.div(t, 0.45))
	var sc = (base * (0.55 + (0.45 * easeOutBack(p))))
	var cx = L.div(W, 2)
	var cy = (H * 0.2)
	var la = (a * L.lmin(1, L.div(t, 0.15)))
	LG.setBlendMode("add")
	for i in range(1, int(6) + 1):
		var r = ((iw * base) * (0.28 + (i * 0.09)))
		LG.setColor(0.99, 0.71, 0.26, (0.05 * la))
		LG.circle("fill", cx, cy, r)
	if (t < 0.4):
		var fa = ((1 - L.div(t, 0.4)) * a)
		LG.setColor(0.96, 0.88, 0.56, (0.55 * fa))
		LG.rectangle("fill", 0, 0, W, H)
	LG.setBlendMode("alpha")
	LG.setColor(1, 1, 1, la)
	LG.draw(im, (cx - L.div((iw * sc), 2)), (cy - L.div((ih * sc), 2)), 0, sc, sc)
	var st = L.div((t - 0.6), 0.8)
	if ((st > 0) and (st < 1)):
		var lw = (iw * sc)
		var lx0 = (cx - L.div((iw * sc), 2))
		var bx = ((lx0 - (lw * 0.2)) + ((st * lw) * 1.4))
		LG.setBlendMode("add")
		var bands = {1: {1: 70, 2: 0.35}, 2: {1: 34, 2: 0.55}}
		for _u in L.ipairs(bands):
			var b = bands[_u]
			LG.setScissor(L.floor_((bx - L.div(b.get(1), 2))), 0, b.get(1), H)
			LG.setColor(1, 1, 1, (b.get(2) * la))
			LG.draw(im, (cx - L.div((iw * sc), 2)), (cy - L.div((ih * sc), 2)), 0, sc, sc)
		LG.setScissor()
		LG.setBlendMode("alpha")

func drawIntroVideo(vid = null, W = null, H = null, now = null, _x1 = null, _x2 = null, _x3 = null):
	var el = (now - (splashStart if L.t(splashStart) else now))
	if (not L.t(introStarted)):
		vid.play()
		if L.t(vid.isPlaying()):
			introStarted = true
	elif ((not L.t(vid.isPlaying())) and ((splashEnd - now) > INTRO_FADE)):
		splashEnd = (now + INTRO_FADE)
	if ((not L.t(introLenFixed)) and (not L.t(splashSkipped))):
		var d = vid.getDuration()
		if (L.t(d) and (d > 1)):
			introLenFixed = true
			splashLen = L.lmin(20, d)
			splashEnd = (splashStart + splashLen)
	if (((L.t(introStarted) and L.t(vid.isPlaying())) and (not L.t(splashSkipped))) and ((now - splashStart) < 30)):
		if (splashEnd < ((now + INTRO_FADE) + 0.1)):
			splashEnd = ((now + INTRO_FADE) + 0.1)
	splashT = (splashEnd - now)
	var a = L.lmin(1, L.div(splashT, INTRO_FADE))
	if L.t(splashSkipped):
		a = L.lmin(1, L.div(splashT, 0.45))
	var vt = el
	if L.t(introStarted):
		vt = vid.tell()
	var fin = L.lmin(1, L.div(el, 0.35))
	LG.setColor(0, 0, 0, a)
	LG.rectangle("fill", 0, 0, W, H)
	LG.setColor(fin, fin, fin, a)
	var vw = vid.getWidth()
	var vh = vid.getHeight()
	var sc = L.lmax(L.div(W, vw), L.div(H, vh))
	LG.draw(vid, L.div((W - (vw * sc)), 2), L.div((H - (vh * sc)), 2), 0, sc, sc)
	var lt = (vt - INTRO_LOGO_T)
	if (not L.t(introStarted)):
		lt = (-1)
	if (L.t(introLogoLast) and (lt < introLogoLast.get("t"))):
		lt = (introLogoLast.get("t") + (now - introLogoLast.get("at")))
	elif (lt >= 0):
		introLogoLast = {"t": lt, "at": now}
	if L.t(introLogoAt):
		lt = L.lmax(lt, (now - introLogoAt))
	drawIntroLogo(W, H, lt, a)
	var p = L.lmax(0, L.lmin(1, L.div(el, splashLen)))
	if L.t(splashSkipped):
		p = 1
	var bh = 6
	LG.setColor(0, 0, 0, (0.45 * a))
	LG.rectangle("fill", 0, ((H - bh) - 4), W, (bh + 4))
	LG.setColor(0.99, 0.82, 0.35, (0.9 * a))
	LG.rectangle("fill", 0, ((H - bh) - 2), (W * p), bh)
	if ((el > 1.0) and (not L.t(splashSkipped))):
		var ha = ((L.lmin(1, L.div((el - 1.0), 0.4)) * a) * (0.75 + (0.25 * sin((now * 3)))))
		var tx = (W - 300)
		var ty = (H - 64)
		var tw = 280
		LG.setColor(0, 0, 0, (0.45 * ha))
		LG.rectangle("fill", tx, (ty - 6), tw, 40, 20)
		LG.setColor(1, 1, 1, ha)
		LG.printf("화면을 누르면 건너뛰기", tx, ty, tw, "center")

func drawSplash(W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	if (splashT <= 0):
		return
	var now = LOV.timer_getTime()
	if (loadVideo == null):
		loadVideo = false
		if L.t(LOV.filesystem_getInfo(INTRO_VIDEO)):
			loadVideo = (LG.newVideo(INTRO_VIDEO) if L.t(LG.newVideo(INTRO_VIDEO)) else false)
			if L.t(loadVideo):
				isIntro = true
				loadVideo.setLooping(false)
		if ((not L.t(loadVideo)) and L.t(LOV.filesystem_getInfo("video/loading.ogv"))):
			loadVideo = (LG.newVideo("video/loading.ogv") if L.t(LG.newVideo("video/loading.ogv")) else false)
	if (not L.t(splashEnd)):
		splashLen = (SPLASH_VIDEO_LEN if L.t(loadVideo) else 2.4)
		if L.t(isIntro):
			splashLen = INTRO_LEN
		splashStart = now
		splashEnd = (now + splashLen)
		if L.t(loadVideo):
			loadVideo.play()
	if (L.t(isIntro) and L.t(loadVideo)):
		drawIntroVideo(loadVideo, W, H, now)
		if (splashT <= 0):
			loadVideo.pause()
		return
	splashT = (splashEnd - now)
	if (splashT <= 0):
		if L.t(loadVideo):
			loadVideo.pause()
		return
	var a = L.lmin(1, L.div(splashT, 0.5))
	var vid = loadVideo
	if L.t(vid):
		vid.play()
		LG.setColor(0, 0, 0, a)
		LG.rectangle("fill", 0, 0, W, H)
		LG.setColor(1, 1, 1, a)
		var vw = vid.getWidth()
		var vh = vid.getHeight()
		var sc = L.lmax(L.div(W, vw), L.div(H, vh))
		LG.draw(vid, L.div((W - (vw * sc)), 2), L.div((H - (vh * sc)), 2), 0, sc, sc)
		var p = L.lmin(1, (1 - L.div(splashT, splashLen)))
		var bx = (W * 0.176)
		var by = (H * 0.9095)
		var bw = (W * 0.648)
		var bh = (H * 0.0205)
		LG.setColor(0.11, 0.14, 0.24, a)
		LG.rectangle("fill", (bx - 2), (by - 1), (bw + 4), (bh + 2), L.div(bh, 2))
		LG.setColor(0.52, 0.83, 0.93, (0.95 * a))
		LG.rectangle("fill", bx, by, (bw * p), bh, L.div(bh, 2))
		LG.setColor(1, 1, 1, (0.45 * a))
		LG.rectangle("fill", bx, by, (bw * p), (bh * 0.35), L.div(bh, 2))
		LG.setColor(0, 0, 0, (0.55 * a))
		LG.printf(("로딩 중... " + L.tostring(L.floor_((p * 100))) + "%"), 2, ((H * 0.944) + 2), L.div(W, 1.1), "center", 0, 1.1, 1.1)
		LG.setColor(1.0, 0.95, 0.66, a)
		LG.printf(("로딩 중... " + L.tostring(L.floor_((p * 100))) + "%"), 0, (H * 0.944), L.div(W, 1.1), "center", 0, 1.1, 1.1)
		return
	LG.setColor(0.08, 0.1, 0.19, (0.92 * a))
	LG.rectangle("fill", 0, 0, W, H)
	var im = logoImg
	if L.t(im):
		var w = (W * 0.86)
		var sc_2 = L.div(w, im.getWidth())
		var bob = (sin((LOV.timer_getTime() * 2.2)) * 6)
		LG.setColor(1, 1, 1, a)
		LG.draw(im, L.div((W - w), 2), (((H * 0.36) - L.div((im.getHeight() * sc_2), 2)) + bob), 0, sc_2, sc_2)
	else:
		LG.setColor(1.0, 0.85, 0.35, a)
		LG.printf("REALM BLITZ", 0, (H * 0.34), L.div(W, 3), "center", 0, 3, 3)
	LG.setColor(1, 1, 1, (0.75 * a))
	LG.printf("화면을 눌러 시작", 0, (H * 0.62), L.div(W, 1.2), "center", 0, 1.2, 1.2)

func toast(msg = null, _x1 = null, _x2 = null, _x3 = null):
	toastMsg = msg
	toastT = 2.4

func newUuid(_x1 = null, _x2 = null, _x3 = null):
	var hex = "0123456789abcdef"
	var parts = {}
	var lens = {1: 8, 2: 4, 3: 4, 4: 4, 5: 12}
	for _u in L.ipairs(lens):
		var n = lens[_u]
		var s = ""
		for _u_2 in range(1, int(n) + 1):
			var k = L.random(1, 16)
			s = (L.tostring(s) + L.tostring(L.ssub(hex, k, k)))
		L.tinsert(parts, s)
	return L.tconcat(parts, "-")

func init_(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(Account.get("nickname"))) or (Account.get("nickname") == "")):
		Account["nickname"] = ("용사" + L.tostring(L.random(1000, 9999)))
	Account["skinId"] = (Account.get("skinId") if L.t(Account.get("skinId")) else "king")
	Account["ownedSkins"] = (Account.get("ownedSkins") if L.t(Account.get("ownedSkins")) else {"king": true, "knight": true})
	Account["titleId"] = (Account.get("titleId") if L.t(Account.get("titleId")) else "t1")
	Account["vp"] = (Account.get("vp") if L.t(Account.get("vp")) else 0)
	Account["vpBest"] = (Account.get("vpBest") if L.t(Account.get("vpBest")) else Account.get("vp"))
	Account["rankScore"] = (Account.get("rankScore") if L.t(Account.get("rankScore")) else (Account.get("matchStats").get("wins") if L.t(Account.get("matchStats")) else 0))
	Account["rankBest"] = (Account.get("rankBest") if L.t(Account.get("rankBest")) else Account.get("rankScore"))
	Account["rewardClaimed"] = (Account.get("rewardClaimed") if L.t(Account.get("rewardClaimed")) else {})
	Account["chestWins"] = (Account.get("chestWins") if L.t(Account.get("chestWins")) else 0)
	Account["uuid"] = (Account.get("uuid") if L.t(Account.get("uuid")) else newUuid())
	Account["sfxVol"] = (Account.get("sfxVol") if L.t(Account.get("sfxVol")) else 1.0)
	Account["musicVol"] = (Account.get("musicVol") if L.t(Account.get("musicVol")) else 0.7)
	Account["redeemedCodes"] = (Account.get("redeemedCodes") if L.t(Account.get("redeemedCodes")) else {})
	if (not L.t(Account.get("cardsCollected"))):
		var n = 0
		var __it1 = (Account.get("unitProgress") if L.t(Account.get("unitProgress")) else {})
		for _u in L.pairs(__it1):
			var p = __it1[_u]
			n = ((n + (p.get("cards") if L.t(p.get("cards")) else 0)) + (((p.get("level") if L.t(p.get("level")) else 1) - 1) * 5))
		Account["cardsCollected"] = n
	SFX.volume = (0.55 * Account.get("sfxVol"))

func icon(name = null, x = null, y = null, size = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	var im = ic.get(L.k(name))
	if (not L.t(im)):
		return false
	LG.setColor(1, 1, 1, (a if L.t(a) else 1))
	LG.draw(im, x, y, 0, L.div(size, im.getWidth()), L.div(size, im.getHeight()))
	return true

func skinById(id = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(SKINS):
		var s = SKINS[_u]
		if (s.get("id") == id):
			return s
	return SKINS.get(1)

func titleById(id = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(TITLES):
		var t = TITLES[_u]
		if (t.get("id") == id):
			return t
	return TITLES.get(1)

func kingAvatar(color = null, _x1 = null, _x2 = null, _x3 = null):
	var set = TeamArt.get_((color if L.t(color) else "Blue"))
	var im = (set.get("avatar") if L.t(set) else set)
	if (L.t(im) and (not L.t(AV_BOXMAP.get(L.k(im))))):
		AV_BOXMAP[L.k(im)] = KING_BOX.get(L.k((COLOR_ROW.get(L.k((color if L.t(color) else "Blue"))) if L.t(COLOR_ROW.get(L.k((color if L.t(color) else "Blue")))) else 1)))
	return im

func avatarImage(skinId = null, color = null, _x1 = null, _x2 = null, _x3 = null):
	var ai = AV_IDX.get(L.k(skinId))
	if L.t(ai):
		return avatars.get(L.k(ai))
	var kc = KING_SKIN.get(L.k(skinId))
	if L.t(kc):
		return kingAvatar(kc)
	var sk = skinById(skinId)
	if (sk.get("col") == 0):
		return kingAvatar((color if L.t(color) else "Blue"))
	var row = (COLOR_ROW.get(L.k((color if L.t(color) else "Blue"))) if L.t(COLOR_ROW.get(L.k((color if L.t(color) else "Blue")))) else 1)
	return avatars.get(L.k((((row - 1) * 5) + sk.get("col"))))

func heroFaceImage(heroId = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(heroId)) or (heroId == "human")):
		return null
	var c = heroFaceCache.get(L.k(heroId))
	if (c == null):
		c = false
		var path = ("art/hero_" + L.tostring(heroId) + "/hero_" + L.tostring(heroId) + "_portrait.png")
		if L.t(LOV.filesystem_getInfo(path)):
			var __m = L.pcall(Callable(LG, "newImage"), [path])
			var ok = __m[0] if __m.size() > 0 else null
			var im = __m[1] if __m.size() > 1 else null
			if (L.t(ok) and L.t(im)):
				c = im
		heroFaceCache[L.k(heroId)] = c
	return (c if L.t(c) else null)

func drawHeroFace(Account = null, heroId = null, color = null, x = null, y = null, size = null, frame_2 = null, zoom = null, _x1 = null, _x2 = null, _x3 = null):
	var im = heroFaceImage(heroId)
	if (not L.t(im)):
		drawAvatar(Account.get("skinId"), color, x, y, size, frame_2, zoom)
		return
	var fr = (frame_2 if L.t(frame_2) else {1: 0.95, 2: 0.78, 3: 0.28})
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", (x + 3), (y + 4), size, size, 10)
	LG.setColor(0.17, 0.22, 0.39)
	LG.rectangle("fill", x, y, size, size, 10)
	LG.setColor(1, 1, 1)
	var k = L.div((size - 6), L.lmax(im.getWidth(), im.getHeight()))
	LG.draw(im, (x + 3), (y + 3), 0, k, k)
	LG.setLineWidth(3)
	LG.setColor(fr.get(1), fr.get(2), fr.get(3))
	LG.rectangle("line", x, y, size, size, 10)
	LG.setLineWidth(1)

func drawAvatar(skinId = null, color = null, x = null, y = null, size = null, frame_2 = null, zoom = null, _x1 = null, _x2 = null, _x3 = null):
	var fr = (frame_2 if L.t(frame_2) else {1: 0.95, 2: 0.78, 3: 0.28})
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", (x + 3), (y + 4), size, size, 10)
	LG.setColor(0.17, 0.22, 0.39)
	LG.rectangle("fill", x, y, size, size, 10)
	var im = avatarImage(skinId, color)
	if L.t(im):
		LG.setColor(1, 1, 1)
		var iw = im.getWidth()
		var ih = im.getHeight()
		var box = AV_BOXMAP.get(L.k(im))
		if (L.t(zoom) and L.t(box)):
			var bw = (box.get(3) - box.get(1))
			var bh = (box.get(4) - box.get(2))
			var side = L.div(L.lmax(bw, bh), zoom)
			var cxm = L.div((box.get(1) + box.get(3)), 2)
			var cym = L.div((box.get(2) + box.get(4)), 2)
			var qx = L.lmax(0, L.lmin((iw - side), (cxm - L.div(side, 2))))
			var qy = L.lmax(0, L.lmin((ih - side), (cym - L.div(side, 2))))
			var k = L.div((size - 6), side)
			LG.draw(im, LG.newQuad(qx, qy, side, side, iw, ih), (x + 3), (y + 3), 0, k, k)
		else:
			var k_2 = L.div((size - 6), L.lmax(iw, ih))
			LG.draw(im, (x + L.div(size, 2)), (y + L.div(size, 2)), 0, k_2, k_2, L.div(iw, 2), L.div(ih, 2))
	LG.setLineWidth(3)
	LG.setColor(fr.get(1), fr.get(2), fr.get(3))
	LG.rectangle("line", x, y, size, size, 10)
	LG.setLineWidth(1)

func tierInfo(vp = null, _x1 = null, _x2 = null, _x3 = null):
	var t = 1
	var start = 0
	var target = 200
	while (vp >= (start + target)):
		start = (start + target)
		t = (t + 1)
		target = (200 + ((t - 1) * 100))
	return [t, start, target]

func tierRange(t = null, _x1 = null, _x2 = null, _x3 = null):
	var start = 0
	for i in range(1, int((t - 1)) + 1):
		start = ((start + 200) + ((i - 1) * 100))
	return [start, (200 + ((t - 1) * 100))]

func nodeReward(t = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	if ((i == 1) or (i == 3)):
		return ["chest", 1]
	return ["gold", ((100 + (t * 50)) + (100 if (i == 4) else 0))]

func countClaimable(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var cur = tierInfo((Account.get("vp") if L.t(Account.get("vp")) else 0))[0]
	var n = 0
	for t in range(1, int(cur) + 1):
		var __m = tierRange(t)
		var start = __m[0] if __m.size() > 0 else null
		var target = __m[1] if __m.size() > 1 else null
		for i in range(1, int(4) + 1):
			var need = (start + L.floor_(L.div((target * i), 4)))
			if (((Account.get("vp") if L.t(Account.get("vp")) else 0) >= need) and (not L.t(Account.get("rewardClaimed").get(L.k((L.tostring(t) + "-" + L.tostring(i))))))):
				n = (n + 1)
	return n

func drawProfileCard(Account = null, x = null, y = null, w = null, h = null, hov = null, _x1 = null, _x2 = null, _x3 = null):
	var pl = ui.get("plate")
	var tt = titleById(Account.get("titleId"))
	if L.t(pl):
		var sxp = L.div(w, pl.getWidth())
		var syp = L.div(h, pl.getHeight())
		var s2 = L.div(w, 2687)
		var asz = ((318 * s2) + 10)
		drawAvatar(Account.get("skinId"), Account.get("playerColor"), ((x + (432 * s2)) - 5), ((y + (387 * L.div(h, 1113))) - 5), asz, {1: 0.32, 2: 0.19, 3: 0.15}, 1.08)
		LG.setColor(0, 0, 0, 0.3)
		LG.draw(pl, (x + 4), (y + 6), 0, sxp, syp)
		LG.setColor(1, 1, 1)
		if L.t(hov):
			LG.setColor(1.08, 1.08, 1.0)
		LG.draw(pl, x, y, 0, sxp, syp)
		var tx = (x + (w * 0.355))
		var tw = (w * 0.5)
		LG.setColor(0.29, 0.16, 0.12)
		var pf = LG.getFont()
		var nks = L.lmin(1.3, L.div(tw, L.lmax(1, pf.getWidth(Account.get("nickname")))))
		LG.lprint(Account.get("nickname"), tx, ((y + (h * 0.31)) + ((1.3 - nks) * 12)), 0, nks, nks)
		var ry = (y + (h * 0.5))
		LG.setColor((tt.get("col").get(1) * 0.55), (tt.get("col").get(2) * 0.55), (tt.get("col").get(3) * 0.55))
		var tts = L.lmin(1, L.div(74, L.lmax(1, pf.getWidth(tt.get("name")))))
		LG.lprint(tt.get("name"), tx, (ry + ((1 - tts) * 14)), 0, tts, tts)
		LG.setColor(0.46, 0.29, 0.15)
		var lvTxt = ("★Lv." + L.tostring((Account.get("level") if L.t(Account.get("level")) else 1)))
		var lvs = L.lmin(1, L.div(78, L.lmax(1, pf.getWidth(lvTxt))))
		LG.lprint(lvTxt, (tx + 78), (ry + ((1 - lvs) * 14)), 0, lvs, lvs)
		icon("medal", (tx + 158), (ry - 4), 24)
		LG.setColor(0.39, 0.23, 0.13)
		var vpTxt = L.tostring((Account.get("vp") if L.t(Account.get("vp")) else 0))
		var vps = L.lmin(1, L.div(62, L.lmax(1, pf.getWidth(vpTxt))))
		LG.lprint(vpTxt, (tx + 184), (ry + ((1 - vps) * 14)), 0, vps, vps)
		return
	App.UI_drawPanel(x, y, w, h, 16, {1: 0.08, 2: 0.12, 3: 0.19, 4: 0.96}, ({1: 1.0, 2: 0.95, 3: 0.55, 4: 1.0} if L.t(hov) else {1: 0.95, 2: 0.78, 3: 0.28, 4: 0.9}), (2.5 if L.t(hov) else 2))
	drawAvatar(Account.get("skinId"), Account.get("playerColor"), (x + 14), (y + 12), (h - 24))
	LG.setColor(1, 1, 1)
	LG.lprint(Account.get("nickname"), ((x + h) + 2), (y + 12), 0, 1.25, 1.25)

func gaugeNodePos(i = null, _x1 = null, _x2 = null, _x3 = null):
	var g = gaugeRect
	var bx = (g.get("x") + 40)
	var bw = (g.get("w") - 80)
	return [(bx + L.div((bw * i), 4)), (g.get("y") + 86)]

func drawGauge(Account = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var g = gaugeRect
	var curT = tierInfo((Account.get("vp") if L.t(Account.get("vp")) else 0))[0]
	var vt = (viewTier if (viewTier > 0) else curT)
	var __m = tierRange(vt)
	var start = __m[0] if __m.size() > 0 else null
	var target = __m[1] if __m.size() > 1 else null
	var cur = L.lmax(0, L.lmin(target, ((Account.get("vp") if L.t(Account.get("vp")) else 0) - start)))
	App.UI_drawPanel(g.get("x"), g.get("y"), g.get("w"), g.get("h"), 16, {1: 0.08, 2: 0.1, 3: 0.18, 4: 0.92}, {1: 0.95, 2: 0.78, 3: 0.28, 4: 0.9}, 2)
	LG.setColor((1 if (vt > 1) else 0.4), (0.9 if (vt > 1) else 0.4), (0.5 if (vt > 1) else 0.4))
	LG.lprint("◀", (g.get("x") + 22), (g.get("y") + 14), 0, 1.3, 1.3)
	LG.setColor(1.0, 0.92, 0.6)
	LG.printf(("단계 " + L.tostring(vt) + L.tostring(("" if (vt == curT) else (" (지남)" if (vt < curT) else " (잠김)")))), (g.get("x") + 50), (g.get("y") + 16), 180, "center", 0, 1.0, 1.0)
	LG.setColor(1.0, 0.88, 0.42)
	LG.lprint("▶", (g.get("x") + 236), (g.get("y") + 14), 0, 1.3, 1.3)
	icon("medal", ((g.get("x") + g.get("w")) - 210), (g.get("y") + 8), 34)
	LG.setColor(1, 1, 1)
	LG.printf((L.tostring(cur) + " / " + L.tostring(target)), ((g.get("x") + g.get("w")) - 172), (g.get("y") + 16), 150, "left", 0, 1.15, 1.15)
	var bx = (g.get("x") + 40)
	var by = (g.get("y") + 76)
	var bw = (g.get("w") - 80)
	LG.setColor(0.07, 0.09, 0.16)
	LG.rectangle("fill", bx, by, bw, 20, 10)
	LG.setColor(0.98, 0.71, 0.22)
	LG.rectangle("fill", bx, by, L.div((bw * cur), target), 20, 10)
	LG.setColor(1, 1, 1, 0.25)
	LG.rectangle("fill", (bx + 4), (by + 3), L.lmax(0, (L.div((bw * cur), target) - 8)), 5, 3)
	for i in range(1, int(4) + 1):
		var __m_2 = gaugeNodePos(i)
		var nx = __m_2[0] if __m_2.size() > 0 else null
		var ny = __m_2[1] if __m_2.size() > 1 else null
		var need = (start + L.floor_(L.div((target * i), 4)))
		var key = (L.tostring(vt) + "-" + L.tostring(i))
		var claimed = Account.get("rewardClaimed").get(L.k(key))
		var ready = ((not L.t(claimed)) and ((Account.get("vp") if L.t(Account.get("vp")) else 0) >= need))
		if L.t(ready):
			var p = (0.5 + (0.5 * sin(((t * 5) + i))))
			LG.setColor(1.0, 0.88, 0.37, (0.35 + (0.35 * p)))
			LG.circle("fill", nx, ny, (34 + (p * 6)))
		LG.setColor((0.25 if L.t(claimed) else 0.16), (0.32 if L.t(claimed) else 0.2), (0.22 if L.t(claimed) else 0.3))
		LG.circle("fill", nx, ny, 28)
		LG.setLineWidth(3)
		LG.setColor((1 if L.t(ready) else 0.75), (0.85 if L.t(ready) else 0.62), (0.3 if L.t(ready) else 0.3))
		LG.circle("line", nx, ny, 28)
		LG.setLineWidth(1)
		var __m_3 = nodeReward(vt, i)
		var kind = __m_3[0] if __m_3.size() > 0 else null
		var amt = __m_3[1] if __m_3.size() > 1 else null
		if (kind == "chest"):
			var cim = chestImg
			if L.t(cim):
				LG.setColor(1, 1, 1, (0.5 if L.t(claimed) else 1))
				var k = L.div(44, cim.getWidth())
				LG.draw(cim, nx, (ny + 18), 0, k, k, L.div(cim.getWidth(), 2), cim.getHeight())
		else:
			LG.setColor(1, 1, 1, (0.5 if L.t(claimed) else 1))
			if (not (L.t(UISkin.ready_) and L.t(UISkin.icon("gold", (nx - 20), (ny - 22), 40)))):
				icon("bag", (nx - 20), (ny - 22), 40, (0.5 if L.t(claimed) else 1))
			LG.setColor(1.0, 0.95, 0.65)
			LG.printf(L.tostring(amt), (nx - 30), (ny + 12), 60, "center", 0, 0.8, 0.8)
		if L.t(claimed):
			icon("check", (nx + 4), (ny - 30), 30)

func gaugeClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var g = gaugeRect
	if (not L.t(inside(x, y, g.get("x"), g.get("y"), g.get("w"), g.get("h")))):
		return false
	var curT = tierInfo((Account.get("vp") if L.t(Account.get("vp")) else 0))[0]
	var vt = (viewTier if (viewTier > 0) else curT)
	if L.t(inside(x, y, (g.get("x") + 10), (g.get("y") + 4), 40, 44)):
		viewTier = L.lmax(1, (vt - 1))
		SFX.play("click")
		return true
	if L.t(inside(x, y, (g.get("x") + 226), (g.get("y") + 4), 40, 44)):
		viewTier = L.lmin((curT + 1), (vt + 1))
		SFX.play("click")
		return true
	var __m = tierRange(vt)
	var start = __m[0] if __m.size() > 0 else null
	var target = __m[1] if __m.size() > 1 else null
	for i in range(1, int(4) + 1):
		var __m_2 = gaugeNodePos(i)
		var nx = __m_2[0] if __m_2.size() > 0 else null
		var ny = __m_2[1] if __m_2.size() > 1 else null
		if L.t(inside(x, y, (nx - 34), (ny - 34), 68, 68)):
			var need = (start + L.floor_(L.div((target * i), 4)))
			var key = (L.tostring(vt) + "-" + L.tostring(i))
			if L.t(Account.get("rewardClaimed").get(L.k(key))):
				toast("이미 받은 보상입니다")
			elif ((Account.get("vp") if L.t(Account.get("vp")) else 0) < need):
				toast(("승리 포인트 " + L.tostring(need) + "점이 되면 받을 수 있어요"))
			else:
				Account.get("rewardClaimed")[L.k(key)] = true
				var __m_3 = nodeReward(vt, i)
				var kind = __m_3[0] if __m_3.size() > 0 else null
				var amt = __m_3[1] if __m_3.size() > 1 else null
				if (kind == "chest"):
					HeroInv.grantVictoryChest(Account)
					toast("보물 상자 +1 (출전 버튼 왼쪽에서 열기)")
				else:
					Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + amt)
					toast(("골드 +" + L.tostring(amt)))
				SFX.play("coin")
				SaveSystem.save(Account)
			return true
	return true

func drawChestWidget(Account = null, x = null, y = null, size = null, t = null, hov = null, _x1 = null, _x2 = null, _x3 = null):
	var chests = (Account.get("pendingChests") if L.t(Account.get("pendingChests")) else 0)
	var cim = (chestOpenImg if (chests > 0) else chestImg)
	var bounce = ((abs(sin((t * 3))) * 6) if (chests > 0) else 0)
	if (chests > 0):
		LG.setColor(1.0, 0.84, 0.35, (0.25 + (0.2 * sin((t * 4)))))
		LG.circle("fill", (x + L.div(size, 2)), (y + L.div(size, 2)), (size * 0.6))
	LG.setColor(0, 0, 0, 0.25)
	LG.ellipse("fill", (x + L.div(size, 2)), ((y + size) - 4), (size * 0.42), 8)
	if L.t(cim):
		LG.setColor(1, 1, 1)
		var k = (L.div(size, cim.getWidth()) * (1.06 if L.t(hov) else 1))
		LG.draw(cim, (x + L.div(size, 2)), ((y + size) - bounce), 0, k, k, L.div(cim.getWidth(), 2), cim.getHeight())
	if (chests > 0):
		var fh = LG.getFont().getHeight()
		LG.setColor(0.59, 0.12, 0.16)
		LG.circle("fill", ((x + size) - 12), (y + 16), 16)
		LG.setColor(0.91, 0.29, 0.24)
		LG.circle("fill", ((x + size) - 12), (y + 14), 15)
		LG.setColor(1, 1, 1)
		LG.printf(L.tostring(chests), ((x + size) - 27), ((y + 14) - L.div(fh, 2)), 30, "center")
	LG.setColor(0, 0, 0, 0.6)
	LG.rectangle("fill", (x - 6), ((y + size) + 2), (size + 12), 22, 6)
	LG.setColor(1.0, 0.92, 0.62)
	var left = (CHEST_WINS - (Account.get("chestWins") if L.t(Account.get("chestWins")) else 0))
	LG.printf(("열기!" if (chests > 0) else (L.tostring(left) + "승 후 받기")), (x - 6), ((y + size) + 4), (size + 12), "center")

func addChestWin(Account = null, _x1 = null, _x2 = null, _x3 = null):
	Account["chestWins"] = ((Account.get("chestWins") if L.t(Account.get("chestWins")) else 0) + 1)
	if (Account.get("chestWins") >= CHEST_WINS):
		Account["chestWins"] = 0
		HeroInv.grantVictoryChest(Account)
		return true
	return false

func drawNavGlyph(id = null, cx = null, cy = null, s = null, _x1 = null, _x2 = null, _x3 = null):
	if (id == "shop"):
		LG.setColor(0.94, 0.48, 0.36)
		LG.rectangle("fill", (cx - (s * 0.5)), (cy - (s * 0.42)), s, (s * 0.22))
		LG.setColor(1.0, 0.96, 0.86)
		LG.rectangle("fill", (cx - (s * 0.42)), (cy - (s * 0.2)), (s * 0.84), (s * 0.58))
		LG.setColor(0.46, 0.29, 0.16)
		LG.rectangle("fill", (cx - (s * 0.12)), (cy + (s * 0.05)), (s * 0.24), (s * 0.33))
	elif (id == "army"):
		LG.setColor(0.44, 0.62, 0.85)
		LG.polygon("fill", (cx - (s * 0.4)), (cy - (s * 0.4)), (cx + (s * 0.4)), (cy - (s * 0.4)), (cx + (s * 0.4)), cy, cx, (cy + (s * 0.45)), (cx - (s * 0.4)), cy)
		LG.setColor(1.0, 0.84, 0.35)
		LG.polygon("fill", (cx - (s * 0.18)), (cy - (s * 0.28)), (cx + (s * 0.18)), (cy - (s * 0.28)), (cx + (s * 0.18)), (cy - (s * 0.02)), cx, (cy + (s * 0.2)), (cx - (s * 0.18)), (cy - (s * 0.02)))
	elif (id == "battle"):
		LG.setLineWidth((s * 0.12))
		LG.setColor(0.86, 0.87, 0.92)
		LG.line((cx - (s * 0.38)), (cy - (s * 0.38)), (cx + (s * 0.38)), (cy + (s * 0.38)))
		LG.line((cx + (s * 0.38)), (cy - (s * 0.38)), (cx - (s * 0.38)), (cy + (s * 0.38)))
		LG.setColor(0.76, 0.49, 0.16)
		LG.line((cx - (s * 0.42)), (cy + (s * 0.2)), (cx - (s * 0.2)), (cy + (s * 0.42)))
		LG.line((cx + (s * 0.42)), (cy + (s * 0.2)), (cx + (s * 0.2)), (cy + (s * 0.42)))
		LG.setLineWidth(1)
	elif (id == "hero"):
		var av = avatars.get(1)
		if L.t(av):
			LG.setColor(1, 1, 1)
			LG.draw(av, (cx - (s * 0.55)), (cy - (s * 0.55)), 0, L.div((s * 1.1), av.getWidth()), L.div((s * 1.1), av.getHeight()))
		else:
			LG.setColor(0.99, 0.82, 0.33)
			LG.circle("fill", cx, cy, (s * 0.4))
	elif (id == "quest"):
		LG.setColor(0.96, 0.89, 0.61)
		LG.rectangle("fill", (cx - (s * 0.32)), (cy - (s * 0.42)), (s * 0.64), (s * 0.84), 4)
		LG.setColor(0.44, 0.3, 0.23)
		for k in range(0, int(2) + 1):
			LG.rectangle("fill", (cx - (s * 0.2)), ((cy - (s * 0.24)) + ((k * s) * 0.2)), (s * 0.4), (s * 0.06))
	else:
		icon("trophy", (cx - (s * 0.5)), (cy - (s * 0.5)), s)

func drawNav(active = null, badges = null, _x1 = null, _x2 = null, _x3 = null):
	var U = ui
	var ny = NAV_Y
	LG.setColor(1, 1, 1)
	if L.t(U.get("barNav")):
		LG.draw(U.get("barNav"), 0, ny, 0, L.div(720, U.get("barNav").getWidth()), L.div(((1280 - ny) + 4), U.get("barNav").getHeight()))
	elif L.t(UISkin.ready_):
		UISkin.nine(UISkin.sheets.get("wood"), 0, ny, 720, (1280 - ny), 0.5)
	var t = LOV.timer_getTime()
	for i in L.ipairs(NAV):
		var nv = NAV[i]
		var nx = ((i - 1) * 144)
		var on = (nv.get("id") == active)
		var hov = App.UI_isHovered(nx, NAV_HIT, 144, (1280 - NAV_HIT), true)
		var s = (100 if L.t(on) else 90)
		if (L.t(hov) and (not L.t(on))):
			s = 94
		var cx = (nx + 72)
		var cy = ((ny + 10) + (((-4) + (sin((t * 4)) * 2)) if L.t(on) else 0))
		if L.t(on):
			LG.setColor(1.0, 0.84, 0.36, 0.35)
			LG.circle("fill", cx, cy, 56)
			LG.setColor(1.0, 0.92, 0.6, 0.5)
			LG.circle("line", cx, cy, 56)
		var im = (U.get("nav").get(L.k(nv.get("id"))) if L.t(U.get("nav")) else U.get("nav"))
		if L.t(im):
			LG.setColor(0, 0, 0, 0.35)
			LG.draw(im, ((cx - L.div(s, 2)) + 4), ((cy - L.div(s, 2)) + 6), 0, L.div(s, im.getWidth()), L.div(s, im.getHeight()))
			LG.setColor(1, 1, 1)
			LG.draw(im, (cx - L.div(s, 2)), (cy - L.div(s, 2)), 0, L.div(s, im.getWidth()), L.div(s, im.getHeight()))
		else:
			drawNavGlyph(nv.get("id"), cx, cy, (s * 0.5))
		if (L.t(on) or (L.t(hov) and L.t(LOV.mouse_isDown(1)))):
			LG.setColor(0, 0, 0, 0.7)
			LG.printf(nv.get("label"), (nx + 2), ((ny + 66) + 2), L.div(144, 1.05), "center", 0, 1.05, 1.05)
			LG.setColor(1, 0.88, 0.45)
			LG.printf(nv.get("label"), nx, (ny + 66), L.div(144, 1.05), "center", 0, 1.05, 1.05)
		var b = (badges.get(L.k(nv.get("id"))) if L.t(badges) else badges)
		if (L.t(b) and (b > 0)):
			icon("excl", (cx + 26), (cy - 50), 34)

func navClick(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if (y < NAV_HIT):
		return null
	var i = (L.floor_(L.div(x, 144)) + 1)
	var nv = NAV.get(L.k(i))
	if L.t(nv):
		SFX.play("click")
		return nv.get("id")
	return null

func openProfile(tab = null, _x1 = null, _x2 = null, _x3 = null):
	popup = {"tab": (tab if L.t(tab) else "player"), "sub": null, "delStep": 0}
	SFX.play("click")

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return (popup != null)

func winsOf(Account = null, _x1 = null, _x2 = null, _x3 = null):
	return (Account.get("matchStats").get("wins") if L.t(Account.get("matchStats")) else 0)

func lossesOf(Account = null, _x1 = null, _x2 = null, _x3 = null):
	return (Account.get("matchStats").get("losses") if L.t(Account.get("matchStats")) else 0)

func editBtn(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.25, 0.43, 0.85)
	LG.rectangle("fill", x, y, 40, 40, 8)
	LG.setColor(0.51, 0.78, 0.96)
	LG.rectangle("line", x, y, 40, 40, 8)
	icon("pencil", (x + 4), (y + 4), 32)

func drawPlayerTab(Account = null, p = null, _x1 = null, _x2 = null, _x3 = null):
	var P = PP
	var x = (P.get("x") + 30)
	var y = (P.get("y") + 130)
	var tt = titleById(Account.get("titleId"))
	drawAvatar(Account.get("skinId"), Account.get("playerColor"), x, y, 150)
	editBtn((x + 118), (y + 118))
	LG.setColor(1, 1, 1)
	var pns = L.lmin(1.6, L.div(326, L.lmax(1, LG.getFont().getWidth(Account.get("nickname")))))
	LG.lprint(Account.get("nickname"), (x + 180), ((y + 6) + ((1.6 - pns) * 14)), 0, pns, pns)
	editBtn((x + 520), (y + 4))
	LG.setColor(0.75, 0.79, 0.85)
	LG.lprint(("ID " + L.tostring(L.ssub((Account.get("uuid") if L.t(Account.get("uuid")) else ""), 1, 8))), (x + 182), (y + 50))
	LG.setColor(1, 1, 1)
	if (L.t(UISkin.ready_) and L.t(UISkin.ribbon((x + 176), (y + 80), 330, 64, 3))):
		LG.setColor(0.29, 0.16, 0.12)
	else:
		LG.setColor(0.65, 0.41, 0.09)
		LG.rectangle("fill", (x + 176), (y + 86), 330, 52, 10)
		LG.setColor(1.0, 0.95, 0.66)
	LG.printf(tt.get("name"), (x + 176), (y + 98), 330, "center", 0, 1.0, 1.0)
	editBtn((x + 520), (y + 92))
	LG.setColor(1.0, 0.85, 0.34)
	LG.lprint(("★ Lv." + L.tostring((Account.get("level") if L.t(Account.get("level")) else 1))), (x + 186), (y + 150), 0, 1.1, 1.1)
	icon("medal", (x + 320), (y + 144), 34)
	LG.setColor(1, 1, 1)
	LG.lprint(L.tostring((Account.get("vp") if L.t(Account.get("vp")) else 0)), (x + 358), (y + 150), 0, 1.1, 1.1)
	var w = winsOf(Account)
	var l = lossesOf(Account)
	var rate = (L.floor_((L.div((w * 100), (w + l)) + 0.5)) if ((w + l) > 0) else 0)
	var stats = {1: {1: "승리", 2: L.tostring(w)}, 2: {1: "패배", 2: L.tostring(l)}, 3: {1: "승률", 2: (L.tostring(rate) + "%")}, 4: {1: "최고 점수", 2: L.tostring((Account.get("vpBest") if L.t(Account.get("vpBest")) else 0))}, 5: {1: "수집한 카드", 2: L.tostring((Account.get("cardsCollected") if L.t(Account.get("cardsCollected")) else 0))}, 6: {1: "최고 랭크 점수", 2: L.tostring((Account.get("rankBest") if L.t(Account.get("rankBest")) else 0))}}
	LG.setColor(0.99, 0.91, 0.6)
	LG.lprint("통계", x, (y + 210), 0, 1.2, 1.2)
	for i in L.ipairs(stats):
		var s = stats[i]
		var cx = (x + (L.mod((i - 1), 3) * 196))
		var cy = ((y + 250) + (L.floor_(L.div((i - 1), 3)) * 104))
		LG.setColor(0.1, 0.15, 0.3, 0.96)
		LG.rectangle("fill", cx, cy, 184, 92, 12)
		LG.setColor(0.74, 0.77, 0.84)
		LG.printf(s.get(1), cx, (cy + 12), 184, "center")
		LG.setColor(1, 1, 1)
		LG.printf(s.get(2), cx, (cy + 40), L.div(184, 1.5), "center", 0, 1.5, 1.5)
	if (p.get("sub") == "skin"):
		var sy = (y + 470)
		LG.setColor(0.99, 0.91, 0.6)
		LG.lprint("스킨 선택", x, sy, 0, 1.2, 1.2)
		for i_2 in L.ipairs(SKINS):
			var sk = SKINS[i_2]
			var cx_2 = (x + ((i_2 - 1) * 116))
			var owned = Account.get("ownedSkins").get(L.k(sk.get("id")))
			var sel = (Account.get("skinId") == sk.get("id"))
			drawAvatar(sk.get("id"), Account.get("playerColor"), cx_2, (sy + 40), 104, ({1: 0.61, 2: 0.93, 3: 0.46} if L.t(sel) else {1: 0.58, 2: 0.59, 3: 0.67}))
			LG.setColor(1, 1, 1)
			LG.printf(sk.get("name"), cx_2, (sy + 150), 104, "center")
			if L.t(sel):
				icon("check", (cx_2 + 70), (sy + 36), 34)
			elif (not L.t(owned)):
				LG.setColor(0, 0, 0, 0.55)
				LG.rectangle("fill", cx_2, (sy + 40), 104, 104, 10)
				icon("gem", (cx_2 + 10), (sy + 172), 26)
				LG.setColor(0.71, 0.71, 1.0)
				LG.lprint(L.tostring(sk.get("price")), (cx_2 + 40), (sy + 176))
			else:
				LG.setColor(0.63, 0.92, 0.58)
				LG.printf("보유", cx_2, (sy + 176), 104, "center")
	elif (p.get("sub") == "title"):
		var sy_2 = (y + 470)
		LG.setColor(0.99, 0.91, 0.6)
		LG.lprint("칭호 선택 (승리하면 해금)", x, sy_2, 0, 1.2, 1.2)
		for i_3 in L.ipairs(TITLES):
			var tl = TITLES[i_3]
			var cx_3 = (x + (L.mod((i_3 - 1), 2) * 292))
			var cy_2 = ((sy_2 + 40) + (L.floor_(L.div((i_3 - 1), 2)) * 62))
			var open = (winsOf(Account) >= tl.get("need"))
			var sel_2 = (Account.get("titleId") == tl.get("id"))
			LG.setColor((0.2 if L.t(sel_2) else 0.12), (0.4 if L.t(sel_2) else 0.16), (0.25 if L.t(sel_2) else 0.26))
			LG.rectangle("fill", cx_3, cy_2, 280, 52, 10)
			LG.setColor((tl.get("col").get(1) if L.t(open) else 0.5), (tl.get("col").get(2) if L.t(open) else 0.5), (tl.get("col").get(3) if L.t(open) else 0.55))
			LG.lprint(tl.get("name"), (cx_3 + 14), (cy_2 + 15), 0, 1.1, 1.1)
			if L.t(sel_2):
				icon("check", (cx_3 + 236), (cy_2 + 8), 34)
			elif (not L.t(open)):
				icon("lock", (cx_3 + 180), (cy_2 + 10), 30)
				LG.setColor(0.87, 0.86, 0.87)
				LG.lprint((L.tostring(tl.get("need")) + "승"), (cx_3 + 214), (cy_2 + 16))
	else:
		LG.setColor(0.78, 0.8, 0.87)
		LG.printf("연필 버튼을 눌러 닉네임 · 스킨 · 칭호를 바꿀 수 있습니다.", x, (y + 480), 580, "center")
	LG.setColor(0.56, 0.6, 0.69)
	LG.printf(version, P.get("x"), ((P.get("y") + P.get("h")) - 40), (P.get("w") - 30), "right")

func slider(P = null, y = null, v = null, label = null, _x1 = null, _x2 = null, _x3 = null):
	text(label, (P.get("x") + 44), (y - 14), 120, "left", 1.05, {1: 1, 2: 0.92, 3: 0.7})
	var tx = (P.get("x") + SET_TRACK_X)
	var tw = SET_TRACK_W
	LG.setColor(0.12, 0.07, 0.09)
	LG.rectangle("fill", (tx - 3), (y - 3), (tw + 6), 22, 11)
	LG.setColor(0.32, 0.19, 0.15)
	LG.rectangle("fill", tx, y, tw, 16, 8)
	LG.setColor(1.0, 0.73, 0.24)
	LG.rectangle("fill", tx, y, (tw * v), 16, 8)
	LG.setColor(1, 1, 1, 0.35)
	LG.rectangle("fill", (tx + 4), (y + 2), L.lmax(0, ((tw * v) - 8)), 5, 3)
	var kx = (tx + (tw * v))
	LG.setColor(0, 0, 0, 0.4)
	LG.circle("fill", (kx + 2), (y + 11), 18)
	LG.setColor(0.56, 0.36, 0.16)
	LG.circle("fill", kx, (y + 8), 18)
	LG.setColor(1.0, 0.84, 0.36)
	LG.circle("fill", kx, (y + 8), 14)
	LG.setColor(1, 1, 1, 0.55)
	LG.circle("fill", (kx - 4), (y + 3), 5)
	text((L.tostring(L.floor_(((v * 100) + 0.5))) + "%"), ((tx + tw) + 24), (y - 6), 70, "left", 0.95, {1: 1, 2: 1, 3: 1})

func setBtnRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var P = PP
	return [((P.get("x") + 20) + (L.mod((i - 1), 2) * 306)), ((P.get("y") + 482) + (L.floor_(L.div((i - 1), 2)) * 76)), 294, 62]

func setTribeRect(P = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	return [((P.get("x") + SET_TRACK_X) + ((i - 1) * 84)), (P.get("y") + 380), 60, 60]

func drawSettingsTab(Account = null, p = null, _x1 = null, _x2 = null, _x3 = null):
	var P = PP
	panel((P.get("x") + 20), (P.get("y") + 108), (P.get("w") - 40), 240, "dark")
	text("소리", (P.get("x") + 62), (P.get("y") + 134), 200, "left", 1.1, {1: 1, 2: 0.85, 3: 0.4})
	slider(P, (P.get("y") + 186), (Account.get("sfxVol") if L.t(Account.get("sfxVol")) else 1), "효과음")
	slider(P, (P.get("y") + 242), (Account.get("musicVol") if L.t(Account.get("musicVol")) else 0.7), "음악")
	text("진동", (P.get("x") + 44), (P.get("y") + 286), 120, "left", 1.05, {1: 1, 2: 0.92, 3: 0.7})
	var vOn = (Account.get("vibrateOn") != false)
	button((P.get("x") + SET_TRACK_X), (P.get("y") + 276), 170, 46, ("켜짐" if L.t(vOn) else "꺼짐"), ("green" if L.t(vOn) else "gray"), true, 1.0)
	text("스킬 쓸 때 휴대폰 진동", ((P.get("x") + SET_TRACK_X) + 186), (P.get("y") + 286), 250, "left", 0.85, {1: 0.9, 2: 0.85, 3: 0.75})
	panel((P.get("x") + 20), (P.get("y") + 354), (P.get("w") - 40), 112, "dark")
	text("종족 색", (P.get("x") + 44), (P.get("y") + 392), 120, "left", 1.05, {1: 1, 2: 0.92, 3: 0.7})
	var t = LOV.timer_getTime()
	for i in L.ipairs(TRIBE):
		var tr = TRIBE[i]
		var __m = setTribeRect(P, i)
		var cx = __m[0] if __m.size() > 0 else null
		var cy = __m[1] if __m.size() > 1 else null
		var cw = __m[2] if __m.size() > 2 else null
		var ch = __m[3] if __m.size() > 3 else null
		var on = (Account.get("playerColor") == tr.get("id"))
		if L.t(on):
			LG.setColor(1.0, 0.84, 0.35, (0.35 + (0.2 * sin((t * 4)))))
			LG.circle("fill", (cx + L.div(cw, 2)), (cy + L.div(ch, 2)), (L.div(cw, 2) + 9))
		LG.setColor(0, 0, 0, 0.45)
		LG.circle("fill", ((cx + L.div(cw, 2)) + 2), ((cy + L.div(ch, 2)) + 4), L.div(cw, 2))
		LG.setColor((1 if L.t(on) else 0.55), (0.82 if L.t(on) else 0.4), (0.3 if L.t(on) else 0.18))
		LG.circle("fill", (cx + L.div(cw, 2)), (cy + L.div(ch, 2)), L.div(cw, 2))
		LG.setColor(tr.get("rgb").get(1), tr.get("rgb").get(2), tr.get("rgb").get(3))
		LG.circle("fill", (cx + L.div(cw, 2)), (cy + L.div(ch, 2)), (L.div(cw, 2) - 6))
		LG.setColor(1, 1, 1, 0.35)
		LG.circle("fill", ((cx + L.div(cw, 2)) - 9), ((cy + L.div(ch, 2)) - 10), 8)
		if L.t(on):
			icon("check", (cx + 12), (cy + 11), 36)
	for i_2 in L.ipairs(SET_BTNS):
		var b = SET_BTNS[i_2]
		var __m_2 = setBtnRect(i_2)
		var bx = __m_2[0] if __m_2.size() > 0 else null
		var by = __m_2[1] if __m_2.size() > 1 else null
		var bw = __m_2[2] if __m_2.size() > 2 else null
		var bh = __m_2[3] if __m_2.size() > 3 else null
		var label = b.get("label")
		if (b.get("id") == "logout"):
			label = ("로그아웃 (게스트)" if L.t(Account.get("loggedIn")) else "로그인 (게스트)")
		var kind = ("red" if (b.get("id") == "logout") else ("green" if (b.get("id") == "tutorial") else "blue"))
		button(bx, by, bw, bh, label, kind, true, 1.0)
	var dx = (P.get("x") + 20)
	var dy = (P.get("y") + 714)
	var dl = ("계정 삭제" if (p.get("delStep") == 0) else ("정말 삭제할까요? (한 번 더)" if (p.get("delStep") == 1) else "모든 기록이 지워집니다! 마지막 확인"))
	button(dx, dy, (P.get("w") - 40), 62, dl, "red", true, 1.0)
	panel(dx, (dy + 84), (P.get("w") - 40), 120, "dark")
	text("플레이어 UUID", (dx + 20), (dy + 98), 300, "left", 0.9, {1: 0.8, 2: 0.86, 3: 1})
	LG.setColor(0.09, 0.06, 0.09, 0.9)
	LG.rectangle("fill", (dx + 18), (dy + 134), 430, 50, 10)
	LG.setColor(1, 1, 1)
	LG.printf((Account.get("uuid") if L.t(Account.get("uuid")) else ""), (dx + 26), (dy + 148), L.div(414, 0.85), "left", 0, 0.85, 0.85)
	button((dx + 460), (dy + 132), 120, 54, "복사", "blue", true, 1.0)
	text(version, P.get("x"), ((P.get("y") + P.get("h")) - 44), (P.get("w") - 30), "right", 0.9, {1: 1, 2: 0.9, 3: 0.6})
	if (p.get("sub") == "news"):
		App.UI_drawPanel((P.get("x") + 40), (P.get("y") + 200), (P.get("w") - 80), 560, 16, {1: 0.06, 2: 0.08, 3: 0.14, 4: 0.99}, {1: 0.95, 2: 0.78, 3: 0.28, 4: 1}, 2)
		LG.setColor(0.99, 0.91, 0.6)
		LG.printf("새로운 소식", (P.get("x") + 40), (P.get("y") + 222), (P.get("w") - 80), "center", 0, 1.0, 1.0)
		var nf = LG.getFont()
		for i_3 in L.ipairs(NEWS):
			var ln = NEWS[i_3]
			if (i_3 > 12):
				break
			var isVer = (L.ssub(ln, 1, 1) == "v")
			LG.setColor((1 if L.t(isVer) else 0.88), (0.85 if L.t(isVer) else 0.92), (0.4 if L.t(isVer) else 1))
			var ns = L.lmin(0.9, L.div((P.get("w") - 130), L.lmax(1, nf.getWidth(ln))))
			LG.lprint(ln, (P.get("x") + 64), ((P.get("y") + 266) + ((i_3 - 1) * 36)), 0, ns, ns)
		LG.setColor(0.72, 0.75, 0.81)
		LG.printf("아무 곳이나 눌러 닫기", (P.get("x") + 40), (P.get("y") + 720), (P.get("w") - 80), "center")

func drawProfilePopup(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var p = popup
	if (not L.t(p)):
		return
	var P = PP
	LG.setColor(0, 0, 0, 0.7)
	LG.rectangle("fill", 0, 0, 720, 1280)
	panel(P.get("x"), P.get("y"), P.get("w"), P.get("h"))
	var tabs = {1: {"id": "player", "label": "플레이어"}, 2: {"id": "settings", "label": "설정"}}
	for i in L.ipairs(tabs):
		var tb = tabs[i]
		var tx = ((P.get("x") + 30) + ((i - 1) * 230))
		var on = (p.get("tab") == tb.get("id"))
		button(tx, (P.get("y") + 30), 220, 66, tb.get("label"), ("gold" if L.t(on) else "blue"), true, 1.2)
	var cx = ((P.get("x") + P.get("w")) - 84)
	var cy = (P.get("y") + 26)
	button(cx, cy, 64, 64, "X", "red", true, 1.4)
	if (p.get("tab") == "player"):
		drawPlayerTab(Account, p)
	else:
		drawSettingsTab(Account, p)
	if (promptFor != ""):
		LG.setColor(0, 0, 0, 0.5)
		LG.rectangle("fill", P.get("x"), P.get("y"), P.get("w"), P.get("h"), 20)
		LG.setColor(1, 1, 1)
		LG.printf(("닉네임을 입력하세요 (2~12자)" if (promptFor == "nick") else "쿠폰 코드를 입력하세요"), P.get("x"), (P.get("y") + 170), P.get("w"), "center")

func applyColor(Account = null, color = null, _x1 = null, _x2 = null, _x3 = null):
	Account["playerColor"] = color
	colorDirty = true

func resetAccount(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var keep = {"uuid": Account.get("uuid")}
	var keys = {}
	for k in L.pairs(Account):
		L.tinsert(keys, k)
	for _u in L.ipairs(keys):
		var k_2 = keys[_u]
		Account[L.k(k_2)] = null
	var __a2 = 1
	var __a3 = 0
	var __a4 = 100
	var __a5 = 600
	var __a6 = 20
	Account["level"] = __a2
	Account["exp"] = __a3
	Account["maxExp"] = __a4
	Account["gold"] = __a5
	Account["gems"] = __a6
	var __a7 = 1
	var __a8 = 1
	var __a9 = "Blue"
	Account["stage"] = __a7
	Account["maxStage"] = __a8
	Account["playerColor"] = __a9
	var __a10 = true
	var __a11 = "게스트 계정"
	var __a12 = "사각화(블록)"
	var __a13 = true
	var __a14 = 1
	Account["loggedIn"] = __a10
	Account["provider"] = __a11
	Account["graphicsQuality"] = __a12
	Account["soundEnabled"] = __a13
	Account["aiLevel"] = __a14
	Account["uuid"] = keep.get("uuid")
	resetDirty = true

func profileClick(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var p = popup
	if (not L.t(p)):
		return false
	if (promptFor != ""):
		return true
	var P = PP
	if (p.get("sub") == "news"):
		p["sub"] = null
		return true
	if (L.t(inside(x, y, ((P.get("x") + P.get("w")) - 84), (P.get("y") + 26), 64, 64)) or (not L.t(inside(x, y, P.get("x"), P.get("y"), P.get("w"), P.get("h"))))):
		popup = null
		SaveSystem.save(Account)
		SFX.play("click")
		return true
	var __it15 = {1: "player", 2: "settings"}
	for i in L.ipairs(__it15):
		var id = __it15[i]
		if L.t(inside(x, y, ((P.get("x") + 30) + ((i - 1) * 230)), (P.get("y") + 30), 220, 66)):
			p["tab"] = id
			p["sub"] = null
			p["delStep"] = 0
			SFX.play("click")
			return true
	var bx = (P.get("x") + 30)
	var by = (P.get("y") + 130)
	if (p.get("tab") == "player"):
		if L.t(inside(x, y, (bx + 520), (by + 4), 40, 40)):
			promptFor = "nick"
			LOV.system_textPrompt(Account.get("nickname"), 12)
			return true
		if L.t(inside(x, y, bx, by, 160, 160)):
			p["sub"] = ((null if (p.get("sub") == "skin") else (p.get("sub") == "skin")) if L.t((null if (p.get("sub") == "skin") else (p.get("sub") == "skin"))) else "skin")
			SFX.play("click")
			return true
		if (L.t(inside(x, y, (bx + 520), (by + 92), 40, 40)) or L.t(inside(x, y, (bx + 176), (by + 80), 330, 64))):
			p["sub"] = ((null if (p.get("sub") == "title") else (p.get("sub") == "title")) if L.t((null if (p.get("sub") == "title") else (p.get("sub") == "title"))) else "title")
			SFX.play("click")
			return true
		var sy = (by + 470)
		if (p.get("sub") == "skin"):
			for i_2 in L.ipairs(SKINS):
				var sk = SKINS[i_2]
				var cx = (bx + ((i_2 - 1) * 116))
				if L.t(inside(x, y, cx, (sy + 40), 104, 160)):
					if L.t(Account.get("ownedSkins").get(L.k(sk.get("id")))):
						Account["skinId"] = sk.get("id")
						toast((L.tostring(sk.get("name")) + " 스킨 적용"))
					elif ((Account.get("gems") if L.t(Account.get("gems")) else 0) >= sk.get("price")):
						Account["gems"] = (Account.get("gems") - sk.get("price"))
						Account.get("ownedSkins")[L.k(sk.get("id"))] = true
						Account["skinId"] = sk.get("id")
						toast((L.tostring(sk.get("name")) + " 스킨 구매! (보석 -" + L.tostring(sk.get("price")) + ")"))
						SFX.play("coin")
					else:
						toast(("보석이 부족합니다 (필요 " + L.tostring(sk.get("price")) + "개)"))
					SaveSystem.save(Account)
					return true
		elif (p.get("sub") == "title"):
			for i_3 in L.ipairs(TITLES):
				var tl = TITLES[i_3]
				var cx_2 = (bx + (L.mod((i_3 - 1), 2) * 292))
				var cy = ((sy + 40) + (L.floor_(L.div((i_3 - 1), 2)) * 62))
				if L.t(inside(x, y, cx_2, cy, 280, 52)):
					if (winsOf(Account) >= tl.get("need")):
						Account["titleId"] = tl.get("id")
						toast(("칭호 변경: " + L.tostring(tl.get("name"))))
						SaveSystem.save(Account)
					else:
						toast((L.tostring(tl.get("need")) + "승을 달성하면 해금됩니다"))
					return true
		return true
	var __it16 = {1: "sfxVol", 2: "musicVol"}
	for k in L.ipairs(__it16):
		var key = __it16[k]
		var sy_2 = ((P.get("y") + 186) + ((k - 1) * 56))
		if L.t(inside(x, y, ((P.get("x") + SET_TRACK_X) - 20), (sy_2 - 20), (SET_TRACK_W + 40), 50)):
			var v = L.lmax(0, L.lmin(1, L.div((x - (P.get("x") + SET_TRACK_X)), SET_TRACK_W)))
			Account[L.k(key)] = L.div(L.floor_(((v * 20) + 0.5)), 20)
			if (key == "sfxVol"):
				SFX.volume = (0.55 * Account.get("sfxVol"))
				SFX.play("click")
			return true
	if L.t(inside(x, y, (P.get("x") + SET_TRACK_X), (P.get("y") + 276), 170, 46)):
		Account["vibrateOn"] = (Account.get("vibrateOn") == false)
		SFX.play("click")
		if L.t(Account.get("vibrateOn")):
			LOV.system_vibrate(0.08)
		return true
	for i_4 in L.ipairs(TRIBE):
		var tr = TRIBE[i_4]
		var __m = setTribeRect(P, i_4)
		var tx = __m[0] if __m.size() > 0 else null
		var ty = __m[1] if __m.size() > 1 else null
		var tw = __m[2] if __m.size() > 2 else null
		var th = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, tx, ty, tw, th)):
			applyColor(Account, tr.get("id"))
			SFX.play("click")
			return true
	for i_5 in L.ipairs(SET_BTNS):
		var b = SET_BTNS[i_5]
		var __m_2 = setBtnRect(i_5)
		var rx = __m_2[0] if __m_2.size() > 0 else null
		var ry = __m_2[1] if __m_2.size() > 1 else null
		var rw = __m_2[2] if __m_2.size() > 2 else null
		var rh = __m_2[3] if __m_2.size() > 3 else null
		if L.t(inside(x, y, rx, ry, rw, rh)):
			SFX.play("click")
			if (b.get("id") == "tutorial"):
				Account["tutDone"] = false
				Account["tutStep"] = 1
				popup = null
				toast("튜토리얼을 처음부터 다시 보여 드려요")
			elif (b.get("id") == "lang"):
				toast("다른 언어는 준비 중입니다")
			elif ((b.get("id") == "terms") or (b.get("id") == "privacy")):
				toast((L.tostring(b.get("label")) + " — 준비 중입니다"))
			elif (b.get("id") == "news"):
				p["sub"] = "news"
			elif (b.get("id") == "code"):
				promptFor = "code"
				LOV.system_textPrompt("", 16)
			elif (b.get("id") == "logout"):
				Account["loggedIn"] = (not L.t(Account.get("loggedIn")))
				toast(("게스트로 로그인했습니다" if L.t(Account.get("loggedIn")) else "로그아웃했습니다 (게스트)"))
			return true
	var dx = (P.get("x") + 20)
	var dy = (P.get("y") + 714)
	if L.t(inside(x, y, dx, dy, (P.get("w") - 40), 62)):
		p["delStep"] = (p.get("delStep") + 1)
		if (p.get("delStep") >= 3):
			resetAccount(Account)
			popup = null
			toast("계정을 초기화했습니다")
		SFX.play("click")
		return true
	if L.t(inside(x, y, (dx + 460), (dy + 132), 120, 54)):
		LOV.system_setClipboardText((Account.get("uuid") if L.t(Account.get("uuid")) else ""))
		toast("UUID를 복사했습니다")
		return true
	return true

func update_(dt = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (toastT > 0):
		toastT = (toastT - dt)
	if (promptFor != ""):
		var st = LOV.system_textPromptState()
		if (st != 0):
			var what = promptFor
			promptFor = ""
			if (st == 1):
				var s = LOV.system_textPromptResult()
				if (what == "nick"):
					var n = LOV.system_charLen(s)
					if ((n < 2) or (n > 12)):
						toast("닉네임은 2~12자여야 합니다")
					else:
						Account["nickname"] = s
						toast(("닉네임 변경: " + L.tostring(s)))
						SaveSystem.save(Account)
				else:
					var key = L.supper(s)
					var c = CODES.get(L.k(key))
					if (not L.t(c)):
						toast("올바르지 않은 코드입니다")
					elif L.t(Account.get("redeemedCodes").get(L.k(key))):
						toast("이미 사용한 코드입니다")
					else:
						Account.get("redeemedCodes")[L.k(key)] = true
						Account["gold"] = ((Account.get("gold") if L.t(Account.get("gold")) else 0) + c.get("gold"))
						Account["gems"] = ((Account.get("gems") if L.t(Account.get("gems")) else 0) + c.get("gems"))
						toast(("코드 교환 완료: " + L.tostring(c.get("label"))))
						SFX.play("coin")
						SaveSystem.save(Account)
	if L.t(result):
		result["t"] = (result.get("t") + dt)

func drawToast(W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	if (toastT <= 0):
		return
	var a = L.lmin(1, (toastT * 2))
	var w = 560
	LG.setColor(0.08, 0.1, 0.18, (0.92 * a))
	LG.rectangle("fill", L.div((W - w), 2), (H * 0.42), w, 56, 14)
	LG.setColor(1.0, 0.84, 0.36, a)
	LG.rectangle("line", L.div((W - w), 2), (H * 0.42), w, 56, 14)
	LG.setColor(1, 1, 1, a)
	LG.printf(toastMsg, (L.div((W - w), 2) + 10), ((H * 0.42) + 17), (w - 20), "center")

func applyMatchResult(Account = null, win = null, strong = null, gold = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var res = {"win": win, "gold": (gold if L.t(gold) else 0), "cards": {}, "vpDelta": 0, "rankDelta": 0, "chest": false}
	if L.t(win):
		res["vpDelta"] = (L.random(10, 20) + (4 if L.t(strong) else 0))
		res["rankDelta"] = 1
		Account["rankScore"] = ((Account.get("rankScore") if L.t(Account.get("rankScore")) else 0) + 1)
		Account["rankBest"] = L.lmax((Account.get("rankBest") if L.t(Account.get("rankBest")) else 0), Account.get("rankScore"))
		res["chest"] = addChestWin(Account)
	else:
		res["vpDelta"] = (-L.random(3, 8))
	var before = (Account.get("vp") if L.t(Account.get("vp")) else 0)
	Account["vp"] = L.lmax(0, (before + res.get("vpDelta")))
	res["vpDelta"] = (Account.get("vp") - before)
	Account["vpBest"] = L.lmax((Account.get("vpBest") if L.t(Account.get("vpBest")) else 0), Account.get("vp"))
	res["vpAfter"] = Account.get("vp")
	var defs = HeroInv.UNIT_DEFS
	var i1 = L.random(1, L.length(defs))
	var i2 = L.random(1, (L.length(defs) - 1))
	if (i2 >= i1):
		i2 = (i2 + 1)
	var __it17 = {1: i1, 2: i2}
	for _u in L.ipairs(__it17):
		var idx = __it17[_u]
		var ud = defs.get(L.k(idx))
		var n = (L.random(3, 6) if L.t(win) else L.random(1, 2))
		var prog = Account.get("unitProgress").get(L.k(ud.get("id")))
		prog["cards"] = (prog.get("cards") + n)
		Account["cardsCollected"] = ((Account.get("cardsCollected") if L.t(Account.get("cardsCollected")) else 0) + n)
		var need = HeroInv.getUnitLevelUpCost(prog)[0]
		L.tinsert(res.get("cards"), {"id": ud.get("id"), "name": ud.get("name"), "n": n, "cards": prog.get("cards"), "need": need, "level": prog.get("level"), "color": ud.get("color")})
	return res

func openResult(res = null, oppName = null, _x1 = null, _x2 = null, _x3 = null):
	result = {"res": res, "t": 0, "claimed": false, "claimT": 0, "opp": (oppName if L.t(oppName) else "")}

func laurel(cx = null, cy = null, r = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(col.get(1), col.get(2), col.get(3))
	for side in L.irange((-1), 1, 2):
		for k in range(0, int(6) + 1):
			var ang = (L.div(PI, 2) + (side * (0.35 + (k * 0.36))))
			var lx = (cx + (cos(ang) * r))
			var ly = (cy + ((sin(ang) * r) * 0.92))
			LG.push()
			LG.translate(lx, ly)
			LG.rotate((ang + (side * 0.9)))
			LG.ellipse("fill", 0, 0, 16, 7)
			LG.pop()

func drawUnitMini(unitId = null, cx = null, cy = null, color = null, _x1 = null, _x2 = null, _x3 = null):
	var set = TeamArt.get_((color if L.t(color) else "Blue"))
	if (not L.t(set)):
		return
	var kind = TeamArt.unitKind(unitId)
	var u = set.get("units").get(L.k(kind))
	var anim = ((u.get("idle") if L.t(u.get("idle")) else u.get("run")) if L.t(u) else u)
	if L.t(anim):
		LG.setColor(1, 1, 1)
		TeamArt.drawAnim(anim, cx, cy, 1, (TeamArt.kindScale(kind) * 0.9), LOV.timer_getTime(), 8)

func drawResult(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var R = result
	if (not L.t(R)):
		return
	var res = R.get("res")
	var W = 720
	var H = 1280
	var win = res.get("win")
	var t = R.get("t")
	for i in range(0, int(31) + 1):
		var k = L.div(i, 31)
		if L.t(win):
			LG.setColor((0.14 - (k * 0.06)), (0.22 - (k * 0.09)), (0.48 - (k * 0.19)), 0.97)
		else:
			LG.setColor((0.66 - (k * 0.26)), (0.16 - (k * 0.06)), (0.18 - (k * 0.06)), 0.97)
		LG.rectangle("fill", 0, (i * 40), W, 41)
	LG.setColor(1, 1, 1, 0.05)
	for k_2 in range(0, int(11) + 1):
		var a = ((t * 0.2) + L.div((k_2 * PI), 6))
		LG.polygon("fill", L.div(W, 2), 200, (L.div(W, 2) + (cos(a) * 1300)), (200 + (sin(a) * 1300)), (L.div(W, 2) + (cos((a + 0.18)) * 1300)), (200 + (sin((a + 0.18)) * 1300)))
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", 0, 0, W, 56)
	LG.setColor(1, 1, 1)
	if L.t(UISkin.ready_):
		UISkin.icon("gold", 24, 10, 36)
	LG.setColor(1.0, 0.88, 0.39)
	LG.lprint(L.tostring((Account.get("gold") if L.t(Account.get("gold")) else 0)), 66, 18, 0, 1.1, 1.1)
	icon("gem", 220, 12, 32)
	LG.setColor(0.71, 0.71, 1.0)
	LG.lprint(L.tostring((Account.get("gems") if L.t(Account.get("gems")) else 0)), 258, 18, 0, 1.1, 1.1)
	icon("medal", ((W - 300) + 20), 10, 36)
	LG.setColor(1, 1, 1)
	LG.lprint(L.tostring((Account.get("vp") if L.t(Account.get("vp")) else 0)), ((W - 258) + 20), 18, 0, 1.1, 1.1)
	icon("trophy", ((W - 160) + 20), 10, 36)
	LG.lprint(L.tostring((Account.get("rankScore") if L.t(Account.get("rankScore")) else 0)), ((W - 118) + 20), 18, 0, 1.1, 1.1)
	var pop = L.lmin(1, (t * 3))
	var sc = ((3.4 * (0.6 + (0.4 * pop))) + (0.15 * L.lmax(0, (1 - abs(((t * 3) - 1))))))
	LG.setColor(0, 0, 0, 0.5)
	LG.printf(("승리" if L.t(win) else "패배"), (0 + 4), (100 + 5), L.div(W, sc), "center", 0, sc, sc)
	LG.setColor((1 if L.t(win) else 1), (0.88 if L.t(win) else 0.55), (0.3 if L.t(win) else 0.5))
	LG.printf(("승리" if L.t(win) else "패배"), 0, 100, L.div(W, sc), "center", 0, sc, sc)
	if (R.get("opp") != ""):
		LG.setColor(0.92, 0.9, 0.93, 0.8)
		LG.printf(("VS " + L.tostring(R.get("opp"))), 40, 232, L.div((W - 80), 1.0), "center", 0, 1.0, 1.0)
	var cx = L.div(W, 2)
	var cy = 370
	laurel(cx, cy, 70, ({1: 0.95, 2: 0.78, 3: 0.25} if L.t(win) else {1: 0.6, 2: 0.55, 3: 0.5}))
	icon("medal", (cx - 40), (cy - 52), 80)
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (cx - 70), (cy + 72), 140, 46, 14)
	LG.setColor((0.5 if (res.get("vpDelta") >= 0) else 1), (1 if (res.get("vpDelta") >= 0) else 0.45), (0.6 if (res.get("vpDelta") >= 0) else 0.45))
	LG.printf((L.tostring(("+" if (res.get("vpDelta") >= 0) else "")) + L.tostring(res.get("vpDelta"))), (cx - 70), (cy + 76), L.div(140, 1.6), "center", 0, 1.6, 1.6)
	LG.setColor(1, 1, 1, 0.85)
	LG.printf(("승리 포인트 " + L.tostring((res.get("vpAfter") if L.t(res.get("vpAfter")) else 0))), (cx - 120), (cy + 126), 240, "center")
	LG.setColor(1, 1, 1)
	if L.t(UISkin.ready_):
		UISkin.icon("gold", (cx - 120), (cy + 160), 40)
	LG.setColor(1.0, 0.88, 0.39)
	LG.lprint(("+" + L.tostring(res.get("gold"))), (cx - 74), (cy + 168), 0, 1.2, 1.2)
	if L.t(win):
		icon("trophy", (cx + 30), (cy + 158), 40)
		LG.setColor(1, 1, 1)
		LG.lprint(("+" + L.tostring(res.get("rankDelta"))), (cx + 76), (cy + 168), 0, 1.2, 1.2)
	var px = 40
	var py = 640
	var pw = 640
	var ph = 420
	App.UI_drawPanel(px, py, pw, ph, 18, {1: 0.08, 2: 0.06, 3: 0.14, 4: 0.85}, ({1: 0.85, 2: 0.65, 3: 1.0, 4: 0.9} if L.t(win) else {1: 1.0, 2: 0.5, 3: 0.5, 4: 0.9}), 2)
	LG.setColor(1.0, 0.92, 0.62)
	LG.printf(("승리 팩" if L.t(win) else "패배 팩"), px, (py + 18), L.div(pw, 1.3), "center", 0, 1.3, 1.3)
	var items = {}
	var __it18 = res.get("cards")
	for _u in L.ipairs(__it18):
		var c = __it18[_u]
		L.tinsert(items, c)
	for i_2 in L.ipairs(items):
		var c_2 = items[i_2]
		var delay = (0.4 + (i_2 * 0.25))
		var a_2 = L.lmax(0, L.lmin(1, ((t - delay) * 3)))
		var ix = ((px + 30) + ((i_2 - 1) * 200))
		var iy = (py + 70)
		LG.setColor((c_2.get("color").get(1) * 0.5), (c_2.get("color").get(2) * 0.5), (c_2.get("color").get(3) * 0.5), (0.95 * a_2))
		LG.rectangle("fill", ix, (iy + ((1 - a_2) * 30)), 180, 230, 14)
		LG.setColor(c_2.get("color").get(1), c_2.get("color").get(2), c_2.get("color").get(3), a_2)
		LG.setLineWidth(3)
		LG.rectangle("line", ix, (iy + ((1 - a_2) * 30)), 180, 230, 14)
		LG.setLineWidth(1)
		if (a_2 > 0.5):
			drawUnitMini(c_2.get("id"), (ix + 90), (iy + 140), Account.get("playerColor"))
		LG.setColor(1, 1, 1, a_2)
		LG.printf(("Lv." + L.tostring(c_2.get("level"))), (ix + 8), (iy + 8), 80, "left")
		LG.setColor(0.61, 0.93, 0.46, a_2)
		LG.printf(("+" + L.tostring(c_2.get("n"))), (ix + 90), (iy + 6), L.div(80, 1.3), "right", 0, 1.3, 1.3)
		LG.setColor(0.08, 0.09, 0.17, a_2)
		LG.rectangle("fill", (ix + 10), (iy + 196), 160, 22, 8)
		LG.setColor(0.42, 0.77, 0.95, a_2)
		LG.rectangle("fill", (ix + 10), (iy + 196), (160 * L.lmin(1, L.div(c_2.get("cards"), L.lmax(1, c_2.get("need"))))), 22, 8)
		LG.setColor(1, 1, 1, a_2)
		LG.printf((L.tostring(c_2.get("cards")) + "/" + L.tostring(c_2.get("need"))), (ix + 10), (iy + 199), 160, "center")
		LG.printf(c_2.get("name"), ix, (iy + 238), L.div(180, 0.85), "center", 0, 0.85, 0.85)
	var ga = L.lmax(0, L.lmin(1, ((t - 1.0) * 3)))
	var gx = (px + 450)
	var gy = (py + 90)
	icon("bag", (gx + 10), (gy + ((1 - ga) * 30)), 140, ga)
	LG.setColor(1.0, 0.88, 0.39, ga)
	LG.printf(("+" + L.tostring(res.get("gold"))), gx, (gy + 150), L.div(160, 1.3), "center", 0, 1.3, 1.3)
	if L.t(res.get("chest")):
		LG.setColor(1.0, 0.84, 0.37, ga)
		LG.printf("보물 상자 +1", (gx - 20), (gy + 196), 200, "center")
	if L.t(res.get("building")):
		LG.setColor(0.62, 0.88, 0.96, ga)
		LG.printf((L.tostring(res.get("building").get("name")) + " 카드 +" + L.tostring(res.get("building").get("n"))), (gx - 30), (gy + 222), 220, "center")
	if (not L.t(R.get("claimed"))):
		var b = RES_CLAIM
		var p = (0.5 + (0.5 * sin((t * 4))))
		LG.setColor(0.64, 0.41, 0.92, (0.25 + (0.2 * p)))
		LG.rectangle("fill", (b.get("x") - 10), (b.get("y") - 10), (b.get("w") + 20), (b.get("h") + 20), 24)
		LG.setColor(0.13, 0.16, 0.42)
		LG.rectangle("fill", b.get("x"), (b.get("y") + 6), b.get("w"), b.get("h"), 18)
		LG.setColor(0.57, 0.34, 0.85)
		LG.rectangle("fill", b.get("x"), b.get("y"), b.get("w"), b.get("h"), 18)
		LG.setColor(0.79, 0.57, 1.0)
		LG.rectangle("fill", (b.get("x") + 8), (b.get("y") + 6), (b.get("w") - 16), 14, 8)
		LG.setColor(1, 1, 1)
		LG.printf("받기", b.get("x"), (b.get("y") + 22), L.div(b.get("w"), 1.8), "center", 0, 1.8, 1.8)
	else:
		var b_2 = RES_CONT
		App.UI_drawButton(b_2.get("x"), b_2.get("y"), b_2.get("w"), b_2.get("h"), "계속", {1: 0.25, 2: 0.43, 3: 0.85}, {1: 1, 2: 1, 3: 1}, App.UI_isHovered(b_2.get("x"), b_2.get("y"), b_2.get("w"), b_2.get("h"), false), false, 14, 1.4)
		var k_3 = L.lmin(1, (R.get("claimT") * 2))
		if (k_3 < 1):
			for i_3 in range(1, int(8) + 1):
				var sx = ((px + 530) + (cos(i_3) * 60))
				var sy = ((py + 170) + (sin((i_3 * 2)) * 40))
				var ex = 66
				var ey = 28
				LG.setColor(1.0, 0.84, 0.35, (1 - k_3))
				LG.circle("fill", (sx + ((ex - sx) * k_3)), (sy + ((ey - sy) * k_3)), 10)

func resultClick(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var R = result
	if (not L.t(R)):
		return null
	if (R.get("t") < 0.6):
		return "wait"
	if (not L.t(R.get("claimed"))):
		var b = RES_CLAIM
		if L.t(inside(x, y, b.get("x"), b.get("y"), b.get("w"), b.get("h"))):
			R["claimed"] = true
			R["claimT"] = 0
			SFX.play("coin")
		return "wait"
	var b_2 = RES_CONT
	if L.t(inside(x, y, b_2.get("x"), b_2.get("y"), b_2.get("w"), b_2.get("h"))):
		result = null
		return "continue"
	return "wait"

func updateResult(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(result) and L.t(result.get("claimed"))):
		result["claimT"] = (result.get("claimT") + dt)

func kit(_x1 = null, _x2 = null, _x3 = null):
	if (not L.t(kitImg)):
		kitImg = {"panel": img("art/ui/army_panel.png"), "card": img("art/ui/army_card.png"), "icons": {}}
		var __it19 = {1: "gold_pack", 2: "hero_cards", 3: "unit_kit", 4: "pet_food", 5: "chest", 6: "epic_gear", 7: "pet_egg", 8: "gems", 9: "medal1", 10: "medal2", 11: "medal3", 12: "trophy"}
		for _u in L.ipairs(__it19):
			var n = __it19[_u]
			kitImg.get("icons")[L.k(n)] = img(("art/ui/shop_" + L.tostring(n) + ".png"))
		if L.t(kitImg.get("panel")):
			kitImg.get("panel").setFilter("linear", "linear")
		if L.t(kitImg.get("card")):
			kitImg.get("card").setFilter("linear", "linear")
		var __it20 = kitImg.get("icons")
		for _u_2 in L.pairs(__it20):
			var im = __it20[_u_2]
			im.setFilter("linear", "linear")
	return kitImg

func frame(im = null, x = null, y = null, w = null, h = null, cs = null, d = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(im)):
		return false
	var __m = im.getDimensions()
	var iw = __m[0] if __m.size() > 0 else null
	var ih = __m[1] if __m.size() > 1 else null
	var c = L.floor_((L.lmin(iw, ih) * cs))
	d = L.lmin(d, L.div(w, 2), L.div(h, 2))
	var k = L.div(d, c)
	var mw = (iw - (c * 2))
	var mh = (ih - (c * 2))
	var sxm = L.div((w - (d * 2)), mw)
	var sym = L.div((h - (d * 2)), mh)
	var key = (L.tostring(L.tostring(iw)) + "x" + L.tostring(L.tostring(ih)) + ":" + L.tostring(c))
	if (not L.t(frameQuads.get(L.k(key)))):
		var t = {}
		var xs = {1: {1: 0, 2: c}, 2: {1: c, 2: mw}, 3: {1: (iw - c), 2: c}}
		var ys = {1: {1: 0, 2: c}, 2: {1: c, 2: mh}, 3: {1: (ih - c), 2: c}}
		for r in range(1, int(3) + 1):
			t[r] = {}
			for cc in range(1, int(3) + 1):
				t.get(r)[cc] = LG.newQuad(xs.get(cc).get(1), ys.get(r).get(1), xs.get(cc).get(2), ys.get(r).get(2), iw, ih)
		frameQuads[L.k(key)] = t
	var t_2 = frameQuads.get(L.k(key))
	var dx = {1: x, 2: (x + d), 3: ((x + w) - d)}
	var dy = {1: y, 2: (y + d), 3: ((y + h) - d)}
	var scx = {1: k, 2: sxm, 3: k}
	var scy = {1: k, 2: sym, 3: k}
	for r_2 in range(1, int(3) + 1):
		for cc_2 in range(1, int(3) + 1):
			LG.draw(im, t_2.get(r_2).get(cc_2), dx.get(cc_2), dy.get(r_2), 0, scx.get(cc_2), scy.get(r_2))
	return true

func text(txt = null, x = null, y = null, w = null, align = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	sc = (sc if L.t(sc) else 1)
	LG.setColor(0, 0, 0, 0.75)
	LG.printf(txt, (x + 2), (y + 2), L.div(w, sc), (align if L.t(align) else "left"), 0, sc, sc)
	LG.setColor((col.get(1) if L.t(col) else 1), (col.get(2) if L.t(col) else 1), (col.get(3) if L.t(col) else 1), (col.get(4) if L.t(col) else 1))
	LG.printf(txt, x, y, L.div(w, sc), (align if L.t(align) else "left"), 0, sc, sc)

func panel(x = null, y = null, w = null, h = null, tone = null, _x1 = null, _x2 = null, _x3 = null):
	var K = kit()
	LG.setColor(0, 0, 0, 0.4)
	LG.rectangle("fill", (x + 3), (y + 7), w, h, 18)
	if (tone == "dark"):
		LG.setColor(0.71, 0.69, 0.77)
	elif (tone == "hi"):
		LG.setColor(1.0, 1.0, 0.89)
	else:
		LG.setColor(1, 1, 1)
	var d = L.lmin(46, (h * 0.32))
	if ((w < 420) or (h < 200)):
		d = L.lmin(d, 26)
	if (not L.t(frame(K.get("panel"), x, y, w, h, 0.22, d))):
		LG.setColor(0.31, 0.19, 0.14)
		LG.rectangle("fill", x, y, w, h, 14)
		LG.setColor(0.95, 0.79, 0.31)
		LG.setLineWidth(3)
		LG.rectangle("line", x, y, w, h, 14)
		LG.setLineWidth(1)

func button(x = null, y = null, w = null, h = null, label = null, kind = null, enabled = null, sc = null, _x1 = null, _x2 = null, _x3 = null):
	var c = (BTN.get(L.k(kind)) if L.t(BTN.get(L.k(kind))) else BTN.get("gold"))
	if (enabled == false):
		c = {1: (c.get(1) * 0.55), 2: (c.get(2) * 0.55), 3: (c.get(3) * 0.55)}
	var hov = (App.UI_isHovered(x, y, w, h, true) if (enabled != false) else (enabled != false))
	var oy = (3 if (L.t(hov) and L.t(LOV.mouse_isDown(1))) else 0)
	LG.setColor(0, 0, 0, 0.45)
	LG.rectangle("fill", (x + 2), (y + 6), w, h, 14)
	LG.setColor((c.get(1) * 0.6), (c.get(2) * 0.6), (c.get(3) * 0.6))
	LG.rectangle("fill", x, (y + oy), w, h, 14)
	LG.setColor(c.get(1), c.get(2), c.get(3))
	LG.rectangle("fill", (x + 3), ((y + 3) + oy), (w - 6), (h - 9), 12)
	LG.setColor(1, 1, 1, (0.38 if L.t(hov) else 0.28))
	LG.rectangle("fill", (x + 8), ((y + 6) + oy), (w - 16), ((h - 12) * 0.38), 8)
	LG.setColor(0.27, 0.15, 0.11, 0.9)
	LG.setLineWidth(2)
	LG.rectangle("line", x, (y + oy), w, h, 14)
	LG.setLineWidth(1)
	var fh = LG.getFont().getHeight()
	sc = (sc if L.t(sc) else 1.2)
	var lines = 1
	var nl = L.sfind(label, "\n", 1, true)[0]
	if L.t(nl):
		lines = 2
	text(label, x, ((((y + oy) + L.div(h, 2)) - L.div(((fh * sc) * lines), 2)) - 2), w, "center", sc, ({1: 0.85, 2: 0.85, 3: 0.85} if (enabled == false) else {1: 1, 2: 1, 3: 1}))

func bar(x = null, y = null, w = null, h = null, ratio = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.08, 0.09, 0.17, 0.95)
	LG.rectangle("fill", x, y, w, h, L.div(h, 2))
	var r = L.lmax(0, L.lmin(1, ratio))
	if (r > 0):
		LG.setColor(col.get(1), col.get(2), col.get(3))
		LG.rectangle("fill", (x + 2), (y + 2), L.lmax((h - 4), ((w - 4) * r)), (h - 4), L.div((h - 4), 2))
		LG.setColor(1, 1, 1, 0.25)
		LG.rectangle("fill", (x + 4), (y + 3), L.lmax(0, ((w - 8) * r)), ((h - 4) * 0.35), 3)

func drawScreenBg(_x1 = null, _x2 = null, _x3 = null):
	LG.clear(0.14, 0.11, 0.2)
	for i in range(0, int(15) + 1):
		LG.setColor((0.16 + (i * 0.003)), (0.13 + (i * 0.003)), (0.24 + (i * 0.002)), 1)
		LG.rectangle("fill", 0, (i * 80), 720, 81)
	LG.setColor(1, 1, 1, 0.035)
	for i_2 in L.irange((-6), 18, 1):
		LG.polygon("fill", (i_2 * 90), 0, ((i_2 * 90) + 40), 0, ((i_2 * 90) - 600), 1280, ((i_2 * 90) - 640), 1280)

func shortNum(n = null, _x1 = null, _x2 = null, _x3 = null):
	n = (n if L.t(n) else 0)
	if (n >= 1000000):
		return L.format("%.1fM", [L.div(n, 1000000)])
	if (n >= 10000):
		return L.format("%.1fk", [L.div(n, 1000)])
	if (n >= 1000):
		return L.format("%.2fk", [L.div(n, 1000)])
	return L.tostring(L.floor_(n))

func drawTopBar(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var U = (ui if L.t(ui) else {})
	LG.setColor(0.11, 0.11, 0.19, 0.96)
	LG.rectangle("fill", 0, 96, 720, (SCREEN_TOP - 96))
	LG.setColor(0.99, 0.81, 0.34, 0.5)
	LG.rectangle("fill", 0, (SCREEN_TOP - 4), 720, 4)
	LG.setColor(1, 1, 1)
	if L.t(U.get("barTop")):
		LG.draw(U.get("barTop"), 0, (-4), 0, L.div(720, U.get("barTop").getWidth()), L.div(104, U.get("barTop").getHeight()))
	var fh = LG.getFont().getHeight()
	if L.t(U.get("level")):
		LG.setColor(1, 1, 1)
		LG.draw(U.get("level"), 12, 14, 0, L.div(66, U.get("level").getWidth()), L.div(66, U.get("level").getHeight()))
	text(L.tostring((Account.get("level") if L.t(Account.get("level")) else 1)), 12, ((14 + 33) - L.div((fh * 1.2), 2)), 66, "center", 1.2)
	var pill = func(px = null, icon_2 = null, txt = null, col = null, _x1 = null, _x2 = null, _x3 = null):
		var w = 228
		var h = 62
		LG.setColor(1, 1, 1)
		if L.t(U.get("pill")):
			LG.draw(U.get("pill"), px, 16, 0, L.div(w, U.get("pill").getWidth()), L.div(h, U.get("pill").getHeight()))
		if L.t(icon_2):
			LG.draw(icon_2, (px - 2), 12, 0, L.div(70, icon_2.getWidth()), L.div(70, icon_2.getHeight()))
		text(txt, (px + (w * 0.22)), ((16 + L.div(h, 2)) - L.div((fh * 1.15), 2)), (w * 0.58), "center", 1.15, col)
	pill.call(150, U.get("gold"), shortNum((Account.get("gold") if L.t(Account.get("gold")) else 0)), {1: 1.0, 2: 0.88, 3: 0.39})
	pill.call(440, U.get("gem"), shortNum((Account.get("gems") if L.t(Account.get("gems")) else 0)), {1: 0.92, 2: 0.78, 3: 1.0})

func tabRect(n = null, i = null, _x1 = null, _x2 = null, _x3 = null):
	var gap = 12
	var w = L.lmin(290, L.div((680 - ((n - 1) * gap)), n))
	var x0 = (360 - L.div(((n * w) + ((n - 1) * gap)), 2))
	return [(x0 + ((i - 1) * (w + gap))), 104, w, 62]

func drawTabs(tabs = null, active = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(tabs):
		var tb = tabs[i]
		var __m = tabRect(L.length(tabs), i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		var on = (tb.get("id") == active)
		var tsc = (1.15 if (L.length(tabs) >= 3) else 1.35)
		var lw = LG.getFont().getWidth(tb.get("label"))
		if ((lw * tsc) > (w - 16)):
			tsc = L.div((w - 16), L.lmax(1, lw))
		button(x, y, w, h, tb.get("label"), ("gold" if L.t(on) else "blue"), true, tsc)
		if (not L.t(on)):
			LG.setColor(0, 0, 0, 0.25)
			LG.rectangle("fill", x, y, w, h, 14)

func tabHit(tabs = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(tabs):
		var tb = tabs[i]
		var __m = tabRect(L.length(tabs), i)
		var tx = __m[0] if __m.size() > 0 else null
		var ty = __m[1] if __m.size() > 1 else null
		var tw = __m[2] if __m.size() > 2 else null
		var th = __m[3] if __m.size() > 3 else null
		if ((((x >= tx) and (x <= (tx + tw))) and (y >= ty)) and (y <= (ty + th))):
			return tb.get("id")
	return null

func drawTitle(txt = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(UISkin.ready_):
		LG.setColor(1, 1, 1)
		UISkin.ribbon(160, 100, 400, 70, 3)
	var fh = LG.getFont().getHeight()
	text(txt, 160, ((135 - L.div((fh * 1.45), 2)) - 4), 400, "center", 1.45)

