extends Node
## village_scene.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var STYLES
var STYLE_NAMES
var UNIT_SCALE
var CASTLE
var TOWERS
var PATHS
var PROPS
var HOMES_TILE
var HOMES
var BG
var HOMES_BG
var LAYOUT_TILE
var LAYOUT_BG
var imgs
var tap
var lastPos


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	STYLES = {1: "human", 2: "wooden", 3: "dark", 4: "ice"}
	STYLE_NAMES = {"human": "벽돌 성", "wooden": "나무 요새", "dark": "어둠의 마탑", "ice": "얼음 성"}
	UNIT_SCALE = 1.0
	CASTLE = {"x": 381, "y": 439, "w": 112}
	TOWERS = {1: {"x": 312, "y": 446}, 2: {"x": 466, "y": 446}}
	PATHS = {1: {1: 357, 2: 440, 3: 49, 4: 223}, 2: {1: 60, 2: 615, 3: 600, 4: 45}, 3: {1: 589, 2: 546, 3: 46, 4: 95}}
	PROPS = {1: {1: "windmill", 2: 0, 3: 260, 4: 0.445}, 2: {1: "magic_stone_tower", 2: 158, 3: 255, 4: 0.795}, 3: {1: "house", 2: 583, 3: 393, 4: 0.53}, 4: {1: "well", 2: 436, 3: 517, 4: 0.657}, 5: {1: "watchtower_tall", 2: 16, 3: 435, 4: 0.901}, 6: {1: "campfire", 2: 180, 3: 552, 4: 1.007}, 7: {1: "tree_large", 2: (-44), 3: 552, 4: 0.636}, 8: {1: "tent", 2: 491, 3: 568, 4: 0.848}, 9: {1: "wooden_fence_horizontal", 2: 480, 3: 716, 4: 0.848}, 10: {1: "wooden_fence_horizontal", 2: 567, 3: 716, 4: 0.848}, 11: {1: "tree_medium", 2: 638, 3: 531, 4: 0.636}, 12: {1: "watchtower_short", 2: 16, 3: 668, 4: 0.795}, 13: {1: "red_banner", 2: 107, 3: 684, 4: 0.53}, 14: {1: "wooden_fence_horizontal", 2: 229, 3: 687, 4: 0.848}, 15: {1: "wooden_fence_horizontal", 2: 311, 3: 687, 4: 0.848}, 16: {1: "wooden_fence_vertical", 2: 223, 3: 700, 4: 0.848}, 17: {1: "wooden_fence_vertical", 2: 396, 3: 700, 4: 0.848}, 18: {1: "wooden_fence_horizontal", 2: 229, 3: 790, 4: 0.848}, 19: {1: "wooden_fence_horizontal", 2: 311, 3: 790, 4: 0.848}, 20: {1: "wooden_cart", 2: 431, 3: 769, 4: 0.657}, 21: {1: "wooden_barrel", 2: 523, 3: 806, 4: 0.742}, 22: {1: "bushes_large", 2: 572, 3: 801, 4: 0.901}, 23: {1: "tree_small", 2: 654, 3: 716, 4: 0.53}, 24: {1: "rock_01", 2: 136, 3: 833, 4: 0.636}, 25: {1: "tree_stump_short", 2: 469, 3: 663, 4: 0.53}, 26: {1: "bushes_medium", 2: (-11), 3: 769, 4: 0.742}}
	HOMES_TILE = {1: {"id": "tower", "act": "shoot", "want": "ranged", "x": 72, "y": 454, "tx": 171, "ty": 543}, 2: {"id": "magic", "act": "cast", "want": "magic", "x": 273, "y": 411, "tx": 199, "ty": 266}, 3: {"id": "gate", "act": "patrol", "want": "shield", "x": 501, "y": 472, "x1": 470, "x2": 545}, 4: {"id": "stable", "act": "trot", "want": "cavalry", "x": 550, "y": 708, "x1": 500, "x2": 640}, 5: {"id": "fire", "act": "circle", "want": "heavy", "x": 220, "y": 583, "rx": 58, "ry": 22}, 6: {"id": "march", "act": "march", "want": "lancer", "x": 164, "y": 769, "x2": 330, "y2": 640}, 7: {"id": "arena", "act": "spar", "want": "melee", "x": 316, "y": 745, "x1": 255, "x2": 380}, 8: {"id": "bush", "act": "peek", "want": "sneaky", "x": 616, "y": 846, "up": 24}}
	HOMES = HOMES_TILE
	BG = "art/village/lobby_bg.jpg"
	HOMES_BG = {1: {"id": "tower", "act": "shoot", "want": "ranged", "x": 150, "y": 522, "tx": 62, "ty": 640}, 2: {"id": "magic", "act": "cast", "want": "magic", "x": 598, "y": 668, "tx": 657, "ty": 560}, 3: {"id": "gate", "act": "patrol", "want": "shield", "x": 480, "y": 586, "x1": 424, "x2": 536}, 4: {"id": "stable", "act": "trot", "want": "cavalry", "x": 500, "y": 772, "x1": 420, "x2": 600}, 5: {"id": "fire", "act": "circle", "want": "heavy", "x": 540, "y": 812, "rx": 58, "ry": 20}, 6: {"id": "march", "act": "march", "want": "lancer", "x": 44, "y": 378, "x2": 205, "y2": 715}, 7: {"id": "arena", "act": "spar", "want": "melee", "x": 334, "y": 622, "x1": 284, "x2": 392}, 8: {"id": "bush", "act": "peek", "want": "sneaky", "x": 428, "y": 398, "up": 24}}
	LAYOUT_TILE = {"castle": CASTLE, "towers": TOWERS, "props": PROPS, "target": true, "smokes": {1: {1: 598, 2: 392}, 2: {1: 210, 2: 560}}, "glow": {1: 199, 2: 266}, "homes": HOMES_TILE}
	LAYOUT_BG = {"castle": {"x": 480, "y": 562, "w": 112}, "hideCastle": true, "towers": {1: {"x": 404, "y": 568}, 2: {"x": 556, "y": 568}}, "props": {1: {1: "campfire", 2: 506, 3: 776, 4: 1.0}}, "target": false, "smokes": {1: {1: 540, 2: 790}}, "glow": null, "homes": HOMES_BG}
	imgs = {}
	tap = null

func img(path = null, _x1 = null, _x2 = null, _x3 = null):
	if (imgs.get(L.k(path)) != null):
		return (imgs.get(L.k(path)) if L.t(imgs.get(L.k(path))) else null)
	var im = false
	if L.t(LOV.filesystem_getInfo(path)):
		var __m = L.pcall(Callable(LG, "newImage"), [path])
		var ok = __m[0] if __m.size() > 0 else null
		var r = __m[1] if __m.size() > 1 else null
		if (L.t(ok) and L.t(r)):
			im = r
	imgs[L.k(path)] = im
	return (im if L.t(im) else null)

func roleOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var c = UnitCatalog.get_(id)
	if (not L.t(c)):
		return "melee"
	if L.t(c.get("flanker")):
		return "sneaky"
	var b = c.get("base")
	if (b == "Archer"):
		return "ranged"
	if ((b == "Mage") or (b == "Special1")):
		return "magic"
	if (b == "Horseman"):
		return "cavalry"
	if (b == "Lancer"):
		return "lancer"
	if (b == "Berserker"):
		return "heavy"
	if (b == "Swordsman"):
		return "shield"
	if (id == "Knight"):
		return "shield"
	return "melee"

func assign(deck = null, _x1 = null, _x2 = null, _x3 = null):
	var ids = {}
	for i in range(1, int(8) + 1):
		var id = (deck.get(i) if L.t(deck) else deck)
		if (((L.type_(id) == "string") and (id != "")) and L.t(UnitCatalog.get_(id))):
			L.tinsert(ids, id)
	var used = {}
	var out = {}
	for h in L.ipairs(HOMES):
		var home = HOMES[h]
		for k in L.ipairs(ids):
			var id_2 = ids[k]
			if ((not L.t(used.get(k))) and (roleOf(id_2) == home.get("want"))):
				used[k] = true
				out[h] = id_2
				break
	var h_2 = 1
	for k_2 in L.ipairs(ids):
		var id_3 = ids[k_2]
		if (not L.t(used.get(k_2))):
			while L.t(out.get(L.k(h_2))):
				h_2 = (h_2 + 1)
			if (h_2 > L.length(HOMES)):
				break
			out[L.k(h_2)] = id_3
			used[k_2] = true
	return out

func attackPose(p = null, t = null, every = null, len_ = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod(t, every)
	if (c < len_):
		p["anim"] = "attack"
		p["prog"] = L.div(c, len_)
	return c

func act_shoot(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var p = {"x": home.get("x"), "y": home.get("y"), "face": 1, "anim": "idle"}
	var c = attackPose(p, t, 3.2, 0.9)
	if ((c >= 0.55) and (c < 1.25)):
		p["shot"] = L.div((c - 0.55), 0.7)
	return p

func act_cast(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var p = {"x": home.get("x"), "y": home.get("y"), "face": (-1), "anim": "idle"}
	var c = attackPose(p, t, 4.0, 1.0)
	if ((c >= 0.5) and (c < 1.8)):
		p["spark"] = L.div((c - 0.5), 1.3)
	return p

func act_patrol(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var span = (home.get("x2") - home.get("x1"))
	var walk = L.div(span, 40)
	var cyc = ((walk + 1.2) * 2)
	var c = L.mod(t, cyc)
	var p = {"y": home.get("y"), "anim": "run"}
	if (c < walk):
		p["x"] = (home.get("x1") + L.div((span * c), walk))
		p["face"] = 1
	elif (c < (walk + 1.2)):
		p["x"] = home.get("x2")
		p["face"] = 1
		p["anim"] = "idle"
	elif (c < ((walk * 2) + 1.2)):
		p["x"] = (home.get("x2") - L.div((span * ((c - walk) - 1.2)), walk))
		p["face"] = (-1)
	else:
		p["x"] = home.get("x1")
		p["face"] = (-1)
		p["anim"] = "idle"
	return p

func act_trot(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var span = (home.get("x2") - home.get("x1"))
	var s = L.div((sin((t * 0.9)) + 1), 2)
	var p = {"x": (home.get("x1") + (span * s)), "y": home.get("y"), "anim": "run", "face": 1}
	if (cos((t * 0.9)) < 0):
		p["face"] = (-1)
	p["hop"] = (L.lmax(0, sin((t * 6))) * 4)
	return p

func act_circle(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var a = (t * 0.8)
	var p = {"x": (home.get("x") + (cos(a) * home.get("rx"))), "y": (home.get("y") + (sin(a) * home.get("ry"))), "anim": "run", "face": 1}
	if ((-sin(a)) < 0):
		p["face"] = (-1)
	if (L.mod(t, 7) < 1.0):
		p["anim"] = "attack"
		p["prog"] = L.div(L.mod(t, 7), 1.0)
	return p

func act_march(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var dur = 4.0
	var cyc = ((dur * 2) + 2.0)
	var c = L.mod(t, cyc)
	var p = {"anim": "run", "face": 1}
	var k = null
	if (c < dur):
		k = L.div(c, dur)
	elif (c < (dur + 1.0)):
		k = 1
		p["anim"] = "attack"
		p["prog"] = L.div((c - dur), 1.0)
	elif (c < ((dur * 2) + 1.0)):
		k = (1 - L.div(((c - dur) - 1.0), dur))
		p["face"] = (-1)
	else:
		k = 0
		p["anim"] = "idle"
	p["x"] = (home.get("x") + ((home.get("x2") - home.get("x")) * k))
	p["y"] = (home.get("y") + ((home.get("y2") - home.get("y")) * k))
	return p

func act_spar(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var span = (home.get("x2") - home.get("x1"))
	var s = L.div((sin((t * 0.7)) + 1), 2)
	var p = {"x": (home.get("x1") + (span * s)), "y": home.get("y"), "anim": "run", "face": 1}
	if (cos((t * 0.7)) < 0):
		p["face"] = (-1)
	var c = L.mod(t, 2.6)
	if (c < 0.8):
		p["anim"] = "attack"
		p["prog"] = L.div(c, 0.8)
		p["hop"] = (sin((p.get("prog") * PI)) * 10)
	return p

func act_peek(home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var c = L.mod(t, 6)
	var p = {"x": home.get("x"), "y": home.get("y"), "anim": "idle", "face": (-1)}
	if ((c > 2) and (c < 4.4)):
		var k = L.lmin(1, L.div((c - 2), 0.4), L.div((4.4 - c), 0.4))
		p["y"] = (home.get("y") - (home.get("up") * k))
		if (c > 3.1):
			p["face"] = 1
	return p

func runAct(name = null, home = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	if (name == "shoot"):
		return act_shoot(home, t)
	elif (name == "cast"):
		return act_cast(home, t)
	elif (name == "patrol"):
		return act_patrol(home, t)
	elif (name == "trot"):
		return act_trot(home, t)
	elif (name == "circle"):
		return act_circle(home, t)
	elif (name == "march"):
		return act_march(home, t)
	elif (name == "spar"):
		return act_spar(home, t)
	elif (name == "peek"):
		return act_peek(home, t)
	return {"x": home.get("x"), "y": home.get("y"), "face": 1, "anim": "idle"}

func unitArt(id = null, Account = null, _x1 = null, _x2 = null, _x3 = null):
	var grade = CardGrade.of(Account, id)
	var kind = UnitCatalog.artKind(id, grade)
	var set = TeamArt.get_("Blue")
	var anims = (set.get("units").get(L.k(kind)) if L.t(set) else set)
	return [anims, kind]

func levelOf(Account = null, id = null, _x1 = null, _x2 = null, _x3 = null):
	var p = (Account.get("unitProgress").get(L.k(id)) if L.t(Account.get("unitProgress")) else Account.get("unitProgress"))
	if (L.t(p) and L.t(p.get("level"))):
		return p.get("level")
	return 1

func layout(_x1 = null, _x2 = null, _x3 = null):
	var L_ = LAYOUT_TILE
	if L.t(img(BG)):
		L_ = LAYOUT_BG
	HOMES = L_.get("homes")
	return L_

func drawGround(W = null, H = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var bg = img(BG)
	if L.t(bg):
		var s = L.div(W, bg.getWidth())
		LG.setColor(0.44, 0.62, 0.27)
		LG.rectangle("fill", 0, 0, W, H)
		LG.setColor(1, 1, 1)
		LG.draw(bg, 0, 0, 0, s, s)
		return
	LG.setColor(0.48, 0.69, 0.29)
	LG.rectangle("fill", 0, 0, W, H)
	LG.setColor(1, 1, 0.9, 0.1)
	LG.ellipse("fill", 180, 520, 230, 140)
	LG.ellipse("fill", 330, 760, 210, 130)
	LG.setColor(0.15, 0.35, 0.08, 0.12)
	LG.ellipse("fill", 580, 650, 260, 160)
	for _u in L.ipairs(PATHS):
		var r = PATHS[_u]
		LG.setColor(0.86, 0.75, 0.54)
		LG.rectangle("fill", r.get(1), r.get(2), r.get(3), r.get(4), 24, 24)
		LG.setColor(0.63, 0.47, 0.24, 0.35)
		LG.setLineWidth(3)
		LG.rectangle("line", (r.get(1) + 2), (r.get(2) + 2), (r.get(3) - 4), (r.get(4) - 4), 22, 22)
	LG.setLineWidth(1)

func propItem(p = null, _x1 = null, _x2 = null, _x3 = null):
	var im = img(("art/village/" + L.tostring(p.get(1)) + ".png"))
	if (not L.t(im)):
		return null
	var s = p.get(4)
	var __lf1 = func(_x1 = null, _x2 = null, _x3 = null):
		LG.setColor(1, 1, 1)
		LG.draw(im, p.get(2), p.get(3), 0, s, s)
	return {"y": (p.get(3) + (im.getHeight() * s)), "paint": __lf1}

func smoke(x = null, y = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	for i in range(0, int(2) + 1):
		var k = L.mod(((t * 0.3) + L.div(i, 3)), 1)
		LG.setColor(0.94, 0.94, 0.94, (0.6 * (1 - k)))
		LG.circle("fill", ((x + (k * 14)) + (sin((t + i)) * 3)), (y - (k * 60)), (6 + (k * 10)))

func drawTarget(x = null, y = null, wob = null, _x1 = null, _x2 = null, _x3 = null):
	LG.push()
	LG.translate(x, (y + 24))
	LG.rotate(wob)
	LG.setColor(0.36, 0.22, 0.12)
	LG.rectangle("fill", (-4), (-10), 8, 34)
	var cols = {1: {1: 0.88, 2: 0.33, 3: 0.24}, 2: {1: 1, 2: 0.96, 3: 0.86}, 3: {1: 0.88, 2: 0.33, 3: 0.24}, 4: {1: 1, 2: 0.96, 3: 0.86}}
	for i in L.ipairs(cols):
		var c = cols[i]
		LG.setColor(c.get(1), c.get(2), c.get(3))
		LG.circle("fill", 0, (-24), (24 - ((i - 1) * 6)))
	LG.setColor(0.23, 0.14, 0.09)
	LG.setLineWidth(3)
	LG.circle("line", 0, (-24), 24)
	LG.setLineWidth(1)
	LG.pop()

func nameTag(x = null, y = null, text = null, _x1 = null, _x2 = null, _x3 = null):
	var f = LG.getFont()
	var s = 0.55
	var w = ((f.getWidth(text) * s) + 16)
	LG.setColor(0.98, 0.89, 0.71, 0.92)
	LG.rectangle("fill", (x - L.div(w, 2)), (y + 2), w, ((f.getHeight() * s) + 6), 8, 8)
	LG.setColor(0.23, 0.14, 0.09)
	LG.setLineWidth(2)
	LG.rectangle("line", (x - L.div(w, 2)), (y + 2), w, ((f.getHeight() * s) + 6), 8, 8)
	LG.setLineWidth(1)
	LG.lprint(text, ((x - L.div(w, 2)) + 8), (y + 5), 0, s, s)

func draw_(Account = null, t = null, W = null, H = null, nameOf = null, _x1 = null, _x2 = null, _x3 = null):
	W = (W if L.t(W) else 720)
	H = (H if L.t(H) else 1280)
	var L_ = layout()
	var CASTLE_2 = L_.get("castle")
	var TOWERS_2 = L_.get("towers")
	drawGround(W, H, t)
	var items = {}
	var __it2 = L_.get("props")
	for _u in L.ipairs(__it2):
		var p = __it2[_u]
		var it = propItem(p)
		if L.t(it):
			L.tinsert(items, it)
	var style = (Account.get("castleStyle") if L.t(Account.get("castleStyle")) else "human")
	var base = TeamArt.styleBuilding(style, "base")
	if (L.t(base) and (not L.t(L_.get("hideCastle")))):
		var s = L.div(CASTLE_2.get("w"), base.get("img").getWidth())
		var __lf3 = func(_x1 = null, _x2 = null, _x3 = null):
			LG.setColor(1, 1, 1)
			LG.draw(base.get("img"), (CASTLE_2.get("x") - L.div(CASTLE_2.get("w"), 2)), (CASTLE_2.get("y") - (base.get("img").getHeight() * s)), 0, s, s)
		L.tinsert(items, {"y": CASTLE_2.get("y"), "paint": __lf3})
	var tw = TeamArt.styleBuilding(style, "defense_tower")
	if (L.t(tw) and (not L.t(L_.get("hideCastle")))):
		var s_2 = L.div(52, tw.get("img").getWidth())
		for _u_2 in L.ipairs(TOWERS_2):
			var q = TOWERS_2[_u_2]
			var __lf4 = func(_x1 = null, _x2 = null, _x3 = null):
				LG.setColor(1, 1, 1)
				LG.draw(tw.get("img"), (q.get("x") - 26), (q.get("y") - (tw.get("img").getHeight() * s_2)), 0, s_2, s_2)
			L.tinsert(items, {"y": q.get("y"), "paint": __lf4})
	var res = assign(Account.get("cardDeck"))
	var tags = {}
	lastPos = {}
	for h in L.ipairs(HOMES):
		var home = HOMES[h]
		var id = res.get(h)
		if L.t(id):
			var __m = unitArt(id, Account)
			var anims = __m[0] if __m.size() > 0 else null
			var kind = __m[1] if __m.size() > 1 else null
			var pose = runAct(home.get("act"), home, (t + (h * 1.37)))
			var tap_2 = tap
			var jump = 0
			if (L.t(tap_2) and (tap_2.get("home") == h)):
				var e = (t - tap_2.get("t"))
				if (e < 0.5):
					jump = (sin((L.div(e, 0.5) * PI)) * 26)
			var y = ((pose.get("y") - (pose.get("hop") if L.t(pose.get("hop")) else 0)) - jump)
			lastPos[h] = {"x": pose.get("x"), "y": y}
			if L.t(anims):
				var a = (anims.get(L.k(pose.get("anim"))) if L.t(anims.get(L.k(pose.get("anim")))) else anims.get("idle"))
				var sc = (TeamArt.kindScale(kind) * UNIT_SCALE)
				var __lf5 = func(_x1 = null, _x2 = null, _x3 = null):
					LG.setColor(0, 0, 0, 0.18)
					LG.ellipse("fill", pose.get("x"), pose.get("y"), 16, 6)
					LG.setColor(1, 1, 1)
					TeamArt.drawAnim(a, pose.get("x"), y, pose.get("face"), sc, (t + h), 9, pose.get("prog"))
				L.tinsert(items, {"y": pose.get("y"), "paint": __lf5})
			if (home.get("act") == "shoot"):
				var wob = 0
				if (L.t(pose.get("shot")) and (pose.get("shot") > 0.85)):
					wob = (sin(((pose.get("shot") - 0.85) * 40)) * 0.25)
				if L.t(L_.get("target")):
					var __lf6 = func(_x1 = null, _x2 = null, _x3 = null):
						drawTarget(home.get("tx"), home.get("ty"), wob)
					L.tinsert(items, {"y": (home.get("ty") + 24), "paint": __lf6})
				if (L.t(pose.get("shot")) and (pose.get("shot") < 0.9)):
					var k = L.div(pose.get("shot"), 0.9)
					var ax = ((home.get("x") + 20) + (((home.get("tx") - home.get("x")) - 20) * k))
					var ay = (((home.get("y") - 40) + (((home.get("ty") - home.get("y")) + 40) * k)) - (sin((k * PI)) * 30))
					var __lf7 = func(_x1 = null, _x2 = null, _x3 = null):
						LG.setColor(0.54, 0.35, 0.17)
						LG.setLineWidth(3)
						LG.line((ax - 16), (ay - 3), ax, ay)
						LG.setColor(0.8, 0.84, 0.86)
						LG.circle("fill", ax, ay, 3)
						LG.setLineWidth(1)
					L.tinsert(items, {"y": 2000, "paint": __lf7})
			elif ((home.get("act") == "cast") and L.t(pose.get("spark"))):
				var k_2 = pose.get("spark")
				var __lf8 = func(_x1 = null, _x2 = null, _x3 = null):
					for i in range(0, int(5) + 1):
						var a_2 = (L.div((i * PI), 3) + (k_2 * 2))
						var r = (10 + (k_2 * 34))
						LG.setColor(0.6, 0.85, 1, (1 - k_2))
						LG.circle("fill", (home.get("tx") + (cos(a_2) * r)), (home.get("ty") + ((sin(a_2) * r) * 0.6)), ((4 * (1 - k_2)) + 1))
				L.tinsert(items, {"y": 2000, "paint": __lf8})
			var nm = id
			if L.t(nameOf):
				nm = nameOf.call(id)
			L.tinsert(tags, {"x": pose.get("x"), "y": pose.get("y"), "text": (L.tostring(nm) + " Lv" + L.tostring(levelOf(Account, id)))})
	var __lf9 = func(a_2 = null, b = null, _x1 = null, _x2 = null, _x3 = null):
		return (a_2.get("y") < b.get("y"))
	L.tsort(items, __lf9)
	for _u_3 in L.ipairs(items):
		var it_2 = items[_u_3]
		it_2.get("paint").call()
	var __it10 = L_.get("smokes")
	for i in L.ipairs(__it10):
		var sm = __it10[i]
		smoke(sm.get(1), sm.get(2), (t + (i * 1.4)))
	if L.t(L_.get("glow")):
		var g = L.div((sin((t * 2)) + 1), 2)
		LG.setColor(0.55, 0.85, 1, (0.25 + (0.35 * g)))
		LG.circle("fill", L_.get("glow").get(1), L_.get("glow").get(2), (10 + (6 * g)))
	for _u_4 in L.ipairs(tags):
		var tg = tags[_u_4]
		nameTag(tg.get("x"), tg.get("y"), tg.get("text"))
	LG.setColor(1, 1, 1)

func mousepressed(x = null, y = null, Account = null, t = null, _x1 = null, _x2 = null, _x3 = null):
	var L_ = layout()
	var CASTLE_2 = L_.get("castle")
	if (((((not L.t(L_.get("hideCastle"))) and (x > (CASTLE_2.get("x") - L.div(CASTLE_2.get("w"), 2)))) and (x < (CASTLE_2.get("x") + L.div(CASTLE_2.get("w"), 2)))) and (y > (CASTLE_2.get("y") - 190))) and (y < CASTLE_2.get("y"))):
		var cur = (Account.get("castleStyle") if L.t(Account.get("castleStyle")) else "human")
		var nextI = 1
		for i in L.ipairs(STYLES):
			var s = STYLES[i]
			if (s == cur):
				nextI = (L.mod(i, L.length(STYLES)) + 1)
		Account["castleStyle"] = STYLES.get(L.k(nextI))
		return [true, ("성 모양: " + L.tostring(STYLE_NAMES.get(L.k(Account.get("castleStyle")))))]
	var __it11 = (lastPos if L.t(lastPos) else {})
	for h in L.pairs(__it11):
		var p = __it11[h]
		if (((abs((x - p.get("x"))) < 30) and (y < (p.get("y") + 6))) and (y > (p.get("y") - 70))):
			tap = {"home": h, "t": t}
			return [true, null]
	return [false, null]

