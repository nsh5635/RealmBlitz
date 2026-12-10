extends Node
# v0.27.0 뼈대(컷아웃) 기사: 전장 가운데에 양 팀 기사를 세워 걷기·공격 모습 확인
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g270_%s.png" % n)
	print("[AT] shot ", n)
func _ready() -> void:
	seq = [
		func(): StudioSplash.finish(); LobbyUI.skipSplash(); MetaSys.init_(app.Account); app.Account["level"] = 30; ArmyUI.init_(app.Account); return 10,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 200,
		func():
			for i in range(4):
				app.spawnUnit("blue", "Knight", 560 + i * 18, 300 + i * 40)
				app.spawnUnit("red", "Knight", 840 - i * 18, 300 + i * 40)
			return 40,
		func(): shot("k0"); return 25,
		func(): shot("k1"); return 50,
		func(): shot("k2"); return 25,
		func(): shot("k3"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
