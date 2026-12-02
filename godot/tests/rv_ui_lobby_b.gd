extends Node
## ui_lobby 검토: 긴 값(닉네임 12자 · 큰 숫자 · 높은 레벨)으로 로비 화면 촬영
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_lobby/b_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func longvals() -> void:
	var A = app.Account
	A["nickname"] = "가나다라마바사아자차카타"
	A["level"] = 99
	A["exp"] = 99999
	A["maxExp"] = 100000
	A["vp"] = 99999
	A["titleId"] = "t4"
	A["matchStats"] = {"wins": 9999, "losses": 9999}
	A["vpBest"] = 99999
	A["cardsCollected"] = 9999
	A["rankBest"] = 99999
	A["pendingChests"] = 12
	MetaSys.init_(A)
	MetaSys.checkDailyReset(A)
	A["dailyStats"]["wins"] = 5
	A["dailyStats"]["heroSkills"] = 999
	A["stats"]["wins"] = 9999
	A["stats"]["equipUpgrades"] = 1
	A["claimedQuests"]["dq_win_1"] = true
	A["claimedQuests"]["aq_win_5"] = true
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); longvals(); return 15,
		func(): print("[AT] fh=", LG.getFont().getHeight()); shot("intro"); return 5,
		func(): vclick(200, 200); return 8,
		func(): shot("profile_player"); return 2,
		func(): vclick(150, 360); return 8,
		func(): shot("profile_skin"); return 2,
		func(): vclick(40 + 30 + 230 + 100, 150 + 60); return 8,
		func(): app.Account["vibrateOn"] = false; app.Account["sfxVol"] = 0.0; LobbyUI.popup["delStep"] = 2; return 6,
		func(): shot("settings_long"); LobbyUI.popup = null; MetaSys.open("shop", app.Account); MetaSys.shopTab = "daily"; app.Account["gold"] = 100; app.Account["gems"] = 5; return 10,
		func(): shot("shop_daily_poor"); MetaSys.shopTab = "chest"; return 10,
		func(): shot("shop_chest_poor"); MetaSys.shopTab = "hero_shop"; return 10,
		func(): shot("shop_hero"); app.Account["gold"] = 9999999; app.Account["gems"] = 9999999; MetaSys.open("quest", app.Account); MetaSys.questTab = "daily"; return 10,
		func(): shot("quest_daily"); MetaSys.questTab = "achieve"; return 10,
		func(): shot("quest_achieve"); MetaSys.open("ranking", app.Account); MetaSys.rankTab = "power"; return 10,
		func(): shot("rank_power"); MetaSys.rankTab = "rank"; return 10,
		func(): shot("rank_rank"); MetaSys.rankTab = "wins"; return 10,
		func(): shot("rank_wins"); MetaSys.close(); app.Account["gold"] = 1234; app.Account["gems"] = 56789; return 10,
		func(): shot("intro_k"); vclick(360, 990); return 30,
		func(): shot("matching"); app.UI["matching"]["t"] = 99.0; return 2,
		func(): shot("vs0"); return 4,
		func(): shot("vs1"); return 6,
		func(): shot("vs2"); return 10,
		func(): shot("vs3"); return 20,
		func(): shot("vs4"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
