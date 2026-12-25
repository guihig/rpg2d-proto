class_name HomeSheet
extends RefCounted
## Layout of assets/sprites/home.png, painted by tools/content/art_home.gd: the hero's
## house outside, its floors and walls, what comes with each room, and the furniture.
## No autoloads here (the art builder uses it).

const PATH: String = "res://assets/sprites/home.png"
const SIZE: Vector2i = Vector2i(256, 312)
const TILE: int = 16

## Pictures, in px. They stand on their bottom edge.
const PIECES: Dictionary[StringName, Rect2i] = {
	# The house as it grows.
	&"cabin": Rect2i(0, 0, 80, 80),
	&"house": Rect2i(80, 0, 96, 96),
	&"manor": Rect2i(0, 96, 96, 112),
	# On the plot.
	&"sign_sale": Rect2i(144, 144, 16, 24),
	&"sign_own": Rect2i(160, 144, 16, 24),
	&"stake": Rect2i(176, 144, 16, 24),
	# What comes with the rooms.
	&"bed": Rect2i(96, 96, 32, 40),
	&"desk": Rect2i(128, 96, 32, 32),
	&"hearth": Rect2i(160, 96, 48, 48),
	&"shelves": Rect2i(208, 96, 32, 40),
	&"frame": Rect2i(96, 144, 32, 32),
	&"window": Rect2i(128, 144, 16, 24),
	&"window_night": Rect2i(192, 144, 16, 24),
	# Furniture.
	&"table": Rect2i(0, 224, 32, 28),
	&"chair": Rect2i(32, 224, 16, 24),
	&"armchair": Rect2i(48, 224, 24, 24),
	&"rug_red": Rect2i(80, 224, 48, 32),
	&"rug_blue": Rect2i(128, 224, 32, 32),
	&"bookshelf": Rect2i(160, 224, 32, 40),
	&"potted_fern": Rect2i(192, 224, 16, 32),
	&"cider_barrel": Rect2i(208, 224, 16, 24),
	&"floor_lamp": Rect2i(224, 224, 16, 40),
	&"weapon_rack": Rect2i(0, 264, 32, 32),
	&"fish_tank": Rect2i(32, 264, 32, 32),
	&"tall_clock": Rect2i(64, 264, 16, 40),
}
## The row of floor and wall tiles.
const TILES_Y: int = 208
const TILES: Dictionary[StringName, int] = {
	&"planks_a": 0,
	&"planks_b": 1,
	&"planks_c": 2,
	&"slabs_a": 3,
	&"slabs_b": 4,
	&"plaster_top": 5,
	&"plaster_foot": 6,
	&"stone_top": 7,
	&"stone_foot": 8,
	&"void": 9,
	&"mat": 10,
}
## Tiles you bump into.
const SOLID: Array[StringName] = [
	&"plaster_top", &"plaster_foot", &"stone_top", &"stone_foot", &"void"
]


static func picture(name: StringName) -> AtlasTexture:
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = load(PATH)
	atlas.region = Rect2(PIECES[name])
	return atlas


static func tile(name: StringName) -> Vector2i:
	return Vector2i(TILES[name], TILES_Y / TILE)
