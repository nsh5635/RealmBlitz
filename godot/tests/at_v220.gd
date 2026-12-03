extends Node
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g220_" + OS.get_environment("RB_HERO") + "_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func kings() -> void:
	for u in app.World["units"].values():
		if u["type"] == "King":
			print("[AT] king team=", u["team"], " art=", u.get("artKind"), " aura=", u.get("heroAura"), " hp=", u["hp"])
		if u.get("isSummon"):
			print("[AT] summon team=", u["team"], " art=", u.get("artKind"), " hp=", u["hp"], " x=", u["x"], " y=", u["y"])
func mv() -> void:
	var i := 0
	var fx = app.World.get("summonFx")
	if fx == null:
		fx = {}
		app.World["summonFx"] = fx
	fx[fx.size() + 1] = {"x": 640.0, "y": 420.0, "r": 78, "t": 0.5, "dur": 1.7}
	fx[fx.size() + 1] = {"x": 500.0, "y": 420.0, "r": 34, "t": 0.4, "dur": 1.2}
	for u in app.World["units"].values():
		if u.get("isSummon"):
			u["x"] = 500.0 + i * 60; u["y"] = 560.0; u["speed"] = 0.0; u["hp"] = 999; i += 1
# v0.23.3 검사: 영웅이 전장에 나오기 전 해골 소환 금지 · 영웅 자동 시전 · 외침 배너 · 모르그 사망 시 해골 소멸
var kingSeen := {"blue": false, "red": false}
var castSeen := {"blue": false, "red": false}
var shoutShot := 0
var badSummon := 0
var soulAlive := {"blue": false, "red": false}
var soulCheck := {"blue": -1, "red": -1}
var killDone := false
var castShotIn := -1
func count_summons(team: String) -> int:
	var n := 0
	for u in app.World["units"].values():
		if u.get("isSummon") and u["team"] == team and u["hp"] > 0: n += 1
	return n
func watch() -> void:
	for u in app.World["units"].values():
		if u["type"] == "King" and u["hp"] > 0:
			kingSeen[u["team"]] = true
			if u.get("castAnimT", 0) > 0 and not castSeen[u["team"]]:
				castSeen[u["team"]] = true
				if u["team"] == "blue": castShotIn = 12
				print("[AT] king cast team=", u["team"], " shout=", u.get("shoutText"), " castAnimT=", u.get("castAnimT"))
	if OS.get_environment("RB_KILL") == "1" and not killDone and count_summons("blue") > 0:
		for u in app.World["units"].values():
			if u["type"] == "King" and u["hp"] > 0 and u.get("heroAura") == "soul" and u["team"] == "blue":
				killDone = true
				print("[AT] RB_KILL: killing blue soul king, summons before=", count_summons("blue"))
				u["hp"] = 0
	var soulNow := {"blue": false, "red": false}
	for u in app.World["units"].values():
		if u["type"] == "King" and u["hp"] > 0 and u.get("heroAura") == "soul": soulNow[u["team"]] = true
	for t in ["blue", "red"]:
		if soulAlive[t] and not soulNow[t]:
			soulCheck[t] = 2
			print("[AT] soul king gone team=", t, " summons now=", count_summons(t))
		elif soulCheck[t] > 0:
			soulCheck[t] -= 1
			if soulCheck[t] == 0: print("[AT] soul king gone +2f team=", t, " summons=", count_summons(t))
		soulAlive[t] = soulNow[t]
	for t in ["blue", "red"]:
		if not kingSeen[t] and count_summons(t) > 0 and badSummon < 3:
			badSummon += 1
			print("[AT] BAD summon before king team=", t)
	if castShotIn > 0:
		castShotIn -= 1
		if castShotIn == 0: shot("bluecast")
	var hs = app.World.get("heroShouts")
	if hs != null and hs.size() > 0 and shoutShot < 2 and hs.values()[0]["t"] < 1.5:
		shoutShot += 1
		print("[AT] shout banner ", hs.values()[0]["text"])
		shot("shout%d" % shoutShot)
func kill_soul_kings() -> void:
	for u in app.World["units"].values():
		if u["type"] == "King" and u.get("heroAura") == "soul":
			print("[AT] killing soul king team=", u["team"], " summons before=", count_summons(u["team"]))
			u["hp"] = 0
func report() -> void:
	print("[AT] summons after: blue=", count_summons("blue"), " red=", count_summons("red"), " kingSeen=", kingSeen, " castSeen=", castSeen, " badSummon=", badSummon)
	print("[AT] deck=", app.World["deck"], " acctDeck=", app.Account["skillDeck"])
func _ready() -> void:
	var hero := OS.get_environment("RB_HERO")
	if hero == "": hero = "leo"
	var redh := OS.get_environment("RB_RED")
	if redh == "": redh = "grom"
	seq = [
		func(): LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["stats"]["wins"] = 100; HeroRoster.refreshUnlocks(app.Account); return 10,
		func(): MetaSys.open("shop", app.Account); MetaSys.shopTab = "hero_shop"; return 8,
		func(): shot("shop"); print("[AT] owned=", app.Account["ownedHeroes"]); MetaSys.buyOrSelectHero(app.Account, hero); return 10,
		func(): shot("shop_sel"); MetaSys.reveal = null; MetaSys.close(); HeroInv.openScreen("hero", app.Account); return 10,
		func(): shot("herotab"); HeroInv.closeScreen(); app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func(): app.World["redHeroId"] = redh; app.UI["autoBattle"] = true; app.World["blueGold"] = 2000; app.World["redGold"] = 2000; app.World["gameTimer"] = 179.0; return 240,
		func(): shot("b1"); kings(); return 90,
		func(): shot("b2"); kings(); return 90,
		func(): mv(); return 2,
		func(): shot("b3"); kings(); return 120,
		func(): shot("b4"); kings(); kill_soul_kings(); return 5,
		func(): report(); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if app != null and app.World.get("units") != null and (app.World.get("gamePhase") == "battle" or app.World.get("gamePhase") == "prep"):
		watch()
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
