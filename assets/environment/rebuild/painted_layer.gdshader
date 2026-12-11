shader_type canvas_item;

uniform int layer_kind;
uniform float softness = 12.0;
uniform vec2 contour[24];
uniform int contour_count;
uniform sampler2D statue_patch : source_color, filter_linear, repeat_disable;
uniform vec4 statue_rect;
uniform float statue_color_strength : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D garden_patch : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D light_receivers : filter_linear, repeat_disable;
uniform int receiver_channel = -1;

float skyline(float x) {
	float height = contour[0].y;
	for (int i = 1; i < 24; i++) {
		if (i >= contour_count) {
			break;
		}
		vec2 start = contour[i - 1];
		vec2 end = contour[i];
		height = mix(height, end.y, clamp((x - start.x) / (end.x - start.x), 0.0, 1.0));
		if (x <= end.x) {
			break;
		}
	}
	return height;
}

void fragment() {
	vec4 sample_color = COLOR;
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	float edge = skyline(pixel.x);
	float alpha = smoothstep(edge - softness, edge + softness, pixel.y);
	if (layer_kind == 0) {
		// The cropped left turret stays attached to the wall at the viewport border.
		float left_turret = 1.0 - smoothstep(93.0, 235.0, pixel.x);
		alpha = max(alpha, left_turret);
		alpha *= 1.0 - smoothstep(825.0, 857.0, pixel.y);
		vec2 detail_pixel = pixel - statue_rect.xy;
		if (all(greaterThanEqual(detail_pixel, vec2(0.0))) && all(lessThan(detail_pixel, statue_rect.zw))) {
			vec4 detail = texture(statue_patch, detail_pixel / statue_rect.zw);
			float stone_value = dot(detail.rgb, vec3(0.2126, 0.7152, 0.0722));
			vec3 neutral_stone = mix(detail.rgb, vec3(stone_value), 0.30) * vec3(0.96, 0.95, 0.92);
			detail.rgb = mix(detail.rgb, neutral_stone, statue_color_strength);
			sample_color.rgb = mix(sample_color.rgb, detail.rgb, detail.a);
		}
	} else if (layer_kind == 1) {
		alpha *= 1.0 - smoothstep(395.0, 439.0, pixel.y);
	} else if (layer_kind == 2) {
		float luminance = dot(sample_color.rgb, vec3(0.2126, 0.7152, 0.0722));
		float beyond_turret = smoothstep(154.0, 258.0, pixel.x);
		alpha = (1.0 - alpha) * (1.0 - smoothstep(0.065, 0.15, luminance)) * beyond_turret;
	} else {
		vec2 detail_size = vec2(96.0, 144.0);
		vec2 detail = pixel - vec2(246.0, 834.0);
		vec2 seam = min(detail, detail_size - detail);
		float weight = smoothstep(2.0, 12.0, min(seam.x, seam.y));
		sample_color.rgb = mix(sample_color.rgb, texture(garden_patch, detail / detail_size).rgb, weight);
	}
	if (receiver_channel >= 0) {
		vec3 participation = texture(light_receivers, UV).rgb;
		alpha *= participation[receiver_channel];
	}
	COLOR = vec4(sample_color.rgb, sample_color.a * alpha);
}
