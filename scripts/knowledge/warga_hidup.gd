extends Node3D
# Warga beranimasi: mengobrol, melambai, menari, melompat, duduk, bermain prosotan/ayunan/jungkat-jungkit.

const KULIT = Color("ffd2a6")
const CELANA = Color("33467a")
const RAMBUT = Color("4a2f22")
const UCAPAN = ["Hahaha!", "Seru sekali!", "Aku sudah menabung.", "Ayo main!", "Wah, keren!", "Jajan yuk!"]
static var _mesh := {}
static var _bahan: StandardMaterial3D

var mode := "ngobrol"
var waktu := 0.0
var skala := 1.3
var dasar := Vector3.ZERO
var kepala: Node3D
var lengan := []
var paha := []
var betis := []
var bicara: Label3D
var cek_jarak := 0.0
var jauh_kamera := false
var rute := []      # untuk prosotan: [posisi, lama_detik, gaya, arah_hadap]

# mesh dipakai bersama oleh semua warga (hemat memori dan draw call)
static func kubus(nama: String, bagian: Array) -> ArrayMesh:
	if _mesh.has(nama):
		return _mesh[nama]
	if _bahan == null:
		_bahan = StandardMaterial3D.new()
		_bahan.vertex_color_use_as_albedo = true
		_bahan.vertex_color_is_srgb = true
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	for d in bagian:
		var kotak := BoxMesh.new()
		kotak.size = d[1]
		var a := kotak.get_mesh_arrays()
		var awal := v.size()
		for i in a[Mesh.ARRAY_VERTEX].size():
			v.append(a[Mesh.ARRAY_VERTEX][i] + d[0])
			n.append(a[Mesh.ARRAY_NORMAL][i])
			c.append(d[2])
		for i in a[Mesh.ARRAY_INDEX]:
			idx.append(awal + i)
	var isi := []
	isi.resize(Mesh.ARRAY_MAX)
	isi[Mesh.ARRAY_VERTEX] = v
	isi[Mesh.ARRAY_NORMAL] = n
	isi[Mesh.ARRAY_COLOR] = c
	isi[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, isi)
	m.surface_set_material(0, _bahan)
	_mesh[nama] = m
	return m

func bagian(induk: Node3D, mesh: ArrayMesh, pos := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	m.visibility_range_end = 75.0
	induk.add_child(m)
	return m

func sendi(induk: Node3D, pos: Vector3) -> Node3D:
	var s := Node3D.new()
	s.position = pos
	induk.add_child(s)
	return s

func buat(baju: Color, gaya: String, ukuran: float, benih: int):
	mode = gaya
	skala = ukuran
	scale = Vector3.ONE * ukuran
	waktu = (benih % 97) * 0.37
	var k := baju.to_html(false)
	bagian(self, kubus("badan" + k, [[Vector3.ZERO, Vector3(0.8, 0.95, 0.5), baju]]), Vector3(0, 1.25, 0))
	kepala = sendi(self, Vector3(0, 1.75, 0))
	var kp := [[Vector3(0, 0.4, 0), Vector3(0.75, 0.75, 0.7), KULIT], [Vector3(0, 0.8, -0.05), Vector3(0.85, 0.25, 0.8), RAMBUT],
		[Vector3(-0.17, 0.45, 0.36), Vector3(0.1, 0.12, 0.05), Color("20243a")], [Vector3(0.17, 0.45, 0.36), Vector3(0.1, 0.12, 0.05), Color("20243a")],
		[Vector3(0, 0.22, 0.36), Vector3(0.26, 0.06, 0.04), Color("b5524a")]]
	bagian(kepala, kubus("kepala", kp))
	for x in [-1.0, 1.0]:
		var bahu := sendi(self, Vector3(x * 0.52, 1.68, 0))
		bagian(bahu, kubus("lengan" + k, [[Vector3(0, -0.3, 0), Vector3(0.22, 0.65, 0.26), baju.darkened(0.15)],
			[Vector3(0, -0.74, 0), Vector3(0.2, 0.22, 0.22), KULIT]]))
		lengan.append(bahu)
		var pinggul := sendi(self, Vector3(x * 0.2, 0.77, 0))
		bagian(pinggul, kubus("paha", [[Vector3(0, -0.19, 0), Vector3(0.28, 0.4, 0.32), CELANA]]))
		var lutut := sendi(pinggul, Vector3(0, -0.38, 0))
		bagian(lutut, kubus("betis", [[Vector3(0, -0.16, 0), Vector3(0.27, 0.34, 0.3), CELANA],
			[Vector3(0, -0.34, 0.05), Vector3(0.3, 0.12, 0.42), Color("d9433b")]]))
		paha.append(pinggul)
		betis.append(lutut)
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.mesh != _mesh["badan" + k]:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if benih % 5 == 0 and gaya in ["ngobrol", "duduk"]:
		bicara = Label3D.new()
		bicara.text = UCAPAN[benih % UCAPAN.size()]
		bicara.position.y = 3.3
		bicara.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		bicara.pixel_size = 0.008
		bicara.font_size = 40
		bicara.outline_size = 12
		bicara.visible = false
		add_child(bicara)

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	dasar = position
	pose(0.0)

func _process(delta: float):
	waktu += delta
	cek_jarak -= delta
	if jauh_kamera and cek_jarak > 0.0:
		return
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var jarak := k.global_position.distance_to(global_position)
	jauh_kamera = jarak > 90.0
	cek_jarak = 0.25 if jauh_kamera else 0.0
	if bicara:
		bicara.visible = jarak < 16.0 and fmod(waktu, 7.0) < 2.5
	if jarak < 75.0:
		pose(waktu)

func duduk_kaki(ayun: float):
	for i in 2:
		paha[i].rotation.x = -PI / 2
		betis[i].rotation.x = PI / 2 + sin(waktu * 3.0 + i * PI) * ayun

func nol():
	for i in 2:
		lengan[i].rotation = Vector3.ZERO
		paha[i].rotation = Vector3.ZERO
		betis[i].rotation = Vector3.ZERO
	kepala.rotation = Vector3.ZERO

func langkah(t: float):
	for i in 2:
		var s := sin(t * 8.0 + i * PI)
		paha[i].rotation.x = s * 0.6
		betis[i].rotation.x = maxf(0.0, -s) * 0.7
		lengan[i].rotation.x = -s * 0.5

func lambai(t: float):
	lengan[1].rotation = Vector3(0, 0, 2.6 + sin(t * 9.0) * 0.35)

func pose(t: float):
	nol()
	match mode:
		"ngobrol":
			# bergiliran: bicara sambil menggerakkan tangan, lalu mendengarkan
			var giliran := fmod(t, 7.0)
			position.y = dasar.y + absf(sin(t * 2.0)) * 0.03
			if giliran < 2.5:
				lengan[0].rotation.x = -0.7 + sin(t * 6.0) * 0.4
				lengan[1].rotation.x = -0.5 + cos(t * 5.0) * 0.4
				kepala.rotation.x = sin(t * 7.0) * 0.12
			elif giliran > 5.8:
				lambai(t)
			else:
				kepala.rotation = Vector3(maxf(0.0, sin(t * 4.0)) * 0.2, sin(t * 0.9) * 0.35, 0)
		"lompat":
			var s := absf(sin(t * 4.0))
			position.y = dasar.y + s * 0.6
			for i in 2:
				lengan[i].rotation.z = (-1.0 if i == 0 else 1.0) * (0.4 + s * 2.2)
				paha[i].rotation.x = -(1.0 - s) * 0.4
				betis[i].rotation.x = (1.0 - s) * 0.8
		"tari":
			rotation.z = sin(t * 4.0) * 0.12
			position.y = dasar.y + absf(sin(t * 4.0)) * 0.15
			for i in 2:
				lengan[i].rotation.z = (-1.0 if i == 0 else 1.0) * (2.0 + sin(t * 4.0 + i * PI) * 0.6)
				paha[i].rotation.x = maxf(0.0, sin(t * 4.0 + i * PI)) * -0.5
				betis[i].rotation.x = -paha[i].rotation.x
			kepala.rotation.z = sin(t * 4.0) * 0.2
		"duduk":
			duduk_kaki(0.15)
			kepala.rotation = Vector3(sin(t * 1.7) * 0.08, sin(t * 0.7) * 0.6, 0)
			for i in 2:
				lengan[i].rotation.x = -0.6
			if fmod(t, 11.0) > 9.0:
				lambai(t)
		"ayun":
			duduk_kaki(0.6)
			for i in 2:
				lengan[i].rotation.x = -2.2
		"jungkit":
			duduk_kaki(0.1)
			for i in 2:
				lengan[i].rotation.x = -1.1
		"prosotan":
			main_prosotan(t)

func main_prosotan(t: float):
	var total := 0.0
	for r in rute:
		total += r[1]
	if total <= 0.0:
		return
	var sisa := fmod(t, total)
	for i in rute.size():
		var r: Array = rute[i]
		if sisa > r[1]:
			sisa -= r[1]
			continue
		var f: float = sisa / r[1]
		var tujuan: Array = rute[(i + 1) % rute.size()]
		var gaya: String = r[2]
		position = r[0].lerp(tujuan[0], f * f if gaya == "luncur" else f)
		rotation.y = r[3]
		if gaya == "jalan":
			langkah(t)
		elif gaya == "panjat":
			for j in 2:
				var s := sin(t * 9.0 + j * PI)
				lengan[j].rotation.x = -2.4 + s * 0.4
				paha[j].rotation.x = -0.6 - s * 0.4
				betis[j].rotation.x = 0.9 + s * 0.4
		elif gaya == "luncur":
			for j in 2:
				paha[j].rotation.x = -PI / 2
				betis[j].rotation.x = 0.15
				lengan[j].rotation.z = (-1.0 if j == 0 else 1.0) * 2.5
		else: # sorak di bawah
			position.y += absf(sin(f * PI * 2.0)) * 0.4
			for j in 2:
				lengan[j].rotation.z = (-1.0 if j == 0 else 1.0) * 2.6
		return
