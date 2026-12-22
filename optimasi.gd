extends RefCounted
# Menggabungkan banyak mesh kecil menjadi sedikit mesh besar (tampilan tetap sama).

static func gabung(induk: Node3D, awal := 0, petak := 70.0):
	var kumpulan := {}
	var warna_bahan := {}
	for i in range(awal, induk.get_child_count()):
		var m := induk.get_child(i) as MeshInstance3D
		if m == null or m.mesh == null or m.material_override == null or m.layers != 1 or m.visibility_range_end != 0.0 and petak > 0.0:
			continue
		var bahan: Material = m.material_override
		var kunci := str(bahan.get_instance_id())
		var warna := Color.WHITE
		var std := bahan as StandardMaterial3D
		if std and std.albedo_texture == null and not std.emission_enabled and std.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED and std.transparency == 0:
			kunci = "warna%s" % std.roughness
			warna = std.albedo_color
			if not warna_bahan.has(kunci):
				var baru := StandardMaterial3D.new()
				baru.vertex_color_use_as_albedo = true
				baru.vertex_color_is_srgb = true
				baru.roughness = std.roughness
				warna_bahan[kunci] = baru
			bahan = warna_bahan[kunci]
		elif bahan is ShaderMaterial and bahan.get_shader_parameter("mode") != null:
			kunci = "pola%s%s" % [bahan.get_shader_parameter("mode"), bahan.get_shader_parameter("warna")]
		if petak > 0.0:
			kunci += "|%d,%d" % [floori(m.position.x / petak), floori(m.position.z / petak)]
		if not kumpulan.has(kunci):
			kumpulan[kunci] = {"bahan": bahan, "v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array(), "c": PackedColorArray(), "i": PackedInt32Array()}
		var k: Dictionary = kumpulan[kunci]
		var a := m.mesh.surface_get_arrays(0)
		var dasar: int = k.v.size()
		var x := m.transform
		var xn := x.basis.inverse().transposed()
		k.v.append_array(x * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		for n in a[Mesh.ARRAY_NORMAL]:
			k.n.append((xn * n).normalized())
			k.c.append(warna)
		k.uv.append_array(a[Mesh.ARRAY_TEX_UV])
		for idx in a[Mesh.ARRAY_INDEX]:
			k.i.append(dasar + idx)
		m.mesh = null
	for k in kumpulan.values():
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = k.v
		a[Mesh.ARRAY_NORMAL] = k.n
		a[Mesh.ARRAY_TEX_UV] = k.uv
		a[Mesh.ARRAY_COLOR] = k.c
		a[Mesh.ARRAY_INDEX] = k.i
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var hasil := MeshInstance3D.new()
		hasil.mesh = mesh
		hasil.material_override = k.bahan
		induk.add_child(hasil)
	# buang simpul kosong (yang punya collision tetap dipertahankan)
	for i in range(induk.get_child_count() - 1, awal - 1, -1):
		var m := induk.get_child(i) as MeshInstance3D
		if m and m.mesh == null and m.get_child_count() == 0:
			induk.remove_child(m)
			m.free()
