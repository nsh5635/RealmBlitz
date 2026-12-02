extends Node
## rv_bugs: 저장 → 재실행 값 유지 (RB_SAVE_PHASE=1 쓰기, 2 읽기)
var app
var n := 0
func A():
	return app.Account
func _process(_dt: float) -> void:
	if app == null: return
	n += 1
	if n == 10:
		LobbyUI.skipSplash()
		var ph = OS.get_environment("RB_SAVE_PHASE")
		print("[AT] phase", ph, " loaded: vibrate=", A().get("vibrateOn"), " sfxVol=", A().get("sfxVol"), " musicVol=", A().get("musicVol"), " tutVer=", A().get("tutVer"), " tutDone=", A().get("tutDone"), " tutStep=", A().get("tutStep"), " tutSeen=", A().get("tutSeen"), " nick=", A().get("nickname"), " inv=", L.length(A().get("inventory")) if A().get("inventory") != null else -1, " eq=", A().get("equipped"), " testTal=", A().get("testTalismansV202"), " petBoost=", A().get("petBoostCache"), " pend=", A().get("pendingChests"), " uid=", HeroInv.nextItemUid, " gold=", A().get("gold"), " level=", A().get("level"))
		if ph == "1":
			A()["vibrateOn"] = false
			A()["sfxVol"] = 0.0
			A()["musicVol"] = 0.25
			A()["tutStep"] = 9
			A()["nickname"] = "테스트닉"
			A()["pendingChests"] = 3
			SaveSystem.save(A())
			print("[AT] saved")
		get_tree().quit()
