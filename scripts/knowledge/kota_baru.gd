extends "res://scripts/knowledge/syahdu.gd"
# Pusat kota dengan gedung tinggi, bangunan yang bisa dimasuki, jembatan berhias, lampu tambahan.

const KOTAK_KOTA = [Rect2(118, -50, 82, 100), Rect2(-200, -50, 82, 100)]
const GedungModel = preload("res://scripts/knowledge/gedung_model.gd")
const Interior = preload("res://scripts/knowledge/interior.gd")
const AktivitasData = preload("res://scripts/knowledge/aktivitas_data.gd")
const DetailLayout = preload("res://scripts/knowledge/detail_kawasan_data.gd")

# atap pelana bertekstur; ujung segitiganya menghadap sumbu x (depan bangunan)
func atap_gedung(induk: Node3D, tengah: Vector3, lebar_z: float, panjang_x: float, naik: float, genteng_c: Color, dinding_c: Color):
	var awal := w.get_child_count()
	genteng(tengah + Vector3(0, naik / 2, 0), Vector3(lebar_z, naik, panjang_x), genteng_c)
	for s in [-1.0, 1.0]:
		var x: float = s * (panjang_x / 2 + 0.04)
		genteng(tengah + Vector3(x, naik * 0.4 + 0.1, 0), Vector3(lebar_z * 0.76, naik * 0.76, 0.08), dinding_c)
		pakai(get_child_terakhir(), dinding_c, 0)
		var bulat := cakram(tengah + Vector3(x + s * 0.1, naik * 0.34, 0), naik * 0.19, MINT)
		bulat.rotation = Vector3(0, 0, PI / 2)
		var kaca := cakram(tengah + Vector3(x + s * 0.18, naik * 0.34, 0), naik * 0.13, Color("7cc4ff"))
		kaca.rotation = Vector3(0, 0, PI / 2)
		kaca.material_override = jendela_bahan
	b(tengah + Vector3(0, naik + 0.1, 0), Vector3(panjang_x + 0.3, 0.3, 0.5), genteng_c.darkened(0.3))
	b(tengah, Vector3(panjang_x + 0.2, 0.3, lebar_z + 0.2), KRIM)
	for s in [-1.0, 1.0]:
		for i in int(panjang_x / 0.8) + 1:
			b(tengah + Vector3(-panjang_x / 2 + i * 0.8, -0.05, s * (lebar_z / 2 + 0.05)), Vector3(0.2, 0.24, 0.2), Color.WHITE).material_override = hias_bahan[i % 3]
	while w.get_child_count() > awal:
		var n := w.get_child(awal)
		w.remove_child(n)
		induk.add_child(n)

# ruangan terbuka diberi atap; atap disembunyikan saat pemain masuk
func ruang(s: int, z: float, jenis: int):
	var awal := w.get_child_count()
	super.ruang(s, z, jenis)
	var pusat := Vector3(LETAK[jenis].x, 0, LETAK[jenis].y)
	var dinding_c: Color = WARNA[jenis]
	for i in range(awal, w.get_child_count()):
		var n := w.get_child(i)
		if n is Label3D:
			n.position = pusat + Vector3(-s * 6.4, 6.15, 0)
		elif n is MeshInstance3D and n.mesh is BoxMesh:
			var u: Vector3 = n.mesh.size
			if u.is_equal_approx(Vector3(0.5, 5.6, 14)) or u.is_equal_approx(Vector3(10, 5.6, 0.4)):
				pakai(n, n.material_override.albedo_color, 0)
			elif u.is_equal_approx(Vector3(0.6, 6, 0.8)):
				pakai(n, BATU, 0)
			elif u.is_equal_approx(Vector3(10, 0.06, 14)):
				pakai(n, dinding_c.darkened(0.2), 2)
	# balok keliling di atas dinding
	for v in [-7.0, 7.0]:
		pakai(b(pusat + Vector3(0, 5.9, v), Vector3(10.4, 0.6, 0.5), KAYU), KAYU, 0)
	pakai(b(pusat + Vector3(s * 5.0, 5.9, 0), Vector3(0.6, 0.6, 14.4), KAYU), KAYU, 0)
	# lampu dinding di dalam ruangan
	for v in [-6.7, 6.7]:
		for u in [-2.5, 2.5]:
			b(pusat + Vector3(u, 4.4, v), Vector3(0.7, 0.5, 0.2), Color.WHITE).material_override = lampu_bahan
	var node = Interior.new()
	node.kotak = Rect2(pusat.x - 7, pusat.z - 8, 14, 16)
	node.atap = Node3D.new()
	w.add_child(node)
	node.add_child(node.atap)
	# balok depan ikut disembunyikan agar tidak menutupi pandangan dari luar pintu
	var depan_d := Node3D.new()
	node.add_child(depan_d)
	for i in range(awal, w.get_child_count()):
		var m := w.get_child(i) as MeshInstance3D
		if m and m.mesh is BoxMesh and m.mesh.size.is_equal_approx(Vector3(0.7, 0.5, 14.8)):
			w.remove_child(m)
			depan_d.add_child(m)
			break
	node.dinding.append([depan_d, Vector3(-s, 0, 0), pusat + Vector3(-s * 5.0, 0, 0)])
	atap_gedung(node.atap, pusat + Vector3(0, 6.35, 0), 16.4, 11.4, 3.8, GENTENG[jenis % GENTENG.size()], dinding_c)
	Optimasi.gabung(node.atap, 0, 0.0)
	# Marker ringan di ruang asli; tidak menambah mesh, collider, NPC atau lampu.
	for id in AktivitasData.ID_EDUKASI:
		var d: Dictionary = AktivitasData.DATA[id]
		if d.ruang != jenis:
			continue
		var stasiun := Node3D.new()
		stasiun.name = "Stasiun_" + id
		stasiun.position = d.anchor
		stasiun.set_meta("aktivitas_id", id)
		var label := Label3D.new()
		label.name = "Sapa"
		label.position.y = 2.8
		label.font_size = 42
		label.outline_size = 12
		label.pixel_size = 0.007
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("ffe6a6")
		label.visibility_range_end = 28.0
		stasiun.add_child(label)
		w.add_child(stasiun)

func ruang_kosong_rumput_detail(p: Vector2) -> bool:
	return DetailLayout.ruang_kosong_rumput(p)

func area_jelajah(p: Vector2) -> bool:
	return preload("res://scripts/knowledge/jelajah_data.gd").lahan(p)

func di_kota(p: Vector2, lebih: float) -> bool:
	return KOTAK_KOTA.any(func(k): return k.grow(lebih).has_point(p))

func jarak_datar(p: Vector2) -> float:
	return -1.0 if di_kota(p, 0.0) else super.jarak_datar(p)

func boleh_rumput(p: Vector2) -> bool:
	for x in [-42.0, 42.0]: # pasir taman bermain
		if Rect2(x - 7.5, 68.5, 15, 13).has_point(p):
			return false
	return not di_kota(p, 1.0) and super.boleh_rumput(p)

func titik(jarak_min: float) -> Vector3:
	for i in 10:
		var p := super.titik(jarak_min)
		if not di_kota(Vector2(p.x, p.z), 3.0):
			return p
	return Vector3(-290, tinggi(-290, 0), 0)

func menara_kantor(p: Vector3, l: float, t: float, _c: Color):
	# tinggi dibatasi supaya jendela model tidak terlalu melar
	var tinggi_g := remap(t, 18.0, 46.0, 14.0, 26.0)
	GedungModel.pasang(w, p, Vector3(l + 1.6, tinggi_g, l + 1.6), PI / 2 if p.x > 0 else -PI / 2)

# bangunan yang bisa dimasuki: pintu menghadap "depan" (-1 atau 1 pada sumbu x)
func bangunan_masuk(p: Vector3, depan: float, nama: String, cat_d: Color, jenis: int):
	var node = load("res://scripts/knowledge/interior.gd").new()
	node.kotak = Rect2(p.x - 8, p.z - 7, 16, 14)
	node.atap = Node3D.new()
	w.add_child(node)
	node.add_child(node.atap)
	var isi_dinding := func(arah: Vector3, bagian: Array):
		var d := Node3D.new()
		node.add_child(d)
		for x in bagian:
			var m: Node3D = w.balok(p + x[0], x[1], x[2], x[3], d)
			if x[1].y > 1.0 and x[1].z != 0.08:
				pakai(m, x[2], 0)
			if x[1].z == 0.08:
				m.material_override = jendela_bahan
			if x[3]:
				m.get_child(0).collision_layer = 2
		Optimasi.gabung(d, 0, 0.0)
		node.dinding.append([d, arah, p + arah * 7.5])
	for s in [-1.0, 1.0]:
		isi_dinding.call(Vector3(0, 0, s), [[Vector3(0, 3, s * 7), Vector3(16, 6, 0.4), cat_d, true],
			[Vector3(-4, 3.2, s * 7.22), Vector3(3, 2.4, 0.08), Color("8fd0ff"), false], [Vector3(4, 3.2, s * 7.22), Vector3(3, 2.4, 0.08), Color("8fd0ff"), false]])
	isi_dinding.call(Vector3(-depan, 0, 0), [[Vector3(-depan * 8, 3, 0), Vector3(0.4, 6, 14), cat_d.darkened(0.08), true]])
	isi_dinding.call(Vector3(depan, 0, 0), [[Vector3(depan * 8, 3, -4.75), Vector3(0.4, 6, 4.5), cat_d, true], [Vector3(depan * 8, 3, 4.75), Vector3(0.4, 6, 4.5), cat_d, true],
		[Vector3(depan * 8, 5.2, 0), Vector3(0.4, 1.6, 5), cat_d, false], [Vector3(depan * 8.9, 4.5, 0), Vector3(2.0, 0.25, 6), BIRU, false]])
	atap_gedung(node.atap, p + Vector3(0, 6.15, 0), 15.6, 17.0, 3.8, GENTENG[jenis], cat_d)
	Optimasi.gabung(node.atap, 0, 0.0)
	w.papan(nama, p + Vector3(depan * 9.3, 5.4, 0), Color.WHITE, 60)
	var papan_nama := w.get_child(w.get_child_count() - 1)
	w.remove_child(papan_nama)
	node.atap.add_child(papan_nama)
	b(p + Vector3(0, 0.02, 0), Vector3(16, 0.06, 14), Color("d9c4a0"))
	b(p + Vector3(depan * 10, 0.02, 0), Vector3(4, 0.07, 5), BATU)
	lampu(p + Vector3(depan * 10.5, 0, 4.5))
	titik_lampu.append(p)
	var belakang := p.x - depan * 6.8
	var s := int(-depan)
	match jenis:
		0: # kantor
			for z in [-3.5, 3.5]:
				meja(Vector3(p.x - depan * 2, 0, p.z + z), KAYU)
				kursi(Vector3(p.x - depan * 4, 0, p.z + z), s)
				b(Vector3(p.x - depan * 2, 1.7, p.z + z), Vector3(0.15, 0.9, 1.3), Color("22304a"))
			lemari_terkunci(Vector3(belakang, 0, p.z), s)
		1: # bank anak
			b(Vector3(p.x - depan * 3, 0.9, p.z), Vector3(1.4, 1.8, 8), KAYU, true)
			for z in [-4.5, 4.5]:
				lemari_terkunci(Vector3(belakang, 0, p.z + z), s)
			for i in 3:
				silinder(Vector3(p.x - depan * 3, 2.0, p.z - 2 + i * 2), 0.45, 0.35, Color("ffc83d"))
		2: # minimarket
			for z in [-5.0, -1.8, 5.0]:
				rak(Vector3(belakang, 0, p.z + z), s)
			for z in [-3.5, 3.5]:
				keranjang(Vector3(p.x, 0, p.z + z), BUKU[int(z > 0)])
				kotak_paket(Vector3(p.x - depan * 3, 0, p.z + z))
		3: # museum ilmu
			for z in [-4.0, 4.0]:
				silinder(Vector3(p.x - depan * 3, 0.6, p.z + z), 1.0, 1.2, Color.WHITE, true)
				atom(Vector3(p.x - depan * 3, 2.3, p.z + z))
			papan_angka(Vector3(belakang - depan * 0.5, 3, p.z), s)
	var awal := w.get_child_count()
	npc(Vector3(p.x - depan * 1.0, 0, p.z - 1), ["Pak Arif", "Kak Maya", "Bu Tini", "Profesor Ayu"][jenis],
		["Selamat datang di kantor!", "Yuk mulai menabung.", "Silakan berbelanja.", "Lihat koleksi kami."][jenis], BUKU[jenis], Vector3.BACK)
	var petugas = w.get_child(awal)
	petugas.jauh = 1.0
	# Reuse NPC yang sudah berada dalam bangunan. Tidak menambah NPC atau collider.
	petugas.set_meta("aktivitas_id", AktivitasData.ID_KOTA[jenis])

func pusat_kota():
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var cat_gedung := [Color("9fb4cc"), Color("d9c7a7"), Color("8fa9a3"), Color("c49a8a"), Color("a9a6c4")]
	for sisi in [-1.0, 1.0]:
		b(Vector3(sisi * 159, -0.02, 0), Vector3(80, 0.06, 98), Color("a9a9b0"))
		for x in [153.0, 171.0, 189.0]:
			for z in [-38.0, -18.0, 18.0, 38.0]:
				menara_kantor(Vector3(sisi * x, 0, z), r.randf_range(10, 12), r.randf_range(18, 46), cat_gedung[r.randi() % 5])
			for z in [-28.0, -8.0, 8.0, 28.0]:
				lampu(Vector3(sisi * (x - 9), 0, z))
	bangunan_masuk(Vector3(132, 0, -20), -1.0, "KANTOR INVESTAKIDZ", Color("cfe0ee"), 0)
	bangunan_masuk(Vector3(132, 0, 20), -1.0, "BANK ANAK", Color("f1dfc0"), 1)
	bangunan_masuk(Vector3(-132, 0, -20), 1.0, "MINIMARKET", Color("cdeac0"), 2)
	bangunan_masuk(Vector3(-132, 0, 20), 1.0, "MUSEUM ILMU", Color("e3d3f2"), 3)
	# warga tersebar, secukupnya
	var tempat := [Vector2(146, -28), Vector2(162, 8), Vector2(180, -8), Vector2(-146, 28), Vector2(-162, -8), Vector2(-180, 8),
		Vector2(150, -104), Vector2(-150, 104), Vector2(10, -138), Vector2(10, 178), Vector2(272, 10), Vector2(272, -55), Vector2(-30, 62), Vector2(30, 62)]
	var nama := ["Dewi", "Bayu", "Pak Hadi", "Mira"]
	var ucapan := ["Kotanya ramai, ya!", "Aku mau ke kantor.", "Halo, apa kabar?", "Malam ini terang sekali."]
	for i in tempat.size():
		npc(Vector3(tempat[i].x, 0, tempat[i].y), nama[i % 4], ucapan[i % 4], BUKU[i % 4], Vector3.BACK if i % 2 else Vector3.RIGHT)
	# lampu tambahan di taman dan sisi jalan raya
	for x in [-80, -40, 40, 80]:
		for z in [-90, -60, 60, 90]:
			if not di_jalan(Vector2(x, z), Vector2(1, 1), 1.0):
				lampu(Vector3(x, 0, z))

func jembatan(z: float):
	super.jembatan(z)
	var tengah := sungai_x(z)
	var batu := Color("d8cdbd")
	var merah := Color("b5483a")
	for s in [-6.05, 6.05]:
		# lengkungan penopang dan papan lis merah
		for i in 16:
			var x0 := -24.0 + i * 3.0
			var y0 := 1.6 * (1.0 - pow(x0 / 24.0, 2))
			var y1 := 1.6 * (1.0 - pow((x0 + 3.0) / 24.0, 2))
			var lis := b(Vector3(tengah + x0 + 1.5, (y0 + y1) / 2 - 0.35, z + s), Vector3(3.1, 0.5, 0.25), merah)
			lis.rotation.z = atan2(y1 - y0, 3.0)
			var dalam := 2.6 * pow(absf(x0 + 1.5) / 11.0, 2)
			if absf(x0 + 1.5) < 11.0:
				b(Vector3(tengah + x0 + 1.5, y0 - 0.8 - dalam / 2, z + s * 0.9), Vector3(3.0, 0.4 + dalam, 0.4), batu)
		for x in [-24.0, -8.0, 8.0, 24.0]:
			var y := 1.6 * (1.0 - pow(x / 24.0, 2))
			var p := Vector3(tengah + x, y, z + s * 1.08)
			b(p + Vector3(0, 0.9, 0), Vector3(0.8, 2.0, 0.8), batu, true)
			b(p + Vector3(0, 2.05, 0), Vector3(1.0, 0.3, 1.0), merah)
			b(p + Vector3(0, 2.55, 0), Vector3(0.55, 0.7, 0.55), Color("ffe29a")).material_override = lampu_bahan
			b(p + Vector3(0, 3.0, 0), Vector3(0.75, 0.2, 0.75), merah)
			titik_lampu.append(Vector3(tengah + x, y, z))
		for x in [-16.0, 0.0, 16.0]:
			var y := 1.6 * (1.0 - pow(x / 24.0, 2))
			b(Vector3(tengah + x, y + 1.75, z + s * 0.91), Vector3(1.6, 0.4, 0.5), KAYU)
			for i in 4:
				b(Vector3(tengah + x - 0.6 + i * 0.4, y + 2.1, z + s * 0.91), Vector3(0.32, 0.32, 0.32), [Color("ff6f91"), Color("ffd93d")][i % 2])

# dipanggil taman sebelum lingkaran cahaya dibuat, supaya lampu baru ikut bercahaya
func cahaya_lampu() -> StandardMaterial3D:
	var awal := w.get_child_count()
	pusat_kota()
	if w.is_inside_tree():
		Optimasi.gabung(w, awal)
	return super.cahaya_lampu()

# semua lampu jalan otomatis digeser ke tepi jika berada di badan jalan
func lampu(p: Vector3):
	var q := Vector2(p.x, p.z)
	for ulang in 4:
		for r in ruas_jalan():
			var c := Geometry2D.get_closest_point_to_segment(q, r[0], r[1])
			if q.distance_to(c) < r[2] + 1.0:
				var arah: Vector2 = q - c if q.distance_to(c) > 0.1 else (r[1] - r[0]).orthogonal()
				q = c + arah.normalized() * (r[2] + 1.4)
	super.lampu(Vector3(q.x, p.y, q.y))

# ---------- Keramaian ----------
const BAJU = [Color("e8554a"), Color("3f7fd6"), Color("ffc53d"), Color("43b581"), Color("9b6bd6"), Color("ff8ab0"), Color("ff8c42"), Color("2bb3c0")]
var acak_ramai := RandomNumberGenerator.new()

func pulau():
	super.pulau()
	ramaikan()

# true jika titik kosong: bukan jalan, bangunan, air, atau area misi
func lapang(p: Vector2, u: float) -> bool:
	var ukur := Vector2(u, u)
	var kotak := Rect2(p - ukur / 2, ukur)
	if di_jalan(p, ukur, 0.6) or di_sungai(p) or tinggi(p.x, p.y) > 0.1 or max(absf(p.x), absf(p.y)) > 300:
		return false
	for k in rumah_ada:
		if kotak.intersects(k.grow(0.8)):
			return false
	for l in LETAK:
		if kotak.intersects(kotak_ruang(l)):
			return false
	# sekolah, area misi dan gerbang, gedung yang bisa dimasuki
	var terlarang := [Rect2(-21, -37, 42, 34), Rect2(-11, -6, 22, 17), Rect2(-6, 23, 12, 10)]
	for x in [-132.0, 132.0]:
		for z in [-20.0, 20.0]:
			terlarang.append(Rect2(x - 11, z - 9, 22, 18))
	for x in [153.0, 171.0, 189.0]:
		for z in [-38.0, -18.0, 18.0, 38.0]:
			for s in [-1.0, 1.0]:
				terlarang.append(Rect2(s * x - 7.5, z - 7.5, 15, 15))
	if terlarang.any(func(k): return kotak.intersects(k)):
		return false
	for t in WILAYAH:
		if p.distance_to(t) < 4.5 + u / 2:
			return false
	return true

const Warga = preload("res://scripts/knowledge/warga_hidup.gd")
var nomor_warga := 0

func warga_baru(induk: Node, p: Vector3, hadap: float, gaya: String, skala := 1.3) -> Node3D:
	nomor_warga += 1
	var n = Warga.new()
	n.buat(BAJU[(nomor_warga * 5) % BAJU.size()], gaya, skala, nomor_warga)
	n.position = p
	n.rotation.y = hadap
	induk.add_child(n)
	var model_warga = preload("res://scripts/inti/model_warga.gd")
	var path_model: String
	if gaya in ["prosotan", "ayun", "jungkit", "lompat"]:
		path_model = "res://aset/karakter/Anak_Sekolah_Cowok_3D.glb" if nomor_warga % 2 == 0 else "res://aset/karakter/Anak_Sekolah_Cewek_3D.glb"
	else:
		path_model = model_warga.MODEL[posmod(nomor_warga, model_warga.MODEL.size())]
	model_warga.pasang_nanti(n, path_model, gaya)
	return n

# Satu sisi untuk warga, sisi satunya tetap bisa diduduki pemain.
func bangku(p: Vector3):
	var tempat = super.bangku(p)
	var x = -0.6 if nomor_warga % 2 == 0 else 0.6
	tempat.position.x = -x
	warga_baru(w, p + Vector3(x, 0.05, 0.05), 0.0, "duduk", 1.1)
	return tempat

# taman bermain yang benar-benar dipakai anak-anak
func bermain(p: Vector3):
	b(p + Vector3(0, 0.03, 0), Vector3(14, 0.06, 12), PASIR)
	var merah := Color("e8554a")
	var biru := Color("3f7fd6")
	# prosotan: menara, tangga, pegangan, atap
	var dek := p + Vector3(-4, 0, -2)
	b(dek + Vector3(0, 2.5, 0), Vector3(1.6, 0.2, 1.6), biru, true)
	for x in [-0.72, 0.72]:
		for z in [-0.72, 0.72]:
			b(dek + Vector3(x, 2.1, z), Vector3(0.14, 4.2, 0.14), merah, true)
	atap(dek + Vector3(0, 4.6, 0), Vector3(2.2, 0.9, 2.0), Color("ffc53d"))
	for i in 7:
		b(p + Vector3(-4, 0.3 + i * 0.36, -3.65 + i * 0.13), Vector3(1.0, 0.1, 0.22), KAYU)
	for x in [-0.6, 0.0, 0.6]:
		var alas := b(p + Vector3(-4 + x, 1.35 + (0.25 if x != 0.0 else 0.0), 0.9), Vector3(0.12 if x != 0.0 else 1.3, 0.2, 4.4), merah if x != 0.0 else Color("ffc53d"))
		alas.rotation.x = 0.6
	var lantai := func(x: float, y: float, z: float) -> Vector3: return p + Vector3(x, y, z)
	var rute := [[lantai.call(-4, -0.25, 2.7), 0.5, "sorak", 0.0], [lantai.call(-4, 0.05, 3.3), 0.8, "jalan", -PI / 2],
		[lantai.call(-5.8, 0.05, 3.3), 2.6, "jalan", PI], [lantai.call(-5.8, 0.05, -4.2), 0.9, "jalan", PI / 2],
		[lantai.call(-4, 0.05, -4.2), 0.3, "jalan", 0.0], [lantai.call(-4, 0.05, -3.8), 1.8, "panjat", 0.0],
		[lantai.call(-4, 2.6, -2.7), 0.8, "jalan", 0.0], [lantai.call(-4, 2.6, -1.4), 0.6, "luncur", 0.0],
		[lantai.call(-4, 2.15, -0.9), 1.3, "luncur", 0.0]]
	for i in 3:
		var anak := warga_baru(w, rute[0][0], 0.0, "prosotan", 0.95)
		anak.rute = rute
		anak.waktu = i * 3.2
	# ayunan
	for x in [0.5, 6.0]:
		b(p + Vector3(x, 1.8, 0), Vector3(0.25, 3.6, 0.25), merah, true)
	b(p + Vector3(3.25, 3.6, 0), Vector3(5.8, 0.25, 0.25), merah)
	for i in 2:
		var poros := Node3D.new()
		poros.set_script(load("res://scripts/knowledge/ayunan.gd"))
		poros.position = p + Vector3(2.0 + i * 2.5, 3.5, 0)
		poros.fase = i * 1.9
		w.add_child(poros)
		for dx in [-0.45, 0.45]:
			w.balok(Vector3(dx, -1.2, 0), Vector3(0.06, 2.4, 0.06), BESI, false, poros)
		w.balok(Vector3(0, -2.45, 0), Vector3(1.1, 0.15, 0.6), KAYU, false, poros)
		warga_baru(poros, Vector3(0, -3.0, 0), 0.0, "ayun", 0.95)
	# jungkat-jungkit
	b(p + Vector3(2, 0.4, 4), Vector3(0.5, 0.8, 0.8), biru, true)
	var papan_j := Node3D.new()
	papan_j.set_script(load("res://scripts/knowledge/ayunan.gd"))
	papan_j.position = p + Vector3(2, 0.9, 4)
	papan_j.sumbu = Vector3.BACK
	papan_j.sudut = 0.22
	w.add_child(papan_j)
	w.balok(Vector3.ZERO, Vector3(5.0, 0.18, 0.6), Color("43b581"), false, papan_j)
	for x in [-2.1, 2.1]:
		w.balok(Vector3(x * 0.78, 0.45, 0), Vector3(0.1, 0.7, 0.1), BESI, false, papan_j)
		warga_baru(papan_j, Vector3(x, -0.45, 0), PI / 2 if x < 0 else -PI / 2, "jungkit", 0.95)
	# orang tua menunggu
	bangku(p + Vector3(-1, 0, -5))
	bangku(p + Vector3(3.5, 0, -5))

func balon(p: Vector3, c: Color):
	b(p + Vector3(0, 2.6, 0), Vector3(0.03, 2.2, 0.03), Color.WHITE)
	var m := b(p + Vector3(0, 4.1, 0), Vector3.ONE, c)
	var bola := SphereMesh.new()
	bola.radius = 0.45
	bola.height = 1.1
	bola.radial_segments = 10
	bola.rings = 5
	m.mesh = bola

func gerobak(p: Vector3, c: Color):
	b(p + Vector3(0, 1.0, 0), Vector3(2.4, 1.1, 1.3), c)
	b(p + Vector3(0, 1.62, 0), Vector3(2.6, 0.14, 1.5), KAYU)
	for x in [-0.85, 0.85]:
		b(p + Vector3(x, 0.35, 0), Vector3(0.7, 0.7, 1.5), Color("27324d"))
		b(p + Vector3(x * 1.3, 2.5, 0), Vector3(0.1, 1.7, 0.1), KAYU)
	atap(p + Vector3(0, 3.75, 0), Vector3(3.0, 0.8, 2.0), c.lightened(0.2))
	for i in 4:
		b(p + Vector3(-0.75 + i * 0.5, 1.85, 0), Vector3(0.3, 0.3, 0.3), BAJU[(i + 2) % BAJU.size()])
	b(p + Vector3(0, 3.2, 0.7), Vector3(0.35, 0.4, 0.35), Color.WHITE).material_override = lampu_bahan
	warga_baru(w, p + Vector3(0, 0, -1.4), 0.0, "ngobrol")

# tali bendera dan lampu di antara dua tiang
func umbul(a: Vector2, z: Vector2):
	if not lapang(a, 0.6) or not lapang(z, 0.6):
		return
	var pa := Vector3(a.x, 7.6, a.y)
	var pz := Vector3(z.x, 7.6, z.y)
	for q in [pa, pz]:
		b(Vector3(q.x, 3.8, q.z), Vector3(0.22, 7.6, 0.22), Color("27324d"), true)
	var n := int(a.distance_to(z) / 0.9)
	var hadap := atan2(-(z - a).y, (z - a).x)
	for i in range(1, n):
		var f := float(i) / n
		var q := pa.lerp(pz, f) - Vector3(0, sin(f * PI) * 0.9, 0)
		var m := b(q, Vector3(0.45, 0.6, 0.05), BAJU[i % BAJU.size()])
		m.rotation.y = hadap
		if i % 2:
			b(q + Vector3(0, 0.4, 0), Vector3(0.2, 0.2, 0.2), Color.WHITE).material_override = hias_bahan[i % 3]

func ramaikan():
	acak_ramai.seed = 2026
	var awal := w.get_child_count()
	# pusat keramaian: taman tengah, tiap wilayah, kota, trotoar jalan lingkar, desa
	var pusat := [[Vector2(0, 45), 45.0, 24], [Vector2(0, -60), 40.0, 12], [Vector2(155, 0), 45.0, 14], [Vector2(-155, 0), 45.0, 14], [Vector2(268, 0), 40.0, 8]]
	for t in WILAYAH:
		pusat.append([t, 27.0, 9])
	for i in range(-3, 4):
		for s in [-1.0, 1.0]:
			pusat.append([Vector2(s * (RX - 11), i * 30), 9.0, 2])
			pusat.append([Vector2(i * 30, s * (RZ - 11)), 9.0, 2])
	for t in WILAYAH:
		for x in [-5.0, 5.0]:
			bangku(Vector3(t.x + x, 0, t.y - 6.5))
	var terisi: Array[Vector2] = []
	var gerobak_n := 0
	for d in pusat:
		var dibuat := 0
		for coba in 400:
			if dibuat >= d[2]:
				break
			var p: Vector2 = d[0] + Vector2.from_angle(acak_ramai.randf() * TAU) * sqrt(acak_ramai.randf()) * d[1]
			if not lapang(p, 4.0) or WILAYAH.any(func(t): return Rect2(t + Vector2(-8, -9), Vector2(16, 5)).has_point(p)) or terisi.any(func(q): return q.distance_to(p) < 5.0):
				continue
			terisi.append(p)
			dibuat += 1
			var t := Vector3(p.x, 0, p.y)
			if dibuat % 6 == 1:
				gerobak(t, BAJU[gerobak_n % BAJU.size()])
				gerobak_n += 1
				warga_baru(w, t + Vector3(0.3, 0, 1.9), PI, "ngobrol")
				continue
			# kelompok yang sedang mengobrol
			var jumlah := acak_ramai.randi_range(2, 4)
			for i in jumlah:
				var a := i * TAU / jumlah + dibuat
				var q := t + Vector3(sin(a), 0, cos(a)) * 1.3
				var anak := acak_ramai.randf() < 0.3
				var gaya := "ngobrol"
				if anak:
					gaya = "lompat"
				elif dibuat % 5 == 3:
					gaya = "tari"
				warga_baru(w, q, a + PI, gaya, 0.95 if anak else 1.3)
				if anak and i % 2 == 0:
					balon(q + Vector3(0.7, 0, 0), BAJU[acak_ramai.randi() % BAJU.size()])
	# umbul-umbul melintang di jalan lingkar dan alun-alun
	for i in range(-3, 4):
		for s in [-1.0, 1.0]:
			umbul(Vector2(s * (RX - 7.4), i * 30 + 3), Vector2(s * (RX + 7.4), i * 30 + 3))
			umbul(Vector2(i * 30 + 3, s * (RZ - 7.4)), Vector2(i * 30 + 3, s * (RZ + 7.4)))
	for t in WILAYAH:
		for z in [-12.0, 12.0]:
			umbul(t + Vector2(-13, z), t + Vector2(13, z))
	for z in [22.0, 36.0, 62.0]:
		umbul(Vector2(-15, z), Vector2(15, z))
	Optimasi.gabung(w, awal)
	# warga yang berjalan
	var jalan_n := 0
	for coba in 3000:
		if jalan_n >= 60:
			break
		var t: Array = pusat[acak_ramai.randi() % pusat.size()]
		var p: Vector2 = t[0] + Vector2.from_angle(acak_ramai.randf() * TAU) * acak_ramai.randf() * t[1]
		var arah := Vector2.RIGHT if jalan_n % 2 else Vector2.DOWN
		if not DetailLayout.lintasan_bebas(p, arah, 6.0) or not range(-6, 7, 3).all(func(k): return lapang(p + arah * k, 1.5)):
			continue
		var indeks := w.get_child_count()
		npc(Vector3(p.x, 0, p.y), ["Rafi", "Citra", "Bu Wati", "Pak Dedi", "Nina", "Aldo"][jalan_n % 6],
			["Ramai sekali hari ini!", "Ayo jajan, tapi jangan lupa menabung.", "Lampunya cantik!", "Mau ke perpustakaan?"][jalan_n % 4],
			BAJU[jalan_n % BAJU.size()], Vector3(arah.x, 0, arah.y))
		rapikan_warga(w.get_child(indeks))
		if jalan_n % 6 < 2:
			var anak = w.get_child(indeks)
			for bagian in anak.get_children():
				if bagian != anak.sapa:
					bagian.queue_free()
			anak.kaki.clear()
			anak.tangan.clear()
			var path_model = "res://aset/karakter/Anak_Sekolah_Cowok_3D.glb" if jalan_n % 6 == 0 else "res://aset/karakter/Anak_Sekolah_Cewek_3D.glb"
			preload("res://scripts/inti/model_warga.gd").pasang_nanti(anak, path_model, "jalan", true)
			anak.sapa.position.y = 2.8
		jalan_n += 1
	# kendaraan tambahan
	var K = load("res://scripts/knowledge/kendaraan.gd")
	var urut := 0
	for a in K.SAMBUNG.size():
		for z in K.SAMBUNG[a]:
			var c: Curve3D = K.ruas(a, z)
			kendaraan(c, c.get_baked_length() * 0.12, (urut + 1) % 3, BAJU[urut % BAJU.size()])
			urut += 1
	w.get_node("Waktu").cat_bahan = simpanan.values()

func rapikan_warga(c: Node3D):
	if c.has_meta("model_warga"):
		return
	Optimasi.gabung(c, 0, 0.0)
	for kaki in c.kaki:
		Optimasi.gabung(kaki, 0, 0.0)
	for m in c.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 90.0
