extends Node
## 전투 플레이 영상용 프레임 캡처 (--fixed-fps 30) — /tmp/vid/f_NNNN.jpg
var app
var step := 0
var wait := 0
var seq := []
var rec := false
var n := 0
func spawn_wave() -> void:
	if OS.get_environment("RB_NOSPAWN") != "": return
	var b = app.World["blueBasePos"]; var r = app.World["redBasePos"]
	var types = ["Knight", "Swordsman", "Archer"]   # 실제 게임처럼 한 번에 3명씩
	for i in types.size():
		app.spawnUnit("blue", types[i], float(b["x"]) + 60.0 + i * 12.0, float(b["y"]) + 40.0 + (i % 3) * 30.0)
		app.spawnUnit("red", types[i], float(r["x"]) - 60.0 - i * 12.0, float(r["y"]) - 40.0 - (i % 3) * 30.0)
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/vid")
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); BattleDeck.ensure(app.Account); return 20,
		func():
			if OS.get_environment("RB_MAP") != "": app.World["forceMap"] = int(OS.get_environment("RB_MAP"))
			app.startMatching(); return 5,
		func(): app.UI["matching"].set("t", 99.0); return 5,
		func(): app.UI["matching"].set("foundT", 9.0); return 100,
		func():
			if OS.get_environment("RB_DEPLOY") != "":
				var b = app.World["blueBasePos"]; var r = app.World["redBasePos"]
				for t in ["blue", "red"]:
					var st = ClashMode.state(t); st["mana"] = 10.0
				for t in ["blue", "red"]:
					var hand = ClashMode.state(t)["hand"]
					for i in range(1, hand.size() + 1):
						var id = hand[i] if hand is Dictionary else hand[i - 1]
						if not BattleDeck.isSkill(id) and not BattleDeck.isBuilding(id):
							var p = b if t == "blue" else r
							print("[AT] deploy ", t, " ", id, " ok=", app.clashDeploy(t, i, float(p["x"]), float(p["y"])))
							break
			elif OS.get_environment("RB_AUTO") != "": app.toggleAutoBattle()
			else: spawn_wave()
			rec = true; return 180,
		func():
			if OS.get_environment("RB_AUTO") == "": spawn_wave()
			return int(OS.get_environment("RB_LEN")) if OS.get_environment("RB_LEN") != "" else 300,
		func(): rec = false; print("[AT] frames=", n); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	if rec:
		n += 1
		if OS.get_environment("RB_NOVID") == "": get_viewport().get_texture().get_image().save_jpg("/tmp/vid/f_%04d.jpg" % n, 0.85)
		if n % 10 == 0:
			var s := ""
			for k in app.World["units"]:
				var u = app.World["units"][k]
				if float(u["hp"]) > 0: s += "%s,%d,%d;" % [u["team"], int(u["x"]), int(u["y"])]
			print("[POS] ", n, " rm=", ClashMode.state("red")["mana"], " rh=", ClashMode.state("red")["hand"], " ", s)
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
