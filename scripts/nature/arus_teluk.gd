extends RefCounted

const LEBAR := 3.4
const TINGGI_AIR := -.19
const AREA := Rect2(-273,-34,283,68)
const JANGKAUAN_TEPI := 4.0
const JALUR := [
	Vector2(-215,-10), Vector2(-198,-13), Vector2(-177,-18), Vector2(-158,-22),
	Vector2(-141,-17), Vector2(-122,-10), Vector2(-104,-3), Vector2(-89,6),
	Vector2(-74,10), Vector2(-64,15), Vector2(-54,19)
]
var titik: PackedVector2Array
var jembatan: Array[Node3D] = []
var segmen_per_ruas: Dictionary = {}

func _init():
	var kurva := Curve2D.new()
	kurva.bake_interval = 1.2
	for i in JALUR.size():
		var sebelum: Vector2 = JALUR[maxi(i - 1, 0)]
		var sesudah: Vector2 = JALUR[mini(i + 1, JALUR.size() - 1)]
		var tangen := (sesudah - sebelum) / 6.0
		kurva.add_point(JALUR[i], -tangen, tangen)
	titik = kurva.get_baked_points()
	for i in titik.size()-1:
		var awal := floori((titik[i].x-6.2)/8.0)
		var akhir := floori((titik[i+1].x+6.2)/8.0)
		for ruas in range(awal,akhir+1):
			if not segmen_per_ruas.has(ruas):
				segmen_per_ruas[ruas] = []
			segmen_per_ruas[ruas].append(i)

# Jarak dari garis tengah dan arah hilir memakai geometri yang sama dengan permukaan air.
func cari(p: Vector2, jangkauan: float) -> Vector3:
	if p.x < -215.0-jangkauan or p.x > -54.0+jangkauan or p.y < -23.0-jangkauan or p.y > 19.0+jangkauan:
		return Vector3(INF,0,0)
	var jarak := jangkauan
	var arah := Vector2.ZERO
	for i in segmen_per_ruas.get(floori(p.x/8.0),[]):
		var a := titik[i]
		var b := titik[i+1]
		if p.x < a.x-jangkauan:
			break
		if p.x > b.x+jangkauan or absf(p.y-a.y) > jangkauan+1.5:
			continue
		var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
		if d < jarak:
			jarak = d
			arah = (b-a).normalized()
	return Vector3(INF,0,0) if arah == Vector2.ZERO else Vector3(jarak,arah.x,arah.y)

func batas_air(p: Vector2) -> Vector3:
	if not AREA.has_point(p):
		return Vector3(JANGKAUAN_TEPI,1,0)
	var aliran := cari(p,6.2)
	var saluran := aliran.x-LEBAR
	var teluk := (p-Vector2(clampf(p.x,-259.0,-216.0),-10.0)).length()-6.9
	var danau := (((p-Vector2(-54,19))/Vector2(9.55,8.95)).length()-1.0)*8.95
	var sungai := (p-Vector2(clampf(p.x,-54.0,1.0),19.0+sin(p.x*.16)*.28)).length()-3.05
	var basin := gabung_tepi(teluk,gabung_tepi(danau,sungai))
	var tepi := gabung_tepi(saluran,basin)
	tepi += .24*sin(p.x*.68+p.y*.53)+.16*sin(p.x*1.65-p.y*.91)
	var bobot := (1.0-smoothstep(-.3,1.7,saluran-basin)) if is_finite(aliran.x) else 0.0
	var arah := Vector2.RIGHT.lerp(Vector2(aliran.y,aliran.z),bobot).normalized()
	return Vector3(tepi,arah.x,arah.y)

func gabung_tepi(a: float,b: float) -> float:
	var lunak := maxf(0.0,.85-absf(a-b))
	return minf(a,b)-lunak*lunak/(4.0*.85)

func gambar_tepi() -> ImageTexture:
	var ukuran := Vector2i(AREA.size*3.0)
	var gambar := Image.create(ukuran.x,ukuran.y,false,Image.FORMAT_RGB8)
	for y in ukuran.y:
		for x in ukuran.x:
			var hasil := batas_air(AREA.position+(Vector2(x,y)+Vector2.ONE*.5)/3.0)
			var tepi := clampf(.5+hasil.x/(JANGKAUAN_TEPI*2.0),0.0,1.0)
			gambar.set_pixel(x,y,Color(tepi,.5+hasil.y*.5,.5+hasil.z*.5))
	return ImageTexture.create_from_image(gambar)

func bangun(dunia, tepi: Texture2D):
	var mesh := PlaneMesh.new()
	mesh.size = AREA.size
	var permukaan := MeshInstance3D.new()
	permukaan.name = "PermukaanSungai"
	permukaan.position = Vector3(AREA.get_center().x,TINGGI_AIR,AREA.get_center().y)
	permukaan.mesh = mesh
	var air := ShaderMaterial.new()
	air.shader = preload("res://aset/nature/arus.gdshader")
	air.set_shader_parameter("jalur_sungai",true)
	air.set_shader_parameter("tepi_sungai",tepi)
	air.set_shader_parameter("area_sungai",Vector4(AREA.position.x,AREA.position.y,AREA.size.x,AREA.size.y))
	permukaan.material_override = air
	dunia.add_child(permukaan)
	for i in range(5,titik.size()-5,5):
		var arah := (titik[i+1]-titik[i-1]).normalized().orthogonal()
		for sisi in [-1,1]:
			var p: Vector2 = titik[i]+arah*sisi*(LEBAR+.85+.25*sin(i*.8))
			dunia.hias_tepi_terbuka(p,i+sisi)

func buat_jembatan(dunia, ruas_jalan: Array):
	for ruas in ruas_jalan:
		var a: Vector2 = ruas[0]
		var b: Vector2 = ruas[1]
		for i in titik.size()-1:
			var temu = Geometry2D.segment_intersects_segment(a,b,titik[i],titik[i+1])
			if temu == null:
				continue
			var p: Vector2 = temu
			if jembatan.any(func(j: Node3D): return Vector2(j.position.x,j.position.z).distance_to(p) < 6.0):
				continue
			var arah := (b-a).normalized()
			var arah_air := (titik[i+1]-titik[i]).normalized()
			var jangkauan := LEBAR+1.2+absf(arah.dot(arah_air))*3.0
			var panjang := 2.0*jangkauan / maxf(.35,absf(arah.cross(arah_air)))
			var anjungan := Node3D.new()
			dunia.add_child(anjungan)
			anjungan.position = Vector3(p.x,.08,p.y)
			anjungan.rotation.y = atan2(arah.x,arah.y)
			dunia.dek_lengkung(anjungan,panjang,.16)
			jembatan.append(anjungan)
