extends Node
## Lua 호환 런타임 (자동 로드 "L")
## LÖVE(Lua) 코드를 GDScript 로 옮길 때 Lua 의미(1부터 시작하는 테이블, nil/참거짓, 문자열 규칙)를 맞추기 위한 도우미

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


# ───────── 참/거짓 (Lua 는 nil 과 false 만 거짓) ─────────
static func t(v) -> bool:
	return not (v == null or (v is bool and v == false))


# ───────── 테이블 ─────────
## 정수 값 실수 → 정수 키로 통일 (1.0 과 1 을 같은 키로)
static func k(key):
	if key is float and key == floorf(key) and absf(key) < 9.0e15:
		return int(key)
	return key


static func ix(tbl, key):
	if tbl is Dictionary:
		return tbl.get(k(key))
	if tbl is Object:
		return tbl.get(key)
	if tbl is String:
		return null
	if tbl == null:
		push_error("nil 값의 필드 '" + str(key) + "' 에 접근")
	return null


static func setk(tbl, key, val) -> void:
	key = k(key)
	if tbl is Dictionary:
		if val == null:
			tbl.erase(key)
		else:
			tbl[key] = val
	elif tbl is Object:
		tbl.set(key, val)
	else:
		push_error("테이블이 아닌 값에 대입: " + str(key))


## 배열 길이 (#t) — 1 부터 연속된 정수 키 개수
static func length(v) -> int:
	if v is Dictionary:
		var n := 0
		while v.get(n + 1) != null:
			n += 1
		return n
	if v is String:
		return v.to_utf8_buffer().size()
	if v is Array:
		return v.size()
	push_error("길이를 구할 수 없는 값: " + str(v))
	return 0


static func ipairs(tbl) -> Array:
	var out := []
	if tbl == null:
		push_error("ipairs(nil)")
		return out
	var i := 1
	while tbl.get(i) != null:
		out.append(i)
		i += 1
	return out


static func pairs(tbl) -> Array:
	var out := []
	if tbl is Dictionary:
		for key in tbl.keys():
			if tbl[key] != null:
				out.append(key)
	elif tbl == null:
		push_error("pairs(nil)")
	return out


## 배열 리터럴 { a, b, c } → {1:a, 2:b, 3:c}
static func arr(items: Array) -> Dictionary:
	var d := {}
	var i := 1
	for it in items:
		if it != null:
			d[i] = it
		i += 1
	return d


static func tinsert(tbl: Dictionary, a, b = null, three := false) -> void:
	if not three:
		tbl[length(tbl) + 1] = a
		return
	var pos: int = k(a)
	var n := length(tbl)
	var i := n
	while i >= pos:
		tbl[i + 1] = tbl[i]
		i -= 1
	tbl[pos] = b


static func tremove(tbl: Dictionary, pos = null):
	var n := length(tbl)
	if n == 0:
		return null
	var p: int = n if pos == null else k(pos)
	var v = tbl.get(p)
	var i := p
	while i < n:
		tbl[i] = tbl[i + 1]
		i += 1
	tbl.erase(n)
	return v


static func next_(tbl, key = null):
	if not (tbl is Dictionary):
		return null
	var found := key == null
	for k2 in tbl.keys():
		if tbl[k2] == null:
			continue
		if found:
			return k2
		if k2 == key:
			found = true
	return null


static func tconcat(tbl: Dictionary, sep := "") -> String:
	var parts := PackedStringArray()
	for i in range(1, length(tbl) + 1):
		parts.append(tostring(tbl[i]))
	return sep.join(parts)


static func tsort(tbl: Dictionary, cmp = null) -> void:
	var n := length(tbl)
	var a := []
	for i in range(1, n + 1):
		a.append(tbl[i])
	if cmp == null:
		a.sort()
	else:
		a.sort_custom(func(x, y): return t(cmp.call(x, y)))
	for i in n:
		tbl[i + 1] = a[i]


static func unpack(tbl) -> Array:
	var out := []
	for i in range(1, length(tbl) + 1):
		out.append(tbl[i])
	return out


## 깊은 복사가 아닌 얕은 복사 (Lua 테이블 참조 의미 유지용으로는 사용하지 않음)
static func copy(tbl):
	return tbl.duplicate() if tbl is Dictionary else tbl


# ───────── 숫자 ─────────
static func num(v):
	if v is int or v is float:
		return v
	return tonumber(v)


static func div(a, b) -> float:
	return float(a) / float(b)


static func mod(a, b):
	if a is int and b is int:
		return posmod(a, b)
	return a - floorf(float(a) / float(b)) * b


static func floor_(x):
	return int(floorf(x)) if absf(x) < 9.0e15 else floorf(x)


static func ceil_(x):
	return int(ceilf(x)) if absf(x) < 9.0e15 else ceilf(x)


static func irange(a, b, step = 1) -> Array:
	var out := []
	if step is int and a is int and b is int:
		if step > 0:
			return range(a, b + 1, step)
		return range(a, b - 1, step)
	var x = a
	if step > 0:
		while x <= b:
			out.append(k(x))
			x += step
	else:
		while x >= b:
			out.append(k(x))
			x += step
	return out


func random(a = null, b = null):
	if a == null:
		return _rng.randf()
	if b == null:
		return _rng.randi_range(1, int(a))
	return _rng.randi_range(int(a), int(b))


func randomseed(s) -> void:
	_rng.seed = int(s)


static func tonumber(v):
	if v is int or v is float:
		return v
	if v is String:
		var s: String = v.strip_edges()
		if s.is_valid_int():
			return s.to_int()
		if s.is_valid_float():
			return s.to_float()
		if s.begins_with("0x") and s.substr(2).is_valid_hex_number():
			return s.substr(2).hex_to_int()
	return null


# ───────── 문자열 ─────────
static func tostring(v) -> String:
	if v == null:
		return "nil"
	if v is bool:
		return "true" if v else "false"
	if v is int:
		return str(v)
	if v is float:
		if is_inf(v):
			return "inf" if v > 0 else "-inf"
		if v == floorf(v) and absf(v) < 1.0e15:
			return str(int(v))
		return _g14(v)
	if v is String:
		return v
	if v is Dictionary:
		return "table"
	return str(v)


static func _g14(v: float) -> String:
	var s := String.num(v, 14)
	if s.contains("."):
		s = s.rstrip("0").rstrip(".")
	return s


static func cat(a, b) -> String:
	if a == null or b == null:
		push_error("nil 값과 문자열 연결")
	return tostring(a) + tostring(b)


static func type_(v) -> String:
	if v == null:
		return "nil"
	if v is bool:
		return "boolean"
	if v is int or v is float:
		return "number"
	if v is String:
		return "string"
	if v is Dictionary:
		return "table"
	if v is Callable:
		return "function"
	return "userdata"


## Lua string.format 의 자주 쓰는 형식만 지원 (%d %s %f %g %x %q %%)
static func format(fmt: String, args: Array) -> String:
	var out := ""
	var ai := 0
	var i := 0
	var n := fmt.length()
	while i < n:
		var c := fmt[i]
		if c != "%":
			out += c
			i += 1
			continue
		if i + 1 < n and fmt[i + 1] == "%":
			out += "%"
			i += 2
			continue
		var j := i + 1
		while j < n and "-+ #0123456789.".contains(fmt[j]):
			j += 1
		if j >= n:
			break
		var spec := fmt.substr(i, j - i + 1)
		var conv := fmt[j]
		var arg = args[ai] if ai < args.size() else null
		ai += 1
		if arg == null and conv != "s" and conv != "q":
			arg = 0
		match conv:
			"d", "i":
				var iv = L.tonumber(arg) if arg is String else arg
				out += (spec.substr(0, spec.length() - 1) + "d") % int(floorf(float(iv)) if iv is float else (iv if iv is int else 0))
			"s":
				out += (spec) % tostring(arg)
			"f", "F", "e", "E":
				out += spec % float(arg)
			"g", "G":
				var prec := 6
				var dot := spec.find(".")
				if dot >= 0:
					prec = int(spec.substr(dot + 1, spec.length() - dot - 2))
				var fv := float(arg)
				if fv == floorf(fv) and absf(fv) < 1.0e15:
					out += str(int(fv))
				else:
					var s := String.num(fv, prec)
					out += s
			"x", "X":
				var hx := "%x" % int(arg)
				out += hx.to_upper() if conv == "X" else hx
			"q":
				out += "\"" + tostring(arg).c_escape() + "\""
			"c":
				out += char(int(arg))
			_:
				out += spec
		i = j + 1
	return out


static func _bytes(s: String) -> PackedByteArray:
	return s.to_utf8_buffer()


## string.sub — Lua 처럼 바이트 단위, 1부터, 음수는 뒤에서
static func ssub(s: String, i = 1, j = -1) -> String:
	var b := _bytes(s)
	var n := b.size()
	var a: int = int(i)
	var e: int = int(j)
	if a < 0:
		a = n + a + 1
	if e < 0:
		e = n + e + 1
	a = maxi(a, 1)
	e = mini(e, n)
	if a > e:
		return ""
	return b.slice(a - 1, e).get_string_from_utf8()


static func srep(s: String, n) -> String:
	return s.repeat(maxi(0, int(n)))


static func supper(s: String) -> String:
	return s.to_upper()


static func slower(s: String) -> String:
	return s.to_lower()


static func schar(code) -> String:
	return char(int(code))


static func sbyte(s: String, i = 1) -> int:
	var b := _bytes(s)
	var p: int = int(i)
	if p < 1 or p > b.size():
		return 0
	return b[p - 1]


# ── Lua 패턴 → 정규식 (자주 쓰는 형태만) ──
static func _lua_pat_to_regex(p: String) -> String:
	var out := ""
	var i := 0
	var n := p.length()
	while i < n:
		var c := p[i]
		if c == "%" and i + 1 < n:
			var d := p[i + 1]
			match d:
				"a": out += "[A-Za-z]"
				"d": out += "[0-9]"
				"s": out += "\\s"
				"w": out += "[A-Za-z0-9]"
				"l": out += "[a-z]"
				"u": out += "[A-Z]"
				"p": out += "[\\p{P}]"
				"c": out += "[\\x00-\\x1f]"
				"x": out += "[0-9A-Fa-f]"
				"A": out += "[^A-Za-z]"
				"D": out += "[^0-9]"
				"S": out += "\\S"
				"W": out += "[^A-Za-z0-9]"
				_:
					out += "\\" + d if not d.is_valid_identifier() else d
			i += 2
			continue
		if c == "-":
			out += "*?"
		elif c == "[":
			# 문자 클래스 안의 %x 처리
			var j := i + 1
			var cls := "["
			while j < n and p[j] != "]":
				if p[j] == "%" and j + 1 < n:
					var d2 := p[j + 1]
					match d2:
						"a": cls += "A-Za-z"
						"d": cls += "0-9"
						"s": cls += "\\s"
						"w": cls += "A-Za-z0-9"
						_: cls += "\\" + d2
					j += 2
				else:
					if p[j] == "\\":
						cls += "\\\\"
					else:
						cls += p[j]
					j += 1
			cls += "]"
			out += cls
			i = j + 1
			continue
		elif c in ["\\", "{", "}", "|"]:
			out += "\\" + c
		else:
			out += c
		i += 1
	return out


static func sfind(s: String, pat: String, init = 1, plain = false):
	var start: int = maxi(0, int(init) - 1)
	if plain:
		var p := s.find(pat, start)
		if p < 0:
			return [null, null]
		return [p + 1, p + pat.length()]
	var re := RegEx.create_from_string(_lua_pat_to_regex(pat))
	var m := re.search(s, start)
	if m == null:
		return [null, null]
	var res := [m.get_start() + 1, m.get_end()]
	for gi in range(1, m.get_group_count() + 1):
		res.append(m.get_string(gi))
	return res


static func smatch(s: String, pat: String, init = 1):
	var re := RegEx.create_from_string(_lua_pat_to_regex(pat))
	var m := re.search(s, maxi(0, int(init) - 1))
	if m == null:
		return null
	if m.get_group_count() == 0:
		return m.get_string()
	if m.get_group_count() == 1:
		return m.get_string(1)
	var out := []
	for gi in range(1, m.get_group_count() + 1):
		out.append(m.get_string(gi))
	return out


static func sgsub(s: String, pat: String, repl, limit = -1):
	var re := RegEx.create_from_string(_lua_pat_to_regex(pat))
	var out := ""
	var last := 0
	var count := 0
	for m in re.search_all(s):
		if limit >= 0 and count >= limit:
			break
		out += s.substr(last, m.get_start() - last)
		var whole := m.get_string()
		var cap := m.get_string(1) if m.get_group_count() >= 1 else whole
		if repl is String:
			var r: String = repl
			r = r.replace("%0", whole).replace("%1", cap)
			out += r
		elif repl is Dictionary:
			var v = repl.get(cap)
			out += tostring(v) if t(v) else whole
		elif repl is Callable:
			var v = repl.call(cap)
			out += tostring(v) if t(v) else whole
		last = m.get_end()
		count += 1
	out += s.substr(last)
	return [out, count]


# ───────── 기타 ─────────
func time_() -> int:
	return int(Time.get_unix_time_from_system())


func clock() -> float:
	return Time.get_ticks_msec() / 1000.0


func date(fmt := "%c"):
	var d := Time.get_datetime_dict_from_system()
	if fmt == "*t":
		return {"year": d.year, "month": d.month, "day": d.day, "hour": d.hour, "min": d.minute, "sec": d.second}
	return fmt.replace("%Y", "%04d" % d.year).replace("%m", "%02d" % d.month).replace("%d", "%02d" % d.day) \
		.replace("%H", "%02d" % d.hour).replace("%M", "%02d" % d.minute).replace("%S", "%02d" % d.second)


static func pcall(fn: Callable, args: Array = []) -> Array:
	var r = fn.callv(args)
	return [r != null, r]


static func lmax(a, b, c = null, d = null):
	var m = a if a > b else b
	if c != null and c > m:
		m = c
	if d != null and d > m:
		m = d
	return m


static func lmin(a, b, c = null, d = null):
	var m = a if a < b else b
	if c != null and c < m:
		m = c
	if d != null and d < m:
		m = d
	return m
