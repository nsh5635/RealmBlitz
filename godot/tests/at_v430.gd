extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/v430_" + n + ".png")
func hidx(id: String) -> int:
	var t = ClashMode.state("blue")
	for k in t["hand"]:
		if str(t["hand"][k]) == id: return int(k)
	return -1
func _ready() -> void:
	seq = [
		func():
			StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true
			ArmyUI.init_(app.Account); app.Account["skillCards"] = {1: "drum", 2: "mana", 3: "curse"}; BattleDeck.ensure(app.Account); app.Account["gold"] = 500000
			print("[AT] skills=", app.Account["skillCards"], " blds=", app.Account["bldCards"])
			return 30,
		func(): shot("lobby"); return 5,
		func(): ProfileView.open_ = true; ProfileView.picking = true; return 20,
		func(): shot("faces"); ProfileView.picking = false; ProfileView.open_ = false; return 5,
		func(): ArmyUI.openScreen("cards", app.Account); app.UI["screen"] = "army"; ArmyUI.tab = "tower"; return 20,
		func(): shot("evo"); var yy = 96 + 470 - 96 + 38 + ArmyUI.TOP - ArmyUI.scroll; ArmyUI.mousepressed(540, yy, app.Account); ArmyUI.mousereleased(540, yy, app.Account); return 3,
		func(): print("[AT] evo_active=", PromoFx.active(), " castle_lv=", BuildingUp.level(app.Account, "castle")); return 70,
		func(): shot("evo_fx"); PromoFx.state = null; ArmyUI.tab = "cards"; ArmyUI.open = false; return 5,
		func(): DeckView.open(0.0); return 30,
		func(): shot("deck"); DeckView.close(); return 5,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 90,
		func():
			var t = ClashMode.state("blue")
			print("[AT] hand=", t["hand"].size(), " race=", app.World["raceCounts"]["blue"])
			t["mana"] = 10.0
			var b = app.World["redBasePos"]
			var ok = app.clashDeploy("blue", hidx("sk_drum"), b["x"], b["y"])
			print("[AT] drum=", ok, " hand_after=", t["hand"].size(), " drum_in_hand=", hidx("sk_drum"), " buff=", app.World["buff"]["blue"])
			t["mana"] = 10.0
			ok = app.clashDeploy("blue", hidx("Horseman"), app.World["blueBasePos"]["x"] + 200, app.World["mapH"] / 2.0)
			print("[AT] boss=", ok, " hand_after=", t["hand"].size(), " horse_in_hand=", hidx("Horseman"))
			return 30,
		func(): shot("battle"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
