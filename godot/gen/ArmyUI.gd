extends Node
## army_ui.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var open
var tab
var scroll
var maxScroll
var pressY
var pressX
var pressScroll
var dragged
var selSlot
var icons
var loaded
var TOP
var BOTTOM
var BUILDINGS
var SKILLS
var SPECIALS
var BASIC


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	open = false
	tab = "units"
	scroll = 0
	maxScroll = 0
	pressY = (-1)
	pressX = (-1)
	pressScroll = 0
	dragged = false
	selSlot = 1
	icons = {}
	loaded = false
	TOP = 172
	BOTTOM = 1126
	BUILDINGS = {1: {"id": "barracks", "name": "병영", "art": "barracks", "units": "전사 · 창병", "hp": 1000, "atk": 19, "hpPct": 10, "atkPct": 5}, 2: {"id": "archery", "name": "궁술장", "art": "archery", "units": "궁수", "hp": 900, "atk": 16, "hpPct": 10, "atkPct": 5}, 3: {"id": "mage_tower", "name": "마법사 건물", "art": "mage_tower", "units": "마법사", "hp": 800, "atk": 26, "hpPct": 10, "atkPct": 5}, 4: {"id": "defense_tower", "name": "방어 타워", "art": "defense_tower", "units": "타워 공격", "hp": 650, "atk": 34, "hpPct": 10, "atkPct": 8}, 5: {"id": "castle", "name": "캐슬", "art": "base", "units": "본성", "hp": 1500, "atk": 0, "hpPct": 8, "atkPct": 0}}
	SKILLS = {1: {"id": "aoe", "name": "광역 마법", "icon": "skill_aoe", "need": 0, "cd": 0, "desc": "영웅의 광역 마법으로 범위 피해"}, 2: {"id": "king", "name": "왕의 돌격", "icon": "skill_king", "need": 0, "cd": 0, "desc": "왕이 돌진해 적을 쓸어버림"}, 3: {"id": "meteor", "name": "메테오", "icon": "skill_meteor", "need": 1, "cd": 28, "desc": "운석을 떨어뜨려 큰 범위 피해"}, 4: {"id": "heal", "name": "치유의 빛", "icon": "skill_heal", "need": 3, "cd": 30, "desc": "아군 전체 체력 22% 회복"}, 5: {"id": "warcry", "name": "함성", "icon": "skill_warcry", "need": 5, "cd": 32, "desc": "6초 동안 아군 공격력 +35%"}, 6: {"id": "freeze", "name": "빙결", "icon": "skill_freeze", "need": 8, "cd": 30, "desc": "범위 안의 적을 2초 동안 얼림"}, 7: {"id": "lightning", "name": "번개", "icon": "skill_lightning", "need": 12, "cd": 26, "desc": "적 5명에게 연쇄 번개"}, 8: {"id": "trap", "name": "덫", "icon": "skill_trap", "need": 16, "cd": 28, "desc": "가시 덫을 깔아 피해 + 이동 둔화"}}
	SPECIALS = {1: {"id": "Special1", "need": 5}, 2: {"id": "Special2", "need": 10}}
	BASIC = {"Knight": true, "Archer": true}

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
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		icons[L.k(s.get("id"))] = img(("art/ui/" + L.tostring(s.get("icon")) + ".png"))

func init_(Account = null, _x1 = null, _x2 = null, _x3 = null):
	Account["buildings"] = (Account.get("buildings") if L.t(Account.get("buildings")) else {})
	for _u in L.ipairs(BUILDINGS):
		var b = BUILDINGS[_u]
		if (not L.t(Account.get("buildings").get(L.k(b.get("id"))))):
			Account.get("buildings")[L.k(b.get("id"))] = {"level": 1, "cards": 2}
	if ((not L.t(Account.get("skillDeck"))) or (L.length(Account.get("skillDeck")) < 3)):
		Account["skillDeck"] = {1: "aoe", 2: "king", 3: "meteor"}

func wins(Account = null, _x1 = null, _x2 = null, _x3 = null):
	return (Account.get("matchStats").get("wins") if L.t(Account.get("matchStats")) else 0)

func skillById(id = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		if (s.get("id") == id):
			return s
	return null

func skillUnlocked(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var s = skillById(id)
	return ((s != null) and (wins(Account) >= s.get("need")))

func specialUnlocked(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	for _u in L.ipairs(SPECIALS):
		var sp = SPECIALS[_u]
		if (sp.get("id") == id):
			return (wins(Account) >= sp.get("need"))
	return true

func buildingCost(lv = null, _x1 = null, _x2 = null, _x3 = null):
	return [(2 + (lv * 2)), (150 + (lv * 100))]

func buildingMult(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var bd = null
	for _u in L.ipairs(BUILDINGS):
		var b = BUILDINGS[_u]
		if (b.get("id") == id):
			bd = b
	var st = (Account.get("buildings").get(L.k(id)) if L.t(Account.get("buildings")) else Account.get("buildings"))
	if ((not L.t(bd)) or (not L.t(st))):
		return [1, 1]
	var ex = ((st.get("level") if L.t(st.get("level")) else 1) - 1)
	return [(1 + L.div((ex * bd.get("hpPct")), 100)), (1 + L.div((ex * bd.get("atkPct")), 100))]

func grantBuildingCard(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var b = BUILDINGS.get(L.k(L.random(1, L.length(BUILDINGS))))
	var n = L.random(1, 2)
	Account.get("buildings").get(L.k(b.get("id")))["cards"] = (Account.get("buildings").get(L.k(b.get("id"))).get("cards") + n)
	return {"id": b.get("id"), "name": b.get("name"), "n": n}

func openScreen(tab_2 = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	load_()
	init_(Account)
	open = true
	tab = (tab_2 if L.t(tab_2) else "units")
	scroll = 0

func isOpen(_x1 = null, _x2 = null, _x3 = null):
	return open

func countUpgradable(Account = null, _x1 = null, _x2 = null, _x3 = null):
	init_(Account)
	var n = 0
	for _u in L.ipairs(BUILDINGS):
		var b = BUILDINGS[_u]
		var st = Account.get("buildings").get(L.k(b.get("id")))
		var __m = buildingCost(st.get("level"))
		var c = __m[0] if __m.size() > 0 else null
		var g = __m[1] if __m.size() > 1 else null
		if ((st.get("cards") >= c) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= g)):
			n = (n + 1)
	var __it1 = HeroInv.UNIT_DEFS
	for _u_2 in L.ipairs(__it1):
		var ud = __it1[_u_2]
		var p = Account.get("unitProgress").get(L.k(ud.get("id")))
		var __m_2 = HeroInv.getUnitLevelUpCost(p)
		var c_2 = __m_2[0] if __m_2.size() > 0 else null
		var g_2 = __m_2[1] if __m_2.size() > 1 else null
		if ((p.get("cards") >= c_2) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= g_2)):
			n = (n + 1)
	return n

func drawTopBar(Account = null, _x1 = null, _x2 = null, _x3 = null):
	if L.t(UISkin.ready_):
		LG.setColor(1, 1, 1)
		UISkin.nine(UISkin.sheets.get("wood"), 0, 0, 720, 78, 0.5)
	else:
		LG.setColor(0.2, 0.13, 0.08)
		LG.rectangle("fill", 0, 0, 720, 78)
	var items = {1: {"x": 18, "w": 220, "ic": "gold", "txt": L.tostring((Account.get("gold") if L.t(Account.get("gold")) else 0)), "col": {1: 1, 2: 0.9, 3: 0.4}}, 2: {"x": 250, "w": 200, "ic": "gem", "txt": L.tostring((Account.get("gems") if L.t(Account.get("gems")) else 0)), "col": {1: 0.9, 2: 0.75, 3: 1}}, 3: {"x": 462, "w": 240, "ic": "medal", "txt": L.tostring((Account.get("vp") if L.t(Account.get("vp")) else 0)), "col": {1: 1, 2: 1, 3: 1}}}
	for _u in L.ipairs(items):
		var it = items[_u]
		LG.setColor(0, 0, 0, 0.45)
		LG.rectangle("fill", it.get("x"), 16, it.get("w"), 46, 12)
		if (it.get("ic") == "gold"):
			if L.t(UISkin.ready_):
				LG.setColor(1, 1, 1)
				UISkin.icon("gold", (it.get("x") + 4), 18, 42)
		else:
			LobbyUI.icon(it.get("ic"), (it.get("x") + 6), 20, 38)
		LG.setColor(it.get("col").get(1), it.get("col").get(2), it.get("col").get(3))
		LG.printf(it.get("txt"), (it.get("x") + 50), 27, (it.get("w") - 60), "center", 0, 1.0, 1.0)

func drawBuildingArt(art = null, color = null, x = null, y = null, size = null, _x1 = null, _x2 = null, _x3 = null):
	var set = TeamArt.get_((color if L.t(color) else "Blue"))
	var b = (set.get("buildings").get(L.k(art)) if L.t(set) else set)
	if L.t(b):
		LG.setColor(1, 1, 1)
		var k = L.div(size, L.lmax(b.get("img").getWidth(), b.get("img").getHeight()))
		LG.draw(b.get("img"), (x + L.div(size, 2)), (y + size), 0, k, k, L.div(b.get("img").getWidth(), 2), b.get("img").getHeight())

func statLine(x = null, y = null, label = null, cur = null, nxt = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.75, 0.82, 0.95)
	LG.lprint(label, x, y)
	LG.setColor(1, 1, 1)
	LG.lprint(L.tostring(cur), (x + 62), y)
	LG.setColor(0.35, 1, 0.45)
	LG.lprint(("▶ " + L.tostring(nxt)), (x + 140), y)

func bar(x = null, y = null, w = null, h = null, ratio = null, col = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(0.04, 0.05, 0.1)
	LG.rectangle("fill", x, y, w, h, L.div(h, 2))
	LG.setColor(col.get(1), col.get(2), col.get(3))
	LG.rectangle("fill", x, y, (w * L.lmax(0, L.lmin(1, ratio))), h, L.div(h, 2))

func drawUnitSprite(unitId = null, color = null, cx = null, cy = null, sc = null, trait_ = null, _x1 = null, _x2 = null, _x3 = null):
	var set = TeamArt.get_((color if L.t(color) else "Blue"))
	if (not L.t(set)):
		return
	var kind = TeamArt.unitKind(unitId, trait_)
	var u = set.get("units").get(L.k(kind))
	var anim = ((u.get("idle") if L.t(u.get("idle")) else u.get("run")) if L.t(u) else u)
	if L.t(anim):
		LG.setColor(1, 1, 1)
		TeamArt.drawAnim(anim, cx, cy, 1, (TeamArt.kindScale(kind) * sc), LOV.timer_getTime(), 7)

func buildingRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [18, (((i - 1) * 168) + 52), 684, 156]

func unitRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	var col = L.mod((i - 1), 3)
	var row = L.floor_(L.div((i - 1), 3))
	return [(18 + (col * 232)), (((5 * 168) + 110) + (row * 316)), 220, 300]

func drawUnitsTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(1, 0.9, 0.55)
	LG.lprint("건물", 24, (oy + 10), 0, 1.3, 1.3)
	LG.setColor(0.7, 0.78, 0.9)
	LG.lprint("골드와 건물 카드로 업그레이드 · 전장 건물이 강해집니다", 110, (oy + 16))
	for i in L.ipairs(BUILDINGS):
		var b = BUILDINGS[i]
		var __m = buildingRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		y = (y + oy)
		var st = Account.get("buildings").get(L.k(b.get("id")))
		var lv = st.get("level")
		var __m_2 = buildingCost(lv)
		var needC = __m_2[0] if __m_2.size() > 0 else null
		var needG = __m_2[1] if __m_2.size() > 1 else null
		var can = ((st.get("cards") >= needC) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= needG))
		App.UI_drawPanel(x, y, w, h, 16, {1: 0.08, 2: 0.11, 3: 0.18, 4: 0.96}, ({1: 0.4, 2: 1, 3: 0.5, 4: 0.9} if L.t(can) else {1: 0.95, 2: 0.78, 3: 0.28, 4: 0.7}), 2)
		LG.setColor(0.14, 0.22, 0.34)
		LG.rectangle("fill", (x + 14), (y + 14), 128, 128, 12)
		drawBuildingArt(b.get("art"), Account.get("playerColor"), (x + 18), (y + 14), 118)
		LG.setColor(0.1, 0.1, 0.15, 0.85)
		LG.rectangle("fill", (x + 14), (y + 112), 60, 30, 8)
		LG.setColor(1, 0.9, 0.4)
		LG.lprint(("Lv." + L.tostring(lv)), (x + 20), (y + 118))
		LG.setColor(1, 1, 1)
		LG.lprint(b.get("name"), (x + 158), (y + 14), 0, 1.25, 1.25)
		LG.setColor(0.65, 0.75, 0.9)
		LG.lprint(b.get("units"), (x + 300), (y + 20))
		var ex = (lv - 1)
		var hpNow = L.floor_((b.get("hp") * (1 + L.div((ex * b.get("hpPct")), 100))))
		var hpNext = L.floor_((b.get("hp") * (1 + L.div(((ex + 1) * b.get("hpPct")), 100))))
		statLine((x + 158), (y + 52), "체력", hpNow, hpNext)
		if (b.get("atk") > 0):
			var aNow = L.floor_(((b.get("atk") * (1 + L.div((ex * b.get("atkPct")), 100))) + 0.5))
			var aNext = L.floor_(((b.get("atk") * (1 + L.div(((ex + 1) * b.get("atkPct")), 100))) + 0.5))
			statLine((x + 158), (y + 80), "공격", aNow, aNext)
		else:
			LG.setColor(0.75, 0.82, 0.95)
			LG.lprint("본성 체력이 오릅니다", (x + 158), (y + 80))
		bar((x + 158), (y + 114), 250, 24, L.div(st.get("cards"), needC), {1: 0.35, 2: 0.75, 3: 1})
		LG.setColor(1, 1, 1)
		LG.printf((L.tostring(st.get("cards")) + " / " + L.tostring(needC)), (x + 158), (y + 117), 250, "center")
		var bx = (x + 428)
		var by = (y + 46)
		App.UI_drawButton(bx, by, 238, 88, ("업그레이드\n" + L.tostring(needG) + "G"), ({1: 0.2, 2: 0.62, 3: 0.3} if L.t(can) else {1: 0.25, 2: 0.3, 3: 0.4}), {1: 1, 2: 1, 3: 1}, (App.UI_isHovered(bx, by, 238, 88, true) if L.t(can) else can), (not L.t(can)), 12, 1.0)
	var hy = ((oy + (5 * 168)) + 62)
	LG.setColor(1, 0.9, 0.55)
	LG.lprint("덱 · 유닛", 24, hy, 0, 1.3, 1.3)
	LG.setColor(0.7, 0.78, 0.9)
	LG.lprint("카드를 눌러 레벨업 (카드 + 골드)", 160, (hy + 6))
	var list = {}
	var __it2 = HeroInv.UNIT_DEFS
	for _u in L.ipairs(__it2):
		var ud = __it2[_u]
		L.tinsert(list, {"id": ud.get("id"), "ud": ud})
	for _u_2 in L.ipairs(SPECIALS):
		var sp = SPECIALS[_u_2]
		L.tinsert(list, {"id": sp.get("id"), "special": sp})
	var heroDef = HeroRoster.getSelectedHero(Account)
	for i_2 in L.ipairs(list):
		var it = list[i_2]
		var __m_3 = unitRect(i_2)
		var x_2 = __m_3[0] if __m_3.size() > 0 else null
		var y_2 = __m_3[1] if __m_3.size() > 1 else null
		var w_2 = __m_3[2] if __m_3.size() > 2 else null
		var h_2 = __m_3[3] if __m_3.size() > 3 else null
		y_2 = (y_2 + oy)
		var spec = heroDef.get("units").get(L.k(it.get("id")))
		var nm = (spec.get("name") if L.t(spec) else it.get("id"))
		if L.t(it.get("ud")):
			var p = Account.get("unitProgress").get(L.k(it.get("id")))
			var __m_4 = HeroInv.getUnitLevelUpCost(p)
			var needC_2 = __m_4[0] if __m_4.size() > 0 else null
			var needG_2 = __m_4[1] if __m_4.size() > 1 else null
			var can_2 = ((p.get("cards") >= needC_2) and ((Account.get("gold") if L.t(Account.get("gold")) else 0) >= needG_2))
			App.UI_drawPanel(x_2, y_2, w_2, h_2, 14, {1: 0.1, 2: 0.12, 3: 0.22, 4: 0.96}, ({1: 0.4, 2: 1, 3: 0.5, 4: 1} if L.t(can_2) else {1: it.get("ud").get("color").get(1), 2: it.get("ud").get("color").get(2), 3: it.get("ud").get("color").get(3), 4: 0.8}), 2)
			LG.setColor((it.get("ud").get("color").get(1) * 0.35), (it.get("ud").get("color").get(2) * 0.35), (it.get("ud").get("color").get(3) * 0.35), 0.9)
			LG.rectangle("fill", (x_2 + 10), (y_2 + 40), (w_2 - 20), 160, 10)
			drawUnitSprite(it.get("id"), Account.get("playerColor"), (x_2 + L.div(w_2, 2)), (y_2 + 186), 1.0, (spec.get("trait") if L.t(spec) else spec))
			LG.setColor(0.1, 0.1, 0.15, 0.9)
			LG.rectangle("fill", (x_2 + 10), (y_2 + 8), 76, 28, 8)
			LG.setColor(1, 0.9, 0.4)
			LG.lprint(("Lv." + L.tostring(p.get("level"))), (x_2 + 18), (y_2 + 13))
			LobbyUI.icon("check", ((x_2 + w_2) - 44), (y_2 + 4), 36)
			if L.t(BASIC.get(L.k(it.get("id")))):
				LG.setColor(0.25, 0.45, 0.75)
				LG.rectangle("fill", (x_2 + 92), (y_2 + 8), 62, 28, 8)
				LG.setColor(1, 1, 1)
				LG.printf("기본", (x_2 + 92), (y_2 + 13), 62, "center")
			LG.setColor(1, 1, 1)
			LG.printf(nm, x_2, (y_2 + 210), w_2, "center", 0, 1.0, 1.0)
			bar((x_2 + 14), (y_2 + 240), (w_2 - 28), 22, L.div(p.get("cards"), needC_2), ({1: 0.4, 2: 1, 3: 0.5} if L.t(can_2) else {1: 0.35, 2: 0.75, 3: 1}))
			LG.setColor(1, 1, 1)
			LG.printf((L.tostring(p.get("cards")) + "/" + L.tostring(needC_2)), (x_2 + 14), (y_2 + 243), (w_2 - 28), "center")
			LG.setColor((0.5 if L.t(can_2) else 0.7), (1 if L.t(can_2) else 0.75), (0.6 if L.t(can_2) else 0.85))
			LG.printf((("레벨업 " + L.tostring(needG_2) + "G") if L.t(can_2) else ("다음 " + L.tostring(needG_2) + "G")), x_2, (y_2 + 270), w_2, "center")
		else:
			var open_2 = specialUnlocked(Account, it.get("id"))
			App.UI_drawPanel(x_2, y_2, w_2, h_2, 14, {1: 0.08, 2: 0.09, 3: 0.14, 4: 0.96}, ({1: 0.95, 2: 0.78, 3: 0.28, 4: 0.8} if L.t(open_2) else {1: 0.4, 2: 0.42, 3: 0.5, 4: 0.7}), 2)
			LG.setColor(0.12, 0.13, 0.2)
			LG.rectangle("fill", (x_2 + 10), (y_2 + 40), (w_2 - 20), 160, 10)
			drawUnitSprite(it.get("id"), (Account.get("playerColor") if L.t(open_2) else "Black"), (x_2 + L.div(w_2, 2)), (y_2 + 186), 1.0, (spec.get("trait") if L.t(spec) else spec))
			LG.setColor(1, 1, 1)
			LG.printf(nm, x_2, (y_2 + 210), w_2, "center")
			if L.t(open_2):
				LG.setColor(0.6, 1, 0.7)
				LG.printf("해금됨 · 전장 카드로 생산", (x_2 + 6), (y_2 + 244), (w_2 - 12), "center", 0, 0.9, 0.9)
			else:
				LG.setColor(0, 0, 0, 0.55)
				LG.rectangle("fill", (x_2 + 10), (y_2 + 40), (w_2 - 20), 160, 10)
				LobbyUI.icon("lock", ((x_2 + L.div(w_2, 2)) - 28), (y_2 + 80), 56)
				LG.setColor(1, 0.85, 0.5)
				LG.printf(("미획득 · " + L.tostring(it.get("special").get("need")) + "승 해금"), x_2, (y_2 + 248), w_2, "center")
	var rows = L.ceil_(L.div(L.length(list), 3))
	return ((((5 * 168) + 110) + (rows * 316)) + 20)

func skillCard(s = null, x = null, y = null, w = null, h = null, state = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	var ic = icons.get(L.k(s.get("id")))
	App.UI_drawPanel(x, y, w, h, 14, {1: 0.1, 2: 0.12, 3: 0.22, 4: 0.96}, ({1: 0.4, 2: 0.42, 3: 0.5, 4: 0.7} if (state == "lock") else {1: 0.95, 2: 0.78, 3: 0.28, 4: 0.9}), 2)
	if L.t(ic):
		LG.setColor(1, 1, 1, (0.45 if (state == "lock") else 1))
		var k = L.div((w - 40), ic.getWidth())
		LG.draw(ic, (x + 20), (y + 16), 0, k, k)
	LG.setColor(1, 1, 1, (0.7 if (state == "lock") else 1))
	LG.printf(s.get("name"), x, ((y + w) - 14), w, "center")
	LG.setColor(0.75, 0.82, 0.95, (0.6 if (state == "lock") else 1))
	LG.printf(s.get("desc"), (x + 8), ((y + w) + 14), L.div((w - 16), 0.8), "center", 0, 0.8, 0.8)
	if (state == "lock"):
		LobbyUI.icon("lock", ((x + L.div(w, 2)) - 26), (y + 40), 52)
		LG.setColor(1, 0.85, 0.5)
		LG.printf((L.tostring(s.get("need")) + "승 해금"), x, ((y + h) - 30), w, "center")
	elif (state == "deck"):
		LobbyUI.icon("check", ((x + w) - 40), (y + 4), 34)

func deckRect(i = null, _x1 = null, _x2 = null, _x3 = null):
	return [(30 + ((i - 1) * 226)), 52, 208, 300]

func cardRect(i = null, top = null, _x1 = null, _x2 = null, _x3 = null):
	var col = L.mod((i - 1), 3)
	var row = L.floor_(L.div((i - 1), 3))
	return [(30 + (col * 226)), (top + (row * 316)), 208, 300]

func skillLists(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var own = {}
	var lock = {}
	for _u in L.ipairs(SKILLS):
		var s = SKILLS[_u]
		var inDeck = false
		var __it3 = Account.get("skillDeck")
		for _u_2 in L.ipairs(__it3):
			var d = __it3[_u_2]
			if (d == s.get("id")):
				inDeck = true
		if (not L.t(inDeck)):
			if (wins(Account) >= s.get("need")):
				L.tinsert(own, s)
			else:
				L.tinsert(lock, s)
	return [own, lock]

func drawSkillsTab(Account = null, oy = null, _x1 = null, _x2 = null, _x3 = null):
	LG.setColor(1, 0.9, 0.55)
	LG.lprint("덱 (3칸)", 24, (oy + 10), 0, 1.3, 1.3)
	LG.setColor(0.7, 0.78, 0.9)
	LG.lprint("칸을 고른 뒤 아래 카드를 눌러 바꾸기", 170, (oy + 16))
	for i in range(1, int(3) + 1):
		var __m = deckRect(i)
		var x = __m[0] if __m.size() > 0 else null
		var y = __m[1] if __m.size() > 1 else null
		var w = __m[2] if __m.size() > 2 else null
		var h = __m[3] if __m.size() > 3 else null
		y = (y + oy)
		var s = skillById(Account.get("skillDeck").get(i))
		if (selSlot == i):
			LG.setColor(0.4, 1, 0.5, (0.5 + (0.3 * sin((LOV.timer_getTime() * 5)))))
			LG.rectangle("fill", (x - 6), (y - 6), (w + 12), (h + 12), 18)
		if L.t(s):
			skillCard(s, x, y, w, h, "deck", Account)
		else:
			App.UI_drawPanel(x, y, w, h, 14, {1: 0.06, 2: 0.07, 3: 0.1, 4: 0.9}, {1: 0.4, 2: 0.4, 3: 0.5, 4: 0.6}, 2)
	var __m_2 = skillLists(Account)
	var own = __m_2[0] if __m_2.size() > 0 else null
	var lock = __m_2[1] if __m_2.size() > 1 else null
	var top = ((52 + 300) + 70)
	LG.setColor(1, 0.9, 0.55)
	LG.lprint("카드", 24, ((oy + top) - 46), 0, 1.3, 1.3)
	for i_2 in L.ipairs(own):
		var s_2 = own[i_2]
		var __m_3 = cardRect(i_2, top)
		var x_2 = __m_3[0] if __m_3.size() > 0 else null
		var y_2 = __m_3[1] if __m_3.size() > 1 else null
		var w_2 = __m_3[2] if __m_3.size() > 2 else null
		var h_2 = __m_3[3] if __m_3.size() > 3 else null
		skillCard(s_2, x_2, (y_2 + oy), w_2, h_2, "own", Account)
	if (L.length(own) == 0):
		LG.setColor(0.7, 0.75, 0.85)
		LG.lprint("덱에 넣지 않은 스킬이 없습니다", 30, ((oy + top) + 10))
	var top2 = ((top + (L.lmax(1, L.ceil_(L.div(L.length(own), 3))) * 316)) + 70)
	LG.setColor(1, 0.9, 0.55)
	LG.lprint("미해금", 24, ((oy + top2) - 46), 0, 1.3, 1.3)
	for i_3 in L.ipairs(lock):
		var s_3 = lock[i_3]
		var __m_4 = cardRect(i_3, top2)
		var x_3 = __m_4[0] if __m_4.size() > 0 else null
		var y_3 = __m_4[1] if __m_4.size() > 1 else null
		var w_3 = __m_4[2] if __m_4.size() > 2 else null
		var h_3 = __m_4[3] if __m_4.size() > 3 else null
		skillCard(s_3, x_3, (y_3 + oy), w_3, h_3, "lock", Account)
	return ((top2 + (L.ceil_(L.div(L.length(lock), 3)) * 316)) + 20)

func draw_(Account = null, PortraitW = null, PortraitH = null, _x1 = null, _x2 = null, _x3 = null):
	var sx = L.div(LG.getWidth(), PortraitW)
	var sy = L.div(LG.getHeight(), PortraitH)
	LG.push()
	LG.scale(sx, sy)
	LG.clear(0.1, 0.13, 0.22)
	for i in range(0, int(15) + 1):
		LG.setColor((0.13 + (i * 0.004)), (0.17 + (i * 0.004)), 0.28, 1)
		LG.rectangle("fill", 0, (i * 80), 720, 81)
	LG.setScissor(0, (TOP * sy), LG.getWidth(), ((BOTTOM - TOP) * sy))
	var oy = (TOP - scroll)
	var contentH = null
	if (tab == "units"):
		contentH = drawUnitsTab(Account, oy)
	else:
		contentH = drawSkillsTab(Account, oy)
	LG.setScissor()
	maxScroll = L.lmax(0, (contentH - (BOTTOM - TOP)))
	drawTopBar(Account)
	LG.setColor(0.08, 0.1, 0.17, 0.97)
	LG.rectangle("fill", 0, 78, 720, 94)
	var tabs = {1: {"id": "units", "label": "병사"}, 2: {"id": "skills", "label": "스킬"}}
	for i_2 in L.ipairs(tabs):
		var tb = tabs[i_2]
		var tx = (24 + ((i_2 - 1) * 236))
		var on = (tab == tb.get("id"))
		App.UI_drawButton(tx, 92, 224, 66, tb.get("label"), ({1: 0.95, 2: 0.7, 3: 0.15} if L.t(on) else {1: 0.18, 2: 0.26, 3: 0.42}), ({1: 0.2, 2: 0.1, 3: 0} if L.t(on) else {1: 1, 2: 1, 3: 1}), App.UI_isHovered(tx, 92, 224, 66, true), false, 10, 1.25)
	LG.setColor(1, 0.92, 0.6)
	LG.printf("덱", 520, 104, L.div(180, 1.6), "center", 0, 1.6, 1.6)
	if (maxScroll > 0):
		var trackH = ((BOTTOM - TOP) - 20)
		var thumb = L.lmax(60, L.div((trackH * (BOTTOM - TOP)), ((BOTTOM - TOP) + maxScroll)))
		var ty = ((TOP + 10) + L.div(((trackH - thumb) * scroll), maxScroll))
		LG.setColor(1, 1, 1, 0.25)
		LG.rectangle("fill", 708, ty, 6, thumb, 3)
	LobbyUI.drawNav("army", {"army": countUpgradable(Account)})
	LobbyUI.drawToast(720, 1280)
	LG.pop()

func update_(dt = null, _x1 = null, _x2 = null, _x3 = null):
	if ((pressY >= 0) and L.t(LOV.mouse_isDown(1))):
		var my = (LOV.mouse_getY() * L.div(1280, L.lmax(1, LG.getHeight())))
		var d = (pressY - my)
		if (abs(d) > 12):
			dragged = true
		if L.t(dragged):
			scroll = L.lmax(0, L.lmin(maxScroll, (pressScroll + d)))

func wheel(dy = null, _x1 = null, _x2 = null, _x3 = null):
	scroll = L.lmax(0, L.lmin(maxScroll, (scroll - (dy * 80))))

func mousepressed(x = null, y = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (y >= LobbyUI.NAV_HIT):
		var nav = LobbyUI.navClick(x, y)
		if (L.t(nav) and (nav != "army")):
			open = false
			return nav
		if (nav == "army"):
			open = false
		return null
	var __it4 = {1: "units", 2: "skills"}
	for i in L.ipairs(__it4):
		var id = __it4[i]
		if L.t(inside(x, y, (24 + ((i - 1) * 236)), 92, 224, 66)):
			tab = id
			scroll = 0
			SFX.play("click")
			return null
	if ((y >= TOP) and (y <= BOTTOM)):
		var __a5 = x
		var __a6 = y
		var __a7 = scroll
		var __a8 = false
		pressX = __a5
		pressY = __a6
		pressScroll = __a7
		dragged = __a8
	return null

func tapUnits(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(BUILDINGS):
		var b = BUILDINGS[i]
		var __m = buildingRect(i)
		var bx = __m[0] if __m.size() > 0 else null
		var by = __m[1] if __m.size() > 1 else null
		var bw = __m[2] if __m.size() > 2 else null
		var bh = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, (bx + 428), (by + 46), 238, 88)):
			var st = Account.get("buildings").get(L.k(b.get("id")))
			var __m_2 = buildingCost(st.get("level"))
			var c = __m_2[0] if __m_2.size() > 0 else null
			var g = __m_2[1] if __m_2.size() > 1 else null
			if (st.get("cards") < c):
				LobbyUI.toast((L.tostring(b.get("name")) + " 카드가 부족합니다 (" + L.tostring(st.get("cards")) + "/" + L.tostring(c) + ")"))
			elif ((Account.get("gold") if L.t(Account.get("gold")) else 0) < g):
				LobbyUI.toast(("골드가 부족합니다 (필요 " + L.tostring(g) + "G)"))
			else:
				st["cards"] = (st.get("cards") - c)
				Account["gold"] = (Account.get("gold") - g)
				st["level"] = (st.get("level") + 1)
				LobbyUI.toast((L.tostring(b.get("name")) + " Lv." + L.tostring(st.get("level")) + " 업그레이드!"))
				SFX.play("coin")
				SaveSystem.save(Account)
			return
	var __it9 = HeroInv.UNIT_DEFS
	for i_2 in L.ipairs(__it9):
		var ud = __it9[i_2]
		var __m_3 = unitRect(i_2)
		var ux = __m_3[0] if __m_3.size() > 0 else null
		var uy = __m_3[1] if __m_3.size() > 1 else null
		var uw = __m_3[2] if __m_3.size() > 2 else null
		var uh = __m_3[3] if __m_3.size() > 3 else null
		if L.t(inside(x, y, ux, uy, uw, uh)):
			var ok = HeroInv.levelUpUnit(Account, ud.get("id"))
			LobbyUI.toast(HeroInv.toastMsg)
			if L.t(ok):
				SFX.play("coin")
				SaveSystem.save(Account)
			return
	for k in L.ipairs(SPECIALS):
		var sp = SPECIALS[k]
		var __m_4 = unitRect((L.length(HeroInv.UNIT_DEFS) + k))
		var ux_2 = __m_4[0] if __m_4.size() > 0 else null
		var uy_2 = __m_4[1] if __m_4.size() > 1 else null
		var uw_2 = __m_4[2] if __m_4.size() > 2 else null
		var uh_2 = __m_4[3] if __m_4.size() > 3 else null
		if L.t(inside(x, y, ux_2, uy_2, uw_2, uh_2)):
			if L.t(specialUnlocked(Account, sp.get("id"))):
				LobbyUI.toast("전장에서 해금 카드를 고르면 생산할 수 있어요")
			else:
				LobbyUI.toast((L.tostring(sp.get("need")) + "승을 달성하면 해금됩니다"))
			return

func tapSkills(Account = null, x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(1, int(3) + 1):
		var __m = deckRect(i)
		var dx = __m[0] if __m.size() > 0 else null
		var dy = __m[1] if __m.size() > 1 else null
		var dw = __m[2] if __m.size() > 2 else null
		var dh = __m[3] if __m.size() > 3 else null
		if L.t(inside(x, y, dx, dy, dw, dh)):
			selSlot = i
			SFX.play("click")
			return
	var __m_2 = skillLists(Account)
	var own = __m_2[0] if __m_2.size() > 0 else null
	var lock = __m_2[1] if __m_2.size() > 1 else null
	var top = ((52 + 300) + 70)
	for i_2 in L.ipairs(own):
		var s = own[i_2]
		var __m_3 = cardRect(i_2, top)
		var cx = __m_3[0] if __m_3.size() > 0 else null
		var cy = __m_3[1] if __m_3.size() > 1 else null
		var cw = __m_3[2] if __m_3.size() > 2 else null
		var ch = __m_3[3] if __m_3.size() > 3 else null
		if L.t(inside(x, y, cx, cy, cw, ch)):
			Account.get("skillDeck")[L.k(selSlot)] = s.get("id")
			LobbyUI.toast((L.tostring(selSlot) + "번 칸: " + L.tostring(s.get("name"))))
			SFX.play("click")
			SaveSystem.save(Account)
			return
	var top2 = ((top + (L.lmax(1, L.ceil_(L.div(L.length(own), 3))) * 316)) + 70)
	for i_3 in L.ipairs(lock):
		var s_2 = lock[i_3]
		var __m_4 = cardRect(i_3, top2)
		var cx_2 = __m_4[0] if __m_4.size() > 0 else null
		var cy_2 = __m_4[1] if __m_4.size() > 1 else null
		var cw_2 = __m_4[2] if __m_4.size() > 2 else null
		var ch_2 = __m_4[3] if __m_4.size() > 3 else null
		if L.t(inside(x, y, cx_2, cy_2, cw_2, ch_2)):
			LobbyUI.toast((L.tostring(s_2.get("name")) + ": " + L.tostring(s_2.get("need")) + "승을 달성하면 해금"))
			return

func mousereleased(x = null, y = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	if (pressY < 0):
		return
	var wasDrag = dragged
	pressY = (-1)
	dragged = false
	if L.t(wasDrag):
		return
	var cy = ((y - TOP) + scroll)
	if (tab == "units"):
		tapUnits(Account, x, cy)
	else:
		tapSkills(Account, x, cy)

