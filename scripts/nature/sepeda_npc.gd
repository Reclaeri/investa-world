extends Node3D

var rute := Curve2D.new()
var roda: Array[Node3D] = []
var kaki: Array[MeshInstance3D] = []
var jarak := 0.0
var laju := 5.0
var tanah: Callable
const JARI := .36

func bangun(dunia, jalur: PackedVector2Array, posisi_awal: float, kecepatan: float, warna: String):
	tanah = dunia.tinggi_jalur_sepeda
	laju = kecepatan
	for i in jalur.size():
		var sebelumnya := jalur[posmod(i-1,jalur.size())]
		var kini := jalur[i]
		var berikut := jalur[(i+1)%jalur.size()]
		var sebelum_belok := kini.move_toward(sebelumnya,1.7)
		var sesudah_belok := kini.move_toward(berikut,1.7)
		var masuk := (kini-sebelum_belok)*.67
		var keluar := (kini-sesudah_belok)*.67
		rute.add_point(sebelum_belok,Vector2.ZERO,masuk)
		rute.add_point(sesudah_belok,keluar)
	rute.add_point(rute.get_point_position(0),Vector2.ZERO,rute.get_point_out(0))
	rute.bake_interval = .24
	jarak = rute.get_baked_length()*posisi_awal
	for z in [-.65,.68]:
		var pivot := Node3D.new()
		add_child(pivot)
		pivot.position = Vector3(0,JARI,z)
		roda.append(pivot)
		var ban := TorusMesh.new()
		ban.inner_radius = .29
		ban.outer_radius = JARI
		ban.rings = 14
		ban.ring_segments = 8
		var karet := model(ban,Vector3.ZERO,"182931",pivot)
		karet.rotation.z = PI*.5
		for i in 4:
			var jari := dunia.b(Vector3.ZERO,Vector3(.018,.59,.018),"a7b7ba",false,pivot) as MeshInstance3D
			jari.rotation.x = PI*i/4.0
	var pedal := Vector3(0,.48,-.03)
	var jok := Vector3(0,.97,-.36)
	var kemudi := Vector3(0,.97,.47)
	for pasangan in [[pedal,jok],[pedal,kemudi],[jok,kemudi],[jok,Vector3(0,.36,-.65)],[pedal,Vector3(0,.36,-.65)],[kemudi,Vector3(0,.36,.68)]]:
		var batang := dunia.b(Vector3.ZERO,Vector3.ONE,warna,false,self) as MeshInstance3D
		atur_batang(batang,pasangan[0],pasangan[1],.064)
	dunia.b(jok+Vector3.UP*.035,Vector3(.28,.085,.34),"293737",false,self)
	var stang := Vector3(0,1.17,.45)
	dunia.b(stang,Vector3(.55,.05,.07),"30424c",false,self)
	var leher := dunia.b(Vector3.ZERO,Vector3.ONE,warna,false,self) as MeshInstance3D
	atur_batang(leher,kemudi,stang,.064)
	dunia.bulat(Vector3(0,1.32,-.19),Vector3(.45,.68,.34),warna,self).rotation.x = .42
	dunia.bulat(Vector3(0,1.74,-.03),Vector3(.32,.34,.31),"bd8962",self)
	dunia.bulat(Vector3(0,1.85,-.058),Vector3(.39,.22,.36),"e3be70",self)
	for sisi in [-1,1]:
		var lengan := dunia.b(Vector3.ZERO,Vector3.ONE,warna,false,self) as MeshInstance3D
		atur_batang(lengan,Vector3(sisi*.19,1.47,-.1),stang+Vector3(sisi*.22,0,0),.10)
		for i in 2:
			kaki.append(dunia.b(Vector3.ZERO,Vector3.ONE,"354859",false,self))
	for anak in find_children("*","GeometryInstance3D",true,false):
		anak.visibility_range_end = 100.0
	perbarui(0.0)

func model(mesh: Mesh, p: Vector3, warna: String, induk: Node3D) -> MeshInstance3D:
	var bentuk := MeshInstance3D.new()
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = Color(warna)
	bentuk.mesh = mesh
	bentuk.material_override = bahan
	induk.add_child(bentuk)
	bentuk.position = p
	return bentuk

func atur_batang(batang: MeshInstance3D, a: Vector3, b: Vector3, tebal: float):
	var arah := b-a
	batang.position = (a+b)*.5
	batang.rotation.x = atan2(arah.z,arah.y)
	batang.scale = Vector3(tebal,arah.length(),tebal)

func perbarui(delta: float):
	var panjang := rute.get_baked_length()
	jarak = fposmod(jarak + delta*laju,panjang)
	var p := rute.sample_baked(jarak)
	var q := rute.sample_baked(fposmod(jarak+.3,panjang))
	position = Vector3(p.x,tanah.call(p),p.y)
	rotation.y = atan2(q.x-p.x,q.y-p.y)
	for ban in roda:
		ban.rotate_x(delta*laju/JARI)
	for i in 2:
		var fase := jarak*2.7+i*PI
		var x := -.16 if i == 0 else .16
		var paha := Vector3(x,.99,-.29)
		var lutut := Vector3(x,.68+cos(fase)*.12,.11)
		var telapak := Vector3(x,.48+cos(fase)*.16,-.03+sin(fase)*.16)
		atur_batang(kaki[i*2],paha,lutut,.112)
		atur_batang(kaki[i*2+1],lutut,telapak,.095)
