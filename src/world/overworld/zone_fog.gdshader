shader_type canvas_item;
// Drifting fog over the open world (ZoneFog). Two layers of tiling noise,
// anchored to world pixels (offset = the view's top-left corner) and cut into
// a few alpha steps so it keeps a pixel-art feel.

uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec2 offset = vec2(0.0);
uniform vec2 view_size = vec2(480.0, 270.0);
uniform float amount = 0.0;
uniform vec4 fog_color : source_color = vec4(0.7, 0.78, 0.72, 1.0);

void fragment() {
	vec2 px = floor(SCREEN_UV * view_size + offset);
	float a = texture(noise, px / 256.0 + vec2(TIME * 0.012, 0.0)).r;
	float b = texture(noise, px / 150.0 - vec2(0.0, TIME * 0.018)).r;
	float f = smoothstep(0.3, 0.8, (a + b) * 0.5);
	f = floor(f * 4.0) / 4.0;
	COLOR = vec4(fog_color.rgb, f * amount);
}
