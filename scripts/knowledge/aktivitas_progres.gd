extends RefCounted
# Tambahan opsional di snapshot save v2; tidak mengubah struktur progres lama.
const Data = preload("res://scripts/knowledge/aktivitas_data.gd")
static var tuntas: Array[String] = []

static func muat(c: ConfigFile):
	tuntas.clear()
	var nilai = c.get_value("aktivitas", "tuntas", [])
	if not nilai is Array:
		return
	for id in nilai:
		if id is String and id in Data.ID and not id in tuntas:
			tuntas.append(id)

static func reset():
	tuntas.clear()

static func catat(id: String, dunia) -> bool:
	if not id in Data.ID or id in tuntas:
		return false
	tuntas.append(id)
	dunia.xp += Data.XP
	# Progres dan XP dipersist dalam snapshot terintegrasi yang sama.
	dunia.simpan_progres()
	return true
