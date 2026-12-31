extends "res://scripts/inti/main.gd"
# Misi 4 - The Lost Library. Pemain, kamera, kontrol, XP, koin, bintang, suara dan confetti
# memakai sistem main.gd; skrip ini hanya menambah perpustakaan dan alur misinya.

const Progres = preload("res://misi4/progres.gd")
const Aset = preload("res://misi4/aset.gd")
const Gambar = preload("res://misi4/gambar.gd")
const Puzzle = preload("res://misi4/puzzle.gd")
const Warga = preload("res://scripts/knowledge/warga_hidup.gd")
# load() saat dipakai, karena pintu_masuk.gd sudah memuat scene interior ini
var Pintu = load("res://misi4/pintu_masuk.gd")

const HALAMAN = [
	["Animal Knowledge Page", Color("e8943c"), "Singa hidup berkelompok. Kelompoknya disebut kawanan."],
	["Language Knowledge Page", Color("3f7fd6"), "Kata disusun dari huruf. Membaca menambah kosakata."],
	["Story Knowledge Page", Color("4fae6a"), "Cerita punya awal, tengah, dan akhir."],
	["Science Knowledge Page", Color("2bb3c0"), "Benda mengapung jika massa jenisnya lebih kecil dari air."],
	["Ancient Knowledge Page", Color("9b6bd6"), "Orang dahulu memakai Matahari, Bulan, dan bintang untuk mengenal waktu."]]
const NAMA_PUZZLE = ["Gambar Hewan", "Kata Hilang", "Urutan Cerita", "Eksperimen Sains", "Simbol Rahasia"]
const RUANG_PUZZLE = ["Reading Room", "Reading Room", "Reading Room", "Science Room", "Archive Room"]
var aksi := []        # [posisi, teks, fungsi, syarat]
var dekat := -1
var puzzle: CanvasLayer
var lacak: Label
var kabar: Label
var kabar_sisa := 0.0
var lumo: Node3D
var pintu_rahasia: Node3D
var pintu_keluar: Node3D
var halaman_dunia := {}
var wadah := {}       # fungsi animasi laci/lemari tiap puzzle
var jarum: Node3D
var planet: Node3D
var kunci_dunia: Node3D

func _init():
	lokasi = 1

func _ready():
	Progres.muat(self)
	super._ready()
	pemain.position = Vector3(0, 0, 12.5)
	posisi_aman = pemain.position
	pemain.reset_physics_interpolation()
	# Semua wadah puzzle harus mencerminkan progres yang tersimpan.
	for i in Progres.d.puzzle:
		if wadah.has(i):
			wadah[i].call(false)
	pemain.collision_mask |= 2
	var lengan: SpringArm3D = pivot.get_child(0)
	lengan.spring_length = 9.0
	lengan.rotation_degrees.x = -40
	puzzle = Puzzle.new()
	puzzle.dunia = self
	add_child(puzzle)
	add_child(preload("res://misi4/suara.gd").new())
	_ui_misi()
	var petunjuk_misi = preload("res://misi4/petunjuk.gd").new()
	petunjuk_misi.name = "PetunjukMisi4"
	add_child(petunjuk_misi)
	if Progres.d.buku:
		_efek_buku()
	_segarkan()

# ---------- Bangunan ----------
# Model interior diputar 180 derajat (pintu masuk di selatan, +z) dan diperbesar.
const SKALA = 1.5
var potong: Array = []   # [node, kotak xz] yang direndahkan bila menghalangi kamera
var lampu_atap: Array = []  # disembunyikan saat dekat agar tidak menutupi kamera

func bangun_dunia():
	balok(Vector3(0, -1.1, 0), Vector3(56, 1, 38), Color("3b2f2a"), true)
	_badan(AABB(Vector3(-27, -1.5, -18), Vector3(54, 1.5, 36)))  # lantai
	_model_interior()
	_dekorasi_modern()
	_tembok_tambahan()
	_grand_hall()
	_reading_room()
	_science_room()
	_archive_room()
	_math_room()
	_restoration_room()
	_secret_room()

func _badan(kotak: AABB):
	var badan := StaticBody3D.new()
	badan.collision_layer = 2  # kamera tidak terdorong oleh tembok/perabot
	var k := CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = kotak.size
	k.position = kotak.get_center()
	badan.add_child(k)
	add_child(badan)

func _bisa_direndahkan(n: Node3D, kotak: AABB):
	potong.append([n, Rect2(kotak.position.x, kotak.position.z, kotak.size.x, kotak.size.z)])

func _awalan(n: String, daftar: Array) -> bool:
	for a in daftar:
		if n.begins_with(a):
			return true
	return false

# ---------- Gaya modern ----------
const GELAP = "2f353d"    # rangka logam
const KAYU = "d2ab7c"     # kayu oak terang
const PUTIH = "dedbd3"
const BUKU = ["e07a5f", "3d5a80", "81b29a", "f2cc8f", "e8e4dc"]
# [awalan nama di model, warna]; yang tidak disebut memakai warna asli
const WARNA = [["Lantai", "b9b0a3"], ["Dinding", PUTIH], ["Sekat_area", "34495e"], ["Pilar", GELAP],
	["Ambang", GELAP], ["Kusen", GELAP], ["Bingkai", GELAP], ["Jendela", "a9d6e5"], ["Rak_buku", GELAP],
	["Ambalan", KAYU], ["Meja", KAYU], ["Kaki", GELAP], ["Panel_meja", PUTIH], ["Dudukan", "2a9d8f"],
	["Sandaran", "2a9d8f"], ["Lemari", "4a525c"], ["Laci", "c9ced4"], ["Pot", PUTIH], ["Daun", "4f9d69"]]

func _warnai(mesh: Mesh, nama: String) -> ArrayMesh:
	var isi := mesh.surface_get_arrays(0)
	var warna = null
	if nama.begins_with("Buku_rak"):
		warna = Color(BUKU[nama.to_int() % BUKU.size()])
	else:
		for w in WARNA:
			if nama.begins_with(w[0]):
				warna = Color(w[1])
				break
	if warna != null:
		var daftar := PackedColorArray()
		daftar.resize(isi[Mesh.ARRAY_VERTEX].size())
		daftar.fill(warna)
		isi[Mesh.ARRAY_COLOR] = daftar
	var baru := ArrayMesh.new()
	baru.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, isi)
	var st := SurfaceTool.new()
	st.create_from(baru, 0)
	st.deindex()
	st.generate_normals()
	return st.commit()

func _kaca() -> StandardMaterial3D:
	var k := StandardMaterial3D.new()
	k.albedo_color = Color(0.66, 0.86, 0.93, 0.28)
	k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	k.cull_mode = BaseMaterial3D.CULL_DISABLED
	k.roughness = 0.1
	return k

# Lis lampu hangat; ikut turun saat temboknya direndahkan.
func _lis(pusat: Vector3, ukuran: Vector3, warna := Color("ffdca8")):
	var alas := Node3D.new()
	alas.position = Vector3(pusat.x, 0, pusat.z)
	add_child(alas)
	var m := balok(Vector3(0, pusat.y, 0), ukuran, warna, false, alas)
	m.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bisa_direndahkan(alas, AABB(pusat - ukuran / 2, ukuran))

func _dekorasi_modern():
	# garis sambungan lantai
	for i in range(-8, 9):
		balok(Vector3(i * 3.0, 0.005, 0), Vector3(0.04, 0.01, 32.8), Color("a89f92"))
	# karpet aksen tiap ruangan: [x, z, lebar, panjang, warna]
	for k in [[16.5, 11.0, 15.0, 8.0, "7fb7be"], [-16.5, 11.0, 15.0, 8.0, "a3b18a"], [16.5, 0.0, 15.0, 7.0, "e9c46a"],
			[-16.5, 0.0, 15.0, 7.0, "b8a99a"], [-16.5, -12.0, 13.0, 7.0, "d8a48f"], [0.0, -13.0, 13.0, 6.0, "6d5a9e"]]:
		balok(Vector3(k[0], 0.015, k[1]), Vector3(k[2], 0.02, k[3]), Color(k[4]))
	_lis(Vector3(-25.3, 8.6, 0), Vector3(0.12, 0.18, 32.6))
	_lis(Vector3(25.3, 8.6, 0), Vector3(0.12, 0.18, 32.6))
	_lis(Vector3(0, 8.6, -16.2), Vector3(50.6, 0.18, 0.12))
	# suasana: latar lembut dan cahaya netral
	for c in get_children():
		if c is WorldEnvironment:
			c.environment.background_color = Color("262c36")
			c.environment.ambient_light_color = Color("eef1f6")
			c.environment.ambient_light_energy = 0.22
			c.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
			c.environment.tonemap_exposure = 0.85
		elif c is DirectionalLight3D:
			c.light_energy = 0.7

func _model_interior():
	var akar := Node3D.new()
	akar.rotation.y = PI
	akar.scale = Vector3.ONE * SKALA
	add_child(akar)
	var model: Node3D = load("res://misi4/aset/interior_perpustakaan.glb").instantiate()
	akar.add_child(model)
	var cat := StandardMaterial3D.new()
	cat.vertex_color_use_as_albedo = true
	cat.vertex_color_is_srgb = true
	cat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cat.roughness = 0.55
	var gabungan := SurfaceTool.new()
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var n := String(m.name)
		var c: Vector3 = m.get_aabb().get_center()   # koordinat asli model
		# balok langit-langit menghalangi kamera; pintu rahasia diganti pintu yang bisa dibuka
		if n.begins_with("Balok_langit") or n == "Pintu_ruangan" or n == "Kusen_pintu":
			m.queue_free()
			continue
		var geser := Vector3.ZERO
		if _awalan(n, ["Rak_buku", "Ambalan_rak", "Buku_rak"]):
			if c.z < -5:
				geser.z = 3.5       # rak tidak menembus meja
			elif c.z < 4:
				geser.z = 2.65
			else:
				geser.x = 3.0 * signf(c.x)
		elif _awalan(n, ["Meja", "Kaki_meja", "Panel_meja"]) and c.z < -8 and absf(c.x) < 2.6:
			geser.z = 8.8           # meja resepsionis ke tengah aula
		elif _awalan(n, ["Meja", "Kaki_meja", "Buku_besar", "Dudukan", "Sandaran", "Kaki_kursi"]) and c.z > 7:
			geser.x = 11.0          # meja pemulihan ke Restoration Room
		m.position += geser
		m.mesh = _warnai(m.mesh, n)
		m.material_override = cat
		if n.begins_with("Sekat") and not n.begins_with("Sekat_area"):
			m.material_override = _kaca()
		var kotak: AABB = m.global_transform * m.get_aabb()
		if _awalan(n, ["Dinding", "Sekat", "Pilar", "Rak_buku", "Meja", "Lemari_arsip", "Pot_tanaman"]):
			_badan(AABB(Vector3(kotak.position.x, 0, kotak.position.z), Vector3(kotak.size.x, kotak.end.y, kotak.size.z)))
		if _awalan(n, ["Lampu_gantung", "Cahaya_lampu", "Papan"]):
			lampu_atap.append(m)
		elif _awalan(n, ["Dinding", "Sekat", "Pilar", "Ambang", "Pintu_ruangan", "Kusen", "Jendela", "Bingkai"]):
			_bisa_direndahkan(m, kotak)
		else:
			# gabungkan sisanya menjadi satu mesh agar ringan
			gabungan.append_from(m.mesh, 0, global_transform.affine_inverse() * m.global_transform)
			m.queue_free()
	var satu := MeshInstance3D.new()
	satu.mesh = gabungan.commit()
	satu.material_override = cat
	add_child(satu)

func _tembok_rendah(pusat: Vector3, ukuran: Vector3, padat := true):
	var alas := Node3D.new()
	alas.position = Vector3(pusat.x, 0, pusat.z)
	add_child(alas)
	balok(Vector3(0, pusat.y, 0), ukuran, Color("34495e"), false, alas)
	var kotak := AABB(pusat - ukuran / 2, ukuran)
	if padat:
		_badan(kotak)
	_bisa_direndahkan(alas, kotak)

func _tembok_tambahan():
	for s in [-1.0, 1.0]:
		_tembok_rendah(Vector3(s * 6.95, 3.6, 16.5), Vector3(9.8, 7.2, 0.45))   # samping pintu keluar
		_tembok_rendah(Vector3(s * 3.15, 3.22, -9.6), Vector3(3.1, 6.45, 0.33)) # samping pintu rahasia
		_tembok_rendah(Vector3(s * 7.8, 3.22, -13.1), Vector3(0.33, 6.45, 7.0)) # dinding Secret Room
	_tembok_rendah(Vector3(0, 5.65, -9.6), Vector3(3.2, 1.6, 0.33), false)
	for x in [-16.5, 16.5]:  # rangka logam sekat kaca
		for z in [-5.1, 4.95]:
			_lis(Vector3(x, 6.5, z), Vector3(17.7, 0.18, 0.42), Color(GELAP))

func _nama_ruang(teks: String, x: float, z: float):
	papan(teks.to_upper(), Vector3(x, 6.4, z), Color.WHITE, 48)

func _grand_hall():
	_nama_ruang("Grand Hall", -8, -9)
	balok(Vector3(0, 0.02, 8.5), Vector3(4, 0.04, 14), Color("2b6f77"))
	# jam besar
	var wajah := balok(Vector3(8.2, 4.6, -9.3), Vector3(1.6, 1.6, 0.2), Color("fff6d8"))
	jarum = Node3D.new()
	jarum.position.z = 0.15
	wajah.add_child(jarum)
	balok(Vector3(0, 0.3, 0), Vector3(0.1, 0.6, 0.05), Color("2b1d16"), false, jarum)
	for x in [-6.0, 6.0]:
		_lampu(Vector3(x, 0, -6))
	_aset("05_kumpulan_buku", Vector3(-2.2, 2.04, 0), 0.4)
	# Professor Lumo di belakang meja resepsionis
	lumo = Warga.new()
	lumo.buat(Color("5b3f9e"), "ngobrol", 1.6, 7)
	lumo.position = Vector3(0, 0, -2.4)
	add_child(lumo)
	for x in [-0.14, 0.14]:  # kacamata
		balok(Vector3(x, 1.95, 0.31), Vector3(0.2, 0.14, 0.04), Color("27324d"), false, lumo)
	balok(Vector3(0, 1.72, 0.31), Vector3(0.36, 0.14, 0.08), Color.WHITE, false, lumo)  # kumis
	preload("res://scripts/inti/model_warga.gd").pasang_aset(lumo, "res://aset/karakter/remake/Professor_Lumo_Pixel.glb", 1.2)
	papan("Professor Lumo", Vector3(0, 2.7, -2.4), Color("ffd66b"), 44)
	_aksi(Vector3(0, 0, 0), "Bicara dengan Professor Lumo", bicara_lumo)
	# papan informasi
	balok(Vector3(-6, 1.9, 0), Vector3(2.4, 1.7, 0.2), Color("1f6b4a"), true)
	papan("INFO MISI", Vector3(-6, 3.3, 0), Color.WHITE, 36)
	_aksi(Vector3(-6, 0, 1.2), "Baca papan misi", buka_koleksi)
	# pintu keluar
	pintu_keluar = _aset("10_pintu_kayu", Vector3(0, 0, 16.4), PI, Vector3(3.0, 1.8, 1.2))
	_bisa_direndahkan(pintu_keluar, AABB(Vector3(-2, 0, 16.2), Vector3(4, 5, 0.4)))
	_badan(AABB(Vector3(-2.1, 0, 16.5), Vector3(4.2, 6, 0.4)))
	_aksi(Vector3(0, 0, 15.6), "Keluar ke Knowledge Island", func(): pindah(1))

func _reading_room():
	_nama_ruang("Reading Room", -16, 9)
	# pembaca
	for i in 2:
		var n = Warga.new()
		n.buat([Color("e8554a"), Color("43b581")][i], "duduk", 1.2, 3 + i)
		n.position = Vector3(-16.6, 0.1, [11.2, 7.5][i])
		n.rotation.y = -PI / 2
		add_child(n)
		var model = preload("res://scripts/inti/model_warga.gd").pasang(n, i, 1.2, false)
		for animasi in model.get_children():
			if animasi.get_script() == preload("res://scripts/inti/animasi_remake.gd"):
				animasi.mode = "duduk"
	# 1: meja puzzle + laci
	papan("Puzzle Gambar", Vector3(-19.5, 3.6, 11.25), Color.WHITE, 36)
	_aksi(Vector3(-19.5, 0, 11.25), "Puzzle gambar hewan", _main_puzzle.bind(0))
	var laci := balok(Vector3(-19.5, 1.45, 11.6), Vector3(1.4, 0.3, 0.8), Color("5d3a22"))
	wadah[0] = func(animasi: bool):
		if animasi:
			create_tween().tween_property(laci, "position:z", 12.7, 0.8)
		else:
			laci.position.z = 12.7
	_tempat_halaman(0, Vector3(-19.5, 0, 14))
	# 2: buku kata + rak geser
	_aset("05_kumpulan_buku", Vector3(-13.5, 2.04, 11.25))
	papan("Kata Hilang", Vector3(-13.5, 3.6, 11.25), Color.WHITE, 36)
	_aksi(Vector3(-13.5, 0, 11.25), "Buku kata yang belum lengkap", _main_puzzle.bind(1))
	var rak := _rak(Vector3(-23, 0, 15.4), PI)
	wadah[1] = func(animasi: bool):
		if animasi:
			create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(rak, "position:x", -18.0, 1.2)
		else:
			rak.position.x = -18.0
	_tempat_halaman(1, Vector3(-23, 0, 13.6))
	# 3: kartu cerita + lemari
	for i in 4:
		balok(Vector3(-14.2 + i * 0.47, 2.07, 7.5), Vector3(0.38, 0.05, 0.55), Color("fff3c4"))
	papan("Kartu Cerita", Vector3(-13.5, 3.6, 7.5), Color.WHITE, 36)
	_aksi(Vector3(-13.5, 0, 7.5), "Susun kartu cerita", _main_puzzle.bind(2))
	_aset("03_lemari_arsip", Vector3(-24.6, 0, 9), PI / 2, Vector3.ONE, Vector3(2.2, 2.7, 1.0))
	var daun := []
	for s in [-1.0, 1.0]:
		var engsel := Node3D.new()
		engsel.position = Vector3(-23.95, 1.35, 9 + s * 1.05)
		add_child(engsel)
		balok(Vector3(0, 0, -s * 0.52), Vector3(0.1, 2.4, 1.04), Color("6b4128"), false, engsel)
		daun.append([engsel, s])
	wadah[2] = func(animasi: bool):
		for x in daun:
			if animasi:
				create_tween().tween_property(x[0], "rotation:y", x[1] * 1.9, 0.9)
			else:
				x[0].rotation.y = x[1] * 1.9
	_tempat_halaman(2, Vector3(-22.4, 0, 9))
	_periksa(Vector3(-10, 0, 14), "Buku Dongeng", "Dongeng sering mengajarkan kebaikan, seperti jujur dan suka menolong.")
	# bonus eksplorasi: kunci emas tersembunyi di balik rak
	if not Progres.d.kunci:
		kunci_dunia = _aset("12_kunci_emas", Vector3(-21.5, 0.9, 5.4), 0.0, Vector3.ONE * 1.6)
		_aksi(Vector3(-24.8, 0, 5.6), "Ambil kunci emas", _ambil_kunci, func(): return not Progres.d.kunci)

func _science_room():
	_nama_ruang("Science Room", 16, 9)
	papan("Eksperimen", Vector3(19.5, 3.8, 11.25), Color.WHITE, 36)
	_aksi(Vector3(19.5, 0, 11.25), "Lakukan eksperimen", _main_puzzle.bind(3))
	_aset("08_globe", Vector3(10, 0, 14.6), 0.0, Vector3.ONE * 1.3, Vector3(1.3, 2.3, 1.3))
	# model tata surya
	planet = Node3D.new()
	planet.position = Vector3(15.8, 4.2, 11.25)
	add_child(planet)
	for i in 4:
		var m := balok(Vector3(i * 0.7, 0, 0).rotated(Vector3.UP, i * 2.0), Vector3.ONE, [Color("ffd23f"), Color("b9b9b9"), Color("4fb3ff"), Color("e8663c")][i], false, planet)
		var bola := SphereMesh.new()
		bola.radius = 0.35 if i == 0 else 0.18
		bola.height = bola.radius * 2
		m.mesh = bola
	var peti := _aset("07_peti_teka_teki", Vector3(22.5, 0, 14.8), PI, Vector3.ONE, Vector3(1.6, 1.2, 1.2))
	var tutup := Node3D.new()
	tutup.position = Vector3(22.5, 1.28, 15.35)
	add_child(tutup)
	balok(Vector3(0, 0, -0.6), Vector3(1.6, 0.14, 1.2), Color("7e4e2d"), false, tutup)
	wadah[3] = func(animasi: bool):
		# Hanya mesh yang diskalakan, bukan collider.
		var visual := peti.get_child(0) as Node3D
		if animasi:
			create_tween().tween_property(tutup, "rotation:x", 1.9, 0.9)
			create_tween().tween_property(visual, "scale", Vector3(1.08, 1.0, 1.08), 0.3)
		else:
			tutup.rotation.x = 1.9
			visual.scale = Vector3(1.08, 1.0, 1.08)
	_tempat_halaman(3, Vector3(19.5, 0, 14.4))
	_periksa(Vector3(24, 0, 8), "Buku Sains", "Air bisa berbentuk cair, padat (es), dan gas (uap).")

func _archive_room():
	_nama_ruang("Archive Room", -16, -2)
	for i in 5:  # gulungan dokumen
		var g := balok(Vector3(-24.6, 0.2 + (i % 2) * 0.3, -1.5 + i * 0.4), Vector3.ONE, Color("f1dfc0"))
		var s := CylinderMesh.new()
		s.top_radius = 0.15
		s.bottom_radius = 0.15
		s.height = 1.2
		g.mesh = s
		g.rotation.z = PI / 2
	_aset("04_meja_pemulihan_buku", Vector3(-16.5, 0, 3.2), 0.0, Vector3.ONE * 0.8, Vector3(2, 1.1, 1.1))
	papan("Buku Tua", Vector3(-16.5, 3.0, 3.2), Color.WHITE, 36)
	_aksi(Vector3(-16.5, 0, 3.2), "Baca buku tua", func(): puzzle.dialog("Buku Tua",
		"\"Mulailah dari yang bersinar di siang hari.\nLalu sapa penjaga malam.\nSetelah itu, datangi dunia bulat yang bercincin.\nAkhiri dengan titik kecil yang berkelap-kelip.\"", [["Tutup", Callable()]], false))
	_lampu(Vector3(-23.5, 0, 3.4))

func _math_room():
	_nama_ruang("Mathematics Room", 16, -2)
	balok(Vector3(16.65, 2.4, -4.5), Vector3(3.3, 2, 0.15), Color("1f6b4a"), true)
	papan("3 + 4 = 7\n5 x 2 = 10", Vector3(16.65, 2.4, -4.2), Color.WHITE, 36)
	for i in 5:
		papan(str(i + 1), Vector3(10 + i * 2.2, 4.4, 2.8), [Color("ff5d73"), Color("ffc83d"), Color("4dc3ff")][i % 3], 140)
	var bentuk := [BoxMesh.new(), SphereMesh.new(), CylinderMesh.new(), PrismMesh.new()]
	for i in 4:
		var m := balok(Vector3(24.4, 0.7, -2.6 + i * 1.9), Vector3.ONE, [Color("ff5d73"), Color("ffc83d"), Color("4dc3ff"), Color("8be05a")][i], true)
		m.mesh = bentuk[i]
		if i == 1:
			bentuk[i].radius = 0.6
			bentuk[i].height = 1.2
		elif i == 2:
			bentuk[i].top_radius = 0.5
			bentuk[i].bottom_radius = 0.5
			bentuk[i].height = 1.2
	_aset("07_peti_teka_teki", Vector3(10, 0, -2.5), 0.0, Vector3.ONE * 1.2, Vector3(1.9, 1.4, 1.4))
	papan("Peti Terkunci", Vector3(10, 2.8, -2.5), Color.WHITE, 36)
	_aksi(Vector3(10, 0, -1.6), "Buka peti terkunci", _buka_peti, func(): return not Progres.d.peti)

func _restoration_room():
	_nama_ruang("Restoration Room", -17, -13)
	for x in [-23.5, -10.0]:
		_lampu(Vector3(x, 0, -8))
	papan("Meja Restorasi", Vector3(-16.5, 4.0, -12.9), Color("ffd66b"), 44)
	_aksi(Vector3(-16.5, 0, -11.2), "Perbaiki buku", _meja_restorasi)

func _secret_room():
	_nama_ruang("Secret Room", 0, -15)
	pintu_rahasia = Node3D.new()
	pintu_rahasia.position = Vector3(-1.6, 0, -9.6)
	add_child(pintu_rahasia)
	var visual_pintu := Aset.pasang(pintu_rahasia, "10_pintu_kayu", Vector3(1.6, 0, 0), 0.0, Vector3(2.35, 1.8, 1.2))
	var badan := StaticBody3D.new()
	var k := CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = Vector3(3.2, 4.8, 0.4)
	badan.position = Vector3(1.6, 2.4, 0)
	badan.add_child(k)
	pintu_rahasia.add_child(badan)
	_bisa_direndahkan(visual_pintu, AABB(Vector3(-1.6, 0, -9.8), Vector3(3.2, 5, 0.4)))
	for i in 4:
		var s := Sprite3D.new()
		s.texture = Gambar.simbol(i)
		s.pixel_size = 0.009
		s.position = Vector3(-1.1 + i * 0.75, 5.6, -9.35)
		add_child(s)
	_aksi(Vector3(0, 0, -8.4), "Kunci simbol rahasia", _main_puzzle.bind(4), func(): return not 4 in Progres.d.puzzle)
	wadah[4] = _buka_pintu_rahasia
	for x in [-4.5, 4.5]:
		_rak(Vector3(x, 0, -15.8))
	_aset("04_meja_pemulihan_buku", Vector3(0, 0, -14.2), 0.0, Vector3.ONE, Vector3(2.5, 1.4, 1.5))
	for i in 4:
		var s := Sprite3D.new()
		s.texture = Gambar.simbol(i)
		s.pixel_size = 0.012
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.position = Vector3(-4.5 + i * 3, 3.8, -14)
		add_child(s)
	var o := OmniLight3D.new()
	o.position = Vector3(0, 4, -13)
	o.light_color = Color("b48cff")
	o.light_energy = 2.0
	o.omni_range = 9.0
	add_child(o)
	_periksa(Vector3(5.5, 0, -12), "Buku Ajaib", "Pengetahuan yang dibagikan tidak akan berkurang, malah bertambah.")
	_tempat_halaman(4, Vector3(0, 0, -11.8))

func _buka_pintu_rahasia(animasi: bool):
	pintu_rahasia.get_child(1).get_child(0).set_deferred("disabled", true)
	if animasi:
		bunyi([110, 147, 196])
		create_tween().tween_property(pintu_rahasia, "rotation:y", PI * 0.55, 1.4)
	else:
		pintu_rahasia.rotation.y = PI * 0.55

# Tembok di antara pemain dan kamera direndahkan agar ruangan tetap terlihat.
func _rendahkan_penghalang():
	var p := Vector2(pemain.position.x, pemain.position.z)
	var arah := Vector2(sin(pivot.rotation.y), cos(pivot.rotation.y))
	for m in lampu_atap:
		var c: Vector3 = (m.global_transform * m.get_aabb()).get_center()
		m.visible = p.distance_to(Vector2(c.x, c.z)) > 15.0
	for x in potong:
		var r: Rect2 = x[1]
		var v := p.clamp(r.position, r.end) - p
		var depan := v.dot(arah)
		x[0].scale.y = 0.2 if depan > 0.3 and depan < 11.0 and absf(v.cross(arah)) < 13.0 else 1.0

func _aset(nama: String, pos: Vector3, hadap := 0.0, skala := Vector3.ONE, padat := Vector3.ZERO) -> Node3D:
	var akar := Aset.pasang(self, nama, pos, hadap, skala)
	if padat != Vector3.ZERO:
		var badan := StaticBody3D.new()
		var k := CollisionShape3D.new()
		k.shape = BoxShape3D.new()
		k.shape.size = padat
		badan.position = Vector3(0, padat.y / 2, 0)
		badan.add_child(k)
		akar.add_child(badan)
	return akar

func _rak(pos: Vector3, hadap := 0.0) -> Node3D:
	return _aset("01_rak_buku", pos, hadap, Vector3(1, 0.9, 0.35), Vector3(2.4, 2.7, 1.1))

func _lampu(pos: Vector3):
	_aset("09_lampu_perpustakaan", pos)
	var o := OmniLight3D.new()
	o.position = pos + Vector3(0, 2.3, 0)
	o.light_color = Color("ffd99a")
	o.light_energy = 0.5
	o.omni_range = 7.0
	add_child(o)

func _aksi(pos: Vector3, teks: String, fungsi: Callable, syarat := Callable()):
	aksi.append([pos, teks, fungsi, syarat])

func _periksa(pos: Vector3, judul: String, isi: String):
	_aset("05_kumpulan_buku", pos)
	_aksi(pos, "Periksa " + judul, func(): puzzle.dialog(judul, isi, [["Tutup", Callable()]], false))

# ---------- Halaman, kunci, peti ----------
func _tempat_halaman(i: int, pos: Vector3):
	if i in Progres.d.halaman:
		return
	var h := _aset("11_halaman_buku_koleksi", pos + Vector3(0, 0.7, 0), 0.0, Vector3.ONE * 1.3)
	var o := OmniLight3D.new()
	o.position.y = 0.8
	o.light_color = HALAMAN[i][1]
	o.light_energy = 2.0
	o.omni_range = 3.5
	h.add_child(o)
	h.visible = i in Progres.d.puzzle
	halaman_dunia[i] = h
	_aksi(pos, "Ambil " + HALAMAN[i][0], ambil_halaman.bind(i), func(): return i in Progres.d.puzzle and not i in Progres.d.halaman)

func ambil_halaman(i: int):
	if i in Progres.d.halaman or not i in Progres.d.puzzle:
		return
	Progres.d.halaman.append(i)
	xp += 20
	simpan_saat_ini()
	bunyi([988, 1319, 1568])
	var h: Node3D = halaman_dunia[i]
	confetti(h.position - Vector3(0, 2, 0))
	var tw := create_tween().set_parallel()
	tw.tween_property(h, "position:y", h.position.y + 2.5, 0.7)
	tw.tween_property(h, "scale", Vector3.ONE * 0.05, 0.7)
	tw.chain().tween_callback(h.queue_free)
	var sisa: int = 5 - Progres.d.halaman.size()
	pesan("+20 XP. Professor Lumo: \"%s\"" % ("Hebat! Semua halaman terkumpul. Ayo ke Restoration Room!" if sisa == 0 else "Bagus sekali! Tinggal %d halaman lagi." % sisa))
	_segarkan()

func _ambil_kunci():
	if Progres.d.kunci:
		return
	Progres.d.kunci = true
	simpan_saat_ini()
	bunyi([988, 1319])
	kunci_dunia.queue_free()
	pesan("Kamu menemukan kunci emas tersembunyi! Sepertinya cocok untuk sebuah peti.")

func _buka_peti():
	if Progres.d.peti:
		return
	if not Progres.d.kunci:
		bunyi([220, 165])
		pesan("Peti ini terkunci. Cari kuncinya di balik rak buku.")
		return
	Progres.d.peti = true
	koin += 50
	simpan_saat_ini()
	bunyi([523, 659, 784])
	confetti(Vector3(10, 0, -2.5))
	pesan("Harta eksplorasi: +50 Koin!")

# ---------- Puzzle ----------
func _main_puzzle(i: int):
	if not Progres.d.mulai:
		pesan("Temui Professor Lumo di Grand Hall dulu.")
	elif i in Progres.d.puzzle:
		pesan("Puzzle %s sudah selesai." % NAMA_PUZZLE[i])
	else:
		puzzle.buka(i)

func puzzle_selesai(i: int):
	if i < 0 or i >= 5 or not Progres.d.mulai or i in Progres.d.puzzle:
		return
	Progres.d.puzzle.append(i)
	simpan_saat_ini()
	bunyi([523, 659, 784, 1047])
	confetti(pemain.position)
	wadah[i].call(true)
	if halaman_dunia.has(i):
		halaman_dunia[i].visible = true
	pesan("Berhasil! %s" % ("Pintu rahasia terbuka!" if i == 4 else "Ambil halamannya."))
	_segarkan()

# ---------- Professor Lumo ----------
func bicara_lumo():
	var d: Dictionary = Progres.d
	if not d.mulai:
		_buka_cerita(0)
	elif d.selesai:
		_lumo("Terima kasih, penjelajah! Perpustakaan kita utuh lagi. Lihat Secret Library di menu Koleksi.")
	elif d.buku:
		_lumo("Luar biasa! Buku itu utuh kembali. Kamu benar-benar menyelamatkan pengetahuan kita. Terima kasih!",
			[["Sama-sama, Professor!", _selesaikan_misi]])
	elif d.halaman.size() == 5:
		_lumo("Semua halaman sudah ada! Pasang di meja restorasi, di Restoration Room sebelah barat laut.")
	else:
		var petunjuk_puzzle := ["Di Reading Room ada meja puzzle. Perhatikan telinga dan surai singanya.",
			"Di Reading Room ada buku dengan huruf yang hilang. Ucapkan katanya pelan-pelan.",
			"Pikirkan cara tanaman tumbuh: dari benih sampai berbunga.",
			"Di Science Room, coba pikirkan benda mana yang dipakai membuat perahu.",
			"Di Archive Room ada buku tua. Bacalah sebelum mengatur simbol."]
		for i in 5:
			if not i in d.halaman:
				_lumo("Sedang bingung? " + ("Ambil halaman dari %s yang sudah terbuka." % RUANG_PUZZLE[i] if i in d.puzzle else petunjuk_puzzle[i]))
				return

func _lumo(teks: String, pilihan := [["Baik!", Callable()]]):
	puzzle.dialog("Professor Lumo", teks, pilihan, true)

func _buka_cerita(n: int):
	var cerita := ["Halo, penjelajah muda! Senang sekali kamu datang.",
		"Ada masalah besar di perpustakaan kami. Beberapa buku penting kehilangan halaman-halamannya!",
		"Halaman tersebut tersebar di berbagai ruangan. Beberapa rak dan lemari juga terkunci."]
	if n < cerita.size():
		_lumo(cerita[n], [["Lanjut", _buka_cerita.bind(n + 1)]])
		return
	_lumo("Bisakah kamu membantu saya menemukan halaman-halaman yang hilang dan memperbaiki buku-buku ini?",
		[["Tentu! Aku akan membantumu.", _terima_misi],
		["Apa yang terjadi pada buku-buku itu?", func(): _lumo("Semalam angin kencang masuk dari jendela. Halaman tua yang lemnya sudah rapuh pun beterbangan!", [["Kembali", _buka_cerita.bind(3)]])],
		["Dari mana aku harus mulai?", func(): _lumo("Mulailah dari Reading Room di sebelah barat. Ada tiga teka-teki di sana.", [["Kembali", _buka_cerita.bind(3)]])]])

func _terima_misi():
	Progres.d.mulai = true
	simpan_saat_ini()
	_segarkan()
	_lumo("Terima kasih! Ini daftar halaman yang hilang. Kamu bisa membukanya lagi lewat tombol Koleksi.", [["Lihat daftar", buka_koleksi]])

# ---------- Restorasi dan akhir ----------
func _meja_restorasi():
	if Progres.d.buku:
		pesan("Bukunya sudah utuh." if Progres.d.selesai else "Bukunya sudah utuh. Temui Professor Lumo.")
	elif Progres.d.halaman.size() < 5:
		bunyi([220, 165])
		pesan("Halaman belum lengkap (%d/5)." % Progres.d.halaman.size())
	else:
		puzzle.restorasi()

func pasang_halaman(i: int) -> void:
	if i in Progres.d.halaman and not i in Progres.d.slot:
		Progres.d.slot.append(i)
		simpan_saat_ini()

func buku_utuh():
	if Progres.d.buku or Progres.d.slot.size() < 5:
		return
	Progres.d.buku = true
	simpan_saat_ini()
	bunyi([392, 523, 659, 784, 1047])
	_efek_buku()
	pesan("Buku berhasil diperbaiki! Kembali ke Professor Lumo.")
	_segarkan()

func _efek_buku():
	var buku := Node3D.new()
	buku.position = Vector3(-16.5, 3.2, -12.9)
	add_child(buku)
	for s in [-1.0, 1.0]:
		var engsel := Node3D.new()
		buku.add_child(engsel)
		balok(Vector3(s * 0.5, 0, 0), Vector3(1, 0.08, 1.3), Color("fff6d8"), false, engsel)
		engsel.rotation.z = s * PI / 2
		create_tween().tween_property(engsel, "rotation:z", s * 0.15, 1.2)
	var o := OmniLight3D.new()
	o.light_color = Color("ffe27a")
	o.omni_range = 8.0
	buku.add_child(o)
	create_tween().tween_property(o, "light_energy", 3.0, 1.2).from(0.0)

func _selesaikan_misi():
	if not Progres.d.buku:
		return
	Progres.d.selesai = true
	var baru: bool = not Progres.d.hadiah
	if baru:
		Progres.d.hadiah = true
		xp += 500
		koin += 250
		bintang += 1
	simpan_saat_ini()
	bunyi([523, 659, 784, 1047, 784, 1047])
	for x in [-3, 0, 3]:
		confetti(pemain.position + Vector3(x, 0, 0))
	_segarkan()
	puzzle.dialog("MISI SELESAI! ★★★", ("+500 XP   +250 Koin   +1 Knowledge Star\n" if baru else "") +
		"Koleksi Secret Library terbuka!", [["Lihat koleksi", buka_koleksi], ["Lanjut jalan-jalan", Callable()]], false)

# ---------- UI misi ----------
func _ui_misi():
	var koleksi = tombol(ui, "Koleksi / Misi (K)", buka_koleksi)
	koleksi.position = Vector2(16, 105)
	lacak = tulisan(ui, "", 18)
	lacak.position = Vector2(16, 108)
	lacak.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var latar := StyleBoxFlat.new()
	latar.bg_color = Color(0.11, 0.17, 0.27, 0.8)
	latar.set_corner_radius_all(12)
	latar.set_content_margin_all(10)
	lacak.add_theme_stylebox_override("normal", latar)
	lacak.hide()
	kabar = tulisan(ui, "", 22)
	kabar.add_theme_stylebox_override("normal", latar)
	kabar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kabar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	kabar.offset_left = 500  # di kanan tombol dan daftar misi
	kabar.offset_right = -40
	kabar.offset_top = 56
	kabar.hide()

func pesan(teks: String):
	kabar.text = teks
	kabar.offset_bottom = kabar.offset_top  # tinggi dihitung ulang, lebar tetap
	kabar.show()
	kabar_sisa = 4.0

func tujuan() -> String:
	var d: Dictionary = Progres.d
	if not d.mulai:
		return "Temui Professor Lumo di Grand Hall."
	if d.selesai:
		return "Misi selesai. Jelajahi sesukamu!"
	if d.buku:
		return "Kembali ke Professor Lumo."
	if d.halaman.size() == 5:
		return "Perbaiki buku di Restoration Room."
	for i in 5:
		if i in d.puzzle and not i in d.halaman:
			return "Ambil halaman dari puzzle %s." % NAMA_PUZZLE[i]
	for i in 5:
		if not i in d.puzzle:
			return "Jelajahi %s (%s)." % [RUANG_PUZZLE[i], NAMA_PUZZLE[i]]
	return ""

func _segarkan():
	var d: Dictionary = Progres.d
	lacak.text = "THE LOST LIBRARY\nHalaman: %d dari 5\nStatus: %s\nTujuan: %s" % [d.halaman.size(),
		"Selesai" if d.selesai else ("Berjalan" if d.mulai else "Belum dimulai"), tujuan()]

func buka_koleksi():
	puzzle.koleksi()

# ---------- Interaksi ----------
func area_npc() -> int:
	return 1 if dekat >= 0 else 0

func posisi_interaksi() -> Vector3:
	return aksi[dekat][0] if dekat >= 0 and dekat < aksi.size() else Vector3.INF

func teks_interaksi() -> String:
	if dekat < 0:
		return ""
	return "Sentuh: " + aksi[dekat][1] if DisplayServer.is_touchscreen_available() else "E   " + aksi[dekat][1]

func tujuan_quest() -> Vector3:
	var pandu = get_node_or_null("PetunjukMisi4")
	return pandu.sasaran if pandu else Vector3.INF

func buka_misi():
	if not terkunci and dekat >= 0:
		aksi[dekat][2].call()

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_K and not terkunci:
			buka_koleksi()
		elif e.physical_keycode == KEY_ESCAPE and puzzle.latar.visible:
			puzzle.tutup()
			get_viewport().set_input_as_handled()
			return
	super._unhandled_input(e)

func _physics_process(delta):
	if is_instance_valid(lumo):
		preload("res://scripts/inti/model_warga.gd").hadap_pemain(lumo, pemain, delta)
	dekat = -1
	var jarak := 2.8
	for i in aksi.size():
		var a: Array = aksi[i]
		if a[3].is_valid() and not a[3].call():
			continue
		var j := pemain.position.distance_to(a[0])
		if j < jarak:
			jarak = j
			dekat = i
	super._physics_process(delta)
	petunjuk.text = "" if terkunci or dekat >= 0 else "WASD gerak, Shift sprint, panah / klik kanan kamera. Dekati benda untuk berinteraksi"

func _process(delta):
	_rendahkan_penghalang()
	jarum.rotation.z -= delta * 0.5
	planet.rotation.y += delta * 0.6
	for h in halaman_dunia.values():
		if is_instance_valid(h):
			h.rotation.y += delta * 1.5
	kabar_sisa -= delta
	if kabar_sisa <= 0.0:
		kabar.hide()

# ---------- Keluar: pintu terbuka, kembali ke dunia yang masih tersimpan ----------
func simpan_saat_ini() -> bool:
	var perpustakaan_tersimpan: bool = Progres.simpan()
	var global_tersimpan: bool = super.simpan_saat_ini()
	return perpustakaan_tersimpan and global_tersimpan

func keluar_ke_menu():
	if Pintu.luar:
		Pintu.luar.free()
		Pintu.luar = null
	super.keluar_ke_menu()

func pindah(i: int):
	if terkunci:
		return
	simpan_saat_ini()
	var luar = Pintu.luar
	if i != 1 or luar == null:
		if not simpan_saat_ini():
			buka_panel("Progres belum berhasil disimpan. Periksa penyimpanan lalu coba lagi.")
			tombol(panel, "Kembali", tutup_panel)
			return
		if luar:
			luar.free()
			Pintu.luar = null
		super.pindah(i)
		return
	terkunci = true
	set_physics_process(false)
	await _buka_pintu_keluar(true)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	badan.rotation.y = PI
	pemain.velocity = Vector3(0, 0, 5)
	tw.tween_property(pemain, "position", Vector3(0, pemain.position.y, 15.6), maxf(absf(15.6 - pemain.position.z) / 5.0, 0.3))
	await tw.finished
	pemain.velocity = Vector3.ZERO
	await _buka_pintu_keluar(false)
	await Pintu.redupkan(get_tree(), 1.0)
	_ke_luar.call_deferred()

func _buka_pintu_keluar(buka: bool):
	var engsel: Node3D = pintu_keluar.get_parent()
	if engsel == self:
		var kotak := AABB()
		var awal := true
		for m in pintu_keluar.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = m.global_transform * m.get_aabb()
			kotak = a if awal else kotak.merge(a)
			awal = false
		balok(Vector3(kotak.get_center().x, kotak.get_center().y, 16.55), Vector3(kotak.size.x * 0.9, kotak.size.y * 0.95, 0.02), Color("120b07"))
		engsel = Node3D.new()
		engsel.position = Vector3(kotak.position.x, 0, 16.4)
		add_child(engsel)
		pintu_keluar.reparent(engsel)
	bunyi([196, 262] if buka else [147, 110])
	var tw := create_tween()
	tw.tween_property(engsel, "rotation:y", 1.75 if buka else 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	await tw.finished

func _ke_luar():
	var pohon := get_tree()
	var luar: Node = Pintu.luar
	Pintu.luar = null
	pohon.root.remove_child(self)
	pohon.root.add_child(luar)
	pohon.current_scene = luar
	for c in luar.get_children():
		if c.get_script() == Pintu:
			c.keluar()
	queue_free()
