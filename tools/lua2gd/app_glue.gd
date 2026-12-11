
# ───────── 고도 연결부 (lua2gd 가 붙임) ─────────
var _booted := false


func _ready() -> void:
	get_viewport().size_changed.connect(_on_resized)
	_lua_init()
	love_load()
	_booted = true
	var at := OS.get_environment("RB_AUTOTEST")
	# 프로젝트 폴더의 autotest_run.txt 에 테스트 스크립트 경로를 적으면 자동 테스트 실행 (비우면 꺼짐)
	if at == "" and FileAccess.file_exists("res://autotest_run.txt"):
		at = FileAccess.get_file_as_string("res://autotest_run.txt").strip_edges()
	if at != "":
		if OS.get_environment("RB_TUTORIAL") == "":
			Account["tutDone"] = true
			Account["tutMatchDone"] = true   # 자동 테스트는 튜토리얼 끔 (RB_TUTORIAL=1이면 켬)
		# RB_SHOTW=1320 RB_SHOTH=2347 이면 창을 키워 큰 화면으로 캡처 (폰용 장면 모음)
		if OS.get_environment("RB_SHOTW") != "":
			get_window().size = Vector2i(int(OS.get_environment("RB_SHOTW")), int(OS.get_environment("RB_SHOTH")))
		var drv = load(at).new()
		drv.app = self
		add_child(drv)


func _process(dt: float) -> void:
	if not _booted:
		return
	love_update(minf(dt, 0.1))
	LG.begin_frame(self)
	love_draw()
	LG.end_frame()


func _input(ev: InputEvent) -> void:
	if not _booted:
		return
	if ev is InputEventMouse:
		LOV.last_mouse = ev.position
	if ev is InputEventMouseButton:
		var p: Vector2 = ev.position
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP or ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if ev.pressed and has_method("love_wheelmoved"):
				call("love_wheelmoved", 0, 1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			return
		var btn := 1 if ev.button_index == MOUSE_BUTTON_LEFT else (2 if ev.button_index == MOUSE_BUTTON_RIGHT else 3)
		if ev.pressed:
			love_mousepressed(p.x, p.y, btn)
		elif has_method("love_mousereleased"):
			call("love_mousereleased", p.x, p.y, btn)
	elif ev is InputEventMouseMotion:
		if has_method("love_mousemoved"):
			call("love_mousemoved", ev.position.x, ev.position.y, ev.relative.x, ev.relative.y)
	elif ev is InputEventKey:
		if ev.pressed and not ev.echo:
			love_keypressed(LOV.key_name(ev))
		elif not ev.pressed and has_method("love_keyreleased"):
			call("love_keyreleased", LOV.key_name(ev))
		if ev.pressed and ev.unicode >= 32 and has_method("love_textinput"):
			call("love_textinput", char(ev.unicode))


func _notification(what: int) -> void:
	if not _booted:
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and has_method("love_focus"):
		call("love_focus", true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and has_method("love_focus"):
		call("love_focus", false)
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and has_method("love_quit"):
		call("love_quit")
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:   # v0.21.4 안드로이드 뒤로 가기 → Lua에 "back" 키로 전달
		love_keypressed("back")


func _on_resized() -> void:
	if _booted and has_method("love_resize"):
		var s := get_viewport().get_visible_rect().size
		if Callable(self, "love_resize").get_argument_count() >= 2:
			call("love_resize", s.x, s.y)
		else:
			call("love_resize")
