extends Node
## ui_meta 검토: 펫 탭 · 보상 상자 탭 · 여는 연출
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_meta/pet_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func allPets(lv: int) -> void:
	var p = {}
	for id in ["mole", "boar", "owl", "fox", "turtle", "puppy"]:
		p[id] = {"owned": true, "level": lv}
	app.Account["pets"] = p
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["heroLevel"] = 1; app.Account["pets"] = {}; app.Account["equippedPetId"] = ""; app.Account["petsV18"] = true; return 10,
		func(): vclick(360, 1235); return 8,
		func(): vclick(360, 134); return 6,
		func(): shot("0_locked"); return 2,
		func(): app.Account["heroLevel"] = 12; HeroInv.petSel = "turtle"; return 5,
		func(): shot("1_unlocked_none"); return 2,
		func(): allPets(10); app.Account["equippedPetId"] = "puppy"; HeroInv.petSel = "puppy"; app.Account["petFood"] = 99999; return 5,
		func(): shot("2_all_lv10_puppy"); return 2,
		func(): HeroInv.petSel = "owl"; return 5,
		func(): shot("3_owl_lv10"); return 2,
		func(): allPets(9); app.Account["pets"]["mole"] = {"owned": false, "level": 0}; HeroInv.petSel = "turtle"; return 5,
		func(): shot("4_turtle_lv9"); return 2,
		func(): HeroInv.petSel = "mole"; return 5,
		func(): shot("5_mole_notowned"); return 2,
		# 보상 상자 탭
		func(): app.Account["pendingChests"] = 0; HeroInv.lastOpenedRewards = null; vclick(590, 134); return 6,
		func(): shot("6_chest_zero"); app.Account["pendingChests"] = 123; return 4,
		func(): shot("7_chest_many"); vclick(360, 445); return 220,
		func(): shot("8_reveal_chest_done"); vclick(360, 600); return 10,
		func(): shot("9_chest_after"); return 2,
		func():
			var acc = app.Account
			var rws = HeroInv.openOneChest(acc)
			var inv = acc["inventory"]
			var it = inv[inv.size()]
			it["kind"] = "t_range"; it["rarity"] = "mythic"; it["name"] = "독수리 깃털 귀걸이"
			rws[3]["title"] = "전사 (검사·광전사) +6장"; rws[4]["title"] = "하늘기사단장 +6장"
			rws[5]["title"] = "[신화] 독수리 깃털 귀걸이"
			rws[5]["desc"] = "독수리 깃털 귀걸이 · 원거리 사거리 +7.2%"; rws[5]["color"] = HeroInv.RARITY["mythic"]["color"]
			MetaSys.revealVictoryChest(acc, HeroInv, rws)
			return 220,
		func(): shot("10_reveal_mythic_chest"); vclick(360, 600); return 10,
		func(): shot("11_chest_tab_long"); return 2,
		func():
			var g = HeroInv.createItem("t_critdmg", "mythic", 1)
			MetaSys.startReveal("epicGear", "부적 소환 중...", {1: {"title": "[신화] 사자 송곳니 목걸이", "sub": "치명타 피해 +24% · 가방에 보관됨", "color": HeroInv.RARITY["mythic"]["color"], "item": g, "big": true}}, app.Account)
			return 40,
		func(): shot("12_summon_shaking"); return 130,
		func(): shot("13_summon_mythic"); vclick(360, 600); return 10,
		func():
			MetaSys.startReveal("petEgg", "알이 꿈틀꿈틀...", {1: {"title": "새 펫! 나홍준·나승준", "sub": "영웅 → 펫 탭에서 함께할 수 있어요", "color": [1.0, 0.8, 0.55], "big": true}}, app.Account)
			return 170,
		func(): shot("14_egg"); vclick(360, 600); return 10,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
