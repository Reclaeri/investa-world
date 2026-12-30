extends "res://scripts/inti/intro_wilayah.gd"

const BANGUNAN = preload("res://scripts/inti/bangunan_baru.gd")
const TAMAN = preload("res://scripts/inti/taman_baru.gd")

func _ready():
	nama_wilayah = "KINDNESS VILLAGE"
	var desa = get_parent()
	var tujuan: Vector3 = desa.lurah.position
	var sekolah := Vector3(BANGUNAN.DESA[0][1], 0, BANGUNAN.DESA[0][2])
	var taman := TAMAN.DESA
	var ajakan := [
		"Temui Pak Lurah di depan balai untuk memulai misi.",
		"Temui Pak Lurah di sawah untuk membantu memperbaiki jembatan.",
		"Temui Pak Lurah di perkebunan untuk menyiapkan festival.",
		"Nikmati desa atau kembali ke lobi lewat gerbang."
	]
	adegan = [
		["Balai Desa", "Di depan balai, Pak Lurah mengajak warga menyiapkan Festival Persahabatan.",
			Vector3(20, 19, 20), Vector3(5, 11, 12), Vector3(0, 3, -12), 8.5, 9.0],
		["SD Desa Kebaikan", "Sekolah desa ada di dekat warung dan jalan menuju perkebunan.",
			sekolah + Vector3(-15, 14, -28), sekolah + Vector3(5, 10, -21), sekolah + Vector3(0, 3, 1), 9.0, 9.4],
		["Taman Desa", "Coba ayunan, naiki rumah pohon, atau main bola di lapangan.",
			taman + Vector3(17, 35, -24), taman + Vector3(23, 29, -20), taman + Vector3(-5, 1.5, 0), 9.4, 9.8],
		["Jembatan dan kincir air", "Jembatan menghubungkan jalan desa dengan sawah dan penggilingan.",
			Vector3(53, 24, 17), Vector3(50, 18, 12), Vector3(33, 2, -4), 9.8, 10.2],
		["Sawah & Ladang", "Rawat petak sayur bersama Bu Tani dan ambil beras di lumbung sawah.",
			Vector3(179, 31, 64), Vector3(173, 23, 59), Vector3(144, 1, 39), 10.2, 10.7],
		["Peternakan", "Beri makan ternak lalu kumpulkan telur dan susu untuk festival.",
			Vector3(-172, 35, -29), Vector3(-162, 26, -20), Vector3(-138, 1, 5), 10.7, 11.1],
		["Perkebunan Buah", "Ambil buah di kebun dan bagikan kepada warga.",
			Vector3(37, 30, 171), Vector3(25, 24, 164), Vector3(4, 2, 139), 11.1, 11.5],
		["Panggung Festival", "Bersihkan panggung dan siapkan hiasan sebelum warga berkumpul.",
			Vector3(-3, 14, 37), Vector3(-20, 9, 31), Vector3(-20, 3, 14), 11.5, 12.0],
		["Ayo bantu warga!" if desa.misi_ke < 3 else "Selamat menjelajah!", ajakan[desa.misi_ke],
			tujuan + Vector3(6, 5, 9), tujuan + Vector3(1, 2.3, 5), tujuan + Vector3.UP * 1.25,
			desa.waktu_desa.jam, desa.waktu_desa.jam]
	]
