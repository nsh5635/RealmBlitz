extends Node
## v0.23.3 pf_bench: 렉 측정 — 자동 전투 중후반까지 빨리 감은 뒤 600프레임 동안
## love_update / love_draw 시간(평균·최악 ms)과 유닛 수를 잼. 같은 시드면 같은 전장 상태.
## RB_SEED (기본 7) · RB_FF = 빨리 감을 게임 시간(초, 기본 150) · RB_FRAMES (기본 600) · RB_MAP = 맵 번호 고정
## 양쪽 골드·성·건물 체력을 계속 채워 판이 끝나지 않게 함 · 효과음 끔(실시간 쿨다운이 난수 순서를 바꿈)
## sigStart/sigEnd 가 같으면 게임 동작이 같음 (최적화 전후 비교용) · RB_OBSDBG=1 이면 장애물 판정 속도도 잼
var app
var step := 0
var wait := 0
var frames := 0
var maxFrames := 600
var upd := []
var drw := []
var tot := []
var maxUnits := 0
var sumUnits := 0

func richGold() -> void:
	app.World["blueGold"] = maxf(float(app.World["blueGold"]), 3000.0)
	app.World["redGold"] = maxf(float(app.World["redGold"]), 3000.0)
	# 성이 무너져 판이 끝나지 않게 (측정용) — 양쪽 성 체력 유지
	app.World["blueBaseHp"] = app.World["baseHpMax"]["blue"]
	app.World["redBaseHp"] = app.World["baseHpMax"]["red"]
	for k in ["blueSlots", "redSlots"]:
		for sl in app.World[k].values():
			if sl.get("building") != null and float(sl.get("hp", 0)) > 0 and sl.get("maxHp") != null:
				sl["hp"] = sl["maxHp"]

func stateSig() -> String:
	var hp := 0.0
	for u in app.World["units"].values():
		hp += float(u["hp"])
	return "units=%d workers=%d unitHpSum=%.2f bGold=%.2f rGold=%.2f bBase=%.2f rBase=%.2f timer=%.2f" % [
		app.World["units"].size(), app.World["workers"].size(), hp, float(app.World["blueGold"]), float(app.World["redGold"]),
		float(app.World["blueBaseHp"]), float(app.World["redBaseHp"]), float(app.World["gameTimer"])]

func stats(name: String, arr: Array) -> String:
	var s := 0.0
	var w := 0.0
	var sorted := arr.duplicate()
	sorted.sort()
	for v in arr:
		s += v
		w = maxf(w, v)
	var p95: float = sorted[int(sorted.size() * 0.95)] if sorted.size() > 0 else 0.0
	return "%s avg=%.3fms p95=%.3fms worst=%.3fms" % [name, s / maxf(1, arr.size()), p95, w]

func _process(_dt: float) -> void:
	if app == null:
		return
	if step == 0:
		step = 1; wait = 20; return
	if step == 1:
		wait -= 1
		if wait > 0: return
		var sd = OS.get_environment("RB_SEED")
		seed(int(sd) if sd != "" else 7)
		L.randomseed(int(sd) if sd != "" else 7)
		if OS.get_environment("RB_FRAMES") != "": maxFrames = int(OS.get_environment("RB_FRAMES"))
		LobbyUI.skipSplash()
		SFX.setEnabled(false)   # 효과음 쿨다운이 실제 시간 기준이라 난수 순서가 달라짐 → 측정 재현성을 위해 끔
		var t0 := Time.get_ticks_usec()
		var opp = app.pickOpponent(false)
		if OS.get_environment("RB_MAP") != "": opp["mapIndex"] = int(OS.get_environment("RB_MAP"))
		app.World["opponent"] = opp
		app.UI["matching"] = null
		app.resetGame("prep")
		var t1 := Time.get_ticks_usec()
		print("[PF] resetGame ms=%.1f" % ((t1 - t0) / 1000.0))
		# 두 번째 판 시작 비용 (이미지 재로딩 여부)
		app.resetGame("prep")
		print("[PF] resetGame#2 ms=%.1f" % ((Time.get_ticks_usec() - t1) / 1000.0))
		app.UI["autoBattle"] = true
		var ff := 150.0
		if OS.get_environment("RB_FF") != "": ff = float(OS.get_environment("RB_FF"))
		var t := 0.0
		var t2 := Time.get_ticks_usec()
		while t < ff:
			richGold()
			app.love_update(0.05)
			t += 0.05
			if OS.get_environment("RB_SIGDBG") != "" and int(round(t * 20)) % 20 == 0 and t < 40:
				print("[PF] sig t=%.0f %s r=%d" % [t, stateSig(), L.random(1, 1000000)])
		print("[PF] fastforward %.0fs ms=%.1f phase=%s" % [ff, (Time.get_ticks_usec() - t2) / 1000.0, str(app.World["gamePhase"])])
		print("[PF] sigStart ", stateSig())
		app.set_process(false)
		if OS.get_environment("RB_OBSDBG") != "":
			print("[PF] trees=", app.World["trees"].size(), " rocks=", app.World["rocks"].size(), " ponds=", app.World.get("ponds", {}).size(), " cliffs=", app.World.get("cliffs", {}).size(), " rivers=", app.World["rivers"].size(), " bushes=", app.World["bushes"].size())
			for on in [false, true]:
				app.obsGrid["on"] = on
				if on: app.obsGridPrepare()
				var q0 := Time.get_ticks_usec()
				var hits := 0
				for i in 2000:
					if app.isBlockedByObstacle(100.0 + (i * 7) % 1200, 100.0 + (i * 13) % 600, 12): hits += 1
				print("[PF] isBlocked grid=", on, " us/call=", (Time.get_ticks_usec() - q0) / 2000.0, " hits=", hits)
			app.obsGrid["on"] = false
		if app.has_method("_pf_dump"):
			if app.get("_pf") != null: app._pf = {}
			if app.get("_pfi") != null: app._pfi = {}; app._pfc = {}
		if LG.get("_cnt") != null: LG._cnt = {}; LG._cnt_t = {}
		step = 2
		return
	if step == 2:
		richGold()
		var a := Time.get_ticks_usec()
		app.love_update(1.0 / 60.0)
		var b := Time.get_ticks_usec()
		LG.begin_frame(app)
		app.love_draw()
		LG.end_frame()
		var c := Time.get_ticks_usec()
		upd.append((b - a) / 1000.0)
		drw.append((c - b) / 1000.0)
		tot.append((c - a) / 1000.0)
		var n: int = app.World["units"].size()
		maxUnits = maxi(maxUnits, n)
		sumUnits += n
		frames += 1
		if frames % 100 == 0:
			print("[PF] progress frame=%d units=%d upd=%.2f drw=%.2f" % [frames, n, upd[-1], drw[-1]])
		if frames == 300:
			get_viewport().get_texture().get_image().save_png("/tmp/pf_bench_mid.png")
		if frames >= maxFrames:
			print("[PF] frames=%d units avg=%.1f max=%d workers=%d proj=%d fx=%d" % [frames, float(sumUnits) / frames, maxUnits, app.World["workers"].size(), (app.World.get("projectiles") if app.World.get("projectiles") != null else {}).size(), (app.World.get("spriteFx") if app.World.get("spriteFx") != null else {}).size()])
			print("[PF] ", stats("update", upd))
			print("[PF] ", stats("draw", drw))
			print("[PF] ", stats("total", tot))
			print("[PF] sigEnd ", stateSig())
			if app.has_method("_pf_dump"): app._pf_dump()
			if LG.get("_cnt") != null:
				for k in LG._cnt.keys(): print("[PFC] ", k, " per-frame=", LG._cnt[k] / float(frames), " ms/frame=", LG._cnt_t.get(k, 0) / 1000.0 / frames)
			get_viewport().get_texture().get_image().save_png("/tmp/pf_bench_end.png")
			get_tree().quit()
