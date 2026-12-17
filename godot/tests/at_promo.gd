extends Node
var app
var step := 0
var wait := 0
var seq := []
var fr := 0
var rec := false
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; app.Account["tutDone"] = true; ArmyUI.init_(app.Account); app.Account["gold"] = 1000000; app.Account["unitProgress"]["Knight"] = {"level": 7, "cards": 60, "grade": 1}; return 20,
		func(): ArmyUI.openScreen("cards", app.Account); app.UI["screen"] = "army"; return 10,
		func(): ArmyUI.openDetail("Knight"); return 40,
		func(): get_viewport().get_texture().get_image().save_png("/tmp/promo_detail.png"); print("[AT] miss=", CardGrade.missing(app.Account, "Knight"), " mult=", HeroInv.getUnitBonuses(app.Account, "Knight")["hpMult"]); ArmyUI.mousepressed(586, 1180, app.Account); rec = true; print("[AT] active=", PromoFx.active(), " grade=", CardGrade.of(app.Account, "Knight")); return 260,
		func(): rec = false; print("[AT] mult2=", HeroInv.getUnitBonuses(app.Account, "Knight")["hpMult"], " cards=", app.Account["unitProgress"]["Knight"]["cards"], " gold=", app.Account["gold"]); ArmyUI.mousepressed(360, 600, app.Account); return 10,
		func(): print("[AT] closed=", not PromoFx.active()); get_tree().quit(); return 10,
	]
func _process(_dt: float) -> void:
	if rec and PromoFx.state != null:
		Engine.time_scale = 0.0
		PromoFx.state["t"] = fr / 30.0
		fr += 1
		if fr > 2:
			get_viewport().get_texture().get_image().save_jpg("/tmp/promo_f/%04d.jpg" % (fr - 2), 0.92)
		if fr > 112:
			rec = false
			Engine.time_scale = 1.0
	wait -= 1
	if wait > 0 or app == null: return
	if step < seq.size():
		wait = seq[step].call(); step += 1
