extends RefCounted
# Model latihan terpisah dari dompet, UI dan save. Percobaan pendek boleh diulang.
const Data = preload("res://scripts/knowledge/aktivitas_data.gd")
var id := ""
var langkah := 0
var saldo := 0
var tabungan := 0
var keranjang: Array[int] = []
var kartu: Array = []
var terbuka: Array[int] = []
var pasangan: Array[int] = []
var tuntas := false
var gagal := false
var pesan := ""

func mulai(aktivitas: String) -> bool:
	if not aktivitas in Data.ID_KOTA:
		return false
	id = aktivitas
	langkah = 0
	saldo = 0
	tabungan = 0
	keranjang.clear()
	kartu.clear()
	terbuka.clear()
	pasangan.clear()
	tuntas = false
	gagal = false
	pesan = ""
	if id == "museum":
		kartu = Data.KARTU.duplicate(true)
		kartu.shuffle()
	return true

func catat(masuk: bool, giliran: int) -> bool:
	if id != "kantor" or tuntas or langkah != giliran or langkah >= Data.TRANSAKSI.size():
		return false
	var nilai: int = Data.TRANSAKSI[langkah][1]
	if masuk != (nilai > 0):
		pesan = "Belum tepat. Uang yang diterima adalah pemasukan; uang yang dibayar adalah pengeluaran."
		return false
	saldo += nilai
	langkah += 1
	pesan = "Tercatat! Saldo kas latihan sekarang %d." % saldo
	tuntas = langkah == Data.TRANSAKSI.size()
	return true

func sisa_hari() -> int:
	if langkah >= Data.UANG_SAKU.size():
		return 0
	return Data.UANG_SAKU[langkah] - Data.KEBUTUHAN[langkah]

func setor(n: int, hari: int) -> bool:
	if id != "bank" or tuntas or gagal or langkah != hari or langkah >= Data.UANG_SAKU.size() or not n in [0, 2, 4, 6]:
		return false
	if n > sisa_hari():
		pesan = "Uang setelah kebutuhan belum cukup. Coba setoran yang lebih kecil."
		return false
	tabungan += n
	langkah += 1
	pesan = "Setoran %d tercatat. Total tabungan latihan: %d." % [n, tabungan]
	if langkah == Data.UANG_SAKU.size():
		tuntas = tabungan >= Data.TARGET_TABUNG
		gagal = not tuntas
		if gagal:
			pesan = "Target belum tercapai. Rencanakan ulang tiga hari agar tabungan mencapai %d." % Data.TARGET_TABUNG
	return true

func pilih_barang(i: int) -> bool:
	if id != "minimarket" or tuntas or i < 0 or i >= Data.BARANG.size():
		return false
	if i in keranjang:
		keranjang.erase(i)
	else:
		keranjang.append(i)
	pesan = ""
	return true

func total_belanja() -> int:
	var total := 0
	for i in keranjang:
		total += Data.BARANG[i][1]
	return total

func bayar() -> bool:
	if id != "minimarket" or tuntas:
		return false
	if total_belanja() > Data.ANGGARAN:
		pesan = "Anggaran terlampaui. Keluarkan barang tambahan dulu."
		return false
	if not [0, 1, 2].all(func(i): return i in keranjang):
		pesan = "Lengkapi roti, air minum dan pensil sebelum membayar."
		return false
	tuntas = true
	pesan = "Kebutuhan terpenuhi. Sisa anggaran latihan: %d koin." % (Data.ANGGARAN - total_belanja())
	return true

func buka_kartu(i: int) -> bool:
	if id != "museum" or tuntas or i < 0 or i >= kartu.size() or i in pasangan or i in terbuka or terbuka.size() == 2:
		return false
	terbuka.append(i)
	pesan = ""
	if terbuka.size() == 2:
		if kartu[terbuka[0]][1] == kartu[terbuka[1]][1]:
			pasangan.append_array(terbuka)
			terbuka.clear()
			pesan = "Pasangan ditemukan!"
			tuntas = pasangan.size() == kartu.size()
		else:
			pesan = "Belum cocok. Ingat letak kedua kartu, lalu tutup."
	return true

func tutup_kartu():
	if id == "museum" and terbuka.size() == 2:
		terbuka.clear()
		pesan = ""
