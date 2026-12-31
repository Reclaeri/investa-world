extends Node3D
# Poles grafis Kindness Village (desa) dan Innovation Island (teknologi).
# Karakter tidak disentuh. Material tetap StandardMaterial3D agar kode lama aman.
var w
var tekno := false
var tekstur := {}
var sudah := {}
var melayang: Array[Node3D] = []
var waktu := 0.0

func _ready():
	tekno = w.lokasi == 4
	await get_tree().physics_frame
	await get_tree().physics_frame
	poles_material(w)
	suasana()
	hiasan_tanah()
	if tekno:
		jendela_kaca()
		poles_aset_pulau()
		kota_masa_depan()
	else: langit_desa()
	# Hanya dekorasi statis yang menjadi anak langsung; drone dan layang-layang tetap terpisah.
	preload("res://scripts/inti/optimasi.gd").gabung(self, 0, 36.0, true)

# ---------- material ----------
func pola(jenis: String) -> ImageTexture:
	if tekstur.has(jenis): return tekstur[jenis]
	var n := FastNoiseLite.new()
	n.seed = 7
	n.frequency = 0.09
	var img := Image.create(64, 64, true, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var c := 0.93 + n.get_noise_2d(x, y) * 0.09
			match jenis:
				"kayu":
					c = 0.9 + n.get_noise_2d(x * 0.25, y * 3.0) * 0.16
					if y % 16 == 0: c = 0.68
				"genteng":
					var geser := 8 if (y / 16) % 2 else 0
					c = 0.76 + (y % 16) / 16.0 * 0.24
					if (x + geser) % 16 == 0: c = 0.7
				"panel":
					if x == 0 or y == 0: c = 0.84
				"bata":
					var geser2 := 16 if (y / 16) % 2 else 0
					if y % 16 == 0 or (x + geser2) % 32 == 0: c = 0.8
			img.set_pixel(x, y, Color(c, c, c))
	img.generate_mipmaps()
	tekstur[jenis] = ImageTexture.create_from_image(img)
	return tekstur[jenis]

func jenis_dari(c: Color, ukuran: Vector3) -> String:
	if c.h > 0.2 and c.h < 0.45 and c.s > 0.3: return "halus"
	if tekno:
		return "panel" if maxf(ukuran.x, ukuran.y) > 1.5 else "halus"
	if (c.h < 0.04 or c.h > 0.96) and c.s > 0.45 and ukuran.y < 0.6: return "genteng"
	if c.h > 0.04 and c.h < 0.12 and c.s > 0.4 and c.v < 0.75: return "kayu"
	if c.s < 0.3 and ukuran.y > 2.0: return "bata"
	return "halus"

func poles_material(akar: Node):
	for m in akar.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or karakter(m): continue
		if m.mesh is PrimitiveMesh:
			var bahan = m.material_override
			if not bahan is StandardMaterial3D or sudah.has(bahan): continue
			sudah[bahan] = true
			if bahan.albedo_texture or bahan.emission_enabled or bahan.transparency != 0 or bahan.shading_mode == 0: continue
			var ukuran: Vector3 = m.mesh.get_aabb().size
			bahan.albedo_texture = pola(jenis_dari(bahan.albedo_color, ukuran))
			bahan.uv1_triplanar = true
			bahan.uv1_scale = Vector3.ONE * (0.2 if tekno else 0.45)
			bahan.roughness = 0.45 if tekno else 0.92
			if tekno: bahan.metallic_specular = 0.7
		elif m.mesh.resource_path.begins_with("res://aset/"):
			for i in m.mesh.get_surface_count():
				var asli = m.get_active_material(i)
				if not asli is StandardMaterial3D or m.material_override: continue
				if not sudah.has(asli):
					var baru: StandardMaterial3D = asli.duplicate()
					baru.rim_enabled = true
					baru.rim = 0.35 if tekno else 0.18
					baru.roughness = minf(baru.roughness, 0.6 if tekno else 0.9)
					baru.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					sudah[asli] = baru
				m.set_surface_override_material(i, sudah[asli])

func karakter(n: Node) -> bool:
	while n and n != w:
		if n is CharacterBody3D or n.find_child("*AnimationPlayer*", false, false): return true
		if n.scene_file_path.contains("/karakter/"): return true
		n = n.get_parent()
	return false

# ---------- aset Innovation Island ----------
# Kaca berbingkai dengan gradasi dan pantulan, pengganti kotak warna polos.
func jendela_kaca():
	if not "jam" in w: return
	var img := Image.create(64, 64, true, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var c := Color(0.62, 0.78, 0.95).lerp(Color(1.0, 0.93, 0.8), y / 63.0)
			if absi(x + y - 52) < 5 or absi(x + y - 66) < 2: c = c.lightened(0.45)
			if x < 4 or x > 59 or y < 4 or y > 59 or absi(x - 32) < 2: c = Color(0.16, 0.22, 0.3)
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	var m: StandardMaterial3D = w.jam.jendela_bahan
	m.albedo_texture = t
	m.emission_texture = t
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	m.uv1_scale = Vector3(3, 2, 1) # satu gambar penuh per sisi BoxMesh
	m.roughness = 0.15

# Bayangan lembut di kaki aset paket dan material yang sedikit lebih mengilap.
func poles_aset_pulau():
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.32), Color(0, 0, 0, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	var bayang := StandardMaterial3D.new()
	bayang.albedo_texture = t
	bayang.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bayang.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for n in w.find_children("*", "Node3D", true, false):
		if not n.scene_file_path.begins_with("res://aset/nature/paket/") or karakter(n): continue
		var kotak := AABB()
		var ada := false
		for m in n.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null: continue
			var a: AABB = (n.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
			kotak = kotak.merge(a) if ada else a
			ada = true
			for i in m.mesh.get_surface_count():
				var mat = m.get_active_material(i)
				if mat is StandardMaterial3D:
					mat.roughness = minf(mat.roughness, 0.45)
					mat.metallic_specular = 0.65
		var skala: float = n.global_transform.basis.get_scale().x
		if not ada or maxf(kotak.size.x, kotak.size.z) * skala < 0.5: continue
		var alas := PlaneMesh.new()
		alas.size = Vector2(kotak.size.x, kotak.size.z) * 1.35
		var c := kotak.get_center()
		var s := bentuk(alas, Vector3(c.x, kotak.position.y + 0.04 / skala, c.z), bayang, n)
		s.visibility_range_end = 60.0

# ---------- suasana ----------
func bahan(c: Color, nyala := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if nyala > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = nyala
	return m

func bentuk(mesh: Mesh, p: Vector3, mat: Material, induk: Node = self) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = p
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	induk.add_child(m)
	return m

func silinder(bawah: float, atas: float, t: float, sisi := 8) -> CylinderMesh:
	var s := CylinderMesh.new()
	s.bottom_radius = bawah
	s.top_radius = atas
	s.height = t
	s.radial_segments = sisi
	s.rings = 1
	return s

func kubus(s: Vector3) -> BoxMesh:
	var k := BoxMesh.new()
	k.size = s
	return k

func suasana():
	for c in w.get_children():
		if c is WorldEnvironment:
			var e: Environment = c.environment
			e.adjustment_enabled = true
			e.adjustment_saturation = 1.12 if tekno else 1.05
			e.adjustment_contrast = 1.06
			e.glow_enabled = not w.desa_ringan
			e.glow_intensity = 0.25
			e.glow_hdr_threshold = 1.2
	if tekno and "jam" in w:
		# kaca biru tua dengan cahaya hangat lembut, bukan putih menyilaukan
		w.jam.jendela_bahan.albedo_color = Color("35617a")
		w.jam.jendela_bahan.emission = Color("6b441a")
		w.jam.jendela_bahan.roughness = 0.25
	if w.desa_ringan: return
	var p := CPUParticles3D.new()
	var k := kubus(Vector3.ONE * 0.11 if tekno else Vector3(0.22, 0.03, 0.14))
	var mt := bahan(Color("7df6ff") if tekno else Color("e8b44c"), 1.6 if tekno else 0.0)
	k.material = mt
	p.mesh = k
	p.amount = 60
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(22, 3, 22)
	p.gravity = Vector3.ZERO
	p.direction = Vector3.UP if tekno else Vector3(1, -0.6, 0.3)
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.8
	p.position.y = 3.0 if tekno else 6.0
	p.name = "Butiran"
	add_child(p)

# Lampu pintar (teknologi) atau rumpun bambu (desa), hanya di tanah kosong dan datar.
func kosong(x: float, z: float) -> float:
	var ruang := get_world_3d().direct_space_state
	var tinggi := INF
	for d in [Vector2.ZERO, Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(x + d.x, 40, z + d.y), Vector3(x + d.x, -5, z + d.y))
		var h := ruang.intersect_ray(q)
		if h.is_empty() or h.position.y < -0.5 or h.position.y > 1.0: return INF
		if tinggi != INF and absf(h.position.y - tinggi) > 0.15: return INF
		tinggi = h.position.y
	return tinggi

func hiasan_tanah():
	var r := RandomNumberGenerator.new()
	r.seed = 91
	var tiang := bahan(Color("dfe9f2") if tekno else Color("7a9b3c"))
	var ujung := bahan(Color("5ff2ff") if tekno else Color("5f9a38"), 2.0 if tekno else 0.0)
	var jumlah := 0
	for i in 500:
		if jumlah >= (18 if w.desa_ringan else 40): break
		var x := r.randf_range(-70, 70)
		var z := r.randf_range(-55, 55)
		var y := kosong(x, z)
		if y == INF: continue
		jumlah += 1
		var p := Vector3(x, y, z)
		if tekno:
			bentuk(silinder(0.14, 0.07, 2.2), p + Vector3.UP * 1.1, tiang)
			var t := TorusMesh.new()
			t.inner_radius = 0.28
			t.outer_radius = 0.36
			bentuk(t, p + Vector3.UP * 2.35, ujung)
		else:
			for j in 5:
				var q := p + Vector3(r.randf_range(-0.6, 0.6), 0, r.randf_range(-0.6, 0.6))
				var t := r.randf_range(2.0, 3.6)
				bentuk(silinder(0.07, 0.05, t, 5), q + Vector3.UP * t / 2, tiang)
				bentuk(silinder(0.55, 0.0, 0.9, 6), q + Vector3.UP * t, ujung)

# Menara futuristik di pulau-pulau kecil jauh di laut, plus drone.
func kota_masa_depan():
	var badan := bahan(Color("e8f2fa"))
	badan.albedo_texture = pola("panel")
	badan.uv1_triplanar = true
	badan.uv1_scale = Vector3.ONE * 0.12
	var kaca := bahan(Color("3fb6e8"), 0.6)
	var batu := bahan(Color("888879"))
	for i in 12:
		var a := i * TAU / 12.0 + 0.2
		# di luar garis pantai (superelips) agar tidak menabrak daratan
		var u := Vector2(signf(cos(a)) * sqrt(absf(cos(a))), signf(sin(a)) * sqrt(absf(sin(a))))
		var q2: Vector2 = w.dunia.jelajah.BATAS * u * (1.45 + (i % 3) * 0.08)
		var p := Vector3(q2.x, 0, q2.y)
		bentuk(silinder(17, 13, 4, 12), p, batu)
		for j in 3:
			var t := 18.0 + ((i + j * 2) % 5) * 8.0
			var q := p + Vector3((j - 1) * 7.0, t / 2, (j % 2) * 6.0)
			bentuk(silinder(3.0, 1.8, t, 10), q, badan)
			for k in 3:
				bentuk(silinder(3.1 - k * 0.3, 3.0 - k * 0.3, 0.8, 10), q + Vector3.UP * (k * t * 0.25 - t * 0.2), kaca)
			bentuk(silinder(1.8, 0.0, 5.0, 10), q + Vector3.UP * (t / 2 + 2.5), kaca)
	for i in 6:
		var d := Node3D.new()
		d.position = Vector3(-40 + i * 16, 14 + i % 3 * 2, -30 + i % 2 * 45)
		add_child(d)
		bentuk(kubus(Vector3(1.1, 0.35, 1.1)), Vector3.ZERO, badan, d)
		for s in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			bentuk(silinder(0.45, 0.45, 0.05), Vector3(s.x * 0.8, 0.22, s.y * 0.8), kaca, d)
		melayang.append(d)

# Layang-layang di atas sawah.
func langit_desa():
	for i in 7:
		var d := Node3D.new()
		d.position = Vector3(-60 + i * 20, 20 + i % 3 * 4, -45 + i % 2 * 85)
		add_child(d)
		var warna := bahan(Color.from_hsv(i / 7.0, 0.65, 0.95))
		bentuk(kubus(Vector3(1.6, 1.6, 0.05)), Vector3.ZERO, warna, d).rotation.z = PI / 4
		for j in 6:
			bentuk(kubus(Vector3(0.25, 0.12, 0.05)), Vector3(sin(j) * 0.3, -1.5 - j * 0.45, 0), warna, d)
		melayang.append(d)

func _process(delta: float):
	waktu += delta
	for i in melayang.size():
		var d := melayang[i]
		d.position.x += sin(waktu * 0.3 + i) * delta * (2.5 if tekno else 0.8)
		d.position.y += cos(waktu * 1.1 + i) * delta * 0.5
		d.rotation.y = sin(waktu * 0.4 + i) * 0.6
	var p := get_node_or_null("Butiran")
	var k := get_viewport().get_camera_3d()
	if p and k:
		p.position.x = k.global_position.x
		p.position.z = k.global_position.z
