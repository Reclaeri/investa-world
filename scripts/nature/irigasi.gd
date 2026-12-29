extends Node3D

const AWAL := -48.0
const AKHIR := -18.0
const Z := 12.25
const LEBAR := .84
const JALAN := Vector2(-39.65,-32.35)
var dunia
var air: MeshInstance3D
var pompa: MeshInstance3D
var mulut_jalan: Array[MeshInstance3D] = []

func bangun(pulau):
	dunia = pulau
	var panjang := AKHIR - AWAL
	var tengah := (AWAL + AKHIR) * .5
	dunia.b(Vector3(tengah,-.37,Z), Vector3(panjang,.14,LEBAR), "684831", false, self)
	for sisi in [-1, 1]:
		dunia.b(Vector3(tengah,-.204,Z+sisi*LEBAR*.49), Vector3(panjang,.29,.08), "967253", false, self)
	dunia.jelajah.bahan_tanah.set_shader_parameter("penutup_galian", JALAN)
	for x in [JALAN.x, JALAN.y]:
		mulut_jalan.append(dunia.b(Vector3(x,-.025,Z), Vector3(.28,.14,1.05), "a6aa96", false, self))
	dunia.b(Vector3(AKHIR,-.19,Z), Vector3(.08,.29,LEBAR), "967253", false, self)
	dunia.b(Vector3(AWAL-.65,.15,Z+.78), Vector3(1.35,.36,1.22), "6a7e77", false, self)
	dunia.b(Vector3(AWAL-.65,.48,Z+.78), Vector3(.95,.48,.86), "2d7276", false, self)
	dunia.b(Vector3(AWAL-.65,.19,Z+2.05), Vector3(.20,.20,2.6), "3f535a", false, self)
	dunia.b(Vector3(AWAL-.16,.19,Z+.2), Vector3(1.3,.20,.23), "3f535a", false, self)
	pompa = dunia.b(Vector3(AWAL-.47,.54,Z+.33), Vector3(.20,.12,.04), "eab55b", false, self)
	air = dunia.b(Vector3(AWAL,-.16,Z), Vector3(1,.025,LEBAR-.12), "53b7c8", false, self)
	var arus := ShaderMaterial.new()
	arus.shader = preload("res://aset/nature/arus.gdshader")
	arus.set_shader_parameter("pusat", Vector2(AWAL,Z))
	arus.set_shader_parameter("lebar", .78)
	air.material_override = arus
	buka_galian(0.0)
	alirkan(0.0)

func titik_gali(indeks: int, jumlah: int) -> Vector3:
	var x := lerpf(AWAL, AKHIR, (indeks + .5) / jumlah)
	if x > JALAN.x and x < JALAN.y:
		x = JALAN.x - .65 if x < (JALAN.x + JALAN.y) * .5 else JALAN.y + .65
	return Vector3(x, 0, Z - 1.25)

func buka_galian(progres: float):
	var ujung := lerpf(AWAL, AKHIR, progres)
	dunia.jelajah.bahan_tanah.set_shader_parameter("galian", Vector4(AWAL, ujung, Z, LEBAR*.5))
	for mulut in mulut_jalan:
		mulut.visible = ujung >= mulut.position.x

func alirkan(progres: float):
	air.visible = progres > 0.0
	var panjang := maxf(.01, (AKHIR - AWAL) * progres)
	air.scale.x = panjang
	air.position.x = AWAL + panjang * .5
	pompa.material_override.albedo_color = Color("75da9c") if progres > 0.0 else Color("eab55b")
