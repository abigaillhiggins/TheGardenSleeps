// Dormancy post-process driven by a world-space restoration mask.
// mask.r ∈ [0,1]: 0 = fully asleep here, 1 = fully awake.
// World pixels in awake regions render untouched; asleep regions get
// desaturated, cool-tinted, and dimmed.

shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D restoration_mask : repeat_disable, filter_linear;
uniform vec3 sleep_tint : source_color = vec3(0.55, 0.65, 0.85);
uniform float sleep_brightness : hint_range(0.0, 1.0) = 0.7;

void fragment() {
	vec4 base = texture(screen_texture, SCREEN_UV);

	float awake = texture(restoration_mask, UV).r;
	float sleep_amount = 1.0 - awake;

	float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	vec3 desaturated = mix(base.rgb, vec3(luma), sleep_amount);
	vec3 tinted = mix(desaturated, desaturated * sleep_tint, sleep_amount);
	vec3 dimmed = mix(tinted, tinted * sleep_brightness, sleep_amount);

	COLOR = vec4(dimmed, base.a);
}
