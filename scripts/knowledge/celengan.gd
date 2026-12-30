extends Node
# HUD pelacak misi (ala open world) + Celengan Impian.

const Gaya = preload("res://scripts/knowledge/gaya_ui.gd")
const Kurir = preload("res://scripts/knowledge/misi_paket.gd")
const Progres = preload("res://misi4/progres.gd")
const TEMPAT = Vector3(140, 0, 99)
# [nama, harga, laju lari]
const IMPIAN = [["Topi Petualang", 30, 10.0], ["Sepatu Kilat", 60, 13.0], ["Sepeda Impian", 90, 0.0]]
static var tabungan := 0
static var target := -1
static var punya := {}

var dunia
var kurir          # node misi_paket (hanya di Knowledge Island)
var kotak: PanelContainer
var isi: Label
var tombol: Button

func _ready():
	dunia = get_parent()
	if dunia.lokasi == 1:
		dunia.balok(TEMPAT + Vector3(0, 0.6, 0), Vector3(2.4, 1.2, 1.4), Color("8a5a34"), true)
		dunia.balok(TEMPAT + Vector3(0, 1.8, 0), Vector3(1.4, 1.1, 1.0), Color("ff8fb1"))
		dunia.balok(TEMPAT + Vector3(0, 2.37, 0), Vector3(0.6, 0.05, 0.12), Color("3b2a1e"))
		dunia.papan("Celengan Impian", TEMPAT + Vector3(0, 4, 0), Color("ffd23f"), 56)
	kotak = PanelContainer.new()
	kotak.add_theme_stylebox_override("panel", Gaya.kotak())
	dunia.ui.add_child(kotak)
	kotak.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	kotak.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	kotak.offset_top = 115  # di bawah jam dan tombol Pengaturan
	isi = Label.new()
	isi.custom_minimum_size.x = 300
	isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_theme_font_size_override("font_size", 18)
	kotak.add_child(isi)
	tombol = dunia.tombol(dunia.petunjuk.get_parent(), "Buka Celengan (E)", buka)
	tombol.hide()
	pakai()

func dekat() -> bool:
	return dunia.lokasi == 1 and not dunia.terkunci and dunia.balok_jawab.is_empty() and dunia.pemain.position.distance_to(TEMPAT) < 4.0

func _process(_delta):
	tombol.visible = false
	kotak.visible = false # Quest tetap memakai panel yang sudah ada di proyek.
	var judul := "Jelajahi wilayah"
	var tugas := "Temui Kak Guru untuk mulai misi." if dunia.lokasi > 0 else "Masuk salah satu portal."
	var pos = dunia.npc.get(dunia.lokasi)
	if kurir:
		var m: Array = kurir.tujuan_kini()
		var mengantar: bool = not kurir.antrean.is_empty()
		if mengantar:
			judul = m[0]
			tugas = m[1]
			pos = m[2]
		elif not Progres.d.get("hadiah", false):
			judul = "Bab 1/3: Perpustakaan Hilang"
			tugas = "Selamatkan buku untuk mendapat Peta Ajaib."
			pos = Vector3(35, 0, -117)
		elif not Kurir.sudah_hadiah:
			judul = "Bab 2/3: Kurir Cilik"
			tugas = m[1]
			pos = m[2]
		elif punya.is_empty():
			judul = "Bab 3/3: Celengan Impian"
			if target < 0:
				tugas = "Pilih impianmu di Celengan."
				pos = TEMPAT
			elif dunia.koin + tabungan >= IMPIAN[target][1]:
				tugas = "Koinmu cukup, ayo menabung!"
				pos = TEMPAT
			else:
				tugas = "Antar paket lagi untuk mengumpulkan koin."
				pos = m[2]
		else:
			judul = "Semua bab tamat!"
			tugas = "Jelajahi pulau, antar paket, dan menabung."
			pos = null
	var teks := "MISI: %s\n%s" % [judul, tugas]
	if pos != null:
		var v: Vector3 = (pos - dunia.pemain.position).rotated(Vector3.UP, -dunia.pivot.rotation.y)
		var arah: String = ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"][posmod(roundi(atan2(v.x, -v.z) / (PI / 4)), 8)]
		teks += "\n%s  %d m" % [arah, Vector2(v.x, v.z).length()]
	if target >= 0 and not punya.has(target):
		teks += "\nTabungan %s: %d/%d" % [IMPIAN[target][0], tabungan, IMPIAN[target][1]]
	if Progres.d.get("hadiah", false):
		teks += "\nBarang: Peta Ajaib"
	isi.text = teks

func buka():
	dunia.buka_panel("CELENGAN IMPIAN\nKoin di dompet: %d    Tabungan: %d" % [dunia.koin, tabungan])
	for i in IMPIAN.size():
		var d = IMPIAN[i]
		var ket := "sudah dimiliki" if punya.has(i) else "%d koin" % d[1]
		if i == target and not punya.has(i):
			ket += " (impianmu)"
		var b = dunia.tombol(dunia.panel, "%s - %s" % [d[0], ket], pilih.bind(i))
		b.disabled = punya.has(i)
	if target >= 0 and not punya.has(target):
		var n := mini(10, mini(dunia.koin, IMPIAN[target][1] - tabungan))
		var b = dunia.tombol(dunia.panel, "Tabung %d koin" % n, tabung.bind(n))
		b.disabled = n <= 0
	dunia.tombol(dunia.panel, "Tutup", dunia.tutup_panel)

func pilih(i: int):
	if i < 0 or i >= IMPIAN.size() or punya.has(i):
		return
	target = i  # tabungan tetap ikut saat ganti impian
	cek()
	dunia.simpan_progres()

func tabung(n: int):
	if target < 0 or target >= IMPIAN.size() or punya.has(target):
		return
	n = clampi(n, 0, mini(dunia.koin, maxi(0, IMPIAN[target][1] - tabungan)))
	if n == 0:
		return
	dunia.koin -= n
	tabungan += n
	dunia.bunyi([988, 1319])
	cek()
	dunia.simpan_progres()

func cek():
	if target >= 0 and tabungan >= IMPIAN[target][1]:
		tabungan -= IMPIAN[target][1]
		punya[target] = true
		pakai()
		dunia.confetti(dunia.pemain.position)
		dunia.buka_panel("Hore! %s berhasil kamu beli dari tabunganmu." % IMPIAN[target][0])
		dunia.tombol(dunia.panel, "Lanjut", dunia.tutup_panel)
		target = -1
	else:
		buka()

func pakai():
	for i in punya:
		dunia.laju = maxf(dunia.laju, IMPIAN[i][2])
		if i == 2:
			if dunia.sepeda == null:
				var s = preload("res://scripts/knowledge/sepeda.gd").new()
				s.dunia = dunia
				s.position = dunia.pemain.position + Vector3(3, 0, 0)
				dunia.sepeda = s
				dunia.add_child(s)
			continue
		if dunia.badan.has_node("barang%d" % i):
			continue
		var n := Node3D.new()
		n.name = "barang%d" % i
		dunia.badan.add_child(n)
		if i == 0:
			dunia.balok(Vector3(0, 3.1, 0), Vector3(1.3, 0.15, 1.3), Color("e5484d"), false, n)
			dunia.balok(Vector3(0, 3.35, 0), Vector3(0.8, 0.4, 0.8), Color("e5484d"), false, n)
		elif i == 1:
			for x in [-0.3, 0.3]:
				dunia.balok(Vector3(x, 0.12, -0.1), Vector3(0.45, 0.25, 0.75), Color("ffd23f"), false, n)
