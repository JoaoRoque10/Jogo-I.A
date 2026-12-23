shader_type sky;
render_mode use_debanding;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453123);
}
float nuvem(vec2 p) {
	vec2 a = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),
		mix(hash(a+vec2(0,1)),hash(a+vec2(1,1)),f.x),f.y);
}
void sky() {
	float h = max(0.0,EYEDIR.y);
	vec2 p = EYEDIR.xz / (0.15 + h) * vec2(1.6,2.5);
	float n = nuvem(p)*0.52 + nuvem(p*2.4)*0.27 + nuvem(p*5.8)*0.14 + nuvem(p*11.3)*0.07;
	float sol = pow(max(0.0,dot(normalize(vec3(-0.38,0.14,-1.0)), EYEDIR)),24.0);
	vec3 poente = mix(vec3(0.78,0.49,0.33),vec3(0.21,0.28,0.41),smoothstep(0.015,0.4,h));
	poente += vec3(0.52,0.28,0.07)*sol;
	vec3 tempestade = mix(vec3(0.57,0.46,0.44),vec3(0.13,0.16,0.24),smoothstep(0.21,0.73,n));
	COLOR = mix(poente,tempestade,smoothstep(0.32,0.64,n)*smoothstep(0.025,0.15,h));
}
