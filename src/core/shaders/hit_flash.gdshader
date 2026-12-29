shader_type canvas_item;
// Mixes the sprite toward flash_color by `flash` (0..1), keeping alpha.
// `light_share`: how much of every light it takes. Lights add up, so something
// that glows itself and meets the hero's lantern would turn white at 1.0.
// `rim` (0..1) lightens the sprite's edge pixels toward `rim_color`, so actors
// stand out from dark ground (HitFeedback.set_rim, from the Overworld's light).

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform float light_share : hint_range(0.0, 1.0) = 1.0;

uniform float rim : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(0.8, 0.86, 1.0, 1.0);

void fragment() {
	if (rim > 0.0 && COLOR.a > 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float open = 0.0;
		open = max(open, 1.0 - texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
		open = max(open, 1.0 - texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
		open = max(open, 1.0 - texture(TEXTURE, UV + vec2(0.0, px.y)).a);
		open = max(open, 1.0 - texture(TEXTURE, UV - vec2(0.0, px.y)).a);
		COLOR.rgb = mix(COLOR.rgb, rim_color.rgb, step(0.5, open) * rim * 0.5);
	}
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash);
}

void light() {
	float share = mix(light_share, 1.0, flash);
	LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb * LIGHT_ENERGY * share, LIGHT_COLOR.a);
}
