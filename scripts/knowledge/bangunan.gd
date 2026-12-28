extends "res://scripts/knowledge/hidup.gd"
# Rumah bergaya sama dengan gedung sekolah: jendela lengkung, pedimen, lis mint.

const MINT = Color("9fd8c4")
const PERSIK = Color("eeb58f")
const KRIM = Color("fbefd9")
const ATAP_SEKOLAH = [Color("e8875c"), Color("6f9cc9")]

func cakram(p: Vector3, r: float, c: Color) -> Node3D:
	var m := b(p, Vector3.ONE, c)
	var s := CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = 0.12
	s.radial_segments = 16
	s.rings = 0
	m.mesh = s
	m.rotation.x = PI / 2
	return m

func jendela(q: Vector3, muka: float):
	b(q, Vector3(1.6, 1.5, 0.14), PERSIK)
	cakram(q + Vector3(0, 0.75, 0), 0.8, PERSIK)
	var depan := Vector3(0, 0, muka * 0.08)
	b(q + depan, Vector3(1.2, 1.4, 0.12), Color("7cc4ff")).material_override = jendela_bahan
	cakram(q + depan + Vector3(0, 0.7, 0), 0.6, Color("7cc4ff")).material_override = jendela_bahan
	b(q + depan * 2, Vector3(0.1, 2.0, 0.05), KRIM)
	b(q + depan * 2, Vector3(1.2, 0.1, 0.05), KRIM)
	b(q + Vector3(0, -0.95, muka * 0.3), Vector3(1.8, 0.35, 0.5), Color("c9784e"))
	for f in 5:
		b(q + Vector3(-0.7 + f * 0.35, -0.65, muka * 0.3), Vector3(0.25, 0.25, 0.25), [Color("ff8fab"), Color("fff0a0"), HIJAU][f % 3])

var tanpa_kanopi := false

func rumah(p: Vector3, l: float, t: float, d: float):
	nomor += 1
	var atap_c: Color = ATAP_SEKOLAH[nomor % 2]
	pakai(b(p + Vector3(0, t / 2, 0), Vector3(l, t, d), KRIM, true), KRIM, 0)
	b(p + Vector3(0, 0.4, 0), Vector3(l + 0.5, 0.8, d + 0.5), BATU)
	b(p + Vector3(0, t, 0), Vector3(l + 0.6, 0.35, d + 0.6), MINT)
	# atap pelana utama, sopi-sopi bata di kedua ujung, bubungan
	genteng(p + Vector3(0, t + 2.35, 0), Vector3(d + 2, 4.4, l + 1.2), atap_c)
	for x in [-l / 2 - 0.62, l / 2 + 0.62]:
		genteng(p + Vector3(x, t + 1.85, 0), Vector3(d * 0.75, 3.0, 0.08), KRIM)
		pakai(get_child_terakhir(), KRIM, 0)
	b(p + Vector3(0, t + 4.6, 0), Vector3(l + 1.4, 0.3, 0.45), MINT)
	if nomor % 4 == 3: # menara kecil di tengah bubungan
		pakai(b(p + Vector3(0, t + 4.8, 0), Vector3(2.0, 2.0, 2.0), KRIM), KRIM, 0)
		genteng(p + Vector3(0, t + 6.5, 0), Vector3(2.6, 1.4, 2.6), atap_c)
		for z in [-1.06, 1.06]:
			cakram(p + Vector3(0, t + 5.1, z), 0.45, MINT)
	else: # cerobong
		pakai(b(p + Vector3(l * 0.3, t + 3.3, -d * 0.2), Vector3(0.9, 2.2, 0.9), PERSIK), PERSIK, 0)
		b(p + Vector3(l * 0.3, t + 4.5, -d * 0.2), Vector3(1.15, 0.2, 1.15), BATU)
	# lampu hias di lisplang dan jendela samping
	for z in [-d / 2 - 1.0, d / 2 + 1.0]:
		for i in int(l / 0.8) + 1:
			b(p + Vector3(-l / 2 + i * 0.8, t + 0.1, z), Vector3(0.18, 0.22, 0.18), Color.WHITE).material_override = hias_bahan[(i + nomor) % 3]
	for x in [-l / 2 - 0.06, l / 2 + 0.06]:
		for z in [-d * 0.22, d * 0.22]:
			b(p + Vector3(x, 2.6, z), Vector3(0.1, 1.7, 1.4), MINT)
			b(p + Vector3(x * 1.012, 2.6, z), Vector3(0.1, 1.4, 1.1), Color("7cc4ff")).material_override = jendela_bahan
	# batu sudut
	for x in [-l / 2, l / 2]:
		for z in [-d / 2, d / 2]:
			for i in int((t - 1.2) / 0.6):
				var w_sudut := 0.7 if i % 2 == 0 else 0.45
				b(p + Vector3(x, 1.1 + i * 0.6, z), Vector3(w_sudut, 0.5, w_sudut), PERSIK)
	for muka in [-1.0, 1.0]:
		var z: float = muka * (d / 2 + 0.08)
		for x in [-l * 0.3, l * 0.3]:
			jendela(p + Vector3(x, 2.4, z), muka)
			if t >= 8:
				jendela(p + Vector3(x, 5.6, z), muka)
		# atap silang depan yang menyatu dengan atap utama
		var dalam := d * 0.3 + 0.6
		atap(p + Vector3(0, t + 1.45, z + muka * (0.35 - dalam / 2)), Vector3(l * 0.46, 2.6, dalam), atap_c)
		pakai(get_child_terakhir(), atap_c, 1)
		atap(p + Vector3(0, t + 1.25, z + muka * 0.38), Vector3(l * 0.38, 2.15, 0.1), KRIM)
		pakai(get_child_terakhir(), KRIM, 0)
		b(p + Vector3(0, t + 0.17, z + muka * 0.4), Vector3(l * 0.46, 0.22, 0.2), MINT)
		cakram(p + Vector3(0, t + 0.95, z + muka * 0.46), 0.55, MINT)
		cakram(p + Vector3(0, t + 0.95, z + muka * 0.53), 0.4, Color("7cc4ff")).material_override = jendela_bahan
		# pintu
		b(p + Vector3(0, 1.5, z), Vector3(2.2, 3.0, 0.18), MINT)
		b(p + Vector3(0, 1.4, z + muka * 0.1), Vector3(1.7, 2.8, 0.1), Color("d99a5b"))
		b(p + Vector3(0, 1.4, z + muka * 0.17), Vector3(0.08, 2.8, 0.05), Color("8a5a30"))
		if not (tanpa_kanopi and muka > 0):
			atap(p + Vector3(0, 3.6, z + muka * 0.5), Vector3(3.2, 0.9, 1.2), atap_c)
			pakai(get_child_terakhir(), atap_c, 1)
		for i in 2:
			b(p + Vector3(0, 0.15 + i * 0.18, z + muka * (0.9 - i * 0.35)), Vector3(3.0 - i * 0.4, 0.2, 0.7), BATU)
		for x in [-1.5, 1.5]:
			b(p + Vector3(x, 2.3, z + muka * 0.15), Vector3(0.3, 0.45, 0.3), Color("ffe29a")).material_override = lampu_bahan
		for x in [-l * 0.3, l * 0.3]:
			b(p + Vector3(x, 0.45, z + muka * 0.8), Vector3(1.6, 0.9, 0.7), HIJAU)

func genteng(p: Vector3, s: Vector3, c: Color):
	atap(p, s, c)
	var g := get_child_terakhir()
	g.rotation.y = PI / 2
	pakai(g, c, 1)
