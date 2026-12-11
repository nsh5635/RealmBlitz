extends Node
## 카드 전용 글꼴 후보 + 양피지 말림 시안 캡처
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/cf_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); return 30,
		func(): vclick(216, 1210); ArmyUI.SHOW_NAME = true; return 20,
		func(): shot("gothic"); CardFace.fontPath = "MaplestoryBold.otf"; return 5,
		func(): shot("maple"); CardFace.fontPath = "GowunBatangBold.ttf"; return 5,
		func(): shot("gowun"); CardFace.fontPath = "NanumMyeongjoExtraBold.ttf"; return 5,
		func(): shot("myeongjo"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
