extends Node3D
# Saat pemain di dalam, atap dan dinding yang menghalangi kamera disembunyikan.
var kotak: Rect2
var atap: Node3D
var dinding := []   # [simpul, arah_luar, pusat]

func _process(_delta: float):
	var p = get_parent().get("pemain")
	var k := get_viewport().get_camera_3d()
	if p == null or k == null:
		return
	# Mask pemain sudah diatur sekali di main.gd.
	var di_dalam := kotak.has_point(Vector2(p.position.x, p.position.z))
	atap.visible = not di_dalam
	for d in dinding:
		d[0].visible = not di_dalam or (k.global_position - d[2]).dot(d[1]) <= 0.0
