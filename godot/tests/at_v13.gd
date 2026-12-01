extends Node
## v0.13 자동 테스트: 인트로 → 프로필(플레이어/스킨/칭호/닉네임/설정) → 군대(병사/스킬) → 매칭 → 전투(스킬·이모트·일시정지) → 결과
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g13_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sim(n: int) -> void:
	for i in n:
		app.love_update(0.05)
		var ph = app.World.get("gamePhase")
		if ph == "gameover" or ph == "title":
			break
func _ready() -> void:
	seq = [
		func(): app.Account["vp"] = 130; app.Account["gems"] = 100; app.Account["matchStats"] = {"wins": 6, "losses": 2}; return 20,
		func(): shot("splash"); LobbyUI.skipSplash(); return 3,
		func(): shot("intro"); return 3,
		func(): vclick(200, 170); return 8,
		func(): shot("profile"); vclick(110, 360); return 6,
		func(): shot("profile_skin"); vclick(110 + 2 * 116 + 50, 280 + 470 + 80); return 6,
		func(): vclick(610, 392); return 6,
		func(): shot("profile_title"); vclick(610, 304); return 6,
		func(): shot("nick_prompt"); LOV._finish_prompt(1, "테스트왕"); return 6,
		func(): vclick(370, 210); return 6,
		func(): shot("settings"); vclick(430, 586); return 6,
		func(): shot("news"); vclick(360, 600); return 4,
		func(): vclick(630, 210); return 6,
		func(): shot("intro2"); vclick(216, 1235); return 8,
		func(): shot("army_units"); ArmyUI.scroll = 900; return 4,
		func(): shot("army_units2"); vclick(372, 125); return 6,
		func(): shot("army_skills"); vclick(216, 1235); return 8,
		func(): vclick(360, 1095); return 30,
		func(): shot("matching"); return 3,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 8,
		func(): shot("found0"); return 12,
		func(): shot("found"); return 5,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 30,
		func(): shot("battle0"); return 3,
		func(): app.UI["autoBattle"] = true; sim(1200); return 3,
		func(): app.World["deckCd"] = {}; vclick(1230, 646); vclick(1184, 106); vclick(1060, 106); return 4,
		func(): shot("battle_skill"); vclick(1244, 106); return 4,
		func(): shot("paused"); vclick(640, 343); return 4,
		func(): sim(9000); print("[AT] phase=", app.World.get("gamePhase"), " winner=", app.World.get("winner")); return 40,
		func(): shot("result"); vclick(640, 600); return 30,
		func(): shot("result_claimed"); return 10,
		func(): vclick(640, 595); return 10,
		func(): shot("back"); print("[AT] phase=", app.World.get("gamePhase"), " vp=", app.Account.get("vp"), " rank=", app.Account.get("rankScore"), " nick=", app.Account.get("nickname")); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
