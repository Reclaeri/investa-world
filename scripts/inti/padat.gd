extends Node
# Memberi tabrakan pada objek yang belum punya (pohon, gedung, properti) di semua map.
# Lapisan 20 khusus pemain, agar raycast lama tidak berubah perilakunya.
const LAPIS := 1 << 19
var w
var daftar: Array = []   # [mesh, bentuk]
var jeda := 0.0

func _ready():
	await get_tree().create_timer(0.6).timeout
	var posisi := {}
	for m in w.find_children("*", "MeshInstance3D", true, false):
		posisi[m] = m.global_position
	await get_tree().create_timer(0.7).timeout
	for m in posisi:
		# yang berpindah (kendaraan, warga, baling-baling) dilewati
		if is_instance_valid(m) and m.global_position.distance_to(posisi[m]) < 0.02 and layak(m):
			beri(m)
	for mm in w.find_children("*", "MultiMeshInstance3D", true, false):
		batang(mm)
	w.pemain.collision_mask |= LAPIS

func layak(m: MeshInstance3D) -> bool:
	if m.is_in_group("visual_portal") or m.is_in_group("tanpa_tabrakan"): return false
	if m.mesh == null or not m.is_visible_in_tree(): return false

	# Mesh hasil penggabungan dapat berisi ratusan ribu titik. Tabrakan asli
	# objek padatnya sudah dipertahankan optimasi.gd; jangan buat ulang satu
	# bentuk raksasa yang melampaui batas fisika dan menghambat pemuatan.
	if m.mesh is ArrayMesh:
		var total_titik := 0
		for permukaan in m.mesh.get_surface_count():
			if m.mesh.surface_get_primitive_type(permukaan) != Mesh.PRIMITIVE_TRIANGLES: return false
			# Bentuk segitiga memperluas indeks menjadi titik-titik terpisah.
			total_titik += maxi(m.mesh.surface_get_array_len(permukaan), m.mesh.surface_get_array_index_len(permukaan))
			if total_titik > 100000: return false

	for c in m.get_children():
		if c is CollisionObject3D: return false
	var n: Node = m
	while n and n != w:
		if n is PhysicsBody3D or n.name.begins_with("ModelNPC") or n.scene_file_path.contains("/karakter/"): return false
		n = n.get_parent()
	var bahan = m.get_active_material(0) if m.mesh.get_surface_count() else null
	if bahan is BaseMaterial3D and bahan.transparency != 0: return false
	var kotak: AABB = m.global_transform * m.mesh.get_aabb()
	var s := kotak.size
	if s.y < 0.6 or maxf(s.x, s.z) < 0.35: return false
	if s.x > 60.0 and s.z > 60.0: return false
	return not kotak.grow(0.3).has_point(w.pemain.global_position + Vector3.UP * 0.8) or m.mesh is ArrayMesh

func beri(m: MeshInstance3D):
	var bentuk: Shape3D
	var kotak: AABB = m.mesh.get_aabb()
	if m.mesh is CylinderMesh:
		bentuk = CylinderShape3D.new()
		bentuk.radius = (m.mesh.top_radius + m.mesh.bottom_radius) / 2.0
		bentuk.height = m.mesh.height
	elif m.mesh is SphereMesh or m.mesh is BoxMesh:
		bentuk = BoxShape3D.new()
		bentuk.size = kotak.size * (0.75 if m.mesh is SphereMesh else 1.0)
	else:
		bentuk = m.mesh.create_trimesh_shape()                   # gedung/properti: pintu tetap terbuka
	if bentuk == null: return
	var badan := StaticBody3D.new()
	badan.collision_layer = LAPIS
	badan.collision_mask = 0
	var k := CollisionShape3D.new()
	k.shape = bentuk
	badan.add_child(k)
	m.add_child(badan)
	daftar.append([m, k])

# Batang pohon hutan yang digambar dengan MultiMesh.
func batang(mm: MultiMeshInstance3D):
	if mm.multimesh == null or mm.multimesh.mesh == null: return
	var s: Vector3 = mm.multimesh.mesh.get_aabb().size
	if s.y < 2.0 or s.x > 1.6 or s.z > 1.6: return
	var badan := StaticBody3D.new()
	badan.collision_layer = LAPIS
	mm.add_child(badan)
	var bentuk := BoxShape3D.new()
	bentuk.size = s
	for i in mm.multimesh.instance_count:
		var k := CollisionShape3D.new()
		k.shape = bentuk
		k.transform = mm.multimesh.get_instance_transform(i)
		badan.add_child(k)

# Objek yang disembunyikan (mis. barang misi sudah diambil) tidak boleh jadi tembok gaib.
func _process(delta: float):
	jeda -= delta
	if jeda > 0.0: return
	jeda = 0.3
	for i in range(daftar.size() - 1, -1, -1):
		if not is_instance_valid(daftar[i][0]):
			daftar.remove_at(i)
		else:
			daftar[i][1].disabled = not daftar[i][0].is_visible_in_tree()
