extends Node
## v0.31 자동 테스트: 회전 덱 — 옆으로 밀어 돌리기 · 옆 카드 위로 끌어 전장에 놓기 · 톡 눌러 가운데로
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g310_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func info(tag: String) -> void:
	var b = ClashMode.state("blue"); var r = ClashMode.state("red")
	var bt := 0; var rt := 0
	for sl in app.World["blueSlots"].values(): if sl.get("crownTower") and sl["hp"] > 0: bt += 1
	for sl in app.World["redSlots"].values(): if sl.get("crownTower") and sl["hp"] > 0: rt += 1
	print("[AT] ", tag, " t=", snapped(app.World["gameTimer"], 0.1), " mana=", snapped(b["mana"], 0.1), "/", snapped(r["mana"], 0.1), " hand=", b["hand"], " next=", b["nextCard"], " towers=", bt, "/", rt, " units=", app.World["units"].size(), " phase=", app.World["gamePhase"], " slots=", app.World["blueSlots"].size(), "/", app.World["redSlots"].size())
func drag(x0: float, y0: float, x1: float, y1: float, n: int) -> void:
	LOV.last_mouse = Vector2(x0, y0)
	app.love_mousepressed(x0, y0, 1)
	for k in range(1, n + 1):
		var x = lerp(x0, x1, float(k) / n); var y = lerp(y0, y1, float(k) / n)
		LOV.last_mouse = Vector2(x, y)
		app.love_mousemoved(x, y, (x1 - x0) / n, (y1 - y0) / n)
		app.love_update(1.0 / 60.0)
	app.love_mousereleased(x1, y1, 1)
func dial() -> String:
	var d = app.UI["dial"]
	if d == null: return "nil"
	return "pos=%s center=%s" % [snapped(d["pos"], 0.01), DeckDial.center(d)]
func _ready() -> void:
	var mp := int(OS.get_environment("RB_MAP"))
	if mp == 0: mp = 23
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func():
			var f = app.UI["matching"].get("found")
			if f: f["mapIndex"] = mp
			app.UI["matching"].set("foundT", 9.0); return 200,
		func(): info("start"); print("[AT] dial ", dial()); shot("start"); ClashMode.state("blue")["mana"] = 10.0; return 5,
		func(): drag(500, 1180, 260, 1185, 12); return 3,
		func(): print("[AT] spun-dragging ", dial()); return 60,
		func(): print("[AT] spun ", dial()); shot("spun"); return 5,
		func(): vclick(160, 1150); return 40,
		func(): print("[AT] tap-left ", dial()); shot("tapped"); return 5,
		func():
			var n0 = app.World["units"].size()
			drag(560, 1160, 300, 880, 14)
			print("[AT] pulled-side units ", n0, " -> ", app.World["units"].size()); return 20,
		func(): info("after-pull"); shot("pulled"); return 5,
		func():
			var n0 = app.World["units"].size()
			drag(360, 1120, 380, 860, 14)
			print("[AT] pulled-center units ", n0, " -> ", app.World["units"].size(), " cd=", ClashMode.cdFrac("blue", DeckDial.center(app.UI["dial"]))); return 30,
		func(): info("after-center"); shot("center"); ClashMode.state("blue")["mana"] = 10.0; return 5,
		func():
			# 끄는 도중 화면 (카드가 손가락을 따라오는지)
			LOV.last_mouse = Vector2(250, 1150); app.love_mousepressed(250, 1150, 1)
			for k in range(8): app.love_mousemoved(250, 1150 - k * 30, 0, -30)
			return 2,
		func(): shot("dragging"); app.love_mousereleased(250, 920, 1); return 30,
		func(): info("end"); shot("end"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
