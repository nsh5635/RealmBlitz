extends Node
## 맵 파일 읽기 점검
var app
func _ready():
	for i in [1, 2, 8]:
		var path := "maps/stage_%02d.lua" % i
		print("[AT] info ", path, " ", LOV.filesystem_getInfo(path), " res_exists=", FileAccess.file_exists("res://" + path))
		var txt = LOV.filesystem_read(path)
		print("[AT] txt ", (txt as String).length() if txt != null else -1)
		var p = SaveSystem.parse(txt) if txt != null else null
		print("[AT] parsed ", p != null, " ground=", p.get("ground") != null if p else false)
	print("[AT] stage=", app.Account.get("stage"), " mapInfo=", app.World.get("mapInfo"))
	pass
