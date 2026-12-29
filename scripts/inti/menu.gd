extends Control
# Menu utama: Mulai -> pilih tingkat kesulitan -> lobby berisi portal.

const Dunia = preload("res://scripts/inti/main.gd")
const TINGKAT = [
	["Mudah (TK)", "3fae62"],
	["Sedang (SD kelas 1-3)", "f2a33c"],
	["Sulit (SD kelas 4-6)", "e8556a"]]

const UKURAN = Vector2(1927, 1203)   # ukuran gambar latar; semua posisi memakai ukuran ini

var isi: VBoxContainer
var kartu: PanelContainer
var kanvas: Control
var popup: ColorRect
var tujuan := "res://scenes/main.tscn"

func _ready():
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tepi = ColorRect.new()
	tepi.color = Color("5b9bea")
	tepi.set_anchors_preset(PRESET_FULL_RECT)
	add_child(tepi)
	kanvas = Control.new()
	kanvas.size = UKURAN
	add_child(kanvas)
	var latar = TextureRect.new()
	latar.texture = load("res://aset/ui/latar.png")   # resolusi 2x supaya tajam
	latar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	latar.size = UKURAN
	latar.mouse_filter = MOUSE_FILTER_IGNORE
	kanvas.add_child(latar)
	dadah()

	hiasan()

	area(Rect2(90, 455, 458, 137), mulai_dari.bind("res://scenes/main.tscn"))
	area(Rect2(100, 608, 438, 116), cara_bermain)
	area(Rect2(100, 740, 434, 106), buka.bind(pengaturan))
	area(Rect2(100, 857, 437, 108), get_tree().quit)
	area(Rect2(1822, 40, 76, 76), buka.bind(pengaturan))
	area(Rect2(1600, 950, 305, 60), mulai_dari.bind("res://scenes/knowledge.tscn"))
	for x in [55, 230, 410, 582]:
		area(Rect2(x, 1015, 130, 135), buka.bind(segera_hadir))
	area(Rect2(1515, 365, 390, 205), buka.bind(segera_hadir))

	# angka asli menimpa angka contoh di gambar
	angka(Rect2(1516, 58, 90, 42), str(Dunia.koin))
	angka(Rect2(1710, 58, 76, 42), str(Dunia.bintang))
	angka(Rect2(1134, 90, 252, 40), "Lv. %d    %d / 500" % [Dunia.xp / 500 + 1, Dunia.xp % 500])

	popup = ColorRect.new()
	popup.color = Color(0.05, 0.1, 0.2, 0.7)
	popup.size = UKURAN
	kanvas.add_child(popup)
	var tengah = CenterContainer.new()
	tengah.size = UKURAN
	popup.add_child(tengah)
	isi = VBoxContainer.new()
	isi.add_theme_constant_override("separation", 22)
	kartu = PanelContainer.new()
	kartu.add_theme_stylebox_override("panel", gaya(Color("fff7e6"), 48, Color("2f8cff"), 12, 48))
	tengah.add_child(kartu)
	kartu.add_child(isi)
	popup.hide()
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6)

	resized.connect(atur_ukuran)
	resized.connect(atur_layar)
	atur_ukuran()

func atur_ukuran():
	kanvas.scale = Vector2(size.x / UKURAN.x, size.y / UKURAN.y)
	kanvas.position = Vector2.ZERO

# tombol transparan di atas tombol pada gambar
func area(r: Rect2, aksi: Callable):
	var b = Button.new()
	b.position = r.position
	b.size = r.size
	b.focus_mode = FOCUS_NONE
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for st in [["normal", 0.0], ["hover", 0.18], ["pressed", 0.32]]:
		var kotak = StyleBoxFlat.new()
		kotak.bg_color = Color(1, 1, 1, st[1])
		kotak.set_corner_radius_all(30)
		b.add_theme_stylebox_override(st[0], kotak)
	b.pressed.connect(aksi)
	var potong = AtlasTexture.new()
	potong.atlas = load("res://aset/ui/latar.png")
	potong.region = Rect2(r.position * 2, r.size * 2)
	var g = TextureRect.new()
	g.texture = potong
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.mouse_filter = MOUSE_FILTER_IGNORE
	g.position = r.position
	g.size = r.size
	g.pivot_offset = r.size / 2
	g.material = sudut_bulat(r.size)
	var total = potong.atlas.get_size()
	g.material.set_shader_parameter("wilayah", Vector4(potong.region.position.x / total.x, potong.region.position.y / total.y,
		potong.region.size.x / total.x, potong.region.size.y / total.y))
	kanvas.add_child(g)
	b.mouse_entered.connect(skala.bind(g, 1.06))
	b.mouse_exited.connect(skala.bind(g, 1.0))
	b.button_down.connect(skala.bind(g, 0.96))
	b.button_up.connect(skala.bind(g, 1.0))
	kanvas.add_child(b)
	if r.position.y == 455:   # tombol Mulai berdenyut pelan
		b.pivot_offset = r.size / 2
		var tw = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		for k in [1.03, 1.0]:
			tw.tween_property(g, "scale", Vector2(k, k), 0.9)

func skala(n: Control, k: float):
	create_tween().tween_property(n, "scale", Vector2(k, k), 0.12)

func sudut_bulat(u: Vector2) -> ShaderMaterial:
	var sh = Shader.new()
	sh.code = """shader_type canvas_item;
uniform vec2 ukuran;
uniform vec4 wilayah;
uniform float jeda = 0.0;
void fragment() {
	vec2 p = (UV - wilayah.xy) / wilayah.zw * ukuran;
	vec2 q = abs(p - ukuran * 0.5) - ukuran * 0.5 + 30.0;
	COLOR.a *= 1.0 - smoothstep(29.0, 31.0, length(max(q, 0.0)));
	float garis = (p.x + p.y) / (ukuran.x + ukuran.y) - (fract(TIME * 0.3 - jeda) * 3.0 - 1.0);
	COLOR.rgb += vec3(0.28) * (1.0 - smoothstep(0.0, 0.07, abs(garis)));
}"""
	var m = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("ukuran", u)
	return m

func gambar(tex: Texture2D, r: Rect2) -> TextureRect:
	var g = TextureRect.new()
	g.texture = tex
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g.mouse_filter = MOUSE_FILTER_IGNORE
	g.position = r.position
	g.size = r.size
	g.pivot_offset = r.size / 2
	kanvas.add_child(g)
	return g

func ayun(n: Control, jarak: float, lama: float):
	var y = n.position.y
	var tw = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "position:y", y - jarak, lama)
	tw.tween_property(n, "position:y", y, lama)

func hiasan():
	ayun(gambar(load("res://aset/ui/balon.png"), Rect2(695, 28, 118, 167)), 18, 2.6)
	ayun(gambar(load("res://aset/ui/logo.png"), Rect2(10, 40, 670, 244)), 10, 1.8)
	# kilau di air mancur dan bintang melayang di langit
	kilau(kanvas, Vector2(1108, 590), Vector2(70, 60), 18)
	kilau(kanvas, Vector2(960, 200), Vector2(900, 180), 22)

func kilau(induk: Node, pos: Vector2, luas: Vector2, jumlah: int):
	var p = CPUParticles2D.new()
	p.position = pos
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = luas
	p.amount = jumlah
	p.lifetime = 2.5
	p.preprocess = 2.5
	p.gravity = Vector2(0, -8)
	var titik = PackedVector2Array()   # bentuk bintang empat sudut
	for i in 8:
		titik.append(Vector2.from_angle(i * TAU / 8) * (1.0 if i % 2 == 0 else 0.3))
	var bintang = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for x in 32:
		for y in 32:
			if Geometry2D.is_point_in_polygon((Vector2(x, y) - Vector2(16, 16)) / 16.0, titik):
				bintang.set_pixel(x, y, Color.WHITE)
	p.texture = ImageTexture.create_from_image(bintang)
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.8
	var warna = Gradient.new()
	warna.offsets = PackedFloat32Array([0, 0.5, 1])
	warna.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 0.95, 0.6, 1), Color(1, 1, 1, 0)])
	p.color_ramp = warna
	induk.add_child(p)

func angka(r: Rect2, teks: String):
	var l = Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 28)
	var kotak = StyleBoxFlat.new()
	kotak.bg_color = Color("3d609f")
	kotak.set_corner_radius_all(20)
	l.add_theme_stylebox_override("normal", kotak)
	kanvas.add_child(l)
	l.position = r.position
	l.size = r.size

func buka(halaman_popup: Callable):
	popup.show()
	halaman_popup.call()
	popup.modulate.a = 0
	create_tween().tween_property(popup, "modulate:a", 1.0, 0.2)
	await get_tree().process_frame   # tunggu ukuran kartu dihitung
	kartu.pivot_offset = kartu.size / 2
	kartu.scale = Vector2(0.85, 0.85)
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(kartu, "scale", Vector2.ONE, 0.3)

func mulai_dari(scene: String):
	tujuan = scene
	pilih_tingkat()

func halaman(judul: String, ukuran := 56):
	for c in isi.get_children():
		isi.remove_child(c)
		c.queue_free()
	tulisan(judul, ukuran)

func tulisan(teks: String, ukuran: int):
	var l = Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_outline_color", Color("1d2b44"))
	l.add_theme_color_override("font_color", Color("ffd23f"))
	l.add_theme_constant_override("outline_size", 18)
	isi.add_child(l)

func tombol(teks: String, warna: Color, aksi: Callable):
	var b = Button.new()
	b.text = teks
	b.custom_minimum_size = Vector2(560, 92)
	b.size_flags_horizontal = SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 60)
	for st in [["normal", warna], ["hover", warna.lightened(0.2)], ["pressed", warna.darkened(0.2)]]:
		var kotak = StyleBoxFlat.new()
		kotak.bg_color = st[1]
		kotak.set_corner_radius_all(18)
		b.add_theme_stylebox_override(st[0], kotak)
	b.pressed.connect(aksi)
	isi.add_child(b)

func tutup():
	popup.hide()

func gaya(warna: Color, sudut: int, tepi := Color.TRANSPARENT, tebal := 0, jarak := 16) -> StyleBoxFlat:
	var k = StyleBoxFlat.new()
	k.bg_color = warna
	k.set_corner_radius_all(sudut)
	k.set_content_margin_all(jarak)
	k.border_color = tepi
	k.set_border_width_all(tebal)
	return k

# satu baris kartu: lencana berwarna di kiri, isi di kanan
func baris(lencana: String, warna: Color, kanan: Control):
	var kotak = PanelContainer.new()
	kotak.add_theme_stylebox_override("panel", gaya(Color.WHITE, 24, Color("e4d8bd"), 3))
	isi.add_child(kotak)
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 28)
	kotak.add_child(h)
	var l = Label.new()
	l.text = lencana
	l.custom_minimum_size = Vector2(230, 72)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_stylebox_override("normal", gaya(warna, 18))
	h.add_child(l)
	kanan.custom_minimum_size.x = 520
	kanan.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(kanan)

func teks_gelap(teks: String) -> Label:
	var l = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_color", Color("1d2b44"))
	return l

func konfirmasi_reset():
	halaman("Reset semua progres?", 55)
	tombol("Ya, reset semua tingkat", Color("c34c45"), reset_progres)
	tombol("Batal", Color("668aa3"), pengaturan)

func reset_progres():
	for i in 3:
		for nama in ["progres_%d.cfg", "nature_%d.cfg", "kindness_%d.cfg", "misi4_%d.cfg"]:
			var path = "user://" + (nama % i)
			if FileAccess.file_exists(path):
				var error = DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				if error != OK:
					push_warning("Gagal menghapus " + path)
	var legacy = "user://misi4.cfg"
	if FileAccess.file_exists(legacy):
		var error = DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy))
		if error != OK:
			push_warning("Gagal menghapus " + legacy)
	Dunia.muat_progres()
	load("res://misi4/progres.gd").d.clear()
	load("res://misi4/progres.gd").jenjang_aktif = -1
	load("res://scripts/nature/nature.gd").sesi.clear()
	load("res://scripts/nature/nature.gd").terkredit.clear()
	load("res://scripts/kindness/kindness.gd").misi_ke = 0
	halaman("Progres direset", 55)
	tombol("Tutup", Color("3fae62"), tutup)

func pengaturan():
	halaman("Pengaturan", 60)
	tombol("Reset progres", Color("c34c45"), konfirmasi_reset)
	var geser = HSlider.new()
	geser.max_value = 1.0
	geser.step = 0.05
	geser.value = 0.0 if AudioServer.is_bus_mute(0) else db_to_linear(AudioServer.get_bus_volume_db(0))
	geser.custom_minimum_size.y = 56
	var rel = gaya(Color("d5c8aa"), 12, Color.TRANSPARENT, 0, 10)
	geser.add_theme_stylebox_override("slider", rel)
	for n in ["grabber_area", "grabber_area_highlight"]:
		geser.add_theme_stylebox_override(n, gaya(Color("2f8cff"), 12, Color.TRANSPARENT, 0, 10))
	var bulat = GradientTexture2D.new()
	bulat.width = 52
	bulat.height = 52
	bulat.fill = GradientTexture2D.FILL_RADIAL
	bulat.fill_from = Vector2(0.5, 0.5)
	bulat.fill_to = Vector2(1, 0.5)
	bulat.gradient = Gradient.new()
	bulat.gradient.offsets = PackedFloat32Array([0.0, 0.65, 0.75, 0.95, 1.0])
	bulat.gradient.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color("1c6fd6"), Color("1c6fd6"), Color(0, 0, 0, 0)])
	for n in ["grabber", "grabber_highlight"]:
		geser.add_theme_icon_override(n, bulat)
	geser.value_changed.connect(atur_volume)
	baris("Suara", Color("9a6ae0"), geser)
	var penuh = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	var pilih = Button.new()
	pilih.text = "Nyala" if penuh else "Mati"
	pilih.add_theme_font_size_override("font_size", 32)
	for n in ["normal", "hover", "pressed"]:
		pilih.add_theme_stylebox_override(n, gaya(Color("3fae62") if penuh else Color("8b97a8"), 30))
	pilih.pressed.connect(func():
		ganti_layar()
		await get_tree().process_frame
		pengaturan())
	baris("Layar Penuh", Color("2f8cff"), pilih)
	tombol("Selesai", Color("3fae62"), tutup)

func atur_volume(v: float):
	AudioServer.set_bus_mute(0, v <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.001)))

func segera_hadir():
	halaman("Segera Hadir!", 60)
	tombol("Kembali", Color("5b7089"), tutup)

const LAYAR = Vector2(1071, 614)   # ukuran potongan gambar desain
var layar: Control

func pilih_tingkat():
	buka_layar(load("res://aset/ui/tingkat.png"))
	var kotak = [Rect2(133, 133, 264, 364), Rect2(420, 137, 248, 356), Rect2(689, 137, 254, 358)]
	for i in kotak.size():
		var g = tombol_gambar(kotak[i], pilih.bind(i, kotak[i].get_center()))
		g.material.set_shader_parameter("jeda", i * 0.12)
		var tw = g.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		tw.tween_interval(i * 0.35 + 0.01)
		tw.tween_property(g, "scale", Vector2(1.025, 1.025), 0.6)
		tw.tween_property(g, "scale", Vector2.ONE, 0.6)
		tw.tween_interval(0.9 - i * 0.35 + 0.01)
	tombol_gambar(Rect2(418, 518, 246, 70), tutup_layar)
	kilau(layar, Vector2(535, 70), Vector2(330, 55), 24)
	kilau(layar, Vector2(535, 300), Vector2(520, 260), 26)

var sedang_pilih := false

func pilih(i: int, pusat: Vector2):
	if sedang_pilih:
		return
	sedang_pilih = true
	for warna in ["ff5d73", "ffc83d", "4dc3ff", "8be05a"]:
		var p = CPUParticles2D.new()
		p.position = pusat
		p.one_shot = true
		p.explosiveness = 0.95
		p.amount = 35
		p.lifetime = 1.0
		p.direction = Vector2.UP
		p.spread = 80
		p.initial_velocity_min = 180
		p.initial_velocity_max = 420
		p.gravity = Vector2(0, 600)
		p.scale_amount_min = 5
		p.scale_amount_max = 10
		p.color = Color(warna)
		layar.add_child(p)
	await get_tree().create_timer(0.8).timeout
	mulai(i)

func cara_bermain():
	buka_layar(load("res://aset/ui/cara.png"))
	# Petunjuk di gambar lama ditimpa agar sesuai dengan kontrol sekarang.
	petunjuk_gambar(Rect2(655, 140, 292, 63), "Bergerak", Color("faf4e8"), 24, Color("071936"), false)
	petunjuk_gambar(Rect2(505, 297, 123, 43), "PANAH", Color("6b3de4"), 26, Color.WHITE, true)
	petunjuk_gambar(Rect2(655, 297, 292, 43), "Kamera / klik kanan", Color("faf4e9"), 22, Color("071936"), false)
	petunjuk_gambar(Rect2(655, 365, 292, 43), "Konfirmasi pindah pulau", Color("fcf3e5"), 21, Color("071936"), false)
	petunjuk_gambar(Rect2(505, 431, 123, 40), "E", Color("ea5255"), 30, Color.WHITE, true)
	petunjuk_gambar(Rect2(655, 431, 292, 43), "Interaksi NPC / benda", Color("fbf1e2"), 22, Color("071936"), false)
	tombol_gambar(Rect2(563, 546, 228, 65), tutup_layar)
	kilau(layar, Vector2(720, 45), Vector2(220, 40), 18)
	kilau(layar, Vector2(200, 300), Vector2(190, 260), 16)

func petunjuk_gambar(r: Rect2, teks: String, warna: Color, ukuran: int, huruf: Color, tengah: bool):
	var latar = ColorRect.new()
	latar.position = r.position
	latar.size = r.size
	latar.color = warna
	latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layar.add_child(latar)
	var label = Label.new()
	label.position = r.position
	label.size = r.size
	label.text = teks
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if tengah else HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", ukuran)
	label.add_theme_color_override("font_color", huruf)
	layar.add_child(label)

func buka_layar(tex: Texture2D):
	tutup_layar()
	layar = Control.new()
	layar.size = LAYAR
	add_child(layar)
	var g = TextureRect.new()
	g.texture = tex
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.size = LAYAR
	layar.add_child(g)
	atur_layar()
	layar.modulate.a = 0
	create_tween().tween_property(layar, "modulate:a", 1.0, 0.25)

func tutup_layar():
	if is_instance_valid(layar):
		layar.queue_free()

# memenuhi seluruh layar tanpa gepeng
func atur_layar():
	if not is_instance_valid(layar):
		return
	var k = maxf(size.x / LAYAR.x, size.y / LAYAR.y)
	layar.scale = Vector2(k, k)
	layar.position = (size - LAYAR * k) / 2

func tombol_gambar(r: Rect2, aksi: Callable) -> TextureRect:
	var tex: Texture2D = layar.get_child(0).texture
	var potong = AtlasTexture.new()
	potong.atlas = tex
	potong.region = Rect2(r.position * 2, r.size * 2)
	var g = TextureRect.new()
	g.texture = potong
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.mouse_filter = MOUSE_FILTER_IGNORE
	g.position = r.position
	g.size = r.size
	g.pivot_offset = r.size / 2
	g.material = sudut_bulat(r.size)
	var total = tex.get_size()
	g.material.set_shader_parameter("wilayah", Vector4(potong.region.position.x / total.x, potong.region.position.y / total.y,
		potong.region.size.x / total.x, potong.region.size.y / total.y))
	layar.add_child(g)
	var b = Button.new()
	b.flat = true
	b.focus_mode = FOCUS_NONE
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.position = r.position
	b.size = r.size
	b.mouse_entered.connect(skala.bind(g, 1.06))
	b.mouse_exited.connect(skala.bind(g, 1.0))
	b.button_down.connect(skala.bind(g, 0.96))
	b.button_up.connect(skala.bind(g, 1.0))
	b.pressed.connect(aksi)
	layar.add_child(b)
	return g

func mulai(i: int):
	Dunia.jenjang = i
	Dunia.muat_progres()
	Dunia.sudah_pilih = true
	var tujuan_akhir = tujuan
	var melanjutkan = Dunia.area_terkunci > 0
	if Dunia.area_terkunci == 0 and tujuan == "res://scenes/knowledge.tscn":
		Dunia.area_terkunci = 1
		Dunia.simpan_progres()
	if Dunia.area_terkunci > 0:
		tujuan_akhir = "res://scenes/%s.tscn" % Dunia.SCENE[Dunia.area_terkunci]
	Dunia.prolog_baru = not melanjutkan
	# Lepas atlas menu sebelum Godot memuat model 3D.
	var penutup = ColorRect.new()
	penutup.color = Color("183453")
	penutup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(penutup)
	var status = Label.new()
	status.text = "Menyiapkan dunia..."
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size",28)
	penutup.add_child(status)
	status.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for gambar_menu in find_children("*","TextureRect",true,false):
		gambar_menu.texture = null
	await get_tree().process_frame
	await get_tree().process_frame
	var hasil = get_tree().change_scene_to_file(tujuan_akhir)
	if hasil != OK:
		status.text = "Gagal membuka area. " + error_string(hasil)
		var ulang = Button.new()
		ulang.text = "Kembali ke menu"
		penutup.add_child(ulang)
		ulang.set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_MINSIZE)
		ulang.position.y += 60
		ulang.pressed.connect(get_tree().reload_current_scene)

func ganti_layar():
	var penuh = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if penuh else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F11:
		ganti_layar()

# tangan karakter melambai "dadah"
func dadah():
	var sudut = Vector2(1130.0, 651.0)
	var siku = Vector2(1206.6, 746.7)
	var lengan: TextureRect
	for nama in ["lengan", "manset"]:
		var g = TextureRect.new()
		g.texture = load("res://aset/ui/%s.png" % nama)
		g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g.size = g.texture.get_size() / 2
		g.position = sudut
		g.mouse_filter = MOUSE_FILTER_IGNORE
		kanvas.add_child(g)
		if nama == "lengan":
			lengan = g
			g.pivot_offset = siku - sudut
	var tw = lengan.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	for d in [-22, 12, -22, 12, -22, 0]:
		tw.tween_property(lengan, "rotation_degrees", float(d), 0.28)
	tw.tween_interval(0.8)
