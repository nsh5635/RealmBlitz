extends Node
# PC 반영 (v0.31.0부터 공용): 이 폴더의 deploy_part*.zip을 프로젝트 폴더(한 단계 위)에 푼다.
# 덮어쓸 파일과 지울 파일(deploy_delete.txt)은 먼저 deploy_backup.txt에 적힌 백업 폴더로 옮겨 둔다.
# 결과: deploy_log.txt(개수 · 오류) · deploy_md5.txt
func _ready() -> void:
	var here := ProjectSettings.globalize_path("res://").trim_suffix("/")
	var root := here.get_base_dir()
	var bdir := root + "/" + FileAccess.get_file_as_string(here + "/deploy_backup.txt").strip_edges()
	var n := 0
	var nb := 0
	var bad := []
	var sums := []
	var backup := func(f: String) -> void:
		var src := root + "/" + f
		if FileAccess.file_exists(src):
			var dst := bdir + "/" + f
			DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
			if DirAccess.copy_absolute(src, dst) == OK: nb += 1
			else: bad.append("backup " + f)
	# 지울 파일: 백업 뒤 삭제
	if FileAccess.file_exists(here + "/deploy_delete.txt"):
		for f in FileAccess.get_file_as_string(here + "/deploy_delete.txt").split("\n", false):
			f = f.strip_edges()
			if f == "": continue
			backup.call(f)
			if FileAccess.file_exists(root + "/" + f): DirAccess.remove_absolute(root + "/" + f)
	for i in range(1, 40):
		var zp := here + "/deploy_part%d.zip" % i
		if not FileAccess.file_exists(zp):
			continue
		var z := ZIPReader.new()
		if z.open(zp) != OK:
			bad.append("open " + zp)
			continue
		for f in z.get_files():
			if f.ends_with("/"):
				continue
			backup.call(f)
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
	log.store_string("written=%d\nbackup=%d\nerrors=%d\n%s\n" % [n, nb, bad.size(), "\n".join(bad)])
	log.close()
	var sf := FileAccess.open(here + "/deploy_md5.txt", FileAccess.WRITE)
	sf.store_string("\n".join(sums))
	sf.close()
	print("DEPLOY written=%d backup=%d errors=%d" % [n, nb, bad.size()])
	get_tree().quit()
