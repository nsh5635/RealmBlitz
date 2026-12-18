extends Node
## love.timer / keyboard / mouse / filesystem / window / image / audio / sound 호환 층 (자동 로드 "LOV")

# Lua 코드의 `if love.window and love.window.getDesktopDimensions` 같은 존재 확인용
var window := {"getDesktopDimensions": true, "setMode": true}
var audio := {"newSource": true}
var sound := {"newSoundData": true}
var filesystem := {"getInfo": true}
var graphics := {}
var io = null

var _start_usec := 0


func _ready() -> void:
	_start_usec = Time.get_ticks_usec()


# ───────── timer ─────────
func timer_getTime():
	return (Time.get_ticks_usec() - _start_usec) / 1000000.0


# ───────── keyboard / mouse ─────────
const KEYMAP := {
	"escape": KEY_ESCAPE, "return": KEY_ENTER, "space": KEY_SPACE, "backspace": KEY_BACKSPACE,
	"tab": KEY_TAB, "left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN,
	"lshift": KEY_SHIFT, "rshift": KEY_SHIFT, "lctrl": KEY_CTRL, "rctrl": KEY_CTRL, "delete": KEY_DELETE,
	"kpenter": KEY_KP_ENTER,
}


static func key_name(ev: InputEventKey) -> String:
	var kc := ev.keycode
	for nm in KEYMAP:
		if KEYMAP[nm] == kc:
			return nm
	if kc >= KEY_F1 and kc <= KEY_F12:
		return "f" + str(kc - KEY_F1 + 1)
	if kc >= KEY_0 and kc <= KEY_9:
		return str(kc - KEY_0)
	if kc >= KEY_A and kc <= KEY_Z:
		return char(kc).to_lower()
	if kc >= KEY_KP_0 and kc <= KEY_KP_9:
		return "kp" + str(kc - KEY_KP_0)
	return OS.get_keycode_string(kc).to_lower()


static func _to_keycode(nm: String) -> int:
	if KEYMAP.has(nm):
		return KEYMAP[nm]
	if nm.length() == 1:
		return OS.find_keycode_from_string(nm.to_upper())
	if nm.begins_with("f") and nm.substr(1).is_valid_int():
		return KEY_F1 + nm.substr(1).to_int() - 1
	return OS.find_keycode_from_string(nm)


func keyboard_isDown(a = null, b = null, c = null, d = null):
	for nm in [a, b, c, d]:
		if nm != null and Input.is_key_pressed(_to_keycode(nm)):
			return true
	return false


var last_mouse := Vector2.ZERO


func _mouse() -> Vector2:
	return last_mouse


func mouse_getX():
	return _mouse().x


func mouse_getY():
	return _mouse().y


func mouse_getPosition():
	var m := _mouse()
	return [m.x, m.y]


func mouse_isDown(btn = 1):
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT if int(btn) == 1 else (MOUSE_BUTTON_RIGHT if int(btn) == 2 else MOUSE_BUTTON_MIDDLE))


# ───────── filesystem (저장 = user://, 게임 파일 = res://) ─────────
func filesystem_getInfo(path, _filter = null):
	var p := str(path)
	if FileAccess.file_exists("user://" + p) or FileAccess.file_exists("res://" + p) or ResourceLoader.exists("res://" + p):
		return {"type": "file"}
	if DirAccess.dir_exists_absolute("res://" + p) or DirAccess.dir_exists_absolute("user://" + p):
		return {"type": "directory"}
	if OS.get_environment("RB_LOG_MISSING") != "" and p.ends_with(".png"):
		print("[MISSING] ", p)
	return null


func filesystem_read(path, _size = null):
	var p := str(path)
	for base in ["user://", "res://"]:
		if FileAccess.file_exists(base + p):
			var f := FileAccess.open(base + p, FileAccess.READ)
			if f:
				return f.get_as_text()
	return null


func filesystem_write(path, data, _size = null):
	var p := "user://" + str(path)
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(L.tostring(data))
	return true


func filesystem_remove(path):
	var p := "user://" + str(path)
	if FileAccess.file_exists(p):
		return DirAccess.remove_absolute(p) == OK
	return false


func filesystem_getSaveDirectory():
	return OS.get_user_data_dir()


func filesystem_load(_path):
	push_error("love.filesystem.load 는 지원하지 않음")
	return null


# ───────── window ─────────
func window_setTitle(t) -> void:
	get_window().title = str(t)


static func is_touch_platform() -> bool:
	return OS.has_feature("web") or OS.has_feature("mobile")


func window_setMode(w, h, flags = null):
	var win := get_window()
	# 게임은 고정 가상 해상도(예: 720x1280)로 그리고, Godot가 실제 창/화면 픽셀에 맞춰 확대·축소
	# (canvas_items 방식: 글자는 실제 해상도로 다시 그려 선명, 축소될 때는 부드러운 필터)
	var vw := int(w)
	var vh := int(h)
	if typeof(flags) == TYPE_DICTIONARY and flags.has("virtualW"):
		vw = int(flags["virtualW"])
		vh = int(flags["virtualH"])
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	# v0.46.0 전투(tallH): 폭은 가상 폭에 맞추고 세로로 긴 화면은 높이를 늘려 다 씀 (게임 코드가 남는 칸을 그림)
	if typeof(flags) == TYPE_DICTIONARY and flags.get("tallH", false):
		win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP_WIDTH
	win.content_scale_size = Vector2i(vw, vh)
	# 휴대폰 앱: 인트로는 세로, 전투는 가로로 화면 방향 자동 전환
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE if vw > vh else DisplayServer.SCREEN_PORTRAIT)
	if not is_touch_platform() and win.mode == Window.MODE_WINDOWED:
		win.size = Vector2i(int(w), int(h))
		if OS.get_environment("RB_SHOTW") != "":   # 자동 테스트 큰 화면 캡처 (폰용 장면 모음)
			win.size = Vector2i(int(OS.get_environment("RB_SHOTW")), int(OS.get_environment("RB_SHOTH")))
		var scr := DisplayServer.screen_get_usable_rect(win.current_screen)
		win.position = scr.position + (scr.size - win.size) / 2
	_update_texture_filter()
	if not win.size_changed.is_connected(_update_texture_filter):
		win.size_changed.connect(_update_texture_filter)
	return true


# 화면이 가상 해상도보다 작으면(축소) 부드럽게, 같거나 크면(확대) 픽셀아트 그대로 선명하게
func _update_texture_filter() -> void:
	var win := get_window()
	var cs := win.content_scale_size
	if cs.x <= 0 or cs.y <= 0:
		return
	var sz := win.size
	var k := minf(float(sz.x) / cs.x, float(sz.y) / cs.y)
	win.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST if k >= 0.98 else Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR


func window_getMode():
	var s := get_window().size
	return [s.x, s.y, {}]


func window_getDesktopDimensions(_d = null):
	if is_touch_platform():
		# 휴대폰·웹은 기준 높이를 고정해 글자·버튼 크기를 일정하게 유지
		return [1280, 1280]
	var s := DisplayServer.screen_get_usable_rect(get_window().current_screen).size
	return [s.x, s.y]


func window_getDPIScale():
	return 1.0


# ───────── image ─────────
func image_newImageData(a, b = null, _fmt = null, _data = null):
	return LG.newImageData(a, b)


# ───────── sound / audio ─────────
class LSoundData extends RefCounted:
	var samples: PackedFloat32Array
	var rate := 44100
	func _init(n, r = 44100, _bits = 16, _ch = 1) -> void:
		samples.resize(int(n))
		rate = int(r)
	func setSample(i, v): samples[int(i)] = float(v)
	func getSample(i): return samples[int(i)]
	func getSampleCount(): return samples.size()
	func getSampleRate(): return rate
	func to_stream() -> AudioStreamWAV:
		var st := AudioStreamWAV.new()
		st.format = AudioStreamWAV.FORMAT_16_BITS
		st.mix_rate = rate
		st.stereo = false
		var bytes := PackedByteArray()
		bytes.resize(samples.size() * 2)
		for i in samples.size():
			bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
		st.data = bytes
		return st


class LSource extends RefCounted:
	var stream: AudioStream
	var volume := 1.0
	var pitch := 1.0
	var host: Node
	var player: AudioStreamPlayer = null
	func _init(s: AudioStream, h: Node) -> void:
		stream = s
		host = h
	func clone():
		var c := LSource.new(stream, host)
		c.volume = volume
		c.pitch = pitch
		return c
	var loop := false
	func setVolume(v):
		volume = float(v)
		if player and is_instance_valid(player):
			player.volume_db = linear_to_db(maxf(volume, 0.0001))
	func getVolume(): return volume
	func setPitch(p): pitch = float(p)
	func setLooping(b):
		loop = bool(b)
		if stream != null and "loop" in stream:
			stream.loop = loop
	func play():
		player = AudioStreamPlayer.new()
		player.stream = stream
		player.volume_db = linear_to_db(maxf(volume, 0.0001))
		player.pitch_scale = maxf(pitch, 0.05)
		host.add_child(player)
		player.finished.connect(player.queue_free)
		player.play()
		return true
	func stop():
		if player and is_instance_valid(player):
			player.stop()
	func isPlaying():
		return player != null and is_instance_valid(player) and player.playing


func sound_newSoundData(n, rate = 44100, bits = 16, ch = 1):
	return LSoundData.new(n, rate, bits, ch)


func audio_newSource(src, _kind = null):
	if src is LSoundData:
		return LSource.new(src.to_stream(), self)
	var path := "res://" + str(src)
	if ResourceLoader.exists(path):
		var st = load(path)
		if st is AudioStream:
			return LSource.new(st, self)
	# v0.15: 아직 가져오기(import)되지 않은 mp3도 바로 재생
	if path.get_extension().to_lower() == "mp3" and FileAccess.file_exists(path):
		var mp3 := AudioStreamMP3.new()
		mp3.data = FileAccess.get_file_as_bytes(path)
		return LSource.new(mp3, self)
	# v0.24.0: 아직 가져오기되지 않은 ogg 도 바로 재생 (새 효과음 파일을 넣고 --import 전이어도)
	if path.get_extension().to_lower() == "ogg" and FileAccess.file_exists(path):
		var ogg = AudioStreamOggVorbis.load_from_file(path)
		if ogg != null:
			return LSource.new(ogg, self)
	return null


func audio_setVolume(_v) -> void:
	pass


# ───────── system / event ─────────
func system_getOS():
	match OS.get_name():
		"Windows": return "Windows"
		"macOS": return "OS X"
		"Android": return "Android"
		"iOS": return "iOS"
		_: return "Linux"


# v0.21.4 글자 수 (Lua의 #s는 바이트 수라 한글이 3으로 세어짐)
func system_charLen(s) -> int:
	return str(s).length()


# v0.21.2 휴대폰 진동 (Android · 웹(안드로이드 크롬). 아이폰 사파리는 웹 진동을 지원하지 않음)
func system_vibrate(sec = 0.05) -> void:
	# v0.39.0 진동 세기 최대 (amplitude 1.0 = 기기가 낼 수 있는 가장 센 진동)
	var ms := int(max(20.0, float(sec) * 1000.0))
	match OS.get_name():
		"Android", "iOS", "Web":
			Input.vibrate_handheld(ms, 1.0)
		_:
			pass


func event_quit(_c = null) -> void:
	get_tree().quit()


# ───────── v0.13: 텍스트 입력 창 (닉네임 · 쿠폰) / 클립보드 ─────────
# Lua: love.system.textPrompt(초기값, 최대길이) → 매 프레임 love.system.textPromptState() 확인
#      (0 = 입력 중 · 1 = 확인 · 2 = 취소) → love.system.textPromptResult()
var _prompt_layer: CanvasLayer = null
var _prompt_state := 0
var _prompt_text := ""


func system_setClipboardText(t) -> void:
	DisplayServer.clipboard_set(str(t))


func system_textPrompt(initial = "", maxlen = 16) -> void:
	_close_prompt()
	_prompt_state = 0
	_prompt_text = ""
	var vp := get_viewport().get_visible_rect().size
	_prompt_layer = CanvasLayer.new()
	_prompt_layer.layer = 100
	add_child(_prompt_layer)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.19, 0.98)
	sb.border_color = Color(0.95, 0.78, 0.28)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", sb)
	var w := minf(600.0, vp.x - 40.0)
	panel.size = Vector2(w, 0)
	panel.position = Vector2((vp.x - w) / 2.0, vp.y * 0.30)
	_prompt_layer.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var le := LineEdit.new()
	le.text = str(initial)
	le.max_length = int(maxlen)
	le.custom_minimum_size = Vector2(0, 64)
	le.add_theme_font_size_override("font_size", 30)
	le.select_all_on_focus = true
	box.add_child(le)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var cancel := Button.new()
	cancel.text = "취소"
	cancel.custom_minimum_size = Vector2(0, 60)
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel.add_theme_font_size_override("font_size", 26)
	row.add_child(cancel)
	var ok := Button.new()
	ok.text = "확인"
	ok.custom_minimum_size = Vector2(0, 60)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.add_theme_font_size_override("font_size", 26)
	row.add_child(ok)
	var f = LG.getFont()
	if f != null and "font" in f and f.font is Font:
		for c in [le, cancel, ok]:
			c.add_theme_font_override("font", f.font)
	ok.pressed.connect(func(): _finish_prompt(1, le.text))
	cancel.pressed.connect(func(): _finish_prompt(2, ""))
	le.text_submitted.connect(func(t): _finish_prompt(1, t))
	le.grab_focus()


func _finish_prompt(st: int, t) -> void:
	_prompt_text = str(t).strip_edges()
	_prompt_state = st
	_close_prompt()


func _close_prompt() -> void:
	if _prompt_layer != null:
		_prompt_layer.queue_free()
		_prompt_layer = null


func system_textPromptState():
	if _prompt_state != 0:
		return _prompt_state
	return 0 if _prompt_layer != null else 2


func system_textPromptResult():
	_prompt_state = 0
	return _prompt_text
