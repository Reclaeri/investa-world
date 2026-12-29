extends Control

signal selesai(ok: bool)

const Bungkus = preload("res://scripts/nature/bungkus_bibit.gd")
const ASET = preload("res://scripts/nature/aset_misi.gd")
const KONDISI = ["Kemasan utuh", "Kemasan sobek dan segelnya terbuka.", "Kemasan kusut dan ada noda lembap."]
var w
var kamera := Camera3D.new()
var layar := SubViewport.new()
var meja := Node3D.new()
var pesan := Label.new()
var judul := Label.new()
var kandidat: Array[Node3D] = []
var kondisi: Array[int] = []
var jenis_bibit: Array[int] = []
var tempat: Array[Vector3] = []
var terkumpul: Array = []
var jumlah: int
var sibuk := false
var tutup := false

func mulai(desa):
	w = desa
	jumlah = 2 if w.jenjang == 0 else 3
	terkumpul = w.progres_meja.get(4, []).duplicate()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wadah := SubViewportContainer.new()
	add_child(wadah)
	wadah.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wadah.stretch = true
	wadah.add_child(layar)
	layar.own_world_3d = true
	layar.gui_disable_input = true
	layar.add_child(meja)
	ASET.pencahayaan_pratinjau(meja)
	meja.add_child(kamera)
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.look_at_from_position(Vector3(0,8,3.35), Vector3.ZERO)
	kamera.make_current()
	resized.connect(atur_kamera)
	atur_kamera()
	buat_meja()
	buat_ui()
	perbarui_pesan("Pilih kemasan yang masih utuh dan kering.")
	if terkumpul.size() >= jumlah:
		akhiri.call_deferred(true)

func atur_kamera():
	kamera.size = maxf(8.2, 5.45 * size.x / maxf(1.0,size.y))

func buat_meja():
	var dekorasi := Bungkus.new()
	meja.add_child(dekorasi)
	dekorasi.petak(Vector3(0,-.27,0), Vector3(7.2,.39,5.2), Color("765345"))
	dekorasi.petak(Vector3(0,-.045,-.63), Vector3(6.65,.11,3.4), Color("e0cfa6"))
	dekorasi.petak(Vector3(0,.0,1.9), Vector3(6.3,.16,1.2), Color("365953"))
	for i in jumlah:
		var x := (i - (jumlah - 1)/2.0) * 1.88
		tempat.append(Vector3(x,.102,1.9))
		dekorasi.petak(Vector3(x,.083,1.9), Vector3(1.40,.024,1.15), Color("608478"))
	for i in jumlah * 2:
		var jenis := i % jumlah
		var baris := floori(float(i) / jumlah)
		var bagus: bool = baris == (jenis + w.jenjang) % 2
		var kualitas := 0 if bagus else 1 + (jenis % 2)
		var paket := Bungkus.new()
		meja.add_child(paket)
		paket.bangun(jenis, kualitas)
		var x := (posmod(jenis + baris, jumlah) - (jumlah - 1)/2.0) * 1.88
		paket.position = Vector3(x,.041,-1.48 + baris*1.65)
		paket.rotation.y = (.14 if kualitas == 1 else -.2) if kualitas else 0.0
		kandidat.append(paket)
		kondisi.append(kualitas)
		jenis_bibit.append(jenis)
		if bagus and jenis in terkumpul:
			paket.position = tempat[jenis]
			paket.scale = Vector3.ONE * .72

func buat_ui():
	var header := MarginContainer.new()
	add_child(header)
	header.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	header.offset_top = 12
	header.offset_left = 16
	header.offset_right = -16
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var baris := HBoxContainer.new()
	header.add_child(baris)
	baris.add_child(judul)
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	judul.add_theme_font_size_override("font_size", 22)
	judul.add_theme_stylebox_override("normal", gaya())
	var keluar := Button.new()
	keluar.text = "Kembali"
	keluar.custom_minimum_size.y = 40
	keluar.pressed.connect(akhiri.bind(false))
	baris.add_child(keluar)
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	panel.offset_bottom = -14
	panel.offset_left = 16
	panel.offset_right = -16
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", gaya())
	pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pesan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(pesan)

func gaya() -> StyleBoxFlat:
	var latar := StyleBoxFlat.new()
	latar.bg_color = Color("153e39f5")
	latar.set_corner_radius_all(12)
	latar.set_content_margin_all(10)
	return latar

func perbarui_pesan(teks: String):
	judul.text = "Pilih bibit   %d/%d" % [terkumpul.size(), jumlah]
	pesan.text = teks

func _unhandled_input(event: InputEvent):
	if tutup or sibuk:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		akhiri(false)
		return
	var klik: bool = event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
	if not klik or not event.pressed:
		return
	var posisi: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var titik = Plane(Vector3.UP,.13).intersects_ray(kamera.project_ray_origin(posisi), kamera.project_ray_normal(posisi))
	if titik == null:
		return
	for i in kandidat.size():
		if kondisi[i] == 0 and jenis_bibit[i] in terkumpul:
			continue
		var lokal := kandidat[i].to_local(titik)
		if absf(lokal.x) < .63 and absf(lokal.z) < .77:
			get_viewport().set_input_as_handled()
			pilih(i)
			return

func pilih(i: int):
	if kondisi[i] > 0:
		perbarui_pesan(KONDISI[kondisi[i]] + " Cari kemasan lain.")
		w.bunyi([360,290])
		return
	var jenis := jenis_bibit[i]
	sibuk = true
	var paket := kandidat[i]
	var pindah := create_tween().set_trans(Tween.TRANS_SINE)
	pindah.tween_property(paket,"position",tempat[jenis] + Vector3.UP*.38,.34)
	pindah.parallel().tween_property(paket,"scale", Vector3.ONE*.72,.34)
	pindah.tween_property(paket,"position",tempat[jenis],.18)
	await pindah.finished
	if tutup:
		return
	terkumpul.append(jenis)
	w.progres_meja[4] = terkumpul.duplicate()
	w.simpan()
	w.bunyi([550,760])
	if terkumpul.size() == jumlah:
		perbarui_pesan("Bibit siap dibawa ke taman.")
		await get_tree().create_timer(.65).timeout
		akhiri(true)
	else:
		sibuk = false
		perbarui_pesan("Bibit masuk ke baki. Cari kemasan utuh berikutnya.")

func akhiri(ok: bool):
	if tutup or (sibuk and not ok):
		return
	tutup = true
	selesai.emit(ok)
