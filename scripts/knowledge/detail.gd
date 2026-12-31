extends "res://scripts/knowledge/dunia.gd"
# Detail realistis: tekstur prosedural, jalan batu, pohon rimbun, rumput, bayangan.

const KODE := """shader_type spatial;
render_mode cull_back;
uniform vec3 warna : source_color;
uniform int mode;
uniform float bersinar = 1.0;
global uniform float malam_kota;
varying vec3 pw; varying vec3 nw;
float acak(vec2 p){ return fract(sin(dot(p, vec2(12.9898,78.233)))*43758.5453); }
void vertex(){ pw=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; nw=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz); }
void fragment(){
	vec2 uv = abs(nw.y)>0.85 ? pw.xz : (abs(nw.x)>abs(nw.z) ? pw.zy : pw.xy);
	float t = 1.0;
	if (mode==2) { // batu jalan
		vec2 g = pw.xz*1.6; g.x += step(1.0, mod(g.y,2.0))*0.5;
		vec2 f = fract(g); float tepi = min(min(f.x,1.0-f.x), min(f.y,1.0-f.y));
		t = mix(0.55, 0.82+0.3*acak(floor(g)), smoothstep(0.03,0.12,tepi));
		NORMAL_MAP = vec3(0.5+(f.x-0.5)*0.5, 0.5+(f.y-0.5)*0.5, 1.0);
	} else {
		vec2 g = uv * (mode==1 ? vec2(1.6,2.2) : vec2(1.2,2.8));
		g.x += step(1.0, mod(g.y,2.0))*0.5;
		vec2 f = fract(g);
		if (mode==1) t = (0.7+0.4*f.y) * (0.9+0.2*acak(floor(g))) * (0.8+0.2*smoothstep(0.0,0.1,f.x));
		else t = mix(0.86, 0.96+0.08*acak(floor(g)), step(0.05,f.x)*step(0.1,f.y));
		// Relief lembut pada tepi bata dan genteng, tanpa menambah geometri.
		vec2 tepi = (f - vec2(0.5)) * 0.12;
		NORMAL_MAP = vec3(0.5 + tepi.x, 0.5 + tepi.y, 1.0);
	}
	ALBEDO = warna * t * (0.95+0.1*acak(floor(pw.xz*14.0+pw.y*9.0)));
	float butir = acak(floor(uv * 12.0));
	ROUGHNESS = clamp((mode==2 ? 0.84 : 0.92) + (butir - 0.5) * 0.06, 0.0, 1.0);
	EMISSION = ALBEDO * malam_kota * bersinar * (mode==1 ? 0.22 : 0.38);
}"""

var shader := Shader.new()
var daun_mesh := SphereMesh.new()
var daun_bahan := []

func _init(dunia: Node3D):
	super(dunia)
	shader.code = KODE
	daun_mesh.radius = 1.0
	daun_mesh.height = 1.7
	daun_mesh.radial_segments = 12
	daun_mesh.rings = 6
	var bising := NoiseTexture2D.new()
	bising.noise = FastNoiseLite.new()
	bising.noise.frequency = 0.12
	bising.seamless = true
	var gradasi := Gradient.new()
	gradasi.set_color(0, Color(0.65, 0.65, 0.65))
	gradasi.set_color(1, Color.WHITE)
	bising.color_ramp = gradasi
	for c in [Color("4f9e36"), Color("68b541"), Color("3d8a3a")]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.albedo_texture = bising
		m.uv1_scale = Vector3(4, 2, 1)
		m.roughness = 1.0
		daun_bahan.append(m)

func pakai(node: Node3D, c: Color, mode: int):
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("warna", c)
	m.set_shader_parameter("mode", mode)
	# lantai, trotoar, dan jalan tidak ikut bercahaya
	var datar: bool = mode == 2 or (node is MeshInstance3D and node.mesh is BoxMesh and node.mesh.size.y < 0.25)
	m.set_shader_parameter("bersinar", 0.0 if datar else 1.0)
	node.material_override = m

func rumah(p: Vector3, l: float, t: float, d: float):
	var awal := w.get_child_count()
	super.rumah(p, l, t, d)
	pakai(w.get_child(awal), DINDING[nomor % DINDING.size()], 0)
	pakai(w.get_child(awal + 2), GENTENG[nomor % GENTENG.size()], 1)
	for z in [d / 2 + 0.2, -d / 2 - 0.2]:
		for x in [-l / 2, l / 2]:
			b(p + Vector3(x, t / 2, z * 0.98), Vector3(0.35, t, 0.35), KAYU.darkened(0.3))
		b(p + Vector3(0, t - 0.15, z), Vector3(l + 0.3, 0.3, 0.2), KAYU.darkened(0.3))

func pohon(p: Vector3):
	silinder(p + Vector3(0, 1.6, 0), 0.35, 3.2, Color("7a4f2e"), true)
	for i in 3:
		var a := i * TAU / 3 + p.x
		var dahan := b(p + Vector3(cos(a) * 0.6, 2.9, sin(a) * 0.6), Vector3(0.2, 1.6, 0.2), Color("7a4f2e"))
		dahan.rotation = Vector3(sin(a) * 0.7, 0, -cos(a) * 0.7)
	var pilih := absi(int(p.x + p.z))
	for d in [[0, 4.6, 0, 1.9], [1.3, 3.9, 0.3, 1.2], [-1.2, 4.0, -0.5, 1.3], [0.2, 3.8, -1.3, 1.1], [-0.3, 3.9, 1.3, 1.1], [0.1, 5.9, 0.1, 1.2]]:
		var m := MeshInstance3D.new()
		m.mesh = daun_mesh
		m.material_override = daun_bahan[(pilih + int(d[0] * 2 + 4)) % 3]
		m.position = p + Vector3(d[0], d[1], d[2])
		m.scale = Vector3.ONE * d[3]
		m.rotation.y = pilih
		w.add_child(m)

func jalan(a: Vector2, z: Vector2, lebar: float, y: float):
	var tengah := (a + z) / 2
	var arah := z - a
	for d in [[lebar, y, Color("b9b4ad"), 2], [lebar + 0.9, y - 0.015, Color("8d867d"), 0]]:
		var m := b(Vector3(tengah.x, d[1], tengah.y), Vector3(d[0], 0.03, arah.length()), d[2])
		m.rotation.y = atan2(arah.x, arah.y)
		pakai(m, d[2], d[3])

func boleh_rumput(p: Vector2) -> bool:
	if p.length() < 45.0 or max(abs(p.x), abs(p.y)) > 302.0:
		return false
	for t in WILAYAH:
		if p.distance_to(t) < 33.0 or Geometry2D.get_closest_point_to_segment(p, Vector2.ZERO, t).distance_to(p) < 5.5:
			return false
	return true

func warna_tanah(x: float, z: float, h: float) -> Color:
	return super.warna_tanah(x, z, h).darkened(0.22)

func ruang_kosong_rumput_detail(_p: Vector2) -> bool:
	return false

func rumput():
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.28
		var s := Vector3(-sin(a), 0, cos(a)) * 0.07
		for v in [[o - s, 0.0], [o * 1.5 + Vector3(0, 0.45 + 0.07 * i, 0), 1.0], [o + s, 0.0]]:
			st.set_normal(Vector3.UP)
			st.set_color(Color("4c8f34").lerp(Color("c4e66a"), v[1]))
			st.add_vertex(v[0])
	var angin := ShaderMaterial.new()
	angin.shader = Shader.new()
	angin.shader.code = """shader_type spatial;
render_mode cull_disabled;
void vertex(){ VERTEX.x += sin(TIME*1.8 + MODEL_MATRIX[3].x + INSTANCE_CUSTOM.x + float(INSTANCE_ID)) * VERTEX.y * 0.18; }
void fragment(){ ALBEDO = pow(COLOR.rgb, vec3(2.2)); NORMAL = normalize((VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz); ROUGHNESS = 1.0; }"""
	st.set_material(angin)
	var helai := st.commit()
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for cx in range(-315, 315, 45):
		for cz in range(-315, 315, 45):
			var daftar: Array[Transform3D] = []
			for i in 1800:
				var x := r.randf_range(-22.5, 22.5)
				var z := r.randf_range(-22.5, 22.5)
				var gx := cx + 22.5 + x
				var gz := cz + 22.5 + z
				if boleh_rumput(Vector2(gx, gz)):
					var basis := Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.7, 1.3))
					if not area_jelajah(Vector2(gx, gz)) and not ruang_kosong_rumput_detail(Vector2(gx, gz)):
						daftar.append(Transform3D(basis, Vector3(x, tinggi(gx, gz) - 0.03, z)))
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = helai
			mm.instance_count = daftar.size()
			for i in daftar.size():
				mm.set_instance_transform(i, daftar[i])
			var n := MultiMeshInstance3D.new()
			n.multimesh = mm
			n.position = Vector3(cx + 22.5, 0, cz + 22.5)
			n.visibility_range_end = 100.0
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			w.add_child(n)

func pulau():
	for c in w.get_children():
		if c is DirectionalLight3D:
			c.shadow_enabled = true
			c.directional_shadow_max_distance = 90.0
			c.light_energy = 0.7
			c.light_color = Color("fff0d8")
		elif c is WorldEnvironment:
			var e: Environment = c.environment
			var langit := Sky.new()
			var awan := ProceduralSkyMaterial.new()
			awan.sky_top_color = Color("3f86e0")
			awan.sky_horizon_color = Color("bfe0ff")
			awan.ground_horizon_color = Color("bfe0ff")
			langit.sky_material = awan
			e.sky = langit
			e.background_mode = Environment.BG_SKY
			e.ambient_light_energy = 0.28
			e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			e.fog_enabled = true
			e.fog_light_color = Color("bfdcf0")
			e.fog_density = 0.0022
			e.fog_sky_affect = 0.0
	super.pulau()
	for t in WILAYAH:
		jalan(Vector2.ZERO, t, 7.0, 0.0 + 0.001 * WILAYAH.find(t))
		jalan(t + Vector2(-16, 0), t + Vector2(16, 0), 16.0, 0.012)
	rumput()
