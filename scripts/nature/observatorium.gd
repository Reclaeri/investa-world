extends Node3D

const POSTER := preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/04_Official_Environmental_Festival_Poster.png")
const LUAR := Vector3(0,.33,-4.6)
const MASUK := Vector3(0,.36,-2.3)
const PENELITI := Vector3(-2.05,.34,-.15)
const TELESKOP := Vector3(.95,.34,1.75)
const MATA := Vector3(.95,2.02,3.28)
const TITIK_BUKTI := Vector2(31,-90)
var atap := Node3D.new()
var papan: Node3D
var dunia

func bangun(pulau):
	dunia = pulau
	add_child(atap)
	blok(Vector3(0,.13,0), Vector3(9.4,.4,7), "6e898c", true)
	blok(Vector3(0,.13,-4), Vector3(2.6,.4,1.8), "6e898c", true)
	for sisi in [-1,1]:
		blok(Vector3(4.63*sisi,2.80,0), Vector3(.2,4.94,7), "cddbd1", true)
		blok(Vector3(2.84*sisi,2.80,-3.44),Vector3(3.68,4.94,.22),"e1e9de",true)
		blok(Vector3(3.31*sisi,3.17,3.44),Vector3(2.81,4.14,.22),"d6e2da",true)
		blok(Vector3(3.31*sisi,2.54,3.31),Vector3(2.09,1.9,.08),"72959c")
	blok(Vector3(0,3.63,-3.44),Vector3(2.05,.82,.23),"4b808d",true)
	blok(Vector3(0,4.65,-3.44),Vector3(2.05,1.23,.23),"4b808d",true)
	blok(Vector3(0,.69,3.44),Vector3(9.4,.73,.24),"476877",true)
	blok(Vector3(0,4.22,3.44),Vector3(4.1,2.08,.24),"476877",true)
	blok(Vector3(0,5.30,0),Vector3(10.1,.35,8.15),"4f8894",false,atap)
	dunia.bulat(Vector3(0,5.55,0),Vector3(9.15,5.75,7.55),"5488a5",atap)
	blok(Vector3(-2.62,1.0,2.06),Vector3(1.85,1.35,.85),"446675",true)
	blok(Vector3(-2.62,1.72,2.06),Vector3(1.98,.15,.9),"a8c8c2")
	for i in 3:
		blok(Vector3(2.92,1.30 + i*.50,-1.25),Vector3(1.46,.13,1.75),"688f93")
		for j in 3:
			blok(Vector3(3.15,1.54 + i*.5,-1.75+j*.34),Vector3(.45,.34,.21),
				["e2b272","70aeb2","7d87a8"][j])
	for x in [-2.85,2.85]:
		var lampu := OmniLight3D.new()
		lampu.position = Vector3(x,3.33,.8)
		lampu.light_color = Color("d7eceb")
		lampu.light_energy = .75
		lampu.omni_range = 6.5
		add_child(lampu)
	var tanda := Label3D.new()
	tanda.text = "OBSERVATORIUM"
	tanda.pixel_size = .009
	tanda.rotation.y = PI
	tanda.font_size = 43
	tanda.outline_size = 8
	tanda.position = Vector3(0,3.57,-3.59)
	add_child(tanda)
	bangun_teleskop()
	bangun_bukti()

func blok(titik: Vector3, ukuran: Vector3, warna: String, padat := false, induk: Node3D = self):
	return dunia.b(titik, ukuran, warna, padat, induk)

func bangun_teleskop():
	var alat := Node3D.new()
	add_child(alat)
	alat.position = TELESKOP
	for i in 3:
		var sudut := i * TAU / 3.0
		var kaki := blok(Vector3(sin(sudut)*.37,.68,cos(sudut)*.37),
			Vector3(.12,1.43,.12),"3e5d71",false,alat) as Node3D
		kaki.rotation = Vector3(.28,sudut,0)
	var tabung := MeshInstance3D.new()
	var silinder := CylinderMesh.new()
	silinder.height = 1.65
	silinder.top_radius = .23
	silinder.bottom_radius = .33
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = Color("6dc9c7")
	silinder.material = bahan
	tabung.mesh = silinder
	alat.add_child(tabung)
	tabung.position = Vector3(0,1.39,.38)
	tabung.rotation.x = -PI * .47
	dunia.bulat(Vector3(0,1.46,-.48),Vector3(.35,.35,.13),"344b60",alat)
	dunia.bulat(Vector3(0,1.32,1.18),Vector3(.57,.57,.15),"4386a1",alat)

func bangun_bukti():
	papan = Node3D.new()
	add_child(papan)
	papan.global_position = dunia.jelajah.titik(TITIK_BUKTI.x,TITIK_BUKTI.y) + Vector3.UP * 2.6
	papan.look_at(Vector3(global_position.x,papan.global_position.y,global_position.z),Vector3.UP,true)
	blok(Vector3.ZERO,Vector3(2.76,3.24,.18),"426d72",false,papan)
	for sisi in [-1,1]:
		blok(Vector3(sisi*1.1,-1.85,0),Vector3(.16,1.5,.18),"6b5346",false,papan)
		blok(Vector3(sisi*1.67,-.68,.11),Vector3(.10,3.4,.13),"4b605e",false,papan)
		var lampu := blok(Vector3(sisi*1.67,1.07,.11),Vector3(.4,.42,.36),"ffb363",false,papan) as MeshInstance3D
		lampu.material_override.emission_enabled = true
		lampu.material_override.emission = Color("ffac4a")
		lampu.material_override.emission_energy_multiplier = .85
	var gambar := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(2.25,3.0)
	var bahan := StandardMaterial3D.new()
	bahan.albedo_texture = POSTER
	bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = bahan
	gambar.mesh = mesh
	gambar.position.z = .1
	papan.add_child(gambar)
	for i in 2:
		var teks := Label3D.new()
		teks.text = "Festival Hijau" if i == 0 else "Foto arsip • 3 Mei"
		teks.font_size = 48 if i == 0 else 30
		teks.pixel_size = .0039
		teks.outline_size = 0
		teks.modulate = Color("315846")
		teks.no_depth_test = false
		teks.shaded = false
		teks.position = Vector3(0,.79 if i == 0 else .30,.113)
		papan.add_child(teks)

func jalur_pandang(titik: Vector2) -> bool:
	var mata := to_global(MATA)
	var garis := Geometry2D.get_closest_point_to_segment(titik, Vector2(mata.x,mata.z), TITIK_BUKTI)
	return titik.distance_to(garis) < 5.5
