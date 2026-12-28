extends Node3D
# Gerak bolak-balik untuk ayunan dan jungkat-jungkit.
var sumbu := Vector3.RIGHT
var sudut := 0.6
var fase := 0.0
var waktu := 0.0

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func _process(delta: float):
	waktu += delta
	basis = Basis(sumbu, sin(waktu * 2.0 + fase) * sudut)
