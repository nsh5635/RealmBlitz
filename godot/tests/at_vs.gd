extends Node
## v0.15 VS 화면 스크린샷
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gvs_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 1095); app.UI["matching"]["dur"] = 99.0; return 40,
		func(): shot("search"); return 20,
		func(): shot("search2"); app.UI["matching"]["dur"] = 0.0; return 3,
		func(): shot("found_flash"); return 8,
		func(): shot("found_punch"); return 20,
		func(): shot("found"); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
