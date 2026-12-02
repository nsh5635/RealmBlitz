extends Node
## rv_ui_battle: 긴 카드 설명 · 속성 창 · 조준 배너 · 전장 좌표
var app
var step := 0
var wait := 0
var seq := []
var tag := "cd"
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
func setup_found() -> void:
	var m = app.UI.get("matching")
	if m and m.get("found"):
		m["found"]["mapIndex"] = 18
		m["foundT"] = 9.0
func mk(title, desc, col, art, cost, rec):
	return {"id": "x", "title": title, "desc": desc, "color": {1: col[0], 2: col[1], 3: col[2]}, "art": art, "cost": cost, "recommended": rec}
func dump() -> void:
	var W = app.World
	print("[AT] viewScale=", W.get("viewScale"), " viewOY=", W.get("viewOY"))
	for key in ["blueSlots", "redSlots"]:
		var s = W[key]
		for k in s:
			print("[AT] ", key, k, " x=", s[k]["x"], " y=", s[k]["y"])
	print("[AT] blueBase=", W["blueBasePos"], " redBase=", W["redBasePos"], " blueMine=", W["blueMinePos"], " redMine=", W["redMinePos"])
	print("[AT] blueDef=", W.get("blueDefenseSpot"), " redDef=", W.get("redDefenseSpot"))
func _ready() -> void:
	seq = [
		func(): LobbyUI.skipSplash(); return 10,
		func(): vclick(360, 990); return 10,
		func(): (app.UI["matching"].set("t", 99.0) if app.UI.get("matching") else null); return 4,
		func(): setup_found(); return 240,
		func(): dump(); app.World["blueGold"] = 500; sclick(200, 660); return 15,
		func():
			app.UI["currentChoices"] = {
				1: mk("하늘기사단장 해금 (150G)", "하늘에서 창 돌격 · 충격파로 2명 동시 공격\n(본성에서 생산 · 1기부터)", [0.9, 0.5, 0.3], "Knight", 150, false),
				2: mk("생산 속도 +60% (100G)", "모든 건물 유닛 생산 속도 +60%\n(현재 +150%)", [1.0, 0.75, 0.25], "tower", 100, true),
				3: mk("하늘기사단장 정원 추가 (120G)", "병영에서 하늘기사단장 생산 시작\n(1명부터 · 정원 추가로 늘어남)", [0.5, 0.66, 0.95], "Knight", 99999, false)}
			return 10,
		func(): shot("long"); app.UI["choiceModalOpen"] = false; app.UI["elementModalOpen"] = true; return 10,
		func(): shot("element"); app.UI["elementModalOpen"] = false; app.UI["elementSkillModalOpen"] = true; return 10,
		func(): shot("elemskill"); app.UI["elementSkillModalOpen"] = false; app.World["deckCd"] = {"meteo": 0}; sclick(766, 628); return 10,
		func(): shot("aim"); sclick(766, 628); sclick(1242, 110); return 10,
		func(): sclick(640, 433); return 10,
		func(): shot("surrender"); get_tree().quit(); return 100,
	]
func _process(_dt: float) -> void:
	wait -= 1
	if wait > 0 or app == null:
		return
	if step < seq.size():
		wait = seq[step].call()
		step += 1
