extends RefCounted
# Semua gedung memakai aset gedung_kantor.glb. Bagian-bagian modelnya digabung
# sekali menjadi satu mesh, lalu dipakai bersama oleh setiap gedung (hemat draw call).

const MODEL = preload("res://aset/knowledge/gedung_kantor.glb")

static var _mesh: ArrayMesh
static var _kaca: StandardMaterial3D
static var _dinding: StandardMaterial3D

static func nyalakan(malam: float):
	if _kaca:
		_kaca.emission_energy_multiplier = malam * 2.0
		_dinding.emission_energy_multiplier = malam * 0.25

static func _alat() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1) # sisi tegas
	return st

static func mesh() -> ArrayMesh:
	if _mesh:
		return _mesh
	var akar: Node3D = MODEL.instantiate()
	var berwarna := _alat()   # bagian detail: warna tersimpan di tiap titik
	var dinding := _alat()    # badan menara: tidak punya warna, memakai tekstur panel
	var tekstur: Texture2D
	var terang := _alat()     # jendela yang menyala di malam hari
	var urut := 0
	for m in akar.find_children("*", "MeshInstance3D", true, false):
		var x: Transform3D = m.transform
		var induk: Node = m.get_parent()
		while induk != akar:
			x = induk.transform * x
			induk = induk.get_parent()
		for s in m.mesh.get_surface_count():
			var asli := m.mesh.surface_get_material(s) as BaseMaterial3D
			if asli and asli.albedo_texture:
				tekstur = asli.albedo_texture
			var a: Array = m.mesh.surface_get_arrays(s)
			var warna = a[Mesh.ARRAY_COLOR]
			var st: SurfaceTool = dinding if warna == null else berwarna
			if warna != null and warna[0].to_html(false) == "1f3e53":
				urut += 1
				if urut * 7 % 10 < 7: # sebagian jendela tetap gelap agar alami
					st = terang
			for i in a[Mesh.ARRAY_INDEX]:
				if warna != null:
					st.set_color(warna[i])
				st.add_vertex(x * a[Mesh.ARRAY_VERTEX][i])
	var bahan_warna := StandardMaterial3D.new()
	bahan_warna.vertex_color_use_as_albedo = true
	bahan_warna.vertex_color_is_srgb = true
	bahan_warna.roughness = 0.8
	# model tidak menyimpan UV, jadi tekstur dipasang dengan proyeksi triplanar
	var bahan_dinding := StandardMaterial3D.new()
	bahan_dinding.albedo_texture = tekstur
	bahan_dinding.uv1_triplanar = true
	bahan_dinding.uv1_scale = Vector3.ONE * 0.25
	bahan_dinding.roughness = 0.8
	_kaca = StandardMaterial3D.new()
	_kaca.albedo_color = Color("1f3e53")
	_kaca.emission_enabled = true
	_kaca.emission = Color("ffd27a")
	_kaca.emission_energy_multiplier = 0.0
	_dinding = bahan_dinding
	_dinding.emission_enabled = true
	_dinding.emission = Color("6a5a78")
	_dinding.emission_energy_multiplier = 0.0
	_mesh = ArrayMesh.new()
	for d in [[berwarna, bahan_warna], [dinding, bahan_dinding], [terang, _kaca]]:
		d[0].generate_normals() # model asli tidak menyimpan normal
		d[0].set_material(d[1])
		d[0].commit(_mesh)
	akar.free()
	return _mesh

# p = titik tengah di tanah, ukuran = lebar, tinggi, dalam yang diinginkan (sebelum diputar).
# Pintu utama model menghadap -Z; putar dengan "sudut".
static func pasang(induk: Node, p: Vector3, ukuran: Vector3, sudut := 0.0) -> Node3D:
	var gedung := Node3D.new()
	gedung.position = p
	gedung.rotation.y = sudut
	induk.add_child(gedung)
	var m := MeshInstance3D.new()
	m.mesh = mesh()
	var kotak := _mesh.get_aabb()
	var skala := ukuran / kotak.size
	var dasar := Vector3(kotak.get_center().x, kotak.position.y, kotak.get_center().z)
	m.scale = skala
	m.position = -dasar * skala
	gedung.add_child(m)
	# tabrakan dibuat terpisah agar tidak ikut terskala
	var badan := StaticBody3D.new()
	var bentuk := CollisionShape3D.new()
	bentuk.shape = BoxShape3D.new()
	bentuk.shape.size = ukuran
	bentuk.position.y = ukuran.y / 2
	badan.add_child(bentuk)
	gedung.add_child(badan)
	return gedung
