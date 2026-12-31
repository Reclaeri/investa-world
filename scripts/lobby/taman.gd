extends RefCounted
# Air mancur, pohon, pagar tanaman, lampu, pagar besi, dan mobil (semua mesh halus)
const Mobil = preload("res://scripts/lobby/mobil.gd")

static func mat(warna: Color, kasar := 0.8, logam := 0.0, nyala := 0.0, butir := false, relief := false) -> StandardMaterial3D:
	var b = StandardMaterial3D.new()
	b.albedo_color = warna
	b.roughness = kasar
	b.metallic = logam
	if nyala > 0:
		b.emission_enabled = true
		b.emission = warna
		b.emission_energy_multiplier = nyala
	if butir:   # tekstur daun / batu
		var t = NoiseTexture2D.new()
		t.width = 128
		t.height = 128
		t.seamless = true
		t.noise = FastNoiseLite.new()
		t.noise.frequency = 0.24
		var g = Gradient.new()
		g.set_color(0, Color(0.55, 0.55, 0.55))
		g.set_color(1, Color.WHITE)
		t.color_ramp = g
		b.albedo_texture = t
		b.uv1_triplanar = true
		b.uv1_world_triplanar = true
		b.uv1_scale = Vector3.ONE * 0.5
		if relief:
			# Relief dan variasi kekasaran memakai noise yang sama dengan warna batu.
			var normal := NoiseTexture2D.new()
			normal.width = 128
			normal.height = 128
			normal.seamless = true
			normal.noise = t.noise
			normal.as_normal_map = true
			normal.bump_strength = 1.0
			b.normal_enabled = true
			b.normal_texture = normal
			b.normal_scale = 0.25
			var rough := NoiseTexture2D.new()
			rough.width = 128
			rough.height = 128
			rough.seamless = true
			rough.noise = t.noise
			var rentang := Gradient.new()
			rentang.set_color(0, Color(0.8, 0.8, 0.8))
			rentang.set_color(1, Color.WHITE)
			rough.color_ramp = rentang
			b.roughness_texture = rough
	return b

static func pasang(induk: Node, mesh: Mesh, pos: Vector3, bahan: Material) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	m.material_override = bahan
	induk.add_child(m)
	return m

static func pasang_berulang(induk: Node3D, mesh: Mesh, bahan: Material, posisi: Array[Vector3]):
	var data := MultiMesh.new()
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.mesh = mesh
	data.instance_count = posisi.size()
	for i in posisi.size():
		data.set_instance_transform(i, Transform3D(Basis.IDENTITY, posisi[i]))
	var hasil := MultiMeshInstance3D.new()
	hasil.multimesh = data
	hasil.material_override = bahan
	induk.add_child(hasil)

static func silinder(r: float, t: float, atas := -1.0) -> CylinderMesh:
	var c = CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if atas < 0 else atas
	c.height = t
	c.radial_segments = 48
	return c

static func bola(r: float) -> SphereMesh:
	var s = SphereMesh.new()
	s.radius = r
	s.height = r * 2
	s.radial_segments = 24
	s.rings = 12
	return s

# kotak bersudut bulat
static func bulat(ukuran: Vector3, r: float) -> ArrayMesh:
	var a = bola(1.0).get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var h = ukuran / 2 - Vector3.ONE * r
	for i in v.size():
		var n = v[i].normalized()
		v[i] = n * r + n.sign() * h
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TANGENT] = null
	var m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

static func padat(induk: Node, pos: Vector3, ukuran: Vector3):
	var s = StaticBody3D.new()
	var k = CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = ukuran
	s.position = pos
	s.add_child(k)
	induk.add_child(s)

static func bangun(dunia: Node3D):
	padat(dunia, Vector3(0, -0.5, 0), Vector3(110, 1, 110))   # lantai
	var batu = mat(Color("efe6d6"), 0.85, 0.0, 0.0, true, true)
	var air = shader(AIR)
	var hijau = mat(Color("5cbf45"), 0.9, 0.0, 0.0, true)
	var hijau2 = mat(Color("3f9e3a"), 0.9, 0.0, 0.0, true)
	var kayu = mat(Color("8a5a34"), 0.9, 0.0, 0.0, true, true)
	var besi = mat(Color("2f3b4f"), 0.35, 0.7)
	# Air mancur dan seluruh efeknya memakai skala yang sama.
	var mancur = Node3D.new()
	mancur.name = "AirMancur"
	mancur.scale = Vector3.ONE * 0.72
	dunia.add_child(mancur)
	pasang(mancur, silinder(8.3, 0.8), Vector3(0, 0.4, 0), batu)
	pasang(mancur, silinder(7.6, 0.1), Vector3(0, 0.82, 0), air)
	var bibir = TorusMesh.new()
	bibir.inner_radius = 7.6
	bibir.outer_radius = 8.5
	bibir.rings = 96
	pasang(mancur, bibir, Vector3(0, 0.95, 0), batu)
	pasang(mancur, silinder(1.6, 3.2, 1.0), Vector3(0, 2.4, 0), batu)
	pasang(mancur, silinder(1.2, 0.8, 3.2), Vector3(0, 4.2, 0), batu)
	pasang(mancur, silinder(2.9, 0.1), Vector3(0, 4.62, 0), air)
	pasang(mancur, silinder(0.45, 1.8, 0.25), Vector3(0, 5.4, 0), batu)
	pasang(mancur, bola(0.5), Vector3(0, 6.4, 0), mat(Color("ffd23f"), 0.25, 0.8))
	air_mancur(mancur)
	var s = StaticBody3D.new()
	var k = CollisionShape3D.new()
	k.shape = CylinderShape3D.new()
	k.shape.radius = 8.5
	k.shape.height = 1.4
	k.position.y = 0.7
	s.add_child(k)
	mancur.add_child(s)
	var r = RandomNumberGenerator.new()
	r.seed = 3
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			# pagar tanaman bentuk L + bunga
			for arah in [Vector3(1, 0, 0), Vector3(0, 0, 1)]:
				var tengah = Vector3(sx * (19 if arah.x == 0 else 13.8), 0.6, sz * (19 if arah.z == 0 else 13.8))
				var uk = Vector3(11.4, 1.2, 1.3) if arah.x else Vector3(1.3, 1.2, 11.4)
				pasang(dunia, bulat(uk, 0.45), tengah, hijau2)
				padat(dunia, tengah, uk)
				for i in 9:
					var f = tengah + arah * (i - 4) * 1.2 + Vector3(r.randf_range(-0.3, 0.3), 0.6, r.randf_range(-0.3, 0.3))
					pasang(dunia, bola(0.18), f, mat([Color("ff6f91"), Color("ffd23f"), Color.WHITE][i % 3], 0.6, 0.0, 0.2))
			# pohon
			var p = Vector3(sx * 15.3, 0, sz * 15.3)
			pasang(dunia, silinder(0.5, 3.4, 0.32), p + Vector3(0, 1.7, 0), kayu)
			padat(dunia, p + Vector3(0, 1.7, 0), Vector3(1, 3.4, 1))
			for d in [[Vector3(0, 4.6, 0), 2.1], [Vector3(1.4, 3.9, 0.3), 1.3], [Vector3(-1.3, 4.0, -0.4), 1.4], [Vector3(0.2, 3.9, 1.4), 1.2], [Vector3(-0.2, 4.1, -1.4), 1.2], [Vector3(0.3, 6.0, 0), 1.3]]:
				pasang(dunia, bola(d[1]), p + d[0], hijau)
			# lampu taman
			var l = Vector3(sx * 12.4, 0, sz * 12.4)
			pasang(dunia, silinder(0.22, 4.4, 0.12), l + Vector3(0, 2.2, 0), besi)
			pasang(dunia, bola(0.45), l + Vector3(0, 4.7, 0), mat(Color("fff0b0"), 0.3, 0.0, 1.6))
			padat(dunia, l + Vector3(0, 2.2, 0), Vector3(0.5, 4.4, 0.5))
	# Pagar: geometri berulang digambar per sisi, collision tetap terpisah.
	var mesh_tiang = silinder(0.11, 1.1)
	var mesh_ujung = bola(0.18)
	var emas = mat(Color("ffd23f"), 0.3, 0.8)
	for sisi in 4:
		var poros = Node3D.new()
		poros.rotation.y = sisi * PI / 2
		dunia.add_child(poros)
		var titik_tiang: Array[Vector3] = []
		var titik_ujung: Array[Vector3] = []
		for arah in [-1, 1]:
			for i in 9:
				var x = arah * (6.0 + i * 1.6)
				titik_tiang.append(Vector3(x, 0.55, -20.4))
				titik_ujung.append(Vector3(x, 1.2, -20.4))
			for y in [0.55, 0.95]:
				pasang(poros, bulat(Vector3(12.8, 0.1, 0.1), 0.05), Vector3(arah * 12.4, y, -20.4), besi)
			padat(poros, Vector3(arah * 12.4, 0.55, -20.4), Vector3(12.8, 1.1, 0.25))
		pasang_berulang(poros, mesh_tiang, besi, titik_tiang)
		pasang_berulang(poros, mesh_ujung, emas, titik_ujung)
	# mobil: 2 lajur berlawanan arah
	var cat = ["e8483f", "2f8be0", "ffc02e", "35b36b", "9a6ae0", "ff7fa8", "f4f4f4", "ff8a2a"]
	for i in 8:
		var m = Mobil.new()
		m.lajur = i % 2
		m.awal = (i / 2) * 0.25 + 0.12 * (i % 2)
		m.warna = Color(cat[i])
		dunia.add_child(m)

# permukaan kolam: riak dari tengah, kilau, dan buih
const AIR = """shader_type spatial;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float d = length(w.xz);
	float riak = sin(d * 5.0 - TIME * 5.0) * 0.5 + sin(w.x * 3.1 + TIME * 2.0) * sin(w.z * 2.7 - TIME * 1.6);
	vec2 q = w.xz + vec2(sin(w.z * 1.3 + TIME), sin(w.x * 1.7 - TIME * 0.8)) * 0.9;
	float kilau = smoothstep(0.93, 1.0, 1.0 - abs(sin(q.x * 2.1 + TIME) + sin(q.y * 2.4 - TIME * 1.3) + sin((q.x + q.y) * 1.5)) * 0.5) * 0.45;
	float buih = (1.0 - smoothstep(0.0, 0.9, abs(d - 3.1 - 0.15 * riak))) * step(w.y, 2.0);
	ALBEDO = mix(vec3(0.05, 0.38, 0.62), vec3(0.3, 0.75, 0.9), 0.5 + 0.3 * riak);
	ALBEDO = mix(ALBEDO, vec3(1.0), clamp(kilau + buih * 0.8, 0.0, 1.0));
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(cos(d * 5.0 - TIME * 5.0) * w.x / max(d, 0.1), 0.0, cos(d * 5.0 - TIME * 5.0) * w.z / max(d, 0.1), 0.0)).xyz * 0.25);
	ROUGHNESS = 0.08;
	METALLIC = 0.1;
}"""
# tirai air jatuh dari mangkuk atas
const TIRAI = """shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, depth_draw_never;
void fragment() {
	float kolom = floor(UV.x * 160.0);
	float acak = fract(sin(kolom * 91.7) * 437.5);
	float alir = fract(UV.y * 6.0 - TIME * (2.2 + acak) + acak);
	ALBEDO = mix(vec3(0.55, 0.85, 1.0), vec3(1.0), alir);
	ALPHA = (0.18 + 0.55 * alir * acak) * step(UV.y, 0.5) * 1.0;
}"""

static func shader(kode: String) -> ShaderMaterial:
	var b = ShaderMaterial.new()
	b.shader = Shader.new()
	b.shader.code = kode
	return b

static func tetes(induk: Node3D, pos: Vector3, jumlah: int, umur: float, arah: Vector3, sebar: float, laju: float, r: float, cincin := 0.0) -> CPUParticles3D:
	var p = CPUParticles3D.new()
	p.position = pos
	p.amount = jumlah
	p.lifetime = umur
	p.preprocess = umur
	p.direction = arah
	p.spread = sebar
	p.initial_velocity_min = laju * 0.9
	p.initial_velocity_max = laju
	p.gravity = Vector3(0, -12, 0)
	p.particle_flag_align_y = true
	p.scale_amount_min = 0.5
	if cincin > 0:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		p.emission_ring_axis = Vector3.UP
		p.emission_ring_radius = cincin
		p.emission_ring_inner_radius = cincin - 0.3
		p.emission_ring_height = 0.05
	var m = bola(r)
	m.height = r * 6   # tetesan memanjang
	m.radial_segments = 6
	m.rings = 3
	var b = mat(Color(0.82, 0.95, 1.0, 0.75), 0.1, 0.0, 0.5)
	b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = b
	p.mesh = m
	induk.add_child(p)
	return p

static func air_mancur(dunia: Node3D):
	var tirai = silinder(3.05, 3.8, 2.9)
	tirai.cap_top = false
	tirai.cap_bottom = false
	pasang(dunia, tirai, Vector3(0, 2.72, 0), shader(TIRAI))
	# semburan puncak
	tetes(dunia, Vector3(0, 6.8, 0), 260, 1.2, Vector3.UP, 14.0, 7.0, 0.06)
	# 12 pancuran melengkung dari tepi ke tengah
	for i in 12:
		var a = i * TAU / 12
		var luar = Vector3(cos(a), 0, sin(a))
		tetes(dunia, luar * 7.3 + Vector3(0, 1.1, 0), 60, 0.95, -luar * 0.55 + Vector3.UP, 2.0, 6.5, 0.07)
	# cipratan di kolam
	tetes(dunia, Vector3(0, 0.95, 0), 220, 0.45, Vector3.UP, 35.0, 3.0, 0.045, 3.3)
