extends Node
## 하단 탭 · 덱 버튼 화면 확인
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/tab_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); return 30,
		func(): vclick(100, 1030); return 20,
		func(): shot("deck"); print("[AT] deckview=", DeckView.isOpen()); vclick(360, 1040); return 20,
		func(): shot("deck_edit"); print("[AT] army=", ArmyUI.isOpen(), " tab=", ArmyUI.tab); vclick(72, 1210); return 20,
		func(): shot("shop"); vclick(216, 1210); return 20,
		func(): shot("army"); vclick(504, 1210); return 20,
		func(): shot("quest"); vclick(648, 1210); return 20,
		func(): shot("social"); vclick(360, 1210); return 20,
		func(): shot("back"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
