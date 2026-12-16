extends Node
## v0.40.0: 덱 12장 · 미완성 덱은 전투 막힘 · 성 하나로 시작 · 병영/방어탑 카드 · 스킬 카드 · 성 체력 % 칸
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/v400_%s.png" % n)
	print("[AT] shot ", n)
func hand_index(id: String) -> int:
	var t = ClashMode.state("blue")
	for k in t["hand"]:
		if str(t["hand"][k]) == id: return int(k)
	return -1
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func():
			var A = app.Account
			BattleDeck.ensure(A)
			print("[AT] skills=", A["skillCards"].size(), " extras=", BattleDeck.extraCards(A).size(), " complete=", BattleDeck.isComplete(A, CardDeck.count(A)))
			# 스킬 한 칸 비우면 전투가 막힘
			BattleDeck.removeSkill(A, 2)
			app.startMatching()
			print("[AT] blocked=", app.UI.get("matching") == null, " deckOpen=", DeckView.isOpen(), " msg=", BattleDeck.missingText(A, CardDeck.count(A)))
			return 20,
		func(): shot("deckview"); return 5,
		func():
			DeckView.close()
			BattleDeck.putSkill(app.Account, 2, "freeze")
			app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 6,
		func(): app.UI["matching"].set("foundT", 9.0); return 200,
		func():
			var t = ClashMode.state("blue")
			print("[AT] hand=", t["hand"].size(), " blueSlots=", app.World["blueSlots"].size(), " redSlots=", app.World["redSlots"].size())
			t["mana"] = 10.0
			var bx = app.World["blueBasePos"]["x"] + 260.0
			var by = app.World["mapH"] / 2.0
			var ok1 = app.clashDeploy("blue", hand_index("bd_tower"), bx, by - 120)
			t["mana"] = 10.0
			var ok2 = app.clashDeploy("blue", hand_index("bd_barracks"), bx + 40, by + 140)
			t["mana"] = 10.0
			var sk = "sk_" + str(app.Account["skillCards"][1])
			var ok3 = app.clashDeploy("blue", hand_index(sk), app.World["mapW"] * 0.75, by)
			print("[AT] skill_card=", sk)
			print("[AT] tower=", ok1, " barracks=", ok2, " meteor_anywhere=", ok3, " blueSlots=", app.World["blueSlots"].size())
			return 90,
		func(): shot("battle_bld"); return 300,
		func():
			var n = 0
			for k in app.World["units"]:
				var u = app.World["units"][k]
				if u["team"] == "blue" and str(u["type"]) == "Knight": n += 1
			print("[AT] barracks_knights>=", n, " blueSlots_after10s=", app.World["blueSlots"].size())
			return 60,
		func(): shot("battle_late"); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
