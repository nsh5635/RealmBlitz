extends Node
## rv_bugs: 도움말(?)로 튜토리얼 재시작 → 다음 전투가 '아주 쉬운 튜토리얼 판'이 되는지 + 승리 보상
var app
var n := 0
func vclick(vx: float, vy: float) -> void:
	LOV.last_mouse = Vector2(vx, vy)
	app.love_mousepressed(vx, vy, 1)
	app.love_mousereleased(vx, vy, 1)
func _process(_dt: float) -> void:
	if app == null: return
	n += 1
	var A = app.Account
	if n == 10:
		LobbyUI.skipSplash()
		A["tutDone"] = true
	if n == 15:
		var hb = app.UI["helpBtn"]
		vclick(hb["x"] + 40, hb["y"] + 40)
		print("[AT] after help tutDone=", A.get("tutDone"), " step=", A.get("tutStep"))
	if n == 25:
		vclick(360, 990)
	if n == 35 and app.UI.get("matching"): app.UI["matching"]["t"] = 99.0
	if n == 45 and app.UI.get("matching"): app.UI["matching"]["foundT"] = 9.0
	if n == 250:
		print("[AT] battle phase=", app.World["gamePhase"], " tutorialMatch=", app.World.get("tutorialMatch"), " enemyMults=", app.getEnemyMults(), " redBaseMax=", app.World["baseHpMax"])
		# 튜토리얼 설명 단계 건너뛰기 → 승리
		A["tutStep"] = 8
		snap = [A.get("gold"), A.get("vp"), A.get("rankScore"), A.get("chestWins")]
		A["gold"] = 1000
		app.World["redBaseHp"] = 0
	if n == 500:
		print("[AT] win result phase=", app.World["gamePhase"], " lastResult=", app.World.get("lastResult"), " vp=", A.get("vp"), " rank=", A.get("rankScore"), " chestWins=", A.get("chestWins"))
		get_tree().quit()
var snap = []
