extends RefCounted
static func pakai(w) -> String:
	if not preload("res://scripts/inti/toko_data.gd").tas.sepeda: return "Beli sepeda di toko dahulu."
	if w.terkunci or w.duduk or w.badan.di_air or not w.pemain.is_on_floor(): return "Pakai sepeda saat berdiri di tanah yang aman."
	if w.scene_file_path.ends_with("perpustakaan.tscn"): return "Sepeda dipakai di luar ruangan."
	if is_instance_valid(w.sepeda) and (w.sepeda.dinaiki or w.sepeda.global_position.distance_to(w.pemain.global_position)<3):
		w.sepeda.ganti()
		if not w.sepeda.dinaiki: w.badan.rotation.z = 0
		return "Sepeda siap. WASD untuk mengayuh, R untuk turun."
	var ruang: PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	for i in 8:
		var geser := Vector3(2,0,0).rotated(Vector3.UP,w.badan.rotation.y+i*PI/4)
		if w.pemain.test_move(w.pemain.global_transform,geser): continue
		var p: Vector3 = w.pemain.global_position+geser
		var sinar := PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p-Vector3.UP*3)
		sinar.exclude = [w.pemain.get_rid()]
		var hit := ruang.intersect_ray(sinar)
		if hit.is_empty() or absf(hit.position.y-w.pemain.global_position.y)>.65: continue
		p.y = hit.position.y+.03
		var kueri := PhysicsShapeQueryParameters3D.new()
		var bentuk := CapsuleShape3D.new()
		bentuk.radius = .5
		bentuk.height = 1.8
		kueri.shape = bentuk
		kueri.transform.origin = p+Vector3.UP
		kueri.exclude = [w.pemain.get_rid()]
		if not ruang.intersect_shape(kueri,1).is_empty(): continue
		if not is_instance_valid(w.sepeda):
			w.sepeda = preload("res://scripts/knowledge/sepeda.gd").new()
			w.sepeda.dunia = w
			w.add_child(w.sepeda)
			for mesh in w.sepeda.find_children("*","MeshInstance3D",true,false): mesh.add_to_group("tanpa_tabrakan")
		w.sepeda.global_position = p
		w.sepeda.rotation.y = w.badan.rotation.y
		w.sepeda.ganti()
		return "Sepeda siap. WASD untuk mengayuh, R untuk turun."
	return "Belum ada ruang untuk sepeda. Coba di tempat lebih lapang."
