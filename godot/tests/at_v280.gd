extends Node
## v0.28 자동 테스트: 클래시 로얄식 세로 맵(RB_MAP=23~32)에서 자동 전투 → 스크린샷
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g280_%s.png" % n)
	print("[AT] shot ", n)
func _ready() -> void:
	var mp := int(OS.get_environment("RB_MAP"))
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func():
			var f = app.UI["matching"].get("found")
			if f: f["mapIndex"] = mp
			app.UI["matching"].set("foundT", 9.0); return 200,
		func(): app.UI["autoBattle"] = true; app.World["blueGold"] = 2500; app.World["redGold"] = 2500; return 700,
		func(): shot("m%d" % mp); print("[AT] map=", mp, " name=", app.World["mapInfo"]["name"] if app.World["mapInfo"] else "-", " phase=", app.World["gamePhase"], " units=", app.World["units"].size()); return 5,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
