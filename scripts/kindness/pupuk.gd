extends Control

signal selesai(ok: bool)
var desa
var petak
var kamera := Camera3D.new()
var asal: Camera3D
var titik: Vector3
var waktu := 0.0
var jarum := 0.0
var pusat: float
var toleransi: float
var urutan_lahan := 0
var taburan_berhasil := 0
var pesan := "Pas di hijau, tekan Spasi atau ketuk Tabur"
var sibuk := true
var panel := Vector2.ZERO
var skala := 1.0

func mulai(d, lahan, urutan: int):
	desa = d
	petak = lahan
	urutan_lahan = urutan
	taburan_berhasil = 0
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	atur_putaran()
	var kaki: Vector3 = d.pemain.global_position
	var terbaik := INF
	for p in petak.titik:
		var tanah: Vector3 = petak.to_global(p)
		var jarak := kaki.distance_to(tanah)
		if jarak > 0.85 and jarak < terbaik:
			titik = tanah
			terbaik = jarak
	d.hadap(titik)
	var arah := (titik-kaki).slide(Vector3.UP).normalized()
	var fokus := kaki.lerp(titik,0.42) + Vector3.UP*0.6
	asal = get_viewport().get_camera_3d()
	add_child(kamera)
	kamera.global_transform = asal.global_transform
	kamera.fov = asal.fov
	kamera.make_current()
	var posisi := fokus + arah.cross(Vector3.UP)*3.55 - arah*1.4 + Vector3.UP*2.3
	var tujuan := Transform3D(Basis.IDENTITY,posisi).looking_at(fokus)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(kamera,"global_transform",tujuan,0.55)
	tw.tween_property(kamera,"fov",52.0,0.55)
	tw.tween_property(d.badan,"bungkuk",0.58,0.55)
	tw.tween_property(d.karung_pupuk,"rotation:x",-0.52,0.55)
	await tw.finished
	sibuk = false

func atur_putaran():
	pusat = [0.5,0.67,0.36,0.57,0.43][(urutan_lahan + taburan_berhasil) % 5]
	toleransi = (0.16 - 0.035 * desa.jenjang) * [1.0, 0.78, 0.58][taburan_berhasil]
	waktu = 0.0
	jarum = 0.0
	pesan = "Pas di hijau, tekan Spasi atau ketuk Tabur"

func _process(delta):
	if not sibuk:
		waktu += delta
		jarum = 0.5 - 0.5*cos(waktu*(1.85+desa.jenjang*0.32)*(1.0+taburan_berhasil*0.35))
		desa.karung_pupuk.rotation.x = -0.52-jarum*0.56
	queue_redraw()

func kotak(r:Rect2,warna:Color,rad:int):
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.set_corner_radius_all(rad)
	draw_style_box(gaya,r)

func teks(s:String,y:int,u:int,warna:Color):
	draw_string(ThemeDB.fallback_font,Vector2(0,y),s,HORIZONTAL_ALIGNMENT_CENTER,560,u,warna)

func _draw():
	skala = minf(size.x/585.0,size.y/610.0)
	panel = Vector2(size.x/2-280*skala,size.y-165*skala)
	draw_set_transform(panel,0,Vector2.ONE*skala)
	kotak(Rect2(0,0,560,150),Color("183e36f5"),24)
	teks("Memupuk %s  (%d/3)" % [petak.nama_sayur(),taburan_berhasil+1],29,22,Color("ffdb87"))
	draw_string(ThemeDB.fallback_font,Vector2(483,28),"Batal",0,-1,17,Color.WHITE)
	teks(pesan,55,18,Color.WHITE)
	kotak(Rect2(35,70,490,16),Color("db9756"),8)
	kotak(Rect2(35+490*(pusat-toleransi),70,980*toleransi,16),Color("83e89b"),6)
	kotak(Rect2(31+490*jarum,63,8,30),Color.WHITE,4)
	kotak(Rect2(175,100,210,39),Color("ffda83"),16)
	teks("Tabur" if not sibuk else "...",127,21,Color("183e36"))

func _input(e):
	if sibuk:return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if e is InputEventKey:
		if not e.pressed or e.echo or e.physical_keycode != KEY_SPACE:return
	elif e is InputEventScreenTouch or e is InputEventMouseButton:
		if not e.pressed:return
		if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT:return
		var p: Vector2 = (e.position-panel)/skala
		if Rect2(465,0,95,47).has_point(p):
			get_viewport().set_input_as_handled()
			tutup(false)
			return
		if not Rect2(175,100,210,45).has_point(p):return
	else:return
	get_viewport().set_input_as_handled()
	tabur()

func tabur():
	if sibuk:return
	if absf(jarum-pusat)>toleransi:
		pesan = "Terlalu sedikit, coba lagi." if jarum < pusat else "Terlalu banyak, kurangi takarannya."
		return
	sibuk = true
	pesan = "Takaran pas! Pupuk ditaburkan di sekitar akar."
	var karung = desa.karung_pupuk
	var tw := create_tween().set_parallel()
	tw.tween_property(karung,"rotation:x",-1.8,0.25)
	tw.tween_property(desa.badan,"bungkuk",0.94,0.25)
	await tw.finished
	var awal: Vector3 = karung.to_global(Vector3.UP*0.46)
	var alir := create_tween().set_parallel()
	for i in 32:
		var sudut := TAU*i/32
		var akhir := titik + Vector3(cos(sudut),0,sin(sudut))*randf_range(0.23,0.52)
		var butir = desa.bola(awal,randf_range(0.024,0.045),Color("f3d599"),desa)
		butir.hide()
		alir.tween_callback(butir.show).set_delay(i*0.014)
		alir.tween_method(func(f:float):
			butir.position = awal.lerp(akhir,f)+Vector3.UP*0.3*sin(PI*f)
		,0.0,1.0,0.44).set_delay(i*0.014)
		alir.tween_property(butir,"scale",Vector3.ZERO,0.35).set_delay(1.0)
		alir.tween_callback(butir.queue_free).set_delay(1.36)
	await alir.finished
	taburan_berhasil += 1
	if taburan_berhasil >= 3:
		tutup(true)
	else:
		atur_putaran()
		sibuk = false

func tutup(ok:bool):
	sibuk = true
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(desa.badan,"bungkuk",0.0,0.42)
	tw.tween_property(desa.karung_pupuk,"rotation:x",0.0,0.42)
	tw.tween_property(kamera,"global_transform",asal.global_transform,0.42)
	tw.tween_property(kamera,"fov",asal.fov,0.42)
	await tw.finished
	asal.make_current()
	selesai.emit(ok)
