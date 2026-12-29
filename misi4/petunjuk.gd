extends Node
# Petunjuk Misi 4: daftar tugas, panah arah, penanda di atas sasaran, dan bantuan (H).

const Progres = preload("res://misi4/progres.gd")
const MEJA = [Vector3(-19.5, 0, 11.25), Vector3(-13.5, 0, 11.25), Vector3(-13.5, 0, 7.5), Vector3(19.5, 0, 11.25), Vector3(0, 0, -8.4)]
const HALAMAN = [Vector3(-19.5, 0, 14), Vector3(-23, 0, 13.6), Vector3(-22.4, 0, 9), Vector3(19.5, 0, 14.4), Vector3(0, 0, -11.8)]
const LUMO = Vector3.ZERO
const RESTORASI = Vector3(-16.5, 0, -11.2)
const BANTUAN = [
	"Meja puzzle hewan ada di Reading Room (barat). Perhatikan telinga dan surainya.",
	"Cari buku dengan huruf hilang di Reading Room. Ucapkan katanya pelan-pelan.",
	"Susun kartu di Reading Room. Pikirkan tanaman tumbuh: dari benih sampai berbunga.",
	"Pergi ke Science Room (timur). Pikirkan benda yang dipakai membuat perahu.",
	"Baca dulu Buku Tua di Archive Room, lalu atur kunci simbolnya."]

var dunia
var panah: Label3D
var tombol: Button
var sasaran := LUMO
var bantuan := ""
var lingkaran: MeshInstance3D
var tugas_lama := ""
var tunda := 0.0     # jeda sebelum mengumumkan tugas baru
var tekan := 0       # H pertama: petunjuk, H kedua: lokasi

func _ready():
	dunia = get_parent()
	panah = Label3D.new()
	panah.text = "▼"
	panah.font_size = 140
	panah.outline_size = 24
	panah.pixel_size = 0.008
	panah.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	panah.no_depth_test = true  # tetap terlihat di balik sekat
	panah.modulate = Color("ffd23f")
	panah.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(panah)
	lingkaran = MeshInstance3D.new()
	lingkaran.mesh = TorusMesh.new()
	lingkaran.mesh.outer_radius = 1.3
	lingkaran.mesh.inner_radius = 1.0
	var bahan := StandardMaterial3D.new()
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bahan.albedo_color = Color("ffd23f")
	lingkaran.material_override = bahan
	lingkaran.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(lingkaran)
	tombol = dunia.tombol(dunia.petunjuk.get_parent(), "Butuh bantuan? (H)", bantu)

# tugas sekarang: [kalimat, posisi, bantuan]
func langkah() -> Array:
	var d: Dictionary = Progres.d
	if not d.mulai:
		return ["Temui Professor Lumo di Grand Hall.", LUMO, "Professor Lumo ada di tengah aula. Dekati, lalu tekan E."]
	if d.selesai:
		return ["Misi selesai! Keluar lewat pintu selatan.", Vector3(0, 0, 15.6), "Pintu keluar ada di selatan aula."]
	if d.buku:
		return ["Kembali ke Professor Lumo.", LUMO, "Lumo menunggu di tengah aula."]
	if d.halaman.size() == 5:
		return ["Pasang halaman di meja restorasi.", RESTORASI, "Restoration Room ada di barat laut."]
	for i in 5:
		if i in d.puzzle and not i in d.halaman:
			return ["Ambil halaman yang sudah terbuka.", HALAMAN[i], "Dekati halaman di bawah panah, lalu tekan E."]
	for i in 5:
		if not i in d.puzzle:
			return ["Selesaikan teka-teki: %s." % dunia.NAMA_PUZZLE[i], MEJA[i], BANTUAN[i]]
	return ["Temui Professor Lumo.", LUMO, ""]

func _process(delta):
	var m := langkah()
	sasaran = m[1]
	bantuan = m[2]
	var d: Dictionary = Progres.d
	var v: Vector3 = (sasaran - dunia.pemain.position).rotated(Vector3.UP, -dunia.pivot.rotation.y)
	var arah: String = ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"][posmod(roundi(atan2(v.x, -v.z) / (PI / 4)), 8)]
	var jarak := Vector2(v.x, v.z).length()
	var teks := "THE LOST LIBRARY  (halaman %d/5)\n" % d.halaman.size()
	for i in 5:
		var tanda := "[✓]" if i in d.halaman else ("[!]" if i in d.puzzle else "[  ]")
		teks += "%s %s - %s\n" % [tanda, dunia.NAMA_PUZZLE[i], dunia.RUANG_PUZZLE[i]]
	teks += "\nSEKARANG: %s\n" % m[0]
	teks += "Sudah sampai! Tekan E." if jarak < 2.5 else "Ikuti panah %s  %d m" % [arah, jarak]
	if m[0] != tugas_lama:
		tugas_lama = m[0]
		tekan = 0
		tunda = 4.5  # beri waktu pesan hadiah tampil dulu
	if tunda > 0.0 and not dunia.terkunci:
		tunda -= delta
		if tunda <= 0.0:
			dunia.pesan("Tugas berikutnya: %s\nBingung? Tekan H." % m[0])
			dunia.kabar_sisa = 5.0
	dunia.lacak.text = teks
	panah.position = sasaran + Vector3(0, 3.4 + sin(Time.get_ticks_msec() * 0.005) * 0.25, 0)
	panah.visible = false
	lingkaran.position = sasaran + Vector3(0, 0.15, 0)
	lingkaran.scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() * 0.004) * 0.15)
	lingkaran.visible = false
	tombol.visible = not dunia.terkunci and not d.selesai

func bantu():
	if dunia.terkunci or bantuan == "":
		return
	tekan += 1
	if tekan % 2 == 1:
		dunia.pesan("Petunjuk: " + bantuan + "\nTekan H lagi untuk tahu caranya ke sana.")
	else:
		dunia.pesan("Ikuti panah kuning di atas karakter, lalu tekan E. Kalau ada sekat, cari pintunya.")
	dunia.kabar_sisa = 8.0

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_H:
		bantu()
