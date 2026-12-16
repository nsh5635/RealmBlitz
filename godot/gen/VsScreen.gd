extends Node
## vs_screen.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var W
var H
var SLOPE
var imgs


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	W = 720
	H = 1280
	SLOPE = 100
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

func clamp_(x = null, _x1 = null, _x2 = null, _x3 = null):
	return L.lmax(0, L.lmin(1, x))

func easeOut(t = null, _x1 = null, _x2 = null, _x3 = null):
	t = clamp_(t)
	return (1 - (((1 - t) * (1 - t)) * (1 - t)))

func easeBack(t = null, s = null, _x1 = null, _x2 = null, _x3 = null):
	t = (clamp_(t) - 1)
	return (((t * t) * (((s + 1) * t) + s)) + 1)

func unitImg(id = null, _x1 = null, _x2 = null, _x3 = null):
	return img(("art/cards_cut/" + L.tostring(id) + ".png"))

func bnd(x = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	return (((oy + L.div(H, 2)) + L.div(SLOPE, 2)) - L.div((SLOPE * x), W))

func clipPoly(pts = null, top = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var out = {}
	var n = L.div(L.length(pts), 2)
	var inside = func(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
		if L.t(top):
			return (y <= bnd(x, oy))
		return (y >= bnd(x, oy))
	for k in range(1, int(n) + 1):
		var x1 = pts.get(((k * 2) - 1))
		var y1 = pts.get((k * 2))
		var j = (L.mod(k, n) + 1)
		var x2 = pts.get(L.k(((j * 2) - 1)))
		var y2 = pts.get(L.k((j * 2)))
		var in1 = inside.call(x1, y1)
		var in2 = inside.call(x2, y2)
		if L.t(in1):
			L.tinsert(out, x1)
			L.tinsert(out, y1)
		if (in1 != in2):
			var f1 = (y1 - bnd(x1, oy))
			var f2 = (y2 - bnd(x2, oy))
			var u = L.div(f1, (f1 - f2))
			L.tinsert(out, (x1 + ((x2 - x1) * u)))
			L.tinsert(out, (y1 + ((y2 - y1) * u)))
	return out

func panel(top = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	for k in range(0, int(31) + 1):
		var u = L.div(k, 31)
		if L.t(top):
			LG.setColor((0.47 + (u * 0.3)), (0.09 + (u * 0.12)), (0.11 + (u * 0.06)))
		else:
			LG.setColor((0.17 + ((1 - u) * 0.12)), (0.33 + ((1 - u) * 0.12)), (0.72 - (u * 0.2)))
		var y0 = (oy + L.div((k * H), 32))
		var y1 = ((y0 + L.div(H, 32)) + 1)
		var p = clipPoly({1: 0, 2: y0, 3: W, 4: y0, 5: W, 6: y1, 7: 0, 8: y1}, top, oy)
		if (L.length(p) >= 6):
			LG.polygon("fill", p)
	LG.setColor(1.0, 0.85, 0.45, 0.13)
	for k_2 in L.irange((-16), 24, 1):
		var __it1 = {1: 1, 2: (-1)}
		for _u in L.ipairs(__it1):
			var d = __it1[_u]
			var x0 = (k_2 * 80)
			var x1 = (x0 + (d * H))
			var p_2 = clipPoly({1: x0, 2: oy, 3: (x0 + 2), 4: oy, 5: (x1 + 2), 6: (oy + H), 7: x1, 8: (oy + H)}, top, oy)
			if (L.length(p_2) >= 6):
				LG.polygon("fill", p_2)

func drawOneUnit(id = null, i = null, baseY = null, fromLeft = null, t0 = null, t = null, flip = null, _x1 = null, _x2 = null, _x3 = null):
	var im = unitImg(id)
	if (not L.t(im)):
		return
	var k = easeBack(L.div(((t - t0) - (i * 0.06)), 0.35), 1.3)
	var w = 300
	if (i == 2):
		w = 380
	var s = L.div(w, im.getWidth())
	var x = 0
	if (i == 2):
		x = (L.div(W, 2) - L.div(w, 2))
	if (i == 3):
		x = (W - w)
	var dir = 1
	if L.t(fromLeft):
		dir = (-1)
	var off = ((dir * W) * (1 - k))
	var bob = (sin(((t * 3.2) + (i * 1.7))) * 4)
	var y = ((baseY - (im.getHeight() * s)) + bob)
	var sx = s
	var ox = 0
	if L.t(flip):
		sx = (-s)
		ox = im.getWidth()
	LG.setColor(0, 0, 0, 0.25)
	LG.draw(im, ((x + off) + 6), (y + 10), 0, sx, s, ox, 0)
	LG.setColor(1, 1, 1)
	LG.draw(im, (x + off), y, 0, sx, s, ox, 0)

func drawUnits(list = null, baseY = null, fromLeft = null, t0 = null, t = null, flip = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(list.get(1)):
		drawOneUnit(list.get(1), 1, baseY, fromLeft, t0, t, flip)
	if L.t(list.get(3)):
		drawOneUnit(list.get(3), 3, baseY, fromLeft, t0, t, flip)
	if L.t(list.get(2)):
		drawOneUnit(list.get(2), 2, baseY, fromLeft, t0, t, flip)

func plateLine(s = null, tx = null, tw = null, cy = null, sc = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	var f = LG.getFont()
	var w = (f.getWidth(s) * sc)
	if (w > tw):
		sc = L.div((sc * tw), w)
	var yy = (cy - ((f.getAscent() * 0.65) * sc))
	LG.setColor(0.08, 0.06, 0.12)
	LG.lprint(s, (tx - 2), yy, 0, sc, sc)
	LG.lprint(s, (tx + 2), yy, 0, sc, sc)
	LG.lprint(s, tx, (yy - 2), 0, sc, sc)
	LG.lprint(s, tx, (yy + 2), 0, sc, sc)
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.lprint(s, tx, yy, 0, sc, sc)

func namePlate(x = null, y = null, name = null, info = null, faceUnit = null, faceGrade = null, red = null, _x1 = null, _x2 = null, _x3 = null):
	var pl = img("art/ui_kit/lobbyA/plate_blue.png")
	var pw = 470
	var ph = 130
	if L.t(pl):
		ph = L.div((pw * pl.getHeight()), pl.getWidth())
		LG.setColor(0, 0, 0, 0.3)
		LG.draw(pl, (x + 4), (y + 8), 0, L.div(pw, pl.getWidth()), L.div(ph, pl.getHeight()))
		if L.t(red):
			LG.setColor(1.0, 0.62, 0.62)
		else:
			LG.setColor(1, 1, 1)
		LG.draw(pl, x, y, 0, L.div(pw, pl.getWidth()), L.div(ph, pl.getHeight()))
	var face = img(("art/avatars/av_" + L.tostring((faceUnit if L.t(faceUnit) else "Knight")) + "_g" + L.tostring(L.tostring((faceGrade if L.t(faceGrade) else 1))) + ".png"))
	var fs = (ph * 0.8)
	if L.t(face):
		LG.setColor(1, 1, 1)
		LG.draw(face, ((x + (pw * 0.135)) - L.div(fs, 2)), ((y + L.div(ph, 2)) - L.div(fs, 2)), 0, L.div(fs, face.getWidth()), L.div(fs, face.getHeight()))
	var tx = (x + (pw * 0.33))
	var tw = (pw * 0.6)
	plateLine((name if L.t(name) else ""), tx, tw, (y + (ph * 0.38)), 1.2, {1: 1, 2: 1, 3: 1})
	plateLine((info if L.t(info) else ""), tx, tw, (y + (ph * 0.7)), 0.75, {1: 1.0, 2: 0.88, 3: 0.55})

func draw_(ctx = null, _x1 = null, _x2 = null, _x3 = null):
	var t = (ctx.get("t") if L.t(ctx.get("t")) else 0)
	var ft = ctx.get("ft")
	LG.setColor(0.05, 0.06, 0.12)
	LG.rectangle("fill", 0, 0, W, H)
	var kb = easeOut(L.div(t, 0.45))
	var by = L.div(((1 - kb) * H), 2)
	panel(false, by)
	drawUnits((ctx.get("myUnits") if L.t(ctx.get("myUnits")) else {}), ((by + H) - 330), true, 0.15, t, false)
	var cy = L.div(H, 2)
	var shake = 0
	if L.t(ft):
		var kt = easeOut(L.div(ft, 0.35))
		var ty = L.div(((-(1 - kt)) * H), 2)
		panel(true, ty)
		drawUnits((ctx.get("oppUnits") if L.t(ctx.get("oppUnits")) else {}), (((ty + L.div(H, 2)) - L.div(SLOPE, 2)) + 10), false, 0.2, ft, true)
		if ((ft > 0.7) and (ft < 1.0)):
			shake = L.div(((sin((ft * 90)) * 8) * (1.0 - ft)), 0.3)
	else:
		LG.setColor(0.1, 0.1, 0.18)
		LG.polygon("fill", 0, 0, W, 0, W, (L.div(H, 2) - L.div(SLOPE, 2)), 0, (L.div(H, 2) + L.div(SLOPE, 2)))
		var f = LG.getFont()
		var s = (ctx.get("searching") if L.t(ctx.get("searching")) else "상대를 찾는 중...")
		var a = (0.6 + (0.4 * sin((t * 5))))
		LG.setColor(1, 1, 1, a)
		LG.printf(s, 0, 360, L.div(W, 1.5), "center", 0, 1.5, 1.5)
	var gk = 1
	if L.t(ft):
		gk = easeOut(L.div((ft - 0.3), 0.25))
	if (gk > 0):
		var th = (15 * gk)
		LG.setColor(1.0, 0.84, 0.43)
		LG.polygon("fill", 0, ((cy + L.div(SLOPE, 2)) - th), W, ((cy - L.div(SLOPE, 2)) - th), W, ((cy - L.div(SLOPE, 2)) + th), 0, ((cy + L.div(SLOPE, 2)) + th))
		var sx = ((L.mod((t * 0.6), 1.0) * (W + 300)) - 150)
		var y0 = ((cy + L.div(SLOPE, 2)) - L.div((SLOPE * sx), W))
		var y1 = ((cy + L.div(SLOPE, 2)) - L.div((SLOPE * (sx + 50)), W))
		var y2 = ((cy + L.div(SLOPE, 2)) - L.div((SLOPE * (sx + 30)), W))
		var y3 = ((cy + L.div(SLOPE, 2)) - L.div((SLOPE * (sx - 20)), W))
		LG.setColor(1, 1, 0.92, 0.65)
		LG.polygon("fill", sx, (y0 - th), (sx + 50), (y1 - th), (sx + 30), (y2 + th), (sx - 20), (y3 + th))
	var kn = easeOut(L.div((t - 0.25), 0.35))
	namePlate((24 - (W * (1 - kn))), (H - 380), ctx.get("myName"), ctx.get("myInfo"), ctx.get("myFace"), ctx.get("myGrade"), false)
	if L.t(ft):
		if (ft >= 0.7):
			var vs = img("art/ui/vs_emblem.png")
			if L.t(vs):
				var kv = easeBack(L.div((ft - 0.7), 0.3), 2.4)
				var vw = ((320 * kv) * (1 + (0.03 * sin((t * 4)))))
				if (vw > 4):
					var s_2 = L.div(vw, vs.getWidth())
					LG.setColor(0, 0, 0, 0.35)
					LG.draw(vs, ((L.div(W, 2) + shake) + 8), (cy + 12), 0, s_2, s_2, L.div(vs.getWidth(), 2), L.div(vs.getHeight(), 2))
					LG.setColor(1, 1, 1)
					LG.draw(vs, (L.div(W, 2) + shake), cy, 0, s_2, s_2, L.div(vs.getWidth(), 2), L.div(vs.getHeight(), 2))
			if (ft < 0.82):
				LG.setColor(1, 0.98, 0.86, (0.6 * (1 - L.div((ft - 0.7), 0.12))))
				LG.rectangle("fill", 0, 0, W, H)
		var lg = img("art/ui/logo_deckhold.png")
		if (L.t(lg) and (ft >= 0.8)):
			var kl = easeBack(L.div((ft - 0.8), 0.35), 1.7)
			var lw = 260
			var s_3 = L.div(lw, lg.getWidth())
			var lh = (lg.getHeight() * s_3)
			LG.setColor(1, 1, 1)
			LG.draw(lg, (L.div(W, 2) - L.div(lw, 2)), ((-lh) + ((lh + 20) * kl)), 0, s_3, s_3)
		var ko = easeOut(L.div((ft - 0.85), 0.35))
		namePlate(((W - 494) + (W * (1 - ko))), 190, ctx.get("oppName"), ctx.get("oppInfo"), ctx.get("oppFace"), 1, true)
		var p = clamp_(L.div((ft - 0.9), L.lmax(0.1, ((ctx.get("dur") if L.t(ctx.get("dur")) else 2.2) - 1.0))))
		var bx = 100
		var byy = (H - 110)
		var bw = (W - 200)
		var bh = 28
		LG.setColor(1.0, 0.84, 0.43)
		LG.rectangle("fill", (bx - 4), (byy - 4), (bw + 8), (bh + 8), 18)
		LG.setColor(0.06, 0.1, 0.25)
		LG.rectangle("fill", bx, byy, bw, bh, 14)
		LG.setColor(0.43, 0.8, 0.96)
		LG.rectangle("fill", (bx + 3), (byy + 3), ((bw - 6) * p), (bh - 6), 11)
		LG.setColor(1, 1, 1)
		LG.printf(("상대를 찾았습니다! 전장으로 이동 중... " + L.tostring(L.floor_((p * 100))) + "%"), 0, (H - 64), L.div(W, 1.05), "center", 0, 1.05, 1.05)
	LG.setColor(1, 1, 1)

