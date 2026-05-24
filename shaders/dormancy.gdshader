// Dormancy post-process: desaturate + cool tint + dim, all driven by sleep_amount.
// 0.0 = fully awake (untouched), 1.0 = fully asleep (washed-out, blue-grey, dim).
// This is the visual core of the game's restoration mechanic.

shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float sleep_amount : hint_range(0.0, 1.0) = 1.0;
uniform vec3 sleep_tint : source_color = vec3(0.55, 0.65, 0.85);
uniform float sleep_brightness : hint_range(0.0, 1.0) = 0.7;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec4 base = texture(screen_texture, SCREEN_UV);

	float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	vec3 desaturated = mix(base.rgb, vec3(luma), sleep_amount);

	vec3 tinted = mix(desaturated, desaturated * sleep_tint, sleep_amount);

	vec3 dimmed = mix(tinted, tinted * sleep_brightness, sleep_amount);

	vec2 vig_uv = SCREEN_UV - 0.5;
	float vig = 1.0 - dot(vig_uv, vig_uv) * vignette_strength * sleep_amount * 2.0;

	COLOR = vec4(dimmed * vig, base.a);
}
