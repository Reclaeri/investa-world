extends RefCounted
# Jembatan sungai yang bisa roboh, dipasang lagi per bagian, lalu dilewati.
# Bagian tengah model jembatan dipotong menjadi 4 bagian (urut dari selatan ke utara).

const BATAS := [4.4, 2.2, 0.0, -2.2, -4.4]   # batas z tiap bagian
# tinggi lantai jembatan: [z, y], termasuk tanjakan di kedua ujung
const LANTAI := [[6.8, 0.0], [5.2, 0.6], [3.4, 1.5], [1.4, 1.9], [0.0, 2.05], [-2.8, 2.05], [-4.4, 2.0], [-7.6, 0.0]]
const X := 23.9   # tengah lintasan

var w
var bagian: Array = []      # Node3D potongan model
var asal: Array = []        # posisi utuh tiap potongan
var lantai: Array = []      # StaticBody3D lantai tiap bagian
var penghalang: Array = []  # [selatan, utara]

func _init(dunia, diorama: Node3D):
	w = dunia
	if diorama == null:
		_kayu()
	else:
		for mi in diorama.find_children("*", "MeshInstance3D", true, false):
			_potong(mi)
		# air di bawah jembatan supaya tidak bolong saat bagiannya jatuh
		var air: MeshInstance3D = w.balok(Vector3(25.4, -0.45, 0), Vector3(12, 0.1, 9.2), Color("1c6f96"))
		air.material_override.roughness = 0.15
	for i in 4:
		lantai.append(_lantai(BATAS[i + 1], BATAS[i]))
	_lantai(BATAS[0], 6.8)
	_lantai(-7.6, BATAS[4])
	# tanjakan kayu di ujung utara (model aslinya tidak punya)
	for i in 11:
		var z := -4.55 - i * 0.29
		w.balok(Vector3(X, tinggi(z) - 0.08, z), Vector3(3.0, 0.14, 0.27), Color("b7793f").darkened((i % 3) * 0.08))
	# pegangan tak terlihat dan penutup celah di kiri-kanan lintasan
	for x in [22.3, 25.5]:
		w.tembok(Vector3(x, 3, 0.35), Vector3(0.2, 6, 10.9))
	for z in [-5.1, 5.8]:
		w.tembok(Vector3(21.1, 3, z), Vector3(2.4, 6, 0.4))
		w.tembok(Vector3(26.4, 3, z), Vector3(1.8, 6, 0.4))
	for i in 2:
		penghalang.append(w.tembok(Vector3(X, 4, 0), Vector3(3.2, 8, 0.3)))
	atur_batas(4)

# Papan mengikuti profil tabrakan yang sama dengan model asli.
func _kayu():
	for i in 5:
		var dekat: float = BATAS[i] if i < 4 else 6.8
		var jauh: float = BATAS[i+1] if i < 4 else BATAS[0]
		var g = Node3D.new()
		g.position = Vector3(X,1.2,(dekat+jauh)/2)
		w.add_child(g)
		if i < 4:
			bagian.append(g)
			asal.append(g.position)
		for k in 6:
			var z = lerpf(jauh,dekat,(k+0.5)/6.0)
			var p = Vector3(X,tinggi(z)-0.085,z)-g.position
			var papan = w.balok(p,Vector3(3.28,0.17,(dekat-jauh)/6-0.012),Color("cb884d").darkened(0.07*(k%3)),false,g)
			papan.rotation.x = -atan2(tinggi(z+0.1)-tinggi(z-0.1),0.2)
		for sisi in [-1,1]:
			var awal = Vector3(X+sisi*1.53,tinggi(jauh),jauh)-g.position
			var akhir = Vector3(X+sisi*1.53,tinggi(dekat),dekat)-g.position
			w.balok(awal+Vector3.UP*0.47,Vector3(0.18,1.46,0.18),Color("763e27"),false,g)
			w.balok(awal+Vector3.UP*1.23,Vector3(0.26,0.14,0.26),Color("ffbd52"),false,g)
			for y in [-0.22,0.54,1.02]:
				var balok = w.balok((awal+akhir)/2+Vector3.UP*y,Vector3(0.16,0.14,awal.distance_to(akhir)),Color("96502e"),false,g)
				balok.rotation.x = -atan2(akhir.y-awal.y,akhir.z-awal.z)
		preload("res://scripts/inti/optimasi.gd").gabung(g)

func _potong(mi: MeshInstance3D):
	var a: Array = mi.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var dunia_v: PackedVector3Array = mi.global_transform * v
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var kelompok: Array = [[], [], [], [], []]   # 4 bagian + sisanya
	for t in range(0, idx.size(), 3):
		var p: Vector3 = (dunia_v[idx[t]] + dunia_v[idx[t + 1]] + dunia_v[idx[t + 2]]) / 3.0
		var k := 4
		if p.x > 19.5 and p.x < 31.4 and p.y > 0.02 and p.z < BATAS[0] and p.z > BATAS[4]:
			k = clampi(int((BATAS[0] - p.z) / 2.2), 0, 3)
		kelompok[k].append_array([idx[t], idx[t + 1], idx[t + 2]])
	var bahan: Material = mi.material_override
	var induk := mi.global_transform
	for k in 4:
		var pusat := Vector3(X, 1.2, (BATAS[k] + BATAS[k + 1]) / 2.0)
		var g := Node3D.new()
		g.position = pusat
		w.add_child(g)
		var m := MeshInstance3D.new()
		m.mesh = _mesh(a, kelompok[k])
		m.material_override = bahan
		m.transform = Transform3D(Basis(), -pusat) * induk
		g.add_child(m)
		bagian.append(g)
		asal.append(pusat)
	mi.mesh = _mesh(a, kelompok[4])

# mesh baru berisi segitiga terpilih saja
func _mesh(a: Array, pilih: Array) -> ArrayMesh:
	var peta := {}
	var lama := PackedInt32Array()
	var baru := PackedInt32Array()
	for i in pilih:
		if not peta.has(i):
			peta[i] = lama.size()
			lama.append(i)
		baru.append(peta[i])
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	for i in lama:
		v.append(a[Mesh.ARRAY_VERTEX][i])
		n.append(a[Mesh.ARRAY_NORMAL][i])
		uv.append(a[Mesh.ARRAY_TEX_UV][i])
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = v
	b[Mesh.ARRAY_NORMAL] = n
	b[Mesh.ARRAY_TEX_UV] = uv
	b[Mesh.ARRAY_INDEX] = baru
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
	return mesh

static func tinggi(z: float) -> float:
	for i in LANTAI.size() - 1:
		var a: Array = LANTAI[i]
		var b: Array = LANTAI[i + 1]
		if z <= a[0] and z >= b[0]:
			return lerpf(a[1], b[1], (a[0] - z) / (a[0] - b[0]))
	return 0.0

# lantai yang bisa diinjak dari z0 sampai z1
func _lantai(z0: float, z1: float) -> StaticBody3D:
	var badan := StaticBody3D.new()
	w.add_child(badan)
	var titik := [z0, z1]
	for d in LANTAI:
		if d[0] > z0 and d[0] < z1:
			titik.append(d[0])
	titik.sort()
	for i in titik.size() - 1:
		var p := Vector2(titik[i], tinggi(titik[i]))
		var q := Vector2(titik[i + 1], tinggi(titik[i + 1]))
		var k := CollisionShape3D.new()
		k.shape = BoxShape3D.new()
		k.shape.size = Vector3(3.0, 0.3, p.distance_to(q) + 0.05)
		k.rotation.x = -atan2(q.y - p.y, q.x - p.x)
		var naik := Vector3(0, cos(k.rotation.x), sin(k.rotation.x))
		k.position = Vector3(X, (p.y + q.y) / 2, (p.x + q.x) / 2) - naik * 0.15
		badan.add_child(k)
	return badan

# n = jumlah bagian yang sudah terpasang dari selatan (4 = utuh, bisa dilewati)
func atur_batas(n: int):
	for i in 4:
		lantai[i].get_children().map(func(k): k.set_deferred("disabled", i >= n))
	penghalang[0].position.z = BATAS[mini(n, 4)] - 0.1
	penghalang[1].position.z = BATAS[4]
	for s in penghalang:
		s.get_child(0).set_deferred("disabled", n >= 4)

# posisi roboh: tenggelam setengah dan miring
func _roboh(i: int) -> Array:
	return [asal[i] + Vector3([-1.3, 1.6, -1.0, 1.4][i], -2.1, [0.3, -0.2, 0.4, -0.3][i]),
		Vector3([0.45, -0.3, 0.25, -0.5][i], [0.2, -0.35, 0.3, -0.15][i], [-0.35, 0.5, -0.55, 0.3][i])]

func cipratan(pos: Vector3):
	w.Ternak.serpihan(w, Vector3(pos.x, 0.1, pos.z), Color("bfe8ff"), 70)
	w.Ternak.serpihan(w, Vector3(pos.x, 1.0, pos.z), Color("b7793f"), 30)

func jatuhkan(i: int):
	var tujuan := _roboh(i)
	var tw: Tween = w.create_tween().set_parallel()
	tw.tween_property(bagian[i], "position", tujuan[0], 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(bagian[i], "rotation", tujuan[1], 0.8).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func():
		cipratan(asal[i])
		w.bunyi([110, 80, 60]))

# bagian terangkat dari sungai dan kembali ke tempatnya
func pasang(i: int):
	cipratan(asal[i])
	var tw: Tween = w.create_tween().set_parallel()
	tw.tween_property(bagian[i], "position", asal[i], 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(bagian[i], "rotation", Vector3.ZERO, 0.7)
	tw.chain().tween_callback(func(): atur_batas(i + 1))
