extends Node
## rv_ui_battle: 카드 창 · 이모트 · 일시정지 · 배너 · 스킬 설명 · 영웅 출전 · 결과
var app
var step := 0
var wait := 0
var seq := []
var tag := "md"
func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rv_ui_battle/%s_%s.png" % [tag, n])
	print("[AT] shot ", tag, "_", n)
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func sclick(vx: float, vy: float) -> void:
	var sc = app.Screen
	vclick(vx * sc["scale"] + sc["ox"], vy * sc["scale"] + sc["oy"])
func hover(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
func setup_found() -> void:
	var m = app.UI.get("matching")
	if m and m.get("found"):
		var f = m["found"]
		f["mapIndex"] = int(OS.get_environment("RV_MAP")) if OS.get_environment("RV_MAP") != "" else 11
		f["name"] = "가나다라마바사아자차카타"
		f["level"] = 99
		f["country"] = "KR"
		m["foundT"] = 9.0
func dump_slots() -> void:
	for key in ["blueSlots", "redSlots"]:
		var s = app.World[key]
		for k in s:
			var sl = s[k]
			if sl.get("building"):
				print("[AT] ", key, " ", sl["building"], " hp=", sl.get("hp"), "/", sl.get("maxHp"), " x=", sl["x"], " y=", sl["y"])
func _ready() -> void:
	var lose := OS.get_environment("RV_LOSE") == "1"
	tag = "lose" if lose else "md"
	seq = [
		func(): LobbyUI.skipSplash(); app.Account["nickname"] = "가나다라마바사아자차카타"; return 10,
		func(): vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 4,
		func(): setup_found(); return 240,
		func(): print("[AT] fontH=", LG.getFont().getHeight()); dump_slots(); app.World["blueGold"] = 9999; sclick(200, 660); return 20,
		func(): shot("cards1"); hover(400, 360); return 10,
		func(): shot("cards_hover"); sclick(785, 527); return 15,
		func(): shot("cards2"); sclick(785, 527); return 15,
		func(): shot("cards3"); sclick(785, 527); return 15,
		func(): shot("cards4"); sclick(395, 527); return 10,
		func(): sclick(1172, 110); return 10,
		func(): shot("emote"); sclick(1140 - 10 - 104 + 49, 106); return 15,
		func(): shot("emote_bubble"); sclick(1242, 110); return 10,
		func(): shot("pause"); sclick(640, 343); return 10,
		func(): print("[AT] paused=", app.World.get("paused")); sclick(916, 628); return 10,
		func(): shot("hero_wait_banner"); sclick(514, 628); return 10,
		func(): shot("skill_tip"); sclick(514, 628); sclick(640, 628); return 10,
		func(): shot("king_banner"); app.blueState["heroReady"] = true; return 10,
		func(): shot("hero_ready"); app.World["blueGold"] = 99999; return 10,
		func(): shot("gold5"); dump_slots(); (app.World.set("blueBaseHp", 0) if lose else app.World.set("redBaseHp", 0)); return 240,
		func(): shot("result"); sclick(640, 602); return 60,
		func(): shot("result_claimed"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
