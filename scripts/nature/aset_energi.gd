extends Node3D
# Model tambahan energi; tidak mengubah nomor tahap atau format save.
const ROOT := "res://aset/nature/paket/Investakidz_Energy_Network/Investakidz_"
var d
var tiang: Node3D
var sambungan: Node3D
var gulungan: Node3D
var steker: Node3D
var soket: Node3D
var kendali: Node3D
var sakelar: Array[Node3D] = []
var fraksi_lama := -1.0
var kabel := Node3D.new()

static func model(induk: Node3D, nama: String, p: Vector3, tinggi: float) -> Node3D:
	var sumber = load(ROOT + nama + ".glb")
	if not sumber is PackedScene:
		return null
	var wadah := Node3D.new()
	wadah.name = nama
	induk.add_child(wadah)
	wadah.position = p
	var isi: Node3D = sumber.instantiate()
	wadah.add_child(isi)
	var batas := AABB()
	var ada := false
	for mesh in isi.find_children("*", "MeshInstance3D", true, false):
		var lokal: AABB = wadah.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		batas = batas.merge(lokal) if ada else lokal
		ada = true
		mesh.add_to_group("tanpa_tabrakan")
		mesh.visibility_range_end = 70.0
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var skala := tinggi / maxf(batas.size.y, .001)
	isi.scale *= skala
	isi.position = -Vector3(batas.get_center().x, batas.position.y, batas.get_center().z) * skala
	return wadah

static func putar(asal: Node3D, nama: String, sudut: float, sumbu := "x"):
	if not is_instance_valid(asal): return
	var bagian := asal.find_child(nama, true, false) as Node3D
	if not bagian: return
	var kunci := "putaran_awal_" + sumbu
	if not bagian.has_meta(kunci):
		bagian.set_meta(kunci, bagian.rotation[sumbu])
	bagian.rotation[sumbu] = float(bagian.get_meta(kunci)) + sudut

static func indikator(asal: Node3D, nama: String, hidup: bool):
	if not is_instance_valid(asal): return
	var lampu := asal.find_child(nama, true, false) as MeshInstance3D
	if not lampu: return
	if not lampu.material_override:
		lampu.material_override = StandardMaterial3D.new()
	var bahan := lampu.material_override as StandardMaterial3D
	bahan.albedo_color = Color("64edb1") if hidup else Color("5b716e")
	bahan.emission_enabled = hidup
	bahan.emission = Color("64edb1")
	bahan.emission_energy_multiplier = .5

static func posisi_terpasang(colokan: Node3D, dudukan: Node3D) -> Vector3:
	var ujung := colokan.find_child("Plug_Mating_Point",true,false) as Node3D
	var lubang := dudukan.find_child("Socket_Docking_Point",true,false) as Node3D
	if not ujung or not lubang: return dudukan.position
	var offset := ujung.global_position-colokan.global_position
	return (colokan.get_parent() as Node3D).to_local(lubang.global_position-offset)

static func daya(asal: Node3D, nilai: float):
	putar(asal, "Yellow_Lever_HingePivot", -.8 * nilai)
	for i in 3:
		indikator(asal, "Battery_Bar_%02d" % (i+1), nilai >= float(i+1)/3.0)

func bangun(pulau):
	d = pulau
	name = "PeralatanEnergiBaru"
	var dasar: Vector3 = d.w.tujuan_dunia(-5.5,196)
	tiang = model(self,"Green_Energy_Pole",dasar+Vector3(-3,0,0),2.1)
	sambungan = model(self,"Network_Connection_Post",dasar+Vector3(3,0,0),1.65)
	gulungan = model(self,"Network_Cable_Reel",dasar+Vector3(-1.1,0,1.7),.9)
	steker = model(self,"Network_Hand_Plug",dasar+Vector3(-.35,.55,1.7),.4)
	steker.rotation.y = PI
	soket = model(self,"Network_Matching_Socket",dasar+Vector3(2.9,.85,-.3),.35)
	add_child(kabel)
	kendali = model(self,"Lighthouse_Control",d.w.tujuan_dunia(0,134),1.45)
	for i in 4:
		var p: Vector3 = d.w.tujuan_dunia(-8.3+i*2,199.3)+Vector3.UP*.6
		sakelar.append(model(self,"Energy_Switch_Box",p,1.1))
	for objek in [tiang,sambungan,gulungan,soket,kendali]:
		if is_instance_valid(objek): objek.rotation.y = PI
	steker.rotation.y = 0
	for kotak in sakelar:
		kotak.rotation.y = PI
		var kaki := MeshInstance3D.new()
		var batang := BoxMesh.new()
		batang.size = Vector3(.13,.7,.13)
		kaki.mesh = batang
		var bahan := StandardMaterial3D.new()
		bahan.albedo_color = Color("456f72")
		kaki.material_override = bahan
		kaki.add_to_group("tanpa_tabrakan")
		kotak.add_child(kaki)
		kaki.position = Vector3(0,-.3,-.08)
	# Collider ringkas, bukan seluruh detail model, agar jalur interaksi tetap lapang.
	for objek in [tiang,sambungan,gulungan,kendali]:
		if not is_instance_valid(objek): continue
		var tubuh := StaticBody3D.new()
		objek.add_child(tubuh)
		var bentuk := CollisionShape3D.new()
		tubuh.add_child(bentuk)
		var kotak := BoxShape3D.new()
		kotak.size = Vector3(.7,.8,.6)
		bentuk.shape = kotak
		bentuk.position.y = .4

func jaringan(fraksi: float):
	if not is_instance_valid(steker): return
	fraksi = clampf(fraksi,0,1)
	var dasar: Vector3 = d.w.tujuan_dunia(-5.5,196)
	steker.position = (dasar+Vector3(-.35,.55,1.7)).lerp(posisi_terpasang(steker,soket),fraksi)
	putar(gulungan,"Cable_Reel_Rotating_Pivot",fraksi*TAU,"z")
	indikator(tiang,"Indicator_Green",fraksi > 0)
	indikator(sambungan,"Indicator_Connected",fraksi >= 1)
	indikator(sambungan,"Indicator_Network",fraksi > 0)
	if not is_equal_approx(fraksi_lama,fraksi):
		bentang_kabel()
	fraksi_lama = fraksi

func bentang_kabel():
	for anak in kabel.get_children():
		kabel.remove_child(anak)
		anak.queue_free()
	var keluar := gulungan.find_child("Cable_Exit_Point",true,false) as Node3D
	var ujung := steker.find_child("Cable_Attach_Point",true,false) as Node3D
	if not keluar or not ujung: return
	var a := to_local(keluar.global_position)
	var b := to_local(ujung.global_position)
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = Color("e8bb51")
	var sebelumnya := a
	for i in range(1,13):
		var f := i/12.0
		var titik := a.lerp(b,f)-Vector3.UP*sin(f*PI)*.2
		var delta := titik-sebelumnya
		var ruas := MeshInstance3D.new()
		var silinder := CylinderMesh.new()
		silinder.top_radius = .035
		silinder.bottom_radius = .035
		silinder.height = maxf(.001,delta.length())
		silinder.radial_segments = 6
		silinder.rings = 1
		ruas.mesh = silinder
		ruas.material_override = bahan
		ruas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ruas.add_to_group("tanpa_tabrakan")
		kabel.add_child(ruas)
		ruas.position = (sebelumnya+titik)*.5
		if delta.length_squared() > .000001:
			ruas.quaternion = Quaternion(Vector3.UP,delta.normalized())
		sebelumnya = titik

func sinkron(tahap: int):
	visible = tahap >= 19
	kendali.visible = tahap >= 21
	var progres: Array = d.w.sudut_jaringan
	var nyala := 1.0 if tahap >= 20 else 0.0
	if tahap == 19 and not progres.is_empty():
		var jaringan_asli = load("res://scripts/nature/jaringan_3d.gd")
		var lintasan: Array = jaringan_asli.JALUR[d.w.jenjang]
		nyala = float(jaringan_asli.jumlah_tersambung(lintasan,progres))/lintasan.size()
	jaringan(nyala)
	var beban: Array = d.w.progres_daya.get("beban",[0,0,0,0])
	if beban.size() != 4: beban = [0,0,0,0]
	for i in sakelar.size():
		daya(sakelar[i],1.0 if tahap >= 21 else float(beban[i])/float([2,3,2,1][i]))

func arahkan(sudut: float):
	putar(kendali,"Steering_Wheel_CenterPivot",-sudut*2.5,"z")
	putar(kendali,"Compass_Needle_Pivot",-sudut,"z")
