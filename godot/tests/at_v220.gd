extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g220_" + OS.get_environment("RB_HERO") + "_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func kings() -> void:
	for u in app.World["units"].values():
		if u["type"] == "King":
			print("[AT] king team=", u["team"], " art=", u.get("artKind"), " aura=", u.get("heroAura"), " hp=", u["hp"])
func _ready() -> void:
	var hero := OS.get_environment("RB_HERO")
	if hero == "": hero = "leo"
	var redh := OS.get_environment("RB_RED")
	if redh == "": redh = "grom"
	seq = [
		func(): LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["stats"]["wins"] = 100; HeroRoster.refreshUnlocks(app.Account); return 10,
		func(): MetaSys.open("shop", app.Account); MetaSys.shopTab = "hero_shop"; return 8,
		func(): shot("shop"); print("[AT] owned=", app.Account["ownedHeroes"]); MetaSys.buyOrSelectHero(app.Account, hero); return 10,
		func(): shot("shop_sel"); MetaSys.reveal = null; MetaSys.close(); HeroInv.openScreen("hero", app.Account); return 10,
		func(): shot("herotab"); HeroInv.closeScreen(); app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): app.World["redHeroId"] = redh; app.UI["autoBattle"] = true; app.World["blueGold"] = 2000; app.World["redGold"] = 2000; app.World["gameTimer"] = 179.0; return 240,
		func(): shot("b1"); return 90,
		func(): shot("b2"); return 90,
		func(): shot("b3"); kings(); return 120,
		func(): shot("b4"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
