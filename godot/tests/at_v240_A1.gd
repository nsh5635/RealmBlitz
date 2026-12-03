extends Node
# v0.24.0 A1: 기본 영웅 크기 · 치명타 타격감 · 적 일꾼 정보 숨김
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g240_A1_%s.png" % n)
	print("[AT] shot ", n)
func info() -> void:
	var W = app.World
	var nCrit := 0
	if W.get("critFx"):
		for k in W["critFx"]:
			if W["critFx"][k]["on"]: nCrit += 1
	var kings := []
	for k in W["units"]:
		var u = W["units"][k]
		if u["type"] == "King": kings.append([u["team"], u.get("artKind"), int(u["x"]), int(u["y"])])
	var tt := []
	if W.get("critFx"):
		for k in W["critFx"]:
			if W["critFx"][k]["on"]: tt.append(snapped(W["critFx"][k]["t"], 0.001))
	print("[AT] t=", tt)
	print("[AT] critFx=", nCrit, " shake=", W.get("shake"), " hitstop=", W.get("hitstop"), " joltCd=", W.get("critJoltCd"), " kings=", kings, " tKS=", TeamArt.KIND_SCALE["king"])
func forceCrit() -> void:
	# 전장 가운데 쪽 유닛 몇 곳에 치명타 연출을 직접 실행 (연속 → 흔들림/멈칫은 쿨다운으로 1번만)
	var W = app.World
	var n := 0
	for k in W["units"]:
		var u = W["units"][k]
		if u["hp"] > 0 and u["type"] != "King" and n < 4:
			app.addDmgNum(u["x"], u["y"] - 34, 87 + n * 41, u["team"] == "blue", true)
			var dn = W["dmgNums"][W["dmgNums"].size()]
			dn["crit"] = true
			dn["txt"] = str(87 + n * 41) + "!"
			app.critImpact(u["x"], u["y"] - 20, false)
			n += 1
	print("[AT] forced crits=", n)
func heroes() -> void:
	# 기본 영웅(왕국의 영웅 · king 그림) · 레오(hero_leo) · 일반 유닛을 내 성 아래 조용한 곳에 나란히 소환해 크기 비교
	var W = app.World
	var A = app.Account
	var old = A.get("selectedHeroId")
	A["selectedHeroId"] = "human"
	app.spawnUnit("blue", "King", 250.0, 600.0, null)
	A["selectedHeroId"] = "leo"
	app.spawnUnit("blue", "King", 390.0, 600.0, null)
	A["selectedHeroId"] = old
	app.spawnUnit("blue", "Knight", 320.0, 640.0, null)
	app.spawnUnit("blue", "Archer", 180.0, 640.0, null)
	for k in W["units"]:
		var u = W["units"][k]
		if u["type"] == "King":
			u["shoutT"] = 1.5
			u["shoutText"] = "테스트 외침"
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func(): ArmyUI.open = false; app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): app.UI["autoBattle"] = true; app.World["blueGold"] = 3000; app.World["redGold"] = 3000; info(); return 150,
		func(): heroes(); return 2,
		func(): shot("hero"); info(); return 250,
		func(): shot("hud"); app.World["testCritBonus"] = 0.6; return 240,
		func(): info(); shot("crit_auto1"); return 4,
		func(): info(); shot("crit_auto2"); return 40,
		func(): Engine.time_scale = 0.12; forceCrit(); info(); return 1,
		func(): shot("crit_f0"); info(); return 1,
		func(): shot("crit_f1"); info(); return 4,
		func(): shot("crit_f2"); info(); return 6,
		func(): shot("crit_f3"); info(); Engine.time_scale = 1.0; return 30,
		func(): info(); app.World["testCritBonus"] = 0.0; get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
