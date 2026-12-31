extends Node
# Musik latar dan suasana perpustakaan, dibuat lewat kode (berulang tanpa putus).

const LAJU = 11025

func _ready():
	_putar(_musik(), -20.0)
	_putar(_suasana(), -24.0)

func _putar(isi: PackedByteArray, db: float):
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = LAJU
	w.data = isi
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = isi.size() / 2
	var p := AudioStreamPlayer.new()
	p.bus = "Musik"
	p.stream = w
	p.volume_db = db
	add_child(p)
	p.play()

func _musik() -> PackedByteArray:
	var nada := [261.6, 329.6, 392.0, 329.6, 293.7, 349.2, 440.0, 349.2, 261.6, 329.6, 392.0, 523.3, 246.9, 293.7, 392.0, 293.7]
	var n := int(LAJU * 0.6)
	var d := PackedByteArray()
	d.resize(nada.size() * n * 2)
	for k in nada.size():
		for i in n:
			var amp := minf(1.0, i / 400.0) * (1.0 - float(i) / n)
			var t := float(i) / LAJU
			d.encode_s16((k * n + i) * 2, int((sin(TAU * nada[k] * t) + 0.4 * sin(TAU * nada[k] * 0.5 * t)) * 7000 * amp))
	return d

func _suasana() -> PackedByteArray:
	var r := RandomNumberGenerator.new()
	r.seed = 4
	var n := LAJU * 8
	var d := PackedByteArray()
	d.resize(n * 2)
	var halus := 0.0
	for i in n:
		halus = lerpf(halus, r.randf_range(-1.0, 1.0), 0.04)
		var v := halus * 2500.0
		var kertas := i % (LAJU * 4) - LAJU * 2  # sesekali bunyi halaman dibalik
		if kertas >= 0 and kertas < 3000:
			v += r.randf_range(-1.0, 1.0) * 2500.0 * sin(PI * kertas / 3000.0)
		d.encode_s16(i * 2, int(v))
	return d
