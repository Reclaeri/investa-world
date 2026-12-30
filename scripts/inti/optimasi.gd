extends RefCounted
# Menggabungkan banyak mesh kecil menjadi sedikit mesh besar (tampilan tetap sama).

# Simpan array langsung pada objek agar penambahan tiap titik tidak
# menyalin ulang seluruh array dari Dictionary.
class Kelompok:
	var bahan: Material
	var bayangan := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var i := PackedInt32Array()

	func tambah(m: MeshInstance3D, warna: Color):
		var a := m.mesh.surface_get_arrays(0)
		var dasar := v.size()
		var x := m.transform
		var xn := x.basis.inverse().transposed()
		v.append_array(x * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		for normal in a[Mesh.ARRAY_NORMAL]:
			n.append((xn * normal).normalized())
			c.append(warna)
		uv.append_array(a[Mesh.ARRAY_TEX_UV])
		for idx in a[Mesh.ARRAY_INDEX]:
			i.append(dasar + idx)

static func gabung(induk: Node3D, awal := 0, petak := 70.0, bahan_asli := false):
	var kumpulan := {}
	var warna_bahan := {}
	for i in range(awal, induk.get_child_count()):
		var m := induk.get_child(i) as MeshInstance3D
		if m == null or m.mesh == null or m.material_override == null or m.layers != 1 or m.visibility_range_end != 0.0 and petak > 0.0:
			continue
		if bahan_asli and not m.visible:
			continue
		var bahan: Material = m.material_override
		var kunci := str(bahan.get_instance_id())
		var warna := Color.WHITE
		var std := bahan as StandardMaterial3D
		if not bahan_asli and std and std.albedo_texture == null and not std.emission_enabled and std.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED and std.transparency == 0:
			kunci = "warna%s" % std.roughness
			warna = std.albedo_color
			if not warna_bahan.has(kunci):
				var baru := StandardMaterial3D.new()
				baru.vertex_color_use_as_albedo = true
				baru.vertex_color_is_srgb = true
				baru.roughness = std.roughness
				warna_bahan[kunci] = baru
			bahan = warna_bahan[kunci]
		elif not bahan_asli and bahan is ShaderMaterial and bahan.get_shader_parameter("mode") != null:
			kunci = "pola%s%s%s" % [bahan.get_shader_parameter("mode"), bahan.get_shader_parameter("warna"), bahan.get_shader_parameter("bersinar")]
		if petak > 0.0:
			kunci += "|%d,%d" % [floori(m.position.x / petak), floori(m.position.z / petak)]
		kunci += "|%d" % m.cast_shadow
		if not kumpulan.has(kunci):
			kumpulan[kunci] = Kelompok.new()
			kumpulan[kunci].bahan = bahan
			kumpulan[kunci].bayangan = m.cast_shadow
		kumpulan[kunci].tambah(m,warna)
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
		hasil.cast_shadow = k.bayangan
		induk.add_child(hasil)
	# buang simpul kosong (yang punya collision tetap dipertahankan)
	for i in range(induk.get_child_count() - 1, awal - 1, -1):
		var m := induk.get_child(i) as MeshInstance3D
		if m and m.mesh == null and m.get_child_count() == 0:
			induk.remove_child(m)
			m.free()
