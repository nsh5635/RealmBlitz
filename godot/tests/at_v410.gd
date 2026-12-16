extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/v410_" + n + ".png")
func hidx(id: String) -> int:
	var t = ClashMode.state("blue")
	for k in t["hand"]:
		if str(t["hand"][k]) == id: return int(k)
	return -1
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = false; app.Account["tutStep"] = 2; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 20,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 90,
		func(): shot("tut_mana"); print("[AT] tutStep=", app.Account["tutStep"]); app.Tut_next(); return 20,
		func(): shot("tut_hand"); app.Account["tutDone"] = true; return 20,
		func():
			var t = ClashMode.state("blue")
			var bx = app.World["blueBasePos"]["x"] + 260.0
			var by = app.World["mapH"] / 2.0
			t["mana"] = 10.0
			var a = app.clashDeploy("blue", hidx("bd_tower"), bx, by - 120)
			t["mana"] = 10.0
			t["cd"][hidx("bd_tower")] = 0
			var b = app.clashDeploy("blue", hidx("bd_tower"), bx, by + 120)
			print("[AT] tower1=", a, " tower2_blocked=", not b)
			return 400,
		func():
			var n = 0
			for k in app.World["blueSlots"]:
				if app.World["blueSlots"][k].get("cardBld") == "tower": n += 1
			print("[AT] tower_after_14s=", n)
			app.World["gamePhase"] = "title"; ClashMode.on = false
			app.Account["unitProgress"]["Knight"] = {"level": 7, "grade": 2, "cards": 0}
			ArmyUI.openScreen("cards", app.Account); return 20,
		func(): ArmyUI.openDetail("Knight"); return 40,
		func(): shot("detail"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
