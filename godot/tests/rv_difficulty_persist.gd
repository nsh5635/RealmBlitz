extends Node
## rv_difficulty: tutVer/tutSeen/restart 저장·재실행 흉내. RB_PHASE=a|b|c
var app
var step := 0
var wait := 0
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func st(tag: String) -> void:
	print("[AT] ", tag, " tutVer=", app.Account.get("tutVer"), " tutDone=", app.Account.get("tutDone"), " tutStep=", app.Account.get("tutStep"), " tutSeen=", app.Account.get("tutSeen"), " phase=", app.World.get("gamePhase"), " tutorialMatch=", app.World.get("tutorialMatch"))
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	step += 1
	var ph := OS.get_environment("RB_PHASE")
	match step:
		1:
			st("boot(" + ph + ")"); LobbyUI.skipSplash(); wait = 30
		2:
			st("lobby drawn")
			if ph == "a":
				vclick(360, 990); wait = 10   # 전투 눌러 첫 판 진입 후 앱 종료 흉내
			elif ph == "b":
				var hb = app.UI["helpBtn"]
				print("[AT] helpBtn=", hb)
				vclick(hb["x"] + hb["w"] / 2, hb["y"] + hb["h"] / 2); wait = 10
			else:
				wait = 5
		3:
			if ph == "a":
				app.UI["matching"]["t"] = 99.0
			wait = 10
		4:
			if ph == "a":
				app.UI["matching"]["foundT"] = 9.0
			wait = 90
		5:
			st("after action")
			if ph == "b":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("/tmp/rv_difficulty/persist_b_after_help.png")
			app.SaveSystem.save(app.Account) if "SaveSystem" in app else SaveSystem.save(app.Account)
			wait = 5
		6:
			get_tree().quit()
