extends Node
## v0.20.2 튜토리얼 테스트 (RB_TUTORIAL=1 로 실행)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_meta/tut_%s.png" % n)
	print("[AT] shot ", n, " tutStep=", app.Account.get("tutStep"), " done=", app.Account.get("tutDone"))
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func _ready() -> void:
	seq = [
		func(): app.Account["tutDone"] = false; app.Account["tutStep"] = 1; LobbyUI.skipSplash(); return 15,
		func(): shot("1_lobby"); vclick(360, 990); return 10,
		func(): print("[AT] after deploy click step=", app.Account.get("tutStep")); (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): print("[AT] matching step=", app.Account.get("tutStep")); (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 90,
		func(): shot("2_mine"); sclick(640, 300); return 15,
		func(): shot("3_build"); app.World["blueGold"] = 500; sclick(200, 660); return 15,
		func(): shot("4_card"); var c = app.UI["currentChoices"]; app.applyChoice("blue", {"id": "build_barracks"}); app.UI["choiceModalOpen"] = false; return 20,
		func(): shot("5_units"); sclick(640, 300); return 15,
		func(): shot("6_skill"); sclick(640, 300); return 15,
		func(): shot("7_win"); print("[AT] tutorialMatch=", app.World["tutorialMatch"], " redBaseMax=", app.World["baseHpMax"]["red"]); sclick(640, 300); return 15,
		func(): app.World["gamePhase"] = "title"; LobbyUI.result = null; return 15,
		func(): shot("8_guide"); vclick(360, 640); return 12,
		func(): shot("9_guide"); vclick(360, 640); return 12,
		func(): shot("10_guide"); vclick(360, 640); return 12,
		func(): shot("11_guide"); vclick(360, 640); return 12,
		func(): shot("12_guide"); vclick(360, 640); return 12,
		func(): shot("13_guide"); vclick(360, 640); return 12,
		func(): shot("14_guide"); vclick(360, 640); return 12,
		func(): shot("15_guide"); vclick(360, 640); return 12,
		func(): shot("16_guide"); vclick(360, 640); return 12,
		func(): shot("17_guide"); vclick(360, 640); return 12,
		func(): print("[AT] final done=", app.Account.get("tutDone")); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
