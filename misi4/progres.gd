extends RefCounted
# Penyimpanan progres Misi 4 (The Lost Library) di user://misi4.cfg

const BERKAS = "user://misi4.cfg"
const AWAL = {"mulai": false, "puzzle": [], "halaman": [], "slot": [], "buku": false, "selesai": false,
	"hadiah": false, "kunci": false, "peti": false}
static var d := {}
static var jenjang_aktif := -1

static func baca(jenjang: int) -> Dictionary:
	if jenjang_aktif == jenjang and not d.is_empty():
		return d
	var hasil := AWAL.duplicate(true)
	var c := ConfigFile.new()
	var path := "user://misi4_%d.cfg" % jenjang
	var status := c.load(path)
	if status != OK and FileAccess.file_exists(BERKAS):
		status = c.load(BERKAS)
	if status == OK:
		for k in AWAL:
			hasil[k] = c.get_value("m4", k, hasil[k])
	return hasil

static func muat(dunia) -> void:
	if jenjang_aktif != dunia.jenjang or d.is_empty():
		d = baca(dunia.jenjang).duplicate(true)
		jenjang_aktif = dunia.jenjang

static func simpan() -> void:
	var c := ConfigFile.new()
	for k in d:
		c.set_value("m4", k, d[k])
	if c.save("user://misi4_%d.cfg" % jenjang_aktif) != OK:
		push_warning("Progres The Lost Library tidak dapat disimpan")
