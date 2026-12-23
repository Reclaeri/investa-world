extends RefCounted
# Pagar depan kandang yang diperbaiki, palung pakan, dan serpihan.

# pagar depan kandang, selebar "lebar". "luar" = arah ke luar kandang (+1 / -1 di sumbu z).
# Tiap bagian menyimpan posisi utuh dan posisi rusaknya.
static func pagar(w, induk: Node3D, lebar: float, luar: float) -> Node3D:
	var n := Node3D.new()
	n.name = "PagarKayu"
	induk.add_child(n)
	var r := RandomNumberGenerator.new()
	r.seed = int(lebar)
	var data := []   # [posisi utuh, ukuran, warna]
	var petak := int(lebar / 3)
	for i in petak + 1:
		data.append([Vector3(-lebar / 2 + i * 3, 0.7, 0), Vector3(0.3, 1.4, 0.3), Color("8a5a34")])
	for i in petak:
		var x := -lebar / 2 + i * 3 + 1.5
		for y in [0.55, 1.05]:
			data.append([Vector3(x, y, 0), Vector3(3.0, 0.18, 0.12), Color("c08a4e")])
		for dx in [-0.75, 0.0, 0.75]:
			data.append([Vector3(x + dx, 0.65, 0.1), Vector3(0.3, 1.15, 0.09), Color("c08a4e")])
	for d in data:
		var tiang: bool = d[1].y > 1.3
		var pos: Vector3 = d[0]
		var putar := Vector3(0, 0, r.randf_range(-0.4, 0.4))
		if not tiang:   # bilah jatuh berserakan di depan kandang
			pos = Vector3(d[0].x + r.randf_range(-0.6, 0.6), 0.1, luar * r.randf_range(0.2, 1.1))
			putar = Vector3(PI / 2, r.randf_range(-1.0, 1.0), r.randf_range(-0.2, 0.2))
		var m: MeshInstance3D = w.balok(pos, d[1], d[2], false, n)
		m.rotation = putar
		m.set_meta("utuh", d[0])
		m.set_meta("rusak", [pos, putar])
		m.set_meta("tunda", (d[0].x / lebar + 0.5) * 0.3)
	return n

static func susun_pagar(n: Node3D, p: float):
	for m in n.get_children():
		# tersusun bergelombang dari ujung ke ujung seiring palu dipukul
		var q := clampf(p * 1.3 - float(m.get_meta("tunda")), 0.0, 1.0)
		var awal: Array = m.get_meta("rusak")
		m.position = awal[0].lerp(m.get_meta("utuh"), q) + Vector3(0, sin(q * PI) * 0.7, 0)
		m.rotation = awal[1].lerp(Vector3.ZERO, q)

static func serpihan(w, pos: Vector3, warna: Color, jumlah := 14, arah := Vector3.UP):
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = jumlah
	p.lifetime = 0.55
	p.mesh = BoxMesh.new()
	p.mesh.size = Vector3(0.09, 0.06, 0.09)
	p.mesh.material = StandardMaterial3D.new()
	p.mesh.material.albedo_color = warna
	p.direction = arah
	p.spread = 45
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.5
	p.position = pos
	w.add_child(p)
	w.get_tree().create_timer(1.2).timeout.connect(p.queue_free)

static func palung(w, pos: Vector3, panjang: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	w.add_child(n)
	var kayu := Color("9a6537")
	w.balok(Vector3(0, 0.3, 0), Vector3(panjang, 0.12, 0.9), kayu, false, n)
	for z in [-0.48, 0.48]:
		w.balok(Vector3(0, 0.52, z), Vector3(panjang + 0.1, 0.42, 0.1), kayu.darkened(0.15), false, n)
	for x in [-panjang / 2, panjang / 2]:
		w.balok(Vector3(x, 0.45, 0), Vector3(0.14, 0.75, 1.1), Color("6e4426"), false, n)
	var isi := Node3D.new()
	isi.name = "Isi"
	isi.position.y = 0.38
	n.add_child(isi)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in int(panjang * 45):
		var m: MeshInstance3D = w.balok(Vector3(r.randf_range(-panjang / 2 + 0.15, panjang / 2 - 0.15), r.randf_range(0.0, 0.3), r.randf_range(-0.35, 0.35)),
			Vector3(0.2, 0.1, 0.14), Color("e3c15a").darkened(r.randf() * 0.25), false, isi)
		m.rotation = Vector3(r.randf(), r.randf() * TAU, r.randf())
	isi.visible = false
	return n

static func botol_susu(w, induk: Node3D):
	var putih = Color("fff8df")
	var biru = Color("2877be")
	for d in [[0.31,0.6,0.31,0.31,putih],[0.72,0.23,0.31,0.17,putih],
			[0.93,0.2,0.17,0.17,putih],[1.065,0.12,0.205,0.205,biru],
			[0.36,0.32,0.319,0.319,biru],[0.17,0.04,0.32,0.32,Color("80d6ec")]]:
		var m = w.balok(Vector3.UP*d[0],Vector3.ONE,d[4],false,induk)
		var silinder = CylinderMesh.new()
		silinder.height = d[1]
		silinder.bottom_radius = d[2]
		silinder.top_radius = d[3]
		silinder.radial_segments = 16
		silinder.rings = 0
		m.mesh = silinder
	for sisi in [-1,1]:
		w.bola(Vector3(0,0.36,sisi*0.32),0.126,putih,induk).scale = Vector3(1.15,1,0.32)
		for x in [-1,1]:
			w.bola(Vector3(x*0.125,0.44,sisi*0.31),0.052,Color("45302b"),induk)
			w.bola(Vector3(x*0.056,0.39,sisi*0.36),0.018,Color("342721"),induk)
		w.bola(Vector3(0,0.317,sisi*0.36),0.067,Color("faad9b"),induk).scale = Vector3(1.38,0.72,0.42)
