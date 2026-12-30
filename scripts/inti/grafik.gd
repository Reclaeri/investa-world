extends CanvasLayer
# Pilihan grafik: Rendah / Sedang / Tinggi (pilihan disimpan di perangkat).
const BERKAS = "user://grafik.cfg"
const NAMA = ["Rendah", "Sedang", "Tinggi"]
var tingkat := 1
var tombol := Button.new()
var jangkauan := {}

func _ready():
	var cfg := ConfigFile.new()
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		tingkat = 0
	if cfg.load(BERKAS) == OK:
		tingkat = clampi(cfg.get_value("grafik", "tingkat", tingkat), 0, 2)
	if get_parent().lokasi == 2 and get_parent().desa_ringan:
		tingkat = 0
	add_child(tombol)
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	tombol.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tombol.offset_top = 52
	tombol.offset_right = -10
	tombol.add_theme_font_size_override("font_size", 22)
	tombol.pressed.connect(func():
		tingkat = (tingkat + 1) % 3
		var c := ConfigFile.new()
		c.set_value("grafik", "tingkat", tingkat)
		c.save(BERKAS)
		terapkan())
	terapkan()

func terapkan():
	tombol.text = "  Grafik: %s  " % NAMA[tingkat]
	var vp := get_viewport()
	vp.scaling_3d_scale = [0.7, 0.9, 1.0][tingkat]
	vp.msaa_3d = Viewport.MSAA_2X if tingkat == 2 else Viewport.MSAA_DISABLED
	var dunia := get_parent()
	for c in dunia.get_children():
		if c is DirectionalLight3D:
			c.shadow_enabled = tingkat > 0
			c.shadow_opacity = 0.7
			c.directional_shadow_max_distance = [0.0, 55.0, 75.0][tingkat]
			# bayangan 1 tahap (Sedang) / 2 tahap (Tinggi): jauh lebih ringan daripada bawaan 4 tahap
			c.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if tingkat == 2 else DirectionalLight3D.SHADOW_ORTHOGONAL
	# Kindness Village: rumput dan bunga dikurangi jumlahnya
	for m in dunia.get_children():
		if m is MultiMeshInstance3D and m.is_in_group("rumput"):
			m.visible = tingkat > 0
			m.multimesh.visible_instance_count = int(m.multimesh.instance_count * [0.0, 0.7, 1.0][tingkat])
	for m in dunia.find_children("*", "GeometryInstance3D", true, false):
		if m is MultiMeshInstance3D and (jangkauan.has(m) or m.visibility_range_end > 0.0):
			# rumput
			jangkauan[m] = true
			m.visible = tingkat > 0
			m.visibility_range_end = [1.0, 50.0, 100.0][tingkat]
		elif m.visibility_range_end > 0.0 or jangkauan.has(m):
			# warga dan kendaraan
			if not jangkauan.has(m):
				jangkauan[m] = m.visibility_range_end
			m.visibility_range_end = jangkauan[m] * [0.6, 0.85, 1.0][tingkat]
