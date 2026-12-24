shader_type canvas_item;
// Mixes the sprite toward flash_color by `flash` (0..1), keeping alpha.
// `light_share`: how much of every light it takes. Lights add up, so something
// that glows itself and meets the hero's lantern would turn white at 1.0.

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform float light_share : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash);
}

void light() {
	float share = mix(light_share, 1.0, flash);
	LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb * LIGHT_ENERGY * share, LIGHT_COLOR.a);
}
