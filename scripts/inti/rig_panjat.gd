extends RefCounted
# Koreksi pengaruh tulang yang melintasi sisi tubuh pada model Raka.
# Salinan mesh hanya dibuat sekali per karakter; file GLB tetap utuh.
static func siapkan(model: Node3D):
	for bagian in model.find_children("*", "MeshInstance3D", true, false):
		if not bagian.skin or not bagian.mesh is ArrayMesh: continue
		var asal := bagian.mesh as ArrayMesh
		var nama: Array[String] = []
		var indeks := {}
		for i in bagian.skin.get_bind_count():
			var tulang := String(bagian.skin.get_bind_name(i))
			nama.append(tulang)
			indeks[tulang] = i
		var hasil := ArrayMesh.new()
		var berubah := false
		for permukaan in asal.get_surface_count():
			var data: Array = asal.surface_get_arrays(permukaan)
			var titik: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
			var tulang: PackedInt32Array = data[Mesh.ARRAY_BONES]
			var bobot: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
			if tulang.is_empty(): continue
			var banyak := tulang.size()/titik.size()
			for i in titik.size():
				var p := titik[i]
				for j in banyak:
					var k: int = i*banyak+j
					if bobot[k] <= 0 or tulang[k] >= nama.size(): continue
					var awal := nama[tulang[k]]
					var akhir := awal
					var lengan := awal.begins_with("upper_arm.") or awal.begins_with("forearm.") or awal.begins_with("hand.")
					var kaki := awal.begins_with("thigh.") or awal.begins_with("shin.") or awal.begins_with("foot.")
					var sisi := ".L" if p.x > 0 else ".R"
					if lengan and p.y < .51:
						akhir = ("thigh" if p.y > .39 else "shin") + sisi
					elif (lengan or kaki) and absf(p.x) > .025:
						akhir = awal.get_slice(".",0) + sisi
					if akhir != awal and indeks.has(akhir):
						tulang[k] = indeks[akhir]
						berubah = true
			data[Mesh.ARRAY_BONES] = tulang
			hasil.add_surface_from_arrays(asal.surface_get_primitive_type(permukaan),data)
			hasil.surface_set_material(hasil.get_surface_count()-1,asal.surface_get_material(permukaan))
		if berubah: bagian.mesh = hasil
