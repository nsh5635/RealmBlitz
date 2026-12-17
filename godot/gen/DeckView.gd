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
var specialRects
var acc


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
	var cw = 150
	var ch = L.floor_((cw * ArmyUI.CARD_ASPECT))
	var gx = L.div((P.get("w") - (4 * cw)), 5)
	var gy = 16
	var y0 = ((P.get("y") + HEAD) + 20)
	var deck = (ctx.get("deck") if L.t(ctx.get("deck")) else {})
	for i in range(1, int(8) + 1):
		var row = L.floor_(L.div((i - 1), 4))
		var colI = L.mod((i - 1), 4)
		var cx = ((P.get("x") + gx) + (colI * (cw + gx)))
		var cy = (y0 + (row * (ch + gy)))
		var c = deck.get(i)
		if ((L.t(c) and L.t(c.get("id"))) and L.t(ctx.get("account"))):
			ArmyUI.drawDeckCard(ctx.get("account"), c.get("id"), cx, cy, cw, PAPER)
		else:
			box.call(cx, cy, cw, ch, 14, {1: 0.88, 2: 0.78, 3: 0.6}, {1: 0.6, 2: 0.42, 3: 0.24}, 3)
			text.call("빈 칸", cx, ((cy + L.div(ch, 2)) - 12), cw, "center", 0.9, {1: 0.6, 2: 0.42, 3: 0.24}, false)
	var sy = ((y0 + (2 * (ch + gy))) + 6)
	text.call("마법 3장(1회용) · 방어탑 1장  (마법 카드를 누르면 바뀝니다)", (P.get("x") + 24), sy, (P.get("w") - 48), "center", 0.78, {1: 0.45, 2: 0.3, 3: 0.16}, false)
	sy = (sy + 30)
	specialRects = {}
	var acc_2 = ctx.get("account")
	acc = acc_2
	if L.t(acc_2):
		BattleDeck.ensure(acc_2)
	var list = {}
	for i_2 in range(1, int(BattleDeck.SKILL_SLOTS) + 1):
		var k_2 = ""
		if (L.t(acc_2) and L.t(acc_2.get("skillCards").get(i_2))):
			k_2 = acc_2.get("skillCards").get(i_2)
		L.tinsert(list, {"kind": "skill", "slot": i_2, "key": k_2})
	var __it1 = (acc_2.get("bldCards") if L.t(acc_2) else {})
	for i_3 in L.ipairs(__it1):
		var k_3 = __it1[i_3]
		L.tinsert(list, {"kind": "bld", "slot": i_3, "key": k_3})
	for n in L.ipairs(list):
		var it = list[n]
		var cx_2 = ((P.get("x") + gx) + ((n - 1) * (cw + gx)))
		var r = {"x": cx_2, "y": sy, "w": cw, "h": ch, "it": it}
		L.tinsert(specialRects, r)
		if (it.get("key") == ""):
			box.call(cx_2, sy, cw, ch, 14, {1: 0.88, 2: 0.78, 3: 0.6}, {1: 0.6, 2: 0.42, 3: 0.24}, 3)
			text.call("빈 스킬 칸\n(눌러서 고르기)", cx_2, ((sy + L.div(ch, 2)) - 24), cw, "center", 0.8, {1: 0.6, 2: 0.42, 3: 0.24}, false)
		else:
			var id = BattleDeck.bldId(it.get("key"))
			if (it.get("kind") == "skill"):
				id = BattleDeck.skillId(it.get("key"))
			drawSpecial(id, cx_2, sy, cw)
	var my = ((sy + ch) + 18)
	box.call((P.get("x") + 26), my, (P.get("w") - 52), 64, 22, DARKW, INK, 4)
	col({1: 0.66, 2: 0.36, 3: 0.92})
	LG.circle("fill", (P.get("x") + 70), (my + 32), 20)
	var nUnits = 0
	for i_4 in range(1, int(8) + 1):
		if (L.t(deck.get(i_4)) and L.t(deck.get(i_4).get("id"))):
			nUnits = (nUnits + 1)
	var done = (BattleDeck.isComplete(acc_2, nUnits) if L.t(acc_2) else acc_2)
	var msg = ("덱 완성 · 평균 마나 " + L.tostring((ctx.get("avgMana") if L.t(ctx.get("avgMana")) else "0")))
	if (not L.t(done)):
		msg = ("덱 미완성 · " + L.tostring((BattleDeck.missingText(acc_2, nUnits) if L.t(acc_2) else "")))
	var mc = PAPER
	if (not L.t(done)):
		mc = {1: 1.0, 2: 0.55, 3: 0.45}
	LobbyHud.textMid(msg, (P.get("x") + 104), (my + 32), (P.get("w") - 140), "left", 1.0, mc, false)
	var ids = {}
	for i_5 in range(1, int(8) + 1):
		if (L.t(deck.get(i_5)) and L.t(deck.get(i_5).get("id"))):
			L.tinsert(ids, deck.get(i_5).get("id"))
	var prog = RaceSyn.progress(ids)
	var sy2 = (my + 72)
	for k_4 in range(1, int(L.lmin(2, L.length(prog))) + 1):
		var pr = prog.get(k_4)
		var d = RaceSyn.def(pr.get("race"))
		var on = (pr.get("lv") > 0)
		var bg = {1: 0.2, 2: 0.16, 3: 0.12, 4: 0.85}
		if L.t(on):
			bg = {1: 0.13, 2: 0.3, 3: 0.18, 4: 0.92}
		box.call((P.get("x") + 26), sy2, (P.get("w") - 52), 34, 14, bg, INK, 2)
		var __it2 = RaceSyn.STEPS
		for j in L.ipairs(__it2):
			var need = __it2[j]
			if (pr.get("n") >= need):
				col({1: 1.0, 2: 0.84, 3: 0.37})
			else:
				col({1: 0.45, 2: 0.4, 3: 0.35})
			LG.circle("fill", ((P.get("x") + 46) + ((j - 1) * 18)), (sy2 + 17), 6)
		var mc2 = {1: 0.85, 2: 0.8, 3: 0.72}
		if L.t(on):
			mc2 = {1: 1.0, 2: 0.95, 3: 0.75}
		LobbyHud.textMid(RaceSyn.describe(pr.get("race"), pr.get("n")), (P.get("x") + 110), (sy2 + 17), (P.get("w") - 150), "left", 0.72, mc2, false)
		sy2 = (sy2 + 40)
	box.call(EDIT.get("x"), (EDIT.get("y") + 6), EDIT.get("w"), EDIT.get("h"), 22, {1: 0.36, 2: 0.56, 3: 0.16}, INK, 4)
	box.call(EDIT.get("x"), EDIT.get("y"), EDIT.get("w"), (EDIT.get("h") - 6), 22, {1: 0.55, 2: 0.78, 3: 0.25}, INK, 4)
	text.call("덱 편집", EDIT.get("x"), (EDIT.get("y") + 18), EDIT.get("w"), "center", 1.4)
	LG.pop()
	LG.setColor(1, 1, 1)

func drawSpecial(id = null, x = null, y = null, w = null, _x1 = null, _x2 = null, _x3 = null):
	var k = L.div(w, CardFace.W)
	var c = {"name": BattleDeck.nameOf(id), "level": 1, "grade": 1, "cost": BattleDeck.costOf(id), "typeLine": BattleDeck.typeLine(id), "desc": BattleDeck.descOf(id), "race": "human", "noStats": true}
	LG.push()
	LG.translate(x, y)
	LG.scale(k, k)
	var __lf3 = func(ax = null, ay = null, aw = null, ah = null, _x1 = null, _x2 = null, _x3 = null):
		var im = TeamArt.cardArtImage(id, 1)
		if L.t(im):
			LG.setColor(1, 1, 1)
			LG.draw(im, ax, ay, 0, L.div(aw, im.getWidth()), L.div(ah, im.getHeight()))
	CardFace.draw_(c, __lf3)
	LG.pop()

func nextSkill(acc_2 = null, slot = null, _x1 = null, _x2 = null, _x3 = null):
	var cur = (acc_2.get("skillCards").get(L.k(slot)) if L.t(acc_2.get("skillCards").get(L.k(slot))) else "")
	var other = (acc_2.get("skillCards").get(L.k((3 - slot))) if L.t(acc_2.get("skillCards").get(L.k((3 - slot)))) else "")
	var order = BattleDeck.SKILL_ORDER
	var start = 0
	for i in L.ipairs(order):
		var k = order[i]
		if (k == cur):
			start = i
	for step_ in range(1, int(L.length(order)) + 1):
		var k_2 = order.get(L.k((L.mod(((start + step_) - 1), L.length(order)) + 1)))
		if (k_2 != other):
			return k_2
	return cur

func tapSpecial(acc_2 = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	var __it4 = (specialRects if L.t(specialRects) else {})
	for _u in L.ipairs(__it4):
		var r = __it4[_u]
		if (L.t(inRect(r, x, y)) and (r.get("it").get("kind") == "skill")):
			var k = nextSkill(acc_2, r.get("it").get("slot"))
			BattleDeck.putSkill(acc_2, r.get("it").get("slot"), k)
			SFX.play("click")
			return true
	return false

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
	if (L.t(acc) and L.t(tapSpecial(acc, x, y))):
		return "changed"
	if (not L.t(inRect(P, x, y))):
		close()
		return "close"
	return null

