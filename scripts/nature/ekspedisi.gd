extends Control
signal selesai(ok:bool)
const NAVY=Color("143846")
const KRIM=Color("fff4d8")
const EMAS=Color("ffd565")
const TOSKA=Color("178676")
var w
var k:int
var skala:=1.0
var asal:=Vector2.ZERO
var waktu:=0.0
var aktif:=true
var pesan:String
var sasaran:=0
var skor:=0
var kamera:=Camera3D.new()
var sebelumnya:Camera3D
var air:=Node3D.new()
var jaring:=Node3D.new()
var botol=[]
var keping=[]
var ambil:=-1
var posisi:=Vector2.ZERO
var arah:=0.0
var fokus:=0.0
var kapal=[]
var pegang:=false

func mulai(desa):
	w=desa
	k=w.tahap
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	sasaran=3+w.jenjang
	w.penanda.hide()
	if k==1:
		pesan="Geser jaring ke botol yang hanyut. Biarkan ikan berenang."
		kolam()
	elif k==8:
		pesan="Seret dua potongan untuk menukarnya. Sambungkan gambar poster asli."
		sasaran=4+w.jenjang*2
		keping=range(sasaran)
		keping.shuffle()
		if keping==range(sasaran):keping.reverse()
	else:
		pesan="Arahkan cahaya ke kapal kuning sampai kapalnya menjawab."
		for i in sasaran:kapal.append(-1.15+2.3*i/(sasaran-1))
		kapal.shuffle()

func kolam():
	add_child(air)
	add_child(kamera)
	sebelumnya=get_viewport().get_camera_3d()
	air.position=Vector3(-227,.12,-10)
	kamera.global_transform=sebelumnya.global_transform
	kamera.make_current()
	var tujuan=Transform3D(Basis.IDENTITY,air.position+Vector3(0,9,3.7)).looking_at(air.position)
	var tw=create_tween().set_parallel()
	tw.tween_property(kamera,"global_transform",tujuan,.5)
	tw.tween_property(kamera,"fov",49.,.5)
	air.add_child(jaring)
	for i in 20:
		var a=i*TAU/20
		w.dunia.b(Vector3(cos(a)*.77,.13,sin(a)*.77),Vector3(.1,.12,.26),"ffb63c",false,jaring).rotation.y=-a
	for i in 5:
		for sisi in [0,1]:
			var x=(i-2)*.25
			var s=Vector3(.026,.03,2*sqrt(.57-x*x))
			w.dunia.b(Vector3(x,.06,0).rotated(Vector3.UP,sisi*PI/2),s,"d8ffff",false,jaring).rotation.y=sisi*PI/2
	w.dunia.b(Vector3(0,.25,2.05),Vector3(.15,.17,2.8),"9f6332",false,jaring).rotation.x=-.12
	for i in 7:
		var n=Node3D.new()
		air.add_child(n)
		if i%3==2:
			w.dunia.bulat(Vector3.ZERO,Vector3(.85,.36,.46),"ef8842",n)
			for s in [-1,1]:w.dunia.bulat(Vector3(-.44,0,s*.12),Vector3(.36,.23,.24),"ffac35",n)
		else:
			w.dunia.bulat(Vector3.ZERO,Vector3(1.06,.48,.5),"e2f6ea",n)
			w.dunia.b(Vector3(.51,0,0),Vector3(.24,.21,.22),"e33938",false,n)
			w.dunia.b(Vector3(0,.03,0),Vector3(.3,.43,.48),"31a39f",false,n)
		n.position=Vector3(i*2.4-8,.2,(i%5-2)*1.17)
		botol.append(n)

func _process(dt):
	if not aktif:return
	skala=minf(size.x/1000.,size.y/600.)
	asal=(size-Vector2(1000,600)*skala)*.5
	waktu+=dt
	queue_redraw()
	if k==1:
		for i in botol.size():
			var n=botol[i]
			n.position.x+=dt*(1.05+.35*w.jenjang+.14*(i%3))
			if n.position.x>8:n.position.x=-8
			n.position.y=.18+.065*sin(waktu*3+i)
			n.rotation.y=.26*sin(waktu*2+i)
			if waktu<.62 or not pegang or n.position.distance_to(jaring.position)>.86:continue
			if i%3==2:
				n.position.x+=1.4
				pesan="Itu ikan. Cari botol putih bertutup merah."
			else:
				n.position.x=-9
				n.position.z=randf_range(-2.6,2.6)
				skor+=1
				w.bunyi([520,740])
				pesan="Bagus! Botol sudah masuk keranjang."
				if skor==sasaran:
					tutup(true)
					return
	elif k==21:
		arah=clampf(arah+Input.get_axis("ui_left","ui_right")*dt*1.5,-1.35,1.35)
		var tepat=absf(arah-kapal[skor])<.16-.025*w.jenjang
		fokus=clampf(fokus+dt*(1.4 if tepat else -2.),0,1)
		if fokus>=1.:
			skor+=1
			w.bunyi([870,640])
			fokus=0
			if skor==sasaran:tutup(true)

func kotak(r,c,rad=12):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(rad)
	draw_style_box(s,r)

func teks(p,s,u=19,c=KRIM):
	draw_string(ThemeDB.fallback_font,p-Vector2(440,-u*.36),s,HORIZONTAL_ALIGNMENT_CENTER,880,u,c)

func ubin(i):
	var n=int(sasaran*.5)
	var lebar=704./n
	return Rect2(148+lebar*(i%n),122+167*floori(float(i)/n),lebar-3,164)

func gambar(r,id):
	var n=int(sasaran*.5)
	var x=id%n
	var y=floori(float(id)/n)
	kotak(r,Color("78ced9") if y==0 else Color("71b462"),4)
	if y==0:
		draw_circle(r.position+Vector2(r.size.x*.5,85-x*14),30+x*5,EMAS if x==0 else Color("23755c"))
		kotak(Rect2(r.position+Vector2(r.size.x*.5-6,101-x*14),Vector2(12,63+x*14)),Color("976038"),2)
		var atas={2:["Festival","Hijau"],3:["Festival","Hijau","2026"],4:["Festi","val","Hijau","2026"]}
		teks(r.position+Vector2(r.size.x/2,23),atas[n][x],22,NAVY)
	else:
		for j in x+1:
			draw_circle(r.position+Vector2((j+1)*r.size.x/(x+2),42),12,EMAS)
		var bawah={2:["12 Mei","Taman Warga"],3:["12 Mei","Taman","Warga"],4:["12","Mei","Taman","Warga"]}
		teks(r.position+Vector2(r.size.x/2,129),bawah[n][x],23,NAVY)
	draw_line(r.position+Vector2(0,140-garis_poster(x,y)),r.position+Vector2(r.size.x,140-garis_poster(x+1,y)),KRIM,5)

func garis_poster(x,y):return x*16+38*y

func _draw():
	if not aktif:return
	if k!=1:draw_rect(Rect2(Vector2.ZERO,size),Color("102b3edb"))
	draw_set_transform(asal,0,Vector2.ONE*skala)
	kotak(Rect2(14,15,972,60),NAVY)
	teks(Vector2(485,45),pesan,18)
	kotak(Rect2(880,22,95,45),Color("a9423b"))
	teks(Vector2(928,44),"Keluar",17)
	if k==8:
		skor=0
		for i in sasaran:
			if keping[i]==i:skor+=1
			if i!=ambil:gambar(ubin(i),keping[i])
			else:kotak(ubin(i),NAVY)
		if ambil>=0:gambar(Rect2(posisi-ubin(ambil).size*.5,ubin(ambil).size),keping[ambil])
		teks(Vector2(500,492),"Petunjuk • Langit di atas, taman di bawah. Cocokkan garis putih.",18)
	elif k==21:
		var pusat=Vector2(500,475)
		for r in [128,216,312,350]:draw_arc(pusat,r,-2.93,-.21,72,Color("318496"),2)
		draw_colored_polygon(PackedVector2Array([pusat,pusat+Vector2.UP.rotated(arah-.13)*372,pusat+Vector2.UP.rotated(arah+.13)*372]),Color("fff99383"))
		for i in kapal.size():
			var p=pusat+Vector2.UP.rotated(kapal[i])*310
			var warna=EMAS if i==skor else (Color("61f4ab") if i<skor else Color("7693a6"))
			draw_colored_polygon(PackedVector2Array([p+Vector2(-31,-7),p+Vector2(31,-7),p+Vector2(17,11),p+Vector2(-19,11)]),warna)
			kotak(Rect2(p-Vector2(12,23),Vector2(24,15)),warna,3)
			if i==skor:draw_arc(p,41,-PI*.5,TAU*fokus-PI*.5,40,EMAS,6)
		draw_circle(pusat,23,EMAS)
		teks(Vector2(500,404),"Geser sinar atau gunakan tombol panah",17)
	kotak(Rect2(260,530,480,50),NAVY)
	teks(Vector2(500,555),["Botol","Potongan tepat","Kapal terhubung"][[1,8,21].find(k)]+"   %d / %d"%[skor,sasaran],20,EMAS)

func _input(e):
	if not aktif:return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if not (e is InputEventMouse or e is InputEventScreenTouch or e is InputEventScreenDrag):return
	get_viewport().set_input_as_handled()
	posisi=(e.position-asal)/skala
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e is InputEventMouseButton and e.button_index!=1:return
		pegang=e.pressed
		if pegang and Rect2(880,22,95,45).has_point(posisi):
			tutup(false)
			return
		if k==8:
			for i in sasaran:
				if not ubin(i).has_point(posisi):continue
				if pegang:ambil=i
				elif ambil>=0:
					var lama=keping[i]
					keping[i]=keping[ambil]
					keping[ambil]=lama
					w.bunyi([540])
					if keping==range(sasaran):
						ambil=-1
						skor=sasaran
						queue_redraw()
						tutup(true)
			if not pegang:ambil=-1
	if k==1 and pegang:
		var p=Plane(Vector3.UP,.12).intersects_ray(kamera.global_position,kamera.project_ray_normal(e.position))
		if p!=null:jaring.position=air.to_local(p).clamp(Vector3(-6,-.01,-3.35),Vector3(6,.01,3.35))
	if k==21 and (pegang or e is InputEventMouseMotion):
		arah=clampf(Vector2.UP.angle_to(posisi-Vector2(500,475)),-1.35,1.35)

func tutup(ok):
	if not aktif:return
	aktif=false
	if ok:
		w.bunyi([659,880])
		await get_tree().create_timer(.38).timeout
	hide()
	if k==1:
		var tw=create_tween()
		tw.tween_property(kamera,"global_transform",sebelumnya.global_transform,.4)
		await tw.finished
		sebelumnya.make_current()
	w.penanda.show()
	selesai.emit(ok)
