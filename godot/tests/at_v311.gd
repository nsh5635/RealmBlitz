extends Node
## v0.31 자동 테스트: 새 유닛 그림(킷) · 고블린/해골 상대 · 자동 전투 진행 화면
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g311_%s.png" % n)
	print("[AT] shot ", n)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); app.Account["raceTurn"] = int(OS.get_environment("RB_RACE")); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func(): app.UI["matching"].set("foundT", 9.0); return 200,
		func(): print("[AT] faction ", app.World["redFaction"]); app.UI["autoBattle"] = true; ClashMode.state("blue")["mana"] = 10.0; ClashMode.state("red")["mana"] = 10.0; return 700,
		func(): shot("mid"); print("[AT] units ", app.World["units"].size()); return 600,
		func(): shot("late"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
