extends "res://scripts/inti/peta_wilayah.gd"

func _ready():
	nama_peta = "Innovation Island"
	batas = Rect2(-248, -215, 501, 432)
	warna_darat = Color("3e7463")
	super._ready()

func tambah_lokasi():
	tambah_bangunan_baru(true)
	for d in w.dunia.PUSAT:
		lokasi(d[2], Vector2(d[0], d[1]), Color(d[3]).lightened(.35), true, Vector2(24, 16))
	for i in w.dunia.jelajah.TEMPAT.size():
		var d: Array = w.dunia.jelajah.TEMPAT[i]
		var p := Vector2(d[0], d[1])
		var tapak := Vector2.ZERO
		match i:
			1:
				p.y -= 8
				tapak = Vector2(10, 8)
			2:
				var observatorium: Vector3 = w.dunia.observatorium.position
				p = Vector2(observatorium.x, observatorium.z)
				tapak = Vector2(18, 15)
			4:
				p.x += 8
				tapak = Vector2(5, 5)
			5, 6:
				p.y += 8
				if i == 6:
					tapak = Vector2(5, 5)
			9:
				p.y -= 9
				tapak = Vector2(17, 9)
			11:
				p.y += 7
				tapak = Vector2(20, 5)
		lokasi(d[2], p, Color("a6efd5"), true, tapak)
	for d in w.dunia.jelajah.lokasi_fasilitas:
		lokasi(d[0], d[1], Color(d[2]).lightened(.28), false, d[3])
	for x in [14, 26, 46]:
		lokasi("Rumah Kampung Hijau", Vector2(x, 20), Color("ffc6a8"), false, Vector2(9, 6))
	lokasi("Kampung Hijau", Vector2(27, 25), Color("ffc6a8"))
	lokasi("Plaza", Vector2(0, 13), KREM, true)
	lokasi("Taman Inovasi", Vector2(TAMAN.KOTA.x, TAMAN.KOTA.z), Color("9bdfa6"), true)
	lokasi("Danau Konservasi", Vector2(-54, 19), AIR)
	lokasi("Taman Warga", Vector2(-20, 9), Color("9bdfa6"), false, Vector2(11, 8))
	lokasi("Jembatan Konservasi", Vector2(-36, 19), KREM)
	lokasi("Jembatan Plaza", Vector2(0, 19), KREM)
	var dermaga: Array = w.dunia.jelajah.TEMPAT[10]
	for z in [-5, 5]:
		for x in [5, 9, 13]:
			lokasi("Gudang Dermaga Timur", Vector2(dermaga[0] + x, dermaga[1] + z), Color("edb88c"), false, Vector2(4, 4.5))

func gambar_wilayah():
	var j = w.dunia.jelajah
	for r in j.RUTE:
		for i in r.size() - 1:
			koridor(Vector2(r[i][0], r[i][1]), Vector2(r[i + 1][0], r[i + 1][1]), 27)
	for d in penanda_lokasi:
		bidang_bulat(d[1], 12 if d[3] else 8, warna_darat)
	bidang(Rect2(-68, -48, 136, 106), warna_darat)
	bidang(Rect2(-73, 55, 109, 41), warna_darat)
	bidang(Rect2(-36, -49, 72, 11), warna_darat)
	var taman := Vector2(TAMAN.KOTA.x, TAMAN.KOTA.z)
	bidang(Rect2(taman - Vector2(40, 27.5), Vector2(80, 55)), Color("507e7b"))
	bidang(Rect2(taman + Vector2(-37, -15), Vector2(52, 30)), Color("9d735e"))
	bidang(Rect2(taman + Vector2(-30, -10), Vector2(38, 20)), Color("507e7b"))
	for i in j.arus_teluk.titik.size() - 1:
		var a: Vector2 = j.arus_teluk.titik[i]
		var b: Vector2 = j.arus_teluk.titik[i + 1]
		koridor(a, b, 13)
	garis(Vector2(-240, -10), Vector2(-215, -10), AIR, 13.8)
	garis(Vector2(-54, 19), Vector2(1, 19), AIR, 6.1)
	var proyeksi_air := Transform2D(Vector2(skala, 0), Vector2(0, skala), tengah)
	lapisan_peta.draw_polyline(proyeksi_air * j.arus_teluk.titik, AIR, maxf(1, j.arus_teluk.LEBAR * 2 * skala), true)
	lapisan_peta.draw_circle(proyeksi(Vector2(-54, 19)), 9.4 * skala, AIR)
	lapisan_peta.draw_set_transform(proyeksi(Vector2(99, 115)), 0.0, Vector2(2, 1))
	lapisan_peta.draw_circle(Vector2.ZERO, 6.5 * skala, AIR, true, -1, true)
	lapisan_peta.draw_set_transform(Vector2.ZERO)
	for r in j.RUTE:
		var jalur := PackedVector2Array()
		for a in r:
			jalur.append(proyeksi(Vector2(a[0], a[1])))
		lapisan_peta.draw_polyline(jalur, Color("d9ba8d"), maxf(1, 3.5 * skala), true)
	ruas(j.UTAMA, Color("ffe0a9"), 4.3)

func gambar_tujuan():
	if w.dipulihkan:
		tanda(w.sasaran, w.penanda.modulate if w.tahap != 22 else Color("c7a5ff"), 5)
