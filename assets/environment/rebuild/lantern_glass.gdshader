shader_type canvas_item;
render_mode unshaded;

uniform sampler2D following_drawing : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D emission_mask : filter_linear_mipmap, repeat_disable;
uniform sampler2D following_mask : filter_linear_mipmap, repeat_disable;
uniform vec4 emission_color : source_color = vec4(1.0, 0.56, 0.23, 1.0);
uniform vec2 emission_gain = vec2(1.0);
uniform float emission_strength : hint_range(0.0, 1.5) = 0.0;
uniform float frame_blend = 0.0;

varying vec4 tint;

vec3 pane_light(float mask) {
	float glass = smoothstep(0.055, 0.73, mask);
	float wick = smoothstep(0.55, 0.91, mask);
	return emission_color.rgb * glass * 0.76 + vec3(1.0, 0.94, 0.70) * wick * 0.49;
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 current = texture(TEXTURE, UV);
	vec4 following = texture(following_drawing, UV);
	vec3 current_glow = pane_light(texture(emission_mask, UV).r) * emission_gain.x;
	vec3 following_glow = pane_light(texture(following_mask, UV).r) * emission_gain.y;
	vec3 current_color = current.rgb * tint.rgb + current_glow * emission_strength;
	vec3 following_color = following.rgb * tint.rgb + following_glow * emission_strength;
	float coverage = mix(current.a, following.a, frame_blend);
	vec3 painted = mix(current_color * current.a, following_color * following.a, frame_blend);
	COLOR = vec4(painted / max(coverage, 0.0001), coverage * tint.a);
}
