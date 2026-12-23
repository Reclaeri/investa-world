extends Node3D
const Waktu = preload("res://scripts/knowledge/waktu.gd")
var musim_lalu := -1
# Daun berguguran di siang hari dan kunang-kunang di malam hari, mengikuti pemain.
var daun := butiran(Color("d99a45"), Vector3(0.28, 0.02, 0.18), 70, 7.0, Vector3(0.5, -1.1, 0.25), 9.0, false)
var kunang := butiran(Color("e9ff8a"), Vector3(0.1, 0.1, 0.1), 50, 5.0, Vector3(0, 0.05, 0), 3.0, true)

func butiran(c: Color, ukuran: Vector3, jumlah: int, umur: float, jatuh: Vector3, tinggi: float, nyala: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = ukuran
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = c
	if nyala:
		bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = bahan
	p.mesh = m
	p.amount = jumlah
	p.lifetime = umur
	p.preprocess = umur
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(24, 1.5 if nyala else 1.0, 24)
	p.position.y = 2.0 if nyala else tinggi
	p.gravity = Vector3.ZERO
	p.direction = jatuh.normalized() if not nyala else Vector3.UP
	p.spread = 15.0 if not nyala else 180.0
	p.initial_velocity_min = jatuh.length() * 0.7 if not nyala else 0.1
	p.initial_velocity_max = jatuh.length() * 1.2 if not nyala else 0.5
	p.angle_max = 0.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(daun)
	add_child(kunang)

func _process(_delta: float):
	var k := get_viewport().get_camera_3d()
	if k:
		position = Vector3(k.global_position.x, 0, k.global_position.z)
	var jam: float = get_parent().get_node("Waktu").jam
	var malam := jam < 5.5 or jam > 18.5
	if musim_lalu != int(Waktu.musim_bunga):
		musim_lalu = int(Waktu.musim_bunga)
		daun.mesh.material.albedo_color = Color("ffb4ce") if Waktu.musim_bunga else Color("d99a45")
		daun.mesh.size = Vector3(0.16,0.04,0.15) if Waktu.musim_bunga else Vector3(0.28,0.02,0.18)
		daun.angular_velocity_max = 115.0
		daun.angular_velocity_min = 35.0
		daun.restart()
	daun.emitting = not malam
	kunang.emitting = malam
