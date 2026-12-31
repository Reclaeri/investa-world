extends Node3D
# Model karakter utama + gerak prosedural (model tidak punya tulang/animasi)
const KODE = """shader_type spatial;
uniform sampler2D tekstur : source_color, filter_linear_mipmap_anisotropic;
uniform float ayun; uniform float kuat; uniform float udara; uniform float duduk;
uniform float pegang; uniform float geser; uniform float angkat;
vec3 putar_x(vec3 p, float y, float a) { p.y -= y; p.yz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p.yz; p.y += y; return p; }
void vertex() {
	float s = sign(VERTEX.x);
	float kaki = 1.0 - smoothstep(-0.38, -0.27, VERTEX.y);
	float tangan = smoothstep(0.25, 0.33, abs(VERTEX.x)) * step(-0.42, VERTEX.y) * (1.0 - step(0.24, VERTEX.y));
	VERTEX = mix(VERTEX, putar_x(VERTEX, -0.3, s * ayun * kuat * 0.75 - udara * (0.35 + s * 0.25) - duduk * 1.5), kaki);
	vec3 t = putar_x(VERTEX, 0.13, -s * ayun * kuat * 0.9 * (1.0 - pegang));
	vec2 q = t.xy - vec2(s * 0.28, 0.13);
	float a = s * udara * 1.5 * (1.0 - pegang) - s * pegang * 0.7;
	t.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q + vec2(s * 0.28, 0.13);
	// memegang benda: kedua tangan maju ke depan
	float ujung = clamp((abs(VERTEX.x) - 0.28) / 0.35, 0.0, 1.0);
	t = mix(t, putar_x(t, 0.13, -1.1 - angkat * step(s, 0.0)), pegang);
	t.x += geser * ujung;
	VERTEX = mix(VERTEX, t, tangan);
}
void fragment() { ALBEDO = texture(tekstur, UV).rgb; ROUGHNESS = 0.8; }"""
const SKALA_MODEL := 1.6
var bahan := ShaderMaterial.new()
var model: Node3D
var rangka: Skeleton3D
var debu := CPUParticles3D.new()
var fase := 0.0
var t := 0.0
var di_udara := false
var pantul := 0.0
var pegang := false      # sedang memegang alat
var menyapu := false
var menyiram := false
var angkat := 0.0       # ayunan tangan kanan saat memalu
var bungkuk := 0.0      # badan membungkuk saat mengangkat / menaruh
var sorak := 0.0        # sisa waktu lompat gembira
var bersepeda := false
var kayuh := 0.0
var laju_visual := 0.0
var memanjat := false
var fase_panjat := 0.0
var fase_panjat_visual := 0.0
var campur_panjat := 0.0
var rig_panjat_siap := false
var campur_udara := 0.0
var regang_visual := 0.0
var bob_visual := 0.0
var vertikal_sebelumnya := 0.0
var campur_lari := 0.0

func atur_naik(naik: bool):
	bersepeda = naik

func mulai_lompat():
	if not rig_panjat_siap:
		preload("res://scripts/inti/rig_panjat.gd").siapkan(model)
		rig_panjat_siap = true
	pantul = 0.0

func lompat_senang():
	sorak = 0.9

func _ready():
	# Pose model diubah tiap frame, jadi tidak ikut diinterpolasi fisika.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	model = load("res://aset/karakter/remake/Raka_Pixel_Denim.glb").instantiate()
	add_child(model)
	bahan.shader = Shader.new()
	bahan.shader.code = KODE
	for n in model.find_children("*", "Skeleton3D", true, false):
		rangka = n
		break
	debu.emitting = false
	debu.amount = 14
	debu.lifetime = 0.5
	debu.local_coords = false
	debu.mesh = SphereMesh.new()
	debu.mesh.radius = 0.1
	debu.mesh.height = 0.2
	debu.direction = Vector3.UP
	debu.spread = 70
	debu.initial_velocity_max = 1.5
	debu.scale_amount_min = 0.4
	add_child(debu)

var di_air := false

func atur_panjat(aktif: bool, fase_baru := 0.0):
	if aktif and not memanjat:
		campur_lari = 0.0
		if not rig_panjat_siap:
			preload("res://scripts/inti/rig_panjat.gd").siapkan(model)
			rig_panjat_siap = true
		fase_panjat_visual = fase_baru
	memanjat = aktif
	fase_panjat = fase_baru

func animasi_panjat(delta: float):
	campur_panjat = move_toward(campur_panjat,1.0 if memanjat else 0.0,delta*4.5)
	fase_panjat_visual = lerpf(fase_panjat_visual,fase_panjat,1.0-exp(-delta*18.0))
	var fase_kini := fase_panjat_visual
	var baur := smoothstep(0,1,campur_panjat)
	model.scale = Vector3.ONE * SKALA_MODEL
	model.position = Vector3(sin(fase_kini)*.012,0,0)*baur
	model.rotation = Vector3(.025*baur,PI,sin(fase_kini)*.014*baur)
	debu.emitting = false
	if not rangka: return
	var campur := 1.0-exp(-delta*12.0)
	var anim = preload("res://scripts/inti/animasi_remake.gd")
	for tulang in ["chest","hips"]: anim.putar(rangka,tulang,Vector3.ZERO,campur)
	for sisi in ["L","R"]:
		var ayun := sin(fase_kini + (0.0 if sisi=="L" else PI))
		var angkat_kaki := .5+.5*sin(fase_kini + (PI if sisi=="L" else 0.0))
		anim.putar(rangka,"upper_arm."+sisi,Vector3((-1.8+ayun*.22)*baur,0,0),campur)
		anim.putar(rangka,"forearm."+sisi,Vector3((-.16-ayun*.10)*baur,0,0),campur)
		anim.putar(rangka,"thigh."+sisi,Vector3((-.12-angkat_kaki*.48)*baur,0,0),campur)
		anim.putar(rangka,"shin."+sisi,Vector3((.12+angkat_kaki*.52)*baur,0,0),campur)
		if not memanjat and campur_panjat <= 0:
			anim.putar(rangka,"forearm."+sisi,Vector3.ZERO)

# Siklus jalan: paha berayun, lutut menekuk saat kaki maju, siku ikut mengayun.
func haluskan_langkah(kuat: float, campur: float, udara := 0.0, kecepatan_y := 0.0, lari := 0.0):
	if not rangka: return
	var anim = preload("res://scripts/inti/animasi_remake.gd")
	for sisi in ["L", "R"]:
		var tanda := 1.0 if sisi == "L" else -1.0
		var ayun := sin(fase) * tanda
		var maju := maxf(0.0, -cos(fase) * tanda)
		var lipat := smoothstep(-3,7,kecepatan_y)
		var paha_udara := (-.22-.35*lipat) if sisi == "L" else (-.10-.23*lipat)
		var lutut_udara := .18+.62*lipat if sisi == "L" else .12+.40*lipat
		anim.putar(rangka,"thigh."+sisi,Vector3(lerpf(ayun*lerpf(.55,1.02,lari)*kuat,paha_udara,udara),0,0),campur)
		anim.putar(rangka,"shin."+sisi,Vector3(lerpf((lerpf(.06,.14,lari)+maju*maju*lerpf(.85,1.45,lari))*kuat,lutut_udara,udara),0,0),campur)
		if not pegang:
			# Lengan berlawanan dengan kaki; siku menyusul sedikit di belakang bahu.
			var siku := 0.5 + 0.5 * sin(fase - 0.6) * tanda
			var napas := sin(t * 2.0) * 0.03 * (1.0 - kuat)
			anim.putar(rangka, "upper_arm." + sisi, Vector3(lerpf(-ayun*lerpf(.4,.85,lari)*kuat+napas,-.25,udara),0,-tanda*(.06*udara+.045*lari)), campur)
			anim.putar(rangka, "forearm." + sisi, Vector3(lerpf(lerpf(-.06-(.1+siku*.28)*kuat,-1.05-siku*.18,lari),-.25,udara),0,0), campur)

func _process(delta):
	if memanjat or campur_panjat > 0.0:
		animasi_panjat(delta)
		return
	var p := get_parent() as CharacterBody3D
	var target_laju := clampf(Vector2(p.velocity.x, p.velocity.z).length() / 10.0, 0.0, 1.5)
	laju_visual = lerpf(laju_visual, target_laju, 1.0 - exp(-delta * 9.0))
	if laju_visual < 0.01 and target_laju == 0.0: laju_visual = 0.0
	var laju := laju_visual
	var lantai := p.is_on_floor()
	var desa = p.get_parent()
	var lari: bool = bool(desa.sprint_aktif) and lantai and target_laju > .2 and not di_air and not bersepeda and not desa.duduk and not desa.terkunci
	campur_lari = lerpf(campur_lari,1.0 if lari else 0.0,1.0-exp(-delta*10))
	if lari and not rig_panjat_siap:
		preload("res://scripts/inti/rig_panjat.gd").siapkan(model)
		rig_panjat_siap = true
	t += delta
	# Irama langkah punya batas bawah supaya awal dan akhir jalan tidak seperti gerak lambat.
	if laju > 0.0 and lantai: fase = fmod(fase + delta * lerpf(4.0+7.0*minf(laju,1.2),17.5,campur_lari), TAU)
	if di_udara and lantai:
		pantul = clampf(absf(vertikal_sebelumnya)/16.0,.2,1)
	di_udara = not lantai
	vertikal_sebelumnya = p.velocity.y
	campur_udara = lerpf(campur_udara,0.0 if lantai else 1.0,1.0-exp(-delta*12))
	pantul = lerpf(pantul,0.0,1.0-exp(-delta*10))
	if not lantai and not rig_panjat_siap: mulai_lompat()
	bahan.set_shader_parameter("ayun", sin(fase))
	bahan.set_shader_parameter("kuat", move_toward(float(bahan.get_shader_parameter("kuat") if bahan.get_shader_parameter("kuat") != null else 0.0), laju if lantai else 0.0, delta * 6.0))
	bahan.set_shader_parameter("udara", lerpf(float(bahan.get_shader_parameter("udara") if bahan.get_shader_parameter("udara") != null else 0.0), 0.0 if lantai else 1.0, minf(delta * 12.0, 1.0)))
	var napas := sin(t * 2.5) * 0.008 * (1.0 - minf(laju, 1.0))
	var regang := clampf(p.velocity.y*.004,-.025,.035) if not lantai else -.05*pantul
	regang_visual = lerpf(regang_visual,regang,1.0-exp(-delta*14))
	var sy := 1.0 + napas + regang_visual
	model.scale = Vector3(2.0 - sy, sy, 2.0 - sy) * SKALA_MODEL
	var bob := (.5-.5*cos(fase*2))*lerpf(.045,.075,campur_lari)*minf(laju*1.6,1) if lantai else 0.0
	bob_visual = lerpf(bob_visual,bob,1.0-exp(-delta*14))
	model.position.y = bob_visual
	model.position.x = sin(fase)*.012*campur_lari*(1-campur_udara)
	model.rotation = Vector3(lerpf(lerpf(.075*laju,.22,campur_lari),-.035,campur_udara),PI,sin(fase)*.025*laju*(1-campur_udara))
	var sedang_duduk: bool = p.get_parent().duduk
	bahan.set_shader_parameter("duduk", 1.0 if sedang_duduk else 0.0)
	if sedang_duduk:
		bahan.set_shader_parameter("udara", 0.0)
		bahan.set_shader_parameter("kuat", 0.0)
		model.scale = Vector3.ONE * SKALA_MODEL
		model.position.y = -0.25 if p.get_parent().lokasi == 1 else -0.16
		model.rotation = Vector3(0, PI, 0)
	if bersepeda:
		model.position.y = 0.38
	bahan.set_shader_parameter("pegang", 1.0 if pegang else 0.0)
	var ayunan := sin(t * 9.0) if menyapu else 0.0
	bahan.set_shader_parameter("geser", -ayunan * 0.16)
	if menyapu:   # badan membungkuk dan ikut berayun
		model.rotation = Vector3(0.2, PI + ayunan * 0.18, 0)
	if menyiram:   # sedikit membungkuk ke arah tanaman
		model.rotation = Vector3(0.14, PI + sin(t * 3.0) * 0.07, 0)
	bahan.set_shader_parameter("angkat", angkat)
	if not sedang_duduk and not bersepeda:
		haluskan_langkah(minf(laju*1.6,1),1.0-exp(-delta*lerpf(16,22,campur_lari)),campur_udara,p.velocity.y,campur_lari*(1-campur_udara))
	else:
		preload("res://scripts/inti/animasi_remake.gd").pose(rangka, sin(kayuh) * 0.4 if bersepeda else sin(fase) * minf(laju, 1.0), "duduk" if sedang_duduk or bersepeda else "jalan", pegang or bersepeda, 1.0 - exp(-delta * 14.0))
	if rangka:
		var ayun_badan := sin(fase)*campur_lari*(1-campur_udara)
		var anim = preload("res://scripts/inti/animasi_remake.gd")
		anim.putar(rangka,"chest",Vector3(.025*campur_lari,ayun_badan*.07,0),1.0-exp(-delta*16))
		anim.putar(rangka,"hips",Vector3(0,-ayun_badan*.045,0),1.0-exp(-delta*16))
	if rangka and pegang:
		var gerak_tangan := sin(t * 9.0) * 0.25 if menyapu else 0.0
		preload("res://scripts/inti/animasi_remake.gd").putar(rangka, "upper_arm.R", Vector3(-0.9 - angkat + gerak_tangan, 0, 0))
		preload("res://scripts/inti/animasi_remake.gd").putar(rangka, "upper_arm.L", Vector3(-0.9 - gerak_tangan, 0, 0))
	if sorak > 0.0:   # dua lompatan kecil sambil mengangkat tangan
		sorak = maxf(sorak - delta, 0.0)
		var h := absf(sin(sorak / 0.9 * TAU))
		model.position.y += h * 0.55
		if not pegang:
			bahan.set_shader_parameter("udara", h)
	if bungkuk > 0.0:
		model.rotation.x = bungkuk * 0.55
		model.position.y -= bungkuk * 0.12
	debu.emitting = not di_air and not sedang_duduk and lantai and (laju > 0.5 or pantul > 0.3)
