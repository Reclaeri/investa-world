extends CanvasLayer

const UKURAN = Vector2(906, 1735)
const JENJANG = ["TK", "SD 1-3", "SD 4-6"]
var dunia: Node
var lapisan: Control
var kanvas: Control
var tirai: ColorRect
var tombol_lobby: Button
var tombol_simpan: Button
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
	lapisan.add_child(tirai)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kanvas = Control.new()
	kanvas.size = UKURAN
	lapisan.add_child(kanvas)
	var gambar = TextureRect.new()
	gambar.texture = load("res://aset/ui/pause_menu_ivory.png")
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.size = UKURAN
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanvas.add_child(gambar)
	# Tutupi angka contoh pada gambar dengan angka progres yang sebenarnya.
	kelas = nilai(Rect2(455, 551, 115, 52), Color("bfe5fb"), 40)
	angka_xp = nilai(Rect2(370, 642, 300, 57), Color("fbf5e8"), 43)
	angka_koin = nilai(Rect2(370, 734, 300, 57), Color("fbf4e7"), 43)
	angka_bintang = nilai(Rect2(370, 824, 300, 57), Color("fcf4e7"), 43)
	for l in [angka_xp, angka_koin, angka_bintang]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	tombol_gambar(Rect2(152, 942, 600, 127), lanjut)
	tombol_gambar(Rect2(152, 1085, 600, 128), ke_menu)
	if dunia.lokasi != 0:
		tombol_lobby = Button.new()
		tombol_lobby.text = "←  Kembali ke lobby"
		tombol_lobby.custom_minimum_size = Vector2(205, 52)
		tombol_lobby.add_theme_font_size_override("font_size", 18)
		for keadaan in ["normal", "hover", "pressed"]:
			var gaya = StyleBoxFlat.new()
			gaya.bg_color = Color("46a880") if keadaan == "normal" else Color("65c49a") if keadaan == "hover" else Color("31835f")
			gaya.set_corner_radius_all(14)
			gaya.set_content_margin_all(12)
			tombol_lobby.add_theme_stylebox_override(keadaan, gaya)
		tombol_lobby.pressed.connect(ke_lobby)
		lapisan.add_child(tombol_lobby)
	tombol_simpan = Button.new()
	tombol_simpan.text = "💾  Simpan progres"
	tombol_simpan.custom_minimum_size = Vector2(205, 52)
	tombol_simpan.add_theme_font_size_override("font_size", 18)
	for keadaan in ["normal", "hover", "pressed"]:
		var gaya = StyleBoxFlat.new()
		gaya.bg_color = Color("3187d9") if keadaan == "normal" else Color("55a7eb") if keadaan == "hover" else Color("2363a7")
		gaya.set_corner_radius_all(14)
		gaya.set_content_margin_all(12)
		tombol_simpan.add_theme_stylebox_override(keadaan, gaya)
	tombol_simpan.pressed.connect(simpan)
	lapisan.add_child(tombol_simpan)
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

func tombol_gambar(r: Rect2, aksi: Callable):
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

func kilau(n: Control, alpha: float):
	var tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(n, "modulate:a", alpha, 0.12)

func atur_ukuran():
	var layar = get_viewport().get_visible_rect().size
	var skala = minf(layar.y / UKURAN.y, layar.x * 0.65 / UKURAN.x)
	kanvas.scale = Vector2.ONE * skala
	kanvas.position = Vector2(0, (layar.y - UKURAN.y * skala) / 2.0)
	if tombol_lobby:
		tombol_lobby.position = Vector2(UKURAN.x * skala + 24, 24)
	tombol_simpan.position = Vector2(UKURAN.x * skala + 24, 90 if tombol_lobby else 24)

func buka():
	if dunia.terkunci or get_tree().paused:
		return
	if tombol_lobby:
		tombol_lobby.show()
	tombol_simpan.text = "💾  Simpan progres"
	kelas.text = JENJANG[dunia.jenjang]
	kelas.add_theme_font_size_override("font_size", 40 if dunia.jenjang == 0 else 25)
	angka_xp.text = "XP %d" % dunia.xp
	angka_koin.text = "Koin %d" % dunia.koin
	angka_bintang.text = "Bintang %d" % dunia.bintang
	for l in [angka_xp, angka_koin, angka_bintang]:
		l.add_theme_font_size_override("font_size", 43 if l.text.length() < 12 else 30)
	lapisan.show()
	get_tree().paused = true
	atur_ukuran()
	if animasi and animasi.is_valid():
		animasi.kill()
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
	if animasi and animasi.is_valid():
		animasi.kill()
	if is_instance_valid(kamera):
		kamera.position = posisi_kamera_sebelum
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
	tombol_simpan.text = "✓  Progres disimpan" if dunia.simpan_saat_ini() else "Gagal menyimpan"

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		if lapisan.visible:
			lanjut()
		elif not dunia.terkunci:
			buka()
		else:
			return
		get_viewport().set_input_as_handled()
