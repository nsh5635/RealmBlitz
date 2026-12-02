extends Node
## rv_difficulty: 신규 계정 자동전투 한 판을 1초(게임)/프레임으로 돌리며 30초마다 스크린샷
var app
var step := 0
var wait := 0
var gt := 0.0
var nextShot := 10.0
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	step += 1
	if step == 1:
		app.TEST_UNLIMITED = false
		if OS.get_environment("RB_RELEASE") == "1":
			ArmyUI.TEST_OPEN = false; MetaSys.TEST_OPEN = false; ArmyUI.init_(app.Account)
		if OS.get_environment("RB_STRONG") != "":
			app.Account["matchQueue"] = {1: OS.get_environment("RB_STRONG") == "1"}
		if OS.get_environment("RB_SEED") != "": seed(int(OS.get_environment("RB_SEED")))
		LobbyUI.skipSplash(); wait = 20
	elif step == 2:
		app.startMatching(); wait = 8
	elif step == 3:
		app.UI["matching"]["t"] = 99.0; wait = 8
	elif step == 4:
		app.UI["matching"]["foundT"] = 9.0; wait = 20
	elif step == 5:
		app.UI["autoBattle"] = OS.get_environment("RB_MODE") != "idle"
		wait = 0
	else:
		for i in range(20):
			app.love_update(0.05)
			gt += 0.05
		if gt >= nextShot:
			nextShot += 30.0
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/rv_difficulty/watch_%s_%03d.png" % [OS.get_environment("RB_TAG"), int(gt)])
			print("[AT] t=", int(gt), " bHP=", int(app.World["blueBaseHp"]), " rHP=", int(app.World["redBaseHp"]), " bU=", app.countUnits("blue"), " rU=", app.countUnits("red"), " bB=", app.countBuildings("blue"), " rB=", app.countBuildings("red"), " bG=", app.World["blueGold"])
		var ph = app.World.get("gamePhase")
		if ph == "gameover" or gt > 400:
			print("[AT] END winner=", app.World.get("winner"), " t=", int(gt))
			get_tree().quit()
