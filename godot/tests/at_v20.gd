extends Node
## v0.20 자동 테스트: 인트로 · 부적 가방(아이콘/정렬) · 군대 스킬 10개 · 펫 동행 · 건물 배치 · 영웅 등장 버튼 · 효과음
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g20_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _ready() -> void:
	var pid = OS.get_environment("RB_PET")
	if pid == "": pid = "owl"
	var plv = int(OS.get_environment("RB_PETLV")) if OS.get_environment("RB_PETLV") != "" else 5
	seq = [
		func():
			LobbyUI.skipSplash(); app.Account["heroLevel"] = 12
			app.Account["pets"] = {pid: {"owned": true, "level": plv}}; app.Account["equippedPetId"] = pid; app.Account["petsV18"] = true
			var inv = app.Account["inventory"]
			var ks = ["t_atk", "t_crit", "t_gold", "t_tower", "t_all"]
			var i = 0
			for r in ["common", "rare", "epic", "unique", "mythic"]:
				inv[inv.size() + 1] = HeroInv.createItem(ks[i], r, 3); i += 1
			inv[inv.size() + 1] = HeroInv.createItem("t_pet", "mythic", 5)
			return 12,
		func():
			var inv = app.Account["inventory"]
			for lv in [2, 4, 3]:
				inv[inv.size() + 1] = HeroInv.createItem("t_hp", "rare", lv)
			HeroInv.selectedBagIndex = inv.size()
			var n0 = inv.size()
			var ok = HeroInv.synthSelected(app.Account)
			var ni = inv[inv.size()]
			print("[AT] synth ok=", ok, " bag ", n0, "->", inv.size(), " new=", ni["rarity"], " lv=", ni["level"], " synth=", ni.get("synth"), " val=", HeroInv.getItemStatValue(ni))
			app.Account["gold"] = 999999
			var t = HeroInv.createItem("t_atk", "epic", 5)
			inv[inv.size() + 1] = t
			HeroInv.selectedBagIndex = inv.size()
			var fails = 0
			for k in 40:
				if not HeroInv.upgradeSelectedItem(app.Account) and t["level"] < 10: fails += 1
			print("[AT] enhance final lv=", t["level"], " fails=", fails, " breakAt5=", HeroInv.breakChance({"level": 5}))
			return 3,
		func(): shot("intro"); vclick(360, 1235); return 8,
		func(): vclick(80, 885); return 4,
		func(): shot("hero_bag"); vclick(450, 812); return 6,
		func(): shot("hero_bag_kind"); vclick(360, 1235); return 8,
		func(): vclick(216, 1235); return 8,
		func(): app.Account["unitProgress"]["Knight"] = {"level": 9, "cards": 0}; ArmyUI.openDetail("Knight"); return 14,
		func(): shot("army_detail"); ArmyUI.detail = null; vclick(216, 1235); return 8,
		func():
			print("[AT] petBonus=", MetaSys.getPetBonuses(app.Account), " boost=", app.Account.get("petBoostCache"))
			print("[AT] sfx loaded arrow/hero/pet/win=", SFX.sources.has("arrow"), SFX.sources.has("hero"), SFX.sources.has("pet"), SFX.sources.has("win"))
			print("[AT] meta=", MetaSys.isOpen(), " hero=", HeroInv.isOpen(), " army=", ArmyUI.isOpen() if ArmyUI.has_method("isOpen") else "?"); shot("intro2"); vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 90,
		func():
			print("[AT] phase=", app.World["gamePhase"], " map=", app.World.get("mapInfo", {}).get("id"), " def=", app.World["blueDefenseSpot"], " petVis=", app.World.get("petVis") != null)
			return 120,
		func():
			shot("battle_pet")
			var pv = app.World.get("petVis")
			if pv: print("[AT] petVis id=", pv["id"], " lv=", pv["lv"], " pos=", pv["x"], ",", pv["y"], " l10=", pv["l10"])
			app.World["blueGold"] = 9000
			for id in ["build_defense_tower", "build_barracks", "build_archery", "build_mage_tower", "build_griffin_nest", "build_barracks"]:
				print("[AT] build ", id, " -> ", app.applyChoice("blue", {"id": id}))
			for s in app.World["blueSlots"].values(): print("[AT] slot ", s["x"], ",", s["y"], " = ", s.get("building"))
			return 40,
		func():
			print("[AT] heroReady=", app.blueState["heroReady"])
			shot("hero_btn")
			var p = app.heroBtnPos.call()
			print("[AT] heroBtn at ", p)
			return 3,
		func():
			var p = app.heroBtnPos.call()
			app.love_mousepressed(p[0], p[1], 1); app.love_mousereleased(p[0], p[1], 1)
			return 60,
		func():
			var kings = 0
			for u in app.World["units"].values():
				if u["team"] == "blue" and u["type"] == "King": kings += 1
			print("[AT] blue king count=", kings, " heroUsed=", app.blueState.get("heroUsed"))
			shot("hero_summoned")
			return 600,
		func():
			shot("battle_late")
			var lanes = {}
			for u in app.World["units"].values():
				lanes[str(u["team"]) + str(u["lane"])] = lanes.get(str(u["team"]) + str(u["lane"]), 0) + 1
			print("[AT] lanes=", lanes, " blueHp=", app.World["blueBaseHp"], " redHp=", app.World["redBaseHp"])
			get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
