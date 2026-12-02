extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g212_%s.png" % n)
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
		func(): LobbyUI.skipSplash(); app.Account["heroLevel"] = 12; app.Account["pets"] = {"puppy": {"owned": true, "level": 10}}; app.Account["equippedPetId"] = "puppy"; app.Account["petsV18"] = true; return 10,
		func(): shot("intro"); vclick(660, 160); return 8,
		func(): vclick(LobbyUI.PP["x"] + 170 + 84 * 2 + 30, LobbyUI.PP["y"] + 350); vclick(LobbyUI.PP["x"] + 170 + 90, LobbyUI.PP["y"] + 194); return 8,
		func(): shot("settings"); print("[AT] color=", app.Account.get("playerColor"), " sfx=", app.Account.get("sfxVol")); LobbyUI.popup = null; return 6,
		func(): vclick(LobbyUI.PP["x"] + 170 + 0 * 84 + 30, LobbyUI.PP["y"] + 350); return 4,
		func(): vclick(660, 255); return 10,
		func(): shot("help"); print("[AT] tutDone=", app.Account.get("tutDone"), " step=", app.Account.get("tutStep")); app.Account["tutDone"] = true; return 6,
		func(): vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 240,
		func(): shot("battle1"); sclick(514, 468); return 25,
		func(): shot("battle2"); print("[AT] heroReady=", app.blueState.get("heroReady")); app.World["gameTimer"] = 181.0; return 30,
		func(): shot("battle3"); print("[AT] heroReady=", app.blueState.get("heroReady")); sclick(514, 468); return 30,
		func(): shot("battle4"); print("[AT] kingUsed=", app.blueState.get("kingUsed")); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
