extends Node
## v0.21 글씨 크기 점검: 설정 · 프로필 · 건설 카드(추천) · 결과 화면
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gu_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(660, 160); return 8,
		func(): shot("settings"); LobbyUI.popup = null; vclick(200, 200); return 8,
		func(): shot("profile"); LobbyUI.popup = null; return 5,
		func(): vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 90,
		func(): shot("battle"); app.World["blueGold"] = 900; sclick(200, 660); return 20,
		func(): shot("cards"); app.UI["choiceModalOpen"] = false; app.World["redBaseHp"] = 0; return 200,
		func(): shot("result"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
