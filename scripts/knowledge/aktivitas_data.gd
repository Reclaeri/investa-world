extends RefCounted
# ID stabil untuk save, bukan posisi/index NPC. Kota dan pusat edukasi memakai satu progres.
const XP := 20
const ID_KOTA = ["kantor", "bank", "minimarket", "museum"]
const ID_EDUKASI = ["matematika", "sains", "air"]
const ID = ID_KOTA + ID_EDUKASI
const DATA = {
	"kantor": {"tempat": "Kantor Investakidz", "nama": "Pak Arif", "judul": "Petugas Catatan Kas", "peta": 10, "pos": Vector3(132, 0, -20),
		"dialog": "Bantu Pak Arif mencatat uang masuk dan uang keluar. Kita akan memakai kas latihan, bukan koin milikmu."},
	"bank": {"tempat": "Bank Anak", "nama": "Kak Maya", "judul": "Rencana Tabungan", "peta": 9, "pos": Vector3(132, 0, 20),
		"dialog": "Atur uang saku selama tiga hari. Sisakan biaya kebutuhan dulu, lalu usahakan menabung sedikitnya 10 koin latihan."},
	"minimarket": {"tempat": "Minimarket", "nama": "Bu Tini", "judul": "Belanja dengan Anggaran", "peta": 12, "pos": Vector3(-132, 0, -20),
		"dialog": "Beli roti, air minum, dan pensil untuk sekolah. Anggaran latihan 12 koin. Boleh membeli barang tambahan jika masih cukup."},
	"museum": {"tempat": "Museum Ilmu", "nama": "Profesor Ayu", "judul": "Cocokkan Koleksi", "peta": 11, "pos": Vector3(-132, 0, 20),
		"dialog": "Temukan tiga pasangan kartu: Atom–Materi, Angka–Matematika, Bintang–Astronomi. Buka dua kartu dan ingat letaknya."},
	"matematika": {"tempat": "Mathematics Workshop", "nama": "Papan Matematika", "judul": "Susun Persamaan", "peta": 5,
		"ruang": 4, "pos": Vector3(-20, 0, -160), "anchor": Vector3(-19, 0, -160),
		"dialog": "Pilih dua ubin angka sehingga persamaan mencapai angka target. Ada tiga ronde sesuai jenjangmu."},
	"sains": {"tempat": "Science Laboratory", "nama": "Meja Sains", "judul": "Rangkaian Cahaya", "peta": 21,
		"ruang": 5, "pos": Vector3(155, 0, -96), "anchor": Vector3(154, 0, -96),
		"dialog": "Dalam simulasi virtual, atur sumber energi, kabel dan sakelar. Uji apakah lampu menyala atau padam, lalu pahami alasannya."},
	"air": {"tempat": "Water Experiment Room", "nama": "Meja Eksperimen Air", "judul": "Urutan Penyaring", "peta": 22,
		"ruang": 7, "pos": Vector3(155, 0, -60), "anchor": Vector3(152, 0, -57),
		"dialog": "Susun media penyaring pada model virtual tangki di ruangan ini. Amati perubahan kejernihan. Air jernih belum tentu aman diminum."}
}
const TRANSAKSI = [["Jual buku latihan", 8], ["Beli alat tulis", -3], ["Terima uang jasa", 5], ["Bayar ongkos kirim", -4]]
const UANG_SAKU = [8, 5, 9]
const KEBUTUHAN = [3, 2, 3]
const TARGET_TABUNG := 10
const ANGGARAN := 12
const BARANG = [["Roti", 4], ["Air minum", 3], ["Pensil", 3], ["Mainan", 6], ["Stiker", 2]]
const KARTU = [["Atom", 0], ["Materi", 0], ["Angka", 1], ["Matematika", 1], ["Bintang", 2], ["Astronomi", 2]]
