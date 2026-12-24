class_name TalentGlyphs
extends RefCounted
## 8×8 pixel glyphs for talents, tinted when drawn (white on clear).

const MAPS: Dictionary[StringName, String] = {
	&"sword": "......##.....###....###.#..###...####.....##.....#.#....#.......",
	&"shield": ".######.##....###..##..##.####.##..##..###.##.##.##..##...####..",
	&"heart": ".........##..##.################.######...####.....##...........",
	&"drop": "...##......##.....####...######..######..######...####..........",
	&"star": "...##......##....######.########.######...####...##..##.........",
	&"boot": "..###.....###.....###.....####....######.#######.#######........",
	&"bolt": "....##.....##.....##.....######.....##.....##.....##.....##.....",
	&"ghost": "..####...######..#.##.#..######..######..######..#.##.#.........",
	&"leaf": ".....##....####...#####..###.##..##.###..#####...###....#.......",
}

static var _cache: Dictionary[StringName, ImageTexture] = {}


static func texture(glyph: StringName) -> ImageTexture:
	if not _cache.has(glyph):
		var image: Image = Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
		var map: String = MAPS.get(glyph, MAPS[&"star"])
		for i: int in map.length():
			if map[i] == "#":
				image.set_pixel(i % 8, floori(i / 8.0), Color.WHITE)
		_cache[glyph] = ImageTexture.create_from_image(image)
	return _cache[glyph]
