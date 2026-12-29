extends Control

signal selesai(ok: bool)

const PESAN := 0
const BROWSER := 1
const FOTO := 2
const BERKAS := 3
const CATATAN := 4
const BUKTI := 5
const NAMA := ["Pesan", "Browser", "Foto", "Berkas", "Catatan", "Bukti"]
const SUMBER := ["Pesan berantai", "Pengumuman panitia", "Tanggal foto dermaga", "Surat resmi panitia", "Catatan peneliti"]
const ASSET := "res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/"
const IKON := [
	preload(ASSET + "Desktop_Icons/03_Messages.png"), preload(ASSET + "Desktop_Icons/02_Simulated_Browser.png"),
	preload(ASSET + "Desktop_Icons/04_Photo_Gallery.png"), preload(ASSET + "Desktop_Icons/01_File_Explorer.png"),
	preload(ASSET + "Desktop_Icons/06_Notes.png"), preload(ASSET + "Desktop_Icons/07_Evidence_Folder.png")
]
const DERMAGA := preload(ASSET + "Evidence_Images/02_Old_Harbor_Photo.png")
const TAMAN := preload(ASSET + "Evidence_Images/01_Community_Garden_Photo.png")
const SITUS := "https://festival.pulau.test"
const TINTA := Color("102737")
const PUDAR := Color("516b79")
const AKSEN := Color("217e6e")

var w
var jumlah: int
var tersimpan: Array[int] = []
var ruang := Control.new()
var wallpaper := TextureRect.new()
var judul_bukti: Label
var jam_sistem: Label
var daftar_bukti: VBoxContainer
var buka_misi_berikut: Button
var dialog_keluar: ConfirmationDialog
var tombol_menu: Button
var tombol_keluar: Button
var bilah_tugas: Array[Button] = []
var jendela: Array[PanelContainer] = []
var aktif := -1
var layar_penuh: Dictionary = {}
var asal_jendela: Dictionary = {}
var pegangan := -1
var ubah_ukuran := false
var mulai_geser := Vector2.ZERO
var asal_geser := Rect2()
var tutup := false
var daftar_aplikasi: PopupPanel
var simpan_tombol: Dictionary = {}

var alamat: LineEdit
var tab_situs: Label
var mundur: Button
var maju: Button
var halaman_situs: VBoxContainer
var riwayat := PackedStringArray()
var indeks_riwayat := -1
var gambar_foto: TextureRect
var area_foto: ScrollContainer
var rincian_foto: PanelContainer
var skala_foto: Label
var panel_galeri: VBoxContainer
var tubuh_berkas: VBoxContainer
var isi_pesan: VBoxContainer

func mulai(desa):
	w = desa
	jumlah = 3 + w.jenjang
	for id in w.bukti_komputer:
		if id is int and id >= 0 and id < jumlah and id not in tersimpan:
			tersimpan.append(id)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Theme.new()
	for jenis in ["LineEdit","TextEdit"]:
		theme.set_color("font_color",jenis,TINTA)
		theme.set_color("font_placeholder_color",jenis,PUDAR)
		theme.set_color("caret_color",jenis,TINTA)
		theme.set_stylebox("normal",jenis,gaya(Color("fcfdff"),Color("9fb9cb"),5,7))
	buat_desktop()
	resized.connect(tata_ulang)
	tata_ulang()
	buka_aplikasi(BUKTI)

func buat_desktop():
	add_child(wallpaper)
	var gradasi := Gradient.new()
	gradasi.colors = PackedColorArray([Color("32668a"), Color("1c3856"), Color("111e38")])
	gradasi.offsets = PackedFloat32Array([0.0,.55,1.0])
	var warna := GradientTexture2D.new()
	warna.gradient = gradasi
	warna.fill = GradientTexture2D.FILL_RADIAL
	warna.fill_from = Vector2(.89,.82)
	warna.fill_to = Vector2(.04,.06)
	wallpaper.texture = warna
	wallpaper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wallpaper.mouse_filter = MOUSE_FILTER_IGNORE
	wallpaper.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	wallpaper.draw.connect(gambar_wallpaper)
	var pintasan := VBoxContainer.new()
	add_child(pintasan)
	pintasan.position = Vector2(14,16)
	pintasan.add_theme_constant_override("separation", 5)
	var ikon_desktop := ButtonGroup.new()
	ikon_desktop.allow_unpress = true
	for id in NAMA.size():
		var tombol := tombol_ui(NAMA[id], func():
			if DisplayServer.is_touchscreen_available():
				buka_aplikasi(id), true)
		tombol.icon = IKON[id]
		tombol.toggle_mode = true
		tombol.button_group = ikon_desktop
		tombol.tooltip_text = "Klik dua kali untuk membuka " + NAMA[id]
		tombol.gui_input.connect(func(event: InputEvent):
			var klik_ganda: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.double_click
			if klik_ganda or event.is_action_pressed("ui_accept"):
				buka_aplikasi(id))
		tombol.expand_icon = true
		tombol.add_theme_constant_override("icon_max_width", 32)
		tombol.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tombol.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		tombol.custom_minimum_size = Vector2(76,59)
		pintasan.add_child(tombol)
	# Ruang ini berisi jendela dan meneruskan klik pada bagian desktop yang kosong.
	add_child(ruang)
	ruang.mouse_filter = MOUSE_FILTER_IGNORE
	ruang.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	ruang.offset_bottom = -50

	var bilah := PanelContainer.new()
	add_child(bilah)
	bilah.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	bilah.offset_top = -50
	bilah.add_theme_stylebox_override("panel", gaya(Color("15253b"), Color("3f5574"), 0, 5))
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 5)
	bilah.add_child(baris)
	tombol_menu = tombol_ui("Aplikasi", buka_menu, true)
	tombol_menu.tooltip_text = "Daftar aplikasi"
	baris.add_child(tombol_menu)
	for id in NAMA.size():
		var tombol := tombol_ui("", func(): bilah_ditekan(id), true)
		tombol.icon = IKON[id]
		tombol.expand_icon = true
		tombol.add_theme_constant_override("icon_max_width", 22)
		tombol.custom_minimum_size = Vector2(32,34)
		tombol.tooltip_text = NAMA[id]
		baris.add_child(tombol)
		bilah_tugas.append(tombol)
	var sela := Control.new()
	sela.size_flags_horizontal = SIZE_EXPAND_FILL
	baris.add_child(sela)
	jam_sistem = label("Lab Pulau", 14, Color("dfeaf4"))
	baris.add_child(jam_sistem)
	tombol_keluar = tombol_ui("Keluar", minta_keluar, true)
	tombol_keluar.tooltip_text = "Keluar dari komputer"
	baris.add_child(tombol_keluar)

	daftar_aplikasi = PopupPanel.new()
	add_child(daftar_aplikasi)
	var daftar := VBoxContainer.new()
	daftar_aplikasi.add_child(daftar)
	for id in NAMA.size():
		var item := tombol_ui(NAMA[id], func():
			daftar_aplikasi.hide()
			buka_aplikasi(id), true)
		item.icon = IKON[id]
		item.add_theme_constant_override("icon_max_width", 24)
		daftar.add_child(item)
	dialog_keluar = ConfirmationDialog.new()
	dialog_keluar.title = "Keluar dari komputer?"
	dialog_keluar.dialog_text = "Bukti yang sudah disimpan bisa dibuka lagi."
	dialog_keluar.ok_button_text = "Keluar"
	dialog_keluar.cancel_button_text = "Tetap di komputer"
	dialog_keluar.confirmed.connect(akhiri.bind(false))
	add_child(dialog_keluar)

	jendela.resize(NAMA.size())
	for id in NAMA.size():
		buat_jendela(id)
	jam_sistem.text = "%02d:%02d" % [floori(w.jam.jam), floori(fposmod(w.jam.jam,1.0)*60.0)]

func gambar_wallpaper():
	var batas := wallpaper.size
	wallpaper.draw_colored_polygon(PackedVector2Array([batas*Vector2(.31,1),batas*Vector2(.78,0),
		batas*Vector2(1,0),batas*Vector2(.54,1)]),Color("558fb323"))
	wallpaper.draw_colored_polygon(PackedVector2Array([batas*Vector2(.5,1),batas*Vector2(1,.21),
		batas,batas*Vector2(.52,1)]), Color("76bad420"))

func buat_jendela(id: int):
	var kotak := PanelContainer.new()
	kotak.add_theme_stylebox_override("panel", gaya(Color("edf3f6"), Color("687f99"), 9, 0))
	kotak.hide()
	ruang.add_child(kotak)
	jendela[id] = kotak
	var susun := VBoxContainer.new()
	susun.add_theme_constant_override("separation", 0)
	kotak.add_child(susun)
	var kepala := PanelContainer.new()
	kepala.add_theme_stylebox_override("panel", gaya(Color("1f344c"), Color("405978"), 8, 4))
	susun.add_child(kepala)
	var baris := HBoxContainer.new()
	kepala.add_child(baris)
	var nama := label(NAMA[id], 15, Color("edf4fb"))
	nama.size_flags_horizontal = SIZE_EXPAND_FILL
	nama.mouse_filter = MOUSE_FILTER_STOP
	nama.gui_input.connect(awal_judul.bind(id))
	baris.add_child(nama)
	for aksi in [["−","Minimalkan", minimalkan.bind(id)],["□","Maksimalkan / pulihkan", maksimal.bind(id)],["×","Tutup", tutup_aplikasi.bind(id)]]:
		var tombol := tombol_ui(aksi[0], aksi[2], true)
		tombol.tooltip_text = aksi[1]
		tombol.custom_minimum_size = Vector2(34,26)
		baris.add_child(tombol)
	var isi := VBoxContainer.new()
	isi.size_flags_vertical = SIZE_EXPAND_FILL
	susun.add_child(isi)
	match id:
		PESAN: buat_pesan(isi)
		BROWSER: buat_browser(isi)
		FOTO: buat_foto(isi)
		BERKAS: buat_berkas(isi)
		CATATAN: buat_catatan(isi)
		BUKTI: buat_bukti(isi)
	var ujung := HBoxContainer.new()
	ujung.alignment = BoxContainer.ALIGNMENT_END
	susun.add_child(ujung)
	var sudut := label("◢", 13, PUDAR)
	sudut.tooltip_text = "Seret untuk ubah ukuran"
	sudut.mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
	sudut.mouse_filter = MOUSE_FILTER_STOP
	sudut.gui_input.connect(awal_ubah_ukuran.bind(id))
	ujung.add_child(sudut)

func buat_pesan(isi: VBoxContainer):
	var instruksi := bar_alat(isi)
	instruksi.add_child(tombol_ui("Pesan diteruskan", tampil_pesan.bind(false)))
	instruksi.add_child(tombol_ui("Info panitia", tampil_pesan.bind(true)))
	isi_pesan = isi_gulir(isi)
	tampil_pesan(false)

func tampil_pesan(resmi: bool):
	kosongkan(isi_pesan)
	if resmi:
		kartu(isi_pesan,"Panitia Festival", "2 Mei, 08.00",
			"Jadwal lengkap tersedia di situs panitia. Buka Browser dan bandingkan dengan kabar yang diteruskan.")
		isi_pesan.add_child(tombol_ui("Buka situs panitia", func():
			buka_aplikasi(BROWSER)
			navigasi(SITUS + "/pengumuman")))
	else:
		kartu(isi_pesan,"Pengirim tidak dikenal", "5 Mei, 07.42  •  Pesan diteruskan",
			"Festival di dermaga tanggal 9 Mei! Sebarkan ke teman-teman, ya.")
		isi_pesan.add_child(label_bungkus("Pesan ini tidak mencantumkan tautan atau nama penyelenggara.", 14, PUDAR))
		tombol_simpan(isi_pesan, PESAN, "Simpan pesan sebagai bukti")

func buat_browser(isi: VBoxContainer):
	var header := bar_alat(isi)
	tab_situs = label("Tab baru", 15, TINTA)
	header.add_child(tab_situs)
	var alat := bar_alat(isi)
	mundur = tombol_ui("←", geser_riwayat.bind(-1))
	mundur.tooltip_text = "Halaman sebelumnya"
	alat.add_child(mundur)
	maju = tombol_ui("→", geser_riwayat.bind(1))
	maju.tooltip_text = "Halaman berikutnya"
	alat.add_child(maju)
	var muat_ulang := tombol_ui("↻", func(): tampil_situs(riwayat[indeks_riwayat]))
	muat_ulang.tooltip_text = "Muat ulang"
	alat.add_child(muat_ulang)
	alamat = LineEdit.new()
	alamat.placeholder_text = "Ketuk atau ketik alamat"
	alamat.size_flags_horizontal = SIZE_EXPAND_FILL
	alamat.text_submitted.connect(navigasi)
	alat.add_child(alamat)
	alat.add_child(tombol_ui("Buka", func(): navigasi(alamat.text)))
	halaman_situs = isi_gulir(isi)
	navigasi("")

func navigasi(teks: String):
	var url := teks.strip_edges().trim_suffix("/").to_lower()
	if url == "festival.pulau.test" or url == "festival.pulau.test/pengumuman":
		url = "https://" + url
	if indeks_riwayat >= 0 and riwayat[indeks_riwayat] == url:
		tampil_situs(url)
		return
	riwayat.resize(indeks_riwayat + 1)
	riwayat.append(url)
	indeks_riwayat += 1
	tampil_situs(url)

func geser_riwayat(arah: int):
	indeks_riwayat = clampi(indeks_riwayat + arah, 0, riwayat.size() - 1)
	tampil_situs(riwayat[indeks_riwayat])

func tampil_situs(url: String):
	kosongkan(halaman_situs)
	alamat.text = url
	mundur.disabled = indeks_riwayat <= 0
	maju.disabled = indeks_riwayat >= riwayat.size() - 1
	if url.is_empty():
		tab_situs.text = "Tab baru"
		kartu(halaman_situs,"Portal Lab", "Halaman awal", "Buka situs panitia untuk mengecek tanggal dan lokasi festival.")
		halaman_situs.add_child(tombol_ui("Situs Panitia Festival", navigasi.bind(SITUS)))
	elif url in [SITUS, SITUS + "/pengumuman"]:
		tab_situs.text = "Panitia Festival"
		if url == SITUS:
			kartu(halaman_situs,"Situs Panitia Festival","Beranda","Temukan jadwal terbaru di pengumuman resmi.")
			halaman_situs.add_child(tombol_ui("Buka pengumuman resmi", navigasi.bind(SITUS + "/pengumuman")))
		else:
			kartu(halaman_situs,"Festival Hijau", "Pengumuman resmi • Panitia Festival • 2 Mei",
				"Festival Hijau berlangsung pada 12 Mei 2026 di Taman Warga. Informasi ini diterbitkan oleh panitia.")
			tombol_simpan(halaman_situs,BROWSER,"Simpan pengumuman sebagai bukti")
			var foto := TextureRect.new()
			foto.texture = TAMAN
			foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			foto.custom_minimum_size.y = 125
			foto.tooltip_text = "Taman Warga"
			halaman_situs.add_child(foto)
	else:
		tab_situs.text = "Halaman tidak ditemukan"
		kartu(halaman_situs,"Alamat tidak tersedia", "Portal Lab", "Periksa alamat atau kembali ke halaman awal.")
		halaman_situs.add_child(tombol_ui("Kembali ke Portal Lab", navigasi.bind("")))

func buat_foto(isi: VBoxContainer):
	var alat := bar_alat(isi)
	alat.add_child(tombol_ui("Galeri", tampil_galeri.bind(false)))
	alat.add_child(tombol_ui("Buka foto", tampil_galeri.bind(true)))
	panel_galeri = VBoxContainer.new()
	panel_galeri.size_flags_vertical = SIZE_EXPAND_FILL
	isi.add_child(panel_galeri)
	tampil_galeri(false)

func tampil_galeri(buka: bool):
	kosongkan(panel_galeri)
	if not buka:
		rincian_foto = null
		var galeri := isi_gulir(panel_galeri)
		var item := tombol_ui("dermaga-lama.jpg", tampil_galeri.bind(true))
		item.icon = DERMAGA
		item.expand_icon = true
		item.add_theme_constant_override("icon_max_width", 110)
		item.custom_minimum_size.y = 88
		galeri.add_child(item)
		return
	var alat := bar_alat(panel_galeri)
	alat.add_child(tombol_ui("−", ubah_skala_foto.bind(-.25)))
	skala_foto = label("100%",14,TINTA)
	alat.add_child(skala_foto)
	alat.add_child(tombol_ui("+", ubah_skala_foto.bind(.25)))
	alat.add_child(tombol_ui("Info foto", func():
		rincian_foto.visible = not rincian_foto.visible))
	area_foto = ScrollContainer.new()
	area_foto.size_flags_vertical = SIZE_EXPAND_FILL
	panel_galeri.add_child(area_foto)
	gambar_foto = TextureRect.new()
	gambar_foto.texture = DERMAGA
	gambar_foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar_foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gambar_foto.custom_minimum_size = Vector2(300,165)
	gambar_foto.size_flags_horizontal = SIZE_EXPAND_FILL
	gambar_foto.size_flags_vertical = SIZE_EXPAND_FILL
	area_foto.add_child(gambar_foto)
	rincian_foto = PanelContainer.new()
	rincian_foto.add_theme_stylebox_override("panel", gaya(Color("dcebe8"),Color("93bfb6"),5,7))
	rincian_foto.hide()
	panel_galeri.add_child(rincian_foto)
	var data := VBoxContainer.new()
	rincian_foto.add_child(data)
	data.add_child(label_bungkus("dermaga-lama.jpg • Diambil pada 2023",15,TINTA))
	tombol_simpan(data,FOTO,"Simpan tanggal foto sebagai bukti")

func ubah_skala_foto(perubahan: float):
	var skala := clampf(gambar_foto.custom_minimum_size.x / 300.0 + perubahan, 1.0, 3.0)
	gambar_foto.custom_minimum_size = Vector2(300,165) * skala
	skala_foto.text = "%d%%" % roundi(skala*100)

func buat_berkas(isi: VBoxContainer):
	var baris := bar_alat(isi)
	baris.add_child(tombol_ui("↑", tampil_berkas.bind(false)))
	baris.add_child(label("Lab  /  Dokumen  /  Festival", 15, TINTA))
	tubuh_berkas = isi_gulir(isi)
	tampil_berkas(false)

func tampil_berkas(dibuka: bool):
	kosongkan(tubuh_berkas)
	if dibuka:
		kartu(tubuh_berkas,"Surat penetapan lokasi", "Dokumen panitia • 2 Mei 2026",
			"Panitia menetapkan Taman Warga sebagai lokasi Festival Hijau pada 12 Mei 2026.")
		tombol_simpan(tubuh_berkas,BERKAS,"Simpan surat sebagai bukti")
	else:
		var berkas := tombol_ui("surat-panitia.txt", tampil_berkas.bind(true))
		berkas.icon = IKON[BERKAS]
		tubuh_berkas.add_child(berkas)

func buat_catatan(isi: VBoxContainer):
	var tubuh := isi_gulir(isi)
	kartu(tubuh,"Catatan Observatorium", "Keterangan peneliti",
		"Poster arsip terlihat pada 3 Mei. Foto dermaga yang beredar berasal dari tahun lain. Cocokkan tanggal pengambilan foto dengan pengumuman panitia.")
	tombol_simpan(tubuh,CATATAN,"Simpan catatan peneliti")
	var memo := TextEdit.new()
	memo.placeholder_text = "Tulis catatanmu…"
	memo.text = w.catatan_komputer
	memo.custom_minimum_size.y = 118
	memo.focus_exited.connect(func():
		if w.catatan_komputer != memo.text:
			w.catatan_komputer = memo.text
			w.simpan())
	tubuh.add_child(memo)

func buat_bukti(isi: VBoxContainer):
	var tubuh := isi_gulir(isi)
	judul_bukti = label("Berkas investigasi",21,TINTA)
	tubuh.add_child(judul_bukti)
	tubuh.add_child(label_bungkus("Buka aplikasi, periksa tiap sumber, lalu simpan temuannya ke folder Bukti.",15,PUDAR))
	daftar_bukti = VBoxContainer.new()
	tubuh.add_child(daftar_bukti)
	buka_misi_berikut = tombol_ui("Lanjutkan investigasi", akhiri.bind(true))
	tubuh.add_child(buka_misi_berikut)
	perbarui_bukti()

func perbarui_bukti():
	judul_bukti.text = "Berkas investigasi  •  %d/%d" % [tersimpan.size(),jumlah]
	kosongkan(daftar_bukti)
	for id in jumlah:
		var ditemukan := id in tersimpan
		var tombol := tombol_ui(("✓  " if ditemukan else "○  ") + SUMBER[id], buka_aplikasi.bind(id))
		tombol.tooltip_text = NAMA[id]
		daftar_bukti.add_child(tombol)
	buka_misi_berikut.disabled = tersimpan.size() < jumlah

func tombol_simpan(induk: VBoxContainer, id: int, teks: String):
	var tombol := tombol_ui(teks, simpan_sumber.bind(id))
	tombol.set_meta("teks_asli",teks)
	simpan_tombol[id] = tombol
	induk.add_child(tombol)
	status_sumber(id)

func status_sumber(id: int):
	var tombol = simpan_tombol.get(id)
	if not is_instance_valid(tombol):
		return
	tombol.disabled = id >= jumlah or id in tersimpan
	if id in tersimpan:
		tombol.text = "✓ Tersimpan di folder Bukti"
	elif id >= jumlah:
		tombol.text = "Bahan bacaan tambahan"
	else:
		tombol.text = tombol.get_meta("teks_asli")

func simpan_sumber(id: int):
	if id < 0 or id >= jumlah or id in tersimpan:
		return
	tersimpan.append(id)
	w.bukti_komputer = tersimpan.duplicate()
	w.simpan()
	w.bunyi([640,820])
	status_sumber(id)
	perbarui_bukti()

func batas_ruang() -> Vector2:
	return (size - Vector2(0,50)).max(Vector2(280,180))

func ukuran_awal() -> Vector2:
	var batas := batas_ruang()
	return Vector2(minf(760.0,batas.x - 24.0), minf(485.0,batas.y - 24.0))

func tata_ulang():
	wallpaper.queue_redraw()
	jam_sistem.visible = size.x >= 470
	tombol_menu.text = "▦" if size.x < 380 else "Aplikasi"
	tombol_keluar.text = "×" if size.x < 380 else "Keluar"
	for id in jendela.size():
		if jendela[id].is_visible():
			if layar_penuh.get(id,false):
				pasang_persegi(id,Rect2(Vector2.ZERO,batas_ruang()))
			else:
				pasang_persegi(id,Rect2(jendela[id].position,jendela[id].size))

func pasang_persegi(id: int, kotak: Rect2):
	var batas := batas_ruang()
	var minimum := Vector2(320,230).min(batas)
	var ukuran := kotak.size.clamp(minimum,batas)
	jendela[id].size = ukuran
	jendela[id].position = kotak.position.clamp(Vector2.ZERO,(batas-ukuran).max(Vector2.ZERO))

func buka_aplikasi(id: int):
	var panel := jendela[id]
	if not asal_jendela.has(id):
		var ukuran := ukuran_awal()
		var posisi := (batas_ruang() - ukuran) * .5 + Vector2(8,5) * (id - 2)
		asal_jendela[id] = Rect2(posisi,ukuran)
		pasang_persegi(id,asal_jendela[id])
	if size.x < 600 and not layar_penuh.get(id,false):
		layar_penuh[id] = true
		pasang_persegi(id,Rect2(Vector2.ZERO,batas_ruang()))
	panel.show()
	fokus(id)

func fokus(id: int):
	if aktif != id:
		get_viewport().gui_release_focus()
	aktif = id
	jendela[id].move_to_front()
	perbarui_bilah()

func bilah_ditekan(id: int):
	if id == aktif and jendela[id].visible:
		minimalkan(id)
	else:
		buka_aplikasi(id)

func minimalkan(id: int):
	jendela[id].hide()
	if id == aktif:
		fokus_berikut()
	else:
		perbarui_bilah()

func tutup_aplikasi(id: int):
	layar_penuh.erase(id)
	asal_jendela.erase(id)
	minimalkan(id)

func fokus_berikut():
	aktif = -1
	for i in range(ruang.get_child_count() - 1,-1,-1):
		var panel := ruang.get_child(i) as PanelContainer
		if panel.visible:
			aktif = jendela.find(panel)
			break
	perbarui_bilah()

func perbarui_bilah():
	for id in bilah_tugas.size():
		var warna := Color("3a5674") if aktif == id else Color("273b55")
		var garis := Color("74d0bb") if asal_jendela.has(id) else Color("405576")
		bilah_tugas[id].add_theme_stylebox_override("normal",gaya(warna,garis,5,3))

func maksimal(id: int):
	if layar_penuh.get(id,false):
		layar_penuh[id] = false
		pasang_persegi(id,asal_jendela[id])
	else:
		asal_jendela[id] = Rect2(jendela[id].position,jendela[id].size)
		layar_penuh[id] = true
		pasang_persegi(id,Rect2(Vector2.ZERO,batas_ruang()))

func awal_judul(event: InputEvent, id: int):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if event.double_click:
			maksimal(id)
		else:
			mulai_pindah(id,false,event.global_position)

func awal_ubah_ukuran(event: InputEvent, id: int):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		mulai_pindah(id,true,event.global_position)

func mulai_pindah(id: int, ukuran: bool, posisi: Vector2):
	if layar_penuh.get(id,false):
		return
	pegangan = id
	ubah_ukuran = ukuran
	mulai_geser = posisi
	asal_geser = Rect2(jendela[id].position,jendela[id].size)

func _input(event: InputEvent):
	if tutup or jendela.size() != NAMA.size() or dialog_keluar.visible or daftar_aplikasi.visible:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for i in range(ruang.get_child_count() - 1,-1,-1):
				var kotak := ruang.get_child(i) as PanelContainer
				if kotak.visible and kotak.get_global_rect().has_point(event.position):
					fokus(jendela.find(kotak))
					break
		else:
			pegangan = -1
	elif event is InputEventMouseMotion and pegangan >= 0:
		var geser: Vector2 = event.position - mulai_geser
		var kotak := asal_geser
		if ubah_ukuran:
			kotak.size += geser
		else:
			kotak.position += geser
		pasang_persegi(pegangan,kotak)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.ctrl_pressed and event.keycode == KEY_L and aktif == BROWSER:
			alamat.grab_focus()
			alamat.select_all()
			get_viewport().set_input_as_handled()
		elif event.ctrl_pressed and event.keycode == KEY_W and aktif >= 0:
			tutup_aplikasi(aktif)
			get_viewport().set_input_as_handled()
		elif event.ctrl_pressed and event.keycode == KEY_S and aktif >= 0:
			var tombol = simpan_tombol.get(aktif)
			if is_instance_valid(tombol) and tombol.is_visible_in_tree() and not tombol.disabled:
				simpan_sumber(aktif)
				get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_cancel"):
			minta_keluar()
			get_viewport().set_input_as_handled()

func buka_menu():
	var tinggi := 224
	daftar_aplikasi.popup(Rect2i(Vector2i(get_screen_position()) + Vector2i(6, maxi(0, int(size.y)-tinggi-49)), Vector2i(160,tinggi)))

func minta_keluar():
	dialog_keluar.popup_centered()

func akhiri(ok: bool):
	if tutup:
		return
	tutup = true
	get_viewport().gui_release_focus()
	selesai.emit(ok)

func bar_alat(induk: VBoxContainer) -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", gaya(Color("e2ebf2"),Color("c1d3df"),0,6))
	induk.add_child(panel)
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation",6)
	panel.add_child(baris)
	return baris

func isi_gulir(induk: VBoxContainer) -> VBoxContainer:
	var gulir := ScrollContainer.new()
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gulir.size_flags_vertical = SIZE_EXPAND_FILL
	induk.add_child(gulir)
	var tepi := MarginContainer.new()
	tepi.size_flags_horizontal = SIZE_EXPAND_FILL
	for sisi in ["left","right","top","bottom"]:
		tepi.add_theme_constant_override("margin_" + sisi, 13)
	gulir.add_child(tepi)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation",9)
	tepi.add_child(isi)
	return isi

func kartu(induk: VBoxContainer, judul: String, info: String, paragraf: String):
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", gaya(Color("fbfdfe"),Color("cfdfe7"),7,13))
	induk.add_child(panel)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation",7)
	panel.add_child(isi)
	isi.add_child(label_bungkus(judul,23,TINTA))
	isi.add_child(label_bungkus(info,14,AKSEN))
	isi.add_child(label_bungkus(paragraf,17,TINTA))

func kosongkan(induk: Container):
	for anak in induk.get_children():
		induk.remove_child(anak)
		anak.queue_free()

func label(teks: String, ukuran: int, warna: Color) -> Label:
	var node := Label.new()
	node.text = teks
	node.add_theme_color_override("font_color",warna)
	node.add_theme_font_size_override("font_size",ukuran)
	return node

func label_bungkus(teks: String, ukuran: int, warna: Color) -> Label:
	var node := label(teks,ukuran,warna)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node

func gaya(warna: Color, tepi: Color, radius: int, ruang_dalam: int) -> StyleBoxFlat:
	var node := StyleBoxFlat.new()
	node.bg_color = warna
	node.border_color = tepi
	node.set_border_width_all(1)
	node.set_corner_radius_all(radius)
	node.set_content_margin_all(ruang_dalam)
	return node

func tombol_ui(teks: String, aksi: Callable, gelap := false) -> Button:
	var tombol := Button.new()
	tombol.text = teks
	var warna := Color("273b55") if gelap else Color("f8fcff")
	var garis := Color("405576") if gelap else Color("9fb9cb")
	var tulisan := Color("eff7ff") if gelap else TINTA
	tombol.add_theme_font_size_override("font_size",14)
	tombol.add_theme_color_override("font_color",tulisan)
	tombol.add_theme_color_override("font_focus_color",tulisan)
	tombol.add_theme_color_override("font_hover_color",tulisan)
	tombol.add_theme_color_override("font_pressed_color",tulisan)
	tombol.add_theme_color_override("font_disabled_color",PUDAR)
	tombol.add_theme_stylebox_override("normal",gaya(warna,garis,5,5))
	tombol.add_theme_stylebox_override("hover",gaya(warna.lerp(Color("76bfd0"),.33),garis,5,5))
	tombol.add_theme_stylebox_override("pressed",gaya(warna.lerp(Color("80c8b5"),.45),garis,5,5))
	tombol.add_theme_stylebox_override("disabled",gaya(Color("e2ebef"),Color("c3d2da"),5,5))
	tombol.add_theme_stylebox_override("focus",gaya(Color.TRANSPARENT,Color("279e88"),5,0))
	tombol.pressed.connect(aksi)
	return tombol
