extends Node3D

const CAHAYA = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec4 warna : source_color;
uniform bool terkunci = false;
uniform bool selesai = false;
void fragment() {
	vec2 p = vec2((UV.x-.5)*4.9, (1.-UV.y)*5.9);
	float lengkung = length(vec2(p.x/2.45, max(p.y-3.35,0.)/2.5));
	if (lengkung > 1.) { discard; }
	vec2 q = vec2(p.x, p.y-3.);
	float waktu = selesai ? 0. : TIME;
	float pusar = sin(length(q)*7. - waktu*1.4 + atan(q.y,q.x)*2.);
	float alur = sin(p.y*6.5 - TIME*2.2 + sin(p.x*2.3+TIME)*.5);
	float tepi = smoothstep(.86,1.,lengkung);
	float titik = pow(max(0.,sin(p.x*36.+p.y*21.+sin(p.y*8.-TIME*.8))),22.);
	vec3 c = mix(warna.rgb*.26, warna.rgb, .42 + .18*pusar);
	c = mix(c, vec3(.85,.98,1.), tepi*.75 + titik*.23);
	ALBEDO = selesai ? warna.rgb*.45 : (terkunci ? mix(c,vec3(.23,.29,.35),.55) : c);
	ALPHA = selesai ? .30 : (terkunci ? .24 : .42 + tepi*.27 + alur*.035);
}
"""

func bangun(w, warna: Color, teks: String, jenis: int, terkunci: bool, tamat := false):
	name = "VisualPortal"
	set_meta("tamat",tamat)
	set_meta("terkunci",terkunci)
	set_meta("warna_map",warna)
	var aksen := warna.darkened(.45) if terkunci else warna.lightened(.2)
	# Bingkai emas menandai tamat; warna map tetap terlihat pada permukaannya.
	var juara := tamat
	var gading := Color("dce9e3")
	if juara:
		gading = Color("ffcf4d")
		aksen = Color("fff3a6")

	var logam := bahan(Color("263f50"))
	var putih := bahan(gading,juara)
	var pinggir := bahan(aksen, juara or not terkunci)
	var emas := bahan(Color("e6be78"),juara)
	balok(w, Vector3(0,-.04,0), Vector3(7.6,.16,2.45), logam)
	balok(w, Vector3(0,.055,0), Vector3(6.7,.05,2.05), putih)
	for sisi in [-1,1]:
		balok(w, Vector3(sisi*3.08,.26,0), Vector3(1.12,.48,1.45), logam)
		balok(w, Vector3(sisi*3.08,.57,0), Vector3(.82,.16,1.12), emas)
		balok(w, Vector3(sisi*3.02,2.05,0), Vector3(.63,3.15,.85), putih, true)
		balok(w, Vector3(sisi*3.02,2.05,.44), Vector3(.13,2.55,.035), pinggir)
	var jalur := PackedVector3Array([Vector3(-2.85,.35,0),Vector3(-2.85,3.4,0)])
	for i in range(1,25):
		var a := PI - PI * i / 24.0
		jalur.append(Vector3(cos(a)*2.85,3.4+sin(a)*2.65,0))
	jalur.append(Vector3(2.85,.35,0))
	pipa(jalur, .40, logam)
	pipa(jalur, .24, putih, .28)
	pipa(jalur, .075, pinggir, .52)
	var tirai := MeshInstance3D.new()
	tirai.name = "PermukaanCahaya"
	var lembar := QuadMesh.new()
	lembar.size = Vector2(4.9,5.9)
	tirai.mesh = lembar
	tirai.position = Vector3(0,3.02,0)
	var shader := ShaderMaterial.new()
	shader.shader = Shader.new()
	shader.shader.code = CAHAYA
	shader.set_shader_parameter("warna", warna)
	shader.set_shader_parameter("terkunci", terkunci)
	shader.set_shader_parameter("selesai", tamat)
	tirai.material_override = shader
	tirai.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tirai.add_to_group("visual_portal")
	add_child(tirai)
	for sisi in [-1,1]:
		for i in 3:
			var p := Vector3(sisi*(.52+i*.17),.10,.65-i*.22)
			var garis := balok(w,p,Vector3(.54,.025,.10),pinggir)
			garis.rotation.y = sisi * -.58
	var emblem := Node3D.new()
	add_child(emblem)
	emblem.position = Vector3(0,6.05,.5)
	var lencana := balok(w,Vector3.ZERO,Vector3(.82,.82,.16),emas,false,emblem)
	lencana.rotation.z = PI*.25
	lambang(w,emblem,jenis,pinggir)
	var papan := Label3D.new()
	add_child(papan)
	papan.text = teks
	papan.position = Vector3(0,7.05,0)
	papan.font_size = 42
	papan.pixel_size = .010
	papan.outline_size = 10
	papan.modulate = Color("d3d8de") if terkunci else Color("fff1d0")
	papan.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if not terkunci:
		partikel(aksen)
	if tamat:
		for y in [1.6,3.0,4.4]:
			balok(w,Vector3(0,y,.20),Vector3(4.9,.14,.22),emas,true)
		hias_tamat(papan, juara)

# Tiga bintang di atas gerbang, tulisan TAMAT, dan kilau emas yang turun.
func hias_tamat(papan: Label3D, juara: bool):
	papan.text += "\nSELESAI\nReset progres untuk bermain lagi"
	papan.position.y = 9.3
	papan.font_size = 36
	if juara: papan.modulate = Color("ffe27a")
	var emas := bahan(Color("ffd23f"), true)
	emas.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 3:
		var bintang := MeshInstance3D.new()
		bintang.mesh = mesh_bintang(.62 if i == 1 else .46)
		bintang.material_override = emas
		bintang.position = Vector3((i - 1) * 1.35, 7.45 if i == 1 else 7.15, .2)
		add_child(bintang)
		var putar := bintang.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		putar.tween_property(bintang, "rotation:y", 0.7, 1.2 + i * .15)
		putar.tween_property(bintang, "rotation:y", -0.7, 1.2 + i * .15)
	if not juara: return
	var kilau := CPUParticles3D.new()
	kilau.amount = 28
	kilau.lifetime = 2.6
	kilau.preprocess = 2.6
	kilau.position.y = 6.2
	kilau.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	kilau.emission_box_extents = Vector3(3.2, .2, .6)
	kilau.gravity = Vector3(0, -.8, 0)
	kilau.initial_velocity_max = .3
	kilau.visibility_range_end = 65
	var butir := mesh_bintang(.11)
	butir.surface_set_material(0, emas)
	kilau.mesh = butir
	add_child(kilau)

func mesh_bintang(r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		st.add_vertex(Vector3.ZERO)
		for j in [i, i + 1]:
			var a: float = PI / 2 + j * PI / 5
			st.add_vertex(Vector3(cos(a), sin(a), 0) * (r if j % 2 == 0 else r * .45))
	return st.commit()

func bahan(warna: Color, menyala := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = warna
	m.roughness = .65
	if menyala:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func balok(w, p: Vector3, ukuran: Vector3, m: Material, padat := false, induk: Node3D = self) -> MeshInstance3D:
	var n: MeshInstance3D = w.balok(p, ukuran, Color.WHITE, padat, induk)
	n.material_override = m
	return n

func pipa(jalur: PackedVector3Array, radius: float, m: Material, depan := 0.0):
	var permukaan := SurfaceTool.new()
	permukaan.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in jalur.size()-1:
		var sudut: Array[PackedVector3Array] = []
		for j in [i,i+1]:
			var arah := (jalur[mini(j+1,jalur.size()-1)]-jalur[maxi(0,j-1)]).normalized()
			var sisi := Vector3(-arah.y,arah.x,0)
			var ring := PackedVector3Array()
			for k in 8:
				var a := k*TAU/8.0
				ring.append(jalur[j]+Vector3(0,0,depan)+radius*(sisi*cos(a)+Vector3.BACK*sin(a)))
			sudut.append(ring)
		for k in 8:
			var v := [sudut[0][k],sudut[0][(k+1)%8],sudut[1][k],sudut[1][(k+1)%8]]
			for indeks in [0,1,2,1,3,2]:
				permukaan.add_vertex(v[indeks])
	permukaan.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = permukaan.commit()
	mesh.material_override = m
	mesh.add_to_group("visual_portal")
	add_child(mesh)

func lambang(w, induk: Node3D, jenis: int, m: Material):
	match jenis:
		1:
			for sisi in [-1,1]:
				var halaman := balok(w,Vector3(sisi*.15,0,.13),Vector3(.25,.40,.06),m,false,induk)
				halaman.rotation.y = sisi*.2
		2:
			for sisi in [-1,1]:
				var daun := balok(w,Vector3(sisi*.12,.08,.13),Vector3(.16,.36,.06),m,false,induk)
				daun.rotation.z = sisi*-.55
			balok(w,Vector3(0,-.15,.13),Vector3(.06,.25,.06),m,false,induk)
		3:
			var koin := MeshInstance3D.new()
			var bentuk := CylinderMesh.new()
			bentuk.top_radius = .23
			bentuk.bottom_radius = .23
			bentuk.height = .07
			bentuk.radial_segments = 12
			koin.mesh = bentuk
			koin.material_override = m
			koin.rotation.x = PI*.5
			koin.position.z = .14
			induk.add_child(koin)
		_:
			for sisi in [-1,1]:
				var kilat := balok(w,Vector3(sisi*.07,sisi*.11,.14),Vector3(.13,.30,.06),m,false,induk)
				kilat.rotation.z = -.55

func partikel(warna: Color):
	var p := CPUParticles3D.new()
	p.amount = 12
	p.lifetime = 3.0
	p.preprocess = 1.0
	p.position.y = .3
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(2.1,.1,.2)
	p.gravity = Vector3(0,.14,0)
	p.direction = Vector3.UP
	p.initial_velocity_min = .45
	p.initial_velocity_max = 1.05
	p.spread = 12
	p.visibility_range_end = 65
	var t := SphereMesh.new()
	t.radius = .045
	t.height = .09
	t.radial_segments = 4
	t.rings = 2
	t.material = bahan(warna,true)
	p.mesh = t
	add_child(p)
