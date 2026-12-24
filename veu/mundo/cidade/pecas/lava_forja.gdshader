shader_type spatial;
render_mode unshaded;

uniform sampler2D tex_lava : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 v_pos;

void vertex() {
	v_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = COLOR.rgb;
	// Detecta brilho ciano (cristais/poços) vs brilho fogo/lava (forja/braseiros).
	float eh_ciano = smoothstep(0.55, 0.75, base.b - base.r * 0.5);
	vec2 uv_flow = v_pos.xz * 0.16 + vec2(TIME * 0.035, -TIME * 0.028);
	vec3 lava = texture(tex_lava, uv_flow).rgb;
	float pulso_fogo = 0.88 + 0.14 * sin(TIME * 3.2 + v_pos.x * 0.9 + v_pos.z * 0.7);
	float pulso_ciano = 0.90 + 0.12 * sin(TIME * 2.4 + v_pos.x * 1.1 + v_pos.y * 0.8);

	vec3 cor_fogo = mix(base, base * (0.68 + lava * 0.95), 0.55) * pulso_fogo;
	vec3 cor_ciano = base * pulso_ciano;
	// Crosta e veios animados somente nas faces horizontais do metal fundido.
	float topo = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	if (topo > 0.95 && v_pos.y > 32.0 && v_pos.y < 32.2 && eh_ciano < 0.5) {
		float veios = texture(tex_lava, uv_flow * 2.3).r;
		float quente = smoothstep(0.48, 1.0, veios * (0.63 + 0.45 * lava.r));
		cor_fogo = mix(vec3(0.43, 0.07, 0.018), vec3(1.25, 0.75, 0.14), quente) * pulso_fogo;
	}
	vec3 final_col = mix(cor_fogo, cor_ciano, eh_ciano);
	ALBEDO = OUTPUT_IS_SRGB ? final_col : pow(max(final_col, vec3(0.0)), vec3(2.2));
}
