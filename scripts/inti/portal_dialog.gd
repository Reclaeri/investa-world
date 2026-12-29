extends CanvasLayer

const UKURAN = Vector2(1612, 976)
var dunia: Node
var tujuan := 0
var kanvas: Control
var animasi: Tween

func _ready():
	layer = 40
	var tirai = ColorRect.new()
	tirai.color = Color(0.05, 0.09, 0.15, 0.35)
	add_child(tirai)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kanvas = Control.new()
	kanvas.size = UKURAN
	add_child(kanvas)
	var gambar = TextureRect.new()
	gambar.texture = load("res://aset/ui/portal_choice.png")
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.size = UKURAN
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanvas.add_child(gambar)
	var judul = Label.new()
	var nama: String = "Lobby" if tujuan == 0 else dunia.AREA[tujuan][0]
	judul.text = "Apakah kamu ingin pergi ke\n%s?" % nama
	judul.position = Vector2(150, 310)
	judul.size = Vector2(1312, 125)
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	judul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	judul.add_theme_font_size_override("font_size", 46)
	judul.add_theme_color_override("font_color", Color("092b62"))
	judul.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanvas.add_child(judul)
	buat_tombol(Rect2(170, 452, 1275, 188), pergi)
	buat_tombol(Rect2(170, 663, 1275, 185), batal)
	get_viewport().size_changed.connect(atur)
	atur()
	kanvas.modulate.a = 0.0
	var skala = kanvas.scale
	var posisi_akhir = kanvas.position
	kanvas.scale = skala * 0.94
	kanvas.position = posisi_akhir + UKURAN * skala * 0.03
	animasi = create_tween().set_parallel(true)
	animasi.tween_property(kanvas, "scale", skala, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	animasi.tween_property(kanvas, "position", posisi_akhir, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	animasi.tween_property(kanvas, "modulate:a", 1.0, 0.16)

func atur():
	var layar = get_viewport().get_visible_rect().size
	var k = minf(layar.x * 0.78 / UKURAN.x, layar.y * 0.78 / UKURAN.y)
	kanvas.scale = Vector2.ONE * k
	kanvas.position = (layar - UKURAN * k) / 2.0

func buat_tombol(r: Rect2, aksi: Callable):
	var b = Button.new()
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for keadaan in ["normal", "focus"]:
		b.add_theme_stylebox_override(keadaan, StyleBoxEmpty.new())
	for keadaan in ["hover", "pressed"]:
		var gaya = StyleBoxFlat.new()
		gaya.bg_color = Color(1, 1, 1, 0.18 if keadaan == "hover" else 0.3)
		gaya.set_corner_radius_all(36)
		b.add_theme_stylebox_override(keadaan, gaya)
	b.pressed.connect(aksi)
	kanvas.add_child(b)

func batal():
	dunia.portal_ditolak = tujuan
	dunia.terkunci = false
	queue_free()

func pergi():
	dunia.terkunci = false
	queue_free()
	dunia.pindah(tujuan)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		batal()
		get_viewport().set_input_as_handled()
