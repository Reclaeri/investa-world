extends Node

var path := ""
var gaya := "idle"
var berjalan := false
var balik := false
var jeda := 0.0
static var frame_terakhir := -1
static var dibuat_di_frame := 0

func _ready():
	jeda = randf() * 0.3

func _process(delta):
	jeda -= delta
	if jeda > 0.0: return
	jeda = 0.3
	var induk := get_parent() as Node3D
	var kamera := get_viewport().get_camera_3d()
	if not induk or not kamera or induk.global_position.distance_squared_to(kamera.global_position) > 85.0 * 85.0:
		return
	var frame := Engine.get_process_frames()
	if frame != frame_terakhir:
		frame_terakhir = frame
		dibuat_di_frame = 0
	if dibuat_di_frame >= 2:
		jeda = 0.02
		return
	dibuat_di_frame += 1
	var model: Node3D = load("res://scripts/inti/model_warga.gd").pasang_aset(induk, path, 1.2, berjalan, balik)
	for animasi in model.get_children():
		if animasi.get_script() == load("res://scripts/inti/animasi_remake.gd"):
			animasi.mode = gaya
	queue_free()
