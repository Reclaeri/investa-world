extends RefCounted
# Wilayah luar Kindness Village: sawah, perkebunan, dan peternakan.
const KAYU = Color("8a5a34")
var w
var r := RandomNumberGenerator.new()

func _init(dunia):
	w = dunia
	r.seed = 21

func b(p: Vector3, s: Vector3, c: Color, padat := false) -> Node3D:
	return w.balok(p, s, c, padat)

func atap(p: Vector3, s: Vector3, c: Color):
	var m = b(p, Vector3.ONE, c)
	m.mesh = PrismMesh.new()
	m.mesh.size = s

func bangun():
	var awal: int = w.get_child_count()
	sawah()
	kebun()
	peternakan()
	preload("res://scripts/inti/optimasi.gd").gabung(w, awal)
	for d in [["Sawah & Ladang", Vector3(130, 12, 32)], ["Perkebunan Buah", Vector3(10, 12, 142)], ["Peternakan", Vector3(-145, 12, 0)]]:
		w.papan(d[0], d[1], Color("ffd98a"), 110)
	# papan petunjuk arah di desa
	for d in [["Sawah →", Vector3(44, 4, 20)], ["Kebun ↓", Vector3(3, 4, 62)], ["← Peternakan", Vector3(-40, 4, 10)]]:
		w.papan(d[0], d[1], Color.WHITE, 48)

func lumbung(p: Vector3, warna: Color):
	b(p + Vector3(0, 3, 0), Vector3(12, 6, 9), warna, true)
	atap(p + Vector3(0, 7.5, 0), Vector3(14, 3, 10), Color("7a3b2a"))
	b(p + Vector3(0, 2, 4.55), Vector3(4, 4, 0.15), Color("fff1d0"))

	for sisi in [-1,1]:
		b(p+Vector3(sisi,2,4.7),Vector3(1.85,3.86,0.12),Color("98472d"))
		b(p+Vector3(sisi,2,4.8),Vector3(0.17,4.16,0.1),Color("ffecbf")).rotation.z = -sisi*0.44
		for i in 3:
			b(p+Vector3(sisi*(3+i),3,4.56),Vector3(0.18,5.9,0.15),Color("fcd598"))
	b(p+Vector3(0,5,4.6),Vector3(4.6,0.22,0.32),Color("fff0ce"))

# Satu MultiMesh per jenis untuk semua petak.
func tanam(data: Array, bulat: bool):
	var m = MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	var bentuk = SphereMesh.new()
	bentuk.radial_segments = 7
	bentuk.rings = 3
	m.mesh = bentuk if bulat else BoxMesh.new()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	m.mesh.material = mat
	m.instance_count = data.size()
	for i in data.size():
		m.set_instance_transform(i,data[i][0])
		m.set_instance_color(i,data[i][1])
	var objek = MultiMeshInstance3D.new()
	objek.multimesh = m
	w.add_child(objek)
	return objek

# Bedengan di timur petak penyiraman. Semua daun dan buah berbagi satu MultiMesh.
func bedengan():
	var tanaman = []
	for i in 8:
		var z = 50.0+i*2.35
		b(Vector3(180.5,0.02,z),Vector3(13.4,0.12,1.46),Color("925833"))
		for sisi in [-1,1]:
			b(Vector3(180.5,0.06,z+sisi*0.73),Vector3(13.5,0.13,0.095),Color("b98149"))
		for j in 8:
			var labu = i%2==0
			var p = Vector3(175.0+j*1.57,0.08,z+sin(i*7+j)*0.095)
			var skala = 0.9+0.1*cos(i+j*5)
			for k in 8:
				var a = k*TAU/8.0+j*0.87
				var putar = Basis(Vector3.UP,a)
				var arah = putar.x
				var daun = putar*Basis(Vector3.BACK,0.34+0.15*(k%2))
				var bentuk = daun*Basis.from_scale(Vector3(0.68,0.088,0.37)*skala)
				tanaman.append([Transform3D(bentuk,p+(arah*0.38+Vector3.UP*0.19)*skala),Color("44873c") if k%2 else Color("65aa44")])
				if labu:
					var ruas = putar*Basis.from_scale(Vector3(0.39,0.27,0.32)*skala)
					tanaman.append([Transform3D(ruas,p+(arah*0.225+Vector3.UP*0.31)*skala),Color("ff9624") if k%2 else Color("eb781c")])
				else:
					var lipat = putar*Basis(Vector3.BACK,1.15)*Basis.from_scale(Vector3(0.56,0.165,0.36)*skala)
					tanaman.append([Transform3D(lipat,p+(arah*0.292+Vector3.UP*0.36)*skala),Color("85bd40") if k%2 else Color("a9d95d")])
			if labu:
				var batang = Basis(Vector3.BACK,0.25)*Basis.from_scale(Vector3(0.13,0.19,0.14)*skala)
				tanaman.append([Transform3D(batang,p+Vector3.UP*0.6*skala),Color("577438")])
			else:
				tanaman.append([Transform3D(Basis.from_scale(Vector3(0.62,0.27,0.62)*skala),p+Vector3.UP*0.42*skala),Color("c3df71")])
	var sayur = tanam(tanaman,true)
	sayur.name = "LabuDanKol"

func sawah():
	bedengan()
	var batang = []
	var daun = []
	for x in [104, 124, 144, 164]:
		for z in [0, 16, 52, 68]:
			b(Vector3(x, 0.02, z), Vector3(17, 0.1, 13), Color("6f8f63") if z < 30 else Color("7a5230"))
			if z > 30:   # petak sayur: bisa disiram sampai siap panen
				var petak = preload("res://scripts/kindness/petak_sayur.gd").new()
				petak.jenis = [[0, 3, 2, 1], [2, 1, 0, 3]][int(z == 68)][(x - 104) / 20]
				petak.position = Vector3(x, 0, z)
				w.add_child(petak)
				w.petak_sayur.append(petak)
				continue
			for i in 7:
				for j in 5:
					var p := Vector3(x - 7.2 + i * 2.4, 0.4, z - 5 + j * 2.5)
					for k in 6:
						var sudut = k*TAU/6 + i*0.63
						var arah = Vector3(cos(sudut),0,sin(sudut))
						var rot = Basis(Vector3.UP,-sudut)
						var tinggi = 0.93+0.24*sin(i+j+k)
						var pangkal = p+arah*0.26-Vector3.UP*0.33
						var ujung = pangkal+arah*0.23+Vector3.UP*tinggi
						var basis = rot*Basis(Vector3.BACK,-atan2(0.23,tinggi))
						batang.append([Transform3D(basis*Basis.from_scale(Vector3(0.055,tinggi+0.03,0.055)),(pangkal+ujung)/2),Color("94b832")])
						daun.append([Transform3D(rot*Basis(Vector3.BACK,0.8)*Basis.from_scale(Vector3(0.82,0.07,0.13)),pangkal+arah*0.27+Vector3.UP*0.36),Color("72a53d")])
						daun.append([Transform3D(rot*Basis(Vector3.BACK,-0.5)*Basis.from_scale(Vector3(0.4,0.08,0.14)),ujung+arah*0.14),Color("ffce44") if k%2 else Color("ffe380")])
	tanam(batang,false)
	tanam(daun,true)
	lumbung(Vector3(178, 0, 40), Color("c4553a"))
	# orang-orangan sawah
	for p in [Vector3(114, 0, 8), Vector3(154, 0, 8)]:
		b(p + Vector3(0, 1.5, 0), Vector3(0.25, 3, 0.25), KAYU)
		b(p + Vector3(0, 2.2, 0), Vector3(2.4, 0.25, 0.25), KAYU)
		b(p + Vector3(0, 3.3, 0), Vector3(0.8, 0.8, 0.8), Color("e6c84f"))
		b(p + Vector3(0, 3.9, 0), Vector3(1.6, 0.3, 1.6), Color("8a3b2a"))

func kebun():
	preload("res://scripts/kindness/tanaman_kebun.gd").new().bangun(w)
	for j in 4:
		b(Vector3(-19.1,0.025,113+j*4.5),Vector3(36.4,0.1,2.36),Color("805635"))
	lumbung(Vector3(66, 0, 112), Color("d9a05b"))

func pagar(tengah: Vector3, lebar: float, dalam: float, buka: int):
	# buka: sisi terbuka menghadap jalan (+1 = +z, -1 = -z)
	for i in int(lebar / 3) + 1:
		for s in [-1, 1]:
			if s != buka:
				b(tengah + Vector3(-lebar / 2 + i * 3, 0.7, s * dalam / 2), Vector3(0.3, 1.4, 0.3), KAYU)
	for i in int(dalam / 3) + 1:
		for s in [-1, 1]:
			b(tengah + Vector3(s * lebar / 2, 0.7, -dalam / 2 + i * 3), Vector3(0.3, 1.4, 0.3), KAYU)
	b(tengah + Vector3(0, 1.0, -buka * dalam / 2), Vector3(lebar, 0.2, 0.2), KAYU, true)
	for s in [-1, 1]:
		b(tengah + Vector3(s * lebar / 2, 1.0, 0), Vector3(0.2, 0.2, dalam), KAYU, true)

# hewan: simpul sendiri supaya bisa berjalan-jalan
func hewan(jenis: String, p: Vector3):
	var n := Node3D.new()
	n.position = p
	n.add_to_group(jenis)
	w.add_child(n)
	var ayam := jenis == "ayam"
	var warna := Color.WHITE if ayam else (Color("f2efe8") if jenis == "sapi" else Color("c9a27a"))
	var k := 0.35 if ayam else (1.0 if jenis == "sapi" else 0.7)
	w.balok(Vector3(0, 1.3, 0) * k, Vector3(1.4, 1.2, 2.3) * k, warna, false, n)
	w.balok(Vector3(0, 2.1, -1.4) * k, Vector3(0.9, 0.9, 0.9) * k, warna, false, n)
	for x in [-0.45, 0.45]:
		for z in [-0.8, 0.8]:
			w.balok(Vector3(x, 0.35, z) * k, Vector3(0.3, 0.8, 0.3) * k, Color("e8962f") if ayam else Color("4a3a30"), false, n)
	if ayam:
		w.balok(Vector3(0, 2.7, -1.4) * k, Vector3(0.25, 0.4, 0.6) * k, Color("e0453a"), false, n)
		w.balok(Vector3(0, 2.0, -2.0) * k, Vector3(0.35, 0.25, 0.4) * k, Color("ffb13d"), false, n)
	else:
		w.balok(Vector3(0, 1.85, -1.9) * k, Vector3(0.7, 0.45, 0.2) * k, Color("f2a7a0"), false, n)
		if jenis == "sapi":
			for d in [Vector3(0.71, 1.5, 0.3), Vector3(-0.71, 1.1, -0.4), Vector3(0.1, 1.91, 0.2)]:
				w.balok(d, Vector3(0.06, 0.6, 0.7) if absf(d.x) > 0.5 else Vector3(0.7, 0.06, 0.8), Color("33302e"), false, n)
	w.pejalan.append({"node": n, "pusat": p, "r": r.randf_range(1.5, 3.5), "fase": r.randf() * TAU, "laju": r.randf_range(0.2, 0.45)})

func peternakan():
	lumbung(Vector3(-176, 0, -34), Color("b8432f"))
	pagar(Vector3(-128, 0, -24), 30, 24, 1)
	pagar(Vector3(-162, 0, 24), 27, 24, -1)
	pagar(Vector3(-126, 0, 24), 21, 18, -1)
	for i in 6:
		hewan("sapi", Vector3(-138 + (i % 3) * 10, 0, -30 + (i / 3) * 11))
	for i in 6:
		hewan("kambing", Vector3(-170 + (i % 3) * 8, 0, 20 + (i / 3) * 9))
	for i in 10:
		hewan("ayam", Vector3(-133 + (i % 5) * 3.5, 0, 20 + (i / 5) * 7))
	for i in 8:          # jerami
		b(Vector3(-160 + i * 2.6, 0.8, -40), Vector3(2.2, 1.6, 2.2), Color("e3c15a"), true)
	# Naungan ternak di belakang kandang dan dua ikatan tiap bal jerami.
	for x in [-139,-117]:
		for z in [-35,-31]:
			b(Vector3(x,2,z),Vector3(0.34,4,0.34),KAYU,true)
	atap(Vector3(-128,4.6,-33),Vector3(24,1.6,7),Color("368883"))
	for i in 8:
		for sisi in [-1,1]:
			b(Vector3(-160+i*2.6+sisi*0.61,0.81,-40),Vector3(0.14,1.66,2.26),KAYU)
