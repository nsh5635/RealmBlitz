extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g250_%s.png" % n)
	print("[AT] shot ", n, " ", get_viewport().get_visible_rect().size)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): shot("b0"); app.UI["autoBattle"] = true; app.World["blueGold"] = 3000; app.World["redGold"] = 3000; app.World["gameTimer"] = 150.0; return 500,
		func(): shot("b1"); return 400,
		func(): shot("b2"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
