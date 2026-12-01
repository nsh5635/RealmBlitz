extends Node
## v0.15 스킬: 이름·설명 말풍선 + 메테오/빙결/덫 수동 조준
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gsk_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 1095); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 40,
		func(): app.World["deck"] = {1: "meteor", 2: "freeze", 3: "trap"}; app.World["deckCd"] = {}; return 5,
		func(): vclick(1030, 646); LOV.last_mouse = Vector2(640, 380); return 6,
		func(): shot("aim_meteor"); print("[AT] aim=", app.World.get("aimSkill")); vclick(640, 380); return 6,
		func(): print("[AT] after cast aim=", app.World.get("aimSkill"), " cd=", app.World["deckCd"]); shot("cast"); vclick(1130, 646); return 4,
		func(): print("[AT] aim2=", app.World.get("aimSkill")); vclick(1130, 646); return 4,
		func(): print("[AT] cancel aim=", app.World.get("aimSkill")); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
