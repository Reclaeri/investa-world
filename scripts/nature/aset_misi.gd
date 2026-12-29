extends RefCounted
# Satu pintu pemuatan asset: model tidak menambah collision pada jalur misi.
const ROOT = "res://aset/nature/paket/"
const ECO = ROOT + "Investakidz_Recycling_Assets/"
const INOVASI = ROOT + "Investakidz_Innovation_Nature_Island/"
const SAMPAH = [["08_Banana_Peel.glb","07_Dry_Leaves.glb"], ["01_Plastic_Bottle.glb","05_Plastic_Cup.glb","06_Food_Wrapper.glb"], ["04_Folded_Newspaper.glb","03_Flattened_Cardboard.glb"], ["02_Aluminum_Can.glb"]]
const MESIN_DAUR_ULANG = ["01_Plastic_Recycling_Machine.glb", "02_Paper_Processing_Machine.glb", "03_Metal_Processing_Machine.glb", "04_Compost_Machine.glb"]
const NAMA_MESIN = ["Plastik", "Kertas", "Logam", "Kompos"]
const WARNA_MESIN = [Color("69c7f2"), Color("f5c96b"), Color("d0b7f3"), Color("8ad6a0")]

static func pencahayaan_pratinjau(induk: Node3D):
	var lingkungan := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("203f4e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e2eeff")
	env.ambient_light_energy = 0.55
	lingkungan.environment = env
	induk.add_child(lingkungan)
	var lampu := DirectionalLight3D.new()
	lampu.rotation_degrees = Vector3(-50, -30, 0)
	lampu.light_color = Color("fff4de")
	lampu.light_energy = 0.65
	lampu.shadow_enabled = true
	induk.add_child(lampu)

static func buat(induk: Node3D, path: String, posisi: Vector3, skala: float = 1.0, putar: float = 0.0) -> Node3D:
	var sumber = load(ROOT + path)
	if not sumber is PackedScene:
		push_warning("Aset Nature tidak tersedia: " + path)
		return null
	var hasil: Node3D = sumber.instantiate()
	induk.add_child(hasil)
	hasil.position = posisi
	hasil.rotation.y = putar
	hasil.scale = Vector3.ONE * skala
	atur_jarak(hasil)
	return hasil

static func atur_jarak(node: Node):
	if node is GeometryInstance3D:
		node.visibility_range_end = 85.0
	for anak in node.get_children():
		atur_jarak(anak)

static func sampah(induk: Node3D, jenis: int, skala: float = 2.0, variasi: int = 0) -> Node3D:
	var daftar: Array = SAMPAH[clampi(jenis,0,3)]
	return buat(induk,"Investakidz_Recycling_Assets/" + daftar[posmod(variasi,daftar.size())],Vector3.ZERO,skala)
