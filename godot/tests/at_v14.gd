extends Node
## v0.14 자동 테스트: 스플래시 → 인트로 → [영웅] 탭 → [군대] → 같은 탭 다시 눌러 로비 복귀
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g14_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): return 30,
		func(): shot("splash"); vclick(360, 640); return 6,
		func(): shot("intro"); vclick(360, 1235); return 8,
		func(): shot("hero"); print("[AT] heroOpen=", HeroInv.isOpen()); HeroInv.closeScreen(); return 6,
		func(): vclick(216, 1235); return 8,
		func(): print("[AT] armyOpen=", ArmyUI.isOpen()); vclick(216, 1235); return 8,
		func(): print("[AT] armyOpen after re-tap=", ArmyUI.isOpen()); shot("home"); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
