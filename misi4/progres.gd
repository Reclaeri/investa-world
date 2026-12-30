extends RefCounted
# State Misi 4 disimpan per jenjang; file lama tetap dibaca untuk migrasi.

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
			var nilai = c.get_value("m4", k, hasil[k])
			if typeof(nilai) == typeof(AWAL[k]): hasil[k] = nilai
	for k in ["puzzle", "halaman", "slot"]:
		var valid := []
		for i in hasil[k]:
			if i is int and i >= 0 and i < 5 and not i in valid: valid.append(i)
		hasil[k] = valid
	for i in hasil.halaman:
		if not i in hasil.puzzle: hasil.puzzle.append(i)
	hasil.slot = hasil.slot.filter(func(i): return i in hasil.halaman)
	if hasil.slot.size() == 5: hasil.buku = true
	if hasil.hadiah: hasil.selesai = true
	return hasil

static func muat(dunia) -> void:
	if jenjang_aktif != dunia.jenjang or d.is_empty():
		d = baca(dunia.jenjang).duplicate(true)
		jenjang_aktif = dunia.jenjang

static func simpan() -> bool:
	var c := ConfigFile.new()
	for k in d:
		c.set_value("m4", k, d[k])
	var hasil := c.save("user://misi4_%d.cfg" % jenjang_aktif)
	if hasil != OK:
		push_warning("Progres The Lost Library tidak dapat disimpan")
	return hasil == OK
