extends Node3D
# Model karakter utama + gerak prosedural (model tidak punya tulang/animasi)
const KODE = """shader_type spatial;
uniform sampler2D tekstur : source_color, filter_linear_mipmap_anisotropic;
uniform float ayun; uniform float kuat; uniform float udara; uniform float duduk;
uniform float pegang; uniform float geser; uniform float angkat;
vec3 putar_x(vec3 p, float y, float a) { p.y -= y; p.yz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.yz; p.y += y; return p; }
void vertex() {
	float s = sign(VERTEX.x);
	float kaki = 1.0 - smoothstep(-0.38, -0.27, VERTEX.y);
	float tangan = smoothstep(0.25, 0.33, abs(VERTEX.x)) * step(-0.42, VERTEX.y) * (1.0 - step(0.24, VERTEX.y));
	VERTEX = mix(VERTEX, putar_x(VERTEX, -0.3, s * ayun * kuat * 0.75 - udara * (0.35 + s * 0.25) - duduk * 1.5), kaki);
	vec3 t = putar_x(VERTEX, 0.13, -s * ayun * kuat * 0.9 * (1.0 - pegang));
	vec2 q = t.xy - vec2(s * 0.28, 0.13);
	float a = s * udara * 1.5 * (1.0 - pegang) - s * pegang * 0.7;
	t.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q + vec2(s * 0.28, 0.13);
	// memegang benda: kedua tangan maju ke depan
	float ujung = clamp((abs(VERTEX.x) - 0.28) / 0.35, 0.0, 1.0);
	t = mix(t, putar_x(t, 0.13, -1.1 - angkat * step(s, 0.0)), pegang);
	t.x += geser * ujung;
	VERTEX = mix(VERTEX, t, tangan);
}
void fragment() { ALBEDO = texture(tekstur, UV).rgb; ROUGHNESS = 0.8; }"""
const SKALA_MODEL := 1.6
var bahan := ShaderMaterial.new()
var model: Node3D
var rangka: Skeleton3D
var debu := CPUParticles3D.new()
var fase := 0.0
var t := 0.0
var di_udara := false
var pantul := 0.0
var pegang := false      # sedang memegang alat
var menyapu := false
var menyiram := false
var angkat := 0.0       # ayunan tangan kanan saat memalu
var bungkuk := 0.0      # badan membungkuk saat mengangkat / menaruh
var sorak := 0.0        # sisa waktu lompat gembira
var bersepeda := false
var kayuh := 0.0
var laju_visual := 0.0

func atur_naik(naik: bool):
	bersepeda = naik

func lompat_senang():
	sorak = 0.9

func _ready():
	model = load("res://aset/karakter/remake/Raka_Pixel_Denim.glb").instantiate()
	add_child(model)
	bahan.shader = Shader.new()
	bahan.shader.code = KODE
	for n in model.find_children("*", "Skeleton3D", true, false):
		rangka = n
		break
	debu.emitting = false
	debu.amount = 14
	debu.lifetime = 0.5
	debu.local_coords = false
	debu.mesh = SphereMesh.new()
	debu.mesh.radius = 0.1
	debu.mesh.height = 0.2
	debu.direction = Vector3.UP
	debu.spread = 70
	debu.initial_velocity_max = 1.5
	debu.scale_amount_min = 0.4
	add_child(debu)

var di_air := false

func _process(delta):
	var p := get_parent() as CharacterBody3D
	var target_laju := clampf(Vector2(p.velocity.x, p.velocity.z).length() / 10.0, 0.0, 1.5)
	laju_visual = move_toward(laju_visual, target_laju, delta * 3.5)
	var laju := laju_visual
	var lantai := p.is_on_floor()
	t += delta
	fase += delta * 10.0 * laju
	if di_udara and lantai:
		pantul = 1.0
	di_udara = not lantai
	pantul = move_toward(pantul, 0.0, delta * 5.0)
	bahan.set_shader_parameter("ayun", sin(fase))
	bahan.set_shader_parameter("kuat", move_toward(float(bahan.get_shader_parameter("kuat") if bahan.get_shader_parameter("kuat") != null else 0.0), laju if lantai else 0.0, delta * 6.0))
	bahan.set_shader_parameter("udara", lerpf(float(bahan.get_shader_parameter("udara") if bahan.get_shader_parameter("udara") != null else 0.0), 0.0 if lantai else 1.0, minf(delta * 12.0, 1.0)))
	var napas := sin(t * 2.5) * 0.008 * (1.0 - minf(laju, 1.0))
	var regang := clampf(p.velocity.y * 0.006, -0.04, 0.06) if not lantai else -0.07 * pantul
	var sy := 1.0 + napas + regang
	model.scale = Vector3(2.0 - sy, sy, 2.0 - sy) * SKALA_MODEL
	model.position.y = absf(sin(fase)) * 0.035 * laju if lantai else 0.0
	model.rotation = Vector3(0.075 * laju, PI, sin(fase) * 0.025 * laju)
	var sedang_duduk: bool = p.get_parent().duduk
	bahan.set_shader_parameter("duduk", 1.0 if sedang_duduk else 0.0)
	if sedang_duduk:
		bahan.set_shader_parameter("udara", 0.0)
		bahan.set_shader_parameter("kuat", 0.0)
		model.scale = Vector3.ONE * SKALA_MODEL
		model.position.y = -0.25 if p.get_parent().lokasi == 1 else -0.16
		model.rotation = Vector3(0, PI, 0)
	if bersepeda:
		model.position.y = 0.38
	bahan.set_shader_parameter("pegang", 1.0 if pegang else 0.0)
	var ayunan := sin(t * 9.0) if menyapu else 0.0
	bahan.set_shader_parameter("geser", -ayunan * 0.16)
	if menyapu:   # badan membungkuk dan ikut berayun
		model.rotation = Vector3(0.2, PI + ayunan * 0.18, 0)
	if menyiram:   # sedikit membungkuk ke arah tanaman
		model.rotation = Vector3(0.14, PI + sin(t * 3.0) * 0.07, 0)
	bahan.set_shader_parameter("angkat", angkat)
	preload("res://scripts/inti/animasi_remake.gd").pose(rangka, sin(kayuh) * 0.4 if bersepeda else sin(fase) * minf(laju, 1.0), "duduk" if sedang_duduk or bersepeda else "jalan", pegang or bersepeda, 1.0 - exp(-delta * 14.0))
	if rangka and pegang:
		var gerak_tangan := sin(t * 9.0) * 0.25 if menyapu else 0.0
		preload("res://scripts/inti/animasi_remake.gd").putar(rangka, "upper_arm.R", Vector3(-0.9 - angkat + gerak_tangan, 0, 0))
		preload("res://scripts/inti/animasi_remake.gd").putar(rangka, "upper_arm.L", Vector3(-0.9 - gerak_tangan, 0, 0))
	if sorak > 0.0:   # dua lompatan kecil sambil mengangkat tangan
		sorak = maxf(sorak - delta, 0.0)
		var h := absf(sin(sorak / 0.9 * TAU))
		model.position.y += h * 0.55
		if not pegang:
			bahan.set_shader_parameter("udara", h)
	if bungkuk > 0.0:
		model.rotation.x = bungkuk * 0.55
		model.position.y -= bungkuk * 0.12
	debu.emitting = not di_air and not sedang_duduk and lantai and (laju > 0.5 or pantul > 0.3)
