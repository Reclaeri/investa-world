extends "res://scripts/inti/main.gd"
# Kindness Village: Misi 7 Village Helper, 8 Teamwork Rescue, 9 Friendship Festival.
# Tiap langkah: [instruksi, jenis, [[nama, posisi, tujuan]], warna]
# jenis: ambil = tekan E, kerja = tahan E, bawa = angkat lalu antar, ritme = ketuk irama

const BALAI = "res://aset/kindness/balai.glb"
const JEMBATAN = "res://aset/kindness/jembatan.glb"
var pendopo = preload("res://scripts/kindness/pendopo.gd").new()
# Pak Lurah pindah tempat di setiap misi
const POS_LURAH = [Vector3(3, 0, -8), Vector3(98, 0, 36), Vector3(14, 0, 128), Vector3(3, 0, -8)]
const TEMPAT_LURAH = ["depan balai desa", "Sawah (timur)", "Perkebunan (selatan)", "depan balai desa"]
# model benda misi: kata pertama nama benda -> [model, skala]
const ASET = {
	"Sapu": ["res://aset/kindness/properti/sapu.glb", 1.4],
	"Gembor": ["res://aset/kindness/properti/gembor.glb", 1.5],
	"Pakan": ["res://aset/kindness/properti/karung_pakan.glb", 1.3],
	"Buah": ["res://aset/kindness/properti/keranjang_buah.glb", 1.3],
	"Palu": ["res://aset/kindness/properti/palu.glb", 1.8],
	"Papan": ["res://aset/kindness/properti/papan_kayu.glb", 1.2],
	"Pasang": ["res://aset/kindness/properti/papan_kayu.glb", 1.2],
	"Tali": ["res://aset/kindness/properti/gulungan_tali.glb", 1.6],
	"Simpul": ["res://aset/kindness/properti/gulungan_tali.glb", 1.3],
	"Beras": ["res://aset/kindness/properti/karung_beras.glb", 1.3],
	"Telur": ["res://aset/kindness/properti/keranjang_telur.glb", 1.4]}

const Jembatan = preload("res://scripts/kindness/jembatan_rusak.gd")
const AdeganRoboh = preload("res://scripts/kindness/adegan_roboh.gd")
const Ternak = preload("res://scripts/kindness/ternak.gd")
# kandang: pusat, lebar, dalam, sisi depan (+1 = +z), panjang palung, jarak hewan ke palung
const KANDANG = {
	"Sapi": {"pusat": Vector3(-128, 0, -24), "lebar": 30.0, "dalam": 24.0, "depan": 1.0, "palung": 11.0, "jarak": 2.2},
	"Kambing": {"pusat": Vector3(-162, 0, 24), "lebar": 27.0, "dalam": 24.0, "depan": -1.0, "palung": 10.0, "jarak": 1.7},
	"Ayam": {"pusat": Vector3(-126, 0, 24), "lebar": 21.0, "dalam": 18.0, "depan": -1.0, "palung": 8.0, "jarak": 0.9}}
# tinggi tiap barang saat ditumpuk
const TUMPUK = {"Buah": 0.75, "Papan": 0.3, "Tali": 0.45, "Beras": 0.8, "Telur": 0.65, "Susu": 1.18, "Pakan": 0.5}

const NAMA = ["Village Helper", "Teamwork Rescue", "The Friendship Festival"]
const CERITA = [
	"Pak Lurah: Ayo bersihkan panggung untuk festival! Setelah itu, kita bantu warga di sawah dan peternakan.",
	"Pak Lurah: Hujan deras merusak jembatan! Warga tidak bisa menyeberang. Ayo bekerja sama.",
	"Pak Lurah: Kita akan mengadakan festival persahabatan, tapi persiapannya belum selesai."]

# jalan desa: [x1, z1, x2, z2]
const JALAN = [[0, 58, 0, 14], [0, 14, -1, 2], [-1, 2, 2, -13], [0, 9, 9, 10], [9, 10, 23, 13], [23, 13, 23.5, 11],
	[-1, 0, -14, 1], [-14, 1, -24, 3], [-24, 3, -20, 8], [-24, 3, -36, 6], [-36, 6, -44, -16], [-36, 6, -43, 25],
	[0, 32, 12, 35], [12, 35, 34, 19], [34, 19, 45, 17], [0, 40, -20, 47], [23.5, -15, 23, -30], [23, -30, 27, -39],
	[23, -30, -6, -38], [23, -30, 34, -20], [-36, 6, -78, -28],
	[45, 17, 58.5, 36.2], [58.5, 36.2, 84, 39], [0, 58, 2.3, 71.5], [2.3, 71.5, 6, 100], [34, -20, 55.4, -40], [55.4, -40, 84, -45],
	[84, 39, 100, 33], [100, 33, 180, 32], [6, 100, 10, 124], [10, 124, 10, 180], [10, 134, 70, 130], [10, 134, -36, 142],
	[-36, 6, -72, 5], [-72, 5, -112, 2], [-112, 2, -175, 0],
	[-24,3,-24,-6], [-8,14,-8,27], [-14,1,-14,-8], [-14,-8,2,-8],
	[0,14,-8,14], [-8,27,-20,27], [100,33,100,45], [10,124,23,124]]
# jembatan kayu: [nomor ruas sungai, posisi di ruas 0..1]
const TITIAN = [[2, 0.5], [4, 0.5], [8, 0.4]]
# sungai besar: menyambung sungai jembatan, lalu memeluk desa di timur dan selatan
const SUNGAI_ALUR = [[35.3, 0.35, 56, 0.35], [56, 0.35, 68, 18], [68, 18, 64, 56], [64, 56, 36, 76], [36, 76, -30, 82],
	[-30, 82, -110, 74], [-110, 74, -200, 80], [56, 0.35, 66, -22], [66, -22, 58, -70], [58, -70, 40, -110], [40, -110, 40, -200]]
# bukit: [x, z, jari-jari, tinggi]
const BUKIT = [[-78, -28, 30, 16], [-74, 36, 28, 12], [-45, -80, 32, 17], [8, -82, 30, 13]]
# area tanpa rumput: bangunan, diorama, panggung, kebun
const KOSONG = [Rect2(-6,-13,12,11), Rect2(-5,9,10,10), Rect2(94,28,12,10), Rect2(5,119,11,10), Rect2(-117,-3,10,10), Rect2(38,-14,12,9), Rect2(35,7,8,7), Rect2(-12,-6,5,5), Rect2(10,20,8,6), Rect2(-7, -25, 14, 13), Rect2(-33, -20, 18, 26), Rect2(9, -15, 26, 26), Rect2(-30, 11, 20, 14), Rect2(78, 42, 9, 8), Rect2(8, 96, 9, 8), Rect2(78, -55, 9, 8),
	Rect2(92, -10, 94, 88), Rect2(-42, 106, 120, 78), Rect2(-188, -50, 82, 92), Rect2(95, -175, 80, 70), Rect2(120, -110, 20, 102), Rect2(-50, 48, 24, 20), Rect2(-32, -36, 12, 12), Rect2(36, -68, 12, 28), Rect2(8, 56, 12, 12), Rect2(-24, 60, 12, 12), Rect2(72, -24, 16, 28)]
# Dua lapisan riak bergantian agar aliran tetap mengikuti tikungan tanpa meregang.
const AIR_DESA = """
float riak(vec2 p, vec2 v, float fase) {
	vec2 q = p - v * (fase - 0.5) * 3.0;
	return halus(q * 0.35) * 0.65 + halus(q * 0.9 + vec2(0.0,TIME * 0.14)) * 0.35;
}
float ombak_desa(vec2 p,vec2 v,float t) {
	return mix(riak(p,v,t),riak(p,v,fract(t+0.5)),abs(t*2.0-1.0));
}
void air_desa(vec2 p, vec2 arah, float s, out vec3 warna, out vec3 normal_air) {
	float dangkal = smoothstep(2.5,5.6,s);
	vec2 v = arah * mix(1.65,0.48,dangkal);
	float t = fract(TIME / 3.0);
	float n = ombak_desa(p,v,t);
	vec2 pusaran = (p - vec2(42.5,-3.55))*vec2(-1.0,1.0);
	float jejak = smoothstep(-0.8,0.2,pusaran.x)*(1.0-smoothstep(0.0,6.0,pusaran.x));
	jejak *= 1.0-smoothstep(0.3,1.2+0.12*max(pusaran.x,0.0),abs(pusaran.y));
	float busa = (smoothstep(4.65,5.55,s)*0.56 + jejak*0.93)*smoothstep(0.43,0.69,n);
	// Warna dan kemiringan ombak Knowledge Island, mengikuti arah arus desa.
	vec3 dasar = mix(vec3(0.03,0.17,0.30),vec3(0.10,0.40,0.52),n);
	warna = mix(dasar,vec3(0.75,0.88,0.92),clamp(busa+smoothstep(0.72,0.84,n)*0.6,0.0,1.0));
	vec2 g = vec2(ombak_desa(p+vec2(0.4,0.0),v,t)-n,ombak_desa(p+vec2(0.0,0.4),v,t)-n);
	normal_air = normalize(vec3(-g.x*1.6,1.0,-g.y*1.6));
}
"""
const TANAH = """shader_type spatial;
uniform vec4 jalan[44];
uniform vec4 sungai[11];
varying vec3 w;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float halus(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acak(i), acak(i + vec2(1, 0)), f.x), mix(acak(i + vec2(0, 1)), acak(i + vec2(1, 1)), f.x), f.y);
}
""" + AIR_DESA + """
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz;
	float d = 999.0;
	for (int i = 0; i < 44; i++) {
		vec2 a = jalan[i].xy; vec2 b = jalan[i].zw - a;
		d = min(d, length(p - a - b * clamp(dot(p - a, b) / dot(b, b), 0.0, 1.0)));
	}
	d += (halus(p * 1.3) - 0.5) * 1.1;
	vec3 rumput = vec3(0.24, 0.49, 0.115) * (0.93 + 0.14 * halus(p * vec2(14.0, 6.0)));
	vec3 tanah = mix(vec3(0.55, 0.39, 0.22), vec3(0.72, 0.55, 0.33), halus(p * 0.7));
	tanah *= 0.9 + 0.2 * halus(p * 9.0);
	tanah *= 1.0 - 0.13 * (1.0 - smoothstep(0.15, 0.35, abs(d - 0.95)));
	vec2 sel = floor(p * 3.0);
	float batu = step(0.86, acak(sel)) * (1.0 - smoothstep(0.18, 0.3, length(fract(p * 3.0) - 0.5)));
	tanah = mix(tanah, vec3(0.62, 0.58, 0.5) * (0.8 + 0.4 * acak(sel + 3.0)), batu);
	// Alun-alun balai dan simpul jalan di tiap wilayah.
	float plaza = min(length(p-vec2(0,-8))-5.3,length(p-vec2(0,14))-4.6);
	plaza = min(plaza,min(length(p-vec2(100,33)),min(length(p-vec2(10,124)),length(p-vec2(-112,2))))-4.5);
	float tepi = min(plaza + 0.65*(halus(p*0.85)-0.5),d-1.85);
	float aus = 1.0-smoothstep(0.0,1.6,d);
	vec3 jalur = pow(tanah,vec3(1.22))*mix(0.95,1.08,aus);
	float semak = smoothstep(-0.45,0.5,tepi+0.36*(halus(p*5.0)-0.5));
	ALBEDO = mix(jalur,rumput,semak);
	float relief = halus(p * 5.0);
	vec2 grad = vec2(halus(p * 5.0 + vec2(0.12, 0.0)), halus(p * 5.0 + vec2(0.0, 0.12))) - relief;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(-grad.x, 0.0, -grad.y) * 0.18);
	ROUGHNESS = clamp(mix(0.88, 0.98, semak) + (relief - 0.5) * 0.04, 0.0, 1.0);
	float s = length(p - vec2(8.0, 0.35)) + 1.0;
	vec2 aliran = vec2(-0.001,0.0);
	for (int i = 0; i < 11; i++) {
		vec2 a = sungai[i].xy; vec2 b = sungai[i].zw - a;
		vec2 delta = p-a-b*clamp(dot(p-a,b)/dot(b,b),0.0,1.0);
		float jarak = length(delta);
		s = min(s,jarak);
		if (jarak < 10.0) {
			float bobot = 1.0-smoothstep(0.0,10.0,jarak);
			// Dari utara arus bercabang ke selatan dan ke barat menuju gapura.
			aliran += normalize(b)*bobot*((i == 0 || i >= 7) ? -1.0 : 1.0);
		}
	}
	s += (halus(p * 0.6) - 0.5) * 0.7;
	if (s < 8.0) {
		float pasir = halus(p*4.5);
		float batas = 6.5 + 1.1*(halus(p*0.42)-0.5) + 0.55*(pasir-0.5);
		vec3 lumpur = mix(vec3(0.24,0.19,0.11),vec3(0.53,0.39,0.21),smoothstep(5.45,6.3,s));
		ALBEDO = mix(lumpur*(0.84+0.32*pasir),ALBEDO,smoothstep(batas-0.4,batas+0.7,s));
	}
	if (s < 5.5) {
		vec3 normal_air;
		air_desa(p,normalize(aliran),s,ALBEDO,normal_air);
		NORMAL = mat3(VIEW_MATRIX)*normal_air;
		ROUGHNESS = 0.18; SPECULAR = 0.6;
	}
}"""
const HELAI = """shader_type spatial;
render_mode cull_disabled;
void fragment() {
	ALBEDO = vec3(0.24, 0.49, 0.115) * COLOR.r;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ROUGHNESS = 1.0;
}"""
# diorama jembatan: piksel hijau disamakan dengan rumput desa, piksel biru jadi air mengalir
const SUNGAI = """shader_type spatial;
uniform sampler2D tekstur : source_color, filter_linear_mipmap_anisotropic;
varying vec3 lokal; varying vec3 w;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float halus(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acak(i), acak(i + vec2(1, 0)), f.x), mix(acak(i + vec2(0, 1)), acak(i + vec2(1, 1)), f.x), f.y);
}
""" + AIR_DESA + """
void vertex() { lokal = VERTEX; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 c = texture(tekstur, UV).rgb;
	ROUGHNESS = 0.9;
	ALBEDO = c;
	if (lokal.y < -0.1 && c.b > c.r * 1.3 && c.b > c.g * 0.95) {
		vec3 normal_air;
		air_desa(w.xz,vec2(-1.0,0.0),abs(w.z-0.35),ALBEDO,normal_air);
		NORMAL = mat3(VIEW_MATRIX)*normal_air;
		ROUGHNESS = 0.18; SPECULAR = 0.6;
	} else if (lokal.y < -0.1 && c.g > c.r * 1.08 && c.g > c.b * 1.15) {
		ALBEDO = vec3(0.24, 0.49, 0.115) * (0.93 + 0.14 * halus(w.xz * vec2(14.0, 6.0)));
	}
}"""

static var misi_ke := 0          # misi yang sudah tamat
var aktif := false
var langkah: Array = []
var ke := 0
var benda: Array = []
var bawa: Array = []      # barang yang sedang ditumpuk pemain
var tertaruh := {}        # jumlah barang di tiap titik tujuan
const Lumbung = preload("res://scripts/kindness/lumbung.gd")
var lumbung := []
var pintu_dekat
var dekat: Dictionary = {}
var tombol_sapu: Button
var sasaran_sapu: Node3D
var klik_sapu := 0.0
var waktu_sapuan := 0.0
var proses := 0.0
const PINTU = Vector3(0, 0, 30)
var tombol_lobi: Button
var jembatan: RefCounted   # jembatan sungai (lihat jembatan_rusak.gd)
var papan_terpasang := 0
var kartu: Label
var bilah: ProgressBar
var irama: Control
var lurah: Node3D
var genggam := Node3D.new()   # sapu di tangan pemain
var siram := Node3D.new()     # gembor di tangan pemain
var palu_tangan := Node3D.new()
var palung := {}           # jenis hewan -> palungnya
const Kegiatan = preload("res://scripts/kindness/kegiatan.gd")
var keranjang_tangan := Node3D.new()
var karung_pupuk := Node3D.new()
var petak_sayur: Array = []
var rumah_peta: Array[Vector2] = []
var pukulan := 0.0
var air := CPUParticles3D.new()
var pejalan: Array = []   # hewan dan warga yang berkeliaran
var waktu_jalan := 0.0
var waktu_desa = preload("res://scripts/kindness/waktu_desa.gd").new()
const Duduk = preload("res://scripts/inti/duduk.gd")
const TEMPAT_KURSI = [Vector3(-18,0,23), Vector3(-15.5,0,23), Vector3(-13,0,23)]

var simpanan_desa := ConfigFile.new()
var benda_tuntas: Array = []
var pesta_akhir_dimulai := false

func _ready():
	misi_ke = 0
	if simpanan_desa.load("user://kindness_%d.cfg" % jenjang) == OK:
		misi_ke = clampi(simpanan_desa.get_value("misi", "selesai", 0), 0, 3)
	if misi_ke >= 3: selesai[2] = true
	super._ready()
	var poles = preload("res://scripts/inti/poles.gd").new()
	poles.w = self
	add_child(poles)
	var taman_baru = preload("res://scripts/inti/taman_baru.gd").new()
	taman_baru.w = self
	add_child(taman_baru)
	var bangunan_tambahan = preload("res://scripts/inti/bangunan_baru.gd").new()
	bangunan_tambahan.w = self
	add_child(bangunan_tambahan)
	tombol_sapu = tombol(ui, "Sapu", func(): pass)
	tombol_sapu.name = "TombolSapu"
	tombol_sapu.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	tombol_sapu.offset_left = -270
	tombol_sapu.offset_right = -150
	tombol_sapu.offset_top = -225
	tombol_sapu.offset_bottom = -165
	tombol_sapu.add_theme_font_size_override("font_size", 22)
	tombol_sapu.button_down.connect(catat_sapuan)
	tombol_sapu.hide()
	var kursi_desa = Duduk.new()
	kursi_desa.name = "DudukDesa"
	kursi_desa.boleh_duduk = func(): return bawa.is_empty() and area_npc() == 0
	add_child(kursi_desa)
	for anak in ui.find_children("*", "Button", true, false):
		if anak.text == "Kembali ke Lobby":
			tombol_lobi = anak
			anak.visible = misi_ke >= 3
	pemain.floor_max_angle = deg_to_rad(52)   # tanjakan jembatan bisa dilewati
	pemain.floor_snap_length = 0.4
	var lapis = PanelContainer.new()
	var g = StyleBoxFlat.new()
	g.bg_color = Color("fff6df")
	g.border_color = Color("8a5a34")
	g.set_border_width_all(4)
	g.set_corner_radius_all(18)
	g.set_content_margin_all(14)
	lapis.add_theme_stylebox_override("panel", g)
	ui.add_child(lapis)
	lapis.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	lapis.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	lapis.hide() # Detail misi ditampilkan melalui tombol Quest.
	var isi = VBoxContainer.new()
	lapis.add_child(isi)
	kartu = Label.new()
	kartu.custom_minimum_size.x = 300
	kartu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kartu.add_theme_color_override("font_color", Color("3b2a1a"))
	kartu.add_theme_font_size_override("font_size", 19)
	isi.add_child(kartu)
	bilah = ProgressBar.new()
	bilah.show_percentage = false
	bilah.custom_minimum_size.y = 14
	isi.add_child(bilah)
	var sapu = load(ASET["Sapu"][0]).instantiate()
	sapu.scale = Vector3.ONE * 1.25
	sapu.position.y = -1.05   # titik pegang ada di tengah gagang
	genggam.add_child(sapu)
	genggam.visible = false
	badan.add_child(genggam)
	badan.add_child(keranjang_tangan)
	Kegiatan.anyam(self,keranjang_tangan)
	keranjang_tangan.position = Vector3(0,0.61,-0.71)
	keranjang_tangan.scale = Vector3.ONE*0.72
	keranjang_tangan.hide()
	badan.add_child(karung_pupuk)
	karung_pupuk.position = Vector3(-0.14,0.72,-0.6)
	var karung = load(ASET["Pakan"][0]).instantiate()
	karung.scale = Vector3.ONE * 0.94
	karung_pupuk.add_child(karung)
	karung_pupuk.hide()
	var gembor = load(ASET["Gembor"][0]).instantiate()
	gembor.rotation.y = PI   # corot menghadap ke depan
	gembor.scale = Vector3.ONE * 1.15
	gembor.position = Vector3(0, -0.55, -0.18)
	siram.add_child(gembor)
	air.position = Vector3(0, -0.08, -0.72)   # ujung corot
	air.emitting = false
	air.amount = 90
	air.lifetime = 0.55
	air.local_coords = false
	air.mesh = SphereMesh.new()
	air.mesh.radius = 0.045
	air.mesh.height = 0.13
	air.mesh.material = StandardMaterial3D.new()
	air.mesh.material.albedo_color = Color("6fd0ff")
	air.mesh.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	air.direction = Vector3(0, -0.15, -1)
	air.spread = 11
	air.initial_velocity_min = 2.0
	air.initial_velocity_max = 2.8
	siram.add_child(air)
	siram.visible = false
	badan.add_child(siram)
	var palu = load(ASET["Palu"][0]).instantiate()
	palu.scale = Vector3.ONE * 1.5
	palu.position.y = -0.2   # digenggam di bagian bawah gagang
	palu_tangan.add_child(palu)
	palu_tangan.visible = false
	badan.add_child(palu_tangan)
	var peta = preload("res://scripts/kindness/peta_mini.gd").new()
	peta.w = self
	ui.add_child(peta)
	peta_control = peta
	ui.move_child(panel.get_parent().get_parent(), -1)
	var grafik = preload("res://scripts/inti/grafik.gd").new()
	add_child(grafik)
	grafik.tombol.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 10)
	grafik.tombol.grow_vertical = Control.GROW_DIRECTION_BEGIN
	grafik.tombol.offset_top -= 130
	grafik.tombol.offset_bottom -= 130
	add_child(waktu_desa)
	var suasana = preload("res://scripts/knowledge/suasana.gd").new()
	suasana.name = "SuasanaDesa"
	add_child(suasana)
	if pulihkan_misi():
		return
	if misi_ke == 2 and not simpanan_desa.has_section_key("misi", "langkah"):
		buka_panel("Festival Persahabatan\nSave lama hanya mencatat dua misi yang sudah selesai.")
		tombol(panel, "Lanjut ke cutscene akhir", pulihkan_pesta_lama)
		tombol(panel, "Kembali ke desa", tutup_panel)
		return
	if intro_boleh_dijadwalkan():
		var intro = preload("res://scripts/kindness/intro_desa.gd").new()
		intro.name = "IntroDesa"
		add_child(intro)

func simpan() -> bool:
	return simpan_misi(ke if aktif else -1)

func simpan_misi(langkah_aktif: int) -> bool:
	simpanan_desa.set_value("misi", "selesai", misi_ke)
	simpanan_desa.set_value("misi", "langkah", langkah_aktif)
	simpanan_desa.set_value("misi", "aktif", langkah_aktif >= 0)
	simpanan_desa.set_value("misi", "benda_tuntas", benda_tuntas.duplicate() if langkah_aktif >= 0 else [])
	var sisa: Array = []
	if langkah_aktif >= 0 and langkah_aktif < langkah.size():
		for data in langkah[langkah_aktif][2]:
			if not benda_tuntas.has(data[0]): sisa.append(data[0])
	simpanan_desa.set_value("misi", "sisa", sisa)
	var hasil := simpanan_desa.save("user://kindness_%d.cfg" % jenjang)
	if hasil != OK:
		push_warning("Progres Kindness tidak dapat disimpan")
	return hasil == OK

func pulihkan_misi() -> bool:
	var tersimpan: int = simpanan_desa.get_value("misi", "langkah", -1)
	if simpanan_desa.has_section_key("misi", "aktif") and not bool(simpanan_desa.get_value("misi", "aktif", false)):
		return false
	if tersimpan < 0 or misi_ke >= 3:
		return false
	langkah = susun(misi_ke)
	if tersimpan > langkah.size() or (tersimpan == langkah.size() and misi_ke != 2):
		return false
	ke = tersimpan
	aktif = true
	benda_tuntas = simpanan_desa.get_value("misi", "benda_tuntas", [])
	if not simpanan_desa.has_section_key("misi", "benda_tuntas") and simpanan_desa.has_section_key("misi", "sisa") and ke < langkah.size():
		var sisa_lama: Array = simpanan_desa.get_value("misi", "sisa", [])
		for data in langkah[ke][2]:
			if not sisa_lama.has(data[0]): benda_tuntas.append(data[0])
	if misi_ke == 0:
		if ke >= 4:
			for data in langkah[4][2]:
				if ke > 4 or benda_tuntas.has(data[0]):
					petak_di(data[1]).atur(1.0)
		if ke >= 6:
			for data in langkah[6][2]:
				if ke > 6 or benda_tuntas.has(data[0]):
					palung[data[0].get_slice(" ", 1)].get_node("Isi").show()
		if ke >= 8:
			for data in langkah[8][2]:
				if ke > 8 or benda_tuntas.has(data[0]):
					pulihkan_pagar(data[0].get_slice(" ", 1), data[1])
	elif misi_ke == 1:
		papan_terpasang = clampi(ke - 2, 0, 4)
		jembatan.atur_batas(papan_terpasang)
		for i in range(papan_terpasang, 4):
			var roboh: Array = jembatan._roboh(i)
			jembatan.bagian[i].position = roboh[0]
			jembatan.bagian[i].rotation = roboh[1]
	if misi_ke == 2:
		pulihkan_perlengkapan_pesta()
	if ke == langkah.size():
		tamat()
	else:
		buat_langkah()
	return true

func pulihkan_pesta_lama():
	tutup_panel()
	langkah = susun(misi_ke)
	ke = langkah.size()
	aktif = true
	pulihkan_perlengkapan_pesta()
	tamat()

func pulihkan_perlengkapan_pesta():
	if ke > 1:
		for i in 3 + jenjang:
			var ornamen = Node3D.new()
			pendopo.add_child(ornamen)
			ornamen.position = Vector3((i - 1 - jenjang * 0.5) * 12.0 / (2 + jenjang), 3.15, 0.9)
			pendopo.ornamen(ornamen, i, pendopo.WARNA[i])
	for indeks in [2, 3]:
		if ke < indeks:
			break
		for data in langkah[indeks][2]:
			if ke == indeks and not benda_tuntas.has(data[0]):
				continue
			var hasil = Node3D.new()
			add_child(hasil)
			hasil.position = data[2]
			if indeks == 3:
				pendopo.kursi(hasil)
				Duduk.tandai(hasil, Vector3(0, 0.27, -0.1), PI)
			else:
				hasil.position.y = 1.08
				if data[0] == "Susu":
					Ternak.botol_susu(self, hasil)
				elif ASET.has(data[0]):
					var model_barang = load(ASET[data[0]][0]).instantiate()
					model_barang.scale = Vector3.ONE * ASET[data[0]][1]
					hasil.add_child(model_barang)

# ---------- dunia ----------
func model(scene: PackedScene, pos: Vector3, skala: float) -> Node3D:
	var m = scene.instantiate()
	m.position = pos
	m.scale = Vector3.ONE * skala
	add_child(m)
	return m

func tembok(pos: Vector3, ukuran: Vector3) -> StaticBody3D:
	var s = StaticBody3D.new()
	var k = CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = ukuran
	s.add_child(k)
	s.position = pos
	add_child(s)
	return s

# Dasar sungai menurun dari tepian ke tengah. Satu kisi juga mencakup
# tanah datar di luar sungai. Hanya hitung sampel dekat tiap ruas.
func dasar_sungai():
	var kisi := HeightMapShape3D.new()
	kisi.map_width = 401
	kisi.map_depth = 401
	var data := PackedFloat32Array()
	data.resize(401*401)
	data.fill(-0.05)
	for i in SUNGAI_ALUR.size():
		var j = SUNGAI_ALUR[i]
		var a = Vector2(8,0.35) if i == 0 else Vector2(j[0],j[1])
		var b = Vector2(j[2],j[3])
		for z in range(maxi(-200,floori(minf(a.y,b.y))-6),mini(200,ceili(maxf(a.y,b.y))+6)+1):
			for x in range(maxi(-200,floori(minf(a.x,b.x))-6),mini(200,ceili(maxf(a.x,b.x))+6)+1):
				var p = Vector2(x,z)
				var d = p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
				var idx = (z+200)*401+x+200
				data[idx] = minf(data[idx],-0.05-1.14*(1.0-smoothstep(2.2,5.55,d)))
	kisi.map_data = data
	var dasar = StaticBody3D.new()
	var bentuk = CollisionShape3D.new()
	bentuk.shape = kisi
	dasar.add_child(bentuk)
	add_child(dasar)

func daftar_quest() -> Array:
	var hasil = []
	for i in NAMA.size():
		var tahap_misi = susun(i)
		var urutan = ["Temui Pak Lurah untuk memulai misi."]
		for langkah_misi in tahap_misi:
			urutan.append(langkah_misi[0])
		var status = "Selesai" if i < misi_ke else "Sedang berjalan" if i == misi_ke and aktif else "Belum dimulai"
		var sekarang = urutan.size() if i < misi_ke else ke + 1 if i == misi_ke and aktif else 0
		hasil.append({"judul": "Misi %d: %s" % [i + 7, NAMA[i]], "status": status, "langkah": urutan, "sekarang": sekarang})
	return hasil

func tujuan_quest() -> Vector3:
	if aktif and not benda.is_empty():
		var terdekat = Vector3.INF
		var jarak = INF
		for item in benda:
			var posisi: Vector3 = item.tujuan.position if bawa.has(item) and item.tujuan else item.node.position
			var d = pemain.position.distance_squared_to(posisi)
			if d < jarak:
				jarak = d
				terdekat = posisi
		return terdekat
	if misi_ke < 3 and is_instance_valid(lurah):
		return lurah.position
	return PINTU if portal.has(0) else Vector3.INF

func posisi_interaksi() -> Vector3:
	if not dekat.is_empty():
		if sedang_memegang_sapu() and dekat.nama.begins_with("Sampah"):
			return Vector3.INF
		if bawa.has(dekat) and dekat.tujuan:
			return dekat.tujuan.global_position
		return dekat.node.global_position
	if is_instance_valid(pintu_dekat):
		return pintu_dekat.global_position
	return lurah.global_position if is_instance_valid(lurah) and misi_ke < 3 else Vector3.INF

func teks_interaksi() -> String:
	if DisplayServer.is_touchscreen_available():
		return "Sentuh untuk interaksi"
	if not dekat.is_empty() and aktif and ke < langkah.size() and langkah[ke][1] == "kerja":
		return "E   Tahan E untuk berinteraksi"
	return "E   Tekan E untuk interaksi"

func sedang_memegang_sapu() -> bool:
	return not terkunci and not duduk and not badan.di_air and aktif and misi_ke == 0 and ke == 1

func sampah_dekat() -> bool:
	return sedang_memegang_sapu() and not dekat.is_empty() and dekat.nama.begins_with("Sampah")

func pakai_mouse_kiri_untuk_aksi() -> bool:
	return sedang_memegang_sapu()

func catat_sapuan():
	if not sedang_memegang_sapu():
		return
	waktu_sapuan = 0.25
	if sampah_dekat():
		klik_sapu += 0.12

func _unhandled_input(e):
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed and pakai_mouse_kiri_untuk_aksi():
		catat_sapuan()
	super._unhandled_input(e)

func bangun_dunia():
	var tanah = ShaderMaterial.new()
	tanah.shader = Shader.new()
	tanah.shader.code = TANAH
	var seg = PackedVector4Array()
	for j in JALAN:
		seg.append(Vector4(j[0], j[1], j[2], j[3]))
	tanah.set_shader_parameter("jalan", seg)
	var alur = PackedVector4Array()
	for j in SUNGAI_ALUR:
		alur.append(Vector4(j[0], j[1], j[2], j[3]))
	if desa_ringan:
		alur[0] = Vector4(8,0.35,56,0.35)
	tanah.set_shader_parameter("sungai", alur)
	# tanah dibuat berlubang di lokasi diorama jembatan (x 9..35, z -15..11)
	for d in [[-95.5, 0, 209, 400], [117.5, 0, 165, 400], [22, -107.5, 26, 185], [22, 105.5, 26, 189]]:
		balok(Vector3(d[0], -0.55, d[1]), Vector3(d[2], 1, d[3]), Color.WHITE).material_override = tanah
	dasar_sungai()
	model(load(BALAI), Vector3(0, 4.55, -19), 7)
	tembok(Vector3(0, 3, -20), Vector3(12, 6, 8))
	var rumah_rina = preload("res://scripts/kindness/rumah_rina.gd").new()
	rumah_rina.position = Vector3(-24,0,-11)
	add_child(rumah_rina)
	rumah_rina.bangun(self)
	var sungai: Node3D
	if desa_ringan:
		var dasar = balok(Vector3(22,-0.55,-2),Vector3(26,1,26),Color.WHITE)
		dasar.material_override = tanah
	else:
		sungai = model(load(JEMBATAN), Vector3(22, 2.3, -2), 14)
		for mi in sungai.find_children("*", "MeshInstance3D", true, false):
			var bahan = ShaderMaterial.new()
			bahan.shader = Shader.new()
			bahan.shader.code = SUNGAI
			bahan.set_shader_parameter("tekstur", mi.mesh.surface_get_material(0).albedo_texture)
			mi.material_override = bahan
	jembatan = Jembatan.new(self, sungai)
	var tukang = Node3D.new()
	tukang.name = "TukangBangunan"
	tukang.position = Vector3(19, 0, 13)
	tukang.rotation.y = PI
	add_child(tukang)
	preload("res://scripts/inti/model_warga.gd").pasang_aset(tukang, "res://aset/karakter/Tukang_Bangunan_3D.glb", 1.2)
	var petani = Node3D.new()
	petani.name = "BuTani"
	petani.position = Vector3(172, 0, 34)
	add_child(petani)
	preload("res://scripts/inti/model_warga.gd").pasang_aset(petani, "res://aset/karakter/Petani_3D.glb", 1.2)
	add_child(pendopo)
	pendopo.bangun(self)
	gapura_bunga()
	preload("res://scripts/kindness/perabot_desa.gd").new().bangun(self)
	var warga = preload("res://scripts/kindness/warga_desa.gd").new()
	warga.name = "WargaDesa"
	add_child(warga)
	warga.bangun(self)
	tembok(Vector3(-20, 3, 12), Vector3(18, 6, 0.6))
	tembok(Vector3(-24, 0.5, 19), Vector3(6, 1, 1.2))
	rumah_kecil(Vector3(12, 0, 42), Color("f4d9a6"))
	rumah_kecil(Vector3(34, 0, 28), Color("cfe3f2"))
	pemandangan(tanah)
	var tepi = preload("res://scripts/kindness/tepi_sungai.gd").new()
	add_child(tepi)
	tepi.bangun(self)
	papan("Kindness Village", Vector3(0, 11, -17), Color("ffd98a"), 130)
	papan("Rumah Bu Rina", Vector3(-24, 8.9, -11), Color.WHITE, 56)
	papan("Jembatan Sungai", Vector3(23, 8, -6), Color.WHITE, 56)
	papan("Panggung Festival", Vector3(-20, 9, 13), Color.WHITE, 56)
	lurah = karakter(Color("2f7d4f"))
	lurah.position = POS_LURAH[misi_ke]
	lurah.rotation.y = PI
	add_child(lurah)
	preload("res://scripts/inti/model_warga.gd").pasang_aset(lurah, "res://aset/karakter/Pak_Lurah_3D.glb", 1.19)
	var nama_lurah = Label3D.new()
	nama_lurah.text = "Pak Lurah"
	nama_lurah.font_size = 48
	nama_lurah.outline_size = 24
	nama_lurah.pixel_size = 0.008
	nama_lurah.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nama_lurah.position.y = 2.6
	lurah.add_child(nama_lurah)
	preload("res://scripts/kindness/desa_luas.gd").new(self).bangun()
	for jenis in KANDANG:
		palung[jenis] = Ternak.palung(self, pos_palung(jenis), KANDANG[jenis].palung)
	if misi_ke >= 1:   # hasil misi 7 tetap terlihat saat kembali ke desa
		for petak in petak_sayur:
			petak.atur(1.0)
		for jenis in KANDANG:
			palung[jenis].get_node("Isi").visible = true
			var utuh := Ternak.pagar(self, self, KANDANG[jenis].lebar, KANDANG[jenis].depan)
			utuh.position = pos_depan(jenis)
			Ternak.susun_pagar(utuh, 1.0)
			tutup_kandang(jenis)
	if misi_ke >= 3:
		for posisi in TEMPAT_KURSI:
			var kursi = Node3D.new()
			kursi.position = posisi
			add_child(kursi)
			pendopo.kursi(kursi)
			Duduk.tandai(kursi,Vector3(0,0.27,-0.1),PI)
		buka_portal()

func buka_portal():
	if portal.has(0) or misi_ke < 3:
		return
	gerbang(PINTU, 0, "Kembali ke Lobby")
	if tombol_lobi:
		tombol_lobi.show()

func bola(pos: Vector3, r: float, warna: Color, induk: Node = self) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = r
	m.mesh.height = r * 2
	m.mesh.radial_segments = 8
	m.mesh.rings = 4
	m.material_override = StandardMaterial3D.new()
	m.material_override.albedo_color = warna
	m.position = pos
	induk.add_child(m)
	return m

func pos_depan(jenis: String) -> Vector3:
	var k: Dictionary = KANDANG[jenis]
	return k.pusat + Vector3(0, 0, k.depan * k.dalam / 2)

# Sisi luar tetap bisa dicapai sesudah pagar diperbaiki.
func pos_ambil(jenis: String) -> Vector3:
	return pos_depan(jenis) + Vector3(0, 0, KANDANG[jenis].depan * 1.15)

func pos_palung(jenis: String) -> Vector3:
	return pos_depan(jenis) - Vector3(0, 0, KANDANG[jenis].depan * 3.0)

# pagar depan jadi padat; kalau pemain masih di dalam, dipindah ke luar
func tutup_kandang(jenis: String):
	var k: Dictionary = KANDANG[jenis]
	var depan := pos_depan(jenis)
	tembok(depan + Vector3(0, 0.8, 0), Vector3(k.lebar, 1.6, 0.25))
	if pemain and absf(pemain.position.x - depan.x) < k.lebar / 2:
		var selisih: float = (pemain.position.z - depan.z) * k.depan
		if selisih < 0.8 and selisih > -k.dalam:
			pemain.position.z = depan.z + k.depan * 1.2

func gapura_bunga():
	for sisi in [-1,1]:
		var x = sisi * 5.0
		balok(Vector3(x,2.65,3),Vector3(0.44,5.3,0.44),pendopo.KAYU,true)
		for y in [0.6,4.6,5.2]:
			balok(Vector3(x,y,3),Vector3(0.68,0.28,0.68),pendopo.SUSU)
		for i in 5:
			var p = Vector3(x+sisi*i*0.56,0.45,3.55)
			bola(p,0.62,Color("489753"))
			var bunga = Node3D.new()
			add_child(bunga)
			bunga.position = p+Vector3(0,0.57,0.32)
			bunga.scale = Vector3.ONE * 0.42
			pendopo.ornamen(bunga,0,pendopo.WARNA[i])
	balok(Vector3(0,5.1,3),Vector3(11.4,0.34,0.48),pendopo.KAYU)
	for i in 13:
		var x = (i-6)*0.75
		var panjang = 0.32+0.72*cos(x*0.33)
		balok(Vector3(x,5-panjang/2,3),Vector3(0.04,panjang,0.04),pendopo.SUSU)
		var lampu = Node3D.new()
		add_child(lampu)
		lampu.position = Vector3(x,5-panjang,3)
		lampu.scale = Vector3.ONE*0.47
		pendopo.ornamen(lampu,1,pendopo.WARNA[i%5])

func rumah_kecil(p: Vector3, warna: Color):
	rumah_peta.append(Vector2(p.x, p.z))
	var awal = get_child_count()
	var genteng = [Color("ba5140"),Color("227d7e"),Color("56699e"),Color("bf7139")][posmod(int(p.x+p.z),4)]
	var kayu = Color("774430")
	var krem = Color("ffeabb")
	balok(p+Vector3(0,0.19,0),Vector3(5.25,0.38,4.25),Color("958173"))
	for sisi in [-1,1]:
		for z in [-2,2]:
			balok(p+Vector3(2.46*sisi,1.85,z),Vector3(0.19,3.7,0.19),kayu)
		balok(p+Vector3(sisi*1.56,4.62,0),Vector3(3.98,0.23,5.46),genteng).rotation.z = -sisi*0.59
		for z in [-2.72,2.72]:
			balok(p+Vector3(sisi*1.56,4.61,z),Vector3(4,0.22,0.14),krem).rotation.z = -sisi*0.59
		for j in 4:
			balok(p+Vector3(sisi*(0.46+0.78*j),5.51-0.52*j,0),Vector3(0.16,0.15,5.48),genteng.darkened(0.14)).rotation.z = -sisi*0.59
		balok(p+Vector3(sisi*1.02,1.34,-3.02),Vector3(0.15,2.68,0.15),kayu)
		balok(p+Vector3(sisi*2.54,1.9,0),Vector3(0.12,1.48,1.65),kayu)
		for z in [-0.37,0.37]:
			balok(p+Vector3(sisi*2.61,1.9,z),Vector3(0.08,1.25,0.63),Color("8fd4d4")).material_override = waktu_desa.jendela_bahan
	balok(p+Vector3(0,5.74,0),Vector3(0.3,0.22,5.6),genteng.darkened(0.25))
	balok(p+Vector3(0,0.06,-2.66),Vector3(2.35,0.12,1.4),Color("c99363"))
	balok(p+Vector3(0,4.32,-2.53),Vector3(0.78,0.78,0.12),kayu).rotation.z = PI/4
	balok(p+Vector3(0,4.32,-2.61),Vector3(0.54,0.54,0.1),Color("ffce69")).rotation.z = PI/4
	balok(p+Vector3(0,1.9,2.05),Vector3(3.3,1.5,0.14),kayu)
	for x in [-1,0,1]:
		balok(p+Vector3(x,1.9,2.14),Vector3(0.88,1.25,0.08),Color("99dddd")).material_override = waktu_desa.jendela_bahan
	balok(p + Vector3(0, 1.8, 0), Vector3(5, 3.6, 4), warna, true)
	var atap = balok(p + Vector3(0, 4.5, 0), Vector3(1, 1, 1), Color("c4553a"))
	atap.mesh = PrismMesh.new()
	atap.mesh.size = Vector3(6, 2, 5)
	atap.material_override.albedo_color = warna.lightened(0.12)
	balok(p + Vector3(0, 1, -2.05), Vector3(1.2, 2, 0.1), Color("7a4a2a"))

	for sisi in [-1, 1]:
		var q = p + Vector3(1.55*sisi,1.85,-2.1)
		balok(q,Vector3(1.24,1.4,0.14),Color("835239"))
		balok(q+Vector3(0,0,-0.09),Vector3(1.06,1.2,0.1),Color("93dce4")).material_override = waktu_desa.jendela_bahan
		for ukuran in [Vector3(1.1,0.08,0.14),Vector3(0.08,1.24,0.14)]:
			balok(q+Vector3(0,0,-0.13),ukuran,Color("fff2ce"))
		balok(q+Vector3(0,-0.78,-0.16),Vector3(1.4,0.3,0.42),Color("995332"))
		for i in 4:
			bola(q+Vector3(i*0.32-0.48,-0.53,-0.25),0.16,pendopo.WARNA[i])
	balok(p+Vector3(0,2.6,-2.55),Vector3(2.55,0.18,1.45),genteng).rotation.x = -0.22
	bola(p+Vector3(0.4,1,-2.16),0.09,Color("ffcf57"))
	balok(p+Vector3(1.6,4.9,0.75),Vector3(0.72,2.2,0.72),Color("a8573e"))

	preload("res://scripts/inti/optimasi.gd").gabung(self,awal)

func jarak_alur(p: Vector2, alur: Array) -> float:
	var d = 999.0
	for j in alur:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(j[0], j[1]), Vector2(j[2], j[3]))))
	return d

func bebas(p: Vector2, jarak: float) -> bool:
	if jarak_alur(p, JALAN) < jarak or jarak_alur(p, SUNGAI_ALUR) < 7.5 or p.distance_to(Vector2(8, 0.35)) < 6:
		return false
	for k in KOSONG:
		if k.has_point(p):
			return false
	return true

func tinggi(p: Vector2) -> float:
	var h = 0.0
	for b in BUKIT:
		var d = p.distance_to(Vector2(b[0], b[1]))
		if d < b[2]:
			h = maxf(h, b[3] * (cos(PI * d / b[2]) + 1) / 2)
	return h

# satu permukaan menyambung untuk semua bukit, bisa didaki
func bukit(bahan: Material):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-110, 40, 3):
		for z in range(-112, 66, 3):
			var q = [Vector2(x, z), Vector2(x + 3, z), Vector2(x + 3, z + 3), Vector2(x, z + 3)]
			if q.all(func(v): return tinggi(v) == 0.0):
				continue
			for i in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(Vector3(q[i].x, tinggi(q[i]) - 0.04, q[i].y))
	st.generate_normals()
	var m = MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = bahan
	add_child(m)
	m.create_trimesh_collision()

# hutan jauh memakai MultiMesh agar tetap ringan
func hutan(r: RandomNumberGenerator, jumlah: int):
	var titik: Array = []
	while titik.size() < jumlah:
		var p = Vector2(r.randf_range(-198, 198), r.randf_range(-198, 198))
		var luar = p.x < -92 or p.y < -92 or p.x > 75 or p.y > 92 or (p.x > 66 and p.y < -25)
		if luar and bebas(p, 4):
			titik.append([Vector3(p.x, tinggi(p), p.y), r.randf_range(0.8, 1.4), r.randf()])
	var batang = BoxMesh.new()
	batang.size = Vector3(0.8, 3, 0.8)
	var tajuk = SphereMesh.new()
	tajuk.radius = 2.4
	tajuk.height = 5.2
	tajuk.radial_segments = 8
	tajuk.rings = 4
	for bagian in [[batang, 1.5], [tajuk, 4.2]]:
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = bagian[0]
		mm.instance_count = jumlah
		for i in jumlah:
			var t = titik[i]
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * t[1]), t[0] + Vector3(0, bagian[1] * t[1], 0)))
			mm.set_instance_color(i, Color("8a5a34") if bagian[1] < 2 else Color("357a32").lerp(Color("78ad45"), t[2]))
		var m = MultiMeshInstance3D.new()
		m.multimesh = mm
		var bahan = StandardMaterial3D.new()
		bahan.vertex_color_use_as_albedo = true
		bahan.vertex_color_is_srgb = true
		m.material_override = bahan
		add_child(m)

func tebar(mesh: Mesh, jumlah: int, warna: Array, skala: Vector2, r: RandomNumberGenerator, khusus: Material = null):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = jumlah
	var i = 0
	while i < jumlah:
		var p = Vector2(r.randf_range(-185, 180), r.randf_range(-140, 180))
		if not bebas(p, 2.6):
			continue
		var basis_acak = Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(skala.x, skala.y))
		mm.set_instance_transform(i, Transform3D(basis_acak, Vector3(p.x, tinggi(p), p.y)))
		mm.set_instance_color(i, Color(warna[r.randi() % warna.size()]))
		i += 1
	var m = MultiMeshInstance3D.new()
	m.multimesh = mm
	m.add_to_group("rumput")
	var bahan = StandardMaterial3D.new()
	bahan.vertex_color_use_as_albedo = true
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = khusus if khusus else bahan
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

func rumpun() -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var b = Basis(Vector3.UP, i * 1.26)
		for v in [Vector3(-0.07, 0, 0.12), Vector3(0.07, 0, 0.12), Vector3(0.02 * i - 0.04, 0.45 + 0.05 * (i % 3), 0.26)]:
			st.set_color(Color(1, 1, 1) if v.y > 0 else Color(0.65, 0.65, 0.65))
			st.add_vertex(b * v)
	return st.commit()

func pohon(p: Vector3, r: RandomNumberGenerator):
	balok(p + Vector3(0, 1.5, 0), Vector3(0.8, 3, 0.8), Color("8a5a34"), true)
	var warna = Color("3f8a38").lerp(Color("82b84a"), r.randf())
	var besar = r.randf_range(2, 2.8)
	bola(p + Vector3(0, 4, 0), besar, warna)
	bola(p + Vector3(1, 5.2, 0.4), besar * 0.65, warna.lightened(0.12))

func pemandangan(tanah: Material):
	var r = RandomNumberGenerator.new()
	r.seed = 7
	var helai = ShaderMaterial.new()
	helai.shader = Shader.new()
	helai.shader.code = HELAI
	tebar(rumpun(), 32000, ["ffffff"], Vector2(0.7, 1.4), r, helai)
	var bunga = SphereMesh.new()
	bunga.radius = 0.11
	bunga.height = 0.16
	bunga.radial_segments = 6
	bunga.rings = 3
	bunga.material = null
	tebar(bunga, 1200, ["ffffff", "ffd84d", "ff8fb1", "b99cff"], Vector2(0.8, 1.3), r)
	bukit(tanah)
	hutan(r, 2200)
	# pohon di lereng dan pinggir hutan yang bisa dijelajahi
	var n = 0
	while n < 150:
		var p = Vector2(r.randf_range(-92, 50), r.randf_range(-92, 68))
		if (p.x < -52 or p.y < -52 or p.y > 55) and tinggi(p) < 6 and bebas(p, 4):
			pohon(Vector3(p.x, tinggi(p), p.y), r)
			n += 1
	# batu di sekeliling mata air
	for i in 16:
		var a = i * TAU / 16
		if absf(wrapf(a, -PI, PI)) > 0.9:   # sisi timur terbuka ke sungai
			bola(Vector3(8 + cos(a) * 4.9, 0.15, 0.35 + sin(a) * 4.9), r.randf_range(0.5, 0.9), Color("9a9a92"))
	papan("Bukit Pandang", Vector3(-78, 22, -28), Color.WHITE, 56)
	balok(Vector3(-80, 17.5, -30), Vector3(0.25, 4, 0.25), Color("8a5a34"))
	balok(Vector3(-79, 19, -30), Vector3(1.8, 1, 0.1), Color("f2a33c"))
	for p in [Vector2(-42, -28), Vector2(-48, 4), Vector2(-40, 34), Vector2(-14, 42), Vector2(12, 48), Vector2(44, 30),
			Vector2(53, -10), Vector2(40, -34), Vector2(14, -38), Vector2(-16, -40), Vector2(-36, -46), Vector2(50, 48)]:
		pohon(Vector3(p.x, 0, p.y), r)
	# rumah warga di pinggir desa
	for d in [[-45, -21, "f7cfc0"], [-44, 29, "e4efc4"], [-20, 54, "f4d9a6"], [-6, -44, "cfe3f2"], [28, -44, "f4d9a6"], [48, 38, "e9d4f2"], [29, 52, "f7cfc0"]]:
		rumah_kecil(Vector3(d[0], 0, d[1]), Color(d[2]))
	# pegunungan jauh
	for i in 26:
		var sudut = i * TAU / 26
		var h = bola(Vector3(cos(sudut), 0, sin(sudut)) * 310, r.randf_range(55, 80), Color("5f9a63").lerp(Color("86b0b4"), r.randf()))
		h.scale.y = r.randf_range(0.5, 0.95)
	# Hanya pagar titian yang padat. Pemain bisa masuk dari kedua tepi.
	for t in TITIAN:
		var j = SUNGAI_ALUR[t[0]]
		var a = Vector2(j[0], j[1])
		var b = Vector2(j[2], j[3])
		titian(a.lerp(b,t[1]),(b-a).normalized().orthogonal())
	for d in [[82, 46, "f4d9a6"], [15, 100, "cfe3f2"], [82, -51, "f7cfc0"]]:
		rumah_kecil(Vector3(d[0], 0, d[1]), Color(d[2]))

	for x in [-194, 194]:
		tembok(Vector3(x, 10, 0), Vector3(1, 30, 390))
	for z in [-194, 194]:
		tembok(Vector3(0, 10, z), Vector3(390, 30, 1))

# jembatan penyeberangan: lantai papan, tiang, dan pegangan
func titian(pusat: Vector2, lintang: Vector2):
	var g = Node3D.new()
	g.position = Vector3(pusat.x, 0, pusat.y)
	tembok(g.position,Vector3(14.9,0.20,4.0)).rotation.y = -lintang.angle()
	g.rotation.y = -lintang.angle()   # sumbu x lokal = arah menyeberang
	add_child(g)
	for i in 23:
		balok(Vector3(-7.15 + i * 0.65, 0.04, 0), Vector3(0.58, 0.16, 4), Color("b7793f").darkened((i % 3) * 0.08), false, g)
	for z in [-2.1, 2.1]:
		for x in [-7.4, -3.7, 0, 3.7, 7.4]:
			balok(Vector3(x, 0.8, z), Vector3(0.35, 1.6, 0.35), Color("6e4426"), false, g)
		for y in [0.85, 1.45]:
			balok(Vector3(0, y, z), Vector3(14.8, 0.16, 0.16), Color("9a6537"), false, g)
		var pagar = tembok(Vector3.ZERO, Vector3(14.8, 3, 0.3))
		pagar.position = g.transform * Vector3(0, 1.5, z)
		pagar.rotation.y = g.rotation.y

# ---------- data misi ----------
func daftar(nama: String, titik: Array, tujuan = null) -> Array:
	var a = []
	for i in titik.size():
		var ke_mana = tujuan[i] if tujuan is Array else tujuan
		a.append(["%s %d" % [nama, i + 1] if titik.size() > 1 else nama, titik[i], ke_mana])
	return a

func susun(m: int) -> Array:
	var n = 3 + jenjang   # TK 3, SD bawah 4, SD atas 5 benda
	var v = func(x, z): return Vector3(x, 0, z)
	var lokasi_sayur = [v.call(104, 52), v.call(124, 68), v.call(144, 52), v.call(164, 68), v.call(124, 52)].slice(0, n)
	if m == 0:
		return [
			["Ambil sapu di sisi kanan Panggung Festival", "ambil", daftar("Sapu", [pendopo.position + Vector3(6.45,0.02,7.1)]), Color("d8a14a")],
			["Klik kiri untuk menyapu lantai Panggung Festival (tombol Sapu di layar sentuh)", "kerja", daftar("Sampah", pendopo.titik_sapu().slice(0,n)), Color("8a7a4a")],
			["Buka Lumbung Sawah, ambil pupuk dan gembor", "ambil", [["Pupuk", Lumbung.lokasi(0,-2.8,-1), null],["Gembor",Lumbung.lokasi(0,2.8,-1),null]], Color("4dc3ff")],
			["Bawa pupuk ke tiap petak sayur dan tekan E di dekat tanah", "takar", daftar("Pupuk tanah", lokasi_sayur), Color("4dc3ff")],
			["Tahan E untuk menyiram sayur sampai siap panen", "kerja", daftar("Tanaman", lokasi_sayur), Color("4fae4a")],
			["Masuk Lumbung Ternak dan pilah pakan di meja", "pilah", daftar("Meja pakan", [Lumbung.lokasi(2,0,-2)]), Color("ffc261")],
			["Ambil tiga karung di lumbung dan antar ke palung masing-masing", "bawa", [["Pakan Sapi", Lumbung.lokasi(2,-3,-1), pos_palung("Sapi")],
				["Pakan Kambing", Lumbung.lokasi(2,0,-1), pos_palung("Kambing")], ["Pakan Ayam", Lumbung.lokasi(2,3,-1), pos_palung("Ayam")]], Color("e3c15a")],
			["Peternakan: ambil palu di lumbung", "ambil", daftar("Palu", [Lumbung.lokasi(2,2.5,-2)]), Color("9aa0a8")],
			["Peternakan: tahan E, perbaiki pagar depan 3 kandang", "kerja", [["Pagar Sapi", pos_depan("Sapi"), null],
				["Pagar Kambing", pos_depan("Kambing"), null], ["Pagar Ayam", pos_depan("Ayam"), null]], Color("a8713f")],
			["Ambil keranjang di Lumbung Kebun", "ambil", daftar("Keranjang", [Lumbung.lokasi(1,0,-1)]), Color("cf8b43")],
			["Ke pohon jeruk dan tangkap buah yang jatuh", "panen", daftar("Panen jeruk", [v.call(67,147)]), Color("ffa03f")],
			["Tumpuk keranjang hasil panen, antar ke 2 rumah warga", "bawa", daftar("Buah", [v.call(67,147), v.call(65,146), v.call(69,146), v.call(63,146), v.call(71,146)].slice(0, n),
				[v.call(11, 38), v.call(33.5, 24), v.call(12, 38), v.call(34.5, 24), v.call(13, 38)].slice(0, n)), Color("ff9d1f")]]
	if m == 1:
		var pasang = []   # berdiri di bagian yang sudah jadi untuk memasang bagian berikutnya
		for i in 4:
			var z: float = Jembatan.BATAS[i] + 0.7
			pasang.append(Vector3(Jembatan.X, Jembatan.tinggi(z), z))
		var papan_lumbung = []
		for x in [-2.4, 2.4]:
			for z in [-2, 1]:
				papan_lumbung.append(Lumbung.lokasi(2, x, z))
		var tali_bukit = []
		for x in [-80, -77, -74].slice(0, 3 if jenjang == 2 else 2):
			tali_bukit.append(Vector3(x, tinggi(Vector2(x, -28)), -28))
		var s = [
			["Ambil 4 papan di Lumbung Ternak dan antar ke jembatan", "bawa", daftar("Papan", papan_lumbung, v.call(21, 9)), Color("b7793f")],
			["Ambil tali di puncak Bukit Pandang dan antar ke jembatan", "bawa", daftar("Tali", tali_bukit, v.call(26, 9)), Color("e3c58a")]]
		for i in 4:
			s.append(["Pemasang: tahan E, pasang papan %d dari 4" % (i + 1), "kerja", daftar("Pasang di sini", [pasang[i]]), Color("ffd23f")])
		s.append(["Kencangkan tali di ujung jembatan", "kerja", daftar("Simpul", [v.call(21, -6.5), v.call(26, -6.5)]), Color("e3c58a")])
		s.append(["Uji jembatan: jemput Nenek di seberang", "bawa", daftar("Nenek", [v.call(Jembatan.X, -9)], v.call(Jembatan.X, 9)), Color("9a6ae0")])
		return s
	var titik = [
		Lumbung.lokasi(0, -2.5, -1), Lumbung.lokasi(1, -2.5, -1),
		Lumbung.lokasi(0, 2.5, -1), Lumbung.lokasi(1, 2.5, -1),
		Lumbung.lokasi(0, 0, 1.5)
	].slice(0, n)
	var bahan = []
	for i in titik.size():
		bahan.append([pendopo.NAMA[i], titik[i], null])
	return [
		["Kumpulkan hiasan di Lumbung Sawah dan Lumbung Kebun", "ambil", bahan, Color("ff5d73")],
		["Ke panggung festival, tekan E untuk menghias", "hias", daftar("Hias panggung", [v.call(-20, 16)]), Color("ffe066")],
		["Stan makanan: ambil beras di Lumbung Sawah, telur di kandang ayam dan susu di kandang sapi", "bawa", [
			["Beras", Lumbung.lokasi(0,1,-1), v.call(-26, 19)],
			["Telur", pos_ambil("Ayam"), v.call(-24, 19)],
			["Susu", pos_ambil("Sapi"), v.call(-22, 19)]], Color("ffb13d")],
		["Atur kursi penonton", "bawa", daftar("Kursi", [v.call(-2, 14), v.call(-4, 25), v.call(2, 18)], TEMPAT_KURSI), Color("8a5a34")],
		["Ikuti irama di panggung", "ritme", daftar("Musik", [v.call(-20, 17)]), Color("9a6ae0")],
		["Undang warga di seluruh desa", "ambil", daftar("Warga", [v.call(130, 36), v.call(16, 140), v.call(-120, 6), v.call(-8, 22)]), Color("4dc3ff")]]

# ---------- alur ----------
func buat_langkah():
	for b in benda:
		b.node.queue_free()
	benda.clear()
	tertaruh.clear()
	var s = langkah[ke]
	for d in s[2]:
		if benda_tuntas.has(d[0]):
			continue
		var node = Node3D.new()
		node.position = d[1]
		add_child(node)
		var jenis_aset: String = "Pakan" if d[0]=="Pupuk" else d[0].get_slice(" ", 0)
		if ASET.has(jenis_aset):
			var a = load(ASET[jenis_aset][0]).instantiate()
			a.scale = Vector3.ONE * ASET[jenis_aset][1]
			node.add_child(a)
		if d[0] == "Keranjang":
			Kegiatan.anyam(self,node)
		elif s[1] == "panen":
			pass
		elif d[0] == "Meja pakan":
			balok(Vector3(0,0.87,0),Vector3(3,0.18,1.4),Color("925231"),false,node)
			for x in [-1,1]:
				balok(Vector3(x,0.4,0),Vector3(0.18,0.8,1.2),Color("70442c"),false,node)
			for i in 3:
				bola(Vector3(i-1,1.08,0),0.34,[Color("77ad43"),Color("468431"),Color("ffc137")][i],node)
		elif s[1] == "takar":
			pass
		elif d[0].begins_with("Warga") or d[0] == "Nenek":
			var orang = karakter(s[3])
			node.add_child(orang)
			if d[0] == "Nenek":
				preload("res://scripts/inti/model_warga.gd").pasang_aset(orang, "res://aset/karakter/Nenek_3D.glb", 1.4, false, true)
			else:
				preload("res://scripts/inti/model_warga.gd").pasang(orang, benda.size(), 1.2, false, true)
			if d[0] != "Nenek":
				pejalan.append({"node": orang, "pusat": Vector3.ZERO, "r": 2.5, "fase": randf() * TAU, "laju": 0.5})
		elif ASET.has(jenis_aset):
			pass
		elif d[0] in pendopo.NAMA:
			var id = pendopo.NAMA.find(d[0])
			var h = Node3D.new()
			node.add_child(h)
			h.position.y = 1.2
			pendopo.ornamen(h, id, pendopo.WARNA[id])
			create_tween().bind_node(h).set_loops().tween_property(h, "rotation:y", TAU, 5.0).from(0.0)
		elif jenis_aset == "Susu":
			Ternak.botol_susu(self, node)
		elif jenis_aset == "Kursi":
			pendopo.kursi(node)
		elif jenis_aset == "Pagar":
			var k: Dictionary = KANDANG[d[0].get_slice(" ", 1)]
			Ternak.pagar(self, node, k.lebar, k.depan)
		elif jenis_aset == "Tanaman":
			pass   # tanamannya sudah ada di petak sawah
		elif jenis_aset == "Sampah":
			tumpukan_sampah(node)
		elif s[1] == "bawa" or s[1] == "ambil":
			balok(Vector3(0, 0.6, 0), Vector3(0.9, 0.9, 0.9), s[3], false, node)
		else:
			bola(Vector3(0, 0.35, 0), 0.5, s[3], node)
		var l = Label3D.new()
		l.text = petak_di(d[1]).nama_sayur() if jenis_aset in ["Tanaman","Pupuk"] else d[0]
		l.font_size = 40
		l.outline_size = 14
		l.pixel_size = 0.012
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.position.y = 2.6
		node.add_child(l)
		cahaya(node, Color("ffe066"))
		var tanda: Node3D = null
		if d[2] != null:
			tanda = Node3D.new()
			tanda.position = d[2]
			tanda.visible = false
			add_child(tanda)
			cahaya(tanda, Color("5dff9a"))
		var tempat = null
		for gudang in lumbung:
			var lokal = gudang.to_local(node.position)
			if absf(lokal.x)<5.8 and absf(lokal.z)<4.3:
				tempat = gudang
				break
		benda.append({"node": node, "tujuan": tanda, "nama": d[0], "lumbung":tempat})
	simpan()

# kotoran berupa daun kering dan sampah kecil yang bisa disapu bersih
func tumpukan_sampah(induk: Node3D):
	var n = Node3D.new()
	n.name = "Tumpukan"
	induk.add_child(n)
	for i in 28:
		var a := randf() * TAU
		var j := sqrt(randf()) * 0.8
		var m = balok(Vector3(cos(a) * j, 0.035 + randf() * 0.08 * (1.0 - j), sin(a) * j), Vector3(0.28, 0.024, 0.18),
			[Color("824825"), Color("edbc45"), Color("68402b"), Color("72853e"), Color("fff5db")][i % 5], false, n)
		m.rotation = Vector3(randf_range(-0.09,0.09), randf() * TAU, randf_range(-0.09,0.09))
	var debu = CPUParticles3D.new()
	debu.name = "Debu"
	debu.emitting = false
	debu.amount = 24
	debu.lifetime = 0.6
	debu.mesh = SphereMesh.new()
	debu.mesh.radius = 0.09
	debu.mesh.height = 0.18
	debu.mesh.material = StandardMaterial3D.new()
	debu.mesh.material.albedo_color = Color("d9c7a0")
	debu.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	debu.emission_sphere_radius = 0.5
	debu.direction = Vector3.UP
	debu.spread = 70
	debu.initial_velocity_min = 0.8
	debu.initial_velocity_max = 2.2
	induk.add_child(debu)

# petak sayur yang berada di titik misi
func petak_di(pos: Vector3) -> Node3D:
	for petak in petak_sayur:
		if petak.position.distance_to(pos) < 1.0:
			return petak
	return null

func cahaya(induk: Node3D, warna: Color):
	var m = balok(Vector3(0, 4.5, 0), Vector3(0.25, 3, 0.25), warna, false, induk)
	m.name = "Cahaya"
	m.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override.albedo_color.a = 0.6

func area_npc() -> int:
	if duduk:
		return 0
	if pemain.position.distance_to(lurah.position) < 3.5 and not aktif and misi_ke < 3:
		return 1
	return 0 if dekat.is_empty() and pintu_dekat==null else 1

func buka_misi():
	if terkunci or duduk:
		return
	if pintu_dekat and dekat.is_empty():
		pintu_dekat.ubah()
		return
	if not aktif and pemain.position.distance_to(lurah.position) < 3.5:
		if misi_ke < 3:
			buka_panel("Misi %d: %s\n%s" % [misi_ke + 7, NAMA[misi_ke], CERITA[misi_ke]])
			tombol(panel, "Ayo bantu!", mulai)
			tombol(panel, "Nanti dulu", tutup_panel)
	elif aktif and not dekat.is_empty() and langkah[ke][1] != "kerja":
		pakai(dekat)

func mulai():
	tutup_panel()
	aktif = true
	ke = 0
	langkah = susun(misi_ke)
	benda_tuntas.clear()
	simpan_misi(ke)
	papan_terpasang = 0
	bawa.clear()
	if misi_ke == 1:   # cutscene jembatan roboh dulu
		terkunci = true
		var adegan := AdeganRoboh.new(self)
		add_child(adegan)
		await adegan.selesai
		terkunci = false
	buat_langkah()

func pakai(b: Dictionary):
	var jenis = langkah[ke][1]
	var alat = jenis == "ambil" and b.lumbung != null and b.nama in ["Pupuk","Gembor","Palu","Keranjang"]
	if alat or jenis in ["takar","pilah","panen"]:
		terkunci=true
		ui.hide()
		var layar=CanvasLayer.new()
		layar.layer=25
		add_child(layar)
		var mini_game
		if jenis == "takar":
			mini_game = preload("res://scripts/kindness/pupuk.gd").new()
			layar.add_child(mini_game)
			b.node.hide()
			mini_game.mulai(self, petak_di(b.node.position), langkah[ke][2].size()-benda.size())
		else:
			mini_game = Kegiatan.new()
			layar.add_child(mini_game)
			for item in benda:
				item.node.hide()
			mini_game.mulai(self,b,jenis)
		var ok = await mini_game.selesai
		for item in benda:
			item.node.show()
		layar.queue_free()
		ui.show()
		terkunci=false
		if ok:
			if alat:
				pungut(b)
			else:
				selesai_benda(b)
				if jenis == "panen":
					angkat_barang(benda[0])
	elif jenis == "hias":
		pendopo.mulai(b)
	elif jenis == "ritme":
		mulai_ritme()
	elif jenis == "bawa":
		if bawa.has(b):
			antar(b)
		else:
			angkat_barang(b)
	elif b.nama.begins_with("Warga"):
		ajak(b)
	else:
		pungut(b)

func hadap(pos: Vector3):
	var d := pos - pemain.position
	badan.rotation.y = atan2(-d.x, -d.z)

# membungkuk, lalu barang melayang naik ke atas tumpukan
func angkat_barang(b: Dictionary):
	terkunci = true
	hadap(b.node.position)
	if b.nama == "Nenek":
		var model_nenek = b.node.find_child("ModelNPC", true, false)
		if model_nenek:
			preload("res://scripts/inti/model_warga.gd").atur_animasi(model_nenek, true)
	b.asal = b.node.position
	b.naik = 0.0
	bawa.append(b)
	for c in b.node.get_children():
		if c is Label3D or c.name == "Cahaya":
			c.hide()
	b.tujuan.show()
	bunyi([523 + 60 * bawa.size()])
	var tw := create_tween()
	tw.tween_property(badan, "bungkuk", 1.0, 0.18)
	tw.tween_method(func(v: float): b.naik = v, 0.0, 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(badan, "bungkuk", 0.0, 0.3)
	tw.tween_callback(func(): terkunci = false)

func posisi_tumpukan() -> void:
	var tinggi := 0.0
	var depan := Vector3(0, 0, -0.68).rotated(Vector3.UP, badan.rotation.y)
	var laju := Vector2(pemain.velocity.x, pemain.velocity.z).length() / 10.0
	for i in bawa.size():
		var b: Dictionary = bawa[i]
		var jenis: String = b.nama.get_slice(" ", 0)
		# karung pakan dipeluk di depan, barang lain dijunjung di atas kepala
		var dasar: Vector3 = depan + Vector3(0, 0.35, 0) if jenis in ["Pakan","Buah"] else Vector3(0, 2.1, 0)
		var goyang := Vector3(sin(badan.t * 7.0 + i * 0.8), 0, cos(badan.t * 5.0 + i * 0.8)) * 0.03 * i * laju
		if jenis == "Nenek":
			var belakang := Vector3(0, 0, 1.3).rotated(Vector3.UP, badan.rotation.y)
			var jalan: Vector3 = pemain.position + belakang + Vector3(0, absf(sin(badan.t * 8.0)) * 0.12 * laju, 0)
			b.node.position = b.node.position.lerp(jalan, 0.15)
			continue
		var tuju: Vector3 = pemain.position + dasar + Vector3(0, tinggi, 0) + goyang
		b.node.position = b.asal.lerp(tuju, b.naik) + Vector3(0, sin(b.naik * PI), 0)
		tinggi += TUMPUK.get(jenis, 0.95)

# semua barang yang tujuannya di sini diturunkan sekaligus
func antar(b: Dictionary):
	var turun: Array = bawa.filter(func(x): return x.tujuan.position.distance_to(b.tujuan.position) < 3.0)
	terkunci = true
	hadap(b.tujuan.position)
	for x in turun:
		bawa.erase(x)
	create_tween().tween_property(badan, "bungkuk", 0.8, 0.3)
	var sisa := [turun.size()]
	for i in turun.size():
		var x: Dictionary = turun[turun.size() - 1 - i]   # yang paling atas dulu
		if x.nama.begins_with("Pakan"):
			tuang_pakan(x, i * 0.2, sisa)
			continue
		var kunci := str(x.tujuan.position)
		var ke_n: int = tertaruh.get(kunci, 0)
		tertaruh[kunci] = ke_n + 1
		var akhir: Vector3 = x.tujuan.position + Vector3(0, ke_n * TUMPUK.get(x.nama.get_slice(" ", 0), 0.0), 0)
		if misi_ke == 2 and ke == 2:
			akhir.y = 1.08
		var awal: Vector3 = x.node.position
		var tw := create_tween()
		tw.tween_interval(i * 0.2)
		tw.tween_method(func(v: float): x.node.position = awal.lerp(akhir, v) + Vector3(0, sin(v * PI) * 1.2, 0), 0.0, 1.0, 0.45)
		tw.tween_callback(func(): beres_antar(x, sisa))

func beres_antar(b: Dictionary, sisa: Array):
	selesai_benda(b)
	sisa[0] -= 1
	if sisa[0] == 0:
		badan.bungkuk = 0.0
		if aktif:
			terkunci = false

func tuang_pakan(b: Dictionary, tunda: float, sisa: Array):
	var jenis: String = b.nama.get_slice(" ", 1)
	var tempat := pos_palung(jenis)
	var karung: Node3D = b.node
	var isi: Node3D = palung[jenis].get_node("Isi")
	var panjang: float = KANDANG[jenis].palung
	var tw := create_tween()
	tw.tween_interval(tunda)
	tw.tween_property(karung, "position", tempat + Vector3(0, 1.3, 0.15), 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(karung, "rotation:x", -2.1, 0.35)   # karung dibalik
	tw.tween_callback(func():
		for i in 9:
			Ternak.serpihan(self, tempat + Vector3((i - 4) * panjang / 10.0, 1.0, 0), Color("e3c15a"), 14, Vector3.DOWN)
		isi.scale = Vector3(1, 0.05, 1)
		isi.visible = true
		bunyi([330, 290, 330]))
	tw.tween_property(isi, "scale", Vector3.ONE, 0.8)
	tw.tween_callback(func():
		b.tujuan.queue_free()
		b.tujuan = null
		karung.hide()
		hewan_makan(jenis)
		beres_antar(b, sisa))

# semua hewan satu kandang berjalan ke palung, berbaris, lalu makan
func hewan_makan(jenis: String):
	var k: Dictionary = KANDANG[jenis]
	var kawanan := get_tree().get_nodes_in_group(jenis.to_lower())
	kawanan.sort_custom(func(a, c): return a.position.x < c.position.x)
	pejalan = pejalan.filter(func(x): return not kawanan.has(x.node))
	var lebar: float = k.palung / kawanan.size()
	for i in kawanan.size():
		var s: Node3D = kawanan[i]
		var tuju: Vector3 = pos_palung(jenis) + Vector3((i - (kawanan.size() - 1) / 2.0) * lebar, 0, -k.depan * k.jarak)
		var d := tuju - s.position
		var arah := atan2(-d.x, -d.z)
		var hadap_palung := PI if k.depan > 0 else 0.0
		s.rotation.y = arah
		var tw := s.create_tween()
		tw.tween_method(func(v: float): s.position = s.position.lerp(tuju, v) + Vector3(0, absf(sin(v * 25.0)) * 0.02, 0), 0.0, 1.0, 2.5)
		tw.tween_property(s, "rotation:y", arah + wrapf(hadap_palung - arah, -PI, PI), 0.3)
		tw.tween_callback(func():
			var makan := s.create_tween().set_loops()
			makan.tween_property(s, "rotation:x", -0.2, 0.4 + (i % 3) * 0.12)
			makan.tween_property(s, "rotation:x", 0.0, 0.35))

# ambil alat: membungkuk, alat melompat ke tangan
func pungut(b: Dictionary):
	terkunci = true
	hadap(b.node.position)
	var tw := create_tween()
	tw.tween_property(badan, "bungkuk", 1.0, 0.25)
	tw.tween_property(b.node, "position", pemain.position + Vector3(0, 1.0, 0), 0.3)
	tw.parallel().tween_property(b.node, "scale", Vector3.ONE * 0.3, 0.3)
	tw.parallel().tween_property(badan, "bungkuk", 0.0, 0.3)
	tw.tween_callback(func():
		terkunci = false
		selesai_benda(b))

# mengajak warga: keduanya melompat gembira
func ajak(b: Dictionary):
	terkunci = true
	hadap(b.node.position)
	pejalan = pejalan.filter(func(x): return x.node.get_parent() != b.node)
	badan.lompat_senang()
	var tw := create_tween()
	for i in 2:
		tw.tween_property(b.node, "position:y", 0.7, 0.2).set_ease(Tween.EASE_OUT)
		tw.tween_property(b.node, "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		terkunci = false
		selesai_benda(b))

func selesai_benda(b: Dictionary):
	if b.tujuan:   # tinggalkan benda di tempatnya, seperti dekorasi terpasang
		var hasil = b.node.duplicate()
		add_child(hasil)
		if b.nama.begins_with("Kursi"):
			Duduk.tandai(hasil,Vector3(0,0.27,-0.1),PI)
		b.tujuan.queue_free()
	if b.nama.begins_with("Tanaman"):
		var petak = petak_di(b.node.position)
		petak.atur(1.0)
		Ternak.serpihan(self, b.node.position + Vector3.UP, petak.warna_panen(), 40)
	if b.nama.begins_with("Pagar"):     # pagar yang sudah utuh tetap berdiri
		pulihkan_pagar(b.nama.get_slice(" ", 1), b.node.position)
	if b.nama == "Pasang di sini":
		jembatan.pasang(papan_terpasang)
		papan_terpasang += 1
	dekat = {}
	benda.erase(b)
	benda_tuntas.append(b.nama)
	b.node.queue_free()
	bunyi([659, 880])
	if not benda.is_empty():
		simpan()
	if benda.is_empty():
		badan.lompat_senang()
		if langkah[ke][2][0][0].begins_with("Tanaman"):   # petak lain ikut tumbuh
			for i in petak_sayur.size():
				var petak: Node3D = petak_sayur[i]
				if petak.tumbuh < 1.0:
					var tw := create_tween()
					tw.tween_interval(i * 0.15)
					tw.tween_method(petak.atur, 0.0, 1.0, 1.5)
		ke += 1
		benda_tuntas.clear()
		if ke < langkah.size():
			simpan_misi(ke)
			buat_langkah()
		else:
			tamat()
	else:
		simpan_misi(ke)

func pulihkan_pagar(jenis: String, posisi: Vector3):
	var utuh := Ternak.pagar(self, self, KANDANG[jenis].lebar, KANDANG[jenis].depan)
	utuh.position = posisi
	Ternak.susun_pagar(utuh, 1.0)
	tutup_kandang(jenis)

func tamat():
	if not aktif or misi_ke >= 3:
		return
	if misi_ke == 2 and not pesta_akhir_dimulai:
		pesta_akhir_dimulai = true
		terkunci = true
		simpan_misi(ke)
		var pesta = preload("res://scripts/kindness/pesta_akhir.gd").new(self)
		pesta.selesai.connect(func(): tamat(), CONNECT_ONE_SHOT)
		add_child(pesta)
		return
	aktif = false
	misi_ke += 1
	simpan()
	lurah.position = POS_LURAH[misi_ke]
	xp += 100
	koin += 50
	bintang += 1
	confetti(pemain.position)
	badan.lompat_senang()
	var lompat := create_tween()
	for i in 3:
		lompat.tween_property(lurah, "position:y", 0.6, 0.2)
		lompat.tween_property(lurah, "position:y", 0.0, 0.2)
	bunyi([523, 659, 784, 1047])
	var teks = ["Lingkungan desa jadi terawat. Kamu peduli dan bertanggung jawab!",
		"Jembatan kokoh lagi. Kerja sama membuat yang berat jadi ringan!",
		"Festival dimulai! Kamu mendapat badge FRIENDSHIP HELPER."][misi_ke - 1]
	if misi_ke == 3:
		selesai[2] = true
		buka_portal()
		confetti(PINTU)
		teks += "\nPortal ke Lobby sudah terbuka!"
		for i in 10:
			confetti(Vector3(-27 + i * 1.5, 0, 17))
	simpan_progres()
	simpan_misi(-1)
	buka_panel("Misi selesai!\n%s\n+100 XP   +50 Koin   +1 Bintang" % teks)
	if misi_ke < 3:
		tombol(panel, "Mulai misi %d - %s" % [7+misi_ke,NAMA[misi_ke]], mulai)
		tombol(panel, "Jelajahi desa dulu", tutup_panel)
	else:
		tombol(panel, "Lihat desa", tutup_panel)

func mulai_ritme():
	if irama != null:
		return
	terkunci = true
	ui.hide()
	irama = preload("res://scripts/kindness/konser.gd").new()
	var layar = CanvasLayer.new()
	add_child(layar)
	layar.add_child(irama)
	irama.mulai(self)
	irama.tuntas.connect(func():
		irama = null
		layar.queue_free()
		ui.show()
		terkunci = false
		selesai_benda(benda[0]), CONNECT_ONE_SHOT)

# jarak pemain ke target; pagar, petak sayur, dan palung dihitung dari tepinya
func jarak_ke(pos: Vector3, nama: String) -> float:
	var setengah := Vector2.ZERO
	var kata := nama.get_slice(" ", 0)
	if kata in ["Tanaman","Pupuk"]:
		setengah = Vector2(8.5, 6.5)
	elif kata == "Pagar":
		setengah = Vector2(KANDANG[nama.get_slice(" ", 1)].lebar / 2, 0)
	elif kata == "Pakan" and pos.is_equal_approx(pos_palung(nama.get_slice(" ", 1))):
		setengah = Vector2(KANDANG[nama.get_slice(" ", 1)].palung / 2, 0)
	var d := Vector2(pemain.position.x - pos.x, pemain.position.z - pos.z).abs() - setengah
	return Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length()

var tepi_aman := MUNCUL
var lama_hanyut := 0.0
var ciprat := 0.0
var pesan_tepi := 0.0

func di_jembatan(p: Vector2) -> bool:
	if absf(p.x-Jembatan.X) <= 1.65 and absf(p.y) < 7.6:
		return true
	for t in TITIAN:
		var j = SUNGAI_ALUR[t[0]]
		var a = Vector2(j[0],j[1])
		var b = Vector2(j[2],j[3])
		var offset = p-a.lerp(b,t[1])
		var arah = (b-a).normalized()
		if absf(offset.dot(arah)) <= 2.1 and absf(offset.dot(arah.orthogonal())) <= 7.5:
			return true
	return false

func gerak_medan(arah: Vector3, delta: float) -> Vector3:
	if terkunci or duduk:
		return Vector3.ZERO
	pesan_tepi = maxf(0.0,pesan_tepi-delta)
	var p = Vector2(pemain.position.x,pemain.position.z)
	var jarak = INF
	var alir = Vector2.ZERO
	# Sama dengan shader air, termasuk percabangan dan bagian di bawah model jembatan.
	for i in SUNGAI_ALUR.size():
		var j = SUNGAI_ALUR[i]
		var a = Vector2(8,0.35) if i == 0 else Vector2(j[0],j[1])
		var b = Vector2(j[2],j[3])
		var d = p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
		jarak = minf(jarak,d)
		if d < 10.0:
			var bobot = 1.0-smoothstep(0.0,10.0,d)
			alir += a.direction_to(b)*bobot*(-1.0 if i == 0 or i >= 7 else 1.0)
	var aman = di_jembatan(p)
	if jarak > 6.1 and pemain.is_on_floor() and not aman:
		tepi_aman = pemain.position
	var masuk = jarak < 5.25 and pemain.position.y < -0.075 and not aman
	badan.di_air = masuk
	if not masuk:
		badan.position.y = move_toward(badan.position.y,0.0,delta*5.0)
		lama_hanyut = 0.0
		ciprat = 0.0
		return super.gerak_medan(arah,delta)
	lama_hanyut += delta
	if lama_hanyut >= 6.0:
		pemain.position = tepi_aman + Vector3.UP*0.15
		pemain.velocity = Vector3.ZERO
		pemain.reset_physics_interpolation()
		badan.position.y = 0.0
		badan.di_air = false
		pesan_tepi = 2.5
		lama_hanyut = 0.0
		return Vector3.ZERO
	var dalam = 1.0-smoothstep(2.3,5.25,jarak)
	var arus = Vector3(alir.x,0,alir.y).normalized()
	var tinggi_air = 0.055*dalam*sin(lama_hanyut*5)
	badan.position.y = move_toward(badan.position.y,tinggi_air,delta*4.0)
	ciprat -= delta
	if ciprat <= 0.0:
		Ternak.serpihan(self,Vector3(p.x,0.04,p.y),Color("bceefa"),18 if lama_hanyut < 0.1 else 5,Vector3.UP+arus*0.6)
		ciprat = 0.36
	return arus*lerpf(1.6,5.8,dalam)+arah*lerpf(5.0,2.8,dalam)

func _physics_process(delta):
	super._physics_process(delta)
	if is_instance_valid(lurah):
		preload("res://scripts/inti/model_warga.gd").hadap_pemain(lurah, pemain, delta)
	for objek in benda:
		if objek.nama == "Nenek" and not bawa.has(objek):
			preload("res://scripts/inti/model_warga.gd").hadap_pemain(objek.node, pemain, delta)
	if pesta_akhir_dimulai and misi_ke == 2:
		return
	waktu_jalan += delta
	pejalan = pejalan.filter(func(x): return is_instance_valid(x.node))
	for x in pejalan:
		var a: float = waktu_jalan * x.laju + x.fase
		x.node.position = x.pusat + Vector3(cos(a), 0, sin(a)) * x.r
		x.node.rotation.y = PI - a
	dekat = {}
	pintu_dekat = null
	if not terkunci and not duduk and not badan.di_air:
		for gudang in lumbung:
			if gudang.dekat_pintu():
				pintu_dekat = gudang
				break
		# barang yang belum diambil didahulukan, baru titik antar
		var terdekat := INF
		for b in benda:
			if b.lumbung and not b.lumbung.dalam:
				continue
			var jangkauan = 1.65 if b.nama.begins_with("Sampah") else 2.2
			var jarak_benda = jarak_ke(b.node.position,b.nama)
			if not bawa.has(b) and jarak_benda < minf(jangkauan,terdekat):
				dekat = b
				terdekat = jarak_benda
		if dekat.is_empty():
			for b in bawa:
				if jarak_ke(b.tujuan.position, b.nama) < 2.2:
					dekat = b
					break
	posisi_tumpukan()
	var kerja = not dekat.is_empty() and langkah[ke][1] == "kerja" and not terkunci
	var dekat_sapu = sampah_dekat()
	if dekat_sapu:
		if sasaran_sapu != dekat.node:
			sasaran_sapu = dekat.node
			proses = 0.0
	else:
		sasaran_sapu = null
		klik_sapu = 0.0
	var sapu_dipegang = sedang_memegang_sapu()
	tombol_sapu.visible = sapu_dipegang and DisplayServer.is_touchscreen_available()
	perbarui_interaksi(area_npc() > 0 and not terkunci and not duduk)
	var klik_dunia = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and get_viewport().gui_get_hovered_control() == null
	var sapu_ditekan = sapu_dipegang and (klik_dunia or tombol_sapu.button_pressed)
	waktu_sapuan = maxf(0.0, waktu_sapuan - delta)
	var aksi_kerja = (sapu_ditekan or klik_sapu > 0.0) if dekat_sapu else (Input.is_physical_key_pressed(KEY_E) or tombol_bicara.button_pressed)
	if kerja and aksi_kerja:
		proses += delta
		var sampah = dekat.node.get_node_or_null("Tumpukan")
		if sampah:   # disapu sedikit demi sedikit (2,5 detik)
			proses -= delta * 0.6
			proses += klik_sapu
			klik_sapu = 0.0
			var rapat = 1.0 - 0.85 * clampf(proses, 0.0, 1.0)
			sampah.scale = Vector3(rapat,1.0,rapat)
			sampah.position.x = sin(badan.t*9.0)*0.13*rapat
			sampah.get_node("../Debu").emitting = true
			var d: Vector3 = dekat.node.position - pemain.position
			badan.rotation.y = lerp_angle(badan.rotation.y, atan2(-d.x, -d.z), 12 * delta)
			badan.menyapu = true
		elif dekat.nama.begins_with("Tanaman"):   # tumbuh selama disiram (2,5 detik)
			proses -= delta * 0.6
			var petak := petak_di(dekat.node.position)
			petak.atur(clampf(proses, 0.0, 1.0), pemain.position - petak.position)
			badan.menyiram = true
		elif dekat.node.has_node("PagarKayu") or dekat.nama == "Pasang di sini":
			proses -= delta * 0.6
			var depan_pagar: Vector3 = dekat.node.position
			if dekat.node.has_node("PagarKayu"):   # menghadap lurus ke pagar
				depan_pagar = Vector3(pemain.position.x, 0, dekat.node.position.z)
			var d: Vector3 = depan_pagar - pemain.position
			badan.rotation.y = lerp_angle(badan.rotation.y, atan2(-d.x, -d.z), 12 * delta)
			var lama := pukulan
			pukulan += delta * 2.2
			if int(pukulan) > int(lama):   # palu mengenai kayu
				bunyi([150, 110])
				Ternak.serpihan(self, pemain.position + Vector3(0, 0.8, -0.9).rotated(Vector3.UP, badan.rotation.y), Color("c08a4e"))
			if dekat.node.has_node("PagarKayu"):
				Ternak.susun_pagar(dekat.node.get_node("PagarKayu"), clampf(proses, 0.0, 1.0))
		else:   # mengikat simpul: tangan bergerak, tali berputar
			dekat.node.rotation.y += delta * 8
			hadap(dekat.node.position)
			badan.menyapu = false
		if proses >= 1.0:
			proses = 0.0
			selesai_benda(dekat)
	else:
		if not dekat_sapu:
			proses = 0.0
	var disapu: bool = sapu_dipegang and (sapu_ditekan or waktu_sapuan > 0.0)
	badan.menyapu = disapu
	if not disapu:
		for x in benda:
			if x.node.has_node("Tumpukan"):
				x.node.get_node("Tumpukan").position = Vector3.ZERO
				var s = 1.0 - 0.85 * clampf(proses, 0.0, 1.0) if dekat_sapu and x.node == sasaran_sapu else 1.0
				x.node.get_node("Tumpukan").scale = Vector3(s, 1.0, s)
				x.node.get_node("Debu").emitting = false
	# sapu dipegang sejak diambil sampai semua sampah bersih
	badan.pegang = aktif and misi_ke == 0 and ke == 1
	genggam.visible = badan.pegang
	karung_pupuk.visible = aktif and misi_ke == 0 and (langkah[ke][1] == "takar" or (ke == 2 and benda.size() == 1 and benda[0].nama == "Gembor"))
	keranjang_tangan.visible = aktif and langkah[ke][1] == "panen"
	badan.pegang = badan.pegang or karung_pupuk.visible or keranjang_tangan.visible
	if disapu:
		genggam.position = Vector3(0, 0.9, -0.55)
		genggam.rotation = Vector3(0.6, sin(badan.t * 9.0) * 0.6, 0)
	else:
		genggam.position = Vector3(0.3, 0.9, -0.55)
		genggam.rotation = Vector3(0.35, 0, -0.1)
	var disiram: bool = badan.menyiram and kerja and aksi_kerja
	badan.menyiram = disiram
	air.emitting = disiram
	if not disiram:
		for x in benda:
			if x.nama.begins_with("Tanaman"):
				petak_di(x.node.position).atur(0.0)
	# gembor dipegang dari diambil sampai semua tanaman tersiram
	var bawa_gembor: bool = aktif and misi_ke == 0 and not benda.is_empty() and benda[0].nama.begins_with("Tanaman")
	badan.pegang = badan.pegang or bawa_gembor
	siram.visible = bawa_gembor or (aktif and ke == 2 and misi_ke == 0 and benda.size()==1 and benda[0].nama=="Pupuk")
	badan.pegang = badan.pegang or siram.visible
	siram.position = Vector3(0.0 if disiram else 0.25, 0.92, -0.55)
	siram.rotation.x = lerp_angle(siram.rotation.x, -0.55 if disiram else 0.0, 8 * delta)
	# palu dipegang dari diambil sampai semua pagar utuh
	var bawa_palu: bool = aktif and misi_ke == 0 and not benda.is_empty() and benda[0].nama.begins_with("Pagar")
	var pasang: bool = aktif and misi_ke == 1 and langkah[ke][1] == "kerja" and not benda.is_empty() and benda[0].nama == "Pasang di sini"
	bawa_palu = bawa_palu or pasang
	var memukul: bool = bawa_palu and kerja and aksi_kerja
	var f := fposmod(pukulan, 1.0)
	var naik := smoothstep(0.0, 0.7, f) if f < 0.7 else 1.0 - (f - 0.7) / 0.3
	badan.pegang = badan.pegang or bawa_palu
	badan.angkat = lerpf(-0.35, 0.7, naik) if memukul else 0.0
	palu_tangan.visible = bawa_palu
	palu_tangan.position = Vector3(0.42, 0.9 + (badan.angkat * 0.35 if memukul else 0.0), -0.55)
	palu_tangan.rotation.x = lerpf(-1.7, 0.1, naik) if memukul else -0.4
	if not memukul:
		pukulan = 0.0
		for x in benda:
			if x.node.has_node("PagarKayu"):
				Ternak.susun_pagar(x.node.get_node("PagarKayu"), 0.0)
	var mengikat: bool = kerja and not dekat.is_empty() and dekat.nama.begins_with("Simpul") and aksi_kerja
	if mengikat:
		badan.angkat = sin(badan.t * 10.0) * 0.45
	badan.pegang = badan.pegang or mengikat or bawa.any(func(x): return x.nama != "Nenek")
	bilah.visible = aktif
	bilah.max_value = maxi(langkah.size(), 1)
	bilah.value = ke + proses
	info.text = "%s    XP %d    Koin %d    Bintang %d" % [JENJANG[jenjang], xp, koin, bintang]
	petunjuk.text = "E atau Spasi untuk berdiri" if duduk else "" if terkunci or tombol_bicara.visible else ("Tekan Sapu untuk menyapu" if DisplayServer.is_touchscreen_available() else "Klik kiri untuk menyapu; arahkan ke area kotor") if sapu_dipegang else "WASD gerak, Shift sprint, scroll zoom, ikuti panah quest"
	if aktif:
		var jarak := INF
		for x in benda:
			var tj: Vector3 = x.tujuan.position if bawa.has(x) else x.node.position
			jarak = minf(jarak, jarak_ke(tj, x.nama))
		var sisa := "Sisa: %d" % benda.size()
		if not bawa.is_empty():
			sisa += "  |  Ditumpuk: %d" % bawa.size()
		kartu.text = "Misi %d: %s\n%s\n%s  |  Terdekat: %d m" % [misi_ke + 7, NAMA[misi_ke], langkah[ke][0], sisa, jarak if jarak < INF else 0]
	elif misi_ke < 3:
		kartu.text = "Misi %d: %s\nTemui Pak Lurah di %s (%d m)." % [misi_ke + 7, NAMA[misi_ke], TEMPAT_LURAH[misi_ke], pemain.position.distance_to(lurah.position)]
	else:
		kartu.text = "Badge Friendship Helper\nPortal Lobby terbuka - %d m" % pemain.position.distance_to(PINTU)
	if badan.di_air and not terkunci:
		petunjuk.text = "Kamu terbawa arus! Bergerak ke samping menuju tepi sungai."
	elif pesan_tepi > 0 and not terkunci:
		petunjuk.text = "Kamu sudah kembali ke tepi sungai."
