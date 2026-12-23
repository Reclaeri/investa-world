extends AnimatableBody3D
# Kendaraan NPC mengikuti lintasan, berhenti jika pemain atau kendaraan lain di depan.
var lintasan: Curve3D
var jarak := 0.0
var laju := 0.0
const CEPAT = 9.0
var roda := []

func _ready():
	add_to_group("kendaraan")
	sync_to_physics = false

func _physics_process(delta: float):
	var depan := -global_basis.z
	var halangan: Array = get_tree().get_nodes_in_group("kendaraan")
	var p = get_parent().get("pemain")
	if p:
		halangan.append(p)
	var target := CEPAT
	for h in halangan:
		var v: Vector3 = h.global_position - global_position
		var maju := v.dot(depan)
		if h != self and maju > 0.0 and maju < 10.0 and (v - depan * maju).length() < 3.0:
			target = 0.0
	laju = move_toward(laju, target, delta * 14.0)
	var panjang := lintasan.get_baked_length()
	jarak = fposmod(jarak + laju * delta, panjang)
	for r in roda:
		r.rotate_x(-laju * delta / 0.6)
	position = lintasan.sample_baked(jarak)
	var arah := lintasan.sample_baked(fposmod(jarak + 2.0, panjang)) - position
	rotation.y = atan2(-arah.x, -arah.z)
