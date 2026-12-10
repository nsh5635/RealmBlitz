extends Node
## v0.30 자동 테스트: 카드 대전 — 성 + 방어 타워 2 · 마나 · 손패 4 + 다음 · 카드 놓기 · 건물 카드 5초 · 2분 승패
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g300_%s.png" % n)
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
		func(): info("start"); shot("start"); return 5,
		func(): vclick(86 + 55, 1280 - 200 + 60); return 5,
		func(): shot("selected"); print("[AT] sel=", app.UI["clashSel"]); return 5,
		func(): vclick(200, 1000); return 10,
		func(): info("placed"); shot("placed"); return 120,
		func(): info("2s"); shot("2s"); app.UI["autoBattle"] = true; return 600,
		func(): info("auto"); shot("auto"); return 900,
		func(): info("later"); shot("later"); app.World["gameTimer"] = 1.0; return 120,
		func(): info("end"); shot("end"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
