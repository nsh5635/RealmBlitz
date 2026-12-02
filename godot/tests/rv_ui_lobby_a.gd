extends Node
## ui_lobby 검토: 기본 값으로 로비 화면 전부 촬영
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_lobby/a_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	seq = [
		func(): return 20,
		func(): shot("splash1"); return 40,
		func(): shot("splash2"); return 60,
		func(): shot("splash3"); LobbyUI.skipSplash(); return 20,
		func(): shot("intro"); print("[AT] win ", get_viewport().get_visible_rect().size, " scr=", app.Screen); vclick(200, 200); return 10,
		func(): shot("profile_player"); vclick(160 + 30 + 75, 280 + 75); return 8,
		func(): shot("profile_skin"); vclick(70 + 520 + 20, 280 + 92 + 20); return 8,
		func(): shot("profile_title"); vclick(40 + 30 + 230 + 100, 150 + 60); return 8,
		func(): shot("settings"); vclick(40 + 20 + 306 + 100, 150 + 476 + 78 + 30); return 8,
		func(): shot("settings_news"); vclick(360, 640); return 8,
		func(): vclick(40 + 20 + 306 + 100, 150 + 476 + 30); return 8,
		func(): shot("settings_terms"); vclick(40 + 20 + 100, 150 + 476 + 78 * 2 + 30); return 8,
		func(): shot("settings_code"); return 8,
		func(): LobbyUI.promptFor = ""; LobbyUI.popup = null; MetaSys.open("shop", app.Account); MetaSys.shopTab = "daily"; return 10,
		func(): shot("shop_daily"); MetaSys.shopTab = "chest"; return 10,
		func(): shot("shop_chest"); MetaSys.shopTab = "hero_shop"; return 10,
		func(): shot("shop_hero"); MetaSys.open("quest", app.Account); MetaSys.questTab = "daily"; return 10,
		func(): shot("quest_daily"); MetaSys.questTab = "achieve"; return 10,
		func(): shot("quest_achieve"); MetaSys.open("ranking", app.Account); MetaSys.rankTab = "power"; return 10,
		func(): shot("rank_power"); MetaSys.rankTab = "rank"; return 10,
		func(): shot("rank_rank"); MetaSys.rankTab = "wins"; return 10,
		func(): shot("rank_wins"); MetaSys.close(); return 10,
		func(): vclick(360, 990); return 30,
		func(): shot("matching"); app.UI["matching"]["t"] = 99.0; return 3,
		func(): return 30,
		func(): shot("vs"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
