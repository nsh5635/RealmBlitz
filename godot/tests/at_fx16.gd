extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gfx_%s.png" % n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func fxadd(kind, x, y, sc, dur, delay):
	app.spawnSpriteFx.call(kind, x, y, sc, dur, delay)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 1095); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 40,
		func():
			var bp = app.World["blueBasePos"]; var rp = app.World["redBasePos"]
			var mx = (bp["x"] + rp["x"]) / 2.0; var my = (bp["y"] + rp["y"]) / 2.0
			var ks = ["m_fire", "m_wind", "m_water", "griffin_claw", "sky_lance", "c_fire"]
			for i in ks.size():
				fxadd(ks[i], mx - 250 + i * 100, my, 0.95, 2.0, 0.0)
			app.spawnProjectile("p_fire", mx - 300, my + 150, mx + 300, my + 150, 3.0)
			app.spawnProjectile("p_wind", mx - 300, my + 200, mx + 300, my + 200, 3.0)
			app.spawnProjectile("p_water", mx - 300, my + 250, mx + 300, my + 250, 3.0)
			return 25,
		func(): shot("a"); return 5,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
