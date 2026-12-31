shader_type spatial;
uniform sampler2D lintasan : filter_linear, repeat_disable;
uniform vec4 galian = vec4(0.);
uniform vec2 penutup_galian;
uniform sampler2D tepi_sungai : filter_linear, repeat_disable;
uniform vec4 area_sungai;
varying vec2 p;
float acak(vec2 v) {
 vec3 r=fract(vec3(v.xyx)*vec3(.1031,.1030,.0973));
 r+=dot(r,r.yzx+33.33);
 return fract((r.x+r.y)*r.z);
}
float halus(vec2 q) {
 vec2 i=floor(q),f=fract(q);
 f=f*f*(3.-2.*f);
 return mix(mix(acak(i),acak(i+vec2(1,0)),f.x),mix(acak(i+vec2(0,1)),acak(i+1.),f.x),f.y);
}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 bool di_bawah_jalan=p.x>penutup_galian.x && p.x<penutup_galian.y;
 if(!di_bawah_jalan && p.x>galian.x && p.x<galian.y && abs(p.y-galian.z)<galian.w){discard;}
 vec2 d=texture(lintasan,p/vec2(560.,480.)+.5).rg;
 float n=halus(p*.19);
 float mikro=halus(p*vec2(14.,6.));
 vec3 rumput=mix(vec3(.142,.352,.068),vec3(.306,.542,.127),.65*n+.35*halus(p*.65));
 rumput*=.92+.16*mikro;
 vec2 tepi=abs(p)/vec2(270.,230.);
 float bibir=pow(tepi.x,4.)+pow(tepi.y,4.);
 vec3 pasir=vec3(.81,.663,.389)*(.89+.18*mikro);
 vec3 c=mix(rumput,pasir,smoothstep(.79,.89,bibir+.07*n));
 if(d.g>0.03){
  vec3 jalan=mix(vec3(.48,.307,.149),vec3(.704,.501,.253),halus(p*.67))*(.86+.24*mikro);
  vec2 sel=p*3.4;
  float batu=(1.-smoothstep(.13,.27,length((fract(sel)-.5)*vec2(.86,1.36))))*step(.78,acak(floor(sel)));
  jalan=mix(jalan,vec3(.68,.59,.43),batu);
  jalan*=1.-.1*(1.-smoothstep(.02,.075,abs(d.g-.66)));
  c=mix(c,jalan,smoothstep(.19,.36,d.g+.13*(mikro-.5)));
 }
 if(d.r>0.02){
  vec2 q=p/vec2(1.1,.62);
  q.x+=.5*mod(floor(q.y),2.);
  vec2 f=abs(fract(q)-.5);
  float s=max(f.x,f.y);
  float nat=smoothstep(.467-fwidth(s)*.4,.486+fwidth(s)*.4,s);
  vec3 paving=mix(vec3(.605,.499,.344),vec3(.825,.736,.559),acak(floor(q)));
  paving=mix(paving,vec3(.39,.337,.25),.59*nat)*(.96+.08*mikro);
  float garis=1.-smoothstep(.012,.028,abs(d.r-.32));
  paving=mix(paving,vec3(.044,.397,.371),garis);
  paving=mix(vec3(.855,.796,.657),paving,smoothstep(.217,.245,d.r));
  c=mix(c,paving,smoothstep(.164,.206,d.r));
 }
 vec2 koordinat_air=(p-area_sungai.xy)/area_sungai.zw;
 if(all(greaterThanEqual(koordinat_air,vec2(0.))) && all(lessThanEqual(koordinat_air,vec2(1.)))){
  float tepi_air=(texture(tepi_sungai,koordinat_air).r-.5)*8.;
  float batas=1.1+(halus(p*.42)-.5)*.56;
  vec3 lumpur=mix(vec3(.22,.15,.095),vec3(.42,.28,.16),smoothstep(-.9,.8,tepi_air));
  c=mix(lumpur*(.85+.29*halus(p*4.5)),c,smoothstep(.20,batas,tepi_air));
 }
 ALBEDO=c;
 vec2 grad=vec2(halus(p*vec2(14.,6.)+vec2(.12,0.)),halus(p*vec2(14.,6.)+vec2(0.,.12)))-mikro;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(-grad.x,0.,-grad.y)*.16);
 ROUGHNESS=clamp(.96-d.r*.23+(mikro-.5)*.06,0.,1.);
}
