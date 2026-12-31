extends Node3D

signal selesai(berhasil: bool)

const RUTE = [Vector3(-12, 4.3, -19), Vector3(-12, 4.3, -2), Vector3(14, 4.6, 1), Vector3(10, 4.1, 11), Vector3(-8, 4.5, 4)]
var w
var drone := Node3D.new()
var lampu: StandardMaterial3D
var rotor: Array[Node3D] = []
var pesan := Label.new()
var aktif := false
var tuntas := false
var sasaran_rute := 1
var waktu := 0.0
var sisa_waktu := 0.0
var jeda_tembak := 0.0
var jeda_pesan := 0.0
var sinar: MeshInstance3D
var usia_sinar := 0.0
var boleh_dibidik := true

func mulai(desa):
	w = desa
	add_child(drone)
	drone.position = RUTE[0]
	balok(drone, Vector3.ZERO, Vector3(1.2, .4, .8), Color("734a9f"))
	lampu = balok(drone, Vector3(0, 0, .45), Vector3(.6, .24, .08), Color("ef6875")).material_override
	lampu.emission_enabled = true
	lampu.emission = Color("ef6875")
	for x in [-.85, .85]:
		for z in [-.65, .65]:
			var poros := Node3D.new()
			drone.add_child(poros)
			poros.position = Vector3(x, .2, z)
			balok(poros, Vector3.ZERO, Vector3(.85, .045, .1), Color("94dbde"))
			balok(poros, Vector3.ZERO, Vector3(.1, .045, .85), Color("94dbde"))
			rotor.append(poros)
	w.ui.add_child(pesan)
	pesan.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	pesan.offset_left = 18
	pesan.offset_top = -170
	pesan.offset_right = 620
	pesan.offset_bottom = -135
	pesan.add_theme_font_size_override("font_size", 20)
	pesan.add_theme_constant_override("outline_size", 5)
	pesan.add_theme_color_override("font_outline_color", Color("173748"))
	pesan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perbarui_pesan()

func balok(induk: Node3D, p: Vector3, ukuran: Vector3, warna: Color) -> MeshInstance3D:
	return w.balok(p, ukuran, warna, false, induk)

func target() -> Vector3:
	var p := drone.global_position
	return w.tujuan_dunia(p.x, p.z)

func jumlah() -> int:
	return 2 + w.jenjang

func mulai_kejar():
	if tuntas or aktif:
		return
	aktif = true
	sisa_waktu = 90.0 if w.jenjang == 1 else 55.0
	w.bunyi([660, 880])
	perbarui_pesan()

func perbarui_pesan():
	var tambahan := "   %ds" % ceili(sisa_waktu) if aktif and w.jenjang > 0 else ""
	pesan.text = ("Kejar drone dan bidik dengan klik kiri." if aktif else "E  Mulai mengejar drone.") + "   %d/%d%s" % [w.drone_fakta, jumlah(), tambahan]
=======
	var instruksi := "Ketuk drone untuk membidik." if DisplayServer.is_touchscreen_available() else "Kejar drone dan bidik dengan klik kiri."
	var mulai_teks := "Dekati drone untuk mulai mengejar." if DisplayServer.is_touchscreen_available() else "E  Mulai mengejar drone."
	pesan.text = (instruksi if aktif else mulai_teks) + "   %d/%d%s" % [w.drone_fakta, jumlah(), tambahan]

func _process(delta: float):
	pesan.visible = w.ui.visible and w.tahap == 12 and not tuntas
	if w.terkunci or tuntas:
		return
	jeda_tembak = maxf(0, jeda_tembak - delta)
	jeda_pesan = maxf(0, jeda_pesan - delta)
	waktu += delta
	for poros in rotor:
		poros.rotation.y += delta * 18
	if is_instance_valid(sinar):
		usia_sinar -= delta
		if usia_sinar <= 0:
			sinar.queue_free()
	if not aktif:
		return
	var tujuan: Vector3 = RUTE[sasaran_rute]
	var arah := tujuan - drone.position
	drone.position = drone.position.move_toward(tujuan, delta * [3.0, 4.0, 5.2][w.jenjang])
	if arah.length() < .3:
		sasaran_rute = (sasaran_rute + 1) % RUTE.size()
	if w.jenjang > 0:
		sisa_waktu -= delta
		if sisa_waktu <= 0:
			w.drone_fakta = 0
			aktif = false
			boleh_dibidik = true
			drone.position = RUTE[0]
			sasaran_rute = 1
			lampu.emission = Color("ef6875")
			w.simpan()
			w.bunyi([220, 165])
			pesan.text = "Drone lolos — dekati lalu tekan E untuk ulang."
=======
			pesan.text = "Drone lolos — dekati untuk mengulang." if DisplayServer.is_touchscreen_available() else "Drone lolos — dekati lalu tekan E untuk ulang."
			jeda_pesan = 2.0
	if jeda_pesan <= 0:
		perbarui_pesan()

func _unhandled_input(event: InputEvent):
	if aktif and not tuntas and not w.terkunci and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
=======
	if not aktif or tuntas or w.terkunci:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tembak(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and event.pressed:
		tembak(event.position)
		get_viewport().set_input_as_handled()

func tembak(kursor: Vector2):
	if jeda_tembak > 0:
		return
	jeda_tembak = .3
	if not boleh_dibidik:
		pesan.text = "Kejar drone sampai cahayanya terbuka lagi."
		jeda_pesan = .7
		return
	var kamera := get_viewport().get_camera_3d()
	if kamera.is_position_behind(drone.global_position):
		return
	var awal: Vector3 = w.pemain.global_position + Vector3.UP * 1.25
	var jarak := awal.distance_to(drone.global_position)
	var arah := kamera.project_ray_normal(kursor)
	var asal := kamera.project_ray_origin(kursor)
	var akhir := asal + arah * 32
	var layar := get_viewport().get_visible_rect().size
	var bantuan: float = [minf(layar.x, layar.y) * .23, 75.0, 38.0][w.jenjang]
	var tepat := kamera.unproject_position(drone.global_position).distance_to(kursor) <= bantuan and jarak <= 26
	if tepat:
		akhir = drone.global_position
	var ray := PhysicsRayQueryParameters3D.create(awal, akhir, 1, [w.pemain.get_rid()])
	var kena := get_world_3d().direct_space_state.intersect_ray(ray)
	if not kena.is_empty():
		akhir = kena.position
		tepat = false
	if is_instance_valid(sinar):
		sinar.queue_free()
	sinar = balok(self, (awal + akhir) * .5, Vector3(.065, .065, awal.distance_to(akhir)), Color("7dece0") if tepat else Color("d0a18b"))
	sinar.look_at(akhir)
	sinar.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	usia_sinar = .16
	if not tepat:
		pesan.text = "Sinar meleset — dekatkan bidikan ke drone."
		jeda_pesan = .8
		return
	w.drone_fakta = mini(w.drone_fakta + 1, jumlah())
	w.simpan()
	w.bunyi([740, 988])
	lampu.emission = Color("7dece0")
	var kilat := create_tween()
	kilat.tween_property(drone, "scale", Vector3.ONE * .75, .1)
	kilat.tween_property(drone, "scale", Vector3.ONE, .15)
	if w.drone_fakta >= jumlah():
		tuntas = true
		aktif = false
		percikan()
		selesai.emit(true)
	else:
		boleh_dibidik = false
		jeda_tembak = 2.5
		var pulih := get_tree().create_timer(2.5)
		pulih.timeout.connect(buka_bidik)
		perbarui_pesan()

func buka_bidik():
	boleh_dibidik = true
	lampu.emission = Color("ef6875")

func percikan():
	var p := CPUParticles3D.new()
	w.add_child(p)
	p.global_position = drone.global_position
	p.amount = 14
	p.lifetime = .5
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 150
	p.initial_velocity_min = 1
	p.initial_velocity_max = 3
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * .1
	p.mesh = mesh
	p.emitting = true
	w.get_tree().create_timer(1.0).timeout.connect(p.queue_free)

func _exit_tree():
	if is_instance_valid(pesan):
		pesan.queue_free()
