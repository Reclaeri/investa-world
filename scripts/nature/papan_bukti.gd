extends Control

signal selesai(ok: bool)
const ASET = preload("res://scripts/nature/aset_misi.gd")
const KARTU = [
	["2 Mei","Surat undangan","Panitia merencanakan Festival Hijau."],
	["3 Mei","Foto arsip","Foto memperlihatkan poster awal."],
	["5 Mei","Pesan berantai","Pesan memakai foto lama dan lokasi yang keliru."],
	["6 Mei","Catatan saksi","Peneliti membandingkan foto dan papan resmi."]
]
var w
var dunia := Node3D.new()
var kamera := Camera3D.new()
var pesan := Label.new()
var kartu: Array[Node3D] = []
var sumber: Array[Vector3] = []
var slot: Array[Vector3] = []
var dipasang := 0
var dipilih := -1
var sedang_gerak := false
var tutup := false

func mulai(desa):
	w = desa
	var jumlah := 3 if w.jenjang == 0 else 4
	dipasang = clampi(w.papan_bukti_tersimpan,0,jumlah)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wadah := SubViewportContainer.new()
	add_child(wadah)
	wadah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wadah.stretch = true
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.gui_disable_input = true
	wadah.add_child(vp)
	vp.add_child(dunia)
	ASET.pencahayaan_pratinjau(dunia)
	dunia.add_child(kamera)
	kamera.look_at_from_position(Vector3(0,3.1,8.5),Vector3(0,2.25,0))
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.size = 9.9
	balok(dunia,Vector3(0,2.4,-.18),Vector3(8.6,4.4,.24),Color("936749"))
	for i in jumlah:
		var x := (i - (jumlah-1)*.5) * 1.9
		slot.append(Vector3(x,3.1,.04))
		balok(dunia,slot[i] + Vector3.BACK*-.08,Vector3(1.6,1.23,.12),Color("425a68"))
		label(dunia,Vector3(x,3.77,.05),"#%d" % (i + 1),22,Color("fff3cc"))
		var rak := posmod(i + 2, jumlah)
		sumber.append(Vector3((rak-(jumlah-1)*.5)*1.9,1.45,.05))
		var n := Node3D.new()
		dunia.add_child(n)
		n.position = slot[i] if i < dipasang else sumber[i]
		kartu.append(n)
		balok(n,Vector3.ZERO,Vector3(1.6,1.22,.065),Color("efdfb6"))
		balok(n,Vector3(0,.48,.06),Vector3(.12,.12,.06),Color("c45348"))
		label(n,Vector3(0,.26,.06),KARTU[i][0],24,Color("164052"))
		label(n,Vector3(0,-.02,.06),KARTU[i][1],21,Color("164052"))
		if i == 1 and not w.foto_observatorium.is_empty():
			var foto := Image.new()
			if foto.load_jpg_from_buffer(w.foto_observatorium) == OK:
				var gambar := MeshInstance3D.new()
				var bidang := QuadMesh.new()
				bidang.size = Vector2(.58,.38)
				var bahan := StandardMaterial3D.new()
				bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				bahan.albedo_texture = ImageTexture.create_from_image(foto)
				bidang.material = bahan
				gambar.mesh = bidang
				n.add_child(gambar)
				gambar.position = Vector3(0,-.35,.07)
		elif i == 2 and not w.gambar_perbedaan.is_empty():
			var foto := Image.new()
			var id = w.gambar_perbedaan.keys()[0]
			if foto.load_jpg_from_buffer(w.gambar_perbedaan[id]) == OK:
				var gambar := MeshInstance3D.new()
				var bidang := QuadMesh.new()
				bidang.size = Vector2(.72,.36)
				var bahan := StandardMaterial3D.new()
				bahan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				bahan.albedo_texture = ImageTexture.create_from_image(foto)
				bidang.material = bahan
				gambar.mesh = bidang
				n.add_child(gambar)
				gambar.position = Vector3(0,-.35,.07)
		if i > 0 and i < dipasang:
			hubungkan(i)
	var bar := VBoxContainer.new()
	add_child(bar)
	bar.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	bar.offset_left = 18
	bar.offset_right = -18
	bar.offset_bottom = -18
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var panel := PanelContainer.new()
	bar.add_child(panel)
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	pesan.text = "Pilih kartu untuk memeriksanya, lalu pasang mulai dari kejadian paling awal."
	pesan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pesan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(pesan)
	var kembali := Button.new()
	kembali.text = "Kembali"
	kembali.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kembali.pressed.connect(akhiri.bind(false))
	isi.add_child(kembali)
	if dipasang == jumlah:
		call_deferred("akhiri",true)

func balok(induk: Node3D,p: Vector3,ukuran: Vector3,warna: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	var m := StandardMaterial3D.new()
	m.albedo_color = warna
	mesh.material = m
	n.mesh = mesh
	induk.add_child(n)
	n.position = p
	return n

func label(induk: Node3D,p: Vector3,isi: String,u: int,warna: Color):
	var teks := Label3D.new()
	teks.position = p
	teks.text = isi
	teks.font_size = u
	teks.pixel_size = .010
	teks.modulate = warna
	teks.outline_size = 0
	induk.add_child(teks)

func hubungkan(i: int):
	var tengah := (slot[i-1] + slot[i]) * .5 + Vector3(0,.48,.14)
	balok(dunia,tengah,Vector3(slot[i].x-slot[i-1].x,.036,.029),Color("c45348"))

func _unhandled_input(event: InputEvent):
	if tutup or sedang_gerak:
		return
	if event.is_action_pressed("ui_cancel"):
		akhiri(false)
		return
	if not (event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)) or not event.pressed:
		return
	var layar: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	var p: Variant = Plane(Vector3.BACK,0.05).intersects_ray(kamera.project_ray_origin(layar),kamera.project_ray_normal(layar))
	if p == null:
		return
	for i in range(dipasang,kartu.size()):
		if Vector2(p.x-sumber[i].x,p.y-sumber[i].y).length() < .73:
			dipilih = i
			pesan.text = "%s • %s. Pilih tempat di baris atas." % [KARTU[i][0],KARTU[i][2]]
			return
	if dipilih < 0:
		return
	for i in range(dipasang,slot.size()):
		if Vector2(p.x-slot[i].x,p.y-slot[i].y).length() < .73:
			pasang(i)
			return

func pasang(i: int):
	if i != dipasang or dipilih != i:
		pesan.text = "Periksa tanggalnya. Pasang bukti tertua yang tersisa terlebih dahulu."
		return
	sedang_gerak = true
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(kartu[i],"position",slot[i],.35)
	await tw.finished
	if tutup:
		return
	if i > 0:
		hubungkan(i)
	dipasang += 1
	w.papan_bukti_tersimpan = dipasang
	w.simpan()
	w.bunyi([530,750])
	dipilih = -1
	sedang_gerak = false
	if dipasang == kartu.size():
		pesan.text = "Buktinya tersambung. Siapkan pengumuman resmi."
		await get_tree().create_timer(.65).timeout
		akhiri(true)
	else:
		pesan.text = "Bukti terpasang. Cari kejadian berikutnya."

func akhiri(ok: bool):
	if tutup:
		return
	tutup = true
	selesai.emit(ok)
