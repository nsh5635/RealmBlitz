extends Node
## v0.23.3 장애물 칸 나눔(obsGrid) 판정이 원래 전체 순회와 같은지 모든 맵에서 확인
var app
var n := 0
func _process(_dt):
	n += 1
	if n < 10 or app == null: return
	if n > 10: return
	app.set_process(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	var bad := 0
	var total := 0
	for idx in range(1, 23):
		var m = StageMaps.load_(idx)
		if m == null: continue
		app.applyMapTableToWorld(m, true)
		app.obsGridPrepare()
		app.obsGrid["on"] = false
		for r in [8, 10, 12, 14]:
			for i in 800:
				var x := rng.randf_range(-50, 1450)
				var y := rng.randf_range(-50, 770)
				app.obsGrid["on"] = false
				var a = app.isBlockedByObstacle(x, y, r)
				app.obsGrid["on"] = true
				var b = app.isBlockedByObstacle(x, y, r)
				app.obsGrid["on"] = false
				total += 1
				if a != b:
					bad += 1
		print("[AT] map ", idx, " trees=", app.World["trees"].size(), " rocks=", app.World["rocks"].size(), " ponds=", app.World.get("ponds", {}).size(), " cliffs=", app.World.get("cliffs", {}).size())
	print("[AT] obsGrid equivalence checked=", total, " mismatches=", bad)
	get_tree().quit()
