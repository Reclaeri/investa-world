extends RefCounted
# Rancangan modular Tahap 5. Posisi dipilih dari audit mesh/collider Tahap 4
# (bukan sebar acak). X/Z, rotasi derajat, varian/teks. Semua di batas pulau lama.
const PALET = {
	"sekolah": ["388da7", "f5cb58", "68a773", "e9c34f", "f38b89", "fff0bd"],
	"perpustakaan": ["9e694b", "e4c8a2", "657e5f", "b49ace", "ddab66", "f5e9d3"],
	"kota": ["2e6878", "c5ded5", "4d987d", "68b7b5", "e9c579", "f2ece2"],
	"museum": ["79599b", "e4ba6b", "619b7b", "c49bda", "7c9ad0", "f7e9cf"],
	"komersial": ["cc7556", "f0bc62", "609b6f", "ffb99b", "f5d479", "fff0d4"],
	"taman": ["4b9b88", "eea371", "69aa72", "e98986", "f3d56b", "c39bd9"],
}
const UKURAN = {
	"pot": Vector2(1.55, 1.55), "tree": Vector2(3.8, 3.8),
	"shrub": Vector2(3.0, 1.8), "flowers": Vector2(3.1, 1.8),
	"bench": Vector2(2.8, 1.25), "bin": Vector2(1.3, 1.15),
	"notice": Vector2(2.8, 0.9), "direction": Vector2(2.8, 0.9),
	"street": Vector2(2.6, 0.8), "traffic": Vector2(1.1, 1.1),
	"shelter": Vector2(5.6, 2.7), "rack": Vector2(3.8, 2.2),
	"lamp": Vector2(1.3, 1.3), "picnic": Vector2(3.8, 3.2),
	"cart": Vector2(3.4, 2.3), "ornament": Vector2(2.8, 2.6),
	"landmark": Vector2(5.0, 4.6), "paving": Vector2(3.5, 2.1),
}
const KOMPAS := Vector2(38.0, 43.5)
# Zona, tipe, koordinat X/Z, derajat, teks/varian.
const RANCANGAN = [
	# sekolah
	["sekolah", "notice", Vector2(-13, 18.5), 0, "PENGUMUMAN|Temui Kak Guru|M: Peta Pulau"],
	["sekolah", "rack", Vector2(34, 10), 90, "PARKIR SEPEDA"],
	["sekolah", "flowers", Vector2(24, 26.5), 0, ""],
	["sekolah", "direction", Vector2(12, 30), 0, "Pusat Sains|Timur laut;Taman Bermain|Tenggara"],
	["sekolah", "bin", Vector2(-25.5, 7.5), 0, "PILAH"],
	["sekolah", "landmark", KOMPAS, 0, "Kompas Ilmu"],
	["sekolah", "ornament", Vector2(-35, -8.5), 0, "ABC"],
	["sekolah", "pot", Vector2(28, -8), 0, ""],
	["sekolah", "pot", Vector2(-26, -8), 0, ""],
	["sekolah", "tree", Vector2(-26, 30), 0, "jacaranda"],
	# perpustakaan
	["perpustakaan", "ornament", Vector2(-130.5, -113.5), 0, "Buku terbuka"],
	["perpustakaan", "pot", Vector2(-137, -113), 90, ""],
	["perpustakaan", "pot", Vector2(-137, -67), 90, ""],
	["perpustakaan", "bench", Vector2(-122, -106), 0, ""],
	["perpustakaan", "flowers", Vector2(-126, -71), 0, ""],
	["perpustakaan", "lamp", Vector2(-129, -98), 0, ""],
	["perpustakaan", "direction", Vector2(-123, -74.5), 90, "Grand Library|Barat laut;Reading Room|Barat laut"],
	["perpustakaan", "notice", Vector2(16, -133.5), 0, "PERPUSTAKAAN KUNO|The Lost Library di timur|Pintu di selatan"],
	["perpustakaan", "shrub", Vector2(16, -143), 0, ""],
	["perpustakaan", "tree", Vector2(19, -161), 0, "amber"],
	# kota
	["kota", "shelter", Vector2(119, 31), 270, "HALTE • JALAN KOTA"],
	["kota", "rack", Vector2(128, 9.8), 0, "PARKIR SEPEDA"],
	["kota", "pot", Vector2(119.5, 24.9), 90, "Bank Anak"],
	["kota", "pot", Vector2(121, -25), 90, "Kantor Investakidz"],
	["kota", "street", Vector2(120.5, -11), 90, "JL. KOTA TIMUR"],
	["kota", "traffic", Vector2(117.8, -24), 0, "Penyeberangan"],
	["kota", "bin", Vector2(126, 31), 90, "PILAH"],
	["kota", "tree", Vector2(137, 31), 0, "columnar"],
	["kota", "bench", Vector2(141.5, 10), 0, ""],
	["kota", "lamp", Vector2(132.5, 31), 0, ""],
	["kota", "shrub", Vector2(143.5, -30.5), 0, ""],
	["kota", "paving", Vector2(142.5, 30), 0, ""],
	# taman
	["taman", "picnic", Vector2(56, 76), 0, ""],
	["taman", "picnic", Vector2(-25, 82.5), 0, ""],
	["taman", "tree", Vector2(56, 60.5), 0, "round"],
	["taman", "tree", Vector2(-54, 83), 0, "coral"],
	["taman", "flowers", Vector2(59.5, 84.5), 0, ""],
	["taman", "shrub", Vector2(29, 84), 90, ""],
	["taman", "bench", Vector2(-31, 80), 90, ""],
	["taman", "bin", Vector2(58, 72), 0, "PILAH"],
	["taman", "lamp", Vector2(52, 86), 0, ""],
	["taman", "direction", Vector2(13, 69), 90, "Taman Bermain|Timur;Area Piknik|Timur"],
	["taman", "paving", Vector2(24.5, 79.5), 90, ""],
	["taman", "ornament", Vector2(-25, 58), 0, "Bentuk & warna"],
	# museum
	["museum", "ornament", Vector2(-131, 30.5), 0, "Orbit Bintang"],
	["museum", "pot", Vector2(-121, 26.5), 90, "Museum Ilmu"],
	["museum", "flowers", Vector2(-138, 31), 0, ""],
	["museum", "notice", Vector2(-120, 9), 90, "MUSEUM ILMU|Sains & astronomi|Temui Profesor Ayu"],
	["museum", "bench", Vector2(-130, 7), 0, ""],
	["museum", "lamp", Vector2(-127, 31), 0, ""],
	["museum", "direction", Vector2(-119, 31), 90, "Museum Ilmu|Barat laut;Jalan Kota Barat|Timur"],
	["museum", "traffic", Vector2(-118, 16), 180, "Penyeberangan"],
	["museum", "tree", Vector2(-150, 28), 0, "jacaranda"],
	# komersial
	["komersial", "pot", Vector2(-121, -25), 270, "Minimarket"],
	["komersial", "flowers", Vector2(-96.5, -18.2), 90, ""],
	["komersial", "street", Vector2(-92.5, 15.5), 0, "JALAN PASAR"],
	["komersial", "bin", Vector2(-85.5, 7.5), 0, "PILAH"],
	["komersial", "bench", Vector2(-69, 7.7), 0, ""],
	["komersial", "paving", Vector2(-73.5, 8), 0, ""],
	["komersial", "notice", Vector2(-121, -8), 90, "PASAR CERIA|Dahulukan kebutuhan|Jaga kebersihan"],
	["komersial", "tree", Vector2(-128, -7.7), 0, "amber"],
	["komersial", "traffic", Vector2(-117.8, -24), 180, "Penyeberangan"],
	["komersial", "cart", Vector2(-78.5, 16.2), 0, "ROTI & JUS"],
]
# Zebra cross di ruas lingkar asli (arah kendaraan sumbu Z), marka tanpa collision.
const ZEBRA = [Vector2(108, -20), Vector2(-108, 20), Vector2(-108, -20)]
# Inlay di trotoar ring lama, bukan di badan mobil atau jalur baru.
const INLAY = [Vector2(114.7, -15.5), Vector2(114.7, 35.5), Vector2(-114.7, 14.5), Vector2(-114.7, -35.5)]

static func ukuran(d: Array) -> Vector2:
	var u: Vector2 = UKURAN[d[1]]
	return Vector2(u.y, u.x) if int(d[3]) % 180 == 90 else u

static func tapak(d: Array) -> Rect2:
	var u := ukuran(d)
	return Rect2(d[2] - u * 0.5, u)

# Tapak kecil untuk menghindari helai rumput di bawah plinth/ubin.
# Hash dibuat sekali; tidak menggeser RNG scatter lama.
static var cache_lahan := {}
static func ruang_kosong_rumput(p: Vector2) -> bool:
	if cache_lahan.is_empty():
		for d in RANCANGAN:
			var r := tapak(d).grow(0.25)
			var a := Vector2i(floori(r.position.x / 12.0), floori(r.position.y / 12.0))
			var b := Vector2i(floori(r.end.x / 12.0), floori(r.end.y / 12.0))
			for x in range(a.x, b.x + 1):
				for y in range(a.y, b.y + 1):
					var k := Vector2i(x, y)
					if not cache_lahan.has(k):
						cache_lahan[k] = []
					cache_lahan[k].append(r)
	var k := Vector2i(floori(p.x / 12.0), floori(p.y / 12.0))
	for r in cache_lahan.get(k, []):
		if r.has_point(p):
			return true
	return false

static func lintasan_bebas(p: Vector2, arah: Vector2, panjang: float) -> bool:
	var a := p - arah * panjang
	var b := p + arah * panjang
	var r := Rect2(a.min(b), (b - a).abs()).grow(0.9)
	for d in RANCANGAN:
		# Ubin boleh diinjak; semua ornamen lain harus dihindari warga dekoratif.
		if d[1] != "paving" and tapak(d).intersects(r):
			return false
	return true
