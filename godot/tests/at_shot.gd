extends Node
var app
var f := 0
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	var dir := "/tmp" if OS.get_name() == "Linux" else ProjectSettings.globalize_path("res://_shots")
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir + "/pc_%s.png" % n)
	print("[AT] shot ", n, " win=", DisplayServer.window_get_size(), " vp=", get_viewport().get_visible_rect().size)
func _process(_dt: float) -> void:
	f += 1
	if f == 90: shot("intro")
	if f == 100: app.love_keypressed("return")
	if f == 260: shot("battle")
	if f == 270:
		var x = 630.0; var y = 1130.0
		LOV.last_mouse = Vector2(x, y); app.love_mousepressed(x, y, 1); app.love_mousereleased(x, y, 1)
	if f == 290: shot("cards")
	if f == 300: get_tree().quit()
