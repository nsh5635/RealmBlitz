extends Node
## v0.19 자동 테스트: 군대 화면(건물 아래 유닛 · 상세 창 · 전직 · 출전) + 전장(새 마법사 · 그리폰 둥지 · 공중 유닛 · 이펙트)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g19_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	var mp := int(OS.get_environment("RB_MAP"))
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 1095); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func():
			var f = app.UI["matching"].get("found")
			if f: f["mapIndex"] = mp
			app.UI["matching"].set("foundT", 9.0); return 60,
		func(): app.UI["autoBattle"] = true; return 900,
		func(): shot("map%d" % mp); print("[AT] map=", mp, " phase=", app.World["gamePhase"], " units=", app.World["units"].size(), " bg=", app.World["bgPath"]); return 5,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
