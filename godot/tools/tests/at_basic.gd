extends Node
## 기본 자동 테스트: 인트로 → 전투 시작 → 몇 초 진행 → 스크린샷
var app
var frame := 0

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := "/tmp" if OS.get_name() == "Linux" else ProjectSettings.globalize_path("res://_shots")
	DirAccess.make_dir_recursive_absolute(dir)
	img.save_png(dir + "/gshot_%s.png" % n)
	print("[AT] shot ", n)

func _process(_dt: float) -> void:
	frame += 1
	if frame == 30:
		shot("intro")
	if frame == 40:
		var ev := InputEventKey.new()
		ev.keycode = KEY_ENTER
		ev.pressed = true
		Input.parse_input_event(ev)
		var ev2 := ev.duplicate()
		ev2.pressed = false
		Input.parse_input_event(ev2)
	if frame == 300:
		shot("battle")
	if frame == 320:
		print("[AT] done")
		get_tree().quit()
