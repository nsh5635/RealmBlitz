extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gp_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["heroLevel"] = 12; app.Account["pets"] = {"puppy": {"owned": true, "level": 3}}; app.Account["equippedPetId"] = "puppy"; app.Account["petsV18"] = true; return 10,
		func(): vclick(360, 1235); return 8,
		func(): vclick(360, 104); return 6,
		func(): HeroInv.petSel = "puppy"; return 6,
		func(): shot("pet"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
