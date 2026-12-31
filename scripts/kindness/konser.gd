extends Control

signal tuntas
const PALET = [Color("ff887d"),Color("ffda70"),Color("67e4cc")]
const NADA = [392,440,523,440,392,330,392,523,587,523,440,392]
const POLA = [0,1,2,1,0,2,1,0,2,2,1,0]
const TUTS = ["A","S","D"]
var dunia
var lajur := 1
var tempo := 1.0
var toleransi := 0.3
var waktu := 0.0
var ketukan := 2
var target := 6
var skor := 0
var kombo := 0
var terbaik := 0
var pesan := "Siap?"
var kilau := 0.0
var selesai := false
var aktif := false
var dasar := Color("183453")
var klik: AudioStreamPlayer

func mulai(w):
	dunia = w
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lajur = 1+w.jenjang
	tempo = [1.05,0.85,0.68][w.jenjang]
	toleransi = [0.39,0.30,0.24][w.jenjang]
	target = [6,8,12][w.jenjang]
	klik = AudioStreamPlayer.new()
	klik.bus = "Efek"
	klik.volume_db = -13
	add_child(klik)
	var data = PackedByteArray()
	for i in 1800:
		var v = int(sin(TAU*146.8*i/22050)*18000*pow(1.0-i/1800.0,3))
		data.append(v&255)
		data.append((v>>8)&255)
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.data = data
	klik.stream = wav

func jalur(i:int) -> int:
	return POLA[(i-2)%POLA.size()]%lajur

func _process(delta):
	if not aktif or selesai: return
	var lama = floori(waktu/tempo)
	waktu += delta
	kilau = maxf(0,kilau-delta*2.2)
	if floori(waktu/tempo)>lama:
		klik.play()
	if waktu > ketukan*tempo+toleransi:
		kombo = 0
		pesan = "Coba nada berikutnya!"
		ketukan += 1
	queue_redraw()

func ketuk(i:int):
	if selesai: return
	if not aktif:
		aktif = true
		pesan = "Ikuti ketukan!"
		klik.play()
		return
	var beda = absf(waktu-ketukan*tempo)
	if beda>toleransi or i!=jalur(ketukan):
		pesan = "Tunggu lingkaran!" if beda>toleransi else "Ikuti warna nada!"
		kombo = 0
		return
	dunia.bunyi([NADA[skor],NADA[skor]])
	skor += 1
	kombo += 1
	terbaik = maxi(kombo,terbaik)
	ketukan += 1
	kilau = 1
	pesan = "Pas sekali!" if beda<0.11 else "Bagus!"
	if skor == target:
		selesai = true
		pesan = "Konser berhasil!   Kombo terbaik x%d" % terbaik
		dunia.badan.lompat_senang()
		dunia.confetti(dunia.pemain.position)
		queue_redraw()
		await get_tree().create_timer(1.35).timeout
		tuntas.emit()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var i = [KEY_A,KEY_S,KEY_D].find(e.physical_keycode)
		if e.physical_keycode == KEY_SPACE and (lajur==1 or not aktif): i = 0
		if i>=0 and i<lajur:
			get_viewport().set_input_as_handled()
			ketuk(i)

func _gui_input(e):
	if (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		accept_event()
		var p = (e.position-size/2)/skala()+Vector2(420,260)
		if not aktif:
			ketuk(0)
		elif p.x>=120 and p.x<720 and p.y>120:
			ketuk(int((p.x-120)*lajur/600))

func skala():
	return minf(size.x/850,size.y/540)

func kotak(r:Rect2,c:Color,radius:int):
	var gaya = StyleBoxFlat.new()
	gaya.bg_color = c
	gaya.set_corner_radius_all(radius)
	draw_style_box(gaya,r)

func teks(t:String,y:float,uk:int,c=Color.WHITE,x=420.0):
	draw_string(ThemeDB.fallback_font,Vector2(x-410,y),t,HORIZONTAL_ALIGNMENT_CENTER,820,uk,c)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("101c37bb"))
	draw_set_transform(size/2-Vector2(420,260)*skala(),0,Vector2.ONE*skala())
	kotak(Rect2(0,0,840,520),dasar,36)
	teks("Konser Persahabatan",45,32,PALET[1])
	teks("Nada %d / %d      Kombo x%d" % [skor,target,kombo],80,21)
	for i in target:
		kotak(Rect2(120+i*600.0/target,94,600.0/target-5,9),PALET[2] if i<skor else Color("406383"),4)
	var lebar = 600.0/lajur
	for i in lajur:
		var x = 120+(i+0.5)*lebar
		var c = PALET[i]
		kotak(Rect2(x-lebar/2+4,120,lebar-8,298),Color("102642"),20)
		kotak(Rect2(x-lebar/2+9,352,lebar-18,60),c,16)
		teks("SPASI" if lajur==1 else TUTS[i],391,24,dasar,x)
		draw_arc(Vector2(x,311),30+kilau*6,0,TAU,48,c,5,true)
		for j in range(ketukan,ketukan+3):
			if jalur(j)!=i or selesai or not aktif: continue
			var y = 311-(j-waktu/tempo)*86
			if y<143 or y>349: continue
			draw_circle(Vector2(x,y),21,c)
			draw_circle(Vector2(x-5,y-6),6,Color.WHITE)
	for i in 2:
		for j in 6:
			var h = 8+absf(sin(waktu*PI/tempo+j*0.7))*27+kilau*16
			kotak(Rect2(47+i*724,150+j*43,h,14),PALET[j%3],7)
	if not aktif:
		kotak(Rect2(170,178,500,74),PALET[1],22)
		teks("Sentuh atau tekan Spasi untuk mulai",224,23,dasar)
	teks(pesan,460,25,PALET[1])
	teks("Saat nada masuk lingkaran, ketuk tombol di bawahnya.",493,19)
