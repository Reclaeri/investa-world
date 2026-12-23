extends "res://scripts/knowledge/pulau_ilmu.gd"
# Pulau petualangan 200 x 200: kota, kafe, tebing, kolam, pelabuhan, mercusuar.

const ATAP = Color("5b93d6")
const PASIR = Color("f3e2b8")
const RUMPUT = Color("8fcb62")
const KERIKIL = Color("bcc0d0")

func pulau():
	b(Vector3(0, -2.2, 0), Vector3(600, 1, 600), Color("5cc8e0"))
	b(Vector3(0, -1.0, 0), Vector3(200, 1.8, 200), PASIR, true)
	b(Vector3(0, -0.55, 0), Vector3(176, 1, 176), RUMPUT, true)
	# jalan utama dan plaza
	for d in [[0, -50, 120, 10], [0, 45, 120, 8], [-44, 0, 8, 100], [44, 0, 8, 100], [0, 62, 8, 40], [60, 0, 36, 36]]:
		b(Vector3(d[0], -0.02, d[1]), Vector3(d[2], 0.06, d[3]), KERIKIL)
	# deretan kota di utara
	var x := -52.0
	for d in [[12, 8], [10, 11], [14, 9], [12, 7], [10, 12], [14, 8], [12, 10]]:
		rumah(Vector3(x, 0, -64), d[0], d[1], 10)
		x += 17.5
	menara(Vector3(0, 0, -80))
	# alun-alun kafe di timur
	air_mancur(Vector3(60, 0, 0), 4)
	rumah(Vector3(72, 0, -24), 16, 9, 11)
	rumah(Vector3(72, 0, 24), 16, 7, 11)
	for p in [Vector3(52, 0, -10), Vector3(52, 0, 10), Vector3(70, 0, -8), Vector3(70, 0, 8)]:
		payung(p)
	for p in [Vector3(48, 0, -16), Vector3(48, 0, 16), Vector3(74, 0, 0)]:
		palem(p)
	# tebing bertingkat di barat (bisa dipanjat dengan lompat)
	for i in 8:
		var lebar := 30.0 - i * 3
		b(Vector3(-86 + lebar / 2, 0.7 + i * 1.4, -10), Vector3(lebar, 1.4, 56 - i * 5), Color("d98d5f") if i % 2 else Color("e8ab72"), true)
		b(Vector3(-86 + lebar / 2, 1.42 + i * 1.4, -10), Vector3(lebar, 0.06, 56 - i * 5), RUMPUT)
	pohon(Vector3(-82, 11.2, -10))
	# kolam dan rumah kecil
	b(Vector3(-62, 0.02, 34), Vector3(16, 0.1, 12), AIR)
	for i in 10:
		b(Vector3(-70 + i * 1.8, 0.25, 27.5), Vector3(1.4, 0.5, 1), BATU, true)
		b(Vector3(-70 + i * 1.8, 0.25, 40.5), Vector3(1.4, 0.5, 1), BATU, true)
	rumah(Vector3(-62, 0, 56), 12, 6, 9)
	rumah(Vector3(-30, 0, 66), 10, 7, 9)
	rumah(Vector3(30, 0, 66), 10, 6, 9)
	# pasar
	for i in 5:
		kios(Vector3(14 + i * 6.5, 0, 54), Color("e8665a") if i % 2 else ATAP)
	# dermaga, perahu, mercusuar
	b(Vector3(0, 0.0, 108), Vector3(6, 0.4, 34), KAYU, true)
	for z in [98, 110, 120]:
		for s in [-3, 3]:
			silinder(Vector3(s, -0.6, z), 0.3, 2.4, KAYU)
	b(Vector3(8, -1.2, 114), Vector3(4, 1, 9), Color("a0522d"))
	b(Vector3(8, 2, 114), Vector3(0.25, 6, 0.25), KAYU)
	b(Vector3(8, 3, 115.5), Vector3(0.1, 3.5, 3), Color.WHITE)
	mercusuar(Vector3(78, 0, 78))
	# alam
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 40:
		var sisi := -1 if i % 2 else 1
		pohon(Vector3(sisi * r.randf_range(34, 39), 0, r.randf_range(-40, 38)))
		palem(Vector3(r.randf_range(-92, 92), -0.1, sisi * r.randf_range(90, 95))) if i < 24 else semak(Vector3(r.randf_range(-35, 35), 0, -40))
	# pagar tak terlihat agar pemain tidak jatuh ke laut
	for d in [[0, -100, 200, 1], [-100, 0, 1, 200], [100, 0, 1, 200], [-52, 100, 96, 1], [52, 100, 96, 1], [-3.5, 112, 1, 26], [3.5, 112, 1, 26], [0, 125, 8, 1]]:
		var pagar = b(Vector3(d[0], 5, d[1]), Vector3(d[2], 12, d[3]), Color.WHITE, true)
		pagar.layers = 0
		pagar.set_meta("pagar", true)

func atap(p: Vector3, s: Vector3, c: Color):
	var m = b(p, Vector3.ONE, c)
	var prisma = PrismMesh.new()
	prisma.size = s
	m.mesh = prisma

func rumah(p: Vector3, l: float, t: float, d: float):
	b(p + Vector3(0, t / 2, 0), Vector3(l, t, d), KREM, true)
	b(p + Vector3(0, 0.6, 0), Vector3(l + 0.4, 1.2, d + 0.4), BATU)
	atap(p + Vector3(0, t + 2.2, 0), Vector3(d + 2, 4.4, l + 1.5), ATAP)
	get_child_terakhir().rotation.y = PI / 2
	for z in [d / 2 + 0.1, -d / 2 - 0.1]:
		for i in [-1, 1]:
			for y in range(3, int(t), 3):
				b(p + Vector3(i * l * 0.3, y, z), Vector3(1.8, 1.8, 0.15), Color.WHITE)
				b(p + Vector3(i * l * 0.3, y, z * 1.02), Vector3(1.4, 1.4, 0.15), Color("5fa8e8"))
		b(p + Vector3(0, 1.6, z), Vector3(2, 3.2, 0.2), KAYU)
		b(p + Vector3(0, 3.6, z * 1.12), Vector3(3.4, 0.3, 1.4), ATAP.lightened(0.35))
	b(p + Vector3(l * 0.3, t + 3.6, 0), Vector3(1, 2.4, 1), BATU)

func get_child_terakhir() -> Node3D:
	return w.get_child(w.get_child_count() - 1)

func menara(p: Vector3):
	b(p + Vector3(0, 10, 0), Vector3(9, 20, 9), KREM, true)
	silinder(p + Vector3(0, 21, 0), 5.5, 2, BATU)
	var kubah = b(p + Vector3(0, 22, 0), Vector3.ONE, Color("4fb5a0"))
	var bola = SphereMesh.new()
	bola.radius = 5
	bola.height = 6
	bola.is_hemisphere = true
	kubah.mesh = bola
	b(p + Vector3(0, 15, 4.6), Vector3(3, 3, 0.2), Color.WHITE)
	b(p + Vector3(0, 15.5, 4.75), Vector3(0.25, 1.2, 0.1), Color("27324d"))
	b(p + Vector3(0.45, 15, 4.75), Vector3(1.1, 0.25, 0.1), Color("27324d"))

func payung(p: Vector3):
	silinder(p + Vector3(0, 0.9, 0), 1.3, 0.15, Color.WHITE, true)
	silinder(p + Vector3(0, 1.6, 0), 0.08, 3.2, KAYU)
	silinder(p + Vector3(0, 3.2, 0), 2.2, 0.15, Color.WHITE)
	silinder(p + Vector3(0, 3.45, 0), 1.3, 0.35, ATAP)
	for x in [-2, 2]:
		b(p + Vector3(x, 0.35, 0), Vector3(0.8, 0.7, 0.8), KAYU, true)

func palem(p: Vector3):
	for i in 6:
		b(p + Vector3(i * 0.12, 0.5 + i * 0.9, 0), Vector3(0.6 - i * 0.04, 0.95, 0.6 - i * 0.04), KAYU, i == 0)
	for i in 6:
		var daun = b(p + Vector3(0.6, 5.6, 0), Vector3(3.2, 0.15, 0.9), HIJAU)
		daun.rotation = Vector3(0, i * TAU / 6, -0.35)
		daun.position += daun.basis.x * 1.4

func kios(p: Vector3, c: Color):
	b(p + Vector3(0, 0.7, 0), Vector3(4, 1.4, 2), KAYU, true)
	for x in [-1.8, 1.8]:
		b(p + Vector3(x, 2, -0.8), Vector3(0.25, 4, 0.25), KAYU)
	atap(p + Vector3(0, 4.3, 0), Vector3(5, 1.2, 3.4), c)
	for i in 4:
		b(p + Vector3(-1.2 + i * 0.8, 1.65, 0), Vector3(0.5, 0.5, 0.5), BUKU[i])

func mercusuar(p: Vector3):
	for i in 6:
		silinder(p + Vector3(0, 2 + i * 4, 0), 4.0 - i * 0.35, 4, Color("e8665a") if i % 2 else Color.WHITE, true)
	silinder(p + Vector3(0, 25.5, 0), 1.6, 3, Color("ffe27a"))
	silinder(p + Vector3(0, 27.5, 0), 2.4, 1, ATAP)
