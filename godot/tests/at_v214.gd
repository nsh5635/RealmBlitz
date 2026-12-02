extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g214_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["nickname"] = "가나다라마바사아자차카타"; app.Account["vp"] = 99999; app.Account["level"] = 99; return 10,
		func(): shot("intro"); vclick(660, 160); return 8,
		func(): shot("settings"); vclick(LobbyUI.PP["x"] + 170 + 60, LobbyUI.PP["y"] + 290); return 6,
		func(): print("[AT] vib=", app.Account.get("vibrateOn")); LobbyUI.popup["sub"] = "news"; return 6,
		func(): shot("news"); LobbyUI.popup = null; vclick(200, 200); return 8,
		func(): shot("profile"); LobbyUI.popup = null; print("[AT] len=", LOV.system_charLen("가나다라마")); return 4,
		func(): HeroInv.openScreen("hero", app.Account); return 8,
		func(): vclick(80, 930); return 8,
		func(): shot("hero"); HeroInv.closeScreen(); return 5,
		func(): app.Account["vp"] = 500; app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): app.World["blueGold"] = 900; sclick(200, 660); return 20,
		func(): sclick(330, 360); return 60,
		func(): shot("battle"); print("[AT] tutMatch=", app.World.get("tutorialMatch"), " done=", app.Account.get("tutMatchDone")); app.love_keypressed("back"); return 8,
		func(): shot("pause"); print("[AT] paused=", app.World.get("paused")); app.openSurrenderConfirm(); app.World["paused"] = false; return 8,
		func(): shot("surrender"); var r = app.getSurrenderChoiceRects(); sclick(r[4] + 20, r[5] + 20); return 240,
		func(): shot("result"); print("[AT] vp after surrender=", app.Account.get("vp"), " phase=", app.World.get("gamePhase"), " tutMatchDone=", app.Account.get("tutMatchDone")); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
