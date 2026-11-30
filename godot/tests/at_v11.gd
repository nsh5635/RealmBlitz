extends Node
## v0.11 자동 테스트: 인트로 → 전투(세로) → 건설 카드 → 자동전투 진행 → 결과
var app
var step := 0
var wait := 0

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := "/tmp" if OS.get_name() == "Linux" else ProjectSettings.globalize_path("res://_shots")
	DirAccess.make_dir_recursive_absolute(dir)
	img.save_png(dir + "/g11_%s.png" % n)
	print("[AT] shot ", n)

func vclick(vx: float, vy: float) -> void:
	var x: float = vx * LG.getWidth() / 720.0
	var y: float = vy * LG.getHeight() / 1280.0
	LOV.last_mouse = Vector2(x, y)
	app.love_mousepressed(x, y, 1)
	app.love_mousereleased(x, y, 1)

func sim(n: int) -> void:
	for i in n:
		app.love_update(0.05)
		var ph = app.World.get("gamePhase")
		if ph == "gameover" or ph == "title":
			break

func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0:
		return
	step += 1
	match step:
		1: wait = 40
		2: shot("intro"); wait = 5
		3: app.love_keypressed("return"); wait = 30
		4: shot("battle0"); wait = 5
		5:
			app.World["blueGold"] = 2000
			vclick(630, 1130); wait = 10
		6: shot("cards"); wait = 5
		7:
			vclick(360, 470); wait = 10
		8:
			vclick(630, 1130); wait = 10
		9: shot("cards2"); vclick(360, 470); wait = 10
		10:
			app.UI["autoBattle"] = true
			app.World["blueGold"] = 3000
			sim(900); wait = 3
		11: shot("battle1"); wait = 5
		12:
			sim(1500); wait = 3
		13: shot("battle2"); wait = 5
		14:
			sim(4000)
			print("[AT] phase=", app.World.get("gamePhase"), " winner=", app.World.get("winner"))
			wait = 10
		15: shot("end"); wait = 5
		16:
			print("[AT] done")
			get_tree().quit()
