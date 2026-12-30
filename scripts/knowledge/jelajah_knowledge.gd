extends Node
# Kontrol peta informasi dan interaksi pos pesisir. Tidak mengubah save, reward, atau misi.
const Data = preload("res://scripts/knowledge/jelajah_data.gd")
const Peta = preload("res://scripts/knowledge/peta_knowledge.gd")
var dunia
var tombol_peta: Button
var tombol_belajar: Button
var daftar: Array = []
var jalan: Array = []
var sungai := PackedVector2Array()
var mode := ""
var terpilih := 0
var pos_aktif := -1
var peta: Control
var pilihan: OptionButton
var info: Label
var timer := 0.0

func _ready():
	dunia = get_parent()
	var area := preload("res://scripts/knowledge/pesisir.gd").new()
	area.name = "JalurPesisir"
	dunia.add_child(area)
	daftar = Data.daftar()
	# Sumber jalan dan sungai menggunakan generator yang sama dengan dunia asli.
	var gen = preload("res://scripts/knowledge/kota_baru.gd").new(dunia)
	jalan = gen.ruas_jalan()
	for z in range(-340, 341, 8):
		sungai.append(Vector2(gen.sungai_x(z), z))
	tombol_peta = dunia.tombol(dunia.ui.get_node("NavigasiAtas"), "Peta Pulau (M)", buka_peta)
	tombol_peta.custom_minimum_size.x = 150
	tombol_belajar = dunia.tombol(dunia.petunjuk.get_parent(), "Baca pos (E)", buka_terdekat)
	tombol_belajar.hide()

func bisa() -> bool:
	return not dunia.terkunci and not dunia.sedang_mengantar() and dunia.balok_jawab.is_empty() and not (is_instance_valid(dunia.sepeda) and dunia.sepeda.dinaiki)

func pos_dekat() -> int:
	var dekat := -1
	var jarak := 4.2
	for i in Data.POS.size():
		var d: float = dunia.pemain.position.distance_to(Data.POS[i].p)
		if d < jarak:
			jarak = d
			dekat = i
	return dekat

func _process(delta: float):
	var boleh := bisa()
	tombol_peta.disabled = not boleh
	tombol_belajar.visible = false # Tombol interaksi dunia mengikuti posisi pos.
	if mode != "" and not dunia.panel.get_parent().visible:
		mode = ""
	if mode == "peta" and is_instance_valid(peta) and peta.is_inside_tree():
		timer -= delta
		if timer <= 0.0:
			timer = 0.2
			perbarui_peta()

func _unhandled_input(e):
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.physical_keycode == KEY_M:
		if mode == "peta" and dunia.panel.get_parent().visible:
			tutup()
		elif bisa():
			buka_peta()
		else:
			return
		get_viewport().set_input_as_handled()
	elif e.physical_keycode == KEY_ESCAPE and mode != "" and dunia.panel.get_parent().visible:
		tutup()
		get_viewport().set_input_as_handled()

func modal(judul: String):
	dunia.buka_panel(judul)
	var viewport := get_viewport().get_visible_rect().size
	var kepala: Label = dunia.panel.get_child(0)
	kepala.custom_minimum_size.x = clampf(viewport.x - 65.0, 200.0, 540.0)
	kepala.add_theme_font_size_override("font_size", 19 if viewport.y < 580 else 24)
	dunia.panel.add_theme_constant_override("separation", 5 if viewport.y < 580 else 10)

func buka_peta():
	if not bisa():
		return
	mode = "peta"
	modal("PETA KNOWLEDGE ISLAND")
	var viewport := get_viewport().get_visible_rect().size
	# Tampilan responsif, termasuk layar HP landscape. Peta terpisah dari Peta Ajaib.
	peta = Peta.new()
	var tinggi := clampf(viewport.y - 260.0, 118.0, 430.0)
	peta.custom_minimum_size = Vector2(0, tinggi)
	dunia.panel.add_child(peta)
	peta.jalan = jalan
	peta.sungai = sungai
	peta.tempat = daftar
	peta.pilih = terpilih
	peta.titik_dipilih.connect(pilih_lokasi)
	pilihan = OptionButton.new()
	pilihan.custom_minimum_size.y = 38
	pilihan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in daftar.size():
		pilihan.add_item(daftar[i][0], i)
	pilihan.select(terpilih)
	pilihan.item_selected.connect(pilih_lokasi)
	dunia.panel.add_child(pilihan)
	info = dunia.tulisan(dunia.panel, "", 16)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 0
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var tutup_b: Button = dunia.tombol(dunia.panel, "Tutup peta (M / Esc)", tutup)
	tutup_b.custom_minimum_size = Vector2(0, 40)
	timer = 0.0
	perbarui_peta()

func pilih_lokasi(i: int):
	if i < 0 or i >= daftar.size() or mode != "peta":
		return
	terpilih = i
	pilihan.select(i)
	peta.pilih = i
	perbarui_peta()

func perbarui_peta():
	var p: Vector3 = dunia.pemain.position
	peta.pemain = Vector2(p.x, p.z)
	var arah: Vector3 = -dunia.pivot.global_basis.z
	peta.hadap = Vector2(arah.x, arah.z)
	peta.queue_redraw()
	var d: Array = daftar[terpilih]
	var jarak: float = peta.pemain.distance_to(d[1])
	info.text = "%s\nJarak lurus: %d m   •   Biru = kamu, emas = tujuan dipilih." % [d[2], roundi(jarak)]

func buka_terdekat():
	if not bisa():
		return
	pos_aktif = pos_dekat()
	if pos_aktif < 0:
		return
	mode = "belajar"
	var d: Dictionary = Data.POS[pos_aktif]
	modal("POS %d — %s" % [pos_aktif + 1, d.nama])
	var teks: Label = dunia.tulisan(dunia.panel, d.fakta, 20)
	teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dunia.tombol(dunia.panel, "Coba pertanyaan", soal)
	dunia.tombol(dunia.panel, "Kembali menjelajah", tutup)

func soal():
	if mode != "belajar" or pos_aktif < 0:
		return
	var d: Dictionary = Data.POS[pos_aktif]
	modal(d.soal)
	for i in d.opsi.size():
		dunia.tombol(dunia.panel, d.opsi[i], jawab.bind(i))
	dunia.tombol(dunia.panel, "Kembali menjelajah", tutup)

func jawab(i: int):
	if mode != "belajar" or pos_aktif < 0:
		return
	var d: Dictionary = Data.POS[pos_aktif]
	if i < 0 or i >= d.opsi.size():
		return
	var benar: bool = i == d.benar
	modal(d.jelas if benar else "Belum tepat. Yuk coba lagi!")
	if not benar:
		dunia.tombol(dunia.panel, "Coba lagi", soal)
	dunia.tombol(dunia.panel, "Kembali menjelajah", tutup)

func tutup():
	if mode == "":
		return
	mode = ""
	pos_aktif = -1
	# Kembalikan jarak panel asli untuk misi lain.
	dunia.panel.add_theme_constant_override("separation", 12)
	dunia.tutup_panel()
