extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("/tmp/v450_" + n + ".png")
func spawn_all() -> void:
	var types = ["Knight", "Swordsman", "Archer", "Lancer", "Horseman"]
	for t in types:
		if app.Account.has("unitProgress") and app.Account["unitProgress"].has(t): app.Account["unitProgress"][t]["grade"] = 1
	var b = app.World["blueBasePos"]; var r = app.World["redBasePos"]
	var H = float(app.World["mapH"])
	for i in types.size():
		var yy = H * 0.5 + (i - 2) * 70.0
		app.spawnUnit("blue", types[i], float(b["x"]) + 120.0, yy)
		app.spawnUnit("red", types[i], float(r["x"]) - 120.0, yy)
	var nb := 0
	for k in app.World["units"]:
		var u = app.World["units"][k]
		if u.get("artKind") != null and str(u["artKind"]).begins_with("fa_"): nb += 1
	print("[AT] spawned fa units=", nb)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 20,
		func(): app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 120,
		func(): spawn_all(); return 50,
		func(): shot("walk1"); return 40,
		func(): shot("walk2"); return 150,
		func(): shot("fight1"); return 12,
		func(): shot("fight2"); return 12,
		func():
			shot("fight3")
			var c := {"up": 0, "down": 0, "side": 0}
			for k in app.World["units"]:
				var u = app.World["units"][k]
				var v = u.get("vface")
				if v == null: c["side"] += 1
				elif v > 0: c["up"] += 1
				else: c["down"] += 1
			print("[AT] vface=", c)
			get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
