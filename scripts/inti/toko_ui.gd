extends CanvasLayer
const DATA = preload("res://scripts/inti/toko_data.gd")
var dunia
var lapis := Control.new()
var panel := PanelContainer.new()
var kolom := GridContainer.new()
var saldo := Label.new()
var pesan := Label.new()
var status := Label.new()
var beli_tombol := {}
var pakai_tombol := {}
var jumlah := {}
var jeda := 0.0
func _ready():
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(lapis)
	lapis.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var latar := ColorRect.new()
	lapis.add_child(latar)
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	latar.color = Color("102d3de8")
	var tengah := CenterContainer.new()
	lapis.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tengah.add_child(panel)
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("193d4c")
	gaya.set_corner_radius_all(18)
	gaya.content_margin_left = 20
	gaya.content_margin_right = 20
	gaya.content_margin_top = 16
	gaya.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel",gaya)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation",12)
	var gulir := ScrollContainer.new()
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var dasar := VBoxContainer.new()
	dasar.add_theme_constant_override("separation",10)
	panel.add_child(dasar)
	dasar.add_child(gulir)
	gulir.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gulir.add_child(isi)
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var atas := HBoxContainer.new()
	dasar.add_child(atas)
	dasar.move_child(atas,0)
	var judul := Label.new()
	judul.text = "TOKO PETUALANG"
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	judul.add_theme_font_size_override("font_size",26)
	atas.add_child(judul)
	buat_tombol(atas,"Tutup [B]",tutup)
	dasar.add_child(saldo)
	dasar.move_child(saldo,1)
	isi.add_child(kolom)
	kolom.columns = 3
	kolom.add_theme_constant_override("h_separation",12)
	kolom.add_theme_constant_override("v_separation",12)
	for id in DATA.BARANG:
		var kartu := PanelContainer.new()
		kartu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kolom.add_child(kartu)
		var m := MarginContainer.new()
		for sisi in ["left","right","top","bottom"]: m.add_theme_constant_override("margin_"+sisi,12)
		kartu.add_child(m)
		var baris := VBoxContainer.new()
		baris.add_theme_constant_override("separation",10)
		m.add_child(baris)
		var nama := Label.new()
		nama.text = DATA.BARANG[id].nama
		nama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		baris.add_child(nama)
		var info := Label.new()
		info.text = DATA.BARANG[id].info
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.custom_minimum_size = Vector2(180,65)
		info.size_flags_vertical = Control.SIZE_EXPAND_FILL
		baris.add_child(info)
		var stok := Label.new()
		baris.add_child(stok)
		jumlah[id] = stok
		beli_tombol[id] = buat_tombol(baris,"Beli • %d koin" % DATA.BARANG[id].harga,beli.bind(id))
		pakai_tombol[id] = buat_tombol(baris,"Pakai",pakai.bind(id))
	dasar.add_child(pesan)
	pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pesan.custom_minimum_size.y = 42
	var petunjuk := Label.new()
	petunjuk.text = "Booster dihitung saat bermain; berhenti saat menu atau toko terbuka."
	petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(petunjuk)
	dunia.ui.add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	status.offset_left = -290
	status.offset_right = -18
	status.offset_top = 55
	status.offset_bottom = 112
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.add_theme_constant_override("outline_size",4)
	lapis.hide()
	get_viewport().size_changed.connect(atur)
	if not get_window().size_changed.is_connected(atur): get_window().size_changed.connect(atur)
	atur()
func buat_tombol(induk: Node, teks: String, aksi: Callable) -> Button:
	var b := Button.new()
	b.text = teks
	b.custom_minimum_size.y = 42
	b.pressed.connect(aksi)
	induk.add_child(b)
	return b
func atur():
	var ukuran := get_viewport().get_visible_rect().size
	var skala_asli := maxf(.1,get_viewport().get_stretch_transform().get_scale().x)
	var skala := maxf(.4,minf(1,skala_asli))
	panel.custom_minimum_size = Vector2(minf(1000,ukuran.x*skala_asli-32),minf(600,ukuran.y*skala_asli-32))/skala_asli
	kolom.columns = 3 if ukuran.x*skala_asli >= 850 else 1
	for node in lapis.find_children("*","Label",true,false): node.add_theme_font_size_override("font_size",roundi(18/skala))
	for node in lapis.find_children("*","Button",true,false):
		node.add_theme_font_size_override("font_size",roundi(16/skala))
		node.custom_minimum_size.y = 40/skala
	status.add_theme_font_size_override("font_size",roundi(16/skala))
func buka():
	if dunia.terkunci or get_tree().paused: return
	pesan.text = ""
	get_tree().paused = true
	lapis.show()
	perbarui()
func tutup():
	if not lapis.visible: return
	lapis.hide()
	get_tree().paused = false
func beli(id: String):
	pesan.text = DATA.beli(dunia,id)
	perbarui()
func pakai(id: String):
	if id == "sepeda":
		tutup()
		pesan.text = dunia.pakai_sepeda_toko()
		if not is_instance_valid(dunia.sepeda) or not dunia.sepeda.dinaiki:
			buka()
			pesan.text = dunia.pakai_sepeda_pesan
	else:
		pesan.text = DATA.pakai(dunia,id)
	perbarui()
func perbarui():
	if is_instance_valid(dunia.sepeda): DATA.tas.sepeda = true
	saldo.text = "Koin kamu: %d" % dunia.koin
	for id in DATA.BARANG:
		var punya: bool = bool(DATA.tas[id]) if id == "sepeda" else false
		jumlah[id].text = "Sudah dimiliki" if punya else ("Belum dimiliki" if id == "sepeda" else "Di tas: %d" % DATA.tas[id])
		beli_tombol[id].disabled = punya or dunia.koin < DATA.BARANG[id].harga
		pakai_tombol[id].disabled = not punya if id == "sepeda" else (DATA.tas[id]<=0 or DATA.aktif[id]>0)
		pakai_tombol[id].text = "Pakai sepeda [R]" if id == "sepeda" else ("Aktif • "+DATA.waktu(id) if DATA.aktif[id]>0 else "Aktifkan")
func _process(delta):
	jeda -= delta
	if jeda>0: return
	jeda = .2
	var baris: Array[String] = []
	for id in DATA.aktif:
		if DATA.aktif[id]>0: baris.append(DATA.BARANG[id].nama+" "+DATA.waktu(id))
	status.text = "\n".join(baris)
	status.visible = not dunia.terkunci and not get_tree().paused and not baris.is_empty()
func _unhandled_input(e: InputEvent):
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.physical_keycode == KEY_B:
		if lapis.visible: tutup()
		elif not dunia.terkunci and not get_tree().paused: buka()
		else: return
		get_viewport().set_input_as_handled()
	elif lapis.visible and e.physical_keycode == KEY_ESCAPE:
		tutup()
		get_viewport().set_input_as_handled()
	elif not get_tree().paused and not dunia.terkunci and e.physical_keycode == KEY_R and DATA.tas.sepeda:
		dunia.pakai_sepeda_toko()
		get_viewport().set_input_as_handled()
func _exit_tree():
	if lapis.visible: get_tree().paused = false
