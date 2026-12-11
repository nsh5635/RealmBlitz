extends Node
## profile_view.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var P
var HEAD
var VIEW_Y
var VIEW_H
var CONTENT_H
var INK
var PAPER
var WOOD
var DARKW
var GOLD
var CLOSE
var open_
var scroll
var press
var openT
var picking
var pickedId
var curBadge
var PK
var box
var text


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	P = {"x": 22, "y": 118, "w": 676, "h": 1072}
	HEAD = 78
	VIEW_Y = (P.get("y") + HEAD)
	VIEW_H = (P.get("h") - HEAD)
	CONTENT_H = 1870
	INK = {1: 0.23, 2: 0.14, 3: 0.09}
	PAPER = {1: 0.98, 2: 0.89, 3: 0.71}
	WOOD = {1: 0.42, 2: 0.25, 3: 0.14}
	DARKW = {1: 0.17, 2: 0.09, 3: 0.05}
	GOLD = {1: 1.0, 2: 0.84, 3: 0.37}
	CLOSE = {"x": ((P.get("x") + P.get("w")) - 74), "y": (P.get("y") + 12), "w": 58, "h": 56}
	open_ = false
	scroll = 0
	press = null
	openT = 0
	picking = false
	pickedId = null
	curBadge = null
	PK = {"x": 36, "y": 150, "w": 648, "h": 1000}
	box = LobbyHud.box
	text = LobbyHud.text

func pickCell(i = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod((i - 1), 2)
	var r = L.floor_(L.div((i - 1), 2))
	return [((PK.get("x") + 24) + (c * 306)), ((PK.get("y") + 96) + (r * 178)), 294, 166]

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return open_

func open(t = null, _x1 = null, _x2 = null, _x3 = null):
	open_ = true
	scroll = 0
	openT = (t if L.t(t) else 0)

func close(_x1 = null, _x2 = null, _x3 = null):
	open_ = false
	press = null
	picking = false

func col(c = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(c.get(1), c.get(2), c.get(3), (a if L.t(a) else 1))

func sectionTitle(title = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	col({1: 0.79, 2: 0.49, 3: 0.09})
	LG.rectangle("fill", (P.get("x") + 40), (y + 22), (P.get("w") - 80), 6, 3, 3)
	var f = LG.getFont()
	var w = ((f.getWidth(title) * 1.1) + 48)
	box.call(((P.get("x") + L.div(P.get("w"), 2)) - L.div(w, 2)), y, w, 50, 18, WOOD, INK, 4)
	text.call(title, ((P.get("x") + L.div(P.get("w"), 2)) - L.div(w, 2)), (y + 9), w, "center", 1.1, GOLD)

func statTile(x = null, y = null, w = null, label = null, value = null, vc = null, _x1 = null, _x2 = null, _x3 = null):
	box.call(x, y, w, 96, 18, WOOD, INK, 4)
	text.call(label, x, (y + 8), w, "center", 0.9, PAPER, false)
	text.call(value, x, (y + 40), w, "center", 1.6, (vc if L.t(vc) else GOLD))

func drawContent(ctx = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	var x0 = (P.get("x") + 34)
	var cw = (P.get("w") - 68)
	BadgeArt.draw_(ctx.get("badgeId"), (x0 + L.div(((cw - 92) - 452), 2)), (oy + 12), 452)
	box.call(((x0 + cw) - 72), (oy + 46), 72, 72, 18, {1: 0.97, 2: 0.65, 3: 0.19}, INK, 4)
	col({1: 0.79, 2: 0.58, 3: 0.31})
	LG.polygon("fill", ((x0 + cw) - 22), (oy + 58), ((x0 + cw) - 12), (oy + 68), ((x0 + cw) - 40), (oy + 96), ((x0 + cw) - 50), (oy + 86))
	col({1: 0.42, 2: 0.75, 3: 0.23})
	LG.circle("fill", ((x0 + cw) - 52), (oy + 98), 10)
	text.call(("배지: " + L.tostring(BadgeArt.nameOf(ctx.get("badgeId"))) + "  (연필을 눌러 바꾸기)"), x0, (oy + 176), cw, "center", 0.8, {1: 0.54, 2: 0.35, 3: 0.17}, false)
	var ay = (oy + 206)
	col({1: 0.24, 2: 0.44, 3: 0.71})
	LG.circle("fill", (x0 + 56), (ay + 56), 56)
	if L.t(ctx.get("drawAvatar")):
		ctx.get("drawAvatar").call((x0 + 8), (ay + 8), 96)
	LG.setLineWidth(5)
	col(INK)
	LG.circle("line", (x0 + 56), (ay + 56), 56)
	LG.setLineWidth(1)
	text.call((ctx.get("name") if L.t(ctx.get("name")) else ""), (x0 + 132), (ay + 14), 360, "left", 1.7, {1: 0.23, 2: 0.14, 3: 0.09}, false)
	text.call((ctx.get("idText") if L.t(ctx.get("idText")) else ""), (x0 + 132), (ay + 70), 360, "left", 0.85, {1: 0.54, 2: 0.35, 3: 0.17}, false)
	LG.push()
	LG.translate(((x0 + cw) - 44), (ay + 56))
	LG.rotate(L.div(PI, 4))
	box.call((-30), (-30), 60, 60, 12, {1: 0.49, 2: 0.31, 3: 0.84}, INK, 4)
	LG.pop()
	text.call(L.tostring((ctx.get("level") if L.t(ctx.get("level")) else 1)), ((x0 + cw) - 88), (ay + 38), 88, "center", 1.4)
	var gy = (oy + 340)
	box.call(x0, gy, cw, 92, 22, DARKW, INK, 4)
	text.call("길드 없음", (x0 + 30), (gy + 12), (cw - 60), "left", 1.2, PAPER, false)
	text.call("길드에 들어가 동료와 함께 싸워요!", (x0 + 30), (gy + 52), (cw - 60), "left", 0.8, {1: 0.97, 2: 0.65, 3: 0.19}, false)
	var sy = (oy + 456)
	var half = L.div((cw - 16), 2)
	statTile(x0, sy, half, "전투 승리", L.tostring((ctx.get("wins") if L.t(ctx.get("wins")) else 0)))
	statTile(((x0 + half) + 16), sy, half, "현재 연승", L.tostring((ctx.get("streak") if L.t(ctx.get("streak")) else 0)), {1: 1, 2: 0.6, 3: 0.24})
	var ty = (oy + 586)
	sectionTitle("트로피 진척도", ty)
	box.call(x0, (ty + 66), half, 90, 18, DARKW, INK, 4)
	LobbyHud.icon("nav_social", (x0 + 50), (ty + 110), 60)
	text.call(LobbyHud.shortNum(ctx.get("vp")), (x0 + 90), (ty + 88), (half - 100), "left", 1.5, GOLD)
	box.call(((x0 + half) + 16), (ty + 66), half, 90, 18, DARKW, INK, 4)
	text.call((ctx.get("arena") if L.t(ctx.get("arena")) else ""), ((x0 + half) + 30), (ty + 92), (half - 30), "left", 0.95, PAPER, false)
	var dy = (oy + 776)
	sectionTitle("전투 덱", dy)
	var cwid = L.div((cw - 36), 4)
	var __it1 = (ctx.get("deck") if L.t(ctx.get("deck")) else {})
	for i in L.ipairs(__it1):
		var c = __it1[i]
		var cx = (x0 + (L.mod((i - 1), 4) * (cwid + 12)))
		var cy = ((dy + 66) + (L.floor_(L.div((i - 1), 4)) * 176))
		box.call(cx, cy, cwid, 164, 14, {1: 0.24, 2: 0.44, 3: 0.71}, INK, 4)
		var im = (LobbyHud.img(c.get("art")) if L.t(c.get("art")) else c.get("art"))
		if L.t(im):
			var __lf2 = func(_x1 = null, _x2 = null, _x3 = null):
				LG.rectangle("fill", (cx + 6), (cy + 6), (cwid - 12), 112, 8, 8)
			LG.stencil(__lf2, "replace", 1)
			LG.setStencilTest("greater", 0)
			LG.setColor(1, 1, 1)
			var s = L.div(112, im.getHeight())
			LG.draw(im, (cx + L.div(cwid, 2)), (cy + 62), 0, s, s, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
			LG.setStencilTest()
		box.call((cx + 6), (cy + 124), (cwid - 12), 32, 8, INK, INK, 1)
		text.call(("Lv " + L.tostring(L.tostring((c.get("lv") if L.t(c.get("lv")) else 1)))), (cx + 10), (cy + 128), (cwid - 20), "left", 0.72, PAPER, false)
		var stars = ""
		for k in range(1, int(4) + 1):
			if (k <= (c.get("grade") if L.t(c.get("grade")) else 1)):
				stars = (L.tostring(stars) + "★")
			else:
				stars = (L.tostring(stars) + "☆")
		text.call(stars, (cx + 10), (cy + 130), (cwid - 20), "right", 0.6, GOLD, false)
	var my = (dy + 426)
	box.call(x0, my, cw, 70, 22, DARKW, INK, 4)
	col({1: 0.61, 2: 0.42, 3: 0.94})
	LG.circle("fill", (x0 + 40), (my + 35), 18)
	text.call(("평균 마나 " + L.tostring((ctx.get("avgMana") if L.t(ctx.get("avgMana")) else "0"))), (x0 + 74), (my + 18), 300, "left", 1.1, PAPER, false)
	var ry = (oy + 1290)
	sectionTitle("전투 기록", ry)
	box.call(x0, (ry + 66), cw, 300, 22, {1: 1, 2: 0.96, 3: 0.86}, INK, 4)
	var stats = {1: {1: "승리", 2: L.tostring((ctx.get("wins") if L.t(ctx.get("wins")) else 0))}, 2: {1: "완승 (탑 3개)", 2: L.tostring((ctx.get("perfect") if L.t(ctx.get("perfect")) else 0))}, 3: {1: "최대 트로피", 2: LobbyHud.shortNum(ctx.get("maxVp"))}, 4: {1: "찾은 카드", 2: (L.tostring((ctx.get("found") if L.t(ctx.get("found")) else 0)) + " / " + L.tostring((ctx.get("total") if L.t(ctx.get("total")) else 0)))}, 5: {1: "자주 쓰는 카드", 2: (ctx.get("fav") if L.t(ctx.get("fav")) else "-")}, 6: {1: "열어 본 상자", 2: L.tostring((ctx.get("chests") if L.t(ctx.get("chests")) else 0))}}
	for i_2 in L.ipairs(stats):
		var st = stats[i_2]
		var sx = ((x0 + 22) + (L.mod((i_2 - 1), 2) * half))
		var yy = ((ry + 84) + (L.floor_(L.div((i_2 - 1), 2)) * 92))
		text.call(st.get(1), sx, yy, (half - 40), "left", 0.8, {1: 0.54, 2: 0.35, 3: 0.17}, false)
		box.call(sx, (yy + 30), (half - 40), 48, 16, WOOD, WOOD, 1)
		text.call(st.get(2), (sx + 16), (yy + 36), (half - 70), "left", 1.05, GOLD, false)
	var my2 = (oy + 1680)
	sectionTitle("곧 열리는 모드", my2)
	var __it3 = {1: "리그", 2: "길드전", 3: "도전", 4: "토너먼트"}
	for i_3 in L.ipairs(__it3):
		var nm = __it3[i_3]
		var by = (my2 + 66)
		var bx = (x0 + ((i_3 - 1) * (L.div((cw - 36), 4) + 12)))
		box.call(bx, by, L.div((cw - 36), 4), 96, 16, {1: 0.54, 2: 0.42, 3: 0.31}, INK, 4)
		LobbyHud.icon("lock", (bx + 28), (by + 48), 34)
		text.call(nm, (bx + 46), (by + 20), (L.div((cw - 36), 4) - 50), "left", 0.8, {1: 1, 2: 0.96, 3: 0.86}, false)
		text.call("준비 중", (bx + 46), (by + 54), (L.div((cw - 36), 4) - 50), "left", 0.62, PAPER, false)

func draw_(ctx = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(open_)):
		return
	var k = L.lmin(1, L.div(((t if L.t(t) else 0) - openT), 0.25))
	LG.setColor(0.08, 0.04, 0.02, (0.72 * k))
	LG.rectangle("fill", 0, 0, 720, 1280)
	LG.push()
	LG.translate(0, ((1 - k) * 60))
	box.call(P.get("x"), P.get("y"), P.get("w"), P.get("h"), 30, PAPER, INK, 6)
	box.call(P.get("x"), P.get("y"), P.get("w"), HEAD, 30, WOOD, INK, 6)
	text.call("프로필", (P.get("x") + 30), (P.get("y") + 20), 200, "left", 1.35, PAPER, false)
	var cx = (P.get("x") + L.div(P.get("w"), 2))
	var cy = (P.get("y") - 6)
	col({1: 0.97, 2: 0.65, 3: 0.19})
	LG.polygon("fill", cx, (cy - 54), (cx + 46), (cy - 38), (cx + 46), (cy + 4), cx, (cy + 48), (cx - 46), (cy + 4), (cx - 46), (cy - 38))
	LG.setLineWidth(5)
	col(INK)
	LG.polygon("line", cx, (cy - 54), (cx + 46), (cy - 38), (cx + 46), (cy + 4), cx, (cy + 48), (cx - 46), (cy + 4), (cx - 46), (cy - 38))
	LG.setLineWidth(1)
	col({1: 0.24, 2: 0.44, 3: 0.71})
	LG.polygon("fill", cx, (cy - 38), (cx + 30), (cy - 27), (cx + 30), (cy + 0), cx, (cy + 30), (cx - 30), (cy + 0), (cx - 30), (cy - 27))
	box.call(CLOSE.get("x"), CLOSE.get("y"), CLOSE.get("w"), CLOSE.get("h"), 14, {1: 0.88, 2: 0.33, 3: 0.24}, INK, 4)
	LG.setLineWidth(7)
	col({1: 1, 2: 1, 3: 1})
	LG.line((CLOSE.get("x") + 18), (CLOSE.get("y") + 16), (CLOSE.get("x") + 40), (CLOSE.get("y") + 38))
	LG.line((CLOSE.get("x") + 40), (CLOSE.get("y") + 16), (CLOSE.get("x") + 18), (CLOSE.get("y") + 38))
	LG.setLineWidth(1)
	var ssx = L.div(LG.getWidth(), 720)
	var ssy = L.div(LG.getHeight(), 1280)
	LG.setScissor(((P.get("x") + 6) * ssx), ((VIEW_Y + ((1 - k) * 60)) * ssy), ((P.get("w") - 12) * ssx), ((VIEW_H - 8) * ssy))
	drawContent(ctx, (VIEW_Y - scroll))
	LG.setScissor()
	var maxS = (CONTENT_H - VIEW_H)
	var bh = L.div((VIEW_H * VIEW_H), CONTENT_H)
	var by = (VIEW_Y + ((VIEW_H - bh) * L.div(scroll, maxS)))
	LG.setColor(0.42, 0.25, 0.14, 0.5)
	LG.rectangle("fill", ((P.get("x") + P.get("w")) - 14), by, 6, bh, 3, 3)
	LG.pop()
	curBadge = ctx.get("badgeId")
	if L.t(picking):
		drawPicker(ctx.get("badgeId"))
	LG.setColor(1, 1, 1)

func drawPicker(cur = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.05, 0.03, 0.01, 0.6)
	LG.rectangle("fill", 0, 0, 720, 1280)
	box.call(PK.get("x"), PK.get("y"), PK.get("w"), PK.get("h"), 30, PAPER, INK, 6)
	box.call(PK.get("x"), PK.get("y"), PK.get("w"), 78, 30, WOOD, INK, 6)
	text.call("배지 고르기", (PK.get("x") + 30), (PK.get("y") + 20), 300, "left", 1.35, PAPER, false)
	box.call(((PK.get("x") + PK.get("w")) - 74), (PK.get("y") + 12), 58, 56, 14, {1: 0.88, 2: 0.33, 3: 0.24}, INK, 4)
	LG.setLineWidth(7)
	col({1: 1, 2: 1, 3: 1})
	LG.line(((PK.get("x") + PK.get("w")) - 56), (PK.get("y") + 28), ((PK.get("x") + PK.get("w")) - 34), (PK.get("y") + 50))
	LG.line(((PK.get("x") + PK.get("w")) - 34), (PK.get("y") + 28), ((PK.get("x") + PK.get("w")) - 56), (PK.get("y") + 50))
	LG.setLineWidth(1)
	var __it4 = BadgeArt.LIST
	for i in L.ipairs(__it4):
		var b = __it4[i]
		var __m = pickCell(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		var on = (b.get("id") == cur)
		if L.t(on):
			box.call((x - 4), (y - 4), (w + 8), (h + 8), 18, GOLD, INK, 4)
		else:
			box.call(x, y, w, h, 16, {1: 0.93, 2: 0.82, 3: 0.62}, {1: 0.6, 2: 0.42, 3: 0.24}, 3)
		BadgeArt.draw_(b.get("id"), (x + 8), (y + 14), L.div(((w - 16) * BadgeArt.BANNER_W), BadgeArt.SRC_W))
		var label = b.get("name")
		if L.t(on):
			label = (L.tostring(label) + " · 사용 중")
		text.call(label, x, ((y + h) - 38), w, "center", 0.9, {1: 0.23, 2: 0.14, 3: 0.09}, false)

func clampScroll(_x1 = null, _x2 = null, _x3 = null):
	var maxS = (CONTENT_H - VIEW_H)
	if (scroll < 0):
		scroll = 0
	if (scroll > maxS):
		scroll = maxS

func mousepressed(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(picking):
		press = {"x": x, "y": y, "s": scroll, "moved": 0, "pick": true}
		return true
	press = {"x": x, "y": y, "s": scroll, "moved": 0}
	return true

func mousemoved(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var p = press
	if ((not L.t(p)) or L.t(p.get("pick"))):
		return
	p["moved"] = L.lmax(p.get("moved"), abs((y - p.get("y"))))
	scroll = (p.get("s") - (y - p.get("y")))
	clampScroll()

func mousereleased(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var p = press
	press = null
	if ((not L.t(p)) or (p.get("moved") > 12)):
		return null
	if L.t(picking):
		var __it5 = BadgeArt.LIST
		for i in L.ipairs(__it5):
			var b = __it5[i]
			var __m = pickCell(i)
			var cx = __m[0] if __m.size() > 0 else null
			var cy = __m[1] if __m.size() > 1 else null
			var w = __m[2] if __m.size() > 2 else null
			var h = __m[3] if __m.size() > 3 else null
			if ((((x >= cx) and (x <= (cx + w))) and (y >= cy)) and (y <= (cy + h))):
				picking = false
				pickedId = b.get("id")
				return "pick"
		var onClose = ((((x >= ((PK.get("x") + PK.get("w")) - 74)) and (x <= ((PK.get("x") + PK.get("w")) - 16))) and (y >= (PK.get("y") + 12))) and (y <= (PK.get("y") + 68)))
		var outside = ((((x < PK.get("x")) or (x > (PK.get("x") + PK.get("w")))) or (y < PK.get("y"))) or (y > (PK.get("y") + PK.get("h"))))
		if (L.t(onClose) or L.t(outside)):
			picking = false
			return "pick_close"
		return null
	if ((((x >= CLOSE.get("x")) and (x <= (CLOSE.get("x") + CLOSE.get("w")))) and (y >= CLOSE.get("y"))) and (y <= (CLOSE.get("y") + CLOSE.get("h")))):
		close()
		return "close"
	if ((((x < P.get("x")) or (x > (P.get("x") + P.get("w")))) or (y < P.get("y"))) or (y > (P.get("y") + P.get("h")))):
		close()
		return "close"
	var cy_2 = ((y - VIEW_Y) + scroll)
	if ((((y > VIEW_Y) and (cy_2 > 46)) and (cy_2 < 118)) and (x > ((P.get("x") + P.get("w")) - 110))):
		picking = true
		return "badge"
	if ((((y > VIEW_Y) and (cy_2 > 10)) and (cy_2 < 160)) and (x < ((P.get("x") + P.get("w")) - 110))):
		picking = true
		return "badge"
	return null

func wheel(dy = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(picking):
		return
	scroll = (scroll - (dy * 60))
	clampScroll()

