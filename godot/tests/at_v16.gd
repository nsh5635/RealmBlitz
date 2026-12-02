extends Node
## v0.16 자동 테스트: 군대 화면(건물 아래 유닛 · 상세 창 · 전직 · 출전) + 전장(새 마법사 · 그리폰 둥지 · 공중 유닛 · 이펙트)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g16_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["promoted"] = {}; app.Account["armyDeck"] = {}; return 10,
		func(): vclick(216, 1235); return 10,
		func(): shot("army_top"); print("[AT] armyOpen=", ArmyUI.isOpen()); ArmyUI.scroll = 420; return 4,
		func(): shot("army_barracks"); ArmyUI.scroll = 1300; return 4,
		func(): shot("army_bottom"); ArmyUI.scroll = 0; ArmyUI.openDetail("Mage"); return 14,
		func(): shot("detail_mage"); vclick(360, 120); ArmyUI.openDetail("Swordsman"); return 14,
		func(): shot("detail_sword_locked"); vclick(36 + 228 + 118, 396 + 846 - 62); return 10,
		func(): print("[AT] promoted=", app.Account["promoted"], " deck=", app.Account["armyDeck"]); shot("detail_sword_owned"); ArmyUI.openDetail("Griffin"); return 14,
		func(): shot("detail_griffin"); vclick(36 + 30 + 90, 396 + 846 - 62); return 6,
		func(): print("[AT] griffin deployed=", ArmyUI.isDeployed(app.Account, "Griffin")); vclick(36 + 30 + 90, 396 + 846 - 62); return 6,
		func(): print("[AT] griffin redeployed=", ArmyUI.isDeployed(app.Account, "Griffin")); ArmyUI.detail = null; vclick(216, 1235); return 8,
		func(): vclick(360, 1095); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 40,
		func():
			print("[AT] phase=", app.World["gamePhase"], " warrior=", app.blueState["warriorClass"], " allow=", app.blueState["allow"])
			app.blueState["mageElement"] = "fire"
			app.World["blueGold"] = 5000
			var ok = app.applyChoice("blue", {"id": "build_griffin_nest"})
			print("[AT] nest built=", ok, " has=", app.blueState["hasGriffinNest"])
			var bp = app.World["blueBasePos"]; var rp = app.World["redBasePos"]
			var mx = (bp["x"] + rp["x"]) / 2.0; var my = (bp["y"] + rp["y"]) / 2.0
			for i in 3: app.spawnUnit("blue", "Mage", mx - 160, my - 60 + i * 60, null, false)
			app.spawnUnit("blue", "SkyKnight", mx - 80, my + 120, null, false)
			app.spawnUnit("blue", "Griffin", mx - 60, my - 140, null, false)
			for i in 4: app.spawnUnit("red", "Knight", mx + 40, my - 90 + i * 60, null, false)
			app.spawnUnit("red", "Griffin", mx + 60, my + 160, null, false)
			return 50,
		func(): shot("battle_a"); return 25,
		func(): shot("battle_b"); app.blueState["mageElement"] = "wind"; return 40,
		func(): shot("battle_wind"); app.blueState["mageElement"] = "ice"; return 40,
		func():
			shot("battle_water")
			var n := 0
			for u in app.World["units"].values():
				if u["isAir"]: n += 1
			print("[AT] air units=", n, " fx=", app.World["spriteFx"].size())
			return 5,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
