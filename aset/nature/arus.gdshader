shader_type spatial;
uniform vec2 pusat=vec2(-31.,19.);
uniform float lebar=3.;
uniform float jenis=0.;
uniform bool jalur_sungai=false;
uniform sampler2D tepi_sungai : filter_linear, repeat_disable;
uniform vec4 area_sungai;
varying vec2 dunia;
float acak(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float halus(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(acak(i), acak(i + vec2(1, 0)), f.x), mix(acak(i + vec2(0, 1)), acak(i + vec2(1, 1)), f.x), f.y);
}
float riak(vec2 p, vec2 v, float fase) {
	vec2 q = p - v * (fase - 0.5) * 3.0;
	return halus(q * 0.35) * 0.65 + halus(q * 0.9 + vec2(0.0,TIME * 0.14)) * 0.35;
}
float ombak_desa(vec2 p,vec2 v,float t) {
	return mix(riak(p,v,t),riak(p,v,fract(t+0.5)),abs(t*2.0-1.0));
}
void air_desa(vec2 p, vec2 arah, float s, out vec3 warna, out vec3 normal_air) {
	float dangkal = smoothstep(2.5,5.6,s);
	vec2 v = arah * mix(1.65,0.48,dangkal);
	float t = fract(TIME / 3.0);
	float n = ombak_desa(p,v,t);
	vec2 pusaran = (p - vec2(-36.,19.))*vec2(1.0,1.0);
	float jejak = smoothstep(-0.8,0.2,pusaran.x)*(1.0-smoothstep(0.0,6.0,pusaran.x));
	jejak *= 1.0-smoothstep(0.3,1.2+0.12*max(pusaran.x,0.0),abs(pusaran.y));
	float busa = (smoothstep(4.65,5.55,s)*0.56 + jejak*0.93)*smoothstep(0.43,0.69,n);
	// Warna dan kemiringan ombak Knowledge Island, mengikuti arah arus desa.
	vec3 dasar = mix(vec3(0.03,0.17,0.30),vec3(0.10,0.40,0.52),n);
	warna = mix(dasar,vec3(0.75,0.88,0.92),clamp(busa+smoothstep(0.72,0.84,n)*0.6,0.0,1.0));
	vec2 g = vec2(ombak_desa(p+vec2(0.4,0.0),v,t)-n,ombak_desa(p+vec2(0.0,0.4),v,t)-n);
	normal_air = normalize(vec3(-g.x*1.6,1.0,-g.y*1.6));
}

void vertex(){dunia=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 p=dunia-pusat;
 vec2 arah=vec2(1.,0.);
 float s=abs(p.y)/lebar;
 vec2 sampel=dunia;
 if(jalur_sungai){
  vec3 tepi=texture(tepi_sungai,(dunia-area_sungai.xy)/area_sungai.zw).rgb;
  float garis=(tepi.r-.5)*8.;
  if(garis>.9){discard;}
  arah=normalize(tepi.gb*2.-1.+vec2(.0001,0.));
  s=smoothstep(-3.0,.5,garis);
 }else if(jenis>1.5){
  arah=vec2(.52,.22);
  vec2 b=abs(dunia)/vec2(270.,230.);
  s=1.-smoothstep(1.02,1.15,pow(b.x,4.)+pow(b.y,4.));
 }else if(jenis>.5){
  s=length(p/vec2(lebar*2.,lebar));
  arah=vec2(.25,.12);
 }
 vec3 air;vec3 n;
 air_desa(sampel,arah,clamp(s,0.,1.)*5.6,air,n);
 ALBEDO=air;
 NORMAL=normalize(mat3(VIEW_MATRIX)*n);
 ROUGHNESS=jalur_sungai ? .23 : .31;
 SPECULAR=jalur_sungai ? .48 : .36;
}
