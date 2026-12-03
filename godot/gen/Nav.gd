extends Node
## pathfinding.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var CELL
var UNIT_RADIUS
var cols
var rows
var blocked
var ready_
var version
var floor_
var sqrt_
var abs_
var min_
var max_
var DIRS
var budget
var BUDGET_PER_FRAME


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	CELL = 16
	UNIT_RADIUS = 12
	var __a1 = 0
	var __a2 = 0
	cols = __a1
	rows = __a2
	blocked = {}
	ready_ = false
	version = 0
	floor_ = Callable(L, "floor_")
	sqrt_ = (func(a): return sqrt(a))
	abs_ = (func(a): return abs(a))
	min_ = Callable(L, "lmin")
	max_ = Callable(L, "lmax")
	DIRS = {1: {1: 1, 2: 0, 3: 1}, 2: {1: (-1), 2: 0, 3: 1}, 3: {1: 0, 2: 1, 3: 1}, 4: {1: 0, 2: (-1), 3: 1}, 5: {1: 1, 2: 1, 3: 1.4142}, 6: {1: 1, 2: (-1), 3: 1.4142}, 7: {1: (-1), 2: 1, 3: 1.4142}, 8: {1: (-1), 2: (-1), 3: 1.4142}}

func idx(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	return ((r * cols) + c)

func toCell(x = null, y = null, _x1 = null, _x2 = null, _x3 = null):
	return [floor_.call(L.div(x, CELL)), floor_.call(L.div(y, CELL))]

func cellCenter(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	return [((c + 0.5) * CELL), ((r + 0.5) * CELL)]

func isBlockedCell(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
	if ((((c < 0) or (r < 0)) or (c >= cols)) or (r >= rows)):
		return true
	return (blocked.get(L.k(idx(c, r))) == true)

func build(obstacles = null, mapW = null, mapH = null, minY = null, maxY = null, _x1 = null, _x2 = null, _x3 = null):
	cols = L.ceil_(L.div(mapW, CELL))
	rows = L.ceil_(L.div(mapH, CELL))
	blocked = {}
	var cs = CELL
	var pad = (UNIT_RADIUS + (cs * 0.35))
	for _u in L.ipairs(obstacles):
		var o = obstacles[_u]
		if L.t(o.get("rect")):
			var __m = toCell((o.get("x") - pad), (o.get("y") - pad))
			var c0 = __m[0] if __m.size() > 0 else null
			var r0 = __m[1] if __m.size() > 1 else null
			var __m_2 = toCell(((o.get("x") + o.get("w")) + pad), ((o.get("y") + o.get("h")) + pad))
			var c1 = __m_2[0] if __m_2.size() > 0 else null
			var r1 = __m_2[1] if __m_2.size() > 1 else null
			for r in L.irange(max_.call(0, r0), min_.call((rows - 1), r1), 1):
				for c in L.irange(max_.call(0, c0), min_.call((cols - 1), c1), 1):
					var __m_3 = cellCenter(c, r)
					var cx = __m_3[0] if __m_3.size() > 0 else null
					var cy = __m_3[1] if __m_3.size() > 1 else null
					if ((((cx > (o.get("x") - pad)) and (cx < ((o.get("x") + o.get("w")) + pad))) and (cy > (o.get("y") - pad))) and (cy < ((o.get("y") + o.get("h")) + pad))):
						blocked[L.k(idx(c, r))] = true
			continue
		var rr = (o.get("r") + pad)
		var __m_4 = toCell((o.get("x") - rr), (o.get("y") - rr))
		var c0_2 = __m_4[0] if __m_4.size() > 0 else null
		var r0_2 = __m_4[1] if __m_4.size() > 1 else null
		var __m_5 = toCell((o.get("x") + rr), (o.get("y") + rr))
		var c1_2 = __m_5[0] if __m_5.size() > 0 else null
		var r1_2 = __m_5[1] if __m_5.size() > 1 else null
		for r_2 in L.irange(max_.call(0, r0_2), min_.call((rows - 1), r1_2), 1):
			for c_2 in L.irange(max_.call(0, c0_2), min_.call((cols - 1), c1_2), 1):
				var __m_6 = cellCenter(c_2, r_2)
				var cx_2 = __m_6[0] if __m_6.size() > 0 else null
				var cy_2 = __m_6[1] if __m_6.size() > 1 else null
				var dx = (cx_2 - o.get("x"))
				var dy = (cy_2 - o.get("y"))
				if (((dx * dx) + (dy * dy)) < (rr * rr)):
					blocked[L.k(idx(c_2, r_2))] = true
	for r_3 in range(0, int((rows - 1)) + 1):
		var __m_7 = cellCenter(0, r_3)
		var _u_2 = __m_7[0] if __m_7.size() > 0 else null
		var cy_3 = __m_7[1] if __m_7.size() > 1 else null
		if ((cy_3 < minY) or (cy_3 > maxY)):
			for c_3 in range(0, int((cols - 1)) + 1):
				blocked[L.k(idx(c_3, r_3))] = true
	ready_ = true
	version = (version + 1)

func lineClear(x1 = null, y1 = null, x2 = null, y2 = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(ready_)):
		return true
	var dx = (x2 - x1)
	var dy = (y2 - y1)
	var dist = sqrt_.call(((dx * dx) + (dy * dy)))
	var steps = L.ceil_(L.div(dist, (CELL * 0.5)))
	if (steps < 1):
		return true
	var CELL_2 = CELL
	var cols_2 = cols
	var rows_2 = rows
	var blocked_2 = blocked
	for i in range(1, int(steps) + 1):
		var t = L.div(i, steps)
		var c = floor_.call(L.div((x1 + (dx * t)), CELL_2))
		var r = floor_.call(L.div((y1 + (dy * t)), CELL_2))
		if ((((c < 0) or (r < 0)) or (c >= cols_2)) or (r >= rows_2)):
			return false
		if (blocked_2.get(L.k(((r * cols_2) + c))) == true):
			return false
	return true

func nearestOpen(c = null, r = null, maxRing = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(isBlockedCell(c, r))):
		return [c, r]
	for ring in range(1, int((maxRing if L.t(maxRing) else 12)) + 1):
		var best = null
		var bestD = null
		for dr in L.irange((-ring), ring, 1):
			for dc in L.irange((-ring), ring, 1):
				if ((max_.call(abs_.call(dc), abs_.call(dr)) == ring) and (not L.t(isBlockedCell((c + dc), (r + dr))))):
					var d = ((dc * dc) + (dr * dr))
					if ((not L.t(bestD)) or (d < bestD)):
						bestD = d
						best = {1: (c + dc), 2: (r + dr)}
		if L.t(best):
			return [best.get(1), best.get(2)]
	return [null, null]

func heapPush(h = null, node = null, f = null, _x1 = null, _x2 = null, _x3 = null):
	var n = (h.get("n") + 1)
	h["n"] = n
	h[L.k(n)] = {1: node, 2: f}
	while (n > 1):
		var p = floor_.call(L.div(n, 2))
		if (h.get(L.k(p)).get(2) <= h.get(L.k(n)).get(2)):
			break
		var __a3 = h.get(L.k(n))
		var __a4 = h.get(L.k(p))
		h[L.k(p)] = __a3
		h[L.k(n)] = __a4
		n = p

func heapPop(h = null, _x1 = null, _x2 = null, _x3 = null):
	var top = h.get(1)
	var cnt = h.get("n")
	var last = h.get(L.k(cnt))
	h[L.k(cnt)] = null
	cnt = (cnt - 1)
	h["n"] = cnt
	if (cnt > 0):
		h[1] = last
		var n = 1
		while true:
			var l = (n * 2)
			var r = ((n * 2) + 1)
			var s = n
			if ((l <= cnt) and (h.get(L.k(l)).get(2) < h.get(L.k(s)).get(2))):
				s = l
			if ((r <= cnt) and (h.get(L.k(r)).get(2) < h.get(L.k(s)).get(2))):
				s = r
			if (s == n):
				break
			var __a5 = h.get(L.k(n))
			var __a6 = h.get(L.k(s))
			h[L.k(s)] = __a5
			h[L.k(n)] = __a6
			n = s
	return top.get(1)

func findPath(sx = null, sy = null, tx = null, ty = null, maxNodes = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(ready_)):
		return null
	var __m = toCell(sx, sy)
	var sc = __m[0] if __m.size() > 0 else null
	var sr = __m[1] if __m.size() > 1 else null
	var __m7 = nearestOpen(sc, sr, 4)
	sc = (__m7[0] if __m7.size() > 0 else null)
	sr = (__m7[1] if __m7.size() > 1 else null)
	if (not L.t(sc)):
		return null
	var __m_2 = toCell(tx, ty)
	var gc = __m_2[0] if __m_2.size() > 0 else null
	var gr = __m_2[1] if __m_2.size() > 1 else null
	var goalBlocked = isBlockedCell(gc, gr)
	var __m8 = nearestOpen(gc, gr, 10)
	gc = (__m8[0] if __m8.size() > 0 else null)
	gr = (__m8[1] if __m8.size() > 1 else null)
	if (not L.t(gc)):
		return null
	var cols_2 = cols
	var startI = idx(sc, sr)
	var goalI = idx(gc, gr)
	var open = {"n": 0}
	var g = {L.k(startI): 0}
	var came = {}
	var closed = {}
	var h = func(c = null, r = null, _x1 = null, _x2 = null, _x3 = null):
		var dc = abs_.call((c - gc))
		var dr = abs_.call((r - gr))
		return ((dc + dr) + ((1.4142 - 2) * min_.call(dc, dr)))
	heapPush(open, startI, h.call(sc, sr))
	var limit = (maxNodes if L.t(maxNodes) else 2500)
	var expanded = 0
	var found = false
	while (open.get("n") > 0):
		var cur = heapPop(open)
		if (cur == goalI):
			found = true
			break
		if (not L.t(closed.get(L.k(cur)))):
			closed[L.k(cur)] = true
			expanded = (expanded + 1)
			if (expanded > limit):
				break
			var c = L.mod(cur, cols_2)
			var r = floor_.call(L.div(cur, cols_2))
			var gcur = g.get(L.k(cur))
			for _u in L.ipairs(DIRS):
				var d = DIRS[_u]
				var nc = (c + d.get(1))
				var nr = (r + d.get(2))
				if (not L.t(isBlockedCell(nc, nr))):
					if ((d.get(3) == 1) or ((not L.t(isBlockedCell((c + d.get(1)), r))) and (not L.t(isBlockedCell(c, (r + d.get(2))))))):
						var ni = idx(nc, nr)
						var ng = (gcur + d.get(3))
						if ((not L.t(closed.get(L.k(ni)))) and ((not L.t(g.get(L.k(ni)))) or (ng < g.get(L.k(ni))))):
							g[L.k(ni)] = ng
							came[L.k(ni)] = cur
							heapPush(open, ni, (ng + h.call(nc, nr)))
	if (not L.t(found)):
		return null
	var rev = {}
	var nRev = 0
	var cur_2 = goalI
	while L.t(cur_2):
		nRev = (nRev + 1)
		rev[L.k(nRev)] = cur_2
		cur_2 = came.get(L.k(cur_2))
	var pts = {}
	var nPts = 0
	for k in L.irange(nRev, 1, (-1)):
		var ci = rev.get(L.k(k))
		var __m_3 = cellCenter(L.mod(ci, cols_2), floor_.call(L.div(ci, cols_2)))
		var cx = __m_3[0] if __m_3.size() > 0 else null
		var cy = __m_3[1] if __m_3.size() > 1 else null
		nPts = (nPts + 1)
		pts[L.k(nPts)] = {"x": cx, "y": cy}
	if (not L.t(goalBlocked)):
		pts[L.k(nPts)] = {"x": tx, "y": ty}
	var smooth = {}
	var ax = sx
	var ay = sy
	var i = 1
	while (i <= nPts):
		var j = nPts
		while ((j > i) and (not L.t(lineClear(ax, ay, pts.get(L.k(j)).get("x"), pts.get(L.k(j)).get("y"))))):
			j = (j - 1)
		L.tinsert(smooth, pts.get(L.k(j)))
		var __a9 = pts.get(L.k(j)).get("x")
		var __a10 = pts.get(L.k(j)).get("y")
		ax = __a9
		ay = __a10
		i = (j + 1)
	smooth["short"] = goalBlocked
	return smooth

