extends RefCounted
# Kotak latar yang seragam untuk semua teks petunjuk.

static func kotak() -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = Color(0.08, 0.13, 0.23, 0.85)
	k.border_color = Color("ffd23f")
	k.border_width_left = 4
	k.set_corner_radius_all(12)
	k.set_content_margin_all(12)
	return k
