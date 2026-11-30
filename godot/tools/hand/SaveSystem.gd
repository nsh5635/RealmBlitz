extends Node
## save_system.lua 를 직접 옮긴 것 (Lua 테이블 형태 저장 형식 그대로 유지 → LÖVE 판 저장 파일과 호환)

var FILE := "account_save.dat"
var VERSION := 2
var dirty := false
var autoTimer := 0.0


func _ready() -> void:
	pass


func _lua_init() -> void:
	pass


static func _is_ident(s) -> bool:
	if not (s is String):
		return false
	var re := RegEx.create_from_string("^[A-Za-z_][A-Za-z0-9_]*$")
	return re.search(s) != null


func _ser(v, indent: int, seen: Dictionary) -> String:
	if v is int:
		return str(v)
	if v is float:
		if is_nan(v) or is_inf(v):
			return "0"
		if v == floorf(v):
			return str(int(v))
		return L.format("%.6g", [v])
	if v is bool:
		return "true" if v else "false"
	if v is String:
		return "\"" + v.c_escape() + "\""
	if v is Dictionary:
		if seen.has(v):
			return "nil"
		seen[v] = true
		var pad := "  ".repeat(indent + 1)
		var parts := PackedStringArray(["{"])
		var n := L.length(v)
		for i in range(1, n + 1):
			parts.append(pad + _ser(v[i], indent + 1, seen) + ",")
		var keys := []
		for k in v.keys():
			if (k is int and k >= 1 and k <= n):
				continue
			if v[k] == null:
				continue
			if k is String or k is int or k is float:
				keys.append(k)
		keys.sort_custom(func(a, b): return L.tostring(a) < L.tostring(b))
		for k in keys:
			var val = v[k]
			if val is int or val is float or val is String or val is bool or val is Dictionary:
				var key_str: String = k if _is_ident(k) else "[" + _ser(k, 0, seen) + "]"
				parts.append(pad + key_str + " = " + _ser(val, indent + 1, seen) + ",")
		parts.append("  ".repeat(indent) + "}")
		seen.erase(v)
		return "\n".join(parts)
	return "nil"


func serialize(tbl) -> String:
	return _ser(tbl, 0, {})


# ───────── 데이터 전용 파서 (숫자·문자열·불리언·테이블) ─────────
var _src := ""
var _pos := 0
var _ok := true


func _skip() -> void:
	while _pos < _src.length():
		var c := _src[_pos]
		if c == " " or c == "\t" or c == "\n" or c == "\r":
			_pos += 1
		elif _src.substr(_pos, 2) == "--":
			var e := _src.find("\n", _pos)
			_pos = _src.length() if e < 0 else e + 1
		else:
			break


func _parse_string() -> String:
	var q := _src[_pos]
	_pos += 1
	var out := ""
	while _pos < _src.length():
		var c := _src[_pos]
		if c == q:
			_pos += 1
			return out
		if c == "\\":
			_pos += 1
			var d := _src[_pos]
			match d:
				"n": out += "\n"
				"t": out += "\t"
				"r": out += "\r"
				"\\": out += "\\"
				"\"": out += "\""
				"'": out += "'"
				"\n": out += "\n"
				_:
					if d.is_valid_int():
						var digits := ""
						while _pos < _src.length() and _src[_pos].is_valid_int() and digits.length() < 3:
							digits += _src[_pos]
							_pos += 1
						out += char(digits.to_int() % 256)
						continue
					out += d
			_pos += 1
		else:
			out += c
			_pos += 1
	_ok = false
	return out


func _parse_number():
	var start := _pos
	while _pos < _src.length() and "0123456789+-.eExXabcdefABCDEF".contains(_src[_pos]):
		_pos += 1
	var s := _src.substr(start, _pos - start)
	var n = L.tonumber(s)
	if n == null:
		_ok = false
		return 0
	return n


func _parse_table() -> Dictionary:
	_pos += 1  # {
	var t := {}
	var idx := 1
	while true:
		_skip()
		if _pos >= _src.length():
			_ok = false
			return t
		if _src[_pos] == "}":
			_pos += 1
			return t
		var key = null
		if _src[_pos] == "[":
			_pos += 1
			_skip()
			key = _parse_value()
			_skip()
			if _src[_pos] != "]":
				_ok = false
				return t
			_pos += 1
			_skip()
			if _src[_pos] != "=":
				_ok = false
				return t
			_pos += 1
		else:
			var m := RegEx.create_from_string("^[A-Za-z_][A-Za-z0-9_]*\\s*=(?!=)").search(_src.substr(_pos, 80))
			if m != null:
				var name_m := RegEx.create_from_string("^[A-Za-z_][A-Za-z0-9_]*").search(_src.substr(_pos, 80))
				key = name_m.get_string()
				_pos += m.get_end()
		_skip()
		var val = _parse_value()
		if not _ok:
			return t
		if key == null:
			t[idx] = val
			idx += 1
		elif val != null:
			t[L.k(key)] = val
		_skip()
		if _pos < _src.length() and (_src[_pos] == "," or _src[_pos] == ";"):
			_pos += 1
	return t


func _parse_value():
	_skip()
	if _pos >= _src.length():
		_ok = false
		return null
	var c := _src[_pos]
	if c == "{":
		return _parse_table()
	if c == "\"" or c == "'":
		return _parse_string()
	if _src.substr(_pos, 4) == "true":
		_pos += 4
		return true
	if _src.substr(_pos, 5) == "false":
		_pos += 5
		return false
	if _src.substr(_pos, 3) == "nil":
		_pos += 3
		return null
	if c == "-" or c.is_valid_int() or c == ".":
		return _parse_number()
	_ok = false
	return null


func parse(src):
	if not (src is String):
		return null
	_src = src
	_pos = 0
	_ok = true
	_skip()
	if _src.substr(_pos, 6) == "return":
		_pos += 6
	var r = _parse_value()
	if _ok and r is Dictionary:
		return r
	return null


func _merge(dst: Dictionary, src: Dictionary) -> void:
	for k in src.keys():
		var v = src[k]
		if v is Dictionary and dst.get(k) is Dictionary and L.length(v) == 0 and not v.is_empty() and not dst[k].is_empty() and L.length(dst[k]) == 0:
			_merge(dst[k], v)
		else:
			dst[k] = v


func load_(Account) -> bool:
	if LOV.filesystem_getInfo(FILE) == null:
		return false
	var content = LOV.filesystem_read(FILE)
	if content == null:
		return false
	var data = parse(content)
	if data == null:
		LOV.filesystem_write(FILE + ".broken", content)
		return false
	_merge(Account, data)
	Account["saveVersion"] = VERSION
	return true


func save(Account) -> bool:
	Account["saveVersion"] = VERSION
	Account["lastSavedAt"] = L.time_()
	var content := "return " + serialize(Account) + "\n"
	var tmp := FILE + ".tmp"
	var ok: bool = LOV.filesystem_write(tmp, content)
	if ok:
		LOV.filesystem_write(FILE, content)
		LOV.filesystem_remove(tmp)
	dirty = false
	return ok


func markDirty() -> void:
	dirty = true


func update_(Account, dt) -> void:
	if not dirty:
		return
	autoTimer += dt
	if autoTimer >= 1.5:
		autoTimer = 0
		save(Account)


func reset() -> void:
	LOV.filesystem_remove(FILE)
