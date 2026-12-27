shader_type canvas_item;
// Light through a sea overhead (ZoneSea): two nets of bright lines that slide over each
// other, drawn in whole world pixels and two tones like the rest of the art, and columns
// of small bubbles. Anchored to world pixels like the fog.

uniform vec2 offset = vec2(0.0);
uniform vec2 view_size = vec2(480.0, 270.0);
// How bright the nets are, and how much of the bubbles there is.
uniform float amount = 0.0;
uniform float depth = 0.0;
uniform vec4 light_color : source_color = vec4(0.86, 1.0, 0.98, 1.0);
uniform vec4 bubble_color : source_color = vec4(0.72, 0.93, 1.0, 1.0);

vec2 hash2(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.xx + p.yz) * p.zy);
}

// 0 on the edges between wandering cells, more inside them.
float net(vec2 at, float time) {
	vec2 cell = floor(at);
	float near = 8.0;
	float next = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 other = cell + vec2(float(x), float(y));
			vec2 spot = other + 0.5 + 0.42 * sin(time + 6.2831 * hash2(other));
			float d = distance(at, spot);
			next = min(next, max(near, d));
			near = min(near, d);
		}
	}
	return next - near;
}

float bubble(vec2 px, float cell_size, float rise, float seed) {
	float column = floor(px.x / cell_size);
	float start = hash2(vec2(column, seed)).x;
	vec2 at = vec2(px.x, px.y + TIME * rise * (0.7 + 0.6 * start) + start * 400.0);
	vec2 cell = vec2(column, floor(at.y / (cell_size * 1.6)));
	vec2 luck = hash2(cell + seed);
	if (luck.x > 0.22) {
		return 0.0;
	}
	vec2 spot = vec2(cell_size * (0.3 + 0.4 * luck.y), cell_size * 0.8);
	spot.x += sin(TIME * 2.0 + luck.y * 30.0) * 2.0;
	vec2 from = floor(at - cell * vec2(cell_size, cell_size * 1.6)) - floor(spot);
	float ring = abs(from.x) + abs(from.y);
	return ring == 2.0 || (abs(from.x) == 1.0 && abs(from.y) == 1.0) ? 0.55
			: (from == vec2(-1.0, 0.0) ? 0.8 : 0.0);
}

void fragment() {
	vec2 px = floor(SCREEN_UV * view_size + offset);
	vec2 at = px / vec2(46.0, 36.0);
	at += 0.12 * sin(at.yx * 3.0 + TIME * 0.5);
	float wide = net(at, TIME * 0.55);
	float fine = net(at * 1.7 + vec2(TIME * 0.05, 9.0), TIME * 0.7);
	float light = step(wide, 0.09) * 0.17 + step(wide, 0.035) * 0.14 + step(fine, 0.05) * 0.07;
	light *= amount;
	float up = max(bubble(px, 34.0, 26.0, 3.0), bubble(px, 58.0, 38.0, 17.0)) * depth;
	COLOR = up > light ? vec4(bubble_color.rgb, up) : vec4(light_color.rgb, light);
}
