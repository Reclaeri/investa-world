extends Node3D
var w
var jelajah=preload("res://scripts/nature/jelajah.gd").new()
var tetap:=Node3D.new()
var rotor=[]
var warga=[]
var berita=[]
var rumah=[]
var surya=[]
var lamp=[]
var kebun:=Node3D.new()
var fasilitas:=Node3D.new()
var kawanan=[]
var meter=[]
var pintu=[]
var rol=[]
var indikator=[]
var keluaran=Node3D.new()
var rancangan=Node3D.new()
var angin:=0.0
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
func pohon(p,s,induk=tetap):
	b(p+Vector3.UP*s,v(.45,2*s,.45),KAYU,false,induk)
	for i in 3:
		bulat(p+v(cos(i*2)*.65,2.2+i*.54,sin(i*2)*.7)*s,v(2.9,2.7,2.9)*s,["368456","54a443","86c34a"][i],induk)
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
	b(p+v(0,6,0),v(21,.5,15),BESI,false,atap)
	b(p+v(0,6.4,0),v(20,.44,14),warna,false,atap)
	b(p+v(0,5.7,8),v(10,.42,4),PUTIH,false,atap)
	tanda(p+v(0,6.9,7.7),judul,63)
	w.jam.lampu(p+v(0,4,0),14)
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
	for p in PUSAT:aula(p[0],p[1],p[2],p[3])
	for x in [-41,-31,31,41]:meja(v(x,0,-13),"54d4cc")
	for x in [-6,0,6]:meja(v(x,0,-38),"66cfee")
	for x in [-15,15,46]:
		var p=v(x,0,5)
		b(p+v(0,2,0),v(7,3.2,.34),BESI,true)
		berita.append(tanda(p+v(0,2,.3),"Festival • 9 Mei\nDermaga?",38))
	for x in [-55,-20,24,62]:
		for z in [5,27,-22]:
			b(v(x,2,z),v(.18,4,.18),BESI,true)
			b(v(x,4,z),v(1,.6,1),PUTIH).material_override=w.jam.lampu_bahan
			b(v(x,4.45,z),v(1.6,.18,1.3),BESI).rotation.z=.12
			w.jam.lampu(v(x,3.8,z))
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
		b(v(x,1.5,20),v(6,3,5),PUTIH,true)
		for s in [-1,1]:
			b(v(x,3.6,20+s*1.45),v(8,.3,4.1),"bf5734").rotation.x=s*.54
			b(v(x+s*2,1.7,22.55),v(1.1,1.3,.13),BESI).material_override=w.jam.jendela_bahan
		b(v(x,.95,22.6),v(1.3,1.9,.17),KAYU)
		lamp.append(b(v(x,3,24),v(.84,.84,.84),BESI,false,self))
		b(v(x,1.5,24),v(.16,3,.16),BESI)
	tanda(v(25,6,26),"Kampung Hijau")
	var arus=ShaderMaterial.new()
	arus.shader=preload("res://aset/nature/arus.gdshader")
	b(v(-31,.018,19),v(70,.12,6),"359fbd",false,self).material_override=arus
	var danau=arus.duplicate()
	danau.set_shader_parameter("jenis",1.0)
	danau.set_shader_parameter("pusat",Vector2(-54,19))
	danau.set_shader_parameter("lebar",9.0)
	bulat(v(-54,.04,19),v(19,.3,18),"359fbd",self).material_override=danau
	for i in 16:b(v(-36,.1,15.25+i*.5),v(6,.16,.47),KAYU)
	for s in [-1,1]:
		b(v(-36+s*3,1,19),v(.16,.16,8),KAYU,true)
		for z in [15,19,23]:b(v(-36+s*3,.5,z),v(.2,1,.2),KAYU)
	tanda(v(-36,5,25),"Konservasi Alam")
	for x in [26,36,46]:
		var p=v(x,0,-32)
		b(p+v(0,6,0),v(.7,12,.7),PUTIH,true)
		var k=Node3D.new()
		add_child(k)
		k.position=p+v(0,12,1)
		rotor.append(k)
		bulat(Vector3.ZERO,Vector3.ONE*1.6,"e88f3b",k)
		for i in 3:
			var a=i*TAU/3
			b(v(0,3,0).rotated(Vector3.BACK,a),v(.6,6,.26),PUTIH,false,k).rotation.z=a
	var puncak=jelajah.titik(110,-89)
	var menara=jelajah.titik(153,0)
	meter.append(tanda(puncak+v(0,3.6,-3),"Panel kotor",34))
	meter.append(tanda(menara+v(6,3.6,0),"Generator mati",34))
	var stasiun=puncak+v(0,0,-3.2)
	b(stasiun+v(0,.85,0),v(.44,1.7,.44),BESI,true)
	var sel=b(stasiun+v(0,1.85,0),v(6,.18,4),"88674a",false,self)
	sel.rotation.x=.34
	surya.append(sel)
	for i in 5:b(v(-2+i,.096,0),v(.035,.012,4),PUTIH,false,sel)
	for i in 3:b(v(0,.096,i-1),v(6,.012,.035),PUTIH,false,sel)
	meja(menara+v(6,0,2.7),"efae28")
	for x in [51,58]:
		for z in [-9,-16,-23]:
			b(v(x,.85,z),v(.44,1.7,.44),BESI,true)
			var panel=b(v(x,1.85,z),v(6,.18,4),"88674a",false,self)
			panel.rotation.x=.34
			surya.append(panel)
			for i in 5:b(v(-2+i,.096,0),v(.035,.012,4),PUTIH,false,panel)
			for i in 3:b(v(0,.096,i-1),v(6,.012,.035),PUTIH,false,panel)
	for i in 3:
		var p=v(-51+i*3,0,-4)
		b(p+Vector3.UP,v(2,2,2),["39975a","efaa29","5386cc"][i],true)
		b(p+v(0,2,0),v(2.2,.24,2.2),BESI)
	add_child(keluaran)
	add_child(rancangan)
	for i in 12:rol.append(b(v(-41,.98,-11+i*.37),v(2,.2,.32),BESI,false,self))
	for sisi in [-1,1]:
		b(v(-41+sisi*1.1,.61,-9.1),v(.24,1.2,4.5),"efa728")
		b(v(-31+sisi*1.4,1.0,-12),v(.35,2,2),"318575")
	for i in 3:
		b(v(-32+i,.5,-11),v(.86,.94,.84),["ebb14a","55924b","9b6649"][i],false,keluaran)
	for x in [-24,-16]:
		var ranc=b(v(x,.55,6),v(3,1.1,1),"60cafa",false,rancangan)
		ranc.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		ranc.material_override.albedo_color.a=.42
	for x in [-41,-31,31,41]:
		indikator.append(b(v(x,2.44,-12.92),v(.42,.22,.26),"5ff692",false,self))
	for x in [18,23,28]:
		for j in 3:
			b(v(x,.19,12+j*1.3),v(4,.45,1),"875937")
			for i in 5:bulat(v(x+i*.72-1.44,.56,12+j*1.3),v(.65,.83,.62),"76b04b")
	for s in [-1,1]:
		b(v(0,.097,19+s*2.95),v(6,.12,.18),KAYU)
	for i in 16:b(v(0,.1,15.25+i*.5),v(6,.16,.46),KAYU)
	for i in 2+w.jenjang:
		var p=v(-20+(i-(1+w.jenjang)*.5)*5.6/(2+w.jenjang),0,10)
		bulat(p,v(1.12,.28,1.12),"654124",kebun)
		b(p+Vector3.UP*.42,v(.065,.85,.065),"337634",false,kebun)
		for s in [-1,1]:
			bulat(p+v(s*.18,.45,0),v(.5,.16,.26),"5ea939",kebun).rotation.z=s*.45
		for j in 6:
			var a=j*TAU/6
			bulat(p+v(cos(a)*.17,.86,sin(a)*.17),v(.26,.16,.26),"ff8738",kebun)
		bulat(p+Vector3.UP*.94,Vector3.ONE*.27,"ffdd55",kebun)
	for x in [-23,-17]:
		for z in [8,10,12]:pohon(v(x,0,z),.75,kebun)
	for x in [-24,-16]:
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
	for data in [[-6,0,"Eco Engineer","35ae68"],[4,-26,"Digital Guardian","347fca"],[32,2,"Engineer Volt","e99839"],[6,-34,"Peneliti","56afc7"],[-11,3,"Pemandu","db5872"],[-20,4,"Penjaga taman","32bb84"],[24,30,"Warga","df9342"],[40,-23,"Teknisi","549adb"],[-33,-2,"Petugas","65c980"]]:
		var orang=penduduk(Color(data[3]))
		add_child(orang)
		orang.position=v(data[0],0,data[1])
		var nama=tanda(orang.position+Vector3.UP*2.7,data[2],28)
		warga.append([orang,nama,orang.position])
	rumput(rng)
	warga[3][2]=jelajah.titik(18,-126)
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
	preload("res://scripts/inti/optimasi.gd").gabung(tetap)
func _process(delta):
	if not w or not w.pemain:return
	meter[0].text="Panel kotor" if w.tahap<17 else ("Surya • 4 unit" if w.jam.jam>=6 and w.jam.jam<18 else "Surya • malam")
	meter[1].text="Generator mati" if w.tahap<19 else "Turbin • 6 unit"
	jelajah.gerak(delta)
	for data in pintu:
		var rel=w.pemain.position-data[1]
		var buka=absf(rel.z-7)<5 and absf(rel.x)<5
		data[0].position.x=move_toward(data[0].position.x,data[1].x+data[2]*(4.6 if buka else 1.49),delta*11)
	for i in rol.size():rol[i].position.z=-11+fposmod(i*.37+w.t*1.25,4.44)
	for i in indikator.size():
		indikator[i].visible=sin(w.t*3+i)>0
	keluaran.visible=w.tahap==4
	rancangan.visible=w.tahap==5
	for r in rumah:
		var p=w.pemain.position-r[0]
		r[1].visible=abs(p.x)>10 or abs(p.z)>7
	for i in kawanan.size():
		var a=i+w.t*.48
		kawanan[i].position=v(-49+cos(a)*6,.5+abs(sin(a*3))*.15,19+sin(a)*4)
		kawanan[i].rotation.y=-a
	angin=move_toward(angin,1.6 if w.tahap>=19 else 0.0,delta*.65)
	for k in rotor:k.rotation.z+=delta*angin
	for i in warga.size():
		var data=warga[i]
		var a=w.t*.63+i
		var gerak=sin(a)*3 if i>=4 else 0.0
		data[0].position=data[2]+v(gerak,abs(sin(a*6))*.055,0)
		data[0].rotation.y=-signf(cos(a))*1.57 if i>=4 else PI+sin(a)*.28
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
		for z in [9,25]:pohon(v(x,0,z),1.16)
	for x in [-56,-52,-48,-44,-40,-32,-28]:
		for z in [14,24]:bulat(v(x,.16,z),v(1.74,1,1.33),"969888")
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
	mesh.instance_count=17000
	var i=0
	while i<mesh.instance_count:
		var x=rng.randf_range(-259,259)
		var z=rng.randf_range(-218,218)
		if x< -207 and absf(z+9)<11:continue
		if not jelajah.bebas(x,z):continue
		if absf(x)<14 and absf(z)<16:continue
		if absf(x)<65 and absf(z)<54 and ((z<0 and (absf(x)<13 or absf(x)>22)) or (x<4 and absf(z-19)<6) or (z>12 and z<25 and x>0)):continue
		if Vector2(x-99,z-115).length()<14:continue
		var basis_rumput=Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.63,1.4))
		mesh.set_instance_transform(i,Transform3D(basis_rumput,jelajah.titik(x,z)+Vector3.UP*.165))
		i+=1
	rumpun.multimesh=mesh
	rumpun.material_override=ShaderMaterial.new()
	rumpun.material_override.shader=preload("res://aset/nature/rumput.gdshader")
	rumpun.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rumpun.visibility_range_end=70
	rumpun.add_to_group("rumput")
	w.add_child(rumpun)
