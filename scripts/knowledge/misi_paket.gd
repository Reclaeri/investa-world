extends Node3D
# Misi Kurir Cilik: antar 3 paket ke rumah warga di Knowledge Island.

# [nomor, warna atap, nama atap, posisi, arah hadap, nama warga, warna baju]
const RUMAH = [
	[3, "e5484d", "merah", Vector3(296, 0, -85), -PI / 2, "Bu Sari", "ff8fb1"],
	[7, "2f7de1", "biru", Vector3(296, 0, 1), -PI / 2, "Pak Budi", "4a8f5c"],
	[12, "f2b01e", "kuning", Vector3(296, 0, 88), -PI / 2, "Nenek Wati", "9a6ae0"],
	[15, "2f9e55", "hijau", Vector3(296, 0, 102), -PI / 2, "Kak Dimas", "f2a33c"]]
const KURIR = Vector3(147, 0, 90)  # depan Gudang Paket, dekat jembatan

# bangunan asli di game: [penerima, tempat, titik ketuk, arah depan pintu, warna baju, tinggi panah]
const BANGUNAN = [
	["Pak Direktur", "Kantor Investakidz", Vector3(121.5, 0, -20), Vector3.LEFT, "34495e", 12.0],
	["Kak Teller", "Bank Anak", Vector3(121.5, 0, 20), Vector3.LEFT, "2f7de1", 12.0],
	["Bu Kasir", "Minimarket", Vector3(-121.5, 0, -20), Vector3.RIGHT, "2f9e55", 12.0],
	["Pak Pemandu", "Museum Ilmu", Vector3(-121.5, 0, 20), Vector3.RIGHT, "9a6ae0", 12.0],
	["Bu Guru Rina", "Sekolah", Vector3(0, 0, -10), Vector3.BACK, "ff8fb1", 22.0],
	["Kak Pustakawan", "Perpustakaan Kuno", Vector3(35, 0, -117), Vector3.BACK, "f2a33c", 19.0],
	["Pak Joko", "rumah warga desa paling utara", Vector3(289, 0, -65), Vector3.LEFT, "8a5a34", 11.0],
	["Rani", "rumah warga di tengah desa", Vector3(289, 0, 20), Vector3.LEFT, "e5484d", 11.0],
	["Tono", "rumah warga desa paling selatan", Vector3(289, 0, 72), Vector3.LEFT, "4a8f5c", 11.0]]

const Progres = preload("res://misi4/progres.gd")
static var peta_diumumkan := false
# ID alamat stabil, bukan indeks scene yang bisa berubah saat generator berubah.
static var daftar_aktif: Array = []
static var daftar_terakhir: Array = []

static func validasi_daftar(nilai: Variant) -> Array:
	var hasil := []
	if nilai is Array:
		for id in nilai:
			if id is String and not id.is_empty() and not id in hasil and hasil.size() < 3:
				hasil.append(id)
	return hasil

var dunia
var rumah := []      # {nama, tempat, pintu, warga, mulai, keluar, depan, panah}
var antrean := []    # urutan tujuan
var terakhir := []   # tujuan putaran sebelumnya, supaya tidak diulang
var sibuk := false
var paket: Node3D
var panah: Label3D
var teks: Label
var tombol: Button
static var sudah_hadiah := false
var pesan_lama := ""
var sisa_tampil := 0.0

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	dunia = get_parent()
	for d in RUMAH:
		buat_rumah(d)
	for d in BANGUNAN:
		buat_penerima(d)
	cari_gedung()
	antrean = indeks_dari_id(daftar_aktif)
	terakhir = indeks_dari_id(daftar_terakhir)
	var k = dunia.karakter(Color("e5484d"))
	k.position = KURIR
	k.rotation.y = PI / 2  # menghadap ke barat, membelakangi gudang
	add_child(k)
	preload("res://scripts/inti/model_warga.gd").pasang(k, 4, 1.2, false)
	k.name = "KakKurir"
	label(self, "Kak Kurir (antar paket)", KURIR + Vector3(0, 4.4, 0), 48)
	paket = Node3D.new()
	add_child(paket)
	dunia.balok(Vector3.ZERO, Vector3(1.0, 0.8, 0.6), Color("c58b4e"), false, paket)
	dunia.balok(Vector3.ZERO, Vector3(0.2, 0.82, 0.62), Color("e5484d"), false, paket)
	paket.hide()
	panah = label(self, "▼", Vector3.ZERO, 200)
	panah.modulate = Color("ffd23f")
	panah.hide()
	if not antrean.is_empty():
		paket.show()
		panah.show()
		panah.position = rumah[antrean[0]].panah
	buat_ui.call_deferred()  # UI dunia baru ada setelah _ready selesai

func label(induk: Node, isi: String, pos: Vector3, ukuran: int) -> Label3D:
	var l = Label3D.new()
	l.text = isi
	l.font_size = ukuran
	l.outline_size = 24
	l.pixel_size = 0.012
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = pos
	induk.add_child(l)
	return l

func buat_warga(warna: String) -> Node3D:
	var w = dunia.karakter(Color(warna))
	var ransel = w.get_child(w.get_child_count() - 1)
	w.remove_child(ransel)
	ransel.queue_free()
	for x in [-0.14, 0.14]:  # mata
		dunia.balok(Vector3(x, 1.65, -0.31), Vector3(0.09, 0.09, 0.03), Color("222222"), false, w)
	w.hide()
	return w

# penerima di bangunan yang sudah ada: keluar dari depan pintunya
func buat_penerima(d: Array):
	var depan: Vector3 = d[2]
	var arah: Vector3 = d[3]
	var w = buat_warga(d[4])
	w.position = depan - arah * 2.6
	w.rotation.y = atan2(-arah.x, -arah.z)
	w.scale = Vector3.ONE * 1.5
	add_child(w)
	preload("res://scripts/inti/model_warga.gd").pasang(w, abs(hash(d[4])), 1.2, false)
	rumah.append({"nama": d[0], "tempat": d[1], "pintu": null, "warga": w, "mulai": w.position,
		"keluar": depan - arah * 1.4, "depan": depan, "panah": depan - arah * 2.0 + Vector3(0, d[5], 0)})

# gedung sekitar sekolah: posisinya dibaca dari papan namanya, karena bisa digeser otomatis
func cari_gedung():
	var daftar = {"KANTIN": ["Ibu Kantin", "Kantin"], "AULA": ["Pak Penjaga", "Aula"],
		"KOPERASI": ["Kak Koperasi", "Koperasi"], "UKS": ["Bu Perawat", "UKS"],
		"TAMAN BACA": ["Kak Sinta", "Taman Baca"], "SANGGAR SENI": ["Pak Seniman", "Sanggar Seni"]}
	for l in dunia.find_children("*", "Label3D", true, false):
		if not daftar.has(l.text):
			continue
		var c: Vector3 = l.global_position - Vector3(0, 4.7, 5.4)
		var arah := Vector3(0, 0, -1 if c.z > 0 else 1)  # sisi yang menghadap jalan
		var d: Array = daftar[l.text]
		daftar.erase(l.text)
		buat_penerima([d[0], "gedung " + d[1], Vector3(c.x, 0, c.z) + arah * 7.2, arah, "2aa6a0", 14.0])

func buat_rumah(d: Array):
	var r = Node3D.new()
	r.position = d[3]
	r.rotation.y = d[4]
	add_child(r)
	# depan rumah = sumbu +Z lokal
	dunia.balok(Vector3(0, 2.5, 0), Vector3(8, 5, 6), Color("f6e7c8"), true, r)
	var atap = MeshInstance3D.new()
	atap.mesh = PrismMesh.new()
	atap.mesh.size = Vector3(9, 2.6, 7)
	atap.material_override = StandardMaterial3D.new()
	atap.material_override.albedo_color = Color(d[1])
	atap.position.y = 6.3
	r.add_child(atap)
	for x in [-2.7, 2.7]:
		dunia.balok(Vector3(x, 2.6, 3.03), Vector3(1.6, 1.5, 0.08), Color("8fd0ff"), false, r)
	dunia.balok(Vector3(0, 1.8, 3.02), Vector3(2.2, 3.6, 0.05), Color("3b2a1e"), false, r)  # ruang dalam
	dunia.balok(Vector3(0, 0.03, 4.2), Vector3(3, 0.06, 2.4), Color("b9b2a6"), false, r)
	var engsel = Node3D.new()
	engsel.position = Vector3(-1.1, 0, 3.75)
	r.add_child(engsel)
	dunia.balok(Vector3(1.1, 1.8, 0), Vector3(2.2, 3.6, 0.15), Color("8a5a34"), false, engsel)
	dunia.balok(Vector3(1.85, 1.7, 0.14), Vector3(0.2, 0.2, 0.12), Color("ffd23f"), false, engsel)
	var w = buat_warga(d[6])
	w.position = Vector3(0, 0, 3.35)
	w.rotation.y = PI
	w.scale = Vector3(1.5, 1.5, 0.8)  # tipis supaya muat di balik pintu
	r.add_child(w)
	preload("res://scripts/inti/model_warga.gd").pasang(w, abs(hash(d[6])), 1.2, false)
	label(r, "No. %d" % d[0], Vector3(0, 4.3, 3.9), 80)
	rumah.append({"nama": d[5], "tempat": "rumah No. %d atap %s, seberang jembatan" % [d[0], d[2]], "pintu": engsel,
		"warga": w, "mulai": w.position, "keluar": Vector3(0, 0, 4.4),
		"depan": r.transform * Vector3(0, 0, 5.2), "panah": d[3] + Vector3(0, 10, 0)})

func buat_ui():
	teks = dunia.tulisan(dunia.ui, "", 24)
	teks.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	teks.offset_top = 100
	teks.offset_left = 360
	teks.offset_right = -360
	teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	teks.add_theme_font_size_override("font_size", 20)
	teks.add_theme_stylebox_override("normal", preload("res://scripts/knowledge/gaya_ui.gd").kotak())
	teks.hide()
	if not antrean.is_empty():
		tujuan("Lanjutkan pengiriman!")
	teks.mouse_filter = Control.MOUSE_FILTER_STOP
	teks.gui_input.connect(tutup_pesan)
	teks.tooltip_text = "Klik untuk menutup"
	tombol = dunia.tombol(dunia.petunjuk.get_parent(), "", aksi)
	tombol.hide()

func indeks_dari_id(ids: Array) -> Array:
	var hasil := []
	for id in ids:
		for i in rumah.size():
			if rumah[i].tempat == id:
				hasil.append(i)
				break
	return hasil

func simpan_antrean():
	daftar_aktif = antrean.map(func(i): return rumah[i].tempat)
	daftar_terakhir = terakhir.map(func(i): return rumah[i].tempat)
	dunia.simpan_progres()

func boleh() -> bool:
	return not sibuk and not dunia.terkunci and dunia.balok_jawab.is_empty()

func rumah_dekat() -> int:
	for i in rumah.size():
		if dunia.pemain.position.distance_to(rumah[i].depan) < 3.0:
			return i
	return -1

func tutup_pesan(e: InputEvent):
	if e is InputEventMouseButton and e.pressed:
		sisa_tampil = 0.0

# Bab 1 (perpustakaan) selesai = pemain punya Peta Ajaib
func punya_peta() -> bool:
	return Progres.d.get("hadiah", false)

func _process(delta):
	if tombol == null:
		return
	var p: Vector3 = dunia.pemain.position
	if punya_peta() and not peta_diumumkan and not sudah_hadiah and not dunia.terkunci:
		peta_diumumkan = true
		teks.text = "Kamu mendapat PETA AJAIB! Sekarang Kak Kurir bisa memberimu paket."
	var di_kurir := antrean.is_empty() and p.distance_to(KURIR) < 3.5
	var di_pintu := not antrean.is_empty() and rumah_dekat() >= 0
	tombol.visible = false # Tombol interaksi dunia ditampilkan di samping target.
	tombol.text = "Ambil paket (E)" if di_kurir else "Ketuk pintu (E)"
	var kurir := get_node_or_null("KakKurir") as Node3D
	if kurir: preload("res://scripts/inti/model_warga.gd").hadap_pemain(kurir, dunia.pemain, delta)
	if teks.text != pesan_lama:
		pesan_lama = teks.text
		sisa_tampil = 5.0
	sisa_tampil -= delta
	teks.visible = sisa_tampil > 0.0 and teks.text != "" and not dunia.terkunci and dunia.balok_jawab.is_empty()
	if paket.visible and not sibuk:
		var putar := Basis(Vector3.UP, dunia.badan.rotation.y)
		paket.position = p + putar * Vector3(0, 1.7, 0.8)
		paket.rotation.y = dunia.badan.rotation.y
	if not antrean.is_empty():
		var naik := sin(Time.get_ticks_msec() * 0.005) * 0.4
		panah.position = rumah[antrean[0]].panah + Vector3(0, naik, 0)

func aksi():
	if tombol == null or not boleh() or not ((antrean.is_empty() and dunia.pemain.position.distance_to(KURIR) < 3.5) or (not antrean.is_empty() and rumah_dekat() >= 0)):
		return
	if antrean.is_empty() and not punya_peta():
		teks.text = "Kak Kurir: Kamu butuh Peta Ajaib. Selesaikan dulu misi di Perpustakaan Kuno."
		sisa_tampil = 5.0
		pesan_lama = teks.text
	elif antrean.is_empty():
		antrean = range(rumah.size()).filter(func(i): return not terakhir.has(i))
		antrean.shuffle()
		if antrean.size() < 3:
			antrean = range(rumah.size())
			antrean.shuffle()
		antrean.resize(mini(3, antrean.size()))
		if antrean.is_empty():
			return
		terakhir = antrean.duplicate()
		simpan_antrean()
		paket.show()
		panah.show()
		tujuan("Ayo antar paket!")
	else:
		var i := rumah_dekat()
		if i >= 0:
			ketuk(i)

func tujuan(awalan: String):
	var r = rumah[antrean[0]]
	teks.text = "%s\nPaket untuk %s di %s. (sisa %d)" % [awalan, r.nama, r.tempat, antrean.size()]

func ketuk(i: int):
	if sibuk or antrean.is_empty() or i < 0 or i >= rumah.size():
		return
	sibuk = true
	var r = rumah[i]
	var benar: bool = i == antrean[0]
	teks.text = "Tok... tok... tok!"
	dunia.bunyi([180, 180, 180])
	await get_tree().create_timer(0.8).timeout
	r.warga.show()
	var buka = create_tween()
	buka.tween_property(r.warga, "position", r.keluar, 0.6)
	if r.pintu:
		buka.parallel().tween_property(r.pintu, "rotation:y", deg_to_rad(-110), 0.5)
	await buka.finished
	if benar:
		var ambil = create_tween()
		ambil.tween_property(paket, "position", r.warga.global_position + r.warga.global_basis.z.normalized() * -0.8 + Vector3(0, 1.4, 0), 0.5)
		teks.text = "%s: Wah, paketku sudah datang. Terima kasih, Kurir Cilik!" % r.nama
		dunia.bunyi([523, 659, 784])
	else:
		teks.text = "%s: Maaf, itu bukan paket saya. Cek lagi alamatnya, ya." % r.nama
	await get_tree().create_timer(2.2).timeout
	if benar:
		paket.hide()
	var tutup = create_tween()
	tutup.tween_property(r.warga, "position", r.mulai, 0.5)
	if r.pintu:
		tutup.tween_property(r.pintu, "rotation:y", 0.0, 0.5)
	await tutup.finished
	r.warga.hide()
	sibuk = false
	if not benar:
		tujuan("Coba lagi!")
		return
	antrean.pop_front()
	if not antrean.is_empty():
		simpan_antrean()
		paket.show()
		tujuan("Berhasil! Lanjut.")
		return
	panah.hide()
	dunia.confetti(dunia.pemain.position)
	var hadiah := "Kamu hebat!"
	dunia.koin += 30  # bisa diulang, untuk ditabung
	hadiah = "+30 Koin"
	if not sudah_hadiah:
		sudah_hadiah = true
		dunia.xp += 50
		hadiah += "  +50 XP"
	simpan_antrean()  # antrean kosong dan hadiah disimpan bersama
	teks.text = "SEMUA PAKET TERANTAR! " + hadiah
	await get_tree().create_timer(4.0).timeout
	if antrean.is_empty():
		teks.text = ""

# dipakai pelacak misi: [judul, tugas, posisi tujuan]
func tujuan_kini() -> Array:
	if antrean.is_empty() and not punya_peta():
		return ["Kurir Cilik", "Cari Peta Ajaib di Perpustakaan Kuno.", Vector3(35, 0, -117)]
	if antrean.is_empty():
		return ["Kurir Cilik", "Ambil paket dari Kak Kurir.", KURIR]
	var r = rumah[antrean[0]]
	return ["Kurir Cilik", "Antar ke %s di %s. (sisa %d)" % [r.nama, r.tempat, antrean.size()], r.depan]
