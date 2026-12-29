extends RefCounted
# Memasang model dari paket aset. Model dibuat dengan sumbu Z ke atas dan warnanya
# tersimpan sebagai vertex color, jadi diputar dan diberi material di sini.

static var _bahan: StandardMaterial3D

static func pasang(induk: Node, nama: String, pos: Vector3, hadap := 0.0, skala := Vector3.ONE) -> Node3D:
	if _bahan == null:
		_bahan = StandardMaterial3D.new()
		_bahan.vertex_color_use_as_albedo = true
		_bahan.vertex_color_is_srgb = true
		_bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	var akar := Node3D.new()
	akar.position = pos
	akar.rotation.y = hadap
	var ukur := Node3D.new()
	ukur.scale = skala
	var model: Node3D = load("res://misi4/aset/%s.glb" % nama).instantiate()
	model.rotation.x = -PI / 2
	for m in model.find_children("*", "MeshInstance3D", true, false):
		m.material_override = _bahan
	ukur.add_child(model)
	akar.add_child(ukur)
	induk.add_child(akar)
	return akar
