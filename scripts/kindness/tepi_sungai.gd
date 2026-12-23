extends Node3D

const KAYU = Color("773f2c")
const PAPAN = Color("c17a42")
const MADU = Color("eba951")
const KREM = Color("ffedbd")
const HIJAU = Color("297c71")
const BATA = Color("bc5034")
const BESI = Color("3b5261")
const Gabung = preload("res://scripts/inti/optimasi.gd")
var w
var roda := Node3D.new()
var percikan := CPUParticles3D.new()

func b(p,s,c,padat=false,induk=self):
	return w.balok(p,s,c,padat,induk)

func bulat(p,r,c):
	return w.bola(p,r,c,self)

func silinder(p,r,h,c,induk=self):
	var m = b(p,Vector3.ONE,c,false,induk)
	var bentuk = CylinderMesh.new()
	bentuk.top_radius = r
	bentuk.bottom_radius = r
	bentuk.height = h
	bentuk.radial_segments = 12
	bentuk.rings = 0
	m.mesh = bentuk
	return m

func bangun(dunia):
	w = dunia
	name = "TepiSungai"
	penggilingan(Vector3(44,0,-10))
	kincir(Vector3(44,3.1,-3.55))
	saung(Vector3(38.8,0,10.6))
	sumur(Vector3(-9.5,0,-4))
	lapak(Vector3(14,0,23))
	tepian()
	Gabung.gabung(self)

func atap(p,lebar,dalam,tinggi,cat):
	var miring = atan2(tinggi,lebar/2)
	var panjang = Vector2(lebar/2,tinggi).length()
	for sisi in [-1,1]:
		var q = p+Vector3(sisi*lebar/4,tinggi/2,0)
		b(q,Vector3(panjang,0.2,dalam),cat).rotation.z = -sisi*miring
		for j in 6:
			var t = (j+0.5)/6.0
			b(p+Vector3(sisi*t*lebar/2,tinggi*(1-t)+0.13,0),Vector3(0.09,0.1,dalam),cat.lightened(0.19)).rotation.z = -sisi*miring
		for arah in [-1,1]:
			b(q+Vector3(0,0,arah*dalam/2),Vector3(panjang+0.1,0.24,0.14),KAYU).rotation.z = -sisi*miring
	b(p+Vector3.UP*(tinggi+0.12),Vector3(0.34,0.3,dalam+0.4),KAYU)

func lentera(p):
	b(p,Vector3(0.45,0.62,0.45),MADU).material_override = w.waktu_desa.lampu_bahan
	for y in [-0.35,0.35]:
		b(p+Vector3.UP*y,Vector3(0.57,0.1,0.57),KAYU)
	w.waktu_desa.lampu(p,7.0)

func penggilingan(p):
	b(p+Vector3.UP*3,Vector3(9,6,6),Color("e6ba7a"),true)
	b(p+Vector3.UP*0.64,Vector3(9.2,1.28,6.2),Color("88796b"))
	var loteng = b(p+Vector3.UP*7.22,Vector3.ONE,KREM)
	loteng.mesh = PrismMesh.new()
	loteng.mesh.size = Vector3(9,2.6,6)
	atap(p+Vector3.UP*5.7,10.8,7.7,3.1,BATA)
	for arah in [-1,1]:
		for x in [-4.43,-2.13,2.13,4.43]:
			b(p+Vector3(x,3,arah*3.05),Vector3(0.23,6,0.24),KAYU)
		for y in [1.3,5.86]:
			b(p+Vector3(0,y,arah*3.11),Vector3(9.3,0.24,0.18),KAYU)
		for x in [-3.3,3.3]:
			var q = p+Vector3(x,3.87,arah*3.14)
			b(q,Vector3(1.74,2.12,0.17),HIJAU)
			b(q+Vector3(0,0,arah*0.11),Vector3(1.46,1.84,0.1),KREM).material_override = w.waktu_desa.jendela_bahan
			for s in [Vector3(0.13,1.87,0.12),Vector3(1.51,0.13,0.12)]:
				b(q+Vector3(0,0,arah*0.18),s,KAYU)
		for i in 5:
			b(p+Vector3((i-2)*0.29,6.75,arah*3.1),Vector3(0.16,0.91,0.16),HIJAU)
	b(p+Vector3(0,1.7,-3.15),Vector3(2.65,3.4,0.24),KAYU)
	for sisi in [-1,1]:
		b(p+Vector3(sisi*0.62,1.62,-3.3),Vector3(1.18,3.2,0.08),PAPAN)
		b(p+Vector3(sisi*0.62,1.62,-3.38),Vector3(0.15,3.29,0.1),KREM).rotation.z = sisi*0.33
	lentera(p+Vector3(0,4.33,-3.45))

func kincir(p):
	roda.name = "KincirAir"
	roda.position = p
	add_child(roda)
	# Dua lingkar kayu mengapit sudu. Poros sejajar sumbu Z.
	for i in 20:
		var a = TAU*i/20
		var d = Vector3(cos(a),sin(a),0)
		b(d*3.2,Vector3(0.82,0.14,1.94),PAPAN if i%2 else MADU,false,roda).rotation.z = a
		for sisi in [-1,1]:
			var z = Vector3(0,0,sisi*0.87)
			b(d*2.97+z,Vector3(0.35,0.99,0.22),KAYU,false,roda).rotation.z = a
			b(d*2.98+z*1.15,Vector3(0.095,0.98,0.06),MADU,false,roda).rotation.z = a
			if i%2==0:
				b(d*1.59+z,Vector3(2.76,0.23,0.2),PAPAN,false,roda).rotation.z = a
				b(d*2.95+z*1.2,Vector3.ONE*0.15,BESI,false,roda)
	for sisi in [-1,1]:
		silinder(Vector3(0,0,sisi*0.89),0.69,0.38,KAYU,roda).rotation.x = PI/2
	silinder(Vector3(0,0,-0.9),0.29,5.44,BESI,roda).rotation.x = PI/2
	silinder(Vector3(0,0,1.86),0.4,0.18,MADU,roda).rotation.x = PI/2
	Gabung.gabung(roda)
	for sisi in [-1,1]:
		b(p+Vector3(sisi*0.85,-1.46,1.43),Vector3(0.29,3.88,0.34),KAYU).rotation.z = sisi*0.5
	b(p+Vector3(0,-0.28,1.43),Vector3(2.3,0.27,0.45),PAPAN)
	percikan.position = p+Vector3(-1.56,-2.96,0)
	percikan.amount = 34
	percikan.lifetime = 0.72
	percikan.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	percikan.emission_box_extents = Vector3(0.35,0.04,0.79)
	percikan.direction = Vector3(-0.72,1,0)
	percikan.spread = 27
	percikan.initial_velocity_min = 2.0
	percikan.initial_velocity_max = 4.6
	percikan.gravity = Vector3.DOWN*11
	percikan.mesh = BoxMesh.new()
	percikan.mesh.size = Vector3(0.09,0.13,0.09)
	percikan.material_override = StandardMaterial3D.new()
	percikan.material_override.albedo_color = Color("b6f4ff")
	percikan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(percikan)

func saung(p):
	atap(p+Vector3.UP*3.35,6.4,5.3,1.7,Color("c68e38"))
	for i in 13:
		b(p+Vector3((i-6)*0.42,0.01,0),Vector3(0.4,0.09,4.32),PAPAN)
	for sisi in [-1,1]:
		for z in [-1.93,1.93]:
			var tiang = p+Vector3(sisi*2.43,0,z)
			b(tiang+Vector3.UP*1.72,Vector3(0.23,3.44,0.23),KAYU,true)
			b(tiang+Vector3.UP*0.28,Vector3(0.42,0.56,0.42),Color("908475"))
		for y in [0.51,1.06,3.25]:
			b(p+Vector3(sisi*2.43,y,0),Vector3(0.16,0.15,4.08),MADU)
	b(p+Vector3(0,0.6,1.08),Vector3(3.72,0.2,0.89),PAPAN,true)
	for x in [-1.56,1.56]:
		b(p+Vector3(x,0.33,1.08),Vector3(0.26,0.66,0.74),KAYU)
	for y in [1,1.31]:
		b(p+Vector3(0,y,1.47),Vector3(3.72,0.23,0.16),HIJAU)
	preload("res://scripts/inti/duduk.gd").tandai(self,p+Vector3(0,0.06,0.97),PI)
	lentera(p+Vector3(0,3.52,-1.96))

func sumur(p):
	for j in 3:
		for i in 12:
			var a = TAU*(i+j*0.5)/12
			var q = p+Vector3(cos(a)*1.2,0.21+0.42*j,sin(a)*1.2)
			b(q,Vector3(0.46,0.41,0.63),Color("958c80").lightened(0.08*((i+j)%3))).rotation.y = -a
	silinder(p+Vector3.UP*0.6,1.09,0.14,Color("378caa"))
	w.tembok(p+Vector3.UP*0.63,Vector3(2.58,1.26,2.58))
	for sisi in [-1,1]:
		b(p+Vector3(sisi*1.18,2.26,0),Vector3(0.24,2.4,0.24),KAYU)
	atap(p+Vector3.UP*3.32,3.86,3.45,1.14,HIJAU)
	silinder(p+Vector3.UP*2.89,0.14,3.41,PAPAN).rotation.z = PI/2
	b(p+Vector3(1.68,2.56,0),Vector3(0.12,0.78,0.12),BESI)
	b(p+Vector3(1.91,2.2,0),Vector3(0.58,0.13,0.13),PAPAN)
	b(p+Vector3(0,2.36,0),Vector3(0.05,1.1,0.05),MADU)
	silinder(p+Vector3.UP*1.6,0.34,0.58,PAPAN)
	for y in [1.39,1.82]:
		silinder(p+Vector3.UP*y,0.36,0.07,BESI)

func lapak(p):
	for sisi in [-1,1]:
		b(p+Vector3(2.45*sisi,1.68,0),Vector3(0.19,3.36,0.19),KAYU,true)
	for i in 11:
		var kain = HIJAU if i%2 else KREM
		b(p+Vector3((i-5)*0.52,3.26,0),Vector3(0.52,0.17,3.36),kain).rotation.x = -0.16
		bulat(p+Vector3((i-5)*0.52,2.91,-1.63),0.27,kain).scale.z = 0.42
	b(p+Vector3.UP*0.57,Vector3(4.84,1.14,1.8),PAPAN,true)
	for i in 3:
		var q = p+Vector3((i-1)*1.55,1.19,0)
		b(q,Vector3(1.47,0.2,1.64),KAYU)
		for j in 9:
			var buah = q+Vector3((j%3-1)*0.44,0.28+(j%2)*0.09,(j/3-1)*0.47)
			bulat(buah,0.24,[Color("f5a317"),Color("86b940"),Color("e25938")][i])
			b(buah+Vector3(0.06,0.24,0),Vector3(0.17,0.07,0.09),Color("438334")).rotation.z = 0.48
	lentera(p+Vector3(2.2,2.43,-0.85))

func tepian():
	for pos in [Vector3(36,0,5.1),Vector3(42,0,5.4),Vector3(48,0,5.55),Vector3(53,0,5.35)]:
		for i in 5:
			var p = pos+Vector3(i*0.39,0,sin(i)*0.21)
			bulat(p,0.27+0.12*(i%3),Color("8a9485")).scale.y = 0.62
			var h = 0.84+0.26*(i%3)
			b(p+Vector3(0,h/2,0.36),Vector3(0.055,h,0.055),Color("7dad39"))
			b(p+Vector3(0,h,0.36),Vector3(0.12,0.38,0.12),KAYU)
			for sisi in [-1,1]:
				b(p+Vector3(sisi*0.17,0.37,0.36),Vector3(0.08,0.79,0.12),Color("91c547")).rotation.z = -sisi*0.52

func _process(delta):
	roda.rotation.z = fposmod(roda.rotation.z-delta*0.51,TAU)
	percikan.emitting = w.pemain.global_position.distance_squared_to(roda.global_position)<3600
