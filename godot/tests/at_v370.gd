extends Node
## v0.37 컬렉션 탭 개편 (아이콘 탭 5칸 · 덱 칸 · 덱 메뉴 · 실물 카드 · 봉인) + 화면 통일 · 고딕체 · 영웅 삭제
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/v370_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); ArmyUI.TEST_OPEN = OS.get_environment("RB_SEAL") != "1"; (func(): for k in (3 if OS.get_environment("RB_SEAL") == "1" else 0): ArmyUI.ALL_CARDS[ArmyUI.ALL_CARDS.size() - 1 - k]["need"] = 999).call(); return 30,
		func(): shot("lobby"); vclick(216, 1210); return 20,
		func(): shot("cards"); print("[AT] tab=", ArmyUI.tab, " decks=", app.Account["decks"].size()); vclick(56, 196 + 84 + 30); return 10,
		func(): shot("deckmenu"); vclick(160, 196 + 84 + 70 + 16 + 29); return 10,
		func(): print("[AT] decks=", app.Account["decks"].size(), " idx=", app.Account["deckIndex"]); shot("deck2"); vclick(96, 196 + 176 + 90); return 10,
		func(): shot("cardmenu"); print("[AT] menu=", ArmyUI.menu != null); vclick(100, 600); return 10,
		func(): ArmyUI.menu = null; ArmyUI.scroll = 700; return 5,
		func(): shot("collection"); ArmyUI.scroll = 1500; return 5,
		func(): shot("sealed"); ArmyUI.scroll = 0; vclick(22 + 137 + 64, 140); return 10,
		func(): shot("magic"); vclick(22 + 137 * 2 + 64, 140); return 10,
		func(): shot("emote"); vclick(22 + 137 * 3 + 64, 140); return 10,
		func(): shot("tower"); vclick(22 + 137 * 4 + 64, 140); return 10,
		func(): shot("badge"); vclick(72, 1210); return 20,
		func(): shot("shop"); vclick(504, 1210); return 20,
		func(): shot("quest"); vclick(648, 1210); return 20,
		func(): shot("social"); vclick(360, 1210); return 20,
		func(): shot("back"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
