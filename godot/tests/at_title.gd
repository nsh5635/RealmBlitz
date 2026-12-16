extends Node
## v0.38.1 타이틀 화면: 로고 화면 → 타이틀(인트로 B) → 누르면 로비 · /tmp/title_*.png
var app
var step := 0
var wait := 0
var seq := []
func shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/title_%s.png" % nm)
	print("[AT] shot ", nm)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); return 40,
		func(): vclick(360, 640); return 50,
		func(): print("[AT] state_after_logo=", LobbyUI.titleState, " splash=", LobbyUI.splashActive()); return 60,
		func(): shot("on"); vclick(360, 900); return 50,
		func(): print("[AT] state_after_tap=", LobbyUI.titleState, " splash=", LobbyUI.splashActive()); shot("lobby"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
