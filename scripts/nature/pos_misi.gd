extends Node3D

signal hasil(berhasil: bool)

const WARNA = {6: Color("52c9bb"), 12: Color("78b5ff"), 21: Color("ffcd70")}
const POSTER = preload("res://aset/nature/paket/Investakidz_Innovation_Nature_Island/Digital_Detective/Evidence_Images/04_Official_Environmental_Festival_Poster.png")
var hamparan: CanvasLayer
var kamera: Camera3D
var kamera_awal: Camera3D
var pesan: Label
var tombol: Array[Button] = []
var fase := 0
var urutan := 0
var jenjang := 0
var langkah := 0
var susunan: Array[int] = []
var siap := false
var lihat_urutan := 0.0
var warna: Color
var indikator: MeshInstance3D
var katup: Node3D
var aliran: Array[MeshInstance3D] = []
var debit := 0.0
var pembagi := 0.5
var kebutuhan := Vector2(0.36,0.36)

func bangun(dunia, id: int, nomor: int, tuntas: bool, tujuan: bool):
	warna = Color("7ef4b6") if tuntas else WARNA[id]
	dunia.b(Vector3(0, 0.08, 0), Vector3(0.95, 0.16, 0.85), "415d63", false, self)
	dunia.b(Vector3(0, 0.5, 0), Vector3(0.2, 0.85, 0.2), "49666b", false, self)
	match id:
		6:
			dunia.b(Vector3(0, 0.65, -0.34), Vector3(0.18, 0.18, 0.75), "498ea1", false, self)
			indikator = dunia.bulat(Vector3(0, 0.95, 0), Vector3(0.55, 0.27, 0.55), "5ad1c5", self)
			katup = Node3D.new()
			add_child(katup)
			katup.position = Vector3(0,0.98,0.2)
			var roda := MeshInstance3D.new()
			var lingkaran := TorusMesh.new()
			lingkaran.inner_radius = 0.15
			lingkaran.outer_radius = 0.24
			lingkaran.rings = 16
			lingkaran.ring_segments = 8
			roda.mesh = lingkaran
			katup.add_child(roda)
			roda.rotation.x = PI / 2.0
			for i in 2:
				var sisi := -1 if i == 0 else 1
				dunia.b(Vector3(sisi*.6,.42,-.42),Vector3(1.14,.17,.17),"498ea1",false,self)
				var air = dunia.b(Vector3(sisi*1.09,.28,-.42),Vector3(.08,.45,.08),"69dbe9",false,self)
				air.visible = tuntas
				aliran.append(air)
				dunia.b(Vector3(sisi*1.09,.035,-.42),Vector3(.65,.10,.56),"98734d",false,self)
		12:
			dunia.b(Vector3(0, 1.15, 0), Vector3(1.35, 0.85, 0.16), "204064", false, self)
			indikator = dunia.b(Vector3(0, 1.15, 0.09), Vector3(1.18, 0.69, 0.035), "78b5ff", false, self)
			var gambar := MeshInstance3D.new()
			var lembar := QuadMesh.new()
			lembar.size = Vector2(.47,.63)
			var bahan := StandardMaterial3D.new()
			bahan.albedo_texture = POSTER
			bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			lembar.material = bahan
			gambar.mesh = lembar
			gambar.position = Vector3(0,1.15,.12)
			gambar.name = "PosterFestival"
			gambar.visible = tuntas
			add_child(gambar)
		21:
			indikator = dunia.bulat(Vector3(0, 0.98, 0), Vector3(0.52, 0.65, 0.52), "ffd28b", self)
			dunia.b(Vector3(0, 1.34, 0), Vector3(0.55, 0.1, 0.55), "354c64", false, self)
	indikator.material_override.albedo_color = warna
	indikator.material_override.emission_enabled = tuntas or tujuan
	indikator.material_override.emission = warna
	indikator.material_override.emission_energy_multiplier = 0.55
	if tuntas and id == 21:
		var lampu := OmniLight3D.new()
		add_child(lampu)
		lampu.position.y = 1.05
		lampu.omni_range = 5.0
		lampu.light_color = Color("ffd58e")
		lampu.light_energy = 0.8
	if tujuan:
		var label := Label3D.new()
		add_child(label)
		label.position.y = 1.7
		label.text = "Pos %d" % (nomor + 1)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = warna
		label.outline_size = 10

func mulai(desa, id: int, nomor: int, total: int):
	fase = id
	urutan = nomor
	jenjang = desa.jenjang
	debit = 0.0
	pembagi = 0.5
	langkah = 0
	susunan.clear()
	tombol.clear()
	lihat_urutan = 0.0
	kamera_awal = get_viewport().get_camera_3d()
	kamera = Camera3D.new()
	add_child(kamera)
	kamera.global_transform = kamera_awal.global_transform
	kamera.make_current()
	var fokus := global_position + Vector3.UP * 0.8
	var arah: Vector3 = (desa.pemain.global_position - global_position).slide(Vector3.UP).normalized()
	if arah.is_zero_approx():
		arah = Vector3.BACK
	var tujuan := Transform3D(Basis.IDENTITY, fokus + arah * 3.0 + Vector3.UP * 1.2).looking_at(fokus)
	var masuk := create_tween().set_trans(Tween.TRANS_SINE)
	masuk.tween_property(kamera, "global_transform", tujuan, 0.4)

	hamparan = CanvasLayer.new()
	hamparan.layer = 25
	add_child(hamparan)
	var layar := VBoxContainer.new()
	hamparan.add_child(layar)
	layar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	layar.offset_left = 20
	layar.offset_right = -20
	layar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var tengah := CenterContainer.new()
	layar.add_child(tengah)
	var panel := PanelContainer.new()
	tengah.add_child(panel)
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("102c39f5")
	gaya.border_color = warna
	gaya.set_border_width_all(2)
	gaya.set_corner_radius_all(20)
	gaya.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", gaya)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 9)
	panel.add_child(isi)
	var judul: String = {6:"Katup irigasi", 12:"Papan informasi", 21:"Lampu pemandu"}[id]
	var tajuk := buat_teks("%s  •  %d/%d" % [judul, nomor + 1, total], 22)
	tajuk.add_theme_color_override("font_color", warna)
	isi.add_child(tajuk)
	pesan = buat_teks("", 17)
	isi.add_child(pesan)
	match fase:
		6:
			kebutuhan = Vector2(.29,.29)
			if jenjang == 2:
				kebutuhan = Vector2(.48,.24) if urutan % 2 == 0 else Vector2(.24,.48)
			var atur := HBoxContainer.new()
			isi.add_child(atur)
			tambah_tombol(atur, "Kurangi", ubah_katup.bind(-0.1))
			tambah_tombol(atur, "Tambah", ubah_katup.bind(0.1))
			if jenjang == 2:
				tambah_tombol(atur, "Ke kiri", bagi_air.bind(0.1))
				tambah_tombol(atur, "Ke kanan", bagi_air.bind(-0.1))
			tambah_tombol(isi, "Uji aliran", tekan.bind(0))
			lihat_air()
		12:
			pesan.text = "Pasang pengumuman resmi agar warga tahu lokasi dan tanggal festival."
			tambah_tombol(isi, "Pasang pengumuman", tekan.bind(0))
		21:
			for i in 2 + jenjang:
				susunan.append((urutan + i * 2) % 3)
			for i in 3:
				tambah_tombol(isi, nama_kabel(i), tekan.bind(i))
			if jenjang > 0:
				tambah_tombol(isi, "Lihat urutan lagi", tampilkan_urutan)
				tampilkan_urutan()
			else:
				pesan.text = "Sambungkan kabel %s" % nama_kabel(susunan[0])
	var batal := Button.new()
	batal.text = "Kembali"
	batal.pressed.connect(tutup.bind(false))
	isi.add_child(batal)
	await masuk.finished
	siap = true
	tombol[0].grab_focus()

func buat_teks(isi: String, ukuran: int) -> Label:
	var label := Label.new()
	label.text = isi
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", ukuran)
	return label

func tambah_tombol(induk: Control, label: String, aksi: Callable):
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 38
	button.pressed.connect(aksi)
	induk.add_child(button)
	tombol.append(button)

func nama_kabel(i: int) -> String:
	return ["Biru", "Kuning", "Hijau"][i]

func tampilkan_urutan():
	var nama := PackedStringArray()
	for i in susunan:
		nama.append(nama_kabel(i))
	langkah = 0
	lihat_urutan = 3.5 if jenjang == 1 else 2.7
	pesan.text = "Ingat urutan: " + " → ".join(nama)

func ubah_katup(delta: float):
	if not siap:
		return
	debit = clampf(debit + delta, 0.0, 1.0)
	katup.rotation.z = debit * TAU
	lihat_air()

func bagi_air(delta: float):
	if not siap:
		return
	pembagi = clampf(pembagi + delta, 0.2, 0.8)
	lihat_air()

func lihat_air():
	var kiri := debit * pembagi
	var kanan := debit * (1.0 - pembagi)
	for i in 2:
		var laju := kiri if i == 0 else kanan
		aliran[i].visible = laju > 0.04
		aliran[i].scale.x = 0.4 + laju * 2.5
		aliran[i].scale.z = aliran[i].scale.x
	pesan.text = "Atur katup lalu uji aliran\nKiri %d%% / %d%%   •   Kanan %d%% / %d%%" % [
		roundi(kiri * 100), roundi(kebutuhan.x * 100), roundi(kanan * 100), roundi(kebutuhan.y * 100)]

func _process(delta: float):
	if siap and lihat_urutan > 0.0:
		lihat_urutan -= delta
		if lihat_urutan <= 0.0:
			pesan.text = "Sambungkan kabel sesuai urutan tadi."

func _unhandled_input(event: InputEvent):
	if not siap or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		tutup(false)
	elif fase == 6 and event.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		tekan(0)

func tekan(i: int):
	if not siap:
		return
	match fase:
		6:
			var hasil_debit := Vector2(debit * pembagi, debit * (1.0 - pembagi))
			var toleransi: float = [0.12,0.07,0.055][jenjang]
			if absf(hasil_debit.x - kebutuhan.x) > toleransi or absf(hasil_debit.y - kebutuhan.y) > toleransi:
				lihat_air()
				pesan.text += "\nDekatkan aliran kedua petak ke kebutuhannya."
				return
		12:
			var poster := get_node("PosterFestival") as Node3D
			poster.show()
			poster.scale = Vector3.ONE * .35
			var pasang := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pasang.tween_property(poster, "scale", Vector3.ONE, .45)
			siap = false
			await pasang.finished
			siap = true
		21:
			if lihat_urutan > 0.0:
				return
			if i != susunan[langkah]:
				if jenjang > 0:
					tampilkan_urutan()
				else:
					pesan.text = "Coba kabel %s." % nama_kabel(susunan[langkah])
				return
			langkah += 1
			if langkah < susunan.size():
				pesan.text = "%d/%d kabel terpasang" % [langkah, susunan.size()]
				if jenjang == 0:
					pesan.text += " • Sambungkan " + nama_kabel(susunan[langkah])
				return
	tutup(true)

func tutup(berhasil: bool):
	if not siap:
		return
	siap = false
	if berhasil:
		pesan.text = {6:"Aliran terbuka!", 12:"Pengumuman terpasang!", 21:"Lampu menyala!"}[fase]
		indikator.material_override.emission_enabled = true
		indikator.material_override.emission = Color("7ef4b6")
		var kilau := create_tween()
		kilau.tween_property(indikator.material_override, "emission_energy_multiplier", 1.5, 0.2)
		if fase == 6:
			kilau.parallel().tween_property(katup, "rotation:z", 0.28, 0.3).as_relative()
		kilau.tween_interval(0.22)
		await kilau.finished
	kamera_awal.make_current()
	hamparan.hide()
	hamparan.queue_free()
	kamera.queue_free()
	hasil.emit(berhasil)
