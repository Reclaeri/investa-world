extends Node3D
# Jalur plaza dan trotoar dipisah supaya pejalan kaki tidak menyeberang jalur mobil.
var peta := AStarGrid2D.new()
var warga := []
var acak := RandomNumberGenerator.new()
const TUJUAN = [
	Vector2i(-16,-10),Vector2i(-10,-16),Vector2i(-6,-15),Vector2i(0,-17),
	Vector2i(7,-16),Vector2i(11,-16),Vector2i(16,-10),Vector2i(14,-4),
	Vector2i(14,5),Vector2i(16,11),Vector2i(10,16),Vector2i(3,18),
	Vector2i(-4,16),Vector2i(-11,16),Vector2i(-16,10),Vector2i(-14,5),
	Vector2i(-14,-5),Vector2i(-6,9),Vector2i(6,9),Vector2i(5,-9),
	Vector2i(-10,0),Vector2i(10,0),Vector2i(-5,-9)]

func _ready():
	peta.region = Rect2i(-17,-18,35,37)
	peta.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	peta.update()
	for x in range(-17,18):
		for z in range(-18,19):
			var p = Vector2i(x,z)
			var a = p.abs()
			var blok = p.length() < 7.2 or a.distance_to(Vector2i(15,15)) < 2.0
			blok = blok or a.distance_to(Vector2i(12,12)) < 1.6
			blok = blok or (a.x >= 16 and a.y <= 4) or (z <= -18 and a.x >= 3)
			blok = blok or p.distance_to(Vector2i(0,12)) < 1.8
			peta.set_point_solid(p,blok)
			peta.set_point_weight_scale(p,acak.randf_range(1.0,1.35))
	for i in 12:
		var luar = i >= 8
		var titik = Vector2i(Vector2(-18,-31).rotated((i-8)*PI/2).round()) if luar else TUJUAN[[0,3,6,8,10,13,15,18][i]]
		var n = bentuk(i)
		n.position = Vector3(titik.x,0,titik.y)
		warga.append({"node":n,"tujuan":Vector2i(titik),"sisi":i-8,"rute":PackedVector2Array(),
			"indeks":0,"jeda":acak.randf_range(0,1.8),"laju":acak.randf_range(1.55,2.55),"fase":0.0})

func bentuk(i):
	var w = get_parent()
	var n = Node3D.new()
	add_child(n)
	var baju = Color(["eb6758","259ca2","ffb836","9471d9","589be4","ef719e","54ab66","f58140"][i%8])
	var kulit = Color(["edb28a","bd8058","ffd0a1"][i%3])
	var rambut = Color(["342239","512e22","241e28","804727"][i%4])
	n.scale = Vector3.ONE
	w.balok(Vector3(0,0.96,0),Vector3(0.68,0.72,0.44),baju,false,n)
	w.balok(Vector3(0,1.64,0),Vector3(0.72,0.65,0.64),kulit,false,n)
	w.balok(Vector3(0,1.94,0),Vector3(0.78,0.23,0.7),rambut,false,n)
	w.balok(Vector3(0,1.67,0.3),Vector3(0.75,0.43 if i%2 else 0.78,0.18),rambut,false,n)
	w.balok(Vector3(0,0.99,0.32),Vector3(0.54,0.58,0.24),baju.darkened(0.45),false,n)
	for sisi in [-1,1]:
		w.balok(Vector3(sisi*0.16,1.61,-0.33),Vector3(0.08,0.13,0.04),Color("262132"),false,n)
		for kaki in [true,false]:
			var sendi = Node3D.new()
			sendi.name = ("Kaki" if kaki else "Tangan")+str(sisi)
			sendi.position = Vector3(sisi*0.18,0.65,0) if kaki else Vector3(sisi*0.45,1.27,0)
			n.add_child(sendi)
			var lebar = 0.29 if kaki else 0.2
			w.balok(Vector3(0,-0.24,0),Vector3(lebar,0.5,lebar),Color("314365") if kaki else baju,false,sendi)
			w.balok(Vector3(0,-0.55,-0.04),Vector3(lebar,0.18,lebar+0.08),Color("fff5dc") if kaki else kulit,false,sendi)
	preload("res://scripts/inti/model_warga.gd").pasang(n, i, 1.2, true, true)
	return n

func pilih(w):
	var awal: Vector2i = w.tujuan
	if w.sisi >= 0:
		var x = acak.randi_range(-26,26)
		var arah = w.sisi*PI/2
		var akhir = Vector2(x,-acak.randf_range(30,32)).rotated(arah).round()
		if akhir.distance_to(Vector2(awal)) < 12:
			akhir = Vector2(-22 if x>0 else 22,-31).rotated(arah).round()
		w.tujuan = Vector2i(akhir)
		w.rute = PackedVector2Array([akhir])
	else:
		var pilihan = []
		for p in TUJUAN:
			if awal.distance_to(p) >= 13 and not warga.any(func(lain): return lain.tujuan == p):
				pilihan.append(p)
		w.tujuan = pilihan[acak.randi_range(0,pilihan.size()-1)]
		w.rute = peta.get_point_path(awal,w.tujuan)
	w.indeks = 0

func _physics_process(delta):
	for w in warga:
		var n: Node3D = w.node
		var pos = Vector2(n.position.x,n.position.z)
		var gerak = false
		if w.jeda > 0:
			w.jeda -= delta
			n.rotation.y = lerp_angle(n.rotation.y,atan2(pos.x,pos.y),minf(1,delta*3))
		else:
			if w.indeks >= w.rute.size():
				pilih(w)
			var target: Vector2 = w.rute[w.indeks]
			var arah = pos.direction_to(target)
			if arah != Vector2.ZERO:
				n.rotation.y = lerp_angle(n.rotation.y,atan2(-arah.x,-arah.y),minf(1,delta*10))
				pos = pos.move_toward(target,w.laju*delta)
				w.fase += delta*w.laju*4.6
				gerak = true
			if pos.is_equal_approx(target):
				w.indeks += 1
				if w.indeks == w.rute.size():
					w.jeda = acak.randf_range(1.5,5.0)
		n.position = Vector3(pos.x,0.045*absf(sin(w.fase)) if gerak else 0.0,pos.y)
		for sisi in [-1,1]:
			var ayun = sisi*sin(w.fase)*0.52 if gerak else 0.0
			var kaki = n.get_node("Kaki"+str(sisi))
			kaki.rotation.x = lerpf(kaki.rotation.x,ayun,minf(1,delta*18))
			n.get_node("Tangan"+str(sisi)).rotation.x = -kaki.rotation.x*0.75
