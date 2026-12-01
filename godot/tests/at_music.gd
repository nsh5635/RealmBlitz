extends Node
## v0.15 배경음악 흐름 확인: 로비 → 매칭 → 전투 → 결과 → 로비
var app
var step := 0
var wait := 0
var seq := []
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func st(tag: String) -> void:
	var s := ""
	for n in SFX.trackNames.values():
		var t = SFX.tracks[n]
		var playing = t["src"] != null and t["src"].isPlaying()
		s += "%s(f=%.2f play=%s) " % [n, t["f"], playing]
	print("[MUS] ", tag, " want=", SFX.wantMusic, " | ", s)
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 90,
		func(): st("lobby"); vclick(360, 1095); return 75,
		func(): st("matching"); (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 90,
		func(): st("battle"); app.World["redBaseHp"] = 0; return 120,
		func(): st("result(" + str(app.World.get("gamePhase")) + ")"); return 3,
		func(): get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
