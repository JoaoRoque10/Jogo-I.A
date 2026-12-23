shader_type spatial;
render_mode diffuse_burley, specular_disabled;
varying vec3 posicao;
varying float topo;

void vertex() {
	posicao = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	topo = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
}

void fragment() {
	// Os veios são contínuos entre faces. O musgo privilegia planos voltados para cima.
	vec3 p = posicao;
	float veios = sin(p.x * 4.1 + p.y * 1.5) * cos(p.z * 3.2) + 0.44 * sin(p.z * 8.7 + p.x * 6.3);
	float verde = smoothstep(0.78, 0.88, topo + veios * 0.25);
	float variacao = sin(p.x * 0.8 + p.z * 1.7) * 0.024;
	vec3 rocha = vec3(0.134, 0.137, 0.153) + variacao;
	vec3 musgo = vec3(0.093, 0.143, 0.049) + veios * 0.024;
	ALBEDO = mix(rocha, musgo, verde);
	if (OUTPUT_IS_SRGB) {
		ALBEDO = pow(ALBEDO, vec3(1.0 / 2.2));
	}
	ROUGHNESS = 0.96;
}
