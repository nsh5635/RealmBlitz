extends Node
## ui_meta 검토: 튜토리얼 로비 단계 8~17 (세로 화면)
var app
var step := 0
var wait := 0
var seq := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_meta/tutL_%s.png" % n)
	print("[AT] shot ", n, " tutStep=", app.Account.get("tutStep"))
func _ready() -> void:
	seq = [func(): LobbyUI.skipSplash(); app.Account["tutDone"] = false; app.Account["tutStep"] = 8; return 15]
	for s in range(8, 18):
		var ss = s
		seq.append(func(): app.Account["tutStep"] = ss; return 8)
		seq.append(func(): shot("%02d" % ss); return 3)
	seq.append(func(): get_tree().quit(); return 100)
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
