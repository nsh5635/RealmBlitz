extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g213_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func buy(i: int) -> void:
	MetaSys.buyShopItem(app.Account, MetaSys.SHOP_CHEST_ITEMS[i], HeroInv)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); MetaSys.open("shop", app.Account); MetaSys.shopTab = "chest"; return 10,
		func(): shot("shop"); buy(1); return 30,
		func(): shot("chest_a"); return 30,
		func(): shot("chest_b"); return 100,
		func(): shot("chest_c"); vclick(360, 600); return 5,
		func(): print("[AT] reveal closed=", MetaSys.reveal == null); buy(2); return 70,
		func(): shot("gear_b"); return 90,
		func(): shot("gear_c"); vclick(360, 600); return 5,
		func(): buy(3); return 30,
		func(): shot("egg_a"); return 140,
		func(): shot("egg_c"); vclick(360, 600); return 5,
		func(): buy(4); vclick(360, 600); return 10,
		func(): shot("gem_skip"); return 60,
		func(): shot("gem_c"); vclick(360, 600); return 5,
		func(): MetaSys.close(); vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): shot("battle"); sclick(916, 628); return 10,
		func(): app.World["gameTimer"] = 175.0; return 20,
		func(): shot("battle2"); sclick(916, 628); return 30,
		func(): print("[AT] kingUsed=", app.blueState.get("kingUsed")); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
