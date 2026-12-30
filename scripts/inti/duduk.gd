extends Node
# Dekat bangku muncul tombol "Duduk" (atau tekan E). Spasi atau E untuk berdiri.
var boleh_duduk: Callable

static func tandai(induk: Node3D, posisi: Vector3, putar := 0.0) -> Marker3D:
	var titik := Marker3D.new()
	titik.position = posisi
	titik.rotation.y = putar
	titik.add_to_group("kursi")
	induk.add_child(titik)
	return titik

static func bangku_bersama(induk: Node3D, pusat: Vector3, hadap: float, jarak: float, nomor_warga: int) -> Marker3D:
	var samping := Vector3.RIGHT.rotated(Vector3.UP,hadap) * jarak
	var kursi_pemain := tandai(induk,pusat+samping,hadap)
	var warga := Node3D.new()
	warga.name = "WargaDuduk"
	warga.position = pusat-samping
	warga.rotation.y = hadap
	induk.add_child(warga)
	var model := preload("res://scripts/inti/model_warga.gd")
	model.pasang_nanti(warga,model.MODEL[posmod(nomor_warga,model.MODEL.size())],"duduk")
	return kursi_pemain

var dunia: Node3D
var tombol: Button
var kursi: Node3D
var tekan_sebelum := false
var spasi_sebelum := false

func _ready():
	dunia = get_parent()
	tombol = dunia.tombol(dunia.ui, "Duduk (E)", ganti)
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	tombol.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tombol.offset_top = -130
	tombol.offset_bottom = -74

func _physics_process(_d):
	if not dunia.duduk:
		kursi = null
		if not dunia.terkunci and dunia.area_npc() == 0 and (not boleh_duduk.is_valid() or boleh_duduk.call()):
			var jarak := 2.5
			for k in get_tree().get_nodes_in_group("kursi"):
				if not k.is_visible_in_tree():
					continue
				var d: float = k.global_position.distance_to(dunia.pemain.position)
				if d < jarak:
					kursi = k
					jarak = d
	tombol.visible = kursi != null and not dunia.terkunci
	var e := Input.is_physical_key_pressed(KEY_E)
	if e and not tekan_sebelum and tombol.visible:
		ganti()
	tekan_sebelum = e
	# berdiri saat spasi dilepas, supaya karakter tidak langsung melompat
	var spasi := Input.is_physical_key_pressed(KEY_SPACE)
	if dunia.duduk and spasi_sebelum and not spasi:
		ganti()
	spasi_sebelum = spasi

func ganti():
	if not is_instance_valid(kursi) or dunia.terkunci:
		return
	if not dunia.duduk and boleh_duduk.is_valid() and not boleh_duduk.call():
		return
	dunia.duduk = not dunia.duduk
	var p: CharacterBody3D = dunia.pemain
	p.velocity = Vector3.ZERO
	p.get_child(0).disabled = dunia.duduk
	var depan := kursi.global_basis.z
	p.position = kursi.global_position + (Vector3.ZERO if dunia.duduk else depan * 1.3 + Vector3(0, 0.1, 0))
	p.reset_physics_interpolation()
	dunia.badan.rotation.y = atan2(-depan.x, -depan.z)
	tombol.text = "Berdiri (E)" if dunia.duduk else "Duduk (E)"
