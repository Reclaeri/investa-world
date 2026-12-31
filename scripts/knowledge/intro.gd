extends Node
# Animasi pengenalan Knowledge Island: kamera terbang ke tiap wilayah.
const LAMA = 4.0
const ADEGAN = [
	["Selamat Datang di Knowledge Island!", "Pulau tempat belajar, bereksperimen, dan bereksplorasi.", Vector3(30, 20, 34), Vector3(-14, 16, 24), Vector3(0, 7, -20)],
	["Perpustakaan", "Grand Library, Reading Room, dan Hidden Archive.", Vector3(-100, 22, -68), Vector3(-106, 18, -108), Vector3(-145, 3, -90)],
	["Puzzle Chamber", "Pecahkan teka-teki di sini.", Vector3(-112, 20, 68), Vector3(-118, 16, 108), Vector3(-150, 3, 90)],
	["Mathematics Workshop", "Tantang kemampuan berhitungmu.", Vector3(14, 20, -138), Vector3(6, 16, -182), Vector3(-22, 3, -160)],
	["Pusat Sains", "Laboratorium dan ruang eksperimen air.", Vector3(116, 24, -64), Vector3(112, 19, -116), Vector3(155, 3, -78)],
	["Gudang Paket", "Bantu antar dan susun paket.", Vector3(118, 22, 62), Vector3(118, 18, 118), Vector3(155, 3, 90)],
	["Pagi di Knowledge Island", "Matahari terbit, warga mulai beraktivitas.", Vector3(60, 16, 70), Vector3(30, 14, 60), Vector3(-10, 4, -20), 6.2, 8.5],
	["Senja dan Malam", "Saat gelap, lampu kota dan jendela rumah menyala.", Vector3(45, 24, 55), Vector3(5, 20, 62), Vector3(0, 6, -20), 16.5, 21.5],
	["Bukit dan Hutan Cemara", "Daki bukit dan jelajahi hutannya.", Vector3(-100, 34, 30), Vector3(-110, 40, -30), Vector3(-190, 16, 0), 9.0, 9.0],
	["Pantai dan Mercusuar", "Pemandangan laut di ujung selatan pulau.", Vector3(-20, 34, 250), Vector3(5, 26, 280), Vector3(45, 10, 330), 17.0, 17.6],
	["Ayo Berpetualang!", "Temui Kak Guru untuk memulai misi.", Vector3(0, 85, 150), Vector3(0, 45, 80), Vector3(0, 0, -20)]]

var adegan: Array = ADEGAN
var kamera := Camera3D.new()
var lapis := CanvasLayer.new()
var judul := Label.new()
var isi := Label.new()
var tirai := ColorRect.new()
var disembunyikan := []
var lama_kamera: Camera3D
var waktu := 0.0
var jalan := false
var jam_awal := 7.0

func _process(delta: float):
	var w := get_parent()
	if not jalan:
		if not w.terkunci:
			if w.has_method("perlu_intro_peta") and not w.perlu_intro_peta():
				queue_free()
				return
			mulai()
		return
	waktu += delta
	var i := int(waktu / LAMA)
	if i >= adegan.size():
		selesai()
		return
	var d: Array = adegan[i]
	var f := waktu / LAMA - i
	var posisi: Vector3 = d[2].lerp(d[3], smoothstep(0.0, 1.0, f))
	posisi.y += sin(PI * f) * minf(d[2].distance_to(d[3]) * 0.025, 0.8)
	kamera.look_at_from_position(posisi, d[4])
	judul.text = d[0]
	var jam_kota := w.get_node_or_null("Waktu")
	if jam_kota:
		jam_kota.jam = lerpf(d[5], d[6], f) if d.size() > 5 else 9.0
	isi.text = d[1]
	tirai.color.a = 1.0 - smoothstep(0.0, 0.13, minf(f, 1.0 - f))

func mulai():
	var w := get_parent()
	jalan = true
	kamera.far = 1000.0
	kamera.fov = 58.0
	kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if w.has_node("Waktu"):
		jam_awal = w.get_node("Waktu").jam
		w.get_node("Waktu").tur = true
	w.terkunci = true
	lama_kamera = get_viewport().get_camera_3d()
	for c in w.find_children("*", "CanvasLayer", true, false):
		if c.visible:
			c.visible = false
			disembunyikan.append(c)
	add_child(kamera)
	kamera.look_at_from_position(adegan[0][2], adegan[0][4])
	kamera.make_current()
	lapis.layer = 20
	add_child(lapis)
	tirai.color = Color(0, 0, 0, 1)
	tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(tirai)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/inti/sinematik.gd").pasang_pita(lapis, 56.0, 150.0)
	for d in [[judul, -138, 38, Color("ffd66b")], [isi, -82, 24, Color.WHITE]]:
		var l: Label = d[0]
		lapis.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		l.offset_top = d[1]
		l.offset_bottom = d[1] + 50
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_size_override("font_size", d[2])
		l.add_theme_color_override("font_color", d[3])
		l.add_theme_color_override("font_outline_color", Color("101c2e"))
		l.add_theme_constant_override("outline_size", 3)
	var lewati := Button.new()
	lewati.text = "  Lewati  >>  "
	lapis.add_child(lewati)
	lewati.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	lewati.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	lewati.offset_top = 8
	lewati.offset_right = -10
	lewati.add_theme_font_size_override("font_size", 24)
	lewati.pressed.connect(selesai)

func _unhandled_input(e: InputEvent):
	if jalan and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		selesai()

func selesai():
	if is_queued_for_deletion(): return
	set_process(false)
	var dunia := get_parent()
	if is_instance_valid(dunia) and dunia.has_method("catat_intro_selesai"):
		dunia.catat_intro_selesai()
	if get_parent().has_node("Waktu"):
		get_parent().get_node("Waktu").jam = jam_awal
		get_parent().get_node("Waktu").tur = false
		get_parent().get_node("Waktu").jeda = 0.0
	if is_instance_valid(lama_kamera):
		lama_kamera.make_current()
	for c in disembunyikan:
		if is_instance_valid(c): c.visible = true
	get_parent().terkunci = false
	queue_free()

func _exit_tree() -> void:
	# Intro yang tidak jadi diputar belum memasang kamera dan UI ke scene tree.
	for node in [kamera, lapis, judul, isi, tirai]:
		if is_instance_valid(node) and node.get_parent() == null:
			node.free()
