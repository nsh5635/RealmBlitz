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
	PATTERNS = {"tap": {1: {1: 0, 2: 8}}, "nav": {1: {1: 0, 2: 12}}, "deploy": {1: {1: 0, 2: 30}}, "dialTick": {1: {1: 0, 2: 10}}, "dialRelease": {1: {1: 0, 2: 15}}, "skill": {1: {1: 0, 2: 60}}, "bigSkill": {1: {1: 0, 2: 80}}, "hit": {1: {1: 0, 2: 18}}, "towerDown": {1: {1: 0, 2: 90}, 2: {1: 0.14, 2: 150}}, "myTowerDown": {1: {1: 0, 2: 170}}, "win": {1: {1: 0, 2: 50}, 2: {1: 0.12, 2: 50}, 3: {1: 0.26, 2: 220}}, "lose": {1: {1: 0, 2: 260}, 2: {1: 0.4, 2: 70}}, "chest": {1: {1: 0, 2: 80}}, "chestBig": {1: {1: 0, 2: 120}, 2: {1: 0.18, 2: 250}}, "toggle": {1: {1: 0, 2: 80}}}
	GAP = {"tap": 0.06, "nav": 0.06, "dialTick": 0.04, "hit": 0.35, "deploy": 0.08}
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

