extends Node
## v0.24.1 인트로 영상 끝 로고: 끝까지 보기 (시간별 스크린샷) · 건너뛰기 시 로고
var app
var t0 := -1.0
var shots := [10.0, 16.2, 16.5, 17.0, 17.6, 18.4, 19.2, 20.0, 21.0, 22.0]
var idx := 0
var phase := 0

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g241_logo_%s.png" % n)
	print("[AT] shot ", n, " vt=", LobbyUI.loadVideo.tell() if LobbyUI.loadVideo else -1.0, " T=", LobbyUI.splashT)

func _process(_dt: float) -> void:
	if app == null:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if t0 < 0 and LobbyUI.introStarted:
		t0 = now
	if t0 < 0:
		return
	var el := now - t0
	if phase == 0:
		if idx < shots.size() and el >= shots[idx]:
			shot("t%.2f" % shots[idx])
			idx += 1
		if idx >= shots.size() and el > 26.0:
			print("[AT] after end active=", LobbyUI.splashActive())
			print("[AT] DONE")
			get_tree().quit()
