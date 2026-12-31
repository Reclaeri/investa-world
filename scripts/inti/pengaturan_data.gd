extends RefCounted

const BERKAS = "user://grafik.cfg"
static var sens_x := 1.0
static var sens_y := 1.0
static var balik_y := false

static func baca(bagian: String, kunci: String, awal: Variant) -> Variant:
	var cfg := ConfigFile.new()
	if cfg.load(BERKAS) != OK: return awal
	if not cfg.has_section_key(bagian, kunci): return awal
	return cfg.get_value(bagian, kunci, awal)

static func simpan(bagian: String, kunci: String, nilai: Variant) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(BERKAS)
	cfg.set_value(bagian, kunci, nilai)
	var hasil := cfg.save(BERKAS)
	if hasil != OK: push_warning("Pengaturan tidak dapat disimpan")
	return hasil == OK

static func muat():
	sens_x = clampf(float(baca("kontrol", "sens_x", 1.0)), 0.3, 2.5)
	sens_y = clampf(float(baca("kontrol", "sens_y", 1.0)), 0.3, 2.5)
	balik_y = bool(baca("kontrol", "balik_y", false))
	for nama in ["Musik", "Efek"]:
		if AudioServer.get_bus_index(nama) < 0:
			AudioServer.add_bus()
			var indeks := AudioServer.bus_count - 1
			AudioServer.set_bus_name(indeks, nama)
			AudioServer.set_bus_send(indeks, "Master")
	for nama in ["Master", "Musik", "Efek"]:
		atur_volume(nama, float(baca("audio", nama, 1.0)), false)

static func atur_volume(nama: String, nilai: float, simpan_perubahan := true):
	var indeks := AudioServer.get_bus_index(nama)
	if indeks < 0: return
	nilai = clampf(nilai, 0.0, 1.0)
	AudioServer.set_bus_mute(indeks, nilai <= 0.0)
	AudioServer.set_bus_volume_db(indeks, linear_to_db(maxf(nilai, 0.001)))
	if simpan_perubahan: simpan("audio", nama, nilai)

static func atur_kamera(kunci: String, nilai: Variant):
	match kunci:
		"sens_x": sens_x = clampf(float(nilai), 0.3, 2.5)
		"sens_y": sens_y = clampf(float(nilai), 0.3, 2.5)
		"balik_y": balik_y = bool(nilai)
	simpan("kontrol", kunci, nilai)
