extends Node3D
# Fasad menghadap +Z ke halaman rumah.
const KAYU = Color("804431")
const MADU = Color("c47b49")
const KREM = Color("fff0be")
const HIJAU = Color("217769")
const ATAP = Color("bd4932")
const BUNGA = [Color("ff6584"),Color("ffbe30"),Color("fff4dc")]
var desa

func balok(p, s, c, padat=false):
	return desa.balok(p,s,c,padat,self)

func bulat(p, r, c):
	return desa.bola(p,r,c,self)

func kaca(p,s):
	var m = balok(p,s,KREM)
	m.material_override = desa.waktu_desa.jendela_bahan
	return m

func bangun(w):
	desa = w
	name = "RumahBuRina"
	balok(Vector3(0,2.25,0),Vector3(10,4.5,6.4),Color("ffda91"),true)
	balok(Vector3(0,0.32,0),Vector3(10.2,0.64,6.54),Color("a4826c"))
	for sisi in [-1,1]:
		for z in [-3.18,3.18]:
			balok(Vector3(sisi*4.94,2.25,z),Vector3(0.22,4.5,0.24),KAYU)
		for z in [-1.48,1.48]:
			balok(Vector3(sisi*5.02,2.22,z),Vector3(0.14,1.95,1.82),KAYU)
			kaca(Vector3(sisi*5.11,2.22,z),Vector3(0.08,1.67,1.56))
			balok(Vector3(sisi*5.18,2.22,z),Vector3(0.09,1.7,0.1),KREM)
			balok(Vector3(sisi*5.18,2.22,z),Vector3(0.09,0.1,1.6),KREM)
			balok(Vector3(sisi*5.22,1.24,z),Vector3(0.48,0.16,2.08),HIJAU)
		jendela(sisi*3.12,1)
		jendela(sisi*2.68,-1)
	atap()
	teras()
	halaman()
	preload("res://scripts/inti/optimasi.gd").gabung(self)

func jendela(x, arah):
	var p = Vector3(x,2.15,arah*3.23)
	balok(p,Vector3(1.93,1.96,0.18),KAYU)
	kaca(p+Vector3(0,0,arah*0.11),Vector3(1.68,1.72,0.09))
	for s in [Vector3(0.1,1.76,0.1),Vector3(1.74,0.1,0.1)]:
		balok(p+Vector3(0,0,arah*0.18),s,KREM)
	for sisi in [-1,1]:
		var q = p+Vector3(sisi*1.23,0,arah*0.08)
		balok(q,Vector3(0.48,1.91,0.12),HIJAU)
		for i in 6:
			balok(q+Vector3(0,i*0.27-0.68,arah*0.09),Vector3(0.39,0.095,0.07),Color("4baf93"))
	balok(p+Vector3(0,-1,arah*0.13),Vector3(2.12,0.16,0.46),KREM)

func atap():
	var segitiga = balok(Vector3(0,6,0),Vector3.ONE,KREM)
	segitiga.mesh = PrismMesh.new()
	segitiga.mesh.size = Vector3(10,3,6.4)
	for sisi in [-1,1]:
		var sudut = -sisi*atan(0.6)
		balok(Vector3(sisi*2.92,5.78,0),Vector3(6.87,0.26,8),ATAP).rotation.z = sudut
		for i in 9:
			var x = 0.34+i*0.65
			balok(Vector3(x*sisi,7.69-0.6*x,0),Vector3(0.78,0.16,8.06),ATAP.lightened(0.035*(i%3))).rotation.z = sudut
			balok(Vector3(x*sisi,7.77-0.6*x,0),Vector3(0.12,0.1,8.08),Color("dc6440")).rotation.z = sudut
		for z in [-4.04,4.04]:
			balok(Vector3(sisi*2.92,5.77,z),Vector3(6.95,0.34,0.18),KAYU).rotation.z = sudut
			balok(Vector3(sisi*2.92,5.82,z*1.027),Vector3(6.95,0.14,0.09),KREM).rotation.z = sudut
		balok(Vector3(0,4.46,sisi*3.26),Vector3(10.23,0.24,0.18),KAYU)
	balok(Vector3(0,7.8,0),Vector3(0.38,0.3,8.4),Color("923729"))
	# Jendela loteng dengan bingkai bundar.
	var p = Vector3(0,5.68,3.35)
	bulat(p,0.89,KAYU).scale.z = 0.18
	var kaca_bulat = bulat(p+Vector3(0,0,0.08),0.74,KREM)
	kaca_bulat.scale.z = 0.18
	kaca_bulat.material_override = desa.waktu_desa.jendela_bahan
	for i in 2:
		balok(p+Vector3(0,0,0.23),Vector3(0.1,1.5,0.1),KREM).rotation.z = i*PI/2
	balok(Vector3(-3.2,6.3,-1.6),Vector3(0.95,2.8,1),Color("a54e38"))
	for y in [7.32,7.72]:
		balok(Vector3(-3.2,y,-1.6),Vector3(1.23,0.19,1.28),KREM)

func teras():
	balok(Vector3(0,1.55,3.28),Vector3(2.34,3.1,0.22),KAYU)
	for i in 7:
		balok(Vector3((i-3)*0.28,1.49,3.43),Vector3(0.27,2.85,0.12),HIJAU)
	kaca(Vector3(0,2.18,3.51),Vector3(0.78,0.78,0.09)).rotation.z = PI/4
	bulat(Vector3(0.71,1.29,3.59),0.11,Color("ffc34b"))
	for i in 10:
		balok(Vector3(0,0.01,3.4+i*0.34),Vector3(10.8,0.08,0.33),MADU.lightened(0.06*(i%2)))
	balok(Vector3(0,0.07,4.2),Vector3(2.12,0.035,1.04),Color("bd4c38"))
	for sisi in [-1,1]:
		for x in [1.84,5.05]:
			var p = Vector3(x*sisi,0,6.12)
			balok(p+Vector3.UP*1.75,Vector3(0.24,3.5,0.24),KAYU,true)
			for y in [0.22,3.25]:
				balok(p+Vector3.UP*y,Vector3(0.42,0.4,0.42),KREM)
			balok(p+Vector3(-sisi*0.34,3,0),Vector3(0.14,1.13,0.16),MADU).rotation.z = sisi*PI/4
		var lampu = Vector3(sisi*1.44,2.48,3.63)
		balok(lampu,Vector3(0.33,0.51,0.33),KREM).material_override = desa.waktu_desa.lampu_bahan
		for y in [-0.29,0.29]:
			balok(lampu+Vector3.UP*y,Vector3(0.46,0.1,0.46),KAYU)
		for z in [4,5,6]:
			balok(Vector3(sisi*5.06,0.61,z),Vector3(0.14,1.14,0.14),KAYU)
		balok(Vector3(sisi*5.06,1.21,4.8),Vector3(0.22,0.14,3.15),KREM)
	for i in 7:
		balok(Vector3(0,4.33-i*0.124,3.51+i*0.51),Vector3(11.32,0.18,0.6),ATAP.lightened(0.055*(i%2))).rotation.x = 0.24
	balok(Vector3(0,3.43,6.79),Vector3(11.46,0.22,0.18),KREM)
	# Bangku di kiri dan rak tanaman di kanan.
	for x in [-4.28,-2.26]:
		balok(Vector3(x,0.36,4.25),Vector3(0.22,0.72,0.58),KAYU)
	balok(Vector3(-3.27,0.62,4.25),Vector3(2.72,0.18,0.82),MADU,true)
	for y in [1,1.34]:
		balok(Vector3(-3.27,y,3.88),Vector3(2.72,0.26,0.13),KAYU)
	preload("res://scripts/inti/duduk.gd").tandai(self,Vector3(-3.27,0.07,4.35))
	for i in 3:
		pot(Vector3(2.28+i*0.95,0.06,4.23),i)

func pot(p,i):
	balok(p+Vector3.UP*0.34,Vector3(0.72,0.68,0.72),Color("ce6948"))
	balok(p+Vector3.UP*0.65,Vector3(0.85,0.16,0.85),KREM)
	bulat(p+Vector3.UP*0.91,0.52,Color("47924c"))
	for j in 5:
		var a = TAU*j/5
		bulat(p+Vector3(cos(a)*0.36,1.26,sin(a)*0.36),0.18,BUNGA[i%3])

func halaman():
	for i in 6:
		balok(Vector3(0,-0.015,7.02+i*0.79),Vector3(2.3,0.075,0.68),Color("e0be91")).rotation.y = 0.045*(-1 if i%2 else 1)
	for sisi in [-1,1]:
		for i in 8:
			var p = Vector3(sisi*(2.44+i*0.68),0,10.1)
			balok(p+Vector3.UP*0.62,Vector3(0.38,1.24,0.16),KREM)
			var ujung = balok(p+Vector3.UP*1.35,Vector3.ONE,KREM)
			ujung.mesh = PrismMesh.new()
			ujung.mesh.size = Vector3(0.38,0.22,0.16)
			bulat(p+Vector3(0,0.46,0.42),0.54,Color("529a49"))
			bulat(p+Vector3(0,0.94,0.5),0.17,BUNGA[i%3])
		for y in [0.36,0.99]:
			balok(Vector3(sisi*4.82,y,10.06),Vector3(5.42,0.2,0.21),MADU,y>0.9)
		pot(Vector3(sisi*1.75,0,8.01),1)
	# Kotak surat di sebelah gerbang.
	balok(Vector3(2.5,0.83,10.65),Vector3(0.19,1.66,0.19),KAYU)
	balok(Vector3(2.5,1.68,10.65),Vector3(0.96,0.72,0.8),ATAP)
	balok(Vector3(2.5,1.78,11.06),Vector3(0.64,0.1,0.04),KAYU)
	balok(Vector3(2.5,2.09,10.65),Vector3(1.14,0.15,0.98),HIJAU)
