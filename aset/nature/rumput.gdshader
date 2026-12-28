shader_type spatial;
render_mode cull_disabled;
void vertex(){
 float phase=MODEL_MATRIX[3].x*1.3+MODEL_MATRIX[3].z;
 VERTEX.x+=max(0.,VERTEX.y+.18)*sin(TIME*1.8+phase)*.22;
}
void fragment(){
 ALBEDO=mix(vec3(.07,.24,.036),vec3(.42,.69,.11),1.-UV.y);
}
