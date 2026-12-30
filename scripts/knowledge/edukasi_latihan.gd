extends RefCounted
# Simulasi mandiri, tanpa akses langsung ke UI, save, XP atau dompet.
const Data = preload("res://scripts/knowledge/aktivitas_data.gd")
# [operator, target, ubin]. Dua ubin berbeda, bukan pilihan jawaban siap pakai.
const MATEMATIKA = [
	[["+", 4, [1, 2, 3, 5]], ["+", 6, [4, 1, 2, 5]], ["+", 8, [3, 6, 4, 5]]],
	[["+", 15, [9, 5, 6, 8]], ["+", 24, [11, 15, 9, 8]], ["×", 18, [2, 3, 6, 5]]],
	[["×", 42, [8, 6, 7, 5]], ["×", 72, [9, 6, 12, 7]], ["+", 125, [45, 36, 80, 57]]]
]
const SASARAN_SAINS = [
	"Nyalakan lampu dengan rangkaian lengkap.",
	"Padamkan lampu hanya dengan membuka sakelar. Sumber dan kabel tetap terhubung.",
	"Padamkan lampu dengan kabel terputus. Sumber aktif dan sakelar tertutup."
]
const MEDIA = ["Kerikil", "Pasir", "Arang"]
const WARNA_AIR = [Color("9e744c"), Color("bba47b"), Color("9bb9b4"), Color("79c9e4")]
var id := ""
var jenjang := 0
var ronde := 0
var pilihan: Array[int] = []
var sumber := false
var kabel := false
var sakelar := false
var diuji := false
var benar := false
var tuntas := false
var pesan := ""
var tahap_air := 0

func mulai(nama: String, tingkat: int) -> bool:
	if not nama in Data.ID_EDUKASI:
		return false
	id = nama
	jenjang = clampi(tingkat, 0, MATEMATIKA.size() - 1)
	ronde = 0
	tuntas = false
	reset_percobaan()
	return true

func reset_percobaan():
	pilihan.clear()
	sumber = false
	kabel = false
	sakelar = false
	diuji = false
	benar = false
	pesan = ""
	tahap_air = 0

func soal() -> Array:
	return MATEMATIKA[jenjang][clampi(ronde, 0, 2)]

func angka(i: int, r: int) -> bool:
	if id != "matematika" or tuntas or benar or r != ronde or i < 0 or i >= soal()[2].size():
		return false
	if i in pilihan:
		pilihan.erase(i)
	elif pilihan.size() < 2:
		pilihan.append(i)
	else:
		return false
	diuji = false
	pesan = ""
	return true

func hitung() -> int:
	if pilihan.size() != 2:
		return -1
	var s := soal()
	var a: int = s[2][pilihan[0]]
	var b: int = s[2][pilihan[1]]
	return a + b if s[0] == "+" else a * b

func uji_matematika(r: int) -> bool:
	if id != "matematika" or tuntas or benar or r != ronde:
		return false
	if pilihan.size() != 2:
		pesan = "Pilih tepat dua ubin dahulu."
		return false
	diuji = true
	benar = hitung() == soal()[1]
	pesan = "Tepat! %d adalah hasilnya." % hitung() if benar else "Hasilnya %d. Ganti salah satu ubin dan coba lagi." % hitung()
	return benar

func komponen(i: int, r: int) -> bool:
	if id != "sains" or tuntas or benar or r != ronde or i < 0 or i > 2:
		return false
	match i:
		0: sumber = not sumber
		1: kabel = not kabel
		2: sakelar = not sakelar
	diuji = false
	pesan = ""
	return true

func lampu_menyala() -> bool:
	return sumber and kabel and sakelar

func uji_sains(r: int) -> bool:
	if id != "sains" or tuntas or benar or r != ronde:
		return false
	diuji = true
	var aktif := lampu_menyala()
	match ronde:
		0: benar = aktif
		1: benar = sumber and kabel and not sakelar
		2: benar = sumber and not kabel and sakelar
	var alasan := "Rangkaian tertutup sehingga lampu menyala."
	if not sumber:
		alasan = "Lampu padam: sumber tidak aktif."
	elif not kabel:
		alasan = "Lampu padam: kabel terputus."
	elif not sakelar:
		alasan = "Lampu padam: sakelar terbuka."
	pesan = alasan + (" Sasaran tercapai!" if benar else " Belum sesuai sasaran; ubah komponen.")
	return benar

func media(i: int) -> bool:
	if id != "air" or tuntas or benar or i < 0 or i >= MEDIA.size():
		return false
	if i in pilihan:
		pilihan.erase(i)
	else:
		pilihan.append(i)
	tahap_air = 0
	diuji = false
	pesan = ""
	return true

func uji_air() -> bool:
	if id != "air" or tuntas or benar:
		return false
	if pilihan.size() != MEDIA.size():
		pesan = "Lengkapi ketiga posisi penyaring dulu."
		return false
	diuji = true
	tahap_air = 0
	for i in MEDIA.size():
		if pilihan[i] != i:
			break
		tahap_air += 1
	benar = tahap_air == MEDIA.size()
	pesan = "Urutan model tepat! Air tampak lebih jernih, tetapi belum tentu aman diminum." if benar else "Model belum mencapai tahap berikutnya. Mulai dari partikel besar, lalu halus, lalu warna."
	return benar

func lanjut(r: int) -> bool:
	if tuntas or not benar or r != ronde:
		return false
	if id == "air" or ronde == 2:
		tuntas = true
	else:
		ronde += 1
		reset_percobaan()
	return true
