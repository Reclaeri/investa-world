extends Control

signal selesai(ok:bool)
const TINTA=Color("143846")
const KREM=Color("fff5d7")
const EMAS=Color("ffd15c")
const HIJAU=Color("76f6ba")
const JUDUL={6:"Taman warga",11:"Kamera bukti",16:"Servis surya"}
var w
var d
var k:int
var lama:Camera3D
var cam:=Camera3D.new()
var alas:=Node3D.new()
var aktif:=false
var tahan:=false
var skala:=1.0
var petunjuk:=""
var fase:=0
var alat:Node3D
var target=[]
var status=[]
var jumlah:=0
var posisi:=Vector2.ZERO
var waktu:=0.0
var air=[]
var tanaman: Array[Node3D] = []
const TAHAP_TANAMAN = [
	["05_Sunflower_Seed.glb", "06_Sunflower_Sprout.glb", "07_Sunflower_Young.glb", "08_Sunflower_Mature.glb"],
	["09_Tomato_Seed.glb", "10_Tomato_Sprout.glb", "11_Tomato_Young.glb", "12_Tomato_Mature.glb"],
	["13_Lettuce_Seed.glb", "14_Lettuce_Sprout.glb", "15_Lettuce_Young.glb", "16_Lettuce_Mature.glb"],
]
var fokus:=-1
var putar_bidik := Vector2.ZERO
var kilat := 0.0
var bidang:Node3D
var modul:Node3D
var sudut:=0.34
var optimal:=0.48
var asal_modul:=Vector3(0,0.21,1.57)
var soket:=Vector3(2.37,.15,-1.35)
var lampu:=OmniLight3D.new()
var ujung_sekop := Vector3.ZERO
var sekop_aktif := false
var memotret := false

func mulai(desa,id_tugas):
	w=desa
	d=w.dunia
	k=id_tugas
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	lama=get_viewport().get_camera_3d()
	add_child(cam)
	add_child(alas)
	alas.add_child(lampu)
	lampu.position=Vector3(0,4,2)
	lampu.omni_range=10
	lampu.light_energy=1.15
	var dari:Vector3
	var lihat:Vector3
	w.penanda.hide()
	w.barang.hide()
	match k:
		6:
			alas.position=Vector3(-20,0,10)
			dari=Vector3(0,4.5,4.5)
			lihat=Vector3(0,.2,.18)
			kebun()
		11:
			alas.position=Vector3(15,2,5.22)
			dari=Vector3(0,0,5.7)
			lihat=Vector3.ZERO
			d.berita[1].hide()
			poster()
		16:
			bidang=d.surya[0]
			bidang.rotation.x=sudut
			alas.global_transform=bidang.global_transform
			dari=Vector3(0,7.5,3.1)
			lihat=Vector3.ZERO
			d.meter[0].hide()
			panel()
	cam.global_transform=lama.global_transform
	cam.fov=lama.fov
	cam.make_current()
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(cam,"global_transform",Transform3D(Basis.IDENTITY,alas.position+dari).looking_at(alas.position+lihat),.54)
	var lebar_bidik := .9 if k == 11 else 1.65
	var fov_awal := rad_to_deg(2.0*atan(tan(deg_to_rad(23.0))*maxf(1.0,lebar_bidik*size.y/maxf(1.0,size.x))))
	tw.tween_property(cam,"fov",fov_awal,.54)
	tw.tween_property(w.badan,"bungkuk",.55 if k==6 else .16,.4)
	await tw.finished
	w.badan.hide()
	aktif=true
	if k == 11 and fokus < 0:
		await tutup(true)
		return
	posisi=size*.5
	queue_redraw()

func kebun():
	fase = -1
	jumlah=2+w.jenjang
	d.b(Vector3(0,.07,0),Vector3(6,.18,1.9),"845332",false,alas)
	for s in [-1,1]:
		d.b(Vector3(0,.18,s*.96),Vector3(6.2,.32,.12),"bb7f4b",false,alas)
		d.b(Vector3(3*s,.18,0),Vector3(.13,.32,2),"bb7f4b",false,alas)
	for i in jumlah:
		var p=Vector3((i-(jumlah-1)*.5)*5.6/jumlah,.16,0)
		var tanah=d.bulat(p,Vector3(1.15,.28,1.15),"b9854c",alas)
		target.append(tanah)
		status.append(0.0)
		tanaman.append(null)
	for i in 15:
		var a=d.bulat(Vector3.ZERO,Vector3(.055,.12,.055),"6ae5ff",alas)
		a.hide()
		air.append(a)
	peralatan()

func peralatan():
	if alat:alat.queue_free()
	var berkas=["karung_pakan","gembor"]
	if fase == -1 or fase == 3:
		alat=preload("res://scripts/nature/aset_misi.gd").buat(alas,"Investakidz_Gardening_Kit/01_Hand_Shovel.glb",Vector3.ZERO,1.55)
		petunjuk = "Geser sekop maju-mundur untuk menggali." if fase == -1 else "Dorong tanah kembali ke setiap lubang sebelum menyiram."
		alat.hide()
		return
	if fase==1:
		alat=Node3D.new()
		alas.add_child(alat)
		var tanaman_aktif = status.find(0.0)
		buat_bibit(alat, Vector3.ZERO, maxi(tanaman_aktif, 0), 0, 6.5)
	elif fase==0:
		alat=preload("res://scripts/nature/aset_misi.gd").buat(alas,"Investakidz_Gardening_Kit/03_Compost_Bucket.glb",Vector3.ZERO,1.5)
	else:
		alat=load("res://aset/kindness/properti/"+berkas[1]+".glb").instantiate()
		alas.add_child(alat)
		alat.rotation.y=PI
		alat.scale=Vector3.ONE*.76
	alat.hide()
	petunjuk=["Geser wadah kompos di atas setiap lingkaran.","Seret satu bibit dari baki ke setiap lubang.","Geser gembor di atas bibit sampai lingkaran air penuh."][fase]

func buat_bibit(induk: Node3D, posisi: Vector3, petak: int, tahap_tumbuh: int, skala_model: float) -> Node3D:
	var varietas = petak % TAHAP_TANAMAN.size()
	return preload("res://scripts/nature/aset_misi.gd").buat(induk,
		"Investakidz_Gardening_Kit/" + TAHAP_TANAMAN[varietas][tahap_tumbuh], posisi, skala_model)

func tumbuhkan(petak: int, tahap_tumbuh: int):
	if is_instance_valid(tanaman[petak]):
		tanaman[petak].hide()
		tanaman[petak].queue_free()
	tanaman[petak] = buat_bibit(alas, target[petak].position + Vector3.UP * .12, petak, tahap_tumbuh, 2.25)

func poster():
	petunjuk="Seret pandangan atau pakai panah untuk membidik. Tekan Foto atau Spasi."
	var data=[["Tanggal","9 Mei","12 Mei"],["Tempat","Dermaga","Taman Warga"],["Sumber","Pesan anonim","Panitia"],["Tahun foto","2023","2026"]]
	jumlah=2+w.jenjang
	var urutan=range(jumlah)
	urutan.shuffle()
	for i in jumlah:
		var id=urutan[i]
		var p=Vector3((i%2-.5)*3.2,.59-floori(i/2.0)*1.25 if jumlah>2 else 0,0)
		var kotak=d.b(p,Vector3(3.02,1.13,.08),"24636e",false,alas)
		var label=Label3D.new()
		label.text=data[id][0]+"\n"+data[id][1]
		label.font_size=44
		label.pixel_size=.009
		label.outline_size=7
		label.position.z=.06
		kotak.add_child(label)
		kotak.set_meta("isi",data[id])
		kotak.set_meta("id_bukti",id)
		target.append(kotak)
		status.append(1 if id in w.foto_perbedaan else 0)
		if status.back() == 1:
			kotak.material_override.albedo_color = Color("24835c")
	fokus=status.find(0)

func panel():
	petunjuk="Tekan dan usap debu sampai seluruh sel bersih."
	jumlah=8+4*w.jenjang
	bidang.material_override.albedo_color=Color("2748a5")
	for i in jumlah:
		var p=Vector3((i%4-1.5)*1.35,.145,(floori(i/4.0)-(1+w.jenjang)*.5)*.87)
		p.x+=randf_range(-.11,.11)
		p.z+=randf_range(-.06,.06)
		var noda=d.bulat(p,Vector3(.98,.055,.69),"c19767",alas)
		for j in 4:
			d.bulat(Vector3(cos(j*1.8)*.38,.05,sin(j*1.8)*.34),Vector3(.52,.8,.6),"b28e66",noda)
		target.append(noda)
		status.append(0.0)
	alat=preload("res://scripts/nature/aset_misi.gd").buat(alas,"Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Technician_Workshop/03_Solar_Panel_Cleaning_Brush.glb",Vector3.ZERO,2.0)
	if alat==null:
		alat=Node3D.new()
		alas.add_child(alat)
		d.b(Vector3.ZERO,Vector3(.86,.1,.32),"fff2ca",false,alat)
	alat.hide()
	modul=Node3D.new()
	alas.add_child(modul)
	modul.position=asal_modul
	d.b(Vector3.ZERO,Vector3(.78,.17,.57),"ffb839",false,modul)
	for j in 3:d.b(Vector3(j*.19-.19,.11,0),Vector3(.11,.06,.42),"22475f",false,modul)
	modul.hide()
	optimal=[.48,.32,.58][w.jenjang]

func layar(p:Vector3)->Vector2:
	return cam.unproject_position(alas.to_global(p))

func lokal(p:Vector2,y:float):
	var n=alas.global_basis.y
	var q=Plane(n,alas.to_global(Vector3.UP*y)).intersects_ray(cam.global_position,cam.project_ray_normal(p))
	return alas.to_local(q) if q!=null else Vector3.ZERO

func _process(dt):
	if not aktif:return
	skala=minf(size.x/1024,size.y/620)
	waktu+=dt
	queue_redraw()
	if k==11:
		kilat = move_toward(kilat, 0.0, dt * 5.0)
		if not memotret:
			geser_kamera(Vector2(Input.get_axis("ui_left","ui_right"),Input.get_axis("ui_up","ui_down")) * dt * .7)
		return
	if k==16:
		if fase==0 and tahan:
			alat.position=lokal(posisi,.24)
			for i in jumlah:
				if status[i]>=1:continue
				if alat.position.distance_to(target[i].position)<.77:
					status[i]=minf(1,status[i]+dt*4.2)
					target[i].scale=Vector3(.98,.055,.69)*maxf(.01,1-status[i])
					if status[i]>=1:
						target[i].hide()
						w.bunyi([665])
			if lengkap():
				berhenti()
				modul.show()
				fase=1
				petunjuk="Seret modul kuning ke dudukan yang ditandai."
		return
	if not tahan:return
	var q=lokal(posisi,.24).clamp(Vector3(-3.3,0,-1.15),Vector3(3.3,1,1.4))
	alat.position=q+Vector3(.32,.28,.26)
	if fase == -1 or fase == 3:
		kerja_tanah(q)
		return
	alat.rotation.z=-.62 if fase==0 else 0.0
	if fase==1:alat.position=q
	if fase==2:alat.rotation.x=-.5
	for j in air.size():
		var f=fposmod(waktu*2+j/15.0,1.0)
		air[j].visible=fase!=1
		air[j].position=alat.position.lerp(q,f)+Vector3(sin(j*3)*.17,.2*sin(f*PI),cos(j)*.16)
		air[j].material_override.albedo_color=Color("78eaff" if fase==2 else "78512e")
	for i in jumlah:
		if status[i]>=1 or fase==1:continue
		if q.distance_to(target[i].position)<.63:
			var sebelum: float = status[i]
			status[i]=minf(1,status[i]+dt*(1.9 if fase==0 else 1.35))
			if fase==2 and sebelum < .5 and status[i] >= .5:
				tumbuhkan(i, 2)
			target[i].material_override.albedo_color=Color("b9854c" if fase==0 else "704328").lerp(Color("704328" if fase==0 else "482d21"),status[i])
			if status[i]>=1:
				w.bunyi([620+i*55])
				if fase==2:
					tumbuhkan(i, 3)
	if lengkap():berikut()

func kerja_tanah(q: Vector3):
	var jarak := q.distance_to(ujung_sekop) if sekop_aktif else 0.0
	ujung_sekop = q
	sekop_aktif = true
	alat.rotation.z = sin(waktu * 9.0) * 0.22 - 0.40
	if jarak < 0.008:
		return
	for i in jumlah:
		if status[i] >= 1.0 or q.distance_to(target[i].position) > .62:
			continue
		status[i] = minf(1.0,status[i] + minf(.15,jarak) * 2.2)
		target[i].scale.y = lerpf(.28,.09,status[i]) if fase == -1 else lerpf(.14,.24,status[i])
		target[i].material_override.albedo_color = Color("b9854c").lerp(Color("553521"),status[i] if fase == -1 else 1.0-status[i])
		if status[i] >= 1.0:
			w.bunyi([420,625])
	if lengkap():
		berikut()

func lengkap():
	return status.all(func(x):return x>=1)

func berikut():
	berhenti()
	if fase==2:
		tutup(true)
		return
	fase = 3 if fase == 1 else 2 if fase == 3 else fase + 1
	status.fill(0.0)
	peralatan()

func berhenti():
	tahan=false
	sekop_aktif = false
	if alat:alat.hide()
	for a in air:a.hide()

func label(p:Vector2,s:String,lebar:float,warna=TINTA):
	var r=Rect2(p-Vector2(lebar,44)*skala*.5,Vector2(lebar,44)*skala)
	var gaya=StyleBoxFlat.new()
	gaya.bg_color=warna
	gaya.set_corner_radius_all(14)
	draw_style_box(gaya,r)
	draw_string(ThemeDB.fallback_font,r.position+Vector2(0,29*skala),s,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,roundi(18*skala),KREM)

func baki():return Vector2(size.x*.5,size.y-41*skala)
func daya():return clampi(100-roundi(absf(sudut-optimal)*175),0,100)

func geser_kamera(gerak: Vector2):
	putar_bidik = (putar_bidik - gerak).clamp(Vector2(-.56,-.35),Vector2(.56,.35))
	cam.rotation = Vector3(putar_bidik.y,putar_bidik.x,0)

func bidikan_tepat() -> bool:
	if fokus < 0:
		return false
	var titik: Vector3 = target[fokus].global_position
	return not cam.is_position_behind(titik) and cam.unproject_position(titik).distance_to(size*.5) < minf(size.x,size.y)*.08

func bingkai_kamera() -> Rect2:
	var ukuran := Vector2(840,385)*skala
	return Rect2((size-ukuran)*.5,ukuran)

func gambar_bidikan():
	var bingkai := bingkai_kamera()
	var pusat := bingkai.get_center()
	var gelap := Color("0b1724e8")
	draw_rect(Rect2(0,0,size.x,bingkai.position.y),gelap)
	draw_rect(Rect2(0,bingkai.end.y,size.x,size.y-bingkai.end.y),gelap)
	draw_rect(Rect2(0,bingkai.position.y,bingkai.position.x,bingkai.size.y),gelap)
	draw_rect(Rect2(bingkai.end.x,bingkai.position.y,size.x-bingkai.end.x,bingkai.size.y),gelap)
	var warna := HIJAU if bidikan_tepat() else KREM
	for x in [-1,1]:
		for y in [-1,1]:
			var sudut_bingkai := pusat + bingkai.size*.5*Vector2(x,y)
			draw_line(sudut_bingkai,sudut_bingkai-Vector2(x*28,0)*skala,warna,3*skala,true)
			draw_line(sudut_bingkai,sudut_bingkai-Vector2(0,y*28)*skala,warna,3*skala,true)
	draw_line(pusat-Vector2(13,0)*skala,pusat+Vector2(13,0)*skala,warna,2*skala)
	draw_line(pusat-Vector2(0,13)*skala,pusat+Vector2(0,13)*skala,warna,2*skala)
	if kilat > 0.0:
		draw_rect(bingkai,Color(1.0,1.0,1.0,kilat))
	var data=target[fokus].get_meta("isi")
	label(Vector2(pusat.x,34*skala),petunjuk,799)
	label(Vector2(pusat.x,88*skala),"Arsip resmi   •   "+data[0]+"   -   "+data[2],480)
	label(Vector2(60,34)*skala,"%d / %d"%[status.count(1),jumlah],92)
	label(Vector2(size.x-59*skala,34*skala),"Keluar",98)
	draw_circle(baki(),28*skala,warna)
	draw_arc(baki(),35*skala,0,TAU,48,warna,2*skala,true)
	draw_string(ThemeDB.fallback_font,baki()+Vector2(48,6)*skala,"FOTO",HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(18*skala),KREM)

func _draw():
	if not aktif:return
	if k==11:
		if fokus >= 0 and not memotret:
			gambar_bidikan()
		return
	var pusat=size.x*.5
	label(Vector2(pusat,34*skala),petunjuk,799)
	label(Vector2(size.x-59*skala,34*skala),"Keluar",98)
	label(Vector2(60,34)*skala,"%d / %d"%[status.filter(func(x):return x>=1).size(),jumlah],92)
	if k==6 or fase==0:
		for i in jumlah:
			if status[i]>=1:continue
			var p=layar(target[i].position)
			draw_arc(p,44*skala,0,TAU,40,Color("ffe89ca0"),3*skala,true)
			if status[i]>0:draw_arc(p,44*skala,-PI/2,TAU*status[i]-PI/2,40,HIJAU,6*skala,true)
	if k==6 and (fase == -1 or fase == 3):
		label(baki(),"Gali tanah" if fase == -1 else "Tutup lubang",250,Color("15796a"))
	elif k==6:
		label(baki(),["1   •   Kompos","2   •   Seret bibit ini","3   •   Siram"][fase],250,Color("15796a"))
	elif fase==1:
		draw_arc(layar(soket),53*skala,0,TAU,40,HIJAU,5*skala,true)
	elif fase==2:
		var a=baki()-Vector2(250,0)*skala
		draw_line(a,a+Vector2(338,0)*skala,TINTA,18*skala)
		draw_circle(a+Vector2(338*(sudut-.1)/.6,0)*skala,17*skala,EMAS)
		label(baki()+Vector2(222,0)*skala,"Kunci  •  %d%%"%daya(),208,Color("16745c"))

func _input(e):
	if not aktif or memotret or (k == 11 and lengkap()):return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if k == 11 and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		foto()
		return
	if not (e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag):return
	get_viewport().set_input_as_handled()
	posisi=e.position
	var tekan=e is InputEventMouseButton or e is InputEventScreenTouch
	if tekan:
		if e is InputEventMouseButton and e.button_index!=1:return
		if e.pressed:
			if posisi.x>size.x-112*skala and posisi.y<62*skala:
				tutup(false)
				return
			if k==11 and posisi.distance_to(baki())<55*skala:
				foto()
				return
			if k==16 and fase==2 and posisi.x>baki().x+115*skala and absf(posisi.y-baki().y)<43*skala:
				if daya()>=95:tutup(true)
				else:petunjuk="Geser sudut perlahan sampai daya uji minimal 95%."
				return
			tahan=true
			if k==6 and fase==1:tahan=posisi.distance_to(baki())<130*skala
			if k==16 and fase==1:tahan=posisi.distance_to(layar(modul.position))<77*skala
			if k==16 and fase==2:tahan=absf(posisi.y-baki().y)<46*skala
			if alat and tahan:alat.visible=k==6 or fase==0
		else:
			if tahan:lepas()
			berhenti()
			return
	if not tahan:return
	if k==11 and (e is InputEventMouseMotion or e is InputEventScreenDrag):
		geser_kamera(e.relative * (.0035 / maxf(skala,.3)))
	if k==16 and fase==1:modul.position=lokal(posisi,.23)
	if k==16 and fase==2:
		sudut=.1+.6*clampf(((posisi.x-baki().x)/skala+250)/338,0,1)
		bidang.rotation.x=sudut
		alas.rotation.x=sudut

func lepas():
	if k==6 and fase==1:
		for i in jumlah:
			if status[i]==0 and posisi.distance_to(layar(target[i].position))<72*skala:
				tumbuhkan(i, 0)
				status[i]=1
				w.bunyi([590,740])
				if lengkap():berikut()
				else:peralatan()
				return
	if k==16 and fase==1:
		if posisi.distance_to(layar(soket))<70*skala:
			modul.position=soket
			w.bunyi([600,910])
			fase=2
			petunjuk="Geser pengatur sudut hingga daya uji minimal 95%, lalu kunci."
		else:modul.position=asal_modul

func foto():
	if not aktif or memotret or lengkap():
		return
	if not bidikan_tepat():
		petunjuk="Arahkan tanda bidik ke tengah tulisan yang berbeda dari arsip."
		w.bunyi([220])
		return
	memotret = true
	queue_redraw()
	var papan: Node3D = target[fokus]
	var id: int = papan.get_meta("id_bukti")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var layar_foto := get_viewport().get_texture().get_image()
		if layar_foto != null and not layar_foto.is_empty():
			var rasio := Vector2(layar_foto.get_size()) / size
			var kiri := cam.unproject_position(papan.to_global(Vector3(-1.52,.58,.05))) * rasio
			var kanan := cam.unproject_position(papan.to_global(Vector3(1.52,-.58,.05))) * rasio
			var area := Rect2i(Vector2i(kiri),Vector2i(kanan-kiri)).intersection(Rect2i(Vector2i.ZERO,layar_foto.get_size()))
			if area.has_area():
				var hasil := layar_foto.get_region(area)
				hasil.resize(320,160,Image.INTERPOLATE_BILINEAR)
				w.gambar_perbedaan[id] = hasil.save_jpg_to_buffer(.78)
	status[fokus]=1
	if id not in w.foto_perbedaan:
		w.foto_perbedaan.append(id)
		w.simpan()
	target[fokus].material_override.albedo_color=Color("24835c")
	w.bunyi([950,680])
	memotret = false
	kilat = .8
	if lengkap():
		await get_tree().create_timer(.14).timeout
		tutup(true)
		return
	fokus=status.find(0)
	petunjuk="Bukti tersimpan. Cari perbedaan berikutnya dan ambil foto."

func tutup(ok):
	if not aktif:return
	aktif=false
	berhenti()
	queue_redraw()
	if ok:await get_tree().create_timer(.44).timeout
	if k==16:
		if not ok:
			bidang.rotation.x=.34
			bidang.material_override.albedo_color=Color("88674a")
		d.meter[0].show()
	if k==11:d.berita[1].show()
	alas.hide()
	w.penanda.show()
	w.badan.show()
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(cam,"global_transform",lama.global_transform,.44)
	tw.tween_property(cam,"fov",lama.fov,.44)
	tw.tween_property(w.badan,"bungkuk",0.0,.44)
	await tw.finished
	lama.make_current()
	selesai.emit(ok)
