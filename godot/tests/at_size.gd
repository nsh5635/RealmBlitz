extends Node
## 크기 균형 확인: 양 팀 건물 전부 + 유닛 여러 종
var app
var step := 0
var wait := 0
var seq := []
var tag := "a"
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gsz_%s.png" % n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	tag = OS.get_environment("RB_TAG") if OS.get_environment("RB_TAG") != "" else "a"
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 1095); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 40,
		func():
			for tm in ["blue", "red"]:
				for id in ["build_barracks", "build_archery", "build_mage_tower", "build_griffin_nest", "build_defense_tower"]:
					app.applyChoice(tm, {"id": id})
			var bp = app.World["blueBasePos"]; var rp = app.World["redBasePos"]
			var mx = (bp["x"] + rp["x"]) / 2.0; var my = (bp["y"] + rp["y"]) / 2.0
			var bl = ["Knight", "Knight", "Lancer", "Archer", "Mage", "Mage", "Griffin", "SkyKnight"]
			for i in bl.size(): app.spawnUnit("blue", bl[i], mx - 120 - (i % 3) * 40, my - 160 + i * 42, null, false)
			var rl = ["Swordsman", "Berserker", "Horseman", "Archer", "Mage", "Special2", "Griffin", "Knight"]
			for i in rl.size(): app.spawnUnit("red", rl[i], mx + 120 + (i % 3) * 40, my - 160 + i * 42, null, false)
			return 4,
		func(): shot(tag + "_start"); return 90,
		func(): shot(tag + "_fight"); return 5,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
