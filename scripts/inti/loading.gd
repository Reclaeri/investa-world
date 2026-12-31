extends CanvasLayer
# Layar ini tinggal di root agar tetap terlihat sampai scene tujuan selesai _ready().
const UKURAN := Vector2(1600, 900)
const NAMA_NODE := "TransisiLoading"
const SARAN := {
	"Lobby": "Pilih portal untuk memulai petualanganmu.",
	"Knowledge Island": "Temui Kak Guru dan jelajahi pulau ilmu.",
	"Kindness Village": "Bantu warga dan selesaikan misi kebaikan.",
	"Money Town": "Belajar mengatur uang sambil bermain.",
	"Innovation & Nature Island": "Jelajahi alam dan temukan inovasi baru.",
	"Menu utama": "Petualanganmu menunggu saat kamu kembali."
}

var tujuan := ""
var nama_tujuan := ""
var kunci_sebelumnya := -1
var kanvas: Control
var latar: ColorRect
var status: Label
var bar: ProgressBar
var persen: Label
var pulang: Button

static func mulai(pohon: SceneTree, path: String, nama: String, kunci_awal := -1) -> Error:
	if pohon.root.has_node(NAMA_NODE): return ERR_BUSY
	if not ResourceLoader.exists(path): return ERR_FILE_NOT_FOUND
	var layar = load("res://scripts/inti/loading.gd").new()
	layar.name = NAMA_NODE
	layar.tujuan = path
	layar.nama_tujuan = nama
	layar.kunci_sebelumnya = kunci_awal
	pohon.root.add_child(layar)
	return OK

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	latar = ColorRect.new()
	latar.name = "Latar"
	latar.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(latar)
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
void fragment() {
    vec3 atas = vec3(0.025, 0.17, 0.43);
    vec3 bawah = vec3(0.10, 0.49, 0.77);
    vec3 warna = mix(atas, bawah, smoothstep(0.0, 1.0, UV.y));
    float cahaya = 1.0 - smoothstep(0.0, 0.8, distance(UV, vec2(0.5, 0.44)));
    COLOR = vec4(warna + vec3(0.07, 0.12, 0.13) * cahaya, 1.0);
}"""
	var bahan := ShaderMaterial.new()
	bahan.shader = shader
	latar.material = bahan
	kanvas = Control.new()
	kanvas.name = "Kanvas"
	kanvas.size = UKURAN
	kanvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kanvas)
	_hiasan()
	var logo := TextureRect.new()
	logo.name = "Logo"
	logo.texture = load("res://aset/ui/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(420, 65)
	logo.size = Vector2(760, 300)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanvas.add_child(logo)
	var kartu := Panel.new()
	kartu.name = "KartuLoading"
	kartu.position = Vector2(335, 370)
	kartu.size = Vector2(930, 330)
	kartu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bingkai := StyleBoxFlat.new()
	bingkai.bg_color = Color("fff6df")
	bingkai.border_color = Color("ffc341")
	bingkai.set_border_width_all(7)
	bingkai.set_corner_radius_all(35)
	bingkai.shadow_color = Color(0.01, 0.07, 0.17, 0.5)
	bingkai.shadow_size = 18
	bingkai.shadow_offset = Vector2(0, 9)
	kartu.add_theme_stylebox_override("panel", bingkai)
	kanvas.add_child(kartu)
	var ukuran_judul := 34 if nama_tujuan.length() > 22 else 42
	var judul := _label(kartu, "Menuju %s" % nama_tujuan, Vector2(50, 36), Vector2(830, 65), ukuran_judul, Color("06386d"))
	judul.name = "Tujuan"
	judul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var saran := str(SARAN.get(nama_tujuan, "Petualangan baru sedang menunggu!"))
	var tip := _label(kartu, saran, Vector2(65, 110), Vector2(800, 45), 23, Color("3e6384"))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bar = ProgressBar.new()
	bar.name = "ProgresAset"
	bar.position = Vector2(100, 185)
	bar.size = Vector2(730, 30)
	bar.max_value = 100.0
	bar.value = 0.0
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", _gaya(Color("d1e9f3"), Color("09599a"), 3, 16))
	bar.add_theme_stylebox_override("fill", _gaya(Color("ffc43b"), Color("f29a0a"), 2, 16))
	kartu.add_child(bar)
	status = _label(kartu, "Menyiapkan perjalanan...", Vector2(75, 230), Vector2(680, 38), 22, Color("365f7b"))
	status.name = "StatusLoading"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	persen = _label(kartu, "", Vector2(755, 230), Vector2(100, 38), 22, Color("075da6"))
	persen.name = "PersenAset"
	pulang = Button.new()
	pulang.name = "KembaliMenu"
	pulang.text = "Kembali ke menu"
	pulang.position = Vector2(300, 265)
	pulang.size = Vector2(330, 46)
	pulang.hide()
	pulang.pressed.connect(_kembali_ke_menu)
	kartu.add_child(pulang)
	_label(kanvas, "INVESTAKIDZ WORLD", Vector2(480, 765), Vector2(640, 40), 20, Color("d9efff"))
	get_viewport().size_changed.connect(_atur)
	_atur()
	kanvas.modulate.a = 0.0
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(kanvas, "modulate:a", 1.0, 0.25)
	call_deferred("_jalankan")

func _atur() -> void:
	var layar := get_viewport().get_visible_rect().size
	var skala := minf(layar.x / UKURAN.x, layar.y / UKURAN.y)
	kanvas.scale = Vector2.ONE * skala
	kanvas.position = (layar - UKURAN * skala) / 2.0

func _gaya(warna: Color, tepi: Color, tebal: int, sudut: int) -> StyleBoxFlat:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.border_color = tepi
	gaya.set_border_width_all(tebal)
	gaya.set_corner_radius_all(sudut)
	return gaya

func _label(induk: Node, teks: String, pos: Vector2, ukuran: Vector2, font: int, warna: Color) -> Label:
	var label := Label.new()
	label.text = teks
	label.position = pos
	label.size = ukuran
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font)
	label.add_theme_color_override("font_color", warna)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	induk.add_child(label)
	return label

func _hiasan() -> void:
	for item in [[170, 145, 18], [1360, 190, 25], [250, 670, 14], [1370, 680, 16], [1300, 440, 11], [260, 350, 10]]:
		var bintang := Label.new()
		bintang.text = "✦"
		bintang.position = Vector2(item[0], item[1])
		bintang.add_theme_font_size_override("font_size", item[2] * 2)
		bintang.add_theme_color_override("font_color", Color("ffe17a"))
		bintang.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kanvas.add_child(bintang)
		var kilau := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		kilau.tween_property(bintang, "modulate:a", 0.42, 0.9 + float(item[2]) * 0.02)
		kilau.tween_property(bintang, "modulate:a", 1.0, 0.9 + float(item[2]) * 0.02)

func _jalankan() -> void:
	# Biarkan layar tampil sebelum melepaskan scene lama dan asetnya.
	await get_tree().process_frame
	await get_tree().process_frame
	var pohon := get_tree()
	var lama := pohon.current_scene
	pohon.current_scene = null
	if is_instance_valid(lama): lama.queue_free()
	await pohon.process_frame
	await pohon.process_frame
	status.text = "Memuat aset..."
	var hasil := ResourceLoader.load_threaded_request(tujuan, "PackedScene")
	if hasil != OK:
		_gagal("Area tidak bisa dimuat.")
		return
	var progres: Array = []
	while true:
		var keadaan := ResourceLoader.load_threaded_get_status(tujuan, progres)
		if keadaan == ResourceLoader.THREAD_LOAD_LOADED: break
		if keadaan == ResourceLoader.THREAD_LOAD_FAILED or keadaan == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_gagal("Area tidak bisa dimuat.")
			return
		if not progres.is_empty():
			bar.value = clampf(float(progres[0]) * 100.0, 0.0, 100.0)
			persen.text = "%d%%" % roundi(bar.value)
		await pohon.process_frame
	var scene = ResourceLoader.load_threaded_get(tujuan)
	if not scene is PackedScene:
		_gagal("Data area tidak ditemukan.")
		return
	# Pembuatan dunia prosedural berjalan di thread utama dan bukan bagian dari persentase aset.
	status.text = "Membangun dunia..."
	persen.text = ""
	bar.indeterminate = true
	await pohon.process_frame
	await pohon.process_frame
	hasil = pohon.change_scene_to_packed(scene)
	if hasil != OK:
		_gagal("Area tidak bisa dibuka.")
		return
	await pohon.scene_changed
	await pohon.process_frame
	var animasi := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	animasi.tween_property(kanvas, "modulate:a", 0.0, 0.3)
	animasi.tween_property(latar, "modulate:a", 0.0, 0.3)
	await animasi.finished
	queue_free()

func _gagal(pesan: String) -> void:
	if kunci_sebelumnya >= 0:
		var dunia = load("res://scripts/inti/main.gd")
		dunia.area_terkunci = kunci_sebelumnya
		if not dunia.simpan_progres(): pesan += " Progres belum berhasil disimpan."
		kunci_sebelumnya = -1
	bar.indeterminate = false
	status.text = pesan
	persen.text = ""
	pulang.show()

func _kembali_ke_menu() -> void:
	var hasil := get_tree().change_scene_to_file("res://scenes/menu.tscn")
	if hasil == OK: queue_free()
	else: status.text = "Menu tidak bisa dibuka. Silakan jalankan ulang game."
