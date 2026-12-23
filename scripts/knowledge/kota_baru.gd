extends "res://scripts/knowledge/syahdu.gd"
# Pusat kota dengan gedung tinggi, bangunan yang bisa dimasuki, jembatan berhias, lampu tambahan.

const KOTAK_KOTA = [Rect2(118, -50, 82, 100), Rect2(-200, -50, 82, 100)]
const GEDUNG_KODE := """shader_type spatial;
uniform vec3 warna : source_color;
uniform float terang = 1.0;
varying vec3 pw; varying vec3 nw;
float acak(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
void vertex(){ pw=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; nw=(MODEL_MATRIX*vec4(NORMAL,0.0)).xyz; }
void fragment(){
	vec2 uv = vec2(abs(nw.x)>0.5 ? pw.z : pw.x, pw.y) / vec2(2.0, 2.8);
	vec2 f = fract(uv);
	float kaca = step(0.12,f.x)*step(f.x,0.88)*step(0.2,f.y)*step(f.y,0.85)*step(abs(nw.y),0.5);
	float nyala = step(0.4, acak(floor(uv)));
	ALBEDO = mix(warna, vec3(0.16,0.27,0.4) + 0.12*f.y, kaca);
	ROUGHNESS = mix(0.85, 0.15, kaca);
	EMISSION = vec3(1.0,0.8,0.45) * kaca * nyala * (1.0 - terang) * 1.3;
}"""

func di_kota(p: Vector2, lebih: float) -> bool:
	return KOTAK_KOTA.any(func(k): return k.grow(lebih).has_point(p))

func jarak_datar(p: Vector2) -> float:
	return -1.0 if di_kota(p, 0.0) else super.jarak_datar(p)

func boleh_rumput(p: Vector2) -> bool:
	return not di_kota(p, 1.0) and super.boleh_rumput(p)

func titik(jarak_min: float) -> Vector3:
	for i in 10:
		var p := super.titik(jarak_min)
		if not di_kota(Vector2(p.x, p.z), 3.0):
			return p
	return Vector3(-290, tinggi(-290, 0), 0)

func menara_kantor(p: Vector3, l: float, t: float, c: Color):
	if not simpanan.has(c):
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = GEDUNG_KODE
		m.set_shader_parameter("warna", c)
		simpanan[c] = m
	b(p + Vector3(0, t / 2, 0), Vector3(l, t, l), c, true).material_override = simpanan[c]
	b(p + Vector3(0, 1.6, 0), Vector3(l + 0.5, 3.2, l + 0.5), Color("5d6473"))
	b(p + Vector3(0, 3.4, 0), Vector3(l + 1.6, 0.35, l + 1.6), Color("e9e2d6"))
	b(p + Vector3(0, t + 0.3, 0), Vector3(l + 0.6, 0.6, l + 0.6), Color("e9e2d6"))
	b(p + Vector3(l * 0.15, t + 1.6, 0), Vector3(l * 0.45, 2.0, l * 0.45), Color("8d93a3"))
	silinder(p + Vector3(-l * 0.25, t + 3.0, -l * 0.2), 0.12, 5.0, BESI)
	b(p + Vector3(-l * 0.25, t + 5.6, -l * 0.2), Vector3(0.45, 0.45, 0.45), Color("ff4d4d")).material_override = lampu_bahan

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
	w.balok(p + Vector3(0, 6.2, 0), Vector3(17, 0.5, 15), Color("c96b4a"), false, node.atap)
	w.balok(p + Vector3(0, 6.8, 0), Vector3(13, 0.7, 11), Color("b85c3f"), false, node.atap)
	w.papan(nama, p + Vector3(depan * 8.6, 7.6, 0), Color.WHITE, 60)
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
	w.get_child(awal).jauh = 1.0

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
	for s in [-3.75, 3.75]:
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
