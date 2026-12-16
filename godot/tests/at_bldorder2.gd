extends Node
var app
var step := 0
var wait := 0
var seq := []
func hidx(id: String) -> int:
	var t = ClashMode.state("blue")
	for k in t["hand"]:
		if str(t["hand"][k]) == id: return int(k)
	return -1
func tapField(id: String, sx: float, sy: float) -> void:
	var t = ClashMode.state("blue")
	DeckDial.focus(app.UI["dial"], hidx(id))
	app.UI["dial"]["pos"] = float(hidx(id) - 1); app.UI["dial"]["target"] = float(hidx(id) - 1)
	print("[AT] center=", DeckDial.center(app.UI["dial"]), " want=", hidx(id), " mana=", t["mana"])
	app.clashMousePressed(sx, sy)
	app.clashMouseReleased(sx, sy)
	print("[AT] after ", id, " slots=", app.World["blueSlots"].size(), " mana=", t["mana"], " banner=", app.UI.get("banner"))
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func(): app.UI["matching"].set("foundT", 9.0); return 300,
		func(): ClashMode.state("blue")["mana"] = 10.0; tapField("bd_barracks", 200, 900); return 60,
		func(): tapField("bd_tower", 520, 880); return 60,
		func():
			get_viewport().get_texture().get_image().save_png("/tmp/bld_order2.png")
			get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
