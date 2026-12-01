extends Node
## v0.15 상자 여는 연출 + 인트로 새 UI 스크린샷
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gch_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["pendingChests"] = 2; return 20,
		func(): shot("intro"); vclick(85, 1060); return 18,
		func(): shot("shake"); return 30,
		func(): shot("open"); return 50,
		func(): shot("after"); print("[AT] heroInvOpen=", HeroInv.isOpen(), " tab=", HeroInv.activeTab); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
