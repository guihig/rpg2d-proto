shader_type canvas_item;
// Drifting fog over the open world (ZoneFog). Two layers of tiling noise,
// anchored to world pixels (offset = the view's top-left corner) and cut into
// a few alpha steps so it keeps a pixel-art feel. A thin even haze lies under
// the drifts, so they stand out less from the clear ground between them, and
// the fog thins out around the hero (`clear_at`, view pixels).

uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec2 offset = vec2(0.0);
uniform vec2 view_size = vec2(480.0, 270.0);
uniform float amount = 0.0;
uniform vec4 fog_color : source_color = vec4(0.7, 0.78, 0.72, 1.0);
uniform vec2 clear_at = vec2(-9999.0);
uniform float clear_radius = 56.0;
// The share of the fog that lies everywhere, drift or not.
uniform float haze = 0.4;

void fragment() {
	vec2 view_px = floor(SCREEN_UV * view_size);
	vec2 px = view_px + offset;
	float a = texture(noise, px / 256.0 + vec2(TIME * 0.012, 0.0)).r;
	float b = texture(noise, px / 150.0 - vec2(0.0, TIME * 0.018)).r;
	float f = smoothstep(0.3, 0.8, (a + b) * 0.5);
	f = mix(haze, 1.0, floor(f * 6.0) / 6.0);
	float d = length(view_px - clear_at) / clear_radius;
	f *= mix(0.25, 1.0, floor(smoothstep(0.5, 1.0, d) * 4.0) / 4.0);
	COLOR = vec4(fog_color.rgb, f * amount);
}
