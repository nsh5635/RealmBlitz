extends Node
## rv_difficulty: 신규 계정으로 연속 N판. RB_MODE=auto|clumsy|idle|barracks, RB_N=판수, RB_TUTMATCH=1 이면 튜토리얼 판 조건
var app
var step := 0
var wait := 0
var n := 0
var N := 3
var mode := "auto"
var wins := 0
var t0 := 0
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func clumsy_build() -> void:
	if app.World["blueGold"] < 80 or not app.World["spawnEnabled"]:
		return
	var db = app.UI["drawBtn"]
	sclick(db["x"] + db["w"] / 2, db["y"] + db["h"] / 2)
	if not app.UI["choiceModalOpen"]:
		return
	var r = app.getCardRect(1)
	sclick(r[0] + r[2] / 2, r[1] + r[3] / 2)
	if app.UI["choiceModalOpen"]:
		var b = app.getChoiceModalButtons(true)[0]
		sclick(b["x"] + b["w"] / 2, b["y"] + b["h"] / 2)
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	step += 1
	if OS.get_environment("RB_DBG") != "": print("[DBG] step=", step, " phase=", app.World["gamePhase"], " matching=", app.UI.get("matching") != null)
	match step:
		1:
			N = int(OS.get_environment("RB_N")) if OS.get_environment("RB_N") != "" else 3
			mode = OS.get_environment("RB_MODE") if OS.get_environment("RB_MODE") != "" else "auto"
			if OS.get_environment("RB_SEED") != "": seed(int(OS.get_environment("RB_SEED")))
			app.TEST_UNLIMITED = false
			if OS.get_environment("RB_RELEASE") == "1":
				ArmyUI.TEST_OPEN = false; MetaSys.TEST_OPEN = false
				ArmyUI.init_(app.Account)
			app.Account["gold"] = 600; app.Account["gems"] = 20
			var bst := OS.get_environment("RB_BOOST")
			if bst == "neutral":
				app.ENEMY_BOOST = {"hp": 1.0, "atk": 1.0, "def": 0, "unitLv": 0, "mineGold": 10, "startGold": 0, "baseHp": 1.0}
				app.RED_EXTRA_WORKERS = 0
			elif bst == "easy":
				app.ENEMY_BOOST = {"hp": 0.8, "atk": 0.75, "def": 0, "unitLv": 0, "mineGold": 10, "startGold": 0, "baseHp": 0.9}
				app.RED_EXTRA_WORKERS = 0
			elif bst == "lv0":
				app.ENEMY_BOOST["unitLv"] = 0
			elif bst == "lv0w0":
				app.ENEMY_BOOST["unitLv"] = 0; app.RED_EXTRA_WORKERS = 0; app.ENEMY_BOOST["mineGold"] = 10
			if OS.get_environment("RB_WINS") != "":
				if app.Account.get("stats") == null: app.Account["stats"] = {}
				app.Account["stats"]["wins"] = int(OS.get_environment("RB_WINS"))
			print("[AT] boost=", app.ENEMY_BOOST, " redExtraW=", app.RED_EXTRA_WORKERS)
			if OS.get_environment("RB_TUTMATCH") == "1":
				app.Account["tutDone"] = false; app.Account["tutStep"] = 8   # 튜토리얼 판 조건 (전투 안내 단계는 생략)
			if OS.get_environment("RB_STRONG") != "":
				var q := {}
				for i in range(1, 41): q[i] = OS.get_environment("RB_STRONG") == "1"
				app.Account["matchQueue"] = q
			LobbyUI.skipSplash()
			print("[AT] start mode=", mode, " N=", N, " lvl=", app.Account["level"], " heroLv=", app.Account.get("heroLevel"), " equipped=", app.Account.get("equipped").keys(), " deck=", app.Account.get("deck"))
			wait = 20
		2:
			if app.World["gamePhase"] != "title": app.resetGame("title")
			LobbyUI.result = null; app.World["pendingResult"] = null
			if OS.get_environment("RB_TUTMATCH") == "1": app.Account["tutDone"] = false; app.Account["tutStep"] = 8
			app.startMatching(); wait = 8
		3:
			if app.UI.get("matching"): app.UI["matching"]["t"] = 99.0
			wait = 8
		4:
			if app.UI.get("matching"): app.UI["matching"]["foundT"] = 9.0
			wait = 20
		5:
			if app.World["gamePhase"] != "prep" and app.World["gamePhase"] != "battle":
				print("[AT] not in battle, phase=", app.World["gamePhase"]); wait = 20; step = 4; return
			run_match()
			n += 1
			if n < N:
				step = 1
				wait = 5
			else:
				print("[AT] SUMMARY mode=", mode, " wins=", wins, "/", N, " strongEnv=", OS.get_environment("RB_STRONG"))
				get_tree().quit()
func run_match() -> void:
	var W = app.World
	var opp = W.get("opponent")
	var ms0 := Time.get_ticks_msec()
	if mode == "auto": app.UI["autoBattle"] = true
	else: app.UI["autoBattle"] = false
	var em = app.getEnemyMults()
	var t := 0.0
	var nextAct := 3.0
	var redLvSample = null
	var builds := 0
	while t < 1500.0:
		app.love_update(0.05)
		t += 0.05
		if mode == "clumsy" and t >= nextAct:
			var b0 = app.countBuildings("blue")
			clumsy_build()
			nextAct = t + randf_range(20.0, 30.0)
		elif mode == "barracks" and t >= nextAct and app.countBuildings("blue") == 0:
			clumsy_build(); nextAct = t + 5.0
		if redLvSample == null:
			for u in W["units"].values():
				if u.get("team") == "red" and u.get("type") != "King":
					redLvSample = [u.get("type"), u.get("lv"), u.get("hp"), u.get("atk")]
					break
		if OS.get_environment("RB_TRACE") != "" and int(t * 20) % 400 == 0:
			print("[TR] t=", int(t), " bHP=", int(W["blueBaseHp"]), " rHP=", int(W["redBaseHp"]), " bU=", app.countUnits("blue"), " rU=", app.countUnits("red"), " bG=", W["blueGold"], " rG=", W["redGold"], " bB=", app.countBuildings("blue"), " rB=", app.countBuildings("red"), " bW=", app.countAliveWorkers("blue"), " rW=", app.countAliveWorkers("red"), " ph=", W["gamePhase"])
		var ph = W.get("gamePhase")
		if ph == "gameover" or ph == "title":
			break
	var win = W.get("winner") == "BLUE"
	if win: wins += 1
	print("[RES] #", n + 1, " mode=", mode, " win=", win, " t=", int(t), " tutMatch=", W.get("tutorialMatch"), " strong=", opp.get("strong") if opp else null, " tier=", opp.get("tier") if opp else null, " map=", (W.get("mapInfo").get("name") if W.get("mapInfo") else null), " mults=", em,
		" bHP=", int(W["blueBaseHp"]), "/", W["baseHpMax"]["blue"], " rHP=", int(W["redBaseHp"]), "/", W["baseHpMax"]["red"], " bB=", app.countBuildings("blue"), " rB=", app.countBuildings("red"), " bU=", app.countUnits("blue"), " rU=", app.countUnits("red"), " redUnit=", redLvSample,
		" | acct lvl=", app.Account["level"], " rank=", app.Account.get("rankScore"), " vp=", app.Account.get("vp"), " gold=", app.Account["gold"], " chests=", app.Account.get("pendingChests"), " real_ms=", Time.get_ticks_msec() - ms0)
