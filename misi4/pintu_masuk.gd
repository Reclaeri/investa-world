extends Node3D
# Misi 4: bangunan Perpustakaan Kuno di Knowledge Island, pintu beranimasi,
# dan perpindahan ke/dari interior tanpa memuat ulang dunia.

const MODEL = preload("res://misi4/aset/bangunan_perpustakaan.glb")
const SKALA = 0.75
const POS = Vector3(35, 0, -137)
const PINTU = POS + Vector3(0, 0, 11.85)
const INTERIOR = preload("res://misi4/perpustakaan.tscn")
const DEPAN_PINTU = Vector3(35, 1.2, -127.4)
const DALAM = Vector3(35, 1.2, -128.7)
const KAKI_TANGGA = Vector3(35, 0, -124.8)

static var luar: Node = null   # dunia luar, disimpan selama pemain di dalam

var sibuk := false
var daun: Array = []           # [engsel, sudut terbuka]
var suara_aktif: Array = []

func _ready():
	var gedung := Node3D.new()
	gedung.position = POS
	gedung.scale = Vector3.ONE * SKALA
	add_child(gedung)
	var model: Node3D = MODEL.instantiate()
	model.rotation.x = -PI / 2  # model memakai sumbu Z sebagai tinggi
	model.position.y = 2.72     # angkat agar alasnya tidak tenggelam
	gedung.add_child(model)
	# warna model tersimpan di vertex, dan normal harus dibuat sendiri
	var cat := StandardMaterial3D.new()
	cat.vertex_color_use_as_albedo = true
	cat.vertex_color_is_srgb = true
	cat.roughness = 0.9
	for m in model.find_children("*", "MeshInstance3D", true, false):
		m.material_override = cat
		var st := SurfaceTool.new()
		st.create_from(m.mesh, 0)
		st.deindex()
		st.generate_normals()
		m.mesh = st.commit()
	_balik_tangga(model)
	_buat_pintu(gedung, model)
	var badan := StaticBody3D.new()
	var k := CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = Vector3(28.5, 10.5, 19.95)
	badan.position = POS + Vector3(0, 5.25, 0.6)
	badan.add_child(k)
	add_child(badan)
	get_parent().papan("PERPUSTAKAAN KUNO\nMisi 4 - The Lost Library", POS + Vector3(0, 14.5, 2), Color("ffe08a"), 56)

func _bagian(model: Node3D, nomor: String) -> Node3D:
	return model.find_child("bagian_bangunan_" + nomor, true, false)

# Di file model, anak tangga tertinggi berada paling jauh dari pintu: tukar urutannya.
func _balik_tangga(model: Node3D):
	for d in [["055", 1.856], ["056", 0.619], ["057", -0.619], ["058", -1.856]]:
		var a := _bagian(model, d[0])
		if a:
			a.global_position.z += d[1]

func _buat_pintu(gedung: Node3D, model: Node3D):
	# lubang gelap di balik daun pintu
	var lubang := MeshInstance3D.new()
	lubang.mesh = QuadMesh.new()
	lubang.mesh.size = Vector2(3.04, 2.75) / SKALA
	var bahan := StandardMaterial3D.new()
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bahan.albedo_color = Color("24150c")
	lubang.material_override = bahan
	gedung.add_child(lubang)
	lubang.global_position = Vector3(35, 2.635, -128.268)
	for d in [[33.476, -1.75, ["047", "048", "049"]], [36.524, 1.75, ["050", "051"]]]:
		var engsel := Node3D.new()
		gedung.add_child(engsel)
		engsel.global_position = Vector3(d[0], 0, -128.26)
		for nomor in d[2]:
			var a := _bagian(model, nomor)
			# tiang tengah ikut daun kiri
			if a:
				a.reparent(engsel)
		daun.append([engsel, d[1]])

func _gerak_pintu(buka: bool):
	get_parent().bunyi([196, 262] if buka else [147, 110])
	var tw := create_tween().set_parallel()
	for d in daun:
		tw.tween_property(d[0], "rotation:y", d[1] if buka else 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	await tw.finished

# Jalan otomatis melewati titik-titik (tabrakan dimatikan selama animasi).
func _jalan(titik: Array):
	var w = get_parent()
	for tujuan in titik:
		var awal: Vector3 = w.pemain.position
		var lama := maxf(awal.distance_to(tujuan) / 5.0, 0.05)
		var arah: Vector3 = (tujuan - awal).normalized()
		w.badan.rotation.y = atan2(-arah.x, -arah.z)
		w.pemain.velocity = Vector3(arah.x, 0, arah.z) * 5.0
		var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tw.tween_method(func(f: float):
			w.pemain.position = awal.lerp(tujuan, f)
			_ikuti_kamera(), 0.0, 1.0, lama)
		await tw.finished
	w.pemain.velocity = Vector3.ZERO

func _ikuti_kamera():
	var w = get_parent()
	var p: Vector3 = w.pemain.position
	# kamera tetap di luar tembok saat pemain melewati pintu
	w.pivot.position = Vector3(p.x, p.y + 2.4, maxf(p.z, -124.5))

func _kunci(ya: bool):
	var w = get_parent()
	sibuk = ya
	w.terkunci = ya
	w.set_physics_process(not ya)
	if ya:
		w.pivot.rotation.y = 0.0
		w.tombol_bicara.visible = false

func _physics_process(_delta):
	var w = get_parent()
	if sibuk or w.terkunci or w.pemain == null or w.sedang_mengantar():
		return
	if w.pemain.position.distance_to(PINTU) < 1.5:
		masuk()

func masuk():
	var w = get_parent()
	if sibuk or w.terkunci or w.sedang_mengantar():
		return
	# Turun dahulu apabila pemain datang dengan sepeda.
	if is_instance_valid(w.sepeda) and w.sepeda.dinaiki:
		w.sepeda.ganti()
		if w.sepeda.dinaiki:
			return
	w.simpan_progres()
	_kunci(true)
	await _gerak_pintu(true)
	await _jalan([KAKI_TANGGA, DEPAN_PINTU, DALAM])
	await _gerak_pintu(false)
	await redupkan(get_tree(), 1.0)
	_ke_dalam.call_deferred()

func _ke_dalam():
	var w = get_parent()
	var pohon := get_tree()
	suara_aktif = []
	for s in w.find_children("*", "", true, false):
		if (s is AudioStreamPlayer or s is AudioStreamPlayer3D) and s.playing:
			suara_aktif.append([s, s.get_playback_position()])
	luar = w
	pohon.root.remove_child(w)
	var dalam := INTERIOR.instantiate()
	pohon.root.add_child(dalam)
	pohon.current_scene = dalam
	redupkan(pohon, 0.0)

# Dipanggil interior setelah dunia luar dipasang kembali.
func keluar():
	var w = get_parent()
	_kunci(true)
	for s in suara_aktif:
		if is_instance_valid(s[0]):
			s[0].play(s[1])
	w.pivot.get_child(0).get_child(0).make_current()
	w.pemain.position = DALAM
	w.pemain.velocity = Vector3.ZERO
	w.pemain.reset_physics_interpolation()
	_ikuti_kamera()
	w.pivot.reset_physics_interpolation()
	await redupkan(get_tree(), 0.0)
	await _gerak_pintu(true)
	await _jalan([DEPAN_PINTU, KAKI_TANGGA, PINTU + Vector3(0, 0, 3)])
	await _gerak_pintu(false)
	w.posisi_aman = w.pemain.position
	_kunci(false)
	if w.boleh_keluar() and not w.portal.has(0):
		w.gerbang(Vector3(0, 0, 28), 0, "Kembali ke Lobby")

# Layar meredup sebentar (bukan layar loading).
static func redupkan(pohon: SceneTree, alfa: float):
	var lapis: CanvasLayer = pohon.root.get_node_or_null("Redup")
	if lapis == null:
		lapis = CanvasLayer.new()
		lapis.name = "Redup"
		lapis.layer = 30
		var kotak := ColorRect.new()
		kotak.color = Color(0, 0, 0, 0)
		kotak.set_anchors_preset(Control.PRESET_FULL_RECT)
		lapis.add_child(kotak)
		pohon.root.add_child(lapis)
	var tw := lapis.create_tween()
	tw.tween_property(lapis.get_child(0), "color:a", alfa, 0.25)
	await tw.finished
	if alfa == 0.0:
		lapis.queue_free()
		lapis.name = "RedupSelesai"
