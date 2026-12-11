extends Node
## deck_view.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var P
var HEAD
var CLOSE
var EDIT
var INK
var PAPER
var WOOD
var DARKW
var GOLD
var open_
var openT
var press
var box
var text


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	P = {"x": 24, "y": 170, "w": 672, "h": 940}
	HEAD = 84
	CLOSE = {"x": ((P.get("x") + P.get("w")) - 74), "y": (P.get("y") + 14), "w": 58, "h": 56}
	EDIT = {"x": ((P.get("x") + L.div(P.get("w"), 2)) - 150), "y": ((P.get("y") + P.get("h")) - 104), "w": 300, "h": 80}
	INK = {1: 0.23, 2: 0.14, 3: 0.09}
	PAPER = {1: 0.98, 2: 0.89, 3: 0.71}
	WOOD = {1: 0.42, 2: 0.25, 3: 0.14}
	DARKW = {1: 0.17, 2: 0.09, 3: 0.05}
	GOLD = {1: 1.0, 2: 0.84, 3: 0.37}
	open_ = false
	openT = 0
	press = null
	box = LobbyHud.box
	text = LobbyHud.text

func col(c = null, a = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(c.get(1), c.get(2), c.get(3), (a if L.t(a) else 1))

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return open_

func open(t = null, _x1 = null, _x2 = null, _x3 = null):
	open_ = true
	openT = (t if L.t(t) else 0)

func close(_x1 = null, _x2 = null, _x3 = null):
	open_ = false
	press = null

func inRect(r = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	return ((((x >= r.get("x")) and (x <= (r.get("x") + r.get("w")))) and (y >= r.get("y"))) and (y <= (r.get("y") + r.get("h"))))

func drawCard(c = null, x = null, y = null, w = null, h = null, _x1 = null, _x2 = null, _x3 = null):
	col({1: 0, 2: 0, 3: 0}, 0.3)
	LG.rectangle("fill", x, (y + 6), w, h, 16, 16)
	box.call(x, y, w, h, 16, {1: 0.85, 2: 0.58, 3: 0.16}, INK, 4)
	box.call((x + 4), (y + 4), (w - 8), (h - 14), 13, GOLD, GOLD, 1)
	var aw = (w - 20)
	var ah = (h - 74)
	box.call((x + 10), (y + 10), aw, ah, 10, {1: 0.24, 2: 0.44, 3: 0.71}, INK, 3)
	var im = (LobbyHud.img(c.get("art")) if L.t(c.get("art")) else c.get("art"))
	if L.t(im):
		var __lf1 = func(_x1 = null, _x2 = null, _x3 = null):
			LG.rectangle("fill", (x + 12), (y + 12), (aw - 4), (ah - 4), 8, 8)
		LG.stencil(__lf1, "replace", 1)
		LG.setStencilTest("greater", 0)
		LG.setColor(1, 1, 1)
		var s = L.div((ah - 4), im.getHeight())
		LG.draw(im, (x + L.div(w, 2)), ((y + 10) + L.div(ah, 2)), 0, s, s, L.div(im.getWidth(), 2), L.div(im.getHeight(), 2))
		LG.setStencilTest()
	text.call((c.get("name") if L.t(c.get("name")) else ""), x, ((y + ah) + 14), w, "center", 0.9, {1: 0.23, 2: 0.14, 3: 0.09}, false)
	box.call((x + 10), ((y + h) - 40), (w - 20), 28, 8, DARKW, INK, 2)
	text.call(("Lv " + L.tostring(L.tostring((c.get("lv") if L.t(c.get("lv")) else 1)))), (x + 16), ((y + h) - 37), (w - 30), "left", 0.72, PAPER, false)
	var stars = ""
	for k in range(1, int(4) + 1):
		if (k <= (c.get("grade") if L.t(c.get("grade")) else 1)):
			stars = (L.tostring(stars) + "★")
		else:
			stars = (L.tostring(stars) + "☆")
	text.call(stars, (x + 16), ((y + h) - 35), (w - 32), "right", 0.6, GOLD, false)
	if L.t(c.get("cost")):
		col(INK)
		LG.circle("fill", ((x + w) - 8), (y + 8), 22)
		col({1: 0.66, 2: 0.36, 3: 0.92})
		LG.circle("fill", ((x + w) - 8), (y + 8), 18)
		col({1: 0.85, 2: 0.65, 3: 1})
		LG.circle("fill", ((x + w) - 13), (y + 2), 6)
		text.call(L.tostring(c.get("cost")), ((x + w) - 30), (y - 4), 44, "center", 1.0)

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
	text.call("내 전투 덱", (P.get("x") + 30), (P.get("y") + 22), 300, "left", 1.4, PAPER, false)
	box.call(CLOSE.get("x"), CLOSE.get("y"), CLOSE.get("w"), CLOSE.get("h"), 14, {1: 0.88, 2: 0.33, 3: 0.24}, INK, 4)
	LG.setLineWidth(7)
	col({1: 1, 2: 1, 3: 1})
	LG.line((CLOSE.get("x") + 18), (CLOSE.get("y") + 16), (CLOSE.get("x") + 40), (CLOSE.get("y") + 38))
	LG.line((CLOSE.get("x") + 40), (CLOSE.get("y") + 16), (CLOSE.get("x") + 18), (CLOSE.get("y") + 38))
	LG.setLineWidth(1)
	var x0 = (P.get("x") + 26)
	var y0 = ((P.get("y") + HEAD) + 40)
	var cw = 146
	var ch = 250
	var gap = 12
	var deck = (ctx.get("deck") if L.t(ctx.get("deck")) else {})
	for i in range(1, int(8) + 1):
		var cx = (x0 + (L.mod((i - 1), 4) * (cw + gap)))
		var cy = (y0 + (L.floor_(L.div((i - 1), 4)) * (ch + 26)))
		var c = deck.get(i)
		if L.t(c):
			drawCard(c, cx, cy, cw, ch)
		else:
			box.call(cx, cy, cw, ch, 16, {1: 0.88, 2: 0.78, 3: 0.6}, {1: 0.6, 2: 0.42, 3: 0.24}, 3)
			text.call("빈 칸", cx, ((cy + L.div(ch, 2)) - 12), cw, "center", 0.9, {1: 0.6, 2: 0.42, 3: 0.24}, false)
	var my = ((y0 + (2 * (ch + 26))) + 6)
	box.call((P.get("x") + 26), my, (P.get("w") - 52), 70, 22, DARKW, INK, 4)
	col({1: 0.66, 2: 0.36, 3: 0.92})
	LG.circle("fill", (P.get("x") + 70), (my + 35), 20)
	text.call(("평균 마나 " + L.tostring((ctx.get("avgMana") if L.t(ctx.get("avgMana")) else "0")) + "   ·   카드 " + L.tostring(L.tostring(L.length(deck))) + " / 8"), (P.get("x") + 104), (my + 20), (P.get("w") - 140), "left", 1.05, PAPER, false)
	box.call(EDIT.get("x"), (EDIT.get("y") + 6), EDIT.get("w"), EDIT.get("h"), 22, {1: 0.36, 2: 0.56, 3: 0.16}, INK, 4)
	box.call(EDIT.get("x"), EDIT.get("y"), EDIT.get("w"), (EDIT.get("h") - 6), 22, {1: 0.55, 2: 0.78, 3: 0.25}, INK, 4)
	text.call("덱 편집", EDIT.get("x"), (EDIT.get("y") + 18), EDIT.get("w"), "center", 1.4)
	LG.pop()
	LG.setColor(1, 1, 1)

func mousepressed(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	press = {"x": x, "y": y}
	return true

func mousereleased(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var p = press
	press = null
	if (not L.t(p)):
		return null
	if L.t(inRect(CLOSE, x, y)):
		close()
		return "close"
	if L.t(inRect(EDIT, x, y)):
		close()
		return "edit"
	if (not L.t(inRect(P, x, y))):
		close()
		return "close"
	return null

