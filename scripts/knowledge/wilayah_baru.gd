extends "res://scripts/knowledge/kota.gd"
# Sungai di timur, tiga jembatan, dan desa di seberang.
const JEMBATAN = [-115.0, 0.0, 115.0]

func sungai_x(z: float) -> float:
	return 232.0 + sin(z * 0.022) * 14.0

func jarak_sungai(p: Vector2) -> float:
	return absf(p.x - sungai_x(p.y))

func dalam_air(x: float, z: float) -> bool:
	return jarak_sungai(Vector2(x, z)) < 21.0

func tinggi(x: float, z: float) -> float:
	var h := super.tinggi(x, z)
	var d := jarak_sungai(Vector2(x, z))
	return lerpf(minf(h, -3.6), h, smoothstep(9.0, 22.0, d))

func warna_tanah(x: float, z: float, h: float) -> Color:
	if jarak_sungai(Vector2(x, z)) < 19.0:
		return Color("cdb78a")
	return super.warna_tanah(x, z, h)

func jarak_datar(p: Vector2) -> float:
	var d := super.jarak_datar(p)
	for z in JEMBATAN:
		d = minf(d, Geometry2D.get_closest_point_to_segment(p, Vector2(108, z), Vector2(285, z)).distance_to(p) - 9.0)
	return minf(d, Geometry2D.get_closest_point_to_segment(p, Vector2(282, -80), Vector2(282, 100)).distance_to(p) - 18.0)

func boleh_rumput(p: Vector2) -> bool:
	if jarak_sungai(p) < 23.0:
		return false
	for z in JEMBATAN:
		if absf(p.y - z) < 8.0 and p.x > 108.0:
			return false
	return super.boleh_rumput(p)

func titik(jarak_min: float) -> Vector3:
	for i in 20:
		var p := super.titik(jarak_min)
		if jarak_sungai(Vector2(p.x, p.z)) > 20.0:
			return p
	return Vector3(-290, tinggi(-290, 0), 0)

func jembatan(z: float):
	var tengah := sungai_x(z)
	for i in 16:
		var x0 := -24.0 + i * 3.0
		var y0 := 1.6 * (1.0 - pow(x0 / 24.0, 2))
		var y1 := 1.6 * (1.0 - pow((x0 + 3.0) / 24.0, 2))
		var sudut := atan2(y1 - y0, 3.0)
		var p := Vector3(tengah + x0 + 1.5, (y0 + y1) / 2 - 0.2, z)
		for d in [[Vector3(3.1, 0.45, 11.6), Vector3.ZERO, Color("b98556"), true], [Vector3(3.1, 0.25, 0.3), Vector3(0, 1.4, 5.7), Color("8a5a34"), true],
				[Vector3(3.1, 0.25, 0.3), Vector3(0, 1.4, -5.7), Color("8a5a34"), true], [Vector3(0.3, 1.4, 0.3), Vector3(0, 0.8, 5.7), Color("8a5a34"), false],
				[Vector3(0.3, 1.4, 0.3), Vector3(0, 0.8, -5.7), Color("8a5a34"), false]]:
			var m := b(p + d[1], d[0], d[2], d[3])
			m.rotation.z = sudut
	for x in [-10.0, 10.0]:
		for s in [-4.2, 4.2]:
			silinder(Vector3(tengah + x, -1.4, z + s), 0.6, 4.6, BATU)

func pulau():
	super.pulau()
	var awal := w.get_child_count()
	for n in 3:
		var z: float = JEMBATAN[n]
		var tengah := sungai_x(z)
		jembatan(z)
		aspal(Vector2(108, z), Vector2(tengah - 23.5, z))
		aspal(Vector2(tengah + 23.5, z), Vector2(282, z))
	aspal(Vector2(282, -120.5), Vector2(282, 120.5))
	for z in [-65, -40, -18, 20, 45, 72]:
		rumah(Vector3(296, 0, z), 9, 6, 9)
		lampu(Vector3(276, 0, z + 9))
	if w.is_inside_tree():
		Optimasi.gabung(w, awal)

func bangun():
	super.bangun()
	if w.is_inside_tree():
		w.add_child.call_deferred(load("res://scripts/inti/grafik.gd").new())

# aspal dan marka yang sama dengan jalan lingkar
func aspal(a: Vector2, z: Vector2):
	var m := (a + z) / 2
	var datar := absf(z.x - a.x) > absf(z.y - a.y)
	var n := a.distance_to(z)
	b(Vector3(m.x, 0.002, m.y), Vector3(n, 0.07, 11) if datar else Vector3(11, 0.07, n), ASPAL)
	for i in int(n / 8.0):
		var q := a.move_toward(z, i * 8.0 + 4.0)
		b(Vector3(q.x, 0.047, q.y), Vector3(3, 0.02, 0.3) if datar else Vector3(0.3, 0.02, 3), Color.WHITE)

func ruas_jalan() -> Array:
	var r := super.ruas_jalan()
	for z in JEMBATAN:
		r.append([Vector2(108, z), Vector2(282, z), 5.5])
	r.append([Vector2(282, -115), Vector2(282, 115), 5.5])
	return r

func di_sungai(q: Vector2) -> bool:
	return jarak_sungai(q) < 25.0
