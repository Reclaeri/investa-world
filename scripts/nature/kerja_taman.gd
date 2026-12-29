extends Node3D

signal selesai(ok: bool)

const ASET = preload("res://scripts/nature/aset_misi.gd")
const SERPIHAN = preload("res://scripts/kindness/ternak.gd")
var w
var alat: Node3D
var kamera := Camera3D.new()
var kamera_awal: Camera3D
var panel_aksi := Button.new()
var meter := ProgressBar.new()
var perbarui: Callable
var kemajuan := 0.0
var tahan_tombol := false
var tahan_e := false
var tertutup := false
var gali := false
var pukulan := -1
var barang_awal := false
var sasaran: Vector3

func mulai(desa, titik: Vector3, judul: String, menggali: bool, ubah_visual: Callable):
	w = desa
	gali = menggali
	sasaran = titik
	perbarui = ubah_visual
	barang_awal = w.barang.visible
	w.barang.hide()
	w.badan.pegang = true
	var hadap: Vector3 = (sasaran - w.pemain.global_position).slide(Vector3.UP).normalized()
	if hadap.is_zero_approx():
		hadap = Vector3.FORWARD
	w.badan.rotation.y = atan2(-hadap.x,-hadap.z)
	var path := "Investakidz_Gardening_Kit/01_Hand_Shovel.glb" if gali else "Investakidz_Recycling_Workshop/06_Toy_Hammer.glb"
	alat = ASET.buat(w.badan, path, Vector3(.42,.92,-.64), 1.42)
	kamera_awal = get_viewport().get_camera_3d()
	add_child(kamera)
	var samping := hadap.cross(Vector3.UP)
	var fokus := sasaran + Vector3.UP * (.14 if gali else .55)
	var sudut := Vector3(-2.9,3.25,2.85) if gali else -hadap * 2.8 + samping * 2.45 + Vector3.UP * 2.2
	kamera.look_at_from_position(fokus + sudut, fokus)
	kamera.fov = 60.0
	kamera.make_current()
	buat_panel(judul)
	tahan_e = Input.is_physical_key_pressed(KEY_E)

func buat_panel(judul: String):
	var lapis := CanvasLayer.new()
	lapis.layer = 25
	add_child(lapis)
	var wadah := CenterContainer.new()
	lapis.add_child(wadah)
	wadah.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	wadah.offset_bottom = -15
	wadah.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	wadah.add_child(panel)
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("153e39f5")
	gaya.border_color = Color("83d9a0")
	gaya.set_border_width_all(2)
	gaya.set_corner_radius_all(14)
	gaya.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", gaya)
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	var teks := Label.new()
	teks.text = judul
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.add_theme_font_size_override("font_size", 22)
	isi.add_child(teks)
	meter.max_value = 1.0
	meter.step = 0.0
	meter.custom_minimum_size.y = 18
	isi.add_child(meter)
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	isi.add_child(baris)
	panel_aksi.text = "Tahan E / Gali" if gali else "Tahan E / Pasang"
	panel_aksi.focus_mode = Control.FOCUS_NONE
	panel_aksi.custom_minimum_size = Vector2(160,42)
	panel_aksi.button_down.connect(func(): tahan_tombol = true)
	panel_aksi.button_up.connect(func(): tahan_tombol = false)
	baris.add_child(panel_aksi)
	var batal := Button.new()
	batal.text = "Keluar"
	batal.pressed.connect(tutup.bind(false))
	baris.add_child(batal)

func _input(event: InputEvent):
	if tertutup:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
	elif event is InputEventKey and event.physical_keycode == KEY_E:
		tahan_e = event.pressed
		get_viewport().set_input_as_handled()

func _process(delta: float):
	if tertutup:
		return
	var aktif := tahan_e or tahan_tombol
	if aktif:
		var durasi := 2.1 if gali else 1.65
		kemajuan = minf(1.0, kemajuan + delta / durasi)
		meter.value = kemajuan
		perbarui.call(kemajuan)
		var ketukan := int(kemajuan * 5.0)
		var ayun := sin(kemajuan * 5.0 * PI)
		w.badan.angkat = absf(ayun) * .85
		w.badan.bungkuk = .27 if gali else .08
		alat.rotation.x = -.34 - absf(ayun) * .95
		if ketukan > pukulan:
			pukulan = ketukan
			w.bunyi([120,95] if gali else [175,125])
			SERPIHAN.serpihan(w, sasaran + Vector3.UP * (.08 if gali else .55), Color("94704c"))
		if kemajuan >= 1.0:
			tutup(true)
	else:
		w.badan.angkat = 0.0
		w.badan.bungkuk = 0.0
		alat.rotation.x = -.34

func tutup(ok: bool):
	if tertutup:
		return
	tertutup = true
	if not ok:
		perbarui.call(0.0)
	w.badan.angkat = 0.0
	w.badan.bungkuk = 0.0
	w.badan.pegang = barang_awal
	w.barang.visible = barang_awal
	alat.queue_free()
	kamera_awal.make_current()
	selesai.emit(ok)
