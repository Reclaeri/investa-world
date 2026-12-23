extends Control
# Peta mini: kuning = Pak Lurah / target, hijau = tujuan antar, putih = kamu.
var w
const TEPI = 3.0
const BATAS = Rect2(-190, -100, 380, 290)

func titik(x: float, z: float) -> Vector2:
	return Vector2((x - BATAS.position.x) / BATAS.size.x, (z - BATAS.position.y) / BATAS.size.y) * size

func _process(_d):
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.22, 0.42, 0.18, 0.85))
	for d in [[Rect2(95, -8, 90, 84), Color("c9b13f")], [Rect2(-40, 108, 115, 74), Color("e08a2e")], [Rect2(-184, -46, 75, 84), Color("b9845a")]]:
		var a := titik(d[0].position.x, d[0].position.y)
		draw_rect(Rect2(a, titik(d[0].end.x, d[0].end.y) - a), d[1])
	for j in w.SUNGAI_ALUR:
		draw_line(titik(j[0], j[1]), titik(j[2], j[3]), Color("3fa9d6"), 4)
	for j in w.JALAN:
		draw_line(titik(j[0], j[1]), titik(j[2], j[3]), Color("e3c58a"), 2)
	for x in w.benda:
		var tujuan: bool = w.bawa.has(x)
		var p: Vector3 = x.tujuan.position if tujuan else x.node.position
		draw_circle(titik(p.x, p.z), 4, Color("5dff9a") if tujuan else Color("ffe066"))
	var l: Vector3 = w.lurah.position
	if w.portal.has(0):
		var gerbang = titik(w.PINTU.x,w.PINTU.z)
		draw_circle(gerbang,7,Color.WHITE)
		draw_circle(gerbang,5,Color("8651cf"))
	elif not w.aktif:
		draw_circle(titik(l.x, l.z), 5, Color("ff5d73"))
	var p: Vector3 = w.pemain.position
	var batas := Vector2.ONE * (9.0 + TEPI)
	var o := titik(p.x, p.z).clamp(batas, size - batas)
	var arah := Vector2.UP.rotated(-w.badan.rotation.y)
	draw_colored_polygon(PackedVector2Array([o + arah * 9, o + arah.rotated(2.5) * 6, o + arah.rotated(-2.5) * 6]), Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO, size).grow(-TEPI / 2), Color("fff6df"), false, TEPI)
