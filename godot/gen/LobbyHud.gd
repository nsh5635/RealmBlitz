extends Node
## lobby_hud.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var INK
var WOOD
var DARK
var PAPER
var ORANGE
var GREEN
var GOLD
var R
var ORDER
var imgs
var m_img
var m_text
var m_icon
var m_shortNum


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	INK = {1: 0.23, 2: 0.14, 3: 0.09}
	WOOD = {1: 0.42, 2: 0.25, 3: 0.14}
	DARK = {1: 0.17, 2: 0.09, 3: 0.05}
	PAPER = {1: 0.98, 2: 0.89, 3: 0.71}
	ORANGE = {1: 0.97, 2: 0.65, 3: 0.19}
	GREEN = {1: 0.55, 2: 0.78, 3: 0.25}
	GOLD = {1: 1.0, 2: 0.84, 3: 0.37}
	R = {"level": {"x": 16, "y": 44, "w": 221, "h": 50}, "gold": {"x": 249, "y": 44, "w": 221, "h": 50}, "gem": {"x": 482, "y": 44, "w": 221, "h": 50}, "profile": {"x": 0, "y": 100, "w": 470, "h": 202}, "friends": {"x": 492, "y": 104, "w": 64, "h": 64}, "help": {"x": 564, "y": 104, "w": 64, "h": 64}, "menu": {"x": 636, "y": 104, "w": 64, "h": 64}, "pass": {"x": 492, "y": 180, "w": 212, "h": 112}, "event": {"x": 598, "y": 302, "w": 104, "h": 130}, "chest": {"x": 175, "y": 866, "w": 370, "h": 74}, "deck": {"x": 36, "y": 966, "w": 130, "h": 130}, "battle": {"x": 178, "y": 972, "w": 364, "h": 120}, "mode": {"x": 554, "y": 966, "w": 130, "h": 130}}
	ORDER = {1: "level", 2: "gold", 3: "gem", 4: "profile", 5: "friends", 6: "help", 7: "menu", 8: "pass", 9: "event", 10: "chest", 11: "deck", 12: "battle", 13: "mode"}
	imgs = {}
	m_img = img
	m_text = text
	m_icon = icon
	m_shortNum = shortNum

func img(name = null, _x1 = null, _x2 = null, _x3 = null):
	if (imgs.get(L.k(name)) != null):
		return (imgs.get(L.k(name)) if L.t(imgs.get(L.k(name))) else null)
	var path = name
	if (not L.t(L.sfind(name, "/", 1, true)[0])):
		path = ("art/ui_kit/" + L.tostring(name) + ".png")
	var im = false
	if L.t(LOV.filesystem_getInfo(path)):
		var __m = L.pcall(Callable(LG, "newImage"), [path])
		var ok = __m[0] if __m.size() > 0 else null
		var r = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(r)):
			im = r
	imgs[L.k(name)] = im
	return (im if L.t(im) else null)

func col(c = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(c.get(1), c.get(2), c.get(3), (a if L.t(a) else 1))

func box(x = null, y = null, w = null, h = null, r = null, fill = null, line = null, lw = null, _x1 = null, _x2 = null, _x3 = null):
	col(fill)
	LG.rectangle("fill", x, y, w, h, r, r)
	LG.setLineWidth((lw if L.t(lw) else 4))
	col((line if L.t(line) else INK))
	LG.rectangle("line", x, y, w, h, r, r)
	LG.setLineWidth(1)

func text(s = null, x = null, y = null, w = null, align = null, sc = null, c = null, outline = null, _x1 = null, _x2 = null, _x3 = null):
	sc = (sc if L.t(sc) else 1)
	if (outline != false):
		col(INK)
		var __it1 = {1: {1: (-2), 2: 0}, 2: {1: 2, 2: 0}, 3: {1: 0, 2: (-2)}, 4: {1: 0, 2: 2}, 5: {1: (-2), 2: (-2)}, 6: {1: 2, 2: 2}, 7: {1: (-2), 2: 2}, 8: {1: 2, 2: (-2)}}
		for _u in L.ipairs(__it1):
			var d = __it1[_u]
			LG.printf(s, (x + d.get(1)), (y + d.get(2)), L.div(w, sc), (align if L.t(align) else "left"), 0, sc, sc)
	col((c if L.t(c) else {1: 1, 2: 1, 3: 1}))
	LG.printf(s, x, y, L.div(w, sc), (align if L.t(align) else "left"), 0, sc, sc)

func icon(name = null, cx = null, cy = null, size = null, _x1 = null, _x2 = null, _x3 = null):
	var im = img(name)
	if (not L.t(im)):
		return
	LG.setColor(1, 1, 1)
	var s = L.div(size, L.lmax(im.getWidth(), im.getHeight()))
	LG.draw(im, cx, cy, 0, s, s, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))

func plusBtn(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	box(x, y, 34, 34, 10, GREEN, INK, 3)
	col({1: 1, 2: 1, 3: 1})
	LG.rectangle("fill", (x + 9), (y + 15), 16, 5)
	LG.rectangle("fill", (x + 14.5), (y + 9), 5, 17)

func shortNum(n = null, _x1 = null, _x2 = null, _x3 = null):
	n = L.floor_((n if L.t(n) else 0))
	if (n >= 1000000):
		return L.format("%.1fM", [L.div(n, 1000000)])
	var s = L.tostring(n)
	if (n >= 1000):
		s = L.format("%d,%03d", [L.floor_(L.div(n, 1000)), L.mod(n, 1000)])
	return s

func drawResourceBar(level = null, exp_ = null, maxExp = null, gold = null, gems = null, _x1 = null, _x2 = null, _x3 = null):
	var R_2 = R
	var lv = R_2.get("level")
	box(lv.get("x"), lv.get("y"), lv.get("w"), lv.get("h"), 25, DARK, INK, 4)
	LG.push()
	LG.translate((lv.get("x") + 24), (lv.get("y") + 25))
	LG.rotate(L.div(PI, 4))
	box((-24), (-24), 48, 48, 10, {1: 0.49, 2: 0.31, 3: 0.84}, INK, 4)
	LG.pop()
	m_text.call(L.tostring((level if L.t(level) else 1)), lv.get("x"), (lv.get("y") + 9), 48, "center", 1.15)
	var ratio = L.lmax(0, L.lmin(1, L.div((exp_ if L.t(exp_) else 0), L.lmax(1, (maxExp if L.t(maxExp) else 1)))))
	col({1: 0.1, 2: 0.05, 3: 0.03})
	LG.rectangle("fill", (lv.get("x") + 60), (lv.get("y") + 16), (lv.get("w") - 76), 18, 9, 9)
	col({1: 0.61, 2: 0.42, 3: 0.94})
	LG.rectangle("fill", (lv.get("x") + 60), (lv.get("y") + 16), ((lv.get("w") - 76) * ratio), 18, 9, 9)
	var __it2 = {1: "gold", 2: "gem"}
	for _u in L.ipairs(__it2):
		var k = __it2[_u]
		var r = R_2.get(L.k(k))
		box(r.get("x"), r.get("y"), r.get("w"), r.get("h"), 25, DARK, INK, 4)
		var ic = "gem"
		var v = gems
		var vc = {1: 0.71, 2: 0.95, 3: 0.48}
		if (k == "gold"):
			ic = "coin"
			v = gold
			vc = {1: 1, 2: 0.88, 3: 0.4}
		icon(ic, (r.get("x") + 18), (r.get("y") + 25), 52)
		m_text.call(shortNum(v), (r.get("x") + 44), (r.get("y") + 10), (r.get("w") - 92), "right", 1.25, vc)
		plusBtn(((r.get("x") + r.get("w")) - 42), (r.get("y") + 8))

func drawTopBand(Account = null, _x1 = null, _x2 = null, _x3 = null):
	col(DARK, 0.96)
	LG.rectangle("fill", 0, 0, 720, 100)
	col(GOLD, 0.45)
	LG.rectangle("fill", 0, 98, 720, 3)
	drawResourceBar(Account.get("level"), Account.get("exp"), Account.get("maxExp"), Account.get("gold"), Account.get("gems"))

func draw_(ctx = null, _x1 = null, _x2 = null, _x3 = null):
	var R_2 = R
	var t = (ctx.get("t") if L.t(ctx.get("t")) else 0)
	for k in range(0, int(9) + 1):
		LG.setColor(0.08, 0.04, 0.02, (0.5 * (1 - L.div(k, 10))))
		LG.rectangle("fill", 0, (k * 32), 720, 32)
	drawResourceBar(ctx.get("level"), ctx.get("exp"), ctx.get("maxExp"), ctx.get("gold"), ctx.get("gems"))
	var p = R_2.get("profile")
	BadgeArt.draw_(ctx.get("badgeId"), 0, (p.get("y") + 4), 452)
	box((-20), (p.get("y") + 142), 480, 58, 29, {1: 0.17, 2: 0.09, 3: 0.05, 4: 0.92}, INK, 4)
	LG.setLineWidth(2)
	col(GOLD, 0.55)
	LG.rectangle("line", (-14), (p.get("y") + 148), 468, 46, 23, 23)
	LG.setLineWidth(1)
	m_text.call((ctx.get("name") if L.t(ctx.get("name")) else ""), 18, (p.get("y") + 147), 220, "left", 1.25)
	var guild = ctx.get("guild")
	if (not L.t(guild)):
		guild = "길드 없음"
	m_text.call(guild, 18, (p.get("y") + 175), 220, "left", 0.72, PAPER, false)
	icon("nav_social", 300, (p.get("y") + 168), 46)
	m_text.call(shortNum(ctx.get("vp")), 326, (p.get("y") + 152), 120, "left", 1.35, GOLD)
	var __it3 = {1: "friends", 2: "help", 3: "menu"}
	for _u in L.ipairs(__it3):
		var k_2 = __it3[_u]
		var r = R_2.get(L.k(k_2))
		box(r.get("x"), (r.get("y") + 4), r.get("w"), r.get("h"), 16, {1: 0.79, 2: 0.49, 3: 0.09}, INK, 4)
		box(r.get("x"), r.get("y"), r.get("w"), (r.get("h") - 6), 16, ORANGE, INK, 4)
		var cx = (r.get("x") + L.div(r.get("w"), 2))
		var cy = ((r.get("y") + L.div(r.get("h"), 2)) - 3)
		col(PAPER)
		if (k_2 == "friends"):
			LG.circle("fill", (cx - 7), (cy - 8), 8)
			LG.circle("fill", (cx + 9), (cy - 5), 6)
			LG.arc("fill", (cx - 7), (cy + 14), 15, PI, (PI * 2))
			LG.arc("fill", (cx + 10), (cy + 14), 11, PI, (PI * 2))
		elif (k_2 == "help"):
			m_text.call("?", r.get("x"), (r.get("y") + 8), r.get("w"), "center", 1.6, PAPER)
		else:
			for j in L.irange((-1), 1, 1):
				LG.rectangle("fill", (cx - 15), ((cy - 3) + (j * 11)), 30, 6, 3, 3)
	var ps = R_2.get("pass")
	box(ps.get("x"), (ps.get("y") + 28), ps.get("w"), (ps.get("h") - 28), 16, GOLD, INK, 4)
	box((ps.get("x") + 10), ps.get("y"), 150, 38, 12, {1: 0.79, 2: 0.49, 3: 0.09}, INK, 4)
	m_text.call("별빛 패스", (ps.get("x") + 10), (ps.get("y") + 6), 150, "center", 0.95, PAPER)
	icon("lock", (ps.get("x") + 56), (ps.get("y") + 70), 46)
	var sx = (ps.get("x") + 150)
	var sy = (ps.get("y") + 70)
	var pts = {}
	for k_3 in range(0, int(9) + 1):
		var a = (L.div((-PI), 2) + L.div((k_3 * PI), 5))
		var rr = 28
		if (L.mod(k_3, 2) == 1):
			rr = 12
		L.tinsert(pts, (sx + (cos(a) * rr)))
		L.tinsert(pts, (sy + (sin(a) * rr)))
	col({1: 0.49, 2: 0.31, 3: 0.84})
	LG.polygon("fill", pts)
	LG.setLineWidth(3)
	col(INK)
	LG.polygon("line", pts)
	LG.setLineWidth(1)
	var ev = R_2.get("event")
	var ecx = (ev.get("x") + L.div(ev.get("w"), 2))
	var ecy = (ev.get("y") + 50)
	var g = L.div((sin((t * 2.6)) + 1), 2)
	col(GOLD, (0.35 * g))
	LG.circle("fill", ecx, ecy, 58)
	col({1: 0.31, 2: 0.6, 3: 0.23})
	LG.circle("fill", ecx, ecy, 48)
	var ea = (img(ctx.get("eventArt")) if L.t(ctx.get("eventArt")) else ctx.get("eventArt"))
	if L.t(ea):
		var __lf4 = func(_x1 = null, _x2 = null, _x3 = null):
			LG.circle("fill", ecx, ecy, 46)
		LG.stencil(__lf4, "replace", 1)
		LG.setStencilTest("greater", 0)
		LG.setColor(1, 1, 1)
		var s = L.div(110, ea.getHeight())
		LG.draw(ea, ecx, (ecy + 8), 0, s, s, L.div(ea.getWidth(), 2), L.div(ea.getHeight(), 2))
		LG.setStencilTest()
	LG.setLineWidth(5)
	col(INK)
	LG.circle("line", ecx, ecy, 48)
	LG.setLineWidth(1)
	m_text.call((ctx.get("eventTime") if L.t(ctx.get("eventTime")) else ""), (ev.get("x") - 20), (ev.get("y") + 102), (ev.get("w") + 40), "center", 0.8)
	var ch = R_2.get("chest")
	box(ch.get("x"), ch.get("y"), ch.get("w"), ch.get("h"), 22, {1: 0.17, 2: 0.09, 3: 0.05, 4: 0.88}, ORANGE, 4)
	var n = (ctx.get("pendingChests") if L.t(ctx.get("pendingChests")) else 0)
	for i in range(0, int(3) + 1):
		var bx = ((ch.get("x") + 8) + (i * 90))
		if (i < n):
			if (i == 0):
				col(GOLD, (0.4 + (0.4 * g)))
				LG.rectangle("fill", (bx - 3), (ch.get("y") + 5), 86, 64, 14, 14)
			box(bx, (ch.get("y") + 8), 80, 58, 12, PAPER, INK, 3)
			icon("chest", (bx + 40), (ch.get("y") + 37), 62)
		else:
			col({1: 0.35, 2: 0.25, 3: 0.17})
			LG.rectangle("fill", bx, (ch.get("y") + 8), 80, 58, 12, 12)
			if ((i == n) and L.t(ctx.get("chestNeed"))):
				m_text.call(ctx.get("chestNeed"), bx, (ch.get("y") + 26), 80, "center", 0.62, PAPER, false)
	box(20, 956, 680, 152, 76, WOOD, INK, 6)
	col({1: 0.3, 2: 0.17, 3: 0.09})
	LG.rectangle("fill", 26, 1080, 668, 22, 11, 11)
	var d = R_2.get("deck")
	col({1: 0.17, 2: 0.32, 3: 0.57})
	LG.circle("fill", (d.get("x") + 65), (d.get("y") + 69), 62)
	col({1: 0.24, 2: 0.44, 3: 0.71})
	LG.circle("fill", (d.get("x") + 65), (d.get("y") + 63), 62)
	LG.setLineWidth(5)
	col(INK)
	LG.circle("line", (d.get("x") + 65), (d.get("y") + 65), 62)
	LG.setLineWidth(1)
	var da = (img(ctx.get("deckArt")) if L.t(ctx.get("deckArt")) else ctx.get("deckArt"))
	if L.t(da):
		LG.push()
		LG.translate((d.get("x") + 62), (d.get("y") + 62))
		LG.rotate((-0.14))
		box((-34), (-44), 68, 88, 8, PAPER, INK, 3)
		LG.setColor(1, 1, 1)
		var __lf5 = func(_x1 = null, _x2 = null, _x3 = null):
			LG.rectangle("fill", (-30), (-40), 60, 80, 6, 6)
		LG.stencil(__lf5, "replace", 1)
		LG.setStencilTest("greater", 0)
		var s_2 = L.div(80, da.getHeight())
		LG.draw(da, 0, 0, 0, s_2, s_2, (da.getWidth() * 0.38), L.div(da.getHeight(), 2))
		LG.setStencilTest()
		LG.pop()
	m_text.call("덱", d.get("x"), (d.get("y") + 104), d.get("w"), "center", 0.85)
	var b = R_2.get("battle")
	var pulse = (1 + (0.02 * sin((t * 4))))
	LG.push()
	LG.translate((b.get("x") + L.div(b.get("w"), 2)), (b.get("y") + L.div(b.get("h"), 2)))
	LG.scale(pulse, pulse)
	box(L.div((-b.get("w")), 2), (L.div((-b.get("h")), 2) + 8), b.get("w"), b.get("h"), 28, {1: 0.37, 2: 0.6, 3: 0.16}, INK, 5)
	box(L.div((-b.get("w")), 2), L.div((-b.get("h")), 2), b.get("w"), (b.get("h") - 8), 28, GREEN, INK, 5)
	icon("battle", (L.div((-b.get("w")), 2) + 58), (-6), 74)
	m_text.call("전투", (L.div((-b.get("w")), 2) + 90), (-48), (b.get("w") - 100), "center", 2.0)
	m_text.call((ctx.get("arenaName") if L.t(ctx.get("arenaName")) else ""), (L.div((-b.get("w")), 2) + 90), 14, (b.get("w") - 100), "center", 0.72, {1: 0.18, 2: 0.35, 3: 0.07}, false)
	LG.pop()
	var m = R_2.get("mode")
	col({1: 0.79, 2: 0.49, 3: 0.09})
	LG.circle("fill", (m.get("x") + 65), (m.get("y") + 69), 62)
	col(ORANGE)
	LG.circle("fill", (m.get("x") + 65), (m.get("y") + 63), 62)
	LG.setLineWidth(5)
	col(INK)
	LG.circle("line", (m.get("x") + 65), (m.get("y") + 65), 62)
	LG.setLineWidth(1)
	icon("nav_social", (m.get("x") + 65), (m.get("y") + 52), 72)
	m_text.call("모드", m.get("x"), (m.get("y") + 88), m.get("w"), "center", 0.85, PAPER)
	LG.setColor(1, 1, 1)

func hit(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(ORDER):
		var k = ORDER[_u]
		var r = R.get(L.k(k))
		if ((((x >= r.get("x")) and (x <= (r.get("x") + r.get("w")))) and (y >= r.get("y"))) and (y <= (r.get("y") + r.get("h")))):
			return k
	return null

