extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_battle/ms_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func():
			LobbyUI.skipSplash()
			var f = LG.getFont()
			for s in ["가나다라마바사아자차카타", "WWWWWWWWWWWW", "뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁", "よろしくお願いします", "일꾼 6/6 (+12s) · 건물 5/5", "일꾼 3/3 · 건물 0/5", "[JP] Lv.99 · 일꾼 3/3 · 건물 1/5", "[KR] Lv.120 · 일꾼 12/12 · 건물 5/5", "99999", "1000", "광역 마법", "영웅의 돌격", "영웅 출전 대기", "VS 가나다라마바사아자차카타"]:
				print("[AT] w=", f.getWidth(s), " '", s, "'")
			print("[AT] h=", f.getHeight())
			return 10,
		func(): vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 4,
		func():
			var m = app.UI["matching"]["found"]
			m["name"] = "뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁"; m["level"] = 120; m["vp"] = 12345; m["mapIndex"] = 19; m["country"] = "KR"
			app.Account["nickname"] = "뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁뷁"; app.Account["vp"] = 12345
			app.UI["matching"]["foundT"] = 9.0
			return 240,
		func(): app.World["blueWorkerRespawnQueue"] = {1: 12.0}; app.World["blueGold"] = 99999; app.UI["autoBattle"] = true; return 4,
		func(): shot("hud"); return 5,
		func(): get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
