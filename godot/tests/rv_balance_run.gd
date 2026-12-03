extends Node
## rv_balance: 성장 단계별 자동 전투(양쪽 자동) 승패 측정
## RB_PROFILE = new | mid | max · RB_STRONG = 0 | 1 · RB_GAMES = 판수 · RB_SEED
var app
var step := 0
var wait := 0
var games := 0
var maxGames := 3
var results := []
var prof := "new"
var strong := false

func setProfile() -> void:
	var A = app.Account
	var accLv := 1; var heroLv := 1; var unitLv := 1
	var tal := []
	var pet := ""; var petLv := 1
	match prof:
		"new":
			pass
		"mid":
			accLv = 10; heroLv = 10; unitLv = 8
			tal = [["t_atk", "epic", 5], ["t_hp", "rare", 4]]
			pet = "boar"; petLv = 5
		"midpup":
			accLv = 10; heroLv = 10; unitLv = 8
			tal = [["t_atk", "epic", 5], ["t_hp", "rare", 4]]
			pet = "puppy"; petLv = 5
		"max":
			accLv = 30; heroLv = 30; unitLv = 20
			tal = [["t_atk", "mythic", 10], ["t_all", "mythic", 10], ["t_hp", "mythic", 10]]
			pet = "puppy"; petLv = 10
		"maxnopet":
			accLv = 30; heroLv = 30; unitLv = 20
			tal = [["t_atk", "mythic", 10], ["t_all", "mythic", 10], ["t_hp", "mythic", 10]]
		"maxmole":
			accLv = 30; heroLv = 30; unitLv = 20
			tal = [["t_atk", "mythic", 10], ["t_all", "mythic", 10], ["t_hp", "mythic", 10]]
			pet = "mole"; petLv = 10
	if OS.get_environment("RB_PROMO") == "1":
		A["promoted"] = {"Swordsman": true, "Horseman": true, "SkyKnight": true}
		A["armyDeck"]["warrior"] = "Swordsman"; A["armyDeck"]["lancer"] = "Horseman"; A["armyDeck"]["griffin"] = "SkyKnight"
	A["level"] = accLv; A["exp"] = 0
	A["heroLevel"] = heroLv
	HeroInv.init_(A)
	for k in A["unitProgress"].keys():
		A["unitProgress"][k]["level"] = unitLv
	if A["unitProgress"].has("King"): A["unitProgress"]["King"]["level"] = heroLv
	A["equipped"] = {}
	var i := 1
	for t in tal:
		var it = HeroInv.createItem(t[0], t[1], t[2])
		it["synth"] = (t[1] == "mythic")
		A["equipped"]["talisman%d" % i] = it
		i += 1
	if pet != "":
		A["pets"] = {pet: {"owned": true, "level": petLv}}
		A["equippedPetId"] = pet
		A["petsV18"] = true
	else:
		A["pets"] = {}
		A["equippedPetId"] = ""

func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	step += 1
	if step == 1:
		wait = 30; return
	if step == 2:
		prof = OS.get_environment("RB_PROFILE") if OS.get_environment("RB_PROFILE") != "" else "new"
		strong = OS.get_environment("RB_STRONG") == "1"
		if OS.get_environment("RB_GAMES") != "": maxGames = int(OS.get_environment("RB_GAMES"))
		var sd = OS.get_environment("RB_SEED")
		if sd != "": seed(int(sd))
		LobbyUI.skipSplash()
		setProfile()
		var hb = HeroInv.getHeroBonuses(app.Account)
		var pb = MetaSys.getPetBonuses(app.Account)
		if app.Account.get("stats") == null: app.Account["stats"] = {}
		app.Account["stats"]["wins"] = 50
		print("[AT] profile=", prof, " power=", snapped(app.playerPower(), 0.1), " hbAtk=", hb["armyAtkPct"], " hbHp=", hb["armyHpPct"], " hbDef=", hb["armyDef"], " petAtk=", pb["armyAtkPct"], " petMine=", pb["mineGold"], " deck=", app.Account.get("skillDeck"))
		wait = 5; return
	# 한 판
	setProfile()
	if OS.get_environment("RB_NEUTRAL") == "1":
		app.ENEMY_BOOST = {"hp": 1.0, "atk": 1.0, "def": 0, "unitLv": 0, "mineGold": 10, "startGold": 0, "baseHp": 1.0}
		app.RED_EXTRA_WORKERS = 0
	if OS.get_environment("RB_PROP") == "1":
		app.ENEMY_BOOST = {"hp": 1.0, "atk": 1.0, "def": 0, "unitLv": 0, "mineGold": 11, "startGold": 0, "baseHp": 1.05}
	var opp = app.pickOpponent(strong)
	if OS.get_environment("RB_TIER") != "": opp["tier"] = int(OS.get_environment("RB_TIER"))
	app.World["opponent"] = opp
	app.UI["matching"] = null
	if OS.get_environment("RB_HEROID") != "":
		app.Account["ownedHeroes"][OS.get_environment("RB_HEROID")] = true
		app.Account["selectedHeroId"] = OS.get_environment("RB_HEROID")
	app.resetGame("prep")
	if OS.get_environment("RB_REDHERO") != "": app.World["redHeroId"] = OS.get_environment("RB_REDHERO")
	app.UI["autoBattle"] = true
	var t := 0.0
	var phaseAtDeck = ""
	var redLv = -1; var blueKnight = ""; var redKnight = ""
	var heroT := {"blue": -1.0, "red": -1.0}
	var bHp300 = -1; var rHp300 = -1
	var deckCasts = 0
	var prevCd := {}
	var snaps := []
	while t < 1200.0:
		app.love_update(0.05)
		t += 0.05
		for k in app.World["deckCd"].keys():
			if app.World["deckCd"][k] > prevCd.get(k, 0.0) + 1.0: deckCasts += 1
			prevCd[k] = app.World["deckCd"][k]
		if int(t * 20) % 1200 == 0:
			snaps.append("t%d:%s bU%d rU%d bB%d rB%d bG%d rG%d" % [int(t), str(app.World["gamePhase"]).substr(0, 2), app.countUnits("blue"), app.countUnits("red"), app.countBuildings("blue"), app.countBuildings("red"), int(app.World["blueGold"]), int(app.World["redGold"])])
		if heroT["blue"] < 0 and app.blueState.get("kingUsed"): heroT["blue"] = t
		if heroT["red"] < 0 and app.redState.get("kingUsed"): heroT["red"] = t
		if blueKnight == "" or redKnight == "":
			for u in app.World["units"].values():
				if u["type"] == "Knight" and u["team"] == "blue" and blueKnight == "": blueKnight = "hp%d atk%d def%d" % [u["maxHp"], u["atk"], u["def"]]
				if u["type"] == "Knight" and u["team"] == "red" and redKnight == "": redKnight = "hp%d atk%d def%d" % [u["maxHp"], u["atk"], u["def"]]
		if bHp300 < 0 and app.World["gameTimer"] <= 0:
			bHp300 = int(app.World["blueBaseHp"]); rHp300 = int(app.World["redBaseHp"])
		var ph = app.World.get("gamePhase")
		if ph == "gameover" or ph == "title" or ph == "dying":
			break
	games += 1
	var w = app.World.get("winner")
	var bmax = app.World["baseHpMax"]["blue"]; var rmax = app.World["baseHpMax"]["red"]
	print("[BAL] prof=", prof, " strong=", strong, " tier=", opp["tier"], " map=", opp["mapIndex"], " game=", games, " winner=", w, " time=", snapped(t, 0.1),
		" blueHp=", int(app.World["blueBaseHp"]), "/", bmax, " redHp=", int(app.World["redBaseHp"]), "/", rmax,
		" at300 b/r=", bHp300, "/", rHp300, " heroT b/r=", snapped(heroT["blue"], 1), "/", snapped(heroT["red"], 1),
		" bK=", blueKnight, " rK=", redKnight, " deckCasts=", deckCasts, " bCls=", app.blueState["warriorClass"], "/", app.blueState["lancerClass"], " rCls=", app.redState["warriorClass"], "/", app.redState["lancerClass"])
	print("[SN] ", " | ".join(snaps))
	if games >= maxGames:
		get_tree().quit()
		return
	wait = 3
