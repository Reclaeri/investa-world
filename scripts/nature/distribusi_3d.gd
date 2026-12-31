extends Control

signal selesai(ok: bool)
const ASET = preload("res://scripts/nature/aset_misi.gd")
const ENERGI = preload("res://scripts/nature/aset_energi.gd")
var sakelar_baru: Array[Node3D] = []
const ROOT = "Investakidz_Innovation_Nature_Island/Power_Up_the_Island/Energy_Network_Miniatures/"
const GEDUNG = ["05_Miniature_Recycling_Center.glb","04_Miniature_Digital_Laboratory.glb",
	"06_Miniature_Village_House.glb","07_Miniature_Park_Lamp.glb"]
const NAMA = ["Daur ulang","Lab digital","Rumah warga","Taman"]
const BUTUH = [2,3,2,1]
var w
var dunia := Node3D.new()
var pasokan := Label.new()
var meter: Array[Label] = []
var lampu: Array[StandardMaterial3D] = []
var beban := [0,0,0,0]
var cadangan := 0
var siang := true
var tutup := false
var wadah := SubViewportContainer.new()
var kamera := Camera3D.new()
var panel_kontrol := PanelContainer.new()
var baris_fasilitas := GridContainer.new()
var pusat_tampilan := Vector2.ZERO
var bentang_tampilan := Vector2.ONE


func mulai(desa):
	w = desa
	siang = w.jam.jam >= 6.0 and w.jam.jam < 18.0
	var nilai: Array = w.progres_daya.get("beban", [])
	if nilai.size() == 4:
		for i in 4:
			beban[i] = clampi(int(nilai[i]),0,BUTUH[i])
	cadangan = clampi(int(w.progres_daya.get("cadangan",0)),0,2)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_size_override("font_size",18)
	var latar := ColorRect.new()
	add_child(latar)
	latar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	latar.color = Color("203f4e")
	latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var batas := MarginContainer.new()
	add_child(batas)
	batas.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for sisi in ["left","top","right","bottom"]:
		batas.add_theme_constant_override("margin_"+sisi,16)
	var susunan := VBoxContainer.new()
	batas.add_child(susunan)
	susunan.add_theme_constant_override("separation",12)
	susunan.add_child(wadah)
	wadah.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wadah.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wadah.stretch = true
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wadah.resized.connect(bingkai_kamera)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.gui_disable_input = true
	wadah.add_child(vp)
	vp.add_child(dunia)
	ASET.pencahayaan_pratinjau(dunia)
	dunia.add_child(kamera)
	kamera.look_at_from_position(Vector3(0,6.4,6),Vector3(0,0.3,0))
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_HEIGHT
	kamera.size = 10.8
	balok(Vector3(0,-0.23,0),Vector3(10.0,.38,4.2),Color("556d78"))
	var sumber := ["01_Miniature_Solar_Farm.glb","02_Miniature_Wind_Turbine.glb","03_Miniature_Battery_Storage.glb"]
	for i in sumber.size():
		ASET.buat(dunia,ROOT + sumber[i],Vector3((i - 1) * 2.15,.04,-1.45),1.15)
	for i in GEDUNG.size():
		var x := (i - 1.5) * 2.32
		ASET.buat(dunia,ROOT + GEDUNG[i],Vector3(x,.1,0.75),1.4)
		sakelar_baru.append(ENERGI.model(dunia,"Energy_Switch_Box",Vector3(x,.02,1.65),.65))
		lampu.append(balok(Vector3(x,.068,-.21),Vector3(.14,.045,1.85),Color("683d36")))
	var tengah := CenterContainer.new()
	susunan.add_child(tengah)
	tengah.add_child(panel_kontrol)
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("142e3c")
	gaya.border_color = Color("497c88")
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(14)
	gaya.content_margin_left = 14
	gaya.content_margin_right = 14
	gaya.content_margin_top = 12
	gaya.content_margin_bottom = 12
	panel_kontrol.add_theme_stylebox_override("panel",gaya)
	var isi := VBoxContainer.new()
	panel_kontrol.add_child(isi)
	isi.add_theme_constant_override("separation",10)
	pasokan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pasokan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pasokan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	isi.add_child(pasokan)
	baris_fasilitas.columns = 2
	baris_fasilitas.add_theme_constant_override("h_separation",16)
	baris_fasilitas.add_theme_constant_override("v_separation",8)
	isi.add_child(baris_fasilitas)
	for i in 4:
		var kolom := HBoxContainer.new()
		kolom.name = "Fasilitas%d" % i
		kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kolom.add_theme_constant_override("separation",8)
		baris_fasilitas.add_child(kolom)
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kolom.add_child(label)
		meter.append(label)
		tombol(kolom,"−",ubah_beban.bind(i,-1))
		tombol(kolom,"+",ubah_beban.bind(i,1))
	var aksi := HFlowContainer.new()
	aksi.name = "TombolAksi"
	aksi.alignment = FlowContainer.ALIGNMENT_CENTER
	aksi.add_theme_constant_override("h_separation",8)
	aksi.add_theme_constant_override("v_separation",8)
	isi.add_child(aksi)
	if w.jenjang >= 1:
		tombol(aksi,"Kurangi cadangan",ubah_cadangan.bind(-1))
		tombol(aksi,"Tambah cadangan",ubah_cadangan.bind(1))
	if w.jenjang == 0:
		tombol(aksi,"Ikuti contoh",contoh)
	tombol(aksi,"Salurkan daya",salurkan)
	tombol(aksi,"Kembali",akhiri.bind(false))
	ukur_tampilan()
	resized.connect(atur_layout)
	get_window().size_changed.connect(atur_layout)
	atur_layout()
	perbarui()

func atur_layout():
	var skala_layar := maxf(.4,minf(1,get_viewport().get_stretch_transform().get_scale().x))
	add_theme_font_size_override("font_size",roundi(18/skala_layar))
	for node in find_children("*","Button",true,false):
		node.custom_minimum_size = Vector2(44,40)/skala_layar
		node.add_theme_font_size_override("font_size",roundi(18/skala_layar))
	for label in find_children("*","Label",true,false):
		label.add_theme_font_size_override("font_size",roundi(18/skala_layar))
	panel_kontrol.custom_minimum_size.x = minf(1000,maxf(0,size.x-32))
	baris_fasilitas.columns = 2 if size.x*skala_layar >= 600 else 1
	bingkai_kamera.call_deferred()

func ukur_tampilan():
	var minimum := Vector2(INF,INF)
	var maksimum := Vector2(-INF,-INF)
	var pandang := kamera.global_transform.affine_inverse()
	for mesh in dunia.find_children("*","MeshInstance3D",true,false):
		var kotak: AABB = mesh.get_aabb()
		for i in 8:
			var p: Vector3 = pandang * mesh.global_transform * kotak.get_endpoint(i)
			minimum = minimum.min(Vector2(p.x,p.y))
			maksimum = maksimum.max(Vector2(p.x,p.y))
	pusat_tampilan = (minimum+maksimum)*.5
	bentang_tampilan = maksimum-minimum
	kamera.position += kamera.basis.x*pusat_tampilan.x+kamera.basis.y*pusat_tampilan.y

func bingkai_kamera():
	if wadah.size.x <= 0 or wadah.size.y <= 0: return
	var aspek := wadah.size.x/wadah.size.y
	kamera.size = maxf(bentang_tampilan.y+.7,(bentang_tampilan.x+.8)/aspek)

func balok(p: Vector3,u: Vector3,warna: Color) -> StandardMaterial3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = u
	var bahan := StandardMaterial3D.new()
	bahan.albedo_color = warna
	mesh.material = bahan
	node.mesh = mesh
	dunia.add_child(node)
	node.position = p
	return bahan

func tombol(induk: Control,nama: String,aksi: Callable):
	var node := Button.new()
	node.text = nama
	node.custom_minimum_size = Vector2(44,40)
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color("315867")
	gaya.set_corner_radius_all(8)
	gaya.content_margin_left = 12
	gaya.content_margin_right = 12
	node.add_theme_stylebox_override("normal",gaya)
	node.pressed.connect(aksi)
	induk.add_child(node)

func kapasitas() -> int:
	if w.jenjang == 0:
		return 8
	return 10-cadangan if siang else 6+cadangan

func total() -> int:
	return beban[0]+beban[1]+beban[2]+beban[3]

func perbarui():
	var mode := "Siang" if siang else "Malam"
	pasokan.text = "%s • Daya %d/%d • Cadangan %d/2" % [mode,total(),kapasitas(),cadangan]
	if w.jenjang >= 1 and not siang:
		pasokan.text += " • Gunakan cadangan untuk menambah pasokan."
	for i in 4:
		var cukup: bool = beban[i] == BUTUH[i]
		ENERGI.daya(sakelar_baru[i],float(beban[i])/BUTUH[i])
		meter[i].text = "%s  %d/%d" % [NAMA[i],beban[i],BUTUH[i]]
		lampu[i].albedo_color = Color("5ce8b5") if cukup else Color("683d36")
		lampu[i].emission_enabled = cukup
		lampu[i].emission = Color("36b68e")
	w.dunia.pantau_daya(beban,BUTUH,roundi(cadangan * 2.5))

func ubah_beban(i: int, delta: int):
	if delta > 0 and total() >= kapasitas():
		pasokan.text = "Pasokan penuh. Atur cadangan atau kurangi beban lain."
		return
	beban[i] = clampi(beban[i] + delta,0,BUTUH[i])
	simpan()

func ubah_cadangan(delta: int):
	var awal := cadangan
	var pasokan_awal := kapasitas()
	cadangan = clampi(cadangan + delta,0,2)
	if total() > kapasitas() and kapasitas() < pasokan_awal:
		cadangan = awal
		pasokan.text = "Kurangi beban sebelum mengubah cadangan."
		return
	simpan()

func contoh():
	beban = BUTUH.duplicate()
	simpan()

func simpan():
	w.progres_daya = {"beban":beban.duplicate(),"cadangan":cadangan}
	perbarui()
	w.simpan()

func salurkan():
	if beban == BUTUH and total() <= kapasitas():
		akhiri(true)
	else:
		pasokan.text = "Samakan alokasi dengan kebutuhan tiap fasilitas."

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("ui_cancel"):
		akhiri(false)

func akhiri(ok: bool):
	if tutup:
		return
	tutup = true
	selesai.emit(ok)
