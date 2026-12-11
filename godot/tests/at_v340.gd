extends Node
## v0.34 덱 마을 로비: 주민 · 성 모양 바꾸기 · 덱 바꾸면 주민 바뀜
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/v340_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 30,
		func(): shot("a"); return 25,
		func(): shot("b"); print("[AT] style=", app.Account.get("castleStyle")); vclick(381, 360); return 10,
		func(): print("[AT] style=", app.Account.get("castleStyle")); vclick(381, 360); return 10,
		func(): shot("dark"); app.Account["cardDeck"] = ["gob_shaman", "gob_archer", "skel_mage", "gob_boar", "gob_brute", "skel_pike", "Assassin", "skel_guard"]; return 20,
		func(): shot("deck2"); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
