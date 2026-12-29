extends Control

signal selesai(ok: bool)

const POSTER = preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/04_Official_Environmental_Festival_Poster.png")
const WARNA_TEKS := Color("e8f3f4")
const WARNA_REDUP := Color("a4bdc7")
const WARNA_AKSEN := Color("82e2c5")

class BidangPoster extends Button:
	var gambar: Texture2D
	var indeks: int
	var target := false
	var saat_dilepas: Callable

	func _get_drag_data(_posisi: Vector2) -> Variant:
		if target or disabled:
			return null
		var pratinjau := TextureRect.new()
		pratinjau.texture = gambar
		pratinjau.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pratinjau.size = size
		pratinjau.position = -size * .5
		var wadah := Control.new()
		wadah.add_child(pratinjau)
		set_drag_preview(wadah)
		return indeks

	func _can_drop_data(_posisi: Vector2, data: Variant) -> bool:
		return target and not disabled and data is int

	func _drop_data(_posisi: Vector2, data: Variant):
		saat_dilepas.call(data, indeks)

var w
var jumlah: int
var tersusun: Array[int] = []
var potongan: Array[Texture2D] = []
var sumber: Array[BidangPoster] = []
var slot: Array[BidangPoster] = []
var gambar_slot: Array[TextureRect] = []
var dipilih := -1
var tertutup := false
var monitor := PanelContainer.new()
var status: Label
var pesan: Label
var tombol_lanjut := Button.new()
var gambar_utuh: TextureRect
var panduan: TextureRect

func mulai(desa):
	w = desa
	jumlah = 2 + w.jenjang
	for indeks in w.progres_meja.get(8, []):
		if indeks is int and indeks >= 0 and indeks < jumlah and indeks not in tersusun:
			tersusun.append(indeks)
	for indeks in jumlah:
		var atlas := AtlasTexture.new()
		atlas.atlas = POSTER
		var lebar := POSTER.get_width() / float(jumlah)
		atlas.region = Rect2(indeks * lebar, 0, lebar, POSTER.get_height())
		atlas.filter_clip = true
		potongan.append(atlas)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bangun_monitor()
	resized.connect(atur_ukuran)
	atur_ukuran()
	perbarui()
	perbarui_pesan("Pilih potongan di kiri, lalu pilih tempatnya pada poster.")

func bangun_monitor():
	var latar := ColorRect.new()
	latar.color = Color("101e27")
	add_child(latar)
	latar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tengah := CenterContainer.new()
	add_child(tengah)
	tengah.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dudukan := VBoxContainer.new()
	dudukan.add_theme_constant_override("separation", 0)
	tengah.add_child(dudukan)
	dudukan.add_child(monitor)
	monitor.add_theme_stylebox_override("panel", bingkai(Color("303d49"), Color("667985"), 16, 8))
	var unit := VBoxContainer.new()
	unit.add_theme_constant_override("separation", 5)
	monitor.add_child(unit)
	var layar := PanelContainer.new()
	layar.size_flags_vertical = SIZE_EXPAND_FILL
	layar.add_theme_stylebox_override("panel", bingkai(Color("142631"), Color("10191e"), 7, 10))
	unit.add_child(layar)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 8)
	layar.add_child(isi)
	var baris := HBoxContainer.new()
	isi.add_child(baris)
	var judul := label_teks("Arsip Utara", 21, WARNA_TEKS)
	judul.size_flags_horizontal = SIZE_EXPAND_FILL
	baris.add_child(judul)
	status = label_teks("", 15, WARNA_AKSEN)
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	baris.add_child(status)
	var keluar := Button.new()
	keluar.text = "Keluar"
	keluar.custom_minimum_size.y = 32
	keluar.pressed.connect(akhiri.bind(false))
	baris.add_child(keluar)
	isi.add_child(HSeparator.new())

	var ruang := HBoxContainer.new()
	ruang.add_theme_constant_override("separation", 9)
	ruang.size_flags_vertical = SIZE_EXPAND_FILL
	isi.add_child(ruang)
	var sisi_kiri := kolom(ruang, "Potongan arsip", 1.0)
	var rak := bidang_aspek(1.05)
	sisi_kiri.add_child(rak)
	var keping := HBoxContainer.new()
	keping.add_theme_constant_override("separation", 4)
	rak.add_child(keping)
	sumber.resize(jumlah)
	for urutan in jumlah:
		var indeks := posmod(urutan + 1, jumlah)
		var bagian := BidangPoster.new()
		bagian.indeks = indeks
		bagian.gambar = potongan[indeks]
		bagian.tooltip_text = "Pilih potongan"
		bagian.size_flags_horizontal = SIZE_EXPAND_FILL
		var gambar := tekstur(potongan[indeks])
		bagian.add_child(gambar)
		gambar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		gambar.offset_left = 2
		gambar.offset_top = 2
		gambar.offset_right = -2
		gambar.offset_bottom = -2
		bagian.pressed.connect(pilih.bind(indeks))
		keping.add_child(bagian)
		sumber[indeks] = bagian

	var sisi_kanan := kolom(ruang, "Poster festival", 1.35)
	var proporsi := bidang_aspek(float(POSTER.get_width()) / POSTER.get_height())
	sisi_kanan.add_child(proporsi)
	var bidang := Control.new()
	proporsi.add_child(bidang)
	panduan = tekstur(POSTER)
	panduan.modulate.a = .25 if w.jenjang == 0 else .12
	bidang.add_child(panduan)
	panduan.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tujuan := HBoxContainer.new()
	tujuan.add_theme_constant_override("separation", 0)
	bidang.add_child(tujuan)
	tujuan.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for indeks in jumlah:
		var posisi := BidangPoster.new()
		posisi.indeks = indeks
		posisi.target = true
		posisi.saat_dilepas = pasang
		posisi.size_flags_horizontal = SIZE_EXPAND_FILL
		posisi.text = str(indeks + 1)
		posisi.tooltip_text = "Tempat potongan %d" % (indeks + 1)
		posisi.add_theme_color_override("font_color", WARNA_TEKS)
		posisi.pressed.connect(pasang_pilihan.bind(indeks))
		tujuan.add_child(posisi)
		var hasil := tekstur(potongan[indeks])
		posisi.add_child(hasil)
		hasil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		slot.append(posisi)
		gambar_slot.append(hasil)
	gambar_utuh = tekstur(POSTER)
	bidang.add_child(gambar_utuh)
	gambar_utuh.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	cetak_isi("Festival Hijau", Rect2(.13,.14,.74,.19), .098, HORIZONTAL_ALIGNMENT_CENTER)
	cetak_isi("12 Mei 2026", Rect2(.25,.36,.58,.075), .050, HORIZONTAL_ALIGNMENT_LEFT)
	cetak_isi("Taman Warga", Rect2(.25,.455,.58,.075), .050, HORIZONTAL_ALIGNMENT_LEFT)
	cetak_isi("Panitia Festival", Rect2(.25,.55,.58,.075), .050, HORIZONTAL_ALIGNMENT_LEFT)

	var bawah := HBoxContainer.new()
	isi.add_child(bawah)
	pesan = label_teks("", 15, WARNA_REDUP)
	pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pesan.size_flags_horizontal = SIZE_EXPAND_FILL
	bawah.add_child(pesan)
	tombol_lanjut.text = "Lanjut"
	tombol_lanjut.custom_minimum_size = Vector2(74, 36)
	tombol_lanjut.pressed.connect(akhiri.bind(true))
	bawah.add_child(tombol_lanjut)

	var dagu := CenterContainer.new()
	unit.add_child(dagu)
	dagu.add_child(label_teks("●", 10, WARNA_AKSEN))
	var kaki := CenterContainer.new()
	dudukan.add_child(kaki)
	var penyangga := Panel.new()
	penyangga.custom_minimum_size = Vector2(92, 21)
	penyangga.add_theme_stylebox_override("panel", bingkai(Color("293943"), Color("425660"), 3, 0))
	kaki.add_child(penyangga)
	var alas := CenterContainer.new()
	dudukan.add_child(alas)
	var dasar := Panel.new()
	dasar.custom_minimum_size = Vector2(196, 9)
	dasar.add_theme_stylebox_override("panel", bingkai(Color("394954"), Color("5a6b73"), 5, 0))
	alas.add_child(dasar)

func atur_ukuran():
	monitor.custom_minimum_size = Vector2(clampf(size.x - 24, 290, 1030), clampf(size.y - 54, 220, 580))

func kolom(induk: HBoxContainer, judul: String, rasio: float) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = rasio
	panel.add_theme_stylebox_override("panel", bingkai(Color("1b333f"), Color("304d57"), 8, 8))
	induk.add_child(panel)
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	var teks := label_teks(judul, 15, WARNA_TEKS)
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	isi.add_child(teks)
	return isi

func bidang_aspek(rasio: float) -> AspectRatioContainer:
	var bidang := AspectRatioContainer.new()
	bidang.ratio = rasio
	bidang.stretch_mode = AspectRatioContainer.STRETCH_FIT
	bidang.size_flags_vertical = SIZE_EXPAND_FILL
	return bidang

func tekstur(gambar: Texture2D) -> TextureRect:
	var bidang := TextureRect.new()
	bidang.texture = gambar
	bidang.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bidang.mouse_filter = MOUSE_FILTER_IGNORE
	return bidang

func cetak_isi(teks: String, bidang: Rect2, skala: float, rata: HorizontalAlignment):
	var cetak := label_teks(teks, 12, Color("295848"))
	cetak.horizontal_alignment = rata
	cetak.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cetak.mouse_filter = MOUSE_FILTER_IGNORE
	gambar_utuh.add_child(cetak)
	cetak.anchor_left = bidang.position.x
	cetak.anchor_top = bidang.position.y
	cetak.anchor_right = bidang.end.x
	cetak.anchor_bottom = bidang.end.y
	var sesuaikan := func():
		cetak.add_theme_font_size_override("font_size", clampi(roundi(gambar_utuh.size.x * skala), 8, 46))
	gambar_utuh.resized.connect(sesuaikan)
	sesuaikan.call()

func label_teks(teks: String, ukuran: int, warna: Color) -> Label:
	var label := Label.new()
	label.text = teks
	label.add_theme_font_size_override("font_size", ukuran)
	label.add_theme_color_override("font_color", warna)
	return label

func bingkai(warna: Color, tepi: Color, radius: int, jarak: int) -> StyleBoxFlat:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.border_color = tepi
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(radius)
	gaya.set_content_margin_all(jarak)
	return gaya

func perbarui():
	var lengkap := tersusun.size() == jumlah
	status.text = "%d/%d" % [tersusun.size(), jumlah]
	tombol_lanjut.visible = lengkap
	gambar_utuh.visible = lengkap
	panduan.visible = not lengkap
	for indeks in jumlah:
		var terpasang := indeks in tersusun
		var terpilih := indeks == dipilih
		var warna := WARNA_AKSEN if terpilih else Color("47646e")
		sumber[indeks].disabled = terpasang
		sumber[indeks].modulate.a = .2 if terpasang else 1.0
		sumber[indeks].add_theme_stylebox_override("normal", bingkai(warna, warna, 3, 0))
		sumber[indeks].add_theme_stylebox_override("hover", bingkai(WARNA_AKSEN, WARNA_AKSEN, 3, 0))
		sumber[indeks].add_theme_stylebox_override("focus", bingkai(Color.TRANSPARENT, WARNA_AKSEN, 3, 0))
		slot[indeks].disabled = terpasang
		slot[indeks].text = "" if terpasang else str(indeks + 1)
		slot[indeks].add_theme_stylebox_override("normal", bingkai(Color("142631a0"), Color("6b9199"), 2, 0))
		slot[indeks].add_theme_stylebox_override("hover", bingkai(Color("487a7577"), WARNA_AKSEN, 2, 0))
		slot[indeks].add_theme_stylebox_override("focus", bingkai(Color.TRANSPARENT, WARNA_AKSEN, 2, 0))
		gambar_slot[indeks].visible = terpasang
	if lengkap:
		perbarui_pesan("Poster pulih. Periksa isinya, lalu pilih Lanjut.")
		tombol_lanjut.grab_focus()

func perbarui_pesan(teks: String):
	pesan.text = teks

func pilih(indeks: int):
	dipilih = indeks
	perbarui()
	perbarui_pesan("Potongan dipilih. Klik atau ketuk tempat yang cocok.")

func pasang_pilihan(indeks: int):
	if dipilih < 0:
		perbarui_pesan("Pilih potongan arsip di sebelah kiri dulu.")
		return
	pasang(dipilih, indeks)

func pasang(indeks: int, tujuan: int):
	if tertutup or indeks in tersusun or tujuan in tersusun:
		return
	if indeks != tujuan:
		pilih(indeks)
		perbarui_pesan("Potongannya belum menyambung. Coba tempat lain.")
		return
	tersusun.append(indeks)
	w.progres_meja[8] = tersusun.duplicate()
	w.simpan()
	w.bunyi([550,760])
	dipilih = -1
	perbarui_pesan("Potongan cocok. Pilih potongan berikutnya.")
	perbarui()

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		akhiri(false)

func akhiri(ok: bool):
	if tertutup:
		return
	tertutup = true
	selesai.emit(ok)
