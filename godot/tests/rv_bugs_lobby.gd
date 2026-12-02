extends Node
## rv_bugs: 로비 예외 상황 (상점 연타 · 연출 중 입력 · 빈 가방 · 마지막 페이지 · 튜토리얼 재시작 · 계정 삭제)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_bugs/lobby_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func A():
	return app.Account
func invn() -> int:
	return L.length(A()["inventory"])
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		# 1) 골드 0 · 보석 0에서 같은 프레임에 구매 연타
		func():
			A()["gold"] = 0; A()["gems"] = 0
			var pc0 = A().get("pendingChests"); var n0 = invn()
			var oks = []
			for i in range(1, 5):
				for k in range(3):
					oks.append(MetaSys.buyShopItem(A(), MetaSys.SHOP_CHEST_ITEMS[i], HeroInv))
			print("[AT] poor-buy oks=", oks, " gold=", A()["gold"], " gems=", A()["gems"], " pending ", pc0, "->", A().get("pendingChests"), " inv ", n0, "->", invn(), " reveal=", MetaSys.reveal != null)
			return 3,
		# 2) 상자가 이미 2개 있는 상태에서 상점 상자 구매 → 개수 · 연출 부적 = 새 부적?
		func():
			MetaSys.open("shop", A()); MetaSys.shopTab = "chest"
			A()["pendingChests"] = 2
			var n0 = invn()
			var ok = MetaSys.buyShopItem(A(), MetaSys.SHOP_CHEST_ITEMS[1], HeroInv)
			var last = A()["inventory"][invn()]
			var rv = MetaSys.reveal
			var ritem = rv["rewards"][5].get("item") if rv else null
			print("[AT] chest-buy ok=", ok, " pending(2->)", A()["pendingChests"], " inv ", n0, "->", invn(), " revealItemIsLast=", (ritem != null and ritem.get("uid") == last.get("uid")))
			return 5,
		# 3) 연출 중 하단 내비(퀘스트) 누르기
		func():
			vclick(360 - 144, 1220)
			print("[AT] nav-during-reveal screen=", MetaSys.activeScreen, " reveal=", MetaSys.reveal != null)
			return 5,
		# 4) 연출 중 ESC → 화면이 닫히는지, 연출이 남는지, 그 상태에서 Enter
		func():
			app.love_keypressed("escape")
			print("[AT] esc-during-reveal screen=", MetaSys.activeScreen, " reveal=", MetaSys.reveal != null)
			app.love_keypressed("return")
			print("[AT] enter-after-esc matching=", app.UI.get("matching") != null, " reveal=", MetaSys.reveal != null)
			return 10,
		func(): shot("esc_enter"); return 2,
		func():
			app.UI["matching"] = null; MetaSys.reveal = null
			return 5,
		# 5) 빈 가방에서 합성 · 강화 · 판매 (선택 인덱스가 남아 있는 경우)
		func():
			HeroInv.openScreen("hero", A())
			var saveInv = A()["inventory"]
			A()["inventory"] = {}
			HeroInv.selectedBagIndex = 1
			var g0 = A()["gold"]
			var r1 = HeroInv.synthSelected(A()); var r2 = HeroInv.upgradeSelectedItem(A()); var r3 = HeroInv.sellSelectedBagItem(A())
			print("[AT] empty-bag synth=", r1, " up=", r2, " sell=", r3, " goldDelta=", A()["gold"] - g0)
			vclick(360, 1080); vclick(587, 1080); vclick(666, 1080)
			A()["inventory"] = saveInv
			HeroInv.selectedBagIndex = null
			return 5,
		func(): shot("hero_restored"); return 2,
		# 6) 마지막 페이지 판매 뒤 같은 칸 클릭
		func():
			var inv = {}
			for i in range(1, 7):
				inv[i] = HeroInv.createItem("t_atk", "common", i)
			A()["inventory"] = inv
			HeroInv.bagSort = "rarity"
			HeroInv.bagPage = 2
			return 3,
		func(): shot("bag_p2"); return 2,
		func():
			# 2쪽 첫 칸 선택 → 판매
			var before = invn()
			print("[AT] page2 before sel=", HeroInv.selectedBagIndex, " page=", HeroInv.bagPage, " inv=", before)
			return 1,
		func():
			# bagCellRect(0) 위치는 그리기에서 찾음: 가운데를 누름
			var r = HeroInv.call("bagCellRect", 0) if HeroInv.has_method("bagCellRect") else null
			print("[AT] cell0 rect=", r)
			if r != null:
				vclick(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)
			print("[AT] selected after click=", HeroInv.selectedBagIndex)
			var g0 = A()["gold"]
			vclick(666, 1080)
			print("[AT] sold inv=", invn(), " goldDelta=", A()["gold"] - g0, " sel=", HeroInv.selectedBagIndex, " page=", HeroInv.bagPage)
			return 3,
		func():
			print("[AT] page after draw=", HeroInv.bagPage)
			var r = HeroInv.call("bagCellRect", 0)
			vclick(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)
			print("[AT] click page-clamped cell0 sel=", HeroInv.selectedBagIndex)
			return 3,
		func(): shot("bag_after_sell"); return 2,
		# 7) 합성 재료로 장착 부적이 쓰이는지: 같은 부적 3개 중 1개 장착
		func():
			var inv = {}
			for i in range(1, 4):
				inv[i] = HeroInv.createItem("t_hp", "rare", 1)
			A()["inventory"] = inv
			A()["equipped"] = {}
			HeroInv.equipFromBag(A(), 1)
			HeroInv.selectedBagIndex = 1
			print("[AT] synth-with-equipped canSynth=", HeroInv.canSynth(A(), 1), " inv=", invn())
			# 같은 등급 3개 + 1개 장착 → 합성 뒤 인덱스
			inv = A()["inventory"]
			inv[3] = HeroInv.createItem("t_hp", "rare", 7)
			inv[4] = HeroInv.createItem("t_crit", "common", 1)
			HeroInv.selectedBagIndex = 4
			var ok = HeroInv.synthSelected(A())
			HeroInv.selectedBagIndex = 1
			ok = HeroInv.synthSelected(A())
			var sel = A()["inventory"].get(HeroInv.selectedBagIndex)
			print("[AT] synth ok=", ok, " inv=", invn(), " sel=", sel.get("rarity") if sel else null, " lv=", sel.get("level") if sel else null, " equipped1=", A()["equipped"].get("talisman1") != null)
			return 3,
		# 8) 강화 +10 · 깨짐
		func():
			var it = HeroInv.createItem("t_atk", "common", 10)
			A()["inventory"] = {1: it}
			HeroInv.selectedBagIndex = 1; HeroInv.selectedSlotKey = null
			var g0 = A()["gold"]
			var ok = HeroInv.upgradeSelectedItem(A())
			print("[AT] up+10 ok=", ok, " lv=", it["level"], " goldDelta=", A()["gold"] - g0)
			it["level"] = 5
			var breaks = 0
			for k in range(200):
				it["level"] = 5
				A()["gold"] = 100000
				if not HeroInv.upgradeSelectedItem(A()): breaks += 1
			print("[AT] up5 200 tries breaks=", breaks)
			HeroInv.closeScreen()
			return 3,
		# 9) 매칭 중 튜토리얼 재시작
		func():
			A()["tutDone"] = true
			vclick(360, 990)
			print("[AT] matching=", app.UI.get("matching") != null)
			app.Tut_restart()
			return 2,
		func():
			print("[AT] after Tut.restart during matching tutDone=", A().get("tutDone"), " tutStep=", A().get("tutStep"))
			app.UI["matching"] = null
			return 5,
		# 10) 계정 삭제 3단계
		func():
			A()["tutDone"] = true
			LobbyUI.openProfile("settings")
			var P = LobbyUI.PP
			for k in range(3): vclick(P["x"] + 30, P["y"] + 740)
			print("[AT] popup after del=", LobbyUI.popup)
			return 5,
		func():
			print("[AT] after-delete gold=", A().get("gold"), " gems=", A().get("gems"), " inv=", invn() if A().get("inventory") != null else -1, " tutDone=", A().get("tutDone"), " tutStep=", A().get("tutStep"), " tutVer=", A().get("tutVer"), " tutSeen=", A().get("tutSeen"), " vibrate=", A().get("vibrateOn"), " pending=", A().get("pendingChests"), " uuid=", A().get("uuid"), " nick=", A().get("nickname"), " pets=", A().get("pets"), " vp=", A().get("vp"), " level=", A().get("level"))
			return 5,
		func(): shot("after_delete"); return 2,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
