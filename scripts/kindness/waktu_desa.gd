extends "res://scripts/knowledge/waktu.gd"

func _init():
	name = "Waktu"
	lampu_bahan = bahan_nyala("ffcf67","ffbc4e")
	jendela_bahan = bahan_nyala("93dce4","ffac49")

func bahan_nyala(warna: String, cahaya: String) -> StandardMaterial3D:
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = Color(warna)
	bahan.emission_enabled = true
	bahan.emission = Color(cahaya)
	bahan.emission_energy_multiplier = 0
	return bahan

func lampu(pos: Vector3, radius := 8.0):
	var sinar := OmniLight3D.new()
	sinar.position = pos
	sinar.omni_range = radius
	sinar.light_color = Color("ffca79")
	sinar.distance_fade_enabled = true
	sinar.distance_fade_begin = 25
	sinar.distance_fade_length = 12
	sinar.visible = false
	lampu_kota.append(sinar)
	add_child(sinar)

func _ready():
	var desa = get_parent()
	for c in desa.get_children():
		if c is DirectionalLight3D:
			matahari = c
		elif c is WorldEnvironment:
			env = c.environment
	langit = ShaderMaterial.new()
	langit.shader = Shader.new()
	langit.shader.code = preload("res://scripts/knowledge/pulau_taman.gd").LANGIT_KODE
	env.sky.sky_material = langit
	lampu(Vector3(-20,5,16),12.0)
	lampu(Vector3(0,4,3),10.0)
	lampu(Vector3(-24,4,1),10.0)
	buat_bintang()
	super._ready()
	teks.reparent(desa.ui,false)
	teks.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	teks.grow_horizontal = Control.GROW_DIRECTION_END
	teks.position = Vector2(16,285)
	teks.custom_minimum_size = Vector2(230,34)
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	teks.add_theme_font_size_override("font_size",21)
	teks.add_theme_color_override("font_color",Color("fff3cf"))
	_process(0.0)

func buat_bintang():
	var acakan := RandomNumberGenerator.new()
	acakan.seed = 217
	var putih := StandardMaterial3D.new()
	putih.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	putih.disable_fog = true
	var bola := SphereMesh.new()
	bola.radius = 0.9
	bola.height = 1.8
	bola.radial_segments = 4
	bola.rings = 2
	bola.material = putih
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bola
	mm.instance_count = 350
	for i in mm.instance_count:
		var arah := Vector3(acakan.randf_range(-1,1),acakan.randf_range(0.12,1),acakan.randf_range(-1,1)).normalized()
		mm.set_instance_transform(i,Transform3D(Basis(),arah*600))
	bintang = MultiMeshInstance3D.new()
	bintang.multimesh = mm
	bintang.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bintang)
