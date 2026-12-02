extends Node
## ui_meta 검토: 군대 화면
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_meta/army_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func setAll(lv: int, cards: int) -> void:
	var up = app.Account["unitProgress"]
	for k in up.keys():
		up[k]["level"] = lv; up[k]["cards"] = cards
	var b = app.Account["buildings"]
	for k in b.keys():
		b[k]["level"] = lv; b[k]["cards"] = cards
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); ArmyUI.TEST_OPEN = false; app.Account["level"] = 1; return 10,
		func(): vclick(216, 1235); return 10,
		func(): shot("0_units_top"); ArmyUI.scroll = 520; return 4,
		func(): shot("1_units_scroll1"); ArmyUI.scroll = 1300; return 4,
		func(): shot("2_units_scroll2"); ArmyUI.scroll = ArmyUI.maxScroll; return 4,
		func(): shot("3_units_bottom"); print("[AT] maxScroll=", ArmyUI.maxScroll); ArmyUI.scroll = 0; ArmyUI.openDetail("Knight"); return 20,
		func(): shot("4_detail_knight_lv1"); ArmyUI.openDetail("Swordsman"); return 20,
		func(): shot("5_detail_sword_locked"); ArmyUI.openDetail("SkyKnight"); return 20,
		func(): shot("6_detail_skyknight_promo"); ArmyUI.openDetail("Griffin"); return 20,
		func(): shot("7_detail_griffin"); ArmyUI.detail = null; ArmyUI.TEST_OPEN = true; setAll(20, 99999); app.Account["level"] = 99; return 6,
		func(): shot("8_units_lv20"); ArmyUI.scroll = 520; return 4,
		func(): shot("9_units_lv20_scroll"); ArmyUI.scroll = 0; ArmyUI.openDetail("Mage"); return 20,
		func(): shot("10_detail_mage_lv20"); ArmyUI.detail = null; setAll(19, 3); ArmyUI.openDetail("Special1"); return 20,
		func(): shot("11_detail_special1_lv19"); ArmyUI.detail = null; return 4,
		func(): app.Account["matchStats"]["wins"] = 0; ArmyUI.tab = "skills"; ArmyUI.scroll = 0; return 6,
		func(): shot("12_skills_w0"); ArmyUI.scroll = ArmyUI.maxScroll; return 4,
		func(): shot("13_skills_w0_bottom"); app.Account["matchStats"]["wins"] = 999; ArmyUI.scroll = 0; return 4,
		func(): shot("14_skills_wmax"); ArmyUI.scroll = ArmyUI.maxScroll; return 4,
		func(): shot("15_skills_wmax_bottom"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
