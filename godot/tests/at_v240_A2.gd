extends Node
## v0.24.0 A2: 전투 효과음 개편 · 전투곡 4곡 무작위 · 인트로 시네마틱 (누르면 건너뛰기)
var app
var step := 0
var wait := 0
var seq := []
var fails := 0

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/g240_A2_%s.png" % n)
	print("[AT] shot ", n)

func check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
	print("[AT] ", "OK   " if ok else "FAIL ", msg)

func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)

func splash_state(tag: String) -> void:
	var v = LobbyUI.loadVideo
	var dur := 0.0
	var playing := false
	if v:
		dur = v.getDuration()
		playing = v.isPlaying()
	print("[AT] splash ", tag, " active=", LobbyUI.splashActive(), " intro=", LobbyUI.isIntro, " T=%.2f len=%.2f dur=%.2f playing=%s skipped=%s" % [LobbyUI.splashT, LobbyUI.splashLen if LobbyUI.splashLen else 0.0, dur, playing, LobbyUI.splashSkipped])

func sfx_tests() -> void:
	var keys := ["spawn", "sword", "bow", "fire", "wind", "water", "summon", "hero_cast", "boom", "death", "crit",
		"forge_hammer", "forge_success", "forge_fail", "hit", "click", "coin", "win", "lose", "arrow", "hero", "pet"]
	var have := []
	for k in SFX.sources.keys():
		have.append(k)
	have.sort()
	print("[AT] sources: ", have)
	check(not SFX.sources.has("m_fire"), "m_fire not synthesized when sfx/fire.ogg exists")
	for e in [["m_wind", "wind"], ["m_water", "water"]]:
		check(SFX.sources.has(e[0]) != SFX.sources.has(e[1]), "%s synthesized only if %s.ogg missing" % [e[0], e[1]])
	for k in keys:
		SFX.cooldowns = {}
		SFX.live = {}
		SFX.liveTotal = 0
		SFX.lastKey = null
		var r = SFX.play(k)
		print("[AT] play %-14s -> %s (sound=%s)" % [k, r, SFX.lastKey])
	# 반드시 소리가 나야 하는 키 (파일 또는 대체음)
	for k in ["sword", "bow", "fire", "wind", "water", "summon", "hero_cast", "boom", "death", "crit", "forge_hammer", "forge_success", "forge_fail"]:
		SFX.cooldowns = {}
		SFX.live = {}
		check(SFX.resolve(k) != null, "key '%s' resolves to %s" % [k, SFX.resolve(k)])
	# spawn.ogg 없음 → 무음 (오류 없음)
	SFX.cooldowns = {}
	check(SFX.play("spawn") == SFX.sources.has("spawn"), "spawn silent when file missing (no crash)")
	check(SFX.play("no_such_key") == false, "unknown key -> false, no crash")
	# 변형: 같은 것 두 번 연속 없음
	var cnt := {}
	var prev = null
	var rep := 0
	for i in 400:
		var v = SFX.resolve("sword")
		cnt[v] = cnt.get(v, 0) + 1
		if v == prev:
			rep += 1
		prev = v
	print("[AT] sword variants x400: ", cnt)
	check(rep == 0 and cnt.size() == 4, "sword: 4 variants, no immediate repeat (repeats=%d)" % rep)
	# crit: crit1/crit2 번갈아
	var c1 = SFX.resolve("crit")
	var c2 = SFX.resolve("crit")
	check(c1 != c2 and c1 in ["crit1", "crit2"] and c2 in ["crit1", "crit2"], "crit alternates %s,%s" % [c1, c2])
	# 파일이 없을 때 대체: sword1..4 · crit1 제거 → hit
	var bak := {}
	for k in ["sword1", "sword2", "sword3", "sword4", "crit1", "crit2", "hit", "arrow", "bow", "summon", "skill"]:
		bak[k] = SFX.sources.get(k)
		SFX.sources.erase(k)
	SFX.cooldowns = {}
	check(SFX.resolve("sword") == null and SFX.play("sword") == false, "sword with no files and no hit -> silent, no crash")
	SFX.sources["hit"] = bak["hit"]
	SFX.cooldowns = {}
	check(SFX.resolve("sword") == "hit" and SFX.resolve("crit") == "hit", "missing sword/crit files -> fallback hit")
	check(SFX.resolve("bow") == null and SFX.play("bow") == false, "bow missing + arrow missing -> silent")
	check(SFX.resolve("summon") == null and SFX.play("summon") == false, "summon missing + skill missing -> silent")
	for k in bak.keys():
		if bak[k] != null:
			SFX.sources[k] = bak[k]
	SFX.sources.erase("bow")
	check(SFX.resolve("bow") == "arrow", "bow missing -> fallback arrow")
	SFX.sources["bow"] = bak["bow"]
	# 동시 재생 제한 · 음높이
	SFX.live = {}
	SFX.liveTotal = 0
	var played := 0
	for i in 10:
		SFX.cooldowns = {}
		if SFX.play("sword"):
			played += 1
	check(played == 3, "sword max concurrent = 3 (played %d of 10 back-to-back)" % played)
	var lo := 9.0
	var hi := 0.0
	for i in 60:
		SFX.cooldowns = {}
		SFX.live = {}
		SFX.liveTotal = 0
		SFX.play("hero", 0.9)   # 예전 호출(0.9)도 전투음은 ±0.08 로 제한
		var e = SFX.live[SFX.live.keys()[0]]
		lo = minf(lo, e["inst"].pitch)
		hi = maxf(hi, e["inst"].pitch)
	check(lo >= 0.919 and hi <= 1.081 and hi - lo > 0.05, "battle pitch range %.3f..%.3f within 0.92..1.08" % [lo, hi])
	SFX.cooldowns = {}
	SFX.play("click")
	SFX.live = {}
	SFX.liveTotal = 0

func music_tests() -> void:
	SFX.lastBattleKey = null
	for dark in [0, 1, 2]:
		var cnt := {}
		var prev = null
		var rep := 0
		var N := 4000
		for i in N:
			var k = SFX.pickBattleTrack(dark)
			cnt[k] = cnt.get(k, 0) + 1
			if k == prev:
				rep += 1
			prev = k
		var s := ""
		for k in ["battle_1", "battle_2", "battle_3", "battle_4"]:
			s += "%s=%.1f%% " % [k, 100.0 * cnt.get(k, 0) / N]
		print("[AT] music dark=%d: %s repeats=%d" % [dark, s, rep])
		check(rep == 0 and cnt.size() == 4, "music dark=%d all 4 tracks, never same as last" % dark)
		if dark == 0:
			check(cnt.get("battle_4", 0) < N * 0.22, "dark=0: track 4 rarer")
		if dark == 2:
			check(cnt.get("battle_4", 0) > N * 0.4, "dark=2: track 4 most often")
	var bakT = SFX.BATTLE_TRACKS
	SFX.BATTLE_TRACKS = {1: "nope_a", 2: "nope_b"}
	check(SFX.pickBattleTrack(0) == "battle_old", "no new tracks -> fallback battle_bgm.mp3")
	SFX.BATTLE_TRACKS = bakT
	SFX.battleKey = null

func battle_state(tag: String) -> void:
	var played := []
	for k in SFX.cooldowns.keys():
		played.append(k)
	played.sort()
	var ms := ""
	for n in SFX.trackNames.values():
		var t = SFX.tracks[n]
		var lp = null
		if t["src"] != null:
			lp = t["src"].stream.loop
		ms += "%s(f=%.2f loop=%s playing=%s) " % [n, t["f"], lp, t["src"] != null and t["src"].isPlaying()]
	print("[AT] ", tag, " phase=", app.World.get("gamePhase"), " battleKey=", SFX.battleKey, " music: ", ms)
	print("[AT] ", tag, " sfx played so far: ", played, " live=", SFX.liveTotal)

func _ready() -> void:
	seq = [
		func(): splash_state("t0"); return 20,
		func(): splash_state("t~0.4s"); shot("intro_a"); return 50,
		func(): splash_state("t~1.3s"); print("[AT] music tracks ", SFX.trackNames, " want=", SFX.wantMusic); check(SFX.wantMusic == "intro_cine", "intro cinematic music playing"); shot("intro_hint"); return 15,
		func(): vclick(360, 640); splash_state("tapped"); return 2,
		func(): splash_state("fading"); shot("intro_fade"); return 30,
		func(): splash_state("after"); check(not LobbyUI.splashActive(), "tap skipped intro"); print("[AT] music after skip ", SFX.trackNames, " want=", SFX.wantMusic); check(SFX.wantMusic == "intro", "lobby music after skip"); shot("lobby"); return 5,
		func(): sfx_tests(); music_tests(); return 5,
		func(): app.startMatching(); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 10,
		func(): (app.UI["matching"].set("foundT", 9.0) if app.UI.get("matching") else null); return 120,
		func(): app.UI["autoBattle"] = true; app.World["blueGold"] = 3000; app.World["redGold"] = 3000; app.World["gameTimer"] = 150.0; SFX.cooldowns = {}; battle_state("start"); return 450,
		func(): battle_state("mid"); shot("battle"); return 5,
		func(): print("[AT] DONE fails=", fails); get_tree().quit(); return 100,
	]

func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
