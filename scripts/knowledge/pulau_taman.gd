extends "res://scripts/knowledge/wilayah_baru.gd"
# Taman tengah, bangunan sekitar sekolah, cahaya lampu malam, air mengalir, dan langit berawan.

const AIR_KODE := """shader_type spatial;
uniform vec2 arus;
varying vec3 pw;
float acak(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float bising(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(acak(i),acak(i+vec2(1,0)),f.x), mix(acak(i+vec2(0,1)),acak(i+vec2(1,1)),f.x), f.y); }
float ombak(vec2 p){ return bising(p*0.35+arus*TIME)*0.65 + bising(p*0.9+arus*TIME*1.7)*0.35; }
void vertex(){ pw=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float h = ombak(pw.xz);
	vec2 g = vec2(ombak(pw.xz+vec2(0.4,0.0))-h, ombak(pw.xz+vec2(0.0,0.4))-h);
	NORMAL = normalize((VIEW_MATRIX*vec4(-g.x*1.6, 1.0, -g.y*1.6, 0.0)).xyz);
	vec3 c = mix(vec3(0.03,0.17,0.30), vec3(0.10,0.40,0.52), h);
	ALBEDO = mix(c, vec3(0.75,0.88,0.92), smoothstep(0.72,0.84,h)*0.6);
	ROUGHNESS = 0.18; SPECULAR = 0.6;
}"""
const LANGIT_KODE := """shader_type sky;
uniform vec3 atas : source_color;
uniform vec3 cakrawala : source_color;
uniform float malam;
uniform float geser;
float acak(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float bising(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(acak(i),acak(i+vec2(1,0)),f.x), mix(acak(i+vec2(0,1)),acak(i+vec2(1,1)),f.x), f.y); }
void sky(){
	vec3 c = mix(cakrawala, atas, pow(max(EYEDIR.y,0.0), 0.5));
	if (EYEDIR.y > 0.0) {
		vec2 uv = EYEDIR.xz/(EYEDIR.y+0.18)*1.7 + vec2(geser, geser*0.3);
		float n = 0.0; float a = 0.55;
		for (int i=0;i<4;i++){ n += a*bising(uv); uv *= 2.1; a *= 0.5; }
		vec3 wa = mix(mix(vec3(1.0,0.97,0.93), vec3(0.12,0.15,0.28), malam), cakrawala, 0.2);
		c = mix(c, wa, smoothstep(0.48,0.78,n) * smoothstep(0.0,0.12,EYEDIR.y) * 0.9);
	}
	if (LIGHT0_ENABLED) {
		float m = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
		vec3 bola = mix(vec3(1.0,0.9,0.62), vec3(0.85,0.9,1.0), malam);
		c += bola * pow(m, 250.0) * 0.25;
		c = mix(c, bola, smoothstep(0.9993,0.9996,m));
	}
	COLOR = c;
}"""

var titik_lampu: Array[Vector3] = []

func bahan_air(arus: Vector2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = AIR_KODE
	m.set_shader_parameter("arus", arus)
	return m

# laut memakai air bergerak
func b(p: Vector3, s: Vector3, c: Color, padat := false) -> Node3D:
	var n := super.b(p, s, c, padat)
	if s.x == 1400.0:
		n.material_override = bahan_air(Vector2(0.12, 0.2))
	return n

func lampu(p: Vector3):
	super.lampu(p)
	titik_lampu.append(p)

func air_mancur(p: Vector3, r: float):
	super.air_mancur(p, r)
	var air := CPUParticles3D.new()
	air.position = p + Vector3(0, 3.0, 0)
	air.amount = 40
	air.lifetime = 0.9
	air.direction = Vector3.UP
	air.spread = 28.0
	air.initial_velocity_min = 3.0
	air.initial_velocity_max = 4.2
	air.gravity = Vector3(0, -9.8, 0)
	var tetes := SphereMesh.new()
	tetes.radius = 0.09
	tetes.height = 0.18
	tetes.radial_segments = 4
	tetes.rings = 2
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("bfeaff")
	m.emission_enabled = true
	m.emission = Color("2a6a80")
	tetes.material = m
	air.mesh = tetes
	air.visibility_range_end = 90.0
	w.add_child(air)

func aliran_sungai():
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 171:
		var z := -340.0 + i * 4
		for s in [-22.0, 22.0]:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(sungai_x(z) + s, -1.65, z))
	for i in 170:
		for k in [0, 1, 2, 1, 3, 2]:
			st.add_index(i * 2 + k)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = bahan_air(Vector2(0.05, 0.9))
	w.add_child(m)

func bebas(p: Vector2, u: float) -> bool:
	var ukur := Vector2(u, u)
	var sekolah := Rect2(-21, -37, 42, 34)
	return not di_jalan(p, ukur, 2.6) and not menabrak(p, ukur) and not sekolah.intersects(Rect2(p - ukur / 2, ukur))

func bunga(p: Vector3, c: Color):
	silinder(p + Vector3(0, 0.15, 0), 1.5, 0.3, BATU)
	silinder(p + Vector3(0, 0.32, 0), 1.25, 0.08, Color("6b4a2f"))
	for i in 12:
		var q := p + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.3 + (i % 4) * 0.25)
		b(q + Vector3(0, 0.55, 0), Vector3(0.1, 0.4, 0.1), HIJAU)
		b(q + Vector3(0, 0.82, 0), Vector3(0.32, 0.22, 0.32), c if i % 3 else Color.WHITE)

func gazebo(p: Vector3):
	silinder(p + Vector3(0, 0.15, 0), 5.0, 0.3, BATU)
	for i in 6:
		var a := i * TAU / 6
		silinder(p + Vector3(cos(a) * 4.2, 2.4, sin(a) * 4.2), 0.25, 4.4, KRIM, true)
	var atap_g := b(p + Vector3(0, 5.8, 0), Vector3.ONE, Color("e8875c"))
	var s := CylinderMesh.new()
	s.top_radius = 0.0
	s.bottom_radius = 5.6
	s.height = 2.6
	s.radial_segments = 6
	atap_g.mesh = s
	bangku(p + Vector3(0, 0.3, -1.5))
	lampu(p + Vector3(5.8, 0, 0))

func bermain(p: Vector3):
	b(p + Vector3(0, 0.03, 0), Vector3(14, 0.06, 12), PASIR)
	# perosotan
	b(p + Vector3(-4, 1.3, -2), Vector3(1.6, 2.6, 1.6), Color("3f7fd6"), true)
	var luncur := b(p + Vector3(-4, 1.35, 0.9), Vector3(1.3, 0.2, 4.4), Color("ffc53d"))
	luncur.rotation.x = 0.6
	# ayunan
	for x in [0.5, 6.0]:
		b(p + Vector3(x, 1.8, 0), Vector3(0.25, 3.6, 0.25), Color("e8554a"), true)
	b(p + Vector3(3.25, 3.6, 0), Vector3(5.8, 0.25, 0.25), Color("e8554a"))
	for x in [2.0, 4.5]:
		for dx in [-0.45, 0.45]:
			b(p + Vector3(x + dx, 2.3, 0), Vector3(0.06, 2.5, 0.06), BESI)
		b(p + Vector3(x, 1.05, 0), Vector3(1.1, 0.15, 0.6), KAYU)

func taman():
	# bangunan di sekitar sekolah
	for d in [[Vector2(26, -49), "KANTIN"], [Vector2(-26, -49), "AULA"], [Vector2(-54, 16), "KOPERASI"],
			[Vector2(54, 16), "UKS"], [Vector2(54, -16), "TAMAN BACA"], [Vector2(-54, -16), "SANGGAR SENI"]]:
		var awal := w.get_child_count()
		var p := Vector3(d[0].x, 0, d[0].y)
		rumah(p, 11, 6, 9)
		var geser: Vector3 = w.get_child(awal).position - (p + Vector3(0, 3, 0))
		for muka in [-1.0, 1.0]:
			b(p + geser + Vector3(0, 4.7, muka * 4.9), Vector3(5.6, 0.9, 0.2), BIRU)
		w.papan(d[1], p + geser + Vector3(0, 4.7, 5.4), Color.WHITE, 40)
	# fasilitas taman
	air_mancur(Vector3(25, 0, 47), 4.0)
	gazebo(Vector3(-25, 0, 47))
	bermain(Vector3(42, 0, 75))
	bermain(Vector3(-42, 0, 75))
	for c in [Vector2(25, 47), Vector2(-25, 47), Vector2(42, 75), Vector2(-42, 75)]:
		rumah_ada.append(Rect2(c - Vector2(8, 8), Vector2(16, 16)))
	var r := RandomNumberGenerator.new()
	r.seed = 33
	var terisi: Array[Vector2] = []
	for i in 5000:
		var p := Vector2(r.randf_range(-100, 100), r.randf_range(-106, 106))
		if terisi.size() >= 320 or not bebas(p, 3.0) or terisi.any(func(q): return q.distance_to(p) < 4.8):
			continue
		terisi.append(p)
		var q := Vector3(p.x, 0, p.y)
		match terisi.size() % 8:
			0, 3, 6, 7: bunga(q, [Color("ff6f91"), Color("ffd93d"), Color("b388ff")][terisi.size() % 3])
			1: pohon(q)
			2: semak(q)
			4: bangku(q)
			5: lampu(q)
	# lampu di sepanjang jalan batu
	for t in WILAYAH:
		var arah: Vector2 = t.normalized()
		var i := 14.0
		while i < t.length() - 18.0:
			var q: Vector2 = arah * i + arah.orthogonal() * (6.8 if int(i / 16.0) % 2 else -6.8)
			if not di_jalan(q, Vector2(1, 1), 0.3) and not (absf(q.x) < 21 and q.y < -3 and q.y > -37):
				lampu(Vector3(q.x, 0, q.y))
			i += 16.0

# lingkaran cahaya hangat di bawah tiap lampu (jauh lebih ringan dari lampu asli)
func cahaya_lampu() -> StandardMaterial3D:
	var gradasi := Gradient.new()
	gradasi.set_color(0, Color.WHITE)
	gradasi.set_color(1, Color(1, 1, 1, 0))
	var tekstur := GradientTexture2D.new()
	tekstur.gradient = gradasi
	tekstur.fill = GradientTexture2D.FILL_RADIAL
	tekstur.fill_from = Vector2(0.5, 0.5)
	tekstur.fill_to = Vector2(0.5, 0.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = tekstur
	m.albedo_color = Color(1.0, 0.68, 0.3, 0.0)
	var lantai := PlaneMesh.new()
	lantai.size = Vector2(16, 16)
	lantai.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = lantai
	mm.instance_count = titik_lampu.size()
	for i in titik_lampu.size():
		var p := titik_lampu[i]
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(p.x, p.y + 0.14 + (i % 5) * 0.004, p.z)))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(n)
	return m

func pulau():
	super.pulau()
	var awal := w.get_child_count()
	taman()
	if w.is_inside_tree():
		Optimasi.gabung(w, awal)
	aliran_sungai()
	var jam = w.get_node("Waktu")
	jam.pool_bahan = cahaya_lampu()
	var langit := ShaderMaterial.new()
	langit.shader = Shader.new()
	langit.shader.code = LANGIT_KODE
	jam.env.sky.sky_material = langit
	jam.langit = langit
