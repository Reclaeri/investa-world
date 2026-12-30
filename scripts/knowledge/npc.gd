extends Node3D
# NPC berjalan bolak-balik; berhenti dan melambai saat pemain mendekat.
var asal := Vector3.ZERO
var arah := Vector3.RIGHT
var jauh := 6.0
var waktu := 0.0
var jam_hidup := 0.0
var kaki := []
var tangan := []
var sapa: Label3D
var cek_jarak := 0.0
var jauh_kamera := false

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func _process(delta: float):
	jam_hidup += delta
	# NPC di luar visibility range tidak perlu memperbarui sendi setiap frame.
	# Fase berjalan tetap maju agar kembali alami ketika kamera mendekat.
	cek_jarak -= delta
	if cek_jarak <= 0.0:
		var kamera := get_viewport().get_camera_3d()
		jauh_kamera = kamera != null and global_position.distance_squared_to(kamera.global_position) > 125.0 * 125.0
		cek_jarak = 0.25 if jauh_kamera else 0.1
	if jauh_kamera:
		waktu += delta
		sapa.visible = false
		return
	var pemain = get_parent().get("pemain")
	var menyapa: bool = pemain != null and pemain.global_position.distance_to(global_position) < 4.0
	if menyapa:
		var v: Vector3 = pemain.global_position - global_position
		rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), minf(1.0, delta * 8.0))
		position.y = asal.y
	else:
		waktu += delta
		var fase := waktu * 1.6 / jauh
		position = asal + arah * sin(fase) * jauh
		position.y += absf(sin(waktu * 7.0)) * 0.07
		var maju := arah * signf(cos(fase))
		rotation.y = atan2(maju.x, maju.z)
	for i in kaki.size():
		kaki[i].rotation.x = 0.0 if menyapa else sin(waktu * 7.0 + i * PI) * 0.6
	for i in tangan.size():
		tangan[i].rotation = Vector3(0.0 if menyapa else -sin(waktu * 7.0 + i * PI) * 0.5, 0, 0)
	if menyapa and tangan.size() > 1:
		# lengan kanan terangkat melambai
		tangan[1].rotation.z = 2.6 + sin(jam_hidup * 9.0) * 0.35
	var k := get_viewport().get_camera_3d()
	sapa.visible = k != null and k.global_position.distance_to(global_position) < 20.0
