extends Control

signal selesai(ok: bool)
const ASET = preload("res://scripts/nature/aset_misi.gd")
const ARAH = [Vector2i(0,-1),Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0)]
const JALUR = [
	[Vector2i(0,0),Vector2i(1,0),Vector2i(2,0),Vector2i(3,0)],
	[Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(2,1),Vector2i(3,1)],
	[Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(1,2),Vector2i(2,2),Vector2i(2,1),Vector2i(3,1)]
]
var w
var dunia := Node3D.new()
var kamera := Camera3D.new()
var status := Label.new()
var modul: Array[Node3D] = []
var kondisi: Array = []
var jalur: Array = []
var material_energi := StandardMaterial3D.new()
var material_idle := StandardMaterial3D.new()
var tutup := false

func mulai(desa):
	w = desa
	jalur = JALUR[w.jenjang]
	kondisi = w.sudut_jaringan.duplicate()
	if kondisi.size() != jalur.size():
		kondisi.clear()
		for i in jalur.size():
			kondisi.append(1 + (i % 3))
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wadah := SubViewportContainer.new()
	add_child(wadah)
	wadah.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	wadah.stretch = true
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.gui_disable_input = true
	wadah.add_child(vp)
	vp.add_child(dunia)
	ASET.pencahayaan_pratinjau(dunia)
	dunia.add_child(kamera)
	kamera.position = Vector3(0,6.8,4.9)
	kamera.look_at(Vector3.ZERO)
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.size = 8.7
	var alas := StandardMaterial3D.new()
	alas.albedo_color = Color("496876")
	material_idle.albedo_color = Color("f4b977")
	material_energi.albedo_color = Color("7bfaea")
	material_energi.emission_enabled = true
	material_energi.emission = Color("31bba0")
	balok(dunia,Vector3(0,-0.22,0),Vector3(7.3,0.4,4.5),alas)
	balok(dunia,titik(jalur[0])+Vector3.LEFT*.85,Vector3(.42,.5,.8),material_energi)
	balok(dunia,titik(jalur.back())+Vector3.RIGHT*.85,Vector3(.42,.5,.8),material_idle)
	for i in jalur.size():
		var node := Node3D.new()
		dunia.add_child(node)
		node.position = titik(jalur[i])
		modul.append(node)
		balok(node,Vector3.ZERO,Vector3(1.03,.14,1.03),alas)
		var masuk: Vector2i = Vector2i.LEFT if i == 0 else jalur[i-1] - jalur[i]
		var keluar: Vector2i = Vector2i.RIGHT if i == jalur.size()-1 else jalur[i+1] - jalur[i]
		for arah in [masuk, keluar]:
			var offset := Vector3(arah.x, 0, arah.y)
			var penghubung := balok(node,offset * 0.29 + Vector3.UP * 0.1,Vector3(.20,.075,.59),material_idle)
			penghubung.rotation.y = PI * 0.5 if arah.x else 0.0
		node.rotation.y = kondisi[i] * PI / 2.0
	var baris := HBoxContainer.new()
	add_child(baris)
	baris.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	baris.offset_bottom = -18
	baris.grow_vertical = Control.GROW_DIRECTION_BEGIN
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.x = 225
	baris.add_child(status)
	var keluar := Button.new()
	keluar.text = "Kembali"
	keluar.pressed.connect(akhiri.bind(false))
	baris.add_child(keluar)
	var uji := Button.new()
	uji.text = "Uji jaringan"
	uji.pressed.connect(uji_jaringan)
	baris.add_child(uji)
	perbarui()

func titik(sel: Vector2i) -> Vector3:
	return Vector3((sel.x - 1.5) * 1.25, 0, (sel.y-1) * 1.25)

func balok(induk: Node3D, p: Vector3, u: Vector3, m: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = u
	mesh.material = m
	node.mesh = mesh
	induk.add_child(node)
	node.position = p
	return node

func perbarui() -> int:
	var tersambung := 0
	for i in jalur.size():
		var lurus: bool = i > 0 and i < jalur.size()-1 and jalur[i-1] + jalur[i+1] == jalur[i] * 2
		var tepat: bool = kondisi[i] == 0 or (lurus and kondisi[i] == 2)
		if tersambung == i and tepat:
			tersambung += 1
		for k in [1,2]:
			modul[i].get_child(k).material_override = material_energi if i < tersambung else material_idle
	status.text = "%d/%d modul tersambung. Ketuk modul untuk memutar." % [tersambung, jalur.size()]
	return tersambung

func uji_jaringan():
	if tutup:
		return
	if perbarui() == jalur.size():
		status.text = "Daya sudah mencapai baterai."
		w.bunyi([523,784,1047])
		akhiri(true)
	else:
		status.text += "\nLanjutkan dari ujung jalur yang menyala."

func _unhandled_input(event: InputEvent):
	if tutup:
		return
	if event.is_action_pressed("ui_cancel"):
		akhiri(false)
		return
	if not (event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)) or not event.pressed:
		return
	var layar: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var hit: Variant = Plane(Vector3.UP, .1).intersects_ray(kamera.project_ray_origin(layar),kamera.project_ray_normal(layar))
	if hit == null:
		return
	for i in modul.size():
		if Vector2(hit.x - modul[i].position.x,hit.z - modul[i].position.z).length() < .58:
			kondisi[i] = (int(kondisi[i]) + 1) % 4
			modul[i].rotation.y = kondisi[i] * PI / 2.0
			w.sudut_jaringan = kondisi.duplicate()
			w.simpan()
			perbarui()
			get_viewport().set_input_as_handled()
			return

func akhiri(ok: bool):
	if tutup:
		return
	tutup = true
	selesai.emit(ok)
