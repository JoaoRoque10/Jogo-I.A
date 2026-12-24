shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D tex_pedra : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D norm_pedra : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_madeira : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_metal : source_color, filter_linear_mipmap, repeat_enable;

uniform sampler2D tex_tijolo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D norm_tijolo : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 v_pos;
varying vec3 v_norm;
varying vec3 local_m;
varying vec3 limite_m;

vec3 triplanar_col(sampler2D t, vec3 p, vec3 w, float escala) {
	vec3 cx = texture(t, p.zy * escala).rgb;
	vec3 cy = texture(t, p.xz * escala).rgb;
	vec3 cz = texture(t, p.xy * escala).rgb;
	return cx * w.x + cy * w.y + cz * w.z;
}

void vertex() {
	// Distância às arestas da face em metros, independente da largura do bloco.
	vec3 tamanho = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	local_m = VERTEX * tamanho;
	limite_m = tamanho * 0.5 + abs(NORMAL) * 64.0;
	v_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 w = pow(abs(v_norm), vec3(4.0));
	w /= max(0.0001, w.x + w.y + w.z);

	vec3 base_srgb = COLOR.rgb;
	// No renderizador Compatibility a iluminação já opera em sRGB.
	vec3 base_lin = OUTPUT_IS_SRGB ? base_srgb : pow(base_srgb, vec3(2.2));

	// Classifica automaticamente madeira quente, bronze/ouro e cantaria de pedra pela cor do bloco.
	float eh_ouro = smoothstep(0.58, 0.68, base_srgb.r) * smoothstep(0.42, 0.50, base_srgb.g) * (1.0 - smoothstep(0.32, 0.42, base_srgb.b));
	float eh_madeira = (1.0 - eh_ouro) * smoothstep(0.08, 0.16, base_srgb.r - base_srgb.b) * (1.0 - smoothstep(0.58, 0.72, base_srgb.r));

	// Canal alfa dos blocos opacos identifica as fiadas de parede.
	bool tijolo = COLOR.a < 0.5;
	vec3 t_pedra = tijolo ? triplanar_col(tex_tijolo, v_pos, w, 0.36) : triplanar_col(tex_pedra, v_pos, w, 0.24);
	vec3 t_mad = triplanar_col(tex_madeira, v_pos, w, 0.34);
	vec3 t_met = triplanar_col(tex_metal, v_pos, w, 0.45);

	// Normaliza o brilho médio da textura para preservar a paleta anã enquanto destaca rejuntes e grão.
	float g_pedra = mix(0.80, 1.24, dot(t_pedra, vec3(0.333)));
	float g_mad = mix(0.66, 1.32, dot(t_mad, vec3(0.333)));
	float g_met = mix(0.74, 1.28, dot(t_met, vec3(0.333)));

	float detalhe = mix(g_pedra, g_mad, eh_madeira);
	detalhe = mix(detalhe, g_met, eh_ouro);

	// Variação macro sutil para evitar repetição em paredões longos.
	float macro = 0.94 + 0.08 * sin(v_pos.x * 0.27 + v_pos.z * 0.31) * cos(v_pos.y * 0.41);
	vec3 margem = limite_m - abs(local_m);
	float d = min(margem.x, min(margem.y, margem.z));
	float pixel = max(fwidth(d), 0.001);
	float chanfro = 1.0 - smoothstep(0.012, 0.032 + pixel, d);
	float junta = 1.0 - smoothstep(0.001, 0.011 + pixel, d);
	float borda = (0.22 * chanfro - 0.52 * junta) * (1.0 - smoothstep(0.02, 0.10, pixel));
	// O bronze recebe um tom de cobre escurecido nas superfícies planas.
	vec3 liga = mix(vec3(1.0), vec3(0.93, 0.79, 0.75), eh_ouro);
	ALBEDO = base_lin * liga * detalhe * macro * (1.0 + borda);

	vec3 n_map = tijolo ? triplanar_col(norm_tijolo, v_pos, w, 0.36) : triplanar_col(norm_pedra, v_pos, w, 0.24);
	NORMAL_MAP = mix(n_map, vec3(0.5, 0.5, 1.0), clamp(eh_madeira * 0.45 + eh_ouro * 0.55, 0.0, 0.7));
	NORMAL_MAP_DEPTH = mix(0.64, 0.32, eh_ouro);
	METALLIC = eh_ouro * 0.48;
	ROUGHNESS = mix(0.88, 0.42, eh_ouro);
}
