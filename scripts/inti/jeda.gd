extends CanvasLayer

const UKURAN = Vector2(941, 1672)
const JENJANG = ["TK", "SD 1-3", "SD 4-6"]
var dunia: Node
var lapisan: Control
var kanvas: Control
var tirai: ColorRect
var tombol_lobby: Button
var tombol_simpan: Button
var tombol_pengaturan: Button
var status_simpan: Label
var kelas: Label
var angka_xp: Label
var angka_koin: Label
var angka_bintang: Label
var animasi: Tween
var kamera: Camera3D
var posisi_kamera_sebelum := Vector3.ZERO

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	lapisan = Control.new()
	add_child(lapisan)
	lapisan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tirai = ColorRect.new()
	tirai.color = Color(0.35, 0.37, 0.4, 0.28)
	tirai.mouse_filter = Control.MOUSE_FILTER_STOP
	lapisan.add_child(tirai)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kanvas = Control.new()
	kanvas.size = UKURAN
	kanvas.mouse_filter = Control.MOUSE_FILTER_STOP
	lapisan.add_child(kanvas)
	var gambar = TextureRect.new()
	gambar.name = "GambarPause"
	gambar.texture = load("res://aset/ui/pause_ke_menu.png" if dunia.lokasi == 0 else "res://aset/ui/pause_ke_lobby.png")
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.size = UKURAN
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanvas.add_child(gambar)
	# Angka pada gambar diganti dengan progres aktif.
	kelas = nilai(Rect2(478, 615, 108, 56), Color("d8effb"), 42)
	angka_xp = nilai(Rect2(382, 710, 315, 60), Color("fef6ea"), 44)
	angka_koin = nilai(Rect2(382, 809, 315, 60), Color("fdf6ea"), 44)
	angka_bintang = nilai(Rect2(382, 906, 315, 60), Color("fdf6ea"), 44)
	for l in [angka_xp, angka_koin, angka_bintang]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	status_simpan = Label.new()
	status_simpan.position = Vector2(230, 997)
	status_simpan.size = Vector2(480, 38)
	status_simpan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_simpan.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_simpan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_simpan.add_theme_font_size_override("font_size", 24)
	status_simpan.add_theme_color_override("font_color", Color("075b44"))
	kanvas.add_child(status_simpan)
	tombol_gambar(Rect2(153, 1046, 635, 135), lanjut).name = "LanjutBermain"
	tombol_simpan = tombol_gambar(Rect2(153, 1203, 635, 132), simpan)
	tombol_simpan.name = "SimpanProgres"
	tombol_pengaturan = tombol_gambar(Rect2(151, 1352, 638, 132), buka_pengaturan)
	tombol_pengaturan.name = "Pengaturan"
	var tujuan = tombol_gambar(Rect2(152, 1507, 635, 135), ke_menu if dunia.lokasi == 0 else ke_lobby)
	tujuan.name = "MenuUtama" if dunia.lokasi == 0 else "KembaliLobby"
	if dunia.lokasi != 0: tombol_lobby = tujuan
	get_viewport().size_changed.connect(atur_ukuran)
	atur_ukuran()
	lapisan.hide()

func nilai(r: Rect2, latar: Color, ukuran: int) -> Label:
	var penutup = ColorRect.new()
	penutup.color = latar
	penutup.position = r.position
	penutup.size = r.size
	penutup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanvas.add_child(penutup)
	var l = Label.new()
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", Color("05245f"))
	kanvas.add_child(l)
	return l

func tombol_gambar(r: Rect2, aksi: Callable) -> Button:
	var b = Button.new()
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for keadaan in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(keadaan, StyleBoxEmpty.new())
	var kilap = Panel.new()
	kilap.size = r.size
	kilap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gaya = StyleBoxFlat.new()
	gaya.bg_color = Color(1, 1, 1, 0.32)
	gaya.set_corner_radius_all(65)
	kilap.add_theme_stylebox_override("panel", gaya)
	kilap.modulate.a = 0.0
	b.add_child(kilap)
	b.mouse_entered.connect(kilau.bind(kilap, 0.45))
	b.mouse_exited.connect(kilau.bind(kilap, 0.0))
	b.button_down.connect(kilau.bind(kilap, 0.85))
	b.button_up.connect(kilau.bind(kilap, 0.45))
	b.pressed.connect(aksi)
	kanvas.add_child(b)
	return b

func kilau(n: Control, alpha: float):
	var tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(n, "modulate:a", alpha, 0.12)

func atur_ukuran():
	var layar = get_viewport().get_visible_rect().size
	var skala = minf(layar.y / UKURAN.y, layar.x * 0.65 / UKURAN.x)
	kanvas.scale = Vector2.ONE * skala
	kanvas.position = Vector2(0, (layar.y - UKURAN.y * skala) / 2.0)

func buka_pengaturan():
	if get_node_or_null("PanelPengaturan"): return
	var panel = preload("res://scripts/inti/pengaturan_ui.gd").new()
	panel.name = "PanelPengaturan"
	panel.dunia = dunia
	add_child(panel)

func _input(event: InputEvent):
	if not is_instance_valid(lapisan) or not lapisan.visible or get_node_or_null("PanelPengaturan"):
		return
	var mouse = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	var sentuh = event is InputEventScreenTouch and event.pressed
	if (mouse or sentuh) and not kanvas.get_global_rect().has_point(event.position):
		get_viewport().set_input_as_handled()
		lanjut()

func buka():
	if dunia.terkunci or get_tree().paused:
		return
	status_simpan.text = ""
	kelas.text = JENJANG[dunia.jenjang]
	kelas.add_theme_font_size_override("font_size", 42 if dunia.jenjang == 0 else 32)
	angka_xp.text = "XP %d" % dunia.xp
	angka_koin.text = "Koin %d" % dunia.koin
	angka_bintang.text = "Bintang %d" % dunia.bintang
	for l in [angka_xp, angka_koin, angka_bintang]:
		l.add_theme_font_size_override("font_size", 44 if l.text.length() < 12 else 30)
	lapisan.show()
	get_tree().paused = true
	atur_ukuran()
	if animasi and animasi.is_valid(): animasi.kill()
	kamera = get_viewport().get_camera_3d()
	if kamera and dunia.pivot.is_ancestor_of(kamera):
		posisi_kamera_sebelum = kamera.position
	else:
		kamera = null
	var tujuan = kanvas.position
	kanvas.position.x = -UKURAN.x * kanvas.scale.x
	tirai.modulate.a = 0.0
	animasi = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	animasi.tween_property(kanvas, "position", tujuan, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animasi.tween_property(tirai, "modulate:a", 1.0, 0.25)
	if kamera:
		animasi.tween_property(kamera, "position", posisi_kamera_sebelum * 0.75, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func lanjut():
	if animasi and animasi.is_valid(): animasi.kill()
	if is_instance_valid(kamera): kamera.position = posisi_kamera_sebelum
	kamera = null
	lapisan.hide()
	get_tree().paused = false

func ke_lobby():
	lanjut()
	dunia.pindah(0)

func ke_menu():
	lanjut()
	if not dunia.simpan_saat_ini():
		dunia.buka_panel("Progres belum berhasil disimpan. Periksa penyimpanan lalu coba lagi.")
		dunia.tombol(dunia.panel, "Kembali", dunia.tutup_panel)
		return
	dunia.keluar_ke_menu()

func simpan():
	var berhasil: bool = dunia.simpan_saat_ini()
	status_simpan.text = "✓ Progres tersimpan" if berhasil else "Gagal menyimpan progres"
	status_simpan.add_theme_color_override("font_color", Color("075b44") if berhasil else Color("b52c35"))

func _unhandled_input(event):
	if get_node_or_null("PanelPengaturan"): return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		if lapisan.visible:
			lanjut()
		elif not dunia.terkunci:
			buka()
		else:
			return
		get_viewport().set_input_as_handled()

