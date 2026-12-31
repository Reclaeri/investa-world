extends CanvasLayer

const UKURAN := Vector2(1448, 1086)
const PER_HALAMAN := 4
var dunia: Node
var daftar: Array = []
var halaman := 0
var bingkai: Control
var isi_daftar: Control
var detail: PanelContainer
var baris: Array[Button] = []
var navigasi: HBoxContainer
var teks_halaman: Label
var animasi: Tween

func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	var latar := ColorRect.new()
	latar.name = "LatarBlur"
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform sampler2D layar : hint_screen_texture, filter_linear_mipmap, repeat_disable;
void fragment() {
    vec3 warna = textureLod(layar, SCREEN_UV, 3.0).rgb;
    COLOR = vec4(mix(warna, vec3(0.025, 0.045, 0.09), 0.20), 1.0);
}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	latar.material = material
	latar.mouse_filter = Control.MOUSE_FILTER_STOP
	latar.gui_input.connect(_klik_latar)
	add_child(latar)

	bingkai = Control.new()
	bingkai.name = "Bingkai"
	bingkai.size = UKURAN
	bingkai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bingkai)
	get_viewport().size_changed.connect(_atur_ukuran)
	_atur_ukuran()

	isi_daftar = Control.new()
	isi_daftar.size = UKURAN
	isi_daftar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bingkai.add_child(isi_daftar)
	var gambar := TextureRect.new()
	gambar.texture = load("res://aset/ui/panel_daftar_quest.png")
	gambar.size = UKURAN
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	isi_daftar.add_child(gambar)

	for i in PER_HALAMAN:
		var tombol := Button.new()
		tombol.name = "Quest%d" % (i + 1)
		tombol.position = Vector2(135, 342 + i * 164)
		tombol.size = Vector2(1170, 120)
		tombol.focus_mode = Control.FOCUS_ALL
		tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tombol.add_theme_stylebox_override("normal", _gaya(Color.TRANSPARENT, Color.TRANSPARENT, 0, 56))
		tombol.add_theme_stylebox_override("hover", _gaya(Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.45), 2, 56))
		tombol.add_theme_stylebox_override("pressed", _gaya(Color(0.02, 0.08, 0.22, 0.22), Color.TRANSPARENT, 0, 56))
		tombol.add_theme_stylebox_override("focus", _gaya(Color.TRANSPARENT, Color(1, 0.85, 0.32, 0.9), 3, 56))
		tombol.add_theme_stylebox_override("disabled", _gaya(Color(0.02, 0.08, 0.18, 0.28), Color.TRANSPARENT, 0, 56))
		tombol.pressed.connect(_pilih.bind(i))
		isi_daftar.add_child(tombol)
		var judul := Label.new()
		judul.name = "Judul"
		judul.position = Vector2(75, 17)
		judul.size = Vector2(1020, 48)
		judul.mouse_filter = Control.MOUSE_FILTER_IGNORE
		judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		judul.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		judul.clip_text = true
		judul.add_theme_font_size_override("font_size", 35)
		judul.add_theme_color_override("font_color", Color.WHITE)
		judul.add_theme_color_override("font_outline_color", Color("063b80"))
		judul.add_theme_constant_override("outline_size", 5)
		tombol.add_child(judul)
		var status := Label.new()
		status.name = "Status"
		status.position = Vector2(75, 67)
		status.size = Vector2(1020, 36)
		status.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.add_theme_font_size_override("font_size", 24)
		status.add_theme_color_override("font_color", Color("e8f6ff"))
		status.add_theme_color_override("font_outline_color", Color("063b80"))
		status.add_theme_constant_override("outline_size", 3)
		tombol.add_child(status)
		baris.append(tombol)

	var tutup := _tombol_kecil("✕")
	tutup.name = "TutupQuest"
	tutup.position = Vector2(1300, 215)
	tutup.size = Vector2(75, 75)
	tutup.pressed.connect(_tutup)
	isi_daftar.add_child(tutup)
	navigasi = HBoxContainer.new()
	navigasi.position = Vector2(480, 982)
	navigasi.size = Vector2(480, 58)
	navigasi.alignment = BoxContainer.ALIGNMENT_CENTER
	navigasi.add_theme_constant_override("separation", 20)
	isi_daftar.add_child(navigasi)
	var sebelum := _tombol_kecil("‹")
	sebelum.custom_minimum_size = Vector2(90, 55)
	sebelum.pressed.connect(func(): halaman -= 1; _isi_halaman())
	navigasi.add_child(sebelum)
	teks_halaman = Label.new()
	teks_halaman.custom_minimum_size = Vector2(175, 55)
	teks_halaman.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks_halaman.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	teks_halaman.add_theme_font_size_override("font_size", 24)
	navigasi.add_child(teks_halaman)
	var berikut := _tombol_kecil("›")
	berikut.custom_minimum_size = Vector2(90, 55)
	berikut.pressed.connect(func(): halaman += 1; _isi_halaman())
	navigasi.add_child(berikut)
	_isi_halaman()
	bingkai.pivot_offset = UKURAN / 2.0
	_atur_ukuran()
	bingkai.modulate.a = 0.0
	animasi = create_tween().set_parallel(true)
	animasi.tween_property(bingkai, "modulate:a", 1.0, 0.22)
	var skala_akhir := bingkai.scale
	bingkai.scale = skala_akhir * 0.96
	animasi.tween_property(bingkai, "scale", skala_akhir, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _atur_ukuran() -> void:
	if not is_instance_valid(bingkai): return
	var layar := get_viewport().get_visible_rect().size
	var skala := minf(layar.x * 0.94 / UKURAN.x, layar.y * 0.92 / UKURAN.y)
	bingkai.scale = Vector2.ONE * skala
	bingkai.position = (layar - UKURAN * skala) / 2.0 - bingkai.pivot_offset * (Vector2.ONE - bingkai.scale)

func _isi_halaman() -> void:
	var jumlah := maxi(1, ceili(float(daftar.size()) / PER_HALAMAN))
	halaman = clampi(halaman, 0, jumlah - 1)
	for i in PER_HALAMAN:
		var indeks := halaman * PER_HALAMAN + i
		var ada := indeks < daftar.size()
		var tombol := baris[i]
		tombol.disabled = not ada
		tombol.get_node("Judul").text = str(daftar[indeks].get("judul", "Quest")) if ada else "Belum ada quest"
		tombol.get_node("Status").text = str(daftar[indeks].get("status", "")) if ada else ""
		tombol.tooltip_text = "Lihat rincian quest" if ada else ""
	navigasi.visible = jumlah > 1
	teks_halaman.text = "%d / %d" % [halaman + 1, jumlah]
	navigasi.get_child(0).disabled = halaman == 0
	navigasi.get_child(2).disabled = halaman >= jumlah - 1

func _pilih(indeks: int) -> void:
	var pilihan := halaman * PER_HALAMAN + indeks
	if pilihan < daftar.size(): _buka_detail(daftar[pilihan])

func _buka_detail(q: Dictionary) -> void:
	isi_daftar.hide()
	if is_instance_valid(detail): detail.queue_free()
	detail = PanelContainer.new()
	detail.name = "DetailQuest"
	detail.position = Vector2(170, 120)
	detail.size = Vector2(1100, 850)
	detail.add_theme_stylebox_override("panel", _gaya(Color("fff5db"), Color("0661bb"), 14, 44))
	bingkai.add_child(detail)
	var margin := MarginContainer.new()
	for sisi in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + sisi, 40)
	detail.add_child(margin)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 18)
	margin.add_child(kolom)
	var judul := Label.new()
	judul.text = str(q.get("judul", "Quest"))
	judul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_size_override("font_size", 42)
	judul.add_theme_color_override("font_color", Color("07376d"))
	kolom.add_child(judul)
	var status := Label.new()
	status.text = str(q.get("status", ""))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 27)
	status.add_theme_color_override("font_color", Color("2675a6"))
	kolom.add_child(status)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kolom.add_child(scroll)
	var langkah := VBoxContainer.new()
	langkah.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	langkah.add_theme_constant_override("separation", 18)
	scroll.add_child(langkah)
	var urutan: Array = q.get("langkah", [])
	var sekarang := int(q.get("sekarang", 0))
	for i in urutan.size():
		var label := Label.new()
		var tanda := "✓" if i < sekarang else "➤" if i == sekarang and q.get("status", "") != "Belum dimulai" else "○"
		label.text = "%s  %d. %s" % [tanda, i + 1, urutan[i]]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_font_size_override("font_size", 28)
		label.add_theme_color_override("font_color", Color("12335e"))
		langkah.add_child(label)
	var aksi := HBoxContainer.new()
	aksi.alignment = BoxContainer.ALIGNMENT_CENTER
	aksi.add_theme_constant_override("separation", 24)
	kolom.add_child(aksi)
	var kembali := _tombol_kecil("Kembali")
	kembali.custom_minimum_size = Vector2(260, 70)
	kembali.pressed.connect(_kembali)
	aksi.add_child(kembali)
	var tutup := _tombol_kecil("Tutup")
	tutup.custom_minimum_size = Vector2(260, 70)
	tutup.pressed.connect(_tutup)
	aksi.add_child(tutup)

func _kembali() -> void:
	if is_instance_valid(detail): detail.queue_free()
	detail = null
	isi_daftar.show()

func _klik_latar(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		_tutup()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(detail): _kembali()
		else: _tutup()

func _tutup() -> void:
	if is_instance_valid(dunia): dunia.terkunci = false
	queue_free()

func _gaya(warna: Color, tepi: Color, lebar: int, radius: int) -> StyleBoxFlat:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.border_color = tepi
	gaya.set_border_width_all(lebar)
	gaya.set_corner_radius_all(radius)
	return gaya

func _tombol_kecil(teks: String) -> Button:
	var tombol := Button.new()
	tombol.text = teks
	tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tombol.add_theme_font_size_override("font_size", 30)
	tombol.add_theme_color_override("font_color", Color.WHITE)
	tombol.add_theme_stylebox_override("normal", _gaya(Color("076acb"), Color("003e83"), 4, 22))
	tombol.add_theme_stylebox_override("hover", _gaya(Color("18a5ed"), Color("ffd765"), 4, 22))
	tombol.add_theme_stylebox_override("pressed", _gaya(Color("004b9d"), Color("003e83"), 4, 22))
	return tombol
