extends Node3D
# NPC berjalan bolak-balik; menyapa saat kamera dekat.
var asal := Vector3.ZERO
var arah := Vector3.RIGHT
var jauh := 6.0
var waktu := 0.0
var kaki := []
var sapa: Label3D

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func _process(delta: float):
	waktu += delta
	var fase := waktu * 1.6 / jauh
	position = asal + arah * sin(fase) * jauh
	var maju := arah * signf(cos(fase))
	rotation.y = atan2(maju.x, maju.z)
	for i in kaki.size():
		kaki[i].rotation.x = sin(waktu * 7.0 + i * PI) * 0.6
	var k := get_viewport().get_camera_3d()
	sapa.visible = k != null and k.global_position.distance_to(global_position) < 20.0
