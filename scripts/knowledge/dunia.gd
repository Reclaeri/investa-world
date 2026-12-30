extends "res://scripts/knowledge/pulau_besar.gd"
# Dunia 500 x 500: bukit mulus, wilayah berpencar, jalan penghubung.

# tujuan tiap ruangan (urutan sama dengan NAMA)
const LETAK = [Vector2(-145,-108), Vector2(-145,-90), Vector2(-145,-72), Vector2(-150,90), Vector2(-20,-160),
	Vector2(155,-96), Vector2(155,-78), Vector2(155,-60), Vector2(155,80), Vector2(155,100)]
const WILAYAH = [Vector2(-130,-90), Vector2(-135,90), Vector2(0,-150), Vector2(140,-90), Vector2(140,90),
	Vector2(-85,0), Vector2(85,0), Vector2(0,190)]
const BUKIT = [[-65,-170,18,60], [75,-175,22,65], [-195,0,26,75], [195,0,24,70], [-70,145,18,60],
	[70,140,16,55], [-185,-180,24,65], [185,185,18,55], [185,-180,18,55], [-185,180,20,60],
	[-275,-90,22,60], [-270,100,20,60], [-90,-275,20,60], [120,-270,18,55], [-120,275,14,45]]
const DINDING = [Color("f6e3c1"), Color("ffc9b5"), Color("cde8b5"), Color("c6dcff"), Color("f3c6ee"), Color("fff0a8")]
const GENTENG = [Color("3f7fd6"), Color("e0604c"), Color("3fa58a"), Color("8a63c9"), Color("e8912f")]
var nomor := 0

func area_jelajah(_p: Vector2) -> bool:
	return false

func dalam_air(_x: float, _z: float) -> bool:
	return false

func ruang(s: int, z: float, jenis: int):
	var awal := w.get_child_count()
	super.ruang(s, z, jenis)
	var geser := Vector3(LETAK[jenis].x - s * 27, 0, LETAK[jenis].y - z)
	for i in range(awal, w.get_child_count()):
		w.get_child(i).position += geser

func jarak_datar(p: Vector2) -> float:
	var d := p.length() - 58.0
	for t in WILAYAH:
		d = min(d, p.distance_to(t) - 36.0)
		d = min(d, Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) - 7.0)
	return d

func tinggi(x: float, z: float) -> float:
	var h := 0.0
	for k in BUKIT:
		var j: float = Vector2(x - k[0], z - k[1]).length() / k[3]
		if j < 1.0:
			h = max(h, k[2] * (0.5 + 0.5 * cos(j * PI)))
	h *= smoothstep(0.0, 45.0, jarak_datar(Vector2(x, z)))
	var tepi: float = max(abs(x), abs(z))
	return lerp(h - 0.05, -4.0, smoothstep(312.0, 340.0, tepi))

func warna_tanah(x: float, z: float, h: float) -> Color:
	var p := Vector2(x, z)
	if max(abs(x), abs(z)) > 306:
		return PASIR
	for t in WILAYAH:
		if p.distance_to(t) < 22:
			return KERIKIL
		if Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) < 5:
			return Color("e4c891")
	var c := RUMPUT.lerp(Color("5fae55"), 0.5 + 0.5 * sin(x * 0.06) * cos(z * 0.05))
	return c.lerp(Color("d6e88a"), clamp((h - 8.0) / 16.0, 0.0, 1.0))

func tanah():
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 171:
		for j in 171:
			var x := -340.0 + j * 4
			var z := -340.0 + i * 4
			var h := tinggi(x, z)
			st.set_color(warna_tanah(x, z, h))
			st.add_vertex(Vector3(x, h, z))
	for i in 170:
		for j in 170:
			var a := i * 171 + j
			for k in [a, a + 1, a + 171, a + 1, a + 172, a + 171]:
				st.add_index(k)
	st.generate_normals()
	var bahan := StandardMaterial3D.new()
	bahan.vertex_color_use_as_albedo = true
	bahan.vertex_color_is_srgb = true
	st.set_material(bahan)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	w.add_child(m)
	var badan := StaticBody3D.new()
	var bentuk := CollisionShape3D.new()
	bentuk.shape = m.mesh.create_trimesh_shape()
	badan.add_child(bentuk)
	m.add_child(badan)

func rumah(p: Vector3, l: float, t: float, d: float):
	nomor += 1
	var cat: Color = DINDING[nomor % DINDING.size()]
	var genteng: Color = GENTENG[nomor % GENTENG.size()]
	b(p + Vector3(0, t / 2, 0), Vector3(l, t, d), cat, true)
	b(p + Vector3(0, 0.6, 0), Vector3(l + 0.4, 1.2, d + 0.4), BATU)
	atap(p + Vector3(0, t + 2.2, 0), Vector3(d + 2, 4.4, l + 1.5), genteng)
	get_child_terakhir().rotation.y = PI / 2
	b(p + Vector3(0, t + 4.45, 0), Vector3(l + 1.7, 0.3, 0.5), genteng.darkened(0.3))
	b(p + Vector3(l * 0.3, t + 3.4, 0), Vector3(1, 2.6, 1), Color("b5654a"))
	for z in [d / 2 + 0.1, -d / 2 - 0.1]:
		var muka := signf(z)
		for i in [-1, 1]:
			var q := p + Vector3(i * l * 0.3, 3.2, z)
			b(q, Vector3(1.9, 1.9, 0.15), Color.WHITE)
			b(q + Vector3(0, 0, muka * 0.08), Vector3(1.5, 1.5, 0.1), Color("7cc4ff"))
			b(q + Vector3(0, 0, muka * 0.15), Vector3(0.12, 1.5, 0.05), Color.WHITE)
			b(q + Vector3(0, -1.2, muka * 0.3), Vector3(2, 0.4, 0.6), KAYU)
			for f in 4:
				b(q + Vector3(-0.7 + f * 0.47, -0.85, muka * 0.3), Vector3(0.3, 0.3, 0.3), BUKU[(f + nomor) % 4])
		b(p + Vector3(0, 1.6, z), Vector3(2, 3.2, 0.2), KAYU)
		b(p + Vector3(0.6, 1.6, z + muka * 0.15), Vector3(0.2, 0.2, 0.1), Color("ffd66b"))
		b(p + Vector3(0, 3.6, z + muka * 0.6), Vector3(3.2, 0.25, 1.4), genteng.lightened(0.3))

func pulau():
	b(Vector3(0, -2.2, 0), Vector3(1400, 1, 1400), Color("3a93bd"))
	tanah()
	# tiap wilayah: rumah, air mancur, lampu, spanduk
	for n in WILAYAH.size():
		var t := Vector3(WILAYAH[n].x, 0, WILAYAH[n].y)
		air_mancur(t, 3)
		for o in [Vector3(-12,0,-26), Vector3(8,0,-27), Vector3(-10,0,27), Vector3(12,0,26)]:
			rumah(t + o, 10 + n % 3 * 2, 6 + (nomor % 3) * 2, 8)
		for o in [Vector3(-9,0,-9), Vector3(9,0,-9), Vector3(-9,0,9), Vector3(9,0,9)]:
			lampu(t + o)
			semak(t + o * 1.6)
		spanduk(t + Vector3(0, 0, -14), "buku")
	menara(Vector3(0, 0, -186))
	for p in [Vector3(72,0,-10), Vector3(72,0,10), Vector3(98,0,-10), Vector3(98,0,10)]:
		payung(p)
	for i in 8:
		kios(Vector3(-105 + i * 6, 0, 12), GENTENG[i % 5])
	mercusuar(Vector3(40, 0, 295))
	b(Vector3(0, 0, 348), Vector3(7, 0.4, 70), KAYU, true)
	for i in 3:
		var x := 12.0 + i * 12
		b(Vector3(x, -1.2, 352), Vector3(4, 1, 9), GENTENG[i])
		b(Vector3(x, 2, 352), Vector3(0.25, 6, 0.25), KAYU)
		b(Vector3(x, 3, 353.5), Vector3(0.1, 3.5, 3), DINDING[i])
	# pepohonan dan bunga mengikuti kontur bukit
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for i in 1500:
		var x := r.randf_range(-305, 305)
		var z := r.randf_range(-305, 305)
		if jarak_datar(Vector2(x, z)) < 8 or dalam_air(x, z) or area_jelajah(Vector2(x, z)):
			continue
		var p := Vector3(x, tinggi(x, z), z)
		if i % 6 == 0:
			pohon(p)
			if i % 18 == 0:
				for o in [Vector3(1.6,4,0), Vector3(-1.2,5.2,1), Vector3(0,5.7,-0.8)]:
					b(p + o, Vector3(1, 1, 1), Color("ff9ec4"))
		elif i % 29 == 0:
			palem(p)
		else:
			b(p + Vector3(0, 0.25, 0), Vector3(0.12, 0.5, 0.12), HIJAU)
			b(p + Vector3(0, 0.55, 0), Vector3(0.45, 0.25, 0.45), [Color("ff6f91"), Color("ffd93d"), Color("b388ff"), Color.WHITE][i % 4])
	for d in [[0,-330,660,1], [-330,0,1,660], [330,0,1,660], [-167,330,326,1], [167,330,326,1], [-4,356,1,54], [4,356,1,54], [0,383,9,1]]:
		var pagar = b(Vector3(d[0], 5, d[1]), Vector3(d[2], 16, d[3]), Color.WHITE, true)
		pagar.layers = 0
		pagar.set_meta("pagar", true)
