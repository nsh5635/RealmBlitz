extends Node
## 전체 흐름 자동 테스트: 인트로 → 하단 탭(상점·영웅·펫·퀘스트·랭킹) → 설정 → 전투(자동전투 고속) → 결과
var app
var step := 0
var wait := 0
var log_lines := []

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := "/tmp" if OS.get_name() == "Linux" else ProjectSettings.globalize_path("res://_shots")
	DirAccess.make_dir_recursive_absolute(dir)
	img.save_png(dir + "/gshot_%s.png" % n)
	print("[AT] shot ", n)

func vclick(vx: float, vy: float) -> void:
	# 세로 화면 가상 좌표(720x1280) → 창 좌표
	var x: float = vx * LG.getWidth() / 720.0
	var y: float = vy * LG.getHeight() / 1280.0
	LOV.last_mouse = Vector2(x, y)
	app.love_mousepressed(x, y, 1)
	if app.has_method("love_mousereleased"):
		app.love_mousereleased(x, y, 1)

func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0:
		return
	step += 1
	match step:
		1: wait = 20
		2: shot("p_intro"); wait = 5
		3: vclick(72, 1240); wait = 10
		4: shot("p_tab1"); vclick(72, 1240); wait = 10
		5: vclick(216, 1240); wait = 10
		6: shot("p_tab2"); app.love_keypressed("escape"); wait = 10
		7: vclick(360, 1240); wait = 10
		8: shot("p_tab3"); app.love_keypressed("escape"); wait = 10
		9: vclick(504, 1240); wait = 10
		10: shot("p_tab4"); app.love_keypressed("escape"); wait = 10
		11: vclick(648, 1240); wait = 10
		12: shot("p_tab5"); app.love_keypressed("escape"); wait = 10
		13: app.love_keypressed("return"); wait = 30
		14:
			app.UI["autoBattle"] = true
			for i in 2400:
				app.love_update(0.05)
				if app.World.get("gamePhase") == "gameover" or app.World.get("gamePhase") == "title":
					break
			print("[AT] phase=", app.World.get("gamePhase"), " t=", app.World.get("time"))
			wait = 10
		15: shot("p_end"); wait = 5
		16:
			print("[AT] done")
			get_tree().quit()
