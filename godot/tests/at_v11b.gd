extends Node
var app
var step := 0
var wait := 0
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g11b_%s.png" % n)
	print("[AT] shot ", n)
func types() -> String:
	var d := {}
	for k in app.World["units"]:
		var u = app.World["units"][k]
		var key = str(u["team"]) + ":" + str(u["type"])
		d[key] = d.get(key, 0) + 1
	return str(d)
func sim(n: int) -> void:
	for i in n:
		app.love_update(0.05)
		if app.World.get("gamePhase") != "prep" and app.World.get("gamePhase") != "battle":
			break
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0:
		return
	step += 1
	match step:
		1: wait = 30
		2: app.love_keypressed("return"); wait = 20
		3:
			app.UI["autoBattle"] = true
			app.World["blueGold"] = 900
			app.World["redGold"] = 900
			sim(500); print("[AT] ", types()); wait = 3
		4: shot("1"); wait = 3
		5: app.World["blueGold"] += 500; app.World["redGold"] += 500; sim(400); print("[AT] ", types(), " phase=", app.World["gamePhase"]); wait = 3
		6: shot("2"); wait = 3
		7: sim(400); print("[AT] ", types(), " phase=", app.World["gamePhase"]); wait = 3
		8: shot("3"); wait = 3
		9: get_tree().quit()
