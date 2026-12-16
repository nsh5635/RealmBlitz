extends Node
## haptics.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var on
var queue
var last
var count
var PATTERNS
var GAP
var prevHp


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	on = true
	queue = {}
	last = {}
	count = {}
	PATTERNS = {"tap": {1: {1: 0, 2: 25}}, "nav": {1: {1: 0, 2: 35}}, "deploy": {1: {1: 0, 2: 70}}, "dialTick": {1: {1: 0, 2: 25}}, "dialRelease": {1: {1: 0, 2: 40}}, "scrollTick": {1: {1: 0, 2: 22}}, "scrollEdge": {1: {1: 0, 2: 60}}, "skill": {1: {1: 0, 2: 130}}, "bigSkill": {1: {1: 0, 2: 180}}, "hit": {1: {1: 0, 2: 45}}, "towerDown": {1: {1: 0, 2: 180}, 2: {1: 0.2, 2: 300}}, "myTowerDown": {1: {1: 0, 2: 350}}, "win": {1: {1: 0, 2: 110}, 2: {1: 0.18, 2: 110}, 3: {1: 0.36, 2: 450}}, "lose": {1: {1: 0, 2: 500}, 2: {1: 0.65, 2: 150}}, "chest": {1: {1: 0, 2: 180}}, "chestBig": {1: {1: 0, 2: 250}, 2: {1: 0.3, 2: 500}}, "toggle": {1: {1: 0, 2: 200}}}
	GAP = {"tap": 0.06, "nav": 0.06, "dialTick": 0.04, "hit": 0.35, "deploy": 0.08, "scrollTick": 0.05, "scrollEdge": 0.3}
	prevHp = null

func pulse(ms = null, _x1 = null, _x2 = null, _x3 = null):
	LOV.system_vibrate(L.div(ms, 1000))

func play(name = null, _x1 = null, _x2 = null, _x3 = null):
	if (not L.t(on)):
		return
	var p = PATTERNS.get(L.k(name))
	if (not L.t(p)):
		return
	var now = LOV.timer_getTime()
	var gap = GAP.get(L.k(name))
	if ((L.t(gap) and L.t(last.get(L.k(name)))) and ((now - last.get(L.k(name))) < gap)):
		return
	last[L.k(name)] = now
	count[L.k(name)] = ((count.get(L.k(name)) if L.t(count.get(L.k(name))) else 0) + 1)
	for _u in L.ipairs(p):
		var step_ = p[_u]
		if (step_.get(1) <= 0):
			pulse(step_.get(2))
		else:
			L.tinsert(queue, {"at": (now + step_.get(1)), "ms": step_.get(2)})

func update_(_x1 = null, _x2 = null, _x3 = null):
	if (L.length(queue) == 0):
		return
	var now = LOV.timer_getTime()
	for i in L.irange(L.length(queue), 1, (-1)):
		var q = queue.get(L.k(i))
		if (q.get("at") <= now):
			if L.t(on):
				pulse(q.get("ms"))
			L.tremove(queue, i)

func watchHp(total = null, _x1 = null, _x2 = null, _x3 = null):
	if (L.t(prevHp) and (total < prevHp)):
		play("hit")
	prevHp = total

func resetWatch(_x1 = null, _x2 = null, _x3 = null):
	prevHp = null

