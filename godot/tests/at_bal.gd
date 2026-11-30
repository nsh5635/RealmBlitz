extends Node
## 밸런스 측정: 자동전투로 한 판 끝까지 돌리고 게임 시간(초)을 출력
var app
var step := 0
var wait := 0
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0:
		return
	step += 1
	match step:
		1: wait = 30
		2:
			var m = OS.get_environment("RB_MULT")
			if m != "":
				app.World["ATK_INTERVAL_MULT"] = float(m)
			if OS.get_environment("RB_STRONG") != "":
				app.Account["matchQueue"] = {1: OS.get_environment("RB_STRONG") == "1"}
			var sd = OS.get_environment("RB_SEED")
			if sd != "":
				seed(int(sd))
			vclick(360, 1095); wait = 10
		3: app.UI["matching"]["t"] = 99.0; wait = 10
		4: app.UI["matching"]["foundT"] = 9.0; wait = 20
		5:
			app.UI["autoBattle"] = true
			var t := 0.0
			while t < 1500.0:
				app.love_update(0.05)
				t += 0.05
				if OS.get_environment("RB_TRACE") != "" and int(t * 20) % 200 == 0:
					print("[TR] t=", snapped(t, 1), " bHP=", int(app.World["blueBaseHp"]), " rHP=", int(app.World["redBaseHp"]), " bU=", app.countUnits("blue"), " rU=", app.countUnits("red"), " bG=", app.World["blueGold"], " rG=", app.World["redGold"], " bB=", app.countBuildings("blue"), " rB=", app.countBuildings("red"), " ph=", app.World["gamePhase"])
				var ph = app.World.get("gamePhase")
				if ph == "gameover" or ph == "title":
					break
			print("[BAL] mult=", app.World["ATK_INTERVAL_MULT"], " seed=", OS.get_environment("RB_SEED"), " time=", snapped(t, 0.1), " winner=", app.World.get("winner"), " strong=", app.World.get("opponent").get("strong") if app.World.get("opponent") else null)
			get_tree().quit()
