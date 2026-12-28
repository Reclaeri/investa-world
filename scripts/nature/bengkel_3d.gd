extends Control
# Bengkel misi memakai model yang sama dengan fasilitas di pulau.
signal selesai(ok: bool)
const ASET=preload("res://scripts/nature/aset_misi.gd")
const MESIN=["01_Plastic_Recycling_Machine.glb","02_Paper_Processing_Machine.glb","03_Metal_Processing_Machine.glb","04_Compost_Machine.glb"]
const BAHAN=["01_Plastic_Bottle.glb","04_Folded_Newspaper.glb","02_Aluminum_Can.glb","08_Banana_Peel.glb"]
const KOMPONEN=["03_Recycled_Plastic_Planks.glb","04_Recycled_Metal_Brackets.glb","05_Toy_Screwdriver.glb","06_Toy_Hammer.glb"]
const TURBIN=["06_Replacement_Gear_Large.glb","07_Replacement_Gear_Medium.glb","09_Replacement_Axle.glb","10_Virtual_Connector_Module_1.glb"]
const NAMA_MESIN=["Plastik","Kertas","Logam","Kompos"]
const NAMA_BENGKEL=["Papan plastik","Penguat logam","Obeng","Palu"]
const NAMA_TURBIN=["Roda gigi besar","Roda gigi sedang","Poros","Konektor"]
const TEKNISI="Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Technician_Workshop/"
var w
var tahap:int
var progres:int
var dunia:Node3D
var viewport:SubViewport
var kamera:Camera3D
var benda:Node3D
var tujuan:Node3D
var papan:Label
var pesan:Label
var pegang:=false
var selesai_main:=false
var proses:=false
var tujuan_pos:=Vector3(2.2,1.05,-1.25)
var awal:=Vector3(-2.3,1.05,1.2)
var detail_selesai:Array[Node3D]=[]

func mulai(pemain):
	w=pemain
	tahap=w.tahap
	progres=clampi(int(w.progres_bengkel.get(tahap,0)),0,4)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var container=SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch=true
	container.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(container)
	viewport=SubViewport.new()
	viewport.size=Vector2i(1000,620)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	dunia=Node3D.new()
	viewport.add_child(dunia)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("a9c6bd")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("eff9e8")
	env.environment.ambient_light_energy=.9
	dunia.add_child(env)
	var lampu=DirectionalLight3D.new()
	lampu.rotation_degrees=Vector3(-55,-30,0)
	dunia.add_child(lampu)
	kamera=Camera3D.new()
	kamera.position=Vector3(0,8,10)
	dunia.add_child(kamera)
	kamera.look_at(Vector3(0,0,0))
	kamera.projection=Camera3D.PROJECTION_ORTHOGONAL
	kamera.size=9.0
	kamera.current=true
	var lantai=MeshInstance3D.new()
	lantai.mesh=BoxMesh.new()
	lantai.mesh.size=Vector3(10,.2,7)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("d9e6d0")
	lantai.material_override=mat
	lantai.position.y=-.2
	dunia.add_child(lantai)
	buat_ui()
	if progres>=4:call_deferred("tutup",true)
	else:buat_tahap()

func buat_ui():
	var layout=VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left=20
	layout.offset_right=-20
	layout.offset_top=15
	layout.offset_bottom=-15
	layout.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(layout)
	var bar=HBoxContainer.new()
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout.add_child(bar)
	papan=Label.new()
	papan.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	papan.add_theme_font_size_override("font_size",22)
	var latar_judul=StyleBoxFlat.new()
	latar_judul.bg_color=Color("143846ec")
	latar_judul.set_corner_radius_all(12)
	latar_judul.set_content_margin_all(10)
	papan.add_theme_stylebox_override("normal",latar_judul)
	bar.add_child(papan)
	var keluar=Button.new()
	keluar.text="Keluar"
	keluar.pressed.connect(tutup.bind(false))
	bar.add_child(keluar)
	var spasi=Control.new()
	spasi.size_flags_vertical=Control.SIZE_EXPAND_FILL
	spasi.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout.add_child(spasi)
	pesan=Label.new()
	pesan.add_theme_font_size_override("font_size",20)
	var latar_pesan=StyleBoxFlat.new()
	latar_pesan.bg_color=Color("143846ec")
	latar_pesan.set_corner_radius_all(12)
	latar_pesan.set_content_margin_all(12)
	pesan.add_theme_stylebox_override("normal",latar_pesan)
	pesan.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(pesan)

func buat_tahap():
	if is_instance_valid(tujuan):tujuan.queue_free()
	if is_instance_valid(benda):benda.queue_free()
	var path_tujuan=""
	var path_benda=""
	var skala_tujuan=1.65
	var skala_benda=2.3
	var nama=""
	match tahap:
		3:
			path_tujuan="Investakidz_Recycling_Machines/"+MESIN[progres]
			path_benda="Investakidz_Recycling_Assets/"+BAHAN[progres]
			nama=NAMA_MESIN[progres]
		5:
			path_tujuan="Investakidz_Recycling_Workshop/01_Workbench.glb"
			path_benda="Investakidz_Recycling_Workshop/"+KOMPONEN[progres]
			nama=NAMA_BENGKEL[progres]
			if progres==0:skala_benda=1.0
		18:
			path_tujuan="Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Generator/01_Virtual_Generator_Assembly.glb"
			path_benda=TEKNISI+TURBIN[progres]
			nama=NAMA_TURBIN[progres]
			skala_tujuan=3.0
			skala_benda=4.0
	tujuan=ASET.buat(dunia,path_tujuan,Vector3(2.2,0,-1.25),skala_tujuan)
	benda=ASET.buat(dunia,path_benda,awal,skala_benda)
	if tahap==5:
		for obj in detail_selesai:
			if is_instance_valid(obj):obj.queue_free()
		detail_selesai.clear()
		for i in progres:
			var potongan=ASET.buat(dunia,"Investakidz_Recycling_Workshop/"+KOMPONEN[i],Vector3(1.6+i*.38,1.55,-1.25),.65)
			if potongan:detail_selesai.append(potongan)
	papan.text=["","","","MESIN DAUR ULANG","","BENGKEL TAMAN"][tahap] if tahap in [3,5] else "PERAKITAN GENERATOR"
	papan.text+="   %d / 4" % progres
	pesan.text="Seret %s ke %s." % [nama,"mesin yang sesuai" if tahap==3 else ("meja kerja" if tahap==5 else "generator")]

func posisi_3d(p:Vector2)->Vector3:
	if size.x<=0 or size.y<=0:return Vector3.ZERO
	var screen=Vector2(p.x/size.x*viewport.size.x,p.y/size.y*viewport.size.y)
	var titik=Plane(Vector3.UP,1.05).intersects_ray(kamera.project_ray_origin(screen),kamera.project_ray_normal(screen))
	return titik if titik!=null else Vector3.ZERO

func _input(e):
	if selesai_main or proses:return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		var p=posisi_3d(e.position)
		if e.pressed:
			if is_instance_valid(benda) and p.distance_to(benda.position)<1.0:
				pegang=true
				get_viewport().set_input_as_handled()
		elif pegang:
			pegang=false
			if p.distance_to(tujuan_pos)<1.7:
				pasang()
			else:
				benda.position=awal
				pesan.text="Coba letakkan di area mesin atau meja yang terlihat."
			get_viewport().set_input_as_handled()
	elif e is InputEventMouseMotion and pegang:
		benda.position=posisi_3d(e.position)
		get_viewport().set_input_as_handled()

func pasang():
	proses=true
	benda.position=tujuan_pos
	pesan.text="Memproses bahan..." if tahap==3 else "Memasang komponen..."
	w.bunyi([550,720])
	var tw=create_tween()
	tw.tween_property(benda,"scale",Vector3.ZERO,.5)
	await tw.finished
	if selesai_main:return
	progres+=1
	w.progres_bengkel[tahap]=progres
	w.simpan()
	proses=false
	if progres>=4:
		tutup(true)
	else:buat_tahap()

func tutup(ok:bool):
	if selesai_main:return
	selesai_main=true
	selesai.emit(ok)
