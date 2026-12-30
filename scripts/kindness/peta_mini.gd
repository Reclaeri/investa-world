extends "res://scripts/inti/peta_wilayah.gd"

const LUMBUNG = preload("res://scripts/kindness/lumbung.gd")
const JALAN_TAMAN = [[130, -106, 130, -10], [127, -135, 127, -105]]
const SUNGAI_TELUSUR = [
	[8, .35, 56, .35], [56, .35, 68, 18], [68, 18, 64, 56], [64, 56, 36, 76],
	[36, 76, -30, 82], [-30, 82, -69, 78], [56, .35, 66, -22], [66, -22, 61, -53]
]

func _ready():
	nama_peta = "Kindness Village"
	batas = Rect2(-191, -179, 383, 367)
	warna_darat = Color("416849")
	super._ready()

func tambah_lokasi():
	tambah_bangunan_baru(false)
	lokasi("Balai Desa", Vector2(0, -20), Color("ffdc88"), true, Vector2(12, 8))
	lokasi("Rumah Bu Rina", Vector2(-24, -11), Color("ffb5a4"), false, Vector2(12, 10))
	lokasi("Panggung Festival", Vector2(-20, 17), Color("ffdc88"), true, Vector2(18, 13))
	lokasi("Jembatan Sungai", Vector2(23, -2), KREM, true)
	lokasi("Sawah & Ladang", Vector2(135, 31), Color("d8d976"), true)
	lokasi("Perkebunan Buah", Vector2(10, 144), Color("eda971"), true)
	lokasi("Peternakan", Vector2(-148, 0), Color("e8bd89"), true)
	lokasi("Taman Desa", Vector2(TAMAN.DESA.x, TAMAN.DESA.z), Color("9bdfa6"), true)
	lokasi("Bukit Pandang", Vector2(-78, -28), Color("9bdfa6"), true)
	lokasi("Penggilingan dan Kincir Air", Vector2(44, -10), Color("e8bd89"), false, Vector2(11, 8))
	lokasi("Saung Sungai", Vector2(38.8, 10.6), Color("e8bd89"), false, Vector2(6, 5))
	lokasi("Sumur Desa", Vector2(-9.5, -4), Color("a8d7e7"))
	lokasi("Lapak Desa", Vector2(14, 23), Color("eda971"), false, Vector2(6, 4))
	lokasi("Gerbang Lobi", Vector2(w.PINTU.x, w.PINTU.z), Color("c7a5ff"))
	for i in LUMBUNG.PUSAT.size():
		var p: Vector3 = LUMBUNG.PUSAT[i]
		lokasi(LUMBUNG.NAMA[i], Vector2(p.x, p.z), Color("f0a479"), false, Vector2(12, 9))
	for jenis in w.KANDANG:
		var d: Dictionary = w.KANDANG[jenis]
		lokasi("Kandang " + jenis, Vector2(d.pusat.x, d.pusat.z), Color("ebc89e"), false, Vector2(d.lebar, d.dalam))
	for p in w.rumah_peta:
		lokasi("Rumah Warga", p, Color("efcbb4"), false, Vector2(8, 7))

func gambar_wilayah():
	for j in w.JALAN + JALAN_TAMAN + SUNGAI_TELUSUR:
		koridor(Vector2(j[0], j[1]), Vector2(j[2], j[3]), 25)
	bidang(Rect2(-56, -48, 104, 125), warna_darat)
	bidang(Rect2(36, -69, 53, 118), warna_darat)
	bidang_bulat(Vector2(-78, -28), 22, warna_darat)
	bidang(Rect2(-42, 106, 120, 78), Color("6c864c"))
	bidang(Rect2(95, -8, 93, 85), Color("587e48"))
	bidang(Rect2(-188, -48, 82, 90), Color("796c4c"))
	var taman := Vector2(TAMAN.DESA.x, TAMAN.DESA.z)
	bidang(Rect2(taman - Vector2(40, 35), Vector2(80, 70)), Color("5c8655"))
	bidang(Rect2(taman + Vector2(0, -2), Vector2(32, 22)), Color("76a364"))
	bidang(Rect2(taman + Vector2(-30, -19), Vector2(10, 10)), Color("947451"))
	for x in [104, 124, 144, 164]:
		for z in [0, 16, 52, 68]:
			bidang(Rect2(x - 8.5, z - 6.5, 17, 13), Color("93a95f") if z < 30 else Color("a87c55"))
	ruas(SUNGAI_TELUSUR, AIR, 10)
	for s in SUNGAI_TELUSUR:
		bidang_bulat(Vector2(s[0], s[1]), 5, AIR)
		bidang_bulat(Vector2(s[2], s[3]), 5, AIR)
	ruas(w.JALAN + JALAN_TAMAN, Color("e3c58a"), 3.75)
	garis(Vector2(23.5, -14), Vector2(23.5, 11), KREM, 3.2)
	for t in w.TITIAN:
		var r: Array = w.SUNGAI_ALUR[t[0]]
		var a := Vector2(r[0], r[1])
		var b := Vector2(r[2], r[3])
		var p := a.lerp(b, t[1])
		var lintang := (b - a).normalized().orthogonal() * 7
		garis(p - lintang, p + lintang, KREM, 3.2)

func gambar_tujuan():
	for x in w.benda:
		var antar: bool = w.bawa.has(x)
		var p: Vector3 = x.tujuan.position if antar and is_instance_valid(x.tujuan) else x.node.position
		tanda(p, Color("74eba2") if antar else Color("ffe066"), 3.8)
	if w.portal.has(0):
		tanda(w.PINTU, Color("c7a5ff"), 4.5)
	elif not w.aktif and is_instance_valid(w.lurah):
		tanda(w.lurah.position, Color("ffe066"), 4.5)
