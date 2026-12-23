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

func rumah(p: Vector3, l: float, t: float, d: float):
	nomor += 1
	var atap_c: Color = ATAP_SEKOLAH[nomor % 2]
	pakai(b(p + Vector3(0, t / 2, 0), Vector3(l, t, d), KRIM, true), KRIM, 0)
	b(p + Vector3(0, 0.4, 0), Vector3(l + 0.5, 0.8, d + 0.5), BATU)
	b(p + Vector3(0, t, 0), Vector3(l + 0.6, 0.35, d + 0.6), MINT)
	atap(p + Vector3(0, t + 2.2, 0), Vector3(d + 2, 4.4, l + 1.2), atap_c)
	var genteng := get_child_terakhir()
	genteng.rotation.y = PI / 2
	pakai(genteng, atap_c, 1)
	b(p + Vector3(0, t + 4.45, 0), Vector3(l + 1.4, 0.3, 0.45), MINT)
	b(p + Vector3(l * 0.3, t + 3.4, 0), Vector3(0.9, 2.4, 0.9), PERSIK)
	for x in [-l / 2, l / 2]:
		for i in int(t / 0.8):
			b(p + Vector3(x, 1.1 + i * 0.8, 0), Vector3(0.3, 0.55, d + 0.25 - (i % 2) * 0.5), PERSIK)
	for muka in [-1.0, 1.0]:
		var z: float = muka * (d / 2 + 0.08)
		for x in [-l * 0.33, l * 0.33]:
			jendela(p + Vector3(x, 2.4, z), muka)
			if t >= 8:
				jendela(p + Vector3(x, 5.6, z), muka)
		# pedimen
		atap(p + Vector3(0, t + 1.3, z + muka * 0.3), Vector3(l * 0.46, 2.6, 0.7), MINT)
		atap(p + Vector3(0, t + 1.15, z + muka * 0.45), Vector3(l * 0.4, 2.2, 0.55), KRIM)
		cakram(p + Vector3(0, t + 0.8, z + muka * 0.75), 0.55, MINT)
		cakram(p + Vector3(0, t + 0.8, z + muka * 0.82), 0.4, Color("7cc4ff")).material_override = jendela_bahan
		# pintu
		b(p + Vector3(0, 1.5, z), Vector3(2.2, 3.0, 0.18), MINT)
		b(p + Vector3(0, 1.4, z + muka * 0.1), Vector3(1.7, 2.8, 0.1), Color("d99a5b"))
		b(p + Vector3(0, 1.4, z + muka * 0.17), Vector3(0.08, 2.8, 0.05), Color("8a5a30"))
		atap(p + Vector3(0, 3.6, z + muka * 0.5), Vector3(3.2, 1.0, 1.2), atap_c)
		for i in 2:
			b(p + Vector3(0, 0.15 + i * 0.18, z + muka * (0.9 - i * 0.35)), Vector3(3.0 - i * 0.4, 0.2, 0.7), BATU)
		for x in [-1.5, 1.5]:
			b(p + Vector3(x, 2.3, z + muka * 0.15), Vector3(0.3, 0.45, 0.3), Color("ffe29a")).material_override = lampu_bahan
		for x in [-l * 0.38, l * 0.38]:
			b(p + Vector3(x, 0.45, z + muka * 0.9), Vector3(1.6, 0.9, 0.9), HIJAU)
