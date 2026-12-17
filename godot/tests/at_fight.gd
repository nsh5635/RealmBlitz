extends Node
var app
var step := 0
var wait := 0
var seq := []
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 20,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); UI_auto(); return 60*5,
		func(): get_viewport().get_texture().get_image().save_png("/tmp/fight1.png"); return 60*2,
		func(): get_viewport().get_texture().get_image().save_png("/tmp/fight2.png"); get_tree().quit(); return 10,
	]
func UI_auto() -> void:
	app.UI["autoBattle"] = true
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
