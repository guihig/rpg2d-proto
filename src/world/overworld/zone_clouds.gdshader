shader_type canvas_item;
// Shadows of clouds going by (ZoneClouds): big soft blobs that drift with the wind, cut
// into two flat tones in whole world pixels like the rest of the art. Anchored to world
// pixels like the fog.

uniform vec2 offset = vec2(0.0);
uniform vec2 view_size = vec2(480.0, 270.0);
uniform float amount = 0.0;
uniform vec2 wind = vec2(7.0, 2.5);
uniform vec4 shadow_color : source_color = vec4(0.16, 0.2, 0.36, 1.0);

float hash(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 f = fract(at);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(cell);
	float b = hash(cell + vec2(1.0, 0.0));
	float c = hash(cell + vec2(0.0, 1.0));
	float d = hash(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 px = floor(SCREEN_UV * view_size + offset) - TIME * wind;
	vec2 at = px / 150.0;
	float cloud = noise(at) * 0.6 + noise(at * 2.3 + 7.0) * 0.3 + noise(at * 5.1) * 0.1;
	float edge = step(0.6, cloud) * 0.5 + step(0.66, cloud) * 0.5;
	COLOR = vec4(shadow_color.rgb, edge * 0.2 * amount);
}
