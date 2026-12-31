extends CanvasLayer

const Data = preload("res://scripts/inti/pengaturan_data.gd")
const Grafik = preload("res://scripts/inti/grafik.gd")
const AKSEN := Color("ffd66e")
const TEKS := Color("ffffff")
const REDUP := Color("e3f0fc")
const GELAP := Color("17324f")
const KARTU := Color("4f86bc")
const SISI := Color("3d70a5")
const BARIS := Color("3b699a")
const REL := Color("2c527c")
var menu: Node
var dunia: Node
var konten: VBoxContainer
var navigasi: VBoxContainer
var tab := "Grafik"
var layar := Control.new()
var batas := MarginContainer.new()
var sisi := VBoxContainer.new()
var badan := HBoxContainer.new()
var gulir := ScrollContainer.new()
var ruang := MarginContainer.new()
var dialog: ColorRect
var ringkas := false
var faktor := 1.0

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 80
	Data.muat()
	add_child(layar)
	layar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var latar := ColorRect.new()
	latar.color = Color("12304fc7")
	layar.add_child(latar)
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	latar.mouse_filter = Control.MOUSE_FILTER_STOP
	layar.add_child(batas)
	batas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var kartu := PanelContainer.new()
	kartu.add_theme_stylebox_override("panel",gaya(KARTU,Color.TRANSPARENT,0,0,0))
	batas.add_child(kartu)
	kartu.add_child(badan)
	badan.add_theme_constant_override("separation",0)
	var alas := PanelContainer.new()
	var gaya_sisi := gaya(SISI,Color.TRANSPARENT,0,24,0)
	alas.add_theme_stylebox_override("panel",gaya_sisi)
	badan.add_child(alas)
	alas.add_child(sisi)
	sisi.add_theme_constant_override("separation",18)
	var judul := Label.new()
	judul.name = "JudulPengaturan"
	judul.text = "Pengaturan"
	judul.add_theme_color_override("font_color",TEKS)
	sisi.add_child(judul)
	navigasi = VBoxContainer.new()
	navigasi.size_flags_vertical = Control.SIZE_EXPAND_FILL
	navigasi.add_theme_constant_override("separation",6)
	sisi.add_child(navigasi)
	var tutup_tombol := Button.new()
	tutup_tombol.text = "Kembali"
	tutup_tombol.tooltip_text = "Esc"
	tutup_tombol.pressed.connect(tutup)
	poles_tombol(tutup_tombol,false)
	tutup_tombol.add_theme_stylebox_override("normal",gaya(Color("ffffff0d"),Color("ffffff1f"),1,12))
	sisi.add_child(tutup_tombol)
	ruang.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badan.add_child(ruang)
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ruang.add_child(gulir)
	var batang := gulir.get_v_scroll_bar()
	batang.add_theme_stylebox_override("scroll",gaya(Color.TRANSPARENT,Color.TRANSPARENT,0,3,4))
	for nama in ["grabber","grabber_highlight","grabber_pressed"]:
		batang.add_theme_stylebox_override(nama,gaya(REL,Color.TRANSPARENT,0,3,4))
	var isi := MarginContainer.new()
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	isi.add_theme_constant_override("margin_right",12)
	gulir.add_child(isi)
	konten = VBoxContainer.new()
	konten.add_theme_constant_override("separation",8)
	isi.add_child(konten)
	get_viewport().size_changed.connect(atur)
	if not get_window().size_changed.is_connected(atur): get_window().size_changed.connect(atur)
	atur()

func atur():
	faktor = maxf(.45,minf(1,get_viewport().get_stretch_transform().get_scale().x))
	var ukuran := get_viewport().get_visible_rect().size
	ringkas = ukuran.x*faktor < 800
	var lebar_sisi := (150 if ringkas else 260)/faktor
	var tepi := (16 if ringkas else 40)/faktor
	var samping := roundi(maxf(tepi,(ukuran.x-lebar_sisi-860/faktor)/2))
	for arah in ["left","right"]: ruang.add_theme_constant_override("margin_"+arah,samping)
	for arah in ["top","bottom"]: ruang.add_theme_constant_override("margin_"+arah,roundi(tepi))
	sisi.custom_minimum_size.x = lebar_sisi-48
	tampilkan()
	for n in layar.find_children("*","Label",true,false):
		var besar: int = n.get_meta("ukuran",17)
		if n.name == "JudulPengaturan": besar = 19 if ringkas else 25
		n.add_theme_font_size_override("font_size",roundi(besar/faktor))
	for n in layar.find_children("*","Button",true,false): n.add_theme_font_size_override("font_size",roundi(16/faktor))

func gaya(warna: Color, tepi: Color, lebar: int, jarak: int, sudut := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.border_color = tepi
	s.set_border_width_all(lebar)
	s.set_corner_radius_all(sudut)
	s.corner_detail = 12
	s.set_content_margin_all(jarak)
	return s

func poles_tombol(b: Button, aktif: bool):
	b.custom_minimum_size.y = 44/faktor
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var warna := GELAP if aktif else TEKS
	for nama in ["font_color","font_focus_color","font_pressed_color","font_hover_color","font_hover_pressed_color"]:
		b.add_theme_color_override(nama,warna)
	b.add_theme_stylebox_override("normal",gaya(AKSEN if aktif else Color.TRANSPARENT,Color.TRANSPARENT,0,12))
	b.add_theme_stylebox_override("hover",gaya(AKSEN.lightened(.15) if aktif else Color("ffffff12"),Color.TRANSPARENT,0,12))
	b.add_theme_stylebox_override("pressed",gaya(AKSEN.darkened(.1) if aktif else Color("ffffff1f"),Color.TRANSPARENT,0,12))
	b.add_theme_stylebox_override("focus",gaya(Color.TRANSPARENT,AKSEN.lightened(.3),2,12))

# Ikon bulat/kapsul digambar lewat kode, jadi tidak perlu aset tambahan.
func kapsul(lebar: int, tinggi: int, latar: Color, bulat: Color, posisi: float) -> ImageTexture:
	var w := roundi(lebar/faktor)
	var h := roundi(tinggi/faktor)
	var gambar := Image.create(w,h,false,Image.FORMAT_RGBA8)
	var r := h/2.0
	var pusat := Vector2(lerpf(r,w-r,posisi),r)
	for y in h:
		for x in w:
			var p := Vector2(x+.5,y+.5)
			var warna := latar
			warna.a *= clampf(r-p.distance_to(Vector2(clampf(p.x,r,w-r),r))+.5,0,1)
			var tutupan := clampf(r*(.72 if w > h else 1.0)-p.distance_to(pusat)+.5,0,1)
			gambar.set_pixel(x,y,warna.blend(Color(bulat,tutupan)))
	return ImageTexture.create_from_image(gambar)

func bersihkan(n: Node):
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func tampilkan():
	bersihkan(navigasi)
	bersihkan(konten)
	for nama in ["Grafik","Audio","Kontrol","Lainnya"]:
		var b := Button.new()
		b.text = nama
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		poles_tombol(b,tab==nama)
		b.pressed.connect(func(): tab = nama; atur())
		navigasi.add_child(b)
	var heading := Label.new()
	heading.text = tab
	heading.set_meta("ukuran",23)
	heading.add_theme_color_override("font_color",TEKS)
	konten.add_child(heading)
	var deskripsi := Label.new()
	deskripsi.text = {"Grafik":"Sesuaikan tampilan dengan perangkatmu.","Audio":"Atur suara untuk petualangan yang nyaman.","Kontrol":"Temukan pengaturan kamera yang paling nyaman.","Lainnya":"Kelola layar dan progres petualangan."}[tab]
	deskripsi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	deskripsi.set_meta("ukuran",15)
	deskripsi.add_theme_color_override("font_color",REDUP)
	konten.add_child(deskripsi)
	var jeda := Control.new()
	jeda.custom_minimum_size.y = 6
	konten.add_child(jeda)
	match tab:
		"Grafik": isi_grafik()
		"Audio": isi_audio()
		"Kontrol": isi_kontrol()
		"Lainnya": isi_lainnya()

func baris(nama: String) -> HBoxContainer:
	var panel := PanelContainer.new()
	var alas := gaya(BARIS,Color.TRANSPARENT,0,roundi(10/faktor),14)
	alas.content_margin_left = 18/faktor
	alas.content_margin_right = 16/faktor
	panel.add_theme_stylebox_override("panel",alas)
	konten.add_child(panel)
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation",roundi(12/faktor))
	var label := Label.new()
	label.text = nama
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",TEKS)
	if ringkas: isi.add_child(label)
	isi.add_child(h)
	if not ringkas: h.add_child(label)
	return h

func pilihan(nama: String, nilai: Array, terpilih: int, aksi: Callable):
	var h := baris(nama)
	var b := OptionButton.new()
	b.custom_minimum_size = Vector2(200,42)/faktor
	if ringkas: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	poles_tombol(b,false)
	for keadaan in [["normal",REL],["hover",REL.lightened(.1)],["pressed",REL]]:
		b.add_theme_stylebox_override(keadaan[0],gaya(keadaan[1],Color.TRANSPARENT,0,12))
	var menu_pilih := b.get_popup()
	menu_pilih.add_theme_stylebox_override("panel",gaya(SISI,REL,1,8))
	menu_pilih.add_theme_stylebox_override("hover",gaya(REL,Color.TRANSPARENT,0,4,8))
	menu_pilih.add_theme_font_size_override("font_size",roundi(16/faktor))
	for item in nilai: b.add_item(str(item))
	b.select(clampi(terpilih,0,nilai.size()-1))
	b.item_selected.connect(aksi)
	h.add_child(b)

func sakelar(nama: String, aktif: bool, aksi: Callable):
	var h := baris(nama)
	var b := CheckButton.new()
	b.button_pressed = aktif
	b.text = "Nyala" if aktif else "Mati"
	b.custom_minimum_size = Vector2(120,42)/faktor
	for kunci in ["font_color","font_pressed_color","font_hover_color","font_hover_pressed_color","font_focus_color"]:
		b.add_theme_color_override(kunci,REDUP)
	var nyala := kapsul(48,26,AKSEN,GELAP,1)
	var mati := kapsul(48,26,REL,Color.WHITE,0)
	for kunci in ["checked","checked_mirrored"]: b.add_theme_icon_override(kunci,nyala)
	for kunci in ["unchecked","unchecked_mirrored"]: b.add_theme_icon_override(kunci,mati)
	for kunci in ["normal","hover","pressed","hover_pressed"]: b.add_theme_stylebox_override(kunci,StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus",gaya(Color.TRANSPARENT,AKSEN,2,4))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.toggled.connect(func(nilai): b.text = "Nyala" if nilai else "Mati"; aksi.call(nilai))
	h.add_child(b)

func geser(nama: String, awal: float, rendah: float, tinggi: float, langkah: float, aksi: Callable, persen := false):
	var h := baris(nama)
	var slider := HSlider.new()
	slider.min_value = rendah
	slider.max_value = tinggi
	slider.step = langkah
	slider.value = awal
	slider.custom_minimum_size = Vector2(180,42)/faktor
	if ringkas: slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.add_theme_stylebox_override("slider",gaya(REL,Color.TRANSPARENT,0,4,8))
	for kunci in ["grabber_area","grabber_area_highlight"]:
		slider.add_theme_stylebox_override(kunci,gaya(AKSEN,Color.TRANSPARENT,0,4,8))
	var pegangan := kapsul(22,22,TEKS,TEKS,.5)
	for kunci in ["grabber","grabber_highlight"]: slider.add_theme_icon_override(kunci,pegangan)
	h.add_child(slider)
	var nilai := Label.new()
	nilai.custom_minimum_size.x = 58/faktor
	nilai.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	nilai.add_theme_color_override("font_color",AKSEN)
	h.add_child(nilai)
	var format = func(v): return "%d%%" % roundi(v*100) if persen else "%.1f" % v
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
			atur())
	var daftar := Grafik.pilihan_fps()
	var nama_fps := []
	for fps in daftar: nama_fps.append("%d FPS" % fps)
	pilihan("Batas FPS", nama_fps, daftar.find(setting.fps), func(i):
		if Grafik.simpan(Grafik.baca().tingkat, daftar[i]): perbarui_grafik())
	geser("Resolusi 3D", float(Data.baca("opsi_grafik", "skala", [0.6, 0.7, 0.9, 1.0][tingkat])), 0.5, 1.0, 0.05, func(v): atur_opsi("skala", v), true)
	var kelompok := Label.new()
	kelompok.text = "Efek visual"
	kelompok.add_theme_color_override("font_color",REDUP)
	konten.add_child(kelompok)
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
	petunjuk.text = "WASD: gerak  |  Shift: sprint  |  Spasi: lompat\nE: interaksi  |  B: toko  |  R: sepeda\nKlik kanan / panah: kamera"
	petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	petunjuk.add_theme_color_override("font_color", REDUP)
	konten.add_child(petunjuk)

func isi_lainnya():
	var penuh := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	sakelar("Layar penuh", penuh, func(v):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v else DisplayServer.WINDOW_MODE_WINDOWED)
		Data.simpan("layar", "penuh", v))
	if is_instance_valid(menu):
		var reset := Button.new()
		reset.text = "Reset progres"
		poles_tombol(reset,false)
		reset.custom_minimum_size.y = 48/faktor
		for nama in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			reset.add_theme_color_override(nama,Color("2a1210"))
		reset.add_theme_stylebox_override("normal",gaya(Color("ff9c8f"),Color.TRANSPARENT,0,12))
		reset.add_theme_stylebox_override("hover",gaya(Color("ffb2a8"),Color.TRANSPARENT,0,12))
		reset.pressed.connect(konfirmasi_reset)
		konten.add_child(reset)

func tulisan_dialog(teks: String, besar: int, warna: Color) -> Label:
	var l := Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.set_meta("ukuran",besar)
	l.add_theme_font_size_override("font_size",roundi(besar/faktor))
	l.add_theme_color_override("font_color",warna)
	return l

func tombol_dialog(teks: String, warna: Color, warna_teks: Color, aksi: Callable) -> Button:
	var b := Button.new()
	b.text = teks
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	poles_tombol(b,false)
	b.add_theme_font_size_override("font_size",roundi(16/faktor))
	for nama in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(nama,warna_teks)
	b.add_theme_stylebox_override("normal",gaya(warna,Color.TRANSPARENT,0,12))
	b.add_theme_stylebox_override("hover",gaya(warna.lightened(.1),Color.TRANSPARENT,0,12))
	b.add_theme_stylebox_override("pressed",gaya(warna.darkened(.1),Color.TRANSPARENT,0,12))
	b.pressed.connect(aksi)
	return b

func tutup_dialog():
	if not is_instance_valid(dialog): return
	layar.remove_child(dialog)
	dialog.queue_free()
	dialog = null

func buat_dialog(judul: String, pesan: String) -> HBoxContainer:
	tutup_dialog()
	dialog = ColorRect.new()
	dialog.color = Color("0f2742cc")
	layar.add_child(dialog)
	dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tengah := CenterContainer.new()
	dialog.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var kartu := PanelContainer.new()
	var alas := gaya(KARTU,Color("ffffff1f"),1,roundi(28/faktor),20)
	alas.shadow_color = Color(0,0,0,.4)
	alas.shadow_size = 24
	kartu.add_theme_stylebox_override("panel",alas)
	tengah.add_child(kartu)
	var isi := VBoxContainer.new()
	isi.custom_minimum_size.x = minf(380/faktor,get_viewport().get_visible_rect().size.x-96/faktor)
	isi.add_theme_constant_override("separation",roundi(14/faktor))
	kartu.add_child(isi)
	isi.add_child(tulisan_dialog(judul,22,TEKS))
	isi.add_child(tulisan_dialog(pesan,15,REDUP))
	var deret := HBoxContainer.new()
	deret.add_theme_constant_override("separation",roundi(10/faktor))
	isi.add_child(deret)
	return deret

func konfirmasi_reset():
	var deret := buat_dialog("Reset semua progres?","Progres di semua tingkat akan dihapus dan tidak bisa dikembalikan. Pengaturanmu tetap tersimpan.")
	var batal := tombol_dialog("Batal",REL,TEKS,tutup_dialog)
	deret.add_child(batal)
	deret.add_child(tombol_dialog("Ya, reset",Color("ff9c8f"),Color("2a1210"),jalankan_reset))
	batal.grab_focus()

func jalankan_reset():
	if not is_instance_valid(menu): return
	menu.reset_progres()
	var deret := buat_dialog("Progres sudah direset","Petualanganmu bisa dimulai lagi dari awal.")
	var oke := tombol_dialog("Selesai",AKSEN,GELAP,tutup_dialog)
	deret.add_child(oke)
	oke.grab_focus()

func tutup():
	queue_free()

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if is_instance_valid(dialog): tutup_dialog()
		else: tutup()
