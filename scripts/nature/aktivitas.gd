extends Control
signal selesai(ok:bool)
const TINTA=Color("183c4a")
const HIJAU=Color("147a70")
const KREM=Color("fff5db")
const EMAS=Color("ffca58")
const BIRU=Color("c2e5ec")
const JUDUL={2:"Konveyor daur ulang",3:"Mesin pemulihan",5:"Bengkel taman",10:"Tablet investigasi",11:"Jejak bukti",12:"Redaksi pulau",18:"Generator angin",19:"Jaringan pulau",20:"Pusat distribusi"}
const BANTU={
	2:"Seret benda bergerak ke bak yang sesuai. Benda yang lewat akan kembali.",
	3:"Tarik tuas ke bawah. Putar roda searah jarum jam sampai mesin penuh.",
	5:"Ketuk komponen untuk memutar tegak. Seret ke cetak biru yang cocok.",
	10:"Baca pesan dan situs. Di galeri geser kaca ke cap tanggal. Simpan bukti.",
	11:"Urutkan menurut tanggal, lalu ketuk kartu atas dari kiri ke kanan.",
	12:"Seret fakta resmi ke kolomnya. Abaikan kabar palsu, lalu terbitkan.",
	18:"Ketuk untuk memutar komponen tegak lalu seret ke rumah mesin.",
	19:"Ketuk setiap kabel hingga jalur menyambung dari kiri ke kanan.",
	20:"Atur tiap pasokan sama dengan kebutuhan. Gunakan cadangan saat malam."}
const IKON_DESKTOP=[
	preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Desktop_Icons/03_Messages.png"),
	preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Desktop_Icons/02_Simulated_Browser.png"),
	preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Desktop_Icons/04_Photo_Gallery.png"),
	preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Desktop_Icons/05_Documents.png"),
	preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Desktop_Icons/06_Notes.png")]
const FOTO_DERMAGA=preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/02_Old_Harbor_Photo.png")
var w
var k:int
var level:int
var skala:=1.0
var awal:=Vector2.ZERO
var waktu:=0.0
var pesan:=""
var ambil:=-1
var posisi:=Vector2.ZERO
var mula:=Vector2.ZERO
var daftar=[]
var tujuan=[]
var isi=[]
var putar=[]
var skor:=0
var jumlah:=0
var tahapan:=0
var sudut:=0.0
var roda:=0.0
var tab:=0
var jendela:=Vector2(250,155)
var kaca:=Vector2(180,160)
var bukti:=[]
var temuan:=false
var gulir:=0
var jalur:=[]
var lintasan:=[]
var beban:=[0,0,0,0]
var butuh:=[2,3,2,1]
var baterai:=0
var selesai_main:=false
var siang:=true
var klik:=false
var kartu:=[]
var stok:=7
var biaya:=[1,1,2,2,1]
func mulai(d):
	w=d
	k=w.tahap
	level=w.jenjang
	siang=w.jam.jam>=6 and w.jam.jam<18
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pesan=BANTU[k]
	match k:
		2:
			tujuan=["Organik","Plastik","Kertas","Logam"].slice(0,2+level)
			for i in w.jumlah:daftar.append(["Kulit buah","Botol","Koran","Kaleng"][i%tujuan.size()])
		5:
			daftar=["Kaki kiri","Kaki kanan","Dudukan","Sandaran","Pelapis"].slice(0,3+level)
			tujuan=daftar.duplicate()
		11:
			daftar=["2 Mei • Surat","3 Mei • Foto","5 Mei • Pesan","6 Mei • Saksi"].slice(0,3+mini(level,1))
			tujuan=["Awal","Berikutnya","Terakhir"] if level==0 else ["Awal","Kedua","Ketiga","Terakhir"]
		12:
			daftar=["Festival Hijau","12 Mei","Taman Warga","Panitia"]
			tujuan=["Acara","Tanggal","Tempat","Sumber"]
			if level>0:daftar.append("9 Mei")
			if level>1:daftar.append("Dermaga")
		18:
			daftar=["Poros","Gigi","Rotor","Kopling","Dinamo"].slice(0,3+level)
			tujuan=daftar.duplicate()
		19:
			lintasan=[
				[Vector2i(0,1),Vector2i(1,1),Vector2i(2,1),Vector2i(3,1)],
				[Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(2,1),Vector2i(2,2),Vector2i(3,2)],
				[Vector2i(0,1),Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(1,2),Vector2i(2,2),Vector2i(2,1),Vector2i(3,1)]
			][level]
			for i in lintasan.size():jalur.append(1 if i==0 else randi_range(0,3))
		20:
			if level==0:beban=[1,2,1,0]
	for i in daftar.size():
		kartu.append(i)
		putar.append(randi_range(1,3) if k in [5,18] and level>0 else 0)
	if k!=2:kartu.shuffle()
	jumlah=daftar.size()
	if k==12:jumlah=4
	if k==10:jumlah=3+level
	if k==20:perbarui_konsol()
	if level==0:w.bunyi([660,830])

func _process(dt):
	waktu+=dt
	skala=minf(size.x/1000,size.y/620)
	awal=(size-Vector2(1000,620)*skala)*.5
	queue_redraw()

func kotak(r,c,rad=14):
	var gaya=StyleBoxFlat.new()
	gaya.bg_color=c
	gaya.set_corner_radius_all(rad)
	gaya.border_color=Color(1,1,1,.18) if c.get_luminance()<.55 else Color("78989a55")
	gaya.set_border_width_all(1)
	gaya.shadow_color=Color("0c253333")
	gaya.shadow_size=4
	gaya.shadow_offset=Vector2(0,3)
	draw_style_box(gaya,r)
func teks(s,x,y,u=20,c=TINTA):
	var font=ThemeDB.fallback_font
	draw_string(font,Vector2(x-font.get_string_size(s,0,-1,u).x/2,y),s,0,-1,u,c)
func pil(r,s,c=HIJAU):
	kotak(r,c)
	draw_line(r.position+Vector2(10,3),r.position+Vector2(r.size.x-10,3),Color("ffffff35"),1.5,true)
	teks(s,r.get_center().x,r.get_center().y+7,18,Color.WHITE)
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("112939aa"))
	draw_set_transform(awal,0,Vector2.ONE*skala)
	kotak(Rect2(18,18,964,584),Color("163a48"),30)
	kotak(Rect2(23,23,954,574),KREM,26)
	kotak(Rect2(32,31,936,68),TINTA,18)
	# Aksen identitas area dan lampu indikator pada bingkai alat.
	kotak(Rect2(43,43,8,44),HIJAU,4)
	for i in 3:draw_circle(Vector2(62+i*12,90),3,[Color("ef8b71"),EMAS,Color("7ed6a6")][i])
	teks(JUDUL[k],300,75,28,KREM)
	if jumlah:teks("%d / %d"%[skor,jumlah],617,74,22,EMAS)
	pil(Rect2(705,42,114,45),"Bantuan")
	pil(Rect2(830,42,123,45),"Keluar",Color("944433"))
	kotak(Rect2(52,106,896,37),Color("e4efdf"),10)
	teks(pesan,500,132,19)
	match k:
		3:
			kotak(Rect2(137,185,726,293),Color("496c6b"),22)
			kotak(Rect2(149,197,702,269),Color("234952"),16)
			for x in [160,840]:
				for y in [208,454]:draw_circle(Vector2(x,y),5,Color("bdd1c8"))
			teks("TUAS",275,220,16,Color("c4d8cb"))
			teks("PUTAR RODA",616,218,16,Color("c4d8cb"))
			draw_line(Vector2(275,235),Vector2(275,410),Color.BLACK,22)
			draw_circle(Vector2(275,235+tahapan*175),35,EMAS)
			draw_arc(Vector2(616,324),105,0,TAU,64,BIRU,13)
			for i in 6:draw_line(Vector2(616,324),Vector2(616,324)+Vector2.RIGHT.rotated(roda+i*PI/3)*105,EMAS,10)
			kotak(Rect2(145,501,710,24),BIRU)
			kotak(Rect2(145,501,710*minf(1,roda/TAU),24),HIJAU)
			teks("Kompos  •  Plastik daur ulang  •  Bahan bangku",500,566)
		10:desktop()
		19:
			var n=benar()
			teks("Turbin",245,sel(0).get_center().y+6,20)
			teks("Baterai",755,sel(jalur.size()-1).get_center().y+6,20)
			for i in jalur.size():
				var r=sel(i)
				kotak(r,BIRU,9)
				var c=r.get_center()
				var ujung=kabel(i)
				for arah in ujung:
					draw_line(c,c+arah*45,HIJAU if i<n else TINTA,11)
				draw_circle(c,12,Color("edf4e7"))
				draw_circle(c,8,HIJAU if i<n else TINTA)
				if i<n:
					var f=fposmod(waktu,1.0)
					var alir=ujung[0]*(1-2*f) if f<.5 else ujung[1]*(2*f-1)
					draw_circle(c+alir*45,6,EMAS)
			teks("Tersambung  %d / %d"%[n,jalur.size()],500,464)
			pil(Rect2(365,492,270,58),"Uji sambungan")
		20:
			teks("Pasokan %d   •   Terpakai %d   •   Baterai %d/2"%[kapasitas(),total(),baterai],500,174,23)
			for i in 4:
				var y=225+i*65
				teks(["Daur ulang","Lab","Rumah","Taman"][i],236,y+6)
				pil(Rect2(390,y-22,58,44),"−")
				teks("%d / %d"%[beban[i],butuh[i]],517,y+6)
				pil(Rect2(588,y-22,58,44),"+")
				for j in beban[i]:kotak(Rect2(680+j*32,y-15,27,30),HIJAU,4)
			if level==0:pil(Rect2(157,500,303,55),"Bantu bagi energi")
			if level==2:pil(Rect2(157,500,303,55),"Cadangan +1" if not siang else "Isi baterai +1")
			pil(Rect2(504,500,310,55),"Salurkan energi")
		_:susun()

func perbarui_konsol():
	w.dunia.pantau_daya(beban,butuh,roundi(baterai*2.5))

func total():return beban[0]+beban[1]+beban[2]+beban[3]
func kapasitas():return 8 if level<2 else (10-baterai if siang else 6+baterai)
func sel(i):
	return Rect2(Vector2(320,155)+Vector2(lintasan[i])*90,Vector2(89,89))

func kabel(i):
	var masuk=Vector2.LEFT if i==0 else Vector2(lintasan[i-1]-lintasan[i])
	var keluar=Vector2.RIGHT if i==jalur.size()-1 else Vector2(lintasan[i+1]-lintasan[i])
	var a=jalur[i]*PI*.5
	return [masuk.rotated(a).round(),keluar.rotated(a).round()]

func benar():
	for i in jalur.size():
		var sisi=kabel(i)
		var masuk=Vector2.LEFT if i==0 else Vector2(lintasan[i-1]-lintasan[i])
		var keluar=Vector2.RIGHT if i==jalur.size()-1 else Vector2(lintasan[i+1]-lintasan[i])
		if masuk not in sisi or keluar not in sisi:return i
	return jalur.size()
func asal(i):
	if k==2:
		var tersisa=daftar.size()-isi.size()
		var urutan=i
		for j in isi:
			if j<i:urutan-=1
		return Vector2(fposmod(110+urutan*188+waktu*(48+level*32),maxi(960,tersisa*188)),405)
	return Vector2(500+(kartu.find(i)-(daftar.size()-1)*.5)*minf(171,900.0/daftar.size()),423)
func slot(i):return Vector2(500+(i-(tujuan.size()-1)*.5)*177,232)
func susun():
	if k==2:
		kotak(Rect2(54,335,892,139),TINTA)
		for i in 22:kotak(Rect2(66+i*39+fposmod(waktu*(48+level*32),39),346,8,116),Color("49747c"))
	if k==5:
		for i in isi:
			var bentuk=[Rect2(392,329,17,42),Rect2(591,329,17,42),Rect2(370,317,260,14),Rect2(375,289,250,23),Rect2(375,309,250,7)]
			kotak(bentuk[i],HIJAU if i==4 else Color("ad6237"),4)
	if k in [5,18]:
		kotak(Rect2(43,157,914,130),Color("356589"))
		for i in 44:draw_line(Vector2(60+i*21,160),Vector2(60+i*21,285),Color("ffffff24"))
	for i in tujuan.size():
		var p=slot(i)
		var ada=isi.has(i) and k!=2
		kotak(Rect2(p-Vector2(80,51),Vector2(160,102)),HIJAU if ada else BIRU)
		teks(daftar[i] if ada else tujuan[i],p.x,p.y+6,18,KREM if ada else TINTA)
		if k==2 and level==0:ikon(p+Vector2(0,29),i)
		if k==11:
			if i<tahapan:draw_circle(p+Vector2(0,39),7,EMAS)
			if i<tahapan-1:draw_line(p+Vector2(0,39),slot(i+1)+Vector2(0,39),EMAS,5)
	for i in daftar.size():
		if i in isi:continue
		var p=posisi if i==ambil else asal(i)
		if k==2 and (p.x<110 or p.x>890) and i!=ambil:continue
		kotak(Rect2(p-Vector2(71,46),Vector2(142,92)),EMAS if ambil==i else Color("efc88a"))
		var q=p-Vector2(0,17)
		ikon(q,i)
		if k in [5,18]:draw_line(q,q+Vector2.UP.rotated(putar[i]*PI/2)*21,TINTA,6)
		teks(daftar[i],p.x,p.y+24,16)
	if k in [12,18] and skor==jumlah:pil(Rect2(357,508,286,60),"Terbitkan" if k==12 else "Aktifkan turbin")
	elif k in [5,18]:teks("Putar penunjuk ke atas sebelum memasang",500,544)
	elif k==12:teks("Arsip resmi • Festival Hijau, 12 Mei, Taman Warga, Panitia",500,550,17)

func desktop():
	for i in 5:
		var r=Rect2(52,170+i*73,165,56)
		kotak(r,TINTA if tab==i else HIJAU)
		draw_texture_rect(IKON_DESKTOP[i],Rect2(58,177+i*73,39,39),false)
		teks(["Pesan","Browser","Galeri","Dokumen","Catatan"][i],151,205+i*73,17,Color.WHITE)
	var x=jendela.x
	var y=jendela.y
	kotak(Rect2(jendela,Vector2(650,345)),BIRU)
	kotak(Rect2(jendela,Vector2(650,43)),TINTA)
	teks("Arsip lokal     •     geser bilah ini",x+325,y+29,18,KREM)
	var baris=[
		["5 Mei • Pengirim tidak dikenal","Festival di dermaga tanggal 9 Mei!","Pesan diteruskan tanpa tautan resmi."],
		["Situs simulasi • Panitia Festival","2 Mei • Festival Hijau","12 Mei di Taman Warga"],
		[],
		["Folder / Surat panitia","2 Mei • Surat ditandatangani panitia","3 Mei • Poster asli di Taman Warga","5 Mei • Foto lama beredar","6 Mei • Saksi mengonfirmasi perubahan"],
		["Tablet • Keterangan peneliti","Foto lama bukan lokasi festival.","Periksa cap di kanan bawah gambar."]][tab]
	if tab==2:
		draw_texture_rect(FOTO_DERMAGA,Rect2(x+48,y+62,552,164),false)
		teks("DERMAGA",x+185,y+114,28,KREM)
		draw_circle(jendela+Vector2(508,186),6,EMAS)
		draw_circle(jendela+kaca,55,Color("fffbdece"))
		draw_arc(jendela+kaca,55,0,TAU,48,TINTA,6)
		if kaca.distance_to(Vector2(508,186))<53:teks("2023",x+kaca.x,y+kaca.y+9,29)
		else:
			for j in 3:kotak(Rect2(x+kaca.x-39+j*26,y+kaca.y-9,24,18),Color("975933"),2)
	else:
		for i in 3:teks(baris[i+gulir],x+325,y+94+i*49,20)
		if tab==3:teks("Gulir atau ketuk untuk halaman berikutnya",x+325,y+240,16)
	pil(Rect2(x+175,y+265,300,53),"Tersimpan" if tab in bukti else "Simpan bukti")
	teks("Periksa "+", ".join(["Pesan","Browser","Galeri","Dokumen","Catatan"].slice(0,jumlah)),500,572,18)

func _input(e):
	if selesai_main:return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		akhir(false)
		return
	if not (e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag):return
	get_viewport().set_input_as_handled()
	posisi=(e.position-awal)/skala
	if e is InputEventMouseButton and e.button_index!=1:
		if k==10 and tab==3 and e.pressed:gulir=clampi(gulir+(1 if e.button_index==5 else -1),0,2)
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		klik=e.pressed
		if klik:
			mula=posisi
			if Rect2(830,42,123,45).has_point(posisi):akhir(false)
			elif Rect2(705,42,114,45).has_point(posisi):
				pesan=BANTU[k]
				w.bunyi([610,850])
				if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and ProjectSettings.get_setting("audio/general/text_to_speech",false):
					var suara=DisplayServer.tts_get_voices_for_language("id")
					if not suara.is_empty():DisplayServer.tts_speak(pesan,suara[0])
			else:tekan()
		else:
			if ambil>=0 and k in [2,5,11,12,18]:lepas()
			ambil=-1
	if klik:geser()

func tekan():
	var p=posisi
	match k:
		3:
			if not tahapan and p.distance_to(Vector2(275,235))<52:ambil=0
			elif tahapan and p.distance_to(Vector2(616,324))<140:
				ambil=1
				sudut=(p-Vector2(616,324)).angle()
		10:
			for i in 5:
				if Rect2(52,170+i*73,165,56).has_point(p):
					tab=i
					gulir=0
					return
			var q=p-jendela
			if Rect2(0,0,650,43).has_point(q):ambil=0
			elif Rect2(175,265,300,53).has_point(q):
				if tab==2 and not temuan:pesan="Geser kaca ke titik kuning pada foto."
				elif tab<jumlah and not tab in bukti:
					bukti.append(tab)
					skor+=1
					w.bunyi([740])
					if skor==jumlah:akhir(true)
			elif tab==2:ambil=1
			elif tab==3:gulir=(gulir+1)%3
		19:
			for i in jalur.size():
				if sel(i).has_point(p):jalur[i]=(jalur[i]+1)%4
			if Rect2(365,492,270,58).has_point(p):
				if benar()==jalur.size():akhir(true)
				else:pesan="Hubungkan setiap belokan dari turbin ke baterai."
		20:
			for i in 4:
				var y=225+i*65
				if Rect2(390,y-22,58,44).has_point(p):beban[i]=maxi(0,beban[i]-1)
				if Rect2(588,y-22,58,44).has_point(p) and total()<kapasitas():beban[i]=mini(5,beban[i]+1)
			if level==0 and Rect2(157,500,303,55).has_point(p):beban=butuh.duplicate()
			if level==2 and Rect2(157,500,303,55).has_point(p):baterai=mini(2,baterai+1)
			perbarui_konsol()
			if Rect2(504,500,310,55).has_point(p):
				if beban==butuh and (level<2 or baterai==2):akhir(true)
				else:pesan="Samakan kebutuhan. Jika ada baterai, gunakan kedua unit."
		_:
			if skor==jumlah:
				if k==11:
					if absf(p.y-232)<54 and absf(p.x-slot(tahapan).x)<81:
						tahapan+=1
						if tahapan==jumlah:akhir(true)
				elif Rect2(357,508,286,60).has_point(p):akhir(true)
				return
			for i in daftar.size():
				if i not in isi and Rect2(asal(i)-Vector2(71,46),Vector2(142,92)).has_point(p):ambil=i

func geser():
	match k:
		3:
			if ambil==0 and posisi.y>384:tahapan=1
			if ambil==1:
				var a=(posisi-Vector2(616,324)).angle()
				roda=maxf(0,roda+angle_difference(sudut,a))
				sudut=a
				if roda>=TAU-.04:akhir(true)
		10:
			if ambil==0:
				jendela=(jendela+posisi-mula).clamp(Vector2(220,142),Vector2(320,200))
				mula=posisi
			elif ambil==1:
				kaca=(posisi-jendela).clamp(Vector2(80,93),Vector2(560,194))
				if kaca.distance_to(Vector2(508,186))<53:temuan=true
func lepas():
	if k in [5,18] and posisi.distance_to(mula)<15:
		putar[ambil]=(putar[ambil]+1)%4
		return
	var id=ambil
	if k==2:id=ambil%tujuan.size()
	if id>=tujuan.size() or posisi.distance_to(slot(id))>83 or putar[ambil]!=0:
		pesan="Masukkan ke bak "+tujuan[id] if k==2 else "Periksa posisi, urutan atau arah komponen."
		return
	if k==5 and level==2:
		if ambil>=2 and (not 0 in isi or not 1 in isi or (ambil>2 and not (ambil-1) in isi)):
			pesan="Dahulukan penyangga, dudukan, sandaran, lalu pelapis."
			return
		stok-=biaya[ambil]
	isi.append(ambil)
	skor+=1
	w.bunyi([550+skor*40])
	pesan=BANTU[k]
	if skor==jumlah:
		if k==11:pesan="Hubungkan bukti dengan mengetuk kartu atas dari kiri ke kanan."
		elif k not in [12,18]:akhir(true)

func akhir(ok):
	if selesai_main:return
	selesai_main=true
	if k==20 and not ok:
		w.dunia.pantau_daya([0,0,0,0],butuh,0)
	set_process_input(false)
	if ok:
		pesan="Berhasil! Pekerjaan tersimpan."
		await get_tree().create_timer(.45).timeout
	selesai.emit(ok)

func ikon(p,i):
	if k==2:
		match i%tujuan.size():
			0:
				draw_circle(p,15,Color("e47735"))
				draw_line(p,p+Vector2(9,-21),HIJAU,5)
			1:
				kotak(Rect2(p-Vector2(12,13),Vector2(24,29)),Color("42aadd"),6)
				kotak(Rect2(p-Vector2(7,20),Vector2(14,8)),TINTA,2)
			2:
				kotak(Rect2(p-Vector2(19,14),Vector2(38,29)),Color.WHITE,2)
				for j in 4:draw_line(p+Vector2(-13,-8+j*5),p+Vector2(13,-8+j*5),TINTA,2)
			3:
				kotak(Rect2(p-Vector2(12,16),Vector2(24,33)),Color("788896"),4)
				draw_line(p-Vector2(12,12),p+Vector2(12,-12),Color.WHITE,3)
	elif k==18:
		for j in 8:
			var a=j*TAU/8+putar[i]*.4
			draw_line(p,p+Vector2.RIGHT.rotated(a)*19,Color("607982"),7)
		draw_circle(p,14,Color("859497"))
		draw_circle(p,6,TINTA)
	elif k==5:
		for j in 3:kotak(Rect2(p+Vector2(-27,-13+j*10),Vector2(54,9)),Color("ab6331"),2)
	else:
		kotak(Rect2(p-Vector2(14,17),Vector2(28,34)),KREM,3)
		for j in 3:draw_line(p+Vector2(-10,-9+j*8),p+Vector2(10,-9+j*8),HIJAU,3)
