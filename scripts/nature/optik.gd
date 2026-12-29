extends Control

signal selesai(ok: bool)
var w
var alat := Node3D.new()
var kamera := Camera3D.new()
var asal: Camera3D
var sasaran: Node3D
var pesan := Label.new()
var petunjuk: Label
var potret: Button
var zoom := 47.0
var yaw := 0.0
var pitch := 0.0
var seret := false
var tertutup := false
var memotret := false
var mode := 9
var target_scan: Array[Node3D] = []
var laporan_scan: Array[int] = []
const STATUS_SCAN = ["Panel surya: permukaan berdebu.","Turbin: modul generator belum terpasang.","Baterai: jaringan distribusi belum aktif."]

func mulai(desa, id: int = 9):
	w = desa
	mode = id
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	asal = get_viewport().get_camera_3d()
	add_child(alat)
	add_child(kamera)
	if mode == 14:
		alat.position = w.tujuan_dunia(31, -11)
		bangun_diagnostik()
		kamera.position = alat.position + Vector3(0, 2.25, 0)
	else:
		var ruang = w.dunia.observatorium
		sasaran = ruang.papan
		kamera.position = ruang.to_global(ruang.MATA)
		kamera.near = .04
	var arah := kamera.position.direction_to(sasaran.global_position)
	yaw = atan2(-arah.x,-arah.z) + (.43 if mode == 9 else 0.0)
	pitch = asin(arah.y) + (.08 if mode == 9 else 0.0)
	kamera.rotation = Vector3(pitch, yaw, 0)
	kamera.fov = zoom
	kamera.make_current()
	buat_ui()

func bangun_diagnostik():
	var jalur := "Investakidz_Innovation_Nature_Island/Power_Up_the_Island/"
	var aset = preload("res://scripts/nature/aset_misi.gd")
	var peraga := Node3D.new()
	add_child(peraga)
	var data = [
		["Energy_Control_Station/02_Battery_Storage_Cabinet.glb",Vector3(35,1,-15),1.1],
		["Generator/01_Virtual_Generator_Assembly.glb",Vector3(31,1,-15),1.3],
	]
	for x in [-4,0,4]:
		w.dunia.b(Vector3(31+x,.46,-15),Vector3(1.75,.92,1.65),"293f58",false,peraga)
	var surya = w.dunia.b(Vector3(27,1,-15),Vector3(1.6,.12,1.35),"4e76ab",false,peraga)
	surya.rotation.x = 0.3
	for i in 3:
		w.dunia.b(Vector3(26.5+i*.5,1.09,-15),Vector3(.02,.025,1.25),"cae1e8",false,peraga)
	target_scan.append(surya)
	target_scan.append(aset.buat(peraga,jalur+data[1][0],data[1][1],data[1][2]))
	target_scan.append(aset.buat(peraga,jalur+data[0][0],data[0][1],data[0][2]))
	sasaran = target_scan[1]

func buat_ui():
	if mode == 9:
		var atas := PanelContainer.new()
		add_child(atas)
		atas.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
		atas.offset_top = 12
		atas.offset_left = 20
		atas.offset_right = -20
		petunjuk = Label.new()
		petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		atas.add_child(petunjuk)
	var panel := PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	panel.offset_left = 20
	panel.offset_right = -20
	panel.offset_bottom = -14
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	pesan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(pesan)
	var tengah := CenterContainer.new()
	isi.add_child(tengah)
	var baris := GridContainer.new()
	baris.columns = 4 if size.x >= 500 else 2
	resized.connect(func(): baris.columns = 4 if size.x >= 500 else 2)
	tengah.add_child(baris)
	for info in [["Perbesar", -8.0], ["Perkecil", 8.0]]:
		var tombol := Button.new()
		tombol.text = info[0]
		tombol.pressed.connect(atur_zoom.bind(info[1]))
		baris.add_child(tombol)
	potret = Button.new()
	potret.text = "Pindai modul" if mode == 14 else "Ambil foto bukti"
	potret.pressed.connect(catat)
	baris.add_child(potret)
	var keluar := Button.new()
	keluar.text = "Kembali"
	keluar.pressed.connect(akhiri.bind(false))
	baris.add_child(keluar)

func atur_zoom(delta: float):
	if memotret:
		return
	zoom = clampf(zoom + delta, 18.0, 62.0)

func _process(delta: float):
	if tertutup or memotret:
		return
	yaw -= Input.get_axis("ui_left", "ui_right") * delta * 0.65
	pitch = clampf(pitch + Input.get_axis("ui_down", "ui_up") * delta * 0.55,-0.62,0.62)
	kamera.rotation = Vector3(pitch, yaw, 0)
	kamera.fov = zoom
	if mode == 14:
		pesan.text = "Pindai panel, generator, dan baterai • %d/3" % laporan_scan.size()
		if not laporan_scan.is_empty():
			pesan.text += "\n" + STATUS_SCAN[laporan_scan.back()]
	else:
		var mata_angin := ["Utara", "Timur laut", "Timur", "Tenggara", "Selatan", "Barat daya", "Barat", "Barat laut"]
		var arah := posmod(roundi(-yaw / (TAU / 8.0)), 8)
		petunjuk.text = "Cari di selatan • Papan Festival Hijau diapit dua lampu jingga\nTeleskop menghadap %s" % mata_angin[arah]
		potret.disabled = not tepat()
		if tepat():
			pesan.text = "Papan Festival Hijau terlihat jelas. Ambil foto bukti."
		elif terpusat():
			pesan.text = "Papan sudah di tengah. Tekan Perbesar sampai tulisan terbaca."
		else:
			pesan.text = "Seret pandangan atau pakai tombol panah. Arahkan tanda bidik ke tengah papan."
	queue_redraw()

func tepat() -> bool:
	if mode == 14:
		return modul_terbidik() >= 0
	return terpusat() and zoom <= (36.0 - w.jenjang * 4.0)

func terpusat() -> bool:
	if kamera.is_position_behind(sasaran.global_position):
		return false
	var titik := kamera.unproject_position(sasaran.global_position)
	return titik.distance_to(size * .5) < minf(size.x,size.y) * (.125 - .025 * w.jenjang)

func modul_terbidik() -> int:
	for i in target_scan.size():
		if i in laporan_scan:
			continue
		var posisi := target_scan[i].position + Vector3.UP * 0.26
		if not kamera.is_position_behind(posisi):
			var jarak := kamera.unproject_position(posisi).distance_to(size * 0.5)
			if jarak < minf(size.x,size.y) * 0.13:
				return i
	return -1

func _draw():
	if memotret or size.x <= 0 or size.y <= 0:
		return
	var pusat := size * 0.5
	var warna := Color("7eeec5") if tepat() else Color("f4ce80")
	var radius := minf(size.x, size.y) * (.34 if mode == 9 else .22)
	if mode == 9:
		for i in 72:
			var a := Vector2.from_angle(i * TAU / 72.0)
			var b := Vector2.from_angle((i+1) * TAU / 72.0)
			draw_colored_polygon(PackedVector2Array([pusat+a*radius, pusat+b*radius,
				pusat+b*size.length(), pusat+a*size.length()]), Color("0d1827e9"))
	draw_arc(pusat, radius, 0, TAU, 72, warna, 2, true)
	draw_line(pusat - Vector2(12, 0), pusat + Vector2(12, 0), warna, 2)
	draw_line(pusat - Vector2(0, 12), pusat + Vector2(0, 12), warna, 2)

func _unhandled_input(event: InputEvent):
	if tertutup or memotret:
		return
	if event.is_action_pressed("ui_cancel"):
		akhiri(false)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		seret = event.pressed
	elif mode == 9 and event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			atur_zoom(-8.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 8.0)
	elif (event is InputEventMouseMotion and seret) or event is InputEventScreenDrag:
		yaw -= event.relative.x * 0.0035
		pitch = clampf(pitch - event.relative.y * 0.0035, -0.62, 0.62)

func catat():
	if mode == 14:
		var id := modul_terbidik()
		if id >= 0:
			laporan_scan.append(id)
			w.bunyi([620,830])
			if laporan_scan.size() == target_scan.size():
				akhiri(true)
		else:
			w.bunyi([220])
		return
	if tepat():
		memotret = true
		potret.disabled = true
		queue_redraw()
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			simpan_gambar()
		akhiri(true)
	else:
		w.bunyi([220])

func simpan_gambar():
	if DisplayServer.get_name() == "headless":
		return
	var bingkai := get_viewport().get_texture().get_image()
	if bingkai == null or bingkai.is_empty():
		return
	var skala := Vector2(bingkai.get_size()) / size
	var pusat := kamera.unproject_position(sasaran.global_position) * skala
	var lebar := maxi(8, int(minf(bingkai.get_width(),bingkai.get_height()) * 0.31))
	var area := Rect2i(Vector2i(pusat - Vector2.ONE * lebar * .5), Vector2i(lebar,lebar))
	area = area.intersection(Rect2i(Vector2i.ZERO,bingkai.get_size()))
	if not area.has_area():
		return
	var bukti := bingkai.get_region(area)
	bukti.resize(192,192,Image.INTERPOLATE_BILINEAR)
	w.foto_observatorium = bukti.save_jpg_to_buffer(.78)

func akhiri(ok: bool):
	if tertutup:
		return
	tertutup = true
	asal.make_current()
	selesai.emit(ok)
