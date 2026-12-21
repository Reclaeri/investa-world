extends Node
# 15 misi (3 per area). Tahap: [jenis, instruksi, daftar, tujuan]
# ambil = cari & sentuh, antar = bawa satu-satu ke tujuan, aksi = tekan F di lokasi,
# urut = sentuh sesuai urutan, pilih = jawaban benar (pertama), lari = checkpoint + waktu

const MISI = [
["Captain Explorer", "Plaza Treasure Hunt", [["ambil", "Cari benda hilang! Petunjuk: dekat air, taman, dan sudut plaza", ["Koin 1","Koin 2","Koin 3","Kompas","Kunci"]], ["urut", "Buka peti: susun simbol", ["★","●","▲","■","♥"]]]],
["Captain Dash", "The Great Plaza Race", [["lari", "Lompati platform sampai FINISH!", ["1","2","3","4","5","FINISH"]]]],
["Pengelola Plaza", "Community Project", [["antar", "Bawa bahan ke lokasi panggung", ["Kayu","Batu","Lampu","Bangku","Cat"], "Panggung"], ["aksi", "Pasang dan hias (F)", ["Palu","Lampu","Bendera"]]]],
["Professor Lumo", "The Lost Library", [["ambil", "Temukan halaman buku yang hilang", ["Hal 1","Hal 2","Hal 3","Hal 4","Hal 5"]], ["urut", "Susun cerita sesuai urutan", ["Telur","Menetas","Ulat","Kepompong","Kupu-kupu"]]]],
["Milo", "Math Delivery", [["pilih", "", [["1 + 2 paket = ?","3","2","4"], ["Rumah A 7 paket, B 8 paket. Total?","15","14","16"], ["4 rumah, masing-masing 6 paket, kapasitas 12. Berapa kali jalan?","2","3","4"]]], ["antar", "Antar paket ke rumah warga", ["Paket 1","Paket 2","Paket 3","Paket 4","Paket 5"], "Rumah Warga"]]],
["Scientist Nova", "Science Lab", [["ambil", "Kumpulkan alat penyaring air", ["Wadah","Pipa","Kerikil","Pasir","Kapas"]], ["urut", "Isi penyaring dari bawah ke atas", ["Kapas","Arang","Pasir","Kerikil","Air keruh"]], ["aksi", "Nyalakan mesin (F)", ["Mesin"]]]],
["Pak Lurah", "Village Helper", [["aksi", "Bantu warga (F)", ["Sapu halaman","Siram tanaman","Perbaiki pagar","Rapikan rumah","Cuci kursi"]], ["antar", "Kumpulkan mainan ke kotak", ["Bola","Boneka","Mobil","Balok","Kereta"], "Kotak Mainan"]]],
["Bu Sari", "Teamwork Rescue", [["antar", "Bawa bahan ke jembatan rusak", ["Tiang","Papan","Tali","Paku","Papan 2"], "Jembatan"], ["urut", "Bangun jembatan berurutan", ["Tiang","Papan","Tali","Kencangkan","Uji"]]]],
["Kak Festi", "Friendship Festival", [["antar", "Bawa dekorasi ke panggung", ["Balon","Lampu","Meja","Kursi","Kue"], "Festival"], ["urut", "Ikuti ketukan musik", ["DUM","TAK","DUM 2","TAK 2","CES"]]]],
["Mr. Coin", "Supermarket Adventure", [["antar", "Ambil belanjaan, bawa ke kasir", ["Beras","Susu","Telur","Roti","Sabun"], "Kasir"], ["pilih", "", [["Untuk membayar kita pakai...","Uang","Daun","Batu"], ["Bayar Rp10.000, belanja Rp6.000. Kembalian?","Rp4.000","Rp3.000","Rp6.000"], ["Uang Rp50.000. Belanja Rp18.500 dan Rp12.000. Kembalian?","Rp19.500","Rp20.500","Rp18.500"]]]]],
["Kak Toko", "Build Your Own Shop", [["antar", "Isi rak dengan stok barang", ["Air","Biskuit","Jus","Buah","Susu"], "Rak Toko"], ["pilih", "", [["Pembeli beli roti. Kita beri...","Roti","Batu","Sepatu"], ["Modal Rp2.000, dijual Rp3.000. Untung?","Rp1.000","Rp2.000","Rp5.000"], ["Modal Rp40.000, terjual 15 x Rp4.000. Untung?","Rp20.000","Rp60.000","Rp15.000"]]], ["aksi", "Layani pembeli (F)", ["Pembeli 1","Pembeli 2","Pembeli 3"]]]],
["Banker Bella", "Savings Bank", [["ambil", "Kumpulkan upah kerja", ["Upah 1","Upah 2","Upah 3","Upah 4","Upah 5"]], ["antar", "Tabung di bank", ["Tabungan 1","Tabungan 2","Tabungan 3"], "Bank"], ["pilih", "", [["Uang sisa sebaiknya...","Ditabung","Dibuang","Disobek"], ["Mana yang kebutuhan?","Buku sekolah","Stiker","Mainan baru"], ["Target Rp60.000, menabung Rp5.000 per hari. Berapa hari?","12 hari","10 hari","15 hari"]]]]],
["Eco Engineer", "Eco City Builder", [["antar", "Pungut sampah, bawa ke daur ulang", ["Botol","Kaleng","Kertas","Daun","Plastik"], "Daur Ulang"], ["aksi", "Bangun fasilitas (F)", ["Tempat sampah","Taman","Panel surya"]]]],
["Digital Guardian", "Digital Detective", [["ambil", "Kumpulkan bukti: benarkah acara batal?", ["Pesan","Pengumuman resmi","Tanggal","Foto","Sumber"]], ["pilih", "", [["Orang tak dikenal minta foto. Kamu...","Bilang orang tua","Kirim foto","Diam saja"], ["Info mana yang dipercaya?","Pengumuman resmi","Pesan berantai","Akun tanpa nama"], ["Pesan berantai: acara batal. Pengumuman resmi tertanggal lebih baru: jalan. Kesimpulan?","Acara tetap jalan","Acara batal","Sebarkan dua-duanya"]]]]],
["Engineer Volt", "Power Up the Island", [["ambil", "Cari komponen rusak", ["Kabel","Sekring","Baling-baling","Panel","Baterai"]], ["urut", "Hubungkan jalur listrik", ["Matahari","Panel","Baterai","Saklar","Lampu"]]]]]

const TITIK = [Vector3(-14,0,-9), Vector3(14,0,20), Vector3(-6,0,4), Vector3(15,0,-6), Vector3(-14,0,18), Vector3(6,0,9), Vector3(-3,0,22)]

var m: Node3D          # main
var npc := {}          # nomor misi -> posisi
var aktif := -1
var tahap := 0
var benda: Array = []
var bawa := ""
var urutan: Array = []
var ke := 0
var waktu := 0.0
var diam := 0.0
var tanda := {}       # tanda di atas NPC
var detik := 0.0

func siapkan(induk: Node3D):
	m = induk
	for i in 3:
		var no = m.lokasi * 3 + i
		var p = Vector3((i - 1) * 9, 0, -8)
		var k = m.karakter(Color.from_hsv(no / 15.0, 0.6, 0.9))
		k.position = p
		k.rotation.y = PI
		m.add_child(k)
		npc[no] = p
		var tnd = Label3D.new()
		tnd.font_size = 160
		tnd.outline_size = 32
		tnd.pixel_size = 0.012
		tnd.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tnd.position = p + Vector3(0, 5, 0)
		m.add_child(tnd)
		tanda[no] = tnd
		m.papan("%s\n%s" % [MISI[no][0], MISI[no][1]], p + Vector3(0, 3.2, 0), Color.WHITE, 40)

func dekat_npc() -> int:
	for i in npc:
		if m.pemain.position.distance_to(npc[i]) < 3.0:
			return i
	return -1

func dekat_aksi() -> Dictionary:
	for b in benda:
		if b.jenis == "aksi" and m.pemain.position.distance_to(b.node.position) < 2.5:
			return b
	return {}

func teks_tombol() -> String:
	if not dekat_aksi().is_empty():
		return "Kerjakan (F)"
	return "Mulai misi (F)" if aktif < 0 and dekat_npc() >= 0 else ""

func interaksi():
	if m.terkunci:
		return
	var b = dekat_aksi()
	if not b.is_empty():
		m.bunyi([330, 392])
		hapus(b)
		cek_selesai()
	elif aktif < 0 and dekat_npc() >= 0:
		aktif = dekat_npc()
		tahap = 0
		mulai_tahap()

func buat(jenis: String, teks: String, pos: Vector3, warna := Color("ffc83d")):
	var n = m.balok(pos + Vector3(0, 0.6, 0), Vector3(1.2, 1.2, 1.2), warna)
	var l = Label3D.new()
	l.text = teks
	l.font_size = 52
	l.outline_size = 16
	l.pixel_size = 0.012
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = 1.4
	n.add_child(l)
	n.material_override.emission_enabled = true
	n.material_override.emission = warna
	n.material_override.emission_energy_multiplier = 0.35
	benda.append({"jenis": jenis, "teks": teks, "node": n})

func hapus(b: Dictionary):
	b.node.queue_free()
	benda.erase(b)

func bersih():
	for b in benda.duplicate():
		hapus(b)
	bawa = ""
	waktu = 0.0

func mulai_tahap():
	bersih()
	var s: Array = MISI[aktif][2][tahap]
	var teks: String = s[1]
	var isi: Array = s[2]
	var n = mini(3 + m.jenjang, isi.size())
	var acak = TITIK.duplicate()
	acak.shuffle()
	match s[0]:
		"pilih":
			var q: Array = isi[m.jenjang]
			teks = q[0]
			var opsi = q.slice(1, 3 if m.jenjang == 0 else 4)
			opsi.shuffle()
			for i in opsi.size():
				buat("benar" if opsi[i] == q[1] else "salah", opsi[i], Vector3((i - 1) * 7, 0, 4), Color("4dc3ff"))
		"urut":
			urutan = isi.slice(0, n)
			ke = 0
			for i in n:
				buat("urut", urutan[i], acak[i], Color("ff5d73"))
			teks += "\n" + " → ".join(urutan) if m.jenjang < 2 else ""
		"lari":
			urutan = isi
			ke = 0
			waktu = [90.0, 60.0, 40.0][m.jenjang]
			for i in isi.size():
				var p = Vector3(-8 if i % 2 == 0 else -3, 0, 18 - i * 4)
				var alas = m.balok(p + Vector3(0, 0.5, 0), Vector3(2.5, 1, 2.5), Color("8a5a34"), true)
				benda.append({"jenis": "alas", "teks": "", "node": alas})
				buat("lari", isi[i], p + Vector3(0, 1, 0), Color("8be05a"))
		_:
			for i in n if isi.size() >= 3 else isi.size():
				buat(s[0], isi[i], acak[i])
			if s[0] == "antar":
				buat("tujuan", s[3], Vector3(0, 0, 16), Color("3fae62"))
	m.spanduk.text = "%s (%d/%d)\n%s" % [MISI[aktif][1], tahap + 1, MISI[aktif][2].size(), teks]
	if m.jenjang == 0:
		var suara = DisplayServer.tts_get_voices_for_language("id")
		if suara.size() > 0:
			DisplayServer.tts_stop()
			DisplayServer.tts_speak(teks, suara[0])

func _physics_process(delta):
	detik += delta
	for i in tanda:
		var beres = m.selesai.has(i)
		tanda[i].text = "✔" if beres else ("…" if i == aktif else "!")
		tanda[i].modulate = Color("4ade80") if beres else Color("ffd23f")
		tanda[i].position.y = 5 + sin(detik * 3 + i) * 0.25
	for b in benda:
		if not b.jenis in ["alas", "lari"]:
			b.node.rotation.y += delta * 1.2
			b.node.position.y = 0.75 + sin(detik * 3 + b.node.position.x) * 0.15
	if aktif < 0 or m.terkunci:
		return
	diam -= delta
	if waktu > 0:
		waktu -= delta
		m.petunjuk.text = "Waktu: %d" % ceili(waktu)
		if waktu <= 0:
			m.bunyi([220, 165])
			mulai_tahap()
			m.spanduk.text = "Waktu habis, coba lagi!"
			return
	for b in benda:
		if b.jenis in ["aksi", "alas"] or m.pemain.position.distance_to(b.node.position - Vector3(0, 0.6, 0)) > 1.6:
			continue
		match b.jenis:
			"ambil":
				ambil(b)
			"antar":
				if bawa == "":
					bawa = b.teks
					m.spanduk.text = "Membawa %s. Antar ke kotak hijau!" % bawa
					hapus(b)
				else:
					continue
			"tujuan":
				if bawa == "":
					continue
				bawa = ""
				m.bunyi([523, 659])
				m.spanduk.text = "Terkirim! Ambil barang berikutnya."
				cek_selesai()
			"urut", "lari":
				if b.teks == urutan[ke]:
					ke += 1
					ambil(b)
				elif b.jenis == "urut" and diam <= 0:
					salah("Belum urutannya, coba yang lain!")
					continue
				else:
					continue
			"benar":
				lanjut()
			"salah":
				salah("Belum tepat, coba lagi!\n" + MISI[aktif][2][tahap][2][m.jenjang][0])
				hapus(b)
		break

func salah(teks: String):
	diam = 2.0
	m.bunyi([220, 165])
	m.spanduk.text = teks

func ambil(b: Dictionary):
	m.bunyi([988, 1319])
	hapus(b)
	cek_selesai()

func cek_selesai():
	if bawa == "" and benda.all(func(b): return b.jenis in ["alas", "tujuan"]):
		lanjut()

func lanjut():
	m.confetti(m.pemain.position)
	tahap += 1
	if tahap < MISI[aktif][2].size():
		mulai_tahap()
		return
	bersih()
	var hadiah = "Misi ini sudah pernah selesai."
	if not m.selesai.has(aktif):
		m.selesai[aktif] = true
		m.xp += 100
		m.koin += 50
		m.bintang += 1
		hadiah = "+100 XP   +50 Koin   +1 Bintang"
	aktif = -1
	m.spanduk.text = ""
	m.buka_panel("MISI SELESAI! ★★★\n" + hadiah)
	m.tombol(m.panel, "Lanjut jalan-jalan", m.tutup_panel)
