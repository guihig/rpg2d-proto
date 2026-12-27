shader_type canvas_item;
// Falling snow over the open world (ZoneSnow): three layers of flakes, one per cell of a
// grid that drifts down and sideways. Anchored to world pixels like the fog, so walking
// passes through the snow. Near flakes are bigger, faster and fewer.

uniform vec2 offset = vec2(0.0);
uniform vec2 view_size = vec2(480.0, 270.0);
uniform float amount = 0.0;
uniform vec4 snow_color : source_color = vec4(0.96, 0.98, 1.0, 1.0);

float hash(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float flakes(vec2 px, float cell_size, float fall, float wind, float size, float seed) {
	vec2 at = px - vec2(TIME * wind, TIME * fall);
	vec2 cell = floor(at / cell_size);
	float luck = hash(cell + seed);
	if (luck > 0.25 + amount * 0.6) {
		return 0.0;
	}
	vec2 spot = vec2(hash(cell + seed + 7.0), hash(cell + seed + 19.0)) * (cell_size - 8.0) + 4.0;
	spot.x += sin(TIME * 1.3 + luck * 40.0) * 3.0;
	vec2 from = floor(at - cell * cell_size) - floor(spot);
	return from.x >= 0.0 && from.y >= 0.0 && from.x < size && from.y < size ? 1.0 : 0.0;
}

void fragment() {
	vec2 px = floor(SCREEN_UV * view_size + offset);
	float gust = 10.0 + 34.0 * amount;
	float far = flakes(px, 26.0, 20.0, -gust * 0.5, 1.0, 3.0) * 0.55;
	float mid = flakes(px, 38.0, 32.0, -gust * 0.8, 1.0, 11.0) * 0.85;
	float near = flakes(px, 64.0, 48.0, -gust * 1.2, 2.0, 23.0) * 0.8;
	COLOR = vec4(snow_color.rgb, max(far, max(mid, near)) * min(1.0, amount * 3.0));
}
