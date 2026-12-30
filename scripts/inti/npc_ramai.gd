extends Node3D
# NPC tambahan: pejalan di jalan map, pemain bola/basket, pelari, dan anak di ayunan.
const Warga = preload("res://scripts/inti/model_warga.gd")
const ANAK = [Warga.ROOT + "Anak_Sekolah_Cowok_Pixel.glb", Warga.ROOT + "Anak_Sekolah_Cewek_Pixel.glb"]

var w
var taman
var pejalan: Array = []
var pemain_bola: Array = []
var pelari: Array = []

func _ready():
	await get_tree().physics_frame
	await get_tree().physics_frame
	var r := RandomNumberGenerator.new()
	r.seed = 33
	var kota: bool = w.lokasi == 4
	var jalan: Array = w.dunia.jelajah.UTAMA if kota else w.JALAN
	for i in (8 if w.desa_ringan else 22):
		var s: Array = jalan[i % jalan.size()]
		var geser := Vector2(s[2] - s[0], s[3] - s[1]).normalized().orthogonal() * r.randf_range(-1.2, 1.2)
		var a := Vector3(s[0] + geser.x, 0, s[1] + geser.y)
		var b := Vector3(s[2] + geser.x, 0, s[3] + geser.y)
		var n := buat(a.lerp(b, r.randf()), i, i % 3 == 0, true)
		pejalan.append({"n": n, "a": a, "b": b, "laju": r.randf_range(1.2, 2.2), "diam": false})
	if kota: isi_kota(taman.KOTA)
	else: isi_desa(taman.DESA)

func buat(p: Vector3, nomor: int, anak: bool, jalan := false) -> Node3D:
	var n := Node3D.new()
	n.position = p
	add_child(n)
	var path: String = ANAK[nomor % 2] if anak else Warga.MODEL[nomor % Warga.MODEL.size()]
	Warga.pasang_aset(n, path, 1.0, jalan)
	return n

func gerak_anim(n: Node3D, jalan: bool):
	var model := n.get_node_or_null("ModelNPC")
	if model: Warga.atur_animasi(model, jalan)

func isi_desa(c: Vector3):
	var lap := c + Vector3(16, 0.05, 9)
	for i in 6:
		var n := buat(lap + Vector3(-11 + i % 3 * 3 if i < 3 else 5 + i % 3 * 3, 0, -6 + i % 3 * 6), i, true)
		pemain_bola.append({"n": n, "rumah": n.position, "tim": 1.0 if i < 3 else -1.0, "tunggu": 0.0, "pusat": lap, "batas": Vector2(15, 10), "aktif": false})
	for i in 4:
		buat(lap + Vector3(-9 + i * 6, 0, 13), i + 2, i % 2 == 0).rotation.y = PI
	buat(c + Vector3(-24, 4.0, -12), 1, true)
	for i in taman.ayunan.size():
		var n := buat(Vector3.ZERO, i, true)
		n.reparent(taman.ayunan[i], false)
		n.position = Vector3(0, -5.45, 0)
		for anim in n.get_node("ModelNPC").get_children():
			if "mode" in anim: anim.mode = "ayun"

func isi_kota(c: Vector3):
	var lap := c + Vector3(29, 0.1, -12)
	for i in 4:
		var n := buat(lap + Vector3(-6 if i < 2 else 6, 0, -3 + i % 2 * 6), i, i % 2 == 0)
		pemain_bola.append({"n": n, "rumah": n.position, "tim": 1.0 if i < 2 else -1.0, "tunggu": 0.0, "pusat": lap, "batas": Vector2(10, 7), "aktif": false})
	for i in 6:
		var n := buat(c, i, i % 3 == 0, true)
		pelari.append({"n": n, "a": TAU * i / 6.0, "lajur": -1.8 + i % 3 * 1.8, "laju": 0.22 + i % 4 * 0.025, "pusat": c + Vector3(-11, 0.12, 0)})
	for i in 4:
		buat(c + Vector3(20 + i * 6, 0.05, 19), i + 1, false).rotation.y = PI

func maju(n: Node3D, tujuan: Vector3, laju: float, delta: float) -> bool:
	var arah := tujuan - n.position
	arah.y = 0
	if arah.length() < 0.25: return true
	n.position += arah.normalized() * minf(laju * delta, arah.length())
	n.rotation.y = lerp_angle(n.rotation.y, atan2(arah.x, arah.z), minf(delta * 8.0, 1.0))
	return false

func _physics_process(delta: float):
	var kamera := get_viewport().get_camera_3d()
	if not kamera: return
	var ruang := get_world_3d().direct_space_state
	for d in pejalan:
		var n: Node3D = d.n
		if n.position.distance_squared_to(kamera.global_position) > 8100.0: continue
		var diam: bool = n.position.distance_to(w.pemain.global_position) < 1.6
		if diam != d.diam:
			d.diam = diam
			gerak_anim(n, not diam)
		if diam: continue
		if maju(n, d.b, d.laju, delta):
			var tukar = d.a
			d.a = d.b
			d.b = tukar
		var q := PhysicsRayQueryParameters3D.create(n.position + Vector3.UP * 1.5, n.position + Vector3.DOWN * 4.0)
		q.exclude = [w.pemain.get_rid()]
		q.collision_mask = 1
		var kena := ruang.intersect_ray(q)
		if kena: n.position.y = kena.position.y
	for d in pelari:
		d.a += d.laju * delta
		var r: float = 15.0 + d.lajur
		var p: Vector3 = d.pusat + Vector3(signf(cos(d.a)) * 10.0 + cos(d.a) * r, 0, sin(d.a) * r)
		maju(d.n, p, 7.0, delta)
	if taman.bola and not pemain_bola.is_empty(): main_bola(delta)

# Pemain terdekat tiap tim mengejar bola, yang lain menjaga posisi.
func main_bola(delta: float):
	var bola: RigidBody3D = taman.bola
	var terdekat := {}
	for d in pemain_bola:
		var jarak: float = d.n.position.distance_to(bola.position)
		if not terdekat.has(d.tim) or jarak < terdekat[d.tim][0]: terdekat[d.tim] = [jarak, d]
	for d in pemain_bola:
		var n: Node3D = d.n
		d.tunggu -= delta
		var kejar: bool = terdekat[d.tim][1] == d
		var tujuan: Vector3 = bola.position if kejar else d.rumah + (bola.position - d.pusat) * 0.3
		tujuan.x = clampf(tujuan.x, d.pusat.x - d.batas.x, d.pusat.x + d.batas.x)
		tujuan.z = clampf(tujuan.z, d.pusat.z - d.batas.y, d.pusat.z + d.batas.y)
		tujuan.y = d.pusat.y
		var sampai := maju(n, tujuan, 3.6 if kejar else 2.0, delta)
		if sampai == d.aktif:
			d.aktif = not sampai
			gerak_anim(n, d.aktif)
		if kejar and d.tunggu <= 0.0 and Vector2(n.position.x - bola.position.x, n.position.z - bola.position.z).length() < 1.0 and bola.position.y < 2.5:
			d.tunggu = 1.2
			var arah: Vector3 = d.pusat + Vector3(d.tim * d.batas.x, 0, randf_range(-3, 3)) - bola.position
			arah.y = 0
			bola.linear_velocity = arah.normalized() * randf_range(5, 9) + Vector3.UP * (6.0 if w.lokasi == 4 else 2.0)
	var selisih := bola.position - (pemain_bola[0].pusat as Vector3)
	if absf(selisih.x) > pemain_bola[0].batas.x + 1.5 or absf(selisih.z) > pemain_bola[0].batas.y + 1.5:
		bola.position = taman.awal_bola
		bola.linear_velocity = Vector3.ZERO
