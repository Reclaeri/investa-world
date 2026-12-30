extends Node
# Empat NPC dan tiga stasiun pusat edukasi memakai panel serta progres yang sama.
const Data = preload("res://scripts/knowledge/aktivitas_data.gd")
const Progres = preload("res://scripts/knowledge/aktivitas_progres.gd")
const Latihan = preload("res://scripts/knowledge/aktivitas_latihan.gd")
const Edukasi = preload("res://scripts/knowledge/edukasi_latihan.gd")
var dunia
var petugas := {}
var tombol_interaksi: Button
var tombol_jurnal: Button
var mode := ""
var aktif := ""
var latihan := Latihan.new()
var edukasi := Edukasi.new()
var tab_jurnal := 0

func _ready():
	dunia = get_parent()
	for n in dunia.get_children():
		if n.has_meta("aktivitas_id"):
			var id: String = n.get_meta("aktivitas_id")
			if id in Data.ID:
				petugas[id] = n
	perbarui_petugas()
	var nav: HBoxContainer = dunia.ui.get_node("NavigasiAtas")
	tombol_jurnal = dunia.tombol(nav, "", buka_jurnal)
	tombol_jurnal.custom_minimum_size.x = 140
	tombol_interaksi = dunia.tombol(dunia.petunjuk.get_parent(), "Bicara (E)", buka_npc)
	tombol_interaksi.hide()
	perbarui_jurnal()

func perbarui_petugas():
	for id in petugas:
		var n = petugas[id]
		var d: Dictionary = Data.DATA[id]
		var label: Label3D = n.get_node("Sapa") if id in Data.ID_EDUKASI else n.sapa
		label.text = "%s\n%s (E)" % [d.nama, "Latihan ulang" if id in Progres.tuntas else d.judul]

func perbarui_jurnal():
	tombol_jurnal.text = "Aktivitas %d/%d (B)" % [Progres.tuntas.size(), Data.ID.size()]

func bisa() -> bool:
	return not dunia.terkunci and not dunia.sedang_mengantar() and dunia.balok_jawab.is_empty() and not (is_instance_valid(dunia.sepeda) and dunia.sepeda.dinaiki)

func dekat() -> String:
	var pemain: Vector3 = dunia.pemain.global_position
	var jarak := 4.0
	var hasil := ""
	for id in petugas:
		var n = petugas[id]
		if not is_instance_valid(n):
			continue
		var p: Vector3 = Data.DATA[id].pos
		# Jangan membuka dialog dari sisi luar dinding atau atap.
		var batas_x := 4.9 if id in Data.ID_EDUKASI else 7.7
		if absf(pemain.x - p.x) >= batas_x or absf(pemain.z - p.z) >= 6.7 or absf(pemain.y - p.y) > 1.8:
			continue
		var d: float = pemain.distance_to(n.global_position)
		if d < jarak:
			jarak = d
			hasil = id
	return hasil

func _process(_delta):
	var boleh := bisa()
	tombol_jurnal.disabled = not boleh
	var id := dekat() if boleh else ""
	tombol_interaksi.visible = false # Interaksi ditampilkan di samping NPC oleh HUD dunia.
	if not id.is_empty():
		tombol_interaksi.text = ("Mulai %s (E)" % Data.DATA[id].judul) if id in Data.ID_EDUKASI else ("Bicara dengan %s (E)" % Data.DATA[id].nama)
	if mode != "" and not dunia.panel.get_parent().visible:
		mode = ""
		aktif = ""
		dunia.panel.add_theme_constant_override("separation", 12)

func _unhandled_input(e):
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.physical_keycode == KEY_B:
		if mode == "jurnal" and dunia.panel.get_parent().visible:
			tutup()
		elif bisa():
			buka_jurnal()
		else:
			return
	elif e.physical_keycode == KEY_ESCAPE and mode != "" and dunia.panel.get_parent().visible:
		tutup()
	else:
		return
	get_viewport().set_input_as_handled()

func modal(judul: String):
	dunia.buka_panel(judul)
	var v := get_viewport().get_visible_rect().size
	var l: Label = dunia.panel.get_child(0)
	l.custom_minimum_size.x = clampf(v.x - 52, 230, 560)
	l.add_theme_font_size_override("font_size", 18 if v.y < 580 else 24)
	dunia.panel.add_theme_constant_override("separation", 4 if v.y < 580 else 9)

func teks(s: String, ukuran := 18) -> Label:
	var l: Label = dunia.tulisan(dunia.panel, s, ukuran)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.add_theme_constant_override("outline_size", 4)
	return l

func tombol(s: String, aksi: Callable, induk: Node = null) -> Button:
	var b: Button = dunia.tombol(dunia.panel if induk == null else induk, s, aksi)
	b.custom_minimum_size = Vector2(0, 34 if get_viewport().get_visible_rect().size.y < 580 else 42)
	b.add_theme_font_size_override("font_size", 16 if get_viewport().get_visible_rect().size.y < 580 else 19)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

func grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 5)
	dunia.panel.add_child(g)
	return g

func tutup():
	if mode.is_empty():
		return
	mode = ""
	aktif = ""
	dunia.panel.add_theme_constant_override("separation", 12)
	dunia.tutup_panel()

func buka_jurnal():
	if not bisa():
		return
	mode = "jurnal"
	aktif = ""
	tampilkan_jurnal(tab_jurnal)

func tampilkan_jurnal(tab: int):
	if mode != "jurnal" or not tab in [0, 1]:
		return
	tab_jurnal = tab
	modal("BUKU AKTIVITAS • %d/%d" % [Progres.tuntas.size(), Data.ID.size()])
	var g := grid()
	var kota := Data.ID_KOTA
	var pusat := Data.ID_EDUKASI
	var b := tombol("Kota %d/%d" % [kota.filter(func(id): return id in Progres.tuntas).size(), kota.size()], tampilkan_jurnal.bind(0), g)
	b.disabled = tab == 0
	b = tombol("Edukasi %d/%d" % [pusat.filter(func(id): return id in Progres.tuntas).size(), pusat.size()], tampilkan_jurnal.bind(1), g)
	b.disabled = tab == 1
	# Tombol lokasi membuka marker dari peta Tahap 2 yang sudah ada.
	for id in (kota if tab == 0 else pusat):
		var d: Dictionary = Data.DATA[id]
		var status := "Selesai" if id in Progres.tuntas else "Belum selesai"
		tombol("%s  •  %s" % [d.tempat, status], tunjuk_peta.bind(id))
	teks("Pilih lokasi di Peta Pulau. Hadiah pertama +20 XP; ulangi tanpa hadiah tambahan.", 16)
	tombol("Tutup (B / Esc)", tutup)

func tunjuk_peta(id: String):
	if mode != "jurnal" or not id in Data.ID:
		return
	tutup()
	var j = dunia.get_node_or_null("JelajahKnowledge")
	if j:
		j.buka_peta()
		j.pilih_lokasi(Data.DATA[id].peta)

func buka_npc():
	if not bisa():
		return
	aktif = dekat()
	if aktif.is_empty():
		return
	mode = "dialog"
	var d: Dictionary = Data.DATA[aktif]
	modal("%s — %s" % [d.nama, d.judul])
	teks(d.dialog)
	teks("Sudah tuntas. Boleh berlatih kembali." if aktif in Progres.tuntas else "Hadiah pertama: +20 XP.", 16)
	tombol("Mulai latihan", mulai)
	tombol("Nanti saja", tutup)

func mulai():
	if mode != "dialog" and mode != "main" and mode != "hasil":
		return
	if aktif in Data.ID_EDUKASI:
		if not edukasi.mulai(aktif, dunia.jenjang):
			return
	else:
		if not latihan.mulai(aktif):
			return
	mode = "main"
	tampilkan()

func tampilkan():
	if mode != "main":
		return
	if aktif in Data.ID_EDUKASI:
		if edukasi.tuntas:
			hasil()
			return
		match aktif:
			"matematika": matematika()
			"sains": sains()
			"air": air()
		return
	if latihan.tuntas:
		hasil()
		return
	match aktif:
		"kantor": kantor()
		"bank": bank()
		"minimarket": minimarket()
		"museum": museum()

func kantor():
	modal("PETUGAS CATATAN KAS")
	teks("Transaksi %d/%d  •  Saldo latihan: %d" % [latihan.langkah + 1, Data.TRANSAKSI.size(), latihan.saldo], 16)
	var d: Array = Data.TRANSAKSI[latihan.langkah]
	teks("%s — %d koin\nTermasuk pemasukan atau pengeluaran?" % [d[0], absi(d[1])])
	if not latihan.pesan.is_empty():
		teks(latihan.pesan, 16)
	var g := grid()
	tombol("Pemasukan", catat.bind(true, latihan.langkah), g)
	tombol("Pengeluaran", catat.bind(false, latihan.langkah), g)
	tombol("Keluar", tutup)

func catat(masuk: bool, giliran: int):
	if mode != "main" or aktif != "kantor":
		return
	latihan.catat(masuk, giliran)
	tampilkan()

func bank():
	modal("RENCANA TABUNGAN")
	teks("Tabungan latihan: %d/%d koin" % [latihan.tabungan, Data.TARGET_TABUNG], 19)
	if latihan.gagal:
		teks(latihan.pesan)
		tombol("Rencanakan ulang", mulai)
		tombol("Keluar", tutup)
		return
	var i := latihan.langkah
	teks("Hari %d/3 • Uang saku %d • Kebutuhan %d\nUang tersedia: %d koin. Berapa yang ditabung?" % [i + 1, Data.UANG_SAKU[i], Data.KEBUTUHAN[i], latihan.sisa_hari()])
	if not latihan.pesan.is_empty():
		teks(latihan.pesan, 16)
	var g := grid()
	for n in [0, 2, 4, 6]:
		tombol("Tabung %d" % n, setor.bind(n, i), g)
	tombol("Keluar", tutup)

func setor(n: int, hari: int):
	if mode != "main" or aktif != "bank":
		return
	latihan.setor(n, hari)
	tampilkan()

func minimarket():
	modal("BELANJA DENGAN ANGGARAN")
	teks("Anggaran %d • Isi keranjang %d • Sisa %d" % [Data.ANGGARAN, latihan.total_belanja(), Data.ANGGARAN - latihan.total_belanja()], 17)
	teks("Kebutuhan: roti, air minum dan pensil. Tekan barang untuk memasukkan atau mengeluarkannya.", 16)
	var g := grid()
	for i in Data.BARANG.size():
		var d: Array = Data.BARANG[i]
		var b := tombol("%s%s • %d" % ["✓ " if i in latihan.keranjang else "+ ", d[0], d[1]], pilih_barang.bind(i), g)
		if i in latihan.keranjang:
			b.modulate = Color("b4e7b9")
	tombol("Bayar", bayar, g)
	if not latihan.pesan.is_empty():
		teks(latihan.pesan, 16)
	tombol("Keluar", tutup)

func pilih_barang(i: int):
	if mode != "main" or aktif != "minimarket":
		return
	latihan.pilih_barang(i)
	tampilkan()

func bayar():
	if mode != "main" or aktif != "minimarket":
		return
	latihan.bayar()
	tampilkan()

func museum():
	modal("COCOKKAN KOLEKSI • %d/3" % (latihan.pasangan.size() / 2))
	teks("Atom–Materi | Angka–Matematika | Bintang–Astronomi", 16)
	var g := grid()
	for i in latihan.kartu.size():
		var cocok := i in latihan.pasangan
		var terbuka := i in latihan.terbuka
		var b := tombol(str(latihan.kartu[i][0]) if cocok or terbuka else "Kartu %d" % (i + 1), buka_kartu.bind(i), g)
		b.disabled = cocok or terbuka or latihan.terbuka.size() == 2
		if cocok:
			b.modulate = Color("a4dfb6")
		elif terbuka:
			b.modulate = Color("ffe099")
	if not latihan.pesan.is_empty():
		teks(latihan.pesan, 16)
	if latihan.terbuka.size() == 2:
		tombol("Tutup kedua kartu", tutup_kartu)
	tombol("Keluar", tutup)

func buka_kartu(i: int):
	if mode != "main" or aktif != "museum":
		return
	latihan.buka_kartu(i)
	tampilkan()

func tutup_kartu():
	if mode != "main" or aktif != "museum":
		return
	latihan.tutup_kartu()
	tampilkan()

func hasil():
	if mode != "main":
		return
	if aktif in Data.ID_EDUKASI:
		if edukasi.id != aktif or not edukasi.tuntas:
			return
	elif latihan.id != aktif or not latihan.tuntas:
		return
	mode = "hasil"
	var baru := Progres.catat(aktif, dunia)
	perbarui_petugas()
	perbarui_jurnal()
	var d: Dictionary = Data.DATA[aktif]
	modal("SELESAI • %s" % d.judul)
	if aktif == "kantor":
		teks("Empat transaksi tercatat dengan tepat. Saldo akhir kas latihan: %d koin." % latihan.saldo)
	elif aktif == "bank":
		teks("Kamu berhasil mencapai target tabungan latihan: %d koin." % latihan.tabungan)
	elif aktif == "minimarket":
		teks(latihan.pesan)
	elif aktif == "museum":
		teks("Ketiga pasangan kartu berhasil ditemukan!")
	elif aktif == "matematika":
		teks("Tiga persamaan mencapai target! Kamu berhasil menyusun bilangan.")
	elif aktif == "sains":
		teks("Tiga sasaran tercapai. Lampu virtual menyala hanya ketika sumber aktif dan rangkaian tersambung.")
	elif aktif == "air":
		teks("Ketiga lapisan model tersusun. Air terlihat lebih jernih, tetapi belum tentu aman diminum.")
	teks("+%d XP dan catatan penyelesaian." % Data.XP if baru else "Latihan ulang selesai. Hadiah pertama sudah diterima.", 19)
	tombol("Latihan lagi", mulai)
	tombol("Kembali menjelajah", tutup)

# Pusat edukasi: model simulasi terpisah, UI dan hadiah masih dikelola controller ini.
func matematika():
	modal("SUSUN PERSAMAAN • %d/3" % (edukasi.ronde + 1))
	var soal := edukasi.soal()
	teks("%s • Pilih dua ubin berbeda." % dunia.JENJANG[edukasi.jenjang], 16)
	var a := "?" if edukasi.pilihan.is_empty() else str(soal[2][edukasi.pilihan[0]])
	var b := "?" if edukasi.pilihan.size() < 2 else str(soal[2][edukasi.pilihan[1]])
	var persamaan := teks("%s  %s  %s  =  %d" % [a, soal[0], b, soal[1]], 26)
	persamaan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var g := grid()
	for i in soal[2].size():
		var dipilih: bool = i in edukasi.pilihan
		var tile := tombol(("%s%d" % ["✓  " if dipilih else "", soal[2][i]]), pilih_angka.bind(i, edukasi.ronde), g)
		tile.disabled = edukasi.benar or (edukasi.pilihan.size() == 2 and not dipilih)
		if dipilih:
			tile.modulate = Color("a4dfb6")
	akhir_edukasi("Periksa persamaan", uji_angka.bind(edukasi.ronde))

func pilih_angka(i: int, r: int):
	if mode == "main" and aktif == "matematika" and edukasi.angka(i, r):
		tampilkan()

func uji_angka(r: int):
	if mode != "main" or aktif != "matematika" or r != edukasi.ronde:
		return
	edukasi.uji_matematika(r)
	tampilkan()

func sains():
	modal("RANGKAIAN CAHAYA • %d/3" % (edukasi.ronde + 1))
	teks(Edukasi.SASARAN_SAINS[edukasi.ronde], 17)
	# Status lampu virtual diperbarui setelah tombol Uji.
	var g := grid()
	var status := [edukasi.sumber, edukasi.kabel, edukasi.sakelar]
	var nama := ["Sumber: ", "Kabel: ", "Sakelar: "]
	var on := ["Aktif", "Terhubung", "Tertutup"]
	var off := ["Nonaktif", "Terputus", "Terbuka"]
	for i in range(3):
		var b := tombol(nama[i] + (on[i] if status[i] else off[i]), ubah_komponen.bind(i, edukasi.ronde), g)
		b.disabled = edukasi.benar
		if status[i]:
			b.modulate = Color("a4dfb6")
	var lampu := Label.new()
	lampu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lampu.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lampu.add_theme_font_size_override("font_size", 18)
	lampu.text = "Lampu: belum diuji" if not edukasi.diuji else ("Lampu: MENYALA" if edukasi.lampu_menyala() else "Lampu: PADAM")
	lampu.add_theme_color_override("font_color", Color("ffe08a") if edukasi.diuji and edukasi.lampu_menyala() else Color("d2e1ec"))
	g.add_child(lampu)
	akhir_edukasi("Uji rangkaian", uji_rangkaian.bind(edukasi.ronde))

func ubah_komponen(i: int, r: int):
	if mode == "main" and aktif == "sains" and edukasi.komponen(i, r):
		tampilkan()

func uji_rangkaian(r: int):
	if mode != "main" or aktif != "sains" or r != edukasi.ronde:
		return
	edukasi.uji_sains(r)
	tampilkan()

func air():
	modal("URUTAN PENYARING")
	teks("Model virtual: kerikil untuk partikel besar, pasir untuk partikel halus, arang untuk sebagian zat penyebab warna.", 16)
	var slot: Array[String] = []
	for i in range(3):
		slot.append(Edukasi.MEDIA[edukasi.pilihan[i]] if i < edukasi.pilihan.size() else "—")
	var urutan := teks("Masuk: %s  →  %s  →  %s" % [slot[0], slot[1], slot[2]], 18)
	urutan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var g := grid()
	for i in [1, 2, 0]:
		var dipilih: bool = i in edukasi.pilihan
		var b := tombol(("%d. " % (edukasi.pilihan.find(i) + 1) if dipilih else "+ ") + Edukasi.MEDIA[i], pilih_media.bind(i), g)
		b.disabled = edukasi.benar
		if dipilih:
			b.modulate = Color("a4dfb6")
	var swatch := ColorRect.new()
	swatch.custom_minimum_size.y = 34
	swatch.color = Edukasi.WARNA_AIR[edukasi.tahap_air]
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.text = "Model air • %d/3 tahap" % edukasi.tahap_air
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.add_theme_color_override("font_color", Color.WHITE if edukasi.tahap_air == 0 else Color("1b2835"))
	l.add_theme_font_size_override("font_size", 15)
	swatch.add_child(l)
	g.add_child(swatch)
	akhir_edukasi("Uji penyaring", uji_penyaring)

func pilih_media(i: int):
	if mode == "main" and aktif == "air" and edukasi.media(i):
		tampilkan()

func uji_penyaring():
	if mode != "main" or aktif != "air":
		return
	edukasi.uji_air()
	tampilkan()

func akhir_edukasi(label: String, aksi: Callable):
	if not edukasi.pesan.is_empty():
		teks(edukasi.pesan, 16)
	var selesai := aktif == "air" or edukasi.ronde == 2
	if edukasi.benar:
		tombol("Selesaikan" if selesai else "Ronde berikutnya", lanjut_edukasi.bind(edukasi.ronde))
	else:
		tombol(label, aksi)
	tombol("Keluar", tutup)

func lanjut_edukasi(r: int):
	if mode == "main" and aktif in Data.ID_EDUKASI and edukasi.lanjut(r):
		tampilkan()
