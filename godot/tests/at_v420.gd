extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/v420_" + n + ".png")
func cast(id: String, dx: float, dy: float) -> void:
	app.World["deckCd"] = {}
	var b = app.World["redBasePos"]
	var r = app.castDeckSkill("blue", id, b["x"] + dx, b["y"] + dy)
	print("[AT] cast ", id, " ok=", r, " fx=", PxFx.list.size())
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 20,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 60*4,
		func(): cast("meteor", 0, 260); return 8,
		func(): shot("meteor"); cast("lightning", 140, 300); return 8,
		func(): shot("lightning"); cast("freeze", -120, 320); return 14,
		func(): shot("freeze"); cast("trap", 60, 420); cast("warcry", 0, 0); cast("heal", 0, 0); return 14,
		func(): shot("mix"); return 60*3,
		func(): shot("fight"); print("[AT] fx_now=", PxFx.list.size()); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
