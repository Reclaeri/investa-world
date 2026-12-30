extends Node3D
# Sepeda Impian: diparkir di dunia, bisa dinaiki dan diturunkan (R atau tombol).

const LAJU_MAKS := 17.0
const LAJU_MUNDUR := 3.0

var dunia
var tombol: Button
var label: Label3D
var rangka := Node3D.new()      # bagian yang miring saat belok / diparkir
var roda: Array[Node3D] = []
var setang := Node3D.new()      # setang + roda depan, ikut berbelok
var engkol := Node3D.new()
var dinaiki := false
var kecepatan := 0.0
var arah := 0.0                 # sudut hadap
var kayuh := 0.0                # sudut pedal
var jeda_kamera := 0.0
var belok := 0.0              # -1..1, berubah halus
var dikayuh := false

func _ready():
	add_child(rangka)
	var biru := Color("2f8cff")
	var hitam := Color("222222")
	for z in [-0.95, 0.95]:
		var poros := Node3D.new()
		poros.position = Vector3(0, 0.55, z)
		if z < 0:
			setang.position = Vector3(0, 0, z)
			rangka.add_child(setang)
			poros.position.z = 0
			setang.add_child(poros)
		else:
			rangka.add_child(poros)
		var ban := TorusMesh.new()
		ban.inner_radius = 0.43
		ban.outer_radius = 0.55
		_mesh(poros, ban, Vector3.ZERO, hitam).rotation.z = PI / 2
		for i in 3:
			dunia.balok(Vector3.ZERO, Vector3(0.04, 0.9, 0.04), Color("cccccc"), false, poros).rotation.x = i * PI / 3
		roda.append(poros)
	var belakang := Vector3(0, 0.55, 0.95)
	var tengah := Vector3(0, 0.5, 0.1)
	var sadel := Vector3(0, 1.12, 0.35)
	var leher := Vector3(0, 1.15, -0.65)
	for p in [[belakang, tengah], [belakang, sadel], [tengah, sadel], [tengah, leher], [sadel, leher]]:
		_batang(rangka, p[0], p[1], biru)
	dunia.balok(sadel + Vector3(0, 0.08, 0), Vector3(0.3, 0.12, 0.55), hitam, false, rangka)
	_batang(setang, Vector3(0, 0.55, 0), Vector3(0, 1.55, 0.38), biru)
	dunia.balok(Vector3(0, 1.57, 0.4), Vector3(0.95, 0.09, 0.09), hitam, false, setang)
	engkol.position = tengah
	rangka.add_child(engkol)
	for s in [-1, 1]:
		_batang(engkol, Vector3(s * 0.17, 0, 0), Vector3(s * 0.17, s * 0.24, 0), Color("888888"))
		dunia.balok(Vector3(s * 0.3, s * 0.24, 0), Vector3(0.24, 0.07, 0.18), hitam, false, engkol)
	# roda dan pedal dianimasikan tiap frame layar, bukan tiap tick fisika
	for n in [roda[0], roda[1], engkol]:
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	label = Label3D.new()
	label.text = "Sepedamu"
	label.font_size = 40
	label.outline_size = 14
	label.pixel_size = 0.012
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("ffd23f")
	label.position.y = 2.4
	add_child(label)
	tombol = dunia.tombol(dunia.petunjuk.get_parent(), "Naik sepeda (E)", ganti)
	tombol.hide()
	rangka.rotation.z = 0.14  # bersandar pada standar

func _mesh(induk: Node3D, mesh: Mesh, pos: Vector3, warna: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = StandardMaterial3D.new()
	m.material_override.albedo_color = warna
	m.position = pos
	induk.add_child(m)
	return m

func _batang(induk: Node3D, a: Vector3, b: Vector3, warna: Color):
	var c := CylinderMesh.new()
	c.top_radius = 0.055
	c.bottom_radius = 0.055
	c.height = a.distance_to(b)
	_mesh(induk, c, (a + b) / 2, warna).quaternion = Quaternion(Vector3.UP, (b - a).normalized())

func boleh() -> bool:
	if dunia.terkunci:
		return false
	if dinaiki:
		return dunia.pemain.is_on_floor()
	return dunia.pemain.position.distance_to(position) < 3.0

func ganti():
	if not boleh():
		return
	var p: CharacterBody3D = dunia.pemain
	dinaiki = not dinaiki
	kecepatan = 0.0
	belok = 0.0
	dikayuh = false
	if dinaiki:
		arah = rotation.y
		dunia.badan.rotation.y = arah
		get_parent().remove_child(self)
		p.add_child(self)
		position = Vector3.ZERO
		rotation = Vector3.ZERO
		rangka.rotation = Vector3.ZERO
	else:
		var tempat := p.position
		get_parent().remove_child(self)
		dunia.add_child(self)
		position = tempat
		rotation = Vector3(0, arah, 0)
		rangka.rotation = Vector3(0, 0, 0.14)
		setang.rotation.y = 0.0
		# pemain melangkah ke samping, berhenti kalau ada tembok
		p.move_and_collide(Vector3.LEFT.rotated(Vector3.UP, arah) * 1.4)
		p.reset_physics_interpolation()
	reset_physics_interpolation()
	label.visible = not dinaiki
	dunia.badan.atur_naik(dinaiki)
	dunia.bunyi([784, 1047])

# dipanggil main.gd setiap frame fisika selama dinaiki
func gerak(delta: float, input: Vector2):
	var p: CharacterBody3D = dunia.pemain
	var maju := Vector3.FORWARD.rotated(Vector3.UP, arah)
	# kalau menabrak, laju ikut berkurang
	var nyata := p.get_real_velocity().dot(maju)
	if p.is_on_wall() and absf(nyata) < absf(kecepatan):
		kecepatan = move_toward(kecepatan, nyata, 30.0 * delta)  # direm bertahap
	var gas := -input.y
	if dunia.terkunci:
		kecepatan = 0.0
	elif gas > 0.1:
		kecepatan = move_toward(kecepatan, LAJU_MAKS, (25.0 if kecepatan < 0 else 8.0) * delta)
	elif gas < -0.1:
		kecepatan = move_toward(kecepatan, -LAJU_MUNDUR, (22.0 if kecepatan > 0 else 4.0) * delta)
	else:
		kecepatan = move_toward(kecepatan, 0.0, 4.0 * delta)  # meluncur pelan
	# sepeda hanya bisa berbelok kalau sedang bergerak
	belok = move_toward(belok, -input.x, 5.0 * delta)
	arah += belok * 2.2 * clampf(kecepatan / 5.0, -1.0, 1.0) * delta
	maju = Vector3.FORWARD.rotated(Vector3.UP, arah)
	p.velocity.x = maju.x * kecepatan
	p.velocity.z = maju.z * kecepatan

	var miring := belok * 0.3 * clampf(kecepatan / LAJU_MAKS, 0.0, 1.0)
	rangka.rotation.z = lerpf(rangka.rotation.z, miring, 8.0 * delta)
	setang.rotation.y = lerpf(setang.rotation.y, belok * 0.4, 8.0 * delta)
	dunia.badan.rotation.y = arah
	dunia.badan.rotation.z = rangka.rotation.z
	rotation.y = arah
	dikayuh = gas > 0.1

	# kamera mengikuti dari belakang, kecuali baru saja diputar pemain
	jeda_kamera -= delta
	if jeda_kamera <= 0.0:
		var ikut := 2.5 * clampf((kecepatan - 1.0) / 6.0, 0.0, 1.0)  # mulai pelan
		dunia.pivot.rotation.y = lerp_angle(dunia.pivot.rotation.y, arah, ikut * delta)

func _process(delta):
	if dinaiki:
		# putaran roda dibatasi: terlalu cepat membuat jari-jari tampak patah-patah
		for r in roda:
			r.rotate_x(-clampf(kecepatan / 0.55, -10.0, 10.0) * delta)
		if dikayuh:  # pedal hanya berputar saat dikayuh
			kayuh = fmod(kayuh + clampf(kecepatan * 0.6, 2.0, 9.0) * delta, TAU)
		engkol.rotation.x = -kayuh
		dunia.badan.kayuh = kayuh
	tombol.visible = false
	tombol.text = "Turun sepeda (E)" if dinaiki else "Naik sepeda (E)"

