extends CanvasLayer
# Jendela dialog, lima puzzle, koleksi, dan meja restorasi. Semua bisa dipakai mouse dan sentuh.

const Progres = preload("res://misi4/progres.gd")
const Gambar = preload("res://misi4/gambar.gd")

var dunia
var latar := ColorRect.new()
var isi: VBoxContainer
var umpan: Label
var potongan := []    # urutan potongan gambar yang sedang tampil
var pilih := -1
var simbol := [0, 0, 0, 0]
var urutan := []
var nomor_kata := 0

const KATA = [["P _ A N E T", "L", "PLANET", "Bumi adalah salah satunya."],
	["S _ I E N C E", "C", "SCIENCE", "Bahasa Inggris untuk sains."],
	["B _ O K", "O", "BOOK", "Bahasa Inggris untuk buku."]]
const CERITA = ["Anak menanam benih", "Anak menyiram tanaman", "Tanaman mulai tumbuh", "Tanaman menghasilkan bunga"]
const NAMA_SIMBOL = ["Matahari", "Bulan", "Bintang", "Planet"]
const KUNCI_SIMBOL = [0, 1, 3, 2]
const BAB = ["Bab 1: Makhluk hidup", "Bab 2: Huruf dan kata", "Bab 3: Awal sampai akhir", "Bab 4: Percobaan", "Bab 5: Rahasia kuno"]

func _ready():
	layer = 5
	latar.color = Color(0, 0, 0, 0.55)
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(latar)
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	latar.add_child(tengah)
	var kotak := PanelContainer.new()
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("1d2b44")
	gaya.set_corner_radius_all(18)
	gaya.set_content_margin_all(18)
	gaya.set_border_width_all(3)
	gaya.border_color = Color("ffd66b")
	kotak.add_theme_stylebox_override("panel", gaya)
	tengah.add_child(kotak)
	isi = VBoxContainer.new()
	isi.add_theme_constant_override("separation", 10)
	isi.custom_minimum_size.x = 640
	kotak.add_child(isi)
	latar.hide()

func _baru(judul: String, petunjuk := ""):
	dunia.terkunci = true
	for c in isi.get_children():
		isi.remove_child(c)
		c.queue_free()
	latar.show()
	_teks(judul, 28).modulate = Color("ffd66b")
	if petunjuk:
		_teks(petunjuk, 20)

func _teks(t: String, ukuran := 20, induk: Node = isi) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", ukuran)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	induk.add_child(l)
	return l

func _baris() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	isi.add_child(h)
	return h

func _tombol(induk: Node, teks: String, aksi: Callable, ikon: Texture2D = null) -> Button:
	var b: Button = dunia.tombol(induk, teks, aksi)
	b.icon = ikon
	b.custom_minimum_size.y = 44
	return b

func tutup():
	if latar.visible:
		latar.hide()
		dunia.terkunci = false

func dialog(nama: String, teks: String, pilihan: Array, potret: bool):
	_baru(nama)
	if potret:
		var wajah := Control.new()
		wajah.custom_minimum_size = Vector2(90, 90)
		wajah.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		wajah.draw.connect(func():
			wajah.draw_circle(Vector2(45, 45), 44, Color("5b3f9e"))
			wajah.draw_circle(Vector2(45, 48), 28, Color("ffd2a6"))
			wajah.draw_rect(Rect2(18, 14, 54, 16), Color("e8e8ee"))
			for x in [33, 57]:
				wajah.draw_arc(Vector2(x, 44), 9, 0, TAU, 20, Color("27324d"), 3)
				wajah.draw_circle(Vector2(x, 44), 3, Color("27324d"))
			wajah.draw_rect(Rect2(31, 59, 28, 7), Color.WHITE))
		isi.add_child(wajah)
	_teks(teks, 22)
	for p in pilihan:
		_tombol(isi, p[0], func():
			tutup()
			if p[1].is_valid():
				p[1].call())

func buka(i: int):
	pilih = -1
	match i:
		0: _hewan()
		1:
			nomor_kata = 0
			_kata()
		2:
			urutan = [2, 0, 3, 1]
			_cerita()
		3: _sains()
		4:
			simbol = [2, 2, 0, 1]
			_simbol()

func _akhir(bantuan: String):
	umpan = _teks("", 20)
	var h := _baris()
	_tombol(h, "Petunjuk", func(): _hasil(bantuan, Color("ffd66b")))
	_tombol(h, "Keluar", tutup)

func _hasil(teks: String, warna: Color):
	umpan.text = teks
	umpan.modulate = warna

func _salah(teks: String):
	dunia.bunyi([220, 165])
	_hasil(teks, Color("ff8a8a"))

func _beres(i: int):
	tutup()
	dunia.puzzle_selesai(i)

# 1. Gambar singa, 6 potong: ketuk dua potongan (atau seret) untuk menukar
func _hewan():
	potongan = [4, 2, 5, 0, 1, 3]
	_gambar_hewan()

func _gambar_hewan():
	_baru("Puzzle Gambar Hewan", "Susun singa. Ketuk dua potongan, atau seret, untuk menukar tempat.")
	var kisi := GridContainer.new()
	kisi.columns = 3
	kisi.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	isi.add_child(kisi)
	var singa := Gambar.singa()
	for i in 6:
		var n: int = potongan[i]
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(singa.get_region(Rect2i((n % 3) * 120, (n / 3) * 120, 120, 120)))
		t.modulate = Color(1.25, 1.25, 0.6) if i == pilih else Color.WHITE
		t.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
				_ketuk.call_deferred(i))
		t.set_drag_forwarding(func(_p):
			var bayang := TextureRect.new()
			bayang.texture = t.texture
			t.set_drag_preview(bayang)
			return i,
			func(_p, data): return data is int,
			func(_p, data): _tukar.call_deferred(data, i))
		kisi.add_child(t)
	_akhir("Telinga ada di baris atas, mulut di baris bawah. Matahari di pojok kanan atas.")

func _ketuk(i: int):
	if pilih < 0 or pilih == i:
		pilih = -1 if pilih == i else i
		_gambar_hewan()
	else:
		_tukar(pilih, i)

func _tukar(a: int, b: int):
	var s: int = potongan[a]
	potongan[a] = potongan[b]
	potongan[b] = s
	pilih = -1
	if potongan == [0, 1, 2, 3, 4, 5]:
		_beres(0)
	else:
		_gambar_hewan()

# 2. Huruf yang hilang
func _kata():
	var k: Array = KATA[nomor_kata]
	_baru("Kata yang Hilang (%d/%d)" % [nomor_kata + 1, KATA.size()], "Petunjuk: " + k[3])
	_teks(k[0], 44)
	var h := _baris()
	var huruf := ["A", "C", "L", "O", "R", "E"]
	for x in huruf:
		_tombol(h, "  %s  " % x, func():
			if x != k[1]:
				_salah("Belum tepat. Coba huruf lain.")
				return
			nomor_kata += 1
			if nomor_kata == KATA.size():
				_beres(1)
			else:
				dunia.bunyi([659, 784])
				_kata.call_deferred())
	_akhir("Kata lengkapnya: %s." % k[2])

# 3. Urutan cerita
func _cerita():
	_baru("Urutan Cerita", "Susun dari yang terjadi paling awal (atas) ke paling akhir. Ketuk dua kartu untuk menukar.")
	for i in 4:
		var t := "%d.  %s" % [i + 1, CERITA[urutan[i]]]
		var b := _tombol(isi, t, func():
			if pilih < 0:
				pilih = i
			else:
				var s: int = urutan[i]
				urutan[i] = urutan[pilih]
				urutan[pilih] = s
				pilih = -1
			_cerita.call_deferred())
		if i == pilih:
			b.modulate = Color(1.3, 1.3, 0.5)
	_tombol(isi, "Periksa urutan", func():
		if urutan == [0, 1, 2, 3]:
			_beres(2)
		else:
			_salah("Urutannya belum pas. Apa yang harus ada sebelum tanaman tumbuh?"))
	_akhir("Semua dimulai dari menanam benih.")

# 4. Eksperimen mengapung
func _sains():
	_baru("Eksperimen Sains", "Temukan benda yang dapat mengapung di air. Pilih satu benda.")
	var bak := ColorRect.new()
	bak.color = Color("24344f")
	bak.custom_minimum_size = Vector2(360, 180)
	bak.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	isi.add_child(bak)
	var air := ColorRect.new()
	air.color = Color(0.3, 0.7, 1.0, 0.55)
	air.position = Vector2(0, 80)
	air.size = Vector2(360, 100)
	bak.add_child(air)
	var benda := ColorRect.new()
	benda.size = Vector2(56, 38)
	benda.position = Vector2(152, 6)
	benda.hide()
	bak.add_child(benda)
	var h := _baris()
	var daftar := [["Batu", Color("8a8f99"), false], ["Kayu", Color("b5773a"), true], ["Logam", Color("c9d2e0"), false]]
	for d in daftar:
		_tombol(h, d[0], func():
			for b in h.get_children():
				b.disabled = true
			benda.color = d[1]
			benda.position.y = 6
			benda.show()
			var tw := benda.create_tween()
			tw.tween_property(benda, "position:y", 120.0, 0.6)
			tw.tween_property(benda, "position:y", 62.0 if d[2] else 141.0, 0.8).set_trans(Tween.TRANS_SINE)
			tw.tween_interval(0.3)
			tw.tween_callback(func():
				if not d[2]:
					_salah(d[0] + " tenggelam: ia lebih padat daripada air. Coba benda lain.")
					for b in h.get_children():
						b.disabled = false
					return
				dunia.bunyi([523, 659, 784])
				_hasil("Kayu mengapung! Massa jenisnya lebih kecil daripada air.", Color("8be05a"))
				_tombol(isi, "Buka peti", _beres.bind(3))))
	_akhir("Pikirkan benda yang dipakai untuk membuat perahu sederhana.")

# 5. Empat slot simbol
func _simbol():
	_baru("Kunci Simbol Rahasia", "Ketuk tiap slot untuk mengganti simbol, lalu buka pintu.")
	var h := _baris()
	for i in 4:
		var b := _tombol(h, NAMA_SIMBOL[simbol[i]], func(): pass, Gambar.simbol(simbol[i]))
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.custom_minimum_size = Vector2(140, 110)
		b.pressed.connect(func():
			simbol[i] = (simbol[i] + 1) % 4
			b.text = NAMA_SIMBOL[simbol[i]]
			b.icon = Gambar.simbol(simbol[i])
			dunia.bunyi([440 + simbol[i] * 110]))
	_tombol(isi, "Buka pintu", func():
		if simbol == KUNCI_SIMBOL:
			_beres(4)
		else:
			_salah("Pintu tidak bergerak. Baca lagi buku tua di Archive Room."))
	_akhir("Siang, malam, dunia bercincin, lalu yang berkelap-kelip.")

func koleksi():
	var d: Dictionary = Progres.d
	_baru("Koleksi - The Lost Library", "Halaman terkumpul: %d dari 5\nTujuan: %s" % [d.halaman.size(), dunia.tujuan()])
	for i in 5:
		var ada: bool = i in d.halaman
		var h := _baris()
		var t := TextureRect.new()
		t.texture = Gambar.halaman(dunia.HALAMAN[i][1], ada)
		t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		h.add_child(t)
		var l := _teks("%s  -  %s" % [dunia.HALAMAN[i][0], "Ditemukan" if ada else "Belum ditemukan"], 18, h)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		if d.selesai:
			l.text = "%s\n%s" % [dunia.HALAMAN[i][0], dunia.HALAMAN[i][2]]
			l.add_theme_font_size_override("font_size", 16)
	if d.selesai:
		_teks("Secret Library terbuka - Knowledge Star diraih!", 20).modulate = Color("ffd66b")
	_tombol(isi, "Tutup", tutup)

# Meja restorasi: pilih halaman, lalu ketuk bab yang sesuai
func restorasi():
	_baru("Meja Restorasi", "Pilih satu halaman, lalu ketuk bab yang cocok.")
	var kiri := _baris()
	var acak := [2, 4, 0, 3, 1]
	for i in acak:
		if i in Progres.d.slot:
			continue
		var b := _tombol(kiri, dunia.HALAMAN[i][0].get_slice(" ", 0), func():
			pilih = i
			restorasi.call_deferred(), Gambar.halaman(dunia.HALAMAN[i][1], true))
		if pilih == i:
			b.modulate = Color(1.3, 1.3, 0.5)
	for i in 5:
		var terisi: bool = i in Progres.d.slot
		var b := _tombol(isi, BAB[i] + ("  -  " + dunia.HALAMAN[i][0] if terisi else "  -  (kosong)"), func():
			if pilih < 0:
				_salah("Pilih halaman dulu.")
			elif pilih != i:
				_salah("Halaman itu tidak cocok di bab ini.")
			else:
				dunia.pasang_halaman(i)
				dunia.bunyi([659, 988])
				pilih = -1
				if Progres.d.slot.size() == 5:
					tutup()
					dunia.buku_utuh()
				else:
					restorasi.call_deferred())
		b.disabled = terisi
	_akhir("Animal: makhluk hidup. Language: kata. Story: awal-akhir. Science: percobaan. Ancient: rahasia kuno.")
