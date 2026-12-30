extends RefCounted

const ROOT = "res://aset/karakter/remake/"
const MODEL = [ROOT + "12_Warga_Pria_Kaos_Hijau.glb", ROOT + "13_Warga_Wanita_Rok_Ungu.glb", ROOT + "14_Warga_Pria_Kaos_Kuning.glb", ROOT + "15_Warga_Wanita_Kuncir.glb", ROOT + "16_Warga_Pria_Bertopi.glb", ROOT + "17_Warga_Umum_Polos.glb"]
const BARU = {
	"Guru_3D.glb": "Kak_Guru_Pixel.glb", "Pak_Lurah_3D.glb": "Pak_Lurah_Pixel.glb",
	"Nenek_3D.glb": "Nenek_Pixel.glb", "Eco_Engineer_3D.glb": "Eco_Engineer_Pixel.glb",
	"Digital_Guardian_3D.glb": "Digital_Guardian_Pixel.glb", "Peneliti_3D.glb": "Peneliti_Pixel.glb",
	"Engineer_Volt_3D.glb": "Engineer_Volt_Pixel.glb", "Petani_3D.glb": "Petani_Pixel.glb",
	"Tukang_Bangunan_3D.glb": "Tukang_Bangunan_Pixel.glb",
	"Anak_Sekolah_Cowok_3D.glb": "Anak_Sekolah_Cowok_Pixel.glb",
	"Anak_Sekolah_Cewek_3D.glb": "Anak_Sekolah_Cewek_Pixel.glb"}
static var batas_model := {}

static func pasang(induk: Node3D, nomor: int, ukuran: float, berjalan := true, balik := false):
	return pasang_aset(induk, MODEL[posmod(nomor, MODEL.size())], ukuran, berjalan, balik)

static func pasang_nanti(induk: Node3D, path: String, gaya := "idle", berjalan := false, balik := false):
	for mesh in induk.find_children("*", "MeshInstance3D", true, false):
		mesh.visible = false
	var penampil = preload("res://scripts/inti/model_dekat.gd").new()
	penampil.path = path
	penampil.gaya = gaya
	penampil.berjalan = berjalan
	penampil.balik = balik
	induk.add_child(penampil)

static func pasang_aset(induk: Node3D, path: String, ukuran: float, berjalan := false, balik := false) -> Node3D:
	if BARU.has(path.get_file()):
		path = ROOT + BARU[path.get_file()]
	# Simpul lama tetap ada karena skrip gerak masih memakai sendinya.
	for mesh in induk.find_children("*", "MeshInstance3D", true, false):
		mesh.visible = false
	var model = load(path).instantiate()
	model.name = "ModelNPC"
	var ukuran_dunia := 1.95 if not path.get_file().begins_with("Anak_") else 1.48
	var skala_induk := induk.global_basis.get_scale().y if induk.is_inside_tree() else induk.scale.y
	var kotak := AABB()
	var ada := false
	if batas_model.has(path):
		kotak = batas_model[path]
		ada = true
	else:
		for mesh in model.find_children("*", "MeshInstance3D", true, false):
			var transformasi := Transform3D.IDENTITY
			var simpul: Node = mesh
			while simpul != model and simpul is Node3D:
				transformasi = simpul.transform * transformasi
				simpul = simpul.get_parent()
			var batas: AABB = transformasi * mesh.get_aabb()
			kotak = kotak.merge(batas) if ada else batas
			ada = true
		if ada: batas_model[path] = kotak
	var tinggi := kotak.size.y if ada and kotak.size.y > 0.01 else 1.7
	model.scale = Vector3.ONE * ukuran_dunia / maxf(0.01, tinggi * skala_induk)
	model.position.y = -kotak.position.y * model.scale.y
	if balik:
		model.rotation.y = PI
	induk.add_child(model)
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		mesh.visibility_range_end = 75.0
		if path.begins_with(ROOT):
			continue
		for i in mesh.mesh.get_surface_count():
			var asli = mesh.get_active_material(i)
			if asli is StandardMaterial3D:
				var bahan = asli.duplicate()
				bahan.vertex_color_use_as_albedo = true
				mesh.set_surface_override_material(i, bahan)
	var animasi = preload("res://scripts/inti/animasi_remake.gd").new()
	animasi.mode = "jalan" if berjalan else "idle"
	model.add_child(animasi)
	atur_animasi(model, berjalan)
	return model

static func hadap_pemain(induk: Node3D, pemain: Node3D, delta: float, jarak := 7.0):
	if not is_instance_valid(induk) or not is_instance_valid(pemain): return
	var arah := pemain.global_position - induk.global_position
	arah.y = 0.0
	if arah.length_squared() < 0.01 or arah.length_squared() > jarak * jarak: return
	var model := induk.find_child("ModelNPC", true, false) as Node3D
	var balik := model.rotation.y if model else 0.0
	var sudut := atan2(arah.x, arah.z) - balik
	induk.global_rotation.y = lerp_angle(induk.global_rotation.y, sudut, minf(delta * 7.0, 1.0))

static func atur_animasi(model: Node3D, berjalan: bool):
	for penggerak in model.get_children():
		if penggerak.get_script() == preload("res://scripts/inti/animasi_remake.gd"):
			penggerak.mode = "jalan" if berjalan else "idle"
	for animasi in model.find_children("*", "AnimationPlayer", true, false):
		for nama in animasi.get_animation_list():
			if String(nama).get_file().to_lower() == ("walk" if berjalan else "idle"):
				animasi.get_animation(nama).loop_mode = Animation.LOOP_LINEAR
				if animasi.current_animation != nama or not animasi.is_playing():
					animasi.play(nama)
				break
