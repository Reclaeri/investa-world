extends RefCounted
# Lobby dari aset Lobby.glb + efek visual
const SKALA = 45.0
const LANTAI = 0.128   # tinggi plaza pada model asli

static func bangun(dunia: Node3D):
	dunia.get_viewport().mesh_lod_threshold = 1.0
	# Saat RAM terbatas, lantai ubin dari ALAS_KODE sudah mencakup plaza.
	if not dunia.lobi_ringan:
		var model: Node3D = load("res://aset/lobby/Lobby.glb").instantiate()
		model.scale = Vector3.ONE * SKALA
		model.position.y = -LANTAI * SKALA
		dunia.add_child(model)
		for m in model.find_children("*", "MeshInstance3D", true, false):
			var asli = m.mesh.surface_get_material(0)
			var sh = bahan_shader(LANTAI_KODE)
			sh.set_shader_parameter("tekstur", asli.albedo_texture)
			m.material_override = sh
	kota(dunia)
	# alas utuh di bawah model supaya tidak ada bagian tembus ke langit
	var alas = PlaneMesh.new()
	alas.size = Vector2(110, 110)
	kotak(dunia, Vector3(0, -0.06, 0), Vector3.ONE, bahan_shader(ALAS_KODE)).mesh = alas
	load("res://scripts/lobby/taman.gd").bangun(dunia)
	# kilau melayang, daun berguguran
	partikel(dunia, Vector3(0, 4, 0), Color("ffe680"), 160, 6.0, Vector3(0, 0.15, 0), 0.5, 180.0, 0.07, Vector3(28, 3, 28))
	partikel(dunia, Vector3(0, 12, 0), Color("ff9ec4"), 90, 9.0, Vector3(0.3, -1.1, 0), 0.6, 180.0, 0.12, Vector3(25, 1, 25))

static func partikel(induk: Node3D, pos: Vector3, warna: Color, jumlah: int, umur: float, gravitasi: Vector3, laju: float, sebar: float, ukuran: float, kotak := Vector3.ZERO):
	var p = CPUParticles3D.new()
	p.position = pos
	p.amount = jumlah
	p.lifetime = umur
	p.preprocess = umur
	p.gravity = gravitasi
	p.direction = Vector3.UP
	p.spread = sebar
	p.initial_velocity_min = laju * 0.5
	p.initial_velocity_max = laju
	if kotak != Vector3.ZERO:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = kotak
	var bola = SphereMesh.new()
	bola.radius = ukuran
	bola.height = ukuran * 2
	bola.radial_segments = 6
	bola.rings = 3
	var bahan = StandardMaterial3D.new()
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bahan.albedo_color = warna
	bahan.emission_enabled = true
	bahan.emission = warna
	bahan.emission_energy_multiplier = 1.5
	bola.material = bahan
	p.mesh = bola
	induk.add_child(p)

const UMUM = """shader_type spatial;
varying vec3 w; varying vec3 n;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; n = normalize(mat3(MODEL_MATRIX) * NORMAL); }
"""
# model asli: gedung tepi (yang bentuknya meleleh) dibuang, lantai diberi motif ubin + butiran
const LANTAI_KODE = """uniform sampler2D tekstur : source_color, filter_linear_mipmap_anisotropic;
void fragment() {
	if (w.y > 0.12 || max(abs(w.x), abs(w.z)) > 20.8 || min(abs(w.x), abs(w.z)) > 13.0) discard;   // ornamen lama diganti mesh halus
	vec3 c = texture(tekstur, UV, -0.7).rgb;
	float butir = acak(floor(w.xz * 14.0) + floor(w.y * 14.0)) - 0.5;
	float halus = 1.0 - smoothstep(10.0, 35.0, length(VERTEX));
	c *= 1.0 + butir * 0.14 * halus;
	if (w.y < 0.4 && n.y > 0.8 && length(c - vec3(dot(c, vec3(0.333)))) < 0.18) {
		vec2 u = w.xz / 1.6;
		u.x += mod(floor(u.y), 2.0) * 0.5;
		vec2 f = abs(fract(u) - 0.5);
		c *= (0.93 + 0.12 * acak(floor(u))) * (1.0 - 0.22 * smoothstep(0.46, 0.49, max(f.x, f.y)));
		vec2 tepi = sign(fract(u) - 0.5) * smoothstep(vec2(0.38), vec2(0.49), f);
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(-tepi.x, 0.0, -tepi.y) * 0.08);
	}
	ALBEDO = c;
	ROUGHNESS = clamp(0.82 + butir * 0.08, 0.76, 0.9);
}"""
const ALAS_KODE = """void fragment() {
	vec2 a = abs(w.xz);
	vec2 u = w.xz / 1.6;
	u.x += mod(floor(u.y), 2.0) * 0.5;
	vec2 f = abs(fract(u) - 0.5);
	float nat = 1.0 - 0.22 * smoothstep(0.46, 0.49, max(f.x, f.y));
	vec3 c = vec3(0.82, 0.74, 0.64) * (0.94 + 0.1 * acak(floor(u))) * nat;
	float tepi = max(a.x, a.y);
	float samping = min(a.x, a.y);
	if (tepi <= 20.8 && samping <= 13.0) {
		vec2 nat_normal = sign(fract(u) - 0.5) * smoothstep(vec2(0.38), vec2(0.49), f);
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(-nat_normal.x, 0.0, -nat_normal.y) * 0.08);
	}
	float sepanjang = a.x > a.y ? w.z : w.x;
	float halus2 = acak(floor(w.xz * 18.0));
	if (tepi > 20.8) {
		// aspal berbutir dengan bekas ban
		c = vec3(0.34, 0.35, 0.39) * (0.88 + 0.2 * halus2 + 0.08 * acak(floor(w.xz * 0.9)));
		for (int i = 0; i < 2; i++) {
			float pusat = i == 0 ? 22.5 : 25.3;
			c *= 1.0 - 0.14 * (1.0 - smoothstep(0.1, 0.4, abs(abs(tepi - pusat) - 0.8)));
		}
		float u = (a.x > a.y ? w.z * sign(w.x) : -w.x * sign(w.z));   // jarak sepanjang jalan
		if (abs(abs(tepi - 23.9) - 0.16) < 0.07 && samping < 20.8) c = vec3(1.0, 0.78, 0.12);   // garis ganda kuning
		if (abs(tepi - 21.25) < 0.07 || abs(tepi - 26.6) < 0.07) c = vec3(0.92);
		for (int i = 0; i < 2; i++) {   // panah arah lajur
			float pusat = i == 0 ? 22.5 : 25.3;
			float t = (abs(u) - 10.0) * sign(u) * (i == 0 ? 1.0 : -1.0);
			float l = abs(tepi - pusat);
			if ((t > -1.2 && t < 0.2 && l < 0.12) || (t >= 0.2 && t < 1.2 && l < (1.2 - t) * 0.55)) c = vec3(0.92);
		}
		if (samping > 3.5 && samping < 3.9 && tepi < 26.6) c = vec3(0.95);   // garis berhenti
		if (samping < 3.0 && fract(samping / 1.1) < 0.55) c = vec3(0.95) * (0.92 + 0.08 * halus2);   // zebra cross
		if (length(vec2(abs(u) - 16.0, tepi - 22.5)) < 0.7) c = vec3(0.15) * (1.0 + step(0.5, fract(u * 4.0)));   // tutup got
		if (tepi > 27.0 || tepi < 21.0) {   // trotoar paving
			vec2 q = w.xz / 0.9;
			vec2 g = abs(fract(q) - 0.5);
			c = vec3(0.78, 0.68, 0.6) * (0.85 + 0.2 * acak(floor(q)) + 0.06 * halus2) * (1.0 - 0.25 * step(0.45, max(g.x, g.y)));
		}
	} else if (samping > 13.0) {
		c = vec3(0.3, 0.55, 0.22) * (0.8 + 0.4 * acak(floor(w.xz * 7.0)));
	}
	if (tepi > 33.0) {   // taman luar
		c = vec3(0.32, 0.6, 0.24) * (0.82 + 0.3 * acak(floor(w.xz * 6.0)) + 0.1 * acak(floor(w.xz * 0.7)));
		if (samping < 2.5 || abs(tepi - 41.0) < 1.4) c = vec3(0.83, 0.74, 0.62) * (0.9 + 0.15 * acak(floor(w.xz * 1.3)));
	}
	ALBEDO = c;
	// Batu plaza, aspal dan rumput punya respons cahaya yang berbeda.
	float kasar = tepi > 20.8 ? 0.94 : 0.84;
	if (samping > 13.0 && tepi <= 20.8 || tepi > 33.0) kasar = 0.98;
	ROUGHNESS = clamp(kasar + (halus2 - 0.5) * 0.06, 0.0, 1.0);
}"""
# dinding gedung baru: bata + jendela berbingkai
const GEDUNG_KODE = """uniform vec3 warna : source_color;
void fragment() {
	vec2 u = vec2(abs(n.x) > 0.5 ? w.z : w.x, w.y);
	vec2 b = u * vec2(1.6, 3.2);
	b.x += mod(floor(b.y), 2.0) * 0.5;
	vec3 c = warna * (0.9 + 0.16 * acak(floor(b)));
	if (fract(b.x) < 0.05 || fract(b.y) < 0.1) c = warna * 1.12;
	vec2 j = fract(u / vec2(2.4, 3.0)) - 0.5;
	ROUGHNESS = 0.85;
	if (abs(n.y) < 0.5 && w.y > 0.8 && abs(j.x) < 0.28 && abs(j.y) < 0.3) {
		c = vec3(0.95);
		if (abs(j.x) < 0.23 && abs(j.y) < 0.25 && abs(j.x) > 0.012) {
			c = mix(vec3(0.12, 0.28, 0.45), vec3(0.45, 0.7, 0.9), j.y + 0.5);
			ROUGHNESS = 0.2;
		}
	}
	ALBEDO = c;
}"""

static func bahan_shader(kode: String) -> ShaderMaterial:
	var b = ShaderMaterial.new()
	b.shader = Shader.new()
	b.shader.code = UMUM + kode
	return b

static func kota(dunia: Node3D):
	var r = RandomNumberGenerator.new()
	r.seed = 7
	var warna = ["f2b9a0", "a9cbe8", "f6dc9a", "bfe0b8", "d9c2ea", "f4ede0"]
	var atap = ["c65a46", "3f6f9e", "b9783a", "4c8a5a"]
	var cat_gedung = bahan_shader(GEDUNG_KODE)
	var palet = []
	for kode in warna:
		var cat = cat_gedung.duplicate()
		cat.set_shader_parameter("warna", Color(kode))
		palet.append(cat)
	for sisi in 4:
		var poros = Node3D.new()
		poros.rotation.y = sisi * PI / 2
		dunia.add_child(poros)
		# tembok pembatas tak terlihat
		var badan = StaticBody3D.new()
		var k = CollisionShape3D.new()
		k.shape = BoxShape3D.new()
		k.shape.size = Vector3(98, 20, 1)
		k.position = Vector3(0, 10, -48)
		badan.add_child(k)
		poros.add_child(badan)
		for i in range(-6, 7):
			var t = r.randf_range(7, 13)
			var bahan = palet[r.randi() % palet.size()]
			var warna_atap = Color(atap[r.randi() % atap.size()])
			var x = i * 7.4
			kotak(poros, Vector3(x, t / 2, -52), Vector3(7, t, 7), bahan)
			kotak(poros, Vector3(x, t + 0.15, -52), Vector3(7.5, 0.3, 7.5), polos(Color.WHITE))
			var limas = CylinderMesh.new()
			limas.top_radius = 0
			limas.bottom_radius = 5.2
			limas.height = 3
			limas.radial_segments = 4
			var a = kotak(poros, Vector3(x, t + 1.8, -52), Vector3.ONE, polos(warna_atap))
			a.mesh = limas
			a.rotation.y = PI / 4
			kotak(poros, Vector3(x, 3.1, -48.2), Vector3(4.5, 0.25, 1.4), polos(warna_atap))
	# pinggiran jalan (kerb belang) dan lampu jalan
	for sisi in 4:
		var poros = Node3D.new()
		poros.rotation.y = sisi * PI / 2
		dunia.add_child(poros)
		for i in 46:
			var x = -26.55 + i * 1.18
			var belang = polos(Color("f4f4f0") if i % 2 == 0 else Color("e0483f"))
			if absf(x) > 3.4:
				kotak(poros, Vector3(x, 0.06, -27.05), Vector3(1.16, 0.22, 0.3), belang)
				if absf(x) < 20.4:
					kotak(poros, Vector3(x, 0.03, -20.95), Vector3(1.16, 0.16, 0.22), polos(Color("d9d4c8")))
		for x in [-18.0, -6.0, 6.0, 18.0]:
			var besi = polos(Color("2f3b4f"))
			kotak(poros, Vector3(x, 2.6, -28.2), Vector3(0.22, 5.2, 0.22), besi)
			kotak(poros, Vector3(x, 5.2, -27.5), Vector3(0.18, 0.18, 1.6), besi)
			var lampu = polos(Color("fff2b0"))
			lampu.emission_enabled = true
			lampu.emission = Color("ffe680")
			kotak(poros, Vector3(x, 5.02, -26.8), Vector3(0.6, 0.22, 0.5), lampu)
	# taman luar: pohon dan bangku
	var kayu = preload("res://scripts/lobby/taman.gd").mat(Color("8a5a34"), 0.9, 0.0, 0.0, true, true)
	var daun = polos(Color("4fb043"))
	var bulat = SphereMesh.new()
	bulat.radius = 1.8
	bulat.height = 3.4
	for sisi in 4:
		var poros = Node3D.new()
		poros.rotation.y = sisi * PI / 2
		dunia.add_child(poros)
		for x in [-33.0, -23.0, -13.0, 13.0, 23.0, 33.0]:
			kotak(poros, Vector3(x, 1.5, -36.5), Vector3(0.6, 3, 0.6), kayu)
			for d in [Vector3(0, 4, 0), Vector3(0.9, 3.4, 0.4), Vector3(-0.9, 3.5, -0.3)]:
				kotak(poros, Vector3(x, 0, -36.5) + d, Vector3.ONE, daun).mesh = bulat
			load("res://scripts/lobby/taman.gd").padat(poros, Vector3(x, 1.5, -36.5), Vector3(0.8, 3, 0.8))
		for x in [-18.0, -8.0, 8.0, 18.0]:
			var tempat = Marker3D.new()
			tempat.position = Vector3(x, 0, -34.1)
			tempat.add_to_group("kursi")
			poros.add_child(tempat)
			kotak(poros, Vector3(x, 0.55, -34.2), Vector3(2.6, 0.18, 0.8), kayu)
			kotak(poros, Vector3(x, 1.1, -34.6), Vector3(2.6, 0.6, 0.15), kayu)
			for k in [-1.1, 1.1]:
				kotak(poros, Vector3(x + k, 0.25, -34.2), Vector3(0.15, 0.5, 0.7), polos(Color("2f3b4f")))
			load("res://scripts/lobby/taman.gd").padat(poros, Vector3(x, 0.5, -34.3), Vector3(2.6, 1, 0.9))
	# awan bergerak
	for i in 14:
		var awan = Node3D.new()
		awan.position = Vector3(r.randf_range(-90, 90), r.randf_range(30, 45), r.randf_range(-90, 90))
		dunia.add_child(awan)
		for j in 4:
			var bola = kotak(awan, Vector3(j * 3.0, r.randf_range(-0.5, 0.8), 0), Vector3.ONE, polos(Color(1, 1, 1), true))
			bola.mesh = SphereMesh.new()
			bola.mesh.radial_segments = 16
			bola.mesh.rings = 8
			bola.mesh.radius = r.randf_range(2, 3.2)
			bola.mesh.height = bola.mesh.radius * 1.3
		awan.create_tween().set_loops().tween_property(awan, "position:x", 24.0, 30.0).as_relative()

static func polos(warna: Color, terang := false) -> StandardMaterial3D:
	var b = StandardMaterial3D.new()
	b.albedo_color = warna
	if terang:
		b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return b

static func kotak(induk: Node, pos: Vector3, ukuran: Vector3, bahan: Material) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = ukuran
	m.material_override = bahan
	m.position = pos
	induk.add_child(m)
	return m
