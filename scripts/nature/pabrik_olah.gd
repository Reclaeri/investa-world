extends Node3D

signal selesai(ok: bool)

const ASET = preload("res://scripts/nature/aset_misi.gd")
const BAHAN = ["01_Plastic_Bottle.glb","04_Folded_Newspaper.glb","02_Aluminum_Can.glb","08_Banana_Peel.glb"]
const AWAL = ["Plastic","Paper","Metal","Compost"]
const NAMA = ["Botol plastik","Koran","Kaleng","Kulit pisang"]
const SKALA_BAHAN = [1.65, 1.50, 1.85, 1.40]
var w
var kamera := Camera3D.new()
var kamera_asal: Camera3D
var keranjang: Node3D
var bahan: Array[Node3D] = []
var lampiran := Node3D.new()
var lapis := CanvasLayer.new()
var petunjuk := Label.new()
var progres := 0
var dipilih := -1
var keadaan := 0
var sibuk := false
var tertutup := false
var posisi_pemain: Vector3
var rotasi_pemain: float
var rotasi_tutup: Array[float] = []
var rotasi_tuas: Array[float] = []
var posisi_hasil: Array[Vector3] = []
var skala_hasil: Array[Vector3] = []
var hasil_nampak: Array[bool] = []
var selesai_bahan: Array = []
var nama_bahan: Array[Label3D] = []
var kamera_tween: Tween
var barang_awal := true
var posisi_tunggu := Vector3(-37.0,0,-13.35)
var kamera_fpp := false
var model_awal := true
var lampu_keranjang := OmniLight3D.new()
var tombol_mesin: Array[Button] = []

func mulai(desa):
	w = desa
	progres = clampi(int(w.progres_bengkel.get(3,0)),0,4)
	selesai_bahan = w.progres_bengkel.get("3_bahan",range(progres)).duplicate()
	progres = selesai_bahan.size()
	posisi_pemain = w.pemain.position
	rotasi_pemain = w.badan.rotation.y
	kamera_asal = get_viewport().get_camera_3d()
	w.pemain.position = posisi_tunggu
	hadap(Vector3(-39,0,-17))
	w.pemain.velocity = Vector3.ZERO
	barang_awal = w.barang.visible
	model_awal = w.badan.model.visible
	w.barang.hide()
	add_child(kamera)
	kamera.global_transform = kamera_asal.global_transform
	kamera.make_current()
	add_child(lampiran)
	lampiran.reparent(w.badan)
	lampiran.position = Vector3(-.18,.75,-.6)
	keranjang = ASET.buat(self,"Investakidz_Waste_Collection/01_Collection_Basket.glb",Vector3(-38.3,.07,-14.0),2.45)
	add_child(lampu_keranjang)
	lampu_keranjang.global_position = keranjang.global_position + Vector3.UP * 1.25
	lampu_keranjang.omni_range = 2.4
	lampu_keranjang.light_energy = .6
	for i in 4:
		var sisi_x := -1.0 if i % 2 == 0 else 1.0
		var sisi_z := -1.0 if i < 2 else 1.0
		var lokasi := keranjang.position + Vector3(sisi_x * .30,.12,sisi_z * .21)
		alas_bahan(lokasi, ASET.WARNA_MESIN[i])
		var benda = ASET.buat(self,"Investakidz_Recycling_Assets/"+BAHAN[i],lokasi,SKALA_BAHAN[i])
		bahan.append(benda)
		benda.visible = i not in selesai_bahan
		var label := Label3D.new()
		add_child(label)
		label.text = NAMA[i]
		label.font_size = 30
		label.pixel_size = .0036
		label.position = keranjang.position + Vector3(sisi_x * .43,.16,sisi_z * .56)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.visible = benda.visible
		nama_bahan.append(label)
		var mesin: Node3D = w.dunia.mesin_pabrik[i]
		var tutup_mesin := mesin.find_child(AWAL[i]+"_Lid",true,false) as Node3D
		var tuas := mesin.find_child(AWAL[i]+"_Control_Lever",true,false) as Node3D
		var hasil := cari_hasil(i)
		rotasi_tutup.append(tutup_mesin.rotation.x)
		rotasi_tuas.append(tuas.rotation.x)
		posisi_hasil.append(hasil.position)
		skala_hasil.append(hasil.scale)
		hasil_nampak.append(hasil.visible)
		hasil.hide()
	add_child(lapis)
	lapis.layer = 25
	var bar := HBoxContainer.new()
	lapis.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 18
	bar.offset_right = -18
	bar.offset_top = 14
	petunjuk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	petunjuk.add_theme_constant_override("outline_size",7)
	bar.add_child(petunjuk)
	var keluar := Button.new()
	keluar.text = "Keluar"
	keluar.pressed.connect(akhiri.bind(false))
	bar.add_child(keluar)
	buat_tombol_mesin()
	instruksi()
	kamera_keranjang()
	if progres >= 4:
		call_deferred("akhiri",true)

func alas_bahan(lokasi: Vector3, warna: Color):
	var alas := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(.52,.035,.36)
	var bahan_alas := StandardMaterial3D.new()
	bahan_alas.albedo_color = warna.darkened(.55)
	bahan_alas.roughness = .82
	mesh.material = bahan_alas
	alas.mesh = mesh
	add_child(alas)
	alas.position = lokasi - Vector3.UP * .025

func cari_hasil(i: int) -> Node3D:
	for node in w.dunia.mesin_pabrik[i].find_children(AWAL[i]+"_Output_*","Node3D",true,false):
		if not node.name.ends_with("Tray"):
			return node
	return null

func hadap(titik: Vector3):
	var arah: Vector3 = titik - w.pemain.position
	w.badan.rotation.y = atan2(-arah.x,-arah.z)

func instruksi():
	var teks := ""
	match keadaan:
		0: teks = "1. Pilih satu benda di dalam keranjang. Klik nama atau bendanya."
		1: teks = "2. Kamu membawa %s. Klik tombol %s di atas mesin untuk memasukkannya." % [NAMA[dipilih],ASET.NAMA_MESIN[dipilih]]
		2: teks = "3. Bahan sudah masuk. Klik tuas di kiri tombol bulat untuk mengolah."
		3: teks = "4. Pengolahan selesai! Klik hasil yang muncul di baki mesin."
	petunjuk.text = "PABRIK DAUR ULANG   %d/4 selesai\n%s" % [progres,teks]

func gerakkan_kamera(transformasi: Transform3D, fov: float):
	if kamera_tween and kamera_tween.is_running():
		kamera_tween.kill()
	kamera_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	kamera_tween.tween_property(kamera,"global_transform",transformasi,.55)
	kamera_tween.parallel().tween_property(kamera,"fov",fov,.55)

func kamera_keranjang():
	var fokus := keranjang.global_position + Vector3.UP * .2
	var ukuran := get_viewport().get_visible_rect().size
	var tinggi := maxf(1.9, 2.15 * ukuran.y / maxf(1.0, ukuran.x))
	var atas := Transform3D(Basis.IDENTITY,fokus + Vector3(0,tinggi,.02)).looking_at(fokus,Vector3.FORWARD)
	w.badan.model.hide()
	lampu_keranjang.show()
	gerakkan_kamera(atas,48.0)

func kamera_mesin():
	w.badan.model.visible = model_awal
	lampu_keranjang.hide()
	var fokus := Vector3(-37.8,1.0,-16.15)
	gerakkan_kamera(Transform3D(Basis.IDENTITY,Vector3(-37.8,6.1,-8.0)).looking_at(fokus),60.0)

func mulai_fpp():
	if kamera_tween and kamera_tween.is_running():
		kamera_tween.kill()
	kamera_fpp = true
	w.badan.model.hide()
	kamera.fov = 73.0
	perbarui_fpp()

func hentikan_fpp():
	kamera_fpp = false
	w.badan.model.visible = model_awal

func _process(_delta):
	if kamera_fpp:
		perbarui_fpp()
	if not tombol_mesin.is_empty():
		perbarui_tombol_mesin()

func buat_tombol_mesin():
	for i in ASET.NAMA_MESIN.size():
		var tombol := Button.new()
		var warna: Color = ASET.WARNA_MESIN[i]
		tombol.text = ASET.NAMA_MESIN[i]
		tombol.custom_minimum_size = Vector2(94, 42)
		tombol.add_theme_color_override("font_color", Color.WHITE)
		tombol.add_theme_color_override("font_hover_color", Color.WHITE)
		var gaya := StyleBoxFlat.new()
		gaya.bg_color = warna.darkened(.72)
		gaya.border_color = warna
		gaya.set_border_width_all(2)
		gaya.set_corner_radius_all(10)
		gaya.set_content_margin_all(8)
		tombol.add_theme_stylebox_override("normal", gaya)
		var sorot := gaya.duplicate() as StyleBoxFlat
		sorot.bg_color = warna.darkened(.54)
		tombol.add_theme_stylebox_override("hover", sorot)
		tombol.add_theme_stylebox_override("pressed", sorot)
		tombol.pressed.connect(pilih_mesin.bind(i))
		tombol.hide()
		lapis.add_child(tombol)
		tombol_mesin.append(tombol)

func perbarui_tombol_mesin():
	var sedang_memilih := keadaan == 1 and not sibuk and not tertutup
	var kamera_siap := not kamera_tween or not kamera_tween.is_running()
	for i in tombol_mesin.size():
		var label_mesin: Label3D = w.dunia.label_mesin_pabrik[i]
		var tombol := tombol_mesin[i]
		var tampil := sedang_memilih and kamera_siap and not kamera.is_position_behind(label_mesin.global_position)
		tombol.visible = tampil
		label_mesin.visible = not tampil
		if tampil:
			tombol.position = kamera.unproject_position(label_mesin.global_position) - tombol.size * 0.5

func pilih_mesin(i: int):
	if tertutup or sibuk or keadaan != 1 or not tombol_mesin[i].visible:
		return
	if i != dipilih:
		petunjuk.text = "%s belum cocok untuk %s. Klik tombol %s." % [ASET.NAMA_MESIN[i], NAMA[dipilih], ASET.NAMA_MESIN[dipilih]]
		return
	masukkan()

func perbarui_fpp():
	var mesin: Node3D = w.dunia.mesin_pabrik[dipilih]
	var mata: Vector3 = w.pemain.global_position + Vector3.UP * 1.52
	var fokus := mesin.global_position + Vector3(0,.93,.20)
	kamera.look_at_from_position(mata,fokus)

func dekat_layar(node: Node3D, p: Vector2, radius: float) -> bool:
	return is_instance_valid(node) and not kamera.is_position_behind(node.global_position) and kamera.unproject_position(node.global_position).distance_to(p) < radius

func _unhandled_input(e):
	if tertutup or sibuk:return
	if e.is_action_pressed("ui_cancel"):
		akhiri(false)
		return
	if kamera_tween and kamera_tween.is_running():return
	if not (e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)) or not e.pressed:return
	var p: Vector2 = e.position
	match keadaan:
		0:
			var terdekat := -1
			var jarak := INF
			for i in 4:
				if i in selesai_bahan:continue
				var jarak_benda := kamera.unproject_position(bahan[i].global_position).distance_to(p)
				var jarak_nama := kamera.unproject_position(nama_bahan[i].global_position).distance_to(p)
				var jarak_pilih := minf(jarak_benda,jarak_nama)
				if jarak_pilih < jarak and (dekat_layar(bahan[i],p,52) or dekat_layar(nama_bahan[i],p,38)):
					terdekat = i
					jarak = jarak_pilih
			if terdekat >= 0:ambil(terdekat)
		2:
			var tuas := w.dunia.mesin_pabrik[dipilih].find_child(AWAL[dipilih]+"_Control_Lever",true,false) as Node3D
			if dekat_layar(tuas,p,65):olah()
		3:
			if dekat_layar(cari_hasil(dipilih),p,80):ambil_hasil()
	get_viewport().set_input_as_handled()

func ambil(i: int):
	sibuk = true
	dipilih = i
	for label in nama_bahan:label.hide()
	w.badan.bungkuk = .65
	await get_tree().create_timer(.22).timeout
	if tertutup:return
	bahan[i].reparent(lampiran)
	bahan[i].position = Vector3.ZERO
	w.badan.bungkuk = 0.0
	w.badan.pegang = true
	keadaan = 1
	kamera_mesin()
	sibuk = false
	instruksi()

func masukkan():
	sibuk = true
	perbarui_tombol_mesin()
	var mesin: Node3D = w.dunia.mesin_pabrik[dipilih]
	mulai_fpp()
	var tutup_mesin := mesin.find_child(AWAL[dipilih]+"_Lid",true,false) as Node3D
	var tempat_kerja := Vector3(mesin.global_position.x,w.pemain.position.y,-15.15)
	hadap(tempat_kerja)
	w.badan.pegang = true
	petunjuk.text = "Karakter membawa %s ke mesin %s." % [NAMA[dipilih],ASET.NAMA_MESIN[dipilih]]
	var berjalan := create_tween().set_trans(Tween.TRANS_SINE)
	berjalan.tween_property(w.pemain,"position",tempat_kerja,.85)
	await berjalan.finished
	if tertutup:return
	hadap(mesin.global_position)
	w.badan.bungkuk = .35
	bahan[dipilih].reparent(self)
	var tw := create_tween()
	tw.tween_property(tutup_mesin,"rotation:x",rotasi_tutup[dipilih]-1.0,.22)
	tw.tween_property(bahan[dipilih],"global_position",mesin.global_position+Vector3(0,1.4,0),.38)
	tw.tween_property(bahan[dipilih],"global_position:y",mesin.global_position.y+.55,.22)
	tw.tween_callback(bahan[dipilih].hide)
	tw.tween_property(tutup_mesin,"rotation:x",rotasi_tutup[dipilih],.22)
	await tw.finished
	if tertutup:return
	w.badan.pegang = false
	w.badan.bungkuk = 0.0
	keadaan = 2
	sibuk = false
	instruksi()

func olah():
	sibuk = true
	var tuas := w.dunia.mesin_pabrik[dipilih].find_child(AWAL[dipilih]+"_Control_Lever",true,false) as Node3D
	var hasil := cari_hasil(dipilih)
	var tw := create_tween()
	tw.tween_property(tuas,"rotation:x",rotasi_tuas[dipilih]-.7,.25)
	tw.tween_interval(.6)
	tw.tween_property(tuas,"rotation:x",rotasi_tuas[dipilih],.25)
	hasil.scale *= .25
	hasil.show()
	tw.tween_property(hasil,"scale",hasil.scale*4.0,.35)
	w.bunyi([196,220,330])
	await tw.finished
	if tertutup:return
	keadaan = 3
	sibuk = false
	instruksi()

func ambil_hasil():
	sibuk = true
	var hasil := cari_hasil(dipilih)
	var tw := create_tween()
	tw.tween_property(w.badan,"bungkuk",.7,.2)
	tw.tween_property(hasil,"global_position",keranjang.global_position+Vector3.UP*.7,.35)
	tw.tween_property(w.badan,"bungkuk",0.0,.2)
	await tw.finished
	if tertutup:return
	hasil.hide()
	hasil.position = posisi_hasil[dipilih]
	selesai_bahan.append(dipilih)
	progres = selesai_bahan.size()
	w.progres_bengkel[3] = progres
	w.progres_bengkel["3_bahan"] = selesai_bahan.duplicate()
	w.simpan()
	if progres >= 4:
		akhiri(true)
	else:
		keadaan = 0
		hentikan_fpp()
		dipilih = -1
		petunjuk.text = "Kembali ke keranjang untuk memilih sampah berikutnya."
		hadap(posisi_tunggu)
		var kembali := create_tween().set_trans(Tween.TRANS_SINE)
		kembali.tween_property(w.pemain,"position",posisi_tunggu,.7)
		await kembali.finished
		if tertutup:return
		sibuk = false
		for i in 4:nama_bahan[i].visible = i not in selesai_bahan
		kamera_keranjang()
		instruksi()

func akhiri(ok: bool):
	if tertutup:return
	tertutup = true
	perbarui_tombol_mesin()
	hentikan_fpp()
	for i in 4:
		var mesin: Node3D = w.dunia.mesin_pabrik[i]
		mesin.find_child(AWAL[i]+"_Lid",true,false).rotation.x = rotasi_tutup[i]
		mesin.find_child(AWAL[i]+"_Control_Lever",true,false).rotation.x = rotasi_tuas[i]
		var hasil := cari_hasil(i)
		hasil.position = posisi_hasil[i]
		hasil.scale = skala_hasil[i]
		hasil.visible = hasil_nampak[i]
	w.badan.pegang = false
	w.badan.bungkuk = 0.0
	w.barang.visible = barang_awal
	w.pemain.position = posisi_pemain
	w.pemain.reset_physics_interpolation()
	w.badan.rotation.y = rotasi_pemain
	if is_instance_valid(kamera_asal):kamera_asal.make_current()
	lampiran.queue_free()
	selesai.emit(ok)
