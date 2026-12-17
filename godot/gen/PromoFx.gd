extends Node
## promo_fx.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var W
var H
var CX
var CY
var CW
var CH
var T_FLY
var T_CHARGE
var T_FLASH
var T_DONE
var state
var imgs


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	W = 720
	H = 1280
	CX = 360
	CY = 560
	CW = 300
	CH = 420
	T_FLY = {1: 0.55, 2: 0.75, 3: 0.95}
	T_CHARGE = 1.05
	T_FLASH = 1.75
	T_DONE = 2.9
	state = null
	imgs = {}

func img(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (imgs.get(L.k(path)) == null):
		imgs[L.k(path)] = false
		if L.t(LOV.filesystem_getInfo(path)):
			var __m = L.pcall(Callable(LG, "newImage"), [path])
			var ok = __m[0] if __m.size() > 0 else null
			var im = __m[1] if __m.size() > 1 else null
			if (L.t(ok) and L.t(im)):
				im.setFilter("linear", "linear")
				imgs[L.k(path)] = im
	return (imgs.get(L.k(path)) if L.t(imgs.get(L.k(path))) else null)

func cardImg(id = null, g = null, _x1 = null, _x2 = null, _x3 = null):
	var p = ("art/cards/" + L.tostring(id) + "_g" + L.tostring(L.tostring(g)) + ".png")
	if (not L.t(LOV.filesystem_getInfo(p))):
		p = ("art/cards/" + L.tostring(id) + "_g1.png")
	return img(p)

func clamp_(x = null, _x1 = null, _x2 = null, _x3 = null):
	return L.lmax(0, L.lmin(1, x))

func easeOut(t = null, _x1 = null, _x2 = null, _x3 = null):
	t = clamp_(t)
	return (1 - (((1 - t) * (1 - t)) * (1 - t)))

func easeIn(t = null, _x1 = null, _x2 = null, _x3 = null):
	t = clamp_(t)
	return ((t * t) * t)

func start(id = null, fromG = null, toG = null, name = null, _x1 = null, _x2 = null, _x3 = null):
	var parts = {}
	for k in range(1, int(46) + 1):
		var a = (((L.div(k, 46) * PI) * 2) + (L.random() * 0.3))
		var sp = (260 + (L.random() * 520))
		L.tinsert(parts, {"a": a, "sp": sp, "r": (3 + (L.random() * 6)), "life": (0.8 + (L.random() * 0.9)), "spin": (L.random() * 6)})
	state = {"id": id, "from": fromG, "to": toG, "name": (name if L.t(name) else id), "t": 0, "hit": {}, "flashed": false, "parts": parts}

func startBuilding(pathFrom = null, pathTo = null, name = null, toLv = null, stageName = null, _x1 = null, _x2 = null, _x3 = null):
	start("", 4, 4, name)
	var st = state
	st["bld"] = true
	st["pathFrom"] = pathFrom
	st["pathTo"] = pathTo
	st["toLv"] = toLv
	st["stageName"] = (stageName if L.t(stageName) else "")

func active(_x1 = null, _x2 = null, _x3 = null):
	return (state != null)

func tap(_x1 = null, _x2 = null, _x3 = null):
	var s = state
	if (not L.t(s)):
		return false
	if (s.get("t") < T_DONE):
		if (s.get("t") < T_FLASH):
			s["t"] = (T_FLASH - 0.01)
		else:
			s["t"] = T_DONE
		return true
	state = null
	return true

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	var s = state
	if (not L.t(s)):
		return
	var before = s.get("t")
	s["t"] = (s.get("t") + dt)
	for i in range(1, int(3) + 1):
		if ((before < T_FLY.get(i)) and (s.get("t") >= T_FLY.get(i))):
			Haptics.play("scrollEdge")
			SFX.play("hit")
	if ((before < T_CHARGE) and (s.get("t") >= T_CHARGE)):
		SFX.play("click")
	if ((before < T_FLASH) and (s.get("t") >= T_FLASH)):
		Haptics.play("towerDown")
		SFX.play("boom")
		SFX.play("coin")

func frameCard(im = null, g = null, x = null, y = null, w = null, h = null, rot = null, sx = null, glow = null, _x1 = null, _x2 = null, _x3 = null):
	var gi = CardGrade.info(g)
	LG.push()
	LG.translate(x, y)
	LG.rotate((rot if L.t(rot) else 0))
	LG.scale((sx if L.t(sx) else 1), 1)
	LG.setColor(0, 0, 0, 0.35)
	LG.rectangle("fill", (L.div((-w), 2) + 8), (L.div((-h), 2) + 12), w, h, 22)
	LG.setColor(gi.get("color").get(1), gi.get("color").get(2), gi.get("color").get(3))
	LG.rectangle("fill", L.div((-w), 2), L.div((-h), 2), w, h, 22)
	LG.setColor(1.0, 0.84, 0.43)
	LG.setLineWidth(5)
	LG.rectangle("line", (L.div((-w), 2) + 4), (L.div((-h), 2) + 4), (w - 8), (h - 8), 18)
	LG.setLineWidth(1)
	LG.setColor(0.96, 0.91, 0.8)
	LG.rectangle("fill", (L.div((-w), 2) + 14), (L.div((-h), 2) + 14), (w - 28), (h - 28), 14)
	if L.t(im):
		LG.setColor(1, 1, 1)
		var aw = (w - 36)
		var ah = (h - 36)
		var s = L.lmin(L.div(aw, im.getWidth()), L.div(ah, im.getHeight()))
		LG.draw(im, 0, 0, 0, s, s, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
	if (L.t(glow) and (glow > 0)):
		LG.setBlendMode("add")
		LG.setColor(1, 0.97, 0.8, glow)
		LG.rectangle("fill", L.div((-w), 2), L.div((-h), 2), w, h, 22)
		LG.setBlendMode("alpha")
	LG.pop()

func bldImg(path = null, x = null, y = null, maxW = null, maxH = null, glow = null, _x1 = null, _x2 = null, _x3 = null):
	var im = img(path)
	if (not L.t(im)):
		return
	var k = L.lmin(L.div(maxW, im.getWidth()), L.div(maxH, im.getHeight()))
	LG.setColor(1, 1, 1)
	LG.draw(im, x, (y + L.div(maxH, 2)), 0, k, k, L.div(im.getWidth(), 2), im.getHeight())
	if (L.t(glow) and (glow > 0)):
		LG.setBlendMode("add")
		LG.setColor(1, 0.95, 0.7, glow)
		LG.draw(im, x, (y + L.div(maxH, 2)), 0, k, k, L.div(im.getWidth(), 2), im.getHeight())
		LG.setBlendMode("alpha")

func rays(t = null, g = null, alpha = null, _x1 = null, _x2 = null, _x3 = null):
	var gi = CardGrade.info(g)
	LG.setBlendMode("add")
	for k in range(0, int(15) + 1):
		var a = (((L.div(k, 16) * PI) * 2) + (t * 0.6))
		var a2 = (a + 0.1)
		var r = 900
		LG.setColor(gi.get("color").get(1), gi.get("color").get(2), gi.get("color").get(3), (alpha * (0.22 + (0.12 * L.mod(k, 2)))))
		LG.polygon("fill", CX, CY, (CX + (cos(a) * r)), (CY + (sin(a) * r)), (CX + (cos(a2) * r)), (CY + (sin(a2) * r)))
	LG.setColor(1, 0.95, 0.75, (alpha * 0.35))
	LG.circle("fill", CX, CY, 260)
	LG.setBlendMode("alpha")

func textC(s = null, y = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	var f = LG.getFont()
	var w = (f.getWidth(s) * sc)
	var x = (CX - L.div(w, 2))
	LG.setColor(0.08, 0.06, 0.12)
	LG.lprint(s, (x - 3), y, 0, sc, sc)
	LG.lprint(s, (x + 3), y, 0, sc, sc)
	LG.lprint(s, x, (y - 3), 0, sc, sc)
	LG.lprint(s, x, (y + 3), 0, sc, sc)
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.lprint(s, x, y, 0, sc, sc)

func draw_(_x1 = null, _x2 = null, _x3 = null):
	var s = state
	if (not L.t(s)):
		return
	var t = s.get("t")
	LG.setColor(0.03, 0.04, 0.1, (0.82 * easeOut(L.div(t, 0.35))))
	LG.rectangle("fill", 0, 0, W, H)
	var oldIm = cardImg(s.get("id"), s.get("from"))
	var newIm = cardImg(s.get("id"), s.get("to"))
	var shake = 0
	for i in range(1, int(3) + 1):
		var d = (t - T_FLY.get(i))
		if ((d > 0) and (d < 0.12)):
			shake = (shake + ((1 - L.div(d, 0.12)) * 10))
	if (t < T_FLASH):
		var ch = clamp_(L.div((t - T_CHARGE), (T_FLASH - T_CHARGE)))
		if (ch > 0):
			rays((t * 3), s.get("to"), (ch * 0.8))
		var from = {1: {1: (-420), 2: (-120), 3: (-0.5)}, 2: {1: 420, 2: (-80), 3: 0.5}, 3: {1: 0, 2: 760, 3: 0}}
		for i_2 in range(1, int(3) + 1):
			var k = clamp_(L.div((t - (T_FLY.get(i_2) - 0.42)), 0.42))
			if ((k > 0) and (k < 1)):
				var e = easeIn(k)
				var fx = (CX + (from.get(i_2).get(1) * (1 - e)))
				var fy = (CY + (from.get(i_2).get(2) * (1 - e)))
				LG.setBlendMode("add")
				LG.setColor(1, 0.9, 0.55, 0.35)
				LG.circle("fill", fx, fy, (60 + (40 * e)))
				LG.setBlendMode("alpha")
				if L.t(s.get("bld")):
					LG.setColor(0.95, 0.72, 0.25)
					LG.push()
					LG.translate(fx, fy)
					LG.rotate(((from.get(i_2).get(3) * 3) * (1 - e)))
					LG.rectangle("fill", (-40), (-20), 80, 40, 6)
					LG.setColor(1, 0.92, 0.6)
					LG.rectangle("fill", (-34), (-16), 68, 10, 4)
					LG.pop()
				else:
					frameCard(oldIm, s.get("from"), fx, fy, (CW * 0.55), (CH * 0.55), (from.get(i_2).get(3) * (1 - e)), 1, (0.3 * e))
		var sc = easeOut(L.div(t, 0.35))
		var pulse = (1 + ((0.05 * sin((t * 30))) * ch))
		var glow = 0
		for i_3 in range(1, int(3) + 1):
			var d_2 = (t - T_FLY.get(i_3))
			if ((d_2 > 0) and (d_2 < 0.25)):
				glow = L.lmax(glow, (0.7 * (1 - L.div(d_2, 0.25))))
		glow = L.lmax(glow, (ch * 0.9))
		if L.t(s.get("bld")):
			bldImg(s.get("pathFrom"), (CX + ((L.random() - 0.5) * shake)), (CY + ((L.random() - 0.5) * shake)), ((380 * sc) * pulse), ((420 * sc) * pulse), glow)
		else:
			frameCard(oldIm, s.get("from"), (CX + ((L.random() - 0.5) * shake)), (CY + ((L.random() - 0.5) * shake)), ((CW * sc) * pulse), ((CH * sc) * pulse), 0, 1, glow)
		var cnt = 0
		for i_4 in range(1, int(3) + 1):
			if (t >= T_FLY.get(i_4)):
				cnt = (cnt + 1)
		if (cnt > 0):
			if L.t(s.get("bld")):
				textC(("건물 진화 중 " + L.tostring(cnt) + "/3"), ((CY + L.div(CH, 2)) + 40), 1.3, {1: 1, 2: 0.9, 3: 0.6})
			else:
				textC(("카드 합치는 중 " + L.tostring(cnt) + "/3"), ((CY + L.div(CH, 2)) + 40), 1.3, {1: 1, 2: 0.9, 3: 0.6})
	else:
		var d_3 = (t - T_FLASH)
		rays(t, s.get("to"), 1)
		var gi = CardGrade.info(s.get("to"))
		LG.setBlendMode("add")
		var __it1 = s.get("parts")
		for _u in L.ipairs(__it1):
			var p = __it1[_u]
			var u = L.div(d_3, p.get("life"))
			if (u < 1):
				var r = (p.get("sp") * easeOut(u))
				LG.setColor(1, (0.85 + (0.15 * (1 - u))), 0.45, (1 - u))
				LG.circle("fill", (CX + (cos(p.get("a")) * r)), ((CY + (sin(p.get("a")) * r)) + ((120 * u) * u)), (p.get("r") * (1 - (u * 0.5))))
		if (d_3 < 0.6):
			LG.setLineWidth(((10 * (1 - L.div(d_3, 0.6))) + 2))
			LG.setColor(gi.get("color").get(1), gi.get("color").get(2), gi.get("color").get(3), (1 - L.div(d_3, 0.6)))
			LG.circle("line", CX, CY, (80 + (620 * easeOut(L.div(d_3, 0.6)))))
			LG.setLineWidth(1)
		LG.setBlendMode("alpha")
		var fl = easeOut(L.div(d_3, 0.3))
		var pop = (1 + (0.12 * L.lmax(0, (1 - L.div(d_3, 0.45)))))
		var bob = (sin((t * 2.2)) * 6)
		if L.t(s.get("bld")):
			LG.push()
			LG.translate(CX, (CY + bob))
			LG.scale(L.lmax(0.02, fl), 1)
			bldImg(s.get("pathTo"), 0, 0, (400 * pop), (440 * pop), L.lmax(0, (1 - L.div(d_3, 0.35))))
			LG.pop()
		else:
			frameCard(newIm, s.get("to"), CX, (CY + bob), (CW * pop), (CH * pop), 0, L.lmax(0.02, fl), L.lmax(0, (1 - L.div(d_3, 0.35))))
		var kt = easeOut(L.div((d_3 - 0.25), 0.35))
		if (kt > 0):
			if L.t(s.get("bld")):
				textC("진화 완료!", (((CY - L.div(CH, 2)) - 130) + ((1 - kt) * 40)), 2.4, {1: 1, 2: 0.95, 3: 0.7})
				textC((L.tostring(s.get("name")) + "  →  " + L.tostring(L.tostring(s.get("toLv"))) + "단계 · " + L.tostring(s.get("stageName"))), ((CY + L.div(CH, 2)) + 40), 1.3, {1: 1, 2: 0.88, 3: 0.5})
			else:
				textC("전직 완료!", (((CY - L.div(CH, 2)) - 130) + ((1 - kt) * 40)), 2.4, {1: 1, 2: 0.95, 3: 0.7})
				textC((L.tostring(s.get("name")) + "  →  " + L.tostring(gi.get("name")) + " 등급"), ((CY + L.div(CH, 2)) + 40), 1.4, {1: ((gi.get("color").get(1) * 0.6) + 0.4), 2: ((gi.get("color").get(2) * 0.6) + 0.4), 3: ((gi.get("color").get(3) * 0.6) + 0.4)})
				textC(("체력 · 공격 +" + L.tostring(L.floor_(((CardGrade.STAT_STEP * 100) + 0.5))) + "%"), ((CY + L.div(CH, 2)) + 100), 1.15, {1: 1, 2: 1, 3: 1})
		if (d_3 < 0.22):
			LG.setColor(1, 1, 0.95, (0.9 * (1 - L.div(d_3, 0.22))))
			LG.rectangle("fill", 0, 0, W, H)
		if (t >= T_DONE):
			var a = (0.55 + (0.45 * sin((t * 4))))
			textC("화면을 눌러 계속", (H - 170), 1.0, {1: a, 2: a, 3: a})
	LG.setColor(1, 1, 1)

