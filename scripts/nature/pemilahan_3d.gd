extends Control
# Simulasi pemilahan: objek dan tempat sampah dibuat sebagai model 3D ringan.
signal selesai(ok: bool)
const WARNA = [Color("55a35e"), Color("429bd0"), Color("e2b849"), Color("99a4a9")]
const NAMA = ["Organik", "Plastik", "Kertas", "Logam"]
var w
var viewport: SubViewport
var camera: Camera3D
var dunia: Node3D
var benda: Node3D
const ASET = preload("res://scripts/nature/aset_misi.gd")
const TINGGI_SABUK = 3.52
const AWAL_BENDA = Vector3(4.0, TINGGI_SABUK, 1.45)
const BAK = [Vector3(3.60, TINGGI_SABUK, -1.77), Vector3(1.20, TINGGI_SABUK, -1.77),
	Vector3(-1.20, TINGGI_SABUK, -1.77), Vector3(-3.60, TINGGI_SABUK, -1.77)]
var animasi_sabuk: AnimationPlayer
var mesin: Node3D
var label_info: Label
var label_progres: Label
var status: Label
var jenis := 0
var jumlah := 0
var selesai_pilah := 0
var pegang := false
var jalan := true
var kecepatan := 1.0
var ditutup := false
var waktu := 0.0
var asal := Vector3.ZERO

func mulai(pemain):
	w = pemain
	jumlah = w.jumlah
	selesai_pilah = clampi(w.pilah_tersimpan, 0, jumlah)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var latar = ColorRect.new()
	latar.color = Color("163744")
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(latar)
	var wadah = SubViewportContainer.new()
	wadah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wadah.stretch = true
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wadah)
	viewport = SubViewport.new()
	viewport.size = Vector2i(1000, 620)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	wadah.add_child(viewport)
	dunia = Node3D.new()
	viewport.add_child(dunia)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("adc7c1")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("e6f4e7")
	env.environment.ambient_light_energy = 0.85
	dunia.add_child(env)
	var matahari = DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-55, -25, 0)
	matahari.light_energy = 1.0
	dunia.add_child(matahari)
	camera = Camera3D.new()
	camera.position = Vector3(0, 10, 11)
	dunia.add_child(camera)
	camera.look_at(Vector3(0, 1.9, 0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 12.0
	camera.current = true
	bangun_mesin()
	buat_ui()
	if selesai_pilah >= jumlah:
		call_deferred("tutup", true)
	else:
		buat_benda()

func box(parent: Node3D, pos: Vector3, ukuran: Vector3, warna: Color) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = ukuran
	m.mesh = mesh
	var bahan = StandardMaterial3D.new()
	bahan.albedo_color = warna
	bahan.roughness = .72
	m.material_override = bahan
	m.position = pos
	parent.add_child(m)
	return m

func bangun_mesin():
	box(dunia, Vector3(0, -.22, 0), Vector3(13, .35, 9), Color("c8d9ca"))
	mesin = ASET.buat(dunia, "Investakidz_Conveyor_Station/Recycling_Conveyor_Station.glb",
		Vector3(0, 0, 1.45), 4.0, PI / 2)
	animasi_sabuk = mesin.find_child("AnimationPlayer", true, false)
	if animasi_sabuk and animasi_sabuk.has_animation("Conveyor_Run_Loop"):
		animasi_sabuk.get_animation("Conveyor_Run_Loop").loop_mode = Animation.LOOP_LINEAR
		animasi_sabuk.play("Conveyor_Run_Loop")
	for i in range(2 + w.jenjang):
		var teks = Label3D.new()
		teks.text = NAMA[i]
		teks.position = BAK[i] + Vector3.UP * .5
		teks.font_size = 44
		teks.pixel_size = .012
		teks.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		teks.no_depth_test = true
		dunia.add_child(teks)

func set_jalan(nilai: bool):
	jalan = nilai
	if animasi_sabuk:
		if jalan:
			animasi_sabuk.play()
		else:
			animasi_sabuk.pause()
	var bagian = mesin.find_child("Start_Button" if jalan else "Stop_Button", true, false) as Node3D
	if bagian:
		var y = bagian.position.y
		var tween = create_tween()
		tween.tween_property(bagian, "position:y", y - .012, .07)
		tween.tween_property(bagian, "position:y", y, .12)

func buat_benda():
	jenis = selesai_pilah % (2+w.jenjang)
	benda = Node3D.new()
	dunia.add_child(benda)
	benda.position = AWAL_BENDA
	var model=preload("res://scripts/nature/aset_misi.gd").sampah(benda,jenis,2.6,int(selesai_pilah/(2+w.jenjang)))
	if model == null:
		box(benda,Vector3.ZERO,Vector3(.65,.2,.45),WARNA[jenis])
	status.text = "Tangkap benda di konveyor dan seret ke wadah yang sesuai."
	label_progres.text = "Terpilah %d / %d" % [selesai_pilah,jumlah]

func buat_ui():
	var layout = VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 20
	layout.offset_right = -20
	layout.offset_top = 12
	layout.offset_bottom = -12
	add_child(layout)
	var atas = HBoxContainer.new()
	layout.add_child(atas)
	label_info = Label.new()
	label_info.text = "PUSAT DAUR ULANG  •  KONVEYOR 3D"
	label_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_info.add_theme_font_size_override("font_size",22)
	atas.add_child(label_info)
	var pause = Button.new()
	pause.text = "Jeda / Jalan"
	pause.pressed.connect(func(): set_jalan(not jalan))
	atas.add_child(pause)
	var tombol_kecepatan = Button.new()
	tombol_kecepatan.text = "Kecepatan 1x"
	tombol_kecepatan.pressed.connect(func():
		kecepatan = 1.5 if kecepatan == 1.0 else (0.7 if kecepatan == 1.5 else 1.0)
		tombol_kecepatan.text = "Kecepatan %.1fx" % kecepatan
		var kenop = mesin.find_child("Speed_Dial", true, false) as Node3D
		if kenop:kenop.rotation.y = (kecepatan - 1.0) * 2.0)
	atas.add_child(tombol_kecepatan)
	var keluar = Button.new()
	keluar.text = "Keluar"
	keluar.pressed.connect(tutup.bind(false))
	atas.add_child(keluar)
	label_progres = Label.new()
	label_progres.add_theme_font_size_override("font_size",20)
	layout.add_child(label_progres)
	var kosong = Control.new()
	kosong.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kosong.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(kosong)
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size",20)
	layout.add_child(status)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	atas.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta):
	if ditutup or not is_instance_valid(benda): return
	waktu += delta
	var laju = kecepatan * (1.0 + w.jenjang * .35)
	if animasi_sabuk:
		animasi_sabuk.speed_scale = laju
	if jalan and not pegang:
		benda.position.x -= delta * laju * 1.376
		if benda.position.x < -4.1: benda.position = AWAL_BENDA

func posisi_3d(pos: Vector2) -> Vector3:
	var vp = Vector2(pos.x / size.x * viewport.size.x, pos.y / size.y * viewport.size.y)
	var p = Plane(Vector3.UP, TINGGI_SABUK).intersects_ray(camera.project_ray_origin(vp),camera.project_ray_normal(vp))
	return p if p != null else Vector3.ZERO

func _input(event):
	if ditutup: return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p = posisi_3d(event.position)
		if event.pressed:
			if is_instance_valid(benda) and p.distance_to(benda.position) < .9:
				pegang = true
				get_viewport().set_input_as_handled()
		elif pegang:
			pegang = false
			if absf(p.x - BAK[jenis].x) < 1.0 and absf(p.z - BAK[jenis].z) < 1.05:
				selesai_pilah += 1
				w.pilah_tersimpan = selesai_pilah
				w.simpan()
				w.bunyi([550,760])
				benda.queue_free()
				if selesai_pilah >= jumlah: tutup(true)
				else: buat_benda()
			else:
				status.text = "Coba lagi: benda ini masuk ke wadah %s." % NAMA[jenis]
				benda.position = AWAL_BENDA
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and pegang:
		benda.position = posisi_3d(event.position)
		get_viewport().set_input_as_handled()

func tutup(ok: bool):
	if ditutup: return
	ditutup = true
	selesai.emit(ok)
