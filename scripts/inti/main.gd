extends Node3D
const AktivitasProgres = preload("res://scripts/knowledge/aktivitas_progres.gd")
const KurirData = preload("res://scripts/knowledge/misi_paket.gd")
const CelenganData = preload("res://scripts/knowledge/celengan.gd")
const Pengaturan = preload("res://scripts/inti/pengaturan_data.gd")
# Investakidz World: Main Plaza + 4 area misi, soal mengikuti jenjang pemain.

const PULAU_ILMU = "res://scripts/knowledge/kota_baru.gd"
const Lobi = preload("res://scripts/lobby/lobby.gd")
const TokoData = preload("res://scripts/inti/toko_data.gd")
const Hero = preload("res://scripts/inti/hero.gd")
const SEKOLAH = "res://aset/knowledge/sekolah_baru.fbx"
const JENJANG = ["TK", "SD kelas 1-3", "SD kelas 4-6"]
const AREA = [
	["Main Plaza", Vector3(0, 0, 8), Color("e8d3a8")],
	["Knowledge Island", Vector3(0, 0, -30), Color("5b9bea")],
	["Kindness Village", Vector3(-45, 0, 6), Color("f2a33c")],
	["Money Town", Vector3(45, 0, 6), Color("3fae62")],
	["Innovation & Nature Island", Vector3(0, 0, 48), Color("9a6ae0")]]
const WARNA_PORTAL = {1:Color("38a9ff"),2:Color("61d083"),3:Color("ffbb45"),4:Color("bc74ff")}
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
var tanda_quest: Label
var jeda_tanda_quest := 0.0
var kotak_objektif: PanelContainer
var label_objektif: Label
var bar_stamina: ProgressBar
var tombol_sprint: Button
var toko: CanvasLayer
var pakai_sepeda_pesan := ""
var jeda_simpan_toko := 0.0
var stamina := 100.0
var sprint_aktif := false
var sprint_sentuh := false
var antrean_lompat := 0.0
var toleransi_lompat := 0.0
var spasi_sebelumnya := false
var stamina_habis := false
var jeda_pulih_stamina := 0.0
var waktu_bar_stamina := 0.0
var sentuh := {}
var npc := {}
static var selesai := {}
static var sudah_pilih := false
static var prolog_baru := false
static var koin_diambil := {}
@export var lokasi := 0   # 0 lobby, 1-4 wilayah
const SCENE = ["main", "knowledge", "kindness", "money", "nature"]
const MUNCUL = Vector3(0, 0, 12)
static var jenjang := 0
static var xp := 0
static var koin := 0
static var bintang := 0
static var jarak_kamera := 12.0
static var soal_tersimpan := {}
static var area_terkunci := 0
static var intro_tuntas := {}

static func muat_progres():
	var cfg = ConfigFile.new()
	TokoData.muat(cfg)
	AktivitasProgres.reset()
	CelenganData.tabungan = 0
	CelenganData.target = -1
	CelenganData.punya = {}
	KurirData.sudah_hadiah = false
	KurirData.daftar_aktif = []
	KurirData.daftar_terakhir = []
	selesai = {}
	koin_diambil = {}
	soal_tersimpan = {}
	area_terkunci = 0
	intro_tuntas = {}
	xp = 0
	koin = 0
	bintang = 0
	if cfg.load("user://progres_%d.cfg" % jenjang) == OK:
		TokoData.muat(cfg)
		selesai = cfg.get_value("global", "selesai", {})
		koin_diambil = cfg.get_value("global", "koin_diambil", {})
		soal_tersimpan = cfg.get_value("global", "soal", {})
		area_terkunci = clampi(int(cfg.get_value("global", "area_terkunci", 0)), 0, 4)
		var catatan_intro = cfg.get_value("global", "intro_tuntas", {})
		intro_tuntas = catatan_intro if catatan_intro is Dictionary else {}
		xp = cfg.get_value("global", "xp", 0)
		koin = cfg.get_value("global", "koin", 0)
		bintang = cfg.get_value("global", "bintang", 0)
		AktivitasProgres.muat(cfg)
		CelenganData.tabungan = maxi(0, int(cfg.get_value("celengan", "tabungan", 0)))
		CelenganData.target = clampi(int(cfg.get_value("celengan", "target", -1)), -1, 2)
		var barang = cfg.get_value("celengan", "punya", {})
		CelenganData.punya = barang if barang is Dictionary else {}
		KurirData.sudah_hadiah = bool(cfg.get_value("kurir", "sudah_hadiah", false))
		KurirData.daftar_aktif = KurirData.validasi_daftar(cfg.get_value("kurir", "aktif", []))
		KurirData.daftar_terakhir = KurirData.validasi_daftar(cfg.get_value("kurir", "terakhir", []))
	if area_terkunci > 0 and misi_area_selesai(area_terkunci):
		area_terkunci = 0
		simpan_progres()

static func simpan_progres() -> bool:
	var cfg = ConfigFile.new()
	# Pertahankan data tambahan dari save lama atau update lain saat menulis progres.
	cfg.load("user://progres_%d.cfg" % jenjang)
	TokoData.tulis(cfg)
	cfg.set_value("global", "selesai", selesai)
	cfg.set_value("global", "koin_diambil", koin_diambil)
	cfg.set_value("global", "soal", soal_tersimpan)
	cfg.set_value("global", "area_terkunci", area_terkunci)
	cfg.set_value("global", "intro_tuntas", intro_tuntas.duplicate())
	cfg.set_value("global", "xp", xp)
	cfg.set_value("global", "koin", koin)
	cfg.set_value("global", "bintang", bintang)
	cfg.set_value("aktivitas", "tuntas", AktivitasProgres.tuntas.duplicate())
	cfg.set_value("celengan", "tabungan", CelenganData.tabungan)
	cfg.set_value("celengan", "target", CelenganData.target)
	cfg.set_value("celengan", "punya", CelenganData.punya.duplicate())
	cfg.set_value("kurir", "sudah_hadiah", KurirData.sudah_hadiah)
	cfg.set_value("kurir", "aktif", KurirData.daftar_aktif.duplicate())
	cfg.set_value("kurir", "terakhir", KurirData.daftar_terakhir.duplicate())
	var hasil := cfg.save("user://progres_%d.cfg" % jenjang)
	if hasil != OK:
		push_warning("Progres tidak dapat disimpan")
	return hasil == OK

static func sudah_intro(area: int) -> bool:
	if bool(intro_tuntas.get(area, false)): return true
	# Save lama belum punya penanda intro, jadi kenali progres misi yang ada.
	if area == 0:
		if not intro_tuntas.is_empty() or not selesai.is_empty() or not soal_tersimpan.is_empty() or area_terkunci > 0 or xp > 0 or koin > 0 or bintang > 0:
			return true
		return sudah_intro(1) or sudah_intro(2) or sudah_intro(4)
	if selesai.has(area): return true
	if area == 1:
		if soal_tersimpan.has(1) or not AktivitasProgres.tuntas.is_empty(): return true
		if KurirData.sudah_hadiah or not KurirData.daftar_aktif.is_empty() or not KurirData.daftar_terakhir.is_empty(): return true
		if CelenganData.tabungan > 0 or CelenganData.target >= 0 or not CelenganData.punya.is_empty(): return true
		var buku: Dictionary = load("res://misi4/progres.gd").baca(jenjang)
		return bool(buku.get("mulai", false)) or bool(buku.get("selesai", false)) or not buku.get("puzzle", []).is_empty() or not buku.get("halaman", []).is_empty()
	if area == 2:
		var desa := ConfigFile.new()
		if desa.load("user://kindness_%d.cfg" % jenjang) != OK: return false
		var langkah_desa := int(desa.get_value("misi", "langkah", -1))
		var aktif_desa := bool(desa.get_value("misi", "aktif", langkah_desa >= 0))
		return int(desa.get_value("misi", "selesai", 0)) > 0 or aktif_desa
	if area == 4:
		var alam := ConfigFile.new()
		if alam.load("user://nature_%d.cfg" % jenjang) != OK: return false
		var ambil_lama = alam.get_value("misi", "ambil", [])
		return int(alam.get_value("misi", "tahap", 0)) > 0 or bool(alam.get_value("misi", "teluk", false)) or int(alam.get_value("misi", "tangkapan_teluk", 0)) > 0 or (ambil_lama is Array and not ambil_lama.is_empty())
	return false

func perlu_intro_peta() -> bool:
	return not sudah_intro(lokasi)

func intro_boleh_dijadwalkan() -> bool:
	return not sudah_pilih or perlu_intro_peta()

func catat_intro_selesai() -> void:
	if bool(intro_tuntas.get(lokasi, false)): return
	intro_tuntas[lokasi] = true
	if not simpan_progres():
		push_warning("Penanda intro belum berhasil disimpan")

var balok_jawab: Array = []
var misi_a := 0
var misi_n := 0
var koin_dunia: Array = []
var portal := {}
var portal_ditolak := -1
var peta_control: Control
var kurir_aktif: Node
var aktivitas_knowledge: Node
var jelajah_knowledge: Node
var celengan_knowledge: Node
var sepeda: Node3D
var laju := 10.0
var posisi_aman := MUNCUL
var jeda_posisi_aman := 0.0
var panah_quest: Node3D
var t := 0.0
var spanduk: Label
var suara: AudioStreamPlayer
var desa_ringan := false
var lobi_ringan := false
var duduk := false
var terkunci := true   # tidak bisa jalan saat menu/soal terbuka

func _ready():
	Pengaturan.muat()
	var memori = OS.get_memory_info()
	var sisa_ram = memori.get("free", -1)
	var ram = memori.get("physical", -1)
	desa_ringan = lokasi == 2 and ((ram > 0 and ram <= 8589934592) or (sisa_ram >= 0 and sisa_ram < 2147483648))
	lobi_ringan = lokasi == 0 and sisa_ram >= 0 and sisa_ram < 1536 * 1024 * 1024
	# Knowledge Island memakai interpolasi fisika; area lain tidak.
	get_tree().physics_interpolation = true
	# Di luar lokasi 1 hanya pemain dan kamera yang diinterpolasi; benda lain digerakkan di _process.
	if lokasi != 1: atur_interpolasi.call_deferred()
	# kembalikan setelan yang bisa diubah tombol "Grafik" di Knowledge Island
	get_viewport().scaling_3d_scale = 0.75 if lobi_ringan or desa_ringan else 1.0
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if lokasi == 0 or desa_ringan else ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d")
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("9fd3f0")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("dfe8ff")
	env.environment.ambient_light_energy = 0.2
	add_child(env)
	var matahari = DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-50, 30, 0)
	matahari.light_energy = 0.55
	add_child(matahari)
	if lokasi == 1:
		env.environment.ambient_light_energy = 0.35
		matahari.light_energy = 0.85
	else:
		matahari.shadow_enabled = not lobi_ringan and not desa_ringan
		if lokasi == 0:
			matahari.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		matahari.shadow_normal_bias = 2.0
		matahari.directional_shadow_max_distance = 70
		var e = env.environment
		var langit = ProceduralSkyMaterial.new()
		langit.sky_top_color = Color("4f9de8")
		langit.sky_horizon_color = Color("cfeaff")
		langit.ground_horizon_color = Color("cfeaff")
		langit.ground_bottom_color = Color("7fb8e8")
		e.sky = Sky.new()
		e.sky.sky_material = langit
		e.background_mode = Environment.BG_SKY
		e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		e.tonemap_exposure = 0.8
		e.glow_enabled = lokasi != 0 and not desa_ringan
		e.glow_intensity = 0.25
		e.glow_hdr_threshold = 1.2
		e.adjustment_enabled = true
		e.adjustment_saturation = 1.15
	preload("res://scripts/inti/warna_dunia.gd").terapkan(env.environment, lokasi)
	bangun_dunia()
	buat_pemain()
	buat_ui()
	if lokasi > 0:
		var padat = preload("res://scripts/inti/padat.gd").new()
		padat.w = self
		add_child(padat)
	if lokasi == 1 and not scene_file_path.ends_with("perpustakaan.tscn"):
		load("res://misi4/progres.gd").muat(self)
		kurir_aktif = KurirData.new()
		kurir_aktif.name = "KurirKnowledge"
		add_child(kurir_aktif)
		jelajah_knowledge = preload("res://scripts/knowledge/jelajah_knowledge.gd").new()
		jelajah_knowledge.name = "JelajahKnowledge"
		add_child(jelajah_knowledge)
		aktivitas_knowledge = preload("res://scripts/knowledge/aktivitas_knowledge.gd").new()
		aktivitas_knowledge.name = "AktivitasKnowledge"
		add_child(aktivitas_knowledge)
		var detail_kawasan = preload("res://scripts/knowledge/detail_kawasan.gd").new()
		detail_kawasan.name = "DetailKawasan"
		add_child(detail_kawasan)
		celengan_knowledge = CelenganData.new()
		celengan_knowledge.kurir = kurir_aktif
		add_child(celengan_knowledge)
	if lokasi <= 1:
		var d = preload("res://scripts/inti/duduk.gd").new()
		add_child(d)
	# Kindness dan Nature membuat kontrol grafiknya sendiri setelah super._ready().
	if lokasi in [0, 1, 3]:
		var grafik = preload("res://scripts/inti/grafik.gd").new()
		add_child(grafik)
		grafik.tombol.hide()
	suara = AudioStreamPlayer.new()
	suara.bus = "Efek"
	add_child(suara)
	if lokasi == 4:
		var alunan = load("res://aset/musik/nature.wav")
		if alunan is AudioStreamWAV:
			alunan = alunan.duplicate()
			alunan.loop_mode = AudioStreamWAV.LOOP_FORWARD
			alunan.loop_begin = 0
			alunan.loop_end = int(alunan.get_length() * alunan.mix_rate)
			var bgm = AudioStreamPlayer.new()
			bgm.name = "MusikNature"
			bgm.bus = "Musik"
			bgm.stream = alunan
			bgm.volume_db = -12.0
			add_child(bgm)
			bgm.play()
	if sudah_pilih:
		terkunci = false
		if prolog_baru:
			buka_prolog()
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

func gerbang(p: Vector3, tujuan: int, teks: String, putar := 0.0):
	if tujuan == 0 and lokasi > 0 and not boleh_keluar():
		return
	var warna: Color = WARNA_PORTAL.get(tujuan,AREA[tujuan][2])
	var g = Node3D.new()
	g.position = p
	g.rotation.y = putar
	add_child(g)
	var tulisan_portal := teks
	if lokasi == 0 and tujuan > 0 and area_terkunci > 0 and tujuan != area_terkunci:
		tulisan_portal += "\n(Terkunci)"
	var portal_terkunci := tujuan > 0 and (misi_area_selesai(tujuan) or (lokasi == 0 and area_terkunci > 0 and tujuan != area_terkunci))
	var tampilan = preload("res://scripts/inti/portal_visual.gd").new()
	g.add_child(tampilan)
	var tamat := lokasi == 0 and tujuan > 0 and misi_area_selesai(tujuan)
	tampilan.bangun(self,warna,tulisan_portal,tujuan,portal_terkunci,tamat)
	portal[tujuan] = p

func bangun_dunia():
	var r = RandomNumberGenerator.new()
	r.seed = 10 + lokasi
	var tema: Color = AREA[lokasi][2]
	if lokasi == 0:
		Lobi.bangun(self)
	elif lokasi == 1:
		load(PULAU_ILMU).new(self).pulau()
	else:
		var tanah = balok(Vector3(0, -0.55, 0), Vector3(100, 1, 100), Color("8cc265"), true)
		if lokasi == 3:
			tanah.material_override = preload("res://scripts/lobby/taman.gd").mat(Color("8cc265"), 0.95, 0.0, 0.0, true, true)
	if lokasi != 0:
		var plaza = balok(Vector3(0, -0.03, 0), Vector3(40, 0.05, 40), tema.lightened(0.45))
		var jalan = balok(Vector3(0, -0.02, 0), Vector3(6, 0.05, 56), Color("d9c7a0"))
		if lokasi == 3:
			var bahan = preload("res://scripts/lobby/taman.gd")
			plaza.material_override = bahan.mat(tema.lightened(0.45), 0.88, 0.0, 0.0, true, true)
			jalan.material_override = bahan.mat(Color("d9c7a0"), 0.9, 0.0, 0.0, true, true)
	# deretan gedung mengelilingi wilayah, jadi tidak terlihat ujung dunia
	for i in ([] if lokasi == 1 else range(-4, 5) if lokasi > 1 else []):
		for p in [Vector3(i * 9, 0, -38), Vector3(i * 9, 0, 38), Vector3(-38, 0, i * 9), Vector3(38, 0, i * 9)]:
			var w: Color = Color.from_hsv(r.randf(), 0.4, 0.95) if lokasi == 0 else tema.lightened(r.randf_range(0.1, 0.6))
			if lokasi == 1:
				w = Color("f1dfc0")
			gedung(p, r.randf_range(8, 16), w)
	for x in ([] if lokasi < 2 else [-18, 18]):
		for z in [-8, 2, 12, 22]:
			balok(Vector3(x, 1.2, z), Vector3(0.8, 2.4, 0.8), Color("8a5a34"), true)
			balok(Vector3(x, 3.4, z), Vector3(3, 2.4, 3), [Color("3fbf4e"), Color("69d13f"), Color("ff9ec4"), Color("ffb13d")][r.randi() % 4])
	if lokasi == 0:
		papan("INVESTAKIDZ WORLD", Vector3(0, 15, -24), Color("ffd23f"), 160)
		var titik = [Vector3(-7, 0, -20), Vector3(-17.5, 0, 0), Vector3(17.5, 0, 0), Vector3(7, 0, -20)]
		for i in 4:
			gerbang(titik[i], i + 1, AREA[i + 1][0].replace(" & ", " &\n"), [0.0, PI / 2, PI / 2, 0.0][i])
		var pejalan = preload("res://scripts/lobby/pejalan.gd").new()
		pejalan.name = "Pejalan"
		add_child(pejalan)
	else:
		if lokasi == 1:
			buat_sekolah(Vector3(0, 0, -22))
			load(PULAU_ILMU).new(self).bangun()
			var perpustakaan = load("res://misi4/pintu_masuk.gd").new()
			perpustakaan.name = "PintuPerpustakaan"
			add_child(perpustakaan)
		else:
			for x in [-12, 0, 12]:
				gedung(Vector3(x, 0, -20), 6, tema)
		papan(AREA[lokasi][0], Vector3(0, 13 if lokasi > 1 else 19, -18), tema)
		var n = Node3D.new()
		n.position = Vector3(3, 0, -3)
		n.rotation.y = PI
		add_child(n)
		preload("res://scripts/inti/model_warga.gd").pasang_aset(n, "res://aset/karakter/Guru_3D.glb", 1.2)
		n.name = "GuruMisi"
		npc[lokasi] = n.position
		papan("Kak Guru (misi)", n.position + Vector3(0, 2.7, 0), Color.WHITE, 48)
		gerbang(Vector3(0, 0, 28), 0, "Kembali ke Lobby")
	for i in 12:
		var id = "%d-%d" % [lokasi, i]
		if not koin_diambil.has(id):
			var tempat_koin = Vector3(-11 if i < 6 else 11, 1, -8 + (i % 6) * 5)
			if lokasi == 1:
				tempat_koin = [Vector3(-130,1,-80), Vector3(-135,1,100), Vector3(8,1,-150), Vector3(140,1,-80), Vector3(140,1,100), Vector3(-85,1,-10),
					Vector3(85,1,8), Vector3(0,1,200), Vector3(0,1,290), Vector3(-195,27,0), Vector3(195,25,0), Vector3(75,23,-175)][i]
			if lokasi == 0:
				tempat_koin = Vector3(0, 1, 10 + (i / 4) * 3.5).rotated(Vector3.UP, (i % 4) * PI / 2)
			var c = balok(tempat_koin, Vector3(0.8, 0.8, 0.2), Color("ffd21f"))
			c.material_override.emission_enabled = true
			c.material_override.emission = Color("ffc329")
			c.material_override.emission_energy_multiplier = 1.2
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
	var s = load(SEKOLAH).instantiate()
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

func atur_interpolasi():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for n in [pemain, pivot]:
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
		n.reset_physics_interpolation()

func buat_pemain():
	pemain = CharacterBody3D.new()
	pemain.floor_snap_length = 0.25
	var c = CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.height = 2.0
	c.position.y = 1.0
	pemain.add_child(c)
	badan = Hero.new()
	pemain.add_child(badan)
	if lokasi == 1:   # ukuran karakter mengikuti skala pulau
		badan.scale = Vector3.ONE * 1.5
		badan.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		c.shape.height = 3.2
		c.shape.radius = 0.65
		c.position.y = 1.6
	pemain.position = MUNCUL + Vector3(0, 0.3, 0)
	add_child(pemain)
	pivot = Node3D.new()
	add_child(pivot)
	var lengan = SpringArm3D.new()
	lengan.spring_length = jarak_kamera
	lengan.rotation_degrees.x = -22
	lengan.add_excluded_object(pemain.get_rid())
	pivot.add_child(lengan)
	lengan.add_child(Camera3D.new())
	if lokasi != 0:
		buat_panah_quest()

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

func simpan_transaksi_toko() -> bool:
	return simpan_progres()

func pakai_sepeda_toko() -> String:
	pakai_sepeda_pesan = preload("res://scripts/inti/kendaraan_toko.gd").pakai(self)
	return pakai_sepeda_pesan

func buat_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	info = tulisan(ui, "", 24)
	info.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	info.offset_left = -420
	info.offset_right = 420
	info.offset_top = 12
	info.offset_bottom = 48
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var baris = HBoxContainer.new()
	baris.position = Vector2(16, 12)
	ui.add_child(baris)
	var jeda = load("res://scripts/inti/jeda.gd").new()
	jeda.dunia = self
	add_child(jeda)
	var tombol_menu := TextureButton.new()
	tombol_menu.name = "TombolMenu"
	tombol_menu.texture_normal = load("res://aset/ui/tombol_menu.png")
	tombol_menu.ignore_texture_size = true
	tombol_menu.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tombol_menu.custom_minimum_size = Vector2(135, 45)
	tombol_menu.focus_mode = Control.FOCUS_NONE
	tombol_menu.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tombol_menu.pressed.connect(jeda.buka)
	tombol_menu.pivot_offset = Vector2(67.5, 22.5)
	tombol_menu.mouse_entered.connect(func(): create_tween().tween_property(tombol_menu, "scale", Vector2.ONE * 1.06, 0.12))
	tombol_menu.mouse_exited.connect(func(): create_tween().tween_property(tombol_menu, "scale", Vector2.ONE, 0.12))
	tombol_menu.button_down.connect(func(): create_tween().tween_property(tombol_menu, "scale", Vector2.ONE * 0.96, 0.08))
	tombol_menu.button_up.connect(func(): create_tween().tween_property(tombol_menu, "scale", Vector2.ONE, 0.12))
	baris.add_child(tombol_menu)
	var aksi = HBoxContainer.new()
	aksi.name = "NavigasiAtas"
	toko = preload("res://scripts/inti/toko_ui.gd").new()
	toko.dunia = self
	add_child(toko)
	var belanja := tombol(aksi,"Toko [B]",toko.buka)
	belanja.custom_minimum_size = Vector2(105,45)
	aksi.position = Vector2(16, 282 if lokasi in [2, 4] else 58)
	ui.add_child(aksi)
	if lokasi != 0:
		var atlas := AtlasTexture.new()
		atlas.atlas = load("res://aset/ui/tombol_quest.png")
		atlas.region = Rect2(200, 125, 840, 930)
		var quest := TextureButton.new()
		quest.name = "TombolQuest"
		quest.texture_normal = atlas
		quest.ignore_texture_size = true
		quest.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		quest.custom_minimum_size = Vector2(52, 52)
		quest.focus_mode = Control.FOCUS_NONE
		quest.tooltip_text = "Quest: lihat daftar misi"
		quest.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		quest.pressed.connect(buka_daftar_quest)
		quest.pivot_offset = Vector2(26, 26)
		quest.mouse_entered.connect(func(): create_tween().tween_property(quest, "scale", Vector2.ONE * 1.08, 0.12))
		quest.mouse_exited.connect(func(): create_tween().tween_property(quest, "scale", Vector2.ONE, 0.12))
		aksi.add_child(quest)
		tanda_quest = Label.new()
		tanda_quest.name = "TandaQuest"
		tanda_quest.text = "!"
		tanda_quest.position = Vector2(37, 1)
		tanda_quest.size = Vector2(20, 20)
		tanda_quest.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tanda_quest.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tanda_quest.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tanda_quest.add_theme_font_size_override("font_size", 15)
		tanda_quest.add_theme_color_override("font_color", Color.WHITE)
		var warna_tanda := StyleBoxFlat.new()
		warna_tanda.bg_color = Color("e93c45")
		warna_tanda.border_color = Color.WHITE
		warna_tanda.set_border_width_all(2)
		warna_tanda.set_corner_radius_all(10)
		tanda_quest.add_theme_stylebox_override("normal", warna_tanda)
		tanda_quest.hide()
		quest.add_child(tanda_quest)
		kotak_objektif = PanelContainer.new()
		kotak_objektif.name = "ObjektifQuest"
		kotak_objektif.position = Vector2(16, 340 if lokasi in [2, 4] else 116)
		kotak_objektif.custom_minimum_size.x = 230
		kotak_objektif.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var gaya_objektif := StyleBoxFlat.new()
		gaya_objektif.bg_color = Color("102c46dc")
		gaya_objektif.border_color = Color("63c7ed")
		gaya_objektif.set_border_width_all(2)
		gaya_objektif.set_corner_radius_all(10)
		gaya_objektif.set_content_margin_all(8)
		kotak_objektif.add_theme_stylebox_override("panel", gaya_objektif)
		ui.add_child(kotak_objektif)
		label_objektif = Label.new()
		label_objektif.name = "TeksObjektif"
		label_objektif.custom_minimum_size.x = 214
		label_objektif.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label_objektif.add_theme_font_size_override("font_size", 15)
		label_objektif.add_theme_color_override("font_color", Color.WHITE)
		label_objektif.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kotak_objektif.add_child(label_objektif)
		kotak_objektif.hide()
	bar_stamina = ProgressBar.new()
	bar_stamina.name = "Stamina"
	bar_stamina.min_value = 0.0
	bar_stamina.max_value = 100.0
	bar_stamina.value = stamina
	bar_stamina.show_percentage = false
	bar_stamina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bar_stamina)
	bar_stamina.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar_stamina.offset_left = -100
	bar_stamina.offset_right = 100
	bar_stamina.offset_top = -95
	bar_stamina.offset_bottom = -78
	var dasar_stamina := StyleBoxFlat.new()
	dasar_stamina.bg_color = Color("152f47df")
	dasar_stamina.set_corner_radius_all(8)
	bar_stamina.add_theme_stylebox_override("background", dasar_stamina)
	var isi_stamina := StyleBoxFlat.new()
	isi_stamina.bg_color = Color("ffd04b")
	isi_stamina.set_corner_radius_all(8)
	bar_stamina.add_theme_stylebox_override("fill", isi_stamina)
	var nama_stamina := Label.new()
	nama_stamina.text = "Stamina"
	nama_stamina.position = Vector2(0, -23)
	nama_stamina.size = Vector2(200, 22)
	nama_stamina.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nama_stamina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nama_stamina.add_theme_font_size_override("font_size", 15)
	nama_stamina.add_theme_color_override("font_outline_color", Color("1d2b44"))
	nama_stamina.add_theme_constant_override("outline_size", 4)
	bar_stamina.add_child(nama_stamina)
	bar_stamina.hide()
	tombol_sprint = tombol(ui, "Sprint", func(): pass)
	tombol_sprint.name = "TombolSprint"
	tombol_sprint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	tombol_sprint.offset_left = -220
	tombol_sprint.offset_right = -110
	tombol_sprint.offset_top = -205
	tombol_sprint.offset_bottom = -150
	tombol_sprint.button_down.connect(func(): sprint_sentuh = true)
	tombol_sprint.button_up.connect(func(): sprint_sentuh = false)
	tombol_sprint.visible = DisplayServer.is_touchscreen_available()
	var layar = get_viewport().get_visible_rect().size
	var gambar = Image.create(90, 90, false, Image.FORMAT_RGBA8)
	gambar.fill(Color(0.11, 0.17, 0.27, 0.5))
	for d in [["kiri", "<", 20, 110], ["kanan", ">", 220, 110], ["maju", "^", 120, 210], ["mundur", "v", 120, 110],
			["putar_kiri", "↶", -220, 110], ["putar_kanan", "↷", -110, 110],
			["kamera_atas", "↑", -110, 320], ["kamera_bawah", "↓", -110, 220]]:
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
	aksi.theme = gaya
	var bawah = VBoxContainer.new()
	bawah.theme = gaya
	ui.add_child(bawah)
	bawah.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bawah.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bawah.grow_vertical = Control.GROW_DIRECTION_BEGIN
	petunjuk = tulisan(bawah, "", 24)
	tombol_bicara = tombol(ui, "E   Tekan E untuk interaksi", buka_misi)
	tombol_bicara.theme = gaya
	tombol_bicara.add_theme_font_size_override("font_size", 16)
	tombol_bicara.visible = false
	var tengah = CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	tengah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(tengah)
	tengah.theme = gaya
	var kotak = PanelContainer.new()
	tengah.add_child(kotak)
	panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 12)
	kotak.add_child(panel)
	kotak.hide()

func sedang_mengantar() -> bool:
	return is_instance_valid(kurir_aktif) and kurir_aktif.sibuk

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
			muat_progres()
			sudah_pilih = true
			layar_penuh()
			tutup_panel()
			if perlu_intro_peta(): buka_prolog())

func buka_prolog():
	prolog_baru = false
	if lokasi == 0:
		var film = preload("res://scripts/lobby/prolog.gd").new()
		add_child(film)
		film.mulai()
	elif lokasi == 1:
		call_deferred("awalan_pulau")

func awalan_pulau():
	for node in get_children():
		if node.get_script() == preload("res://scripts/knowledge/intro.gd"):
			node.adegan = [
				["Investakidz World", "Kamu adalah Raka. Jelajahi pulau, bantu warga, dan kumpulkan hadiah.",Vector3(55,35,65),Vector3(30,20,34),Vector3(0,5,-20)],
				["Misi pertamamu", "Gunakan WASD untuk berjalan. Dekati Kak Guru dan tekan E untuk memulai.",Vector3(9,8,22),Vector3(0,4,17),Vector3(0,1,8)]
			] + node.adegan
			break

func layar_penuh():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

static func misi_area_selesai(area: int) -> bool:
	if area == 0:
		return true
	if not selesai.has(area):
		return false
	if area == 1:
		return bool(load("res://misi4/progres.gd").baca(jenjang).get("selesai", false))
	return true

func boleh_keluar() -> bool:
	return misi_area_selesai(lokasi)

func simpan_saat_ini() -> bool:
	var lokal := true
	if has_method("simpan"):
		lokal = bool(call("simpan"))
	var global_berhasil := simpan_progres()
	return lokal and global_berhasil

func keluar_ke_menu():
	var hasil := preload("res://scripts/inti/loading.gd").mulai(get_tree(), "res://scenes/menu.tscn", "Menu utama")
	if hasil != OK:
		buka_panel("Menu belum bisa dibuka. Coba lagi.")
		tombol(panel, "Kembali", tutup_panel)

func daftar_quest() -> Array:
	if lokasi == 0 or not SOAL.has(lokasi):
		return []
	var status = "Selesai" if selesai.has(lokasi) else "Sedang berjalan" if not balok_jawab.is_empty() or soal_tersimpan.has(lokasi) else "Belum dimulai"
	var langkah_quest = ["Temui Kak Guru dan mulai misi."]
	for i in SOAL[lokasi][jenjang].size():
		langkah_quest.append("Soal %d: %s" % [i + 1, SOAL[lokasi][jenjang][i][0]])
	var sekarang = 4 if selesai.has(lokasi) else misi_n + 1 if not balok_jawab.is_empty() else int(soal_tersimpan.get(lokasi, -1)) + 1 if soal_tersimpan.has(lokasi) else 0
	var hasil = [{"judul": "Misi Kak Guru", "status": status, "langkah": langkah_quest, "sekarang": sekarang}]
	if lokasi == 1:
		var d: Dictionary = load("res://misi4/progres.gd").baca(jenjang)
		var tahap = 6 if d.selesai else 5 if d.buku else 4 if d.halaman.size() == 5 else 2 if d.mulai else 0
		var status_buku = "Selesai" if d.selesai else "Sedang berjalan" if d.mulai else "Belum dimulai"
		hasil.append({"judul": "Misi 4: The Lost Library", "status": status_buku, "langkah": ["Masuk ke Perpustakaan Kuno.", "Temui Professor Lumo.", "Selesaikan teka-teki perpustakaan.", "Kumpulkan lima halaman buku.", "Pulihkan buku di meja restorasi.", "Kembali ke Professor Lumo."], "sekarang": tahap})
	return hasil

func buka_daftar_quest():
	if terkunci:
		return
	var layar = load("res://scripts/inti/quest_ui.gd").new()
	layar.name = "DaftarQuest"
	layar.dunia = self
	layar.daftar = daftar_quest()
	terkunci = true
	add_child(layar)

func perbarui_tanda_quest():
	if not is_instance_valid(tanda_quest): return
	var tersedia := false
	var daftar := daftar_quest()
	for q in daftar:
		if q.get("status", "Selesai") != "Selesai":
			tersedia = true
			break
	tanda_quest.visible = tersedia
	if is_instance_valid(label_objektif):
		var isi := teks_objektif_aktif(daftar)
		var teks_baru := "OBJEKTIF\n" + isi
		if label_objektif.text != teks_baru:
			label_objektif.text = teks_baru
			kotak_objektif.reset_size()
		kotak_objektif.visible = not isi.is_empty() and not terkunci

func teks_objektif_aktif(daftar: Array) -> String:
	for q in daftar:
		if q.get("status", "") != "Sedang berjalan": continue
		var langkah: Array = q.get("langkah", [])
		var indeks := int(q.get("sekarang", 0))
		if indeks >= 0 and indeks < langkah.size():
			return str(langkah[indeks])
	return ""

func buka_detail_quest(q: Dictionary):
	buka_panel(q.judul + "  •  " + q.status)
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600, 330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var daftar = VBoxContainer.new()
	daftar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	daftar.add_theme_constant_override("separation", 10)
	scroll.add_child(daftar)
	for i in q.langkah.size():
		var tanda = "✓" if i < q.sekarang else "➤" if i == q.sekarang and q.status != "Belum dimulai" else "○"
		var l = tulisan(daftar, "%s  %d. %s" % [tanda, i + 1, q.langkah[i]], 20)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 560
	tombol(panel, "Kembali", func():
		tutup_panel()
		buka_daftar_quest())
	tombol(panel, "Tutup", tutup_panel)

func tolak_portal_tamat(i: int) -> bool:
	if i <= 0 or not misi_area_selesai(i): return false
	portal_ditolak = i
	buka_panel("%s sudah selesai. Reset progres lewat Pengaturan untuk bermain lagi." % AREA[i][0])
	tombol(panel,"Mengerti",tutup_panel)
	return true

func konfirmasi_portal(i: int):
	if terkunci:
		return
	if tolak_portal_tamat(i): return
	if lokasi == 0 and i > 0 and area_terkunci > 0 and i != area_terkunci:
		portal_ditolak = i
		buka_panel("Portal ini masih terkunci. Selesaikan misi di %s dulu, ya!" % AREA[area_terkunci][0])
		tombol(panel, "Mengerti", tutup_panel)
		return
	terkunci = true
	var dialog = load("res://scripts/inti/portal_dialog.gd").new()
	dialog.name = "PortalDialog"
	dialog.dunia = self
	dialog.tujuan = i
	add_child(dialog)

func buat_panah_quest():
	panah_quest = Node3D.new()
	panah_quest.name = "PanahQuest"
	add_child(panah_quest)
	var bahan = StandardMaterial3D.new()
	bahan.albedo_color = Color("ffcf33")
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bentuk = PackedVector3Array([
		Vector3(-0.22, 0, 0.4), Vector3(0.22, 0, 0.4), Vector3(0.22, 0, -0.05),
		Vector3(-0.22, 0, 0.4), Vector3(0.22, 0, -0.05), Vector3(-0.22, 0, -0.05),
		Vector3(-0.48, 0, -0.05), Vector3(0.48, 0, -0.05), Vector3(0, 0, -0.75)])
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = bentuk
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, bahan)
	var visual = MeshInstance3D.new()
	visual.mesh = mesh
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	panah_quest.add_child(visual)
	panah_quest.visible = false

func tujuan_quest() -> Vector3:
	if lokasi == 1 and selesai.has(1) and not boleh_keluar():
		return Vector3(35, 0, -125.15)
	if lokasi == 0 or not balok_jawab.is_empty() or selesai.has(lokasi):
		return Vector3.INF
	return npc.get(lokasi, Vector3.INF)

func posisi_interaksi() -> Vector3:
	var a := area_npc()
	if a == 101:
		return KurirData.KURIR if kurir_aktif.antrean.is_empty() else kurir_aktif.rumah[kurir_aktif.rumah_dekat()].depan
	if a == 102:
		return aktivitas_knowledge.petugas[aktivitas_knowledge.dekat()].global_position
	if a == 103:
		return preload("res://scripts/knowledge/jelajah_data.gd").POS[jelajah_knowledge.pos_dekat()].p
	if a == 104: return CelenganData.TEMPAT
	if a == 105: return sepeda.global_position
	return npc.get(a, Vector3.INF)

func teks_interaksi() -> String:
	return "Sentuh untuk interaksi" if DisplayServer.is_touchscreen_available() else "E   Tekan E untuk interaksi"

func pakai_mouse_kiri_untuk_aksi() -> bool:
	return false

func perbarui_interaksi(dekat: bool):
	if not dekat:
		tombol_bicara.hide()
		return
	var titik = posisi_interaksi()
	var kamera = get_viewport().get_camera_3d()
	if not titik.is_finite() or not kamera:
		tombol_bicara.hide()
		return
	titik += Vector3.UP * (2.5 if lokasi == 1 else 1.8)
	if kamera.is_position_behind(titik):
		tombol_bicara.hide()
		return
	tombol_bicara.text = teks_interaksi()
	tombol_bicara.reset_size()
	var ukuran = tombol_bicara.get_combined_minimum_size()
	var batas = get_viewport().get_visible_rect().size
	tombol_bicara.position = (kamera.unproject_position(titik) + Vector2(22, -ukuran.y / 2)).clamp(Vector2(4, 4), (batas - ukuran - Vector2(4, 4)).max(Vector2(4, 4)))
	tombol_bicara.visible = true

func perbarui_panah():
	if not is_instance_valid(panah_quest):
		return
	var target = tujuan_quest()
	if terkunci or not target.is_finite():
		panah_quest.visible = false
		return
	var arah = target - pemain.global_position
	arah.y = 0
	panah_quest.visible = arah.length() > 2.5
	if panah_quest.visible:
		panah_quest.global_position = pemain.global_position + Vector3.UP * (4.2 if lokasi == 1 else 2.9)
		panah_quest.rotation.y = atan2(-arah.x, -arah.z)

func pindah(i: int):
	if terkunci:
		return
	if tolak_portal_tamat(i): return
	if lokasi == 0 and i > 0 and area_terkunci > 0 and i != area_terkunci:
		return
	var kunci_awal := area_terkunci if lokasi == 0 and i > 0 else -1
	if lokasi == 0 and i > 0:
		var sebelumnya := area_terkunci
		area_terkunci = i
		if not simpan_progres():
			area_terkunci = sebelumnya
			buka_panel("Progres belum berhasil disimpan. Periksa penyimpanan lalu coba lagi.")
			tombol(panel, "Kembali", tutup_panel)
			return
	elif lokasi > 0 and i == 0:
		if not simpan_saat_ini():
			buka_panel("Progres belum berhasil disimpan. Periksa penyimpanan lalu coba lagi.")
			tombol(panel, "Kembali", tutup_panel)
			return
		if boleh_keluar():
			var sebelumnya := area_terkunci
			area_terkunci = 0
			if not simpan_progres():
				area_terkunci = sebelumnya
				buka_panel("Progres belum berhasil disimpan. Periksa penyimpanan lalu coba lagi.")
				tombol(panel, "Kembali", tutup_panel)
				return
	terkunci = true
	var nama: String = "Lobby" if i == 0 else AREA[i][0]
	var hasil := preload("res://scripts/inti/loading.gd").mulai(get_tree(), "res://scenes/%s.tscn" % SCENE[i], nama, kunci_awal)
	if hasil != OK:
		var pesan := "Area belum bisa dibuka. Coba lagi."
		if kunci_awal >= 0:
			area_terkunci = kunci_awal
			if not simpan_progres(): pesan += " Progres belum berhasil disimpan."
		terkunci = false
		buka_panel(pesan)
		tombol(panel, "Kembali", tutup_panel)

func area_npc() -> int:
	if lokasi == 1 and not terkunci:
		if is_instance_valid(sepeda) and sepeda.dinaiki and sepeda.boleh(): return 105
		if is_instance_valid(aktivitas_knowledge) and aktivitas_knowledge.bisa() and not aktivitas_dekat().is_empty(): return 102
		if is_instance_valid(kurir_aktif) and is_instance_valid(kurir_aktif.tombol) and kurir_aktif.boleh():
			if (kurir_aktif.antrean.is_empty() and pemain.position.distance_to(KurirData.KURIR) < 3.5) or (not kurir_aktif.antrean.is_empty() and kurir_aktif.rumah_dekat() >= 0): return 101
		if is_instance_valid(jelajah_knowledge) and jelajah_knowledge.bisa() and jelajah_knowledge.pos_dekat() >= 0: return 103
		if is_instance_valid(celengan_knowledge) and celengan_knowledge.dekat(): return 104
		if is_instance_valid(sepeda) and sepeda.boleh(): return 105
	for i in npc:
		if pemain.position.distance_to(npc[i]) < 3.5:
			return i
	return 0

func aktivitas_dekat() -> String:
	return aktivitas_knowledge.dekat() if is_instance_valid(aktivitas_knowledge) else ""

func buka_misi():
	var a = area_npc()
	if a == 101: kurir_aktif.aksi(); return
	if a == 102: aktivitas_knowledge.buka_npc(); return
	if a == 103: jelajah_knowledge.buka_terdekat(); return
	if a == 104: celengan_knowledge.buka(); return
	if a == 105: sepeda.ganti(); return
	if a and not terkunci:
		soal(a, int(soal_tersimpan.get(a, 0)))

func bersihkan():
	for x in balok_jawab:
		x[0].queue_free()
	balok_jawab.clear()
	spanduk.text = ""

func soal(a: int, n: int, catatan := ""):
	bersihkan()
	tutup_panel()
	misi_a = a
	misi_n = n
	var q: Array = SOAL[a][jenjang][n]
	spanduk.text = "%s%s (%d/3)\nLari ke balok jawaban yang benar!" % [catatan, q[0], n + 1]
	var pilihan = q.slice(1)
	pilihan.shuffle()
	var tempat = [Vector3(-7, 0, 2), Vector3(0, 0, 6), Vector3(7, 0, 2)]
	for i in 3:
		var m = balok(tempat[i] + Vector3(0, 1.2, 0), Vector3(2, 2, 2), [Color("ff5d73"), Color("ffc83d"), Color("4dc3ff")][i])
		var l = Label3D.new()
		l.text = pilihan[i]
		l.font_size = 56
		l.outline_size = 18
		l.pixel_size = 0.012
		l.width = 420
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.position.y = 2.4
		m.add_child(l)
		balok_jawab.append([m, pilihan[i]])

func jawab(a: int, n: int, p: String):
	if p != SOAL[a][jenjang][n][1]:
		bunyi([220, 165])
		spanduk.text = "Belum tepat, coba balok lain!\n" + SOAL[a][jenjang][n][0]
		for x in balok_jawab.duplicate():
			if x[1] == p:
				x[0].queue_free()
				balok_jawab.erase(x)
		return
	bunyi([523, 659, 784])
	confetti(pemain.position)
	if n < 2:
		soal_tersimpan[a] = n + 1
		simpan_progres()
		soal(a, n + 1, "Benar! ")
		return
	bersihkan()
	var hadiah = "Kamu sudah pernah menyelesaikan misi ini."
	if not selesai.has(a):
		selesai[a] = true
		xp += 100
		koin += 50
		bintang += 1
		hadiah = "+100 XP   +50 Koin   +1 Bintang"
	soal_tersimpan.erase(a)
	simpan_progres()
	if not portal.has(0):
		gerbang(Vector3(0, 0, 28), 0, "Kembali ke Lobby")
	if lokasi == 1 and not boleh_keluar():
		hadiah += "\nSelesaikan juga The Lost Library untuk membuka portal pulang."
	for tombol_ui in ui.find_children("*", "Button", true, false):
		if tombol_ui.text == "Kembali ke Lobby": tombol_ui.show()
	var perpustakaan_selesai = bool(load("res://misi4/progres.gd").baca(jenjang).get("selesai", false))
	var tamat = "\nHebat, semua area sudah selesai!" if selesai.size() == 4 and perpustakaan_selesai else ""
	buka_panel("MISI SELESAI! ★★★\n" + hadiah + tamat)
	tombol(panel, "Lanjut jalan-jalan", tutup_panel)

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
	if e is InputEventMouseButton and e.pressed and not terkunci:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var arah_zoom := -1.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
			jarak_kamera = clampf(jarak_kamera + arah_zoom * 1.5, 5.0, 22.0)
			var lengan: SpringArm3D = pivot.get_child(0)
			lengan.spring_length = jarak_kamera
	# Klik kanan ditahan untuk menggerakkan kamera bebas.
	if e is InputEventMouseMotion and not terkunci and (e.button_mask & MOUSE_BUTTON_MASK_RIGHT):
		pivot.rotation.y -= e.relative.x * 0.005 * Pengaturan.sens_x
		miringkan(-e.relative.y * 0.005 * Pengaturan.sens_y * (-1.0 if Pengaturan.balik_y else 1.0))
		if is_instance_valid(sepeda): sepeda.jeda_kamera = 1.5
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_E and not duduk:
		buka_misi()
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_F11:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			layar_penuh()

func tekan(a: Key, b: Key, s: String) -> float:
	return float(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) or sentuh[s].is_pressed())

func gerak_medan(arah: Vector3, _delta: float) -> Vector3:
	return arah * laju

# Buffer kecil membuat penekanan dekat saat mendarat tetap terbaca.
func perbarui_lompatan(delta: float, boleh: bool):
	var spasi := Input.is_physical_key_pressed(KEY_SPACE)
	antrean_lompat = maxf(0,antrean_lompat-delta)
	if spasi and not spasi_sebelumnya and boleh: antrean_lompat = .12
	spasi_sebelumnya = spasi
	if pemain.is_on_floor():
		toleransi_lompat = .10
		if pemain.velocity.y < 0: pemain.velocity.y = -.5
	else:
		toleransi_lompat = maxf(0,toleransi_lompat-delta)
		pemain.velocity.y -= 25*delta
	if not boleh:
		antrean_lompat = 0
		toleransi_lompat = 0
	elif antrean_lompat > 0 and toleransi_lompat > 0:
		pemain.velocity.y = 10
		antrean_lompat = 0
		toleransi_lompat = 0
		badan.mulai_lompat()

func _physics_process(delta):
	if not terkunci:
		var habis := TokoData.detik(delta)
		jeda_simpan_toko += delta
		if habis or (jeda_simpan_toko>=15 and (TokoData.aktif.cepat>0 or TokoData.aktif.stamina>0)):
			jeda_simpan_toko = 0
			simpan_progres()
	if is_instance_valid(tanda_quest):
		jeda_tanda_quest -= delta
		if jeda_tanda_quest <= 0.0:
			jeda_tanda_quest = 0.75
			perbarui_tanda_quest()
	var guru_misi := get_node_or_null("GuruMisi") as Node3D
	if guru_misi:
		preload("res://scripts/inti/model_warga.gd").hadap_pemain(guru_misi, pemain, delta)
	pivot.position = pemain.position + Vector3(0, 2.4 if lokasi == 1 else 1.5, 0)
	perbarui_panah()
	if not terkunci:
		miringkan((tekan(KEY_UP, KEY_UP, "kamera_atas") - tekan(KEY_DOWN, KEY_DOWN, "kamera_bawah")) * 1.5 * delta)
	info.text = "%s    XP %d    Koin %d    Bintang %d    Misi %d/4" % [JENJANG[jenjang], xp, koin, bintang, selesai.size()]
	var dekat = area_npc() > 0 and not terkunci and balok_jawab.is_empty()
	perbarui_interaksi(dekat)
	petunjuk.text = "" if terkunci or dekat else "WASD gerak, Shift sprint, Spasi lompat, panah / klik kanan kamera, scroll zoom"
	var arah = Vector3.ZERO
	var input_gerak := Vector2.ZERO
	if not terkunci:
		var putar := tekan(KEY_LEFT, KEY_LEFT, "putar_kiri") - tekan(KEY_RIGHT, KEY_RIGHT, "putar_kanan")
		pivot.rotation.y += putar * 2 * delta
		if putar != 0.0 and is_instance_valid(sepeda): sepeda.jeda_kamera = 1.5
		input_gerak = Vector2(tekan(KEY_D, KEY_D, "kanan") - tekan(KEY_A, KEY_A, "kiri"),
			tekan(KEY_S, KEY_S, "mundur") - tekan(KEY_W, KEY_W, "maju")).normalized()
		arah = Vector3(input_gerak.x, 0, input_gerak.y).rotated(Vector3.UP, pivot.rotation.y)
	var naik_sepeda: bool = is_instance_valid(sepeda) and sepeda.dinaiki
	var ingin_sprint := Input.is_physical_key_pressed(KEY_SHIFT) or sprint_sentuh
	sprint_aktif = ingin_sprint and not stamina_habis and stamina > 0.0 and arah.length_squared() > 0.01 and not terkunci and not duduk and not naik_sepeda and not badan.di_air and pemain.is_on_floor()
	if sprint_aktif:
		if TokoData.aktif.stamina <= 0:
			stamina = maxf(0.0, stamina - 22.0 * delta)
		jeda_pulih_stamina = 0.8
		waktu_bar_stamina = 1.5
		if stamina <= 0.0: stamina_habis = true
	else:
		jeda_pulih_stamina = maxf(0.0, jeda_pulih_stamina - delta)
		if jeda_pulih_stamina <= 0.0: stamina = minf(100.0, stamina + 17.0 * delta)
		if stamina_habis and stamina >= 20.0: stamina_habis = false
		waktu_bar_stamina = maxf(0.0, waktu_bar_stamina - delta)
	bar_stamina.value = stamina
	bar_stamina.visible = not terkunci and not duduk and not naik_sepeda and (stamina < 99.9 or waktu_bar_stamina > 0.0)
	tombol_sprint.visible = DisplayServer.is_touchscreen_available() and not terkunci and not duduk and not naik_sepeda
	if not tombol_sprint.visible: sprint_sentuh = false
	var gerak = gerak_medan(arah, delta)
	if TokoData.aktif.cepat > 0 and not badan.di_air and not naik_sepeda: gerak *= 1.25
	if sprint_aktif and not badan.di_air:
		gerak *= 1.45
	pemain.floor_constant_speed = not badan.di_air
	var kecepatan := Vector2(pemain.velocity.x, pemain.velocity.z)
	var sasaran_gerak := Vector2(gerak.x, gerak.z)
	if terkunci or duduk:
		kecepatan = Vector2.ZERO
	elif badan.di_air:
		kecepatan = sasaran_gerak
	else:
		var percepatan := (30.0 if arah.length_squared() > 0.01 else 38.0) if pemain.is_on_floor() else (14.0 if arah.length_squared() > 0.01 else 6.0)
		kecepatan = kecepatan.move_toward(sasaran_gerak,percepatan*delta)
	pemain.velocity.x = kecepatan.x
	pemain.velocity.z = kecepatan.y
	if naik_sepeda:
		sepeda.gerak(delta, input_gerak)
		arah = Vector3.ZERO
	perbarui_lompatan(delta,not naik_sepeda and not terkunci and not duduk and not badan.di_air)
	if duduk:
		pemain.velocity = Vector3.ZERO
	else:
		pemain.move_and_slide()
	var batas_jatuh := -2.0 if lokasi == 1 else -15.0
	if pemain.position.y < batas_jatuh:
		pemain.position = posisi_aman + Vector3.UP * 0.15 if lokasi == 1 else MUNCUL + Vector3.UP
		pemain.velocity = Vector3.ZERO
		pemain.reset_physics_interpolation()
		if is_instance_valid(sepeda) and sepeda.dinaiki:
			sepeda.kecepatan = 0.0
			sepeda.belok = 0.0
	elif lokasi == 1 and not terkunci and pemain.is_on_floor() and pemain.position.y >= -0.8:
		jeda_posisi_aman += delta
		if jeda_posisi_aman >= 1.5:
			posisi_aman = pemain.position
			jeda_posisi_aman = 0.0
	t += delta
	for c in koin_dunia.duplicate():
		c.rotate_y(delta * 3)
		if c.position.distance_to(pemain.position + Vector3(0, 1, 0)) < 1.3:
			koin += 5
			koin_diambil[c.get_meta("id")] = true
			simpan_progres()
			bunyi([988, 1319])
			koin_dunia.erase(c)
			c.queue_free()
	for x in balok_jawab:
		if x[0].position.distance_to(pemain.position + Vector3(0, 1, 0)) < 1.8:
			jawab(misi_a, misi_n, x[1])
			break
	if not terkunci:
		if portal_ditolak >= 0 and (not portal.has(portal_ditolak) or pemain.position.distance_to(portal[portal_ditolak]) > 3.0):
			portal_ditolak = -1
		for i in portal:
			if i != portal_ditolak and pemain.position.distance_to(portal[i]) < 2:
				konfirmasi_portal(i)
				break
	if arah and not duduk:
		badan.rotation.y = lerp_angle(badan.rotation.y, atan2(-arah.x, -arah.z), 1.0 - exp(-10.0 * delta))

func miringkan(d: float):
	var lengan: SpringArm3D = pivot.get_child(0)
	lengan.margin = 0.3
	lengan.rotation.x = clampf(lengan.rotation.x + d, deg_to_rad(-75), deg_to_rad(40))

