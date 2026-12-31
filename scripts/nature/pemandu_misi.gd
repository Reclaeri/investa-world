extends Node3D
# Pemandu misi Innovation Island: progres, fakta, dan bonus cepat.
const FAKTA = [
	"Memilah sampah membuat bahan bisa didaur ulang menjadi barang baru.",
	"Periksa sumber dan tanggal sebelum percaya atau membagikan berita.",
	"Matahari dan angin adalah energi terbarukan yang tidak habis dipakai."]
const BATAS_CEPAT := 90.0

var w
var tahap_lalu := -1
var lama := 0.0
var kotak := PanelContainer.new()
var judul := Label.new()
var batang := ProgressBar.new()
var info := Label.new()
var kabar := Label.new()

func _ready():
	var g := StyleBoxFlat.new()
	g.bg_color = Color("0e2a3de0")
	g.border_color = Color("5ff2ff")
	g.set_border_width_all(2)
	g.set_corner_radius_all(14)
	g.set_content_margin_all(10)
	kotak.add_theme_stylebox_override("panel", g)
	kotak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.ui.add_child(kotak)
	kotak.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	kotak.grow_horizontal = Control.GROW_DIRECTION_BOTH
	kotak.offset_top = 8
	var v := VBoxContainer.new()
	kotak.add_child(v)
	for l in [judul, batang, info]:
		v.add_child(l)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	judul.add_theme_font_size_override("font_size", 19)
	info.add_theme_font_size_override("font_size", 15)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 380
	batang.show_percentage = false
	batang.custom_minimum_size.y = 10

	w.ui.add_child(kabar)
	kabar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	kabar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	kabar.offset_top = -150
	kabar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kabar.add_theme_font_size_override("font_size", 24)
	kabar.add_theme_constant_override("outline_size", 9)
	kabar.add_theme_color_override("font_outline_color", Color("0e2a3d"))
	kabar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kabar.modulate.a = 0.0

func zona(tahap: int) -> int:
	for i in w.MISI.size():
		if tahap < w.AWAL[i + 1]: return i
	return w.MISI.size() - 1

func umumkan(teks: String):
	kabar.text = teks
	kabar.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(kabar, "modulate:a", 0.0, 0.8)

func _process(delta: float):
	var tahap: int = w.tahap
	var z := zona(tahap)
	if tahap_lalu >= 0 and tahap == tahap_lalu + 1:
		var bonus := lama <= BATAS_CEPAT
		if bonus:
			w.koin += 5
			w.simpan_progres()
		umumkan("Langkah selesai!%s\n%s" % ["  Bonus cepat +5 koin" if bonus else "", FAKTA[zona(tahap_lalu)]])
	if tahap != tahap_lalu:
		tahap_lalu = tahap
		lama = 0.0
	if not w.terkunci: lama += delta

	var selesai: bool = tahap >= w.AWAL[w.MISI.size()]
	kotak.visible = not w.terkunci and not selesai
=======
	# Rincian misi dibuka melalui tombol Quest; jangan menutupi status pemain.
	kotak.visible = false
	var tujuan: Vector3 = w.tujuan_quest()
	if selesai: return
	var awal: int = w.AWAL[z]
	var total: int = w.AWAL[z + 1] - awal
	judul.text = "Misi %d • %s   %d/%d" % [13 + z, w.MISI[z], tahap - awal + 1, total]
	batang.max_value = total
	batang.value = tahap - awal
	info.text = str(w.TARGET[tahap][2])
	if tujuan != Vector3.INF:
		info.text += "  (%d m)" % int(w.pemain.global_position.distance_to(tujuan))
