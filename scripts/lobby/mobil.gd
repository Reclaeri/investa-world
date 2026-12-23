extends Node3D
# Mobil berkeliling; berhenti kalau pemain ada di jalan dekat depannya
var lajur := 0
var awal := 0.0
var warna := Color.RED
var jalur := Curve3D.new()
var jarak := 0.0
var laju := 0.0
var roda: Array = []

func _ready():
	var T = load("res://scripts/lobby/taman.gd")
	add_to_group("mobil%d" % lajur)
	var h := 22.5 if lajur == 0 else 25.3
	var sudut := [Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]
	for i in 5 * 4 + 1:   # persegi dengan sudut melengkung
		var c: Vector2 = sudut[(i / 5) % 4] * (h - 3.0)
		var a := -PI / 2 + (i / 5) * PI / 2 + (i % 5) * PI / 8
		jalur.add_point(Vector3(c.x + cos(a) * 3.0, 0, c.y + sin(a) * 3.0))
	jarak = awal * jalur.get_baked_length()
	var cat = T.mat(warna, 0.2, 0.3)
	var kaca = T.mat(Color("1d3550"), 0.05, 0.6)
	T.pasang(self, T.bulat(Vector3(2.0, 0.9, 3.8), 0.35), Vector3(0, 0.85, 0), cat)
	T.pasang(self, T.bulat(Vector3(1.8, 0.95, 2.0), 0.4), Vector3(0, 1.55, 0.25), kaca)
	T.pasang(self, T.bulat(Vector3(1.85, 0.2, 1.5), 0.1), Vector3(0, 2.05, 0.25), cat)
	for x in [-0.65, 0.65]:
		T.pasang(self, T.bola(0.2), Vector3(x, 0.9, -1.85), T.mat(Color("fff6c0"), 0.2, 0.0, 2.0))
		T.pasang(self, T.bola(0.16), Vector3(x, 0.9, 1.85), T.mat(Color("ff3030"), 0.2, 0.0, 1.2))
	for x in [-1.0, 1.0]:
		for z in [-1.2, 1.2]:
			var as_roda = Node3D.new()
			as_roda.position = Vector3(x, 0.48, z)
			add_child(as_roda)
			T.pasang(as_roda, T.silinder(0.48, 0.35), Vector3.ZERO, T.mat(Color("1b1b1f"), 0.9)).rotation.z = PI / 2
			T.pasang(as_roda, T.bulat(Vector3(0.4, 0.5, 0.12), 0.05), Vector3.ZERO, T.mat(Color("d7dde6"), 0.25, 0.8))
			roda.append(as_roda)
	var badan = AnimatableBody3D.new()
	badan.sync_to_physics = false
	var k = CollisionShape3D.new()
	k.shape = BoxShape3D.new()
	k.shape.size = Vector3(2.0, 1.6, 3.8)
	k.position.y = 1.0
	badan.add_child(k)
	add_child(badan)
	geser()

func geser():
	var L := jalur.get_baked_length()
	var arah := 1.0 if lajur == 0 else -1.0
	position = jalur.sample_baked(fposmod(jarak * arah, L))
	look_at_from_position(position, jalur.sample_baked(fposmod((jarak + 1.0) * arah, L)))

func _physics_process(delta):
	var p: Vector3 = get_parent().pemain.position
	var depan := -global_basis.z
	var ke := p - position
	var target := 7.0
	var tepi := maxf(absf(p.x), absf(p.z))
	if tepi > 20.8 and tepi < 27.2 and Vector2(ke.x, ke.z).length() < 9.0 and depan.dot(ke) > -2.0:
		target = 0.0
	for m in get_tree().get_nodes_in_group("mobil%d" % lajur):   # antre, tidak menabrak
		var d: Vector3 = m.position - position
		if m != self and d.length() < 6.0 and depan.dot(d) > 0:
			target = 0.0
	laju = move_toward(laju, target, delta * (25.0 if target == 0.0 else 5.0))
	jarak += laju * delta
	for r in roda:
		r.rotate_x(-laju * delta / 0.48)
	geser()
