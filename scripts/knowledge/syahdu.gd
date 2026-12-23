extends "res://scripts/knowledge/pulau_taman.gd"
# Suasana sore yang tenang, aspal bertekstur, dan kendaraan lebih realistis.

const ASPAL_KODE := """shader_type spatial;
varying vec3 pw;
float acak(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float bising(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(acak(i),acak(i+vec2(1,0)),f.x), mix(acak(i+vec2(0,1)),acak(i+vec2(1,1)),f.x), f.y); }
void vertex(){ pw=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	bool samping = abs(abs(pw.x)-108.0) < 5.6 && abs(pw.z) < 115.0;
	float lintang = samping ? abs(pw.x)-108.0 : abs(pw.z)-115.0;
	float halus = clamp(1.0 - length(fwidth(pw.xz))*5.0, 0.0, 1.0);
	float butir = (acak(floor(pw.xz*14.0))-0.5)*halus;
	float c = 0.17 + butir*0.13 + (bising(pw.xz*0.25)-0.5)*0.07;
	c -= smoothstep(0.55,0.0,abs(abs(abs(lintang)-2.7)-1.25)) * 0.035;      // bekas ban
	c -= smoothstep(0.025,0.0,abs(bising(pw.xz*0.55)-0.5)) * smoothstep(0.55,0.75,bising(pw.xz*0.09)) * 0.09; // retak
	vec3 warna = vec3(c, c*1.01, c*1.05);
	warna = mix(warna, vec3(0.72,0.56,0.18)*(0.9+butir), step(abs(abs(lintang)-5.0),0.11)); // garis tepi
	ALBEDO = warna;
	ROUGHNESS = 0.82 + butir*0.2;
	NORMAL_MAP = vec3(0.5+butir*0.45, 0.5+(acak(floor(pw.xz*14.0)+7.0)-0.5)*0.45*halus, 1.0);
}"""
const CAT_KODE := """shader_type spatial;
uniform vec3 warna : source_color;
uniform float pantul;
uniform float terang = 1.0;
varying vec3 nw; varying vec3 arah;
void vertex(){ nw=(MODEL_MATRIX*vec4(NORMAL,0.0)).xyz; arah=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz - CAMERA_POSITION_WORLD; }
void fragment(){
	vec3 n = normalize(nw); vec3 v = normalize(arah); vec3 r = reflect(v, n);
	vec3 lingkungan = mix(vec3(0.05,0.05,0.06), vec3(0.85,0.78,0.75), smoothstep(-0.1,0.25,r.y));
	lingkungan = mix(lingkungan, vec3(0.25,0.42,0.7), smoothstep(0.25,0.9,r.y));
	float tepi = pow(1.0 - clamp(dot(-v,n),0.0,1.0), 4.0);
	ALBEDO = warna;
	ROUGHNESS = 0.2; SPECULAR = 0.8;
	EMISSION = lingkungan * (pantul + tepi*0.45) * terang;
}"""

var bahan_aspal: ShaderMaterial
var shader_cat := Shader.new()
var simpanan := {}

func b(p: Vector3, s: Vector3, c: Color, padat := false) -> Node3D:
	var n := super.b(p, s, c, padat)
	if c == ASPAL:
		if bahan_aspal == null:
			bahan_aspal = ShaderMaterial.new()
			bahan_aspal.shader = Shader.new()
			bahan_aspal.shader.code = ASPAL_KODE
		n.material_override = bahan_aspal
	return n

func cat(c: Color, pantul: float) -> ShaderMaterial:
	var kunci := "%s%s" % [c, pantul]
	if not simpanan.has(kunci):
		shader_cat.code = CAT_KODE
		var m := ShaderMaterial.new()
		m.shader = shader_cat
		m.set_shader_parameter("warna", c)
		m.set_shader_parameter("pantul", pantul)
		simpanan[kunci] = m
	return simpanan[kunci]

# Bentuk samping (z, y) ditebalkan selebar "lebar" dengan tepi membulat (chamfer).
func ekstrusi(induk: Node3D, bentuk: PackedVector2Array, lebar: float, bahan: Material, tumpul := 0.14):
	var tengah := Vector2.ZERO
	for p in bentuk:
		tengah += p / bentuk.size()
	var lapis := []
	for d in [[-lebar / 2, tumpul], [-lebar / 2 + tumpul, 0.0], [lebar / 2 - tumpul, 0.0], [lebar / 2, tumpul]]:
		var cincin := PackedVector3Array()
		for p in bentuk:
			var q := p.move_toward(tengah, d[1])
			cincin.append(Vector3(d[0], q.y, q.x))
		lapis.append(cincin)
	var v := PackedVector3Array()
	var nor := PackedVector3Array()
	var segitiga := func(a: Vector3, c: Vector3, d: Vector3, luar: Vector3):
		var n := (c - a).cross(d - a).normalized()
		if n.dot(luar) > 0.0:
			v.append_array([a, d, c])
		else:
			v.append_array([a, c, d])
			n = -n
		for i in 3:
			nor.append(n)
	var luas := 0.0
	for i in bentuk.size():
		luas += bentuk[i].cross(bentuk[(i + 1) % bentuk.size()])
	for i in bentuk.size():
		var j := (i + 1) % bentuk.size()
		var tepi := bentuk[j] - bentuk[i]
		var keluar := Vector2(tepi.y, -tepi.x).normalized() * signf(luas)
		for k in 3:
			var luar := Vector3((k - 1) * 0.7, keluar.y, keluar.x)
			segitiga.call(lapis[k][i], lapis[k][j], lapis[k + 1][j], luar)
			segitiga.call(lapis[k][i], lapis[k + 1][j], lapis[k + 1][i], luar)
	var idx := Geometry2D.triangulate_polygon(bentuk)
	for s in [[0, -1.0], [3, 1.0]]:
		for i in range(0, idx.size(), 3):
			segitiga.call(lapis[s[0]][idx[i]], lapis[s[0]][idx[i + 1]], lapis[s[0]][idx[i + 2]], Vector3(s[1], 0, 0))
	var uv := PackedVector2Array()
	uv.resize(v.size())
	var urut := PackedInt32Array()
	for i in v.size():
		urut.append(i)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = nor
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = urut
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = bahan
	induk.add_child(m)

# garis bawah bodi dari belakang ke depan, melengkung di atas roda
func bawah(p: float, z_roda: float) -> Array:
	var r := [Vector2(p / 2, 0.55)]
	for z in [z_roda, -z_roda]:
		for i in 7:
			var a := i * PI / 6
			r.append(Vector2(z + cos(a) * 0.74, 0.55 + sin(a) * 0.74))
	r.append(Vector2(-p / 2, 0.55))
	return r

func silinder_mobil(induk: Node3D, pos: Vector3, r: float, tebal: float, bahan_c: Color):
	var m: Node3D = w.balok(pos, Vector3.ONE, bahan_c, false, induk)
	var s := CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = tebal
	s.radial_segments = 16
	s.rings = 0
	m.mesh = s
	m.rotation.z = PI / 2

func kendaraan(jalur: Curve3D, jarak: float, jenis: int, c: Color):
	var n = load("res://scripts/knowledge/kendaraan.gd").new()
	n.lintasan = jalur
	n.jarak = jarak
	n.position = jalur.sample_baked(jarak)
	var arah: Vector3 = jalur.sample_baked(jarak + 2.0) - n.position
	n.rotation.y = atan2(-arah.x, -arah.z)
	w.add_child(n)
	var warna := Color.from_hsv(c.h, c.s * 0.85, c.v * 0.72)
	var bodi := cat(warna, 0.07)
	var kaca := cat(Color("0d141d"), 0.3)
	var gelap := Color("15171c")
	var krom := Color("b9bec8")
	var p: float = [4.8, 7.8, 6.6][jenis]
	var zr := p * 0.31
	var q := func(s: Vector3, pos: Vector3, wr: Color) -> Node3D:
		return w.balok(pos, s, wr, false, n)
	var bentuk := func(titik2: Array, lebar: float, bahan: Material, tumpul := 0.14):
		ekstrusi(n, PackedVector2Array(titik2), lebar, bahan, tumpul)
	var h := p / 2
	if jenis == 0:
		bentuk.call(bawah(p, zr) + [Vector2(-h, 1.05), Vector2(-h + 0.3, 1.32), Vector2(-1.0, 1.52), Vector2(1.8, 1.6), Vector2(h, 1.45)], 2.5, bodi)
		bentuk.call([Vector2(-1.05, 1.5), Vector2(-0.2, 2.3), Vector2(1.1, 2.33), Vector2(1.95, 1.56)], 2.2, kaca, 0.1)
		bentuk.call([Vector2(-0.3, 2.26), Vector2(0.0, 2.42), Vector2(1.0, 2.44), Vector2(1.25, 2.28)], 2.24, bodi, 0.07)
		for x in [-1.1, 1.1]:
			q.call(Vector3(0.06, 0.82, 0.14), Vector3(x, 1.9, 0.45), warna.darkened(0.4))
	elif jenis == 1:
		bentuk.call(bawah(p, zr) + [Vector2(-h, 1.7), Vector2(h, 1.7)], 2.6, bodi)
		bentuk.call([Vector2(-h + 0.02, 1.68), Vector2(-h + 0.3, 3.0), Vector2(h - 0.1, 3.0), Vector2(h - 0.03, 1.68)], 2.5, kaca, 0.1)
		bentuk.call([Vector2(-h + 0.25, 2.98), Vector2(-h + 0.6, 3.4), Vector2(h - 0.4, 3.4), Vector2(h - 0.05, 2.98)], 2.6, bodi, 0.2)
		for i in 5:
			q.call(Vector3(2.54, 1.32, 0.12), Vector3(0, 2.34, -h + 1.4 + i * (p - 1.8) / 4), gelap)
		q.call(Vector3(2.63, 0.1, p - 0.4), Vector3(0, 1.45, 0), Color("e8e4da"))
		for x in [-1.31, 1.31]:
			q.call(Vector3(0.03, 1.9, 0.9), Vector3(x, 1.6, -2.0), gelap)
	else:
		bentuk.call(bawah(p, zr) + [Vector2(-h, 1.25), Vector2(h, 1.25)], 2.4, cat(Color("23262d"), 0.02))
		bentuk.call([Vector2(-h, 1.2), Vector2(-h, 2.1), Vector2(-h + 0.45, 3.15), Vector2(-1.35, 3.2), Vector2(-1.35, 1.2)], 2.55, bodi, 0.18)
		bentuk.call([Vector2(-h + 0.01, 2.12), Vector2(-h + 0.4, 3.0), Vector2(-1.9, 3.02), Vector2(-1.9, 2.12)], 2.6, kaca, 0.05)
		bentuk.call([Vector2(-1.15, 1.35), Vector2(-1.15, 3.9), Vector2(h, 3.9), Vector2(h, 1.35)], 2.7, cat(Color("cfc9bc"), 0.03), 0.1)
		for i in 6:
			q.call(Vector3(2.74, 2.4, 0.05), Vector3(0, 2.62, -0.7 + i * 0.7), Color("b8b2a5"))
	# gril, bemper, plat, lampu, spion, sopir
	for i in 3:
		q.call(Vector3(0.9, 0.05, 0.04), Vector3(0, 0.86 + i * 0.11, -h - 0.01), krom)
	for s in [-1.0, 1.0]:
		bentuk.call([Vector2(s * (h - 0.15), 0.5), Vector2(s * (h + 0.14), 0.55), Vector2(s * (h + 0.14), 0.82), Vector2(s * (h - 0.15), 0.86)], 2.56, cat(Color("1b1d23"), 0.03), 0.08)
		q.call(Vector3(0.75, 0.22, 0.03), Vector3(0, 0.67, s * (h + 0.16)), Color("e9e9e4"))
		for x in [-0.82, 0.82]:
			var l: Node3D = q.call(Vector3(0.48, 0.2, 0.06), Vector3(x, 1.05, s * (h + 0.01)), Color("fff2c8") if s < 0 else Color("a8161c"))
			if s < 0:
				l.material_override = lampu_bahan
	var z_spion: float = [-0.85, -h + 0.45, -h + 0.5][jenis]
	for x in [-1.45, 1.45]:
		q.call(Vector3(0.24, 0.24, 0.14), Vector3(x, 1.75 if jenis == 0 else 2.2, z_spion), gelap)
	for x in [-1.22, 1.22]:
		for z in [-zr, zr]:
			var roda := Node3D.new()
			roda.position = Vector3(x, 0.6, z)
			n.add_child(roda)
			silinder_mobil(roda, Vector3.ZERO, 0.62, 0.42, Color("101114"))
			silinder_mobil(roda, Vector3(signf(x) * 0.2, 0, 0), 0.4, 0.05, krom)
			silinder_mobil(roda, Vector3(signf(x) * 0.23, 0, 0), 0.3, 0.02, Color("4a4f58"))
			for k in 5:
				var jari: Node3D = w.balok(Vector3(signf(x) * 0.25, 0, 0), Vector3(0.03, 0.09, 0.68), krom, false, roda)
				jari.rotation.x = k * PI / 5
			silinder_mobil(roda, Vector3(signf(x) * 0.27, 0, 0), 0.11, 0.03, krom)
			Optimasi.gabung(roda, 0, 0.0)
			n.roda.append(roda)
	Optimasi.gabung(n, 0, 0.0)
	for m in n.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 170.0
	var kotak := CollisionShape3D.new()
	kotak.shape = BoxShape3D.new()
	kotak.shape.size = Vector3(2.8, 3.0, p)
	kotak.position.y = 1.6
	n.add_child(kotak)

func pulau():
	super.pulau()
	var jam = w.get_node("Waktu")
	jam.cat_bahan = simpanan.values()
	if w.is_inside_tree():
		w.add_child(load("res://scripts/knowledge/suasana.gd").new())
