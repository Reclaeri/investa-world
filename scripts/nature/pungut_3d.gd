extends Control

signal selesai(ok: bool)
const ASET = preload("res://scripts/nature/aset_misi.gd")
var w
var kamera := Camera3D.new()
var kamera_awal: Camera3D
var alas := Node3D.new()
var alat := Node3D.new()
var sampah: Node3D
var posisi_asal: Vector3
var tujuan: Vector3
var jenis_organik := false
var menahan := false
var dijepit := false
var aktif := false
var pesan := Label.new()

func mulai(desa, objek: Node3D, jenis: int):
	w = desa
	sampah = objek
	posisi_asal = sampah.global_position
	jenis_organik = jenis == 0
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	kamera_awal = get_viewport().get_camera_3d()
	add_child(alas)
	tujuan = posisi_asal + Vector3(1.85,0.15,0.3)
	alas.position = tujuan - Vector3.UP * 0.30
	ASET.buat(alas,"Investakidz_Waste_Collection/01_Collection_Basket.glb",Vector3.ZERO,1.7)
	add_child(alat)
	alat.position = posisi_asal + Vector3(-1,0.1,0.8)
	var nama := "02_Broom.glb" if jenis_organik else "01_Litter_Picker.glb"
	var model := ASET.buat(alat,"Investakidz_Cleaning_Tools/" + nama,Vector3.ZERO,1.5)
	if model:
		model.rotation.z = -0.85
	add_child(kamera)
	kamera.global_transform = kamera_awal.global_transform
	kamera.make_current()
	var fokus := posisi_asal.lerp(tujuan,0.45)
	var akhir := Transform3D(Basis.IDENTITY,fokus + Vector3(0,4.8,3.8)).looking_at(fokus)
	var gerak := create_tween()
	gerak.tween_property(kamera,"global_transform",akhir,0.42).set_trans(Tween.TRANS_SINE)
	var bar := VBoxContainer.new()
	add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_bottom = -18
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pesan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pesan.add_theme_constant_override("outline_size", 6)
	pesan.text = "Tahan dan geser sapu untuk mendorong sampah ke wadah." if jenis_organik else "Tekan dekat sampah, lalu tahan dan geser penjepit ke keranjang."
	bar.add_child(pesan)
	var tombol := Button.new()
	tombol.text = "Kembali"
	tombol.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tombol.pressed.connect(akhiri.bind(false))
	bar.add_child(tombol)
	await gerak.finished
	aktif = true

func _unhandled_input(event: InputEvent):
	if not aktif:
		return
	if event.is_action_pressed("ui_cancel"):
		akhiri(false)
		return
	if not (event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT:
			return
		menahan = event.pressed
		if not menahan:
			if dijepit and sampah.global_position.distance_to(tujuan) < 0.7:
				akhiri(true)
			elif dijepit:
				dijepit = false
				sampah.global_position = posisi_asal
				pesan.text = "Arahkan penjepit hingga tepat di atas keranjang, lalu lepaskan."
			return
	if not menahan:
		return
	var titik: Variant = Plane(Vector3.UP,posisi_asal.y).intersects_ray(
		kamera.project_ray_origin(event.position),kamera.project_ray_normal(event.position))
	if titik == null:
		return
	var gerak: Vector3 = titik - alat.position
	alat.position = titik
	if jenis_organik:
		if sampah.global_position.distance_to(titik) < 0.66:
			sampah.global_position += gerak.limit_length(0.48)
		if sampah.global_position.distance_to(tujuan) < 0.58:
			akhiri(true)
	else:
		if not dijepit and sampah.global_position.distance_to(titik) < 0.63:
			dijepit = true
			w.bunyi([480,580])
		if dijepit:
			sampah.global_position = alat.position + Vector3.UP * 0.14
	get_viewport().set_input_as_handled()

func akhiri(ok: bool):
	if not aktif:
		return
	aktif = false
	if ok:
		var turun := create_tween()
		turun.tween_property(sampah,"global_position",tujuan - Vector3.UP * 0.26,0.28)
		await turun.finished
	else:
		sampah.global_position = posisi_asal
	kamera_awal.make_current()
	selesai.emit(ok)
