extends Control
var w
var besar:=false
var skala:=1.55
var tengah:=Vector2.ZERO
var tombol=Button.new()
const KREM=Color("fff6df")
const GELAP=Color("173748")
const KUNING=Color("ffe066")
const DARAT=Color("548644")
const AIR=Color("379fc6")
const ZONA=[
	[-36,-12,23,17,"419e85","Daur ulang"],
	[0,-36,23,17,"638fc7","Lab"],
	[36,-12,23,17,"d4933f","Energi"],
	[30,20,46,16,"bf8a61","Warga"],
	[-20,9,16,10,"87ab4e","Taman"]]

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	add_child(tombol)
	tombol.focus_mode=Control.FOCUS_NONE
	tombol.add_theme_font_size_override("font_size",14)
	tombol.pressed.connect(ubah)
	get_viewport().size_changed.connect(atur)
	atur()

func ubah():
	if w.terkunci:return
	besar=not besar
	atur()

func atur():
	var layar=get_viewport_rect().size
	skala=minf((layar.x-38)/620.,(layar.y-36)/554.) if besar else 1.65
	size=Vector2(620,554)*skala if besar else Vector2(229,180)
	position=(layar-size)*.5 if besar else Vector2(16,100)
	z_index=30 if besar else 0
	tombol.text="Tutup (M)" if besar else "M"
	tombol.size=Vector2(91 if besar else 27,25)
	tombol.position=Vector2(size.x-tombol.size.x-5,5)

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_M or (besar and e.physical_keycode==KEY_ESCAPE):
			ubah()
			get_viewport().set_input_as_handled()

func pos(x,z):return Vector2(x,z)*skala+tengah
func titik(p):return pos(p.x,p.z)
func teks(p,s,u=14):
	var font=ThemeDB.fallback_font
	var asal=p+Vector2(-240,u*.36)
	draw_string_outline(font,asal,s,HORIZONTAL_ALIGNMENT_CENTER,480,u,4,GELAP)
	draw_string(font,asal,s,HORIZONTAL_ALIGNMENT_CENTER,480,u,Color.WHITE)
func _process(_dt):
	if besar and w.terkunci:
		besar=false
		atur()
	queue_redraw()

func _draw():
	var j=w.dunia.jelajah
	tengah=size*.5
	if not besar:tengah-=Vector2(w.pemain.position.x,w.pemain.position.z)*skala
	draw_rect(Rect2(Vector2.ZERO,size),AIR.darkened(.4))
	var tepi=PackedVector2Array()
	for i in 96:
		var q=Vector2.RIGHT.rotated(i*TAU/96)
		tepi.append(tengah+j.BATAS*skala*Vector2(sign(q.x)*sqrt(abs(q.x)),sign(q.y)*sqrt(abs(q.y))))
	draw_colored_polygon(tepi,DARAT)
	for a in ZONA:
		var luas=Vector2(a[2],a[3])*skala
		draw_rect(Rect2(pos(a[0],a[1])-luas*.5,luas),Color(a[4]))
	draw_line(pos(-66,19),pos(4,19),AIR,6*skala)
	draw_line(pos(-266,-10),pos(-209,-10),AIR,14*skala)
	draw_circle(pos(-54,19),9*skala,AIR)
	draw_circle(pos(99,115),7*skala,AIR)
	for r in j.RUTE:
		var garis=PackedVector2Array()
		for a in r:garis.append(pos(a[0],a[1]))
		draw_polyline(garis,Color("e4bd85"),2.6 if not besar else 1.7,true)
	for a in j.UTAMA:draw_line(pos(a[0],a[1]),pos(a[2],a[3]),Color("fae0a7"),3.3 if not besar else 2.1,true)
	if besar:
		for i in j.TEMPAT.size():
			var a=j.TEMPAT[i]
			var q=pos(a[0],a[1])
			draw_circle(q,4,GELAP)
			draw_circle(q,2.8,Color("87ffdb") if i in w.kunjungan else KREM)
			teks(Vector2(clampf(q.x,72,size.x-72),q.y+(-17 if abs(a[0])>195 else 17)),a[2],13)
		teks(pos(0,-57),"Lab",13)
		teks(pos(-49,-26),"Daur ulang",13)
		teks(pos(46,-26),"Energi",13)
		teks(pos(0,45),"Plaza",13)
		teks(Vector2(size.x*.5,21),"Innovation & Nature Island",18)
		teks(Vector2(size.x*.5,size.y-20),"Putih = kamu    •    Kuning = tujuan    •    Hijau = antar",14)
	var kamu=titik(w.pemain.position)
	var tujuan=titik(w.sasaran)
	var warna=w.penanda.modulate if w.tahap!=22 else Color("c7a5ff")
	var delta=tujuan-kamu
	var batas=size*.5-Vector2(15,15)
	var skala_tepi=maxf(absf(delta.x)/batas.x,absf(delta.y)/batas.y)
	if not besar and skala_tepi>1:
		tujuan=kamu+delta/skala_tepi
		if tujuan.x>size.x-38 and tujuan.y<38:tujuan.y=39
	if delta.length()>14:
		draw_dashed_line(kamu,tujuan,warna,2.1,5)
	draw_circle(tujuan,8+sin(w.t*4),GELAP)
	draw_circle(tujuan,6,warna)
	var arah=Vector2.UP.rotated(-w.badan.rotation.y)
	for i in [12,9]:
		draw_colored_polygon(PackedVector2Array([kamu+arah*i,kamu+arah.rotated(2.48)*i*.8,kamu+arah.rotated(-2.48)*i*.8]),Color.WHITE if i==9 else GELAP)
	draw_rect(Rect2(Vector2.ZERO,size).grow(-1.5),KREM,false,3)
