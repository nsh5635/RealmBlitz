extends Node
## love.graphics 호환 층 (자동 로드 "LG")
## 그리기 명령을 RenderingServer 캔버스 아이템으로 보냄. 혼합 모드·가위(scissor)·스텐실이
## 바뀔 때마다 새 캔버스 아이템을 순서대로 이어 붙여 LÖVE 와 같은 그리기 순서를 유지한다.

const TEXT_BREAK := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE

# v0.21.5 띄어쓰기 단위 줄바꿈: 한 단어가 폭보다 길 때만 글자 단위로 끊김(그 단어는 그대로 두면 엔진이 끊음)
static var _wrap_cache := {}
static func wrap_words(f: Font, size: int, text: String, limit: float) -> String:
	if limit <= 0.0 or text.find(" ") < 0:
		return text
	var key := "%d|%d|%d|%s" % [f.get_instance_id(), size, int(limit), text]
	if _wrap_cache.has(key):
		return _wrap_cache[key]
	var out := PackedStringArray()
	for para in text.split("\n"):
		if f.get_string_size(para, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= limit:
			out.append(para)
			continue
		var line := ""
		for w in para.split(" "):
			var trial := w if line == "" else line + " " + w
			if line != "" and f.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > limit:
				out.append(line)
				line = w
			else:
				line = trial
		out.append(line)
	var res := "\n".join(out)
	if _wrap_cache.size() > 4000:
		_wrap_cache.clear()
	_wrap_cache[key] = res
	return res


# ───────── LÖVE 객체 ─────────
class LImage extends RefCounted:
	var tex: Texture2D
	var w := 0
	var h := 0
	func _init(t: Texture2D) -> void:
		tex = t
		w = t.get_width()
		h = t.get_height()
	func getWidth(): return w
	func getHeight(): return h
	func getDimensions(): return [w, h]
	func setFilter(_a = null, _b = null): pass
	func setWrap(_a = null, _b = null): pass


# v0.15: 반복 재생 영상 (Theora .ogv) — 화면 밖 VideoStreamPlayer 의 텍스처를 이미지처럼 그림
class LVideo extends LImage:
	var player: VideoStreamPlayer
	func _init2(p: VideoStreamPlayer, vw: int, vh: int) -> void:
		player = p
		w = vw
		h = vh
	func play():
		if player and player.is_inside_tree() and not player.is_playing():   # 첫 프레임(아직 트리에 붙기 전)에는 다음 프레임에 재생
			player.paused = false
			player.play()
	func pause():
		if player and player.is_playing():
			player.paused = true
	func isPlaying():
		return player != null and player.is_playing() and not player.paused
	func rewind():
		if player:
			player.stop()
	# v0.24.0 인트로 영상: 한 번만 재생 · 길이 · 현재 위치
	func setLooping(b):
		if player:
			player.loop = bool(b)
	func getDuration():
		if player == null or player.stream == null:
			return 0.0
		if player.is_inside_tree():
			return float(player.get_stream_length())
		return 0.0
	func tell():
		if player and player.is_inside_tree():
			return float(player.stream_position)
		return 0.0
	func refresh() -> bool:
		if player == null:
			return false
		var t := player.get_video_texture()
		if t == null:
			return false
		tex = t
		return true


class LImageData extends RefCounted:
	var img: Image
	func _init(i: Image) -> void:
		img = i
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
	func getWidth(): return img.get_width()
	func getHeight(): return img.get_height()
	func getDimensions(): return [img.get_width(), img.get_height()]
	func getPixel(x, y):
		var c := img.get_pixel(int(x), int(y))
		return [c.r, c.g, c.b, c.a]
	func setPixel(x, y, r, g, b, a = 1.0):
		img.set_pixel(int(x), int(y), Color(r, g, b, a))
	func mapPixel(fn: Callable):
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				var res = fn.call(x, y, c.r, c.g, c.b, c.a)
				if res is Array:
					img.set_pixel(x, y, Color(res[0], res[1], res[2], res[3] if res.size() > 3 else 1.0))


class LQuad extends RefCounted:
	var x := 0.0
	var y := 0.0
	var w := 0.0
	var h := 0.0
	var sw := 0.0
	var sh := 0.0
	func _init(a, b, c, d, e, f) -> void:
		x = a; y = b; w = c; h = d; sw = e; sh = f
	func getViewport(): return [x, y, w, h]
	func setViewport(a, b, c, d, _e = null, _f = null):
		x = a; y = b; w = c; h = d
	func getTextureDimensions(): return [sw, sh]


class LFont extends RefCounted:
	var font: Font
	var size := 12
	func _init(f: Font, s: int) -> void:
		font = f
		size = s
	func getWidth(text):
		var mx := 0.0
		for line in L.tostring(text).split("\n"):
			mx = maxf(mx, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
		return mx
	func getHeight(): return font.get_height(size)
	func getAscent(): return font.get_ascent(size)
	func getLineHeight(): return 1.0
	func setFilter(_a = null, _b = null): pass
	func getWrap(text, limit):
		var paras := LG.wrap_words(font, size, L.tostring(text), float(limit)).split("\n")
		var lines := {}
		var n := 0
		var mx := 0.0
		for p in paras:
			var ts := TextServerManager.get_primary_interface()
			var para := TextParagraph.new()
			para.add_string(p, font, size)
			para.width = float(limit)
			para.break_flags = TEXT_BREAK
			var cnt := maxi(1, para.get_line_count())
			for i in cnt:
				n += 1
				var rng := para.get_line_range(i) if para.get_line_count() > 0 else Vector2i(0, p.length())
				var seg := p.substr(rng.x, rng.y - rng.x)
				lines[n] = seg
				mx = maxf(mx, para.get_line_width(i) if para.get_line_count() > 0 else 0.0)
		return [mx, lines]


class LCanvas extends RefCounted:
	var cmds := []
	var w := 0
	var h := 0
	# v0.23.3 렉: 한 번 그려 둔 내용을 고정 캔버스 아이템으로 구워 두고 매 프레임 재사용 (내용이 바뀌면 다시 구움)
	var ver := 0
	var baked_rid := RID()
	var baked_ver := -1
	func _init(a, b) -> void:
		w = int(a); h = int(b)
	func getWidth(): return w
	func getHeight(): return h
	func getDimensions(): return [w, h]
	func setFilter(_a = null, _b = null): pass


class LBatch extends RefCounted:
	var img
	var entries := []
	# v0.23.3 렉: 구워 둔 캔버스 아이템 (내용이 바뀌면 다시 구움)
	var ver := 0
	var baked_rid := RID()
	var baked_ver := -1
	func _init(i) -> void:
		img = i
	func add(quad, x = 0.0, y = 0.0, r = 0.0, sx = 1.0, sy = null, ox = 0.0, oy = 0.0):
		entries.append([quad, x, y, r, sx, sy if sy != null else sx, ox, oy])
		ver += 1
		return entries.size()
	func clear():
		entries.clear()
		ver += 1
	func setColor(_r = null, _g = null, _b = null, _a = null): pass
	func flush(): pass


# ───────── 상태 ─────────
var host: CanvasItem = null
var _pool: Array[RID] = []
var _used := 0
var _cur: RID
var color := Color.WHITE
var line_width := 1.0
var font: LFont = null
var xform := Transform2D.IDENTITY
var _stack := []
var _blend := "alpha"
var _scissor = null
var _stencil_rect = null
var _stencil_on := false
var _capture_stencil := false
var _target: LCanvas = null
var _add_mat: CanvasItemMaterial
var _default_font: Font
var _font_cache := {}
var _img_cache := {}
var _frame_open := false
var _baked := {}   # v0.23.3 구운 캔버스: RID → weakref(LCanvas)
var _baking := false


# v0.23.3 렉: 고도 Font 의 글자 모양(shaping) 캐시가 기본 64줄/여러 줄 16개뿐이라, 한 화면에 글씨가 많으면
# 매 프레임 캐시가 넘쳐 같은 글씨를 다시 모양 계산함 → 캐시를 넉넉히 늘림 (그려지는 결과는 같음)
const TEXT_CACHE_SINGLE := 2048
const TEXT_CACHE_MULTI := 2048
static func _grow_text_cache(f: Font) -> void:
	if f != null:
		f.set_cache_capacity(TEXT_CACHE_SINGLE, TEXT_CACHE_MULTI)


func _ready() -> void:
	_grow_text_cache(ThemeDB.fallback_font)
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_default_font = _load_font_file("res://NanumGothicExtraBold.ttf")   # v0.37.0 고딕체 통일
	font = LFont.new(_default_font, 12)


func _load_font_file(path: String) -> Font:
	if _font_cache.has(path):
		return _font_cache[path]
	var f: Font = null
	if ResourceLoader.exists(path):
		f = load(path)
	elif FileAccess.file_exists(path):
		var ff := FontFile.new()
		ff.load_dynamic_font(path)
		f = ff
	else:
		f = ThemeDB.fallback_font
	if f is FontFile:
		(f as FontFile).antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_grow_text_cache(f)
	# v0.15: 기본 글꼴에 없는 글자는 차례로 대체 — 일본어(Noto JP 일부) → 중국어 간체(Noto SC 일부) → 나눔고딕(기호·번체)
	if f != null and f is FontFile and not path.ends_with("NanumGothic.ttf") and not path.contains("-names."):
		var fbs: Array[Font] = []
		for fp in ["res://NotoSansJP-names.ttf", "res://NotoSansSC-names.ttf", "res://NanumGothic.ttf"]:
			if ResourceLoader.exists(fp) or FileAccess.file_exists(fp):
				var fb := _load_font_file(fp)
				if fb != null:
					fbs.append(fb)
		(f as FontFile).fallbacks = fbs
	_font_cache[path] = f
	return f


# ───────── 프레임 ─────────
func begin_frame(h: CanvasItem) -> void:
	host = h
	_used = 0
	color = Color.WHITE
	line_width = 1.0
	xform = Transform2D.IDENTITY
	_stack.clear()
	_blend = "alpha"
	_scissor = null
	_stencil_on = false
	_stencil_rect = null
	_target = null
	_frame_open = true
	# v0.23.3 구운 캔버스는 이번 프레임에 다시 그려질 때만 보이게 (주인이 사라졌으면 해제)
	for rid in _baked.keys():
		var c = _baked[rid].get_ref()
		if c == null:
			RenderingServer.free_rid(rid)
			_baked.erase(rid)
		else:
			RenderingServer.canvas_item_set_visible(rid, false)
	_new_item()


func end_frame() -> void:
	for i in range(_used, _pool.size()):
		RenderingServer.canvas_item_clear(_pool[i])
	_frame_open = false


func _new_item() -> void:
	if host == null:
		return
	var rid: RID
	if _used < _pool.size():
		rid = _pool[_used]
	else:
		rid = RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(rid, host.get_canvas_item())
		_pool.append(rid)
	_used += 1
	RenderingServer.canvas_item_clear(rid)
	RenderingServer.canvas_item_set_draw_index(rid, _used)
	RenderingServer.canvas_item_set_material(rid, _add_mat.get_rid() if _blend == "add" else RID())
	var clip = _scissor
	if _stencil_on and _stencil_rect != null:
		clip = _stencil_rect if clip == null else (clip as Rect2).intersection(_stencil_rect)
	if clip != null:
		RenderingServer.canvas_item_set_custom_rect(rid, true, clip)
		RenderingServer.canvas_item_set_clip(rid, true)
	else:
		RenderingServer.canvas_item_set_clip(rid, false)
		RenderingServer.canvas_item_set_custom_rect(rid, false)
	_cur = rid
	RenderingServer.canvas_item_add_set_transform(_cur, xform)


func _apply_xform() -> void:
	if _target == null and _frame_open:
		RenderingServer.canvas_item_add_set_transform(_cur, xform)


# ───────── 상태 함수 ─────────
static func _col(r, g = null, b = null, a = null) -> Color:
	if r is Dictionary:
		var d: Dictionary = r
		return Color(d.get(1, 1.0), d.get(2, 1.0), d.get(3, 1.0), d.get(4, 1.0))
	if r is Color:
		return r
	return Color(float(r), float(g), float(b), 1.0 if a == null else float(a))


func setColor(r, g = null, b = null, a = null) -> void:
	color = _col(r, g, b, a)


func getColor():
	return [color.r, color.g, color.b, color.a]


func setLineWidth(w) -> void:
	line_width = float(w)


func getLineWidth():
	return line_width


func setLineStyle(_s = null) -> void:
	pass


func setDefaultFilter(_a = null, _b = null, _c = null) -> void:
	pass


func setBlendMode(mode, _alpha = null) -> void:
	var m := "add" if mode == "add" else "alpha"
	if m != _blend:
		_blend = m
		if _target == null:
			_new_item()


func setScissor(x = null, y = null, w = null, h = null) -> void:
	_scissor = null if x == null else Rect2(x, y, w, h)
	if _target == null:
		_new_item()


func stencil(fn: Callable, _action = null, _value = null, _keep = null) -> void:
	_capture_stencil = true
	_stencil_rect = null
	fn.call()
	_capture_stencil = false


func setStencilTest(_cmp = null, _val = null) -> void:
	_stencil_on = _cmp != null
	if _target == null:
		_new_item()


func push(kind = null) -> void:
	_stack.append([xform, color, line_width, font, _target, _blend, _scissor, kind])


func pop() -> void:
	if _stack.is_empty():
		return
	var s = _stack.pop_back()
	xform = s[0]
	if s[7] == "all":
		color = s[1]
		line_width = s[2]
		font = s[3]
		var need_item: bool = s[5] != _blend or s[6] != _scissor
		_target = s[4]
		_blend = s[5]
		_scissor = s[6]
		if need_item and _target == null and _frame_open:
			_new_item()
	_apply_xform()


func origin() -> void:
	xform = Transform2D.IDENTITY
	_apply_xform()


func translate(x, y) -> void:
	xform = xform * Transform2D(0.0, Vector2(x, y))
	_apply_xform()


func scale(sx, sy = null) -> void:
	xform = xform * Transform2D(0.0, Vector2(sx, sy if sy != null else sx), 0.0, Vector2.ZERO)
	_apply_xform()


func rotate(r) -> void:
	xform = xform * Transform2D(float(r), Vector2.ZERO)
	_apply_xform()


func getWidth():
	return int(host.get_viewport_rect().size.x) if host else 1280


func getHeight():
	return int(host.get_viewport_rect().size.y) if host else 720


func getDimensions():
	return [getWidth(), getHeight()]


# ───────── 리소스 ─────────
func newImage(src, _flags = null):
	if src is LImageData:
		return LImage.new(ImageTexture.create_from_image(src.img))
	var path := "res://" + str(src)
	if _img_cache.has(path):
		return _img_cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path)
	# v0.21.3: 가져오기(import) 캐시가 없거나 깨져서 load가 실패해도 PNG 파일을 직접 읽음 (새 그림이 PC에서 안 보이던 문제)
	if tex == null and FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		if OS.get_environment("RB_LOG_MISSING") != "":
			print("[MISSING] ", path)
		_img_cache[path] = null   # v0.23.3 실패도 기억 → 판마다 같은 파일을 다시 읽으려다 실패·오류 기록 반복 안 함
		return null
	var li := LImage.new(tex)
	_img_cache[path] = li
	return li


func newVideo(src, _settings = null):
	var path := "res://" + str(src)
	if not (ResourceLoader.exists(path) or FileAccess.file_exists(path)):
		return null
	var st := VideoStreamTheora.new()
	st.file = path
	var p := VideoStreamPlayer.new()
	p.stream = st
	p.loop = true
	p.volume_db = -80.0
	p.position = Vector2(-20000, -20000)
	p.size = Vector2(16, 16)
	p.modulate = Color(1, 1, 1, 0)
	var root := Engine.get_main_loop() as SceneTree
	if root == null:
		return null
	root.root.add_child.call_deferred(p)
	var ph := ImageTexture.create_from_image(Image.create(2, 2, false, Image.FORMAT_RGBA8))
	var v := LVideo.new(ph)
	v._init2(p, 720, 1280)
	return v


func newImageData(a, b = null):
	if b != null:
		return LImageData.new(Image.create(int(a), int(b), false, Image.FORMAT_RGBA8))
	var path := "res://" + str(a)
	var img: Image = null
	if ResourceLoader.exists(path):
		var tex = load(path)
		if tex is Texture2D:
			img = tex.get_image()
	if img == null and FileAccess.file_exists(path):
		img = Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	return LImageData.new(img)


func newQuad(x, y, w, h, sw = null, sh = null):
	if sw is LImage:
		return LQuad.new(x, y, w, h, sw.w, sw.h)
	return LQuad.new(x, y, w, h, sw if sw != null else 0, sh if sh != null else 0)


func newFont(a = null, b = null):
	if a is int or a is float:
		return LFont.new(_default_font, int(a))
	var f := _load_font_file("res://" + str(a))
	return LFont.new(f, int(b) if b != null else 12)


func setFont(f) -> void:
	if f is LFont:
		font = f


func getFont():
	return font


func newCanvas(w = null, h = null):
	return LCanvas.new(w if w != null else getWidth(), h if h != null else getHeight())


func setCanvas(c = null) -> void:
	_target = c if c is LCanvas else null
	if _target == null and _frame_open:
		_apply_xform()


func newSpriteBatch(img, _n = null, _usage = null):
	return LBatch.new(img)


# ───────── 그리기 (기록 또는 즉시) ─────────
func _emit(kind: String, args: Array) -> void:
	if _capture_stencil:
		if kind == "rect":
			var r := Rect2(args[1], args[2], args[3], args[4])
			_stencil_rect = xform * r
		return
	if _target != null:
		_target.cmds.append([kind, args, color, xform, line_width, font])
		_target.ver += 1
		return
	if not _frame_open:
		return
	_dispatch(kind, args)


# v0.23.3 렉: "_d_" + 종류 문자열을 매번 만들어 call() 하던 것을 바로 호출로
func _dispatch(kind: String, args: Array) -> void:
	match kind:
		"rect": _d_rect(args)
		"tex": _d_tex(args)
		"text": _d_text(args)
		"ellipse": _d_ellipse(args)
		"arc": _d_arc(args)
		"line": _d_line(args)
		"poly": _d_poly(args)
		_: call("_d_" + kind, args)


func clear(r = null, g = null, b = null, a = null) -> void:
	if _target != null:
		_target.cmds.clear()
		_target.ver += 1
		return
	if not _frame_open or r == null:
		return
	var c := _col(r, g, b, a)
	RenderingServer.canvas_item_add_set_transform(_cur, Transform2D.IDENTITY)
	RenderingServer.canvas_item_add_rect(_cur, Rect2(Vector2.ZERO, host.get_viewport_rect().size), c)
	RenderingServer.canvas_item_add_set_transform(_cur, xform)


func rectangle(mode, x, y, w, h, rx = null, ry = null, _seg = null) -> void:
	_emit("rect", [mode, float(x), float(y), float(w), float(h), float(rx) if rx != null else 0.0])


func circle(mode, x, y, r, _seg = null) -> void:
	_emit("ellipse", [mode, float(x), float(y), float(r), float(r)])


func ellipse(mode, x, y, rx, ry, _seg = null) -> void:
	_emit("ellipse", [mode, float(x), float(y), float(rx), float(ry)])


func arc(mode, x, y, r, a1, a2, seg = null) -> void:
	_emit("arc", [mode, float(x), float(y), float(r), float(a1), float(a2)])


func line(a, b = null, c = null, d = null, e = null, f = null, g = null, h = null) -> void:
	var pts := PackedVector2Array()
	if a is Dictionary:
		var n := L.length(a)
		var i := 1
		while i < n:
			pts.append(Vector2(a[i], a[i + 1]))
			i += 2
	else:
		for pair in [[a, b], [c, d], [e, f], [g, h]]:
			if pair[0] != null and pair[1] != null:
				pts.append(Vector2(pair[0], pair[1]))
	_emit("line", [pts])


func polygon(mode, a, b = null, c = null, d = null, e = null, f = null, g = null, h = null, i2 = null, j = null, k = null, l = null) -> void:
	var pts := PackedVector2Array()
	if a is Dictionary:
		var n := L.length(a)
		var i := 1
		while i < n:
			pts.append(Vector2(a[i], a[i + 1]))
			i += 2
	else:
		var vals := [a, b, c, d, e, f, g, h, i2, j, k, l]
		var i := 0
		while i + 1 < vals.size() and vals[i] != null and vals[i + 1] != null:
			pts.append(Vector2(vals[i], vals[i + 1]))
			i += 2
	_emit("poly", [mode, pts])


func points(_a = null, _b = null) -> void:
	pass


func lprint(text, x = 0.0, y = 0.0, r = 0.0, sx = 1.0, sy = null, ox = 0.0, oy = 0.0) -> void:
	_emit("text", [L.tostring(text), float(x), float(y), -1.0, "left", float(r if r != null else 0.0), float(sx if sx != null else 1.0), float(sy if sy != null else (sx if sx != null else 1.0)), float(ox if ox != null else 0.0), float(oy if oy != null else 0.0)])


# v0.21: 폰에서 너무 작은 글씨 방지 — 줄바꿈 글씨(printf)는 최소 배율을 보장하고, 같은 폭 안에서 줄을 더 나눔
const MIN_TEXT_SCALE := 0.85
func printf(text, x = 0.0, y = 0.0, limit = 100000.0, align = "left", r = 0.0, sx = 1.0, sy = null, ox = 0.0, oy = 0.0) -> void:
	var fsx := float(sx if sx != null else 1.0)
	var fsy := float(sy if sy != null else fsx)
	var flim := float(limit)
	if fsx > 0.0 and fsx < MIN_TEXT_SCALE:
		var k := MIN_TEXT_SCALE / fsx
		flim = flim / k
		fsx = MIN_TEXT_SCALE
		fsy = fsy * k
	_emit("text", [L.tostring(text), float(x), float(y), flim, align if align != null else "left", float(r if r != null else 0.0), fsx, fsy, float(ox if ox != null else 0.0), float(oy if oy != null else 0.0)])


func draw(obj, a = null, b = null, c = null, d = null, e = null, f = null, g = null, h = null) -> void:
	if obj == null:
		return
	if a is LQuad:
		_emit("tex", [obj, a, _n(b), _n(c), _n(d), _n(e, 1.0), f if f != null else _n(e, 1.0), _n(g), _n(h)])
	else:
		_emit("tex", [obj, null, _n(a), _n(b), _n(c), _n(d, 1.0), e if e != null else _n(d, 1.0), _n(f), _n(g)])


static func _n(v, def := 0.0) -> float:
	return def if v == null else float(v)


# ───────── 실제 그리기 ─────────
# v0.23.3 렉: 둥근 모서리 각도(cos·sin)를 한 번만 계산해 둠 (같은 식 · 같은 값)
static var _round_unit := PackedVector2Array()
static func _round_table() -> PackedVector2Array:
	if _round_unit.is_empty():
		var seg := 5
		for base in [-PI / 2, 0.0, PI / 2, PI]:
			for i in seg + 1:
				var ang: float = base + (PI / 2) * float(i) / seg
				_round_unit.append(Vector2(cos(ang), sin(ang)))
	return _round_unit


func _rounded_points(x: float, y: float, w: float, h: float, r: float) -> PackedVector2Array:
	r = minf(r, minf(w, h) * 0.5)
	var u := _round_table()
	var pts := PackedVector2Array()
	pts.resize(24)
	var cxs := [x + w - r, x + w - r, x + r, x + r]
	var cys := [y + r, y + h - r, y + h - r, y + r]
	var k := 0
	for c in 4:
		var cx: float = cxs[c]
		var cy: float = cys[c]
		for i in 6:
			var v := u[k]
			pts[k] = Vector2(cx + v.x * r, cy + v.y * r)
			k += 1
	return pts


func _d_rect(a: Array) -> void:
	var mode = a[0]
	var x: float = a[1]
	var y: float = a[2]
	var w: float = a[3]
	var h: float = a[4]
	var r: float = a[5]
	if w < 0:
		x += w; w = -w
	if h < 0:
		y += h; h = -h
	if w <= 0 or h <= 0:
		return
	if r <= 0.5:
		if mode == "fill":
			RenderingServer.canvas_item_add_rect(_cur, Rect2(x, y, w, h), color)
		else:
			var p := PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h), Vector2(x, y)])
			RenderingServer.canvas_item_add_polyline(_cur, p, PackedColorArray([color]), line_width)
		return
	var pts := _rounded_points(x, y, w, h, r)
	if mode == "fill":
		RenderingServer.canvas_item_add_polygon(_cur, pts, PackedColorArray([color]))
	else:
		pts.append(pts[0])
		RenderingServer.canvas_item_add_polyline(_cur, pts, PackedColorArray([color]), line_width)


func _d_ellipse(a: Array) -> void:
	var mode = a[0]
	var cx: float = a[1]
	var cy: float = a[2]
	var rx: float = a[3]
	var ry: float = a[4]
	if rx <= 0 or ry <= 0:
		return
	if mode == "fill" and rx == ry:
		RenderingServer.canvas_item_add_circle(_cur, Vector2(cx, cy), rx, color)
		return
	var seg := clampi(int(maxf(rx, ry) * 0.6), 16, 64)
	var u := _circle_table(seg)
	var pts := PackedVector2Array()
	pts.resize(seg)
	for i in seg:
		var v := u[i]
		pts[i] = Vector2(cx + v.x * rx, cy + v.y * ry)
	if mode == "fill":
		RenderingServer.canvas_item_add_polygon(_cur, pts, PackedColorArray([color]))
	else:
		pts.append(pts[0])
		RenderingServer.canvas_item_add_polyline(_cur, pts, PackedColorArray([color]), line_width)


# v0.23.3 렉: 원 둘레 점의 cos·sin 을 분할 수별로 한 번만 계산
static var _circle_tables := {}
static func _circle_table(seg: int) -> PackedVector2Array:
	var t = _circle_tables.get(seg)
	if t == null:
		var arr := PackedVector2Array()
		for i in seg:
			var ang := TAU * i / seg
			arr.append(Vector2(cos(ang), sin(ang)))
		_circle_tables[seg] = arr
		t = arr
	return t


func _d_arc(a: Array) -> void:
	var mode = a[0]
	var cx: float = a[1]
	var cy: float = a[2]
	var r: float = a[3]
	var a1: float = a[4]
	var a2: float = a[5]
	var seg := 24
	var pts := PackedVector2Array()
	if mode == "fill":
		pts.append(Vector2(cx, cy))
	for i in seg + 1:
		var ang := a1 + (a2 - a1) * i / seg
		pts.append(Vector2(cx + cos(ang) * r, cy + sin(ang) * r))
	if mode == "fill":
		RenderingServer.canvas_item_add_polygon(_cur, pts, PackedColorArray([color]))
	else:
		RenderingServer.canvas_item_add_polyline(_cur, pts, PackedColorArray([color]), line_width)


func _d_line(a: Array) -> void:
	var pts: PackedVector2Array = a[0]
	if pts.size() < 2:
		return
	RenderingServer.canvas_item_add_polyline(_cur, pts, PackedColorArray([color]), line_width)


func _d_poly(a: Array) -> void:
	var pts: PackedVector2Array = a[1]
	if pts.size() < 3:
		return
	if a[0] == "fill":
		if Geometry2D.triangulate_polygon(pts).is_empty():
			return
		RenderingServer.canvas_item_add_polygon(_cur, pts, PackedColorArray([color]))
	else:
		var p := pts.duplicate()
		p.append(pts[0])
		RenderingServer.canvas_item_add_polyline(_cur, p, PackedColorArray([color]), line_width)


func _d_text(a: Array) -> void:
	var text: String = a[0]
	if text == "":
		return
	var x: float = a[1]
	var y: float = a[2]
	var limit: float = a[3]
	var align: String = a[4]
	var r: float = a[5]
	var sx: float = a[6]
	var sy: float = a[7]
	var ox: float = a[8]
	var oy: float = a[9]
	var f: Font = font.font
	var base_size: int = font.size
	var t := xform * Transform2D(r, Vector2(sx, sy), 0.0, Vector2(x, y)) * Transform2D(0.0, Vector2(-ox, -oy))
	# v0.17: 확대된 글씨를 그대로 늘리지 않고, 화면 크기에 맞는 글자 크기로 다시 그려 선명하게
	var eff := (absf(t.get_scale().x) + absf(t.get_scale().y)) * 0.5
	var size: int = maxi(1, int(round(base_size * eff)))
	var k := float(size) / float(base_size)
	t = t * Transform2D(0.0, Vector2(1.0 / k, 1.0 / k), 0.0, Vector2.ZERO)
	RenderingServer.canvas_item_add_set_transform(_cur, t)
	var asc := f.get_ascent(size)
	if limit < 0:
		var yy := asc
		for ln in text.split("\n"):
			f.draw_string(_cur, Vector2(0, yy), ln, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
			yy += f.get_height(size)
	else:
		var al := HORIZONTAL_ALIGNMENT_LEFT
		match align:
			"center": al = HORIZONTAL_ALIGNMENT_CENTER
			"right": al = HORIZONTAL_ALIGNMENT_RIGHT
			"justify": al = HORIZONTAL_ALIGNMENT_FILL
		# v0.21.5: 한글이 단어 중간에서 끊기지 않게 띄어쓰기 단위로 먼저 줄을 나눔
		f.draw_multiline_string(_cur, Vector2(0, asc), wrap_words(f, size, text, limit * k), al, limit * k, size, -1, color, TEXT_BREAK)
	RenderingServer.canvas_item_add_set_transform(_cur, xform)


func _d_tex(a: Array) -> void:
	var obj = a[0]
	var quad = a[1]
	var x: float = a[2]
	var y: float = a[3]
	var r: float = a[4]
	var sx: float = a[5]
	var sy: float = a[6]
	var ox: float = a[7]
	var oy: float = a[8]
	var t := xform * Transform2D(r, Vector2(sx, sy), 0.0, Vector2(x, y)) * Transform2D(0.0, Vector2(-ox, -oy))
	if obj is LCanvas:
		_replay(obj, t)
		return
	if obj is LBatch:
		_draw_batch(obj, t)
		return
	if not (obj is LImage):
		return
	if obj is LVideo:
		obj.refresh()
	RenderingServer.canvas_item_add_set_transform(_cur, t)
	var tex: Texture2D = obj.tex
	if quad != null:
		var q: LQuad = quad
		RenderingServer.canvas_item_add_texture_rect_region(_cur, Rect2(0, 0, q.w, q.h), tex.get_rid(), Rect2(q.x, q.y, q.w, q.h), color)
	else:
		RenderingServer.canvas_item_add_texture_rect(_cur, Rect2(0, 0, obj.w, obj.h), tex.get_rid(), false, color)
	RenderingServer.canvas_item_add_set_transform(_cur, xform)


# v0.23.3 렉: 스프라이트 배치(풀밭 타일 수백 장)도 한 번 구워 두고 재사용
func _draw_batch(b: LBatch, base: Transform2D) -> void:
	if _baking or host == null or b.entries.is_empty():
		_draw_batch_cmds(b, base)
		return
	if not b.baked_rid.is_valid():
		b.baked_rid = RenderingServer.canvas_item_create()
		_baked[b.baked_rid] = weakref(b)
	if b.baked_ver != b.ver:
		RenderingServer.canvas_item_clear(b.baked_rid)
		var saved_cur := _cur
		var saved_color := color
		var saved_x := xform
		color = Color.WHITE
		xform = Transform2D.IDENTITY
		_cur = b.baked_rid
		_baking = true
		_draw_batch_cmds(b, Transform2D.IDENTITY)
		_baking = false
		_cur = saved_cur
		color = saved_color
		xform = saved_x
		b.baked_ver = b.ver
	_show_baked(b.baked_rid, base)


func _show_baked(rid: RID, base: Transform2D) -> void:
	RenderingServer.canvas_item_set_parent(rid, _cur)
	RenderingServer.canvas_item_set_draw_index(rid, 0)
	RenderingServer.canvas_item_set_transform(rid, base)
	RenderingServer.canvas_item_set_modulate(rid, color)
	RenderingServer.canvas_item_set_material(rid, _add_mat.get_rid() if _blend == "add" else RID())
	RenderingServer.canvas_item_set_visible(rid, true)
	# 이후 그림은 새 아이템에 (구운 것 위에 그려지도록)
	_new_item()


func _draw_batch_cmds(b: LBatch, base: Transform2D) -> void:
	var img: LImage = b.img
	for e in b.entries:
		var q: LQuad = e[0]
		var t := base * Transform2D(float(e[3]), Vector2(e[4], e[5]), 0.0, Vector2(e[1], e[2])) * Transform2D(0.0, Vector2(-e[6], -e[7]))
		RenderingServer.canvas_item_add_set_transform(_cur, t)
		RenderingServer.canvas_item_add_texture_rect_region(_cur, Rect2(0, 0, q.w, q.h), img.tex.get_rid(), Rect2(q.x, q.y, q.w, q.h), color)
	RenderingServer.canvas_item_add_set_transform(_cur, xform)


# v0.23.3 렉: 화면에 그릴 때 캔버스 명령(지형 타일 수천 개)을 매 프레임 다시 보내지 않고,
# 한 번 구운 캔버스 아이템을 지금 그리기 아이템의 자식으로 붙여 같은 순서·위치·색으로 보여 줌
func _replay(c: LCanvas, base: Transform2D) -> void:
	if _baking or host == null or c.cmds.is_empty():
		_replay_cmds(c, base)
		return
	if not c.baked_rid.is_valid():
		c.baked_rid = RenderingServer.canvas_item_create()
		_baked[c.baked_rid] = weakref(c)
	var rid: RID = c.baked_rid
	if c.baked_ver != c.ver:
		RenderingServer.canvas_item_clear(rid)
		var saved_cur := _cur
		var saved_color := color
		color = Color.WHITE
		_cur = rid
		_baking = true
		_replay_cmds(c, Transform2D.IDENTITY)
		_baking = false
		_cur = saved_cur
		color = saved_color
		c.baked_ver = c.ver
	_show_baked(rid, base)


func _replay_cmds(c: LCanvas, base: Transform2D) -> void:
	var saved_color := color
	var saved_x := xform
	var saved_w := line_width
	var saved_f := font
	var tint := color
	for cmd in c.cmds:
		var col: Color = cmd[2]
		color = Color(col.r * tint.r, col.g * tint.g, col.b * tint.b, col.a * tint.a)
		xform = base * cmd[3]
		line_width = cmd[4]
		font = cmd[5]
		RenderingServer.canvas_item_add_set_transform(_cur, xform)
		_dispatch(cmd[0], cmd[1])
	color = saved_color
	xform = saved_x
	line_width = saved_w
	font = saved_f
	RenderingServer.canvas_item_add_set_transform(_cur, xform)
