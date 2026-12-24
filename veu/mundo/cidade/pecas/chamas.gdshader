shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

// Um único quadrilátero por foco, sempre orientado para a lente.
// Apenas o halo e as fagulhas se apagam à distância. As brasas são sólidas.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying float fase;
varying float intensidade;

void vertex() {
	vec3 origem = MODEL_MATRIX[3].xyz;
	float escala = length(MODEL_MATRIX[0].xyz);
	vec3 vista = (VIEW_MATRIX * vec4(origem, 1.0)).xyz;
	float distancia = length(vista);
	fase = dot(origem.xz, vec2(1.41, 3.73));
	intensidade = (1.0 - smoothstep(24.0, 48.0, distancia)) * smoothstep(0.6, 2.0, distancia);
	// Deslocamento em espaço de câmera evita inclinar o plano sobre a passarela.
	vista.xy += VERTEX.xy * escala;
	POSITION = PROJECTION_MATRIX * vec4(vista, 1.0);
}

void fragment() {
	vec2 p = vec2(UV.x - 0.5, 0.61 - UV.y);
	float t = TIME * 0.65 + fase;
	float r = length(p * vec2(1.1, 1.0));
	float brilho = pow(max(0.0, 1.0 - r * 2.35), 3.0);
	vec3 fogo = vec3(1.0, 0.34, 0.06) * brilho * (0.58 + 0.09 * sin(t * 9.0));
	if (p.y > -0.05 && p.y < 0.49 && abs(p.x) < 0.22) {
		float onda = sin(19.0 * p.y - t * 6.0) * p.y * 0.14;
		vec2 uv = vec2(p.x + onda, p.y);
		float n = texture(ruido, uv * vec2(2.4, 1.2) - vec2(fase, t)).r;
		float chama = 1.0 - length(uv * vec2(9.8, 3.7)) + (n - 0.55) * 0.88;
		float base = smoothstep(-0.05, 0.015, p.y);
		fogo += mix(vec3(1.15, 0.25, 0.015), vec3(1.55, 1.2, 0.52), smoothstep(0.0, 0.85, chama))
			* smoothstep(0.0, 0.19, chama) * base;
		for (int i = 0; i < 4; i++) {
			float s = float(i) * 1.79 + fase;
			float subida = fract(t * 0.85 + s);
			vec2 ponto = vec2(sin(s * 41.0 + subida * 4.0) * (0.04 + subida * 0.09), 0.095 + subida * 0.38);
			float d = length((p - ponto) * vec2(1.0, 0.55));
			fogo += vec3(1.0, 0.49, 0.09) * (1.0 - smoothstep(0.001, 0.008, d)) * (1.0 - subida);
		}
	}
	ALBEDO = fogo * intensidade;
	ALPHA = 1.0;
}