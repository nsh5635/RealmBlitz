extends Node
## v0.31 자동 테스트: v0.32 새 맵 33~40 (RB_MAP) 자동 전투 화면
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g320_%s.png" % n)
	print("[AT] shot ", n)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); app.Account["raceTurn"] = int(OS.get_environment("RB_RACE")); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func():
			var f = app.UI["matching"].get("found")
			if f: f["mapIndex"] = int(OS.get_environment("RB_MAP"))
			app.UI["matching"].set("foundT", 9.0); return 200,
		func(): print("[AT] faction ", app.World["redFaction"]); app.UI["autoBattle"] = true; ClashMode.state("blue")["mana"] = 10.0; ClashMode.state("red")["mana"] = 10.0; return 700,
		func(): shot("mid_" + OS.get_environment("RB_MAP")); print("[AT] map ", app.World["mapInfo"]["name"], " units ", app.World["units"].size(), " towers ", app.World["redSlots"].size()); return 300,
		func(): shot("late"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
