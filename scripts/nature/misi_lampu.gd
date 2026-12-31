extends Node3D
# Misi tambahan setelah kapal: kumpulkan bola energi, lalu engkol generator di pos lampu.
signal selesai(ok: bool)
const EMAS := Color("ffd565")
var w
var pos: Node3D
var bola: Array[Node3D] = []
var total := 0
var daya := 0.0
var fase := 0 # 0 = kumpulkan, 1 = kembali ke pos, 2 = engkol, 3 = selesai
var waktu := 0.0
var teks := Label.new()
var bar := ProgressBar.new()
var tombol := Button.new()
var sinar := OmniLight3D.new()
var engkol := Node3D.new()

func mulai(desa, pos_lampu: Node3D):
	w = desa
	pos = pos_lampu
	total = 3 + w.jenjang
	buat_bola()
	buat_engkol()
	buat_layar()
	w.set_deferred("terkunci", false)

func bahan(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 1.4
	return m

func tempat_aman(p: Vector2) -> bool:
	var pulau = w.dunia.jelajah
	if pulau.pesisir(p) > 0.9 or pulau.tinggi(p) < -0.3 or p.distance_to(Vector2(0, 141)) < 4.0: return false
	for n in bola:
		if p.distance_to(Vector2(n.position.x, n.position.z)) < 3.5: return false
	var y: float = pulau.tinggi(p)
	var sinar_bawah := PhysicsRayQueryParameters3D.create(Vector3(p.x, y + 12, p.y), Vector3(p.x, y - 3, p.y))
	var kena := get_world_3d().direct_space_state.intersect_ray(sinar_bawah)
	return not kena.is_empty() and absf(kena.position.y - y) < 0.4

func buat_bola():
	var asal := Vector2(pos.position.x, pos.position.z)
	for i in total:
		var p := asal + Vector2.from_angle(i * TAU / total) * 6.0
		for coba in 60:
			var calon := asal + Vector2.from_angle(randf() * TAU) * randf_range(6.0, 13.0)
			if tempat_aman(calon):
				p = calon
				break
		var n := Node3D.new()
		add_child(n)
		n.position = w.dunia.jelajah.titik(p.x, p.y)
		var isi := MeshInstance3D.new()
		var bulat := SphereMesh.new()
		bulat.radius = 0.28
		bulat.height = 0.56
		isi.mesh = bulat
		isi.material_override = bahan(EMAS)
		n.add_child(isi)
		var cincin := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.42
		torus.outer_radius = 0.48
		cincin.mesh = torus
		cincin.material_override = bahan(Color("5ff2ff"))
		n.add_child(cincin)
		var tiang := MeshInstance3D.new()
		var batang := CylinderMesh.new()
		batang.top_radius = 0.04
		batang.bottom_radius = 0.12
		batang.height = 4.0
		tiang.mesh = batang
		var tembus := bahan(EMAS)
		tembus.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tembus.albedo_color.a = 0.3
		tiang.material_override = tembus
		tiang.position.y = 3.0
		n.add_child(tiang)
		bola.append(n)

func buat_engkol():
	add_child(engkol)
	engkol.position = pos.position + Vector3(0, 0.75, 0.5)
	for i in 4:
		var jari := MeshInstance3D.new()
		var k := BoxMesh.new()
		k.size = Vector3(0.07, 0.62, 0.07)
		jari.mesh = k
		jari.material_override = bahan(Color("e8743b"))
		jari.rotation.z = i * PI / 4.0
		engkol.add_child(jari)
	engkol.hide()
	add_child(sinar)
	sinar.position = pos.position + Vector3.UP * 1.3
	sinar.light_color = EMAS
	sinar.omni_range = 9.0
	sinar.light_energy = 0.0

func buat_layar():
	var lapis := CanvasLayer.new()
	lapis.layer = 24
	add_child(lapis)
	var panel := PanelContainer.new()
	lapis.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_bottom = -54
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("102c39ee")
	gaya.border_color = EMAS
	gaya.set_border_width_all(2)
	gaya.set_corner_radius_all(18)
	gaya.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", gaya)
	var isi := VBoxContainer.new()
	isi.custom_minimum_size.x = 340
	panel.add_child(isi)
	teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	teks.add_theme_font_size_override("font_size", 20)
	isi.add_child(teks)
	bar.max_value = 1.0
	bar.step = 0.001
	bar.show_percentage = false
	bar.custom_minimum_size.y = 16
	isi.add_child(bar)
	tombol.text = "PUTAR!  (E / klik)"
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.custom_minimum_size.y = 46
	tombol.pressed.connect(putar)
	tombol.hide()
	isi.add_child(tombol)

func _process(dt):
	if fase == 3: return
	waktu += dt
	var p: Vector3 = w.pemain.position
	if fase == 0:
		for i in range(bola.size() - 1, -1, -1):
			var n := bola[i]
			n.get_child(0).position.y = 1.0 + 0.18 * sin(waktu * 3.0 + i)
			n.get_child(1).position.y = n.get_child(0).position.y
			n.get_child(1).rotation = Vector3(waktu * 1.6, waktu * 2.0, 0)
			if Vector2(p.x - n.position.x, p.z - n.position.z).length() < 1.3:
				w.bunyi([740, 988])
				n.queue_free()
				bola.remove_at(i)
		var punya := total - bola.size()
		teks.text = "Kumpulkan bola energi   %d / %d" % [punya, total]
		bar.value = float(punya) / total
		if bola.is_empty(): fase = 1
	elif fase == 1:
		teks.text = "Energi lengkap! Kembali ke pos lampu"
		if Vector2(p.x - pos.position.x, p.z - pos.position.z).length() < 2.2:
			fase = 2
			w.terkunci = true
			bar.value = 0.0
			engkol.show()
			tombol.show()
	else:
		daya = maxf(0.0, daya - dt * (0.08 + 0.05 * w.jenjang))
		teks.text = "Engkol generatornya sampai penuh!"
		bar.value = daya
		sinar.light_energy = daya * 2.5

func putar():
	if fase != 2: return
	daya = minf(1.0, daya + 0.11 - 0.015 * w.jenjang)
	engkol.rotation.z -= PI / 3.0
	w.bunyi([320 + int(daya * 500)])
	if daya >= 1.0:
		fase = 3
		teks.text = "Lampu menyala!"
		bar.value = 1.0
		tombol.hide()
		sinar.light_energy = 3.0
		await get_tree().create_timer(0.9).timeout
		selesai.emit(true)

func _input(e):
	if fase != 2: return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_E, KEY_SPACE]:
		get_viewport().set_input_as_handled()
		putar()
