extends Node3D

const ASET = preload("res://scripts/nature/aset_misi.gd")
const KIT = "Investakidz_Gardening_Kit/"
const NAMA = ["Bunga matahari", "Tomat", "Selada"]
const TAHAP = [
	["05_Sunflower_Seed.glb", "06_Sunflower_Sprout.glb", "07_Sunflower_Young.glb", "08_Sunflower_Mature.glb"],
	["09_Tomato_Seed.glb", "10_Tomato_Sprout.glb", "11_Tomato_Young.glb", "12_Tomato_Mature.glb"],
	["13_Lettuce_Seed.glb", "14_Lettuce_Sprout.glb", "15_Lettuce_Young.glb", "16_Lettuce_Mature.glb"],
]
const TINGGI_TANAH := .70
const TANAH_KERING := Color("996341")
const TANAH_SUBUR := Color("63402d")
const TANAH_BASAH := Color("452d24")
var jenis := 0
var tanaman: Node3D
var bahan_tanah := StandardMaterial3D.new()
var tahap_tampil := -1

func bangun(indeks: int):
	jenis = indeks % NAMA.size()
	var model := ASET.buat(self, KIT + "04_Garden_Pot.glb", Vector3.ZERO, 3.75)
	var tanah := model.find_child("Garden_Pot_Removable_Soil", true, false) as MeshInstance3D
	tanah.material_override = bahan_tanah
	bahan_tanah.roughness = .92
	bahan_tanah.albedo_color = TANAH_KERING

func nama_tanaman() -> String:
	return NAMA[jenis]

func tinggi_tanah() -> Vector3:
	return to_global(Vector3.UP * TINGGI_TANAH)

func tampilkan_tanaman(tahap_baru: int, animasi := false):
	if tahap_tampil == tahap_baru:
		return
	tahap_tampil = tahap_baru
	if is_instance_valid(tanaman):
		tanaman.hide()
		tanaman.queue_free()
		tanaman = null
	if tahap_baru < 0:
		return
	var skala := [2.1, 2.75, 2.75, 2.65][tahap_baru] as float
	tanaman = ASET.buat(self, KIT + TAHAP[jenis][tahap_baru], Vector3.UP * TINGGI_TANAH, skala)
	if animasi:
		tanaman.scale *= .45
		create_tween().bind_node(tanaman).tween_property(tanaman, "scale", Vector3.ONE * skala, .48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func pulihkan(tuntas: bool):
	bahan_tanah.albedo_color = TANAH_BASAH if tuntas else TANAH_KERING
	tampilkan_tanaman(3 if tuntas else -1)
