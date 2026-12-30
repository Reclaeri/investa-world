extends RefCounted
# Jalur dan titik informasi Tahap 2. Koordinat X/Z sama dengan dunia asli.
const JALUR_MULAI := 224.0
const JALUR_AKHIR := 313.0
const CADANGAN_LAHAN := Rect2(-14, 222, 28, 93)
const POS = [
	{"nama": "Tumbuhan Pesisir", "p": Vector3(-9, 0, 244), "warna": Color("35806d"),
	 "fakta": "Akar tumbuhan pesisir membantu menahan pasir dan tanah. Daunnya memberi tempat berlindung bagi hewan kecil.",
	 "soal": "Apa manfaat akar tumbuhan?", "opsi": ["Membantu menahan tanah", "Membuat sampah", "Mengubah air laut menjadi gula"], "benar": 0,
	 "jelas": "Betul! Akar mengikat tanah dan membantu mengurangi erosi."},
	{"nama": "Mercusuar dan Arah", "p": Vector3(9, 0, 274), "warna": Color("c27538"),
	 "fakta": "Mercusuar memberi tanda cahaya kepada pelaut untuk membantu mengenali posisi pantai dan bahaya di sekitar perairan.",
	 "soal": "Mengapa mercusuar dibangun tinggi?", "opsi": ["Agar mudah menjadi tempat berenang", "Agar cahayanya terlihat dari jauh", "Agar laut menjadi lebih dalam"], "benar": 1,
	 "jelas": "Betul! Cahaya di tempat tinggi dapat membantu pelaut mengenali pantai dari kejauhan."},
	{"nama": "Laut Bersih", "p": Vector3(-9, 0, 300), "warna": Color("397db1"),
	 "fakta": "Sampah plastik yang terbawa ke sungai dapat berakhir di laut. Kita bisa membantu dengan memakai ulang barang dan membuang sampah pada tempatnya.",
	 "soal": "Apa yang bisa kita lakukan untuk menjaga laut?", "opsi": ["Membuang plastik ke sungai", "Meninggalkan sampah di pantai", "Mengurangi plastik sekali pakai"], "benar": 2,
	 "jelas": "Betul! Mengurangi plastik sekali pakai dan membuang sampah dengan benar membantu menjaga laut."}
]
# [nama, posisi X/Z, keterangan] - koordinat adalah titik tujuan/akses, bukan atap.
const TEMPAT = [
	["Sekolah & Kak Guru", Vector2(3, -3), "Temui Kak Guru untuk misi kuis utama."],
	["Portal Lobby", Vector2(0, 28), "Kembali ke Lobby melalui portal."],
	["Perpustakaan Kuno", Vector2(35, -117), "Misi The Lost Library bersama Professor Lumo."],
	["Grand Library / Reading Room", Vector2(-133, -90), "Distrik perpustakaan di barat laut."],
	["Puzzle Chamber", Vector2(-139, 90), "Ruang puzzle wilayah barat daya."],
	["Mathematics Workshop", Vector2(-9, -160), "Ruang matematika di utara. Susun persamaan di papan aktivitas (E)."],
	["Pusat Sains", Vector2(144, -78), "Science Laboratory, Experiment Storage dan Water Experiment Room."],
	["Gudang Paket / Kak Kurir", Vector2(147, 90), "Antar paket setelah memperoleh Peta Ajaib."],
	["Celengan Impian", Vector2(140, 99), "Pilih impian dan tabung koin."],
	["Bank Anak", Vector2(121.5, 20), "Bank di pusat kota timur. Temui Kak Maya (E) untuk latihan tabungan."],
	["Kantor Investakidz", Vector2(121.5, -20), "Kantor di pusat kota timur. Temui Pak Arif (E) untuk mencatat kas."],
	["Museum Ilmu", Vector2(-121.5, 20), "Museum di pusat kota barat. Temui Profesor Ayu (E) untuk permainan kartu."],
	["Minimarket", Vector2(-121.5, -20), "Minimarket di pusat kota barat. Temui Bu Tini (E) untuk latihan anggaran."],
	["Taman Bermain", Vector2(42, 75), "Taman dan permainan di selatan sekolah."],
	["Desa Seberang", Vector2(282, 0), "Gunakan salah satu dari tiga jembatan untuk mencapai desa."],
	["Jalur Jelajah Pesisir", Vector2(0, 224), "Ikuti jalan baru ke selatan dan baca tiga pos belajar."],
	["Mercusuar", Vector2(40, 295), "Landmark di ujung selatan pulau."],
	["Dermaga", Vector2(0, 319), "Dermaga lama yang terhubung dengan jalur pesisir."],
]

static func lahan(p: Vector2) -> bool:
	return CADANGAN_LAHAN.has_point(p)

static func daftar() -> Array:
	var hasil := TEMPAT.duplicate(true)
	for d in POS:
		var p: Vector3 = d.p
		hasil.append([d.nama, Vector2(p.x, p.z), "Pos belajar pesisir: dekati papan dan tekan J."])
	# Append, bukan sisipkan; ID tujuan Tahap 2–3 tetap stabil.
	hasil.append(["Science Laboratory", Vector2(149, -96), "Dari Pusat Sains, lewati sisi selatan bangku di depan lab, lalu masuk dan dekati Rangkaian Cahaya (E)."])
	hasil.append(["Water Experiment Room", Vector2(149, -57), "Masuk dari sisi barat, lalu dekati Meja Eksperimen Air (E)."])
	# Landmark Tahap 5 ditambahkan di akhir, semua indeks lama tidak berubah.
	hasil.append(["Kompas Ilmu", preload("res://scripts/knowledge/detail_kawasan_data.gd").KOMPAS, "Landmark buku dan kompas di tenggara sekolah."])
	return hasil
