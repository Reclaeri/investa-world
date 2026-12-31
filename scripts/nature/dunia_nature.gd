extends Node3D
var w
var jelajah=preload("res://scripts/nature/jelajah.gd").new()
var tetap:=Node3D.new()
var rotor_aset: Array[Node3D] = []
var panel_aset: Array[Node3D] = []
var konsol_baterai: Node3D
var kabinet_baterai: Node3D
var warga=[]
var berita=[]
var rumah=[]
var surya=[]
var lamp=[]
var kebun:=Node3D.new()
var taman_pot := Node3D.new()
var observatorium := preload("res://scripts/nature/observatorium.gd").new()
var pot_taman: Array[Node3D] = []
var irigasi = preload("res://scripts/nature/irigasi.gd").new()
var bangku_misi: Node3D
var bagian_bangku: Array[Node3D] = []
var posisi_bagian_bangku: Array[Vector3] = []
var fasilitas:=Node3D.new()
var kawanan=[]
var meter=[]
var pintu=[]
var rol=[]
var indikator=[]
var keluaran=Node3D.new()
var angin:=0.0
var kapal_akhir: Node3D
var mesin_pabrik: Array[Node3D] = []
var label_mesin_pabrik: Array[Label3D] = []
var stan_festival := Node3D.new()
var pesepeda: Array[Node3D] = []
var jembatan_lengkung: Array[Node3D] = []
var kursi_bangku_misi: Marker3D
var ruang_menara: Node3D
var peralatan_energi: Node3D

func pastikan_peralatan_energi() -> Node3D:
	if w.tahap < 19: return null
	if not is_instance_valid(peralatan_energi):
		peralatan_energi = preload("res://scripts/nature/aset_energi.gd").new()
		add_child(peralatan_energi)
		peralatan_energi.bangun(self)
	return peralatan_energi

func perbarui_peralatan_energi():
	if w.tahap < 19:
		if is_instance_valid(peralatan_energi): peralatan_energi.hide()
		return
	var alat := pastikan_peralatan_energi()
	if alat: alat.sinkron(w.tahap)


func pastikan_menara() -> Node3D:
	if not is_instance_valid(ruang_menara):
		ruang_menara = preload("res://scripts/nature/menara_roda_gigi_3d.gd").new()
		add_child(ruang_menara)
		ruang_menara.position = jelajah.posisi_menara
		ruang_menara.rotation.y = PI
		ruang_menara.bangun(self)
	return ruang_menara

func kapal_sandar() -> Node3D:
	if not is_instance_valid(kapal_akhir):
		kapal_akhir = preload("res://aset/nature/kapal_pesisir.tscn").instantiate()
		add_child(kapal_akhir)
		kapal_akhir.position = Vector3(271,-1.15,5.2)
		kapal_akhir.rotation.y = PI / 2.0
	return kapal_akhir

func bangun_festival():
	add_child(stan_festival)
	stan_festival.hide()
	for i in 3:
		var p := Vector3(-31.0 + i * 3.8,0,12.6)
		for sisi in [-1,1]:
			b(p+Vector3(sisi*1.25,1.3,0),Vector3(.10,2.6,.12),"6e594a",false,stan_festival)
		b(p+Vector3(0,.78,0),Vector3(2.45,.18,.9),"c3935a",false,stan_festival)
		b(p+Vector3(0,.35,0),Vector3(2.44,.7,.12),"f4d29a",false,stan_festival)
		for j in 6:
			var panel = b(p+Vector3((j-2.5)*.43,2.4,.17),Vector3(.43,.10,1.28),
				["74a785","f7e6be"][(i+j)%2],false,stan_festival)
			panel.rotation.x = .22
		for j in 3:
			bulat(p+Vector3((j-1)*.51,1.0,.25),Vector3(.32,.28,.34),
				["e5ac42","74a85b","ee815e"][j],stan_festival)
		var nama = tanda(p+Vector3(0,2.73,.12),["Hasil kebun","Festival Hijau","Daur ulang"][i],36)
		nama.reparent(stan_festival)
const PUTIH="fff2d6"
const BESI="244861"
const KAYU="aa6740"
const PUSAT=[[-36,-12,"Eco Recycling","269c78"],[0,-36,"Digital Innovation","477fd1"],[36,-12,"Renewable Energy","dc8342"]]
func v(x,y,z):return Vector3(x,y,z)
func b(p,s,c,padat=false,induk=tetap):
	return w.balok(p,s,Color(c),padat,induk)
func bulat(p,s,c,induk=tetap):
	var m=b(p,Vector3.ONE,c,false,induk)
	m.mesh=SphereMesh.new()
	m.mesh.radial_segments=9
	m.mesh.rings=4
	m.scale=s
	return m
func tanda(p,isi,u=45):
	var l=Label3D.new()
	add_child(l)
	l.position=p
	l.text=isi
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size=u
	l.pixel_size=0.01
	l.outline_size=12
	l.visibility_range_end=42
	return l
func pohon(p: Vector3,s: float,induk=tetap) -> bool:
	if not jelajah.ruang_pohon(Vector2(p.x,p.z),2.22*s):
		return false
	var batang = b(p+Vector3.UP*s,v(.45*s,2*s,.45*s),KAYU,true,induk)
	batang.name = "BatangPohon"
	for i in 3:
		bulat(p+v(cos(i*2)*.65,2.2+i*.54,sin(i*2)*.7)*s,v(2.9,2.7,2.9)*s,["368456","54a443","86c34a"][i],induk)
	return true

func jembatan_sungai(x: float):
	var jembatan := Node3D.new()
	add_child(jembatan)
	jembatan.position = v(x,0,19)
	dek_lengkung(jembatan,8.0,.22)

func tinggi_dek(z: float, setengah: float, dasar: float, puncak: float) -> float:
	return dasar+puncak*(.5+.5*cos(PI*clampf(z/setengah,-1.0,1.0)))

func dek_lengkung(induk: Node3D, panjang: float, dasar: float):
	var setengah := panjang*.5
	var puncak := minf(1.35,panjang*.103)
	induk.set_meta("profil_dek",Vector3(setengah,dasar,puncak))
	jembatan_lengkung.append(induk)
	ramp_jembatan(induk,Vector3.ZERO,setengah,dasar)
	var lantai := SurfaceTool.new()
	lantai.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mata := ceili(panjang/.72)
	for i in mata:
		var a := lerpf(-setengah,setengah,float(i)/mata)
		var z := lerpf(-setengah,setengah,float(i+1)/mata)
		var ya := tinggi_dek(a,setengah,dasar,puncak)
		var yz := tinggi_dek(z,setengah,dasar,puncak)
		var titik := [v(-3,ya,a),v(3,ya,a),v(-3,yz,z),v(3,yz,z)]
		for id in [0,1,2,1,3,2]:
			lantai.add_vertex(titik[id])
		var tengah := (a+z)*.5
		var tinggi := (ya+yz)*.5
		var kemiringan := -atan2(yz-ya,z-a)
		for sisi in [-1,1]:
			var tepi: float = sisi*3.045
			var lis := b(v(tepi,tinggi-.10,tengah),v(.17,.26,z-a+.04),"82988f",false,induk) as Node3D
			lis.rotation.x = kemiringan
		if i%2 == 0:
			var nat := b(v(0,tinggi+.018,tengah),v(5.9,.014,.035),"8aa3a1",false,induk) as Node3D
			nat.rotation.x = kemiringan
	lantai.generate_normals()
	var dek := MeshInstance3D.new()
	dek.name = "DekLengkung"
	dek.mesh = lantai.commit()
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = Color("c3d0c8")
	dek.material_override = bahan
	induk.add_child(dek)
	dek.create_trimesh_collision()
	var bentang := ceili(panjang/1.55)
	for i in bentang:
		var a := lerpf(-setengah,setengah,float(i)/bentang)
		var akhir := lerpf(-setengah,setengah,float(i+1)/bentang)
		var ya := tinggi_dek(a,setengah,dasar,puncak)
		var yb := tinggi_dek(akhir,setengah,dasar,puncak)
		for sisi in [-1,1]:
			var segmen := Node3D.new()
			induk.add_child(segmen)
			segmen.position = v(sisi*3.09,(ya+yb)*.5,(a+akhir)*.5)
			segmen.rotation.x = -atan2(yb-ya,akhir-a)
			rel_pagar(segmen,Vector3.ZERO,Vector2(akhir-a,yb-ya).length()+.04,false)
	for i in bentang+1:
		var z := lerpf(-setengah,setengah,float(i)/bentang)
		var y := tinggi_dek(z,setengah,dasar,puncak)
		for sisi in [-1,1]:
			buat_tiang_pagar(induk,v(sisi*3.09,y,z))

func ramp_jembatan(induk: Node3D, p: Vector3, tepi: float, tinggi: float):
	const PANJANG := 2.2
	for sisi in [-1,1]:
		var ujung := induk.to_global(p+Vector3(0,0,sisi*(tepi+PANJANG)))
		var permukaan: float = jelajah.tinggi(Vector2(ujung.x,ujung.z)) - induk.global_position.y
		var turun := tinggi-permukaan
		var tengah := p+Vector3(0,(tinggi+permukaan)*.5-.085,sisi*(tepi+PANJANG*.5))
		var ramp := b(tengah,v(5.9,.16,Vector2(PANJANG,turun).length()),"b9c8bf",true,induk) as Node3D
		ramp.rotation.x = sisi*atan2(turun,PANJANG)

func rel_pagar(induk: Node3D, p: Vector3, panjang: float, pakai_tiang := true):
	b(p+Vector3.UP*.88,v(.14,.14,panjang),"426c78",false,induk)
	b(p+Vector3.UP*.40,v(.10,.10,panjang),"78a4a7",false,induk)
	if pakai_tiang:
		var sela := maxi(1,ceili(panjang/2.0))
		for i in sela+1:
			buat_tiang_pagar(induk,p+Vector3(0,0,lerpf(-panjang*.5,panjang*.5,float(i)/sela)))
	var badan_pagar := StaticBody3D.new()
	badan_pagar.name = "PagarPadat"
	induk.add_child(badan_pagar)
	badan_pagar.position = p+Vector3.UP*1.25
	var benturan := CollisionShape3D.new()
	var kotak := BoxShape3D.new()
	kotak.size = v(.21,2.65,panjang)
	benturan.shape = kotak
	badan_pagar.add_child(benturan)

func buat_tiang_pagar(induk: Node3D, titik: Vector3):
	b(titik+Vector3.UP*.48,v(.20,.98,.20),"e2e7d7",false,induk)
	bulat(titik+Vector3.UP*1.02,Vector3.ONE*.24,"e6b95d",induk)

func pagar_sungai():
	for sisi in [-1,1]:
		for rentang in [Vector2(-44,-39.08),Vector2(-32.92,-3.08),Vector2(3.08,4)]:
			var bagian := Node3D.new()
			add_child(bagian)
			bagian.position = v((rentang.x+rentang.y)*.5,0,19.0+sisi*3.55)
			bagian.rotation.y = PI*.5
			rel_pagar(bagian,Vector3.ZERO,rentang.y-rentang.x)

func hias_tepi_air():
	# Bebatuan dan tanaman mengikuti tepi danau dan sungai.
	for i in 20:
		var a=i*TAU/20.0
		var x=-54.0+10.2*cos(a)
		var z=19.0+9.7*sin(a)
		if absf(x+36.0)<4.5 or jelajah.arus_teluk.cari(Vector2(x,z),4.5).x < 4.5:continue
		var y=jelajah.tinggi(Vector2(x,z))
		bulat(v(x,y+.16,z),v(1.4,.55,1.1),"98a69a",self)
		if i%2==0:
			bulat(v(x,y+.42,z),v(1.0,.8,1.0),"57a76c",self)
			bulat(v(x,y+.84,z),Vector3.ONE*.3,["f2c75c","f49785","ecdfbd"][i%3],self)
	for sisi in [-1,1]:
		for x in range(-44,5,3):
			if absf(x+36.0)<4.5 or absf(x)<4.5:continue
			var z=19.0+sisi*4.5
			bulat(v(x,.12,z),v(1.05,.45,.9),"99aaa0",self)
			bulat(v(x+1,.35,z+sisi*.55),v(.8,.65,.8),"54a36c",self)
			bulat(v(x+1,.68,z+sisi*.55),Vector3.ONE*.25,"f2c75c",self)
	for x in range(-259,-213,5):
		for z in [-18.5,-1.5]:
			hias_tepi_terbuka(Vector2(x,z),x)
	for i in 9:
		var sudut := lerpf(.42,PI*.87,float(i)/8.0)
		var p := Vector2(-54,19)+Vector2(cos(sudut)*11.3,sin(sudut)*10.8)
		hias_tepi_terbuka(p,i)

func hias_tepi_terbuka(p: Vector2, variasi: int):
	if jelajah.jarak_jalan(p) < 5.1 or jelajah.pesisir(p) > .95:
		return
	var lokasi: Vector3 = jelajah.titik(p.x,p.y)
	var batu = bulat(lokasi+v(-.26,.17,.14),v(1.18,.64,.86),"82938b")
	batu.rotation.y = variasi*.71
	for j in 4:
		var x := .19+.19*(j%2)
		var z := .19*(j-1.5)
		var tinggi := .46+posmod(variasi+j,4)*.13
		var tangkai := b(lokasi+v(x,tinggi*.5,z),v(.055,tinggi,.056),"578849") as Node3D
		tangkai.rotation.z = (j-1.5)*.13
		if posmod(variasi+j,3) == 0:
			bulat(lokasi+v(x-.06,tinggi,z),v(.09,.20,.09),"a06c4b")
	if posmod(variasi,3) != 0:
		return
	var semak := lokasi+Vector3(-.67,.24,-.45)
	bulat(semak,v(.92,.63,.78),"3c926e")
	for j in 3:
		bulat(semak+v(cos(j*TAU/3.0)*.24,.29,sin(j*TAU/3.0)*.21),Vector3.ONE*.16,
			["f2c86c","e5aac0","a9ccc4"][j])

func aula(x,z,judul,warna):
	var p=v(x,0,z)
	var atap=Node3D.new()
	add_child(atap)
	rumah.append([p,atap])
	for sisi in [-1,1]:
		var daun=Node3D.new()
		atap.add_child(daun)
		daun.position=p+v(sisi*1.49,0,7)
		b(v(0,2.68,0),v(2.95,5.35,.16),BESI,false,daun)
		b(v(0,3,.12),v(2.67,4,.09),"72b8c8",false,daun)
		b(v(-sisi*1.12,1.4,.27),v(.1,.84,.12),PUTIH,false,daun)
		pintu.append([daun,p,sisi])
	b(p+v(0,.08,0),v(20,.16,14),"d3dcce")
	b(p+v(0,3,-7),v(20,6,.35),PUTIH,true)
	for s in [-1,1]:
		b(p+v(10*s,3,0),v(.35,6,14),PUTIH,true)
		b(p+v(6.5*s,3,7),v(7,6,.4),warna,true,atap)
		for j in 3:
			b(p+v(s*(4.4+j*2.1),3,7.25),v(1.8,2.7,.12),BESI,false,atap).material_override=w.jam.jendela_bahan
			b(p+v(s*(4.4+j*2.1),.65,7.5),v(1.75,1,1),KAYU,false,atap)
			bulat(p+v(s*(4.4+j*2.1),1.22,7.5),v(2,1,1),"54b852",atap)
		for j in 6:
			b(p+v(10.2*s,3,j*2-5),v(.1,3,1.75),BESI).material_override=w.jam.jendela_bahan
		b(p+v(3*s,3,7.4),v(.37,6,.5),PUTIH,false,atap)
		b(p+v(s*7,1,-5),v(4,2,1.6),BESI,true)
		for j in 4:b(p+v(s*7,.45+j*.45,-4.17),v(3.65,.32,.1),warna)
	# Tingkat atas menambah volume tanpa mempersempit akses di sekeliling aula.
	b(p+v(0,7.78,-7),v(20,3.6,.35),PUTIH,true,atap)
	for sisi in [-1,1]:
		b(p+v(sisi*10,7.78,0),v(.35,3.6,14),PUTIH,true,atap)
	b(p+v(0,7.78,7),v(20,3.6,.35),warna,true,atap)
	for kolom in range(-4,5):
		var kaca = b(p+v(kolom*2.12,7.96,7.20),v(1.65,1.66,.11),BESI,false,atap)
		kaca.material_override = w.jam.jendela_bahan
	b(p+v(0,9.62,0),v(23,.50,16),BESI,false,atap)
	b(p+v(0,10.00,0),v(21.6,.42,14.8),warna,false,atap)
	b(p+v(0,6.6,8),v(11.4,.45,4.1),PUTIH,false,atap)
	tanda(p+v(0,10.51,7.7),judul,72)
	w.jam.lampu(p+v(0,4,0),14)
func detail_aula(p: Vector3, warna: String):
	# Pondasi, kusen dan pencahayaan membuat tiap pusat terasa seperti bangunan.
	for sisi in [-1,1]:
		b(p+v(sisi*10.2,.10,0),v(.28,.20,14.5),"8c9e9b")
		b(p+v(0,.10,sisi*7.1),v(20.4,.20,.26),"8c9e9b")
	b(p+v(0,.39,7.15),v(4.4,.12,1.1),"bdc8c2")
	for sisi in [-1,1]:
		b(p+v(sisi*10.0,3,7.18),v(.28,6,.34),"668187")
		b(p+v(sisi*3.0,2.8,7.3),v(.16,5.4,.16),"d8e6dd")
		for j in 3:
			var x=sisi*(4.4+j*2.1)
			b(p+v(x,3,7.34),v(.08,2.8,.08),"d4e4e0")
			b(p+v(x,3,7.34),v(1.8,.08,.08),"d4e4e0")
			b(p+v(x,1.32,7.48),v(1.7,.1,.12),"775343")
		b(p+v(sisi*8.3,4.8,7.4),v(.5,.22,.18),"f6dc9a").material_override.emission_enabled=true
	# Rangka atap dan panel peringatan di dekat pintu.
	b(p+v(0,5.75,7.52),v(19.7,.13,.14),"e5eee6")
	b(p+v(3.65,1.5,7.5),v(.55,.65,.12),"365962")
	b(p+v(3.65,1.52,7.58),v(.36,.4,.05),warna)

	# Kusen jendela samping agar kaca tampak menyatu dengan dinding.
	for sisi in [-1,1]:
		for j in 6:
			var z = j*2-5
			for y in [1.48,3.0,4.52]:b(p+v(sisi*10.26,y,z),v(.12,.1,1.9),"5d7d92")
			for dz in [-.9,.9]:b(p+v(sisi*10.26,3,z+dz),v(.12,3.14,.1),"5d7d92")

func detail_panel(panel: Node3D):
	# Struktur ini mengikuti rotasi panel ketika pemain mengubah sudutnya.
	for sisi in [-1,1]:
		b(v(sisi*3,.08,0),v(.15,.15,4.2),"c5d6d6",false,panel)
		b(v(0,.08,sisi*2),v(6,.15,.14),"a9bec2",false,panel)
	for x in range(-5,6):
		b(v(x*.5,.10,0),v(.018,.015,3.9),"9ec7d3",false,panel)
	for z in [-1.5,-.5,.5,1.5]:
		b(v(0,.10,z),v(5.9,.015,.022),"8ab5c3",false,panel)

func meja(p,warna):
	b(p+v(0,.65,0),v(3,1.3,1.4),BESI,true)
	b(p+v(0,1.35,0),v(3.3,.14,1.55),PUTIH)
	b(p+v(0,1.92,-.2),v(1.85,1.12,.2),BESI)
	b(p+v(0,1.94,-.08),v(1.66,.93,.06),warna)
	for i in 4:b(p+v(i*.28-.42,1.46,.42),v(.23,.06,.32),warna)
func bangun(d):
	w=d
	for n in [tetap,kebun,fasilitas]:add_child(n)
	jelajah.bangun(self)
	add_child(irigasi)
	irigasi.bangun(self)
	bangun_festival()
	for p in PUSAT:
		aula(p[0],p[1],p[2],p[3])
		detail_aula(v(p[0],0,p[1]),p[3])
	for x in [-41,-31,31,41]:meja(v(x,0,-13),"54d4cc")
	for x in [-6,0,6]:meja(v(x,0,-38),"66cfee")
	for x in [-15,15,46]:
		var p=v(x,0,5)
		b(p+v(0,2,0),v(7,3.2,.34),BESI,true)
		berita.append(tanda(p+v(0,2,.3),"Festival • 9 Mei\nDermaga?",38))
	for x in [-55,-20,24,62]:
		for z in [5,27,-22]:
			var tepi: float = 29.1 if x == -55 and z == 27 else z
			var p: Vector3 = jelajah.titik(x,tepi)
			b(p+Vector3.UP*2.0,v(.18,4,.18),BESI,true)
			b(p+Vector3.UP*4.0,v(1,.6,1),PUTIH).material_override=w.jam.lampu_bahan
			b(p+Vector3.UP*4.45,v(1.6,.18,1.3),BESI).rotation.z=.12
			w.jam.lampu(p+Vector3.UP*3.8)
	# Monumen roda dan tunas
	b(v(0,.48,6),v(4,1,3),BESI,true)
	for i in 16:
		var a=i*TAU/16
		b(v(1.7*sin(a),3+1.7*cos(a),6),v(.72,.56 if i%2 else 1,.55),"e9ac36").rotation.z=-a
	for s in [-1,1]:bulat(v(s*.48,3,6),v(.82,1.95,.54),"4abb79").rotation.z=-s*.76
	tanda(v(0,6,6),"Innovation & Nature",62)
	tanda(v(0,3,1),"← Daur ulang       Lab ↑       Energi →",36)
	w.gerbang(v(-12,0,25),0,"Main Plaza")
	for x in [14,26,46]:
		b(v(x,2.05,20),v(7.15,4.1,5.85),PUTIH,true)
		for s in [-1,1]:
			b(v(x,4.75,20+s*1.73),v(9.15,.35,4.55),"bf5734").rotation.x=s*.54
			b(v(x+s*2.32,2.15,22.98),v(1.35,1.52,.13),BESI).material_override=w.jam.jendela_bahan
		b(v(x,1.14,23.0),v(1.5,2.28,.17),KAYU)
		lamp.append(b(v(x,3,24),v(.84,.84,.84),BESI,false,self))
		b(v(x,1.5,24),v(.16,3,.16),BESI)
	tanda(v(25,6,26),"Kampung Hijau")
	hias_tepi_air()
	jembatan_sungai(-36.0)
	pagar_sungai()
	tanda(v(-36,5,25),"Konservasi Alam")
	for x in [26,36,46]:
		var turbin=preload("res://scripts/nature/aset_misi.gd").buat(self,
			"Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Wind_Turbine/01_Wind_Turbine.glb",
			v(x,0,-32), 6.0)
		var poros=turbin.find_child("Turbine_Rotor_Pivot",true,false) as Node3D
		if poros:
			rotor_aset.append(poros)
		b(v(x,5,-32),v(.7,10,.7),PUTIH,true,self).hide()

	var puncak=jelajah.titik(110,-89)
	meter.append(tanda(puncak+v(0,3.6,-3),"Panel kotor",34))
	meter.append(tanda(jelajah.titik(159,-5.5)+v(0,3.6,0),"Generator mati",34))
	var stasiun=puncak+v(0,0,-3.2)
	b(stasiun+v(0,.85,0),v(.44,1.7,.44),BESI,true)
	var sel=b(stasiun+v(0,1.85,0),v(6,.18,4),"88674a",false,self)
	sel.rotation.x=.34
	surya.append(sel)
	detail_panel(sel)
	for i in 5:b(v(-2+i,.096,0),v(.035,.012,4),PUTIH,false,sel)
	for i in 3:b(v(0,.096,i-1),v(6,.012,.035),PUTIH,false,sel)
	meja(jelajah.titik(159,-5.5),"efae28")
	for x in [51,58]:
		for z in [-9,-16,-23]:
			var panel=preload("res://scripts/nature/aset_misi.gd").buat(self,
				"Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Solar_Panel/01_Interactive_Solar_Panel_Station.glb",
				v(x,0,z), 2.5)
			var engsel=panel.find_child("Solar_Panel_Hinge",true,false) as Node3D
			if engsel:panel_aset.append(engsel)

	for i in 3:
		var p=v(-51+i*3,0,-4)
		b(p+Vector3.UP,v(2,2,2),["39975a","efaa29","5386cc"][i],true)
		b(p+v(0,2,0),v(2.2,.24,2.2),BESI)
	add_child(keluaran)
	for i in 12:rol.append(b(v(-41,.98,-11+i*.37),v(2,.2,.32),BESI,false,self))
	for sisi in [-1,1]:
		b(v(-41+sisi*1.1,.61,-9.1),v(.24,1.2,4.5),"efa728")
		b(v(-31+sisi*1.4,1.0,-12),v(.35,2,2),"318575")
	for i in 3:
		b(v(-32+i,.5,-11),v(.86,.94,.84),["ebb14a","55924b","9b6649"][i],false,keluaran)
	for x in [-41,-31,31,41]:
		indikator.append(b(v(x,2.44,-12.92),v(.42,.22,.26),"5ff692",false,self))
	for x in [18,23,28]:
		for j in 3:
			b(v(x,.19,12+j*1.3),v(4,.45,1),"875937")
			for i in 5:bulat(v(x+i*.72-1.44,.56,12+j*1.3),v(.65,.83,.62),"76b04b")
	jembatan_sungai(0.0)
	add_child(taman_pot)
	taman_pot.hide()
	for i in 2 + w.jenjang:
		var pot = preload("res://scripts/nature/pot_tanam.gd").new()
		taman_pot.add_child(pot)
		pot.position = Vector3(-20 + (i - (1 + w.jenjang) * .5) * 1.65, 0, 10.7)
		pot.bangun(i)
		pot_taman.append(pot)
	for x in [-23,-17]:
		for z in [8,10]:pohon(v(x,0,z),.75,kebun)
	for x in [-24,-16]:
		var bangku=preload("res://scripts/nature/aset_misi.gd").buat(self if x == -24 else fasilitas,"Investakidz_Recycling_Workshop/08_Modular_Park_Bench.glb",v(x,0,6),2.0)
		if bangku:
			if x == -24:
				kursi_bangku_misi = preload("res://scripts/inti/duduk.gd").tandai(bangku,Vector3(0,.11,.04),0.0)
				bangku_misi = bangku
				for nama in ["Bench_Leg_Left", "Bench_Leg_Right", "Bench_Seat", "Bench_Backrest"]:
					var bagian := bangku.find_child(nama, true, false) as Node3D
					bagian_bangku.append(bagian)
					posisi_bagian_bangku.append(bagian.position)
			else:
				preload("res://scripts/inti/duduk.gd").bangku_bersama(bangku,Vector3(0,.11,.04),0.0,.30,2)
		if bangku==null:
			for s in [-1,1]:b(v(x+s,.32,6),v(.25,.64,.6),BESI,false,fasilitas)
			for j in 3:b(v(x,.68,5.7+j*.3),v(3,.15,.26),KAYU,false,fasilitas)
	var rng=RandomNumberGenerator.new()
	rng.seed=418
	for i in 570:
		var x=rng.randf_range(-65,65)
		var z=rng.randf_range(-54,54)
		if not jelajah.bebas(x,z) or (abs(x)<14 and z<15 and z>0) or abs(x)<5 or abs(abs(x)-36)<5 or abs(z)<5 or abs(z-32)<5:continue
		if z<0 and (abs(x)<12 or abs(x)>23):continue
		if z>0 and z<29 and (x>0 or x< -13):continue
		var p=v(x,0,z)
		if i%4==0:pohon(p,rng.randf_range(.7,1.75))
		else:
			bulat(p,v(1.8,1.4,1.7),"509839")
			for j in 4:bulat(p+v(cos(j)*.55,.52,sin(j)*.55),v(.3,.28,.3),["f98975","ffce41",PUTIH][j%3])
	var model_misi = {
		"Eco Engineer": ["Eco_Engineer_3D.glb", 1.22],
		"Digital Guardian": ["Digital_Guardian_3D.glb", 1.24],
		"Engineer Volt": ["Engineer_Volt_3D.glb", 1.2],
		"Peneliti": ["Peneliti_3D.glb", 1.25]}
	for data in [[-6,0,"Eco Engineer","35ae68"],[4,-26,"Digital Guardian","347fca"],[32,2,"Engineer Volt","e99839"],[6,-34,"Peneliti","56afc7"],[-11,3,"Pemandu","db5872"],[-20,4,"Penjaga taman","32bb84"],[24,30,"Warga","df9342"],[40,-23,"Teknisi","549adb"],[-33,-2,"Petugas","65c980"]]:
		var orang=penduduk(Color(data[3]))
		add_child(orang)
		if model_misi.has(data[2]):
			var model: Array = model_misi[data[2]]
			preload("res://scripts/inti/model_warga.gd").pasang_aset(orang, "res://aset/karakter/" + model[0], model[1], false, true)
		else:
			preload("res://scripts/inti/model_warga.gd").pasang(orang, warga.size(), 1.2, true, true)
		orang.position=v(data[0],0,data[1])
		var nama=tanda(orang.position+Vector3.UP*2.7,data[2],28)
		warga.append([orang,nama,orang.position])
	rumput(rng)
	warga[3][2] = observatorium.to_global(observatorium.PENELITI)
	var bibit=jelajah.titik(-95,-104)
	for i in 3:
		var q=bibit+v(2+i*.85,.4,-2)
		b(q,v(.82,.8,.85),KAYU)
		bulat(q+v(0,.56,0),v(.75,.88,.7),"89bb3a")
	var peti=jelajah.titik(228,0)
	for i in 3:
		b(peti+v(i-1,.56,-2),v(.94,.88,1),BESI)
		b(peti+v(i-1,.99,-2),v(.99,.12,1.06),"e9b545")
	meja(jelajah.titik(0,133)+v(0,0,3.6),"ffc144")
	detail()
	detail_fasilitas()
	pasang_aset_misi()
	hias_jalur_jelajah()
	bangun_pesepeda()
	preload("res://scripts/inti/optimasi.gd").gabung(tetap)

func tinggi_jalur_sepeda(p: Vector2) -> float:
	var tinggi := jelajah.tinggi(p)
	for jembatan in jembatan_lengkung:
		var lokal := jembatan.to_local(Vector3(p.x,0,p.y))
		var profil: Vector3 = jembatan.get_meta("profil_dek")
		if absf(lokal.x) >= 3.0 or absf(lokal.z) > profil.x+2.2:
			continue
		if absf(lokal.z) <= profil.x:
			return jembatan.position.y+tinggi_dek(lokal.z,profil.x,profil.y,profil.z)
		var ujung := jembatan.to_global(Vector3(lokal.x,0,signf(lokal.z)*(profil.x+2.2)))
		return lerpf(jembatan.position.y+profil.y,jelajah.tinggi(Vector2(ujung.x,ujung.z)),(absf(lokal.z)-profil.x)/2.2)
	return tinggi

func bangun_pesepeda():
	var Sepeda := preload("res://scripts/nature/sepeda_npc.gd")
	var selatan := PackedVector2Array([Vector2(-36,0),Vector2(-36,32),Vector2(36,32),Vector2(36,0)])
	var luar := PackedVector2Array()
	for koordinat in jelajah.RUTE[0].slice(3,-1):
		luar.append(Vector2(koordinat[0],koordinat[1]))
	for i in 5:
		var sepeda := Sepeda.new()
		add_child(sepeda)
		sepeda.bangun(self,selatan if i<3 else luar,[.09,.43,.75,.19,.64][i],4.7+i*.19,
			["347e95","df8b4d","57915e","af677e","5a78b3"][i])
		pesepeda.append(sepeda)

func hias_jalur_jelajah():
	for asal in [Vector2(-57,38),Vector2(-20,38),Vector2(19,39),Vector2(54,38),Vector2(85,11),
			Vector2(-107,-22),Vector2(-119,55),Vector2(136,58),Vector2(-81,39),Vector2(66,55)]:
		if jelajah.jarak_jalan(asal) < 4.9 or not jelajah.bebas(asal.x,asal.y):
			continue
		if jelajah.bangunan_baru.any(func(p: Vector2): return p.distance_to(asal)<9.0):
			continue
		var p: Vector3 = jelajah.titik(asal.x,asal.y)
		# Tempat istirahat dan petak tanaman penyerbuk berada di luar badan jalan.
		b(p+v(0,.07,0),v(4.0,.16,2.35),"9aaea5")
		b(p+v(0,.61,-.52),v(2.4,.16,.73),"54837d")
		preload("res://scripts/inti/duduk.gd").bangku_bersama(tetap,p+v(0,.08,-.52),0.0,.58,int(asal.x))
		for sisi in [-1,1]:
			b(p+v(sisi*.84,.30,-.52),v(.17,.56,.61),"354f59")
			bulat(p+v(sisi*1.49,.27,.48),v(.74,.59,.77),"738c87")
			bulat(p+v(sisi*1.49,.64,.48),v(.68,.54,.72),"669c56")
			for i in 3:
				var offset := Vector3(cos(i*TAU/3.0)*.21,.84,.48+sin(i*TAU/3.0)*.2)
				bulat(p+v(sisi*1.49,0,0)+offset,Vector3.ONE*.15,["eda96a","f4d582","d696a5"][i])

func _process(delta):
	if not w or not w.pemain:return
	meter[0].text="Panel kotor" if w.tahap<17 else ("Surya • 4 unit" if w.jam.jam>=6 and w.jam.jam<18 else "Surya • malam")
	meter[1].text="Generator mati" if w.tahap<19 else "Turbin • 6 unit"
	jelajah.gerak(delta)
	for sepeda in pesepeda:
		sepeda.perbarui(delta)
	for data in pintu:
		var rel=w.pemain.position-data[1]
		var buka=absf(rel.z-7)<5 and absf(rel.x)<5
		data[0].position.x=move_toward(data[0].position.x,data[1].x+data[2]*(4.6 if buka else 1.49),delta*11)
	for i in rol.size():rol[i].position.z=-11+fposmod(i*.37+w.t*1.25,4.44)
	for i in indikator.size():
		indikator[i].visible=sin(w.t*3+i)>0
	keluaran.visible=w.tahap==4
	for r in rumah:
		var p=w.pemain.position-r[0]
		r[1].visible=abs(p.x)>10 or abs(p.z)>7
	for i in kawanan.size():
		var a=i+w.t*.48
		kawanan[i].position=v(-49+cos(a)*6,jelajah.arus_teluk.TINGGI_AIR+.29+sin(a*3)*.055,19+sin(a)*4)
		kawanan[i].rotation.y=-a
	angin=move_toward(angin,1.6 if w.tahap>=19 else 0.55,delta*.65)
	for poros in rotor_aset:
		poros.rotate_object_local(Vector3.BACK, delta * angin)
	for engsel in panel_aset:
		engsel.rotation.x = move_toward(engsel.rotation.x, w.kemiringan - .34, delta * .35)
	for i in warga.size():
		var data=warga[i]
		var a=w.t*.63+i
		var gerak=sin(a)*3 if i>=4 else 0.0
		data[0].position=data[2]+v(gerak,abs(sin(a*6))*.055,0)
		if i >= 4:
			data[0].rotation.y = -signf(cos(a)) * 1.57
		elif data[0].global_position.distance_squared_to(w.pemain.global_position) > 49.0:
			data[0].rotation.y = PI + sin(a) * .28
		else:
			preload("res://scripts/inti/model_warga.gd").hadap_pemain(data[0], w.pemain, delta)
		for j in 4:data[0].get_child(j).rotation.x=sin(a*7)*(.48 if i>=4 else .08)*(1 if j in [0,3] else -1)
		data[1].position=data[0].position+Vector3.UP*2.7

func penduduk(cat):
	var n=Node3D.new()
	for i in 4:
		var kaki=i<2
		var sendi=Node3D.new()
		n.add_child(sendi)
		sendi.position=v((-1 if i%2 else 1)*(.18 if kaki else .43),.65 if kaki else 1.21,0)
		b(v(0,-.26,0),v(.23,.51,.29),BESI if kaki else cat,false,sendi)
		bulat(v(0,-.5,0),v(.29,.27,.4),BESI if kaki else "efa779",sendi)
	b(v(0,.94,0),v(.69,.72,.46),cat,false,n)
	bulat(v(0,1.65,0),Vector3.ONE*.86,"f4b780",n)
	bulat(v(0,1.86,.08),v(.92,.63,.86),"583625",n)
	bulat(v(0,2,0),v(1.12,.14,1.12),cat,n)
	for s in [-1,1]:bulat(v(.14*s,1.65,-.4),Vector3.ONE*.095,BESI,n)
	b(v(0,1.52,-.412),v(.14,.034,.025),BESI,false,n)
	return n

func detail():
	for i in 4:
		var bebek=Node3D.new()
		add_child(bebek)
		kawanan.append(bebek)
		bulat(Vector3.ZERO,v(1,.58,.6),PUTIH,bebek)
		bulat(v(.34,.29,0),Vector3.ONE*.48,PUTIH,bebek)
		b(v(.61,.26,0),v(.24,.12,.18),"f79835",false,bebek)
		for s in [-1,1]:bulat(v(.44,.32,.19*s),Vector3.ONE*.07,BESI,bebek)
	for p in PUSAT:
		var x=p[0]
		var z=p[1]
		for i in range(-4,5):
			b(v(x+i*2,2.9,z-6.7),v(1.87,5.3,.11),"cce4e1" if i%2 else "a8cfcd")
		b(v(x,3,z-6.5),v(8,3.3,.2),BESI)
		for j in 7:b(v(x-3+j,1.8+j*.14,z-6.3),v(.68,.46+j*.3,.12),p[3])
		for s in [-1,1]:
			b(v(x+s*9.35,2,z+1),v(1,4,6),KAYU,true)
			for j in 4:
				for i in 9:b(v(x+s*8.8,.58+j*.92,z-1.4+i*.6),v(.43,.69,.53),[PUTIH,p[3],BESI][(i+j)%3])
			for j in 3:b(v(x+s*9,4.65,z-4+j*4),v(1.8,.14,1),PUTIH).material_override=w.jam.lampu_bahan
			for j in 3:
				var q=v(x+s*(5+j*1.1),.45,z+3.8)
				b(q,v(.86,.82,.76),p[3])
				b(q+v(0,.62,.28),v(.86,.92,.17),BESI)
		for j in range(-8,9):b(v(x+j,.164,z),v(.016,.008,13.7),"9abcb0")
		for j in range(-6,7):b(v(x,.164,z+j),v(19.9,.008,.016),"9abcb0")
	for x in [-11,11]:
		for z in [7,12]:
			b(v(x,.55,z),v(3,1.1,2),PUTIH,true)
			for j in 7:
				var q=v(x+cos(j),1.16,z+sin(j)*.6)
				bulat(q,v(1,.8,1),"519e4d")
				bulat(q+v(0,.39,0),Vector3.ONE*.34,"ff8451")
	for x in [-61,-57,-53,-49,12,17,22,30,41,46,54,60]:
		for z in [40,46,51]:
			if jelajah.bebas(x,z):pohon(v(x,0,z),1.4)
	for x in [-54,-48,-42,19,31,40,53]:
		for z in [9,25]:
			if Vector2((x+54.0)/10.5,(z-19.0)/10.0).length()<1.05:continue
			pohon(v(x,0,z),1.16)
	for x in [-56,-52,-48,-44,-40,-32,-28]:
		for z in [14,24]:
			if jelajah.arus_teluk.batas_air(Vector2(x,z)).x > .6:
				bulat(jelajah.titik(x,z)+Vector3.UP*.16,v(1.74,1,1.33),"969888")
	var mobil=v(-56,0,-8)
	b(mobil+v(0,1,0),v(3,2,6),"308c78",true)
	b(mobil+v(0,1.8,2),v(3,2.4,2.4),PUTIH)
	b(mobil+v(0,2.27,3.22),v(2.8,1.1,.1),BESI)
	for s in [-1,1]:
		for z in [-2,2]:bulat(mobil+v(s*1.53,.65,z),v(.66,1.4,1.4),BESI)
		b(mobil+v(s,.92,3.24),v(.54,.32,.1),"ffd751")
	for i in 5:
		b(v(20+i*9,4,-26),v(.22,8,.22),BESI,true)
		b(v(20+i*9,8,-26),v(2,.24,.24),BESI)
		if i<4:b(v(24.5+i*9,8,-26),v(9,.06,.06),BESI)


func rumput(rng):
	var rumpun=MultiMeshInstance3D.new()
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	var bilah=PrismMesh.new()
	bilah.size=v(.14,.36,.045)
	mesh.mesh=bilah
	mesh.instance_count = 17000
	var banyak := 0
	for percobaan in 34000:
		var x=rng.randf_range(-259,259)
		var z=rng.randf_range(-218,218)
		if x< -207 and absf(z+9)<11:continue
		if not jelajah.bebas(x,z):continue
		var dekat_bangunan=false
		for gedung in jelajah.bangunan_baru:
			if Vector2(x,z).distance_to(gedung)<8.0:
				dekat_bangunan=true
				break
		if dekat_bangunan:continue
		if absf(x)<14 and absf(z)<16:continue
		if absf(x)<65 and absf(z)<54 and ((z<0 and (absf(x)<13 or absf(x)>22)) or (x<4 and absf(z-19)<6) or (z>12 and z<25 and x>0)):continue
		if Vector2(x-99,z-115).length()<14:continue
		var basis_rumput=Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.63,1.4))
		mesh.set_instance_transform(banyak,Transform3D(basis_rumput,jelajah.titik(x,z)+Vector3.UP*.165))
		banyak+=1
		if banyak >= 17000:
			break
	mesh.visible_instance_count = banyak
	rumpun.multimesh=mesh
	rumpun.material_override=ShaderMaterial.new()
	rumpun.material_override.shader=preload("res://aset/nature/rumput.gdshader")
	rumpun.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rumpun.visibility_range_end=70
	rumpun.add_to_group("rumput")
	w.add_child(rumpun)


func detail_fasilitas():
	# Peti pengiriman, pipa dan lampu indikator memperjelas fungsi area kerja.
	for i in 3:
		var p=v(-52+i*1.7,0,-7)
		b(p+v(0,.55,0),v(1.45,1.1,1.25),"b88a58")
		for sisi in [-1,1]:
			b(p+v(sisi*.61,.55,.64),v(.1,1.05,.08),"84613e")
			b(p+v(0,.55+sisi*.42,.64),v(1.4,.1,.08),"84613e")
		b(p+v(0,.62,.69),v(.45,.28,.04),"e6d3aa")
	for x in [-41,-31,31,41]:
		# Tombol dan label kontrol berada di depan meja, tanpa collision tambahan.
		for i in 3:
			var lampu_kontrol=bulat(v(x-.55+i*.32,1.55,-12.16),v(.16,.08,.16),["55d8a3","f1ca62","ec8065"][i])
			lampu_kontrol.material_override.roughness=.35
		b(v(x,1.44,-12.36),v(1.25,.04,.38),"758d93")
		for i in 5:b(v(x-.48+i*.24,1.47,-12.34),v(.17,.025,.19),"dce8df")
	for x in [26,36,46]:
		var p=v(x,0,-32)
		b(p+v(0,.22,0),v(2.6,.4,2.6),"9eafaa")
		b(p+v(0,.46,0),v(1.5,.2,1.5),"d4dfd8")
		b(p+v(.5,1.3,.44),v(.48,.86,.24),"486770")
		b(p+v(.5,1.45,.58),v(.26,.25,.04),"8dd5c6")
	for x in [14,26,46]:
		b(v(x, .12,23.15),v(2.1,.18,1),"acaaa0")
		for sisi in [-1,1]:
			b(v(x+sisi*2.0,.65,22.8),v(1.3,.12,.16),"d6e3dd")
			b(v(x+sisi*2.0,1.7,22.8),v(1.3,.1,.16),"d6e3dd")


func pasang_aset_misi():
	var aset=preload("res://scripts/nature/aset_misi.gd")
	# Mesin dan alat ditaruh di tepi ruangan, tidak menutupi titik interaksi.
	mesin_pabrik.resize(aset.MESIN_DAUR_ULANG.size())
	for i in aset.MESIN_DAUR_ULANG.size():
		var urutan: Array = [3,4,1,2]
		var titik := Vector3(-42 + urutan[i] * 2, 0, -17)
		b(titik + Vector3.UP * 0.13, v(1.78, 0.09, 1.6), aset.WARNA_MESIN[i].darkened(0.24), false, self)
		mesin_pabrik[i] = aset.buat(self, "Investakidz_Recycling_Machines/" + aset.MESIN_DAUR_ULANG[i], titik + Vector3.UP * .17, 1.3)
		var label_mesin = tanda(titik + Vector3.UP * 2.1, aset.NAMA_MESIN[i], 27)
		label_mesin.modulate = aset.WARNA_MESIN[i]
		label_mesin.visibility_range_end = 16.0
		label_mesin_pabrik.append(label_mesin)
	aset.buat(self,"Investakidz_Conveyor_Station/Recycling_Conveyor_Station.glb",v(-43,0,-9),1.25)
	aset.buat(self,"Investakidz_Recycling_Workshop/01_Workbench.glb",v(-28,0,-16.7),1.2)
	aset.buat(self,"Investakidz_Recycling_Workshop/02_Material_Shelf.glb",v(-25.5,0,-16.8),1.1)
	aset.buat(self,"Investakidz_Waste_Collection/02_Recycling_Trolley.glb",v(-47,0,-7),1.1)
	aset.buat(self,"Investakidz_Recycling_Workshop/10_Three_Compartment_Recycling_Bin.glb",v(-48,0,-5),1.0)
	# Peralatan digital dan energi menemani lokasi misi yang sudah ada.
	var digital="Investakidz_Innovation_Nature_Island/Digital_Detective/"
	b(v(-7,.14,-40),v(3.1,.1,2.6),"48758a",false,self)
	b(v(7,.14,-41),v(3.1,.1,2.6),"48758a",false,self)
	aset.buat(self,digital+"Computer_Workstation/00_Investigation_Workstation_Assembly.glb",v(-7,0,-40),1.3)
	aset.buat(self,digital+"Investigation_Board/01_Investigation_Board_Evidence_Set.glb",v(7,0,-41),1.25)
	var energi="Investakidz_Innovation_Nature_Island/Power_Up_the_Island/"
	b(v(38,.14,-17),v(11,.1,2.15),"556f6a",false,self)
	aset.buat(self,energi+"Energy_Control_Station/01_Energy_Control_Console.glb",v(34,0,-17),1.25)
	aset.buat(self,energi+"Energy_Control_Station/02_Battery_Storage_Cabinet.glb",v(38,0,-17),1.25)
	konsol_baterai=aset.buat(self,energi+"Energy_Control_Station/01_Energy_Control_Console.glb",
		jelajah.titik(2.8,196), 1.45, -PI / 2)
	kabinet_baterai=aset.buat(self,energi+"Energy_Control_Station/02_Battery_Storage_Cabinet.glb",
		jelajah.titik(3.1,193.8), 1.45, -PI / 2)
	aset.buat(self,energi+"Technician_Workshop/01_Technician_Workbench.glb",v(42,0,-17),1.15)
	aset.buat(self,energi+"Generator/01_Virtual_Generator_Assembly.glb",v(42,1.1,-17),1.1)
	aset.buat(self,"Investakidz_Gardening_Kit/03_Compost_Bucket.glb",v(-22,0,7),1.4)
	aset.buat(self,"Investakidz_Gardening_Kit/02_Seed_Pouch.glb",v(-21,0,7),1.6)


func pantau_daya(beban: Array, kebutuhan: Array, cadangan: int):
	if is_instance_valid(peralatan_energi):
		for i in peralatan_energi.sakelar.size():
			preload("res://scripts/nature/aset_energi.gd").daya(peralatan_energi.sakelar[i],float(beban[i])/kebutuhan[i])
	for i in range(1, 5):
		var sakelar = konsol_baterai.find_child("Allocation_Switch_%d_Rocker" % i,true,false) as Node3D
		if sakelar:
			if not sakelar.has_meta("sudut_awal"):
				sakelar.set_meta("sudut_awal", sakelar.rotation.x)
			sakelar.rotation.x = float(sakelar.get_meta("sudut_awal")) - (.28 if beban[i-1] == kebutuhan[i-1] else 0.0)
		var indikator = konsol_baterai.find_child("Allocation_Indicator_Light_%d" % i,true,false) as MeshInstance3D
		sorot_indikator(indikator, beban[i-1] == kebutuhan[i-1])
	for i in range(1, 6):
		var segmen = kabinet_baterai.find_child("Battery_Charge_Segment_%02d" % i,true,false) as MeshInstance3D
		sorot_indikator(segmen, i <= cadangan)

func sorot_indikator(node: MeshInstance3D, aktif: bool):
	if not node: return
	if not aktif:
		node.material_override = null
		return
	if node.material_override: return
	var bahan = StandardMaterial3D.new()
	bahan.albedo_color = Color("63eda0")
	bahan.emission_enabled = true
	bahan.emission = bahan.albedo_color
	node.material_override = bahan

func rakit_bangku(jumlah: int, progres := 0.0):
	if not is_instance_valid(bangku_misi):
		return
	bangku_misi.visible = w.tahap >= 5
	kursi_bangku_misi.visible = w.tahap >= 6
	for i in bagian_bangku.size():
		var bagian := bagian_bangku[i]
		bagian.visible = i <= jumlah
		var posisi := posisi_bagian_bangku[i]
		if i == jumlah:
			posisi += Vector3(0, .16, .24) * (1.0 - progres)
		bagian.position = posisi
