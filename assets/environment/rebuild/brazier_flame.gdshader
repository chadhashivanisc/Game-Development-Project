shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D following_drawing : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D emission_mask : filter_linear_mipmap, repeat_disable;
uniform sampler2D following_mask : filter_linear_mipmap, repeat_disable;
uniform vec2 emission_gain = vec2(1.0);
uniform float emission_strength = 0.07;
uniform float frame_blend = 0.0;
uniform float flow_time = 0.0;

varying vec4 tint;

float cell_value(vec2 cell) {
	vec2 seed = fract(cell * vec2(123.34, 456.21));
	seed += dot(seed, seed + 45.32);
	return fract(seed.x * seed.y);
}

float smooth_noise(vec2 position) {
	vec2 cell = floor(position);
	vec2 f = fract(position);
	f = f * f * (3.0 - 2.0 * f);
	float lower = mix(cell_value(cell), cell_value(cell + vec2(1.0, 0.0)), f.x);
	float upper = mix(cell_value(cell + vec2(0.0, 1.0)), cell_value(cell + vec2(1.0, 1.0)), f.x);
	return mix(lower, upper, f.y);
}

float rising_heat(vec2 uv) {
	// Sample only the heat pattern upstream. The painted drawings keep their UVs.
	float bend = sin(uv.y * 12.0) * 0.13;
	vec2 slow = vec2(uv.x * 7.0 + bend, (uv.y + flow_time * 0.84) * 9.0);
	vec2 fast = vec2(uv.x * 13.0 - bend * 1.7, (uv.y + flow_time * 1.12) * 14.0);
	float threads = 0.72 * smooth_noise(slow) + 0.28 * smooth_noise(fast + vec2(37.0, 71.0));
	return (smoothstep(0.22, 0.80, threads) - 0.42) * (1.0 - smoothstep(0.73, 0.91, uv.y));
}

float edge_eddies(vec2 uv) {
	vec2 stream = vec2(uv.x * 15.0, (uv.y + flow_time * 0.91) * 12.0);
	float bend = smooth_noise(stream + vec2(19.7, 2.3)) - 0.5;
	float rolls = smooth_noise(stream + vec2(bend * 0.78, 0.0));
	vec2 ripples = vec2(uv.x * 28.0 - bend, (uv.y + flow_time * 1.13) * 24.0);
	return mix(rolls, smooth_noise(ripples + vec2(7.9, 16.1)), 0.24);
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 current = texture(TEXTURE, UV);
	vec4 following = texture(following_drawing, UV);
	vec2 mask = vec2(texture(emission_mask, UV).r, texture(following_mask, UV).r);
	float heat = rising_heat(UV);
	float loose_edge = 1.0 - smoothstep(0.64, 0.88, UV.y);
	float eddy = edge_eddies(UV);
	float roll = (smoothstep(0.21, 0.81, eddy) - 0.50) * 0.56;
	vec2 alpha = vec2(current.a, following.a);
	vec2 fringe = 4.0 * alpha * (1.0 - alpha) * (1.0 - smoothstep(vec2(0.66), vec2(0.96), alpha));
	alpha *= 1.0 + heat * (1.0 - mask) * 0.40;
	alpha = clamp(alpha + fringe * roll * loose_edge, 0.0, 1.0);
	vec3 painted = mix(current.rgb * alpha.x, following.rgb * alpha.y, frame_blend);
	float glow = mix(alpha.x * mask.x * emission_gain.x, alpha.y * mask.y * emission_gain.y, frame_blend);
	painted += vec3(0.96, 0.67, 0.36) * glow * (emission_strength + heat * 0.53);
	float opacity = mix(alpha.x, alpha.y, frame_blend);

	// Thin filaments sample coverage below them, then cool as they peel away from the edge.
	float drift = sin(UV.y * 27.0 + flow_time * 2.4) * 0.022 + (eddy - 0.5) * 0.035;
	vec2 upstream = UV + vec2(drift, mix(0.035, 0.094, eddy));
	float source = mix(texture(TEXTURE, upstream).a, texture(following_drawing, upstream).a, frame_blend);
	float filament = smoothstep(0.28, 0.84, source) * smoothstep(0.48, 0.83, eddy);
	float wisp = filament * (1.0 - smoothstep(0.14, 0.58, opacity));
	wisp *= 0.43 * loose_edge * smoothstep(0.05, 0.18, UV.y) * (1.0 - opacity);
	vec3 wisp_color = mix(vec3(0.89, 0.29, 0.052), vec3(1.0, 0.47, 0.13), source);
	painted += wisp_color * wisp;
	opacity += wisp;
	COLOR = vec4(max(painted, vec3(0.0)) * tint.rgb, opacity) * tint.a;
}
