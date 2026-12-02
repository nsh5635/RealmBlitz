extends Node
## ui_meta 검토: 영웅·부적 탭 극단 값
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_meta/hero_%s.png" % n)
	print("[AT] shot ", n, " size=", get_viewport().get_texture().get_image().get_size())
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func add(k, r, lv, synth := false) -> int:
	var inv = app.Account["inventory"]
	var it = HeroInv.createItem(k, r, lv)
	if synth: it["synth"] = true
	inv[inv.size() + 1] = it
	return inv.size()
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["heroLevel"] = 99; app.Account["heroCards"] = 12345; return 10,
		func(): vclick(360, 1235); return 10,
		func(): shot("0_default"); return 2,
		func():
			var eq = app.Account["equipped"]
			eq["talisman1"] = HeroInv.createItem("t_cd", "mythic", 10)
			eq["talisman2"] = HeroInv.createItem("t_critdmg", "mythic", 10)
			eq["talisman3"] = HeroInv.createItem("t_bldhp", "unique", 9)
			for k in ["t_critdmg", "t_range", "t_cd", "t_skill", "t_bldhp"]:
				add(k, "mythic", 10, true)
			var i = add("t_critdmg", "mythic", 9, true)
			HeroInv.selectedBagIndex = i; HeroInv.selectedSlotKey = null
			HeroInv.bagSort = "rarity"; HeroInv.bagPage = 1
			return 6,
		func(): shot("1_extreme_selbag"); print("[AT] inv=", app.Account["inventory"].size()); return 2,
		func(): HeroInv.selectedBagIndex = add("t_radius", "unique", 6); return 4,
		func(): shot("2_sel_break"); return 2,
		func(): HeroInv.selectedBagIndex = null; HeroInv.selectedSlotKey = "talisman1"; return 4,
		func(): shot("3_sel_slot"); return 2,
		func(): HeroInv.selectedSlotKey = null; HeroInv.breakFx = {"t": LOV.timer_getTime()}; HeroInv.selectedBagIndex = 1; HeroInv.toastMsg = "강화 실패! 부적이 깨져 +5 → +4로 내려갔어요"; HeroInv.toastTimer = 3.0; return 3,
		func(): shot("4_breakfx_toast"); return 2,
		func(): HeroInv.bagPage = 99; HeroInv.selectedBagIndex = null; return 4,
		func(): shot("5_lastpage"); return 2,
		func(): app.Account["inventory"] = {}; app.Account["equipped"] = {}; HeroInv.bagPage = 1; HeroInv.selectedBagIndex = null; app.Account["heroCards"] = 0; app.Account["heroLevel"] = 1; return 6,
		func(): shot("6_empty"); return 2,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
