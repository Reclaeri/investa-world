extends CanvasLayer

signal selesai

var desa
var kamera := Camera3D.new()
var kamera_asal: Camera3D
var teks := Label.new()
var rombongan := Node3D.new()
var pemain_pesta := []
var animasi: Tween
var gerak_kamera: Tween
var sudah := false
var waktu := 0.0
var ui_awal := true

func _init(dunia):
	desa = dunia
	layer = 10

func _ready():
	ui_awal = desa.ui.visible
	desa.ui.hide()
	kamera_asal = get_viewport().get_camera_3d()
	desa.add_child(kamera)
	kamera.fov = 58.0
	kamera.make_current()
	desa.add_child(rombongan)
	var warga = desa.get_node_or_null("WargaDesa")
	if warga:
		var posisi = [Vector3(-26,0,22),Vector3(-23,0,24),Vector3(-19,0,24),
			Vector3(-16,0,22),Vector3(-29,0,19),Vector3(-13,0,19),
			Vector3(-25,0,27),Vector3(-17,0,27)]
		for i in mini(posisi.size(), warga.get_child_count()):
			var orang = warga.get_child(i).duplicate()
			rombongan.add_child(orang)
			orang.position = posisi[i]
			orang.rotation.y = atan2(-20.0-orang.position.x, 14.0-orang.position.z)+PI
			pemain_pesta.append(orang)
	preload("res://scripts/inti/sinematik.gd").pasang_pita(self, 55.0, 100.0)
	add_child(teks)
	teks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	teks.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	teks.offset_top = -88
	teks.offset_bottom = -12
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	teks.add_theme_font_size_override("font_size",24)
	var lewati := Button.new()
	lewati.text = "Lewati"
	lewati.focus_mode = Control.FOCUS_NONE
	add_child(lewati)
	lewati.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT,Control.PRESET_MODE_MINSIZE,14)
	lewati.pressed.connect(akhiri)
	putar()

func sorot(dari: Vector3, ke: Vector3, fokus: Vector3, durasi: float):
	kamera.look_at_from_position(dari,fokus)
	if gerak_kamera and gerak_kamera.is_running(): gerak_kamera.kill()
	gerak_kamera = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gerak_kamera.tween_method(func(t: float):
		if is_instance_valid(kamera):
			kamera.look_at_from_position(dari.lerp(ke,t),fokus),0.0,1.0,durasi)

func putar():
	animasi = create_tween()
	animasi.tween_callback(func():
		teks.text = "Persiapan selesai! Warga berkumpul untuk pesta persahabatan."
		sorot(Vector3(-35,13,35),Vector3(-29,9,29),Vector3(-20,2,17),4.5)
		desa.confetti(Vector3(-20,1,18)))
	animasi.tween_interval(4.5)
	animasi.tween_callback(func():
		teks.text = "Hasil panen dan makanan siap dinikmati bersama."
		sorot(Vector3(-34,5,25),Vector3(-29,4,22),Vector3(-24,1,19),4.0))
	animasi.tween_interval(4.0)
	animasi.tween_callback(func():
		teks.text = "Musik dan tawa memenuhi desa. Terima kasih sudah membantu!"
		sorot(Vector3(-14,6,29),Vector3(-18,4.5,25),Vector3(-20,2.5,14),4.5)
		desa.confetti(Vector3(-23,1,17))
		desa.confetti(Vector3(-17,1,17)))
	animasi.tween_interval(4.5)
	animasi.tween_callback(akhiri)

func _process(delta):
	waktu += delta
	for i in pemain_pesta.size():
		var orang: Node3D = pemain_pesta[i]
		if is_instance_valid(orang):
			orang.position.y = absf(sin(waktu*3.0+i*.7))*.10
			orang.rotation.z = sin(waktu*2.5+i*.8)*.05

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_ENTER,KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		akhiri()

func akhiri():
	if sudah:return
	sudah = true
	if animasi and animasi.is_running():animasi.kill()
	if gerak_kamera and gerak_kamera.is_running():gerak_kamera.kill()
	if is_instance_valid(kamera_asal):kamera_asal.make_current()
	kamera.queue_free()
	rombongan.queue_free()
	desa.ui.visible = ui_awal
	selesai.emit()
	queue_free()
