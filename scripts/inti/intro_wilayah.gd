extends "res://scripts/knowledge/intro.gd"

var nama_wilayah: String
var nomor := Label.new()

func mulai():
	super.mulai()
	kamera.look_at_from_position(adegan[0][2], adegan[0][4])
	atur_kamera(0)
	for label in get_parent().find_children("*", "Label3D", true, false):
		if label.visible:
			label.hide()
			disembunyikan.append(label)
	lapis.add_child(nomor)
	nomor.position = Vector2(20, 13)
	nomor.add_theme_font_size_override("font_size", 19)
	nomor.add_theme_color_override("font_color", Color("ffda80"))

func _process(delta: float):
	super._process(delta)
	if jalan and not is_queued_for_deletion():
		var i := mini(int(waktu / LAMA), adegan.size() - 1)
		atur_kamera(i)
		nomor.text = "%s   %d/%d" % [nama_wilayah, i + 1, adegan.size()]

func atur_kamera(i: int):
	var layar := get_viewport().get_visible_rect().size
	var sempit := layar.x < layar.y * 1.4
	kamera.keep_aspect = Camera3D.KEEP_WIDTH if sempit else Camera3D.KEEP_HEIGHT
	kamera.fov = 68 if sempit else 52
	kamera.v_offset = -kamera.position.distance_to(adegan[i][4]) * .065

func _unhandled_input(e):
	if jalan and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		selesai()

func _exit_tree() -> void:
	super._exit_tree()
	if is_instance_valid(nomor) and nomor.get_parent() == null:
		nomor.free()