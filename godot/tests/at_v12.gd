extends Node
## v0.12 자동 테스트: 인트로 → 군대 메뉴 → 출전(매칭) → 가로 전투 → 카드 → 진행 → 결과
var app
var step := 0
var wait := 0
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g12_%s.png" % n)
	print("[AT] shot ", n, " vp=", get_viewport().get_visible_rect().size, " win=", DisplayServer.window_get_size())
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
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
		2: shot("intro"); wait = 3
		3: vclick(200, 150); wait = 10
		4: shot("army"); vclick(360, 490); wait = 10
		5: shot("army_hero"); HeroInv.activeTab = "skill"; wait = 6
		6: shot("army_skill"); HeroInv.closeScreen(); wait = 5
		7: vclick(360, 1030); wait = 40
		8: shot("matching"); wait = 3
		9:
			app.UI["matching"]["t"] = 99.0; wait = 30
		10: shot("found"); wait = 5
		11:
			app.UI["matching"]["foundT"] = 9.0; wait = 30
		12: shot("battle0"); print("[AT] weather=", app.World["weather"], " opp=", app.World.get("opponent")); wait = 5
		13:
			app.World["blueGold"] = 2000
			vclick(640, 675); wait = 10
		14: shot("cards"); vclick(240, 360); wait = 10
		15:
			app.UI["autoBattle"] = true
			app.World["blueGold"] = 900
			sim(500); wait = 3
		16: shot("battle1"); wait = 3
		17: sim(500); wait = 3
		18: shot("battle2"); wait = 3
		19:
			sim(5000)
			print("[AT] phase=", app.World.get("gamePhase"), " winner=", app.World.get("winner"))
			wait = 10
		20: shot("end"); wait = 3
		21: get_tree().quit()
