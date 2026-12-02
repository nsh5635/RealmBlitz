extends Node
## rv_ui_battle: HUD 극단값 + 맵별 대비
var app
var step := 0
var wait := 0
var seq := []
var tag := "m"
var mapi := 11
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_battle/%s_%s.png" % [tag, n])
	print("[AT] shot ", tag, "_", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func setup_found() -> void:
	var m = app.UI.get("matching")
	if m and m.get("found"):
		var f = m["found"]
		f["mapIndex"] = mapi
		f["name"] = OS.get_environment("RV_OPP") if OS.get_environment("RV_OPP") != "" else "よろしくお願いします"
		f["level"] = 99
		f["vp"] = 99999
		f["country"] = "JP"
		m["foundT"] = 9.0
	print("[AT] found set ", m != null)
func _ready() -> void:
	tag = OS.get_environment("RV_TAG") if OS.get_environment("RV_TAG") != "" else "m"
	mapi = int(OS.get_environment("RV_MAP")) if OS.get_environment("RV_MAP") != "" else 11
	var nick = OS.get_environment("RV_NICK") if OS.get_environment("RV_NICK") != "" else "가나다라마바사아자차카타"
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["nickname"] = nick; app.Account["vp"] = 99999; app.Account["heroLevel"] = 12; app.Account["pets"] = {"puppy": {"owned": true, "level": 10}}; app.Account["equippedPetId"] = "puppy"; app.Account["petsV18"] = true; return 10,
		func(): vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 4,
		func(): setup_found(); return 240,
		func(): shot("start"); print("[AT] Screen=", app.Screen); app.World["blueGold"] = 12345; return 30,
		func(): shot("gold"); return 5,
	]
	if OS.get_environment("RV_LONG") == "1":
		seq.append(func(): app.World["gameTimer"] = 60.0; app.UI["autoBattle"] = true; return 600)
		seq.append(func(): shot("late"); return 5)
	seq.append(func(): get_tree().quit(); return 100)
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
