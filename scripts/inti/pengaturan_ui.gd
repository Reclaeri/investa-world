extends CanvasLayer

const Data = preload("res://scripts/inti/pengaturan_data.gd")
const Grafik = preload("res://scripts/inti/grafik.gd")
var menu: Node
var dunia: Node
var konten: VBoxContainer
var navigasi: VBoxContainer
var tab := "Grafik"

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 80
	Data.muat()
	var layar := Control.new()
	add_child(layar)
	layar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tirai := ColorRect.new()
	tirai.color = Color(0.07, 0.12, 0.2, 0.68)
	layar.add_child(tirai)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tengah := CenterContainer.new()
	layar.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	var ukuran := get_viewport().get_visible_rect().size
	panel.custom_minimum_size = Vector2(minf(1000, ukuran.x * 0.94), minf(650, ukuran.y * 0.9))
	panel.add_theme_stylebox_override("panel", gaya(Color("fff8e9"), Color("268be8"), 5, 24))
	tengah.add_child(panel)
	var vertikal := VBoxContainer.new()
	vertikal.add_theme_constant_override("separation", 16)
	panel.add_child(vertikal)
	var judul := HBoxContainer.new()
	vertikal.add_child(judul)
	var nama := Label.new()
	nama.text = "PENGATURAN"
	nama.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nama.add_theme_font_size_override("font_size", 30)
	nama.add_theme_color_override("font_color", Color("08275b"))
	judul.add_child(nama)
	var silang := Button.new()
	silang.text = "✕"
	silang.custom_minimum_size = Vector2(48, 42)
	silang.add_theme_stylebox_override("normal", gaya(Color("4177b8"), Color.TRANSPARENT, 0, 5))
	silang.add_theme_stylebox_override("hover", gaya(Color("2f8cff"), Color.TRANSPARENT, 0, 5))
	silang.pressed.connect(tutup)
	judul.add_child(silang)
	var isi := HBoxContainer.new()
	isi.size_flags_vertical = Control.SIZE_EXPAND_FILL
	isi.add_theme_constant_override("separation", 16)
	vertikal.add_child(isi)
	navigasi = VBoxContainer.new()
	navigasi.custom_minimum_size.x = minf(190, ukuran.x * 0.23)
	navigasi.add_theme_constant_override("separation", 10)
	isi.add_child(navigasi)
	var gulir := ScrollContainer.new()
	gulir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gulir.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	isi.add_child(gulir)
	konten = VBoxContainer.new()
	konten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	konten.add_theme_constant_override("separation", 12)
	gulir.add_child(konten)
	tampilkan()

func gaya(warna: Color, tepi: Color, lebar: int, jarak: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.border_color = tepi
	s.set_border_width_all(lebar)
	s.set_corner_radius_all(18)
	s.set_content_margin_all(jarak)
	return s

func bersihkan(n: Node):
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func tampilkan():
	bersihkan(navigasi)
	bersihkan(konten)
	for nama in ["Grafik", "Audio", "Kontrol", "Lainnya"]:
		var b := Button.new()
		b.text = nama
		b.custom_minimum_size.y = 50
		b.add_theme_font_size_override("font_size", 20)
		b.add_theme_stylebox_override("normal", gaya(Color("2f8cff") if tab == nama else Color("62789a"), Color.TRANSPARENT, 0, 9))
		b.pressed.connect(func(): tab = nama; tampilkan())
		navigasi.add_child(b)
	var heading := Label.new()
	heading.text = tab
	heading.add_theme_font_size_override("font_size", 26)
	heading.add_theme_color_override("font_color", Color("08275b"))
	konten.add_child(heading)
	match tab:
		"Grafik": isi_grafik()
		"Audio": isi_audio()
		"Kontrol": isi_kontrol()
		"Lainnya": isi_lainnya()

func baris(nama: String) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", gaya(Color("edf5fb"), Color("d5e6ee"), 2, 10))
	konten.add_child(panel)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	panel.add_child(h)
	var label := Label.new()
	label.text = nama
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color("08275b"))
	h.add_child(label)
	return h

func pilihan(nama: String, nilai: Array, terpilih: int, aksi: Callable):
	var h := baris(nama)
	var b := OptionButton.new()
	b.custom_minimum_size = Vector2(165, 44)
	b.add_theme_font_size_override("font_size", 18)
	for keadaan in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_color_override("font_" + keadaan + "_color", Color("08275b"))
	b.add_theme_color_override("font_color", Color("08275b"))
	b.add_theme_stylebox_override("normal", gaya(Color("d2e6f8"), Color("82b8e5"), 1, 8))
	b.add_theme_stylebox_override("hover", gaya(Color("bdddf8"), Color("5c9edb"), 1, 8))
	b.add_theme_stylebox_override("pressed", gaya(Color("a8d0f4"), Color("5c9edb"), 1, 8))
	for item in nilai: b.add_item(str(item))
	b.select(clampi(terpilih, 0, nilai.size() - 1))
	b.item_selected.connect(aksi)
	h.add_child(b)

func sakelar(nama: String, aktif: bool, aksi: Callable):
	var h := baris(nama)
	var b := CheckButton.new()
	b.button_pressed = aktif
	b.text = "Nyala" if aktif else "Mati"
	b.add_theme_font_size_override("font_size", 18)
	for keadaan in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(keadaan, Color("08275b"))
	b.toggled.connect(func(nilai): b.text = "Nyala" if nilai else "Mati"; aksi.call(nilai))
	h.add_child(b)

func geser(nama: String, awal: float, rendah: float, tinggi: float, langkah: float, aksi: Callable, persen := false):
	var h := baris(nama)
	var slider := HSlider.new()
	slider.min_value = rendah
	slider.max_value = tinggi
	slider.step = langkah
	slider.value = awal
	slider.custom_minimum_size = Vector2(160, 44)
	h.add_child(slider)
	var nilai := Label.new()
	nilai.custom_minimum_size.x = 56
	nilai.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	nilai.add_theme_font_size_override("font_size", 18)
	nilai.add_theme_color_override("font_color", Color("08275b"))
	h.add_child(nilai)
	var format = func(v): return "%d%%" % roundi(v * 100.0) if persen else "%.1f" % v
	nilai.text = format.call(awal)
	slider.value_changed.connect(func(v): nilai.text = format.call(v); aksi.call(v))

func perbarui_grafik():
	var setting := Grafik.baca()
	Grafik.terapkan_fps(setting.fps)
	for n in get_tree().get_nodes_in_group("kontrol_grafik"):
		n.tingkat = setting.tingkat
		n.terapkan()

func atur_opsi(kunci: String, nilai: Variant):
	if Data.simpan("opsi_grafik", kunci, nilai): perbarui_grafik()

func isi_grafik():
	var setting := Grafik.baca()
	var tingkat: int = setting.tingkat
	pilihan("Kualitas grafik", Grafik.NAMA, tingkat, func(i):
		if Grafik.simpan(i, Grafik.baca().fps):
			Data.simpan("opsi_grafik", "skala", [0.6, 0.7, 0.9, 1.0][i])
			Data.simpan("opsi_grafik", "bayangan", i >= 2)
			Data.simpan("opsi_grafik", "bloom", i >= 2)
			Data.simpan("opsi_grafik", "ssao", i >= 3)
			perbarui_grafik()
			tampilkan())
	var daftar := Grafik.pilihan_fps()
	var nama_fps := []
	for fps in daftar: nama_fps.append("%d FPS" % fps)
	pilihan("Batas FPS", nama_fps, daftar.find(setting.fps), func(i):
		if Grafik.simpan(Grafik.baca().tingkat, daftar[i]): perbarui_grafik())
	geser("Resolusi 3D", float(Data.baca("opsi_grafik", "skala", [0.6, 0.7, 0.9, 1.0][tingkat])), 0.5, 1.0, 0.05, func(v): atur_opsi("skala", v), true)
	sakelar("Bayangan", bool(Data.baca("opsi_grafik", "bayangan", tingkat >= 2)), func(v): atur_opsi("bayangan", v))
	sakelar("Bloom / kilau", bool(Data.baca("opsi_grafik", "bloom", tingkat >= 2)), func(v): atur_opsi("bloom", v))
	sakelar("Ambient occlusion (SSAO)", bool(Data.baca("opsi_grafik", "ssao", tingkat >= 3)), func(v): atur_opsi("ssao", v))
	sakelar("Langit HDRI (Lobby & Money)", bool(Data.baca("opsi_grafik", "hdri", true)), func(v): atur_opsi("hdri", v))
	sakelar("Color grading", bool(Data.baca("opsi_grafik", "grading", true)), func(v): atur_opsi("grading", v))

func isi_audio():
	for d in [["Volume utama", "Master"], ["Musik dan suasana", "Musik"], ["Efek suara", "Efek"]]:
		var bus: String = d[1]
		geser(d[0], float(Data.baca("audio", bus, 1.0)), 0.0, 1.0, 0.05, func(v): Data.atur_volume(bus, v), true)

func isi_kontrol():
	geser("Sensitivitas kamera horizontal", Data.sens_x, 0.3, 2.5, 0.1, func(v): Data.atur_kamera("sens_x", v))
	geser("Sensitivitas kamera vertikal", Data.sens_y, 0.3, 2.5, 0.1, func(v): Data.atur_kamera("sens_y", v))
	sakelar("Balik arah vertikal mouse", Data.balik_y, func(v): Data.atur_kamera("balik_y", v))
	var jarak := float(Data.baca("kontrol", "jarak_awal", 12.0))
	geser("Jarak awal kamera", jarak, 5.0, 22.0, 0.5, func(v):
		Data.simpan("kontrol", "jarak_awal", v)
		if is_instance_valid(dunia) and is_instance_valid(dunia.pivot):
			dunia.jarak_kamera = v
			var lengan: SpringArm3D = dunia.pivot.get_child(0)
			lengan.spring_length = v)
	var petunjuk := Label.new()
	petunjuk.text = "WASD bergerak • Shift sprint • Panah / klik kanan mengatur kamera • E berinteraksi"
	petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	petunjuk.add_theme_color_override("font_color", Color("40556d"))
	konten.add_child(petunjuk)

func isi_lainnya():
	var penuh := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	sakelar("Layar penuh", penuh, func(v):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v else DisplayServer.WINDOW_MODE_WINDOWED)
		Data.simpan("layar", "penuh", v))
	if is_instance_valid(menu):
		var reset := Button.new()
		reset.text = "Reset progres…"
		reset.custom_minimum_size.y = 48
		reset.pressed.connect(func():
			var asal = menu
			queue_free()
			asal.buka(asal.konfirmasi_reset))
		konten.add_child(reset)

func tutup():
	queue_free()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		tutup()
