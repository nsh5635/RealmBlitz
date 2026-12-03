extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g230_%s.png" % n)
	print("[AT] shot ", n)
func deck() -> void:
	print("[AT] deck=", app.Account["armyDeck"], " count=", ArmyUI.deployedCount(app.Account))
func enemy() -> void:
	for i in 5:
		var st := {}
		ArmyUI.applyRandomDeck(st, 5, false)
		var n := 2
		for k in st["allow"]:
			if st["allow"][k]: n += 1
		print("[AT] enemy lines=", n, " ", st["allow"])
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); deck(); return 10,
		func(): ArmyUI.openScreen("units", app.Account); return 10,
		func(): shot("army"); ArmyUI.toggleDeploy(app.Account, "Special1"); deck(); return 10,
		func(): ArmyUI.toggleDeploy(app.Account, "Mage"); deck(); ArmyUI.toggleDeploy(app.Account, "Special1"); deck(); return 10,
		func(): ArmyUI.toggleDeploy(app.Account, "SkyKnight"); deck(); print("[AT] owned sky=", ArmyUI.isOwned(app.Account, "SkyKnight")); return 10,
		func(): shot("army2"); ArmyUI.openDetail("SkyKnight"); return 14,
		func(): shot("detail"); ArmyUI.detail = null; enemy(); ArmyUI.open = false; app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): app.UI["autoBattle"] = true; app.World["blueGold"] = 3000; app.World["redGold"] = 3000; app.World["gameTimer"] = 150.0; return 400,
		func(): shot("b1"); return 300,
		func(): shot("b2"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
