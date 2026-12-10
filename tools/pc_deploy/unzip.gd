extends Node
# PC 반영 (v0.28.0): 이 폴더의 v0270_part*.zip을 프로젝트 폴더(한 단계 위)에 풀고 결과를 deploy_log.txt에 적은 뒤 종료.
func _ready() -> void:
	var here := ProjectSettings.globalize_path("res://").trim_suffix("/")
	var root := here.get_base_dir()
	var n := 0
	var bad := []
	var sums := []
	for i in range(1, 20):
		var zp := here + "/v0280_part%d.zip" % i
		if not FileAccess.file_exists(zp):
			continue
		var z := ZIPReader.new()
		if z.open(zp) != OK:
			bad.append("open " + zp)
			continue
		for f in z.get_files():
			if f.ends_with("/"):
				continue
			var data := z.read_file(f)
			var out := root + "/" + f
			DirAccess.make_dir_recursive_absolute(out.get_base_dir())
			var fa := FileAccess.open(out, FileAccess.WRITE)
			if fa == null:
				bad.append("write " + f)
				continue
			fa.store_buffer(data)
			fa.close()
			sums.append(f + "\t" + FileAccess.get_md5(out))
			n += 1
		z.close()
	var log := FileAccess.open(here + "/deploy_log.txt", FileAccess.WRITE)
	log.store_string("written=%d\nerrors=%d\n%s\n" % [n, bad.size(), "\n".join(bad)])
	log.close()
	var sf := FileAccess.open(here + "/deploy_md5.txt", FileAccess.WRITE)
	sf.store_string("\n".join(sums))
	sf.close()
	print("DEPLOY written=%d errors=%d" % [n, bad.size()])
	get_tree().quit()
