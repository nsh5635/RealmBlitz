extends Node
## v0.20.2 시작 로딩 영상 테스트
var app
var n := 0
func _process(_dt: float) -> void:
	if app == null: return
	n += 1
	if n in [20, 200, 420]:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/gl_%d.png" % n)
		print("[AT] shot ", n, " splashT=", LobbyUI.splashT, " vid=", LobbyUI.loadVideo != null and LobbyUI.loadVideo is Object)
	if n > 600:
		print("[AT] end splashActive=", LobbyUI.splashActive())
		get_tree().quit()
