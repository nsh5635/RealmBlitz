extends Node
## v0.36 새 시작 로고 화면(움직이는 유닛) + 프로필 창 모습
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/v360_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func drag(x: float, y0: float, y1: float) -> void:
	app.love_mousepressed(x, y0, 1)
	app.love_mousemoved(x, y1, 0, y1 - y0)
	app.love_mousereleased(x, y1, 1)
func _ready() -> void:
	seq = [
		func(): return 8,
		func(): shot("splash_a"); print("[AT] splash=", LobbyUI.splashActive()); return 40,
		func(): shot("splash_b"); return 7,
		func(): shot("splash_c"); return 2,
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); return 30,
		func(): shot("lobby"); vclick(200, 250); return 20,
		func(): shot("profile"); print("[AT] open=", ProfileView.isOpen()); vclick(640, 280); return 10,
		func(): shot("picker"); print("[AT] picking=", ProfileView.picking); vclick(200, 480); return 10,
		func(): shot("profile_b03"); print("[AT] badge=", app.Account.get("badgeId")); vclick(648, 145); return 15,
		func(): shot("lobby_b03"); app.Account["badgeId"] = "b10"; return 10,
		func(): shot("lobby_b10"); app.Account["badgeId"] = "b01"; return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
