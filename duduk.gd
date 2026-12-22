extends Node
# Dekat bangku muncul tombol "Duduk" (atau tekan F). Spasi atau F untuk berdiri.
var dunia: Node3D
var tombol: Button
var kursi: Node3D
var tekan_sebelum := false
var spasi_sebelum := false

func _ready():
	dunia = get_parent()
	tombol = dunia.tombol(dunia.ui, "Duduk (F)", ganti)
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	tombol.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tombol.offset_top = -130
	tombol.offset_bottom = -74

func _physics_process(_d):
	if not dunia.duduk:
		kursi = null
		for k in get_tree().get_nodes_in_group("kursi"):
			if k.global_position.distance_to(dunia.pemain.position) < 2.5:
				kursi = k
	tombol.visible = kursi != null and not dunia.terkunci
	var f := Input.is_physical_key_pressed(KEY_F)
	if f and not tekan_sebelum and tombol.visible:
		ganti()
	tekan_sebelum = f
	# berdiri saat spasi dilepas, supaya karakter tidak langsung melompat
	var spasi := Input.is_physical_key_pressed(KEY_SPACE)
	if dunia.duduk and spasi_sebelum and not spasi:
		ganti()
	spasi_sebelum = spasi

func ganti():
	if kursi == null:
		return
	dunia.duduk = not dunia.duduk
	var p: CharacterBody3D = dunia.pemain
	p.velocity = Vector3.ZERO
	p.get_child(0).disabled = dunia.duduk
	var depan := kursi.global_basis.z
	p.position = kursi.global_position + (Vector3.ZERO if dunia.duduk else depan * 1.3 + Vector3(0, 0.1, 0))
	dunia.badan.rotation.y = atan2(-depan.x, -depan.z)
	tombol.text = "Berdiri (F)" if dunia.duduk else "Duduk (F)"
