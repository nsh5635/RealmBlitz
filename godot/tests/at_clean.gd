extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/clean_" + n + ".png")
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 20,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 12,
		func(): shot("a"); return 4,
		func(): shot("b"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
