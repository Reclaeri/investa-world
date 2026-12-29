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
	[0,-36,"Lab • Terbitkan informasi yang benar"],
	[32,2,"Plaza timur • Temui Engineer Volt"],
	[31,-11,"Pusat kontrol • Periksa gangguan"],
	[41,-11,"Gudang • Ambil kit panel surya"],
	[110,-89,"Kebun Surya • Servis panel utama"],
	[228,0,"Dermaga Timur • Ambil generator"],
	[159,1,"Menara Angin • Pasang generator"],
	[0,196,"Baterai Pesisir • Sambungkan jaringan"],
	[0,196,"Baterai Pesisir • Bagi daya"],
	[0,134,"Mercusuar • Pandu kapal ke pantai"],
	[-12,25,"Pulau pulih! Kembali ke Main Plaza"]]
const AWAL=[0,7,13,22]
const STASIUN = [
	[Vector3(-36, 0, -1), "Bersihkan dan pilah", "Praktik daur ulang"],
	[Vector3(0, 0, -24), "Periksa bukti", "Praktik investigasi"],
	[Vector3(36, 0, -1), "Servis pembangkit", "Praktik energi"],
]
var pilah_tersimpan:=0
var progres_bengkel:Dictionary={}
var teluk_bersih=false
var petunjuk_aksi:="Interaksi"
var misi_aktif:int:
	get:return 0 if tahap<7 else (1 if tahap<13 else 2)
func tujuan_dunia(x,z):
	return dunia.jelajah.titik(x,z)+Vector3.UP*.05

const SAMPAH=[[-12,6],[-25,12],[-32,16],[-39,23],[-46,28],[-27,29],[-16,18],[-7,9]]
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
	var sungai := p.x >= -66.0 and p.x <= 4.0 and absf(p.y - 19.0) < 3.0
	var danau := ((p - Vector2(-54, 19)) / Vector2(9.5, 9.0)).length() < 1.0
	var teluk := p.x >= -266.5 and p.x <= -209.5 and absf(p.y + 10.0) < 7.0
	var jembatan := (absf(p.x + 36.0) < 3.0 or absf(p.x) < 3.0) and absf(p.y - 19.0) < 4.0
	var titian_teluk := absf(p.x + 227.0) < 2.0 and absf(p.y + 10.0) < 8.0
	var masuk := (sungai or danau or teluk) and not jembatan and not titian_teluk and pemain.position.y < 0.5
	badan.di_air = masuk
	if not masuk:
		waktu_air = 0.0
		badan.position.y = move_toward(badan.position.y, 0.0, delta * 3.0)
		return super.gerak_medan(arah, delta)
	waktu_air += delta
	badan.position.y = move_toward(badan.position.y, -0.7 + sin(waktu_air * 5.0) * 0.05, delta * 3.0)
	if terkunci or duduk:
		return Vector3.ZERO
	return arah * 4.0 + Vector3(1.6, 0.0, 0.0)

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
	catatan.position=Vector2(18,336)
	peta.w=self
	ui.add_child(peta)
	peta_control=peta
	barang=Node3D.new()
	badan.add_child(barang)
	barang.position=Vector3(0,.83,-.7)
	var keranjang_model=preload("res://scripts/nature/aset_misi.gd").buat(barang,"Investakidz_Waste_Collection/01_Collection_Basket.glb",Vector3(0,-.25,0),1.25)
	if keranjang_model==null:
		dunia.b(Vector3.ZERO,Vector3(.94,.52,.64),"bd7337",false,barang)
	if sudah_pilih:muat()

func daftar_quest() -> Array:
	var hasil = []
	for i in MISI.size():
		var urutan = []
		for j in range(AWAL[i], AWAL[i + 1]):
			urutan.append(TARGET[j][2])
		var status = "Selesai" if tahap >= AWAL[i + 1] else "Sedang berjalan" if tahap >= AWAL[i] else "Belum dimulai"
		var sekarang = urutan.size() if status == "Selesai" else tahap - AWAL[i] if status == "Sedang berjalan" else 0
		hasil.append({"judul": "Misi %d: %s" % [13 + i, MISI[i]], "status": status, "langkah": urutan, "sekarang": sekarang})
	return hasil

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
		teluk_bersih=cfg.get_value("misi","teluk",tahap>1 or not cfg.get_value("misi","ambil",[]).is_empty())
		foto_bukti=cfg.get_value("misi","foto",false)
		kemiringan=cfg.get_value("misi","kemiringan",.34)
		kunjungan=cfg.get_value("jelajah","lokasi",[])
		muatan=cfg.get_value("misi","muatan",0)
	perbarui()

func simpan():
	var cfg=ConfigFile.new()
	cfg.set_value("misi","tahap",tahap)
	cfg.set_value("misi","foto",foto_bukti)
	cfg.set_value("misi","teluk",teluk_bersih)
	cfg.set_value("misi","pilah_3d",pilah_tersimpan)
	cfg.set_value("misi","bengkel_3d",progres_bengkel.duplicate())
	cfg.set_value("misi","kemiringan",kemiringan)
	cfg.set_value("misi","ambil",ambil.duplicate())
	cfg.set_value("misi","muatan",muatan)
	cfg.set_value("jelajah","lokasi",kunjungan.duplicate())
	sesi[jenjang]=cfg
	if cfg.save(berkas)!=OK:push_warning("Progres Nature hanya tersimpan selama sesi ini")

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
	dunia.kebun.visible=tahap>=7
	if tahap>=7:dunia.warga[5][2]=Vector3(-20,0,7.4)
	if tahap>=21:
		dunia.pantau_daya([2,3,2,1],[2,3,2,1],5 if jenjang==2 else 0)
	if tahap>=22:
		for p in [Vector3(-36,4,-11),Vector3(0,4,-36),Vector3(26,4,24),Vector3(-19,4,8)]:jam.lampu(p,12.0)
	dunia.fasilitas.visible=tahap>=6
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
	barang.visible=tahap in [1,3,5,6,16,18]
	for c in barang.get_children():
		if c.name.begins_with("Isi"):c.queue_free()
	for i in muatan:
		var objek=dunia.bulat(Vector3((i%2-.5)*.42,.31,floori(i/2.0)*.28-.14),Vector3.ONE*.34,["96ce57","8de6fa","ffdf82","aaaaaa"][i],barang)
		objek.name="Isi"+str(i)
	badan.pegang=barang.visible
	tahap_berubah.emit(tahap)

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
		confetti(pemain.position+Vector3.UP)
		buka_panel(["Taman sudah hijau!","Digital Guardian menyetujui pengumuman.","Engineer Volt • Semua fasilitas menyala!"][id]+"\nLencana "+BADGE[id]+"\n+100 XP    +50 koin    +1 bintang")
		tombol(panel,"Lanjut ke "+MISI[id+1] if id<2 else "Selesai",tutup_panel)
	else:terkunci=false

func penuh():return muatan>=kapasitas or ambil.size()==jumlah
func arahkan():
	var d=TARGET[tahap]
	sasaran=tujuan_dunia(d[0],d[1])
	var teks=d[2]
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
	penanda.position=sasaran+Vector3.UP*(3.6+.24*sin(t*3))
	var id=misi_aktif
	var antar=tahap in [3,5,6,16,18] or (tahap==1 and teluk_bersih and penuh())
	penanda.modulate=Color("5dff9a") if antar else Color("ffe066")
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
	info.text="%s   XP %d   Koin %d   Bintang %d"%[JENJANG[jenjang],xp,koin,bintang]

	var p=pemain.position
	badan.di_air=(p.z>16 and p.z<22 and p.x< -3 and absf(p.x+36)>3) or (p.x< -209.5 and p.x> -266.5 and absf(p.z+10)<7 and (absf(p.x+227)>1.8 or p.z< -5))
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
	petunjuk.text="" if terkunci or area_npc() else "M untuk peta   •   Ikuti panah ke tujuan"
	if petunjuk_lokasi!="" and area_npc()==0:petunjuk.text=petunjuk_lokasi
func buka_misi():
	if terkunci or not area_npc():return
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
	if (tahap==1 and not teluk_bersih) or tahap in [8,21]:
		terkunci=true
		await ekspedisi()
		return
	if CERITA.has(tahap):
		buka_panel(CERITA[tahap])
		tombol(panel,"Terima misi" if tahap in [0,7,13] else "Catat",func():
			tutup_panel()
			lanjut())
		return
	terkunci=true
	var arah=sasaran-pemain.position
	badan.rotation.y=atan2(-arah.x,-arah.z)
	if tahap in [1,4,15,17]:
		var tw=create_tween()
		tw.tween_property(badan,"bungkuk",.9,.24)
		if tahap==1 and not penuh():tw.tween_property(sampah[indeks],"position",barang.global_position,.27)
		elif tahap==1:tw.tween_property(barang,"rotation:x",-1.9,.36)
		if tahap==1:tw.tween_property(barang,"rotation:x",0.0,.16)
		tw.tween_property(badan,"bungkuk",0.0,.24)
		await tw.finished
		if tahap==1:
			if penuh():muatan=0
			else:
				ambil.append(indeks)
				muatan+=1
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
	if tahap in [3,5,18]:
		await bengkel_3d()
		return
	if tahap in [6,16] or (tahap==11 and not foto_bukti):
		await kerja_lapangan()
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
	var game=preload("res://scripts/nature/aktivitas.gd").new()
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
	if ok:lanjut()
	else:terkunci=false

func sorot():
	var lama=get_viewport().get_camera_3d()
	var cam=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(35,16,44)
	cam.look_at(Vector3(26,1,20))
	cam.make_current()
	for l in dunia.lamp:
		l.material_override.emission_enabled=true
		await get_tree().create_timer(.4).timeout
	await get_tree().create_timer(.8).timeout
	lama.make_current()
	cam.queue_free()


func kerja_lapangan(latihan:=0):
	var bawaan=barang.visible
	var panel_sudut=dunia.surya[0].rotation.x
	var panel_warna=dunia.surya[0].material_override.albedo_color
	if latihan==6:dunia.kebun.hide()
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
		if latihan==6:dunia.kebun.show()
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
	if ok and tahap==21:await sorot()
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
	if berhasil:lanjut()
	else:terkunci=false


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
