extends Node
## v0.24.0 C: 영웅 전용 유닛 12종 — 보유(영웅 해금 · 예전 저장 소급) · 출전 칸 · 카드/상세 · 영웅 연계 · 적 AI · 전투 스폰
var app
var step := 0
var wait := 0
var seq := []
var seen := {}
const EX := ["u_lionshield", "u_lionhalberd", "u_frostmage", "u_frosthawk", "u_paladin", "u_angel",
	"u_orcaxe", "u_wolfrider", "u_elflongbow", "u_elfdruid", "u_skelknight", "u_wraith"]
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g240_C_%s.png" % n)
	print("[AT] shot ", n)
func deck() -> void:
	print("[AT] deck=", app.Account["armyDeck"], " count=", ArmyUI.deployedCount(app.Account))
func owned(tag: String) -> void:
	var s := ""
	var n := 0
	for id in EX:
		var o = ArmyUI.isOwned(app.Account, id)
		if o: n += 1
		s += "%s=%s " % [id, o]
	print("[AT] owned(", tag, ") n=", n, " ", s)
func enemy() -> void:
	for h in ["leo", "ella", "sera", "grom", "sylva", "morg"]:
		var cnt := {}
		for i in 40:
			var st := {}
			ArmyUI.applyRandomDeck(st, 6, false, h)
			for k in ["warriorClass", "lancerClass", "griffinClass", "archerClass", "mageClass"]:
				var v = st[k]
				if str(v).begins_with("u_"):
					var key = str(v) + ("" if (k == "warriorClass" or k == "archerClass" or st["allow"].get(k.replace("Class", ""), false)) else "(LINE_OFF!)")
					cnt[key] = cnt.get(key, 0) + 1
		var st2 := {}
		ArmyUI.applyRandomDeck(st2, 6, true, h)
		print("[AT] enemy hero=", h, " ex picks/40=", cnt, " noPromo warrior=", st2["warriorClass"], " mage=", st2["mageClass"])
func clear_units() -> void:
	for u in app.World["units"].values():
		if u["type"] != "King": u["hp"] = 0
# 전투 한가운데에 양쪽 유닛을 직접 세움 (blue: 3명 영웅 전용 + 일반 / red: 나머지)
func arena(blueIds: Array, redIds: Array) -> void:
	app.World["spawnEnabled"] = false
	for u in app.World["units"].values():
		u["hp"] = 0
	var bx := 600.0
	var rx := 690.0
	var ys := [230.0, 300.0, 370.0, 440.0, 510.0, 580.0]
	var i := 0
	for id in blueIds + ["Knight", "Archer"]:
		var spec = HeroRoster.getUnitSpec("human", id)
		var back = 0.0 if spec["range"] < 90 else -110.0
		app.spawnUnit("blue", id, bx + back, ys[i % 6], null)
		i += 1
	i = 0
	for id in redIds + ["Knight", "Archer"]:
		var spec = HeroRoster.getUnitSpec("human", id)
		var back = 0.0 if spec["range"] < 90 else 110.0
		app.spawnUnit("red", id, rx + back, ys[i % 6], null)
		i += 1
	for u in app.World["units"].values():
		if u["hp"] > 0:
			u["hp"] = 3000; u["maxHp"] = 3000
			print("[AT] spawned team=", u["team"], " type=", u["type"], " art=", u.get("artKind"), " atk=", u["atk"], " def=", u["def"], " range=", int(u["range"]), " area=", u["areaTargets"], " air=", u.get("isAir"), " syn=", u.get("synergy"), " charge=", u["chargeMult"], " ls=", u["lifesteal"], " stun=", u["stunChance"], " heal=", u.get("healPulse"), " proj=", u.get("projKind"))
func track() -> void:
	for u in app.World["units"].values():
		if u["hp"] > 0 and str(u["type"]).begins_with("u_"):
			var k = str(u["type"]) + "/" + str(u["team"])
			if not seen.has(k):
				seen[k] = true
				print("[AT] natural spawn ", k, " syn=", u.get("synergy"), " atk=", u["atk"])
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); owned("fresh"); deck(); return 10,
		# 예전 저장: 영웅 6명을 이미 보유 (따로 저장된 유닛 해금 정보 없음) → 소급 보유
		func(): app.Account["ownedHeroes"] = {"human": true, "leo": true, "ella": true, "sera": true, "grom": true, "sylva": true, "morg": true}; ArmyUI.init_(app.Account); owned("old save"); print("[AT] ownedUnits has ex=", app.Account["ownedUnits"].values().filter(func(x): return str(x).begins_with("u_")).size()); return 5,
		func(): app.Account["selectedHeroId"] = "leo"; ArmyUI.toggleDeploy(app.Account, "u_lionshield"); deck(); ArmyUI.toggleDeploy(app.Account, "u_lionhalberd"); deck(); ArmyUI.toggleDeploy(app.Account, "u_frostmage"); deck(); ArmyUI.toggleDeploy(app.Account, "u_elflongbow"); deck(); return 5,
		func(): ArmyUI.toggleDeploy(app.Account, "u_angel"); deck(); ArmyUI.toggleDeploy(app.Account, "Special1"); deck(); print("[AT] lionshield deployed=", ArmyUI.isDeployed(app.Account, "u_lionshield"), " synergy=", ArmyUI.hasSynergy(app.Account, "u_lionshield"), " wraith syn=", ArmyUI.hasSynergy(app.Account, "u_wraith")); return 5,
		func(): ArmyUI.openScreen("units", app.Account); return 10,
		func(): ArmyUI.scroll = 380.0; return 6,
		func(): shot("army_barracks1"); ArmyUI.scroll = 860.0; return 6,
		func(): shot("army_barracks2"); ArmyUI.scroll = 1700.0; return 6,
		func(): shot("army_archer_mage"); ArmyUI.scroll = 2500.0; return 6,
		func(): shot("army_griffin"); ArmyUI.openDetail("u_lionshield"); return 14,
		func(): shot("detail_lionshield"); ArmyUI.detail = null; ArmyUI.openDetail("u_wraith"); return 14,
		func(): shot("detail_wraith"); ArmyUI.detail = null; app.Account["ownedHeroes"]["morg"] = false; ArmyUI.init_(app.Account); owned("morg locked"); deck(); ArmyUI.openDetail("u_wraith"); return 14,
		func(): shot("detail_wraith_locked"); ArmyUI.detail = null; ArmyUI.scroll = 2500.0; return 6,
		func(): shot("army_griffin_locked"); app.Account["ownedHeroes"]["morg"] = true; ArmyUI.init_(app.Account); enemy(); ArmyUI.open = false; app.Account["tutMatchDone"] = true; app.Account["stats"]["wins"] = 40; app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 120,
		func(): force_red(); app.World["gameTimer"] = 280.0; arena(["u_lionshield", "u_lionhalberd", "u_frostmage", "u_frosthawk", "u_paladin", "u_angel"], ["u_orcaxe", "u_wolfrider", "u_elflongbow", "u_elfdruid", "u_skelknight", "u_wraith"]); return 50,
		func(): shot("arena1"); return 45,
		func(): shot("arena1b"); return 2,
		func(): arena(["u_orcaxe", "u_wolfrider", "u_elflongbow", "u_elfdruid", "u_skelknight", "u_wraith"], ["u_lionshield", "u_lionhalberd", "u_frostmage", "u_frosthawk", "u_paladin", "u_angel"]); return 50,
		func(): shot("arena2"); return 45,
		func(): shot("arena2b"); return 2,
		func(): return 1,
	]
	seq[seq.size() - 1] = func(): natural_start(); return 1
	# 자연 생산: 자동 전투 약 1200 프레임 동안 관찰 (양쪽 모두 건물에서 전용 유닛이 나오는지)
	for k in 40:
		seq.append(func(): track(); return 30)
	seq.append(func(): shot("natural"); track(); return 2)
	seq.append(func(): print("[AT] natural seen=", seen.keys()); get_tree().quit(); return 100)
func force_red() -> void:
	# 적 영웅이 기본 영웅이면 모르그로 바꾸고, 전용 유닛이 1종 이상 나오도록 적 덱을 다시 고름
	if app.World["redHeroId"] == "human": app.World["redHeroId"] = "morg"
	for i in 30:
		ArmyUI.applyRandomDeck(app.redState, 8, false, app.World["redHeroId"])
		if str(app.redState["warriorClass"]).begins_with("u_") or str(app.redState["griffinClass"]).begins_with("u_") or str(app.redState["lancerClass"]).begins_with("u_") or str(app.redState["mageClass"]).begins_with("u_") or str(app.redState["archerClass"]).begins_with("u_"):
			break
	app.redState["allow"]["griffin"] = true
	print("[AT] redHero=", app.World["redHeroId"], " blue classes w=", app.blueState["warriorClass"], " l=", app.blueState["lancerClass"], " a=", app.blueState["archerClass"], " m=", app.blueState["mageClass"], " g=", app.blueState["griffinClass"], " | red w=", app.redState["warriorClass"], " l=", app.redState["lancerClass"], " a=", app.redState["archerClass"], " m=", app.redState["mageClass"], " g=", app.redState["griffinClass"], " allow=", app.redState["allow"])
func natural_start() -> void:
	for u in app.World["units"].values(): u["hp"] = 0
	app.World["spawnEnabled"] = true
	app.UI["autoBattle"] = true; app.World["blueGold"] = 3000; app.World["redGold"] = 3000; app.World["gameTimer"] = 280.0
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
