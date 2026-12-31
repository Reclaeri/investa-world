extends Node3D

signal selesai(berhasil: bool)

const ASET = preload("res://scripts/nature/aset_misi.gd")
const BENGKEL := "Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Technician_Workshop/"
const MODEL = ["06_Replacement_Gear_Large.glb", "07_Replacement_Gear_Medium.glb", "08_Replacement_Gear_Small.glb", "10_Virtual_Connector_Module_1.glb", "11_Virtual_Connector_Module_2.glb"]
const NAMA = ["Besar", "Sedang", "Kecil", "Pengunci kiri", "Pengunci kanan"]
const DIAMETER = [1.8, 1.35, .95, .55, .55]
const SLOT = [Vector3(-2.1, 13.65, 3.2), Vector3(0, 13.65, 3.2), Vector3(1.7, 13.65, 3.2), Vector3(-3.8, 13.65, 3.2), Vector3(3.8, 13.65, 3.2)]
const LANTAI := 12.0
const TUAS := Vector3(3.8, 12.0, 6.0)
const LIFT_XZ := Vector2(-6.8, 6.6)

var w
var d
var lift := AnimatableBody3D.new()
var dasar_lift := 0.0
var lift_bergerak := false
var tujuan_lift := 0.0
var asal_lift := 0.0
var fraksi_lift := 0.0
var menumpang := false
var pernah_di_atas := false
var gerigi: Array[Node3D] = []
var label_slot: Array[Label3D] = []
var lampu_slot: Array[MeshInstance3D] = []
var rak: Array[Vector3] = []
var gagang: Node3D
var atap := Node3D.new()
var hud := CanvasLayer.new()
var pesan := Label.new()
var indikator := ProgressBar.new()
var bawa := -1
var terpasang: Array[int] = []
var selesai_mesin := false
var sinematik := false
var aktif := false
var sisa_waktu := 0.0
var waktu_pesan := 0.0
var jeda_input := 0.0
var transisi: Tween
var kamera_film: Camera3D
var kamera_awal: Camera3D

func bangun(pulau):
	d = pulau
	w = d.w
	name = "RuangMesinMenara"
	var tanah_lift := to_global(Vector3(LIFT_XZ.x,0,LIFT_XZ.y))
	dasar_lift = w.tujuan_dunia(tanah_lift.x,tanah_lift.z).y - position.y + .12
	bangun_ruang()
	bangun_lift()
	bangun_peralatan()
	hud.layer = 4
	add_child(hud)
	hud.add_child(pesan)
	pesan.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	pesan.offset_left = 18
	pesan.offset_top = -175
	pesan.offset_right = 680
	pesan.offset_bottom = -140
	pesan.add_theme_font_size_override("font_size", 20)
	pesan.add_theme_constant_override("outline_size", 5)
	pesan.add_theme_color_override("font_outline_color", Color("173748"))
	pesan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(indikator)
	indikator.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	indikator.offset_left = 18
	indikator.offset_top = -134
	indikator.offset_right = 250
	indikator.offset_bottom = -124
	indikator.show_percentage = false
	indikator.mouse_filter = Control.MOUSE_FILTER_IGNORE

func blok(p: Vector3, ukuran: Vector3, warna: Color, padat := false, induk: Node3D = self) -> MeshInstance3D:
	var n: MeshInstance3D = w.balok(p, ukuran, warna, padat, induk)
	n.add_to_group("tanpa_tabrakan")
	return n

func bangun_ruang():
	blok(Vector3(0, LANTAI-.12, 6.2), Vector3(11,.24,8), Color("91b4b0"), true)
	blok(Vector3(0, LANTAI+1.75, 2.18), Vector3(11,3.5,.22), Color("294954"), true)
	for sisi in [-1,1]:
		blok(Vector3(sisi*5.5,LANTAI+.65,4), Vector3(.18,1.3,3.6), Color("456e79"), true)
		blok(Vector3(sisi*5.5,LANTAI+.65,9.3), Vector3(.18,1.3,1.7), Color("456e79"), true)
		blok(Vector3(sisi*5.5,LANTAI+1.8,2.25), Vector3(.24,3.6,.24), Color("c1d9d2"))
		blok(Vector3(sisi*5.5,LANTAI+1.8,10.15), Vector3(.24,3.6,.24), Color("c1d9d2"))
	blok(Vector3(0,LANTAI+.65,10.15), Vector3(11,1.3,.18), Color("456e79"), true)
	add_child(atap)
	blok(Vector3(0,LANTAI+3.75,6.2), Vector3(11.6,.22,8.6), Color("355762"), false, atap)
	# Dua bukaan di sisi lift dan rel pengaman pada sisi lainnya.
	blok(Vector3(5.5,LANTAI+.65,6.65), Vector3(.18,1.3,1.8), Color("456e79"), true)
	blok(Vector3(0,LANTAI+.1,6.2),Vector3(.14,.015,6.5),Color("f0cb78"))
	for x in [-3.7,3.7]:
		blok(Vector3(x,LANTAI+.02,8.7),Vector3(2.6,.03,1.2),Color("466d73"))

func bangun_lift():
	var tengah := (dasar_lift+LANTAI)*.5
	for z in [5.25,7.95]:
		blok(Vector3(-8.05,tengah,z),Vector3(.18,LANTAI-dasar_lift+2,.18),Color("5d7a80"))
	blok(Vector3(LIFT_XZ.x,dasar_lift-.15,LIFT_XZ.y),Vector3(3.1,.3,3),Color("52747d"),true)
	lift.sync_to_physics = false
	add_child(lift)
	lift.name = "LiftBergerak"
	lift.position = Vector3(LIFT_XZ.x,dasar_lift,LIFT_XZ.y)
	var bentuk := BoxShape3D.new()
	bentuk.size = Vector3(2.8,.22,2.5)
	var batas := CollisionShape3D.new()
	batas.shape = bentuk
	lift.add_child(batas)
	blok(Vector3.ZERO,bentuk.size,Color("dfc074"),false,lift)
	for z in [-1.18,1.18]:
		blok(Vector3(0,.6,z),Vector3(2.8,1.2,.09),Color("426c78"),true,lift)
	blok(Vector3(-1.3,.6,0),Vector3(.09,1.2,2.4),Color("426c78"),true,lift)

func bangun_peralatan():
	for x in [-4,0,4]:
		for z in [8.25,9.15]:
			blok(Vector3(x,LANTAI+.3,z),Vector3(.14,.6,.14),Color("456e79"))
	blok(Vector3(0,LANTAI+.65,8.7),Vector3(9,.14,1.2),Color("779991"),true)
	for i in MODEL.size():
		rak.append(Vector3(-3.7+i*1.85,LANTAI+.95,8.7))
		var benda := Node3D.new()
		add_child(benda)
		benda.position = rak[i]
		var model: Node3D = ASET.buat(benda,BENGKEL+MODEL[i],Vector3.ZERO)
		if model:
			model.rotation.x = PI*.5 if i < 3 else 0.0
			var kotak := AABB()
			var ada := false
			for mesh in model.find_children("*","MeshInstance3D",true,false):
				var batas: AABB = model.global_transform.affine_inverse()*mesh.global_transform*mesh.get_aabb()
				kotak = kotak.merge(batas) if ada else batas
				ada = true
				mesh.add_to_group("tanpa_tabrakan")
			var skala: float = DIAMETER[i]/maxf(kotak.size.x,maxf(kotak.size.y,kotak.size.z))
			model.scale = Vector3.ONE*skala
			model.position = -(model.basis*kotak.get_center())
		gerigi.append(benda)
		var lampu := blok(SLOT[i]+Vector3(0,0,-.12),Vector3(DIAMETER[i]+.17,DIAMETER[i]+.17,.12),Color("294954"))
		lampu_slot.append(lampu)
		var nama := Label3D.new()
		add_child(nama)
		nama.text = NAMA[i]
		nama.position = SLOT[i]+Vector3(0,DIAMETER[i]*.5+.35,0)
		nama.font_size = 24
		nama.pixel_size = .009
		label_slot.append(nama)
		if i < 3:
			var poros := ASET.buat(self,BENGKEL+"09_Replacement_Axle.glb",SLOT[i]+Vector3(0,0,-.02),3.0)
			if poros:
				poros.rotation.y = PI*.5
				for mesh in poros.find_children("*","MeshInstance3D",true,false):
					mesh.add_to_group("tanpa_tabrakan")
	blok(TUAS+Vector3(0,.7,0),Vector3(.85,1.4,.8),Color("365a64"),true)
	gagang = Node3D.new()
	add_child(gagang)
	gagang.position = TUAS+Vector3(0,1.5,0)
	gagang.rotation.x = -.65
	blok(Vector3(0,.4,0),Vector3(.1,.85,.1),Color("bacac1"),false,gagang)
	blok(Vector3(0,.85,0),Vector3(.55,.15,.18),Color("e7b96b"),false,gagang)

func jumlah() -> int:
	return 5 if w.jenjang == 2 else 3

func siapkan():
	aktif = w.tahap == 18
	hud.visible = aktif
	terpasang.clear()
	var data: Dictionary = w.progres_menara
	for id in data.get("terpasang",[]):
		if id is int and id >= 0 and id < jumlah() and id not in terpasang:
			terpasang.append(id)
	if w.jenjang == 0 and 2 not in terpasang:
		terpasang.append(2)
	selesai_mesin = w.tahap > 18 or bool(data.get("berhasil",false))
	if selesai_mesin:
		terpasang.assign(range(jumlah()))
	batas_waktu()
	for i in gerigi.size():
		gerigi[i].visible = i < jumlah()
		label_slot[i].visible = i < jumlah()
		lampu_slot[i].visible = i < jumlah()
		gerigi[i].position = SLOT[i] if i in terpasang else rak[i]
		warna_slot(i,Color("76e4a0") if i in terpasang else Color("416b77"))
	if selesai_mesin:
		gagang.rotation.x = .7

func batas_waktu():
	sisa_waktu = 240.0 if w.jenjang == 1 else 150.0

func simpan():
	w.progres_menara = {"terpasang":terpasang.duplicate(),"berhasil":selesai_mesin}
	w.simpan()

func warna_slot(i: int, warna: Color):
	lampu_slot[i].material_override.albedo_color = warna
	lampu_slot[i].material_override.emission_enabled = true
	lampu_slot[i].material_override.emission = warna
	lampu_slot[i].material_override.emission_energy_multiplier = .35

func cari_aksi() -> Dictionary:
	var bawah := to_local(w.pemain.global_position).y < LANTAI-3
	var posisi_panggil := Vector3(LIFT_XZ.x,dasar_lift if bawah else LANTAI,LIFT_XZ.y)
	var pilihan: Array[Dictionary] = [{"jenis":"lift","id":0,"p":to_global(posisi_panggil+Vector3.UP*.14)}]
	if selesai_mesin:
		return pilihan[0] if w.pemain.global_position.distance_to(pilihan[0].p) < 2.6 else {}
	if bawa < 0:
		for i in jumlah():
			if i not in terpasang:
				pilihan.append({"jenis":"ambil","id":i,"p":gerigi[i].global_position})
		pilihan.append({"jenis":"tuas","id":0,"p":to_global(TUAS+Vector3.UP*.5)})
	else:
		for i in jumlah():
			if i not in terpasang:
				pilihan.append({"jenis":"pasang","id":i,"p":to_global(SLOT[i])})
	var dekat := 2.6
	var hasil := {}
	for aksi in pilihan:
		var jarak: float = w.pemain.global_position.distance_to(aksi.p)
		if jarak < dekat:
			dekat = jarak
			hasil = aksi
	return hasil

func target() -> Vector3:
	var aksi := cari_aksi()
	if not aksi.is_empty():
		return aksi.p
	if to_local(w.pemain.global_position).y < LANTAI-3:
		return to_global(Vector3(LIFT_XZ.x,dasar_lift+.14,LIFT_XZ.y))
	if selesai_mesin:
		return to_global(lift.position+Vector3.UP*.14)
	if bawa >= 0:
		return to_global(SLOT[bawa])
	for i in jumlah():
		if i not in terpasang:
			return gerigi[i].global_position
	return to_global(TUAS)

func teks_aksi() -> String:
	var aksi := cari_aksi()
	if aksi.is_empty():
		return "Kembali ke lift untuk turun." if selesai_mesin else "Ikuti panah ke ruang mesin."
	match aksi.jenis:
		"lift":
			if w.pemain.global_position.distance_to(to_global(lift.position+Vector3.UP*.14)) >= 2.6:
				return "Panggil lift."
			return "Naik lift." if lift.position.y < LANTAI-1 else "Turun lift."
		"ambil": return "Ambil " + ("roda gigi " if aksi.id < 3 else "") + NAMA[aksi.id].to_lower() + "."
		"pasang": return "Pasang komponen pada poros."
	return "Tarik tuas untuk menyalakan turbin."

func interaksi():
	if not aktif or lift_bergerak or sinematik or jeda_input > 0:
		return
	var aksi := cari_aksi()
	if aksi.is_empty():
		return
	jeda_input = .25
	match aksi.jenis:
		"lift":
			mulai_lift()
		"ambil":
			bawa = aksi.id
			w.badan.pegang = true
			w.bunyi([550,740])
		"pasang":
			pasang(aksi.id)
		"tuas":
			if terpasang.size() == jumlah():
				nyalakan()
			else:
				pesan.text = "Roda tersendat — lengkapi komponen yang menyala."
				waktu_pesan = 2
				w.bunyi([220,165])
				goyang_tuas()

func pasang(id: int):
	if bawa < 0:
		return
	if id != bawa:
		var gagal := bawa
		bawa = -1
		w.badan.pegang = false
		warna_slot(id,Color("ed776d"))
		var tw := create_tween()
		tw.tween_property(gerigi[gagal],"position",SLOT[id]+Vector3(0,.35,.6),.18)
		tw.tween_property(gerigi[gagal],"position",rak[gagal],.45).set_trans(Tween.TRANS_BOUNCE)
		tw.tween_callback(warna_slot.bind(id,Color("416b77")))
		jeda_input = .7
		pesan.text = "Roda tidak cocok — ambil lagi dari rak."
		waktu_pesan = 2
		w.bunyi([220,165])
		return
	terpasang.append(id)
	bawa = -1
	w.badan.pegang = false
	gerigi[id].position = SLOT[id]
	warna_slot(id,Color("76e4a0"))
	w.bunyi([660,880])
	simpan()

func kembalikan():
	if bawa >= 0:
		gerigi[bawa].position = rak[bawa]
		bawa = -1
		w.badan.pegang = false

func mulai_lift():
	kembalikan()
	lift_bergerak = true
	asal_lift = lift.position.y
	tujuan_lift = LANTAI if asal_lift < LANTAI-1 else dasar_lift
	fraksi_lift = 0
	menumpang = w.pemain.global_position.distance_to(to_global(lift.position+Vector3.UP*.14)) < 2.6
	if menumpang:
		w.terkunci = true
		w.pemain.velocity = Vector3.ZERO
		w.pemain.global_position = to_global(lift.position+Vector3.UP*.14)

func goyang_tuas():
	var tw := create_tween()
	tw.tween_property(gagang,"rotation:x",.05,.13)
	tw.tween_property(gagang,"rotation:x",-.65,.2)

func _physics_process(delta: float):
	if not aktif:
		return
	if lift_bergerak:
		fraksi_lift = minf(1,fraksi_lift+delta/4.0)
		lift.position.y = lerpf(asal_lift,tujuan_lift,smoothstep(0,1,fraksi_lift))
		if menumpang:
			w.pemain.velocity = Vector3.ZERO
			w.pemain.global_position = to_global(lift.position+Vector3.UP*.14)
		if fraksi_lift >= 1:
			lift_bergerak = false
			if menumpang:
				pernah_di_atas = tujuan_lift == LANTAI
				w.terkunci = false
				w.pemain.reset_physics_interpolation()
			if selesai_mesin and menumpang:
				aktif = false
				hud.hide()
				selesai.emit(true)
		return
	var lokal := to_local(w.pemain.global_position)
	var bawah_ruang := absf(lokal.x) < 10 and lokal.z > 1 and lokal.z < 12
	if pernah_di_atas and not sinematik and bawah_ruang and lokal.y < dasar_lift-3:
		kembalikan()
		pernah_di_atas = false
		lift.position.y = dasar_lift
		w.pemain.global_position = to_global(Vector3(LIFT_XZ.x,dasar_lift+.14,LIFT_XZ.y))
		w.pemain.velocity = Vector3.ZERO
		w.pemain.reset_physics_interpolation()

func _process(delta: float):
	if not is_instance_valid(w):
		return
	if selesai_mesin:
		for i in 3:
			gerigi[i].rotation.z += delta*(1.5 if i%2 == 0 else -1.8)
	var lokal: Vector3 = to_local(w.pemain.global_position)
	atap.visible = not (absf(lokal.x)<6 and lokal.y>LANTAI-1 and lokal.z>2 and lokal.z<11)
	hud.visible = aktif and w.ui.visible
	if aktif and lift_bergerak:
		pesan.text = "Lift bergerak menuju ruang mesin." if tujuan_lift == LANTAI else "Lift bergerak turun."
		indikator.hide()
		return
	if not aktif or w.terkunci or sinematik:
		return
	jeda_input = maxf(0,jeda_input-delta)
	waktu_pesan = maxf(0,waktu_pesan-delta)
	if bawa >= 0:
		gerigi[bawa].global_position = w.badan.to_global(Vector3(0,1.05,-.75))
	if not selesai_mesin and w.jenjang > 0 and lokal.y > LANTAI-1:
		sisa_waktu -= delta
		if sisa_waktu <= 0:
			kembalikan()
			batas_waktu()
			pesan.text = "Mesin berhenti — periksa lagi komponen dari rak."
			waktu_pesan = 2
			w.bunyi([220,165])
	indikator.visible = w.jenjang > 0 and lokal.y > LANTAI-1
	indikator.max_value = 240 if w.jenjang == 1 else 150
	indikator.value = sisa_waktu
	if waktu_pesan <= 0:
		pesan.text = ("E  " if not DisplayServer.is_touchscreen_available() else "")+teks_aksi()+"   %d/%d" % [terpasang.size()-(1 if w.jenjang==0 else 0),jumlah()-(1 if w.jenjang==0 else 0)]

func _unhandled_input(event: InputEvent):
	if aktif and not w.terkunci and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_Q:
		kembalikan()
		get_viewport().set_input_as_handled()

func nyalakan():
	if sinematik or selesai_mesin:
		return
	sinematik = true
	selesai_mesin = true
	w.terkunci = true
	d.jelajah.menara_menyala = true
	simpan()
	transisi = create_tween()
	transisi.tween_property(gagang,"rotation:x",.7,.4)
	transisi.tween_callback(sorot_menara)

func sorot_menara():
	kamera_awal = get_viewport().get_camera_3d()
	kamera_film = Camera3D.new()
	add_child(kamera_film)
	kamera_film.fov = 58
	var fokus: Vector3 = d.jelajah.baling[0].global_position
	kamera_film.look_at_from_position(fokus+Vector3(16,6,24),fokus)
	kamera_film.make_current()
	w.ui.hide()
	w.grafik.hide()
	w.bunyi([523,659,784])
	var gerak := create_tween()
	gerak.tween_method(func(f: float): kamera_film.look_at_from_position(fokus+Vector3(16,6,24).lerp(Vector3(10,3,20),f),fokus),0.0,1.0,2.6)
	gerak.tween_callback(akhiri_film)

func akhiri_film():
	if is_instance_valid(kamera_awal):
		kamera_awal.make_current()
	kamera_film.queue_free()
	w.ui.show()
	w.grafik.show()
	sinematik = false
	w.terkunci = false
	pesan.text = "Kembali ke lift untuk turun."
	waktu_pesan = 2.0

func _exit_tree():
	if is_instance_valid(w) and is_instance_valid(w.badan):
		w.badan.pegang = false
