extends Node
## ui_meta 검토: 스킬 탭 · 펫 잠김 · 펫 알 연출
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_meta/misc_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["matchStats"] = {"wins": 0}; return 10,
		func(): vclick(216, 1235); return 8,
		func(): vclick(505, 135); return 6,
		func(): shot("0_skills_w0"); ArmyUI.scroll = ArmyUI.maxScroll; return 4,
		func(): shot("1_skills_w0_bottom"); print("[AT] max=", ArmyUI.maxScroll); ArmyUI.scroll = 300; return 4,
		func(): shot("1b_skills_w0_mid"); vclick(360, 600); return 4,
		func(): print("[AT] deck after tap=", app.Account["skillDeck"]); app.Account["matchStats"]["wins"] = 999; ArmyUI.scroll = 0; return 4,
		func(): shot("2_skills_wmax"); ArmyUI.scroll = ArmyUI.maxScroll; return 4,
		func(): shot("3_skills_wmax_bottom"); vclick(216, 1235); return 6,
		func(): MetaSys.TEST_OPEN = false; app.Account["heroLevel"] = 1; app.Account["pets"] = {}; app.Account["equippedPetId"] = ""; app.Account["petsV18"] = true; vclick(360, 1235); return 8,
		func(): vclick(360, 134); return 6,
		func(): shot("4_pet_locked"); return 2,
		func(): app.Account["heroLevel"] = 12; app.Account["pets"] = {"fox": {"owned": true, "level": 3}}; app.Account["equippedPetId"] = "fox"; HeroInv.petSel = "boar"; return 5,
		func(): shot("5_pet_someowned_selunowned"); HeroInv.petSel = "fox"; return 5,
		func(): shot("6_pet_fox_lv3"); return 2,
		func():
			MetaSys.startReveal("petEgg", "알이 꿈틀꿈틀...", {1: {"title": "새 펫! 나홍준·나승준", "sub": "영웅 → 펫 탭에서 함께할 수 있어요", "color": {1: 1.0, 2: 0.8, 3: 0.55}, "big": true}}, app.Account)
			return 30,
		func(): shot("7_egg_shaking"); return 150,
		func(): shot("8_egg_open"); vclick(360, 600); return 10,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
