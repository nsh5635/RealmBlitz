extends Node
## 자동 전투 측정: 양쪽 모두 AI로 한 판을 빠르게 돌려 끝나는 방식(성 파괴 / 시간) · 걸린 시간 · 성 체력 · 후퇴 횟수를 기록
## RB_SIMN = 판 수 (기본 3), RB_MAP = 맵 번호
var app
var step := 0
var wait := 0
var seq := []
var games := 0
var want := 3
var t0 := 0.0
var maxRetreatBack := 0.0
var retreats := 0
var results := []
var diag_t := 0.0
func start_match() -> void:
	app.startMatching()
	await get_tree().process_frame
	if app.UI.get("matching"):
		app.UI["matching"].set("t", 99.0)
	for i in 6:
		await get_tree().process_frame
	var m = app.UI.get("matching")
	if m:
		var f = m.get("found")
		if f and OS.get_environment("RB_MAP") != "": f["mapIndex"] = int(OS.get_environment("RB_MAP"))
		m.set("foundT", 9.0)
	for i in 200:
		await get_tree().process_frame
		if str(app.World["gamePhase"]) == "prep" or str(app.World["gamePhase"]) == "battle": break
	app.UI["autoBattle"] = true
	t0 = Time.get_ticks_msec() / 1000.0
	retreats = 0
	maxRetreatBack = 0.0
	step = 1
func _ready() -> void:
	if OS.get_environment("RB_SIMN") != "": want = int(OS.get_environment("RB_SIMN"))
	Engine.time_scale = 8.0
	Engine.max_fps = 0
	await get_tree().create_timer(1.0).timeout
	StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account)
	start_match()
func _process(_dt: float) -> void:
	if app == null or step != 1:
		return
	var ph := str(app.World["gamePhase"])
	diag_t += _dt
	if diag_t > 2.0 and OS.get_environment("RB_DIAG") != "":
		diag_t = 0.0
		var nr := 0
		var nb := 0
		var best := 99999.0
		var bb = app.World["blueBasePos"]
		for k in app.World["units"]:
			var u = app.World["units"][k]
			if u["hp"] <= 0: continue
			if u["team"] == "red":
				nr += 1
				best = min(best, abs(float(u["x"]) - float(bb["x"])))
			else:
				nb += 1
		print("[AT] t=", int(ClashMode.MATCH_SEC - float(app.World["gameTimer"])), " red=", nr, " blue=", nb, " redClosest=", int(best), " redMana=", snapped(float(ClashMode.state("red")["mana"]), 0.1), " redBld=", app.World["redSlots"].size())
	# 후퇴 측정: 후퇴 중인 유닛이 강 너머(상대 진영)에서 자기 진영 쪽으로 얼마나 깊이 물러나는지
	for u in app.World["units"].values() if app.World["units"] is Dictionary else app.World["units"]:
		if u is Dictionary and float(u.get("retreatT", 0.0)) > 2.1:
			retreats += 1
	if ph == "dying" or ph == "gameover":
		var bm = app.World["baseHpMax"]
		var b = float(app.World["blueBaseHp"]) / max(1.0, float(bm["blue"]))
		var r = float(app.World["redBaseHp"]) / max(1.0, float(bm["red"]))
		var how = "성 파괴"
		if float(app.World["gameTimer"]) <= 0.01: how = "시간 종료"
		var played = ClashMode.MATCH_SEC - float(app.World["gameTimer"])
		var res = "%s 승 · %s · %d초 · 성 체력 파랑 %d%% / 빨강 %d%% · 후퇴 %d" % [str(app.World["winner"]), how, int(played), int(b * 100), int(r * 100), retreats]
		results.append(res)
		print("[AT] game ", games + 1, ": ", res)
		games += 1
		step = 2
		if games >= want:
			print("[AT] done ", results.size())
			get_tree().quit()
			return
		_next()
func _next() -> void:
	for i in 30:
		await get_tree().process_frame
	app.resetGame("title")
	for i in 10:
		await get_tree().process_frame
	start_match()
