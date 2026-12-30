extends "res://scripts/knowledge/detail.gd"
# Pohon tinggi, hiasan alam, NPC, dan siang-malam.

# satu bahan untuk semua, supaya siklus malam menyalakan seluruh bangunan
static var _nyala := {}
var lampu_bahan := bahan_nyala(Color("ffe29a"), Color("ffb84d"))
var jendela_bahan := bahan_nyala(Color("7cc4ff"), Color("ffc766"))
var hias_bahan := [bahan_nyala(Color("ff7aa8"), Color("ff3d80")), bahan_nyala(Color("6fe3ff"), Color("20c8ff")), bahan_nyala(Color("ffe066"), Color("ffc400"))]
var acakan := RandomNumberGenerator.new()

func bahan_nyala(c: Color, nyala: Color) -> StandardMaterial3D:
	if _nyala.has(c):
		return _nyala[c]
	var m := StandardMaterial3D.new()
	_nyala[c] = m
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = nyala
	m.emission_energy_multiplier = 0.0
	return m

func lampu(p: Vector3):
	var awal := w.get_child_count()
	super.lampu(p)
	w.get_child(awal + 1).material_override = lampu_bahan

func rumah(p: Vector3, l: float, t: float, d: float):
	var awal := w.get_child_count()
	super.rumah(p, l, t, d)
	for i in range(awal, w.get_child_count()):
		var m = w.get_child(i).material_override
		if m is StandardMaterial3D and m.albedo_color.is_equal_approx(Color("7cc4ff")):
			w.get_child(i).material_override = jendela_bahan

func sebar(mesh: Mesh, c: Color, daftar: Array):
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	mesh.surface_set_material(0, m) if mesh is ArrayMesh else mesh.set("material", m)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = daftar.size()
	for i in daftar.size():
		mm.set_instance_transform(i, daftar[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	w.add_child(n)

func kerucut(bawah: float, atas: float, h: float) -> CylinderMesh:
	var s := CylinderMesh.new()
	s.bottom_radius = bawah
	s.top_radius = atas
	s.height = h
	s.radial_segments = 10
	s.rings = 0
	return s

func titik(jarak_min: float) -> Vector3:
	for i in 30:
		var x := acakan.randf_range(-302, 302)
		var z := acakan.randf_range(-302, 302)
		if jarak_datar(Vector2(x, z)) > jarak_min:
			return Vector3(x, tinggi(x, z), z)
	return Vector3(210, tinggi(210, 0), 0)

func alam():
	acakan.seed = 21
	var batang := []
	var daun := [[], []]
	var badan := StaticBody3D.new()
	w.add_child(badan)
	for i in 650:
		var p := titik(7.0)
		var s := acakan.randf_range(0.8, 1.6)
		if area_jelajah(Vector2(p.x, p.z)):
			continue
		var basis := Basis().scaled(Vector3.ONE * s)
		batang.append(Transform3D(basis, p + Vector3(0, 4 * s, 0)))
		for k in 4:
			var kecil := 1.0 - k * 0.18
			daun[i % 2].append(Transform3D(Basis(Vector3.UP, k).scaled(Vector3(s * kecil, s, s * kecil)), p + Vector3(0, (6.0 + k * 2.2) * s, 0)))
		var bentuk := CollisionShape3D.new()
		bentuk.shape = BoxShape3D.new()
		bentuk.shape.size = Vector3(0.9, 8, 0.9)
		bentuk.position = p + Vector3(0, 4, 0)
		badan.add_child(bentuk)
	sebar(kerucut(0.55, 0.3, 8), Color("6e4526"), batang)
	sebar(kerucut(3.0, 0.0, 4.2), Color("2f6e3b"), daun[0])
	sebar(kerucut(3.0, 0.0, 4.2), Color("47893a"), daun[1])
	var batu := []
	var tangkai := []
	var tudung := []
	for i in 260:
		var p := titik(3.0)
		var ukuran_batu := acakan.randf_range(0.4, 1.3)
		if not area_jelajah(Vector2(p.x, p.z)):
			batu.append(Transform3D(Basis(Vector3.UP, i).scaled(Vector3(1.3, 0.7, 1.0) * ukuran_batu), p))
		var q := titik(3.0)
		if not area_jelajah(Vector2(q.x, q.z)):
			tangkai.append(Transform3D(Basis(), q + Vector3(0, 0.25, 0)))
			tudung.append(Transform3D(Basis(), q + Vector3(0, 0.6, 0)))
	var bulat := SphereMesh.new()
	bulat.radial_segments = 8
	bulat.rings = 4
	bulat.radius = 0.8
	bulat.height = 1.6
	sebar(bulat, Color("9a9ca6"), batu)
	sebar(kerucut(0.14, 0.1, 0.5), Color("f4e9d0"), tangkai)
	sebar(kerucut(0.45, 0.0, 0.4), Color("e04b45"), tudung)

func npc(p: Vector3, nama: String, ucapan: String, baju: Color, arah: Vector3):
	var n = load("res://scripts/knowledge/npc.gd").new()
	n.asal = p
	n.position = p
	n.scale = Vector3.ONE * 1.3
	n.arah = arah
	w.add_child(n)
	w.balok(Vector3(0, 1.25, 0), Vector3(0.8, 1.0, 0.5), baju, false, n)
	w.balok(Vector3(0, 2.15, 0), Vector3(0.75, 0.75, 0.7), Color("ffd2a6"), false, n)
	w.balok(Vector3(0, 2.55, -0.05), Vector3(0.85, 0.25, 0.8), Color("4a2f22"), false, n)
	for x in [-0.17, 0.17]:
		w.balok(Vector3(x, 2.2, 0.36), Vector3(0.1, 0.12, 0.05), Color("20243a"), false, n)
		var kaki := Node3D.new()
		kaki.position = Vector3(x * 1.2, 0.75, 0)
		n.add_child(kaki)
		w.balok(Vector3(0, -0.38, 0), Vector3(0.28, 0.75, 0.32), Color("33467a"), false, kaki)
		n.kaki.append(kaki)
		var bahu := Node3D.new()
		bahu.position = Vector3(x * 3.1, 1.7, 0)
		n.add_child(bahu)
		n.tangan.append(bahu)
		w.balok(Vector3(0, -0.4, 0), Vector3(0.2, 0.85, 0.25), baju.darkened(0.15), false, bahu)
	n.sapa = Label3D.new()
	n.sapa.text = "%s\n%s" % [nama, ucapan]
	n.sapa.position.y = 3.6
	n.sapa.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.sapa.pixel_size = 0.01
	n.sapa.font_size = 40
	n.sapa.outline_size = 12
	n.add_child(n.sapa)
	var model_warga = preload("res://scripts/inti/model_warga.gd")
	model_warga.pasang_nanti(n, model_warga.MODEL[posmod(hash(nama), model_warga.MODEL.size())], "jalan", true)
	for mesh in n.find_children("*", "MeshInstance3D", true, false):
		if not mesh.visible:
			mesh.queue_free()
	n.set_meta("model_warga", true)

func pulau():
	super.pulau()
	alam()
	for t in WILAYAH:
		for f in [0.45, 0.65]:
			var q: Vector2 = t * f
			var samping: Vector2 = t.orthogonal().normalized() * 5.0
			lampu(Vector3(q.x + samping.x, 0, q.y + samping.y))
	var warga := [["Bu Sari", "Sudah baca buku hari ini?"], ["Profesor Budi", "Ayo bereksperimen!"], ["Kak Dita", "Hitung paketnya, ya!"],
		["Pak Joko", "Menabung itu kebiasaan baik."], ["Rani", "Aku mau ke perpustakaan."], ["Tono", "Lihat, pohonnya tinggi sekali!"]]
	var tempat: Array = WILAYAH.duplicate()
	tempat.append_array([Vector2(12, 14), Vector2(-14, -8)])
	for i in tempat.size() * 2:
		var t: Vector2 = tempat[i % tempat.size()]
		var geser := Vector3(-5, 0, 6) if i < tempat.size() else Vector3(5, 0, -6)
		npc(Vector3(t.x, 0, t.y) + geser, warga[i % 6][0], warga[i % 6][1], BUKU[i % 4], Vector3.RIGHT if i % 3 else Vector3.BACK)
	siklus()

func siklus():
	var s = load("res://scripts/knowledge/waktu.gd").new()
	for c in w.get_children():
		if c is DirectionalLight3D:
			s.matahari = c
		elif c is WorldEnvironment:
			s.env = c.environment
	s.langit = s.env.sky.sky_material
	s.lampu_bahan = lampu_bahan
	s.jendela_bahan = jendela_bahan
	s.hias_bahan = hias_bahan
	for t in WILAYAH + [Vector2(0, 8)]:
		var l := OmniLight3D.new()
		l.position = Vector3(t.x, 7, t.y)
		l.omni_range = 26.0
		l.light_color = Color("ffc875")
		w.add_child(l)
		s.lampu_kota.append(l)
	var putih := StandardMaterial3D.new()
	putih.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	putih.disable_fog = true
	var bola := SphereMesh.new()
	bola.radius = 0.9
	bola.height = 1.8
	bola.radial_segments = 4
	bola.rings = 2
	bola.material = putih
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bola
	mm.instance_count = 350
	for i in 350:
		var v := Vector3(acakan.randf_range(-1, 1), acakan.randf_range(0.12, 1), acakan.randf_range(-1, 1)).normalized()
		mm.set_instance_transform(i, Transform3D(Basis(), v * 600.0))
	s.bintang = MultiMeshInstance3D.new()
	s.bintang.multimesh = mm
	w.add_child(s.bintang)
	s.name = "Waktu"
	w.add_child(s)
