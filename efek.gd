extends Node
# Hiasan dunia, animasi karakter, panah penunjuk, dan musik. Tekan M untuk musik.

var m: Node3D
var panah: MeshInstance3D
var awan: Array = []
var lama := {}     # posisi terakhir tiap karakter
var musik: AudioStreamPlayer
var t := 0.0

func siapkan(induk: Node3D):
	m = induk
	var r = RandomNumberGenerator.new()
	r.seed = 77 + m.lokasi
	for i in 12:
		var a = Node3D.new()
		a.position = Vector3(r.randf_range(-60, 60), r.randf_range(22, 34), r.randf_range(-55, 55))
		for j in 3:
			m.bola(Vector3(j * 2.4 - 2.4, 0.8 if j == 1 else 0.0, 0), 2.0 if j == 1 else 1.5, Color.WHITE, a)
		m.add_child(a)
		awan.append(a)
	for i in 90:
		var p = Vector3(r.randf_range(4, 19) * (1 if i % 2 else -1), 0.25, r.randf_range(-19, 27))
		m.balok(p, Vector3(0.08, 0.4, 0.08), Color("3f9b46"))
		m.bola(p + Vector3(0, 0.3, 0), 0.18, Color.from_hsv(r.randf(), 0.6, 1))
	for z in [-12, 0, 12, 24]:
		for x in [-4, 4]:
			m.balok(Vector3(x, 1.6, z), Vector3(0.18, 3.2, 0.18), Color("374151"), true)
			var l = m.bola(Vector3(x, 3.4, z), 0.35, Color("fff1a8"))
			l.material_override.emission_enabled = true
			l.material_override.emission = Color("ffe27a")
	if m.lokasi == 0:
		var air = CPUParticles3D.new()
		air.mesh = SphereMesh.new()
		air.mesh.radius = 0.12
		air.mesh.height = 0.24
		air.mesh.material = StandardMaterial3D.new()
		air.mesh.material.albedo_color = Color("8fdcff")
		air.amount = 120
		air.lifetime = 1.2
		air.direction = Vector3.UP
		air.spread = 25
		air.initial_velocity_min = 5
		air.initial_velocity_max = 7
		air.position = Vector3(0, 3.2, 0)
		m.add_child(air)
	panah = MeshInstance3D.new()
	panah.mesh = CylinderMesh.new()
	panah.mesh.top_radius = 0.0
	panah.mesh.bottom_radius = 0.35
	panah.mesh.height = 1.0
	panah.material_override = StandardMaterial3D.new()
	panah.material_override.albedo_color = Color("ffdd00")
	panah.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.add_child(panah)
	buat_musik()

func buat_musik():
	var data = PackedByteArray()
	for f in [262, 330, 392, 330, 349, 440, 392, 294, 262, 330, 392, 523, 440, 349, 294, 392]:
		for i in 7000:
			var amp = 2200.0 * minf(i / 300.0, 1.0) * (1.0 - i / 7000.0)
			var v = int((sin(TAU * f * i / 22050.0) + 0.5 * sin(TAU * f * 0.5 * i / 22050.0)) * amp)
			data.append(v & 255)
			data.append((v >> 8) & 255)
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = data.size() / 2
	musik = AudioStreamPlayer.new()
	musik.stream = w
	musik.volume_db = -8
	add_child(musik)
	musik.play()

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_M:
		musik.stream_paused = not musik.stream_paused

func sasaran():
	var ms = m.misi
	var calon: Array = []
	if ms.aktif >= 0:
		for b in ms.benda:
			var cocok = b.jenis in ["ambil", "aksi"]
			if b.jenis == "antar":
				cocok = ms.bawa == ""
			elif b.jenis == "tujuan":
				cocok = ms.bawa != ""
			elif b.jenis == "lari" or (b.jenis == "urut" and m.jenjang == 0):
				cocok = b.teks == ms.urutan[ms.ke]
			if cocok:
				calon.append(b.node.position)
	else:
		for i in ms.npc:
			if not m.selesai.has(i):
				calon.append(ms.npc[i])
		if calon.is_empty() and m.lokasi > 0:
			calon.append(Vector3(0, 0, 28))
	var hasil = null
	for p in calon:
		if hasil == null or p.distance_to(m.pemain.position) < hasil.distance_to(m.pemain.position):
			hasil = p
	return hasil

func _physics_process(delta):
	t += delta
	for a in awan:
		a.position.x = wrapf(a.position.x + delta * 1.2, -65.0, 65.0)
	var s = sasaran()
	panah.visible = s != null and not m.terkunci
	if panah.visible:
		var arah: Vector3 = s - m.pemain.position
		arah.y = 0
		panah.visible = arah.length() > 3
		if panah.visible:
			var d = arah.normalized()
			panah.position = m.pemain.position + d * 1.8 + Vector3(0, 0.5 + sin(t * 6) * 0.1, 0)
			panah.basis = Basis(Quaternion(Vector3.UP, d))
	for k in get_tree().get_nodes_in_group("karakter"):
		var p: Vector3 = k.global_position
		var jalan = Vector2(p.x, p.z).distance_to(lama.get(k, Vector2(p.x, p.z))) > 0.01
		lama[k] = Vector2(p.x, p.z)
		var ayun = sin(t * 11) * 0.7 if jalan else sin(t * 2) * 0.05
		var anggota: Array = k.get_meta("anggota")
		for i in anggota.size():
			anggota[i].rotation.x = ayun if i in [0, 3] else -ayun
