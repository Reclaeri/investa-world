extends RefCounted
# Gambar sederhana yang dibuat lewat kode: singa, simbol, halaman.

static func _lingkaran(g: Image, c: Vector2, r: float, w: Color) -> void:
	for y in range(maxi(0, int(c.y - r)), mini(g.get_height(), int(c.y + r) + 1)):
		for x in range(maxi(0, int(c.x - r)), mini(g.get_width(), int(c.x + r) + 1)):
			if Vector2(x, y).distance_to(c) <= r:
				g.set_pixel(x, y, w)

static func singa() -> Image:
	var g := Image.create(360, 240, false, Image.FORMAT_RGBA8)
	g.fill(Color("9fd8f5"))
	g.fill_rect(Rect2i(0, 190, 360, 50), Color("7cc25a"))
	_lingkaran(g, Vector2(318, 38), 24, Color("ffe04a"))
	for i in 16:
		_lingkaran(g, Vector2(180, 118) + Vector2.from_angle(i * TAU / 16) * 82, 27, Color("b8621f"))
	_lingkaran(g, Vector2(180, 118), 88, Color("c8722a"))
	for x in [128, 232]:
		_lingkaran(g, Vector2(x, 62), 22, Color("e8a23c"))
		_lingkaran(g, Vector2(x, 62), 11, Color("f7c9a0"))
	_lingkaran(g, Vector2(180, 122), 66, Color("f4b64a"))
	for x in [154, 206]:
		_lingkaran(g, Vector2(x, 100), 11, Color.WHITE)
		_lingkaran(g, Vector2(x, 102), 7, Color("2b1d16"))
	for x in [163, 197]:
		_lingkaran(g, Vector2(x, 148), 22, Color("fff0cf"))
	_lingkaran(g, Vector2(180, 134), 12, Color("6b3a22"))
	g.fill_rect(Rect2i(178, 140, 4, 22), Color("6b3a22"))
	g.fill_rect(Rect2i(166, 164, 28, 4), Color("6b3a22"))
	return g

static func simbol(i: int) -> ImageTexture:
	var g := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var c := Vector2(32, 32)
	match i:
		0: # matahari
			for k in 8:
				_lingkaran(g, c + Vector2.from_angle(k * TAU / 8) * 25, 5, Color("ffa62b"))
			_lingkaran(g, c, 17, Color("ffd23f"))
		1: # bulan sabit
			_lingkaran(g, c, 25, Color("e8ecff"))
			_lingkaran(g, c + Vector2(12, -7), 21, Color(0, 0, 0, 0))
		2: # bintang
			var p := PackedVector2Array()
			for k in 10:
				p.append(c + Vector2.from_angle(-PI / 2 + k * PI / 5) * (29.0 if k % 2 == 0 else 12.0))
			for y in 64:
				for x in 64:
					if Geometry2D.is_point_in_polygon(Vector2(x, y), p):
						g.set_pixel(x, y, Color("ffe27a"))
		3: # planet bercincin
			_lingkaran(g, c, 17, Color("4fb3ff"))
			for k in 200:
				var v := Vector2(cos(k * TAU / 200) * 29, sin(k * TAU / 200) * 8).rotated(-0.35)
				if v.y > -2 or v.length() > 18:
					_lingkaran(g, c + v, 2, Color("ff9ec4"))
	return ImageTexture.create_from_image(g)

static func halaman(warna: Color, ada: bool) -> ImageTexture:
	var g := Image.create(40, 50, false, Image.FORMAT_RGBA8)
	g.fill(warna if ada else Color("6b6f7a"))
	g.fill_rect(Rect2i(4, 4, 32, 42), Color("fff6d8") if ada else Color("9a9ea8"))
	for y in [14, 22, 30, 38]:
		g.fill_rect(Rect2i(9, y, 22, 2), warna if ada else Color("6b6f7a"))
	return ImageTexture.create_from_image(g)
