extends Node3D
# Setiap warga berjalan di jalur datar dan berhenti sebentar di ujungnya.
const RUTE = [
	["Desa", -2, 4, -13, 5, "e16b65"],
	["Desa", 1, 10, 18, 13, "328fa2"],
	["Desa", -1, 16, -1, 26, "9569ba"],
	["Desa", -7, 41, -18, 47, "e09135"],
	["Sawah", 104, 31, 133, 31, "3c9b69"],
	["Sawah", 164, 35, 141, 35, "d45a46"],
	["Kebun", 9, 144, 9, 174, "de853a"],
	["Kebun", 57, 132, 23, 134, "387ca0"],
	["Peternakan", -116, 1, -143, 1, "4979bc"],
	["Peternakan", -172, -4, -148, -4, "b45065"]
]
var warga := []

func bangun(w):
	for i in RUTE.size():
		var d = RUTE[i]
		var n = Node3D.new()
		n.name = d[0]+str(i)
		add_child(n)
		var awal = Vector3(d[1],0,d[2])
		var akhir = Vector3(d[3],0,d[4])
		n.position = awal.lerp(akhir,0.15+0.17*(i%4))
		var baju = Color(d[5])
		var kulit = Color("f3bb87") if i%2 else Color("c88759")
		var rambut = Color("492e29")
		var celana = Color("344562")
		var tubuh = Node3D.new()
		n.add_child(tubuh)
		tubuh.position.y = 0.64
		w.balok(Vector3(0,0.34,0),Vector3(0.68,0.74,0.45),baju,false,tubuh)
		w.bola(Vector3(0,1.04,0),0.43,kulit,tubuh)
		w.bola(Vector3(0,1.25,0.05),0.46,rambut,tubuh).scale.y = 0.68
		for sisi in [-1,1]:
			w.bola(Vector3(0.145*sisi,1.04,-0.394),0.042,rambut,tubuh)
			w.bola(Vector3(0.24*sisi,0.94,-0.322),0.05,Color("e57558"),tubuh)
		w.balok(Vector3(0,0.9,-0.4),Vector3(0.13,0.035,0.04),rambut,false,tubuh)
		if i >= 4:
			var topi = Color("ecb954") if i<8 else Color("ab5f37")
			w.bola(Vector3(0,1.39,0),0.67,topi,tubuh).scale.y = 0.13
			w.bola(Vector3(0,1.49,0),0.41,topi,tubuh).scale.y = 0.58
			w.balok(Vector3(0,0.24,-0.24),Vector3(0.52,0.55,0.04),celana,false,tubuh)
			for sisi in [-1,1]:
				w.balok(Vector3(sisi*0.2,0.58,-0.24),Vector3(0.095,0.28,0.05),celana,false,tubuh)
		else:
			w.balok(Vector3(0,0.37,0.29),Vector3(0.55,0.59,0.24),Color("e5a954"),false,tubuh)
		var anggota = []
		for sisi in [-1,1]:
			var kaki = Node3D.new()
			n.add_child(kaki)
			kaki.position = Vector3(sisi*0.18,0.65,0)
			w.balok(Vector3(0,-0.26,0),Vector3(0.26,0.55,0.32),celana,false,kaki)
			w.balok(Vector3(0,-0.55,-0.045),Vector3(0.29,0.18,0.43),rambut,false,kaki)
			var tangan = Node3D.new()
			tubuh.add_child(tangan)
			tangan.position = Vector3(sisi*0.435,0.61,0)
			w.balok(Vector3(0,-0.19,0),Vector3(0.2,0.44,0.29),baju,false,tangan)
			w.bola(Vector3(0,-0.48,0),0.135,kulit,tangan)
			anggota.append_array([kaki,tangan])
		preload("res://scripts/inti/model_warga.gd").pasang(n, i, 1.2, true, true)
		warga.append({"n":n,"t":tubuh,"anggota":anggota,"asal":awal,"tujuan":akhir,"diam":0.0,"fase":float(i),"laju":1.15+0.22*(i%4)})
		n.rotation.y = atan2(awal.x-akhir.x,awal.z-akhir.z)

func _process(delta):
	for d in warga:
		var n: Node3D = d.n
		if d.diam > 0:
			d.diam -= delta
			if n.name.begins_with("Desa"):
				d.anggota[1].rotation.x = 2.35+0.32*sin(d.diam*9)
			else:
				d.t.rotation.x = -0.52*abs(sin(d.diam*PI/2))
			continue
		var arah: Vector3 = d.tujuan-n.position
		n.rotation.y = lerp_angle(n.rotation.y,atan2(-arah.x,-arah.z),minf(1,delta*6))
		n.position = n.position.move_toward(d.tujuan,d.laju*delta)
		d.fase += d.laju*delta*5
		var ayun = sin(d.fase)*0.52
		d.t.rotation.x = 0
		d.t.position.y = 0.64+0.055*abs(sin(d.fase))
		for j in 4:
			d.anggota[j].rotation.x = ayun if j in [0,3] else -ayun
		if n.position.is_equal_approx(d.tujuan):
			d.diam = 2.0
			d.tujuan = d.asal
			d.asal = n.position
			for anggota in d.anggota:
				anggota.rotation.x = 0

