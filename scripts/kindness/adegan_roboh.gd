extends CanvasLayer
# Cutscene: hujan badai lalu jembatan sungai roboh. Bisa dilewati.

signal selesai

var w
var kamera := Camera3D.new()
var teks := Label.new()
var kilat := ColorRect.new()
var gelap := ColorRect.new()
var hujan := CPUParticles3D.new()
var tween: Tween
var sudah := false

func _init(dunia):
	w = dunia
	layer = 10

func _ready():
	_tampilkan_ui(false)
	for n in [gelap, kilat]:
		add_child(n)
		n.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gelap.color = Color(0.05, 0.09, 0.2, 0.0)
	kilat.color = Color(1, 1, 1, 0.0)
	# pita hitam atas dan bawah ala film
	for atas in [true, false]:
		var pita := ColorRect.new()
		pita.color = Color.BLACK
		add_child(pita)
		pita.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if atas else Control.PRESET_BOTTOM_WIDE)
		if atas:
			pita.offset_bottom = 70
		else:
			pita.offset_top = -90
	add_child(teks)
	teks.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	teks.offset_top = -80
	teks.offset_bottom = -10
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	teks.add_theme_font_size_override("font_size", 28)
	var lewati := Button.new()
	lewati.text = "  Lewati (Enter)  "
	lewati.focus_mode = Control.FOCUS_NONE
	add_child(lewati)
	lewati.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 14)
	lewati.pressed.connect(akhiri)

	hujan.amount = 1400
	hujan.lifetime = 0.8
	hujan.preprocess = 0.8
	hujan.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	hujan.emission_box_extents = Vector3(22, 1, 22)
	hujan.direction = Vector3(0.15, -1, 0)
	hujan.spread = 3
	hujan.gravity = Vector3(0, -15, 0)
	hujan.initial_velocity_min = 16
	hujan.initial_velocity_max = 20
	hujan.mesh = BoxMesh.new()
	hujan.mesh.size = Vector3(0.03, 0.7, 0.03)
	hujan.mesh.material = StandardMaterial3D.new()
	hujan.mesh.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hujan.mesh.material.albedo_color = Color("cfe4ff")
	hujan.position = Vector3(24, 15, 0)
	w.add_child(hujan)
	w.add_child(kamera)
	kamera.look_at_from_position(Vector3(42, 14, 18), Vector3(24, 1, 0))
	kamera.make_current()
	_putar()

# sembunyikan tombol dan kartu misi selama cutscene
func _tampilkan_ui(on: bool):
	for c in w.find_children("*", "CanvasLayer", true, false):
		if c != self:
			c.visible = on

func _sorot(dari: Vector3, ke: Vector3, lama: float):
	kamera.look_at_from_position(dari, Vector3(24, 1, 0))
	var t: Tween = create_tween()
	t.tween_method(func(v: float): kamera.look_at_from_position(dari.lerp(ke, v), Vector3(24, 1, 0)), 0.0, 1.0, lama)

func _petir():
	kilat.color.a = 0.85
	create_tween().tween_property(kilat, "color:a", 0.0, 0.45)
	w.bunyi([90, 70, 55, 45])

func _guncang(kuat: float, lama: float):
	var t: Tween = create_tween()
	t.tween_method(func(v: float):
		kamera.h_offset = sin(v * 70.0) * kuat * (1.0 - v)
		kamera.v_offset = cos(v * 55.0) * kuat * (1.0 - v), 0.0, 1.0, lama)

func _putar():
	var j = w.jembatan
	tween = create_tween()
	tween.tween_callback(func():
		teks.text = "Hujan deras mengguyur Kindness Village..."
		_sorot(Vector3(44, 16, 20), Vector3(36, 9, 14), 3.0))
	tween.tween_property(gelap, "color:a", 0.45, 1.2)
	tween.tween_interval(0.8)
	tween.tween_callback(_petir)
	tween.tween_interval(1.0)
	tween.tween_callback(func():
		teks.text = "Air sungai naik dan jembatan mulai goyang!"
		_sorot(Vector3(35, 6, 8), Vector3(34, 5, 3), 2.0)
		_guncang(0.25, 1.8))
	for k in 6:   # jembatan berderit
		tween.tween_callback(func():
			for i in 4:
				j.bagian[i].rotation.z = 0.04 * (1 if (i + k) % 2 else -1)
			w.bunyi([160, 130]))
		tween.tween_interval(0.25)
	tween.tween_callback(func():
		teks.text = "BRUK! Jembatannya roboh!"
		_petir()
		_sorot(Vector3(37, 10, 10), Vector3(33, 8, 7), 3.0)
		_guncang(0.6, 2.2)
		j.atur_batas(0))
	for i in [1, 2, 0, 3]:
		tween.tween_callback(j.jatuhkan.bind(i))
		tween.tween_interval(0.45)
	tween.tween_interval(1.8)
	tween.tween_callback(func():
		teks.text = "Warga tidak bisa menyeberang. Ayo kumpulkan papan dan perbaiki jembatannya!"
		_sorot(Vector3(30, 12, 17), Vector3(24, 15, 19), 3.5))
	tween.tween_property(gelap, "color:a", 0.0, 1.5)
	tween.tween_interval(2.0)
	tween.tween_callback(akhiri)

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_ENTER, KEY_ESCAPE]:
		akhiri()

func akhiri():
	if sudah:
		return
	sudah = true
	tween.kill()
	var j = w.jembatan
	j.atur_batas(0)
	for i in 4:   # pastikan semua bagian dalam keadaan roboh
		var r: Array = j._roboh(i)
		var t: Tween = w.create_tween().set_parallel()
		t.tween_property(j.bagian[i], "position", r[0], 0.3)
		t.tween_property(j.bagian[i], "rotation", r[1], 0.3)
	hujan.queue_free()
	kamera.queue_free()
	w.pemain.get_parent().pivot.get_child(0).get_child(0).make_current()
	_tampilkan_ui(true)
	selesai.emit()
	queue_free()
