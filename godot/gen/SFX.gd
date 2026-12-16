extends Node
## sfx.lua (LÖVE) 에서 lua2gd.py 로 변환. 2026-11-30 이후 이 GDScript 파일이 원본입니다

var enabled
var sources
var cooldowns
var volume
var FILES
var VARIANTS
var lastVariant
var FALLBACK
var SYNTH_REPLACED_BY
var MIN_GAP
var VOL
var BATTLE
var PITCH_VAR
var MAX_ACTIVE
var MAX_BATTLE_ACTIVE
var live
var liveTotal
var lastKey
var RATE
var MUSIC
var ONESHOT
var BATTLE_TRACKS
var BATTLE_WEIGHTS
var battleKey
var lastBattleKey
var MUSIC_FADE
var tracks
var trackNames
var wantMusic


func _ready() -> void:
	_lua_init()

func _lua_init() -> void:
	enabled = true
	sources = {}
	cooldowns = {}
	volume = 0.55
	FILES = {"hit": "sfx/hit.ogg", "build": "sfx/build.ogg", "skill": "sfx/skill.ogg", "click": "sfx/click.ogg", "win": "sfx/win.ogg", "lose": "sfx/lose.ogg", "coin": "sfx/coin.ogg", "death": "sfx/death.ogg", "boom": "sfx/boom.ogg", "arrow": "sfx/arrow.ogg", "hero": "sfx/hero.ogg", "pet": "sfx/pet.ogg", "spawn": "sfx/spawn.ogg", "bow": "sfx/bow.ogg", "sword1": "sfx/sword1.ogg", "sword2": "sfx/sword2.ogg", "sword3": "sfx/sword3.ogg", "sword4": "sfx/sword4.ogg", "fire": "sfx/fire.ogg", "wind": "sfx/wind.ogg", "water": "sfx/water.ogg", "summon": "sfx/summon.ogg", "hero_cast": "sfx/hero_cast.ogg", "crit1": "sfx/crit1.ogg", "crit2": "sfx/crit2.ogg", "forge_hammer": "sfx/forge_hammer.ogg", "forge_success": "sfx/forge_success.ogg", "forge_fail": "sfx/forge_fail.ogg"}
	VARIANTS = {"sword": {1: "sword1", 2: "sword2", 3: "sword3", 4: "sword4"}, "crit": {1: "crit1", 2: "crit2"}}
	lastVariant = {}
	FALLBACK = {"sword": "hit", "bow": "arrow", "crit": "hit", "fire": "m_fire", "wind": "m_wind", "water": "m_water", "summon": "skill", "hero_cast": "skill", "forge_hammer": "build", "forge_success": "coin", "forge_fail": "click"}
	SYNTH_REPLACED_BY = {"m_fire": "fire", "m_wind": "wind", "m_water": "water"}
	MIN_GAP = {"arrow": 0.09, "skill": 0.15, "hit": 0.07, "coin": 0.12, "death": 0.08, "boom": 0.12, "m_fire": 0.1, "m_wind": 0.1, "m_water": 0.1, "sword": 0.06, "bow": 0.08, "spawn": 0.25, "fire": 0.1, "wind": 0.1, "water": 0.1, "summon": 0.3, "hero_cast": 0.5, "crit": 0.1, "forge_hammer": 0.06}
	VOL = {"hit": 0.55, "arrow": 0.45, "death": 0.25, "click": 0.8, "win": 1.8, "lose": 1.8, "hero": 1.5, "pet": 1.4, "sword": 0.28, "bow": 0.28, "spawn": 0.4, "fire": 0.18, "wind": 0.16, "water": 0.55, "summon": 0.22, "hero_cast": 0.18, "boom": 0.15, "crit": 0.18, "forge_hammer": 0.6, "forge_success": 1.0, "forge_fail": 0.9}
	BATTLE = {"hit": true, "sword": true, "bow": true, "arrow": true, "fire": true, "wind": true, "water": true, "m_fire": true, "m_wind": true, "m_water": true, "summon": true, "hero_cast": true, "boom": true, "death": true, "crit": true, "spawn": true, "build": true, "skill": true, "hero": true, "pet": true}
	PITCH_VAR = 0.08
	MAX_ACTIVE = {"sword": 3, "hit": 3, "bow": 3, "arrow": 3, "death": 3, "boom": 2, "spawn": 2, "fire": 2, "wind": 2, "water": 2, "crit": 2, "summon": 1, "hero_cast": 1}
	MAX_BATTLE_ACTIVE = 10
	live = {}
	liveTotal = 0
	lastKey = null
	RATE = 22050
	MUSIC = {"intro": "music/intro_bgm.mp3", "loading": "music/loading_bgm.mp3", "battle_1": "music/battle_1.mp3", "battle_2": "music/battle_2.mp3", "battle_3": "music/battle_3.mp3", "battle_4": "music/battle_4.mp3", "battle_old": "music/battle_bgm.mp3", "intro_cine": "music/intro_cinematic.ogg", "studio_logo": "music/studio_logo.ogg"}
	ONESHOT = {"intro_cine": true, "studio_logo": true}
	BATTLE_TRACKS = {1: "battle_1", 2: "battle_2", 3: "battle_3", 4: "battle_4"}
	BATTLE_WEIGHTS = {1: {1: 1.0, 2: 1.0, 3: 1.0, 4: 0.5}, 2: {1: 1.0, 2: 1.0, 3: 0.6, 4: 2.4}, 3: {1: 0.8, 2: 1.0, 3: 0.4, 4: 4.0}}
	battleKey = null
	lastBattleKey = null
	MUSIC_FADE = 1.0
	tracks = {}
	trackNames = {}
	wantMusic = null

func synth(duration = null, fn = null, _x1 = null, _x2 = null, _x3 = null):
	var count = L.floor_((duration * RATE))
	var sd = LOV.sound_newSoundData(count, RATE, 16, 1)
	for i in range(0, int((count - 1)) + 1):
		var t = L.div(i, RATE)
		var p = L.div(i, count)
		var v = fn.call(t, p)
		if (v > 1):
			v = 1
		elif (v < (-1)):
			v = (-1)
		sd.setSample(i, v)
	return LOV.audio_newSource(sd, "static")

func sq(x = null, _x1 = null, _x2 = null, _x3 = null):
	return (1 if (sin(x) >= 0) else (-1))

func makeDefaults(_x1 = null, _x2 = null, _x3 = null):
	var twoPi = (PI * 2)
	var __lf1 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf2 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			return (((((L.random() * 2) - 1) * (1 - p)) * 0.45) + ((sin(((twoPi * 180) * t)) * (1 - p)) * 0.3))
		return synth(0.06, __lf2)
	var __lf3 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf4 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			return ((sq(((twoPi * 880) * t)) * (1 - p)) * 0.25)
		return synth(0.05, __lf4)
	var __lf5 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf6 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var f = (988 if (p < 0.35) else 1319)
			return ((sq(((twoPi * f) * t)) * (1 - p)) * 0.22)
		return synth(0.14, __lf6)
	var __lf7 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf8 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var thud = ((sin(((twoPi * (110 - (60 * p))) * t)) * (1 - p)) * 0.7)
			var noise = ((((L.random() * 2) - 1) * L.lmax(0, (1 - (p * 4)))) * 0.25)
			return (thud + noise)
		return synth(0.28, __lf8)
	var __lf9 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf10 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var f = (240 + (520 * p))
			return (((sin(((twoPi * f) * t)) * 0.45) + (((L.random() * 2) - 1) * 0.25)) * pow((1 - p), 1.4))
		return synth(0.55, __lf10)
	var __lf11 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf12 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			return (((((L.random() * 2) - 1) * 0.8) + (sin(((twoPi * 55) * t)) * 0.5)) * pow((1 - p), 2))
		return synth(0.4, __lf12)
	var __lf13 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf14 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var crack = ((((L.random() * 2) - 1) * pow((1 - p), 1.5)) * 0.6)
			var body = ((sin(((twoPi * (90 - (40 * p))) * t)) * (1 - p)) * 0.45)
			return (crack + body)
		return synth(0.3, __lf14)
	var __lf15 = func(_x1 = null, _x2 = null, _x3 = null):
		var f = {"lp": 0}
		var __lf16 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var n = ((L.random() * 2) - 1)
			var a = (0.08 + (0.5 * sin((PI * p))))
			f["lp"] = (f.get("lp") + ((n - f.get("lp")) * a))
			return ((f.get("lp") * sin((PI * p))) * 0.9)
		return synth(0.32, __lf16)
	var __lf17 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf18 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var f = ((300 + (900 * (1 - p))) + (sin(((twoPi * 22) * t)) * 180))
			return (((sin(((twoPi * f) * t)) * pow((1 - p), 2)) * 0.35) + ((((L.random() * 2) - 1) * pow((1 - p), 3)) * 0.25))
		return synth(0.28, __lf18)
	var __lf19 = func(_x1 = null, _x2 = null, _x3 = null):
		var __lf20 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			return ((sin(((twoPi * (420 - (300 * p))) * t)) * (1 - p)) * 0.35)
		return synth(0.16, __lf20)
	var __lf21 = func(_x1 = null, _x2 = null, _x3 = null):
		var notes = {1: 523, 2: 659, 3: 784, 4: 1047}
		var __lf22 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var idx = L.lmin(4, (L.floor_((p * 4)) + 1))
			var local_p = L.mod((p * 4), 1)
			return ((sq(((twoPi * notes.get(L.k(idx))) * t)) * (1 - (local_p * 0.6))) * 0.22)
		return synth(0.9, __lf22)
	var __lf23 = func(_x1 = null, _x2 = null, _x3 = null):
		var notes = {1: 392, 2: 330, 3: 262, 4: 196}
		var __lf24 = func(t = null, p = null, _x1 = null, _x2 = null, _x3 = null):
			var idx = L.lmin(4, (L.floor_((p * 4)) + 1))
			return ((sin(((twoPi * notes.get(L.k(idx))) * t)) * (1 - p)) * 0.4)
		return synth(1.0, __lf24)
	return {"hit": __lf1, "click": __lf3, "coin": __lf5, "build": __lf7, "skill": __lf9, "boom": __lf11, "m_fire": __lf13, "m_wind": __lf15, "m_water": __lf17, "death": __lf19, "win": __lf21, "lose": __lf23}

func loadFile(path = null, _x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(path)) or (not L.t(LOV.filesystem_getInfo(path)))):
		return null
	var __m = L.pcall(Callable(LOV, "audio_newSource"), [path, "static"])
	var ok = __m[0] if __m.size() > 0 else null
	var s = __m[1] if __m.size() > 1 else null
	if (L.t(ok) and L.t(s)):
		return s
	return null

func init_(_x1 = null, _x2 = null, _x3 = null):
	if ((not L.t(LOV.get("audio"))) or (not L.t(LOV.get("sound")))):
		return
	var defaults = makeDefaults()
	for name in L.pairs(defaults):
		var builder = defaults[name]
		var src = loadFile(FILES.get(L.k(name)))
		var realKey = SYNTH_REPLACED_BY.get(L.k(name))
		var hasReal = false
		if ((L.t(realKey) and L.t(FILES.get(L.k(realKey)))) and L.t(LOV.filesystem_getInfo(FILES.get(L.k(realKey))))):
			hasReal = true
		if ((not L.t(src)) and (not L.t(hasReal))):
			var __m = L.pcall(builder, [])
			var ok = __m[0] if __m.size() > 0 else null
			var s = __m[1] if __m.size() > 1 else null
			if L.t(ok):
				src = s
		if L.t(src):
			sources[L.k(name)] = src
	for name_2 in L.pairs(FILES):
		var path = FILES[name_2]
		if (not L.t(sources.get(L.k(name_2)))):
			var src_2 = loadFile(path)
			if L.t(src_2):
				sources[L.k(name_2)] = src_2

func setEnabled(on = null, _x1 = null, _x2 = null, _x3 = null):
	enabled = (true if L.t(on) else false)

func pickVariant(name = null, _x1 = null, _x2 = null, _x3 = null):
	var vars = VARIANTS.get(L.k(name))
	if (not L.t(vars)):
		return null
	var avail = {}
	for _u in L.ipairs(vars):
		var v = vars[_u]
		if L.t(sources.get(L.k(v))):
			L.tinsert(avail, v)
	if (L.length(avail) == 0):
		return null
	var cand = {}
	for _u_2 in L.ipairs(avail):
		var v_2 = avail[_u_2]
		if ((L.length(avail) == 1) or (v_2 != lastVariant.get(L.k(name)))):
			L.tinsert(cand, v_2)
	var pick = cand.get(L.k(L.random(1, L.length(cand))))
	lastVariant[L.k(name)] = pick
	return pick

func resolve(name = null, _x1 = null, _x2 = null, _x3 = null):
	var key = name
	for _u in range(1, int(4) + 1):
		if (key == null):
			return null
		var v = pickVariant(key)
		if L.t(v):
			return v
		if L.t(sources.get(L.k(key))):
			return key
		key = FALLBACK.get(L.k(key))
	return null

func countActive(name = null, now = null, _x1 = null, _x2 = null, _x3 = null):
	var n = 0
	var keep = {}
	for _u in L.ipairs(live):
		var e = live[_u]
		if (((now - e.get("t")) < 3.0) and L.t(e.get("inst").isPlaying())):
			L.tinsert(keep, e)
			if (e.get("name") == name):
				n = (n + 1)
	live = keep
	liveTotal = L.length(keep)
	return n

func play(name = null, pitchVar = null, volMul = null, _x1 = null, _x2 = null, _x3 = null):
	if (name == "click"):
		Haptics.play("tap")
	if (not L.t(enabled)):
		return false
	var key = resolve(name)
	if (not L.t(key)):
		return false
	var src = sources.get(L.k(key))
	if (not L.t(src)):
		return false
	var now = LOV.timer_getTime()
	var gap = MIN_GAP.get(L.k(name))
	if ((L.t(gap) and L.t(cooldowns.get(L.k(name)))) and ((now - cooldowns.get(L.k(name))) < gap)):
		return false
	var battle = BATTLE.get(L.k(name))
	if L.t(battle):
		var maxN = MAX_ACTIVE.get(L.k(name))
		var n = countActive(name, now)
		if (L.t(maxN) and (n >= maxN)):
			return false
		if (liveTotal >= MAX_BATTLE_ACTIVE):
			return false
	cooldowns[L.k(name)] = now
	var inst = src.clone()
	inst.setVolume(L.lmin(1, ((volume * (VOL.get(L.k(name)) if L.t(VOL.get(L.k(name))) else 1)) * (volMul if L.t(volMul) else 1))))
	var pv = pitchVar
	if L.t(battle):
		pv = PITCH_VAR
		if (L.t(pitchVar) and (pitchVar < pv)):
			pv = pitchVar
	if L.t(pv):
		inst.setPitch((1 + (((L.random() * 2) - 1) * pv)))
	inst.play()
	if L.t(battle):
		L.tinsert(live, {"name": name, "inst": inst, "t": now})
		liveTotal = (liveTotal + 1)
	lastKey = key
	return true

func pickBattleTrack(dark = null, _x1 = null, _x2 = null, _x3 = null):
	var lvl = L.lmax(0, L.lmin(2, L.floor_((dark if L.t(dark) else 0))))
	var wt = BATTLE_WEIGHTS.get(L.k((lvl + 1)))
	var avail = {}
	var ws = {}
	for i in L.ipairs(BATTLE_TRACKS):
		var k = BATTLE_TRACKS[i]
		var path = MUSIC.get(L.k(k))
		if (L.t(path) and L.t(LOV.filesystem_getInfo(path))):
			L.tinsert(avail, k)
			L.tinsert(ws, (wt.get(i) if L.t(wt.get(i)) else 1))
	if (L.length(avail) == 0):
		battleKey = "battle_old"
		if (not L.t(LOV.filesystem_getInfo(MUSIC.get("battle_old")))):
			battleKey = null
		return battleKey
	var total = 0
	for i_2 in L.ipairs(avail):
		var k_2 = avail[i_2]
		if ((L.length(avail) > 1) and (k_2 == lastBattleKey)):
			ws[i_2] = 0
		total = (total + ws.get(i_2))
	var pick = avail.get(1)
	if (total > 0):
		var r = (L.random() * total)
		for i_3 in L.ipairs(avail):
			var k_3 = avail[i_3]
			r = (r - ws.get(i_3))
			if (r <= 0):
				pick = k_3
				break
	battleKey = pick
	lastBattleKey = pick
	return pick

func setMusic(name = null, _x1 = null, _x2 = null, _x3 = null):
	if (name == "battle"):
		if (not L.t(battleKey)):
			pickBattleTrack(0)
		name = battleKey
	wantMusic = name

func updateMusic(dt = null, vol = null, _x1 = null, _x2 = null, _x3 = null):
	var want = wantMusic
	if (L.t(want) and (not L.t(tracks.get(L.k(want))))):
		var path = MUSIC.get(L.k(want))
		var src = null
		if (L.t(path) and L.t(LOV.filesystem_getInfo(path))):
			var __m = L.pcall(Callable(LOV, "audio_newSource"), [path, "stream"])
			var ok = __m[0] if __m.size() > 0 else null
			var s = __m[1] if __m.size() > 1 else null
			if L.t(ok):
				src = s
		if L.t(src):
			var cine = (ONESHOT.get(L.k(want)) == true)
			src.setLooping((not L.t(cine)))
			src.setVolume(0)
			src.play()
			tracks[L.k(want)] = {"src": src, "f": (1 if L.t(cine) else 0)}
			L.tinsert(trackNames, want)
		else:
			tracks[L.k(want)] = {"src": null, "f": 0}
			L.tinsert(trackNames, want)
	var step_ = L.div(dt, MUSIC_FADE)
	var keep = {}
	for _u in L.ipairs(trackNames):
		var n = trackNames[_u]
		var t = tracks.get(L.k(n))
		if (n == want):
			t["f"] = L.lmin(1, (t.get("f") + step_))
		else:
			t["f"] = L.lmax(0, (t.get("f") - step_))
		if L.t(t.get("src")):
			t.get("src").setVolume(((t.get("f") * vol) * 0.8))
		if ((t.get("f") <= 0) and (n != want)):
			if L.t(t.get("src")):
				t.get("src").stop()
			tracks[L.k(n)] = null
		else:
			L.tinsert(keep, n)
	trackNames = keep

