extends RefCounted

const MODEL = [
	"res://aset/karakter/warga/NPC_01_Pria_Kaos_Hijau.glb",
	"res://aset/karakter/warga/NPC_02_Wanita_Rok_Ungu.glb",
	"res://aset/karakter/warga/NPC_03_Pria_Kaos_Kuning.glb",
	"res://aset/karakter/warga/NPC_04_Wanita_Kuncir.glb",
	"res://aset/karakter/warga/NPC_05_Pria_Topi.glb"]

static func pasang(induk: Node3D, nomor: int, ukuran: float, berjalan := true, balik := false):
	return pasang_aset(induk, MODEL[posmod(nomor, MODEL.size())], ukuran, berjalan, balik)

static func pasang_aset(induk: Node3D, path: String, ukuran: float, berjalan := false, balik := false) -> Node3D:
	# Simpul lama tetap ada karena skrip gerak masih memakai sendinya.
	for mesh in induk.find_children("*", "MeshInstance3D", true, false):
		mesh.visible = false
	var model = load(path).instantiate()
	model.name = "ModelNPC"
	model.scale = Vector3.ONE * ukuran
	if balik:
		model.rotation.y = PI
	induk.add_child(model)
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var asli = mesh.get_active_material(i)
			if asli is StandardMaterial3D:
				var bahan = asli.duplicate()
				bahan.vertex_color_use_as_albedo = true
				mesh.set_surface_override_material(i, bahan)
	atur_animasi(model, berjalan)
	return model

static func atur_animasi(model: Node3D, berjalan: bool):
	for animasi in model.find_children("*", "AnimationPlayer", true, false):
		for nama in animasi.get_animation_list():
			if String(nama).get_file().to_lower() == ("walk" if berjalan else "idle"):
				animasi.get_animation(nama).loop_mode = Animation.LOOP_LINEAR
				if animasi.current_animation != nama or not animasi.is_playing():
					animasi.play(nama)
				break
