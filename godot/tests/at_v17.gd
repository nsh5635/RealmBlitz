extends Node
## v0.17: 로비 화면 새 UI + 하단 메뉴 고정 + 글꼴
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g17_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 12,
		func(): shot("intro"); vclick(72, 1235); return 8,
		func(): shot("shop_daily"); print("[AT] shop=", MetaSys.activeScreen); vclick(360, 135); return 6,
		func(): shot("shop_chest"); vclick(600, 135); return 6,
		func(): shot("shop_hero"); vclick(504, 1235); return 8,
		func(): shot("quest"); print("[AT] after nav quest=", MetaSys.activeScreen); vclick(648, 1235); return 8,
		func(): shot("ranking"); vclick(360, 1235); return 8,
		func(): shot("hero"); print("[AT] heroOpen=", HeroInv.isOpen()); vclick(80, 885); return 4,
		func(): vclick(360, 728); return 4,
		func(): shot("hero_equip"); vclick(360, 104); return 6,
		func(): shot("pet"); vclick(360, 540); return 4,
		func(): vclick(220, 690); return 4,
		func(): shot("pet2"); vclick(600, 104); return 6,
		func(): shot("hero_chest"); vclick(360, 1235); return 8,
		func(): print("[AT] hero re-tap -> home: hero=", HeroInv.isOpen(), " meta=", MetaSys.isOpen()); vclick(216, 1235); return 8,
		func(): shot("army"); ArmyUI.openDetail("Knight"); return 14,
		func(): shot("army_detail"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
