extends "res://scripts/knowledge/intro.gd"

func _ready():
	name = "Prolog"
	adegan = [
		["Investakidz World", "Kamu bermain sebagai Raka. Empat portal menantimu di plaza!",
			Vector3(17,20,25),Vector3(0,13,22),Vector3(0,3,-6)],
		["Langkah pertama", "Gunakan WASD untuk berjalan dan Shift untuk sprint. Ambil koin emas di jalan!",
			Vector3(6,4,16),Vector3(3,2.8,16),Vector3(0,1,11)],
		["Knowledge Island", "Masuk ke portal biru. Temui Kak Guru dan pecahkan teka-teki.",
			Vector3(-1,6,-6),Vector3(-7,4,-9),Vector3(-7,4,-20)],
		["Kindness Village", "Lewati portal jingga. Bantu warga memperbaiki jembatan dan menyiapkan festival.",
			Vector3(-3,6,6),Vector3(-6,4,0),Vector3(-17.5,4,0)],
		["Pilih petualanganmu!", "Dekati portal untuk masuk. Saat bertemu pemberi misi, tekan E untuk berbicara.",
			Vector3(-6,8,20),Vector3(0,3,17),Vector3(0,1,5)]
	]

func mulai():
	super.mulai()
	kamera.fov = 61
	var nomor = Label.new()
	nomor.name = "Bab"
	nomor.position = Vector2(24,12)
	nomor.add_theme_font_size_override("font_size",22)
	nomor.add_theme_color_override("font_color",Color("ffda80"))
	lapis.add_child(nomor)

func _process(delta):
	super._process(delta)
	if jalan and not is_queued_for_deletion():
		lapis.get_node("Bab").text = "PETUALANGAN RAKA    %02d / %02d" % [1+int(waktu/LAMA),adegan.size()]

func _unhandled_input(e):
	if jalan and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		selesai()
