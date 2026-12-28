extends Control

signal selesai
const ASET = preload("res://scripts/nature/aset_misi.gd")
const DATA = preload("res://scripts/nature/stasiun_data.gd")
const EVIDENCE = "Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/"
const FOTO = ["01_Community_Garden_Photo.png", "02_Old_Harbor_Photo.png",
	"03_Community_Notice_Board.png", "04_Official_Environmental_Festival_Poster.png",
	"05_Simulated_Message_Card.png", "06_Official_Information_Card.png"]
const BUKTI = ["Taman Warga disiapkan untuk Festival Hijau.", "Foto dermaga berasal dari arsip 2023.",
	"Cocokkan papan pengumuman dengan arsip panitia.",
	"Festival Hijau · 12 Mei 2026 · Taman Warga · Panitia.",
	"Pesan anonim menyebut dermaga dan 9 Mei tanpa sumber resmi.",
	"Panitia mengonfirmasi Festival Hijau pada 12 Mei di Taman Warga."]
const APLIKASI = [3, 5, 4, 1, 3, 0, 0, 4, 5, 4]
const GERAKAN = ["alat", "pasang"]
const SOKET = "Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Connectors/"
var arah_soket := 1
var soket: Node3D
var peta
var daftar: Array = []
var item: Array = []
var indeks := 0
var langkah := 0
var sedang_gerak := false
var selesai_item := false
var posisi_awal := Vector3.ZERO
var target_gerak := Vector3.ZERO
var objek: Node3D
var pasangan: Node3D
var mini_dunia: Node3D
var meja_visual: SubViewportContainer
var kamera: Camera3D
var foto: TextureRect
var aksi: HFlowContainer
var petunjuk: Label
var judul: Label
var pilihan: OptionButton
var kategori: OptionButton
var animasi: Tween

func mulai(map, kelompok: String):
	peta = map
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var latar = ColorRect.new()
	latar.color = Color("132e3a")
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(latar)
	var layout = VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 16
	layout.offset_top = 12
	layout.offset_right = -16
	layout.offset_bottom = -12
	layout.add_theme_constant_override("separation", 8)
	add_child(layout)
	var navigasi = HFlowContainer.new()
	layout.add_child(navigasi)
	kategori = OptionButton.new()
	navigasi.add_child(kategori)
	for nama in DATA.KELOMPOK:
		kategori.add_item(nama)
	kategori.select(DATA.KELOMPOK.keys().find(kelompok))
	kategori.item_selected.connect(func(i): ganti_kelompok(kategori.get_item_text(i)))
	pilihan = OptionButton.new()
	navigasi.add_child(pilihan)
	pilihan.item_selected.connect(buka)
	tombol(navigasi, "Kembali ke pulau", func(): selesai.emit())
	judul = Label.new()
	judul.add_theme_font_size_override("font_size", 21)
	layout.add_child(judul)
	var area = Control.new()
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area.custom_minimum_size.y = 170
	layout.add_child(area)
	meja_visual = SubViewportContainer.new()
	meja_visual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	meja_visual.stretch = true
	meja_visual.stretch_shrink = 1
	meja_visual.gui_input.connect(gerak_objek)
	area.add_child(meja_visual)
	var viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.gui_disable_input = true
	meja_visual.add_child(viewport)
	mini_dunia = Node3D.new()
	viewport.add_child(mini_dunia)
	var lingkungan = WorldEnvironment.new()
	lingkungan.environment = Environment.new()
	lingkungan.environment.background_mode = Environment.BG_COLOR
	lingkungan.environment.background_color = Color("bed9d0")
	lingkungan.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lingkungan.environment.ambient_light_color = Color("fff4dc")
	lingkungan.environment.ambient_light_energy = .85
	mini_dunia.add_child(lingkungan)
	kamera = Camera3D.new()
	kamera.position = Vector3(3.0, 3.1, 7.5)
	mini_dunia.add_child(kamera)
	kamera.look_at(Vector3(0, .7, 0))
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.size = 6.8
	kamera.make_current()
	var lantai = MeshInstance3D.new()
	var permukaan = PlaneMesh.new()
	permukaan.size = Vector2(14, 14)
	lantai.mesh = permukaan
	lantai.position.y = -.04
	var bahan_lantai = StandardMaterial3D.new()
	bahan_lantai.albedo_color = Color("a8cbbf")
	lantai.material_override = bahan_lantai
	mini_dunia.add_child(lantai)
	var lampu = DirectionalLight3D.new()
	lampu.rotation_degrees = Vector3(-58, -20, 0)
	mini_dunia.add_child(lampu)
	foto = TextureRect.new()
	foto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foto.hide()
	area.add_child(foto)
	petunjuk = Label.new()
	petunjuk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(petunjuk)
	aksi = HFlowContainer.new()
	layout.add_child(aksi)
	ganti_kelompok(kelompok)

func tombol(induk: Control, teks: String, fungsi: Callable):
	var b = Button.new()
	b.text = teks
	b.custom_minimum_size.y = 38
	for mode in ["normal", "hover", "pressed"]:
		var gaya = StyleBoxFlat.new()
		gaya.bg_color = Color("1e5860") if mode == "normal" else Color("2b7777")
		gaya.set_corner_radius_all(8)
		gaya.content_margin_left = 11
		gaya.content_margin_right = 11
		b.add_theme_stylebox_override(mode, gaya)
	b.pressed.connect(fungsi)
	induk.add_child(b)

func ganti_kelompok(nama: String):
	daftar = DATA.KELOMPOK[nama]
	pilihan.clear()
	for data in daftar:
		pilihan.add_item(data[1])
	pilihan.select(0)
	buka(0)

func buka(i: int):
	if animasi and animasi.is_running():
		animasi.kill()
	for node in [objek, pasangan, soket]:
		if is_instance_valid(node):
			node.hide()
			node.queue_free()
	objek = null
	pasangan = null
	soket = null
	indeks = i
	pilihan.select(i)
	item = daftar[i]
	langkah = 0
	sedang_gerak = false
	selesai_item = false
	judul.text = item[1]
	foto.hide()
	meja_visual.show()
	if item[0].ends_with(".png"):
		tampilkan_gambar(item[0])
	else:
		posisi_awal = Vector3(-1.35, 0, 0) if item[2] in ["pasang", "alat", "pilah"] else Vector3.ZERO
		objek = model(item[0], posisi_awal, 1.55)
		if item[2] == "sambung":
			arah_soket = (i % 3) + 1
			pasang_soket()
		elif item[2] == "daya":
			pasangan = model(SOKET + "07_Energy_Source_Socket.glb", Vector3(-1.45, 0, 0), .52)
			soket = model(SOKET + "08_Energy_Destination_Socket.glb", Vector3(1.45, 0, 0), .52)
		if item[2] in ["alat", "pasang"]:
			var path_tujuan = target_model()
			pasangan = model(path_tujuan, Vector3(1.35, 0, 0), 1.35)
			target_gerak = Vector3(1.35, .56, 0)
	kamera.size = 6.8 if pasangan or item[2] == "pilah" else 4.8
	petunjuk.text = "Pilih wadah yang sesuai dengan bahan benda ini." if item[2] == "pilah" else item[3] + "."
	perbarui_tombol()

func model(path: String, posisi: Vector3, ukuran: float) -> Node3D:
	var alas = Node3D.new()
	mini_dunia.add_child(alas)
	var glb = ASET.buat(alas, path, Vector3.ZERO)
	assert(glb != null, path)
	var batas = aabb_model(glb, Transform3D.IDENTITY)
	var dimensi = maxf(batas.size.x, maxf(batas.size.y, batas.size.z))
	var faktor = ukuran / maxf(dimensi, .001)
	glb.scale *= faktor
	var tengah = batas.get_center()
	if path.begins_with(SOKET):
		tengah = Vector3.ZERO
	glb.position = -Vector3(tengah.x, batas.position.y, tengah.z) * faktor
	alas.position = posisi
	return alas

func aabb_model(node: Node3D, induk: Transform3D) -> AABB:
	var transformasi = induk * node.transform
	var batas = AABB()
	if node is MeshInstance3D and node.mesh:
		batas = transformasi * node.get_aabb()
	for anak in node.get_children():
		if anak is Node3D:
			var isi = aabb_model(anak, transformasi)
			if isi.size.length_squared() > 0.0:
				batas = isi if batas.size.length_squared() == 0.0 else batas.merge(isi)
	return batas

func target_model() -> String:
	var file: String = item[0]
	if file.contains("Cleaning_Tools"):
		return "Investakidz_Recycling_Assets/07_Dry_Leaves.glb" if file.contains("Broom") or file.contains("Dustpan") else "Investakidz_Recycling_Assets/01_Plastic_Bottle.glb"
	if file.contains("Collection_Basket"):
		return "Investakidz_Recycling_Assets/01_Plastic_Bottle.glb"
	if file.contains("Gardening"):
		return "Investakidz_Gardening_Kit/04_Garden_Pot.glb" if not file.contains("Garden_Pot") else "Investakidz_Gardening_Kit/06_Sunflower_Sprout.glb"
	if file.contains("Technician") or file.contains("Replacement"):
		return "Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Generator/01_Virtual_Generator_Assembly.glb"
	if file.contains("Computer_Workstation"):
		return "Investakidz_Detective_Kit/05_Document_Folder.glb"
	return "Investakidz_Recycling_Workshop/01_Workbench.glb" if not file.contains("01_Workbench") else "Investakidz_Recycling_Workshop/03_Recycled_Plastic_Planks.glb"

func tampilkan_gambar(path: String):
	foto.texture = load(ASET.ROOT + path)
	foto.show()
	meja_visual.hide()

func perbarui_tombol():
	for anak in aksi.get_children():
		aksi.remove_child(anak)
		anak.queue_free()
	if selesai_item:
		tombol(aksi, "Ulangi", buka.bind(indeks))
		tombol(aksi, "Berikutnya", func():
			var berikut = (indeks + 1) % daftar.size()
			pilihan.select(berikut)
			buka(berikut))
		return
	match item[2]:
		"pilah", "wadah":
			for tujuan in ["Organik", "Plastik", "Kertas", "Logam"]:
				tombol(aksi, tujuan, pilah.bind(tujuan))
		"sambung":
			tombol(aksi, "Putar 90°", putar_konektor)
			tombol(aksi, "Uji sambungan", uji_konektor)
		"baterai":
			tombol(aksi, "Isi 1 segmen", operasikan)
		"panel":
			for i in range(1, 5):
				tombol(aksi, ["Daur ulang", "Lab", "Rumah", "Taman"][i - 1], sakelar.bind(i))
		"mesin":
			tombol(aksi, ["Tutup mesin", "Mulai olah", "Ambil hasil"][mini(langkah, 2)], operasikan)
		"gambar":
			tombol(aksi, "Bandingkan arsip", bandingkan)
			tombol(aksi, item[3], operasikan)
		_:
			tombol(aksi, item[3], operasikan)

func cari(nama: String) -> Node3D:
	if not is_instance_valid(objek):
		return null
	return objek.find_child(nama + "*", true, false) as Node3D

func putar_bagian(nama: String, sudut: Vector3):
	var bagian = cari(nama)
	if bagian:
		var tween = create_tween()
		tween.tween_property(bagian, "rotation", bagian.rotation + sudut, .35)

func terang(nama: String, nilai: float):
	var node = cari(nama)
	if node is MeshInstance3D:
		var material = node.mesh.surface_get_material(0)
		if material is StandardMaterial3D:
			var salinan = material.duplicate() as StandardMaterial3D
			salinan.emission_enabled = true
			salinan.emission = Color("8cffbc")
			salinan.emission_energy_multiplier = nilai
			node.material_override = salinan

func pilah(kategori_bahan: String):
	var benar: String = "Plastik" if item[2] == "wadah" else item[3]
	if kategori_bahan != benar:
		petunjuk.text = "Perhatikan bahannya dan coba wadah lain."
		return
	if item[2] == "pilah":
		var peti = model("Investakidz_Recycling_Workshop/10_Three_Compartment_Recycling_Bin.glb", Vector3(1.25, 0, 0), 1.8)
		pasangan = peti
		animasi = create_tween()
		animasi.tween_property(objek, "position", Vector3(1.25, .55, 0), .4)
	sukses("Masuk ke wadah " + benar.to_lower() + ".")

func pasang_soket():
	var arah = Vector3.RIGHT.rotated(Vector3.UP, arah_soket * PI / 2)
	var siku: bool = item[0].contains("Corner")
	var jarak = 1.33 if siku else 1.00
	pasangan = model(SOKET + "07_Energy_Source_Socket.glb", arah * jarak, .48)
	soket = model(SOKET + "08_Energy_Destination_Socket.glb", -arah * jarak, .48)
	if siku:
		soket.position = Vector3.FORWARD.rotated(Vector3.UP, arah_soket * PI / 2) * jarak

func putar_konektor():
	langkah = (langkah + 1) % 4
	objek.rotate_y(PI / 2)
	petunjuk.text = "Arahkan konektor ke kedua soket, lalu uji sambungan."

func uji_konektor():
	var lurus_simetris: bool = item[0].contains("Straight")
	var sejajar = langkah == arah_soket or (lurus_simetris and (langkah + 2) % 4 == arah_soket)
	if not sejajar and not item[0].contains("Four_Way"):
		petunjuk.text = "Sambungan belum sejajar dengan soket. Putar lagi."
		return
	for bagian in ["Connector_Energy_Flow_Channel", "Cable_Energy_Flow_Channel", "Module_Energy_Strip"]:
		terang(bagian, 1.5)
	nyalakan_soket(soket)
	sukses("Sambungan virtual tersambung.")

func nyalakan_soket(node: Node3D):
	if not is_instance_valid(node):
		return
	var mesh = node.find_child("Socket_Glow_Channel*", true, false) as MeshInstance3D
	if mesh:
		var bahan = StandardMaterial3D.new()
		bahan.albedo_color = Color("8bffb9")
		bahan.emission_enabled = true
		bahan.emission = Color("8bffb9")
		mesh.material_override = bahan

func sakelar(i: int):
	var bit = 1 << (i - 1)
	var aktif = (langkah & bit) != 0
	langkah ^= bit
	putar_bagian("Allocation_Switch_%d_Rocker" % i, Vector3(-.35 if aktif else .35, 0, 0))
	terang("Allocation_Indicator_Light_%d" % i, .1 if aktif else 2.0)
	if langkah == 15:
		sukses("Keempat fasilitas mendapat daya.")
	else:
		petunjuk.text = "Nyalakan saluran daur ulang, lab, rumah, dan taman."

func bandingkan():
	langkah = 1 - langkah
	var id = 5 if langkah else int(item[0].get_file().substr(0, 2)) - 1
	tampilkan_gambar(EVIDENCE + FOTO[id])
	petunjuk.text = BUKTI[id]

func operasikan():
	if selesai_item:
		return
	match item[2]:
		"mesin":
			if langkah == 0:
				var tutup_mesin = cari(item[4])
				if tutup_mesin:
					var tween = create_tween()
					tween.tween_property(tutup_mesin, "rotation:x", 0.0, .35)
			elif langkah == 1:
				putar_bagian(item[4].trim_suffix("_Lid") + "_Control_Lever", Vector3(.45, 0, 0))
				terang(item[4].trim_suffix("_Lid") + "_Indicator_Ready", 1.8)
			langkah += 1
			if langkah < 3:
				petunjuk.text = ["", "Penutup tertutup.", "Hasil siap diambil."][langkah]
				perbarui_tombol()
				return
		"baterai":
			langkah += 1
			terang("Battery_Charge_Segment_%02d" % langkah, 2.0)
			petunjuk.text = "Cadangan terisi %d / 5." % langkah
			if langkah < 5:
				return
		"engsel", "sudut", "rotor", "roda", "putar", "geser", "jepit", "lampu":
			var x = TAU if item[2] in ["rotor", "roda"] else .5
			var sudut = Vector3(x, 0, 0)
			match item[2]:
				"sudut": sudut = Vector3(-.24, 0, 0)
				"putar": sudut = Vector3(0, 1.35, 0)
				"rotor": sudut = Vector3(0, 0, TAU)
				"jepit": sudut = Vector3(0, -.28, 0)
			if item[2] == "geser":
				var laci = cari(item[4])
				if laci:
					create_tween().tween_property(laci, "position:z", laci.position.z + .18, .35)
			else:
				putar_bagian(item[4], sudut)
			if item[2] == "jepit" or item[2] == "roda" and item.size() > 5:
				putar_bagian(item[5], -sudut if item[2] == "jepit" else sudut)
			if item[2] == "lampu":
				terang(item[4], .9)
		"konveyor":
			var player = objek.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if player and not player.get_animation_list().is_empty():
				player.play(player.get_animation_list()[0])
		"aplikasi", "gambar", "baca", "kamera", "lensa":
			var id = 3
			if item[2] == "aplikasi":
				id = APLIKASI[int(item[0].get_file().substr(0, 2)) - 1]
			elif item[2] == "gambar":
				id = int(item[0].get_file().substr(0, 2)) - 1
			elif item[2] == "kamera":
				id = 2
			elif item[2] == "lensa":
				id = 1
			elif item[0].contains("Blueprint") or item[0].contains("Diagnostic"):
				sukses("Pemeriksaan selesai. Gunakan hasilnya di meja perakitan.")
				return
			tampilkan_gambar(EVIDENCE + FOTO[id])
			sukses(BUKTI[id])
			return
		"tanam":
			var fase = (int(item[0].get_file().substr(0, 2)) - 5) % 4
			if fase < 3:
				var tanaman = item[1].get_slice(" · ", 0)
				for data in daftar:
					if data[1].begins_with(tanaman + " · ") and int(data[0].get_file().substr(0, 2)) == int(item[0].get_file().substr(0, 2)) + 1:
						objek.hide()
						objek.queue_free()
						objek = model(data[0], Vector3.ZERO, 1.55)
						break
		"pasang", "alat":
			animasi = create_tween()
			animasi.tween_property(objek, "position", target_gerak, .35)
		"daya":
			for nama in ["Connection_Point", "Socket_Glow_Channel"]:
				terang(nama, 2.0)
			nyalakan_soket(pasangan)
			nyalakan_soket(soket)
			putar_bagian("Turbine_Rotor_Pivot", Vector3(0, 0, TAU))
		"bangku":
			putar_bagian("Bench_Seat", Vector3(-.15, 0, 0))
	sukses("Selesai. " + item[1] + " siap digunakan.")

func gerak_objek(e: InputEvent):
	if selesai_item or not is_instance_valid(objek):
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if item[2] == "panel":
			var paling_dekat = 35.0
			var nomor = 0
			for i in range(1, 5):
				var bagian = cari("Allocation_Switch_%d_Rocker" % i)
				if bagian:
					var layar = kamera.unproject_position(bagian.global_position) / Vector2(kamera.get_viewport().size) * meja_visual.size
					var jarak = layar.distance_to(e.position)
					if jarak < paling_dekat:
						paling_dekat = jarak
						nomor = i
			if nomor:
				sakelar(nomor)
			return
	if item[2] not in GERAKAN:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var pusat = objek.global_position + Vector3.UP * .55
			var layar = kamera.unproject_position(pusat) / Vector2(kamera.get_viewport().size) * meja_visual.size
			sedang_gerak = layar.distance_to(e.position) < meja_visual.size.x * .17
		elif sedang_gerak:
			sedang_gerak = false
			if pasangan and objek.position.distance_to(target_gerak) < .85:
				operasikan()
			elif not pasangan:
				operasikan()
			else:
				objek.position = posisi_awal
	elif sedang_gerak and e is InputEventMouseMotion and pasangan:
		var koordinat = e.position / meja_visual.size * Vector2(kamera.get_viewport().size)
		var titik = Plane(Vector3.UP, .56).intersects_ray(kamera.project_ray_origin(koordinat), kamera.project_ray_normal(koordinat))
		if titik != null:
			objek.position = titik

func sukses(teks: String):
	selesai_item = true
	petunjuk.text = teks
	peta.bunyi([540, 760])
	perbarui_tombol()

func _unhandled_input(e: InputEvent):
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		selesai.emit()
