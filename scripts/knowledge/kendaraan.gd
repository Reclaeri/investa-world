extends AnimatableBody3D
# Kendaraan NPC mengikuti lintasan, berhenti jika pemain atau kendaraan lain di depan.
var lintasan: Curve3D
var jarak := 0.0
var laju := 0.0
const CEPAT = 9.0
var roda := []
var dari := 0
var ke := 1
var tunggu := 0.0
static var frame_kendaraan := -1
static var daftar_kendaraan: Array = []
# persimpangan dan sambungan jalan
const SIMPUL = [Vector2(-108,-115), Vector2(108,-115), Vector2(108,0), Vector2(108,115), Vector2(-108,115),
	Vector2(282,-115), Vector2(282,0), Vector2(282,115)]
const SAMBUNG = [[1,4], [0,2,5], [1,3,6], [2,4,7], [3,0], [1,6], [5,2,7], [6,3]]

static func titik_jalur(a: int, z: int, ujung: bool) -> Vector3:
	var d: Vector2 = (SIMPUL[z] - SIMPUL[a]).normalized()
	var p: Vector2 = (SIMPUL[z] - d * 8.0) if ujung else (SIMPUL[a] + d * 8.0)
	p += Vector2(-d.y, d.x) * 2.7
	return Vector3(p.x, 0.02, p.y)

static func ruas(a: int, z: int) -> Curve3D:
	var c := Curve3D.new()
	c.add_point(titik_jalur(a, z, false))
	c.add_point(titik_jalur(a, z, true))
	c.set_meta("dari", a)
	c.set_meta("ke", z)
	return c

# di persimpangan pilih arah acak (tanpa putar balik)
func lanjut():
	var pilihan: Array = SAMBUNG[ke].filter(func(i): return i != dari)
	var baru: int = pilihan[randi() % pilihan.size()]
	var lama: Vector2 = (SIMPUL[ke] - SIMPUL[dari]).normalized()
	var arah: Vector2 = (SIMPUL[baru] - SIMPUL[ke]).normalized()
	var c := Curve3D.new()
	c.add_point(titik_jalur(dari, ke, true), Vector3.ZERO, Vector3(lama.x, 0, lama.y) * 6.0)
	c.add_point(titik_jalur(ke, baru, false), -Vector3(arah.x, 0, arah.y) * 6.0)
	c.add_point(titik_jalur(ke, baru, true))
	lintasan = c
	dari = ke
	ke = baru

# naik mengikuti lengkung jembatan
func tinggi_jalan(p: Vector3) -> float:
	var x := p.x - (232.0 + sin(p.z * 0.022) * 14.0)
	return 0.02 + (1.6 * (1.0 - pow(x / 24.0, 2)) if absf(x) < 24.0 else 0.0)

func _ready():
	add_to_group("kendaraan")
	sync_to_physics = false
	dari = lintasan.get_meta("dari")
	ke = lintasan.get_meta("ke")

func _physics_process(delta: float):
	var depan := -global_basis.z
	# Ambil daftar grup sekali per physics frame, bukan sekali per kendaraan.
	var frame := Engine.get_physics_frames()
	if frame != frame_kendaraan:
		frame_kendaraan = frame
		daftar_kendaraan = get_tree().get_nodes_in_group("kendaraan")
	var p = get_parent().get("pemain")
	var target := CEPAT
	for h in daftar_kendaraan:
		if h == self or not is_instance_valid(h) or not h.is_inside_tree():
			continue
		if di_depan(h.global_position, depan, 10.0):
			target = 0.0
			break
	var dekat_pemain: bool = p != null and p.global_position.distance_squared_to(global_position) < 14.0 * 14.0
	if p != null and (di_depan(p.global_position, depan, 12.0) or p.global_position.distance_squared_to(global_position) < 4.0 * 4.0):
		target = 0.0
	# Timeout kemacetan tidak boleh mengabaikan pemain di dekat kendaraan.
	tunggu = tunggu + delta if target == 0.0 else 0.0
	if tunggu > 4.0 and not dekat_pemain:
		target = CEPAT
		if tunggu > 6.0:
			tunggu = 0.0
	laju = move_toward(laju, target, delta * 14.0)
	jarak += laju * delta
	if jarak >= lintasan.get_baked_length():
		jarak -= lintasan.get_baked_length()
		lanjut()
	for r in roda:
		r.rotate_x(-laju * delta / 0.6)
	var pos := lintasan.sample_baked(jarak)
	var arah := lintasan.sample_baked(minf(jarak + 1.5, lintasan.get_baked_length())) - pos
	pos.y = tinggi_jalan(pos)
	position = pos
	if arah.length() > 0.05:
		rotation.y = atan2(-arah.x, -arah.z)


func di_depan(pos: Vector3, depan: Vector3, batas: float) -> bool:
	var v := pos - global_position
	if v.length_squared() >= batas * batas + 9.0:
		return false
	var maju := v.dot(depan)
	return maju > 0.0 and maju < batas and (v - depan * maju).length_squared() < 9.0
