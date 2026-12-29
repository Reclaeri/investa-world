extends Control
# Bengkel misi memakai model yang sama dengan fasilitas di pulau.
signal selesai(ok: bool)
const ASET=preload("res://scripts/nature/aset_misi.gd")
const BAHAN=["01_Plastic_Bottle.glb","04_Folded_Newspaper.glb","02_Aluminum_Can.glb","08_Banana_Peel.glb"]
const NAMA_BAHAN = ["Botol plastik", "Koran", "Kaleng aluminium", "Kulit pisang"]
const URUTAN_MESIN = [3, 1, 0, 2]
const AWALAN_MESIN = ["Plastic", "Paper", "Metal", "Compost"]
const HASIL_MESIN = ["Papan plastik", "Lembaran kertas", "Pengikat logam", "Kompos"]
const SUDUT_TUTUP := 1.35
const BAGIAN_BANGKU = ["Bench_Leg_Left", "Bench_Leg_Right", "Bench_Seat", "Bench_Backrest"]
const BAGIAN_GENERATOR = ["Generator_Central_Axle", "Generator_Small_Gear", "Generator_Core", "Generator_Removable_Protective_Cover"]
var w
var tahap:int
var progres:int
var dunia:Node3D
var viewport:SubViewport
var kamera:Camera3D
var benda:Node3D
var tujuan:Node3D
var papan:Label
var pesan:Label
var pegang:=false
var selesai_main:=false
var proses:=false
var tujuan_pos:=Vector3(2.2,1.05,-1.25)
var awal:=Vector3(-2.3,1.05,1.2)
var tombol_mesin: Array[Button] = []
var pusat_mesin: Array[Vector3] = []
var model_mesin: Array[Node3D] = []
var langkah_mesin := 0
var aksi_mesin: Button
var putar_bagian: Button
var sudut_putar := 0
var bagian_terpasang: Node3D
var target_rakit := Vector3.ZERO

func mulai(pemain):
	w=pemain
	tahap=w.tahap
	progres=clampi(int(w.progres_bengkel.get(tahap,0)),0,4)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var container=SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch=true
	container.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(container)
	viewport=SubViewport.new()
	viewport.size=Vector2i(1000,620)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	dunia=Node3D.new()
	viewport.add_child(dunia)
	ASET.pencahayaan_pratinjau(dunia)
	kamera=Camera3D.new()
	kamera.position=Vector3(0,8,10)
	dunia.add_child(kamera)
	kamera.look_at(Vector3(0,0,0))
	kamera.projection=Camera3D.PROJECTION_ORTHOGONAL
	kamera.size=9.0
	kamera.current=true
	var lantai=MeshInstance3D.new()
	lantai.mesh=BoxMesh.new()
	lantai.mesh.size=Vector3(12,.2,7)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("476977")
	lantai.material_override=mat
	lantai.position.y=-.2
	dunia.add_child(lantai)
	if tahap == 3:
		awal = Vector3(0, 1.05, 1.75)
		kamera.keep_aspect = Camera3D.KEEP_WIDTH
		kamera.size = 12.6
		bangun_deret_mesin()
	buat_ui()
	if progres>=4:call_deferred("tutup",true)
	else:buat_tahap()

func buat_ui():
	var layout=VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left=20
	layout.offset_right=-20
	layout.offset_top=15
	layout.offset_bottom=-15
	layout.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(layout)
	var bar=HBoxContainer.new()
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout.add_child(bar)
	papan=Label.new()
	papan.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	papan.add_theme_font_size_override("font_size",22)
	var latar_judul=StyleBoxFlat.new()
	latar_judul.bg_color=Color("143846ec")
	latar_judul.set_corner_radius_all(12)
	latar_judul.set_content_margin_all(10)
	papan.add_theme_stylebox_override("normal",latar_judul)
	bar.add_child(papan)
	var keluar=Button.new()
	keluar.text="Keluar"
	keluar.pressed.connect(tutup.bind(false))
	bar.add_child(keluar)
	var spasi=Control.new()
	spasi.size_flags_vertical=Control.SIZE_EXPAND_FILL
	spasi.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layout.add_child(spasi)
	pesan=Label.new()
	pesan.add_theme_font_size_override("font_size",20)
	var latar_pesan=StyleBoxFlat.new()
	latar_pesan.bg_color=Color("143846ec")
	latar_pesan.set_corner_radius_all(12)
	latar_pesan.set_content_margin_all(12)
	pesan.add_theme_stylebox_override("normal",latar_pesan)
	pesan.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(pesan)
	if tahap == 3:
		aksi_mesin = Button.new()
		aksi_mesin.hide()
		aksi_mesin.custom_minimum_size.y = 42
		aksi_mesin.pressed.connect(kerjakan_mesin)
		layout.add_child(aksi_mesin)
		var pilihan := GridContainer.new()
		pilihan.columns = 4
		layout.add_child(pilihan)
		pilihan.add_theme_constant_override("h_separation", 8)
		tombol_mesin.resize(URUTAN_MESIN.size())
		for i in URUTAN_MESIN:
			var tombol := Button.new()
			tombol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tombol.custom_minimum_size.y = 46
			tombol.add_theme_color_override("font_color", ASET.WARNA_MESIN[i])
			var gaya := latar_judul.duplicate() as StyleBoxFlat
			gaya.border_color = ASET.WARNA_MESIN[i]
			gaya.set_border_width_all(1)
			tombol.add_theme_stylebox_override("normal", gaya)
			tombol.pressed.connect(pilih_mesin.bind(i))
			pilihan.add_child(tombol)
			tombol_mesin[i] = tombol
		resized.connect(func(): pilihan.columns = 2 if size.x < 560 else 4)
		pilihan.columns = 2 if size.x < 560 else 4
	else:
		putar_bagian = Button.new()
		putar_bagian.text = "Putar komponen (R)"
		putar_bagian.pressed.connect(putar_komponen)
		layout.add_child(putar_bagian)

func bangun_deret_mesin():
	pusat_mesin.resize(URUTAN_MESIN.size())
	model_mesin.resize(URUTAN_MESIN.size())
	for slot in URUTAN_MESIN.size():
		var i: int = URUTAN_MESIN[slot]
		var titik := Vector3((slot - 1.5) * 2.55, 0.0, -1.25)
		pusat_mesin[i] = titik + Vector3.UP * 1.05
		var alas := MeshInstance3D.new()
		var geometri := BoxMesh.new()
		geometri.size = Vector3(2.25, 0.18, 2.05)
		var bahan := StandardMaterial3D.new()
		bahan.albedo_color = ASET.WARNA_MESIN[i].darkened(0.3)
		geometri.material = bahan
		alas.mesh = geometri
		dunia.add_child(alas)
		alas.position = titik
		model_mesin[i] = ASET.buat(dunia, "Investakidz_Recycling_Machines/" + ASET.MESIN_DAUR_ULANG[i],
			titik + Vector3.UP * 0.09, 1.55)
		bagian_mesin(i, "_Lid").rotation.x += SUDUT_TUTUP
		bagian_mesin(i, "_Output_").hide()
	var baki := MeshInstance3D.new()
	var bentuk := BoxMesh.new()
	bentuk.size = Vector3(2.0,.16,1.24)
	var bahan_baki := StandardMaterial3D.new()
	bahan_baki.albedo_color = Color("577b89")
	bentuk.material = bahan_baki
	baki.mesh = bentuk
	dunia.add_child(baki)
	baki.position = Vector3(awal.x,.87,awal.z)

func bagian_mesin(i: int, bagian: String) -> Node3D:
	var pola: String = AWALAN_MESIN[i] + bagian
	if bagian == "_Output_":
		return cari_hasil(model_mesin[i], pola)
	return model_mesin[i].find_child(pola, true, false) as Node3D

func cari_hasil(model: Node3D, awalan: String) -> Node3D:
	for node in model.find_children(awalan + "*", "Node3D", true, false):
		if node.name != awalan + "Tray":
			return node
	return null

func pilih_mesin(i: int):
	if proses or selesai_main or not is_instance_valid(benda) or langkah_mesin != 0:
		return
	pegang = false
	if i != progres:
		benda.position = awal
		pesan.text = "%s tidak cocok dengan mesin %s. Coba mesin lain." % [NAMA_BAHAN[progres], ASET.NAMA_MESIN[i]]
		return
	tujuan_pos = pusat_mesin[i]
	aksi_mesin.show()
	langkah_mesin = 1
	aksi_mesin.text = "Buka tutup"
	pesan.text = "Mesin %s siap menerima bahan." % ASET.NAMA_MESIN[i]

func kerjakan_mesin():
	if proses or selesai_main:
		return
	var tutup_mesin := bagian_mesin(progres, "_Lid")
	match langkah_mesin:
		1:
			create_tween().tween_property(tutup_mesin, "rotation:x", -SUDUT_TUTUP, 0.28).as_relative()
			langkah_mesin = 2
			aksi_mesin.text = "Masukkan bahan"
			pesan.text = "Masukkan %s melalui bukaan mesin." % NAMA_BAHAN[progres]
		2:
			proses = true
			var jatuh := create_tween()
			jatuh.tween_property(benda, "position", tujuan_pos + Vector3.UP * 0.75, 0.35)
			jatuh.tween_property(benda, "position:y", tujuan_pos.y - 0.25, 0.22)
			await jatuh.finished
			if selesai_main:
				return
			benda.hide()
			proses = false
			langkah_mesin = 3
			aksi_mesin.text = "Tutup mesin"
		3:
			create_tween().tween_property(tutup_mesin, "rotation:x", SUDUT_TUTUP, 0.28).as_relative()
			langkah_mesin = 4
			aksi_mesin.text = "Tarik tuas pengolahan"
		4:
			proses = true
			var tuas := bagian_mesin(progres, "_Control_Lever")
			var isi := bagian_mesin(progres, "_Progress_Fill")
			var ukuran_penuh := isi.scale
			isi.scale.x *= 0.05
			var olah := create_tween()
			olah.tween_property(tuas, "rotation:x", -0.6, 0.22).as_relative()
			olah.tween_property(isi, "scale", ukuran_penuh, 0.8)
			olah.tween_property(tuas, "rotation:x", 0.6, 0.22).as_relative()
			pesan.text = "Mesin sedang mengolah bahan."
			w.bunyi([196, 220, 330])
			await olah.finished
			if selesai_main:
				return
			bagian_mesin(progres, "_Output_").show()
			langkah_mesin = 5
			aksi_mesin.text = "Ambil " + HASIL_MESIN[progres].to_lower()
			pesan.text = "%s siap di baki keluaran." % HASIL_MESIN[progres]
			proses = false
		5:
			var keluaran := bagian_mesin(progres, "_Output_")
			proses = true
			var ambil_hasil := create_tween()
			ambil_hasil.tween_property(keluaran, "global_position", awal, 0.35)
			await ambil_hasil.finished
			if not selesai_main:
				majukan()

func buat_tahap():
	if is_instance_valid(tujuan):tujuan.queue_free()
	if is_instance_valid(benda):benda.queue_free()
	var path_tujuan=""
	var path_benda=""
	var skala_tujuan=1.65
	var skala_benda=2.3
	var nama=""
	match tahap:
		3:
			langkah_mesin = 0
			aksi_mesin.hide()
			path_benda="Investakidz_Recycling_Assets/"+BAHAN[progres]
			nama=NAMA_BAHAN[progres]
			for i in tombol_mesin.size():
				tombol_mesin[i].text = ASET.NAMA_MESIN[i] + (" ✓" if i < progres else "")
		5:
			path_tujuan="Investakidz_Recycling_Workshop/08_Modular_Park_Bench.glb"
			nama=["Kaki kiri", "Kaki kanan", "Dudukan", "Sandaran"][progres]
		18:
			path_tujuan="Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Generator/01_Virtual_Generator_Assembly.glb"
			nama=["Poros virtual", "Roda gigi", "Modul daya", "Penutup"][progres]
			skala_tujuan=3.0
			skala_benda=4.0
	if not path_tujuan.is_empty():
		tujuan=ASET.buat(dunia,path_tujuan,Vector3(2.2,0,-1.25),skala_tujuan)
	if tahap == 3:
		benda=ASET.buat(dunia,path_benda,awal,skala_benda)
	else:
		siapkan_rakitan(BAGIAN_BANGKU if tahap == 5 else BAGIAN_GENERATOR)
	papan.text=["","","","MESIN DAUR ULANG","","BENGKEL TAMAN"][tahap] if tahap in [3,5] else "PERAKITAN GENERATOR"
	papan.text+="   %d / 4" % progres
	pesan.text="Seret %s ke %s." % [nama,"mesin yang sesuai" if tahap==3 else ("meja kerja" if tahap==5 else "generator")]
	if tahap == 3:
		pesan.text = "%s • Pilih mesinnya atau seret bahan ke mesin." % nama
	else:
		pesan.text = "%s • Putar bila perlu, lalu seret ke bayangan sambungan." % nama

func siapkan_rakitan(daftar: Array):
	for i in range(progres + 1, daftar.size()):
		var bagian := tujuan.find_child(daftar[i], true, false) as Node3D
		bagian.hide()
	bagian_terpasang = tujuan.find_child(daftar[progres], true, false) as MeshInstance3D
	target_rakit = bagian_terpasang.global_position
	benda = bagian_terpasang.duplicate() as Node3D
	dunia.add_child(benda)
	benda.global_basis = bagian_terpasang.global_basis
	benda.position = awal
	var tekstur := StandardMaterial3D.new()
	tekstur.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tekstur.albedo_color = Color(0.33, 0.82, 0.83, 0.38)
	(bagian_terpasang as MeshInstance3D).material_override = tekstur
	sudut_putar = 0
	if w.jenjang > 0:
		for i in 1 + (progres % (w.jenjang + 1)):
			putar_komponen()

func putar_komponen():
	if proses or not is_instance_valid(benda):
		return
	sudut_putar = (sudut_putar + 1) % 4
	benda.rotate_y(PI / 2.0)

func posisi_3d(p:Vector2, tinggi: float = 1.05)->Vector3:
	if size.x<=0 or size.y<=0:return Vector3.ZERO
	var screen=Vector2(p.x/size.x*viewport.size.x,p.y/size.y*viewport.size.y)
	var titik=Plane(Vector3.UP,tinggi).intersects_ray(kamera.project_ray_origin(screen),kamera.project_ray_normal(screen))
	return titik if titik!=null else Vector3.ZERO

func _input(e):
	if selesai_main or proses:return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		tutup(false)
		return
	if tahap != 3 and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_R:
		putar_komponen()
		get_viewport().set_input_as_handled()
		return
	if (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT) or e is InputEventScreenTouch:
		var tinggi_bidik := target_rakit.y if tahap != 3 and not e.pressed and pegang else 1.05
		var p=posisi_3d(get_global_transform_with_canvas().affine_inverse() * e.position, tinggi_bidik)
		if e.pressed:
			if is_instance_valid(benda) and p.distance_to(benda.position)<1.0:
				pegang=true
				get_viewport().set_input_as_handled()
			elif tahap == 3:
				for i in pusat_mesin.size():
					if p.distance_to(pusat_mesin[i]) < 0.95:
						pilih_mesin(i)
						get_viewport().set_input_as_handled()
						break
		elif pegang:
			pegang=false
			if tahap == 3:
				var pilihan := -1
				for i in pusat_mesin.size():
					if p.distance_to(pusat_mesin[i]) < 1.2:
						pilihan = i
						break
				if pilihan == progres and langkah_mesin == 2:kerjakan_mesin()
				elif pilihan >= 0 and langkah_mesin == 0:pilih_mesin(pilihan)
				else:benda.position = awal
			elif Vector2(p.x,p.z).distance_to(Vector2(target_rakit.x,target_rakit.z)) < (0.85 - w.jenjang * 0.15) and sudut_putar == 0:
				pasang()
			else:
				benda.position=awal
				pesan.text="Cocokkan arah komponen dan letakkan tepat pada bayangannya."
			get_viewport().set_input_as_handled()
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and pegang:
		benda.position=posisi_3d(get_global_transform_with_canvas().affine_inverse() * e.position)
		get_viewport().set_input_as_handled()

func pasang():
	proses=true
	pesan.text="Memasang komponen..."
	w.bunyi([550,720])
	var tw=create_tween()
	tw.tween_property(benda,"global_position",target_rakit,.28)
	await tw.finished
	if selesai_main:return
	majukan()

func majukan():
	progres += 1
	w.progres_bengkel[tahap]=progres
	w.simpan()
	proses=false
	if progres>=4:
		tutup(true)
	else:buat_tahap()

func tutup(ok:bool):
	if selesai_main:return
	selesai_main=true
	selesai.emit(ok)
