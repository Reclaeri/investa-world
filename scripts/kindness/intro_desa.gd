extends "res://scripts/knowledge/intro.gd"

# Waktu hanya dipercepat selama tur. Kamera dan jam pemain dikembalikan oleh selesai().
func _ready():
	var desa = get_parent()
	var tujuan: Vector3 = desa.lurah.position
	var ajakan = [
		"Temui Pak Lurah di depan balai untuk memulai misi.",
		"Pak Lurah menunggumu di sawah. Ayo bantu perbaiki jembatan!",
		"Temui Pak Lurah di kebun untuk menyiapkan festival.",
		"Festival sudah siap. Nikmati desa atau kembali ke lobi."
	]
	adegan = [
		["Selamat datang di Kindness Village!", "Pagi tiba. Warga mulai menyiapkan Festival Persahabatan.",
			Vector3(-13,16,29),Vector3(6,8,18),Vector3(0,3,-5),6.1,8.0],
		["Dari seberang sungai", "Warga melewati jembatan ini untuk membawa hasil panen.",
			Vector3(16,9,14),Vector3(28,6,11),Vector3(33,2,0),8.0,9.0],
		["Sawah Bu Tani", "Cabai dan wortel butuh air. Bantu Bu Tani menyiramnya, ya!",
			Vector3(92,13,39),Vector3(107,5,45),Vector3(113,0.8,55),9.0,11.0],
		["Waktunya memberi makan", "Sapi, kambing, dan ayam menunggu pakan di kandang.",
			Vector3(-154,16,8),Vector3(-130,8,0),Vector3(-128,1,-22),11.0,13.0],
		["Panen untuk tetangga", "Ambil keranjang buah dan bagikan kepada warga desa.",
			Vector3(10,10,134),Vector3(13,5,151),Vector3(25,3,157),14.0,16.5],
		["Panggung persahabatan", "Saat lampu menyala, warga akan berkumpul untuk bermain musik.",
			Vector3(-29,7,30),Vector3(-17,4,24),Vector3(-20,2.6,14),17.5,20.0],
		["Ayo bantu warga!" if desa.misi_ke<3 else "Selamat menjelajah!", ajakan[desa.misi_ke],
			tujuan+Vector3(6,5,9),tujuan+Vector3(1,2.3,5),tujuan+Vector3.UP*1.25,desa.waktu_desa.jam,desa.waktu_desa.jam]
	]

func mulai():
	super.mulai()
	kamera.fov = 62
	for label in get_parent().find_children("*","Label3D",true,false):
		if label.visible:
			label.hide()
			disembunyikan.append(label)
	var nomor = Label.new()
	lapis.add_child(nomor)
	nomor.position = Vector2(20,13)
	nomor.add_theme_font_size_override("font_size",21)
	nomor.add_theme_color_override("font_color",Color("ffda80"))
	nomor.name = "Nomor"
	
func _process(delta: float):
	super._process(delta)
	if jalan and not is_queued_for_deletion():
		lapis.get_node("Nomor").text = "KINDNESS VILLAGE    %02d / %02d" % [mini(1+int(waktu/LAMA),adegan.size()),adegan.size()]

func _unhandled_input(e):
	if jalan and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		selesai()
