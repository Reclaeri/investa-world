extends RefCounted
# Bingkai bersama untuk adegan cerita. Tidak menangkap input pemain.

static func pasang_pita(lapis: CanvasLayer, tinggi_atas := 58.0, tinggi_bawah := 100.0) -> Array[ColorRect]:
	var hasil: Array[ColorRect] = []
	for atas in [true, false]:
		var pita := ColorRect.new()
		pita.name = "PitaAtas" if atas else "PitaBawah"
		pita.color = Color(0.01, 0.025, 0.05, 0.94)
		pita.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lapis.add_child(pita)
		pita.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if atas else Control.PRESET_BOTTOM_WIDE)
		if atas:
			pita.offset_bottom = 0
		else:
			pita.offset_top = 0
		var garis := ColorRect.new()
		garis.color = Color("dfa947")
		garis.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pita.add_child(garis)
		garis.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if atas else Control.PRESET_TOP_WIDE)
		if atas: garis.offset_top = -2
		else: garis.offset_bottom = 2
		hasil.append(pita)
	var animasi := lapis.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animasi.tween_property(hasil[0], "offset_bottom", tinggi_atas, 0.4)
	animasi.tween_property(hasil[1], "offset_top", -tinggi_bawah, 0.4)
	return hasil

static func buka(induk: Node, tinggi_atas := 58.0, tinggi_bawah := 80.0) -> CanvasLayer:
	var lapis := CanvasLayer.new()
	lapis.name = "BingkaiSinematik"
	lapis.layer = 20
	induk.add_child(lapis)
	pasang_pita(lapis, tinggi_atas, tinggi_bawah)
	return lapis

static func tombol_lewati(lapis: CanvasLayer) -> Button:
	var tombol := Button.new()
	tombol.name = "LewatiSinematik"
	tombol.text = "Lewati  ››"
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tombol.add_theme_font_size_override("font_size", 18)
	lapis.add_child(tombol)
	tombol.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	tombol.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tombol.offset_top = 8
	tombol.offset_right = -14
	return tombol

static func tutup(lapis: CanvasLayer) -> void:
	if not is_instance_valid(lapis): return
	var animasi := lapis.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	animasi.tween_property(lapis.get_node("PitaAtas"), "offset_bottom", 0.0, 0.25)
	animasi.tween_property(lapis.get_node("PitaBawah"), "offset_top", 0.0, 0.25)
	await animasi.finished
	if is_instance_valid(lapis): lapis.queue_free()

static func transisi(lapis: CanvasLayer, ganti: Callable) -> void:
	var tirai := ColorRect.new()
	tirai.name = "TransisiAdegan"
	tirai.color = Color(0.01, 0.02, 0.04, 0)
	tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(tirai)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var masuk := lapis.create_tween()
	masuk.tween_property(tirai, "color:a", 1.0, 0.18)
	await masuk.finished
	if not is_instance_valid(lapis): return
	ganti.call()
	var keluar := lapis.create_tween()
	keluar.tween_property(tirai, "color:a", 0.0, 0.3)
	await keluar.finished
	if is_instance_valid(tirai): tirai.queue_free()
