shader_type canvas_item;

uniform sampler2D following_drawing : source_color, filter_linear_mipmap, repeat_disable;
uniform float frame_blend = 0.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 current = texture(TEXTURE, UV);
	vec4 following = texture(following_drawing, UV);
	// Blend coverage and painted color together to keep thin hems free of dark fringes.
	float coverage = mix(current.a, following.a, frame_blend);
	vec3 painted = mix(current.rgb * current.a, following.rgb * following.a, frame_blend);
	COLOR = vec4(painted / max(coverage, 0.0001), coverage) * tint;
}
