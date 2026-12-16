extends Node
## v0.38.3 진동: 아래 아이콘 · 버튼 · 승리 무늬 · 끄면 안 울림 · 전투 중 탑 맞으면
var app
var step := 0
var wait := 0
var seq := []
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func c(n: String) -> int:
	return int(Haptics.count.get(n, 0))
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); app.Account["vibrateOn"] = true; return 20,
		func(): vclick(504, 1210); return 20,
		func(): print("[AT] nav=", c("nav"), " tap=", c("tap")); vclick(648, 1210); return 20,
		func(): Haptics.play("win"); print("[AT] queue_after_win=", Haptics.queue.size()); return 30,
		func(): print("[AT] queue_later=", Haptics.queue.size(), " win=", c("win")); app.Account["vibrateOn"] = false; return 5,
		func(): var before = c("towerDown"); Haptics.play("towerDown"); print("[AT] off_blocked=", c("towerDown") == before); app.Account["vibrateOn"] = true; return 5,
		func(): Haptics.watchHp(1000); Haptics.watchHp(990); Haptics.watchHp(980); print("[AT] hit=", c("hit"), " (간격 제한으로 1)"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
