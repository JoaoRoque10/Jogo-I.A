shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D tex_rocha : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D norm_rocha : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 cor_base : source_color = vec4(0.30, 0.32, 0.38, 1.0);

varying vec3 v_pos;
varying vec3 v_norm;

vec3 triplanar(sampler2D t, vec3 p, vec3 w, float esc) {
	return texture(t, p.zy * esc).rgb * w.x + texture(t, p.xz * esc).rgb * w.y + texture(t, p.xy * esc).rgb * w.z;
}

void vertex() {
	v_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_norm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 w = pow(abs(v_norm), vec3(4.0));
	w /= max(0.0001, w.x + w.y + w.z);
	vec3 tex = triplanar(tex_rocha, v_pos, w, 0.085);
	float estrato = 0.86 + 0.16 * sin(v_pos.y * 0.45 + sin(v_pos.x * 0.12) * 2.0);
	float gr = mix(0.55, 1.45, dot(tex, vec3(0.333)));
	ALBEDO = cor_base.rgb * gr * estrato;
	NORMAL_MAP = triplanar(norm_rocha, v_pos, w, 0.085);
	NORMAL_MAP_DEPTH = 0.9;
	ROUGHNESS = 0.95;
}
