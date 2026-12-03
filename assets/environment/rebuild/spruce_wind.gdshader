shader_type canvas_item;

uniform sampler2D crown_next : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D upper_current : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D upper_next : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D lower_current : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D lower_next : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D still_drawing : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 wind_blend = vec3(0.0);

varying vec4 tint;

vec4 covered_color(vec4 drawing) {
	return vec4(drawing.rgb * drawing.a, drawing.a);
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 crown = mix(covered_color(texture(TEXTURE, UV)),
		covered_color(texture(crown_next, UV)), wind_blend.x);
	vec4 upper = mix(covered_color(texture(upper_current, UV)),
		covered_color(texture(upper_next, UV)), wind_blend.y);
	vec4 lower = mix(covered_color(texture(lower_current, UV)),
		covered_color(texture(lower_next, UV)), wind_blend.z);

	// Feather the different timings where painted boughs overlap.
	vec4 branches = mix(upper, lower, smoothstep(0.43, 0.56, UV.y));
	vec4 moving = mix(crown, branches, smoothstep(0.18, 0.30, UV.y));
	// Keep the trunk and root in the neutral pose. Only the branch ends follow the breeze.
	float side = smoothstep(0.044, 0.145, abs(UV.x - 0.5));
	float tips = mix(1.0, side, smoothstep(0.18, 0.33, UV.y));
	tips *= 1.0 - smoothstep(0.69, 0.86, UV.y);
	vec4 painted = mix(covered_color(texture(still_drawing, UV)), moving, tips);
	COLOR = vec4(painted.rgb / max(painted.a, 0.0001), painted.a) * tint;
}
