extends Node3D
# Area baru ringan: jalur dari ujung distrik selatan ke dermaga lama.
const Data = preload("res://scripts/knowledge/jelajah_data.gd")
const Gabung = preload("res://scripts/inti/optimasi.gd")
const KAYU := Color("8f5c3d")
const KRIM := Color("f5dfb1")
const TEAL := Color("285f68")
const BATU := Color("b9aa90")
const JALAN := Color("e6cb9c")
const HIJAU := Color("4d9662")
var dunia: Node3D
var bahan := {}
var jalur: Node3D

func _ready():
	dunia = get_parent()
	jalur = Node3D.new()
	jalur.name = "Dekorasi"
	add_child(jalur)
	var panjang := Data.JALUR_AKHIR - Data.JALUR_MULAI
	var z := (Data.JALUR_AKHIR + Data.JALUR_MULAI) * 0.5
	# Terrain di koridor ini rata (y=-0.05) dan tetap menjadi lantai physics.
	kotak(Vector3(0, 0.021, z), Vector3(5, 0.045, panjang), JALAN)
	for x in [-2.65, 2.65]:
		kotak(Vector3(x, 0.045, z), Vector3(0.35, 0.09, panjang), BATU)
	# Garis melintang seperti sambungan batu, tidak membuat polisi tidur.
	for q in range(227, 313, 4):
		kotak(Vector3(0, 0.047, q), Vector3(4.98, 0.009, 0.08), Color("ccb28a"))
	papan_masuk()
	for i in Data.POS.size():
		pos_belajar(i)
	# Penanda kecil di kedua tepi; tidak mengganggu jalur berjalan.
	for q in [232, 258, 286, 309]:
		for x in [-3.6, 3.6]:
			patok(Vector3(x, 0, q))
	Gabung.gabung(jalur, 0, 0.0)

func material(c: Color, nyala := false) -> StandardMaterial3D:
	var id := str(c.to_html()) + str(nyala)
	if not bahan.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.85
		if nyala:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = 0.25
		bahan[id] = m
	return bahan[id]

func mesh_baru(pos: Vector3, mesh: Mesh, c: Color, nyala := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = material(c, nyala)
	m.position = pos
	jalur.add_child(m)
	return m

func kotak(pos: Vector3, ukuran: Vector3, c: Color, padat := false, nyala := false):
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	var m := mesh_baru(pos, mesh, c, nyala)
	if padat:
		var badan := StaticBody3D.new()
		var bentuk := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = ukuran
		bentuk.shape = shape
		badan.add_child(bentuk)
		m.add_child(badan)

func tabung(pos: Vector3, r: float, h: float, c: Color, atas := -1.0, padat := false, nyala := false):
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = r
	mesh.top_radius = r if atas < 0 else atas
	mesh.height = h
	mesh.radial_segments = 12
	mesh.rings = 0
	var m := mesh_baru(pos, mesh, c, nyala)
	if padat:
		var badan := StaticBody3D.new()
		var bentuk := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = maxf(r, mesh.top_radius)
		shape.height = h
		bentuk.shape = shape
		badan.add_child(bentuk)
		m.add_child(badan)

func bulat(pos: Vector3, r: float, c: Color):
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2
	mesh.radial_segments = 10
	mesh.rings = 5
	mesh_baru(pos, mesh, c)

func label(pos: Vector3, teks: String, warna: Color, ukuran: int, pixel := 0.007) -> Label3D:
	var l := Label3D.new()
	l.position = pos
	l.text = teks
	l.modulate = warna
	l.font_size = ukuran
	l.pixel_size = pixel
	l.outline_size = 8
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.visibility_range_end = 52.0
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	jalur.add_child(l)
	return l

func papan_masuk():
	var z := Data.JALUR_MULAI + 0.4
	for x in [-3.45, 3.45]:
		kotak(Vector3(x, 0.28, z), Vector3(0.8, 0.56, 0.8), BATU, true)
		kotak(Vector3(x, 2.45, z), Vector3(0.35, 4.8, 0.35), KAYU, true)
		kotak(Vector3(x, 4.8, z), Vector3(0.6, 0.22, 0.65), KRIM)
	kotak(Vector3(0, 4.47, z), Vector3(7.2, 1.18, 0.32), TEAL)
	kotak(Vector3(0, 5.11, z), Vector3(7.45, 0.16, 0.42), KRIM)
	for muka in [-1.0, 1.0]:
		var judul := label(Vector3(0, 4.65, z + muka * 0.18), "JALUR JELAJAH PESISIR", Color.WHITE, 46, 0.006)
		var sub := label(Vector3(0, 4.24, z + muka * 0.18), "3 POS BELAJAR  •  DERMAGA", Color("ffe2a0"), 29, 0.006)
		for l in [judul, sub]:
			l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			l.rotation.y = PI if muka < 0 else 0.0

func patok(p: Vector3):
	tabung(p + Vector3(0, 0.48, 0), 0.16, 0.96, KAYU, -1, true)
	tabung(p + Vector3(0, 1.0, 0), 0.21, 0.2, Color("ffdc9a"), -1, false, true)
	tabung(p + Vector3(0, 1.13, 0), 0.24, 0.10, TEAL)

func pos_belajar(i: int):
	var d: Dictionary = Data.POS[i]
	var p: Vector3 = d.p
	var cat: Color = d.warna
	var sisi := signf(p.x)
	# Sambungan datar dari jalur ke pelataran; tidak ada collider yang menutupi pintu masuk.
	kotak(Vector3(sisi * 4.9, 0.024, p.z), Vector3(5, 0.048, 3.4), JALAN)
	kotak(p + Vector3(0, 0.025, 0), Vector3(9.3, 0.05, 8.6), KRIM)
	for q in [-4.0, 4.0]:
		kotak(p + Vector3(0, 0.052, q), Vector3(9.25, 0.10, 0.22), BATU)
	# Papan di sisi belakang area, tidak menghalangi koridor.
	var belakang := p + Vector3(sisi * 3.5, 0, -2.35)
	for dz in [-1.4, 1.4]:
		kotak(belakang + Vector3(0, 1.6, dz), Vector3(0.24, 3.2, 0.24), KAYU, true)
	kotak(belakang + Vector3(0, 2.5, 0), Vector3(0.25, 1.15, 3.8), cat)
	kotak(belakang + Vector3(0, 3.14, 0), Vector3(0.45, 0.16, 4.0), KRIM)
	label(p + Vector3(0, 3.65, 0), "%d. %s" % [i + 1, d.nama], Color.WHITE, 45)
	label(p + Vector3(0, 3.15, 0), "Dekati • J untuk belajar", Color("ffe5aa"), 32)
	# Akses bebas di bagian tengah (pemain berdiri di sini untuk interaksi).
	var model := p + Vector3(sisi * 1.85, 0, 1.65)
	match i:
		0:
			tabung(model + Vector3(0, 0.32, 0), 1.0, 0.64, BATU, -1, true)
			tabung(model + Vector3(0, 0.67, 0), 0.9, 0.08, Color("7f593b"))
			tabung(model + Vector3(0, 1.48, 0), 0.18, 1.6, KAYU)
			for a in range(5):
				var f := float(a) * TAU / 5
				bulat(model + Vector3(cos(f) * 0.45, 2.45 + (a % 2) * 0.25, sin(f) * 0.45), 0.62, HIJAU.lightened((a % 2) * 0.13))
		1:
			tabung(model + Vector3(0, 0.25, 0), 1.05, 0.5, BATU, -1, true)
			for y in range(4):
				tabung(model + Vector3(0, 0.8 + y * 0.52, 0), 0.62 - y * 0.055, 0.52, Color("e46f57") if y % 2 else KRIM, 0.57 - y * 0.055)
			tabung(model + Vector3(0, 2.83, 0), 0.42, 0.48, Color("ffe4a5"), -1, false, true)
			tabung(model + Vector3(0, 3.15, 0), 0.58, 0.20, TEAL, 0.08)
		2:
			for j in range(2):
				var q := model + Vector3(0, 0, (j - 0.5) * 1.3)
				var c: Color = [HIJAU, Color("4289bf")][j]
				kotak(q + Vector3(0, 0.6, 0), Vector3(1.0, 1.2, 1.0), c, true)
				kotak(q + Vector3(0, 1.22, 0), Vector3(1.1, 0.16, 1.1), c.darkened(0.25))
				kotak(q + Vector3(-sisi * 0.52, 0.82, 0), Vector3(0.035, 0.18, 0.64), Color("293c44"))
	# Dudukan sederhana di tepi luar, bukan di lorong utama.
	var bangku := p + Vector3(sisi * 1.7, 0, -3.0)
	kotak(bangku + Vector3(0, 0.56, 0), Vector3(2.2, 0.16, 0.64), KAYU, true)
	kotak(bangku + Vector3(0, 0.98, -0.28), Vector3(2.2, 0.46, 0.12), KAYU)
	for x in [-0.78, 0.78]:
		kotak(bangku + Vector3(x, 0.25, 0), Vector3(0.18, 0.5, 0.55), TEAL)
