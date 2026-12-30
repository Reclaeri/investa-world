extends Node3D
## Tahap 5: furnishing modular pada ruang kosong yang diaudit, bukan sebar acak.
## Semua geometri visual statis dibatch per kawasan/petak, collider dan label terpisah.
const Layout = preload("res://scripts/knowledge/detail_kawasan_data.gd")
const Gabung = preload("res://scripts/inti/optimasi.gd")
const Generator = preload("res://scripts/knowledge/kota_baru.gd")
const KAYU := Color("9f7350")
const KAYU_GELAP := Color("654d42")
const BATU := Color("d7cbb8")
const LOGAM := Color("354b55")
const KRIM := Color("fff2d9")
var dunia: Node3D
var gen
var elemen: Node3D
var zona_mesh := {}
var bahan := {}
var cache_mesh := {}
var daftar_objek: Array[Node3D] = []
var tapak: Array[Rect2] = []
var gagal: Array[String] = []
var titik_lampu: Array[Vector3] = []
var jumlah_primitif := 0
var jumlah_mesh := 0
var objek: Node3D
var visual: Node3D
var badan: StaticBody3D
var palet: Array[Color] = []
var batas := AABB()
var batas_ada := false
var marka: Node3D

func _ready():
	dunia = get_parent()
	gen = Generator.new(dunia)
	elemen = Node3D.new()
	elemen.name = "Elemen"
	add_child(elemen)
	for i in Layout.RANCANGAN.size():
		buat_elemen(Layout.RANCANGAN[i], i)
	buat_marka()
	# Setiap petak/material satu mesh; tidak menambah sumber cahaya realtime.
	for v in zona_mesh.values():
		Gabung.gabung(v, 0, 32.0)
		for m in v.get_children():
			if m is MeshInstance3D:
				m.visibility_range_end = 140.0
				jumlah_mesh += 1
	Gabung.gabung(marka, 0, 32.0)
	jumlah_mesh += marka.get_child_count()
	for m in marka.get_children():
		if m is MeshInstance3D:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cahaya_taman()

# Terrain lama dibuat dari segitiga grid 4m. Interpolasi sesuai indeks mesh asli.
func tinggi_lantai(p: Vector2) -> float:
	var x := floorf((p.x + 340.0) / 4.0) * 4.0 - 340.0
	var z := floorf((p.y + 340.0) / 4.0) * 4.0 - 340.0
	var fx := (p.x - x) / 4.0
	var fz := (p.y - z) / 4.0
	var h00: float = gen.tinggi(x, z)
	var h10: float = gen.tinggi(x + 4.0, z)
	var h01: float = gen.tinggi(x, z + 4.0)
	var h11: float = gen.tinggi(x + 4.0, z + 4.0)
	if fx + fz <= 1.0:
		return h00 * (1.0 - fx - fz) + h10 * fx + h01 * fz
	return h11 * (fx + fz - 1.0) + h01 * (1.0 - fx) + h10 * (1.0 - fz)

func buat_elemen(d: Array, i: int):
	var p: Vector2 = d[2]
	var r := Layout.tapak(d)
	var h := tinggi_lantai(p)
	var bawah := h
	var atas := h
	for a in [-0.5, 0.5]:
		for b in [-0.5, 0.5]:
			var q := p + r.size * Vector2(a, b)
			var y := tinggi_lantai(q)
			bawah = minf(bawah, y)
			atas = maxf(atas, y)
	# Pemeriksaan awal: jangan membangun di air, badan jalan/trotoar, lereng, atau tapak baru lain.
	if gen.di_sungai(p) or gen.di_jalan(p, r.size, 2.0) or atas - bawah > 0.16 or bawah < -0.15 or atas > 0.25 or tapak.any(func(k): return k.grow(0.18).intersects(r)):
		gagal.append("%s_%s_%d" % [d[0], d[1], i])
		return
	tapak.append(r)
	objek = Node3D.new()
	objek.name = "%s_%s_%02d" % [d[0], d[1], i]
	objek.position = Vector3(p.x, bawah, p.y)
	objek.rotation.y = deg_to_rad(float(d[3]))
	objek.set_meta("kawasan", d[0])
	objek.set_meta("tipe", d[1])
	objek.set_meta("tapak", r)
	objek.set_meta("rancangan", i)
	elemen.add_child(objek)
	daftar_objek.append(objek)
	if not zona_mesh.has(d[0]):
		var v := Node3D.new()
		v.name = "Visual_" + d[0]
		add_child(v)
		zona_mesh[d[0]] = v
	visual = zona_mesh[d[0]]
	badan = null
	palet.clear()
	for hex in Layout.PALET[d[0]]:
		palet.append(Color(hex))
	batas_ada = false
	match d[1]:
		"pot": pot(i)
		"tree": pohon(d[4])
		"shrub": semak(i)
		"flowers": bunga(i)
		"bench": bangku()
		"bin": tempat_sampah()
		"notice": pengumuman(d[4])
		"direction": arah(d[4])
		"street": nama_jalan(d[4])
		"traffic": rambu()
		"shelter": halte()
		"rack": parkir()
		"lamp": lampu()
		"picnic": piknik(i)
		"cart": gerobak(d[4])
		"ornament": ornamen(d[4])
		"landmark": kompas()
		"paving": ubin()
	objek.set_meta("batas_visual", batas)
	objek.set_meta("padat", badan != null)

func mat(c: Color) -> StandardMaterial3D:
	var k := c.to_html()
	if not bahan.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.86
		bahan[k] = m
	return bahan[k]

func bentuk(mesh: Mesh, p: Vector3, c: Color, rot := Vector3.ZERO, shape: Shape3D = null, m_override: Material = null):
	var tr := Transform3D(Basis.from_euler(rot), p)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat(c) if m_override == null else m_override
	m.transform = objek.transform * tr
	visual.add_child(m)
	jumlah_primitif += 1
	var bb := tr * mesh.get_aabb()
	batas = batas.merge(bb) if batas_ada else bb
	batas_ada = true
	if shape != null:
		if badan == null:
			badan = StaticBody3D.new()
			badan.name = "Collider"
			badan.collision_layer = 1
			badan.collision_mask = 0
			objek.add_child(badan)
		var cs := CollisionShape3D.new()
		cs.transform = tr
		cs.shape = shape
		badan.add_child(cs)

func kotak(p: Vector3, u: Vector3, c: Color, padat := false, rot := Vector3.ZERO, m: Material = null):
	var k := "b" + str(u)
	if not cache_mesh.has(k):
		var mesh := BoxMesh.new()
		mesh.size = u
		cache_mesh[k] = mesh
	var shape: BoxShape3D
	if padat:
		shape = BoxShape3D.new()
		shape.size = u
	bentuk(cache_mesh[k], p, c, rot, shape, m)

func tabung(p: Vector3, r: float, h: float, c: Color, top := -1.0, padat := false, rot := Vector3.ZERO, m: Material = null):
	var rt := r if top < 0 else top
	var k := "c%s,%s,%s" % [r, rt, h]
	if not cache_mesh.has(k):
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = r
		mesh.top_radius = rt
		mesh.height = h
		mesh.radial_segments = 12
		mesh.rings = 0
		cache_mesh[k] = mesh
	var shape: CylinderShape3D
	if padat:
		shape = CylinderShape3D.new()
		shape.radius = maxf(r, rt)
		shape.height = h
	bentuk(cache_mesh[k], p, c, rot, shape, m)

func bulat(p: Vector3, u: Vector3, c: Color):
	# Ellipsoid flat low-poly melalui skala primitif sphere; tidak menambah collision daun.
	var k := "s" + str(u)
	if not cache_mesh.has(k):
		var s := SphereMesh.new()
		s.radius = 0.5
		s.height = 1
		s.radial_segments = 9
		s.rings = 4
		# Skalakan vertex pada satu ArrayMesh, sehingga batching memakai AABB aktual.
		var a := s.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in v.size():
			v[i] *= u
			normals[i] = (normals[i] / u).normalized()
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = normals
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		cache_mesh[k] = mesh
	bentuk(cache_mesh[k], p, c)

func cincin(p: Vector3, inner: float, outer: float, c: Color, rot: Vector3):
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 24
	mesh.ring_segments = 8
	bentuk(mesh, p, c, rot)

func label(p: Vector3, teks: String, lebar: float, ukuran := 38, warna := Color.WHITE, belakang := false):
	var l := Label3D.new()
	l.position = p
	l.text = teks
	l.font_size = ukuran
	l.pixel_size = 0.005
	l.width = lebar / l.pixel_size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.outline_size = 5
	l.outline_modulate = Color("263a42")
	l.modulate = warna
	l.rotation.y = PI if belakang else 0.0
	l.visibility_range_end = 52.0
	objek.add_child(l)

func label_dua(p: Vector3, teks: String, lebar: float, ukuran := 38):
	label(p, teks, lebar, ukuran)
	label(Vector3(p.x, p.y, -p.z), teks, lebar, ukuran, Color.WHITE, true)

func tanaman(p: Vector3, tone: Color, indeks: int, skala := 1.0):
	# Daun rendah, tangkai benar-benar menyentuh tanah/soil, bunga menempel pada tangkai.
	for a in [-1.0, 1.0]:
		var q := p + Vector3(a * 0.11 * skala, 0.15 * skala, 0)
		bulat(q, Vector3(0.30, 0.26, 0.18) * skala, palet[2].lightened(0.11 if a > 0 else 0.0))
	tabung(p + Vector3(0, 0.28 * skala, 0), 0.034 * skala, 0.56 * skala, palet[2])
	var tengah := p + Vector3(0, 0.56 * skala, 0)
	for i in range(5):
		var a := float(i) * TAU / 5
		bulat(tengah + Vector3(cos(a) * 0.105 * skala, 0, sin(a) * 0.105 * skala), Vector3(0.17, 0.16, 0.17) * skala, tone)
	bulat(tengah + Vector3(0, 0.035, 0), Vector3(0.17, 0.14, 0.17) * skala, Color("ffd46d") if indeks % 2 == 0 else KRIM)

func pot(i: int):
	tabung(Vector3(0, 0.29, 0), 0.55, 0.58, palet[0], 0.67, true)
	tabung(Vector3(0, 0.58, 0), 0.72, 0.13, palet[1], 0.70)
	tabung(Vector3(0, 0.645, 0), 0.6, 0.05, Color("765a43"))
	for j in range(5):
		var a := j * TAU / 5 + i * 0.2
		tanaman(Vector3(cos(a) * 0.32, 0.67, sin(a) * 0.32), palet[3 + j % 3], i+j, 0.8 + (j % 2) * 0.13)

func pohon(tipe: String):
	# 5 siluet: kolumnar, bulat, coral, amber, jacaranda. Batang tetap padat.
	tabung(Vector3(0, 1.84, 0), 0.25, 3.68, KAYU_GELAP, 0.14, true)
	tabung(Vector3(0, 0.12, 0), 0.54, 0.24, BATU, 0.45)
	var c := palet[2]
	match tipe:
		"columnar":
			bulat(Vector3(0, 4.68, 0), Vector3(1.65, 3.3, 1.65), c)
			bulat(Vector3(0.24, 5.10, 0.12), Vector3(1.05, 2.0, 1.05), c.lightened(0.14))
		"amber", "coral", "jacaranda", "round":
			if tipe == "amber": c = Color("d69a53")
			elif tipe == "coral": c = Color("e6a483")
			elif tipe == "jacaranda": c = Color("ad91cb")
			bulat(Vector3(0, 4.28, 0), Vector3(2.45, 2.35, 2.45), c)
			for j in range(4):
				var a := 0.3 + float(j) * TAU / 4
				bulat(Vector3(cos(a) * 0.96, 4.05 + (j % 2) * 0.38, sin(a) * 0.96), Vector3(1.68, 1.82, 1.68), c.lightened(0.06 + j * 0.025))
			bulat(Vector3(0.1, 5.20, 0.1), Vector3(1.75, 1.65, 1.65), c.lightened(0.12))

func semak(i: int):
	# Pockets asimetris; bentuk rendah dan beralas, bukan semak mengapung.
	kotak(Vector3(0, 0.08, 0), Vector3(2.80, 0.16, 1.60), BATU, true)
	kotak(Vector3(0, 0.17, 0), Vector3(2.62, 0.06, 1.42), Color("705944"))
	for j in range(3):
		var x := -0.93 + j * 0.9
		bulat(Vector3(x, 0.58 + (j % 2) * 0.09, 0.08 * (j - 1)), Vector3(1.0, 0.95, 1.2), palet[2].lightened(j * 0.07))
		tanaman(Vector3(x, 0.18, 0.55), palet[3 + (j+i)%3], j, 0.65)

func bunga(i: int):
	kotak(Vector3(0, 0.08, 0), Vector3(2.92, 0.16, 1.62), palet[0], true)
	kotak(Vector3(0, 0.17, 0), Vector3(2.72, 0.06, 1.42), Color("81634a"))
	for j in range(8):
		var x := -1.08 + (j % 4) * 0.72
		var z := -0.42 + int(j / 4.0) * 0.82 + 0.06 * sin(j + i)
		tanaman(Vector3(x, 0.20, z), palet[3 + (j + i) % 3], j, 0.75 + j % 3 * 0.1)

func bangku():
	for x in [-0.98, 0.98]:
		kotak(Vector3(x, 0.33, 0), Vector3(0.23, 0.66, 0.97), LOGAM, true)
		kotak(Vector3(x, 1.02, -0.45), Vector3(0.17, 0.92, 0.16), LOGAM)
	for j in range(3):
		kotak(Vector3(0, 0.72, -0.33 + j * 0.33), Vector3(2.68, 0.16, 0.29), KAYU, true)
	for j in range(2):
		kotak(Vector3(0, 1.12 + j * 0.28, -0.50), Vector3(2.68, 0.24, 0.13), palet[0], true)
	kotak(Vector3(0, 0.20, 0), Vector3(2.12, 0.16, 0.17), KAYU_GELAP)

func tempat_sampah():
	# Dua kompartemen jelas; tidak mengambil koin atau membuka menu lain.
	for i in range(2):
		var x := (i - 0.5) * 0.62
		var c := Color("4c9c70") if i == 0 else Color("4e92be")
		kotak(Vector3(x, 0.58, 0), Vector3(0.56, 1.16, 0.84), c, true)
		kotak(Vector3(x, 1.20, 0), Vector3(0.62, 0.14, 0.97), c.darkened(0.25))
		kotak(Vector3(x, 0.98, 0.426), Vector3(0.42, 0.15, 0.025), LOGAM)
		label(Vector3(x, 0.62, 0.43), "ORG" if i == 0 else "NON", 0.54, 22)

func tiang(x: float, z: float, h: float, c: Color = LOGAM):
	tabung(Vector3(x, 0.10, z), 0.28, 0.20, BATU, 0.24)
	tabung(Vector3(x, h * 0.5, z), 0.12, h, c, -1, true)

func pengumuman(teks: String):
	for x in [-1.02, 1.02]:
		tiang(x, 0, 2.9, KAYU_GELAP)
	kotak(Vector3(0, 2.20, 0), Vector3(2.65, 1.66, 0.2), KAYU_GELAP, true)
	kotak(Vector3(0, 2.20, 0.113), Vector3(2.46, 1.49, 0.035), KRIM)
	kotak(Vector3(0, 2.79, 0.14), Vector3(2.45, 0.36, 0.06), palet[0])
	var data := teks.split("|")
	label(Vector3(0, 2.79, 0.18), data[0], 2.36, 30)
	var isi := "\n".join(data.slice(1))
	label(Vector3(0, 2.13, 0.14), isi, 2.28, 27, Color("35434b"))
	kotak(Vector3(0, 3.10, 0), Vector3(2.77, 0.16, 0.7), palet[0])

func arah(teks: String):
	tiang(0, 0, 3.3)
	var list := teks.split(";")
	for i in range(list.size()):
		var data := list[i].split("|")
		var y := 2.88 - i * 0.65
		var x := 0.13 if i == 0 else -0.13
		kotak(Vector3(x, y, 0), Vector3(2.45, 0.59, 0.16), palet[0] if i == 0 else palet[0].darkened(0.17))
		label_dua(Vector3(x, y, 0.09), "%s\n%s" % [data[0], data[1]], 2.28, 28)

func nama_jalan(teks: String):
	tiang(0, 0, 2.95)
	kotak(Vector3(0, 2.70, 0), Vector3(2.55, 0.52, 0.18), Color("2d786b"))
	label_dua(Vector3(0, 2.70, 0.10), teks, 2.40, 32)

func rambu():
	tiang(0, 0, 2.95)
	# Rambu penyeberangan low-poly (bukan sistem lampu lalu lintas atau AI baru).
	kotak(Vector3(0, 2.65, 0), Vector3(1.05, 1.05, 0.10), Color("3f84c3"))
	kotak(Vector3(0, 2.65, 0.065), Vector3(0.68, 0.68, 0.045), KRIM, false, Vector3(0,0,PI/4))
	bulat(Vector3(0, 2.88, 0.10), Vector3(0.16, 0.16, 0.08), LOGAM)
	kotak(Vector3(0, 2.67, 0.10), Vector3(0.13, 0.30, 0.07), LOGAM, false, Vector3(0,0,0.25))
	for a in [-1.0, 1.0]:
		kotak(Vector3(a*0.14, 2.43, 0.10), Vector3(0.09, 0.25, 0.065), LOGAM, false, Vector3(0,0,a*0.5))
		kotak(Vector3(a*0.13, 2.71, 0.10), Vector3(0.09, 0.22, 0.065), LOGAM, false, Vector3(0,0,a*0.9))

func halte():
	# Sisi depan (+Z) terbuka, tinggi atap cukup untuk kapsul pemain.
	kotak(Vector3(0, 0.055, 0), Vector3(5.4, 0.11, 2.5), BATU)
	for x in [-2.40, 2.40]:
		for z in [-1.0, 1.0]:
			kotak(Vector3(x, 1.98, z), Vector3(0.20, 3.96, 0.20), palet[0], true)
	kotak(Vector3(0, 2.0, -1.11), Vector3(4.65, 2.8, 0.15), Color("c5ded5"), true)
	for x in [-1.6, 0.0, 1.6]:
		kotak(Vector3(x, 2.50, -1.01), Vector3(1.42, 1.38, 0.06), Color("81b2ca"))
	kotak(Vector3(0, 3.98, 0), Vector3(5.52, 0.24, 2.62), palet[0])
	kotak(Vector3(0, 4.15, 0), Vector3(5.25, 0.12, 2.39), palet[1])
	kotak(Vector3(0, 3.67, 1.19), Vector3(4.72, 0.48, 0.16), palet[0])
	label(Vector3(0, 3.68, 1.28), "HALTE • JL. KOTA TIMUR", 4.53, 35)
	for x in [-1.5, 0.0, 1.5]:
		kotak(Vector3(x, 0.38, -0.51), Vector3(0.18, 0.75, 0.65), LOGAM, true)
	kotak(Vector3(0, 0.80, -0.5), Vector3(3.7, 0.18, 0.72), KAYU, true)

func parkir():
	kotak(Vector3(0, 0.055, 0), Vector3(3.67, 0.11, 2.08), BATU)
	for i in range(3):
		var x := -1.17 + i * 1.17
		for z in [-0.58, 0.58]:
			tabung(Vector3(x, 0.65, z), 0.095, 1.19, palet[0], -1, true)
		kotak(Vector3(x, 1.25, 0), Vector3(0.19, 0.19, 1.36), palet[0], true)
		kotak(Vector3(x + 0.32, 0.12, 0), Vector3(0.09, 0.02, 1.65), KRIM)
	tiang(0, -0.85, 2.75)
	kotak(Vector3(0, 2.54, -0.85), Vector3(2.6, 0.48, 0.16), palet[0])
	label(Vector3(0, 2.54, -0.76), "PARKIR SEPEDA", 2.48, 32)

func lampu():
	tabung(Vector3(0, 0.17, 0), 0.40, 0.34, BATU, 0.23, true)
	tabung(Vector3(0, 1.77, 0), 0.13, 3.35, LOGAM, 0.10, true)
	tabung(Vector3(0, 3.51, 0), 0.37, 0.18, LOGAM, 0.42)
	# Material siang/malam telah disediakan Waktu, tidak menambah OmniLight3D.
	var m: Material = dunia.get_node("Waktu").lampu_bahan
	tabung(Vector3(0, 3.77, 0), 0.30, 0.45, Color("ffe29a"), 0.36, false, Vector3.ZERO, m)
	tabung(Vector3(0, 4.04, 0), 0.55, 0.20, palet[0], 0.28)
	titik_lampu.append(objek.position)

func piknik(i: int):
	# Meja dan bangku dapat didekati dari kedua ujung; tanpa fungsi duduk baru.
	for x in [-1.15, 1.15]:
		kotak(Vector3(x, 0.58, 0), Vector3(0.18, 1.16, 1.2), KAYU_GELAP, true)
		for z in [-1.12, 1.12]:
			kotak(Vector3(x, 0.32, z), Vector3(0.18, 0.64, 0.48), LOGAM, true)
	for j in range(4):
		kotak(Vector3(0, 1.28, -0.54 + j * 0.36), Vector3(3.45, 0.19, 0.32), KAYU, true)
	for z in [-1.18, 1.18]:
		kotak(Vector3(0, 0.73, z), Vector3(3.42, 0.17, 0.58), palet[0] if i % 2 == 0 else palet[1], true)
	# Tikar meja dan buku warna-warni, bersentuhan dengan permukaan meja.
	kotak(Vector3(0.55, 1.39, 0.0), Vector3(0.78, 0.03, 0.92), palet[1])
	kotak(Vector3(0.58, 1.47, 0.02), Vector3(0.48, 0.12, 0.68), palet[0])

func gerobak(teks: String):
	# Gerobak camilan dekoratif low-poly, ekonomi/koin lama tetap tidak berubah.
	kotak(Vector3(0, 0.88, 0), Vector3(2.75, 1.2, 1.6), palet[0], true)
	kotak(Vector3(0, 1.55, 0), Vector3(3.08, 0.18, 1.91), KRIM)
	for x in [-1.11, 1.11]:
		for z in [-0.87, 0.87]:
			tabung(Vector3(x, 0.39, z), 0.39, 0.20, LOGAM, -1, true, Vector3(PI/2, 0, 0))
			tabung(Vector3(x, 0.39, z + signf(z) * 0.11), 0.21, 0.045, BATU, -1, false, Vector3(PI/2,0,0))
	for x in [-1.26, 1.26]:
		for z in [-0.69, 0.69]:
			kotak(Vector3(x, 2.30, z), Vector3(0.11, 1.42, 0.11), LOGAM)
	for j in range(6):
		kotak(Vector3(-1.35 + j*0.54, 3.08, 0), Vector3(0.53, 0.16, 2.15), palet[0] if j%2==0 else palet[1])
	kotak(Vector3(0, 2.81, 1.0), Vector3(3.18, 0.40, 0.13), palet[0])
	label(Vector3(0, 2.82, 1.08), teks, 3.02, 34)
	for i in range(3):
		bulat(Vector3(-0.90 + i*0.35, 1.76, 0.15), Vector3(0.33, 0.25, 0.41), Color("d9a265"))
		tabung(Vector3(0.35 + i*0.33, 1.79, 0.15), 0.13, 0.29, Color("f3b568"), 0.15)
	kotak(Vector3(0, 1.0, 0.82), Vector3(2.3, 0.43, 0.03), palet[1])

func buku(p: Vector3, s: float):
	for arah in [-1.0, 1.0]:
		var center := p + Vector3(arah * 0.52 * s, 0.16 * s, 0)
		kotak(center, Vector3(1.14, 0.22, 1.44) * s, palet[0], false, Vector3(0,0,arah*0.24))
		kotak(center + Vector3(0, 0.15 * s, 0), Vector3(1.06, 0.13, 1.33) * s, KRIM, false, Vector3(0,0,arah*0.24))
		for z in [-0.35, -0.05, 0.25]:
			kotak(center + Vector3(0, 0.24 * s, z * s), Vector3(0.69, 0.025, 0.045) * s, Color("b3aaa0"), false, Vector3(0,0,arah*0.24))
	kotak(p + Vector3(0, -0.02*s, 0), Vector3(0.18, 0.15, 1.45)*s, palet[0])

func ornamen(tipe: String):
	tabung(Vector3(0, 0.19, 0), 1.22, 0.38, BATU, 1.15, true)
	tabung(Vector3(0, 0.47, 0), 0.88, 0.18, palet[0])
	match tipe:
		"ABC":
			for j in range(3):
				var x := (j - 1) * 0.72
				kotak(Vector3(x, 0.94 + j%2*0.14, 0), Vector3(0.69, 0.76 + j%2*0.28, 0.74), palet[3+j], true)
				label(Vector3(x, 0.94 + j%2*0.14, 0.38), ["A","B","C"][j], 0.65, 48)
		"Buku terbuka":
			kotak(Vector3(0, 0.83, 0), Vector3(1.04, 0.56, 0.9), palet[0], true)
			buku(Vector3(0, 1.20, 0), 1.06)
		"Orbit Bintang":
			tabung(Vector3(0, 1.02, 0), 0.24, 0.95, palet[0], -1, true)
			bulat(Vector3(0, 1.88, 0), Vector3(1.20, 1.20, 1.20), palet[4])
			for j in range(2):
				var rot := Vector3(0.7, 0, 0.34) if j == 0 else Vector3(0.5, 1.1, 1.2)
				cincin(Vector3(0, 1.88, 0), 0.80, 1.0, palet[1] if j == 0 else KRIM, rot)
				var v := Basis.from_euler(rot) * Vector3(0.90, 0, 0)
				tabung(Vector3(0, 1.88, 0) + v * 0.5, 0.055, v.length(), palet[0], -1, false, Basis(Quaternion(Vector3.UP, v.normalized())).get_euler())
		_:
			kotak(Vector3(-0.72, 0.94, 0.10), Vector3(0.8, 0.76, 0.8), palet[3], true)
			bulat(Vector3(0.72, 0.99, 0.10), Vector3(0.86, 0.86, 0.86), palet[4])
			tabung(Vector3(0, 1.02, -0.52), 0.36, 0.92, palet[5], 0.0)

func kompas():
	# Signature silhouette: plinth teal, buku terbuka, cincin dan bintang kompas.
	tabung(Vector3(0, 0.21, 0), 2.15, 0.42, BATU, 2.03, true)
	tabung(Vector3(0, 0.57, 0), 1.70, 0.30, palet[0], 1.62, true)
	kotak(Vector3(0, 1.19, 0), Vector3(1.52, 0.95, 1.28), palet[0], true)
	kotak(Vector3(0, 1.69, 0), Vector3(2.1, 0.14, 1.65), palet[1])
	buku(Vector3(0, 1.89, 0.0), 1.63)
	tabung(Vector3(0, 3.08, -0.36), 0.16, 1.84, palet[0], -1, true)
	cincin(Vector3(0, 4.11, -0.35), 1.18, 1.43, palet[0], Vector3(PI/2,0,0))
	for i in range(4):
		var a := i * PI/2
		var r := Vector3(sin(a)*0.61, cos(a)*0.61, 0)
		kotak(Vector3(0, 4.11, -0.22) + r, Vector3(0.34, 1.06, 0.16), palet[1], false, Vector3(0,0,-a))
	bulat(Vector3(0, 4.11, -0.1), Vector3(0.58,0.58,0.36), Color("6fc9d1"))
	kotak(Vector3(0, 1.15, 0.69), Vector3(1.45, 0.50, 0.12), LOGAM)
	label(Vector3(0, 1.15, 0.76), "KOMPAS\nILMU", 1.34, 28)
	kotak(Vector3(0, 1.15, -0.69), Vector3(1.45, 0.50, 0.12), LOGAM)
	label(Vector3(0, 1.15, -0.76), "KOMPAS\nILMU", 1.34, 28, Color.WHITE, true)

func ubin():
	# Paving pockets tepi pedestrian; rata, tanpa collider tambahan.
	for j in range(3):
		for k in range(2):
			kotak(Vector3(-1.10 + j * 1.10, 0.038, -0.50 + k * 1.0), Vector3(1.06, 0.075, 0.94), BATU if (j+k)%2 else palet[1])
	# Kota memiliki pelat permukaan pada y=0.01; bagian atas masih terlihat.

func buat_marka():
	marka = Node3D.new()
	marka.name = "MarkaJalan"
	add_child(marka)
	# Permukaan aspal lama y=.035; marka lama di tengah tetap tampak.
	for p in Layout.ZEBRA:
		for i in range(9):
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.66, 0.006, 3.35)
			var m := MeshInstance3D.new()
			m.mesh = mesh
			m.material_override = mat(Color("f7f3de"))
			m.position = Vector3(p.x - 4.65 + i*1.16, 0.039, p.y)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			marka.add_child(m)
			jumlah_primitif += 1
	# Trotoar lama 2.2m lebar, top=.07. Aksen kecil tanpa mengurangi lebar jalan.
	for p in Layout.INLAY:
		for i in range(3):
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.48, 0.006, 0.48)
			var m := MeshInstance3D.new()
			m.mesh = mesh
			m.material_override = mat(Color("70b6ac") if p.x > 0 else Color("c5a0d0"))
			m.position = Vector3(p.x, 0.073, p.y - 0.65 + i*0.65)
			m.rotation.y = PI/4
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			marka.add_child(m)
			jumlah_primitif += 1

func cahaya_taman():
	if titik_lampu.is_empty():
		return
	var plane := PlaneMesh.new()
	plane.size = Vector2(6.2, 6.2)
	plane.material = dunia.get_node("Waktu").pool_bahan
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = plane
	mm.instance_count = titik_lampu.size()
	for i in titik_lampu.size():
		var p := titik_lampu[i]
		mm.set_instance_transform(i, Transform3D(Basis(), p + Vector3(0, 0.16 + i*0.002, 0)))
	var n := MultiMeshInstance3D.new()
	n.name = "CahayaTaman"
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 95.0
	add_child(n)
