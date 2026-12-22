extends "res://main.gd"
# Kindness Village: Misi 7 Village Helper, 8 Teamwork Rescue, 9 Friendship Festival.
# Tiap langkah: [instruksi, jenis, [[nama, posisi, tujuan]], warna]
# jenis: ambil = tekan F, kerja = tahan F, bawa = angkat lalu antar, ritme = ketuk irama

const RUMAH = preload("res://kindness/rumah.glb")
const BALAI = preload("res://kindness/balai.glb")
const JEMBATAN = preload("res://kindness/jembatan.glb")
const FESTIVAL = preload("res://kindness/festival.glb")
const NPC_POS = Vector3(3, 0, -8)
const NAMA = ["Village Helper", "Teamwork Rescue", "The Friendship Festival"]
const CERITA = [
	"Pak Lurah: Beberapa warga sedang kesulitan. Maukah kamu membantu mereka satu per satu?",
	"Pak Lurah: Hujan deras merusak jembatan! Warga tidak bisa menyeberang. Ayo bekerja sama.",
	"Pak Lurah: Kita akan mengadakan festival persahabatan, tapi persiapannya belum selesai."]

# jalan desa: [x1, z1, x2, z2]
const JALAN = [[0, 58, 0, 14], [0, 14, -1, 2], [-1, 2, 2, -13], [0, 9, 9, 10], [9, 10, 23, 13], [23, 13, 23.5, 11],
	[0, 3, -10, 5], [-10, 5, -20, 8], [-20, 8, -20, 11], [-20, 8, -36, 6], [-36, 6, -44, -7], [-36, 6, -43, 25],
	[0, 26, 16, 30], [16, 30, 31, 22], [31, 22, 45, 17], [0, 40, -23, 42], [23.5, -15, 23, -30], [23, -30, 27, -39],
	[23, -30, -6, -38], [23, -30, 34, -20], [-36, 6, -78, -28],
	[45, 17, 58.5, 36.2], [58.5, 36.2, 84, 39], [0, 58, 2.3, 71.5], [2.3, 71.5, 6, 100], [34, -20, 55.4, -40], [55.4, -40, 84, -45]]
# jembatan kayu: [nomor ruas sungai, posisi di ruas 0..1]
const TITIAN = [[2, 0.5], [4, 0.5], [8, 0.4]]
# sungai besar: menyambung sungai jembatan, lalu memeluk desa di timur dan selatan
const SUNGAI_ALUR = [[35.3, 0.35, 56, 0.35], [56, 0.35, 68, 18], [68, 18, 64, 56], [64, 56, 36, 76], [36, 76, -30, 82],
	[-30, 82, -110, 74], [-110, 74, -200, 80], [56, 0.35, 66, -22], [66, -22, 58, -70], [58, -70, 40, -110], [40, -110, 40, -200]]
# bukit: [x, z, jari-jari, tinggi]
const BUKIT = [[-78, -28, 30, 16], [-74, 36, 28, 12], [-45, -80, 32, 17], [8, -82, 30, 13]]
# area tanpa rumput: bangunan, diorama, panggung, kebun
const KOSONG = [Rect2(-7, -25, 14, 13), Rect2(-28, -14, 16, 20), Rect2(9, -15, 26, 26), Rect2(-30, 11, 20, 14), Rect2(35, -29, 16, 13), Rect2(78, 42, 9, 8), Rect2(8, 96, 9, 8), Rect2(78, -55, 9, 8)]
const TANAH = """shader_type spatial;
uniform vec4 jalan[27];
uniform vec4 sungai[11];
varying vec3 w;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float halus(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acak(i), acak(i + vec2(1, 0)), f.x), mix(acak(i + vec2(0, 1)), acak(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz;
	float d = 999.0;
	for (int i = 0; i < 27; i++) {
		vec2 a = jalan[i].xy; vec2 b = jalan[i].zw - a;
		d = min(d, length(p - a - b * clamp(dot(p - a, b) / dot(b, b), 0.0, 1.0)));
	}
	d += (halus(p * 1.3) - 0.5) * 1.1;
	vec3 rumput = vec3(0.25, 0.45, 0.10) * (0.93 + 0.14 * halus(p * vec2(14.0, 6.0)));
	vec3 tanah = mix(vec3(0.55, 0.39, 0.22), vec3(0.72, 0.55, 0.33), halus(p * 0.7));
	tanah *= 0.9 + 0.2 * halus(p * 9.0);
	tanah *= 1.0 - 0.13 * (1.0 - smoothstep(0.15, 0.35, abs(d - 0.95)));
	vec2 sel = floor(p * 3.0);
	float batu = step(0.86, acak(sel)) * (1.0 - smoothstep(0.18, 0.3, length(fract(p * 3.0) - 0.5)));
	tanah = mix(tanah, vec3(0.62, 0.58, 0.5) * (0.8 + 0.4 * acak(sel + 3.0)), batu);
	ALBEDO = mix(pow(tanah, vec3(1.35)), rumput, smoothstep(1.8, 2.3, d));
	ROUGHNESS = 1.0;
	float s = length(p - vec2(8.0, 0.35)) + 1.0;
	for (int i = 0; i < 11; i++) {
		vec2 a = sungai[i].xy; vec2 b = sungai[i].zw - a;
		s = min(s, length(p - a - b * clamp(dot(p - a, b) / dot(b, b), 0.0, 1.0)));
	}
	s += (halus(p * 0.6) - 0.5) * 0.7;
	if (s < 7.0) ALBEDO = vec3(0.50, 0.38, 0.18) * (0.85 + 0.3 * halus(p * 5.0));
	if (s < 5.5) {
		vec2 q = p * vec2(0.7, 1.5) + vec2(-TIME * 1.6, 0.0);
		float n = halus(q) * 0.6 + halus(q * 2.1 + vec2(-TIME, TIME * 0.4)) * 0.4;
		float kilau = smoothstep(0.70, 0.76, n) * (1.0 - smoothstep(0.76, 0.84, n));
		float buih = smoothstep(4.5, 5.4, s) * smoothstep(0.42, 0.62, halus(p * 2.5 + vec2(-TIME * 1.5, 0.0)));
		ALBEDO = mix(mix(vec3(0.04, 0.26, 0.40), vec3(0.14, 0.55, 0.66), n), vec3(0.85, 0.95, 1.0), clamp(kilau * 0.8 + buih, 0.0, 1.0));
		ROUGHNESS = 0.12;
	}
}"""

const HELAI = """shader_type spatial;
render_mode cull_disabled;
void fragment() {
	ALBEDO = vec3(0.25, 0.45, 0.10) * COLOR.r;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ROUGHNESS = 1.0;
}"""
# diorama jembatan: piksel hijau disamakan dengan rumput desa, piksel biru jadi air mengalir
const SUNGAI = """shader_type spatial;
uniform sampler2D tekstur : source_color, filter_linear_mipmap_anisotropic;
varying vec3 lokal; varying vec3 w;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float halus(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acak(i), acak(i + vec2(1, 0)), f.x), mix(acak(i + vec2(0, 1)), acak(i + vec2(1, 1)), f.x), f.y);
}
float riak(vec2 p) { return halus(p + vec2(-TIME * 1.6, 0.0)) * 0.6 + halus(p * 2.1 + vec2(-TIME * 2.6, TIME * 0.4)) * 0.4; }
void vertex() { lokal = VERTEX; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(tekstur, UV).rgb;
	ROUGHNESS = 0.9;
	ALBEDO = c;
	if (lokal.y < -0.1 && c.b > c.r * 1.3 && c.b > c.g * 0.95) {
		vec2 p = w.xz * vec2(0.7, 1.5);
		float n = riak(p);
		vec3 air = mix(vec3(0.04, 0.26, 0.40), vec3(0.14, 0.55, 0.66), n);
		float kilau = smoothstep(0.70, 0.76, n) * (1.0 - smoothstep(0.76, 0.84, n));
		float tepi = min(abs(w.z + 5.0), abs(w.z - 5.6));
		float buih = (1.0 - smoothstep(0.1, 1.1, tepi)) * smoothstep(0.42, 0.62, riak(w.xz * 2.5));
		ALBEDO = mix(air, vec3(0.85, 0.95, 1.0), clamp(kilau * 0.8 + buih, 0.0, 1.0));
		float dx = riak(p + vec2(0.15, 0.0)) - n;
		float dz = riak(p + vec2(0.0, 0.15)) - n;
		NORMAL = normalize((VIEW_MATRIX * vec4(-dx * 2.0, 1.0, -dz * 2.0, 0.0)).xyz);
		ROUGHNESS = 0.12;
		EMISSION = vec3(kilau * (0.4 + 0.4 * sin(TIME * 4.0 + w.x * 3.0)));
	} else if (lokal.y < -0.1 && c.g > c.r * 1.08 && c.g > c.b * 1.15) {
		ALBEDO = vec3(0.25, 0.45, 0.10) * (0.93 + 0.14 * halus(w.xz * vec2(14.0, 6.0)));
	}
}"""

static var misi_ke := 0          # misi yang sudah tamat
var aktif := false
var langkah: Array = []
var ke := 0
var benda: Array = []
var bawa: Dictionary = {}
var dekat: Dictionary = {}
var proses := 0.0
var lapor := false
var penghalang: StaticBody3D
var papan_terpasang := 0
var kartu: Label
var bilah: ProgressBar
var irama := {}

func _ready():
	super._ready()
	for c in get_children():
		if c is WorldEnvironment:
			var e: Environment = c.environment
			e.ambient_light_energy = 0.28
			var awan = NoiseTexture2D.new()
			awan.width = 1024
			awan.height = 512
			awan.seamless = true
			awan.noise = FastNoiseLite.new()
			awan.noise.frequency = 0.006
			awan.noise.fractal_octaves = 5
			var ramp = Gradient.new()
			ramp.offsets = PackedFloat32Array([0.48, 0.75])
			ramp.colors = PackedColorArray([Color(0, 0, 0, 0), Color(1, 1, 1, 0.9)])
			awan.color_ramp = ramp
			e.sky.sky_material.sky_cover = awan
			e.sky.sky_material.sky_top_color = Color("3d8fe0")
			e.adjustment_saturation = 1.0
			e.fog_enabled = true
			e.fog_mode = Environment.FOG_MODE_DEPTH
			e.fog_light_color = Color("cfe6f5")
			e.fog_depth_begin = 90.0
			e.fog_depth_end = 340.0
			e.fog_sky_affect = 0.0
	var lapis = PanelContainer.new()
	var g = StyleBoxFlat.new()
	g.bg_color = Color("fff6df")
	g.border_color = Color("8a5a34")
	g.set_border_width_all(4)
	g.set_corner_radius_all(18)
	g.set_content_margin_all(14)
	lapis.add_theme_stylebox_override("panel", g)
	ui.add_child(lapis)
	lapis.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	lapis.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var isi = VBoxContainer.new()
	lapis.add_child(isi)
	kartu = Label.new()
	kartu.custom_minimum_size.x = 300
	kartu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kartu.add_theme_color_override("font_color", Color("3b2a1a"))
	kartu.add_theme_font_size_override("font_size", 19)
	isi.add_child(kartu)
	bilah = ProgressBar.new()
	bilah.show_percentage = false
	bilah.custom_minimum_size.y = 14
	isi.add_child(bilah)
	ui.move_child(panel.get_parent().get_parent(), -1)

# ---------- dunia ----------
func model(scene: PackedScene, pos: Vector3, skala: float) -> Node3D:
	var m = scene.instantiate()
	m.position = pos
	m.scale = Vector3.ONE * skala
	add_child(m)
	return m

func tembok(pos: Vector3, ukuran: Vector3) -> StaticBody3D:
	var s = StaticBody3D.new()
	var k = CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = ukuran
	s.add_child(k)
	s.position = pos
	add_child(s)
	return s

func bangun_dunia():
	var tanah = ShaderMaterial.new()
	tanah.shader = Shader.new()
	tanah.shader.code = TANAH
	var seg = PackedVector4Array()
	for j in JALAN:
		seg.append(Vector4(j[0], j[1], j[2], j[3]))
	tanah.set_shader_parameter("jalan", seg)
	var alur = PackedVector4Array()
	for j in SUNGAI_ALUR:
		alur.append(Vector4(j[0], j[1], j[2], j[3]))
	tanah.set_shader_parameter("sungai", alur)
	# tanah dibuat berlubang di lokasi diorama jembatan (x 9..35, z -15..11)
	for d in [[-95.5, 0, 209, 400], [117.5, 0, 165, 400], [22, -107.5, 26, 185], [22, 105.5, 26, 189]]:
		balok(Vector3(d[0], -0.55, d[1]), Vector3(d[2], 1, d[3]), Color.WHITE, true).material_override = tanah
	tembok(Vector3(22, -0.5, -2), Vector3(26, 1.1, 26))
	model(BALAI, Vector3(0, 4.55, -19), 7)
	tembok(Vector3(0, 3, -20), Vector3(12, 6, 8))
	model(RUMAH, Vector3(-20, 4.62, -4), 10)
	tembok(Vector3(-20, 3, -12.5), Vector3(16, 6, 2))
	tembok(Vector3(-13, 3, -4), Vector3(1.5, 6, 19))
	tembok(Vector3(-21.3, 1, -6.8), Vector3(6.3, 2, 3))
	tembok(Vector3(-21.4, 0.6, -1.9), Vector3(2.4, 1.2, 2.4))
	var sungai = model(JEMBATAN, Vector3(22, 2.3, -2), 14)
	for mi in sungai.find_children("*", "MeshInstance3D", true, false):
		var bahan = ShaderMaterial.new()
		bahan.shader = Shader.new()
		bahan.shader.code = SUNGAI
		bahan.set_shader_parameter("tekstur", mi.mesh.surface_get_material(0).albedo_texture)
		mi.material_override = bahan
	for x in [14.3, 31.2]:
		tembok(Vector3(x, 1.5, -5.1), Vector3(11.2, 3, 0.4))
		tembok(Vector3(x, 1.5, 5.8), Vector3(11.2, 3, 0.4))
	for x in [19.9, 27.2]:
		tembok(Vector3(x, 1.5, 0.35), Vector3(0.4, 3, 10.9))
	penghalang = tembok(Vector3(23.55, 1.5, 5.8), Vector3(7.3, 3, 0.4))
	if misi_ke >= 2:
		penghalang.queue_free()
		for i in 4:
			pasang_papan(i)
	var f = model(FESTIVAL, Vector3(-20, 0.05, 18), 1.3)
	f.rotation.x = -PI / 2
	tembok(Vector3(-20, 3, 11.5), Vector3(18, 6, 0.6))
	tembok(Vector3(-29, 3, 18), Vector3(0.6, 6, 13))
	rumah_kecil(Vector3(16, 0, 33), Color("f4d9a6"))
	rumah_kecil(Vector3(31, 0, 24), Color("cfe3f2"))
	pemandangan(tanah)
	papan("Kindness Village", Vector3(0, 11, -17), Color("ffd98a"), 130)
	papan("Rumah Bu Rina", Vector3(-20, 11, -10), Color.WHITE, 56)
	papan("Jembatan Sungai", Vector3(23, 8, -6), Color.WHITE, 56)
	papan("Panggung Festival", Vector3(-20, 9, 13), Color.WHITE, 56)
	var n = karakter(Color("2f7d4f"))
	n.position = NPC_POS
	n.rotation.y = PI
	add_child(n)
	papan("Pak Lurah", NPC_POS + Vector3(0, 3, 0), Color.WHITE, 48)
	gerbang(Vector3(0, 0, 30), 0, "Kembali ke Lobby")

func bola(pos: Vector3, r: float, warna: Color, induk: Node = self) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = r
	m.mesh.height = r * 2
	m.mesh.radial_segments = 8
	m.mesh.rings = 4
	m.material_override = StandardMaterial3D.new()
	m.material_override.albedo_color = warna
	m.position = pos
	induk.add_child(m)
	return m

func rumah_kecil(p: Vector3, warna: Color):
	balok(p + Vector3(0, 1.8, 0), Vector3(5, 3.6, 4), warna, true)
	var atap = balok(p + Vector3(0, 4.5, 0), Vector3(1, 1, 1), Color("c4553a"))
	atap.mesh = PrismMesh.new()
	atap.mesh.size = Vector3(6, 2, 5)
	balok(p + Vector3(0, 1, -2.05), Vector3(1.2, 2, 0.1), Color("7a4a2a"))

func jarak_alur(p: Vector2, alur: Array) -> float:
	var d = 999.0
	for j in alur:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(j[0], j[1]), Vector2(j[2], j[3]))))
	return d

func bebas(p: Vector2, jarak: float) -> bool:
	if jarak_alur(p, JALAN) < jarak or jarak_alur(p, SUNGAI_ALUR) < 7.5 or p.distance_to(Vector2(8, 0.35)) < 6:
		return false
	for k in KOSONG:
		if k.has_point(p):
			return false
	return true

func tinggi(p: Vector2) -> float:
	var h = 0.0
	for b in BUKIT:
		var d = p.distance_to(Vector2(b[0], b[1]))
		if d < b[2]:
			h = maxf(h, b[3] * (cos(PI * d / b[2]) + 1) / 2)
	return h

# satu permukaan menyambung untuk semua bukit, bisa didaki
func bukit(bahan: Material):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-110, 40, 3):
		for z in range(-112, 66, 3):
			var q = [Vector2(x, z), Vector2(x + 3, z), Vector2(x + 3, z + 3), Vector2(x, z + 3)]
			if q.all(func(v): return tinggi(v) == 0.0):
				continue
			for i in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(Vector3(q[i].x, tinggi(q[i]) - 0.04, q[i].y))
	st.generate_normals()
	var m = MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = bahan
	add_child(m)
	m.create_trimesh_collision()

# hutan jauh memakai MultiMesh agar tetap ringan
func hutan(r: RandomNumberGenerator, jumlah: int):
	var titik: Array = []
	while titik.size() < jumlah:
		var p = Vector2(r.randf_range(-160, 150), r.randf_range(-160, 150))
		var luar = p.x < -92 or p.y < -92 or p.x > 75 or p.y > 92 or (p.x > 66 and p.y < -25)
		if luar and bebas(p, 4):
			titik.append([Vector3(p.x, tinggi(p), p.y), r.randf_range(0.8, 1.4), r.randf()])
	var batang = BoxMesh.new()
	batang.size = Vector3(0.8, 3, 0.8)
	var tajuk = SphereMesh.new()
	tajuk.radius = 2.4
	tajuk.height = 5.2
	tajuk.radial_segments = 8
	tajuk.rings = 4
	for bagian in [[batang, 1.5], [tajuk, 4.2]]:
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = bagian[0]
		mm.instance_count = jumlah
		for i in jumlah:
			var t = titik[i]
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * t[1]), t[0] + Vector3(0, bagian[1] * t[1], 0)))
			mm.set_instance_color(i, Color("8a5a34") if bagian[1] < 2 else Color("357a32").lerp(Color("78ad45"), t[2]))
		var m = MultiMeshInstance3D.new()
		m.multimesh = mm
		var bahan = StandardMaterial3D.new()
		bahan.vertex_color_use_as_albedo = true
		bahan.vertex_color_is_srgb = true
		m.material_override = bahan
		add_child(m)

func tebar(mesh: Mesh, jumlah: int, warna: Array, skala: Vector2, r: RandomNumberGenerator, khusus: Material = null):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = jumlah
	var i = 0
	while i < jumlah:
		var p = Vector2(r.randf_range(-95, 65), r.randf_range(-95, 75))
		if not bebas(p, 2.6):
			continue
		var basis_acak = Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(skala.x, skala.y))
		mm.set_instance_transform(i, Transform3D(basis_acak, Vector3(p.x, tinggi(p), p.y)))
		mm.set_instance_color(i, Color(warna[r.randi() % warna.size()]))
		i += 1
	var m = MultiMeshInstance3D.new()
	m.multimesh = mm
	var bahan = StandardMaterial3D.new()
	bahan.vertex_color_use_as_albedo = true
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = khusus if khusus else bahan
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

func rumpun() -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var b = Basis(Vector3.UP, i * 1.26)
		for v in [Vector3(-0.07, 0, 0.12), Vector3(0.07, 0, 0.12), Vector3(0.02 * i - 0.04, 0.45 + 0.05 * (i % 3), 0.26)]:
			st.set_color(Color(1, 1, 1) if v.y > 0 else Color(0.65, 0.65, 0.65))
			st.add_vertex(b * v)
	return st.commit()

func pohon(p: Vector3, r: RandomNumberGenerator):
	balok(p + Vector3(0, 1.5, 0), Vector3(0.8, 3, 0.8), Color("8a5a34"), true)
	var warna = Color("3f8a38").lerp(Color("82b84a"), r.randf())
	var besar = r.randf_range(2, 2.8)
	bola(p + Vector3(0, 4, 0), besar, warna)
	bola(p + Vector3(1, 5.2, 0.4), besar * 0.65, warna.lightened(0.12))

func pemandangan(tanah: Material):
	var r = RandomNumberGenerator.new()
	r.seed = 7
	var helai = ShaderMaterial.new()
	helai.shader = Shader.new()
	helai.shader.code = HELAI
	tebar(rumpun(), 20000, ["ffffff"], Vector2(0.7, 1.4), r, helai)
	var bunga = SphereMesh.new()
	bunga.radius = 0.11
	bunga.height = 0.16
	bunga.radial_segments = 6
	bunga.rings = 3
	bunga.material = null
	tebar(bunga, 1200, ["ffffff", "ffd84d", "ff8fb1", "b99cff"], Vector2(0.8, 1.3), r)
	bukit(tanah)
	hutan(r, 1100)
	# pohon di lereng dan pinggir hutan yang bisa dijelajahi
	var n = 0
	while n < 150:
		var p = Vector2(r.randf_range(-92, 50), r.randf_range(-92, 68))
		if (p.x < -52 or p.y < -52 or p.y > 55) and tinggi(p) < 6 and bebas(p, 4):
			pohon(Vector3(p.x, tinggi(p), p.y), r)
			n += 1
	# batu di sekeliling mata air
	for i in 16:
		var a = i * TAU / 16
		if absf(wrapf(a, -PI, PI)) > 0.9:   # sisi timur terbuka ke sungai
			bola(Vector3(8 + cos(a) * 4.9, 0.15, 0.35 + sin(a) * 4.9), r.randf_range(0.5, 0.9), Color("9a9a92"))
	papan("Bukit Pandang", Vector3(-78, 22, -28), Color.WHITE, 56)
	balok(Vector3(-80, 17.5, -30), Vector3(0.25, 4, 0.25), Color("8a5a34"))
	balok(Vector3(-79, 19, -30), Vector3(1.8, 1, 0.1), Color("f2a33c"))
	for p in [Vector2(-42, -28), Vector2(-48, 4), Vector2(-40, 34), Vector2(-14, 42), Vector2(12, 48), Vector2(44, 30),
			Vector2(48, -6), Vector2(40, -34), Vector2(14, -38), Vector2(-16, -40), Vector2(-36, -46), Vector2(50, 48)]:
		pohon(Vector3(p.x, 0, p.y), r)
	# rumah warga di pinggir desa
	for d in [[-45, -12, "f7cfc0"], [-44, 20, "e4efc4"], [-24, 46, "f4d9a6"], [-6, -44, "cfe3f2"], [28, -44, "f4d9a6"], [48, 14, "e9d4f2"], [28, 44, "f7cfc0"]]:
		rumah_kecil(Vector3(d[0], 0, d[1]), Color(d[2]))
	# kebun sayur berbaris dan pagar kayu
	for x in 8:
		balok(Vector3(36 + x * 1.8, 0.1, -22), Vector3(1, 0.2, 12), Color("7a5230"))
		for z in 8:
			bola(Vector3(36 + x * 1.8, 0.4, -27 + z * 1.45), 0.35, Color("4fae4a") if x % 3 else Color("e8872f"))
	for i in 11:
		balok(Vector3(34.5 + i * 1.6, 0.6, -15.5), Vector3(0.25, 1.2, 0.25), Color("9a6a3c"), true)
	balok(Vector3(42.5, 0.9, -15.5), Vector3(16.2, 0.18, 0.12), Color("b7814b"))
	# pegunungan jauh
	for i in 26:
		var sudut = i * TAU / 26
		var h = bola(Vector3(cos(sudut), 0, sin(sudut)) * 215, r.randf_range(42, 62), Color("5f9a63").lerp(Color("86b0b4"), r.randf()))
		h.scale.y = r.randf_range(0.5, 0.95)
	# pembatas: tepi sungai di sisi desa, dan batas hutan
	for i in SUNGAI_ALUR.size():
		var j = SUNGAI_ALUR[i]
		var a = Vector2(j[0], j[1])
		var b = Vector2(j[2], j[3])
		var arah = (b - a).normalized()
		var sisi = arah.orthogonal()
		var potong = [[0.0, a.distance_to(b)]]
		for t in TITIAN:
			if t[0] == i:   # sisakan celah selebar jembatan
				var tengah = a.distance_to(b) * t[1]
				potong = [[0.0, tengah - 2.2], [tengah + 2.2, a.distance_to(b)]]
				titian(a.lerp(b, t[1]), sisi)
		for bagian in potong:
			for k in [6.0, -6.0]:
				var c = a + arah * (bagian[0] + bagian[1]) / 2 + sisi * k
				var w = tembok(Vector3(c.x, 2, c.y), Vector3(bagian[1] - bagian[0], 4, 0.6))
				w.rotation.y = -arah.angle()
	for d in [[82, 46, "f4d9a6"], [12, 100, "cfe3f2"], [82, -51, "f7cfc0"]]:
		rumah_kecil(Vector3(d[0], 0, d[1]), Color(d[2]))
	tembok(Vector3(6.8, 1.5, 0.35), Vector3(6, 3, 6.6))
	tembok(Vector3(-98, 10, 7), Vector3(1, 30, 212))
	tembok(Vector3(100, 10, 7), Vector3(1, 30, 212))
	tembok(Vector3(1, 10, 112), Vector3(200, 30, 1))
	tembok(Vector3(1, 10, -98), Vector3(200, 30, 1))

# jembatan penyeberangan: lantai papan, tiang, dan pegangan
func titian(pusat: Vector2, lintang: Vector2):
	var g = Node3D.new()
	g.position = Vector3(pusat.x, 0, pusat.y)
	g.rotation.y = -lintang.angle()   # sumbu x lokal = arah menyeberang
	add_child(g)
	for i in 23:
		balok(Vector3(-7.15 + i * 0.65, 0.04, 0), Vector3(0.58, 0.16, 4), Color("b7793f").darkened((i % 3) * 0.08), false, g)
	for z in [-2.1, 2.1]:
		for x in [-7.4, -3.7, 0, 3.7, 7.4]:
			balok(Vector3(x, 0.8, z), Vector3(0.35, 1.6, 0.35), Color("6e4426"), false, g)
		for y in [0.85, 1.45]:
			balok(Vector3(0, y, z), Vector3(14.8, 0.16, 0.16), Color("9a6537"), false, g)
		var pagar = tembok(Vector3.ZERO, Vector3(14.8, 3, 0.3))
		pagar.position = g.transform * Vector3(0, 1.5, z)
		pagar.rotation.y = g.rotation.y

func pasang_papan(i: int):
	var z = 4.3 - i * 2.75
	balok(Vector3(23.55, 0.15, z), Vector3(6.8, 0.2, 2.6), Color("b7793f"))
	for x in [20.2, 26.9]:
		balok(Vector3(x, 1, z), Vector3(0.35, 2, 0.35), Color("6e4426"))
		balok(Vector3(x, 1.7, z), Vector3(0.12, 0.12, 2.75), Color("e3c58a"))

# ---------- data misi ----------
func daftar(nama: String, titik: Array, tujuan = null) -> Array:
	var a = []
	for i in titik.size():
		var ke_mana = tujuan[i] if tujuan is Array else tujuan
		a.append(["%s %d" % [nama, i + 1] if titik.size() > 1 else nama, titik[i], ke_mana])
	return a

func susun(m: int) -> Array:
	var n = 3 + jenjang   # TK 3, SD bawah 4, SD atas 5 benda
	var v = func(x, z): return Vector3(x, 0, z)
	if m == 0:
		return [
			["Sapu halaman: ambil sapu", "ambil", daftar("Sapu", [v.call(-10, 5)]), Color("d8a14a")],
			["Tahan F untuk menyapu sampah", "kerja", daftar("Sampah", [v.call(-25, 8), v.call(-21, 9), v.call(-17, 7.5), v.call(-14, 9), v.call(-11, 8)].slice(0, n)), Color("8a7a4a")],
			["Rapikan rumah: antar mainan ke kotak", "bawa", daftar("Mainan", [v.call(-26, 2), v.call(-17, 3), v.call(-25, -3), v.call(-16, -1), v.call(-22, 4)].slice(0, n), v.call(-19, 2)), Color("ff6f91")],
			["Siram tanaman: ambil penyiram", "ambil", daftar("Penyiram", [v.call(-7, -10)]), Color("4dc3ff")],
			["Tahan F untuk menyiram", "kerja", daftar("Tanaman", [v.call(7, -13), v.call(9, -9), v.call(8, -5), v.call(11, -12), v.call(-9, -13)].slice(0, n)), Color("4fae4a")],
			["Perbaiki pagar: ambil palu dan kayu", "ambil", daftar("Palu dan kayu", [v.call(6, 13)]), Color("9aa0a8")],
			["Tahan F untuk memaku pagar", "kerja", daftar("Pagar", [v.call(8, 17), v.call(10.5, 17), v.call(13, 17), v.call(15.5, 17), v.call(18, 17)].slice(0, n)), Color("a8713f")],
			["Antarkan barang ke rumah warga", "bawa", daftar("Sembako", [v.call(-4, -13), v.call(-2, -13)], [v.call(16, 29.5), v.call(31, 20.5)]), Color("e8b04b")]]
	if m == 1:
		var pasang = [v.call(23.5, 7), v.call(23.5, 4.3), v.call(23.5, 1.5), v.call(23.5, -1.2)]
		var s = [
			["Peran pencari kayu: bawa papan ke jembatan", "bawa", daftar("Papan", [v.call(8, 12), v.call(31, 9), v.call(2, 9), v.call(32, 13)], v.call(21, 9)), Color("b7793f")],
			["Peran pencari tali: bawa tali dan tiang", "bawa", daftar("Tali", [v.call(-9, 3), v.call(10, 24), v.call(6, -10)].slice(0, 2 + jenjang / 2), v.call(26, 9)), Color("e3c58a")]]
		for i in 4:
			s.append(["Pemasang: tahan F, pasang papan %d dari 4" % (i + 1), "kerja", daftar("Pasang di sini", [pasang[i]]), Color("ffd23f")])
		s.append(["Kencangkan tali di ujung jembatan", "kerja", daftar("Simpul", [v.call(21, -6.5), v.call(26, -6.5)]), Color("e3c58a")])
		s.append(["Uji jembatan: jemput Nenek di seberang", "bawa", daftar("Nenek", [v.call(23.5, -9)], v.call(23.5, 9)), Color("9a6ae0")])
		return s
	var titik = [v.call(-6, 20), v.call(5, 6), v.call(-5, -12), v.call(9, 21), v.call(-10, -8)].slice(0, n)
	var cetak = [v.call(-27, 14), v.call(-23.5, 14), v.call(-20, 14), v.call(-16.5, 14), v.call(-13, 14)].slice(0, n)
	return [
		["Pasang balon dan lampu sesuai blueprint", "bawa", daftar("Dekorasi", titik, cetak), Color("ff5d73")],
		["Stan makanan: tata kue dan buah di meja", "bawa", daftar("Makanan", [v.call(3, -13), v.call(6, -13), v.call(12, -6)], [v.call(-26, 19), v.call(-24, 19), v.call(-22, 19)]), Color("ffb13d")],
		["Atur kursi penonton", "bawa", daftar("Kursi", [v.call(-2, 14), v.call(-4, 25), v.call(2, 18)], [v.call(-18, 23), v.call(-15.5, 23), v.call(-13, 23)]), Color("8a5a34")],
		["Ikuti irama di panggung", "ritme", daftar("Musik", [v.call(-20, 17)]), Color("9a6ae0")],
		["Undang warga ke festival", "ambil", daftar("Warga", [v.call(16, 29), v.call(31, 20), v.call(8, -3), v.call(-8, 22)]), Color("4dc3ff")]]

# ---------- alur ----------
func buat_langkah():
	for b in benda:
		b.node.queue_free()
	benda.clear()
	var s = langkah[ke]
	for d in s[2]:
		var node = Node3D.new()
		node.position = d[1]
		add_child(node)
		if d[0].begins_with("Warga") or d[0] == "Nenek":
			node.add_child(karakter(s[3]))
		elif s[1] == "bawa" or s[1] == "ambil":
			balok(Vector3(0, 0.6, 0), Vector3(0.9, 0.9, 0.9), s[3], false, node)
		else:
			bola(Vector3(0, 0.35, 0), 0.5, s[3], node)
		var l = Label3D.new()
		l.text = d[0]
		l.font_size = 40
		l.outline_size = 14
		l.pixel_size = 0.012
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.position.y = 2.6
		node.add_child(l)
		cahaya(node, Color("ffe066"))
		var tanda: Node3D = null
		if d[2] != null:
			tanda = Node3D.new()
			tanda.position = d[2]
			tanda.visible = false
			add_child(tanda)
			cahaya(tanda, Color("5dff9a"))
		benda.append({"node": node, "tujuan": tanda, "nama": d[0]})

func cahaya(induk: Node3D, warna: Color):
	var m = balok(Vector3(0, 4.5, 0), Vector3(0.25, 3, 0.25), warna, false, induk)
	m.name = "Cahaya"
	m.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override.albedo_color.a = 0.6

func area_npc() -> int:
	if pemain.position.distance_to(NPC_POS) < 3.5 and (lapor or (not aktif and misi_ke < 3)):
		return 1
	return 0 if dekat.is_empty() else 1

func buka_misi():
	if terkunci:
		return
	if pemain.position.distance_to(NPC_POS) < 3.5:
		if lapor:
			tamat()
		elif not aktif and misi_ke < 3:
			buka_panel("Misi %d: %s\n%s" % [misi_ke + 7, NAMA[misi_ke], CERITA[misi_ke]])
			tombol(panel, "Ayo bantu!", mulai)
			tombol(panel, "Nanti dulu", tutup_panel)
	elif not dekat.is_empty() and langkah[ke][1] != "kerja":
		pakai(dekat)

func mulai():
	tutup_panel()
	aktif = true
	ke = 0
	langkah = susun(misi_ke)
	papan_terpasang = 0
	buat_langkah()

func pakai(b: Dictionary):
	var jenis = langkah[ke][1]
	if jenis == "ritme":
		mulai_ritme()
		return
	if jenis == "bawa" and bawa.is_empty():
		bawa = b
		b.node.get_node("Cahaya").hide()
		b.tujuan.show()
		bunyi([523])
		return
	selesai_benda(b)

func selesai_benda(b: Dictionary):
	if b.tujuan:   # tinggalkan benda di tempatnya, seperti dekorasi terpasang
		b.node.position = b.tujuan.position
		for c in b.node.get_children():
			if c is Label3D or c.name == "Cahaya":
				c.hide()
		var hasil = b.node.duplicate()
		add_child(hasil)
		b.tujuan.queue_free()
	if b.nama == "Pasang di sini":
		pasang_papan(papan_terpasang)
		papan_terpasang += 1
		if papan_terpasang == 4:
			penghalang.queue_free()
		else:
			penghalang.position.z = 5.8 - papan_terpasang * 2.75
	bawa = {}
	dekat = {}
	benda.erase(b)
	b.node.queue_free()
	bunyi([659, 880])
	if benda.is_empty():
		ke += 1
		if ke < langkah.size():
			buat_langkah()
		else:
			lapor = true

func tamat():
	lapor = false
	aktif = false
	misi_ke += 1
	xp += 100
	koin += 50
	bintang += 1
	confetti(pemain.position)
	bunyi([523, 659, 784, 1047])
	var teks = ["Lingkungan desa jadi terawat. Kamu peduli dan bertanggung jawab!",
		"Jembatan kokoh lagi. Kerja sama membuat yang berat jadi ringan!",
		"Festival dimulai! Kamu mendapat badge FRIENDSHIP HELPER."][misi_ke - 1]
	if misi_ke == 3:
		selesai[2] = true
		for i in 10:
			confetti(Vector3(-27 + i * 1.5, 0, 17))
	buka_panel("Misi selesai!\n%s\n+100 XP   +50 Koin   +1 Bintang" % teks)
	tombol(panel, "Lanjut", tutup_panel)

# ---------- mini-game irama ----------
func mulai_ritme():
	buka_panel("Ketuk saat nada kuning masuk kotak hijau! (Spasi)")
	var jalur = ColorRect.new()
	jalur.color = Color("34405c")
	jalur.custom_minimum_size = Vector2(620, 70)
	panel.add_child(jalur)
	for d in [[270, 80, "4fae4a"], [0, 30, "ffd23f"]]:
		var k = ColorRect.new()
		k.position = Vector2(d[0], 5)
		k.size = Vector2(d[1], 60)
		k.color = Color(d[2])
		jalur.add_child(k)
	var skor = tulisan(panel, "0 / %d" % (5 + jenjang * 2), 28)
	tombol(panel, "Ketuk!", ketuk)
	irama = {"nada": jalur.get_child(1), "skor": skor, "kena": 0, "target": 5 + jenjang * 2}

func ketuk():
	if irama.is_empty():
		return
	var x = irama.nada.position.x
	if x > 250 and x < 340:
		irama.kena += 1
		bunyi([392 + irama.kena * 40])
		irama.nada.position.x = 0
	else:
		bunyi([180])
	irama.skor.text = "%d / %d" % [irama.kena, irama.target]
	if irama.kena >= irama.target:
		irama = {}
		tutup_panel()
		selesai_benda(benda[0])

func _unhandled_input(e):
	if not irama.is_empty() and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		ketuk()
		return
	super._unhandled_input(e)

func _physics_process(delta):
	super._physics_process(delta)
	dekat = {}
	for b in benda:
		var p: Vector3 = b.tujuan.position if bawa == b else b.node.position
		if (bawa.is_empty() or bawa == b) and Vector2(pemain.position.x - p.x, pemain.position.z - p.z).length() < 2.2:
			dekat = b
			break
	if not bawa.is_empty():
		bawa.node.position = pemain.position + Vector3(0, 2.1, 0)
	if not irama.is_empty():
		irama.nada.position.x = fmod(irama.nada.position.x + (220 + jenjang * 80) * delta, 590.0)
	var kerja = not dekat.is_empty() and langkah[ke][1] == "kerja" and not terkunci
	if kerja and (Input.is_physical_key_pressed(KEY_F) or tombol_bicara.button_pressed):
		proses += delta
		dekat.node.rotation.y += delta * 12
		if proses >= 1.0:
			proses = 0.0
			selesai_benda(dekat)
	else:
		proses = 0.0
	tombol_bicara.text = "Bicara (F)" if dekat.is_empty() else (
		"Tahan F" if kerja else ("Taruh di sini (F)" if not bawa.is_empty() else "Ambil / gunakan (F)"))
	bilah.visible = aktif
	bilah.max_value = maxi(langkah.size(), 1)
	bilah.value = ke + proses
	info.text = "%s    XP %d    Koin %d    Bintang %d" % [JENJANG[jenjang], xp, koin, bintang]
	petunjuk.text = "" if terkunci or tombol_bicara.visible else "WASD gerak, ikuti tiang cahaya kuning, antar ke cahaya hijau"
	if lapor:
		kartu.text = "%s\nSemua beres! Lapor ke Pak Lurah di depan balai." % NAMA[misi_ke]
	elif aktif:
		kartu.text = "Misi %d: %s\n%s\nSisa: %d" % [misi_ke + 7, NAMA[misi_ke], langkah[ke][0], benda.size()]
	elif misi_ke < 3:
		kartu.text = "Misi %d: %s\nTemui Pak Lurah di depan balai desa." % [misi_ke + 7, NAMA[misi_ke]]
	else:
		kartu.text = "Badge Friendship Helper\nSemua misi Kindness Village selesai."
