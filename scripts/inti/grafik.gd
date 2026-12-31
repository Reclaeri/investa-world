extends CanvasLayer
# Pengaturan disimpan per perangkat, terpisah dari progres permainan.
const BERKAS = "user://grafik.cfg"
const NAMA = ["Lowest", "Low", "Medium", "High"]
const FPS_DASAR = [24, 30, 45, 60]
var tingkat := 2
var tombol := Button.new()
var jangkauan := {}
var sky_asli: Sky
var sky_hdr: Sky
var ambient_asli := Environment.AMBIENT_SOURCE_COLOR
var pantulan_asli := Environment.REFLECTION_SOURCE_DISABLED
var energi_ambient_asli := 0.2

static func baca() -> Dictionary:
	var cfg := ConfigFile.new()
	var nilai := 1 if OS.has_feature("mobile") else 2
	var fps := 60
	if cfg.load(BERKAS) == OK:
		var lama := int(cfg.get_value("grafik", "tingkat", nilai))
		if int(cfg.get_value("grafik", "versi", 1)) < 2:
			lama += 1
		nilai = clampi(lama, 0, 3)
		fps = int(cfg.get_value("grafik", "fps", 60))
	if not fps in pilihan_fps(): fps = 60
	return {"tingkat": nilai, "fps": fps}

static func pilihan_fps() -> Array:
	var daftar := FPS_DASAR.duplicate()
	if DisplayServer.get_name() == "headless": return daftar
	var memori := OS.get_memory_info()
	var ram := int(memori.get("physical", 0))
	var hz := DisplayServer.screen_get_refresh_rate(DisplayServer.window_get_current_screen())
	# Perkiraan konservatif, bukan jaminan kemampuan GPU atau FPS aktual.
	if OS.get_processor_count() >= 8 and ram >= 8 * 1024 * 1024 * 1024:
		if hz >= 89.0: daftar.append(90)
		if hz >= 119.0: daftar.append(120)
	return daftar

static func simpan(tingkat_baru: int, fps_baru: int) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(BERKAS)
	cfg.set_value("grafik", "versi", 2)
	cfg.set_value("grafik", "tingkat", clampi(tingkat_baru, 0, 3))
	cfg.set_value("grafik", "fps", fps_baru if fps_baru in pilihan_fps() else 60)
	var hasil := cfg.save(BERKAS)
	if hasil != OK: push_warning("Pengaturan grafik tidak dapat disimpan")
	return hasil == OK

static func terapkan_fps(fps: int):
	Engine.max_fps = fps if fps in pilihan_fps() else 60
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

func _ready():
	add_to_group("kontrol_grafik")
	var setting := baca()
	tingkat = setting.tingkat
	terapkan_fps(setting.fps)
	add_child(tombol)
	tombol.hide() # Grafik diubah melalui Pengaturan, bukan label di layar permainan.
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	tombol.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tombol.offset_top = 52
	tombol.offset_right = -10
	tombol.add_theme_font_size_override("font_size", 22)
	tombol.pressed.connect(func():
		tingkat = (tingkat + 1) % NAMA.size()
		var setting_kini := baca()
		if simpan(tingkat, setting_kini.fps):
			var opsi = preload("res://scripts/inti/pengaturan_data.gd")
			opsi.simpan("opsi_grafik", "skala", [0.6, 0.7, 0.9, 1.0][tingkat])
			opsi.simpan("opsi_grafik", "bayangan", tingkat >= 2)
			opsi.simpan("opsi_grafik", "bloom", tingkat >= 2)
			opsi.simpan("opsi_grafik", "ssao", tingkat >= 3)
		terapkan())
	terapkan()
	call_deferred("terapkan")

func terapkan():
	var pengaturan = preload("res://scripts/inti/pengaturan_data.gd")
	var bloom := bool(pengaturan.baca("opsi_grafik", "bloom", tingkat >= 2))
	var bayangan := bool(pengaturan.baca("opsi_grafik", "bayangan", tingkat >= 2))
	var grading := bool(pengaturan.baca("opsi_grafik", "grading", true))
	var ssao := bool(pengaturan.baca("opsi_grafik", "ssao", tingkat >= 3))
	var hdri := bool(pengaturan.baca("opsi_grafik", "hdri", true))
	var skala := clampf(float(pengaturan.baca("opsi_grafik", "skala", [0.6, 0.7, 0.9, 1.0][tingkat])), 0.5, 1.0)
	tombol.text = "  Grafik: %s  " % NAMA[tingkat]
	var vp := get_viewport()
	vp.scaling_3d_scale = skala
	vp.msaa_3d = Viewport.MSAA_2X if tingkat == 3 else Viewport.MSAA_DISABLED
	var dunia := get_parent()
	for c in dunia.get_children():
		if c is WorldEnvironment and c.environment:
			var env: Environment = c.environment
			# Compatibility memakai glow yang lebih ringan; matikan pada perangkat rendah.
			env.glow_enabled = bloom
			env.adjustment_enabled = grading
			env.glow_intensity = 0.28 if tingkat == 2 else 0.42
			env.glow_hdr_threshold = 0.95
			env.glow_bloom = 0.02
			env.ssao_enabled = ssao
			env.ssao_radius = 0.7
			env.ssao_intensity = 0.65
			# Map bersiklus waktu mempertahankan shader langit dinamisnya.
			if dunia.lokasi in [0, 3] and env.sky:
				if sky_asli == null:
					sky_asli = env.sky
					ambient_asli = env.ambient_light_source
					pantulan_asli = env.reflected_light_source
					energi_ambient_asli = env.ambient_light_energy
				if hdri and sky_hdr == null and ResourceLoader.exists("res://aset/lingkungan/sky_cerah.hdr"):
					var tekstur = load("res://aset/lingkungan/sky_cerah.hdr")
					if tekstur is Texture2D:
						var panorama := PanoramaSkyMaterial.new()
						panorama.panorama = tekstur
						sky_hdr = Sky.new()
						sky_hdr.radiance_size = Sky.RADIANCE_SIZE_64
						sky_hdr.process_mode = Sky.PROCESS_MODE_INCREMENTAL
						sky_hdr.sky_material = panorama
				if hdri and sky_hdr:
					env.sky = sky_hdr
					env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
					env.ambient_light_energy = 0.3
					env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
				else:
					env.sky = sky_asli
					env.ambient_light_source = ambient_asli
					env.ambient_light_energy = energi_ambient_asli
					env.reflected_light_source = pantulan_asli
		elif c is DirectionalLight3D:
			c.shadow_enabled = bayangan
			c.shadow_opacity = 0.7
			c.directional_shadow_max_distance = [40.0, 40.0, 55.0, 75.0][tingkat]
			c.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if tingkat == 3 else DirectionalLight3D.SHADOW_ORTHOGONAL
	for m in dunia.find_children("*", "GeometryInstance3D", true, false):
		if m is MultiMeshInstance3D and m.is_in_group("rumput"):
			m.visible = tingkat > 0
			m.multimesh.visible_instance_count = int(m.multimesh.instance_count * [0.0, 0.4, 0.7, 1.0][tingkat])
		elif m.visibility_range_end > 0.0 or jangkauan.has(m):
			if not jangkauan.has(m): jangkauan[m] = m.visibility_range_end
			m.visibility_range_end = jangkauan[m] * [0.45, 0.6, 0.85, 1.0][tingkat]

