extends Control
signal selesai(ok:bool)
const NAVY=Color("143846")
const KRIM=Color("fff4d8")
const EMAS=Color("ffd565")
const TOSKA=Color("178676")
const ASET_JARING = preload("res://scripts/nature/aset_misi.gd")
const POSTER_RESMI = preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/04_Official_Environmental_Festival_Poster.png")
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
var jaring: Node3D
var botol=[]
var keping=[]
var ambil:=-1
var posisi:=Vector2.ZERO
var arah:=0.0
var fokus:=0.0
var kapal=[]
var pegang:=false
var hasil_jaring: Array=[]
var keranjang: Node3D
var posisi_keranjang := Vector3(5.5, 0.12, 2.8)
var armada: Array[Node3D] = []
# Kapal yang barnya sudah penuh: detik sejak mulai putar balik (-1 = belum).
var pulang: Array[float] = []
var buih: Array[MeshInstance3D] = []
const LAMA_PULANG := 3.2
const JARAK_SANDAR := 29.0
var sorot_laut: MeshInstance3D
var kendali_energi: Node3D
const TITIK_SOROT := Vector3(0, -1.36, 230)

func mulai(desa):
	w=desa
	k=w.tahap
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	sasaran=3+w.jenjang
	w.penanda.hide()
	if k==1:
		pesan="Geser jaring ke botol yang hanyut. Biarkan ikan berenang."
		kolam()
		skor = w.tangkapan_teluk
		if skor >= sasaran:
			call_deferred("tutup",true)
	elif k==8:
		pesan="Seret dua potongan untuk menukarnya. Sambungkan gambar poster asli."
		sasaran=4+w.jenjang*2
		keping=range(sasaran)
		keping.shuffle()
		if keping==range(sasaran):keping.reverse()
	else:
		pesan="Arahkan cahaya ke kapal kuning sampai kapalnya menjawab."
		laut()

func laut():
	sebelumnya = get_viewport().get_camera_3d()
	add_child(air)
	add_child(kamera)
	kendali_energi = w.dunia.pastikan_peralatan_energi()
	kamera.fov = 54.0
	kamera.look_at_from_position(Vector3(0, 55, 213), Vector3(0, -1, 279))
	kamera.make_current()
	for i in sasaran:
		var sudut := lerpf(-0.55, 0.55, float(i) / (sasaran - 1))
		kapal.append(sudut)
		var perahu = preload("res://aset/nature/kapal_pesisir.tscn").instantiate()
		air.add_child(perahu)
		perahu.position = TITIK_SOROT + Vector3(sin(sudut) * 57.0, 0.1, cos(sudut) * 57.0)
		perahu.rotation.y = PI + sudut
		armada.append(perahu)
		pulang.append(-1.0)
		buih.append(buat_buih(perahu))
	sorot_laut = MeshInstance3D.new()
	air.add_child(sorot_laut)
	sorot_laut.position = TITIK_SOROT + Vector3.UP * 0.24
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3.ZERO, Vector3(-5,0,73), Vector3(5,0,73)]:
		st.add_vertex(p)
	sorot_laut.mesh = st.commit()
	var cahaya := StandardMaterial3D.new()
	cahaya.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cahaya.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cahaya.cull_mode = BaseMaterial3D.CULL_DISABLED
	cahaya.albedo_color = Color(1.0,0.87,0.55,0.28)
	sorot_laut.material_override = cahaya
	sorot_laut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Jejak buih di buritan, hanya tampak saat kapal berlayar pulang.
func buat_buih(perahu: Node3D) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sisi in [-1.0, 1.0]:
		for p in [Vector3(sisi * 0.5, 0, 4.4), Vector3(sisi * 3.2, 0, 12.0), Vector3(sisi * 1.4, 0, 12.0)]:
			st.add_vertex(p)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var bahan := StandardMaterial3D.new()
	bahan.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	bahan.albedo_color = Color(1, 1, 1, 0.55)
	m.material_override = bahan
	m.position.y = -0.1
	perahu.add_child(m)
	m.hide()
	return m

# Kapal maju sedikit, berbelok lebar (putar balik), lalu berlayar ke arah lampu.
func gerak_pulang(i: int, dt: float):
	pulang[i] += dt
	var t := smoothstep(0.0, 1.0, clampf(pulang[i] / LAMA_PULANG, 0.0, 1.0))
	var sudut: float = kapal[i]
	var keluar := Vector3(sin(sudut), 0, cos(sudut))
	# Belok ke arah tengah teluk supaya tetap terlihat di layar.
	var samping := Vector3(cos(sudut), 0, -sin(sudut)) * (-1.0 if sudut > 0.0 else 1.0)
	var p0 := keluar * 57.0
	var p1 := keluar * 68.0
	var p2 := keluar * 64.0 + samping * 13.0
	var p3 := keluar * JARAK_SANDAR
	var posisi_baru := p0.bezier_interpolate(p1, p2, p3, t)
	var arah_maju := p0.bezier_derivative(p1, p2, p3, t)
	var perahu := armada[i]
	perahu.position = TITIK_SOROT + posisi_baru
	perahu.position.y += 0.1 * sin(waktu * 2.1 + i)
	var hadap := atan2(-arah_maju.x, -arah_maju.z)
	perahu.rotation.y = lerp_angle(hadap, sudut, smoothstep(0.85, 1.0, t))
	perahu.rotation.z = sin(t * PI) * 0.12 * (1.0 if sudut > 0.0 else -1.0)
	buih[i].visible = t > 0.02 and t < 0.97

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
	jaring = Node3D.new()
	air.add_child(jaring)
	keranjang = ASET_JARING.buat(air,"Investakidz_Waste_Collection/01_Collection_Basket.glb",posisi_keranjang,2.3)
	# Posisi model disetel agar Capture_Point berada tepat di pusat jaring.
	var model_jaring=preload("res://scripts/nature/aset_misi.gd").buat(jaring,"Investakidz_Cleaning_Tools/05_River_Net.glb",Vector3(0,.54,2.65),2.8)
	if model_jaring==null:
		for i in 20:
			var a=i*TAU/20
			w.dunia.b(Vector3(cos(a)*.77,.13,sin(a)*.77),Vector3(.1,.12,.26),"ffb63c",false,jaring).rotation.y=-a
		w.dunia.b(Vector3(0,.25,2.05),Vector3(.15,.17,2.8),"9f6332",false,jaring).rotation.x=-.12
	for i in 7:
		var n=Node3D.new()
		air.add_child(n)
		if i%3==2:
			w.dunia.bulat(Vector3.ZERO,Vector3(.85,.36,.46),"ef8842",n)
			for s in [-1,1]:w.dunia.bulat(Vector3(-.44,0,s*.12),Vector3(.36,.23,.24),"ffac35",n)
		else:
			var botol_model=preload("res://scripts/nature/aset_misi.gd").buat(n,"Investakidz_Recycling_Assets/01_Plastic_Bottle.glb",Vector3.ZERO,3.0)
			if botol_model==null:
				w.dunia.bulat(Vector3.ZERO,Vector3(1.06,.48,.5),"e2f6ea",n)
		n.position=Vector3(i*2.4-8,.2,(i%5-2)*1.17)
		botol.append(n)

func _process(dt):
	if not aktif:return
	skala=minf(size.x/1000.,size.y/600.)
	asal=(size-Vector2(1000,600)*skala)*.5
	waktu+=dt
	queue_redraw()
	if k==1:
		if not hasil_jaring.is_empty() and jaring.position.distance_to(posisi_keranjang) < 1.5 and pegang:
			tuang_jaring()
			return
		for i in botol.size():
			var n=botol[i]
			n.position.x+=dt*(1.05+.35*w.jenjang+.14*(i%3))
			if n.position.x>8:n.position.x=-8
			n.position.y=.18+.065*sin(waktu*3+i)
			n.rotation.y=.26*sin(waktu*2+i)
			if waktu<.62 or not pegang or not hasil_jaring.is_empty() or n.position.distance_to(jaring.position)>.86:continue
			if i%3==2:
				n.position.x+=1.4
				pesan="Itu ikan. Cari botol putih bertutup merah."
			else:
				var tangkapan = n.duplicate()
				jaring.add_child(tangkapan)
				tangkapan.position=Vector3(0,.32,0)
				tangkapan.scale=Vector3.ONE*.7
				hasil_jaring.append(tangkapan)
				n.position.x=-9
				n.position.z=randf_range(-2.6,2.6)
				pesan="Botol tertangkap. Arahkan jaring ke keranjang di kanan."
	elif k==21:
		arah=clampf(arah+Input.get_axis("ui_left","ui_right")*dt*1.5,-1.35,1.35)
		sorot_laut.rotation.y = arah
		if is_instance_valid(kendali_energi): kendali_energi.arahkan(arah)
		for i in armada.size():
			var sudut: float = kapal[i] + sin(waktu * 0.55 + i) * 0.025
			if pulang[i] >= 0.0:
				gerak_pulang(i, dt)
				continue
			armada[i].position.x = sin(sudut) * 57.0
			armada[i].position.y = TITIK_SOROT.y + 0.12 * sin(waktu * 2.1 + i)
		if skor >= sasaran:
			# Tunggu kapal terakhir sampai sebelum misi ditutup.
			if pulang[sasaran - 1] >= LAMA_PULANG + 0.5: tutup(true)
			return
		var sasaran_sudut: float = kapal[skor] + sin(waktu * 0.55 + skor) * 0.025
		var tepat=absf(arah-sasaran_sudut)<.12-.02*w.jenjang
		fokus=clampf(fokus+dt*(1.4 if tepat else -2.),0,1)
		if fokus>=1.:
			pulang[skor]=0.0
			skor+=1
			w.bunyi([870,640])
			fokus=0
			pesan="Kapal menjawab! Ia putar balik menuju lampu."

func tuang_jaring():
	var tangkapan: Node3D = hasil_jaring.pop_back()
	tangkapan.reparent(air)
	var tuang := create_tween()
	tuang.tween_property(tangkapan, "position", posisi_keranjang + Vector3.UP * 0.3, 0.27)
	skor += 1
	w.tangkapan_teluk = skor
	w.simpan()
	w.bunyi([520,740])
	pesan = "Botol masuk keranjang. Cari botol berikutnya."
	if skor == sasaran:
		tutup(true)

func kotak(r,c,rad=12):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(rad)
	s.border_color=Color("ffffff35") if c.get_luminance()<.55 else Color("78989a77")
	s.set_border_width_all(1)
	s.shadow_color=Color("10293555")
	s.shadow_size=5
	s.shadow_offset=Vector2(0,3)
	draw_style_box(s,r)

func teks(p,s,u=19,c=KRIM):
	draw_string(ThemeDB.fallback_font,p-Vector2(440,-u*.36),s,HORIZONTAL_ALIGNMENT_CENTER,880,u,c)

func ubin(i):
	var n=int(sasaran*.5)
	var lebar=704./n
	return Rect2(148+lebar*(i%n),122+167*floori(float(i)/n),lebar-3,164)

func gambar(r,id):
	var kolom = int(sasaran * .5)
	var ukuran = POSTER_RESMI.get_size() / Vector2(kolom, 2)
	var potongan = Rect2(Vector2(id % kolom, floori(float(id) / kolom)) * ukuran, ukuran)
	draw_texture_rect_region(POSTER_RESMI, r, potongan)
	draw_rect(r, Color("ffebbb"), false, 2.0)
	# Easy shows the row colors so the player can first separate top and bottom.
	if w.jenjang == 0:
		draw_rect(Rect2(r.position, Vector2(r.size.x, 5)), Color("477fb1") if id < kolom else TOSKA)

func _draw():
	if not aktif:return
	if k==8:draw_rect(Rect2(Vector2.ZERO,size),Color("102b3edb"))
	draw_set_transform(asal,0,Vector2.ONE*skala)
	kotak(Rect2(14,15,972,60),NAVY,18)
	kotak(Rect2(23,25,6,40),TOSKA,3)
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
		teks(Vector2(500,492),"Petunjuk • Cocokkan gambar di tepi potongan hingga poster menyatu.",18)
	elif k==21:
		if skor < armada.size():
			var titik_kapal := armada[skor].global_position + Vector3.UP * 4.4
			var p := (kamera.unproject_position(titik_kapal) - asal) / skala
			draw_circle(p, 8, EMAS, false, 2.0)
			if fokus > 0.0:
				draw_arc(p, 16, -PI * 0.5, TAU * fokus - PI * 0.5, 24, EMAS, 3)
		teks(Vector2(500,486),"Arahkan sorot ke kapal bertanda kuning.",17)
	kotak(Rect2(260,530,480,50),NAVY,16)
	var progres=float(skor)/maxi(sasaran,1)
	kotak(Rect2(278,570,444,4),Color("6e9ba0"),2)
	if progres>0:kotak(Rect2(278,570,444*progres,4),EMAS,2)
	teks(Vector2(500,555),["Botol","Potongan tepat","Kapal dipandu"][[1,8,21].find(k)]+"   %d / %d"%[skor,sasaran],20,EMAS)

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
		var titik: Variant = Plane(Vector3.UP, TITIK_SOROT.y).intersects_ray(kamera.project_ray_origin(e.position), kamera.project_ray_normal(e.position))
		if titik != null and titik.z > TITIK_SOROT.z + 1.0:
			arah = clampf(atan2(titik.x, titik.z - TITIK_SOROT.z), -1.35, 1.35)

func tutup(ok):
	if not aktif:return
	# Keluar saat kapal terakhir masih berlayar tetap dihitung selesai.
	if k==21 and skor>=sasaran:ok=true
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
	elif k==21:
		sebelumnya.make_current()
	w.penanda.show()
	selesai.emit(ok)
