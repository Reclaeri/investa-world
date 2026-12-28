extends Node3D

const PUSAT = [Vector3(178,0,40),Vector3(66,0,110),Vector3(-171,0,-24)]
const NAMA = ["Lumbung Sawah","Lumbung Kebun","Lumbung Ternak"]
const KAYU = Color("87472d")
const KREM = Color("ffedbc")
const MADU = Color("d59850")
var w
var id: int
var terbuka := false
var bergerak := false
var pintu := []
var dinding := []
var atap := Node3D.new()
var batas: CollisionShape3D
var dalam := false
var mask_lama: int

static func lokasi(i:int, x:float, z:float) -> Vector3:
	return PUSAT[i] + Vector3(x,0,z)*( -1 if i==0 else 1)

func kotak(induk, p, ukuran, cat):
	return w.balok(p,ukuran,cat,false,induk)

func blok(p,ukuran):
	return w.tembok(to_global(p),ukuran)

func bangun(dunia, nomor:int, cat:Color):
	w = dunia
	id = nomor
	name = "Lumbung"+str(id)
	position = PUSAT[id]
	rotation.y = PI if id==0 else 0.0
	add_child(atap)
	for i in 4:
		var sisi = Node3D.new()
		add_child(sisi)
		dinding.append(sisi)
		var lebar = 12.0 if i%2==0 else 9.0
		sisi.rotation.y = i*PI/2
		sisi.position = Vector3.BACK.rotated(Vector3.UP,sisi.rotation.y)*(4.5 if i%2==0 else 6.0)
		for j in int(lebar):
			var x = j-lebar/2+0.5
			if i==0 and absf(x)<2:
				continue
			kotak(sisi,Vector3(x,2.8,0),Vector3(1,5.6,0.24),cat.lightened(0.055*(j%2)))
			kotak(sisi,Vector3(x-0.46,2.8,0.14),Vector3(0.09,5.6,0.1),KAYU)
		for x in [-lebar/2,lebar/2]:
			kotak(sisi,Vector3(x,2.8,0),Vector3(0.32,5.7,0.38),KREM)
		kotak(sisi,Vector3(0,5.52,0),Vector3(lebar,0.24,0.45),KREM)
		if i>0:
			for x in [-2.3,2.3]:
				kotak(sisi,Vector3(x,3.7,0),Vector3(2,1.45,0.32),KREM)
				kotak(sisi,Vector3(x,3.7,0),Vector3(1.76,1.23,0.35),Color("7dd2dd")).material_override=w.waktu_desa.jendela_bahan
				kotak(sisi,Vector3(x,3.7,0),Vector3(0.1,1.3,0.38),KREM)
	blok(Vector3(0,2.8,-4.5),Vector3(12,5.6,0.3))
	kotak(dinding[0],Vector3(0,4.85,0),Vector3(4,1.5,0.25),cat)
	kotak(dinding[0],Vector3(0,4.77,0.22),Vector3(7.8,1.02,0.2),KAYU)
	var label=Label3D.new()
	label.text=NAMA[id]
	label.font_size=52
	label.pixel_size=0.012
	label.position=Vector3(0,4.77,0.34)
	label.modulate=KREM
	dinding[0].add_child(label)
	batas=blok(Vector3(0,2,4.5),Vector3(4,4,0.34)).get_child(0)
	for s in [-1,1]:
		blok(Vector3(6*s,2.8,0),Vector3(0.3,5.6,9))
		blok(Vector3(4*s,2.8,4.5),Vector3(4,5.6,0.3))
		var daun=Node3D.new()
		daun.position=Vector3(s,0,0.28)
		dinding[0].add_child(daun)
		pintu.append(daun)
		kotak(daun,Vector3(0,2,0),Vector3(2,4,0.18),KAYU)
		for y in [0.18,3.86]:
			kotak(daun,Vector3(0,y,0),Vector3(2,0.2,0.26),KREM)
		kotak(daun,Vector3(0,2,0),Vector3(0.2,4.1,0.24),KREM).rotation.z=-s*0.44
		kotak(daun,Vector3(-s*0.73,1.85,0),Vector3(0.13,0.55,0.42),MADU)
		kotak(atap,Vector3(3.24*s,7,0),Vector3(7.3,0.28,10.4),Color("793529")).rotation.z=-s*0.44
		for j in 11:
			kotak(atap,Vector3(3.24*s,7.18,j-5),Vector3(7.3,0.14,0.15),Color("b85235")).rotation.z=-s*0.44
	var loteng=kotak(atap,Vector3(0,6.93,0),Vector3.ONE,cat)
	loteng.mesh=PrismMesh.new()
	loteng.mesh.size=Vector3(12.2,2.85,9)
	isi()
	for bagian in dinding+[atap,self]:
		preload("res://scripts/inti/optimasi.gd").gabung(bagian,0,0.0)

func isi():
	for i in 18:
		kotak(self,Vector3(0,0,4.25-i*0.5),Vector3(12,0.08,0.49),MADU.darkened(0.06*(i%3)))
	for s in [-1,1]:
		blok(Vector3(s*5,1,0),Vector3(1.55,2,7.1))
		for z in [-3.5,0,3.5]:
			kotak(self,Vector3(s*5,1.5,z),Vector3(0.19,3,0.18),KAYU)
		for y in [0.26,1.6,2.94]:
			kotak(self,Vector3(s*5,y,0),Vector3(1.6,0.15,7.2),KAYU)
			for j in 4:
				var p=Vector3(s*5,y+0.46,-2.6+j*1.72)
				if id==0:
					w.bola(p,0.48,KREM,self).scale=Vector3(0.95,1.12,1.15)
					kotak(self,p+Vector3.UP*0.49,Vector3(0.32,0.22,0.3),KREM)
					kotak(self,p,Vector3(0.97,0.15,0.42),Color("4d9461"))
				elif id==1:
					kotak(self,p,Vector3(1.2,0.65,1.36),MADU)
					for h in [-0.2,0.2]:
						kotak(self,p+Vector3.UP*h,Vector3(1.24,0.09,1.38),KAYU)
					for k in 6:
						w.bola(p+Vector3((k%2-0.5)*0.46,0.39,(floori(k/2.0)-1)*0.41),0.23,[Color("ea5340"),Color("ffad23"),Color("93c545")][j%3],self)
				else:
					kotak(self,p,Vector3(1.22,0.76,1.47),Color("eaba48"))
					for dz in [-0.44,0.44]:
						kotak(self,p+Vector3.BACK*dz,Vector3(1.25,0.79,0.09),KREM)
	for i in 9:
		kotak(self,Vector3(0,0.19+i*0.28,-3.85),Vector3(6.5,0.24,0.74),MADU if i%2 else KAYU)
	blok(Vector3(0,1.25,-3.85),Vector3(6.5,2.5,0.8))
	w.waktu_desa.lampu(to_global(Vector3(0,4,0)),9.0)

func dekat_pintu() -> bool:
	var q=to_local(w.pemain.position)
	return absf(q.x)<2.45 and absf(q.z-4.5)<2.35

func ubah():
	if bergerak or not dekat_pintu():
		return
	var q=to_local(w.pemain.position)
	if terbuka and absf(q.z-4.5)<0.93:
		return
	bergerak=true
	terbuka=not terbuka
	batas.set_deferred("disabled",terbuka)
	var tw=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	for daun in pintu:
		tw.tween_property(daun,"position:x",signf(daun.position.x)*(3.1 if terbuka else 1.0),0.45)
	tw.chain().tween_callback(func(): bergerak=false)

func _process(_delta):
	if not w.pemain or not w.pivot:
		return
	var q=to_local(w.pemain.position)
	var masuk=absf(q.x)<5.9 and q.z > -4.4 and q.z < (5.35 if terbuka else 4.45)
	var arm=w.pivot.get_child(0)
	if masuk!=dalam:
		dalam=masuk
		if masuk:
			mask_lama=arm.collision_mask
			arm.collision_mask=0
		else:
			arm.collision_mask=mask_lama
		atap.visible=not masuk
		for sisi in dinding:
			sisi.show()
	if dalam:
		var cam=to_local(arm.get_child(0).global_position)
		for sisi in dinding:
			sisi.visible = (cam-sisi.position).dot(sisi.position)<0
