extends Node
# 3D 맵 시안 A 위에 유닛·병영을 올려 보는 시험 (게임 데이터는 바꾸지 않음)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/m3d_%s.png" % n)
	print("[AT] shot ", n)
func setup_map() -> void:
	var W = app.World
	W["bgPortrait"] = "art/map3d_concept/concept_A.png"
	W["bgPath"] = null
	for k in ["trees", "rocks", "bushes", "decos", "ponds", "cliffs", "sheepSpots", "rivers"]:
		W[k] = {}
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): setup_map(); app.applyChoice("blue", {"id": "build_barracks"}); app.applyChoice("red", {"id": "build_barracks"}); app.applyChoice("blue", {"id": "build_barracks"}); app.applyChoice("red", {"id": "build_barracks"}); return 30,
		func(): shot("0"); app.UI["autoBattle"] = true; app.World["blueGold"] = 3000; app.World["redGold"] = 3000; return 420,
		func(): shot("1"); app.World["gameTimer"] = 150.0; return 420,
		func(): shot("2"); return 300,
		func(): shot("3"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
