extends Node
var app
var n := 0
func _process(_dt: float) -> void:
	if app == null: return
	n += 1
	if n == 10:
		LobbyUI.skipSplash()
		var A = app.Account
		print("[AT] old-load gold=", A.get("gold"), " inv=", A.get("inventory"), " eq=", A.get("equipped"), " pets=", A.get("pets"), " petFood=", A.get("petFood"), " tutVer=", A.get("tutVer"), " tutStep=", A.get("tutStep"), " vibrate=", A.get("vibrateOn"), " claimed=", A.get("claimedQuests"), " dailyStats=", A.get("dailyStats"))
		MetaSys.open("quest", A)
	if n == 20:
		MetaSys.close(); HeroInv.openScreen("pet", app.Account)
	if n == 30:
		HeroInv.openScreen("hero", app.Account)
	if n == 40:
		HeroInv.closeScreen(); MetaSys.open("ranking", app.Account)
	if n == 50:
		MetaSys.close()
		app.love_mousepressed(360, 990, 1)
	if n == 300:
		print("[AT] phase=", app.World.get("gamePhase"), " matching=", app.UI.get("matching") != null)
		get_tree().quit()
