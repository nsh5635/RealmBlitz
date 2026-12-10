extends Node
## v0.29.2 자동 테스트: 덱 탭 = 전투 덱 + 건물 + 카드 컬렉션(발견함/미발견) · 카드 메뉴 [정보][제거]/[사용]
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g292_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; return 10,
		func(): ArmyUI.openScreen("deck", app.Account); return 20,
		func(): shot("deck"); return 5,
		func(): vclick(100, 176 + 70 + 100); return 15,
		func(): shot("menu"); print("[AT] menu=", ArmyUI.menu); return 5,
		func(): vclick(100, 176 + 70 + 222 - 60 + 14 + 66 + 30); return 15,
		func(): print("[AT] after remove deck=", app.Account["cardDeck"]); shot("removed"); return 5,
		func(): ArmyUI.scroll = 1000.0; return 10,
		func(): shot("collection_found"); return 5,
		func(): ArmyUI.scroll = ArmyUI.maxScroll; return 10,
		func(): shot("collection_missing"); return 5,
		func(): ArmyUI.scroll = 0.0; vclick(100, 176 + 70 + 100); return 15,
		func(): shot("picker"); print("[AT] picker=", ArmyUI.picker); return 5,
		func(): get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
