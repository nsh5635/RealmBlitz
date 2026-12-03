extends Node
## v0.24.0 (B) 영웅 메뉴 ◀ ▶ 영웅 바꾸기 · 대장간 탭 (부적 강화 성공/실패 · 부적 합성 · 펫 조각 승급) · 망치질 연출
var app
var step := 0
var wait := 0
var seq := []
var g0 := 0
var itA = null
var itB = null
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g240_B_%s.png" % n)
	print("[AT] shot ", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func A():
	return app.Account
func ok(cond: bool, msg: String) -> void:
	print("[AT] ", "PASS " if cond else "FAIL ", msg)
func anim_t(t: float) -> void:
	if HeroInv.forgeAnim != null:
		HeroInv.forgeAnim["t"] = t
func setup() -> void:
	LobbyUI.skipSplash()
	var a = A()
	HeroInv.init_(a)
	MetaSys.init_(a)
	a["gold"] = 50000
	a["ownedHeroes"] = {"human": true, "leo": true, "ella": true, "sera": true}
	a["selectedHeroId"] = "human"
	itA = HeroInv.createItem("t_atk", "rare", 6)
	a["equipped"]["talisman1"] = itA
	var inv := {}
	inv[1] = HeroInv.createItem("t_hp", "common", 2)
	inv[2] = HeroInv.createItem("t_hp", "common", 4)
	inv[3] = HeroInv.createItem("t_hp", "common", 1)
	inv[4] = HeroInv.createItem("t_crit", "epic", 3)
	inv[5] = HeroInv.createItem("t_mage", "unique", 9)
	inv[6] = HeroInv.createItem("t_gold", "mythic", 10)
	a["inventory"] = inv
	itB = inv[1]
	# 예전 저장처럼 star · shards 없는 펫 (마이그레이션 확인)
	a["pets"] = {"mole": {"owned": true, "level": 4}, "puppy": {"owned": true, "level": 2}, "fox": {"owned": true, "level": 1}}
	a["petsV18"] = true
	a.erase("petsV24")
	a["equippedPetId"] = "mole"
	MetaSys.migratePets(a)
	ok(a["pets"]["mole"]["star"] == 1 and a["pets"]["mole"]["shards"] == 0, "migration star=1 shards=0")
	a["pets"]["mole"]["shards"] = 5
	a["pets"]["puppy"]["star"] = 3
	a["pets"]["puppy"]["shards"] = 1
func _ready() -> void:
	seq = [
		func(): setup(); return 10,
		func(): vclick(360, 1235); return 8,
		func(): vclick(100, 135); return 8,
		func(): shot("01_hero"); vclick(217, 304); return 6,
		func(): ok(A()["selectedHeroId"] == "leo", "right arrow -> leo (got %s)" % A()["selectedHeroId"]); shot("02_hero_next"); vclick(51, 304); vclick(51, 304); return 6,
		func(): ok(A()["selectedHeroId"] == "sera", "left x2 wraps -> sera (got %s)" % A()["selectedHeroId"]); shot("03_hero_wrap"); HeroInv.selectedBagIndex = 1; return 6,
		func(): shot("04_hero_bagsel"); vclick(619, 135); return 8,
		func(): shot("05_forge_empty"); vclick(16 + 65, 322 + 75); return 6,
		# 강화 성공 (+6 → +7, 깨짐 22% 단계를 강제로 성공)
		func(): shot("06_forge_sel"); HeroInv.forceRoll = "success"; g0 = int(A()["gold"]); vclick(190, 1064); return 2,
		func(): anim_t(0.20); return 1,
		func(): shot("07_enh_hit1"); return 1,
		func():
			var g1 = int(A()["gold"])
			vclick(190, 1064)   # 연출 중 다시 눌러도 돈이 나가지 않아야 함 (건너뛰기만)
			HeroInv.forgeEnhance(A(), itA)
			ok(int(A()["gold"]) == g1, "input blocked during anim (gold %d == %d)" % [int(A()["gold"]), g1])
			ok(itA["level"] == 7, "enhance success level 7 (got %s)" % itA["level"])
			anim_t(0.47); return 1,
		func(): shot("08_enh_hit2"); anim_t(1.05); return 1,
		func(): shot("09_enh_success"); HeroInv.forgeAnim = null; return 4,
		# 강화 실패 (+7 → +6)
		func(): HeroInv.forceRoll = "fail"; vclick(190, 1064); return 2,
		func(): anim_t(0.75); return 1,
		func(): shot("10_fail_hit3"); anim_t(1.0); return 1,
		func(): shot("11_enh_fail"); ok(itA["level"] == 6, "enhance fail drops to 6 (got %s)" % itA["level"]); anim_t(1.2); return 1,
		func(): shot("12_enh_fail_smoke"); return 1,
		func(): vclick(360, 640); vclick(360, 640); return 4,
		func(): ok(HeroInv.forgeAnim == null, "tap skip+close"); HeroInv.forceRoll = null; HeroInv.forgeSel = itB; return 4,
		# 합성 (일반 체력 부적 3개 → 레어)
		func(): shot("13_fuse_sel"); g0 = L.length(A()["inventory"]); vclick(530, 1064); return 2,
		func(): anim_t(0.5); return 1,
		func(): shot("14_fuse_hit"); anim_t(1.1); return 1,
		func():
			ok(L.length(A()["inventory"]) == g0 - 2, "fusion consumes 3 -> 1 (inv %d -> %d)" % [g0, L.length(A()["inventory"])])
			var ns = HeroInv.forgeSel
			ok(ns != null and ns["rarity"] == "rare" and ns["level"] == 4, "fused rare +4")
			shot("15_fuse_success"); return 1,
		func(): HeroInv.forgeAnim = null; return 6,
		func(): shot("16_fuse_after"); vclick(531, 222); return 6,
		# 펫 조각 승급 (두더지 ★1 → ★2 성공, ★2 → ★3 실패)
		func(): HeroInv.forgePetSel = "mole"; return 4,
		func(): shot("17_pet"); MetaSys.forceRoll = "success"; vclick(360, 1064); return 2,
		func(): anim_t(0.2); return 1,
		func(): shot("18_pet_hit"); anim_t(1.1); return 1,
		func(): shot("19_pet_success"); var m = A()["pets"]["mole"]; ok(m["star"] == 2 and m["shards"] == 3, "pet star 2 shards 3 (got %s/%s)" % [m["star"], m["shards"]]); return 1,
		func(): HeroInv.forgeAnim = null; MetaSys.forceRoll = "fail"; return 4,
		func(): shot("20_pet_star2"); vclick(360, 1064); return 2,
		func(): anim_t(1.15); return 1,
		func(): var m = A()["pets"]["mole"]; ok(m["star"] == 2 and m["shards"] == 2, "pet fail keeps star, loses 1 shard (got %s/%s)" % [m["star"], m["shards"]]); shot("21_pet_fail"); return 1,
		func(): HeroInv.forgeAnim = null; MetaSys.forceRoll = null; HeroInv.forgePetSel = "puppy"; return 4,
		func(): shot("22_pet_puppy"); HeroInv.forgePetSel = "owl"; return 4,
		func(): shot("23_pet_notowned"); A()["equippedPetId"] = "puppy"; print("[AT] petBonus puppy star3 = ", MetaSys.getPetBonuses(A())); vclick(272, 135); return 6,
		func(): shot("24_pettab"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
