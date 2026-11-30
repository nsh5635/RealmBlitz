extends Node
var app
var step := 0
var wait := 0
var maps := [5, 8]
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gw_%s.png" % n)
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0:
		return
	step += 1
	if step == 1:
		wait = 20; return
	var k := (step - 2) / 2
	if k >= maps.size():
		get_tree().quit(); return
	if (step - 2) % 2 == 0:
		app.World["opponent"] = {"name": "Test", "country": "KR", "level": 3, "tier": 2, "strong": true, "mapIndex": maps[k], "wins": 5, "color": "Red"}
		app.resetGame("prep")
		app.UI["autoBattle"] = true
		app.World["blueGold"] = 800
		app.World["redGold"] = 800
		for i in 380:
			app.love_update(0.05)
		app.World["weatherFx"]["nextBolt"] = 0.01
		app.love_update(0.05)
		print("[AT] bolt=", app.World["weatherFx"].get("bolt") != null, " flash=", app.World["weatherFx"]["flash"])
		wait = 1
	else:
		shot(str(maps[k])); wait = 3
