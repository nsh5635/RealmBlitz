extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/vs_" + n + ".png")
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 30,
		func(): shot("lobby"); app.startMatching(); return 40,
		func(): shot("search"); app.UI["matching"].set("t", 99.0); return 3,
		func(): app.UI["matching"]["found"]["vsUnits"] = null; return 20,
		func(): shot("found_a"); return 25,
		func(): shot("found_b"); return 40,
		func(): shot("found_c"); return 200,
		func(): print("[AT] opp_race=", app.World["opponent"].get("race") if app.World.get("opponent") else "none", " faction=", app.World["redFaction"], " phase=", app.World["gamePhase"]); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
