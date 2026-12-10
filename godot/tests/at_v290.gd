extends Node
## v0.29 자동 테스트: 컬렉션 화면 — [덱] 8장 + 캐슬·방어탑 / 카드 고르기 창 / [컬렉션] 유닛 섞기 + 영웅
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g290_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; return 10,
		func(): ArmyUI.openScreen("deck", app.Account); return 20,
		func(): shot("deck"); print("[AT] deck=", app.Account["cardDeck"], " lines=", app.Account["armyDeck"]); return 5,
		func(): vclick(100, 176 + 70 + 100); return 20,
		func(): shot("picker"); print("[AT] picker=", ArmyUI.picker); return 5,
		func(): vclick(24 + 22 + 72, 150 + 110 + 100); return 20,
		func(): shot("picked"); print("[AT] deck1=", app.Account["cardDeck"][1], " picker=", ArmyUI.picker); return 5,
		func(): vclick(80 + 290 + 135, 135); return 20,
		func(): shot("collection"); print("[AT] tab=", ArmyUI.tab); return 5,
		func(): ArmyUI.scroll = ArmyUI.maxScroll; return 10,
		func(): shot("heroes"); return 5,
		func(): vclick(20 + 79, 176 + 76 + 100 - 0); return 10,
		func(): get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
