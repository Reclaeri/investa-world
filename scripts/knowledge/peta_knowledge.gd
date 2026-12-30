extends Control
# Peta skematik dari data jalan dan tujuan dunia; bukan item Peta Ajaib.
const Data = preload("res://scripts/knowledge/jelajah_data.gd")
var jalan: Array = []
var sungai := PackedVector2Array()
var tempat: Array = []
var pemain := Vector2.ZERO
var hadap := Vector2.UP
var pilih := 0
var waktu := 0.0
var area := Rect2()
signal titik_dipilih(i: int)

func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(false)
	resized.connect(queue_redraw)

func posisi(p: Vector2) -> Vector2:
	return area.position + (p + Vector2(340, 340)) * (area.size.x / 680.0)

func _draw():
	var sisi := minf(size.x, size.y) - 16.0
	if sisi <= 0:
		return
	area = Rect2((size - Vector2.ONE * sisi) * 0.5, Vector2.ONE * sisi)
	draw_rect(Rect2(Vector2.ZERO, size), Color("173744"))
	draw_rect(area, Color("497e62"))
	draw_rect(area.grow(-area.size.x * 0.035), Color("79a67a"))
	# Garis kontur skematik bagian utara/barat/selatan untuk orientasi umum.
	for i in [-1, 1]:
		for j in [-1, 1]:
			draw_circle(posisi(Vector2(i * 255, j * 220)), sisi * 0.063, Color("6a966c"))
	# Sungai sesuai perhitungan generator; jalan jembatan digambar di atasnya.
	var garis := PackedVector2Array()
	for q in sungai:
		garis.append(posisi(q))
	if garis.size() > 1:
		draw_polyline(garis, Color("62b1c4"), sisi * 42.0 / 680.0, true)
	for r in jalan:
		draw_line(posisi(r[0]), posisi(r[1]), Color("3c5660"), maxf(2.0, r[2] * 2 * sisi / 680.0), true)
		draw_line(posisi(r[0]), posisi(r[1]), Color("d7c4a2"), maxf(1.0, r[2] * sisi / 680.0), true)
	draw_line(posisi(Vector2(0, Data.JALUR_MULAI)), posisi(Vector2(0, Data.JALUR_AKHIR)), Color("ffde8a"), maxf(3.0, sisi * 0.009), true)
	var cek := ThemeDB.fallback_font
	draw_string(cek, area.position + Vector2(9, 18), "U ↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	for i in tempat.size():
		var q := posisi(tempat[i][1])
		draw_circle(q, 4.0, Color("132a32"))
		draw_circle(q, 2.8, Color("f9e4b2") if i >= Data.TEMPAT.size() and i < Data.TEMPAT.size() + Data.POS.size() else Color("cce8dd"))
	if pilih >= 0 and pilih < tempat.size():
		var q := posisi(tempat[pilih][1])
		draw_arc(q, 8.0, 0, TAU, 24, Color("ffd06c"), 2.5, true)
	# Marker posisi dan orientasi kamera pemain, menggunakan koordinat dunia.
	var q := posisi(pemain.clamp(Vector2(-340, -340), Vector2(340, 340)))
	var a := hadap.normalized()
	draw_circle(q, 8, Color("132a32"))
	draw_circle(q, 5.5, Color("70d6ff"))
	draw_colored_polygon(PackedVector2Array([q + a * 13, q + a.orthogonal() * 4, q - a.orthogonal() * 4]), Color("70d6ff"))
	draw_rect(area, Color("d2e7db"), false, 1.5)

func _gui_input(e):
	var titik := Vector2.ZERO
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		titik = e.position
	elif e is InputEventScreenTouch and e.pressed:
		titik = e.position
	else:
		return
	var jarak := 17.0
	var i_terdekat := -1
	for i in tempat.size():
		var d := titik.distance_to(posisi(tempat[i][1]))
		if d < jarak:
			jarak = d
			i_terdekat = i
	if i_terdekat >= 0:
		titik_dipilih.emit(i_terdekat)
		accept_event()
