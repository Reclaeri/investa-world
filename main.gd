extends Node3D
# Investakidz World: Main Plaza + 4 area misi, 3 misi per area (lihat misi.gd).

const SEKOLAH = preload("res://sekolah.glb")
const JENJANG = ["TK", "SD kelas 1-3", "SD kelas 4-6"]
const AREA = [
	["Main Plaza", Vector3(0, 0, 8), Color("e8d3a8")],
	["Knowledge Island", Vector3(0, 0, -30), Color("5b9bea")],
	["Kindness Village", Vector3(-45, 0, 6), Color("f2a33c")],
	["Money Town", Vector3(45, 0, 6), Color("3fae62")],
	["Innovation & Nature Island", Vector3(0, 0, 48), Color("9a6ae0")]]
var misi: Node
var pagar: Node3D
var papan_pagar: Label3D
var pemain: CharacterBody3D
var badan: Node3D
var pivot: Node3D
var ui: CanvasLayer
var info: Label
var petunjuk: Label
var panel: VBoxContainer
var tombol_bicara: Button
var tombol_pulang: Button
var sentuh := {}
static var selesai := {}
static var sudah_pilih := false
static var koin_diambil := {}
@export var lokasi := 0   # 0 lobby, 1-4 wilayah
const SCENE = ["main", "knowledge", "kindness", "money", "nature"]
const MUNCUL = Vector3(0, 0, 12)
static var jenjang := 0
static var xp := 0
static var koin := 0
static var bintang := 0
var koin_dunia: Array = []
var teman: Array = []
var portal := {}
var t := 0.0
var spanduk: Label
var suara: AudioStreamPlayer
var terkunci := true   # tidak bisa jalan saat menu/soal terbuka

func _ready():
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	var langit = ProceduralSkyMaterial.new()
	langit.sky_top_color = Color("4a9be8")
	langit.sky_horizon_color = Color("cdeeff")
	langit.ground_horizon_color = Color("cdeeff")
	env.environment.sky = Sky.new()
	env.environment.sky.sky_material = langit
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("dfe8ff")
	env.environment.ambient_light_energy = 0.35
	add_child(env)
	var matahari = DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-50, 30, 0)
	matahari.light_energy = 0.85
	matahari.shadow_enabled = true
	add_child(matahari)
	bangun_dunia()
	buat_pemain()
	buat_ui()
	misi = preload("res://misi.gd").new()
	add_child(misi)
	misi.siapkan(self)
	var efek = preload("res://efek.gd").new()
	add_child(efek)
	efek.siapkan(self)
	suara = AudioStreamPlayer.new()
	add_child(suara)
	if sudah_pilih:
		terkunci = false
	else:
		menu_jenjang()

func gedung(p: Vector3, tinggi: float, warna: Color):
	balok(p + Vector3(0, tinggi / 2, 0), Vector3(7, tinggi, 7), warna, true)
	balok(p + Vector3(0, tinggi + 0.6, 0), Vector3(8, 1.2, 8), warna.darkened(0.3))
	for x in [-2, 0, 2]:
		for y in range(2, int(tinggi) - 1, 3):
			for z in [-3.55, 3.55]:
				balok(p + Vector3(x, y, z), Vector3(1.1, 1.5, 0.1), Color("cfeeff"))
				balok(p + Vector3(z, y, x), Vector3(0.1, 1.5, 1.1), Color("cfeeff"))

func gerbang(p: Vector3, tujuan: int, teks: String):
	var warna: Color = AREA[tujuan][2]
	for x in [-3, 3]:
		balok(p + Vector3(x, 3, 0), Vector3(1.2, 6, 1.2), warna, true)
	balok(p + Vector3(0, 6.4, 0), Vector3(8, 1, 1.4), warna)
	var tirai = balok(p + Vector3(0, 3, 0), Vector3(4.8, 6, 0.15), warna)
	tirai.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tirai.material_override.albedo_color.a = 0.6
	papan(teks, p + Vector3(0, 8, 0), Color.WHITE, 64)
	portal[tujuan] = p

func bangun_dunia():
	var r = RandomNumberGenerator.new()
	r.seed = 10 + lokasi
	var tema: Color = AREA[lokasi][2]
	balok(Vector3(0, -0.55, 0), Vector3(100, 1, 100), Color("8cc265"), true)
	balok(Vector3(0, -0.03, 0), Vector3(40, 0.05, 40), tema.lightened(0.45))
	balok(Vector3(0, -0.02, 0), Vector3(6, 0.05, 56), Color("d9c7a0"))
	# deretan gedung mengelilingi wilayah, jadi tidak terlihat ujung dunia
	for i in range(-4, 5):
		for p in [Vector3(i * 9, 0, -38), Vector3(i * 9, 0, 38), Vector3(-38, 0, i * 9), Vector3(38, 0, i * 9)]:
			var w: Color = Color.from_hsv(r.randf(), 0.4, 0.95) if lokasi == 0 else tema.lightened(r.randf_range(0.1, 0.6))
			gedung(p, r.randf_range(8, 16), w)
	for x in [-18, 18]:
		for z in [-8, 2, 12, 22]:
			balok(Vector3(x, 1.2, z), Vector3(0.8, 2.4, 0.8), Color("8a5a34"), true)
			bola(Vector3(x, 3.6, z), 1.7, [Color("3fbf4e"), Color("69d13f"), Color("ff9ec4"), Color("ffb13d")][r.randi() % 4])
	if lokasi == 0:
		balok(Vector3(0, 0.5, 0), Vector3(5, 1, 5), Color("c9cfd8"), true)
		balok(Vector3(0, 1.8, 0), Vector3(1, 2.6, 1), Color("6fd0f5"))
		papan("INVESTAKIDZ WORLD", Vector3(0, 13, -24), Color("ffd23f"), 160)
		for i in 4:
			gerbang(Vector3(-21 + i * 14, 0, -16), i + 1, AREA[i + 1][0].replace(" & ", " &\n"))
		for i in 7:
			var k = karakter(Color.from_hsv(i / 7.0, 0.65, 0.95))
			add_child(k)
			teman.append(k)
	else:
		if lokasi == 1:
			buat_sekolah(Vector3(0, 0, -22))
		else:
			for x in [-12, 0, 12]:
				gedung(Vector3(x, 0, -20), 6, tema)
		papan(AREA[lokasi][0], Vector3(0, 13 if lokasi > 1 else 19, -18), tema)
		gerbang(Vector3(0, 0, 28), 0, "Kembali ke Lobby")
		if sisa_misi() > 0:
			pagar = balok(Vector3(0, 3, 27.6), Vector3(4.8, 6, 0.4), Color("6b7280"), true)
			papan_pagar = Label3D.new()
			papan_pagar.font_size = 56
			papan_pagar.outline_size = 18
			papan_pagar.pixel_size = 0.012
			papan_pagar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			papan_pagar.position = Vector3(0, 1, -0.6)
			pagar.add_child(papan_pagar)
	for i in 12:
		var id = "%d-%d" % [lokasi, i]
		if not koin_diambil.has(id):
			var c = balok(Vector3(-11 if i < 6 else 11, 1, -8 + (i % 6) * 5), Vector3(0.8, 0.8, 0.2), Color("ffd21f"))
			c.set_meta("id", id)
			koin_dunia.append(c)

func balok(pos: Vector3, ukuran: Vector3, warna: Color, padat := false, induk: Node = self) -> Node3D:
	var m = MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = ukuran
	m.material_override = StandardMaterial3D.new()
	m.material_override.albedo_color = warna
	m.position = pos
	induk.add_child(m)
	if padat:
		var s = StaticBody3D.new()
		var k = CollisionShape3D.new()
		k.shape = BoxShape3D.new()
		k.shape.size = ukuran
		s.add_child(k)
		m.add_child(s)
	return m

func papan(teks: String, pos: Vector3, warna: Color, ukuran := 96):
	var l = Label3D.new()
	l.text = teks
	l.font_size = ukuran
	l.outline_size = 24
	l.pixel_size = 0.012
	l.modulate = warna
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = pos
	add_child(l)

func buat_sekolah(asal: Vector3):
	var s = SEKOLAH.instantiate()
	s.scale = Vector3.ONE * 16
	s.position = asal + Vector3(0, 0.72 * 16, 0)
	add_child(s)
	var padat = StaticBody3D.new()
	for d in [[0, -0.75, 24, 12.5], [0, 7.2, 6.4, 3.6], [-9.5, -9, 8, 4], [9.5, -9, 8, 4],
			[-7.5, 5.8, 9, 1.6], [9, 5.8, 7, 1.2], [-12, 8.5, 3, 3]]:
		var k = CollisionShape3D.new()
		k.shape = BoxShape3D.new()
		k.shape.size = Vector3(d[2], 16, d[3])
		k.position = asal + Vector3(d[0], 8, d[1])
		padat.add_child(k)
	add_child(padat)

func bentuk(mesh: Mesh, pos: Vector3, warna: Color, induk: Node) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.position = pos
	n.material_override = StandardMaterial3D.new()
	n.material_override.albedo_color = warna
	induk.add_child(n)
	return n

func bola(pos: Vector3, r: float, warna: Color, induk: Node = self) -> MeshInstance3D:
	var b = SphereMesh.new()
	b.radius = r
	b.height = r * 2
	return bentuk(b, pos, warna, induk)

func kapsul(pos: Vector3, r: float, tinggi: float, warna: Color, induk: Node) -> MeshInstance3D:
	var c = CapsuleMesh.new()
	c.radius = r
	c.height = tinggi
	return bentuk(c, pos, warna, induk)

func karakter(baju: Color) -> Node3D:
	var n = Node3D.new()
	var kulit = Color("f0bd94")
	kapsul(Vector3(0, 1.0, 0), 0.36, 0.95, baju, n)
	bola(Vector3(0, 1.8, 0), 0.42, kulit, n)
	bola(Vector3(0, 1.98, 0.07), 0.41, Color("2b1d16"), n)
	for x in [-0.15, 0.15]:
		bola(Vector3(x, 1.82, -0.38), 0.065, Color("1b1b2a"), n)
	balok(Vector3(0, 1.05, 0.4), Vector3(0.5, 0.55, 0.25), Color("2f5fb3"), false, n)
	var anggota: Array = []
	# lengan kiri, lengan kanan, kaki kiri, kaki kanan
	for d in [[-0.47, 1.35, baju], [0.47, 1.35, baju], [-0.18, 0.7, Color("34405c")], [0.18, 0.7, Color("34405c")]]:
		var sendi = Node3D.new()
		sendi.position = Vector3(d[0], d[1], 0)
		n.add_child(sendi)
		kapsul(Vector3(0, -0.33, 0), 0.13, 0.72, d[2], sendi)
		anggota.append(sendi)
	n.set_meta("anggota", anggota)
	n.add_to_group("karakter")
	return n

func buat_pemain():
	pemain = CharacterBody3D.new()
	var c = CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.height = 1.8
	c.position.y = 0.9
	pemain.add_child(c)
	badan = karakter(Color("d8343c"))
	pemain.add_child(badan)
	pemain.position = MUNCUL
	add_child(pemain)
	pivot = Node3D.new()
	add_child(pivot)
	var lengan = SpringArm3D.new()
	lengan.spring_length = 12
	lengan.rotation_degrees.x = -22
	lengan.add_excluded_object(pemain.get_rid())
	pivot.add_child(lengan)
	lengan.add_child(Camera3D.new())

func tulisan(induk: Node, teks: String, ukuran: int) -> Label:
	var l = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_outline_color", Color("1d2b44"))
	l.add_theme_constant_override("outline_size", 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	induk.add_child(l)
	return l

func tombol(induk: Node, teks: String, aksi: Callable) -> Button:
	var b = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(aksi)
	induk.add_child(b)
	return b

func buat_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	info = tulisan(ui, "", 24)
	info.position = Vector2(16, 12)
	var baris = HBoxContainer.new()
	baris.position = Vector2(16, 52)
	ui.add_child(baris)
	if lokasi > 0:
		tombol_pulang = tombol(baris, "Kembali ke Lobby", pindah.bind(0))
	var layar = get_viewport().get_visible_rect().size
	var gambar = Image.create(90, 90, false, Image.FORMAT_RGBA8)
	gambar.fill(Color(0.11, 0.17, 0.27, 0.5))
	for d in [["kiri", "<", 20, 110], ["kanan", ">", 220, 110], ["maju", "^", 120, 210], ["mundur", "v", 120, 110],
			["putar_kiri", "Q", -220, 110], ["putar_kanan", "E", -110, 110]]:
		var t = TouchScreenButton.new()
		t.texture_normal = ImageTexture.create_from_image(gambar)
		t.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		t.position = Vector2(d[2] if d[2] > 0 else layar.x + d[2], layar.y - d[3])
		var l = tulisan(t, d[1], 24)
		l.position = Vector2(35, 28)
		l.visible = DisplayServer.is_touchscreen_available()
		ui.add_child(t)
		sentuh[d[0]] = t
		get_viewport().size_changed.connect(func():
			var v = get_viewport().get_visible_rect().size
			t.position = Vector2(d[2] if d[2] > 0 else v.x + d[2], v.y - d[3]))
	spanduk = tulisan(ui, "", 26)
	spanduk.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	spanduk.offset_top = 100
	spanduk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var gaya = Theme.new()
	for st in [["normal", "2f8cff"], ["hover", "52a8ff"], ["pressed", "1c6fd6"]]:
		var kot = StyleBoxFlat.new()
		kot.bg_color = Color(st[1])
		kot.set_corner_radius_all(14)
		kot.set_content_margin_all(8)
		gaya.set_stylebox(st[0], "Button", kot)
	baris.theme = gaya
	var bawah = VBoxContainer.new()
	bawah.theme = gaya
	ui.add_child(bawah)
	bawah.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bawah.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bawah.grow_vertical = Control.GROW_DIRECTION_BEGIN
	petunjuk = tulisan(bawah, "", 24)
	tombol_bicara = tombol(bawah, "Mulai misi (F)", buka_misi)
	var tengah = CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	tengah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(tengah)
	tengah.theme = gaya
	var kotak = PanelContainer.new()
	var latar = StyleBoxFlat.new()
	latar.bg_color = Color("1d2b44ee")
	latar.border_color = Color("ffd23f")
	latar.set_border_width_all(4)
	latar.set_corner_radius_all(24)
	latar.set_content_margin_all(28)
	kotak.add_theme_stylebox_override("panel", latar)
	tengah.add_child(kotak)
	panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 12)
	kotak.add_child(panel)
	kotak.hide()

func buka_panel(judul: String):
	terkunci = true
	for c in panel.get_children():
		panel.remove_child(c)
		c.queue_free()
	panel.get_parent().show()
	panel.get_parent().reset_size()
	var l = tulisan(panel, judul, 26)
	l.custom_minimum_size.x = 620
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func tutup_panel():
	panel.get_parent().hide()
	terkunci = false

func menu_jenjang():
	buka_panel("Selamat datang di Investakidz World!\nKamu kelas berapa?")
	for i in JENJANG.size():
		tombol(panel, JENJANG[i], func():
			jenjang = i
			sudah_pilih = true
			layar_penuh()
			tutup_panel())

func layar_penuh():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func pindah(i: int):
	if terkunci or (i == 0 and not boleh_pulang()):
		return
	terkunci = true
	var lapis = CanvasLayer.new()
	lapis.layer = 10
	get_tree().root.add_child(lapis)
	var latar = ColorRect.new()
	latar.color = AREA[i][2].darkened(0.55)
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	lapis.add_child(latar)
	var tengah = CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	lapis.add_child(tengah)
	var isi = VBoxContainer.new()
	tengah.add_child(isi)
	tulisan(isi, "Menuju %s..." % ("Lobby" if i == 0 else AREA[i][0]), 36)
	var bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(500, 28)
	isi.add_child(bar)
	var tw = lapis.create_tween()
	tw.tween_property(bar, "value", 100.0, 1.3)
	tw.tween_callback(get_tree().change_scene_to_file.bind("res://%s.tscn" % SCENE[i]))
	tw.tween_interval(0.4)
	tw.tween_callback(lapis.queue_free)

func sisa_misi() -> int:
	var n = 0
	for i in 3:
		if not selesai.has(lokasi * 3 + i):
			n += 1
	return n

func boleh_pulang() -> bool:
	return lokasi == 0 or sisa_misi() == 0

func buka_misi():
	misi.interaksi()

func bunyi(nada: Array):
	var data = PackedByteArray()
	for f in nada:
		for i in 2200:
			var v = int(sin(TAU * f * i / 22050.0) * 9000 * (1.0 - i / 2200.0))
			data.append(v & 255)
			data.append((v >> 8) & 255)
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	suara.stream = w
	suara.play()

func confetti(pos: Vector3):
	for warna in [Color("ff5d73"), Color("ffc83d"), Color("4dc3ff"), Color("8be05a")]:
		var p = CPUParticles3D.new()
		p.mesh = BoxMesh.new()
		p.mesh.size = Vector3(0.2, 0.2, 0.05)
		p.mesh.material = StandardMaterial3D.new()
		p.mesh.material.albedo_color = warna
		p.one_shot = true
		p.explosiveness = 0.9
		p.amount = 30
		p.lifetime = 1.8
		p.direction = Vector3.UP
		p.spread = 50
		p.initial_velocity_min = 6
		p.initial_velocity_max = 12
		p.position = pos + Vector3(0, 2, 0)
		add_child(p)
		get_tree().create_timer(2.5).timeout.connect(p.queue_free)

func _unhandled_input(e):
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		pivot.rotation.y -= e.relative.x * 0.006
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_F:
		buka_misi()
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_F11:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			layar_penuh()

func tekan(a: Key, b: Key, s: String) -> float:
	return float(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) or sentuh[s].is_pressed())

func _physics_process(delta):
	pivot.position = pivot.position.lerp(pemain.position + Vector3(0, 1.5, 0), minf(delta * 10, 1.0))
	info.text = "%s    XP %d    Koin %d    Bintang %d    Misi %d/15" % [JENJANG[jenjang], xp, koin, bintang, selesai.size()]
	var aksi: String = misi.teks_tombol()
	var dekat = aksi != "" and not terkunci
	tombol_bicara.text = aksi
	tombol_bicara.visible = dekat
	petunjuk.text = "" if terkunci or dekat else "WASD gerak, Spasi lompat, Q/E kamera, M musik. Dekati NPC untuk mulai misi"
	if tombol_pulang:
		tombol_pulang.disabled = not boleh_pulang()
		tombol_pulang.text = "Kembali ke Lobby" if boleh_pulang() else "Terkunci: %d misi lagi" % sisa_misi()
	if pagar:
		if boleh_pulang():
			pagar.queue_free()
			pagar = null
			bunyi([523, 659, 784, 1046])
		else:
			papan_pagar.text = "TERKUNCI\nSelesaikan %d misi lagi" % sisa_misi()
	var arah = Vector3.ZERO
	if not terkunci:
		pivot.rotation.y += (tekan(KEY_Q, KEY_Q, "putar_kiri") - tekan(KEY_E, KEY_E, "putar_kanan")) * 2 * delta
		var input = Vector2(tekan(KEY_D, KEY_RIGHT, "kanan") - tekan(KEY_A, KEY_LEFT, "kiri"),
			tekan(KEY_S, KEY_DOWN, "mundur") - tekan(KEY_W, KEY_UP, "maju")).normalized()
		arah = Vector3(input.x, 0, input.y).rotated(Vector3.UP, pivot.rotation.y)
	pemain.velocity.x = arah.x * 10
	pemain.velocity.z = arah.z * 10
	pemain.velocity.y -= 25 * delta
	if not terkunci and pemain.is_on_floor() and Input.is_physical_key_pressed(KEY_SPACE):
		pemain.velocity.y = 10
	pemain.move_and_slide()
	t += delta
	for i in teman.size():
		var sudut = t * 0.25 + i * TAU / teman.size()
		teman[i].position = Vector3(cos(sudut) * 8, absf(sin(t * 6 + i)) * 0.15, sin(sudut) * 8)
		teman[i].rotation.y = PI - sudut
	for c in koin_dunia.duplicate():
		c.rotate_y(delta * 3)
		if c.position.distance_to(pemain.position + Vector3(0, 1, 0)) < 1.3:
			koin += 5
			koin_diambil[c.get_meta("id")] = true
			bunyi([988, 1319])
			koin_dunia.erase(c)
			c.queue_free()
	if not terkunci:
		for i in portal:
			if pemain.position.distance_to(portal[i]) < 2:
				pindah(i)
	if arah:
		badan.position.y = absf(sin(t * 11)) * 0.08 if pemain.is_on_floor() else 0.0
		badan.rotation.y = lerp_angle(badan.rotation.y, atan2(-arah.x, -arah.z), 12 * delta)
