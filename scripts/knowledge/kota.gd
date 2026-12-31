extends "res://scripts/knowledge/bangunan.gd"
# Jalan raya melingkar, kendaraan NPC, toko/gedung tambahan, dan warga lebih banyak.

const RX = 108.0
const RZ = 115.0
const ASPAL = Color("4a4f5c")

func jarak_ring(p: Vector2) -> float:
	var q := Vector2(absf(p.x) - RX, absf(p.y) - RZ)
	if q.x <= 0.0 and q.y <= 0.0:
		return -maxf(q.x, q.y)
	return Vector2(maxf(q.x, 0), maxf(q.y, 0)).length()

func jarak_datar(p: Vector2) -> float:
	return min(super.jarak_datar(p), jarak_ring(p) - 23.0)

func boleh_rumput(p: Vector2) -> bool:
	return jarak_ring(p) > 9.0 and super.boleh_rumput(p)

func lintasan(geser: float, balik: bool) -> Curve3D:
	var x := RX + geser
	var z := RZ + geser
	var r := 12.0 + geser
	var titik2 := PackedVector3Array()
	var sudut := [Vector2(x - r, z - r), Vector2(-x + r, z - r), Vector2(-x + r, -z + r), Vector2(x - r, -z + r)]
	for i in 4:
		for k in 9:
			var a := (i + k / 8.0) * PI / 2
			titik2.append(Vector3(sudut[i].x + cos(a) * r, 0.02, sudut[i].y + sin(a) * r))
	titik2.append(titik2[0])
	if balik:
		titik2.reverse()
	var c := Curve3D.new()
	for t in titik2:
		c.add_point(t)
	return c

func jalan_raya():
	for s in [-1, 1]:
		b(Vector3(s * RX, 0.0, 0), Vector3(11, 0.07, RZ * 2 + 11), ASPAL)
		b(Vector3(0, 0.001, s * RZ), Vector3(RX * 2 + 11, 0.07, 11), ASPAL)
		for i in range(-13, 14):
			b(Vector3(s * RX, 0.045, i * 8), Vector3(0.3, 0.02, 3), Color.WHITE)
		for i in range(-12, 13):
			b(Vector3(i * 8, 0.046, s * RZ), Vector3(3, 0.02, 0.3), Color.WHITE)
		for i in range(-3, 4):
			lampu(Vector3(s * (RX + 7.5), 0, i * 30 + 12))
			lampu(Vector3(i * 30 + 12, 0, s * (RZ + 7.5)))

const Optimasi = preload("res://scripts/inti/optimasi.gd")

func kendaraan(jalur: Curve3D, jarak: float, jenis: int, c: Color):
	var n = load("res://scripts/knowledge/kendaraan.gd").new()
	n.lintasan = jalur
	n.jarak = jarak
	n.position = jalur.sample_baked(jarak)
	var arah: Vector3 = jalur.sample_baked(jarak + 2.0) - n.position
	n.rotation.y = atan2(-arah.x, -arah.z)
	w.add_child(n)
	var p: float = [4.8, 7.8, 6.6][jenis]
	var q := func(s: Vector3, pos: Vector3, warna: Color) -> Node3D:
		return w.balok(pos, s, warna, false, n)
	var kaca := Color("8fd0ff")
	var gelap := Color("2a2f3a")
	var krom := Color("c9ced8")
	q.call(Vector3(2.6, 0.9, p), Vector3(0, 1.05, 0), c)
	q.call(Vector3(2.66, 0.18, p * 0.96), Vector3(0, 0.9, 0), c.darkened(0.3))
	var muka := -p / 2
	if jenis == 0:
		q.call(Vector3(2.3, 0.85, 2.5), Vector3(0, 1.95, 0.35), kaca)
		q.call(Vector3(2.4, 0.18, 2.3), Vector3(0, 2.46, 0.4), c.lightened(0.15))
		for z in [-0.8, 0.35, 1.5]:
			q.call(Vector3(2.38, 0.9, 0.14), Vector3(0, 1.95, z), c)
		q.call(Vector3(1.7, 0.1, 1.5), Vector3(0, 2.62, 0.4), gelap)
		muka = -0.9
	elif jenis == 1:
		q.call(Vector3(2.55, 1.2, p - 0.3), Vector3(0, 2.1, 0), kaca)
		q.call(Vector3(2.65, 0.55, p), Vector3(0, 2.95, 0), c)
		q.call(Vector3(1.8, 0.25, 2.5), Vector3(0, 3.35, 0.8), krom)
		for i in 6:
			q.call(Vector3(2.62, 1.25, 0.16), Vector3(0, 2.1, -p / 2 + 0.2 + i * (p - 0.4) / 5), c)
		q.call(Vector3(2.68, 0.14, p), Vector3(0, 1.25, 0), Color.WHITE)
		for x in [-1.34, 1.34]:
			q.call(Vector3(0.05, 1.9, 1.0), Vector3(x, 1.65, -2.0), gelap)
		q.call(Vector3(1.6, 0.35, 0.06), Vector3(0, 2.95, -p / 2 - 0.02), gelap)
	else:
		q.call(Vector3(2.55, 1.7, 1.9), Vector3(0, 2.35, -2.3), c)
		q.call(Vector3(2.4, 0.8, 1.96), Vector3(0, 2.6, -2.33), kaca)
		q.call(Vector3(2.7, 2.4, 4.3), Vector3(0, 2.85, 1.1), Color("f1e2c4"))
		for z in [-0.9, 0.45, 1.75, 3.1]:
			q.call(Vector3(2.76, 2.45, 0.12), Vector3(0, 2.85, z), Color("c9b48c"))
		q.call(Vector3(2.78, 0.5, 2.0), Vector3(0, 2.8, 1.1), c)
		muka = -3.25
	# sopir, spion, bemper, gril, plat, lampu, spakbor
	q.call(Vector3(0.55, 0.55, 0.5), Vector3(-0.55, 2.0 if jenis == 0 else 2.2, -p / 2 + [2.1, 0.8, 0.7][jenis]), Color("ffd2a6"))
	for x in [-1.5, 1.5]:
		q.call(Vector3(0.35, 0.3, 0.18), Vector3(x, 1.85, muka), gelap)
	for z in [-p / 2, p / 2]:
		var s := signf(z)
		q.call(Vector3(2.75, 0.32, 0.3), Vector3(0, 0.75, z), krom)
		q.call(Vector3(0.8, 0.28, 0.05), Vector3(0, 0.75, z + s * 0.17), Color.WHITE)
		for x in [-0.9, 0.9]:
			var lampu_k: Node3D = q.call(Vector3(0.5, 0.32, 0.1), Vector3(x, 1.2, z + s * 0.03), Color("fff2b0") if s < 0 else Color("e23b3b"))
			if s < 0:
				lampu_k.material_override = lampu_bahan
	for i in 4:
		q.call(Vector3(1.0, 0.07, 0.05), Vector3(0, 0.98 + i * 0.13, -p / 2 - 0.03), gelap)
	for x in [-1.32, 1.32]:
		for z in [-p * 0.31, p * 0.31]:
			q.call(Vector3(0.1, 0.22, 1.5), Vector3(x, 1.28, z), gelap)
			var roda := Node3D.new()
			roda.position = Vector3(x, 0.6, z)
			n.add_child(roda)
			for d in [[0.6, 0.45, gelap, 0.0], [0.32, 0.1, krom, signf(x) * 0.24]]:
				var ban: Node3D = w.balok(Vector3(d[3], 0, 0), Vector3.ONE, d[2], false, roda)
				var tabung := CylinderMesh.new()
				tabung.top_radius = d[0]
				tabung.bottom_radius = d[0]
				tabung.height = d[1]
				tabung.radial_segments = 12
				tabung.rings = 0
				ban.mesh = tabung
				ban.rotation.z = PI / 2
			for k in 2:
				var jari: Node3D = w.balok(Vector3(signf(x) * 0.3, 0, 0), Vector3(0.03, 0.55, 0.1), gelap, false, roda)
				jari.rotation.x = k * PI / 2
			Optimasi.gabung(roda, 0, 0.0)
			n.roda.append(roda)
	Optimasi.gabung(n, 0, 0.0)
	for m in n.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 170.0
	var bentuk := CollisionShape3D.new()
	bentuk.shape = BoxShape3D.new()
	bentuk.shape.size = Vector3(2.8, 3.0, p)
	bentuk.position.y = 1.6
	n.add_child(bentuk)

# Gabungkan objek diam setelah dunia selesai dibuat, lalu putar pengenalan pulau.
func bangun():
	var awal := w.get_child_count()
	super.bangun()
	if w.is_inside_tree():
		Optimasi.gabung(w, awal)
		if w.intro_boleh_dijadwalkan():
			var intro = load("res://scripts/knowledge/intro.gd").new()
			w.add_child.call_deferred(intro)

func gedung_toko(p: Vector3, sudut: float, jenis: int):
	var awal := w.get_child_count()
	dalam_toko = true
	tanpa_kanopi = jenis % 3 == 0
	var tinggi_g: float = [6.0, 13.0, 8.0][jenis % 3]
	rumah(p, 12, tinggi_g, 9)
	if jenis % 3 == 0:
		atap(p + Vector3(0, 4.4, 5.7), Vector3(11, 0.9, 2.4), GENTENG[jenis % 5])
		pakai(get_child_terakhir(), GENTENG[jenis % 5], 1)
		b(p + Vector3(0, 5.5, 4.8), Vector3(6, 1.1, 0.25), GENTENG[(jenis + 2) % 5])
		w.papan(["TOKO BUKU", "TOKO ROTI", "BANK ANAK", "TOKO MAINAN"][(jenis / 3) % 4], p + Vector3(0, 5.5, 5.2), Color.WHITE, 40)
	elif jenis % 3 == 1:
		for y in [8.6, 11.4]:
			for x in [-3.8, 0.0, 3.8]:
				jendela(p + Vector3(x, y, 4.6), 1.0)
	else:
		for x in [-5.2, -2.2, 2.2, 5.2]:
			silinder(p + Vector3(x, 2.6, 5.6), 0.4, 5.2, KRIM, true)
		b(p + Vector3(0, 5.4, 5.3), Vector3(12, 0.6, 1.8), MINT)
	var pusat := Transform3D(Basis(), p)
	for i in range(awal, w.get_child_count()):
		var c: Node3D = w.get_child(i)
		c.transform = pusat * Transform3D(Basis(Vector3.UP, sudut)) * pusat.affine_inverse() * c.transform
	dalam_toko = false
	tanpa_kanopi = false
	var ukur := Vector2(12, 14) if absf(sin(sudut)) > 0.5 else Vector2(14, 12)
	pindahkan(awal, geseran(p, ukur))

func lega(p: Vector2) -> bool:
	for t in WILAYAH:
		if p.distance_to(t) < 47.0 or Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) < 14.0:
			return false
	return true

func pulau():
	var awal_pulau := w.get_child_count()
	super.pulau()
	jalan_raya()
	trotoar()
	var n := 0
	for s in [-1, 1]:
		for luar in [-1, 1]:
			for i in range(-4, 5):
				var pz := Vector2(s * (RX + luar * 17), i * 21)
				if lega(pz):
					gedung_toko(Vector3(pz.x, 0, pz.y), -s * luar * PI / 2, n)
					n += 1
				var px := Vector2(i * 21, s * (RZ + luar * 17))
				if lega(px):
					gedung_toko(Vector3(px.x, 0, px.y), 0.0 if s * luar < 0 else PI, n)
					n += 1
	var warna := [Color("e8554a"), Color("3f7fd6"), Color("ffc53d"), Color("43b581"), Color("9b6bd6"), Color("ff8ab0")]
	var K = load("res://scripts/knowledge/kendaraan.gd")
	var urut := 0
	for a in K.SAMBUNG.size():
		for z in K.SAMBUNG[a]:
			if urut % 5 != 4:
				var c: Curve3D = K.ruas(a, z)
				kendaraan(c, c.get_baked_length() * 0.5, urut % 3, warna[urut % 6])
			urut += 1
	var nama := ["Andi", "Sinta", "Pak Made", "Bu Rina", "Dodi", "Lala", "Kak Bimo", "Nenek Ani"]
	var ucapan := ["Halo!", "Hati-hati di jalan raya.", "Ayo menabung!", "Selamat belajar!"]
	var warga := []
	for i in range(-4, 5):
		for s in [-1, 1]:
			warga.append([Vector3(s * (RX - 8.5), 0, i * 24 + 5), Vector3.BACK])
			warga.append([Vector3(i * 22 + 4, 0, s * (RZ - 8.5)), Vector3.RIGHT])
	# warga tambahan: trotoar luar dan jalan timur
	for i in range(-3, 4):
		for s in [-1, 1]:
			warga.append([Vector3(s * (RX + 8.0), 0, i * 27 + 9), Vector3.BACK])
	for x in [135.0, 165.0, 195.0]:
		for z in [-115.0, 0.0, 115.0]:
			warga.append([Vector3(x, 0, z + 7.8), Vector3.RIGHT])
	for t in WILAYAH:
		for o in [Vector2(0, 13), Vector2(0, -13), Vector2(17, 3)]:
			warga.append([Vector3(t.x + o.x, 0, t.y + o.y), Vector3.RIGHT])
	for i in warga.size():
		var awal := w.get_child_count()
		npc(warga[i][0], nama[i % 8], ucapan[i % 4], warna[i % 6], warga[i][1])
		for m in w.get_child(awal).find_children("*", "MeshInstance3D", true, false):
			m.visibility_range_end = 100.0
	if w.is_inside_tree():
		for c in w.get_children():
			if "kaki" in c:
				var jauh: float = 0.0
				for m in c.get_children():
					if m is MeshInstance3D:
						jauh = m.visibility_range_end
						m.visibility_range_end = 0.0
				Optimasi.gabung(c, 0, 0.0)
				for kaki in c.kaki:
					Optimasi.gabung(kaki, 0, 0.0)
				for m in c.find_children("*", "MeshInstance3D", true, false):
					m.visibility_range_end = jauh
		Optimasi.gabung(w, awal_pulau)

# ---------- Rumah keluar dari jalan, dan trotoar ----------
var rumah_ada := []
var dalam_toko := false
var cache_ruas_jalan: Array = []

func ruas_jalan() -> Array:
	var r := []
	for t in WILAYAH:
		r.append([Vector2.ZERO, t, 3.95])
	var s := [Vector2(-RX, -RZ), Vector2(RX, -RZ), Vector2(RX, RZ), Vector2(-RX, RZ)]
	for i in 4:
		r.append([s[i], s[(i + 1) % 4], 5.5])
	return r

func di_jalan(p: Vector2, u: Vector2, jarak_tambah: float) -> bool:
	# Ruas tetap selama satu pembangunan dunia. Tolak ruas yang bounding
	# box-nya terlalu jauh sebelum melakukan 25 pengujian asli.
	if cache_ruas_jalan.is_empty():
		for r in ruas_jalan():
			var a: Vector2 = r[0]
			var z: Vector2 = r[1]
			cache_ruas_jalan.append([a, z, r[2], a.min(z), a.max(z)])
	var setengah := u.abs() * 0.5
	for r in cache_ruas_jalan:
		var radius: float = r[2] + jarak_tambah
		var batas: Vector2 = setengah + Vector2.ONE * (radius + 0.001)
		var bawah: Vector2 = r[3] - batas
		var atas: Vector2 = r[4] + batas
		if p.x < bawah.x or p.x > atas.x or p.y < bawah.y or p.y > atas.y:
			continue
		for i in 5:
			for j in 5:
				var q := p + Vector2((i / 4.0 - 0.5) * u.x, (j / 4.0 - 0.5) * u.y)
				if Geometry2D.get_closest_point_to_segment(q, r[0], r[1]).distance_to(q) < radius:
					return true
	return false

func menabrak(p: Vector2, u: Vector2) -> bool:
	var kotak := Rect2(p - u / 2, u)
	for k in rumah_ada:
		if kotak.intersects(k):
			return true
	for l in LETAK:
		if kotak.intersects(kotak_ruang(l)):
			return true
	if kotak.intersects(Rect2(-21, -37, 42, 34)): # sekolah
		return true
	for t in WILAYAH:
		if kotak.grow(4.0).has_point(t):
			return true
	return false

# geseran terdekat supaya bangunan bebas dari jalan dan trotoar
func geseran(p: Vector3, u: Vector2) -> Vector3:
	var awal := Vector2(p.x, p.z)
	if not di_jalan(awal, u, 2.3) and not menabrak(awal, u):
		rumah_ada.append(Rect2(awal - u / 2, u))
		return Vector3.ZERO
	for r in range(1, 40):
		for arah in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP, Vector2(1,1), Vector2(-1,1), Vector2(1,-1), Vector2(-1,-1)]:
			var q: Vector2 = awal + arah * r
			if not di_jalan(q, u, 2.6) and not menabrak(q, u) and not di_sungai(q) and tinggi(q.x, q.y) < 0.1:
				rumah_ada.append(Rect2(q - u / 2, u))
				return Vector3(q.x - awal.x, 0, q.y - awal.y)
	return Vector3.ZERO

func pindahkan(awal: int, g: Vector3):
	for i in range(awal, w.get_child_count()):
		w.get_child(i).position += g

func rumah(p: Vector3, l: float, t: float, d: float):
	var awal := w.get_child_count()
	super.rumah(p, l, t, d)
	if not dalam_toko:
		pindahkan(awal, geseran(p, Vector2(l + 2.0, d + 3.0)))

func trotoar():
	var semua := ruas_jalan()
	for n in semua.size():
		var a: Vector2 = semua[n][0]
		var z: Vector2 = semua[n][1]
		var arah := (z - a).normalized()
		var panjang := a.distance_to(z)
		for sisi in [-1.0, 1.0]:
			var geser: Vector2 = arah.orthogonal() * sisi * (semua[n][2] + 1.2)
			for i in int(panjang / 3.0):
				var q: Vector2 = a + arah * (i * 3.0 + 1.5) + geser
				var terpotong := q.length() < 9.0 or (absf(q.x) < 17.0 and q.y > -34.0 and q.y < -8.0)
				for m in semua.size():
					if m != n and Geometry2D.get_closest_point_to_segment(q, semua[m][0], semua[m][1]).distance_to(q) < semua[m][2] + 1.0:
						terpotong = true
				for t in WILAYAH:
					if absf(q.x - t.x) < 17.0 and absf(q.y - t.y) < 9.0:
						terpotong = true
				if terpotong or di_sungai(q):
					continue
				for d in [[2.2, 0.0, 0.09, Color("d9cfc0"), 2], [0.3, -1.2 if sisi > 0 else 1.2, 0.2, Color("f4efe6"), 0]]:
					var pusat: Vector2 = q + arah.orthogonal() * d[1] * (1.0 if n >= 0 else -1.0)
					var m := b(Vector3(pusat.x, d[2] / 2 - 0.02, pusat.y), Vector3(d[0], d[2], 3.0), d[3])
					m.rotation.y = atan2(arah.x, arah.y)
					pakai(m, d[3], d[4])

# kios paling barat dipindah dari tepi jalan raya ke ujung timur deretan
func kios(p: Vector3, c: Color):
	if p.x < -101.0:
		p.x += 48.0
	var awal := w.get_child_count()
	super.kios(p, c)
	pakai(w.get_child(awal + 3), c, 1)
	rumah_ada.append(Rect2(p.x - 2.8, p.z - 2.0, 5.6, 4.0))

func kotak_ruang(l: Vector2) -> Rect2:
	return Rect2(l - Vector2(8, 9), Vector2(16, 18))

# semak tidak boleh tumbuh di dalam ruangan
func semak(p: Vector3):
	for l in LETAK:
		if kotak_ruang(l).has_point(Vector2(p.x, p.z)):
			return
	super.semak(p)

func di_sungai(_q: Vector2) -> bool:
	return false
