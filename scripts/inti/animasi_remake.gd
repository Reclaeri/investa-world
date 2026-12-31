extends Node

var mode := "idle"
var waktu := 0.0
var jeda := 0.0
var rangka: Skeleton3D
var badan: Node3D

func _ready():
	badan = get_parent() as Node3D
	rangka = badan.find_child("*", true, false) as Skeleton3D
	for n in badan.find_children("*", "Skeleton3D", true, false):
		rangka = n
		break
	waktu = randf() * 6.0

func _process(delta):
	if not rangka:
		return
	waktu += delta
	jeda += delta
	if jeda < 0.08:
		return
	jeda = 0.0
	var kamera = get_viewport().get_camera_3d()
	if kamera and kamera.global_position.distance_squared_to(badan.global_position) > 75.0 * 75.0:
		return
	var gerak := sin(waktu * 7.0) if mode == "jalan" or mode == "prosotan" else 0.0
	pose(rangka, gerak, mode)

static func putar(rangka: Skeleton3D, nama: String, sudut: Vector3, campur := 1.0):
	var indeks := rangka.find_bone(nama)
	if indeks >= 0:
		rangka.set_bone_pose_rotation(indeks, rangka.get_bone_pose_rotation(indeks).slerp(Quaternion.from_euler(sudut), campur))

static func pose(rangka: Skeleton3D, gerak: float, gaya: String, pegang := false, campur := 1.0):
	if not rangka:
		return
	var duduk := gaya in ["duduk", "ayun", "jungkit"]
	for sisi in ["L", "R"]:
		var tanda := 1.0 if sisi == "L" else -1.0
		var paha := -1.25 if duduk else gerak * tanda * 0.42
		var lutut := 1.35 if duduk else maxf(0.0, -gerak * tanda) * 0.35
		var lengan := -0.9 if pegang else -gerak * tanda * 0.32
		if gaya == "ayun": lengan = -1.0
		elif gaya == "jungkit": lengan = -0.6
		putar(rangka, "thigh." + sisi, Vector3(paha, 0, 0), campur)
		putar(rangka, "shin." + sisi, Vector3(lutut, 0, 0), campur)
		putar(rangka, "upper_arm." + sisi, Vector3(lengan, 0, 0), campur)
