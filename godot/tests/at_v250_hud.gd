extends Node
## v0.30: 예전(건설·일꾼) 방식 HUD를 검사하므로 카드 대전을 끄고 돌림
# v0.25 세로 전투 HUD 확인: 버튼 위치 · 모달 · 배너 · 결과 화면 스크린샷 + 탭 테스트
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g250h_%s.png" % n)
	print("[AT] shot ", n)
func tap(x: float, y: float) -> void:
	app.love_mousepressed(x, y, 1)
	app.love_mousereleased(x, y, 1)
func ctr(r) -> Vector2:
	return Vector2(r["x"] + r["w"] / 2.0, r["y"] + r["h"] / 2.0)
func chk(name: String, ok: bool) -> void:
	print("[AT] ", ("PASS " if ok else "FAIL "), name)
func deck_test() -> void:
	var found = false
	for i in range(1, 4):
		var p = app.deckSlotPos(i)
		app.World["deckCd"] = {}
		tap(p[0], p[1])
		print("[AT] deck tap ", i, " ", app.World["deck"][i], " aim=", app.World.get("aimSkill"), " tip=", app.World.get("skillTip"))
		if app.World.get("aimSkill") != null:
			found = true
			break
	chk("deck skill aim", found)
func _ready() -> void:
	seq = [
		func(): ClashMode.on = false; StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		# 1) 기본 HUD + 말풍선 + 스킬 설명
		func(): app.World["blueGold"] = 3000; app.World["myEmote"] = {"text": "좋아!", "t": 2.5}; app.World["oppEmote"] = {"text": "덤벼라!", "t": 2.0}; app.World["skillTip"] = {"id": app.World["deck"][1], "t": 2.5}; return 20,
		func(): shot("hud"); return 5,
		# 2) 자동전투 탭
		func(): var a = app.UI["autoBattle"]; var c = ctr(app.UI["autoBattleBtn"]); tap(c.x, c.y); chk("autoBattle toggle", app.UI["autoBattle"] != a); tap(c.x, c.y); return 5,
		# 3) 이모트 탭 → 고르기 열림
		func(): var c = ctr(app.UI["emoteBtn"]); tap(c.x, c.y); chk("emote open", app.UI["emoteOpen"] == true); return 10,
		func(): shot("emote"); return 5,
		func(): var eb = app.UI["emoteBtn"]; tap(eb["x"] + eb["w"] - 52, eb["y"] + eb["h"] + 8 + 23); chk("emote pick", app.UI["emoteOpen"] == false and app.World["myEmote"] != null); return 5,
		# 4) 덱 스킬 탭 (조준 스킬이면 배너)
		func(): deck_test(); return 10,
		func(): shot("aim"); return 5,
		func(): tap(360, 60); chk("aim ignores top HUD", app.World.get("aimSkill") != null); tap(360, 600); chk("aim cast on map", app.World.get("aimSkill") == null); return 5,
		func(): var c = ctr(app.UI["emoteBtn"]); tap(c.x, c.y); app.UI["drawBanner"]["timer"] = 2.0; return 5,
		func(): shot("emote2"); var c = ctr(app.UI["emoteBtn"]); tap(c.x, c.y); return 5,
		# 5) 영웅 출전 버튼 (대기 중 → 안내 배너)
		func(): var p = app.heroBtnPos(); app.UI["drawBanner"]["timer"] = 0; tap(p[0], p[1]); chk("hero btn banner", app.UI["drawBanner"]["timer"] > 0); return 10,
		func(): shot("herobanner"); app.UI["drawBanner"]["timer"] = 0; return 5,
		# 6) 건설 버튼 → 카드 모달
		func(): var c = ctr(app.UI["drawBtn"]); tap(c.x, c.y); chk("build opens modal", app.UI["choiceModalOpen"] == true); return 20,
		func(): shot("cards"); return 5,
		func(): var r = app.getChoiceModalButtons(true); var c = ctr(r[1]); var g = app.World["blueGold"]; tap(c.x, c.y); chk("reroll", app.World["blueGold"] == g - 30); return 10,
		func(): var r = app.getChoiceModalButtons(true); var c = ctr(r[0]); tap(c.x, c.y); chk("close modal", app.UI["choiceModalOpen"] == false); return 10,
		func(): var c = ctr(app.UI["drawBtn"]); tap(c.x, c.y); return 10,
		func(): var r = app.getCardRect(1); var nb = app.countBuildings("blue"); var g = app.World["blueGold"]; tap(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0); print("[AT] card pick gold ", g, "->", app.World["blueGold"], " bld ", nb, "->", app.countBuildings("blue")); chk("card pick", app.UI["choiceModalOpen"] == false or app.UI["elementModalOpen"] == true); return 20,
		# 7) 속성 모달
		func(): app.UI["choiceModalOpen"] = false; app.UI["elementModalOpen"] = true; return 10,
		func(): shot("element"); return 5,
		func(): var r = app.getChoiceModalButtons(false); var c = ctr(r[0]); tap(c.x, c.y); chk("element close", app.UI["elementModalOpen"] == false); return 10,
		# 8) 일시정지 → 항복 확인
		func(): var c = ctr(app.UI["pauseBtn"]); tap(c.x, c.y); chk("pause", app.World["paused"] == true); return 10,
		func(): shot("pause"); return 5,
		func(): var c = ctr(app.UI["pauseResumeBtn"]); tap(c.x, c.y); chk("resume", app.World["paused"] == false); return 10,
		func(): var c = ctr(app.UI["pauseBtn"]); tap(c.x, c.y); return 10,
		func(): var c = ctr(app.UI["pauseQuitBtn"]); tap(c.x, c.y); chk("surrender open", app.UI["surrenderConfirmOpen"] == true); return 10,
		func(): shot("surrender"); return 5,
		func(): var r = app.getSurrenderChoiceRects(); tap(r[8] + r[10] / 2.0, r[9] + r[11] / 2.0); chk("surrender no", app.UI["surrenderConfirmOpen"] == false); return 10,
		# 9) 영웅 외침 배너 + 안내 배너
		func(): app.UI["drawBanner"]["text"] = "골드가 부족합니다! (1000/2000G) — 카드는 유지됩니다."; app.UI["drawBanner"]["timer"] = 3.0; app.UI["drawBanner"]["color"] = {1: 1, 2: 0.45, 3: 0.45}; app.World["heroShouts"] = {1: {"team": "blue", "heroId": app.Account["selectedHeroId"], "text": "모두 나를 따르라! 돌격이다!", "t": 2.0, "dur": 2.5}, 2: {"team": "red", "heroId": app.Account["selectedHeroId"], "text": "어림없다!", "t": 2.0, "dur": 2.5}}; return 3,
		func(): shot("shout"); return 5,
		# 9b) 영웅 출전 가능 + 튜토리얼 (건설 · 카드 · 스킬 칸)
		func(): app.UI["drawBanner"]["timer"] = 0; app.World["heroShouts"] = {}; app.blueState["heroReady"] = true; app.Account["tutDone"] = false; app.Account["tutStep"] = 3; return 10,
		func(): shot("tut3"); return 5,
		func(): var c = ctr(app.UI["drawBtn"]); tap(c.x, c.y); return 10,
		func(): print("[AT] tutStep ", app.Account["tutStep"]); shot("tut4"); return 5,
		func(): app.UI["choiceModalOpen"] = false; app.Account["tutStep"] = 6; return 10,
		func(): shot("tut6"); return 5,
		func(): app.Account["tutStep"] = 7; return 10,
		func(): shot("tut7"); return 5,
		func(): var p = app.heroBtnPos(); app.Account["tutDone"] = true; tap(p[0], p[1]); chk("hero summon tap", ClashMode.on or app.blueState["kingUsed"] == true or app.blueState["heroReady"] == false); return 30,
		func(): shot("herosummoned"); return 5,
		# 10) 결과 화면
		func(): app.UI["autoBattle"] = true; app.beginMatchEnd("BLUE"); return 400,
		func(): print("[AT] phase ", app.World["gamePhase"]); shot("result"); return 60,
		func(): var b = LobbyUI.RES_CLAIM; tap(b["x"] + b["w"] / 2.0, b["y"] + b["h"] / 2.0); return 90,
		func(): shot("result2"); return 5,
		func(): var b = LobbyUI.RES_CONT; tap(b["x"] + b["w"] / 2.0, b["y"] + b["h"] / 2.0); return 30,
		func(): chk("result continue -> title", app.World["gamePhase"] == "title"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
