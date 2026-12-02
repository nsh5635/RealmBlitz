extends Node
## rv_bugs: 전투 예외 상황 (시작 직후 영웅/스킬 · 결판(0초) 영웅 · 일시정지→나가기→재전투 · 결과 화면 연타)
var app
var step := 0
var wait := 0
var seq := []
var snap := {}
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_bugs/battle_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func A():
	return app.Account
func kings(team: String) -> int:
	var n := 0
	var us = app.World["units"]
	for i in range(1, L.length(us) + 1):
		var u = us[i]
		if u.get("type") == "King" and u.get("team") == team and (u.get("hp") if u.get("hp") != null else 0) > 0: n += 1
	return n
func startBattle():
	vclick(360, 990)
	return 10
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): return startBattle(),
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		# 1) 시작 직후 영웅 버튼 · 스킬 3칸 연타
		func():
			print("[AT] phase=", app.World["gamePhase"], " timer=", app.World["gameTimer"], " heroReady=", app.blueState.get("heroReady"))
			var hb = app.heroBtnPos()
			print("[AT] heroBtnPos=", hb)
			for k in range(3): sclick(hb[0], hb[1])
			for i in range(1, 4):
				var d = app.deckSlotPos(i)
				sclick(d[0], d[1]); sclick(640, 400)
			print("[AT] early: kingUsed=", app.blueState.get("kingUsed"), " kings=", kings("blue"), " deckCd=", app.World.get("deckCd"))
			return 10,
		func(): shot("early"); return 2,
		# 3) 일시정지 → 나가기 → 항복 확인 → 로비 (패배 기록 · VP)
		func():
			snap = {"vp": A().get("vp"), "ms": str(A().get("matchStats")), "gold": A().get("gold")}
			var pb = app.UI["pauseBtn"]
			sclick(pb["x"] + pb["w"] / 2.0, pb["y"] + pb["h"] / 2.0)
			print("[AT] paused=", app.World.get("paused"))
			return 5,
		func():
			var t0 = app.World["gameTimer"]
			snap["t0"] = t0
			var q = app.UI["pauseQuitBtn"]
			sclick(q["x"] + q["w"] / 2.0, q["y"] + q["h"] / 2.0)
			print("[AT] surrenderOpen=", app.UI.get("surrenderConfirmOpen"))
			return 5,
		func(): shot("surrender"); return 2,
		func():
			var r = app.getSurrenderChoiceRects()
			print("[AT] surrender rects=", r)
			sclick(r[4] + r[6] / 2.0, r[5] + r[7] / 2.0)
			return 10,
		func():
			print("[AT] after quit phase=", app.World["gamePhase"], " vp ", snap["vp"], "->", A().get("vp"), " matchStats ", snap["ms"], "->", A().get("matchStats"))
			return 10,
		# 4) 다시 전투: 상태 초기화 확인
		func(): return startBattle(),
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func():
			print("[AT] rebattle phase=", app.World["gamePhase"], " paused=", app.World.get("paused"), " timer=", app.World["gameTimer"], " kingUsed=", app.blueState.get("kingUsed"), " heroReady=", app.blueState.get("heroReady"), " redKingUsed=", app.redState.get("kingUsed"), " prodBoost=", app.blueState.get("prodBoost"), " spawnEnabled=", app.World.get("spawnEnabled"), " surrender=", app.UI.get("surrenderConfirmOpen"))
			return 5,
		# 2) 결판(5분 경과, 0초) 상태에서 영웅이 아직 안 나온 경우
		func():
			var bp = app.World["blueBasePos"]; var rp = app.World["redBasePos"]
			for k in range(3):
				app.spawnUnit("blue", "Knight", bp["x"] + 200, bp["y"] + k * 20)
				app.spawnUnit("red", "Knight", rp["x"] - 200, rp["y"] + k * 20)
			app.World["gameTimer"] = 0.05
			return 10,
		func():
			print("[AT] overtime spawnEnabled=", app.World.get("spawnEnabled"), " timer=", app.World["gameTimer"], " blueReady=", app.blueState.get("heroReady"), " redReady=", app.redState.get("heroReady"), " redKingUsed=", app.redState.get("kingUsed"))
			return 120,
		func():
			print("[AT] overtime after 2s redKingUsed=", app.redState.get("kingUsed"), " redKings=", kings("red"))
			var hb = app.heroBtnPos()
			sclick(hb[0], hb[1])
			print("[AT] overtime blue click: kingUsed=", app.blueState.get("kingUsed"), " blueKings=", kings("blue"))
			return 10,
		func(): shot("overtime"); return 2,
		# 5) 결과 화면 연타 (승리)
		func():
			snap = {"gold": A().get("gold"), "gems": A().get("gems"), "vp": A().get("vp"), "wins": str(A().get("matchStats")), "chestWins": A().get("chestWins"), "pend": A().get("pendingChests")}
			A()["gold"] = 1000; A()["gems"] = 50
			app.World["redBaseHp"] = 0
			return 2,
		func():
			# 사망 연출 중 연타
			for k in range(10): sclick(640, 600)
			print("[AT] dying phase=", app.World["gamePhase"])
			return 200,
		func():
			print("[AT] gameover phase=", app.World["gamePhase"], " result=", LobbyUI.result != null)
			return 60,
		func():
			for k in range(20):
				sclick(640, 600)
				var b = LobbyUI.RES_CLAIM
				if LobbyUI.result: sclick(b["x"] + b["w"] / 2.0, b["y"] + b["h"] / 2.0)
			return 30,
		func(): shot("result"); return 2,
		func():
			for k in range(10):
				var b = LobbyUI.RES_CONT
				sclick(b["x"] + b["w"] / 2.0, b["y"] + b["h"] / 2.0)
				app.love_keypressed("return")
			return 20,
		func():
			print("[AT] after result phase=", app.World["gamePhase"], " vp ", snap["vp"], "->", A().get("vp"), " matchStats ", snap["wins"], "->", A().get("matchStats"), " chestWins ", snap["chestWins"], "->", A().get("chestWins"), " pend ", snap["pend"], "->", A().get("pendingChests"), " result=", LobbyUI.result)
			return 5,
		func(): shot("lobby_after"); return 2,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
