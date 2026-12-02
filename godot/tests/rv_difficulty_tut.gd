extends Node
## rv_difficulty: 튜토리얼 17단계 자연 진행 (골드 주입 없음) + 튜토리얼 판 "아무것도 안 함" 결과
var app
var step := 0
var wait := 0
var seq := []
var D := "/tmp/rv_difficulty/"
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(D + "tut_%s.png" % n)
	print("[AT] shot ", n, " tutStep=", app.Account.get("tutStep"), " done=", app.Account.get("tutDone"), " seen=", app.Account.get("tutSeen"), " phase=", app.World.get("gamePhase"), " bGold=", app.World.get("blueGold"))
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func card_click_barracks() -> void:
	var c = app.UI["currentChoices"]
	var ids := []
	var bi := -1
	for i in range(1, c.size() + 1):
		ids.append(c[i]["id"])
		if c[i]["id"] == "build_barracks": bi = i
	print("[AT] choices=", ids, " barracksIdx=", bi)
	if bi < 0: bi = 1
	var r = app.getCardRect(bi)
	sclick(r[0] + r[2] / 2, r[1] + r[3] / 2)
func _ready() -> void:
	var mode := OS.get_environment("RB_TUTMODE")  # "" = 정상, "idle" = 병영도 안 짓고 2단계에서 건너뛰기
	seq = [
		func(): print("[AT] boot tutVer=", app.Account.get("tutVer"), " tutDone=", app.Account.get("tutDone"), " tutStep=", app.Account.get("tutStep"), " seen=", app.Account.get("tutSeen")); app.TEST_UNLIMITED = false; app.Account["gold"] = 600; app.Account["gems"] = 20; LobbyUI.skipSplash(); return 30,
		func(): shot("01_lobby"); vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 120,
		func(): shot("02_mine"); print("[AT] tutorialMatch=", app.World["tutorialMatch"], " redBaseMax=", app.World["baseHpMax"]["red"], " blueBaseMax=", app.World["baseHpMax"]["blue"], " redGold=", app.World["redGold"], " mults=", app.getEnemyMults()); return 40,
		func(): (sclick(1100, 300) if mode == "idle" else sclick(640, 300)); return 40,
		func(): shot("03_build"); (sclick(1280-186+80, 92+28) if mode == "idle" else sclick(200, 660)); return 30,
		func(): shot("04_card"); (null if mode == "idle" else card_click_barracks()); return 40,
		func(): shot("05_units"); sclick(640, 300); return 40,
		func(): shot("06_skill"); sclick(640, 300); return 40,
		func(): shot("07_win"); sclick(640, 300); return 30,
		func(): shot("07b_after"); run_idle_battle(); return 30,
		func(): shot("07c_result"); app.World["gamePhase"] = "title"; LobbyUI.result = null; return 40,
		func(): shot("08_guide"); vclick(360, 640); return 40,
		func(): shot("09_guide"); vclick(360, 640); return 40,
		func(): shot("10_guide"); vclick(360, 640); return 40,
		func(): shot("11_guide"); vclick(360, 640); return 40,
		func(): shot("12_guide"); vclick(360, 640); return 40,
		func(): shot("13_guide"); vclick(360, 640); return 40,
		func(): shot("14_guide"); vclick(360, 640); return 40,
		func(): shot("15_guide"); vclick(360, 640); return 40,
		func(): shot("16_guide"); vclick(360, 640); return 40,
		func(): shot("17_guide"); vclick(360, 640); return 40,
		func(): shot("18_final"); print("[AT] final done=", app.Account.get("tutDone"), " step=", app.Account.get("tutStep"), " gold=", app.Account.get("gold"), " rank=", app.Account.get("rankScore"), " vp=", app.Account.get("vp"), " lvl=", app.Account.get("level")); get_tree().quit(); return 100,
	]
func run_idle_battle() -> void:
	var t := 0.0
	var last := -1
	while t < 1500.0:
		app.love_update(0.05)
		t += 0.05
		if int(t) % 30 == 0 and int(t) != last:
			last = int(t)
			print("[TR] t=", int(t), " bHP=", int(app.World["blueBaseHp"]), " rHP=", int(app.World["redBaseHp"]), " bU=", app.countUnits("blue"), " rU=", app.countUnits("red"), " bG=", app.World["blueGold"], " rG=", app.World["redGold"], " bB=", app.countBuildings("blue"), " rB=", app.countBuildings("red"), " tut=", app.Account.get("tutStep"))
		var ph = app.World.get("gamePhase")
		if ph == "gameover" or ph == "title":
			break
	print("[AT] TUTBATTLE mode=", OS.get_environment("RB_TUTMODE"), " time=", snapped(t, 0.1), " winner=", app.World.get("winner"), " bHP=", int(app.World["blueBaseHp"]), " rHP=", int(app.World["redBaseHp"]))
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
