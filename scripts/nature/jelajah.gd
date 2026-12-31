extends RefCounted

# Peta, material permukaan, dan penempatan vegetasi berbagi koordinat yang sama.
const BATAS=Vector2(270,230)
const UKURAN=Vector2(560,480)
const UTAMA=[
	[-68,0,68,0],[-68,32,68,32],[-36,-5,-36,49],[36,-5,36,49],
	[0,-29,0,0],[0,0,-5.4,5],[-5.4,5,-5.4,8],[-5.4,8,0,13],
	[0,0,5.4,5],[5.4,5,5.4,8],[5.4,8,0,13],[0,13,0,47],[-24,0,-24,-49],[48,0,48,-48],
	[-36,-24,-24,-24],[36,-24,48,-24],[-12,25,0,25]]
const RUTE=[
	[[-68,0],[-94,-12],[-124,-8],[-152,0],[-157,38],[-136,79],[-108,100],[-58,112],[0,133],[50,119],[99,107],[135,83],[151,48],[153,0],[137,-47],[110,-89],[73,-113],[18,-126],[-39,-121],[-95,-104],[-133,-73],[-151,-33],[-152,0]],
	[[-68,32],[-96,44],[-120,60],[-136,79]],
	[[-36,49],[-52,71],[-58,112]],
	[[0,47],[8,72],[0,102],[0,133]],
	[[36,49],[47,81],[78,90],[99,107]],
	[[68,32],[91,47],[127,49],[151,48]],
	[[68,0],[104,6],[130,0],[153,0]],
	[[48,-48],[76,-62],[110,-89]],
	[[-24,-49],[-55,-61],[-95,-104]],
	[[-24,-49],[-11,-80],[18,-126]],
	[[48,-48],[31,-66],[-11,-80]],
	[[-152,0],[-193,20],[-227,0],[-216,-56],[-177,-96],[-133,-73]],
	[[-193,20],[-194,81],[-160,130],[-108,100]],
	[[-95,-104],[-105,-107],[-108,-126],[-96,-161],[-56,-188],[0,-196],[18,-126]],
	[[0,-196],[67,-180],[123,-154],[110,-89]],
	[[110,-89],[179,-120],[213,-67],[228,0],[180,9],[166,10],[153,0]],
	[[228,0],[213,66],[172,116],[135,83]],
	[[172,116],[120,163],[50,194],[0,196],[9,182],[10,144],[8,136],[0,133]],
	[[0,196],[-82,175],[-160,130]]]
const TEMPAT=[
	[-152,0,"Suaka Kanopi","Hutan berlapis menyimpan air hujan di antara akar."],
	[-95,-104,"Kubah Benih","Rumah kaca melindungi bibit dari angin dan hujan deras."],
	[18,-126,"Observatorium","Lampu yang mengarah ke bawah menjaga langit tetap gelap."],
	[110,-89,"Kebun Surya","Kelopak panel menangkap energi cahaya matahari."],
	[153,0,"Menara Angin","Arah penunjuk mengikuti arah angin di pesisir."],
	[99,107,"Taman Air","Akar tanaman di tepi kolam membantu menahan erosi."],
	[0,133,"Mercusuar Selatan","Cahaya berkala membantu kapal mengenali pantai."],
	[-108,100,"Hutan Pinus","Daun berbentuk jarum membantu mengurangi penguapan."],
	[-227,0,"Teluk Bakau","Akar bakau menjadi tempat berlindung ikan kecil."],
	[0,-196,"Arsip Utara","Bandingkan gambar dengan arsip sebelum membagikannya."],
	[228,0,"Dermaga Timur","Kapal mengantar komponen pembangkit ke dermaga ini."],
	[0,196,"Baterai Pesisir","Energi berlebih disimpan untuk digunakan saat malam."]]
const BUKIT=[[0,-196,39,9],[-184,104,44,11],[142,145,40,11],[-84,-166,38,12],[183,-110,37,13],[-95,-104,43,12],[18,-126,42,14],[110,-89,43,10],[153,0,42,9],[-108,100,40,9],[-92,-48,36,11],[81,65,28,7],[-142,45,26,7],[75,-124,31,6]]
const WARNA="16847d"
const KREM="ffe5a4"
var lintasan:Image
var tanda=[]
var d
var rng=RandomNumberGenerator.new()
var baling=[]
var posisi_menara := Vector3.ZERO
var menara_menyala := false
var lampu
var sorot_mercusuar: Node3D
var bangunan_baru: Array[Vector2] = []
var lokasi_fasilitas: Array = []
var arus_teluk := preload("res://scripts/nature/arus_teluk.gd").new()
var ruas_jalan: Array = []
func pesisir(p:Vector2)->float:
	var u=p/BATAS
	return u.x*u.x*u.x*u.x+u.y*u.y*u.y*u.y
func tinggi(p:Vector2)->float:
	var h=0.0
	for r in BUKIT:
		var jarak=p.distance_to(Vector2(r[0],r[1]))
		if jarak<r[2]:h=maxf(h,r[3]*(1.-smoothstep(12.,r[2],jarak)))
	h -= .05 + 3.7*smoothstep(.94,1.12,pesisir(p))
	var tepi := arus_teluk.batas_air(p).x
	return lerpf(minf(h,-.78),h,smoothstep(-1.35,1.16,tepi))
func titik(x,z):
	return Vector3(x,tinggi(Vector2(x,z)),z)
func ruas(a:Vector2,b:Vector2,utama:bool):
	ruas_jalan.append([a,b])
	var radius=3.7 if utama else 2.75
	var awal=((a.min(b)-Vector2.ONE*4+UKURAN*.5)*3).floor()
	var akhir=((a.max(b)+Vector2.ONE*4+UKURAN*.5)*3).ceil()
	for x in range(int(awal.x),int(akhir.x)):
		for z in range(int(awal.y),int(akhir.y)):
			var p=(Vector2(x,z)+Vector2(.5,.5))/3.-UKURAN*.5
			var nilai=1.-p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))/radius
			if nilai<=0:continue
			var warna=lintasan.get_pixel(x,z)
			if utama:warna.r=maxf(warna.r,nilai)
			else:warna.g=maxf(warna.g,nilai)
			lintasan.set_pixel(x,z,warna)
func bebas(x,z):
	for r in [Rect2(-30,58,28,22),Rect2(12,56,16,16),Rect2(-20,78,16,16),Rect2(12,78,16,16),Rect2(-72,56,16,16),Rect2(-44,80,16,16)]:
		if r.has_point(Vector2(x,z)):return false
	if Rect2(-215,-165,80,55).grow(3).has_point(Vector2(x,z)):return false
	if pesisir(Vector2(x,z))>.8:return false
	if arus_teluk.batas_air(Vector2(x,z)).x < 1.8:return false
	var px=int((x+280)*3)
	var py=int((z+240)*3)
	for off in [Vector2i.ZERO,Vector2i(6,0),Vector2i(-6,0),Vector2i(0,6),Vector2i(0,-6)]:
		var c=lintasan.get_pixel(px+off.x,py+off.y)
		if c.r+c.g>0:return false
	return true

func jarak_jalan(p: Vector2) -> float:
	var jarak := INF
	for ruas in ruas_jalan:
		jarak = minf(jarak,p.distance_to(Geometry2D.get_closest_point_to_segment(p,ruas[0],ruas[1])))
	return jarak

func ruang_pohon(p: Vector2, radius_tajuk: float) -> bool:
	return jarak_jalan(p) >= 3.85+radius_tajuk

func tempat_bangunan(asal: Vector2, tepi_jalur := false) -> Vector2:
	# Cari lahan yang cukup rata dan tidak menutupi jalan maupun lokasi misi.
	for radius in [0,8,16,24,32,40]:
		for i in 16:
			var p=asal+Vector2(cos(i*TAU/16.0),sin(i*TAU/16.0))*radius
			if pesisir(p)>.72 or not bebas(p.x,p.y):continue
			if tepi_jalur and ((absf(p.x)<72.0 and absf(p.y)<61.0) or jarak_jalan(p)>22.0):
				continue
			var aman=true
			for x in [-6.0,-3.0,0.0,3.0,6.0]:
				for z in [-5.0,-2.5,0.0,2.5,5.0]:
					var q=p+Vector2(x,z)
					if not bebas(q.x,q.y) or absf(tinggi(q)-tinggi(p))>1.0:aman=false
			for lokasi_misi in TEMPAT:
				if p.distance_to(Vector2(lokasi_misi[0],lokasi_misi[1]))<26:aman=false
			for lainnya in bangunan_baru:
				if p.distance_to(lainnya)<20:aman=false
			if aman:return p
	return Vector2(INF,INF)

func bangun_fasilitas():
	var daftar=[
		[Vector2(-123,-28),"Pusat Riset Hutan","3f9b75",0],
		[Vector2(-124,-64),"Bank Bibit","6aaa59",1],
		[Vector2(-60,-75),"Laboratorium Air","42aab5",2],
		[Vector2(48,-90),"Studio Teknologi Hijau","528ec8",0],
		[Vector2(80,-52),"Pusat Energi Surya","e1a446",2],
		[Vector2(117,29),"Bengkel Turbin","4e9ba4",0],
		[Vector2(71,131),"Pusat Edukasi Alam","6ba25d",1],
		[Vector2(-60,141),"Pos Penjaga Hutan","b08758",0],
		[Vector2(-178,59),"Pusat Konservasi","4c9f7b",1],
		[Vector2(-187,-48),"Stasiun Pemantau Cuaca","558cb2",2],
		[Vector2(-86,27),"Pos Pantau Sungai","438e83",2],
		[Vector2(82,-16),"Bengkel Sepeda","ce8050",1],
		[Vector2(87,28),"Galeri Energi Bersih","4a92aa",0],
		[Vector2(-92,61),"Rumah Kompos","719554",1]]
	for data in daftar:
		var posisi=tempat_bangunan(data[0])
		if not is_finite(posisi.x):continue
		bangunan_baru.append(posisi)
		var gedung := Node3D.new()
		gedung.name = data[1]
		d.add_child(gedung)
		gedung.position = titik(posisi.x,posisi.y)
		var ukuran := ukuran_fasilitas(gedung)
		lokasi_fasilitas.append([data[1], posisi, data[2], Vector2(11, 8) * ukuran.x])
		var blok := func(p: Vector3, s: Vector3, c: String, padat := false):
			return d.b(p*ukuran,s*ukuran,c,padat,gedung)
		var warna: String = data[2]
		var jenis: int = data[3]
		blok.call(Vector3(0,-.29,0),Vector3(11,1.30,8),"bdcbbf")
		blok.call(Vector3(0,2.5,0),Vector3(10,4.7,7),d.PUTIH,true)
		blok.call(Vector3(0,4.95,0),Vector3(10.7,.35,7.7),warna)
		blok.call(Vector3(0,5.2,0),Vector3(10.1,.2,7.1),d.BESI)
		blok.call(Vector3(0,1.65,3.56),Vector3(1.7,3.1,.12),d.BESI)
		for x in [-3.3,3.3]:
			blok.call(Vector3(x,2.45,3.57),Vector3(2.2,1.8,.12),"8cced2").material_override=d.w.jam.jendela_bahan
			blok.call(Vector3(x,1.35,3.65),Vector3(2.5,.25,.35),warna)
		blok.call(Vector3(0,4.18,3.62),Vector3(8,.7,.16),warna)
		d.tanda(gedung.to_global(Vector3(0,4.2,3.75)*ukuran),data[1],32).visibility_range_end=66
		if jenis==0 or jenis==2:
			for x in [-2.6,0,2.6]:
				var panel=blok.call(Vector3(x,5.45,0),Vector3(2.35,.12,3.6),"356b9c")
				panel.rotation.x=.16
		else:
			for x in [-3.4,3.4]:
				d.bulat(Vector3(x,.4,4.1)*ukuran,Vector3(1.7,.9,1.0),"69ad68",gedung)
				d.bulat(Vector3(x,.85,4.1)*ukuran,Vector3.ONE*.35,"f6c866",gedung)
		if jenis==2:
			blok.call(Vector3(4.0,6.3,-1.8),Vector3(.18,2.2,.18),d.BESI)
			d.bulat(Vector3(4.0,7.5,-1.8)*ukuran,Vector3.ONE*.55,"ffc34e",gedung)
	bangun_fasilitas_tambahan()

func ukuran_fasilitas(gedung: Node3D) -> Vector3:
	for lebar in [1.18,1.12,1.06]:
		var cukup := true
		for x in [-5.5,-2.75,0.0,2.75,5.5]:
			for z in [-4.5,-2.25,0.0,2.25,4.5]:
				var titik_dunia := gedung.to_global(Vector3(x*lebar,0,z*lebar))
				var posisi := Vector2(titik_dunia.x,titik_dunia.z)
				if jarak_jalan(posisi) < 3.75 or arus_teluk.batas_air(posisi).x < 1.6:
					cukup = false
		if cukup:
			return Vector3(lebar,1.36,lebar)
	return Vector3(1.0,1.36,1.0)

func bangun_fasilitas_tambahan():
	var lokasi := [
		[Vector2(-110,20),"Pusat Uji Kualitas Air","429aab"],
		[Vector2(-175,-75),"Bengkel Guna Ulang","bb7653"],
		[Vector2(-34,-72),"Kubah Hidroponik","51916b"],
		[Vector2(65,-65),"Stasiun Penyimpan Energi","5576ab"],
		[Vector2(82,65),"Halte Listrik","c89952"],
		[Vector2(112,69),"Menara Pemantau Iklim","598d92"]
	]
	for i in lokasi.size():
		var data: Array = lokasi[i]
		var posisi := tempat_bangunan(data[0],true)
		if not is_finite(posisi.x):
			continue
		bangunan_baru.append(posisi)
		var gedung := Node3D.new()
		gedung.name = data[1]
		d.add_child(gedung)
		gedung.position = titik(posisi.x,posisi.y)
		if jarak_jalan(posisi+Vector2(0,5)) > jarak_jalan(posisi-Vector2(0,5)):
			gedung.rotation.y = PI
		bangun_gedung_tema(gedung,i,data[2])

func bangun_gedung_tema(gedung: Node3D, jenis: int, aksen: String):
	var ukuran := ukuran_fasilitas(gedung)
	lokasi_fasilitas.append([String(gedung.name), Vector2(gedung.position.x, gedung.position.z), aksen, Vector2(11, 8.6) * ukuran.x])
	var blok := func(pos: Vector3, bidang: Vector3, warna: String, padat := false):
		return d.b(pos*ukuran,bidang*ukuran,warna,padat,gedung)
	blok.call(Vector3(0,-.47,0),Vector3(11,1.27,8.6),"a9bab4")
	var tinggi := [4.55,3.55,3.1,3.8,2.65,4.55][jenis] as float
	if jenis == 4:
		for x in [-3.9,3.9]:
			for z in [-2.7,2.7]:
				blok.call(Vector3(x,1.4,z),Vector3(.27,2.8,.27),"375969",true)
		blok.call(Vector3(0,1.5,-2.76),Vector3(7.8,2.65,.19),"648e95",true)
		blok.call(Vector3(0,.65,-1.9),Vector3(5.9,.16,.74),"577f7b")
		for x in [-2.3,0,2.3]:
			blok.call(Vector3(x,.32,-1.9),Vector3(.18,.64,.44),"375969")
	else:
		var dinding := "c5ded7" if jenis == 2 else "e4e8dc"
		blok.call(Vector3(0,tinggi*.5,0),Vector3(9.6,tinggi,6.7),dinding,true)
		blok.call(Vector3(0,1.18,3.43),Vector3(1.62,2.29,.15),"345462")
		for x in [-3.05,3.05]:
			var kaca = blok.call(Vector3(x,1.65,3.43),Vector3(2.5,1.55,.13),"8dc9cf")
			kaca.material_override = d.w.jam.jendela_bahan
			blok.call(Vector3(x,.76,3.48),Vector3(2.74,.14,.23),aksen)
	blok.call(Vector3(0,tinggi+.12,0),Vector3(10.3,.28,7.4),aksen)
	blok.call(Vector3(0,tinggi-.31,3.62),Vector3(8.25,.65,.24),aksen)
	d.tanda(gedung.to_global(Vector3(0,tinggi-.28,3.79)*ukuran),gedung.name,32).visibility_range_end = 76
	match jenis:
		0:
			for x in [-3.15,3.15]:
				var tangki = blok.call(Vector3(x,tinggi+.85,-.64),Vector3.ONE,"408997")
				var bentuk := CylinderMesh.new()
				bentuk.top_radius = .92*ukuran.x
				bentuk.bottom_radius = .92*ukuran.x
				bentuk.height = 1.36*ukuran.y
				tangki.mesh = bentuk
				blok.call(Vector3(x,tinggi+.72,.05),Vector3(1.94,.17,.22),"a1cdd0")
		1:
			for x in [-3.3,0.0,3.3]:
				var atap = blok.call(Vector3(x,tinggi+.57,0),Vector3(3.05,.21,5.7),"a5b6aa")
				atap.rotation.z = -.22
			for x in [-4.1,4.1]:
				blok.call(Vector3(x,.44,4.05),Vector3(.72,.76,.62),"537d70")
		2:
			for sisi in [-1.0,1.0]:
				var atap = blok.call(Vector3(sisi*2.45,tinggi+1.0,0),Vector3(5.3,.19,7.1),"8ebbb6")
				atap.rotation.z = sisi*-.37
			for x in [-4.1,-2.15,2.15,4.1]:
				blok.call(Vector3(x,1.42,3.53),Vector3(.09,2.55,.13),"528b73")
			for x in [-3.3,3.3]:
				blok.call(Vector3(x,.34,4.1),Vector3(2.05,.52,.60),"ae815c")
				for j in 5:
					d.bulat(Vector3(x+(j-2)*.36,.68,4.1)*ukuran,Vector3(.43,.43,.4)*ukuran,"67a76d",gedung)
		3:
			for x in [-3.6,-2.1,2.1,3.6]:
				blok.call(Vector3(x,1.35,-3.35),Vector3(.95,2.18,.30),"3e616f")
				blok.call(Vector3(x,1.93,-3.51),Vector3(.63,.13,.06),"7ad8a3").material_override=d.w.jam.lampu_bahan
		4:
			for x in [-3.0,0.0,3.0]:
				var surya = blok.call(Vector3(x,tinggi+.42,-.6),Vector3(2.5,.11,2.65),"376e9b")
				surya.rotation.x = .17
		5:
			blok.call(Vector3(0,tinggi+1.2,-.5),Vector3(.24,2.4,.24),"375969")
			for x in [-1.0,1.0]:
				blok.call(Vector3(x*.55,tinggi+1.95,-.5),Vector3(1.30,.10,.10),"869e9a")
				d.bulat(Vector3(x*1.13,tinggi+1.97,-.5)*ukuran,Vector3(.40,.20,.37)*ukuran,"dfab63",gedung)

var bahan_tanah: ShaderMaterial

func bangun(dunia):
	d=dunia
	rng.seed=3108
	lintasan=Image.create(1680,1440,false,Image.FORMAT_RG8)
	for j in UTAMA:ruas(Vector2(j[0],j[1]),Vector2(j[2],j[3]),true)
	for r in RUTE:
		for i in range(1,r.size()):ruas(Vector2(r[i-1][0],r[i-1][1]),Vector2(r[i][0],r[i][1]),false)
	var permukaan=PlaneMesh.new()
	permukaan.size=UKURAN
	permukaan.subdivide_width=279
	permukaan.subdivide_depth=239
	var arr=permukaan.get_mesh_arrays()
	var v:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=arr[Mesh.ARRAY_NORMAL]
	for i in v.size():
		var q=Vector2(v[i].x,v[i].z)
		v[i].y=tinggi(q)
		if absf(v[i].y+.05)>.01 or pesisir(q)>.9:
			n[i]=Vector3(tinggi(q-Vector2.RIGHT)-tinggi(q+Vector2.RIGHT),2,tinggi(q-Vector2.DOWN)-tinggi(q+Vector2.DOWN)).normalized()
	arr[Mesh.ARRAY_VERTEX]=v
	arr[Mesh.ARRAY_NORMAL]=n
	var tanah=MeshInstance3D.new()
	tanah.mesh=ArrayMesh.new()
	tanah.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	bahan_tanah = ShaderMaterial.new()
	bahan_tanah.shader = preload("res://aset/nature/taman.gdshader")
	bahan_tanah.set_shader_parameter("lintasan", ImageTexture.create_from_image(lintasan))
	var tepi := arus_teluk.gambar_tepi()
	var area := arus_teluk.AREA
	bahan_tanah.set_shader_parameter("tepi_sungai",tepi)
	bahan_tanah.set_shader_parameter("area_sungai",Vector4(area.position.x,area.position.y,area.size.x,area.size.y))
	tanah.material_override = bahan_tanah
	d.add_child(tanah)
	tanah.create_trimesh_collision()
	arus_teluk.bangun(d,tepi)
	arus_teluk.buat_jembatan(d, ruas_jalan)
	var laut=d.b(Vector3(0,-1.6,0),Vector3(1100,.4,1100),"48bad1",false,d)
	laut.material_override=ShaderMaterial.new()
	laut.material_override.shader=preload("res://aset/nature/arus.gdshader")
	laut.material_override.set_shader_parameter("jenis",2.0)
	for i in TEMPAT.size():lokasi(i)
	bangun_fasilitas()
	for r in RUTE:
		for j in range(1,r.size()):
			var a=Vector2(r[j-1][0],r[j-1][1])
			var b=Vector2(r[j][0],r[j][1])
			var q=a.lerp(b,.5)+(b-a).normalized().orthogonal()*3.4
			if jarak_jalan(q) < 3.15 or arus_teluk.cari(q,4.3).x < 4.3:
				continue
			var p=titik(q.x,q.y)
			d.b(p+Vector3.UP*.64,Vector3(.26,1.55,.26),d.BESI)
			d.b(p+Vector3.UP*1.4,Vector3(.36,.42,.36),KREM).material_override=d.w.jam.lampu_bahan
	for i in 105:
		var a=i*TAU/105
		var q=Vector2(cos(a),sin(a))
		q=BATAS*Vector2(signf(q.x)*sqrt(absf(q.x)),signf(q.y)*sqrt(absf(q.y)))
		var skala=.3+absf(sin(a*13))*1.65
		var p=titik(q.x,q.y)
		d.bulat(p-Vector3.UP*.32,Vector3(2.4,1.6,2.7)*skala,"888879")
	for i in 3510:
		var x=rng.randf_range(-259,259)
		var z=rng.randf_range(-219,219)
		if x< -207 and absf(z+9)<11:continue
		if absf(x)<67 and absf(z)<55 or not bebas(x,z):continue
		var dekat=false
		for r in TEMPAT:
			if Vector2(x-r[0],z-r[1]).length()<24:dekat=true
		for gedung in bangunan_baru:
			if Vector2(x,z).distance_to(gedung)<9:dekat=true
		if dekat:continue
		var p=titik(x,z)
		var s=rng.randf_range(.85,1.94)
		if d.observatorium.jalur_pandang(Vector2(x,z)):continue
		if i%3==0:
			if z>60 and x<0:pinus(p,s)
			else:d.pohon(p,s)
		elif i%3==1:
			d.bulat(p,Vector3(2,1.55,1.8)*s,"549943")
			for sisi in [-1,1]:d.bulat(p+Vector3(.61*sisi,.63,0)*s,Vector3.ONE*.37*s,[KREM,"ff8464"][i%2])
		else:d.bulat(p,Vector3(1.7,1.42,1.46)*s,"939d90")
func pinus(p,s):
	if not ruang_pohon(Vector2(p.x,p.z),1.84*s):
		return
	var batang = d.b(p+Vector3.UP*s,Vector3(.53*s,2.3*s,.53*s),d.KAYU,true)
	batang.name = "BatangPohon"
	for j in 3:
		var m=d.b(p+Vector3.UP*(2+j*1.3)*s,Vector3.ONE,["206952","338258","479b5a"][j])
		m.mesh=CylinderMesh.new()
		m.mesh.radial_segments=8
		m.mesh.top_radius=.02
		m.mesh.bottom_radius=(1.84-j*.3)*s
		m.mesh.height=3.4*s
func lokasi(i):
	var a=TEMPAT[i]
	var p=titik(a[0],a[1])
	var nama=d.tanda(p+Vector3.UP*5,a[2],56)
	nama.visibility_range_end=72
	tanda.append(nama)
	var q=p+Vector3(0,0,-8)
	if i==2:q=p+Vector3(8,0,9)
	for j in 19:
		var a1=j*TAU/19
		var dasar=p+Vector3(cos(a1)*10,0,sin(a1)*10)
		if not bebas(dasar.x,dasar.z) or dasar.distance_to(q)<7:continue
		d.bulat(dasar,Vector3(1.78,1.26,1.51),"539948")
		for sisi in [-1,1]:d.bulat(dasar+Vector3(.38*sisi,.59,0),Vector3.ONE*.33,KREM if i%2 else "ff7a55")
	match i:
		8:
			d.b(Vector3(-227,.12,-2.8),Vector3(3.6,.20,4.8),d.KAYU,true,d)
			var ramp = d.b(Vector3(-227,-.018,.18),Vector3(3.6,.14,1.2),d.KAYU,true,d)
			ramp.rotation.x = .225
			for j in 18:d.b(Vector3(-227,.224,-.6-j*.26),Vector3(3.55,.011,.027),"875c3c",false,d)
			for x in [-241,-237,-234,-220,-216,-213]:
				var akar=titik(x,-15)
				if not d.pohon(akar,1.85):
					continue
				for sisi in [-1,1]:
					d.b(akar+Vector3(sisi*.75,1,0),Vector3(.3,2.75,.3),d.KAYU).rotation.z=sisi*.68
		9:
			q=p+Vector3(0,0,-9)
			d.b(q+Vector3(0,3.02,-.5),Vector3(15,6.04,7),d.PUTIH,true)
			for x in range(-5,6):
				d.b(q+Vector3(x*1.17,3.15,3.08),Vector3(1.08,4.25,.15),d.BESI).material_override=d.w.jam.jendela_bahan
			d.b(q+Vector3.UP*6.20,Vector3(16.6,.55,8.6),WARNA)
			d.bulat(q+Vector3.UP*6.48,Vector3(5.9,4.8,5.9),"528fb1")
			d.meja(p+Vector3(0,0,-2),"39cac2")
		10:
			for j in 61:
				d.b(p+Vector3(j*.72,.13,0),Vector3(.7,.18,5),d.KAYU)
				if j%5==0:
					for sisi in [-1,1]:d.b(p+Vector3(j*.72,-.6,2.38*sisi),Vector3(.4,3,.4),d.KAYU)
			for x in [5,9,13]:
				for z in [-5,5]:
					d.b(p+Vector3(x,1.85,z),Vector3(3.96,3.7,4.45),WARNA if x==9 else "cb6b36",true)
					for garis in 5:d.b(p+Vector3(x,1.85,z+1.78-garis*.89),Vector3(4.02,3.73,.14),KREM)
		11:
			for x in [-8,-4,0,4,8]:
				var m=p+Vector3(x,0,7)
				d.b(m+Vector3.UP*3.15,Vector3(3.65,6.3,3.9),d.BESI,true)
				for j in 4:d.b(m+Vector3(0,1.10+j*1.32,-1.98),Vector3(2.88,.69,.09),WARNA).material_override=d.w.jam.jendela_bahan
			d.meja(p+Vector3(0,0,2.7),"f2c94c")
		0,7:
			for sisi in [-1,1]:
				for j in 4:
					var dasar=p+Vector3(sisi*(6+j*1.6),0,-7+j*4)
					dasar.y=tinggi(Vector2(dasar.x,dasar.z))
					if i==7:pinus(dasar,1.8)
					else:d.pohon(dasar,2.35)
			for geser in [-9,9,-13,13]:
				var papan: Vector3 = titik(q.x+geser,q.z)
				if jarak_jalan(Vector2(papan.x,papan.z)) < 7.3:
					continue
				for j in 7:
					d.b(papan+Vector3(j-3,1.7,0),Vector3(.85,3.5,.3),d.KAYU)
					d.bulat(papan+Vector3(j-3,3.65,0),Vector3(1.55,1.5,2),"54ad56")
				d.b(papan+Vector3(0,1.9,.32),Vector3(5.7,1.7,.2),WARNA,true)
				d.tanda(papan+Vector3(0,2,.6),"Jalur pinus" if i else "Suaka hutan",37)
				break
		1:
			for j in range(-3,4):
				for sisi in [-1,1]:
					d.b(q+Vector3(j*1.69,2.65,sisi*3.45),Vector3(.15,5.3,.19),WARNA)
					d.b(q+Vector3(j*1.69,6.25,sisi*1.72),Vector3(.20,.19,4.23),WARNA).rotation.x=.55*sisi
					d.bulat(q+Vector3(j*1.43,.8,sisi*1.94),Vector3(1.3,1.8,1.25),"6cbc42")
			for sisi in [-1,1]:
				var kaca=d.b(q+Vector3(0,6.24,sisi*1.72),Vector3(10.15,.11,4.10),"88dedd",false,d)
				kaca.rotation.x=.55*sisi
				kaca.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				kaca.material_override.albedo_color.a=.5
				d.b(q+Vector3(0,.4,sisi*2.35),Vector3(10.15,.8,1.57),d.KAYU,true)
		2:
			d.add_child(d.observatorium)
			d.observatorium.position = q
			d.observatorium.bangun(d)
		3:
			for x in [-8,0,8]:
				var dasar=q+Vector3(x,0,0)
				d.b(dasar+Vector3.UP*3,Vector3(.48,6,.48),WARNA,true)
				for j in 9:
					var a1=j*TAU/9
					var kelopak=d.b(dasar+Vector3(sin(a1)*2,6,cos(a1)*2),Vector3(1.32,.24,3),"3669ad")
					kelopak.rotation=Vector3(.28,a1,0)
				d.bulat(dasar+Vector3.UP*6,Vector3(2,1.4,2),"ffb642")
		4,6:
			if i==4:q=p+Vector3(8,0,0)
			else:q=p+Vector3(0,0,8)
			for j in 5:
				var m=d.b(q+Vector3.UP*(1.92+j*3.84),Vector3.ONE,d.PUTIH if j%2==0 else "d45538")
				m.mesh=CylinderMesh.new()
				m.mesh.height=3.84
				m.mesh.bottom_radius=(2.6-j*.27)*1.15
				m.mesh.top_radius=(2.33-j*.27)*1.15
			d.b(q+Vector3.UP*3.8,Vector3(3.45,7.6,3.45),d.BESI,true)
			if i==4:
				posisi_menara = q
				var rotor=Node3D.new()
				d.add_child(rotor)
				rotor.position=q+Vector3(0,18,2.75)
				baling.append(rotor)
				for j in 6:
					var a1=j*TAU/6
					d.b(Vector3.UP.rotated(Vector3.BACK,a1)*4.05,Vector3(.98,6.95,.36),KREM,false,rotor).rotation.z=a1
			else:
				lampu=d.bulat(q+Vector3.UP*20.45,Vector3.ONE*3.5,KREM,d)
				lampu.material_override.emission_enabled=true
				lampu.material_override.emission=Color(KREM)
				d.b(q+Vector3.UP*22.8,Vector3(5.05,.62,5.05),"bc3932")
				sorot_mercusuar=Node3D.new()
				d.add_child(sorot_mercusuar)
				sorot_mercusuar.position=q+Vector3.UP*20.45
				var sinar=SpotLight3D.new()
				sinar.light_color=Color("ffe6a3")
				sinar.light_energy=5.0
				sinar.spot_range=75.0
				sinar.spot_angle=18.0
				sorot_mercusuar.add_child(sinar)
				var berkas=MeshInstance3D.new()
				var kerucut=CylinderMesh.new()
				kerucut.top_radius=0.1
				kerucut.bottom_radius=9.0
				kerucut.height=36.0
				berkas.mesh=kerucut
				berkas.rotation.x=PI/2.0
				berkas.position.z=-18.0
				var bahan=StandardMaterial3D.new()
				bahan.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				bahan.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				bahan.albedo_color=Color(1.0,0.88,0.56,0.18)
				bahan.cull_mode=BaseMaterial3D.CULL_DISABLED
				berkas.material_override=bahan
				berkas.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				sorot_mercusuar.add_child(berkas)
		5:
			q=p+Vector3(0,0,8)
			var kolam=d.bulat(q,Vector3(26,.46,13),"35bedc",d)
			kolam.material_override=ShaderMaterial.new()
			kolam.material_override.shader=preload("res://aset/nature/arus.gdshader")
			kolam.material_override.set_shader_parameter("jenis",1.0)
			kolam.material_override.set_shader_parameter("pusat",Vector2(q.x,q.z))
			kolam.material_override.set_shader_parameter("lebar",6.5)
			for j in 22:
				var a1=j*TAU/22
				d.bulat(q+Vector3(sin(a1)*12,0,cos(a1)*6),Vector3(1.6,1.2,1.5),"969987")
				d.bulat(q+Vector3(sin(a1)*10,.24,cos(a1)*4),Vector3(1.9,.15,1.8),"4eae69")
	for s in [-1,1]:
		d.b(p+Vector3(3.8*s,.65,0),Vector3(.18,1.3,.18),WARNA)
		d.b(p+Vector3(3.8*s,1.47,0),Vector3(.51,.42,.51),KREM).material_override=d.w.jam.lampu_bahan
func gerak(delta):
	if d.w.tahap < 13 or d.w.tahap >= 19 or menara_menyala:
		for k in baling:k.rotation.z+=delta*d.angin
	var malam: bool = d.w.jam.jam >= 16.0 or d.w.jam.jam < 4.0
	var mercusuar_aktif: bool = malam
	if lampu:lampu.material_override.emission_energy_multiplier=2.0 if mercusuar_aktif else 0.0
	if sorot_mercusuar:
		sorot_mercusuar.visible=mercusuar_aktif
		sorot_mercusuar.rotation.y+=delta*0.35
