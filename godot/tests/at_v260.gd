extends Node
# v0.26.0 회사 로고 인트로: 로고 영상 → 인트로 시네마틱 순서 확인 (실제 시간 기준)
var app
var t0 := 0.0
var marks := [0.7, 2.2, 4.6, 8.5]
var idx := 0
var log_states := []
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g260_%s.png" % n)
	print("[AT] shot ", n, " t=", "%.2f" % (Time.get_ticks_msec() / 1000.0 - t0), " studio=", StudioSplash.state, " introActive=", LobbyUI.splashActive(), " isIntro=", LobbyUI.isIntro, " music=", SFX.wantMusic)
func _ready() -> void:
	t0 = Time.get_ticks_msec() / 1000.0
func _process(_dt: float) -> void:
	if app == null:
		return
	var el := Time.get_ticks_msec() / 1000.0 - t0
	if idx < marks.size() and el >= marks[idx]:
		shot("s%d" % idx)
		idx += 1
	if idx >= marks.size() and el > marks[-1] + 0.5:
		get_tree().quit()
