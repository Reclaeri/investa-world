extends Control

const BANGUNAN = preload("res://scripts/inti/bangunan_baru.gd")
const TAMAN = preload("res://scripts/inti/taman_baru.gd")
const GELAP := Color("172e36")
const KREM := Color("fff1cf")
const AIR := Color("54add0")
const MULA_PETA := Vector2(16, 58)
const SELANG_PENANDA := 1.0 / 24.0

var w
var batas: Rect2
var nama_peta: String
var warna_darat: Color
var penanda_lokasi: Array = []
var besar := false
var skala: float
var tengah: Vector2
var area_peta: Rect2
var tombol := Button.new()
var kanvas_peta := SubViewport.new()
var gambar_dasar := TextureRect.new()
var lapisan_peta := Control.new()
var lapisan_penanda := Control.new()
var lapis_besar := CanvasLayer.new()
var pilihan := -1
var waktu_penanda := 0.0

func _ready():
	lapis_besar.layer = 5
	w.ui.add_child.call_deferred(lapis_besar)
	clip_contents = true
	# Rute dan bangunan diraster sekali setiap layout berubah.
	kanvas_peta.disable_3d = true
	kanvas_peta.gui_disable_input = true
	kanvas_peta.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(kanvas_peta)
	lapisan_peta.draw.connect(gambar_peta)
	kanvas_peta.add_child(lapisan_peta)
	gambar_dasar.texture = kanvas_peta.get_texture()
	gambar_dasar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar_dasar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gambar_dasar)
	visibility_changed.connect(perbarui_dasar)
	w.ui.visibility_changed.connect(perbarui_dasar)
	lapisan_penanda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapisan_penanda.draw.connect(gambar_penanda)
	add_child(lapisan_penanda)
	add_child(tombol)
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.pressed.connect(ubah)
	get_viewport().size_changed.connect(atur)
	atur()
	call_deferred("siapkan_lokasi")

func siapkan_lokasi():
	tambah_lokasi()
	perbarui_dasar()

func perbarui_dasar():
	lapisan_peta.queue_redraw()
	if is_visible_in_tree() and w.ui.visible:
		kanvas_peta.render_target_update_mode = SubViewport.UPDATE_ONCE
	lapisan_penanda.queue_redraw()

func tambah_lokasi():
	pass

func lokasi(nama: String, p: Vector2, warna: Color, label := false, tapak := Vector2.ZERO):
	penanda_lokasi.append([nama, p, warna, label, tapak])

func tambah_bangunan_baru(kota: bool):
	for d in (BANGUNAN.KOTA if kota else BANGUNAN.DESA):
		var sekolah: bool = d[0] == "sekolah"
		lokasi(d[3], Vector2(d[1], d[2]), Color("ffdb93") if sekolah else Color(d[4]).lightened(.25),
			sekolah, Vector2(19, 9) if sekolah else Vector2(7, 5))

func ubah():
	if w.terkunci:
		return
	besar = not besar
	reparent(lapis_besar if besar else w.ui, false)
	pilihan = -1
	atur()

func atur():
	var layar := get_viewport_rect().size
	var lebar := minf(layar.x - 24, 1060)
	var tinggi := minf(layar.y - 24, 820)
	size = Vector2(lebar, tinggi) if besar else Vector2(230, 176)
	position = (layar - size) * .5 if besar else MULA_PETA
	z_index = 30 if besar else 0
	mouse_filter = Control.MOUSE_FILTER_STOP if besar else Control.MOUSE_FILTER_IGNORE
	tombol.text = "Tutup (M)" if besar else "Peta (M)"
	tombol.reset_size()
	tombol.position = Vector2(size.x - tombol.size.x - 8, 6)
	area_peta = Rect2(Vector2(6, 42) if besar else Vector2(4, 34), size - (Vector2(12, 82) if besar else Vector2(8, 38)))
	gambar_dasar.position = area_peta.position
	gambar_dasar.size = area_peta.size
	kanvas_peta.size = Vector2i(area_peta.size.ceil()).max(Vector2i(2, 2))
	lapisan_peta.size = area_peta.size
	lapisan_penanda.size = size
	var ruang := area_peta.size - Vector2(28, 20)
	skala = minf(ruang.x / batas.size.x, ruang.y / batas.size.y)
	tengah = area_peta.size * .5 - batas.get_center() * skala
	perbarui_dasar()
	queue_redraw()

func _unhandled_input(e):
	if not w.terkunci and e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_M or (besar and e.physical_keycode == KEY_ESCAPE):
			ubah()
			get_viewport().set_input_as_handled()

func _gui_input(e):
	if besar and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		pilihan = lokasi_dekat(e.position - area_peta.position)
		lapisan_penanda.queue_redraw()
		accept_event()

func lokasi_dekat(p: Vector2) -> int:
	var terdekat := -1
	var jarak := 17.0
	for i in penanda_lokasi.size():
		var d: float = p.distance_to(proyeksi(penanda_lokasi[i][1]))
		if d < jarak:
			jarak = d
			terdekat = i
	return terdekat

func _process(delta: float):
	if besar and w.terkunci:
		besar = false
		reparent(w.ui, false)
		atur()
	if not w.ui.visible or not is_visible_in_tree():
		return
	waktu_penanda += delta
	if waktu_penanda >= SELANG_PENANDA:
		waktu_penanda = fmod(waktu_penanda, SELANG_PENANDA)
		lapisan_penanda.queue_redraw()

func proyeksi(p: Vector2) -> Vector2:
	return tengah + p * skala

func titik(p: Vector3) -> Vector2:
	return proyeksi(Vector2(p.x, p.z))

func garis(a: Vector2, b: Vector2, warna: Color, lebar: float):
	lapisan_peta.draw_line(proyeksi(a), proyeksi(b), warna, maxf(1, lebar * skala), true)

func ruas(data: Array, warna: Color, lebar: float):
	for s in data:
		garis(Vector2(s[0], s[1]), Vector2(s[2], s[3]), warna, lebar)

func bidang_bulat(p: Vector2, radius: float, warna: Color):
	lapisan_peta.draw_circle(proyeksi(p), radius * skala, warna, true, -1, true)

func koridor(a: Vector2, b: Vector2, lebar: float):
	garis(a, b, warna_darat, lebar)
	bidang_bulat(a, lebar * .5, warna_darat)
	bidang_bulat(b, lebar * .5, warna_darat)

func bidang(r: Rect2, warna: Color):
	lapisan_peta.draw_rect(Rect2(proyeksi(r.position), r.size * skala), warna)

func judul_di(induk: Control, p: Vector2, isi: String, ukuran: int, warna := KREM):
	var font := ThemeDB.fallback_font
	induk.draw_string_outline(font, p, isi, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran, 4, GELAP)
	induk.draw_string(font, p, isi, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran, warna)

func gambar_peta():
	lapisan_peta.draw_rect(Rect2(Vector2.ZERO, lapisan_peta.size), GELAP.lightened(.08))
	gambar_wilayah()
	for d in penanda_lokasi:
		var p := proyeksi(d[1])
		if d[4] != Vector2.ZERO:
			bidang(Rect2(d[1] - d[4] * .5, d[4]), Color(d[2]).darkened(.26))
		if besar or d[3]:
			var radius := (4.0 if d[3] else 2.4) if besar else 2.1
			lapisan_peta.draw_circle(p, radius + 1.2, GELAP, true, -1, true)
			lapisan_peta.draw_circle(p, radius, d[2], true, -1, true)
	if not besar:
		return
	var label_terpakai: Array[Rect2] = []
	for d in penanda_lokasi:
		if d[3]:
			var p := proyeksi(d[1])
			var lebar := ThemeDB.fallback_font.get_string_size(d[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			var x := clampf(p.x - lebar * .5, 5, maxf(5, area_peta.size.x - lebar - 5))
			for y in [p.y - 9, p.y + 17, p.y + 33]:
				var kotak := Rect2(x, y - 13, lebar, 16).grow(2)
				if kotak.position.y < 0 or kotak.end.y > area_peta.size.y:
					continue
				if label_terpakai.any(func(l: Rect2): return l.intersects(kotak)):
					continue
				judul_di(lapisan_peta, Vector2(x, y), d[0], 13)
				label_terpakai.append(kotak)
				break

func gambar_wilayah():
	pass

func tanda(p: Vector3, warna: Color, radius: float):
	if not p.is_finite():
		return
	var q := area_peta.position + titik(p).clamp(Vector2.ONE * 7, area_peta.size - Vector2.ONE * 7)
	lapisan_penanda.draw_circle(q, radius + 1.5, GELAP, true, -1, true)
	lapisan_penanda.draw_circle(q, radius, warna, true, -1, true)

func gambar_tujuan():
	pass

func _draw():
	if not is_instance_valid(w.pemain):
		return
	draw_rect(Rect2(Vector2.ZERO, size), GELAP)
	draw_rect(Rect2(Vector2.ZERO, size).grow(-1), KREM.darkened(.22), false, 2)
	judul_di(self, Vector2(10, 27 if besar else 22), nama_peta, 19 if besar else 14)

func gambar_penanda():
	if not is_instance_valid(w.pemain):
		return
	gambar_tujuan()
	var p := area_peta.position + titik(w.pemain.position).clamp(Vector2.ONE * 8, area_peta.size - Vector2.ONE * 8)
	var arah := Vector2.UP.rotated(-w.badan.rotation.y)
	var radius := 8.5 if besar else 6.0
	var panah := PackedVector2Array([
		p + arah * radius,
		p + arah.rotated(2.45) * radius,
		p + arah.rotated(-2.45) * radius,
	])
	lapisan_penanda.draw_colored_polygon(panah, Color.WHITE)
	panah.append(panah[0])
	lapisan_penanda.draw_polyline(panah, GELAP, 1.8, true)
	if besar:
		judul_di(lapisan_penanda, area_peta.position + Vector2(10, 20), "U ↑", 15)
		var i := lokasi_dekat(gambar_dasar.get_local_mouse_position())
		if i == -1:
			i = pilihan
		var keterangan: String = penanda_lokasi[i][0] if i >= 0 else "Putih  Kamu     •     Kuning  Misi     •     Hijau  Tujuan antar"
		judul_di(lapisan_penanda, Vector2(12, size.y - 15), keterangan, 14)
