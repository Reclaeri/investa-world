extends RefCounted
# Satu mesh per varietas, dipakai ulang sepanjang baris kebun.
const ANGIN = """shader_type spatial;
render_mode cull_disabled;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float ombak = sin(TIME*1.6+p.x*0.58+p.z*0.4);
	VERTEX.x += UV.x * ombak * 0.075;
	VERTEX.y += UV.x * sin(TIME*2.1+p.z*0.9) * 0.055;
}
void fragment(){
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.88;
}"""
var st: SurfaceTool
var rng := RandomNumberGenerator.new()
var bahan := ShaderMaterial.new()
const ATAS = Vector3.UP

func arah(a:float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func segi(a:Vector3,b:Vector3,c:Vector3,warna:Color,gerak:=Vector3.ZERO):
	var normal = (c-a).cross(b-a)
	if normal.length_squared()<0.0000000001: return
	st.set_normal(normal.normalized())
	st.set_color(warna)
	st.set_uv(Vector2(gerak.x,0))
	st.add_vertex(a)
	st.set_uv(Vector2(gerak.y,0))
	st.add_vertex(b)
	st.set_uv(Vector2(gerak.z,0))
	st.add_vertex(c)

# Profil melintang untuk batang, buah lengkung, dan tajuk bersegi.
func profil(titik:Array, radius:Array, warna:Color, sisi:=7, pipih:=1.0):
	var awal = []
	for j in titik.size():
		var lingkar = []
		for i in sisi:
			var d = arah(TAU*i/sisi)
			d.z *= pipih
			lingkar.append(titik[j]+d*radius[j])
		if j>0:
			var cat = warna.darkened(0.17*(1.0-float(j)/(titik.size()-1)))
			for i in sisi:
				var k = (i+1)%sisi
				segi(awal[i],lingkar[k],lingkar[i],cat)
				segi(awal[i],awal[k],lingkar[k],cat)
		awal = lingkar

func bulat(p:Vector3,r:float,h:float,c:Color,lebar:=1.0):
	profil([p-ATAS*h,p-ATAS*h*0.42,p+ATAS*h*0.31,p+ATAS*h*0.78,p+ATAS*h],
		[0,r*0.92,r,r*0.66,0],c,7,lebar)

func daun(p:Vector3,a:float,panjang:float,lebar:float,naik:float,lengkung:float,c:Color,besar:=false):
	var d = arah(a)
	var samping = arah(a-PI/2)
	var jumlah = 10 if besar else 3
	var pusat = p
	for i in jumlah:
		var t = float(i)/jumlah
		var u = float(i+1)/jumlah
		var ujung = p+d*panjang*u+ATAS*(naik*u+lengkung*4*u*(1-u))
		var r0 = lebar*pow(sin(PI*t),0.65)
		var r1 = lebar*pow(maxf(0,sin(PI*u)),0.65)
		for sisi in [-1,1]:
			var cat = c if sisi==1 else c.lightened(0.09)
			var lipat = samping*sisi-ATAS*(0.32+0.08*sisi)
			var kiri = pusat+lipat*r0
			var kanan = ujung+lipat*r1
			if besar and i in [4,7,8] and (i+sisi*2)%3!=0:
				kiri += d*0.14-lipat*r0*0.27
			if sisi==1:
				segi(pusat,kiri,ujung,cat,Vector3(t,t,u))
				segi(kiri,kanan,ujung,cat,Vector3(t,u,u))
			else:
				segi(pusat,ujung,kiri,cat,Vector3(t,u,t))
				segi(kiri,ujung,kanan,cat,Vector3(t,u,u))
		if besar:
			var rusuk = samping*0.036
			var awal = pusat+ATAS*0.012
			var akhir = ujung+ATAS*0.012
			segi(awal-rusuk,awal+rusuk,akhir+rusuk,Color("bdd957"),Vector3(t,t,u))
			segi(awal-rusuk,akhir+rusuk,akhir-rusuk,Color("bdd957"),Vector3(t,u,u))
		pusat = ujung

func pisang():
	var pucuk = Vector3(0.16,4.25,0)
	profil([Vector3.ZERO,ATAS*0.5,ATAS*2.65,pucuk],[0.53,0.43,0.31,0.23],Color("9ab943"),9)
	for i in 7:
		var d = arah(i*TAU/7)
		var h = rng.randf_range(1.2,3.4)
		segi(d*0.52,d*0.38+ATAS*h,arah((i+1)*TAU/7)*0.52,Color("bc9243") if i%2 else Color("769b35"))
		daun(d*0.24,i*TAU/7,1.05,0.26,0.45,0.38,Color("659f34"))
	for i in 12:
		var a = i*2.4
		var h = -0.95+i*0.31
		var c = [Color("25834b"),Color("40a64b"),Color("77be39"),Color("a3cd3d")][i/3]
		daun(pucuk,a,3.28-0.12*i,0.68-i*0.016,h,rng.randf_range(0.72,1.18),c,true)
	# Tandan berada di sisi jalan, ujung buah melengkung ke atas.
	var p = Vector3(0.16,3.55,1.08)
	profil([p-ATAS*1.46,p,pucuk+Vector3(0,0.15,0.78),pucuk],[0.045,0.11,0.12,0.12],Color("769637"))
	for j in 4:
		for i in 8:
			var d = arah(TAU*i/8+0.38*j)
			var q = p-ATAS*0.29*j+d*0.13
			var ujung = q+d*(0.44-0.035*j)+ATAS*0.26
			profil([q,q+d*0.22-ATAS*0.045,ujung-ATAS*0.18-d*0.035,ujung,ujung+ATAS*0.04],[0.05,0.118,0.108,0.053,0],Color("ffcc2e").lerp(Color("d6d936"),j*0.18),5)
	var hati = p-ATAS*1.44
	profil([hati-ATAS*0.48,hati,hati+ATAS*0.22,hati+ATAS*0.31],[0,0.25,0.18,0],Color("bd3461"))

func buah(mangga:bool):
	var kulit = Color("935630")
	profil([Vector3.ZERO,ATAS*0.6,ATAS*2.3,ATAS*3.8],[0.58,0.39,0.32,0.19],kulit,8)
	for i in 6:
		var d = arah(i*TAU/6)
		profil([d*0.82,d*0.28+ATAS*0.48,ATAS*0.95],[0.14,0.23,0.12],kulit,5)
		var pusat = d*1.15+ATAS*rng.randf_range(3.28,3.9)
		profil([ATAS*1.78,d*0.82+ATAS*2.65,pusat],[0.22,0.17,0.12],kulit,6)
		var hijau = Color("268457") if mangga else Color("499a34")
		bulat(pusat,1.37,1.32,hijau.lightened(rng.randf_range(0,0.13)))
		for j in 2:
			var a = i*TAU/6+j*0.36-0.18
			var q = pusat+arah(a)*1.24-ATAS*(0.46+j*0.42)
			profil([q,q+ATAS*0.7],[0.027,0.035],Color("678034"),4)
			if mangga:
				profil([q-ATAS*0.44+arah(a)*0.09,q-ATAS*0.18,q+ATAS*0.15,q+ATAS*0.34],[0,0.21,0.26,0],Color("ffd244").lerp(Color("ff9635"),rng.randf()),7)
			else:
				bulat(q,0.25,0.25,Color("ff9222").lightened(0.09*j))
			daun(q+ATAS*0.28,a+0.86,0.49,0.15,0.04,0.13,Color("9dd445"))
		for k in 5:
			var a = i*TAU/6+k*0.38-0.76
			daun(pusat+arah(a)*0.91+ATAS*0.54,a,0.9,0.24,-0.56 if mangga else -0.26,0.24,hijau.lightened(0.22))
	bulat(ATAS*4.59,1.94,1.62,Color("58a938") if mangga else Color("78b940"))
	bulat(ATAS*5.66+Vector3(0.4,0,0.1),1.18,0.91,Color("8bc647"))
	for i in 10:
		daun(arah(i*0.628)*0.42,i*0.628,0.74,0.19,0.28,0.21,Color("76ad39"))

func teh():
	for i in 5:
		var p = arah(i*TAU/5)*0.48+ATAS*rng.randf_range(0.53,0.68)
		bulat(p,0.79,0.59,Color("287945").lightened(0.04*i))
		for j in 5:
			var a = i*TAU/5+(j-2)*0.8
			daun(p+ATAS*0.44,a,0.63,0.195,0.1,0.16,Color("67b446"))
		for sisi in [-1,1]:
			daun(p+ATAS*0.5,i*1.26+sisi,0.31,0.13,0.31,0.09,Color("b3da4d"))

func bangun(w):
	rng.seed = 170
	bahan.shader = Shader.new()
	bahan.shader.code = ANGIN
	for jenis in ["Pisang","Jeruk","Mangga","Teh"]:
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		match jenis:
			"Pisang": pisang()
			"Teh": teh()
			_: buah(jenis=="Mangga")
		st.index()
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = st.commit()
		m.instance_count = {"Pisang":6,"Jeruk":18,"Mangga":18,"Teh":56}[jenis]
		for i in m.instance_count:
			var p: Vector3
			match jenis:
				"Pisang": p = Vector3(24+i*9,0,120)
				"Jeruk": p = Vector3(22+(i%6)*9,0,150+(i/6)*11)
				"Mangga": p = Vector3(-36+(i%6)*6.8,0,150+(i/6)*11)
				"Teh": p = Vector3(-36+(i%14)*2.6,0,113+(i/14)*4.5)
			var a = rng.randf_range(-0.46,0.46) if jenis=="Pisang" else rng.randf()*TAU
			var skala = rng.randf_range(0.92,1.07)
			m.set_instance_transform(i,Transform3D(Basis(ATAS,a).scaled(Vector3.ONE*skala),p))
			if jenis!="Teh":
				w.tembok(p+ATAS*1.4,Vector3(0.72,2.8,0.72))
		var kelompok = MultiMeshInstance3D.new()
		kelompok.name = "Kebun"+jenis
		kelompok.multimesh = m
		kelompok.material_override = bahan
		w.add_child(kelompok)
