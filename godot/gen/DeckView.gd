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
	P = {"x": 24, "y": 96, "w": 672, "h": 1119}
	HEAD = 84
	CLOSE = {"x": ((P.get("x") + P.get("w")) - 74), "y": (P.get("y") + 14), "w": 58, "h": 56}
	EDIT = {"x": ((P.get("x") + L.div(P.get("w"), 2)) - 150), "y": ((P.get("y") + P.get("h")) - 104), "w": 300, "h": 80}
	INK = {1: 0.23, 2: 0.14, 3: 0.09}
	PAPER = {1: 0.98, 2: 0.89, 3: 0.71}
	WOOD = {1: 0.2, 2: 0.32, 3: 0.56}
	DARKW = {1: 0.08, 2: 0.11, 3: 0.21}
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
	var cw = 184
	var ch = L.floor_((cw * ArmyUI.CARD_ASPECT))
	var gx = L.div((P.get("w") - (3 * cw)), 4)
	var gy = 18
	var y0 = ((P.get("y") + HEAD) + 24)
	var deck = (ctx.get("deck") if L.t(ctx.get("deck")) else {})
	for i in range(1, int(8) + 1):
		var row = L.floor_(L.div((i - 1), 3))
		var colI = L.mod((i - 1), 3)
		var cx = ((P.get("x") + gx) + (colI * (cw + gx)))
		if (row == 2):
			cx = ((P.get("x") + L.div((P.get("w") - ((2 * cw) + gx)), 2)) + (colI * (cw + gx)))
		var cy = (y0 + (row * (ch + gy)))
		var c = deck.get(i)
		if ((L.t(c) and L.t(c.get("id"))) and L.t(ctx.get("account"))):
			ArmyUI.drawDeckCard(ctx.get("account"), c.get("id"), cx, cy, cw, PAPER)
		else:
			box.call(cx, cy, cw, ch, 14, {1: 0.88, 2: 0.78, 3: 0.6}, {1: 0.6, 2: 0.42, 3: 0.24}, 3)
			text.call("빈 칸", cx, ((cy + L.div(ch, 2)) - 12), cw, "center", 0.9, {1: 0.6, 2: 0.42, 3: 0.24}, false)
	var my = (((y0 + (3 * ch)) + (2 * gy)) + 18)
	box.call((P.get("x") + 26), my, (P.get("w") - 52), 64, 22, DARKW, INK, 4)
	col({1: 0.66, 2: 0.36, 3: 0.92})
	LG.circle("fill", (P.get("x") + 70), (my + 32), 20)
	text.call(("평균 마나 " + L.tostring((ctx.get("avgMana") if L.t(ctx.get("avgMana")) else "0")) + "   ·   카드 " + L.tostring(L.tostring(L.length(deck))) + " / 8"), (P.get("x") + 104), (my + 17), (P.get("w") - 140), "left", 1.05, PAPER, false)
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

