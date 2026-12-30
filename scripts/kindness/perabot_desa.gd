extends RefCounted

const KAYU = Color("82503a")
const KREM = Color("ffe6ad")
const TEAL = Color("267d79")
var w

func b(p,s,c,padat=false):
	return w.balok(p,s,c,padat)

func bangun(dunia):
	w = dunia
	var awal = w.get_child_count()
	for titik in [[-5,11],[5,11],[-5,17],[5,17],[-5,-11],[5,-11],[-5,-5],[6,-9],[-32,10],[22,17],[42,22],[-9,34],[95,37],[16,127],[-111,7]]:
		var p = Vector3(titik[0],0,titik[1])
		b(p+Vector3.UP*1.64,Vector3(0.2,3.28,0.2),KAYU,true)
		b(p+Vector3.UP*0.3,Vector3(0.48,0.6,0.48),TEAL)
		b(p+Vector3.UP*3.52,Vector3(0.6,0.74,0.6),Color("ffcf67")).material_override = w.waktu_desa.lampu_bahan
		w.waktu_desa.lampu(p+Vector3.UP*3.45)
		for sisi in [-1,1]:
			b(p+Vector3(sisi*0.32,3.52,0),Vector3(0.07,0.8,0.65),KAYU)
		var atap = b(p+Vector3.UP*4,Vector3.ONE,TEAL)
		atap.mesh = PrismMesh.new()
		atap.mesh.size = Vector3(1.05,0.48,1.05)
	for titik in [[-5,19],[5,19],[-29,27],[97,40],[18,130],[-109,10]]:
		var p = Vector3(titik[0],0,titik[1])
		for sisi in [-1,1]:
			b(p+Vector3(sisi,0.34,0),Vector3(0.22,0.68,0.68),TEAL)
			b(p+Vector3(sisi,1,-0.36),Vector3(0.15,1,0.14),TEAL)
			var pot = p+Vector3(sisi*1.97,0.29,0)
			b(pot,Vector3(0.76,0.58,0.76),Color("bc6242"))
			b(pot+Vector3.UP*0.26,Vector3(0.86,0.14,0.86),KREM)
			w.bola(pot+Vector3.UP*0.53,0.48,Color("5ca144"))
			for i in 4:
				w.bola(pot+Vector3(0.29*cos(i*PI/2),0.87,0.29*sin(i*PI/2)),0.15,w.pendopo.WARNA[i])
		preload("res://scripts/inti/duduk.gd").bangku_bersama(w,p+Vector3(0,.13,.1),0.0,.63,int(titik[0]))
		b(p+Vector3.UP*0.68,Vector3(2.85,0.18,0.85),Color("d8904d"),true)
		for y in [1.08,1.38]:
			b(p+Vector3(0,y,-0.38),Vector3(2.8,0.22,0.12),Color("d8904d"))
	# Gerobak panen dengan roda berjari dan muatan buah.
	for titik in [[-12,24],[157,27],[29,139],[-155,6]]:
		var p = Vector3(titik[0],0,titik[1])
		b(p+Vector3.UP*0.75,Vector3(2.7,0.34,1.52),KAYU,true)
		for sisi in [-1,1]:
			b(p+Vector3(sisi*1.3,1.05,0),Vector3(0.12,0.45,1.55),KREM)
			b(p+Vector3(0,1.05,sisi*0.72),Vector3(2.7,0.4,0.12),Color("d78238"))
			b(p+Vector3(2,0.87,sisi*0.5),Vector3(1.6,0.12,0.12),KAYU)
			var pusat = p+Vector3(0,0.64,sisi*0.92)
			for i in 10:
				var a = TAU*i/10
				b(pusat+Vector3(cos(a),sin(a),0)*0.57,Vector3(0.13,0.39,0.16),KAYU).rotation.z = a
			for i in 4:
				b(pusat,Vector3(1.08,0.07,0.1),KREM).rotation.z = i*PI/4
			w.bola(pusat,0.15,TEAL)
		for i in 5:
			for j in 3:
				w.bola(p+Vector3((i-2)*0.46,1.24+0.15*(j%2),(j-1)*0.43),0.265,Color("f6a326") if i%2 else Color("e45538"))
	preload("res://scripts/inti/optimasi.gd").gabung(w,awal)
