extends "res://scripts/inti/main.gd"

signal tahap_berubah(indeks:int)
const MISI=["Eco City Builder","Digital Detective","Power Up the Island"]
const BADGE=["Eco Builder","Digital Detective","Energy Engineer"]
# Tahap tersimpan tetap memakai nomor lama. Setiap lokasi punya satu instruksi.
const TARGET=[
	[-6,0,"Plaza • Temui Eco Engineer"],
	[0,0,"Pungut sampah di tepi sungai"],
	[-41,-11,"Pusat daur ulang • Pilah sampah"],
	[-31,-11,"Mesin timur • Olah sampah jadi kompos"],
	[-93,-104,"Kubah Benih • Ambil bibit untuk taman"],
	[-20,6,"Taman warga • Rakit bangku"],
	[-20,10,"Taman warga • Tanam dan siram"],
	[4,-26,"Depan lab • Temui Digital Guardian"],
	[0,-196,"Arsip Utara • Pulihkan gambar asli"],
	[18,-126,"Observatorium • Tanya peneliti"],
	[0,-36,"Lab • Periksa data di komputer"],
	[6,-36,"Lab • Susun bukti di meja timur"],
	[-12,-19,"Plaza — Kejar drone dan nyalakan layar fakta"],
	[32,2,"Plaza timur • Temui Engineer Volt"],
	[31,-11,"Pusat kontrol • Periksa gangguan"],
	[41,-11,"Gudang • Ambil kit panel surya"],
	[110,-89,"Kebun Surya • Servis panel utama"],
	[228,0,"Dermaga Timur • Ambil generator"],
	[159,-4,"Menara Angin • Pasang generator"],
	[0,196,"Baterai Pesisir • Sambungkan jaringan"],
	[0,196,"Baterai Pesisir • Bagi daya"],
	[0,134,"Mercusuar • Pandu kapal ke pantai"],
	[-12,25,"Pulau pulih! Kembali ke Main Plaza"]]
const AWAL=[0,7,13,22]
const PosMisi = preload("res://scripts/nature/pos_misi.gd")
const TITIK_POS = {
	12: [Vector2(-9,-24),Vector2(8,-23),Vector2(15,5),Vector2(10,12)],
	21: [Vector2(3,135),Vector2(-4,135),Vector2(-5,142),Vector2(5,145)]
}
const TUGAS_POS = {6:"Gali parit dari danau ke taman",12:"Panjat tiang dan nyalakan layar fakta",21:"Misi tambahan: hidupkan lampu pemandu"}
const BAGIAN_BANGKU = ["Kaki kiri", "Kaki kanan", "Dudukan", "Sandaran"]
const KerjaTaman = preload("res://scripts/nature/kerja_taman.gd")
var progres_menara: Dictionary = {}
var misi_lampu_jalan := false
var aksi_menara: Node3D
var drone_fakta := 0
var aksi_drone: Node3D
var tiang_fakta: Array[Node3D] = []
var pos_aktif := false
var pos_tuntas := 0
var pot_tuntas: Array = []
var pos_misi: Array[Node3D] = []
var perlengkapan_pos: Array[Node3D] = []
var troli_misi: Node3D
const STASIUN = [
	[Vector3(-36, 0, -1), "Bersihkan dan pilah", "Praktik daur ulang"],
	[Vector3(0, 0, -24), "Periksa bukti", "Praktik investigasi"],
	[Vector3(36, 0, -1), "Servis pembangkit", "Praktik energi"],
]
var pilah_tersimpan:=0
var progres_bengkel:Dictionary={}
var progres_meja: Dictionary = {}
var sudut_jaringan: Array = []
var progres_daya: Dictionary = {}
var papan_bukti_tersimpan := 0
var teluk_bersih=false
var tangkapan_teluk := 0
var petunjuk_aksi:="Interaksi"
var misi_aktif:int:
	get:return 0 if tahap<7 else (1 if tahap<13 else 2)
func tujuan_dunia(x,z):
	return dunia.jelajah.titik(x,z)+Vector3.UP*.05

const SAMPAH=[[-12,6],[-25,12],[-31,14.1],[-40,24],[-46,28],[-27,29],[-15.2,14.1],[-7,9]]
const CERITA={
	0:"Eco Engineer\nSampah dari taman terbawa ke sungai. Mulai di Teluk Bakau sebelah barat. Jaring botol yang hanyut, lalu bersihkan sungai dan pulihkan taman.",
	7:"Digital Guardian\nPesan berantai menyebut festival di dermaga tanggal 9 Mei. Pulihkan poster asli di Arsip Utara. Bawa hasilnya ke peneliti di Observatorium.",
	9:"Peneliti\nPada 3 Mei aku memotret poster asli. Pesan tanggal 5 Mei memakai foto lama dermaga. Periksa tanggal di foto itu!",
	13:"Engineer Volt\nGenerator terhenti dan panel tertutup debu. Kita perlu memulihkan pembangkit dan membagi energi secara adil.",
	14:"Ruang kontrol • mode darurat\nSurya 0 • Turbin 0 • Baterai 2\nDaur ulang, lab, rumah dan lampu taman terputus. Periksa panel lalu turbin."}
var jam=preload("res://scripts/kindness/waktu_desa.gd").new()
var dunia=preload("res://scripts/nature/dunia_nature.gd").new()
var tahap:=0
var ambil: Array=[]
const LATIHAN={6:Vector3(-20,0,10),11:Vector3(15,0,7),16:Vector3(110,10,-89)}
var foto_bukti:=false
var foto_observatorium := PackedByteArray()
var foto_perbedaan: Array = []
var gambar_perbedaan: Dictionary = {}
var bukti_komputer: Array = []
var catatan_komputer := ""
var petunjuk_observatorium := false
var kemiringan:=.34
var kunjungan:Array=[]
var catatan:Label
var muatan:=0
var sampah={}
var sasaran:=Vector3.ZERO
var indeks:=-1
var penanda
var tugas
var barang
var grafik
var berkas: String
var kapasitas:int
var jumlah:int
static var sesi:Dictionary={}
static var terkredit:Dictionary={}
var dipulihkan:=false
var dekat_orang:=-1
var waktu_air:=0.0

func gerak_medan(arah: Vector3, delta: float) -> Vector3:
	var p := Vector2(pemain.position.x, pemain.position.z)
	var aliran: Vector3 = dunia.jelajah.arus_teluk.batas_air(p)
	var muka_air: float = dunia.jelajah.arus_teluk.TINGGI_AIR
	var masuk := aliran.x < .70 and pemain.position.y < muka_air+.13
	badan.di_air = masuk
	if not masuk:
		waktu_air = 0.0
		badan.position.y = move_toward(badan.position.y, 0.0, delta * 3.0)
		return super.gerak_medan(arah, delta)
	waktu_air += delta
	badan.position.y = move_toward(badan.position.y, -.20 + sin(waktu_air * 5.0) * .05, delta * 3.0)
	if terkunci or duduk:
		return Vector3.ZERO
	var hilir := Vector3(aliran.y,0,aliran.z)
	return arah * 4.0 + hilir * 1.6

func bangun_dunia():
	add_child(dunia)
	dunia.bangun(self)

func _ready():
	super._ready()
	pemain.position=Vector3(0,.3,14)
	add_child(jam)
	for stasiun in STASIUN:
		dunia.tanda(stasiun[0] + Vector3.UP * 2.8, stasiun[2], 34)
	grafik=preload("res://scripts/inti/grafik.gd").new()
	add_child(grafik)
	penanda=dunia.tanda(Vector3.ZERO,"▼",72)
	penanda.modulate=Color("ffcf33")
	penanda.no_depth_test=true
	penanda.visibility_range_end=0
	penanda.visible=false
	tugas=tulisan(ui,"",19)
	tugas.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	tugas.offset_left=-415
	tugas.offset_right=-14
	tugas.offset_top=112
	var kotak_tugas=StyleBoxFlat.new()
	kotak_tugas.bg_color=Color("143846ef")
	kotak_tugas.border_color=Color("8bcfc4")
	kotak_tugas.set_border_width_all(2)
	kotak_tugas.shadow_color=Color("0a202b88")
	kotak_tugas.shadow_size=7
	kotak_tugas.shadow_offset=Vector2(0,4)
	kotak_tugas.set_corner_radius_all(16)
	kotak_tugas.set_content_margin_all(14)
	tugas.add_theme_stylebox_override("normal",kotak_tugas)
	tugas.add_theme_font_size_override("font_size",18)
	tugas.add_theme_constant_override("outline_size",1)
	tugas.add_theme_color_override("font_color",Color("fff2cf"))
	tugas.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tugas.hide() # Rincian misi tersedia lewat tombol Quest.
	var peta=preload("res://scripts/nature/peta_mini.gd").new()
	catatan=tulisan(ui,"",17)
	catatan.position=Vector2(18,430)
	peta.w=self
	ui.add_child(peta)
	peta_control=peta
	barang=Node3D.new()
	badan.add_child(barang)
	barang.position=Vector3(0,.83,-.7)
	var keranjang_model=preload("res://scripts/nature/aset_misi.gd").buat(barang,"Investakidz_Waste_Collection/01_Collection_Basket.glb",Vector3(0,-.25,0),1.25)
	if keranjang_model==null:
		dunia.b(Vector3.ZERO,Vector3(.94,.52,.64),"bd7337",false,barang)
	var duduk_taman = preload("res://scripts/inti/duduk.gd").new()
	add_child(duduk_taman)
	bangun_troli()
	if sudah_pilih:muat()
	var poles = preload("res://scripts/inti/poles.gd").new()
	poles.w = self
	add_child(poles)
	var taman_baru = preload("res://scripts/inti/taman_baru.gd").new()
	taman_baru.w = self
	add_child(taman_baru)
	var bangunan_tambahan = preload("res://scripts/inti/bangunan_baru.gd").new()
	bangunan_tambahan.w = self
	add_child(bangunan_tambahan)
	var pemandu = preload("res://scripts/nature/pemandu_misi.gd").new()
	pemandu.w = self
	add_child(pemandu)

func bangun_troli():
	var aset = preload("res://scripts/nature/aset_misi.gd")
	troli_misi = Node3D.new()
	add_child(troli_misi)
	aset.buat(troli_misi,"Investakidz_Waste_Collection/02_Recycling_Trolley.glb",Vector3.ZERO,1.05)
	aset.buat(troli_misi,"Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Generator/01_Virtual_Generator_Assembly.glb",Vector3(0,.53,-.1),.85)
	troli_misi.hide()

func bangku_terpasang() -> int:
	return clampi(int(progres_bengkel.get(5, 0)), 0, 3) if tahap == 5 else (4 if tahap > 5 else 0)

func daftar_quest() -> Array:
	var hasil = []
	for i in MISI.size():
		var urutan = []
		for j in range(AWAL[i], AWAL[i + 1]):
			var deskripsi: String = TARGET[j][2]
			if TUGAS_POS.has(j):
				deskripsi += " • " + TUGAS_POS[j]
			urutan.append(deskripsi)
		var status = "Selesai" if tahap >= AWAL[i + 1] else "Sedang berjalan" if tahap >= AWAL[i] else "Belum dimulai"
		var sekarang = urutan.size() if status == "Selesai" else tahap - AWAL[i] if status == "Sedang berjalan" else 0
		hasil.append({"judul": "Misi %d: %s" % [13 + i, MISI[i]], "status": status, "langkah": urutan, "sekarang": sekarang})
	return hasil

func teks_objektif_aktif(daftar: Array) -> String:
	var dasar := super.teks_objektif_aktif(daftar)
	if dasar.is_empty() or not is_instance_valid(tugas): return dasar
	var baris: PackedStringArray = str(tugas.text).split("\n")
	return baris[1] if baris.size() > 1 and not baris[1].is_empty() else dasar

func tujuan_quest() -> Vector3:
	return sasaran if dipulihkan else Vector3.INF

func posisi_interaksi() -> Vector3:
	var area = area_npc()
	if area == 2 and dekat_orang >= 0:
		return dunia.warga[dekat_orang][0].global_position
	if area == 3:
		var id = latihan_dekat()
		return tujuan_dunia(110, -89) if id == 16 else LATIHAN.get(id, Vector3.INF)
	if area == 4:
		return STASIUN[stasiun_dekat()][0]
	return sasaran if area == 1 else Vector3.INF

func teks_interaksi() -> String:
	if tahap == 18 and is_instance_valid(aksi_menara) and area_npc() == 1:
		return ("E   " if not DisplayServer.is_touchscreen_available() else "") + aksi_menara.teks_aksi()
	if tahap == 12 and area_npc() == 1:
		var aksi := "Mulai pengejaran" if not pos_aktif else "Panjat / nyalakan layar"
		if pos_aktif and pos_tuntas < tiang_fakta.size() and not DisplayServer.is_touchscreen_available():
			return "E   Nyalakan layar" if tiang_fakta[pos_tuntas].di_atas() else "W   Tahan untuk memanjat tangga"
		return aksi if DisplayServer.is_touchscreen_available() else "E   " + aksi
	if tahap == 9 and area_npc() == 1:
		var aksi := "Masuk Observatorium"
		if di_observatorium():
			aksi = "Gunakan teleskop" if petunjuk_observatorium else "Bicara dengan peneliti"
		return aksi if DisplayServer.is_touchscreen_available() else "E   " + aksi
	if DisplayServer.is_touchscreen_available():
		return "Sentuh untuk interaksi"
	return "E   Tekan E untuk interaksi"

func muat():
	dipulihkan=true
	berkas="user://nature_%d.cfg"%jenjang
	kapasitas=[4,3,3][jenjang]
	jumlah=4+2*jenjang
	var cfg=ConfigFile.new()
	if sesi.has(jenjang):cfg=sesi[jenjang]
	if sesi.has(jenjang) or cfg.load(berkas)==OK:
		tahap=clampi(cfg.get_value("misi","tahap",0),0,TARGET.size()-1)
		ambil=cfg.get_value("misi","ambil",[])
		pilah_tersimpan=cfg.get_value("misi","pilah_3d",0)
		progres_bengkel=cfg.get_value("misi","bengkel_3d",{})
		var data_menara = cfg.get_value("misi","menara_3d",{})
		progres_menara = data_menara if data_menara is Dictionary else {}
		if progres_menara.is_empty():
			var lama := clampi(int(progres_bengkel.get(18,0)),0,4)
			var dipasang: Array[int] = []
			if jenjang == 0: dipasang.append(2)
			if lama >= 2 and 2 not in dipasang: dipasang.append(2)
			if lama >= 3: dipasang.append(1)
			progres_menara = {"terpasang":dipasang,"berhasil":lama >= 4}

		progres_meja = cfg.get_value("misi", "meja_3d", {})
		pot_tuntas = cfg.get_value("misi", "pot_tanam", [])
		sudut_jaringan = cfg.get_value("misi", "jaringan_3d", [])
		progres_daya = cfg.get_value("misi", "daya_3d", {})
		papan_bukti_tersimpan = cfg.get_value("misi", "papan_bukti_3d", 0)
		teluk_bersih=cfg.get_value("misi","teluk",tahap>1 or not cfg.get_value("misi","ambil",[]).is_empty())
		tangkapan_teluk = clampi(cfg.get_value("misi", "tangkapan_teluk", 0), 0, 3 + jenjang)
		foto_bukti=cfg.get_value("misi","foto",false)
		drone_fakta = clampi(int(cfg.get_value("misi", "drone_fakta", 0)), 0, 2 + jenjang)
		foto_observatorium = cfg.get_value("misi", "foto_observatorium", PackedByteArray())
		foto_perbedaan = cfg.get_value("misi", "foto_perbedaan", [])
		gambar_perbedaan = cfg.get_value("misi", "gambar_perbedaan", {})
		bukti_komputer = cfg.get_value("misi", "bukti_komputer", [])
		catatan_komputer = cfg.get_value("misi", "catatan_komputer", "")
		kemiringan=cfg.get_value("misi","kemiringan",.34)
		kunjungan=cfg.get_value("jelajah","lokasi",[])
		muatan=cfg.get_value("misi","muatan",0)
		pos_aktif = TUGAS_POS.has(tahap) and cfg.get_value("misi", "pos_aktif", false)
		pos_tuntas = clampi(cfg.get_value("misi", "pos_tuntas", 0), 0, total_pos()) if pos_aktif else 0
	perbarui()
	if perlu_intro_peta() and tahap == 0 and ambil.is_empty() and not teluk_bersih and tangkapan_teluk == 0:
		var intro = preload("res://scripts/nature/intro_pulau.gd").new()
		intro.name = "IntroPulau"
		add_child.call_deferred(intro)
	if pos_aktif and pos_tuntas == total_pos():
		terkunci = true
		selesaikan_pos.call_deferred()

func simpan() -> bool:
	var cfg=ConfigFile.new()
	cfg.set_value("misi","tahap",tahap)
	cfg.set_value("misi","foto",foto_bukti)
	cfg.set_value("misi", "drone_fakta", drone_fakta)
	cfg.set_value("misi", "foto_observatorium", foto_observatorium)
	cfg.set_value("misi", "foto_perbedaan", foto_perbedaan.duplicate())
	cfg.set_value("misi", "gambar_perbedaan", gambar_perbedaan.duplicate())
	cfg.set_value("misi", "bukti_komputer", bukti_komputer)
	cfg.set_value("misi", "catatan_komputer", catatan_komputer)
	cfg.set_value("misi","teluk",teluk_bersih)
	cfg.set_value("misi", "tangkapan_teluk", tangkapan_teluk)
	cfg.set_value("misi","pilah_3d",pilah_tersimpan)
	cfg.set_value("misi","bengkel_3d",progres_bengkel.duplicate())
	cfg.set_value("misi","menara_3d",progres_menara.duplicate(true))
	cfg.set_value("misi", "meja_3d", progres_meja.duplicate(true))
	cfg.set_value("misi", "pot_tanam", pot_tuntas.duplicate())
	cfg.set_value("misi", "jaringan_3d", sudut_jaringan.duplicate())
	cfg.set_value("misi", "daya_3d", progres_daya.duplicate(true))
	cfg.set_value("misi", "papan_bukti_3d", papan_bukti_tersimpan)
	cfg.set_value("misi","kemiringan",kemiringan)
	cfg.set_value("misi","ambil",ambil.duplicate())
	cfg.set_value("misi","muatan",muatan)
	cfg.set_value("misi", "pos_aktif", pos_aktif)
	cfg.set_value("misi", "pos_tuntas", pos_tuntas)
	cfg.set_value("jelajah","lokasi",kunjungan.duplicate())
	sesi[jenjang]=cfg
	var hasil := cfg.save(berkas)
	if hasil != OK:push_warning("Progres Nature hanya tersimpan selama sesi ini")
	return hasil == OK

func perbarui():
	for n in sampah.values():n.queue_free()
	sampah.clear()
	for i in 3:
		var nampak=i==misi_aktif and tahap<22
		dunia.warga[i][0].visible=nampak
		dunia.warga[i][1].visible=nampak
	for label in dunia.meter:label.visible=tahap>=13
	for label in dunia.berita:label.visible=tahap>=7
	if tahap==1 and teluk_bersih:
		for i in jumlah:
			if i in ambil:continue
			var n=Node3D.new()
			add_child(n)
			n.position=Vector3(SAMPAH[i][0],.3,SAMPAH[i][1])
			n.scale=Vector3.ONE*(1.45 if jenjang==0 else 1.0)
			var jenis=i%(jenjang+2)
			var model_sampah=preload("res://scripts/nature/aset_misi.gd").sampah(n,jenis,2.0,int(i/(jenjang+2)))
			if model_sampah == null:
				dunia.b(Vector3.ZERO,Vector3(.5,.25,.35),"e6bb65",false,n)
			sampah[i]=n
	if tahap==7 and not dunia.kebun.visible:
		dunia.kebun.scale=Vector3.ONE*.01
		dunia.kebun.position=Vector3(-20,0,10)*.99
		var tumbuh=create_tween().set_parallel()
		tumbuh.tween_property(dunia.kebun,"scale",Vector3.ONE,1.4)
		tumbuh.tween_property(dunia.kebun,"position",Vector3.ZERO,1.4)
	dunia.kebun.visible=tahap>=7 or (tahap == 6 and pos_aktif)
	dunia.taman_pot.visible = tahap >= 5
	for i in dunia.pot_taman.size():
		dunia.pot_taman[i].pulihkan(tahap >= 7 or (tahap == 6 and pos_aktif) or i in pot_tuntas)
	if tahap>=7:dunia.warga[5][2]=Vector3(-20,0,7.4)
	dunia.stan_festival.visible = tahap >= 13
	if tahap >= 13:
		dunia.warga[4][2] = Vector3(-30,0,14.6)
		dunia.warga[6][2] = Vector3(-25,0,15.2)
		dunia.warga[8][2] = Vector3(-22,0,14.8)
	if tahap>=21:
		dunia.pantau_daya([2,3,2,1],[2,3,2,1],5 if jenjang==2 else 0)
	if tahap>=22:
		for p in [Vector3(-36,4,-11),Vector3(0,4,-36),Vector3(26,4,24),Vector3(-19,4,8)]:jam.lampu(p,12.0)
		dunia.kapal_sandar()
	dunia.fasilitas.visible=tahap>=6
	dunia.rakit_bangku(bangku_terpasang())
	dunia.irigasi.visible = tahap > 6 or (tahap == 6 and pos_aktif)
	var galian := 1.0 if tahap > 6 else (float(pos_tuntas) / total_pos() if tahap == 6 and pos_aktif else 0.0)
	dunia.irigasi.buka_galian(galian)
	dunia.irigasi.alirkan(1.0 if tahap > 6 else 0.0)
	dunia.keluaran.position=tujuan_dunia(-95,-104)-Vector3(-31,0,-11)+Vector3(0,0,2)
	for l in dunia.berita:
		if tahap>=13:l.text="Festival Hijau\n12 Mei • Taman Warga"
	for m in dunia.surya:
		if tahap>=17:
			m.rotation.x=kemiringan
			m.material_override.albedo_color=Color("2748a5")
	for l in dunia.lamp:
		l.material_override.emission_enabled=tahap>=22
		l.material_override.emission=Color("ffdb62")
	if tahap==22:
		selesai[4]=true
		if not portal.has(0): gerbang(Vector3(-12,0,25),0,"Main Plaza")
		for tombol_ui in ui.find_children("*", "Button", true, false):
			if tombol_ui.text == "Kembali ke Lobby": tombol_ui.show()
	barang.visible=tahap in [1,3,5,6,16]
	if is_instance_valid(troli_misi):
		troli_misi.visible = false
		if troli_misi.visible:
			barang.hide()
	for c in barang.get_children():
		if c.name.begins_with("Isi"):c.queue_free()
	for i in muatan:
		var objek=dunia.bulat(Vector3((i%2-.5)*.42,.31,floori(i/2.0)*.28-.14),Vector3.ONE*.34,["96ce57","8de6fa","ffdf82","aaaaaa"][i],barang)
		objek.name="Isi"+str(i)
	badan.pegang=barang.visible
	perbarui_pos()
	tahap_berubah.emit(tahap)
	perbarui_fakta.call_deferred()
	perbarui_menara.call_deferred()
	dunia.perbarui_peralatan_energi.call_deferred()

func perbarui_menara():
	dunia.jelajah.menara_menyala = tahap >= 19 or bool(progres_menara.get("berhasil",false))
	if tahap < 18:
		return
	aksi_menara = dunia.pastikan_menara()
	if not aksi_menara.selesai.is_connected(menara_selesai):
		aksi_menara.selesai.connect(menara_selesai)
	aksi_menara.siapkan()
	if tahap == 18 and bool(progres_menara.get("berhasil",false)):
		menara_selesai.call_deferred(true)

func menara_selesai(berhasil: bool):
	if not berhasil or tahap != 18:
		return
	progres_bengkel[18] = 4
	terkunci = false
	lanjut()

func perbarui_fakta():
	if is_instance_valid(aksi_drone):
		aksi_drone.queue_free()
	aksi_drone = null
	for tiang in tiang_fakta:
		tiang.queue_free()
	tiang_fakta.clear()
	if tahap < 12:
		return
	if tahap == 12 and not pos_aktif:
		if drone_fakta >= 2 + jenjang:
			drone_selesai(true)
			return
		aksi_drone = preload("res://scripts/nature/kejar_drone_3d.gd").new()
		add_child(aksi_drone)
		aksi_drone.mulai(self)
		aksi_drone.selesai.connect(drone_selesai)
		return
	for i in total_pos():
		var titik: Vector2 = TITIK_POS[12][i]
		var tiang = preload("res://scripts/nature/tiang_pengumuman_3d.gd").new()
		add_child(tiang)
		tiang.position = tujuan_dunia(titik.x, titik.y)
		tiang.mulai(self, i, tahap > 12 or i < pos_tuntas, tahap == 12 and i == pos_tuntas)
		tiang.selesai.connect(layar_fakta_selesai.bind(i))
		tiang_fakta.append(tiang)

func drone_selesai(berhasil: bool):
	if not berhasil or tahap != 12 or pos_aktif:
		return
	pos_aktif = true
	pos_tuntas = 0
	simpan()
	perbarui()

func layar_fakta_selesai(berhasil: bool, nomor: int):
	if not berhasil or tahap != 12 or not pos_aktif or nomor != pos_tuntas:
		return
	pos_tuntas += 1
	simpan()
	if pos_tuntas >= total_pos():
		selesaikan_pos()
	else:
		perbarui()

func total_pos() -> int:
	return 2 + jenjang

func perbarui_pos():
	for pos in perlengkapan_pos:
		pos.queue_free()
	perlengkapan_pos.clear()
	pos_misi.clear()
	for fase in TITIK_POS:
		if fase == 12:
			continue
		var berjalan: bool = tahap == fase and pos_aktif
		if fase >= tahap and not berjalan:
			continue
		for i in total_pos():
			var titik: Vector2 = TITIK_POS[fase][i]
			var pos = PosMisi.new()
			add_child(pos)
			pos.position = tujuan_dunia(titik.x, titik.y)
			pos.bangun(dunia, fase, i, not berjalan or i < pos_tuntas, berjalan and i == pos_tuntas)
			perlengkapan_pos.append(pos)
			if berjalan:
				pos_misi.append(pos)

func mulai_pos():
	pos_aktif = true
	pos_tuntas = 0
	perbarui()
	arahkan()
	simpan()
	terkunci = false

func kerjakan_pos():
	terkunci = true
	ui.hide()
	grafik.hide()
	var berhasil: bool
	if tahap == 6:
		var game = KerjaTaman.new()
		add_child(game)
		var titik: Vector3 = dunia.irigasi.titik_gali(pos_tuntas, total_pos())
		game.mulai(self, titik + Vector3(0,0,1.25), "Gali parit   %d/%d" % [pos_tuntas + 1, total_pos()], true,
			func(fraksi: float): dunia.irigasi.buka_galian((pos_tuntas + fraksi) / total_pos()))
		berhasil = await game.selesai
		game.queue_free()
	elif tahap == 21:
		# Pemain tetap bebas berlari, jadi layar permainan tidak disembunyikan.
		ui.show()
		grafik.show()
		misi_lampu_jalan = true
		var game = preload("res://scripts/nature/misi_lampu.gd").new()
		add_child(game)
		game.mulai(self, pos_misi[pos_tuntas])
		berhasil = await game.selesai
		game.queue_free()
		misi_lampu_jalan = false
	else:
		var pos = pos_misi[pos_tuntas]
		pos.mulai(self, tahap, pos_tuntas, total_pos())
		berhasil = await pos.hasil
	ui.show()
	grafik.show()
	if not berhasil:
		terkunci = false
		return
	bunyi([659, 880])
	pos_tuntas += 1
	if pos_tuntas == total_pos():
		simpan()
		await selesaikan_pos()
	else:
		perbarui_pos()
		arahkan()
		simpan()
		terkunci = false

func selesaikan_pos():
	if tahap == 6:
		var aliran := create_tween()
		aliran.tween_method(dunia.irigasi.alirkan, 0.0, 1.0, 2.15)
		await sorot_singkat(Vector3(-52,9,8), Vector3(-37,8,6), Vector3(-34,0,12.25))
	elif tahap == 21:
		perbarui_pos()
		await sorot()
	pos_aktif = false
	pos_tuntas = 0
	lanjut()

func lanjut():
	tahap+=1
	perbarui()
	simpan()
	bunyi([523,659,784])
	if tahap in [7,13,22]:
		var id=[7,13,22].find(tahap)
		terkredit[jenjang]=id+1
		xp+=100
		koin+=50
		bintang+=1
		simpan_progres()
		if tahap == 7:
			await sorot_singkat(Vector3(-32,8,17),Vector3(-26,5,14),Vector3(-20,1,8))
		elif tahap == 13:
			await sorot_singkat(Vector3(-38,8,21),Vector3(-32,5,19),Vector3(-26,1.6,12.6))
		confetti(pemain.position+Vector3.UP)
		if tahap == 13:
			terkunci = false
			return
		buka_panel(["Taman sudah hijau!","Digital Guardian menyetujui pengumuman.","Engineer Volt • Semua fasilitas menyala!"][id]+"\nLencana "+BADGE[id]+"\n+100 XP    +50 koin    +1 bintang")
		tombol(panel,"Lanjut ke "+MISI[id+1] if id<2 else "Selesai",tutup_panel)
	else:terkunci=false

func penuh():return muatan>=kapasitas or ambil.size()==jumlah
func arahkan():
	var d=TARGET[tahap]
	sasaran=tujuan_dunia(d[0],d[1])
	var teks=d[2]
	if tahap == 9:
		var ruang = dunia.observatorium
		if not di_observatorium():
			sasaran = ruang.to_global(ruang.LUAR)
			teks = "Masuk lewat pintu depan Observatorium"
		elif not petunjuk_observatorium:
			sasaran = ruang.to_global(ruang.PENELITI)
			teks = "Dengarkan petunjuk peneliti di dalam ruangan"
		else:
			sasaran = ruang.to_global(ruang.TELESKOP)
			teks = "Gunakan teleskop dekat jendela selatan"
	if tahap == 6 and not pos_aktif:
		var pot_id := cari_pot(false)
		if pot_id >= 0:
			sasaran = dunia.pot_taman[pot_id].global_position
			teks = "Dekati pot %s dan tekan E. Pot selesai %d/%d." % [dunia.pot_taman[pot_id].nama_tanaman(), pot_tuntas.size(), dunia.pot_taman.size()]
	if tahap == 5:
		sasaran = tujuan_dunia(-24, 7.15)
		teks = "Tahan E untuk pasang %s • Bagian %d/4" % [BAGIAN_BANGKU[bangku_terpasang()].to_lower(), bangku_terpasang() + 1]
	if tahap == 4:
		teks = "Kubah Benih • Pilih bibit dengan kemasan yang masih utuh"
	if tahap==11 and not foto_bukti:
		sasaran=LATIHAN[11]
		teks="Potret bukti di papan pengumuman timur plaza"
	elif tahap==11:
		teks="Bawa foto ke lab dan hubungkan bukti"

	if tahap==1 and not teluk_bersih:
		sasaran=tujuan_dunia(-227,-2)
		teks="Teluk Bakau • Jaring botol dari titian"
	elif tahap==1:
		if penuh():
			sasaran=Vector3(-41,0,-11)
			teks="Kosongkan keranjang di konveyor"
		else:
			var dekat=INF
			for i in sampah:
				var jarak=pemain.position.distance_to(sampah[i].position)
				if jarak<dekat:
					indeks=i
					dekat=jarak
					sasaran=sampah[i].position
		teks+="\nSampah %d/%d  •  Keranjang %d/%d"%[ambil.size(),jumlah,muatan,kapasitas]
	if tahap == 6 and pos_aktif and pos_tuntas < total_pos():
		sasaran = dunia.irigasi.titik_gali(pos_tuntas, total_pos())
		teks = "Tahan E untuk menggali • Bagian %d/%d" % [pos_tuntas + 1, total_pos()]
	elif pos_aktif and pos_tuntas < pos_misi.size():
		sasaran = pos_misi[pos_tuntas].position
		teks = "%s • Pos %d/%d" % [TUGAS_POS[tahap], pos_tuntas + 1, total_pos()]
	if tahap == 12:
		if pos_aktif and pos_tuntas < tiang_fakta.size():
			sasaran = tiang_fakta[pos_tuntas].target()
			teks = "Naiki tangga lalu nyalakan layar fakta." if DisplayServer.is_touchscreen_available() else "W  Panjat tangga, lalu E untuk menyalakan layar."
		elif is_instance_valid(aksi_drone):
			sasaran = aksi_drone.target()
			teks = "Ketuk drone untuk membidik." if DisplayServer.is_touchscreen_available() else "Klik kiri  Bidik drone dengan sinar fakta."
	if tahap == 18 and is_instance_valid(aksi_menara):
		sasaran = aksi_menara.target()
		teks = aksi_menara.teks_aksi()
	penanda.visible = pos_aktif or tahap in [9, 12, 18]
	var tinggi_penanda := 2.35 if tahap == 9 else 3.6
	penanda.position=sasaran+Vector3.UP*(tinggi_penanda+.24*sin(t*3))
	var id=misi_aktif
	penanda.modulate=Color("ffcf33")
	var jarak_tujuan=roundi(pemain.position.distance_to(sasaran))
	var judul="Misi %d • %s"%[13+id,MISI[id]]
	var urut="Langkah %d dari %d"%[tahap-AWAL[id]+1,AWAL[id+1]-AWAL[id]]
	if tahap==22:
		judul="Semua misi selesai"
		urut="Portal pulang"
	tugas.text=judul+"\n"+teks+"\n"+urut+"   •   %d m"%jarak_tujuan
	petunjuk_aksi="Bicara" if tahap in [0,7,9,13] else "Mulai"
	if tahap==1 and not teluk_bersih:petunjuk_aksi="Jaring botol"
	if tahap==1 and teluk_bersih:petunjuk_aksi="Kosongkan" if penuh() else "Pungut"
	if tahap in [4,15,17]:petunjuk_aksi="Ambil"
	dekat_orang=-1
	for i in dunia.warga.size():
		if dunia.warga[i][0].visible and pemain.position.distance_to(dunia.warga[i][0].position)<2.5:dekat_orang=i

func latihan_dekat():
	for id in LATIHAN:
		if tahap==22 and pemain.position.distance_to(tujuan_dunia(110,-89) if id==16 else LATIHAN[id])<2.6:return id
	return 0

func stasiun_dekat() -> int:
	for i in STASIUN.size():
		if pemain.position.distance_to(STASIUN[i][0]) < 2.6:
			return i
	return -1

func area_npc():
	if not dipulihkan:return 0
	if tahap<22 and pemain.position.distance_to(sasaran)<2.6:return 1
	if latihan_dekat():return 3
	if stasiun_dekat() >= 0:return 4
	return 2 if dekat_orang>=0 else 0

func _physics_process(delta):
	if not dipulihkan and sudah_pilih:muat()
	if dipulihkan and not terkunci:arahkan()
	super._physics_process(delta)
	if not dipulihkan:return
	if is_instance_valid(kotak_objektif):
		catatan.position.y = maxf(430.0, kotak_objektif.position.y + kotak_objektif.size.y + 10.0) if kotak_objektif.visible else 340.0
	var di_dalam := di_observatorium()
	if di_dalam != not dunia.observatorium.atap.visible:
		dunia.observatorium.atap.visible = not di_dalam
		var lengan := pivot.get_child(0) as SpringArm3D
		lengan.spring_length = 3.1 if di_dalam else jarak_kamera
	if troli_misi.visible:
		var belakang := Vector3(0,0,1.25).rotated(Vector3.UP,badan.rotation.y)
		var tujuan := pemain.position + belakang
		tujuan.y = dunia.jelajah.tinggi(Vector2(tujuan.x,tujuan.z))
		troli_misi.position = troli_misi.position.lerp(tujuan, minf(1.0,delta * 11.0))
		if troli_misi.position.distance_to(tujuan) > 3.0:
			troli_misi.position = tujuan
		troli_misi.rotation.y = badan.rotation.y
	info.text="%s   XP %d   Koin %d   Bintang %d"%[JENJANG[jenjang],xp,koin,bintang]

	var p=pemain.position
	var q=Vector2(p.x,p.z)
	var pulau=dunia.jelajah
	var tepi=pulau.pesisir(q)
	if tepi>1.0:
		q/=pow(tepi,.25)
		pemain.position.x=q.x
		pemain.position.z=q.y
	var petunjuk_lokasi=""
	catatan.text="Jelajah   %d / %d"%[kunjungan.size(),pulau.TEMPAT.size()]
	if not terkunci:
		for i in pulau.TEMPAT.size():
			var lokasi_baru=pulau.TEMPAT[i]
			if q.distance_to(Vector2(lokasi_baru[0],lokasi_baru[1]))<10:
				if i not in kunjungan:
					kunjungan.append(i)
					bunyi([740,988])
					simpan()
				petunjuk_lokasi=lokasi_baru[3]
				catatan.text+="\n"+lokasi_baru[2]
				break
	petunjuk.text="" if terkunci or area_npc() else "Shift sprint   •   M untuk peta   •   Ikuti panah ke tujuan"
	if petunjuk_lokasi!="" and area_npc()==0:petunjuk.text=petunjuk_lokasi
func buka_misi():
	if terkunci or misi_lampu_jalan or not area_npc():return
	if tahap == 18 and area_npc() == 1 and is_instance_valid(aksi_menara):
		aksi_menara.interaksi()
		return
	if tahap == 12 and area_npc() == 1:
		if pos_aktif and pos_tuntas < tiang_fakta.size():
			tiang_fakta[pos_tuntas].interaksi()
		elif is_instance_valid(aksi_drone):
			aksi_drone.mulai_kejar()
		return
	if pos_aktif and pos_tuntas < total_pos() and area_npc() == 1:
		await kerjakan_pos()
		return
	if tahap == 5 and area_npc() == 1:
		terkunci = true
		await rakit_bangku_taman()
		return
	if area_npc()==4:
		await buka_stasiun(STASIUN[stasiun_dekat()][1])
		return
	if area_npc()==3:
		terkunci=true
		await kerja_lapangan(latihan_dekat())
		return
	if area_npc()==2:
		buka_panel(dunia.warga[dekat_orang][1].text+"\n"+["Ikuti penanda kuning di peta untuk tugas berikutnya.","Cek sumber dan tanggal sebelum menyebarkan berita.","Simpan energi matahari untuk malam hari."][dekat_orang%3])
		tombol(panel,"Tutup",tutup_panel)
		return
	if tahap in [4, 8]:
		terkunci = true
		await meja_misi()
		return
	if tahap == 9:
		await misi_observatorium()
		return
	if tahap == 14:
		terkunci = true
		await pemeriksaan_optik()
		return
	if tahap in [19,20]:
		terkunci = true
		await kelola_jaringan()
		return
	if (tahap==1 and not teluk_bersih) or tahap == 21:
		terkunci=true
		await ekspedisi()
		return
	if CERITA.has(tahap):
		if tahap == 0:
			await sorot_singkat(Vector3(-245,12,5),Vector3(-232,7,-1),Vector3(-230,0,-10))
		elif tahap == 13:
			await sorot_singkat(Vector3(50,10,36),Vector3(37,6,30),Vector3(26,1.5,23))
		buka_panel(CERITA[tahap])
		tombol(panel,"Terima misi" if tahap in [0,7,13] else "Catat",func():
			tutup_panel()
			lanjut())
		return
	terkunci=true
	var arah=sasaran-pemain.position
	badan.rotation.y=atan2(-arah.x,-arah.z)
	if tahap == 1 and not penuh():
		var id := indeks
		if not sampah.has(id):
			terkunci = false
			return
		var ambil_animasi := create_tween()
		ambil_animasi.tween_property(badan, "bungkuk", .9, .22)
		ambil_animasi.tween_property(sampah[id], "global_position", barang.global_position, .32)
		ambil_animasi.parallel().tween_property(sampah[id], "scale", Vector3.ONE * .15, .32)
		ambil_animasi.tween_property(badan, "bungkuk", 0.0, .2)
		await ambil_animasi.finished
		ambil.append(id)
		muatan += 1
		perbarui()
		simpan()
		bunyi([550,760])
		terkunci = false
		arahkan()
		return
	if tahap in [1,15,17]:
		var tw=create_tween()
		tw.tween_property(badan,"bungkuk",.9,.24)
		if tahap==1:tw.tween_property(barang,"rotation:x",-1.9,.36)
		if tahap==1:tw.tween_property(barang,"rotation:x",0.0,.16)
		tw.tween_property(badan,"bungkuk",0.0,.24)
		await tw.finished
		if tahap==1:
			muatan=0
			if ambil.size()<jumlah or muatan>0:
				perbarui()
				simpan()
				bunyi([660])
				terkunci=false
				return
		lanjut()
		return
	if tahap==2:
		await pilah_3d()
		return
	if tahap in [3,18]:
		await bengkel_3d()
		return
	if tahap in [6,16] or (tahap==11 and not foto_bukti):
		await kerja_lapangan()
		return
	if tahap == 11:
		await susun_bukti()
		return
	badan.bungkuk=.38
	ui.hide()
	grafik.hide()
	var arm=pivot.get_child(0)
	var panjang=arm.spring_length
	var sebelum=pivot.rotation.y
	var putar=atan2(-arah.x,-arah.z)
	var zoom=create_tween()
	zoom.tween_property(arm,"spring_length",3.5,.35)
	zoom.parallel().tween_property(pivot,"rotation:y",sebelum+angle_difference(sebelum,putar),.35)
	await zoom.finished
	var lapis=CanvasLayer.new()
	lapis.layer=25
	add_child(lapis)
	var game: Control
	if tahap == 10:
		game = preload("res://scripts/nature/komputer_lab.gd").new()
	else:
		game = preload("res://scripts/nature/aktivitas.gd").new()
	lapis.add_child(game)
	game.mulai(self)
	var ok=await game.selesai
	lapis.queue_free()
	var pulang=create_tween()
	pulang.tween_property(arm,"spring_length",panjang,.32)
	pulang.parallel().tween_property(pivot,"rotation:y",sebelum,.32)
	await pulang.finished
	badan.bungkuk=0.0
	ui.show()
	grafik.show()
	if ok and tahap == 12:mulai_pos()
	elif ok:lanjut()
	else:terkunci=false

func sorot_singkat(dari: Vector3, ke: Vector3, fokus: Vector3):
	terkunci = true
	var lama := get_viewport().get_camera_3d()
	var sinematik = preload("res://scripts/inti/sinematik.gd")
	var bingkai: CanvasLayer = sinematik.buka(self)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 54.0
	cam.look_at_from_position(dari,fokus)
	cam.make_current()
	ui.hide()
	grafik.hide()
	var gerak := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gerak.tween_method(func(fraksi: float): cam.look_at_from_position(dari.lerp(ke,fraksi),fokus),0.0,1.0,2.3)
	var lewati: Button = sinematik.tombol_lewati(bingkai)
	lewati.pressed.connect(func():
		if gerak.is_running(): gerak.set_speed_scale(30.0))
	await gerak.finished
	await sinematik.tutup(bingkai)
	if is_instance_valid(lama): lama.make_current()
	cam.queue_free()
	ui.show()
	grafik.show()

func pungut_tepi():
	if not sampah.has(indeks):
		terkunci = false
		return
	var id := indeks
	ui.hide()
	grafik.hide()
	var lapis := CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var aksi = preload("res://scripts/nature/pungut_3d.gd").new()
	lapis.add_child(aksi)
	aksi.mulai(self,sampah[id],id % (jenjang + 2))
	var ok: bool = await aksi.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if ok:
		ambil.append(id)
		muatan += 1
		bunyi([550,760])
		perbarui()
		simpan()
	terkunci = false
	arahkan()

func sorot():
	var lama=get_viewport().get_camera_3d()
	var sinematik = preload("res://scripts/inti/sinematik.gd")
	var bingkai: CanvasLayer = sinematik.buka(self)
	var cam=Camera3D.new()
	add_child(cam)
	cam.fov = 54.0
	ui.hide()
	grafik.hide()
	cam.look_at_from_position(Vector3(278,14,21),Vector3(280,0,0))
	cam.make_current()
	var kapal = dunia.kapal_sandar()
	kapal.position.x = 306.0
	var merapat := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	merapat.tween_property(kapal, "position:x", 271.0, 3.0)
	merapat.tween_method(func(f: float): cam.look_at_from_position(Vector3(278,14,21).lerp(Vector3(275,11,17), f), Vector3(280,0,0)), 0.0, 1.0, 3.0)
	var dilewati := [false]
	var lewati: Button = sinematik.tombol_lewati(bingkai)
	lewati.pressed.connect(func():
		dilewati[0] = true
		if merapat.is_running(): merapat.set_speed_scale(30.0))
	await merapat.finished
	if dilewati[0]:
		cam.look_at_from_position(Vector3(35,16,44), Vector3(26,1,20))
	else:
		await sinematik.transisi(bingkai, func(): cam.look_at_from_position(Vector3(35,16,44), Vector3(26,1,20)))
	for l in dunia.lamp:
		l.material_override.emission_enabled=true
		if not dilewati[0]: await get_tree().create_timer(.4).timeout
	if not dilewati[0]: await get_tree().create_timer(.8).timeout
	await sinematik.tutup(bingkai)
	if is_instance_valid(lama): lama.make_current()
	cam.queue_free()
	ui.show()
	grafik.show()

func meja_misi():
	ui.hide()
	grafik.hide()
	var lapis := CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var kegiatan: Control
	if tahap == 4:
		kegiatan = preload("res://scripts/nature/pilih_bibit.gd").new()
		lapis.add_child(kegiatan)
		kegiatan.mulai(self)
	else:
		kegiatan = preload("res://scripts/nature/meja_misi.gd").new()
		lapis.add_child(kegiatan)
		kegiatan.mulai(self)
	var ok: bool = await kegiatan.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if not ok:
		terkunci = false
		return
	lanjut()
	if tahap == 9:
		buka_panel("Poster berhasil dipulihkan\nFestival Hijau • 12 Mei 2026 • Taman Warga\nTemui peneliti di Observatorium untuk memeriksa asal foto.")
		tombol(panel, "Simpan ke tablet", tutup_panel)

func pemeriksaan_optik():
	ui.hide()
	grafik.hide()
	var lapis := CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var optik = preload("res://scripts/nature/optik.gd").new()
	lapis.add_child(optik)
	optik.mulai(self, tahap)
	var ok: bool = await optik.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if ok:
		if tahap == 9:
			pindah_observatorium(dunia.observatorium.LUAR)
		lanjut()
		if tahap == 10:
			buka_panel("Catatan peneliti\nFoto yang beredar memakai papan lama. Bandingkan cap tanggal dan sumbernya di komputer lab.")
		else:
			buka_panel("Pemeriksaan selesai\nPanel perlu dibersihkan, turbin perlu modul pengganti, dan jaringan baterai perlu disambungkan kembali.")
		tombol(panel, "Simpan catatan", tutup_panel)
	else:
		terkunci = false

func di_observatorium() -> bool:
	var posisi: Vector3 = dunia.observatorium.to_local(pemain.global_position)
	return absf(posisi.x) < 3.9 and absf(posisi.z) < 3.5 and posisi.y > -.4 and posisi.y < 3.8

func pindah_observatorium(titik: Vector3):
	pemain.global_position = dunia.observatorium.to_global(titik)
	pemain.velocity = Vector3.ZERO
	pemain.reset_physics_interpolation()

func misi_observatorium():
	if not di_observatorium():
		pindah_observatorium(dunia.observatorium.MASUK)
		pivot.rotation.y = PI
		badan.rotation.y = PI
		arahkan()
		return
	if not petunjuk_observatorium:
		buka_panel("Petunjuk Peneliti\nKita perlu foto poster Festival Hijau untuk memeriksa pesan berantai.\n\n1. Pakai teleskop di dekat jendela.\n2. Lihat ke selatan dan cari papan dengan dua lampu jingga.\n3. Pusatkan papan, perbesar, lalu pilih Ambil foto bukti.")
		var teks := panel.get_child(0) as Label
		var lebar := get_viewport().get_visible_rect().size.x
		teks.custom_minimum_size.x = clampf(lebar - 55.0, 240.0, 525.0)
		teks.add_theme_font_size_override("font_size", 18 if lebar < 600.0 else 22)
		tombol(panel, "Ke teleskop", func():
			petunjuk_observatorium = true
			tutup_panel()
			arahkan())
		return
	terkunci = true
	await pemeriksaan_optik()

func kelola_jaringan():
	ui.hide()
	grafik.hide()
	var lapis := CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var jaringan = preload("res://scripts/nature/jaringan_3d.gd").new() if tahap == 19 else preload("res://scripts/nature/distribusi_3d.gd").new()
	lapis.add_child(jaringan)
	jaringan.mulai(self)
	var ok: bool = await jaringan.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if ok:
		lanjut()
	else:
		terkunci = false

func susun_bukti():
	ui.hide()
	grafik.hide()
	var lapis := CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var papan = preload("res://scripts/nature/papan_bukti.gd").new()
	lapis.add_child(papan)
	papan.mulai(self)
	var ok: bool = await papan.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if ok:
		lanjut()
	else:
		terkunci = false


func kerja_lapangan(latihan:=0):
	if latihan == 6 or (tahap == 6 and latihan == 0):
		await tanam_di_pot(latihan == 6)
		return
	var bawaan=barang.visible
	var panel_sudut=dunia.surya[0].rotation.x
	var panel_warna=dunia.surya[0].material_override.albedo_color
	ui.hide()
	grafik.hide()
	var lapis=CanvasLayer.new()
	lapis.layer=25
	add_child(lapis)
	var aksi=preload("res://scripts/nature/lapangan.gd").new()
	lapis.add_child(aksi)
	aksi.mulai(self,latihan if latihan else tahap)
	var sukses=await aksi.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if latihan or not sukses:
		barang.visible=bawaan
		if latihan==16:
			dunia.surya[0].rotation.x=panel_sudut
			dunia.surya[0].material_override.albedo_color=panel_warna
		terkunci=false
		return
	if tahap==11:
		foto_bukti=true
		simpan()
		terkunci=false
		arahkan()
		return
	if tahap==16:kemiringan=dunia.surya[0].rotation.x
	lanjut()

func cari_pot(latihan: bool) -> int:
	var terdekat := -1
	var jarak := INF
	for i in dunia.pot_taman.size():
		if not latihan and i in pot_tuntas:
			continue
		var jarak_pot: float = pemain.global_position.distance_to(dunia.pot_taman[i].global_position)
		if jarak_pot < jarak:
			jarak = jarak_pot
			terdekat = i
	return terdekat

func tanam_di_pot(latihan: bool):
	var id := cari_pot(latihan)
	if id < 0:
		if not latihan:
			mulai_pos()
		else:
			terkunci = false
		return
	var pot: Node3D = dunia.pot_taman[id]
	if pemain.global_position.distance_to(pot.global_position) > 2.6:
		terkunci = false
		return
	ui.hide()
	grafik.hide()
	var game = preload("res://scripts/nature/tanam_fpp.gd").new()
	add_child(game)
	game.mulai(self, pot, id + 1, dunia.pot_taman.size(), latihan)
	var berhasil: bool = await game.selesai
	game.queue_free()
	ui.show()
	grafik.show()
	if berhasil and not latihan:
		pot_tuntas.append(id)
		if cari_pot(false) < 0:
			mulai_pos()
			return
		simpan()
	terkunci = false
	arahkan()


func ekspedisi():
	ui.hide()
	grafik.hide()
	var lapis=CanvasLayer.new()
	lapis.layer=25
	add_child(lapis)
	var game=preload("res://scripts/nature/ekspedisi.gd").new()
	lapis.add_child(game)
	game.mulai(self)
	var ok=await game.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if not ok:
		terkunci=false
		return
	if tahap==1:
		teluk_bersih=true
		perbarui()
		simpan()
		terkunci=false
		arahkan()
	elif tahap == 21:
		mulai_pos()
	else:
		lanjut()
		if tahap==9:
			buka_panel("Poster berhasil dipulihkan\nFestival Hijau • 12 Mei 2026 • Taman Warga\nTemui peneliti di Observatorium untuk memeriksa asal foto.")
			tombol(panel,"Simpan ke tablet",tutup_panel)


func pilah_3d():
	ui.hide()
	grafik.hide()
	var lapis=CanvasLayer.new()
	lapis.layer=25
	add_child(lapis)
	var permainan=preload("res://scripts/nature/pemilahan_3d.gd").new()
	lapis.add_child(permainan)
	permainan.mulai(self)
	var berhasil=await permainan.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if berhasil:lanjut()
	else:terkunci=false


func bengkel_3d():
	if tahap == 3:
		await olah_di_pabrik()
		return
	ui.hide()
	grafik.hide()
	var lapis=CanvasLayer.new()
	lapis.layer=25
	add_child(lapis)
	var permainan=preload("res://scripts/nature/bengkel_3d.gd").new()
	lapis.add_child(permainan)
	permainan.mulai(self)
	var berhasil=await permainan.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	if berhasil:
		lanjut()
	else:
		terkunci=false

func olah_di_pabrik():
	ui.hide()
	grafik.hide()
	var permainan = preload("res://scripts/nature/pabrik_olah.gd").new()
	add_child(permainan)
	permainan.mulai(self)
	var berhasil: bool = await permainan.selesai
	permainan.queue_free()
	ui.show()
	grafik.show()
	if berhasil:
		lanjut()
	else:
		terkunci = false


func buka_stasiun(kelompok: String):
	terkunci = true
	ui.hide()
	grafik.hide()
	var lapis = CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var permainan = preload("res://scripts/nature/stasiun_interaktif.gd").new()
	lapis.add_child(permainan)
	permainan.mulai(self, kelompok)
	await permainan.selesai
	lapis.queue_free()
	ui.show()
	grafik.show()
	terkunci = false

func rakit_bangku_taman():
	var indeks_bagian := bangku_terpasang()
	ui.hide()
	grafik.hide()
	var kerja = KerjaTaman.new()
	add_child(kerja)
	kerja.mulai(self, dunia.bangku_misi.global_position, "Pasang %s   %d/4" %
		[BAGIAN_BANGKU[indeks_bagian].to_lower(), indeks_bagian + 1], false,
		func(fraksi: float): dunia.rakit_bangku(indeks_bagian, fraksi))
	var berhasil: bool = await kerja.selesai
	kerja.queue_free()
	ui.show()
	grafik.show()
	if berhasil:
		progres_bengkel[5] = indeks_bagian + 1
		if indeks_bagian == 3:
			lanjut()
			return
		dunia.rakit_bangku(indeks_bagian + 1)
		simpan()
	arahkan()
	terkunci = false
