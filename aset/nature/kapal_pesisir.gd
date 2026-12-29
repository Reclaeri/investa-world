extends Node3D

func _ready():
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Badan kapal mengerucut di haluan dan menyempit di bawah garis air.
	var dek := [Vector3(-1.9,0.8,4.6),Vector3(1.9,0.8,4.6),Vector3(2.1,1.0,-2.5),
		Vector3(1.23,1.2,-4.25),Vector3(0,1.35,-5.8),Vector3(-1.23,1.2,-4.25),Vector3(-2.1,1.0,-2.5)]
	for i in dek.size():
		var a: Vector3 = dek[i]
		var b: Vector3 = dek[(i + 1) % dek.size()]
		var bawah_a := Vector3(a.x * 0.64, -0.65, a.z * 0.9)
		var bawah_b := Vector3(b.x * 0.64, -0.65, b.z * 0.9)
		st.set_color(Color("397f91"))
		for p in [a,b,bawah_a,b,bawah_b,bawah_a]:
			st.add_vertex(p)
		st.set_color(Color("b18756"))
		for p in [a,Vector3(0,0.85,0),b]:
			st.add_vertex(p)
	st.generate_normals()
	var badan := MeshInstance3D.new()
	badan.mesh = st.commit()
	var bahan := StandardMaterial3D.new()
	bahan.vertex_color_use_as_albedo = true
	bahan.cull_mode = BaseMaterial3D.CULL_DISABLED
	badan.material_override = bahan
	add_child(badan)
	pasang_balok(Vector3(0,1.8,1.25),Vector3(2.45,1.65,2.5),Color("efebd8"))
	pasang_balok(Vector3(0,2.68,1.25),Vector3(2.8,0.22,2.8),Color("213e54"))
	for x in [-0.81,0,0.81]:
		pasang_balok(Vector3(x,2.05,-0.015),Vector3(0.62,0.54,0.065),Color("386681"))
	for sisi in [-1,1]:
		for z in [-2.7,0,3.9]:
			pasang_balok(Vector3(sisi * 1.66,1.2,z),Vector3(0.10,0.65,0.10),Color("e5e6d1"))
		pasang_balok(Vector3(sisi * 1.66,1.49,0.6),Vector3(0.10,0.10,6.7),Color("e5e6d1"))
	pasang_balok(Vector3(0,3.52,1.25),Vector3(0.12,1.7,0.12),Color("32495a"))
	var lampu := pasang_balok(Vector3(0,4.29,1.25),Vector3(0.25,0.28,0.25),Color("ffd269"))
	var cahaya := lampu.material_override as StandardMaterial3D
	cahaya.emission_enabled = true
	cahaya.emission = Color("ffcb65")
	for x in [-0.75,0.75]:
		pasang_balok(Vector3(x,1.27,-2.3),Vector3(0.94,0.79,1.38),Color("d99c50"))

func pasang_balok(titik: Vector3, ukuran: Vector3, warna: Color) -> MeshInstance3D:
	var bagian := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = ukuran
	bagian.mesh = mesh
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = warna
	bagian.material_override = bahan
	add_child(bagian)
	bagian.position = titik
	return bagian
