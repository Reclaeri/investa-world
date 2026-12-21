extends Node3D
# Investakidz World: Main Plaza + 4 area misi, soal mengikuti jenjang pemain.

const SEKOLAH = preload("res://sekolah.glb")
const JENJANG = ["TK", "SD kelas 1-3", "SD kelas 4-6"]
const AREA = [
	["Main Plaza", Vector3(0, 0, 8), Color("e8d3a8")],
	["Knowledge Island", Vector3(0, 0, -30), Color("5b9bea")],
	["Kindness Village", Vector3(-45, 0, 6), Color("f2a33c")],
	["Money Town", Vector3(45, 0, 6), Color("3fae62")],
	["Innovation & Nature Island", Vector3(0, 0, 48), Color("9a6ae0")]]
# SOAL[area][jenjang] = [pertanyaan, jawaban benar, salah, salah]
const SOAL = {
1: [
	[["Huruf awal gambar 🍎 APEL?", "A", "B", "M"], ["Bola berbentuk apa?", "Bulat", "Kotak", "Segitiga"], ["2 + 1 = ?", "3", "2", "5"]],
	[["Susun kata: KU - BU", "BUKU", "KUBU", "UKUB"], ["7 + 8 = ?", "15", "14", "16"], ["Ani menyiram bunga. Apa yang disiram?", "Bunga", "Ani", "Kursi"]],
	[["Rina belajar tiap malam, nilainya naik. Kesimpulannya?", "Rajin belajar membantu nilai", "Malam selalu hujan", "Nilai naik sendiri"], ["3/4 dari 40 = ?", "30", "10", "34"], ["Ide pokok paragraf adalah...", "Gagasan utama paragraf", "Kata paling panjang", "Kalimat tanya"]]],
2: [
	[["Kalau minta bantuan, kita bilang...", "Tolong", "Awas", "Pergi"], ["Kalau berbuat salah, kita bilang...", "Maaf", "Biarin", "Hore"], ["Kalau diberi hadiah, kita bilang...", "Terima kasih", "Kurang", "Diam saja"]],
	[["Temanmu jatuh. Kamu...", "Menolongnya", "Menertawakan", "Pergi saja"], ["Teman tidak bawa pensil. Kamu...", "Meminjamkan", "Mengejek", "Pura-pura tidak tahu"], ["Saat guru berbicara, kita...", "Mendengarkan", "Berteriak", "Berlari"]],
	[["Dua teman berebut bola. Solusi yang adil?", "Bergantian sesuai kesepakatan", "Yang besar menang", "Bolanya dibuang"], ["Teman diejek di grup chat. Kamu...", "Membela dan lapor orang dewasa", "Ikut mengejek", "Menyebarkannya"], ["Anggota kelompok kesulitan. Kamu...", "Bagi tugas dan bantu dia", "Keluarkan dia", "Marahi dia"]]],
3: [
	[["Yang dipakai untuk membeli adalah...", "Uang", "Daun", "Batu"], ["Menabung disimpan di...", "Celengan", "Tempat sampah", "Sepatu"], ["Mana uang koin?", "Bulat dari logam", "Kertas gambar", "Kartu mainan"]],
	[["Roti Rp3.000 + susu Rp5.000 = ?", "Rp8.000", "Rp7.000", "Rp9.000"], ["Bayar Rp10.000, belanja Rp6.000. Kembalian?", "Rp4.000", "Rp3.000", "Rp6.000"], ["Mana yang kebutuhan?", "Makanan", "Mainan baru", "Stiker"]],
	[["Uang Rp50.000. Beli buku Rp20.000, alat tulis Rp15.000. Sisa?", "Rp15.000", "Rp25.000", "Rp10.000"], ["Target Rp60.000, menabung Rp5.000 per hari. Berapa hari?", "12 hari", "10 hari", "15 hari"], ["Uang terbatas. Dahulukan...", "Kebutuhan sekolah", "Game baru", "Jajan sebanyaknya"]]],
4: [
	[["Kulit pisang dibuang ke...", "Tempat sampah organik", "Sungai", "Lantai"], ["Botol plastik termasuk sampah...", "Anorganik", "Organik", "Daun"], ["Setelah makan, bungkusnya...", "Dibuang ke tempat sampah", "Ditinggal", "Dilempar"]],
	[["Mana yang ramah lingkungan?", "Bawa botol minum sendiri", "Pakai sedotan baru terus", "Bakar sampah"], ["Daun kering termasuk sampah...", "Organik", "Anorganik", "Kaca"], ["Orang asing online minta alamatmu. Kamu...", "Tolak dan beri tahu orang tua", "Kirim alamat", "Kirim foto rumah"]],
	[["Cara mengurangi sampah kantin?", "Pakai wadah guna ulang", "Tambah kantong plastik", "Bakar tiap sore"], ["Dapat kabar mengejutkan. Langkah pertama?", "Cek sumber terpercaya", "Langsung sebarkan", "Percaya saja"], ["Kata sandi yang paling aman?", "Panjang dan unik", "123456", "Nama sendiri"]]]}

var pemain: CharacterBody3D
var badan: Node3D
var pivot: Node3D
var ui: CanvasLayer
var info: Label
var petunjuk: Label
var panel: VBoxContainer
var tombol_bicara: Button
var sentuh := {}
var npc := {}
var selesai := {}
var jenjang := 0
var xp := 0
var koin := 0
var bintang := 0
var terkunci := true   # tidak bisa jalan saat menu/soal terbuka

func _ready():
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("9fd3f0")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("dfe8ff")
	env.environment.ambient_light_energy = 0.35
	add_child(env)
	var matahari = DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-50, 30, 0)
	matahari.light_energy = 0.85
	add_child(matahari)
	balok(Vector3(0, -0.55, 0), Vector3(140, 1, 140), Color("8cc265"), true)
	for a in [Vector3(70, 3, 0), Vector3(-70, 3, 0), Vector3(0, 3, 70), Vector3(0, 3, -70)]:
		balok(a, Vector3(1, 8, 141) if a.x != 0 else Vector3(141, 8, 1), Color("4f8f4a"), true)
	# jalan dari plaza ke tiap area, lalu air mancur
	balok(Vector3(0, -0.04, 0), Vector3(96, 0.05, 5), Color("d9c7a0"))
	balok(Vector3(0, -0.04, 7), Vector3(5, 0.05, 86), Color("d9c7a0"))
	balok(Vector3(0, -0.02, 0), Vector3(20, 0.05, 20), AREA[0][2])
	balok(Vector3(0, 0.5, 0), Vector3(5, 1, 5), Color("c9cfd8"), true)
	balok(Vector3(0, 1.8, 0), Vector3(1, 2.6, 1), Color("6fd0f5"))
	papan("INVESTAKIDZ WORLD", Vector3(0, 5, 0), Color("ffd23f"))
	buat_sekolah(Vector3(0, 0, -48))
	papan(AREA[1][0], Vector3(0, 19, -44), AREA[1][2])
	for i in [2, 3, 4]:
		var p: Vector3 = AREA[i][1]
		balok(p + Vector3(0, -0.02, 0), Vector3(18, 0.05, 18), AREA[i][2].lightened(0.35))
		for x in [-7, 7]:
			var r = p + Vector3(x, 0, -6 if i < 4 else 7)
			balok(r + Vector3(0, 2.5, 0), Vector3(5, 5, 5), Color("f4ead8"), true)
			balok(r + Vector3(0, 5.6, 0), Vector3(6, 1.2, 6), AREA[i][2])
		papan(AREA[i][0], p + Vector3(0, 8, 0), AREA[i][2])
	for i in [1, 2, 3, 4]:
		var n = karakter(AREA[i][2])
		n.position = AREA[i][1] + Vector3(3, 0, -3)
		n.rotation.y = PI
		add_child(n)
		npc[i] = n.position
		papan("Kak Guru (misi)", n.position + Vector3(0, 3, 0), Color.WHITE, 48)
	buat_pemain()
	buat_ui()
	menu_jenjang()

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

func karakter(baju: Color) -> Node3D:
	var n = Node3D.new()
	for d in [[Vector3(0.8,0.7,0.5), baju, Vector3(0,0.95,0)],
			[Vector3(0.75,0.6,0.45), Color("34405c"), Vector3(0,0.3,0)],
			[Vector3(0.65,0.6,0.6), Color("e9b48c"), Vector3(0,1.6,0)],
			[Vector3(0.7,0.2,0.65), Color("2b1d16"), Vector3(0,1.95,0)],
			[Vector3(0.6,0.65,0.3), Color("2f5fb3"), Vector3(0,0.95,0.4)]]:
		balok(d[2], d[0], d[1], false, n)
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
	pemain.position = AREA[0][1]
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
	for i in AREA.size():
		tombol(baris, AREA[i][0], pindah.bind(i)).add_theme_font_size_override("font_size", 16)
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
	var bawah = VBoxContainer.new()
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
	var kotak = PanelContainer.new()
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
			tutup_panel())

func pindah(i: int):
	if terkunci:
		return
	pemain.position = AREA[i][1]
	pemain.velocity = Vector3.ZERO
	pivot.rotation.y = 0

func area_npc() -> int:
	for i in npc:
		if pemain.position.distance_to(npc[i]) < 3.5:
			return i
	return 0

func buka_misi():
	var a = area_npc()
	if a and not terkunci:
		soal(a, 0)

func soal(a: int, n: int, catatan := ""):
	var q: Array = SOAL[a][jenjang][n]
	buka_panel("%s (%d/3)\n%s%s" % [AREA[a][0], n + 1, catatan, q[0]])
	var pilihan = q.slice(1)
	pilihan.shuffle()
	for p in pilihan:
		tombol(panel, p, jawab.bind(a, n, p))
	tombol(panel, "Keluar", tutup_panel)

func jawab(a: int, n: int, p: String):
	if p != SOAL[a][jenjang][n][1]:
		soal(a, n, "Belum tepat, coba lagi ya!\n")
	elif n < 2:
		soal(a, n + 1, "Benar! ")
	else:
		var hadiah = "Kamu sudah pernah menyelesaikan misi ini."
		if not selesai.has(a):
			selesai[a] = true
			xp += 100
			koin += 50
			bintang += 1
			hadiah = "+100 XP   +50 Koin   +1 Bintang"
		var tamat = "\nHebat, semua area sudah selesai!" if selesai.size() == 4 else ""
		buka_panel("Misi selesai! ⭐\n" + hadiah + tamat)
		tombol(panel, "Lanjut jalan-jalan", tutup_panel)

func _unhandled_input(e):
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		pivot.rotation.y -= e.relative.x * 0.006
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_F:
		buka_misi()

func tekan(a: Key, b: Key, s: String) -> float:
	return float(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) or sentuh[s].is_pressed())

func _physics_process(delta):
	pivot.position = pemain.position + Vector3(0, 1.5, 0)
	info.text = "%s    XP %d    Koin %d    Bintang %d    Misi %d/4" % [JENJANG[jenjang], xp, koin, bintang, selesai.size()]
	var dekat = area_npc() > 0 and not terkunci
	tombol_bicara.visible = dekat
	petunjuk.text = "" if terkunci or dekat else "Cari Kak Guru di tiap area. WASD gerak, Q/E putar kamera"
	var arah = Vector3.ZERO
	if not terkunci:
		pivot.rotation.y += (tekan(KEY_Q, KEY_Q, "putar_kiri") - tekan(KEY_E, KEY_E, "putar_kanan")) * 2 * delta
		var input = Vector2(tekan(KEY_D, KEY_RIGHT, "kanan") - tekan(KEY_A, KEY_LEFT, "kiri"),
			tekan(KEY_S, KEY_DOWN, "mundur") - tekan(KEY_W, KEY_UP, "maju")).normalized()
		arah = Vector3(input.x, 0, input.y).rotated(Vector3.UP, pivot.rotation.y)
	pemain.velocity.x = arah.x * 10
	pemain.velocity.z = arah.z * 10
	pemain.velocity.y -= 25 * delta
	pemain.move_and_slide()
	if arah:
		badan.rotation.y = lerp_angle(badan.rotation.y, atan2(-arah.x, -arah.z), 12 * delta)
