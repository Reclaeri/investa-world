extends Node3D

signal selesai(berhasil: bool)

const POSTER = preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/04_Official_Environmental_Festival_Poster.png")
const TINGGI := 4.5
var w
var urutan := 0
var aktif := false
var tuntas := false
var gerak := ""
var fraksi := 0.0
var awal := Vector3.ZERO
var akhir := Vector3.ZERO
var arah_awal := 0.0
var pesan := Label.new()
var layar: MeshInstance3D
var penunjuk: Label3D

func mulai(desa, nomor: int, sudah: bool, tujuan: bool):
	w = desa
	urutan = nomor
	tuntas = sudah
	aktif = tujuan
	w.balok(Vector3(0, TINGGI * .5, 0), Vector3(.42, TINGGI, .42), Color("426377"), true, self)
	w.balok(Vector3(0, TINGGI + 1.0, -.35), Vector3(2.6, 1.65, .2), Color("243e58"), false, self)
	layar = w.balok(Vector3(0, TINGGI + 1.0, -.22), Vector3(2.4, 1.45, .04), Color("426377"), false, self)
	layar.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for sisi in [-1, 1]:
		w.balok(Vector3(sisi * .4, 2.25, .38), Vector3(.10, 4.5, .10), Color("d4d9bf"), false, self)
	for i in 13:
		w.balok(Vector3(0, .25 + i * .32, .43), Vector3(.87, .08, .12), Color("d4d9bf"), false, self)
	w.balok(Vector3(0, TINGGI - .1, .95), Vector3(2.2, .2, 1.7), Color("839c99"), true, self)
	for sisi in [-1, 1]:
		w.balok(Vector3(sisi * 1.05, TINGGI + .45, 1), Vector3(.08, .9, 1.6), Color("d4d9bf"), true, self)
	penunjuk = Label3D.new()
	add_child(penunjuk)
	penunjuk.position = Vector3(0, TINGGI + 2.25, 0)
	penunjuk.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	penunjuk.font_size = 36
	penunjuk.outline_size = 8
	penunjuk.text = "Naik" if DisplayServer.is_touchscreen_available() else "W  Naik"
	penunjuk.visible = aktif
	w.ui.add_child(pesan)
	pesan.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	pesan.offset_left = 18
	pesan.offset_top = -170
	pesan.offset_right = 620
	pesan.offset_bottom = -135
	pesan.add_theme_font_size_override("font_size", 20)
	pesan.add_theme_constant_override("outline_size", 5)
	pesan.add_theme_color_override("font_outline_color", Color("173748"))
	pesan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if tuntas:
		nyalakan()

func nyalakan():
	tuntas = true
	layar.material_override.albedo_color = Color("8be6b5")
	var gambar := MeshInstance3D.new()
	var bidang := QuadMesh.new()
	bidang.size = Vector2(1.0, 1.35)
	gambar.mesh = bidang
	gambar.position = Vector3(0, TINGGI + 1.0, -.18)
	var bahan := StandardMaterial3D.new()
	bahan.albedo_texture = POSTER
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gambar.material_override = bahan
	add_child(gambar)
	penunjuk.hide()

func target() -> Vector3:
	return to_global(Vector3(0, TINGGI, 1)) if di_atas() else to_global(Vector3(0, 0, 1.2))

func di_atas() -> bool:
	return w.pemain.global_position.distance_to(to_global(Vector3(0, TINGGI, 1))) < 1.5

func interaksi():
	if not aktif or not gerak.is_empty():
		return
	if di_atas() and not tuntas:
		nyalakan()
		w.bunyi([659, 880, 1046])
		mulai_gerak("turun", to_global(Vector3(0, 0, 1.7)))
	elif DisplayServer.is_touchscreen_available() and not tuntas and w.pemain.global_position.distance_to(to_global(Vector3(0, 0, 1.2))) < 2.6:
		mulai_gerak("naik", to_global(Vector3(0, TINGGI + .05, 1)))

func mulai_gerak(jenis: String, tujuan: Vector3):
	gerak = jenis
	awal = w.pemain.global_position
	akhir = tujuan
	fraksi = 0
	w.terkunci = true
	w.pemain.velocity = Vector3.ZERO
	arah_awal = w.badan.rotation.y
	w.badan.bungkuk = 0
	w.badan.atur_panjat(true,TAU*7 if jenis == "turun" else 0.0)

func _physics_process(delta: float):
	pesan.visible = aktif and w.ui.visible and (not gerak.is_empty() or w.pemain.global_position.distance_to(target()) < 3.0)
	if not aktif:
		return
	if gerak.is_empty():
		var layar_dekat := di_atas()
		penunjuk.text = ("Layar" if layar_dekat else "Naik") if DisplayServer.is_touchscreen_available() else ("E  Layar" if layar_dekat else "W  Naik")
		var tombol := "E  " if layar_dekat else "W  "
		var petunjuk := "Nyalakan layar." if layar_dekat else "Tahan untuk memanjat tangga."
		pesan.text = (petunjuk if DisplayServer.is_touchscreen_available() else tombol + petunjuk) + "   %d/%d" % [urutan + 1, w.total_pos()]
		if not tuntas and not layar_dekat and not w.terkunci and Input.is_physical_key_pressed(KEY_W):
			var kaki := to_local(w.pemain.global_position)
			if absf(kaki.y) < .7 and Vector2(kaki.x, kaki.z - 1.2).length() < 1.35:
				mulai_gerak("naik", to_global(Vector3(0, TINGGI + .05, 1)))
		return
	var naik := gerak == "naik"
	if naik and not DisplayServer.is_touchscreen_available() and not Input.is_physical_key_pressed(KEY_W):
		pesan.text = "Tahan W untuk melanjutkan panjatan."
	else:
		fraksi = minf(1, fraksi + delta / (6.2 if naik else 5.2))
		pesan.text = ("Memanjat tiang." if DisplayServer.is_touchscreen_available() else "W  Tahan untuk memanjat.") if naik else "Turun dari tiang."
	w.pemain.velocity = Vector3.ZERO
	var perjalanan := clampf((fraksi-.10)/.80,0,1)
	var bawah := to_global(Vector3(0,.1,1.0))
	var atas := to_global(Vector3(0,TINGGI+.05,1.0))
	var pijakan := bawah.lerp(atas,perjalanan if naik else 1.0-perjalanan)
	if fraksi < .10:
		pijakan = awal.lerp(bawah if naik else atas,smoothstep(0,.10,fraksi))
	elif fraksi > .90:
		pijakan = (atas if naik else bawah).lerp(akhir,smoothstep(.90,1,fraksi))
	w.pemain.global_position = pijakan
	w.badan.rotation.y = lerp_angle(arah_awal,rotation.y,smoothstep(0,.10,fraksi))
	w.badan.atur_panjat(fraksi < .90,(perjalanan if naik else 1.0-perjalanan)*TAU*7)
	if fraksi >= 1:
		gerak = ""
		w.badan.rotation.z = 0
		w.badan.atur_panjat(false)
		w.pemain.reset_physics_interpolation()
		w.terkunci = false
		if tuntas:
			aktif = false
			selesai.emit(true)

func _input(event: InputEvent):
	if not gerak.is_empty() and event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		w.pemain.global_position = to_global(Vector3(0, 0, 1.7))
		w.pemain.velocity = Vector3.ZERO
		w.pemain.reset_physics_interpolation()
		w.badan.rotation.z = 0
		w.badan.atur_panjat(false)
		w.terkunci = false
		gerak = ""
		get_viewport().set_input_as_handled()
		if tuntas:
			aktif = false
			selesai.emit(true)

func _exit_tree():
	if is_instance_valid(w) and is_instance_valid(w.badan) and not gerak.is_empty():
		w.badan.atur_panjat(false)
	if is_instance_valid(pesan):
		pesan.queue_free()
