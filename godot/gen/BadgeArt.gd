extends Node
## badge_art.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var LIST
var DEFAULT
var SRC_W
var SRC_H
var BANNER_W
var TOP
var imgs


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	LIST = {1: {"id": "b01", "name": "왕국 기사"}, 2: {"id": "b02", "name": "숲의 명궁"}, 3: {"id": "b03", "name": "대마법사"}, 4: {"id": "b04", "name": "그림자 단검"}, 5: {"id": "b05", "name": "철벽 창병"}, 6: {"id": "b06", "name": "투기장 챔피언"}, 7: {"id": "b07", "name": "성기사단"}, 8: {"id": "b08", "name": "붉은 광전사"}, 9: {"id": "b09", "name": "바다 검객"}, 10: {"id": "b10", "name": "북방 창기병"}}
	DEFAULT = "b01"
	SRC_W = 470
	SRC_H = 162
	BANNER_W = 452
	TOP = 8
	imgs = {}

func indexOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	for i in L.ipairs(LIST):
		var b = LIST[i]
		if (b.get("id") == id):
			return i
	return 1

func current(Account = null, _x1 = null, _x2 = null, _x3 = null):
	var id = (Account.get("badgeId") if L.t(Account) else Account)
	var i = indexOf(id)
	return LIST.get(L.k(i)).get("id")

func nameOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	return LIST.get(L.k(indexOf(id))).get("name")

func imageOf(id = null, _x1 = null, _x2 = null, _x3 = null):
	var i = indexOf(id)
	if (imgs.get(L.k(i)) == null):
		imgs[L.k(i)] = false
		var path = L.format("art/ui_kit/badges/badge_%02d.png", [i])
		if L.t(LOV.filesystem_getInfo(path)):
			var __m = L.pcall(Callable(LG, "newImage"), [path])
			var ok = __m[0] if __m.size() > 0 else null
			var im = __m[1] if __m.size() > 1 else null
			if (L.t(ok) and L.t(im)):
				imgs[L.k(i)] = im
	return imgs.get(L.k(i))

func draw_(id = null, x = null, y = null, bannerW = null, alpha = null, _x1 = null, _x2 = null, _x3 = null):
	var im = imageOf(id)
	if (not L.t(im)):
		return 1
	var s = L.div(bannerW, BANNER_W)
	var k = L.div((s * SRC_W), im.getWidth())
	LG.setColor(1, 1, 1, (alpha if L.t(alpha) else 1))
	LG.draw(im, x, (y - (TOP * s)), 0, k, k)
	return s

