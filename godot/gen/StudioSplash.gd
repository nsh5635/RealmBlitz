extends Node
## studio_splash.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var VIDEO
var LEN
var FADE
var SKIP_FADE
var MAX_WAIT
var state
var video
var started
var createdAt
var startAt
var endAt


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	VIDEO = "video/studio_logo.ogv"
	LEN = 5.6
	FADE = 0.4
	SKIP_FADE = 0.35
	MAX_WAIT = 3.0
	state = "wait"
	video = null
	started = false
	createdAt = 0
	startAt = 0
	endAt = 0

func active(_x1 = null, _x2 = null, _x3 = null):
	return (state != "done")

func finish(_x1 = null, _x2 = null, _x3 = null):
	state = "done"
	if L.t(video):
		video.pause()

func begin(now = null, _x1 = null, _x2 = null, _x3 = null):
	video = false
	if L.t(LOV.filesystem_getInfo(VIDEO)):
		var v = LG.newVideo(VIDEO)
		if L.t(v):
			video = v
	if (not L.t(video)):
		finish()
		return
	video.setLooping(false)
	video.play()
	createdAt = now
	startAt = now
	endAt = (now + LEN)
	state = "play"

func trySkip(_x1 = null, _x2 = null, _x3 = null):
	if (state != "play"):
		return
	var now = LOV.timer_getTime()
	if ((now - startAt) < 0.3):
		return
	if ((endAt - now) > SKIP_FADE):
		endAt = (now + SKIP_FADE)

func draw_(W = null, H = null, _x1 = null, _x2 = null, _x3 = null):
	if (state == "done"):
		return
	var now = LOV.timer_getTime()
	if (state == "wait"):
		begin(now)
		if (state == "done"):
			return
	var vid = video
	if (not L.t(started)):
		vid.play()
		if L.t(vid.isPlaying()):
			started = true
			startAt = now
			endAt = (now + LEN)
		elif ((now - createdAt) > MAX_WAIT):
			finish()
			return
	var left = (endAt - now)
	if (left <= 0):
		finish()
		return
	var a = L.lmin(1, L.div(left, FADE))
	LG.setColor((0.078 * a), (0.129 * a), (0.29 * a), 1)
	LG.rectangle("fill", 0, 0, W, H)
	if L.t(started):
		var vw = vid.getWidth()
		var vh = vid.getHeight()
		var sc = L.lmax(L.div(W, vw), L.div(H, vh))
		LG.setColor(a, a, a, 1)
		LG.draw(vid, L.div((W - (vw * sc)), 2), L.div((H - (vh * sc)), 2), 0, sc, sc)
	LG.setColor(1, 1, 1, 1)

