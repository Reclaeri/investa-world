extends Control

signal selesai(ok:bool)
const HIJAU = Color("164638")
const KREM = Color("fff4d4")
const EMAS = Color("ffd071")
const HEWAN = ["Sapi","Kambing","Ayam"]
const BAHAN = ["Rumput","Daun","Jagung"]
const TUGAS = {
	"Pupuk":"Pilih bahan untuk menyuburkan tanah",
	"Gembor":"Pilih alat untuk menyiram tanaman",
	"Palu":"Pilih alat untuk memaku pagar",
	"Keranjang":"Pilih wadah untuk menampung jeruk"
}
var desa
var mode:String
var perlu:String
var asal:Camera3D
var kamera:=Camera3D.new()
var lokasi:=Node3D.new()
var benda: Array = []
var nama: Array = []
var terisi: Array = []
var tujuan: Array = []
var seret:=-1
var skor:=0
var target:=1
var siap:=false
var pesan:=""
var petunjuk:=""
var skala:=1.0
var wadah:=Node3D.new()
var jeruk:=Node3D.new()
var arah:=0.0
var kecepatan:=0.0
var tunggu:=0.0
var waktu:=0.0
var jatuh:=false

static func anyam(w,induk):
	for i in 16:
		var a = TAU*i/16
		var papan = w.balok(Vector3(sin(a)*0.55,0.38,cos(a)*0.55),Vector3(0.208,0.72,0.09),Color("d59954").darkened(0.09*(i%2)),false,induk)
		papan.rotation.y = a
	for y in [0.13,0.65]:
		var ring = MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.rings = 20
		ring.mesh.ring_segments = 6
		ring.mesh.inner_radius = 0.55
		ring.mesh.outer_radius = 0.635
		ring.material_override = StandardMaterial3D.new()
		ring.material_override.albedo_color = Color("794326")
		ring.position.y = y
		induk.add_child(ring)
	w.balok(Vector3(0,0.1,0),Vector3(0.84,0.12,0.84),Color("74432c"),false,induk)

func mulai(w,b,jenis):
	desa=w
	mode=jenis
	perlu=b.nama
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	asal=get_viewport().get_camera_3d()
	add_child(lokasi)
	add_child(kamera)
	kamera.global_transform=asal.global_transform
	kamera.fov=asal.fov
	kamera.make_current()
	w.hadap(b.node.position)
	var posisi:=Vector3(0,5.9,3.2)
	var fokus:=Vector3(0,1,0)
	if mode=="panen":
		lokasi.position=b.node.position
		lokasi.rotation.y=PI
		posisi=Vector3(0,2.9,7.2)
		fokus=Vector3(0,2.1,0)
		pohon()
	else:
		lokasi.global_transform=b.lumbung.global_transform
		lokasi.translate_object_local(Vector3(0,0,-1.55))
		meja()
	var akhir:=Transform3D(Basis.IDENTITY,lokasi.to_global(posisi)).looking_at(lokasi.to_global(fokus))
	var tw:=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(kamera,"global_transform",akhir,0.52)
	tw.tween_property(kamera,"fov",44.0,0.52)
	tw.tween_property(w.badan,"bungkuk",0.52,0.38)
	await tw.finished
	w.badan.hide()
	siap=true

func meja():
	desa.balok(Vector3(0,0.88,0),Vector3(6,0.2,3.3),Color("925330"),false,lokasi)
	for i in 9:
		desa.balok(Vector3(0,1,(i-4)*0.36),Vector3(6,0.08,0.35),Color("bb7943").darkened(0.05*(i%3)),false,lokasi)
	if mode=="pilah":
		target=3
		petunjuk="Seret pakan ke wadah sesuai pesanan ternak"
		nama=BAHAN.duplicate()
	else:
		petunjuk=TUGAS[perlu]
		nama=[perlu,"Tali","Gembor" if perlu!="Gembor" else "Palu"]
	nama.shuffle()
	if nama==BAHAN:
		nama=["Jagung","Rumput","Daun"]
	for i in 3:
		var x:float=(i-1)*1.88
		var barang:=Node3D.new()
		lokasi.add_child(barang)
		benda.append(barang)
		barang.position=Vector3(x,1.06,0.85 if mode=="pilah" else 0)
		if mode=="pilah":
			var p:=Vector3(x,1.08,-0.81)
			tujuan.append(p)
			desa.balok(p,Vector3(1.55,0.08,1.15),Color("58351d"),false,lokasi)
			for s in [-1,1]:
				desa.balok(p+Vector3(0,0.16,s*0.56),Vector3(1.58,0.32,0.08),Color("e7b373"),false,lokasi)
				desa.balok(p+Vector3(s*0.76,0.16,0),Vector3(0.08,0.32,1.17),Color("ca8c4b"),false,lokasi)
			pakan(barang,nama[i])
		elif nama[i]=="Keranjang":
			anyam(desa,barang)
		else:
			var aset=desa.ASET["Pakan" if nama[i]=="Pupuk" else nama[i]]
			var model=load(aset[0]).instantiate()
			model.scale=Vector3.ONE*aset[1]
			barang.add_child(model)

func pakan(induk,bahan):
	for i in 16:
		var p:=Vector3(randf_range(-0.43,0.43),0.1+randf()*0.13,randf_range(-0.22,0.22))
		if bahan=="Rumput":
			desa.balok(p,Vector3(0.075,0.05,0.72),Color("87bc36").darkened(0.15*(i%3)),false,induk).rotation.y=randf_range(-0.25,0.25)
		elif bahan=="Daun":
			var daun=desa.bola(p,0.24,Color("379750").lightened(0.09*(i%3)),induk)
			daun.scale=Vector3(0.58,0.22,1.3)
			daun.rotation.y=randf()*PI
		else:
			desa.bola(p,0.102,Color("ffb421").lightened(0.12*(i%3)),induk)

func pohon():
	target=3+desa.jenjang
	petunjuk="Geser keranjang dengan mouse, sentuhan, atau tombol panah"
	lokasi.add_child(wadah)
	anyam(desa,wadah)
	lokasi.add_child(jeruk)
	desa.bola(Vector3.ZERO,0.23,Color("ff8a0b"),jeruk)
	desa.bola(Vector3(0.12,0.24,0),0.11,Color("6baf32"),jeruk).scale=Vector3(1.6,0.48,0.7)
	berikut()

func berikut():
	waktu=0
	jatuh=false
	kecepatan=0
	var x:=randf_range(0.85,2.28)*(-1 if jeruk.position.x>=0 else 1)
	jeruk.position=Vector3(x,3.68,0)
	jeruk.show()

func _process(delta):
	if not siap:return
	skala=minf(size.x/960,size.y/600)
	queue_redraw()
	if mode!="panen":return
	var tombol:=Input.get_axis("ui_left","ui_right")
	if tombol!=0:arah=clampf(arah+tombol*delta*5.8,-2.65,2.65)
	wadah.position.x=move_toward(wadah.position.x,arah,delta*6.6)
	if tunggu>0:
		tunggu-=delta
		if tunggu<=0:berikut()
		return
	waktu+=delta
	if not jatuh:
		jeruk.rotation.z=sin(waktu*26)*0.32
		if waktu>0.86-desa.jenjang*0.14:jatuh=true
		return
	kecepatan+=delta*(6.8+desa.jenjang*1.7)
	var sebelum:=jeruk.position.y
	jeruk.position.y-=delta*kecepatan
	if jeruk.position.y<=0.88 and absf(jeruk.position.x-wadah.position.x)<0.61 and sebelum>0.55:
		jeruk.hide()
		var a:=TAU*skor/target
		desa.bola(Vector3(0.32*cos(a),0.56,0.32*sin(a)),0.21,Color("ff9425"),wadah)
		tunggu=0.38
		nilai()
	elif jeruk.position.y<=0.22:
		jeruk.position.y=0.22
		pesan="Jeruk jatuh. Perhatikan buah yang bergoyang."
		tunggu=0.55

func nilai():
	skor+=1
	desa.bunyi([520+skor*45])
	pesan="Tepat!"
	if skor>=target:
		pesan={"pilah":"Pakan siap diantar ke kandang","ambil":"Perlengkapan siap dibawa","panen":"Keranjang penuh! Saatnya mengantar jeruk"}[mode]
		tutup(true)

func layar(p:Vector3)->Vector2:
	return kamera.unproject_position(lokasi.to_global(p))

func label(teks:String,p:Vector2,lebar:float,warna:=HIJAU):
	var r:=Rect2(p-Vector2(lebar,37)*skala/2,Vector2(lebar,37)*skala)
	var gaya:=StyleBoxFlat.new()
	gaya.bg_color=warna
	gaya.set_corner_radius_all(roundi(12*skala))
	draw_style_box(gaya,r)
	draw_string(ThemeDB.fallback_font,Vector2(r.position.x,p.y+6*skala),teks,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,roundi(17*skala),KREM)

func _draw():
	if not siap and skor<target:return
	label("%d / %d"%[skor,target],Vector2(62,34)*skala,92)
	label(petunjuk,Vector2(size.x/2,34*skala),640)
	label("Batal",Vector2(size.x-62*skala,34*skala),92)
	if pesan!="":label(pesan,Vector2(size.x/2,size.y-38*skala),480)
	if mode=="panen":
		if not jatuh and jeruk.visible:
			draw_arc(layar(jeruk.position),skala*(28+3*sin(waktu*16)),0,TAU,48,EMAS,3*skala,true)
		return
	for i in 3:
		if mode=="pilah":
			label(HEWAN[i]+" • "+BAHAN[i] if not terisi.has(i) else HEWAN[i]+" siap",layar(tujuan[i]+Vector3(0,0.48,-0.41)),164)
		if benda[i].visible and i!=seret:
			label(nama[i],layar(benda[i].position+Vector3.BACK*0.63),120,Color("673e22"))

func _input(e):
	if not siap:return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if not (e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag):return
	var p:Vector2=e.position
	var klik:=e is InputEventMouseButton or e is InputEventScreenTouch
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:return
	get_viewport().set_input_as_handled()
	if klik and e.pressed and p.x>size.x-120*skala and p.y<60*skala:
		tutup(false)
		return
	if mode=="panen":
		var tengah:=layar(Vector3(0,0.6,0)).x
		arah=clampf((p.x-tengah)/(layar(Vector3(1,0.6,0)).x-tengah),-2.65,2.65)
	elif klik and e.pressed and seret<0:
		for i in 3:
			if not benda[i].visible:continue
			var jarak:Vector2=(p-layar(benda[i].position)).abs()/skala
			var label_pos:=layar(benda[i].position+Vector3.BACK*0.63)
			var di_label:=Rect2(label_pos-Vector2(60,20)*skala,Vector2(120,40)*skala).has_point(p)
			if di_label or (jarak.x<96 and jarak.y<90):
				if mode=="pilah":
					seret=i
				elif nama[i]==perlu:
					create_tween().tween_property(benda[i],"position:y",1.65,0.35)
					nilai()
				else:pesan="Coba alat lain. Perhatikan fungsinya."
				break
	elif seret>=0:
		var sinar:=kamera.project_ray_normal(p)
		var titik=Plane(Vector3.UP,1.44).intersects_ray(kamera.global_position,sinar)
		if titik!=null:benda[seret].position=lokasi.to_local(titik)
		if klik and not e.pressed:
			var id:=BAHAN.find(nama[seret])
			var selisih:Vector2=(p-layar(tujuan[id]+Vector3.UP*0.2)).abs()/skala
			var benar:=selisih.x<100 and selisih.y<90
			var kembali:=Vector3((seret-1)*1.88,1.06,0.85)
			var barang=benda[seret]
			seret=-1
			if benar:
				terisi.append(id)
				barang.position=tujuan[id]+Vector3.UP*0.08
				nilai()
			else:
				barang.position=kembali
				pesan="Cek lagi nama pakan pada wadah."

func tutup(ok:bool):
	siap=false
	queue_redraw()
	if ok:await get_tree().create_timer(0.65).timeout
	hide()
	lokasi.hide()
	desa.badan.show()
	var tw:=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(kamera,"global_transform",asal.global_transform,0.4)
	tw.tween_property(kamera,"fov",asal.fov,0.4)
	tw.tween_property(desa.badan,"bungkuk",0.0,0.4)
	await tw.finished
	asal.make_current()
	selesai.emit(ok)
