extends RefCounted
# Aset 3D Knowledge Island (semua low-poly, tanpa file tambahan).

const KREM = Color("f1dfc0")
const BATU = Color("cfc3b6")
const KAYU = Color("a8622f")
const BIRU = Color("2456c8")
const HIJAU = Color("4fae3a")
const AIR = Color("6fd8ff")
const UNGU = Color("8a6ad0")
const KARDUS = Color("d99a52")
const BUKU = [Color("d9534f"), Color("3f7fd6"), Color("4fae6a"), Color("e8b33c")]

var w: Node3D

func _init(dunia: Node3D):
	w = dunia

func b(p: Vector3, s: Vector3, c: Color, padat := false) -> Node3D:
	return w.balok(p, s, c, padat)

func silinder(p: Vector3, r: float, h: float, c: Color, padat := false):
	var m = b(p, Vector3.ONE, c)
	var s = CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = h
	s.radial_segments = 12
	s.rings = 0
	m.mesh = s
	if padat:
		var badan = StaticBody3D.new()
		var k = CollisionShape3D.new()
		k.shape = CylinderShape3D.new()
		k.shape.radius = r
		k.shape.height = h
		badan.add_child(k)
		m.add_child(badan)

func bangun():
	b(Vector3(0, 0.0, -2), Vector3(22, 0.04, 30), BATU)
	air_mancur(Vector3(0, 0, -9), 2.6)
	for x in [-1, 1]:
		spanduk(Vector3(x * 9, 0, -12), "buku")
		for z in [-12, 8, 20]:
			lampu(Vector3(x * 6, 0, z))
		for z in [-4, 16]:
			bangku(Vector3(x * 8, 0, z))
		for z in [-8, 4, 12]:
			semak(Vector3(x * 14, 0, z))
		for z in [-22, -10, 6, 24]:
			pohon(Vector3(x * 18.5, 0, z))
	for p in [Vector3(-22, 18, -30), Vector3(4, 24, -36), Vector3(26, 20, -24)]:
		for d in [[0, 0, 6], [-3, -0.4, 3], [3, -0.4, 3.5], [0.5, 1, 3]]:
			b(p + Vector3(d[0], d[1], 0), Vector3(d[2], 1.4, 2), Color.WHITE)
	for i in NAMA.size():
		ruang(-1 if i < 5 else 1, -32 + (i % 5) * 16, i)

func air_mancur(p: Vector3, r: float):
	silinder(p + Vector3(0, 0.35, 0), r, 0.7, BATU, true)
	silinder(p + Vector3(0, 0.72, 0), r - 0.3, 0.1, AIR)
	silinder(p + Vector3(0, 1.3, 0), 0.35, 1.2, KREM)
	silinder(p + Vector3(0, 1.95, 0), r * 0.5, 0.25, BATU)
	silinder(p + Vector3(0, 2.12, 0), r * 0.4, 0.1, AIR)
	silinder(p + Vector3(0, 2.6, 0), 0.18, 1.0, AIR)

func spanduk(p: Vector3, ikon: String, tiang := true):
	if tiang:
		b(p + Vector3(0, 2.6, 0), Vector3(0.25, 5.2, 0.25), Color("27324d"), true)
	b(p + Vector3(0, 3.7, 0.2), Vector3(2, 2.8, 0.12), BIRU)
	b(p + Vector3(0, 5.2, 0.2), Vector3(2.3, 0.2, 0.25), Color("e8b33c"))
	if ikon == "buku":
		for x in [-0.38, 0.38]:
			b(p + Vector3(x, 3.8, 0.29), Vector3(0.7, 0.85, 0.08), Color.WHITE)
	else:
		for d in [Vector2(0, 0), Vector2(0, 0.6), Vector2(0.6, 0)]:
			b(p + Vector3(d.x - 0.15, 3.6 + d.y, 0.29), Vector3(0.8 if d == Vector2.ZERO else 0.4, 0.8 if d == Vector2.ZERO else 0.4, 0.08), Color.WHITE)

func lampu(p: Vector3):
	silinder(p + Vector3(0, 1.6, 0), 0.13, 3.2, Color("27324d"), true)
	b(p + Vector3(0, 3.4, 0), Vector3(0.55, 0.6, 0.55), Color("ffd66b"))
	b(p + Vector3(0, 3.8, 0), Vector3(0.75, 0.2, 0.75), Color("27324d"))

func bangku(p: Vector3):
	var tempat = titik_duduk(b(p + Vector3(0, 0.6, 0), Vector3(2.4, 0.2, 0.8), KAYU, true), 0.0)
	b(p + Vector3(0, 1.1, -0.35), Vector3(2.4, 0.5, 0.15), KAYU)
	for x in [-0.95, 0.95]:
		b(p + Vector3(x, 0.25, 0), Vector3(0.2, 0.5, 0.7), Color("27324d"))

	return tempat

func semak(p: Vector3):
	b(p + Vector3(0, 0.3, 0), Vector3(2.4, 0.6, 1.2), KREM, true)
	for x in [-0.7, 0, 0.7]:
		b(p + Vector3(x, 0.9 + (0.2 if x == 0 else 0.0), 0), Vector3(0.85, 0.7, 1), HIJAU)
		b(p + Vector3(x, 1.35 + (0.2 if x == 0 else 0.0), 0.3), Vector3(0.2, 0.2, 0.2), Color("ff9ec4"))

func pohon(p: Vector3):
	b(p + Vector3(0, 1.2, 0), Vector3(0.7, 2.4, 0.7), KAYU, true)
	for d in [[2.8, 3.0, 1.4], [3.4, 4.1, 1.0], [2.2, 5.0, 1.0]]:
		b(p + Vector3(0, d[1], 0), Vector3(d[0], d[2], d[0]), HIJAU.lightened((d[1] - 3) * 0.08))

const NAMA = ["Grand Library", "Reading Room", "Hidden Archive", "Puzzle Chamber", "Mathematics Workshop",
	"Science Laboratory", "Experiment Storage", "Water Experiment Room", "Delivery Warehouse", "Sorting Room"]
const WARNA = [Color("e3b273"), Color("f1dfc0"), Color("8a6a55"), Color("7a68b8"), Color("f1dfc0"),
	Color("dfe8f5"), Color("b9c9c4"), Color("bfe3ee"), Color("cfc3b6"), Color("e6cfa8")]
const BESI = Color("69707d")

# Ruangan terbuka. s = sisi (-1 kiri, 1 kanan), u = kedalaman 0..10, v = lebar -7..7.
func ruang(s: int, z: float, jenis: int):
	var q = func(u: float, y: float, v: float) -> Vector3:
		return Vector3(s * (22 + u), y, z + v)
	var c: Color = WARNA[jenis]
	b(q.call(5, 0.02, 0), Vector3(10, 0.06, 14), c.darkened(0.2))
	b(q.call(10, 2.8, 0), Vector3(0.5, 5.6, 14), c, true)
	for v in [-7, 7]:
		b(q.call(5, 2.8, v), Vector3(10, 5.6, 0.4), c.darkened(0.08), true)
		b(q.call(0, 3, v), Vector3(0.6, 6, 0.8), BATU)
	b(q.call(0, 6.2, 0), Vector3(0.7, 0.5, 14.8), BIRU)
	w.papan(NAMA[jenis], q.call(0, 7.1, 0), Color.WHITE, 56)
	match jenis:
		0:
			for v in [-5, -2.5, 2.5, 5]:
				rak(q.call(9.3, 0, v), s)
			air_mancur(q.call(5, 0, 0), 1.6)
			buku_interaktif(q.call(5, 3.4, 0))
		1:
			rak(q.call(9.3, 0, -5), s)
			rak(q.call(9.3, 0, 5), s)
			for v in [-3.5, 3.5]:
				meja(q.call(5, 0, v), KAYU)
				buku_interaktif(q.call(5, 1.2, v))
				kursi(q.call(3.2, 0, v), s)
				kursi(q.call(6.8, 0, v), -s)
		2:
			# dinding rahasia: hanya ada celah sempit di tengah
			for v in [-4.4, 4.4]:
				rak(q.call(0.6, 0, v), s)
				b(q.call(0.6, 2.1, v * 1.34), Vector3(0.9, 4.2, 2.6), KAYU.darkened(0.3), true)
			lemari_terkunci(q.call(9.2, 0, 0), s)
			for d in [[3, -2], [5, 3], [7, -4], [6, 1], [4, -5]]:
				var h = b(q.call(d[0], 0.15, d[1]), Vector3(0.7, 0.04, 0.9), Color("fff3c4"))
				h.rotation.y = d[1]
		3:
			for v in [-1.8, 1.8]:
				b(q.call(9.4, 1.8, v), Vector3(0.9, 3.6, 0.9), UNGU, true)
			b(q.call(9.4, 4, 0), Vector3(1, 0.9, 4.5), UNGU.lightened(0.2))
			b(q.call(9.7, 1.8, 0), Vector3(0.1, 3.6, 2.7), Color("c58bff"))
			for i in 9:
				b(q.call(3.5 + (i / 3) * 1.3, 0.12, -1.3 + (i % 3) * 1.3), Vector3(1.15, 0.12, 1.15), BUKU[(i * 3) % 4])
			for v in [-5, 5]:
				spanduk(q.call(8.5, 0, v), "puzzle", false)
				lemari_terkunci(q.call(4, 0, v), s)
		4:
			papan_angka(q.call(9.6, 3, 0), s)
			rak(q.call(9.3, 0, -5.2), s)
			rak(q.call(9.3, 0, 5.2), s)
			for v in [-3, 3]:
				meja(q.call(4.5, 0, v), Color.WHITE)
				kursi(q.call(2.7, 0, v), s)
				for d in [-0.6, 0.6]:
					b(q.call(4.5, 1.4, v + d), Vector3(0.5, 0.5, 0.5), BUKU[int(d > 0) + 1])
		5:
			papan_tulis(q.call(9.6, 3, 0), s)
			atom(q.call(9.3, 3, 0))
			mesin(q.call(8.5, 0, -5), s)
			mesin(q.call(8.5, 0, 5), s)
			for v in [-2.8, 2.8]:
				meja(q.call(4.5, 0, v), Color.WHITE)
				tabung_reaksi(q.call(4.5, 1.2, v - 0.5))
				mikroskop(q.call(4.5, 1.2, v + 0.8), s)
		6:
			for v in [-4.8, 0, 4.8]:
				for y in [0.9, 2.3, 3.7]:
					b(q.call(9, y, v), Vector3(1.4, 0.15, 3.8), BESI, y < 1)
					for i in 4:
						silinder(q.call(9, y + 0.55, v - 1.35 + i * 0.9), 0.3, 0.9, [AIR, Color("7be08a"), Color("ff8fb0"), Color("ffd66b")][i])
			lemari_terkunci(q.call(4, 0, -5.5), s)
			kotak_paket(q.call(4, 0, 5))
		7:
			# penyaringan: tangki keruh -> saringan kerikil, pasir, arang -> tangki bersih
			for d in [[-4.5, Color("a98a5c")], [4.5, AIR]]:
				silinder(q.call(8, 1.6, d[0]), 1.4, 3.2, d[1], true)
			for i in 3:
				silinder(q.call(8, 0.8 + i * 0.9, 0), 1.0, 0.8, [Color("333a45"), PASIR_SARING, BATU][i], i == 0)
			pipa(q.call(8, 3.4, -4.5), q.call(8, 3.4, 0))
			pipa(q.call(8, 0.5, 0), q.call(8, 0.5, 4.5))
			meja(q.call(3.5, 0, 0), Color.WHITE)
			tabung_reaksi(q.call(3.5, 1.2, 0))
		8:
			for i in 8:
				b(q.call(9.7, 0.35 + i * 0.45, 0), Vector3(0.2, 0.4, 4.5), BESI)
			for d in [[8, 0, -5.5], [8, 0, -4], [8, 1.2, -5], [4, 0, 5], [5.5, 0, 5], [8.5, 0, 5]]:
				kotak_paket(q.call(d[0], d[1], d[2]))
			konveyor(q.call(5, 0, -3))
			keranjang(q.call(2, 0, 3))
		9:
			for i in 3:
				var v: float = -4.5 + i * 4.5
				keranjang(q.call(8, 0, v), BUKU[i])
				angka(q.call(9.6, 3, v), i + 1, s)
				konveyor(q.call(5, 0, v))
			for i in 3:
				kotak_paket(q.call(1.8, 0, -4.5 + i * 4.5))

const PASIR_SARING = Color("f3e2b8")

# ---------- Aset tambahan ----------
# arah: putaran Y; sumbu +Z penanda = arah hadap orang yang duduk
func titik_duduk(alas: Node3D, arah: float):
	var m := Marker3D.new()
	m.position.y = -0.6   # setinggi lantai
	m.rotation.y = arah
	m.add_to_group("kursi")
	alas.add_child(m)
	return m

func kursi(p: Vector3, s: int):
	titik_duduk(b(p + Vector3(0, 0.6, 0), Vector3(0.9, 0.2, 0.9), BIRU, true), s * PI / 2)
	b(p + Vector3(-s * 0.4, 1.15, 0), Vector3(0.12, 0.9, 0.9), BIRU)
	for x in [-0.35, 0.35]:
		for z in [-0.35, 0.35]:
			b(p + Vector3(x, 0.25, z), Vector3(0.14, 0.5, 0.14), KAYU)

func buku_interaktif(p: Vector3):
	b(p + Vector3(0, 0.05, 0), Vector3(1.1, 0.1, 1.7), BIRU)
	buku_terbuka(p + Vector3(0, 0.22, 0))
	for i in 5:
		b(p + Vector3(0, 0.6 + (i % 3) * 0.25, -0.6 + i * 0.3), Vector3(0.12, 0.12, 0.12), Color("ffe27a"))

func lemari_terkunci(p: Vector3, s: int):
	b(p + Vector3(0, 1.6, 0), Vector3(1.2, 3.2, 2.4), KAYU.darkened(0.2), true)
	b(p + Vector3(-s * 0.62, 1.6, 0), Vector3(0.06, 2.9, 0.08), KAYU.darkened(0.55))
	b(p + Vector3(-s * 0.68, 1.5, 0), Vector3(0.15, 0.45, 0.55), Color("ffc83d"))
	for z in [-0.18, 0.18]:
		b(p + Vector3(-s * 0.68, 1.85, z), Vector3(0.1, 0.3, 0.1), BESI)
	b(p + Vector3(-s * 0.68, 2.0, 0), Vector3(0.1, 0.1, 0.46), BESI)

func kotak_paket(p: Vector3):
	b(p + Vector3(0, 0.6, 0), Vector3(1.2, 1.2, 1.2), KARDUS, true)
	b(p + Vector3(0, 1.21, 0), Vector3(1.22, 0.02, 0.25), Color("f1dfc0"))

func keranjang(p: Vector3, c := Color("c98a4b")):
	b(p + Vector3(0, 0.15, 0), Vector3(1.8, 0.2, 1.8), c, true)
	for d in [-0.85, 0.85]:
		b(p + Vector3(d, 0.65, 0), Vector3(0.15, 0.9, 1.8), c, true)
		b(p + Vector3(0, 0.65, d), Vector3(1.8, 0.9, 0.15), c, true)

# Angka gaya tujuh segmen (bisa ikut diekspor ke .glb)
func angka(p: Vector3, n: int, s: int):
	var pola = ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abfgcd"][n]
	var seg = {"a": [0.0, 0.7, 0.8, 0.16], "g": [0.0, 0.0, 0.8, 0.16], "d": [0.0, -0.7, 0.8, 0.16],
		"f": [-0.4, 0.35, 0.16, 0.7], "b": [0.4, 0.35, 0.16, 0.7], "e": [-0.4, -0.35, 0.16, 0.7], "c": [0.4, -0.35, 0.16, 0.7]}
	for k in pola:
		var d: Array = seg[k]
		b(p + Vector3(0, d[1], s * d[0]), Vector3(0.14, d[3], d[2]), Color.WHITE)

func papan_angka(p: Vector3, s: int):
	b(p + Vector3(s * 0.1, 0, 0), Vector3(0.1, 2.6, 6), Color("1f6b4a"))
	for i in 4:
		angka(p + Vector3(0, 0, s * (-2.1 + i * 1.4)), i + 1, s)

func tabung_reaksi(p: Vector3):
	b(p + Vector3(0, 0.12, 0), Vector3(0.4, 0.2, 1.3), KAYU)
	for i in 4:
		silinder(p + Vector3(0, 0.55, -0.45 + i * 0.3), 0.1, 0.75, BUKU[i])

func mikroskop(p: Vector3, s: int):
	b(p + Vector3(0, 0.1, 0), Vector3(0.7, 0.2, 0.55), Color("27324d"))
	b(p + Vector3(s * 0.22, 0.6, 0), Vector3(0.18, 0.9, 0.2), Color("27324d"))
	b(p + Vector3(-s * 0.05, 0.45, 0), Vector3(0.45, 0.08, 0.45), BESI)
	var t = b(p + Vector3(0, 0.95, 0), Vector3(0.22, 0.7, 0.22), Color.WHITE)
	t.rotation.z = -s * 0.45

func pipa(a: Vector3, z: Vector3):
	var tengah := (a + z) / 2
	var m = b(tengah, Vector3(0.35, 0.35, a.distance_to(z)), BESI)
	for p in [a, tengah, z]:
		b(p, Vector3(0.55, 0.55, 0.3), BIRU)

func mesin(p: Vector3, s: int):
	b(p + Vector3(0, 1.1, 0), Vector3(1.8, 2.2, 2), Color("dfe8f5"), true)
	b(p + Vector3(-s * 0.93, 1.5, -0.35), Vector3(0.08, 0.8, 0.9), Color("27324d"))
	for i in 3:
		b(p + Vector3(-s * 0.95, 0.6, -0.5 + i * 0.5), Vector3(0.12, 0.25, 0.25), BUKU[i])
	silinder(p + Vector3(0, 2.8, 0), 0.6, 1.2, AIR)
	silinder(p + Vector3(0, 3.55, 0), 0.7, 0.3, BESI)

func konveyor(p: Vector3):
	b(p + Vector3(0, 0.6, 0), Vector3(3.6, 0.4, 1.4), Color("363d4d"), true)
	for x in [-1.5, 1.5]:
		b(p + Vector3(x, 0.2, 0), Vector3(0.3, 0.4, 1.2), BESI)
	b(p + Vector3(0.4, 1.2, 0), Vector3(0.8, 0.8, 0.9), KARDUS)

func rak(p: Vector3, s: int):
	b(p + Vector3(0, 2.1, 0), Vector3(0.9, 4.2, 2.2), KAYU, true)
	for i in 4:
		for j in 5:
			b(p + Vector3(-s * 0.48, 0.65 + i * 0.95, -0.8 + j * 0.4), Vector3(0.1, 0.65, 0.3), BUKU[(i + j) % 4])

func meja(p: Vector3, c: Color):
	b(p + Vector3(0, 1.05, 0), Vector3(2.2, 0.25, 2.8), c, true)
	for x in [-0.8, 0.8]:
		for z in [-1.1, 1.1]:
			b(p + Vector3(x, 0.5, z), Vector3(0.25, 1, 0.25), c.darkened(0.3))

func papan_tulis(p: Vector3, s: int):
	b(p, Vector3(0.15, 2.8, 5), KAYU)
	b(p + Vector3(-s * 0.1, 0, 0), Vector3(0.1, 2.4, 4.6), Color("1f6b4a"))

func buku_terbuka(p: Vector3):
	for z in [-0.34, 0.34]:
		var h = b(p + Vector3(0, 0, z), Vector3(0.8, 0.12, 0.65), Color.WHITE)
		h.rotation.x = -0.25 if z > 0 else 0.25

func atom(p: Vector3):
	for i in 3:
		var m = b(p, Vector3.ONE, AIR)
		var t = TorusMesh.new()
		t.inner_radius = 0.85
		t.outer_radius = 0.95
		m.mesh = t
		m.scale = Vector3(1, 1, 0.45)
		m.rotation = Vector3(0, 0, PI / 2)
		m.rotate_x(i * PI / 3)
	silinder(p, 0.2, 0.3, Color.WHITE)
