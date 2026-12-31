extends Node3D
# Area baru: Taman Desa (Kindness) dan Taman Kota Masa Depan (Innovation).
const DESA = Vector3(135, 0, -140)
const KOTA = Vector3(-175, 0, -137.5)
var w
var ayunan: Array[Node3D] = []
var putar: Array[Node3D] = []
var bola: RigidBody3D
var awal_bola := Vector3.ZERO
var asal := Vector3.INF
var tombol: Button
=======
var t := 0.0

func _ready():
	var kota: bool = w.lokasi == 4
	if kota: taman_kota(KOTA)
	else: taman_desa(DESA)
	tombol = w.tombol(w.ui, "Ke Taman", pindah)
	tombol.position = Vector2(18, 390)
=======
	var npc = preload("res://scripts/inti/npc_ramai.gd").new()
	npc.w = w
	npc.taman = self
	add_child(npc)

func pindah():
	if asal == Vector3.INF:
		asal = w.pemain.position
		w.pemain.position = (KOTA + Vector3(30, 1, 2)) if w.lokasi == 4 else (DESA + Vector3(-8, 1, 26))
		tombol.text = "Kembali"
	else:
		w.pemain.position = asal
		asal = Vector3.INF
		tombol.text = "Ke Taman"

=======
func k(p: Vector3, s: Vector3, c: String, padat := false, induk: Node = self) -> Node3D:
	return w.balok(p, s, Color(c), padat, induk)

func m(mesh: Mesh, p: Vector3, c: String, nyala := 0.0, induk: Node = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	var b := StandardMaterial3D.new()
	b.albedo_color = Color(c)
	if nyala > 0.0:
		b.emission_enabled = true
		b.emission = Color(c)
		b.emission_energy_multiplier = nyala
	n.material_override = b
	n.position = p
	induk.add_child(n)
	return n

func tiang(p: Vector3, r: float, tinggi: float, c: String) -> MeshInstance3D:
	var s := CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = tinggi
	s.radial_segments = 8
	return m(s, p + Vector3.UP * tinggi / 2, c)

func bulat(p: Vector3, r: float, c: String, nyala := 0.0, induk: Node = self) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2
	s.radial_segments = 10
	s.rings = 6
	return m(s, p, c, nyala, induk)

func cincin(p: Vector3, r: float, c: String, induk: Node = self) -> MeshInstance3D:
	var s := TorusMesh.new()
	s.inner_radius = r - 0.08
	s.outer_radius = r + 0.08
	return m(s, p, c, 1.2, induk)

func papan(p: Vector3, teks: String):
	var l := Label3D.new()
	l.text = teks
	l.position = p
	l.font_size = 96
	l.outline_size = 24
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l)

func buat_bola(p: Vector3, r: float, c: String):
	awal_bola = p
	bola = RigidBody3D.new()
	bola.position = p
	bola.mass = 0.4
	bola.linear_damp = 0.6
	var bentuk := CollisionShape3D.new()
	bentuk.shape = SphereShape3D.new()
	bentuk.shape.radius = r
	bola.add_child(bentuk)
	var pantul := PhysicsMaterial.new()
	pantul.bounce = 0.6
	bola.physics_material_override = pantul
	add_child(bola)
	bulat(Vector3.ZERO, r, c, 0.0, bola)

# ---------- desa ----------
func taman_desa(c: Vector3):
	k(c + Vector3(0, -0.09, 0), Vector3(80, 0.2, 70), "5f9e45", true)
	k(c + Vector3(-8, 0.03, 20), Vector3(4, 0.06, 30), "b98a58")
	k(Vector3(130, 0.02, -58), Vector3(4, 0.06, 96), "b98a58")
	papan(c + Vector3(-8, 6, 34), "Taman Desa")
	for x in range(-40, 41, 2):
		for z in [-35, 35]:
			if z == 35 and absf(x + 8) < 6: continue
			tiang(c + Vector3(x, 0, z), 0.12, 1.3, "c2a356")
	for z in [-35, 35]:
		for x in [-27, 18]:
			k(c + Vector3(x, 0.9, z), Vector3(26 if x < 0 else 44, 0.14, 0.14), "a98a45", true)
	# Rumah pohon dengan tangga landai yang bisa dinaiki
	var r := c + Vector3(-25, 0, -15)
	tiang(r, 1.0, 8.0, "7a4f2c")
	k(r + Vector3(0, 2, 0), Vector3(1.4, 4, 1.4), "7a4f2c", true)
	for d in [Vector3(0, 9.5, 0), Vector3(-2.5, 8.5, 1), Vector3(2.5, 8.7, -1)]:
		bulat(r + d, 3.0, "4f8f3a")
	k(r + Vector3(0, 3.85, 1), Vector3(8, 0.3, 8), "a8703f", true)
	k(r + Vector3(0, 5.6, -1.8), Vector3(5, 3.2, 0.3), "c98d52", true)
	for s in [-1, 1]:
		k(r + Vector3(s * 2.4, 5.6, -0.4), Vector3(0.3, 3.2, 2.8), "c98d52", true)
		k(r + Vector3(s * 1.5, 7.6, -0.6), Vector3(3.5, 0.25, 4), "a8452f").rotation.z = -s * 0.5
		k(r + Vector3(s * 3.9, 4.6, 1), Vector3(0.15, 1.2, 8), "8a5a34", true)
	k(r + Vector3(0, 1.85, 8.4), Vector3(2.4, 0.3, 8.0), "8a5a34", true).rotation.x = 0.525
	# Ayunan tergantung di dahan
	var a := c + Vector3(-27, 0, 14)
	tiang(a, 0.7, 7.0, "7a4f2c")
	k(a + Vector3(0, 2, 0), Vector3(1, 4, 1), "7a4f2c", true)
	k(a + Vector3(4, 6.2, 0), Vector3(8, 0.45, 0.45), "7a4f2c")
	bulat(a + Vector3(0, 8, 0), 3.2, "57983f")
	for x in [3.0, 6.0]:
		var g := Node3D.new()
		g.position = a + Vector3(x, 6.0, 0)
		add_child(g)
		for s in [-0.55, 0.55]:
			k(Vector3(s, -2.5, 0), Vector3(0.07, 5.0, 0.07), "d8bc7a", false, g)
		k(Vector3(0, -5.0, 0), Vector3(1.4, 0.18, 0.55), "a8703f", false, g)
		ayunan.append(g)
	# Lapangan bola dengan gawang bambu
	var l := c + Vector3(16, 0, 9)
	k(l + Vector3(0, 0.03, 0), Vector3(32, 0.04, 22), "7fae4c")
	for z in [-11, 11]: k(l + Vector3(0, 0.07, z), Vector3(32, 0.02, 0.18), "f4efda")
	for x in [-16, 0, 16]: k(l + Vector3(x, 0.07, 0), Vector3(0.18, 0.02, 22), "f4efda")
	cincin(l + Vector3(0, 0.06, 0), 3.0, "f4efda").scale.y = 0.2
	for s in [-1, 1]:
		for z in [-3, 3]: tiang(l + Vector3(s * 16, 0, z), 0.16, 3.0, "c2a356")
		k(l + Vector3(s * 16, 3.0, 0), Vector3(0.3, 0.3, 6.4), "c2a356", true)
	buat_bola(l + Vector3(0, 1, 0), 0.4, "f5f2e8")
	# Saung bambu dan bunga
	var g2 := c + Vector3(8, 0, -22)
	k(g2 + Vector3(0, 0.5, 0), Vector3(8, 0.3, 6), "b98a50", true)
	for x in [-3.6, 3.6]:
		for z in [-2.6, 2.6]: tiang(g2 + Vector3(x, 0, z), 0.18, 3.6, "c2a356")
	for s in [-1, 1]: k(g2 + Vector3(0, 4.1, s * 1.7), Vector3(9, 0.25, 4), "8f6b3a").rotation.x = s * 0.45
	for i in 60:
		var p := c + Vector3(-37 + i % 20 * 3.9, 0.3, -32.5 if i < 20 else (-4.0 if i < 40 else 32.5))
		bulat(p, 0.28, ["ff8fb1", "ffd84d", "ffffff", "b99cff"][i % 4])

# ---------- kota masa depan ----------
func taman_kota(c: Vector3):
	k(c + Vector3(0, -0.06, 0), Vector3(80, 0.2, 55), "dbe6ee", true)
	k(c + Vector3(0, -0.04, 34), Vector3(5, 0.12, 14), "b8cbd8", true)
	for s in [-1, 1]:
		k(c + Vector3(0, 0.07, s * 27.5), Vector3(80, 0.08, 0.3), "41e6f5").material_override.emission_enabled = true
	papan(c + Vector3(0, 9, 26), "Taman Inovasi")
	# Trek lari 3 lajur
	var o := c + Vector3(-11, 0, 0)
	var titik: Array[Vector3] = []
	for i in 48:
		var a := TAU * i / 48.0
		titik.append(Vector3(signf(cos(a)) * 10.0 + cos(a) * 15.0, 0, sin(a) * 15.0))
	for i in 48:
		var p := titik[i]
		var q := titik[(i + 1) % 48]
		var seg := Node3D.new()
		seg.position = o + (p + q) / 2
		seg.rotation.y = atan2(-(q - p).z, (q - p).x)
		add_child(seg)
		var panjang := p.distance_to(q) + 0.9
		k(Vector3(0, 0.07 + (i % 2) * 0.002, 0), Vector3(panjang, 0.04, 5.4), "c8553d", false, seg)
		for j in [-2.7, -0.9, 0.9, 2.7]:
			k(Vector3(0, 0.1, j), Vector3(panjang, 0.02, 0.12), "ffffff", false, seg)
	k(o + Vector3(0, 0.12, 15), Vector3(0.5, 0.02, 5.4), "ffffff")
	# Air mancur hologram dan pohon neon di tengah trek
	tiang(o, 4.0, 0.7, "8fa9bb")
	tiang(o, 3.4, 0.8, "46c8ec")
	for i in 3:
		putar.append(cincin(o + Vector3(0, 2.2 + i * 1.1, 0), 2.4 - i * 0.6, "7df6ff"))
	for x in [-16, -10, 10, 16]:
		for z in [-6, 6]:
			tiang(o + Vector3(x, 0, z), 0.22, 3.0, "f2f7fa")
			bulat(o + Vector3(x, 3.8, z), 1.3, "5fd68a" if x < 0 else "5ab8f0", 0.35)
			cincin(o + Vector3(x, 0.4, z), 1.2, "41e6f5")
	# Lapangan basket
	var b := c + Vector3(29, 0, -12)
	k(b + Vector3(0, 0.07, 0), Vector3(20, 0.04, 14), "e08a45")
	for z in [-7, 7]: k(b + Vector3(0, 0.11, z), Vector3(20, 0.02, 0.18), "ffffff")
	for x in [-10, 0, 10]: k(b + Vector3(x, 0.11, 0), Vector3(0.18, 0.02, 14), "ffffff")
	cincin(b + Vector3(0, 0.1, 0), 2.2, "ffffff").scale.y = 0.2
	for s in [-1, 1]:
		tiang(b + Vector3(s * 10.6, 0, 0), 0.2, 4.2, "455a70")
		k(b + Vector3(s * 10.2, 4.2, 0), Vector3(0.15, 1.6, 2.6), "eaf6ff", true)
		cincin(b + Vector3(s * 9.5, 3.8, 0), 0.6, "ff7a30")
	buat_bola(b + Vector3(0, 1, 0), 0.45, "e8741e")
	# Sudut santai: bangku, lampu lengkung, menara mini
	for i in 4:
		var p := c + Vector3(20 + i * 6, 0, 16)
		k(p + Vector3(0, 0.55, 0), Vector3(3.2, 0.25, 1.1), "f4f8fb", true)
		k(p + Vector3(0, 0.35, 0), Vector3(3.0, 0.12, 1.2), "41e6f5").material_override.emission_enabled = true
		cincin(p + Vector3(0, 0.1, 5), 2.6, "7df6ff").rotation.x = PI / 2
		tiang(p + Vector3(0, 0, 9), 1.2, 6.0 + i % 2 * 3.0, "e8f2fa")
		bulat(p + Vector3(0, 6.6 + i % 2 * 3.0, 9), 1.0, "5fe8ff", 1.0)

func _process(delta: float):
	t += delta
	for i in ayunan.size():
		ayunan[i].rotation.x = sin(t * 1.6 + i * 1.3) * 0.35
	for i in putar.size():
		putar[i].rotation = Vector3(sin(t + i) * 0.3, t * (0.5 + i * 0.3), cos(t + i) * 0.3)
	tombol.visible = not w.terkunci
=======
	if bola:
		var arah: Vector3 = bola.global_position - w.pemain.global_position - Vector3.UP * 0.5
		if arah.length() < 1.3:
			arah.y = 0
			bola.apply_central_impulse((arah.normalized() + Vector3.UP * 0.35) * delta * 14.0)
		if bola.position.y < -3 or bola.position.distance_to(awal_bola) > 30:
			bola.position = awal_bola
			bola.linear_velocity = Vector3.ZERO
