extends Node
## v0.38.2 카드 그림 통일: 상자 열기 연출의 유닛 카드 = 카드 그림 · /tmp/cart_*.png
var app
var step := 0
var wait := 0
var seq := []
func shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/cart_%s.png" % nm)
	print("[AT] shot ", nm)
func openChest() -> void:
	app.Account["pendingChests"] = 1
	var rws = HeroInv.openOneChest(app.Account)
	print("[AT] unitIds=", rws[1].get("unitId"), ",", rws[2].get("unitId"))
	MetaSys.revealVictoryChest(app.Account, HeroInv, rws)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); return 30,
		func(): openChest(); return 260,
		func(): shot("chest"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
