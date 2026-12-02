extends Node
## v0.18 자동 테스트: 군대 화면(건물 아래 유닛 · 상세 창 · 전직 · 출전) + 전장(새 마법사 · 그리폰 둥지 · 공중 유닛 · 이펙트)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g18_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["heroLevel"] = 3; app.Account["pets"] = {"boar": {"owned": true, "level": 10}}; app.Account["equippedPetId"] = "boar"; app.Account["petsV18"] = true; return 10,
		func(): vclick(360, 1095); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 60,
		func():
			print("[AT] phase=", app.World["gamePhase"], " caps k/a/l=", app.blueState["knightCap"], app.blueState["archerCap"], app.blueState["lancerCap"])
			app.World["blueGold"] = 5000
			var c1 = app.generateThreeChoices("blue", 5000)
			var ids = []
			for c in c1.values(): ids.append(c["id"])
			print("[AT] choices(no barracks)=", ids)
			var okA = app.applyChoice("blue", {"id": "build_archery"})
			print("[AT] archery without barracks ok=", okA)
			app.applyChoice("blue", {"id": "build_barracks"})
			app.applyChoice("blue", {"id": "unlock_lancer"})
			var r1 = app.applyChoice("blue", {"id": "uskill_Knight"})
			app.applyChoice("blue", {"id": "uskill_Knight"})
			app.applyChoice("blue", {"id": "uskill_Lancer"})
			print("[AT] uskill applied=", r1, " lv=", app.blueState["uskill"])
			var bp = app.World["blueBasePos"]
			for i in 3: app.spawnUnit("red", "Knight", bp["x"] + 150, bp["y"] - 60 + i * 60, null, false)
			return 90,
		func():
			shot("battle_a")
			var pet = 0; var blk = 0
			for u in app.World["units"].values():
				if u["type"] == "PetBoar": pet += 1
				if u["type"] == "Knight" and u["team"] == "blue": blk = u["blockChance"]
			print("[AT] pet alive=", pet, " knight block=", blk, " redHp=", app.World["redBaseHp"])
			var ids2 = []
			for c in app.generateThreeChoices("blue", 5000).values(): ids2.append(c["id"])
			print("[AT] choices(barracks)=", ids2)
			return 120,
		func(): shot("battle_b"); return 5,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
