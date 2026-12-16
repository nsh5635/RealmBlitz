extends Node
## v0.39.0: 레벨업(카드 목록 유닛) · 관성 스크롤 · 도움말 자리 · 결과 화면 한 번에 · 3분 · 진동 무늬
var app
var step := 0
var wait := 0
var seq := []
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); return 20,
		func():
			# 1) 레벨업: 카드 목록의 새 유닛 모두
			var A = app.Account
			HeroInv.init_(A)
			var bad := []
			for k in UnitCatalog.LIST:
				var c = UnitCatalog.LIST[k]
				var id = c["id"]
				A["gold"] = 999999
				var p = A["unitProgress"].get(id)
				if p == null:
					bad.append(id + "(진행 없음)")
					continue
				p["cards"] = 999
				var lv0 = int(p["level"])
				if lv0 >= int(HeroInv.MAX_UNIT_LEVEL):
					continue
				var ok = HeroInv.levelUpUnit(A, id)
				if not ok or int(p["level"]) != lv0 + 1:
					bad.append(id)
			print("[AT] levelup_catalog=", UnitCatalog.LIST.size(), " bad=", bad)
			var sk = A["unitProgress"]["Skirmisher"]
			print("[AT] skirmisher_lv=", sk["level"], " stats_hp=", HeroInv.levelStats("Skirmisher", 5)["hpMult"])
			return 5,
		func():
			# 2) 관성 스크롤: 손 뗀 뒤 미끄러짐 → 멈춤 · 끝을 넘으면 돌아옴 · 줄/끝 알림
			var s = KineticScroll.new()
			s["max"] = 2000
			s["vel"] = 2500.0
			var ticks := 0
			var edges := 0
			for i in 120:
				var r = KineticScroll.update_(s, 1.0 / 60.0, 330)
				ticks += int(r[0])
				if r[1]: edges += 1
			print("[AT] glide_pos=", int(s["pos"]), " vel=", s["vel"], " ticks=", ticks)
			s["pos"] = 2120.0
			s["vel"] = 0.0
			for i in 90:
				var r2 = KineticScroll.update_(s, 1.0 / 60.0, 330)
				if r2[1]: edges += 1
			print("[AT] bounce_back=", int(s["pos"]), " edges=", edges)
			return 5,
		func():
			# 3) 도움말은 오른쪽 끝 · 4) 3분 · 5) 진동 무늬
			print("[AT] help_x=", LobbyHud.R["help"]["x"], " menu_x=", LobbyHud.R["menu"]["x"])
			print("[AT] match_sec=", ClashMode.MATCH_SEC, " tap_ms=", Haptics.PATTERNS["tap"][1][2], " scrollTick=", Haptics.PATTERNS.has("scrollTick"))
			# 6) 결과 화면: 받기 한 번 → 바로 넘어감
			LobbyUI.openResult({ "win": true, "gold": 10, "cards": [], "vpDelta": 5, "rankDelta": 0 }, "상대")
			LobbyUI.result["t"] = 1.0
			var b = LobbyUI.RES_CLAIM
			var r = LobbyUI.resultClick(b["x"] + b["w"] / 2.0, b["y"] + b["h"] / 2.0)
			print("[AT] result_one_tap=", r, " closed=", LobbyUI.result == null)
			get_tree().quit()
			return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
