extends Node3D

const Bentuk = preload("res://scripts/kindness/tanaman_kebun.gd")
enum { CABAI, WORTEL, TOMAT, TERONG }
const NAMA = ["Cabai", "Wortel", "Tomat", "Terong"]
const WARNA = [Color("f63322"),Color("ff8221"),Color("ee4928"),Color("8935bf")]
const HIJAU = Color("388438")
const MUDA = Color("86c83e")
var jenis := CABAI
var tumbuh := -1.0
var titik: Array[Vector3] = []
var daun := MultiMesh.new()
var panen := MultiMesh.new()

func nama_sayur() -> String:
	return NAMA[jenis]

func warna_panen() -> Color:
	return WARNA[jenis]

func _ready():
	for i in 7:
		for j in 5:
			titik.append(Vector3(-7.2+i*2.4,0.075,-5+j*2.5))
	buat(daun,false)
	buat(panen,true)
	atur(0.0)

func buat(mm: MultiMesh, isi: bool):
	var g = Bentuk.new()
	g.st = SurfaceTool.new()
	g.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if jenis == WORTEL:
		wortel(g,isi)
	else:
		perdu(g,isi)
	g.st.index()
	mm.mesh = g.st.commit()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.instance_count = titik.size()
	var bahan = StandardMaterial3D.new()
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	bahan.vertex_color_use_as_albedo = true
	bahan.vertex_color_is_srgb = true
	bahan.roughness = 0.9
	var kelompok = MultiMeshInstance3D.new()
	kelompok.multimesh = mm
	kelompok.material_override = bahan
	add_child(kelompok)

func wortel(g,isi:bool):
	var u = Vector3.UP
	if isi:
		g.profil([-u*0.54,u*0.08,u*0.25,u*0.36,u*0.39],[0,0.29,0.33,0.24,0],warna_panen(),9)
		for h in [0.09,0.2]:
			g.profil([u*h,u*(h+0.025)],[0.30+h*0.19,0.30+h*0.19],Color("ec641d"),9)
		return
	for i in 7:
		var a = TAU*i/7
		var p = g.arah(a)*0.25+u*(0.48+0.12*(i%3))
		g.profil([Vector3.ZERO,p],[0.044,0.021],HIJAU,4)
		for sisi in [-1,1]:
			g.daun(p*0.72,a+sisi*0.87,0.29,0.102,0.15,0.076,HIJAU.lightened(0.14))
		g.daun(p,a,0.26,0.125,0.27,0.09,MUDA)

func perdu(g,isi:bool):
	var u = Vector3.UP
	if not isi:
		g.profil([Vector3.ZERO,u*1.48],[0.076,0.035],HIJAU,6)
		for i in 5:
			g.daun(u*1.42,i*TAU/5,0.48,0.16,0.13,0.17,MUDA)
	for i in 5:
		var a = i*2.4
		var d = g.arah(a)
		var p = d*0.52+u*(0.88+i*0.145)
		if not isi:
			g.profil([u*(p.y-0.39),p],[0.045,0.027],HIJAU,4)
			for lado in [-1,1]:
				g.daun(p*0.77,a+lado*0.75,0.55,0.13 if jenis==CABAI else 0.22,-0.16,0.14,Color("58ae39"))
			continue
		var c = warna_panen()
		if jenis==CABAI:
			g.profil([p-u*0.6+d*0.22,p-u*0.41+d*0.08,p-u*0.17,p-u*0.04,p],[0,0.074,0.123,0.1,0.04],c if i!=2 else Color("ff9124"),6)
		elif jenis==TOMAT:
			g.bulat(p-u*0.21,0.248,0.225,c.lightened(0.06*(i%2)))
		else:
			g.profil([p-u*0.65+d*0.11,p-u*0.52+d*0.09,p-u*0.34+d*0.05,p-u*0.12,p],[0,0.205,0.19,0.12,0.085],c,8)
		g.profil([p-u*0.093,p+u*0.015],[0.12,0.05],HIJAU,6)
		if jenis!=CABAI:
			for k in 4:
				g.daun(p,k*PI/2,0.18,0.052,-0.09,0.02,HIJAU)

# Gelombang pertumbuhan dimulai dari posisi pemain.
func atur(p:float,asal:=Vector3.ZERO):
	if is_equal_approx(p,tumbuh): return
	tumbuh = p
	panen.visible_instance_count = 0 if p<=0.25 else titik.size()
	for i in titik.size():
		var pos = titik[i]
		var q = clampf(p*1.7-minf(pos.distance_to(asal)/18.0,0.7),0,1)
		var hijau = smoothstep(0.0,0.7,q)
		var matang = smoothstep(0.45,1.0,q)
		var basis = Basis(Vector3.UP,i*2.4).scaled(Vector3.ONE*(0.94+0.08*sin(i*3.7)))
		var ukuran = Vector3(0.33,0.19,0.33).lerp(Vector3.ONE,hijau)
		var pangkal = pos+Vector3.UP*(0.33*matang if jenis==WORTEL else 0.0)
		daun.set_instance_transform(i,Transform3D(basis.scaled_local(ukuran),pangkal))
		daun.set_instance_color(i,Color("c2a96a").lerp(Color.WHITE,hijau))
		panen.set_instance_transform(i,Transform3D(basis.scaled(Vector3.ONE*maxf(matang,0.001)),pos))
		panen.set_instance_color(i,Color("b4c87d").lerp(Color.WHITE,matang))
