extends "res://scripts/inti/intro_wilayah.gd"

const BANGUNAN = preload("res://scripts/inti/bangunan_baru.gd")
const TAMAN = preload("res://scripts/inti/taman_baru.gd")

func _ready():
	nama_wilayah = "INNOVATION ISLAND"
	var w = get_parent()
	var pemain: Vector3 = w.pemain.position
	var sekolah: Vector3 = w.dunia.jelajah.titik(BANGUNAN.KOTA[0][1], BANGUNAN.KOTA[0][2])
	var taman := TAMAN.KOTA
	var observatorium: Vector3 = w.dunia.observatorium.position
	adegan = [
		["Plaza Inovasi", "Dari plaza, ikuti jalur ke pusat daur ulang, lab, dan pusat energi.",
			Vector3(24, 24, 34), Vector3(12, 19, 30), Vector3(0, 3, -2), 8.5, 9.0],
		["Sekolah Pintar", "Sekolah berada di kawasan kota, dekat perpustakaan digital dan Lab Robot.",
			sekolah + Vector3(11, 17, -27), sekolah + Vector3(-9, 12, -22), sekolah + Vector3(0, 4, 2), 9.0, 9.4],
		["Taman Inovasi", "Jelajahi lintasan lari dan fasilitas bermain di taman.",
			taman + Vector3(-21, 38, -25), taman + Vector3(-9, 30, -22), taman + Vector3(-4, 1, 3), 9.4, 9.8],
		["Teluk Bakau", "Mulai misi lingkungan di jalur kayu dan angkat sampah yang tersangkut di jaring.",
			Vector3(-236, 22, -26), Vector3(-237, 16, -17), Vector3(-216, 1, -8), 9.8, 10.2],
		["Daur ulang dan taman warga", "Pilah sampah di pusat daur ulang, lalu bantu merakit bangku dan merawat tanaman.",
			Vector3(-48, 27, 22), Vector3(-35, 22, 17), Vector3(-27, 2, -3), 10.2, 10.6],
		["Observatorium", "Temui peneliti dan gunakan teleskop untuk mencari bukti.",
			observatorium + Vector3(12, 20, -28), observatorium + Vector3(18, 15, -18),
			observatorium + Vector3(0, 4, 1), 10.6, 11.0],
		["Lab Digital Innovation", "Periksa sumber di komputer lab, lalu susun bukti sebelum menerbitkan informasi.",
			Vector3(19, 21, -17), Vector3(8, 14, -17), Vector3(0, 4, -35), 11.0, 11.4],
		["Pusat energi", "Periksa ruang kontrol sebelum memperbaiki panel surya dan generator.",
			Vector3(59, 30, 8), Vector3(54, 25, -1), Vector3(41, 4, -19), 11.4, 11.8],
		["Mercusuar Selatan", "Nyalakan lampu pemandu untuk membantu kapal menuju dermaga.",
			Vector3(22, 28, 159), Vector3(16, 25, 156), Vector3(0, 10, 142), 18.2, 18.7],
		["Petualangan dimulai", "Ikuti penanda tujuan untuk memulai misi. Tekan M untuk membuka peta.",
			pemain + Vector3(12, 12, 20), pemain + Vector3(4, 8, 11), pemain + Vector3(0, 2, -7),
			w.jam.jam, w.jam.jam]
	]
