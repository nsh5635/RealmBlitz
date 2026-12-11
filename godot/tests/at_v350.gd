extends Node
## v0.35 새 로비 UI + 프로필 창 (열기 · 스크롤 · 닫기) + 하단 메뉴
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/v350_%s.png" % n)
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
		func(): LobbyUI.skipSplash(); return 30,
		func(): shot("lobby"); vclick(200, 250); return 20,
		func(): shot("profile"); print("[AT] open=", ProfileView.isOpen()); drag(360, 900, 300); return 10,
		func(): shot("profile2"); drag(360, 900, 200); return 10,
		func(): shot("profile3"); vclick(648, 145); return 10,
		func(): print("[AT] open=", ProfileView.isOpen()); vclick(216, 1210); return 20,
		func(): shot("army"); print("[AT] army=", ArmyUI.isOpen()); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
