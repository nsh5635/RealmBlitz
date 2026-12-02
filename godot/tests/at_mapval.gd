extends Node
var app
var done := false
func _process(_dt: float) -> void:
	if done or app == null:
		return
	done = true
	for i in range(1, 11):
		var m = StageMaps.load_(i)
		var errs = StageMaps.validate(m, Nav, 1400, 720)
		print("[AT] map ", i, " errors=", errs)
	get_tree().quit()
