extends Node
var app
var step := 0
var wait := 0
var seq := []
func hand_index(id: String) -> int:
	var t = ClashMode.state("blue")
	for k in t["hand"]:
		if str(t["hand"][k]) == id: return int(k)
	return -1
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func(): app.UI["matching"].set("foundT", 9.0); return 200,
		func():
			var t = ClashMode.state("blue")
			var bx = app.World["blueBasePos"]["x"] + 260.0
			var by = app.World["mapH"] / 2.0
			t["mana"] = 10.0
			var okb = app.clashDeploy("blue", hand_index("bd_barracks"), bx, by + 140)
			print("[AT] barracks=", okb, " mana=", t["mana"])
			var i = hand_index("bd_tower")
			print("[AT] tower_idx=", i, " canPlay=", ClashMode.canPlay("blue", i, 4), " canPlace=", app.clashCanPlace("blue", bx, by - 120), " cd=", t["cd"][i])
			t["mana"] = 10.0
			var okt = app.clashDeploy("blue", i, bx, by - 120)
			print("[AT] tower=", okt, " slots=", app.World["blueSlots"].size())
			return 30,
		func():
			get_viewport().get_texture().get_image().save_png("/tmp/bld_order.png"); return 210,
		func():
			for k in app.World["blueSlots"]:
				var sl = app.World["blueSlots"][k]
				print("[AT] slot ", sl.get("cardBld"), " hp=", sl.get("hp"), " life=", sl.get("life"), " building=", sl.get("building"))
			print("[AT] units=", app.World["units"].size())
			get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
