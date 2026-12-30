extends Control

signal selesai(ok: bool)
const ASET = preload("res://scripts/nature/aset_misi.gd")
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
	var wadah := SubViewportContainer.new()
	add_child(wadah)
	wadah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wadah.stretch = true
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.gui_disable_input = true
	wadah.add_child(vp)
	vp.add_child(dunia)
	ASET.pencahayaan_pratinjau(dunia)
	var kamera := Camera3D.new()
	dunia.add_child(kamera)
	kamera.look_at_from_position(Vector3(0,6.4,6),Vector3(0,0.3,0))
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.size = 10.8
	balok(Vector3(0,-0.23,0),Vector3(10.0,.38,4.2),Color("556d78"))
	var sumber := ["01_Miniature_Solar_Farm.glb","02_Miniature_Wind_Turbine.glb","03_Miniature_Battery_Storage.glb"]
	for i in sumber.size():
		ASET.buat(dunia,ROOT + sumber[i],Vector3((i - 1) * 2.15,.04,-1.45),1.15)
	for i in GEDUNG.size():
		var x := (i - 1.5) * 2.32
		ASET.buat(dunia,ROOT + GEDUNG[i],Vector3(x,.1,0.75),1.4)
		lampu.append(balok(Vector3(x,.068,-.21),Vector3(.14,.045,1.85),Color("683d36")))
	var tata := VBoxContainer.new()
	add_child(tata)
	tata.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	tata.offset_left = 14
	tata.offset_right = -14
	tata.offset_bottom = -12
	tata.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var panel := PanelContainer.new()
	tata.add_child(panel)
	var isi := VBoxContainer.new()
	panel.add_child(isi)
	pasokan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pasokan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	isi.add_child(pasokan)
	var baris := GridContainer.new()
	baris.columns = 2
	isi.add_child(baris)
	for i in 4:
		var kolom := HBoxContainer.new()
		kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		baris.add_child(kolom)
		tombol(kolom,"−",ubah_beban.bind(i,-1))
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kolom.add_child(label)
		meter.append(label)
		tombol(kolom,"+",ubah_beban.bind(i,1))
	var aksi := HBoxContainer.new()
	aksi.alignment = BoxContainer.ALIGNMENT_CENTER
	isi.add_child(aksi)
	if w.jenjang >= 1:
		tombol(aksi,"Kurangi cadangan",ubah_cadangan.bind(-1))
		tombol(aksi,"Tambah cadangan",ubah_cadangan.bind(1))
	if w.jenjang == 0:
		tombol(aksi,"Ikuti contoh",contoh)
	tombol(aksi,"Salurkan daya",salurkan)
	tombol(aksi,"Kembali",akhiri.bind(false))
	perbarui()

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
