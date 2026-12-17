extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/v440_" + n + ".png")
func _ready() -> void:
	seq = [
		func():
			StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true
			ArmyUI.init_(app.Account); app.Account["skillCards"] = {1: "drum", 2: "mana", 3: "curse"}; BattleDeck.ensure(app.Account)
			return 30,
		func(): ArmyUI.openScreen("magic", app.Account); app.UI["screen"] = "army"; ArmyUI.tab = "magic"; ArmyUI.scroll = 0; return 20,
		func():
			shot("magic")
			var p = ArmyUI.magicPos(6)  # meteor? index 6 of SKILL_ORDER
			var key = BattleDeck.SKILL_ORDER[6]
			ArmyUI.tapMagic(app.Account, p[0] + 40, p[1] + 40)
			print("[AT] tapped=", key, " skills=", app.Account["skillCards"], " next=", ArmyUI.magicNext)
			return 20,
		func(): shot("magic2"); ArmyUI.tab = "cards"; ArmyUI.scroll = 99999; return 20,
		func(): ArmyUI.ks["pos"] = ArmyUI.ks["max"] - 200; ArmyUI.ks["vel"] = 0.0; return 10,
		func(): shot("elf"); return 60,
		func(): shot("elf2"); ArmyUI.open = false; return 5,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 90,
		func():
			var g0 = app.Account["gold"]
			app.beginMatchEnd("BLUE")
			return 200,
		func():
			var r = app.World.get("pendingResult"); if r == null and LobbyUI.result: r = LobbyUI.result["res"]
			print("[AT] res_building=", r.get("building") if r else null)
			shot("result"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
