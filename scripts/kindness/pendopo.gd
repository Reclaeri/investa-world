extends Node3D

const WARNA = [Color("ff6169"), Color("ffbe38"), Color("35dabb"), Color("ac85ff"), Color("ff90bd")]
const NAMA = ["Bunga", "Lentera", "Pita", "Mentari", "Kupu-kupu"]
const KAYU = Color("8b4735")
const SUSU = Color("fff0ba")
var w
var kamera: Camera3D
var sebelumnya: Camera3D
var bar: CanvasLayer
var judul: Label
var aksi: Button
var row: HBoxContainer
var daftar_slot := []
var hasil := []
var urutan := []
var warna := 0
var slot := 0
var target: Dictionary
var tinggi := 1
var seret := false
var tali := []
var waktu := 0.0
const LEVEL = [2.45,3.15,3.85]

func kotak(p, s, c, induk = self):
	return w.balok(p, s, c, false, induk)

func bangun(dunia):
	w = dunia
	position = Vector3(-20, 0, 12)
	# Pendopo terbuka dengan lantai rata untuk jalur pemain.
	for i in 18:
		kotak(Vector3(i-8.5,-0.04,6),Vector3(0.99,0.12,12),Color("ddab72") if i%2 else Color("eabb84"))
	kotak(Vector3(0,3.3,0),Vector3(18,6.6,0.3),Color("185764"))
	for x in [-8.6,-6.6,6.6,8.6]:
		kotak(Vector3(x,3.4,0.3),Vector3(0.4,6.8,0.5),KAYU)
		for y in [0.5,6.1]:
			kotak(Vector3(x,y,0.3),Vector3(0.6,0.32,0.65),SUSU)
	for x in [-8,8]:
		kotak(Vector3(x,3,0.25),Vector3(1.7,6,0.22),Color("cd435a"))
		for z in [2,5,8,11]:
			kotak(Vector3(x,0.33,z),Vector3(1,0.66,1),KAYU)
			for j in 3:
				w.bola(Vector3(x+0.34*(j-1),0.95,z),0.44,Color("509b51"),self)
				w.bola(Vector3(x+0.34*(j-1),1.3,z),0.2,WARNA[j],self)
	for y in [0.45,5.5,6.5]:
		kotak(Vector3(0,y,0.2),Vector3(18,0.14,0.2),SUSU)
	for i in 23:
		var x = (i-11)*0.73
		var y = 6.22-0.43*abs(sin(x*0.39))
		kotak(Vector3(x,y,0.52),Vector3(0.44,0.44,0.1),WARNA[i%5]).rotation.z = PI/4
		w.bola(Vector3(x,y+0.28,0.55),0.1,SUSU,self)
	kotak(Vector3(0,0.04,4),Vector3(12,0.035,6),Color("a62f50"))
	for x in [-5.7,5.7]:
		kotak(Vector3(x,0.065,4),Vector3(0.11,0.015,6),SUSU)
	# Meja prasmanan dan kanopi bergaris
	kotak(Vector3(-4,0.48,7),Vector3(6,0.94,1.2),Color("238780"))
	kotak(Vector3(-4,1,7),Vector3(6.3,0.12,1.4),SUSU)
	for x in [-7,-1]:
		kotak(Vector3(x,1.65,6.5),Vector3(0.14,3.3,0.14),KAYU)
	for i in 10:
		kotak(Vector3(-6.88+i*0.64,3.3,7),Vector3(0.64,0.18,2),SUSU if i%2 else WARNA[0]).rotation.x = 0.18

# Tinggi permukaan papan 0.02, karpet 0.0575. Sisakan ruang di depan stan.
func titik_sapu() -> Array:
	return [
		position + Vector3(4.6,0.02,9.55),
		position + Vector3(2.8,0.058,3.25),
		position + Vector3(-3.8,0.058,3.25),
		position + Vector3(-4.6,0.02,9.55),
		position + Vector3(0,0.02,9.55)
	]

func kursi(n):
	for x in [-0.43,0.43]:
		for z in [-0.4,0.4]:
			kotak(Vector3(x,0.4,z),Vector3(0.14,0.8,0.14),KAYU,n)
	kotak(Vector3(0,0.8,0),Vector3(1.2,0.22,1.1),WARNA[1],n)
	kotak(Vector3(0,1.3,0.48),Vector3(1.16,0.9,0.15),KAYU,n)

func ornamen(n, jenis, c):
	var inti = w.bola(Vector3.ZERO,0.34,SUSU,n)
	if jenis == 1:
		inti.scale = Vector3(1.65,2,1.3)
		inti.material_override.albedo_color = c
		for y in [-0.61,0.61]:
			kotak(Vector3(0,y,0),Vector3(0.65,0.16,0.45),SUSU,n)
		kotak(Vector3(0,-0.87,0),Vector3(0.12,0.42,0.12),WARNA[1],n)
	elif jenis in [0,3]:
		var jumlah = 7 if jenis == 0 else 12
		for i in jumlah:
			var a = TAU*i/jumlah
			var kelopak = w.bola(Vector3(cos(a)*0.56,sin(a)*0.56,-0.1),0.31,c,n)
			kelopak.scale = Vector3(1.2,0.9 if jenis == 0 else 0.34,0.55)
			kelopak.rotation.z = a
	else:
		for sisi in [-1,1]:
			for arah in [-1,1]:
				var sayap = w.bola(Vector3(sisi*0.46,arah*0.32,-0.08),0.4,c,n)
				sayap.scale = Vector3(1.25,0.85,0.55)
				sayap.rotation.z = sisi*arah*0.65
			if jenis == 2:
				kotak(Vector3(sisi*0.28,-0.55,0),Vector3(0.24,0.85,0.12),c,n).rotation.z = sisi*0.45

func mulai(b):
	target = b
	w.terkunci = true
	w.ui.hide()
	w.pemain.hide()
	b.node.hide()
	sebelumnya = get_viewport().get_camera_3d()
	kamera = Camera3D.new()
	add_child(kamera)
	kamera.position = Vector3(0,2.45,5.85)
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.size = 18.5
	kamera.current = true
	bar = CanvasLayer.new()
	add_child(bar)
	var bawah = PanelContainer.new()
	bar.add_child(bawah)
	bawah.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bawah.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var latar = StyleBoxFlat.new()
	latar.bg_color = Color("133844f5")
	latar.set_content_margin_all(10)
	latar.border_width_top = 4
	latar.border_color = SUSU
	bawah.add_theme_stylebox_override("panel",latar)
	var kolom = VBoxContainer.new()
	bawah.add_child(kolom)
	judul = w.tulisan(kolom,"",22)
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	kolom.add_child(row)
	w.tombol(row,"Geser",geser)
	w.tombol(row,"Ganti warna",ganti)
	w.tombol(row,"Urungkan",undur)
	w.tombol(row,"Tinggi",atur_tinggi)
	aksi = w.tombol(row,"Pasang",pasang)
	row.add_theme_constant_override("separation",12)
	for tombol in row.get_children():
		var gaya = StyleBoxFlat.new()
		gaya.bg_color = Color("ffc85a") if tombol == aksi else Color("fff1ce")
		gaya.set_corner_radius_all(14)
		gaya.set_content_margin_all(10)
		gaya.border_width_bottom = 4
		gaya.border_color = Color("cc8943")
		for status in ["normal","hover","pressed","disabled"]:
			var rupa = gaya.duplicate()
			if status == "hover": rupa.bg_color = Color("91f4cf")
			if status == "pressed": rupa.bg_color = Color("55c5ab")
			if status == "disabled": rupa.bg_color = Color("779397")
			tombol.add_theme_stylebox_override(status,rupa)
			tombol.add_theme_color_override("font_"+status+"_color",Color("183444"))
		tombol.add_theme_color_override("font_color",Color("183444"))
	for i in 3+w.jenjang:
		var n = Node3D.new()
		add_child(n)
		n.position = Vector3((i-1-w.jenjang*0.5)*12/(2+w.jenjang),3.15,0.9)
		daftar_slot.append(n)
		tali.append(kotak(Vector3(n.position.x,4.4,0.81),Vector3(0.038,2.2,0.038),SUSU))
		w.bola(Vector3(n.position.x,5.44,0.8),0.13,WARNA[i],self)
	perbarui()

func atur_tinggi():
	if hasil.size() == daftar_slot.size(): return
	tinggi = (tinggi+1)%LEVEL.size()
	perbarui()

func _input(e):
	if seret and (e is InputEventMouseButton or e is InputEventScreenTouch) and not e.pressed:
		_unhandled_input(e)

func _process(delta):
	waktu += delta
	for i in hasil.size():
		hasil[i].rotation.z = sin(waktu*2.2+i)*0.09

func _unhandled_input(e):
	if target.is_empty() or hasil.size()==daftar_slot.size(): return
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseButton or e is InputEventMouseMotion): return
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
	var titik = kamera.project_position(e.position,4.95)-global_position
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if e.pressed:
			seret = titik.distance_to(daftar_slot[slot].position)<1.4
			if seret: get_viewport().set_input_as_handled()
			return
		if not seret: return
		seret = false
		get_viewport().set_input_as_handled()
		var dekat = -1
		var jarak = 1.42
		for i in daftar_slot.size():
			if daftar_slot[i] in hasil: continue
			var dx = absf(titik.x-daftar_slot[i].position.x)
			if dx<jarak:
				dekat = i
				jarak = dx
		if dekat>=0 and titik.y>=1.65 and titik.y<=4.75:
			slot = dekat
			tinggi = clampi(roundi((titik.y-2.45)/0.7),0,2)
			perbarui()
			pasang()
		else:
			perbarui()
	elif seret:
		daftar_slot[slot].position = Vector3(clampf(titik.x,-7,7),clampf(titik.y,1.65,4.75),1.1)
		get_viewport().set_input_as_handled()

func perbarui():
	for n in daftar_slot:
		if n not in hasil:
			var i = daftar_slot.find(n)
			n.rotation.z = 0
			n.position = Vector3(tali[i].position.x,LEVEL[tinggi] if i==slot else 3.15,0.9)
			tali[i].position.y = (5.44+n.position.y)/2
			tali[i].scale.y = (5.44-n.position.y)/2.2
			for c in n.get_children():
				n.remove_child(c)
				c.queue_free()
			if n == daftar_slot[slot]:
				ornamen(n,hasil.size(),WARNA[warna])
				for sisi in [-1,1]:
					kotak(Vector3(sisi*0.15,1.38,0),Vector3(0.46,0.13,0.12),SUSU,n).rotation.z = sisi*0.72
			else:
				w.bola(Vector3.ZERO,0.18,SUSU,n)
				for k in 8:
					w.bola(Vector3(cos(k*PI/4),sin(k*PI/4),0)*0.62,0.065,SUSU,n)
	var penuh = hasil.size() == daftar_slot.size()
	row.get_child(0).disabled = penuh or hasil.size() == daftar_slot.size()-1
	row.get_child(1).disabled = penuh
	row.get_child(2).disabled = hasil.is_empty()
	row.get_child(3).disabled = penuh
	aksi.text = "Rayakan!" if penuh else "Pasang"
	judul.text = "Panggung siap! Mau mengubah susunannya?" if penuh else "%s  |  %d/%d terpasang  |  Seret ke gantungan atau tekan Pasang" % [NAMA[hasil.size()],hasil.size(),daftar_slot.size()]

func geser():
	if hasil.size() == daftar_slot.size(): return
	slot = (slot+1)%daftar_slot.size()
	while daftar_slot[slot] in hasil:
		slot = (slot+1)%daftar_slot.size()
	perbarui()

func ganti():
	if hasil.size() == daftar_slot.size(): return
	warna = (warna+1)%WARNA.size()
	perbarui()

func undur():
	if hasil.is_empty(): return
	slot = daftar_slot.find(hasil.pop_back())
	var pilihan = urutan.pop_back()
	warna = pilihan.x
	tinggi = pilihan.y
	perbarui()

func pasang():
	seret = false
	if hasil.size() == daftar_slot.size():
		sebelumnya.current = true
		kamera.queue_free()
		bar.queue_free()
		w.ui.show()
		w.pemain.show()
		w.terkunci = false
		w.selesai_benda(target)
		target = {}
		w.confetti(Vector3(-20,1,15))
		return
	var n = daftar_slot[slot]
	for i in 2:
		var penanda = n.get_child(-1)
		n.remove_child(penanda)
		penanda.queue_free()
	hasil.append(n)
	urutan.append(Vector2i(warna,tinggi))
	w.confetti(n.global_position)
	tinggi = 1
	w.bunyi([523+hasil.size()*75])
	n.scale = Vector3.ONE*0.5
	create_tween().tween_property(n,"scale",Vector3.ONE,0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	warna = (warna+1)%WARNA.size()
	if hasil.size() < daftar_slot.size():
		geser()
	else:
		perbarui()

