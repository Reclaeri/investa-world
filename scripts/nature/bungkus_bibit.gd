extends Node3D

const NAMA = ["Bunga matahari", "Tomat", "Selada"]
const WARNA = [Color("de982e"), Color("bf4940"), Color("418454")]
const KERTAS := Color("fff0c9")

func bangun(jenis: int, kondisi: int):
	var warna: Color = WARNA[jenis]
	if kondisi == 1:
		warna = warna.lerp(Color("8c7460"), .53)
	elif kondisi == 2:
		warna = warna.lerp(Color("998779"), .73)
	var sudut := PackedVector2Array([
		Vector2(-.58,-.73), Vector2(.58,-.73), Vector2(.58,.73),Vector2(-.58,.73)
	])
	if kondisi == 1:
		sudut = PackedVector2Array([
			Vector2(-.58,-.73),Vector2(.22,-.73),Vector2(.12,-.56),Vector2(.43,-.58),
			Vector2(.34,-.37),Vector2(.58,-.49),Vector2(.58,.73),Vector2(-.58,.73)
		])
	bidang(sudut, .07, warna)
	petak(Vector3(0,.09,-.25), Vector3(.94,.035,.41), KERTAS.darkened(.17 if kondisi else 0.0))
	petak(Vector3(0,.09,.65), Vector3(1.1,.04,.09), warna.darkened(.22))
	var nama := Label3D.new()
	nama.text = "Bunga\nmatahari" if jenis == 0 else NAMA[jenis]
	nama.font_size = 25
	nama.outline_size = 0
	nama.pixel_size = .0064
	nama.modulate = Color("233531")
	nama.rotation.x = -PI * .5
	add_child(nama)
	nama.position = Vector3(0,.122,-.25)
	cetak_gambar(jenis)
	if kondisi == 1:
		petak(Vector3(-.33,.087,-.665), Vector3(.46,.04,.09), warna.darkened(.21))
	elif kondisi == 2:
		for i in 3:
			var lipatan := petak(Vector3(.28,.119,.08 + i*.13), Vector3(.8,.009,.025), warna.lightened(.27))
			lipatan.rotation.y = -.44
		petak(Vector3(-.34,.103,.49), Vector3(.26,.03,.18), Color("746049"))

func cetak_gambar(jenis: int):
	var tengah := Vector3(0,.105,.29)
	if jenis == 0:
		for i in 8:
			var sudut := i * TAU / 8.0
			cetak_bulat(tengah + Vector3(cos(sudut),0,sin(sudut))*.165, .088, Color("ffe178"))
		cetak_bulat(tengah + Vector3.UP*.003, .13, Color("634338"))
	elif jenis == 1:
		cetak_bulat(tengah,.21,Color("f77c5c"))
		cetak_bulat(tengah + Vector3(-.075,.004,.055),.047,Color("ffb58e"))
		var kelopak := petak(tengah + Vector3(0,.018,-.12), Vector3(.26,.02,.055), Color("3b6840"))
		kelopak.rotation.y = -.32
	else:
		for i in 5:
			var sudut := i * TAU / 5.0
			cetak_bulat(tengah + Vector3(cos(sudut)*.12,i*.001,sin(sudut)*.12),
				.137, Color("99c771").lightened(i*.06))

func cetak_bulat(posisi: Vector3, radius: float, warna: Color):
	var lingkaran := CylinderMesh.new()
	lingkaran.top_radius = radius
	lingkaran.bottom_radius = radius
	lingkaran.height = .007
	lingkaran.radial_segments = 14
	gambar_mesh(lingkaran, posisi, warna)

func petak(posisi: Vector3, ukuran: Vector3, warna: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	return gambar_mesh(mesh, posisi, warna)

func bidang(titik: PackedVector2Array, tinggi: float, warna: Color):
	var permukaan := SurfaceTool.new()
	permukaan.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in Geometry2D.triangulate_polygon(titik):
		permukaan.add_vertex(Vector3(titik[i].x,tinggi,titik[i].y))
	permukaan.generate_normals()
	gambar_mesh(permukaan.commit(), Vector3.ZERO, warna)

func gambar_mesh(mesh: Mesh, posisi: Vector3, warna: Color) -> MeshInstance3D:
	var gambar := MeshInstance3D.new()
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = warna
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	gambar.mesh = mesh
	gambar.material_override = bahan
	add_child(gambar)
	gambar.position = posisi
	return gambar
