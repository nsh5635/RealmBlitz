extends Node
## title_screen.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var BG
var LOGO
var bgImg
var logoImg


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	BG = "art/ui/title_bg.jpg"
	LOGO = "art/ui/logo_deckhold.png"
	bgImg = null
	logoImg = null

func loadImg(path = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(LOV.filesystem_getInfo(path)):
		var __m = L.pcall(Callable(LG, "newImage"), [path])
		var ok = __m[0] if __m.size() > 0 else null
		var im = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(im)):
			return im
	return false

func easeOutBack(x = null, _x1 = null, _x2 = null, _x3 = null):
	var c1 = 1.70158
	var c3 = (c1 + 1)
	return ((1 + (c3 * pow((x - 1), 3))) + (c1 * pow((x - 1), 2)))

func outlined(txt = null, y = null, W = null, sc = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.08, 0.12, 0.3, (0.9 * a))
	var __it1 = {1: {1: (-3), 2: 0}, 2: {1: 3, 2: 0}, 3: {1: 0, 2: (-3)}, 4: {1: 0, 2: 3}, 5: {1: (-2), 2: (-2)}, 6: {1: 2, 2: 2}, 7: {1: (-2), 2: 2}, 8: {1: 2, 2: (-2)}}
	for _u in L.ipairs(__it1):
		var o = __it1[_u]
		LG.printf(txt, o.get(1), (y + o.get(2)), L.div(W, sc), "center", 0, sc, sc)
	LG.setColor(1, 1, 1, a)
	LG.printf(txt, 0, y, L.div(W, sc), "center", 0, sc, sc)

func draw_(W = null, H = null, t = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	if (bgImg == null):
		bgImg = loadImg(BG)
	if (logoImg == null):
		logoImg = loadImg(LOGO)
	LG.setColor(0, 0, 0, a)
	LG.rectangle("fill", 0, 0, W, H)
	var bg = bgImg
	if L.t(bg):
		var iw = bg.getWidth()
		var ih = bg.getHeight()
		var zoom = (1 + (L.lmin(1, L.div(t, 24)) * 0.05))
		var s = (L.lmax(L.div(W, iw), L.div(H, ih)) * zoom)
		LG.setColor(1, 1, 1, a)
		LG.draw(bg, L.div((W - (iw * s)), 2), ((H - (ih * s)) * 0.55), 0, s, s)
	for i in range(1, int(9) + 1):
		var x = L.mod((i * 173), W)
		var y = (40 + L.mod((i * 97), L.floor_((H * 0.3))))
		var tw = L.div((sin(((t * 2.2) + (i * 1.7))) + 1), 2)
		LG.setColor(1, 0.97, 0.8, ((0.55 * tw) * a))
		LG.circle("fill", x, y, (2 + (2 * tw)))
	var steps = 10
	for k in range(0, int((steps - 1)) + 1):
		LG.setColor(0.02, 0.04, 0.12, ((0.3 * L.div((k + 1), steps)) * a))
		LG.rectangle("fill", 0, ((H * 0.8) + ((k * H) * 0.02)), W, ((H * 0.02) + 1))
	var lg = logoImg
	if L.t(lg):
		var p = L.lmin(1, L.lmax(0, L.div((t - 0.15), 0.6)))
		var k_2 = (0.55 + (0.45 * easeOutBack(p)))
		var lw = (W * 0.74)
		var s_2 = (L.div(lw, lg.getWidth()) * k_2)
		var cx = L.div(W, 2)
		var cy = ((H * 0.135) + (sin((t * 1.8)) * 5))
		LG.setColor(1, 1, 1, (a * p))
		LG.draw(lg, (cx - L.div((lg.getWidth() * s_2), 2)), (cy - L.div((lg.getHeight() * s_2), 2)), 0, s_2, s_2)
	if (t > 0.8):
		var blink = (0.55 + (0.45 * sin((t * 3.2))))
		outlined("화면을 터치하세요", (H * 0.885), W, 1.25, (a * blink))

