extends Node
## 조사용: 전투 중 본성 체력 변화 기록 + HUD 막대 스크린샷
var app
var step := 0
var wait := 0
var seq := []
var hist := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/ghp_%s.png" % n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 1095); return 10,
		func(): app.UI["matching"]["t"] = 99.0; return 10,
		func(): app.UI["matching"]["foundT"] = 9.0; return 30,
		func(): app.World["opponent"]["strong"] = true; return 2,
		func():
			for i in 6000:
				app.love_update(0.05)
				if i % 100 == 0:
					hist.append("t=%ds blue=%d red=%d" % [i / 20, app.World["blueBaseHp"], app.World["redBaseHp"]])
				if app.World["blueBaseHp"] < 800: break
			print("[HP] now blue=", app.World["blueBaseHp"])
			return 3,
		func(): shot("half"); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
