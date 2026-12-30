extends Node3D
# Bangunan tambahan bertema desa (Kindness) dan kota masa depan (Innovation).
const Warga = preload("res://scripts/inti/model_warga.gd")
# [jenis, x, z, nama, warna]
const DESA = [
	["sekolah", -38, 58, "SD Desa Kebaikan", "f3ead2"],
	["gerobak", -26, -30, "Bakso Pak Budi", "c8432f"],
	["gerobak", 42, -46, "Es Cendol Bu Sari", "3f9a63"],
	["gerobak", 14, 62, "Sate Cak Man", "d98b2b"],
	["rumah", -18, 66, "Warung Bu Tini", "f4d9a6"],
	["rumah", 78, -2, "Posyandu", "cfe3f2"],
	["pos", 82, -18, "Pos Ronda", "a8703f"],
	["rumah", 42, -62, "Perpustakaan Desa", "e4efc4"]]
const KOTA = [
	["sekolah", -16, 68, "Sekolah Pintar", "eef4f8"],
	["resto", 20, 64, "Resto Orbit", "ff9a4d"],
	["kubah", -12, 86, "Kafe Kubah", "52d6c2"],
	["menara", 20, 86, "Perpustakaan Digital", "5a9bf0"],
	["gedung", -64, 64, "Klinik Sehat", "ff7390"],
	["kubah", -36, 88, "Lab Robot", "a982f0"]]

var w

func _ready():
	var kota: bool = w.lokasi == 4
	var daftar: Array = KOTA if kota else DESA
	for i in daftar.size():
		var d: Array = daftar[i]
		var g := Node3D.new()
		g.position = Vector3(d[1], w.dunia.jelajah.tinggi(Vector2(d[1], d[2])) if kota else 0.0, d[2])
		# pintu menghadap pusat map (kelipatan 90 derajat)
		g.rotation.y = snappedf(atan2(-d[1], -d[2]), PI / 2)
		if d[0] == "sekolah": g.rotation.y = PI
		add_child(g)
		call(d[0], g, d[3], d[4])
		var n := Node3D.new()
		n.position = Vector3(2.5, 0.05, 6.5 if d[0] != "sekolah" else 9.0)
		g.add_child(n)
		Warga.pasang_aset(n, Warga.MODEL[i % Warga.MODEL.size()], 1.0)

func k(g: Node3D, p: Vector3, s: Vector3, c: String) -> Node3D:
	return w.balok(p, s, Color(c), false, g)

func bentuk(g: Node3D, mesh: Mesh, p: Vector3, c: String, nyala := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var b := StandardMaterial3D.new()
	b.albedo_color = Color(c)
	if nyala > 0.0:
		b.emission_enabled = true
		b.emission = Color(c)
		b.emission_energy_multiplier = nyala
	m.material_override = b
	m.position = p
	g.add_child(m)
	return m

func atap(g: Node3D, p: Vector3, s: Vector3, c: String):
	var pr := PrismMesh.new()
	pr.size = s
	bentuk(g, pr, p, c)

func tabung(g: Node3D, p: Vector3, r: float, t: float, c: String, nyala := 0.0):
	var s := CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = t
	bentuk(g, s, p, c, nyala)

func papan(g: Node3D, teks: String, p: Vector3):
	var l := Label3D.new()
	l.text = teks
	l.position = p
	l.font_size = 80
	l.outline_size = 20
	g.add_child(l)

func muka(g: Node3D, lebar: float, depan: float, kolom: int):
	k(g, Vector3(0, 1.2, depan), Vector3(1.6, 2.4, 0.15), "6b4a32")
	for i in kolom:
		var x := -lebar / 2 + (i + 0.5) * lebar / kolom
		if absf(x) < 1.6: continue
		k(g, Vector3(x, 1.9, depan), Vector3(1.6, 1.4, 0.12), "4f7f9a")
		k(g, Vector3(x, 1.9, depan + 0.08), Vector3(0.1, 1.4, 0.05), "ffffff")

func sekolah(g: Node3D, nama: String, warna: String):
	var kota: bool = w.lokasi == 4
	var tingkat := 2 if kota else 1
	k(g, Vector3(0, 2 * tingkat, -2), Vector3(18, 4 * tingkat, 8), warna)
	muka(g, 18, 2.05, 7)
	if kota:
		for i in 7: k(g, Vector3(-7.7 + i * 2.57, 6, 2.05), Vector3(1.8, 1.8, 0.12), "3d8fc4")
		k(g, Vector3(0, 8.2, -2), Vector3(19, 0.4, 9), "41b8e0")
		for i in 4: k(g, Vector3(-6 + i * 4, 8.8, -2), Vector3(3, 0.12, 4), "26406b").rotation.x = 0.3
	else:
		atap(g, Vector3(0, 5.6, -2), Vector3(20, 3.2, 11), "a8452f")
		for x in [-8, -4, 4, 8]: tabung(g, Vector3(x, 1.6, 3.4), 0.18, 3.2, "8a5a34")
		k(g, Vector3(0, 3.35, 3.0), Vector3(19, 0.2, 2.4), "a8452f")
	# tiang bendera merah putih
	tabung(g, Vector3(-7, 3, 7), 0.1, 6.0, "d8d8d8")
	k(g, Vector3(-6.1, 5.7, 7), Vector3(1.7, 0.55, 0.05), "d62f2f")
	k(g, Vector3(-6.1, 5.15, 7), Vector3(1.7, 0.55, 0.05), "ffffff")
	papan(g, nama, Vector3(0, 3.7 if kota else 4.6, 4.4))

func rumah(g: Node3D, nama: String, warna: String):
	k(g, Vector3(0, 1.7, -1), Vector3(8, 3.4, 5), warna)
	muka(g, 8, 1.55, 3)
	atap(g, Vector3(0, 4.6, -1), Vector3(9.5, 2.4, 7), "9c4a32")
	k(g, Vector3(0, 3.0, 2.4), Vector3(8.6, 0.15, 2), "8f6b3a")
	for x in [-4, 4]: tabung(g, Vector3(x, 1.5, 3.2), 0.12, 3.0, "c2a356")
	papan(g, nama, Vector3(0, 3.7, 3.5))

func gerobak(g: Node3D, nama: String, warna: String):
	k(g, Vector3(0, 0.9, 0), Vector3(3.0, 1.1, 1.3), warna)
	k(g, Vector3(0, 1.75, 0), Vector3(2.8, 0.6, 1.1), "bfe4ea")
	for x in [-1.1, 1.1]:
		tabung(g, Vector3(x, 0.45, 0.75), 0.45, 0.15, "3a2a1e")
		g.get_child(g.get_child_count() - 1).rotation.x = PI / 2
	for x in [-1.45, 1.45]: tabung(g, Vector3(x, 2.1, 0), 0.06, 1.5, "8a5a34")
	atap(g, Vector3(0, 3.2, 0), Vector3(3.8, 0.8, 2.2), warna)
	tabung(g, Vector3(0.9, 2.25, 0), 0.3, 0.4, "c9ced4")
	for x in [-2.6, 2.6]:
		k(g, Vector3(x, 0.75, 2.6), Vector3(1.6, 0.15, 1.0), "a8703f")
		tabung(g, Vector3(x, 0.38, 2.6), 0.12, 0.75, "8a5a34")
		for z in [1.7, 3.5]: tabung(g, Vector3(x, 0.3, z), 0.3, 0.6, "3f6fa8")
	papan(g, nama, Vector3(0, 4.0, 0.6))

func pos(g: Node3D, nama: String, warna: String):
	k(g, Vector3(0, 0.8, 0), Vector3(4.5, 0.3, 3.5), warna)
	for x in [-2, 2]:
		for z in [-1.5, 1.5]: tabung(g, Vector3(x, 1.7, z), 0.14, 3.4, "c2a356")
	atap(g, Vector3(0, 4.0, 0), Vector3(6, 1.4, 4.8), "7a5a34")
	tabung(g, Vector3(1.8, 2.3, 1.6), 0.18, 1.2, "a8703f")     # kentongan
	papan(g, nama, Vector3(0, 3.1, 2.0))

func resto(g: Node3D, nama: String, warna: String):
	k(g, Vector3(0, 2, -2), Vector3(10, 4, 6), "eef4f8")
	muka(g, 10, 1.05, 4)
	k(g, Vector3(0, 4.2, -2), Vector3(11, 0.4, 7), warna)
	tabung(g, Vector3(0, 6.0, -2), 0.4, 3.2, "d6e4ee")
	tabung(g, Vector3(0, 7.8, -2), 3.4, 0.6, warna, 0.4)
	for x in [-3.5, 0, 3.5]:
		tabung(g, Vector3(x, 0.8, 3.6), 0.8, 0.12, "f4f8fb")
		tabung(g, Vector3(x, 0.4, 3.6), 0.1, 0.8, "8fa9bb")
		tabung(g, Vector3(x, 2.4, 3.6), 1.2, 0.15, warna)
		tabung(g, Vector3(x, 1.6, 3.6), 0.06, 1.6, "8fa9bb")
	papan(g, nama, Vector3(0, 3.5, 1.4))

func kubah(g: Node3D, nama: String, warna: String):
	tabung(g, Vector3(0, 1.5, -1), 5.0, 3.0, "eef4f8")
	var s := SphereMesh.new()
	s.radius = 5.0
	s.height = 5.0
	s.is_hemisphere = true
	bentuk(g, s, Vector3(0, 3.0, -1), warna, 0.15)
	tabung(g, Vector3(0, 3.05, -1), 5.2, 0.3, "41e6f5", 1.0)
	k(g, Vector3(0, 1.3, 4.0), Vector3(2.8, 2.6, 0.8), "eef4f8")
	k(g, Vector3(0, 1.1, 4.45), Vector3(1.6, 2.2, 0.1), "26406b")
	papan(g, nama, Vector3(0, 3.8, 4.6))

func gedung(g: Node3D, nama: String, warna: String):
	k(g, Vector3(0, 3, -1), Vector3(9, 6, 6), "f4f8fb")
	muka(g, 9, 2.05, 3)
	for x in [-3, 0, 3]: k(g, Vector3(x, 4.4, 2.05), Vector3(2, 1.4, 0.12), "3d8fc4")
	k(g, Vector3(0, 6.2, -1), Vector3(9.6, 0.4, 6.6), warna)
	k(g, Vector3(0, 7.6, 0), Vector3(2.2, 0.7, 0.4), warna)
	k(g, Vector3(0, 7.6, 0), Vector3(0.7, 2.2, 0.4), warna)
	papan(g, nama, Vector3(0, 3.0, 2.4))

func menara(g: Node3D, nama: String, warna: String):
	tabung(g, Vector3(0, 4.5, -1), 4.0, 9.0, "eef4f8")
	for y in [2.6, 5.0, 7.4]: tabung(g, Vector3(0, y, -1), 4.1, 0.9, warna, 0.3)
	tabung(g, Vector3(0, 9.3, -1), 4.6, 0.5, warna)
	k(g, Vector3(0, 1.2, 3.1), Vector3(2.4, 2.4, 0.5), "26406b")
	papan(g, nama, Vector3(0, 3.6, 3.7))
