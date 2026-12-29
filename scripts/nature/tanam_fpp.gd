extends Node3D

signal selesai(ok: bool)

const Pot = preload("res://scripts/nature/pot_tanam.gd")
const SELESAI_SIRAM := 1.65
const AKSI = ["Masukkan bibit", "Tabur pupuk", "Tahan untuk menyiram", "Kembali ke taman"]
const PETUNJUK = [
	"Letakkan bibit di tengah pot yang sudah berisi tanah.",
	"Taburkan kompos di atas tanah untuk memberi nutrisi.",
	"Tahan tombol siram atau Spasi sampai tanah cukup lembap.",
	"Tanaman sudah tumbuh. Lanjutkan ke pot berikutnya."
]
var w
var pot: Node3D
var kamera := Camera3D.new()
var kamera_awal: Camera3D
var alat: Node3D
var layer := CanvasLayer.new()
var judul := Label.new()
var petunjuk := Label.new()
var aksi := Button.new()
var meter := ProgressBar.new()
var tetes: Array[MeshInstance3D] = []
var fase := 0
var air := 0.0
var menyiram := false
var sibuk := true
var tertutup := false
var model_awal := true
var barang_awal := true
var pot_awalnya_tumbuh := false
var waktu_tetes := 0.0

func mulai(desa, pot_dipilih: Node3D, nomor: int, jumlah: int, latihan: bool):
	w = desa
	pot = pot_dipilih
	pot_awalnya_tumbuh = latihan
	pot.pulihkan(false)
	kamera_awal = get_viewport().get_camera_3d()
	model_awal = w.badan.model.visible
	barang_awal = w.barang.visible
	w.badan.model.hide()
	w.barang.hide()

	add_child(kamera)
	kamera.global_transform = kamera_awal.global_transform
	kamera.fov = kamera_awal.fov
	kamera.make_current()
	var tanah: Vector3 = pot.tinggi_tanah()
	var arah: Vector3 = (w.pemain.global_position - tanah).slide(Vector3.UP).normalized()
	if arah.is_zero_approx():
		arah = Vector3.FORWARD
	var mata := tanah + arah * 1.34 + Vector3.UP * 1.04
	var transisi := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	transisi.tween_property(kamera, "global_transform", Transform3D(Basis.IDENTITY,mata).looking_at(tanah+Vector3.UP*.13), .42)
	transisi.tween_property(kamera, "fov", 57.0, .42)
	buat_panel(nomor, jumlah, latihan)
	buat_tetes()
	perbarui_alat()
	await transisi.finished
	sibuk = false
	perbarui_petunjuk()

func buat_panel(nomor: int, jumlah: int, latihan: bool):
	layer.layer = 25
	add_child(layer)
	var tata := VBoxContainer.new()
	layer.add_child(tata)
	tata.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	tata.offset_left = 18
	tata.offset_right = -18
	tata.offset_bottom = -16
	tata.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var tengah := CenterContainer.new()
	tata.add_child(tengah)
	var panel := PanelContainer.new()
	tengah.add_child(panel)
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("153e39f5")
	gaya.border_color = Color("83d9a0")
	gaya.set_border_width_all(2)
	gaya.set_corner_radius_all(18)
	gaya.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", gaya)
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	isi.add_theme_constant_override("separation", 6)
	judul.text = ("Latihan" if latihan else "Pot %d/%d" % [nomor, jumlah]) + "  •  " + pot.nama_tanaman()
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_size_override("font_size", 23)
	judul.add_theme_color_override("font_color", Color("d6ffc9"))
	isi.add_child(judul)
	petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(petunjuk)
	meter.max_value = SELESAI_SIRAM
	meter.show_percentage = true
	meter.custom_minimum_size.y = 20
	meter.hide()
	isi.add_child(meter)
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	isi.add_child(baris)
	aksi.custom_minimum_size = Vector2(174, 42)
	aksi.focus_mode = Control.FOCUS_NONE
	aksi.pressed.connect(kerjakan)
	aksi.button_down.connect(func(): atur_siram(true))
	aksi.button_up.connect(func(): atur_siram(false))
	baris.add_child(aksi)
	var kembali := Button.new()
	kembali.text = "Keluar"
	kembali.pressed.connect(tutup.bind(false))
	baris.add_child(kembali)
	tengah.resized.connect(func():
		panel.custom_minimum_size.x = minf(500.0, tengah.size.x))
	perbarui_petunjuk()

func perbarui_petunjuk():
	petunjuk.text = "%d/3  •  %s" % [mini(fase + 1,3), PETUNJUK[fase]]
	aksi.text = AKSI[fase]
	aksi.disabled = sibuk
	meter.visible = fase == 2

func perbarui_alat():
	if is_instance_valid(alat):
		alat.hide()
		alat.queue_free()
		alat = null
	if fase == 0:
		alat = Pot.ASET.buat(kamera, Pot.KIT + "02_Seed_Pouch.glb", Vector3(.35,-.36,-.88), 1.65)
	elif fase == 1:
		alat = Pot.ASET.buat(kamera, Pot.KIT + "03_Compost_Bucket.glb", Vector3(.36,-.41,-1.0), 1.22)
	elif fase == 2:
		alat = load("res://aset/kindness/properti/gembor.glb").instantiate()
		kamera.add_child(alat)
		alat.position = Vector3(.37,-.38,-1.02)
		alat.rotation.y = PI
		alat.scale = Vector3.ONE * .55

func buat_tetes():
	var mesh := SphereMesh.new()
	mesh.radius = .025
	mesh.height = .074
	mesh.radial_segments = 6
	mesh.rings = 3
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = Color("7edceb")
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = bahan
	for i in 10:
		var butir := MeshInstance3D.new()
		butir.mesh = mesh
		butir.hide()
		add_child(butir)
		tetes.append(butir)

func kerjakan():
	if sibuk or tertutup:
		return
	if fase == 3:
		tutup(true)
		return
	if fase == 2:
		return
	sibuk = true
	perbarui_petunjuk()
	var asal := alat.position
	var tuang := create_tween().set_trans(Tween.TRANS_SINE)
	tuang.tween_property(alat, "position", Vector3(.12,-.12,-1.23), .32)
	tuang.parallel().tween_property(alat, "rotation:z", -1.15, .32)
	tuang.tween_callback(func():
		if fase == 0:
			pot.tampilkan_tanaman(0, true)
		else:
			pot.bahan_tanah.albedo_color = Pot.TANAH_SUBUR
		w.bunyi([520,690]))
	tuang.tween_interval(.22)
	tuang.tween_property(alat, "position", asal, .25)
	await tuang.finished
	fase += 1
	sibuk = false
	perbarui_alat()
	perbarui_petunjuk()

func atur_siram(nilai: bool):
	menyiram = nilai and fase == 2 and not sibuk and not tertutup

func _input(event: InputEvent):
	if tertutup:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
	elif fase == 2 and event is InputEventKey and event.physical_keycode == KEY_SPACE and not event.echo:
		get_viewport().set_input_as_handled()
		atur_siram(event.pressed)

func _process(delta: float):
	if fase != 2 or sibuk or tertutup:
		return
	alat.rotation.z = move_toward(alat.rotation.z, -.62 if menyiram else 0.0, delta * 4.5)
	var tanah: Vector3 = pot.tinggi_tanah()
	var sumber := kamera.to_global(Vector3(.22,-.24,-1.24))
	for i in tetes.size():
		var butir := tetes[i]
		butir.visible = menyiram
		if menyiram:
			var t := fposmod(waktu_tetes * 2.0 + float(i) / tetes.size(), 1.0)
			butir.global_position = sumber.lerp(tanah+Vector3(sin(i*4.0)*.18,.03,cos(i*4.0)*.18), t*t)
	if not menyiram:
		return
	waktu_tetes += delta
	air = minf(SELESAI_SIRAM, air + delta)
	meter.value = air
	pot.bahan_tanah.albedo_color = Pot.TANAH_SUBUR.lerp(Pot.TANAH_BASAH, air / SELESAI_SIRAM)
	if air >= SELESAI_SIRAM:
		tumbuhkan()

func tumbuhkan():
	sibuk = true
	menyiram = false
	for butir in tetes:
		butir.hide()
	aksi.disabled = true
	petunjuk.text = "Tanah sudah lembap. Lihat tanamannya tumbuh!"
	alat.hide()
	var tanah: Vector3 = pot.tinggi_tanah()
	var arah := kamera.global_basis.z.slide(Vector3.UP).normalized()
	var mata := tanah + arah * 2.55 + Vector3.UP * 1.15
	var bingkai := Transform3D(Basis.IDENTITY, mata).looking_at(tanah + Vector3.UP * .72)
	create_tween().tween_property(kamera, "global_transform", bingkai, .85).set_trans(Tween.TRANS_SINE)
	for tahap_tumbuh in [1,2,3]:
		pot.tampilkan_tanaman(tahap_tumbuh, true)
		w.bunyi([550 + 95*tahap_tumbuh])
		await get_tree().create_timer(.52).timeout
		if tertutup:
			return
	fase = 3
	sibuk = false
	perbarui_alat()
	perbarui_petunjuk()

func tutup(ok: bool):
	if tertutup:
		return
	tertutup = true
	menyiram = false
	var berhasil := ok or fase == 3
	layer.hide()
	pot.pulihkan(pot_awalnya_tumbuh or berhasil)
	w.badan.model.visible = model_awal
	w.barang.visible = barang_awal
	kamera_awal.make_current()
	selesai.emit(berhasil)
