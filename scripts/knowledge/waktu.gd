extends Node
# Siklus pagi - siang - sore - malam. Satu hari = 4 menit.
static var jam_dunia := 16.6
static var musim_bunga := false
var jam := jam_dunia
var tur := false
var matahari: DirectionalLight3D
var env: Environment
var langit: Material
var pool_bahan: StandardMaterial3D
var gedung_model: Script
var hias_bahan := []
var cat_bahan := []
var geser_awan := 0.0
var lampu_bahan: StandardMaterial3D
var jendela_bahan: StandardMaterial3D
var bintang: Node3D
var lampu_kota: Array[OmniLight3D] = []
var teks := Label.new()
var jeda := 0.0

func _ready():
	if not hias_bahan.is_empty():
		gedung_model = load("res://scripts/knowledge/gedung_model.gd")
	jam = jam_dunia
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	preload("res://scripts/inti/warna_dunia.gd").terapkan(env, get_parent().lokasi)
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.0028
	env.fog_sky_affect = 0.0
	# langit tidak perlu menghitung ulang pantulan setiap kali warnanya berubah
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_exposure = 0.9
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	matahari.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var lapis := CanvasLayer.new()
	add_child(lapis)
	lapis.add_child(teks)
	teks.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	teks.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	teks.offset_top = 12
	teks.offset_right = -4
	teks.add_theme_font_size_override("font_size", 24)
	teks.add_theme_constant_override("outline_size", 8)
	teks.add_theme_color_override("font_outline_color", Color("1b2440"))

func _process(delta: float):
	if not tur:
		var sebelum = jam
		jam = fmod(jam + delta * 0.1, 24.0)
		if sebelum < 5.5 and jam >= 5.5:
			musim_bunga = not musim_bunga
		jam_dunia = jam
	jeda -= delta
	if jeda > 0.0:
		return
	jeda = 0.1
	var tinggi := sin((jam - 6.0) / 24.0 * TAU)
	var siang := smoothstep(-0.2, 0.35, tinggi)
	var senja: float = 1.0 - clamp(abs(tinggi) / 0.4, 0.0, 1.0)
	matahari.rotation_degrees = Vector3(-18.0 - 50.0 * abs(tinggi), (jam - 12.0) * 6.0, 0)
	matahari.light_energy = lerp(0.42, 0.55, siang)
	matahari.light_color = Color("8fa8ff").lerp(Color("ffe0b5"), siang).lerp(Color("ff9a55"), senja * 0.7)
	var cakrawala := Color("1c2752").lerp(Color("f2d6c6"), siang).lerp(Color("ffab73"), senja * 0.8)
	geser_awan += 0.0009
	for m in cat_bahan:
		m.set_shader_parameter("terang", 0.12 + siang * 0.88)
	langit.set_shader_parameter("atas", Color("070c26").lerp(Color("5c84c4"), siang))
	langit.set_shader_parameter("cakrawala", cakrawala)
	langit.set_shader_parameter("malam", 1.0 - siang)
	langit.set_shader_parameter("geser", geser_awan)
	if pool_bahan:
		pool_bahan.albedo_color.a = (1.0 - siang) * 0.7
	env.fog_light_color = cakrawala
	env.ambient_light_color = Color("8290cc").lerp(Color("e9dfea"), siang)
	env.ambient_light_energy = lerp(0.74, 0.28, siang)
	var malam := 1.0 - siang
	lampu_bahan.emission_energy_multiplier = malam * 2.5
	jendela_bahan.emission_energy_multiplier = malam * 2.2
	for m in hias_bahan:
		m.emission_energy_multiplier = malam * 2.5
	if not hias_bahan.is_empty():
		RenderingServer.global_shader_parameter_set("malam_kota", malam)
		gedung_model.nyalakan(malam)
	bintang.visible = malam > 0.6
	for l in lampu_kota:
		l.light_energy = malam * 2.0
		l.visible = malam > 0.02
	var nama := "Malam"
	if jam >= 5 and jam < 11: nama = "Pagi"
	elif jam >= 11 and jam < 15: nama = "Siang"
	elif jam >= 15 and jam < 19: nama = "Sore"
	teks.text = "%s • %s %02d:%02d  " % ["Bunga" if musim_bunga else "Gugur", nama, int(jam), int(fmod(jam, 1.0) * 60)]
