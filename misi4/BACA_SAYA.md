# Misi 4 - The Lost Library

## Menjalankan
1. Ekstrak ZIP, buka `project.godot` dengan Godot 4.7, tunggu impor aset selesai, tekan F5.
2. Dari Lobby masuk portal Knowledge Island. Pintu "PERPUSTAKAAN KUNO" ada di luar jalan lingkar sebelah utara, dekat jalan utama dari sekolah.
3. Bicara dengan Professor Lumo.

Kontrol: E atau F = interaksi (tombol di layar untuk sentuh), K = koleksi, Esc = tutup jendela.
E tetap memutar kamera jika tidak ada benda di dekat pemain.

## Kunci jawaban untuk penguji
- Kata: L, C, O.
- Cerita: menanam, menyiram, tumbuh, berbunga.
- Sains: Kayu.
- Simbol: Matahari, Bulan, Planet, Bintang.
- Restorasi: Animal=Bab 1, Language=2, Story=3, Science=4, Ancient=5.
- Bonus: kunci emas di balik rak (Reading Room, pojok barat laut), peti di Mathematics Room.

## Hadiah
20 XP per halaman; saat selesai 500 XP, 250 koin, 1 bintang. Bonus peti 50 koin.
Progres disimpan di `user://misi4.cfg`. Hapus berkas itu untuk mengulang misi.

## File
Diubah: `main.gd` (2 baris bertanda "Misi 4").
Baru, di `misi4/`: perpustakaan.tscn, perpustakaan.gd, puzzle.gd, progres.gd, aset.gd,
gambar.gd, suara.gd, pintu_masuk.gd, aset/*.glb (dari paket asetmu), BACA_SAYA.md,
beserta berkas .uid dan .import buatan Godot.
