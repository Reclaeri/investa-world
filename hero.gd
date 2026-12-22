extends Node3D
# Model karakter utama + gerak prosedural (model tidak punya tulang/animasi)
const KODE = """shader_type spatial;
uniform sampler2D tekstur : source_color, filter_linear_mipmap_anisotropic;
uniform float ayun; uniform float kuat; uniform float udara; uniform float duduk;
vec3 putar_x(vec3 p, float y, float a) { p.y -= y; p.yz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.yz; p.y += y; return p; }
void vertex() {
	float s = sign(VERTEX.x);
	float kaki = 1.0 - smoothstep(-0.38, -0.27, VERTEX.y);
	float tangan = smoothstep(0.25, 0.33, abs(VERTEX.x)) * step(-0.42, VERTEX.y) * (1.0 - step(0.24, VERTEX.y));
	VERTEX = mix(VERTEX, putar_x(VERTEX, -0.3, s * ayun * kuat * 0.75 - udara * (0.35 + s * 0.25) - duduk * 1.5), kaki);
	vec3 t = putar_x(VERTEX, 0.13, -s * ayun * kuat * 0.9);
	vec2 q = t.xy - vec2(s * 0.28, 0.13);
	float a = s * udara * 1.5;
	t.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q + vec2(s * 0.28, 0.13);
	VERTEX = mix(VERTEX, t, tangan);
}
void fragment() { ALBEDO = texture(tekstur, UV).rgb; ROUGHNESS = 0.8; }"""
var bahan := ShaderMaterial.new()
var model: Node3D
var debu := CPUParticles3D.new()
var fase := 0.0
var t := 0.0
var di_udara := false
var pantul := 0.0

func _ready():
	model = preload("res://Main_Character.glb").instantiate()
	add_child(model)
	bahan.shader = Shader.new()
	bahan.shader.code = KODE
	for m in model.find_children("*", "MeshInstance3D", true, false):
		bahan.set_shader_parameter("tekstur", m.mesh.surface_get_material(0).albedo_texture)
		m.material_override = bahan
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

func _process(delta):
	var p := get_parent() as CharacterBody3D
	var laju := Vector2(p.velocity.x, p.velocity.z).length() / 10.0
	var lantai := p.is_on_floor()
	t += delta
	fase += delta * 13.0 * laju
	if di_udara and lantai:
		pantul = 1.0
	di_udara = not lantai
	pantul = move_toward(pantul, 0.0, delta * 5.0)
	bahan.set_shader_parameter("ayun", sin(fase))
	bahan.set_shader_parameter("kuat", move_toward(float(bahan.get_shader_parameter("kuat") if bahan.get_shader_parameter("kuat") != null else 0.0), laju if lantai else 0.0, delta * 6.0))
	bahan.set_shader_parameter("udara", lerpf(float(bahan.get_shader_parameter("udara") if bahan.get_shader_parameter("udara") != null else 0.0), 0.0 if lantai else 1.0, minf(delta * 12.0, 1.0)))
	var napas := sin(t * 2.5) * 0.012 * (1.0 - laju)
	var regang := clampf(p.velocity.y * 0.012, -0.08, 0.12) if not lantai else -0.18 * pantul
	var sy := 1.0 + napas + regang
	model.scale = Vector3(2.0 - sy, sy, 2.0 - sy) * 1.05
	model.position.y = 1.0 * sy + (absf(sin(fase)) * 0.12 * laju if lantai else 0.0)
	model.rotation = Vector3(0.14 * laju, PI, sin(fase) * 0.05 * laju)
	var sedang_duduk: bool = p.get_parent().duduk
	bahan.set_shader_parameter("duduk", 1.0 if sedang_duduk else 0.0)
	if sedang_duduk:
		bahan.set_shader_parameter("udara", 0.0)
		bahan.set_shader_parameter("kuat", 0.0)
		model.scale = Vector3.ONE * 1.05
		model.position.y = 1.07
		model.rotation = Vector3(0, PI, 0)
	debu.emitting = not sedang_duduk and lantai and (laju > 0.5 or pantul > 0.3)
