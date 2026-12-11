extends Node
## 폰으로 볼 장면 모음 캡처 (RB_SHOTW/RB_SHOTH로 큰 화면) — /tmp/gal_NN_이름.png
var app
var step := 0
var wait := 0
var seq := []
var n := 0
var oldBadge = null
func shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	n += 1
	get_viewport().get_texture().get_image().save_png("/tmp/gal_%02d_%s.png" % [n, nm])
	print("[AT] shot ", nm)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func prep() -> void:
	for k in 4:
		CardDeck.deleteSlot(app.Account)
	CardDeck.addSlot(app.Account)
	CardDeck.selectSlot(app.Account, 1)
	oldBadge = app.Account.get("badgeId")
func ensureDetail() -> void:
	if ArmyUI.detail == null:
		ArmyUI.detail = "Archer"
func _ready() -> void:
	seq = [
		func(): return 10,
		func(): shot("logo"); return 2,
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); prep(); return 30,
		func(): shot("lobby"); vclick(200, 250); return 20,
		func(): shot("profile"); vclick(640, 280); return 10,
		func(): shot("badge_picker"); ProfileView.picking = false; vclick(648, 145); return 15,
		func(): app.Account["badgeId"] = oldBadge; vclick(100, 1030); return 20,
		func(): shot("my_deck"); vclick(360, 1150); return 20,
		func(): ArmyUI.tab = "cards"; ArmyUI.scroll = 0; return 10,
		func(): shot("cards"); vclick(56, 196 + 84 + 30); return 10,
		func(): shot("deck_menu"); ArmyUI.deckMenu = null; return 5,
		func(): vclick(96, 196 + 176 + 90); return 10,
		func(): shot("card_menu"); vclick(100, 600); return 10,
		func(): ArmyUI.menu = null; ensureDetail(); return 10,
		func(): shot("card_info"); ArmyUI.detail = null; ArmyUI.menu = null; ArmyUI.TEST_OPEN = false; (func(): for k in 3: ArmyUI.ALL_CARDS[ArmyUI.ALL_CARDS.size() - 1 - k]["need"] = 999).call(); ArmyUI.scroll = 0; return 5,
		func(): ArmyUI.scroll = ArmyUI.maxScroll; return 10,
		func(): shot("collection"); ArmyUI.scroll = 0; vclick(22 + 137 + 64, 140); return 10,
		func(): shot("magic"); vclick(22 + 137 * 2 + 64, 140); return 10,
		func(): shot("emote"); vclick(22 + 137 * 3 + 64, 140); return 10,
		func(): shot("tower"); vclick(22 + 137 * 4 + 64, 140); return 10,
		func(): shot("badge"); vclick(72, 1210); return 20,
		func(): shot("shop"); vclick(504, 1210); return 20,
		func(): shot("quest"); vclick(648, 1210); return 20,
		func(): shot("social"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
