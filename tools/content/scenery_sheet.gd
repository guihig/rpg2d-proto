extends RefCounted
## The outdoor scenery sheet, assets/tilesets/scenery.png: which sprite is
## where, how big it is and how it behaves. art_scenery.gd draws the sprites,
## build_test_room.gd turns them into tiles (tileset source SOURCE) and
## scenery_planner.gd places them. Sizes and slots are in 16 px cells.

## Tree: tall, with a trunk you bump into. Solid: a low prop you bump into.
## Decor: flat on the ground. Shadow: drawn under trees and props.
enum Kind { TREE, SOLID, DECOR, SHADOW }

const PATH: String = "res://assets/tilesets/scenery.png"
## The sheet's source id in world_tiles.tres (0 is world_atlas.png).
const SOURCE: int = 1
const TILE: int = 16
const SHEET: Vector2i = Vector2i(32, 18)

const TREE_SIZE: Vector2i = Vector2i(3, 4)
const PROP_SIZE: Vector2i = Vector2i(2, 2)
const ONE: Vector2i = Vector2i.ONE

## Sprite name -> [slot, size, kind]. Names end in a variant letter.
const SPRITES: Dictionary[StringName, Array] = {
	&"oak_a": [Vector2i(0, 0), TREE_SIZE, Kind.TREE],
	&"oak_b": [Vector2i(3, 0), TREE_SIZE, Kind.TREE],
	&"oak_c": [Vector2i(6, 0), TREE_SIZE, Kind.TREE],
	&"fruit_a": [Vector2i(9, 0), TREE_SIZE, Kind.TREE],
	&"fruit_b": [Vector2i(12, 0), TREE_SIZE, Kind.TREE],
	&"pine_a": [Vector2i(15, 0), TREE_SIZE, Kind.TREE],
	&"pine_b": [Vector2i(18, 0), TREE_SIZE, Kind.TREE],
	&"pine_c": [Vector2i(21, 0), TREE_SIZE, Kind.TREE],
	&"golden_a": [Vector2i(24, 0), TREE_SIZE, Kind.TREE],
	&"dark_oak_a": [Vector2i(0, 4), TREE_SIZE, Kind.TREE],
	&"dark_oak_b": [Vector2i(3, 4), TREE_SIZE, Kind.TREE],
	&"dark_oak_c": [Vector2i(6, 4), TREE_SIZE, Kind.TREE],
	&"willow_a": [Vector2i(9, 4), TREE_SIZE, Kind.TREE],
	&"willow_b": [Vector2i(12, 4), TREE_SIZE, Kind.TREE],
	&"dead_a": [Vector2i(15, 4), TREE_SIZE, Kind.TREE],
	&"dead_b": [Vector2i(18, 4), TREE_SIZE, Kind.TREE],
	&"burnt_a": [Vector2i(21, 4), TREE_SIZE, Kind.TREE],
	&"burnt_b": [Vector2i(24, 4), TREE_SIZE, Kind.TREE],
	&"bush_a": [Vector2i(0, 8), PROP_SIZE, Kind.SOLID],
	&"bush_b": [Vector2i(2, 8), PROP_SIZE, Kind.SOLID],
	&"bush_c": [Vector2i(4, 8), PROP_SIZE, Kind.SOLID],
	&"stone_a": [Vector2i(6, 8), PROP_SIZE, Kind.SOLID],
	&"stone_b": [Vector2i(8, 8), PROP_SIZE, Kind.SOLID],
	&"slag_a": [Vector2i(10, 8), PROP_SIZE, Kind.SOLID],
	&"obsidian_a": [Vector2i(12, 8), PROP_SIZE, Kind.SOLID],
	&"stump_a": [Vector2i(14, 8), PROP_SIZE, Kind.SOLID],
	&"charred_stump_a": [Vector2i(16, 8), PROP_SIZE, Kind.SOLID],
	&"log_a": [Vector2i(18, 8), PROP_SIZE, Kind.SOLID],
	&"tree_shadow": [Vector2i(20, 8), Vector2i(3, 1), Kind.SHADOW],
	&"prop_shadow": [Vector2i(20, 9), Vector2i(2, 1), Kind.SHADOW],
	&"flowers_a": [Vector2i(0, 10), ONE, Kind.DECOR],
	&"flowers_b": [Vector2i(1, 10), ONE, Kind.DECOR],
	&"flowers_c": [Vector2i(2, 10), ONE, Kind.DECOR],
	&"tall_grass_a": [Vector2i(3, 10), ONE, Kind.DECOR],
	&"tall_grass_b": [Vector2i(4, 10), ONE, Kind.DECOR],
	&"tall_grass_c": [Vector2i(5, 10), ONE, Kind.DECOR],
	&"ferns_a": [Vector2i(6, 10), ONE, Kind.DECOR],
	&"ferns_b": [Vector2i(7, 10), ONE, Kind.DECOR],
	&"mushrooms_a": [Vector2i(8, 10), ONE, Kind.DECOR],
	&"mushrooms_b": [Vector2i(9, 10), ONE, Kind.DECOR],
	&"reeds_a": [Vector2i(10, 10), ONE, Kind.DECOR],
	&"reeds_b": [Vector2i(11, 10), ONE, Kind.DECOR],
	&"cattails_a": [Vector2i(12, 10), ONE, Kind.DECOR],
	&"cattails_b": [Vector2i(13, 10), ONE, Kind.DECOR],
	&"lilies_a": [Vector2i(14, 10), ONE, Kind.DECOR],
	&"lilies_b": [Vector2i(15, 10), ONE, Kind.DECOR],
	&"embers_a": [Vector2i(16, 10), ONE, Kind.DECOR],
	&"embers_b": [Vector2i(17, 10), ONE, Kind.DECOR],
	&"ash_tuft_a": [Vector2i(18, 10), ONE, Kind.DECOR],
	&"ash_tuft_b": [Vector2i(19, 10), ONE, Kind.DECOR],
}

## Entrances (TravelGate textures), 48×48 each. Rows 8–39 of the picture fill
## the two-tile cliff face; the last 8 are the worn ground in front.
const CAVES: Dictionary[StringName, Vector2i] = {
	&"cave_timber": Vector2i(0, 11),
	&"cave_roots": Vector2i(3, 11),
	&"cave_obsidian": Vector2i(6, 11),
}
const CAVE_SIZE: Vector2i = Vector2i(3, 3)

## Cliff faces: 16 corner masks wide (see art_terrain.gd) and CLIFF_PHASE ×
## CLIFF_PHASE tiles of rock pattern: row = slot.y + phase, so the stones
## repeat every 32 px instead of every tile.
const CLIFFS: Dictionary[StringName, Vector2i] = {
	&"cliff": Vector2i(0, 14),
	&"slag": Vector2i(16, 14),
}
const CLIFF_PHASE: int = 2

## Trees are nudged off the grid: tile alternative i + 1 is drawn (and
## collides) at this offset, in px.
const JITTER: Array[Vector2i] = [
	Vector2i(-5, -2), Vector2i(4, 2), Vector2i(-2, 3), Vector2i(5, -3), Vector2i(-4, 1)
]


## The sprites called `group` (&"oak" -> oak_a, oak_b, oak_c).
static func variants(group: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for letter: String in ["a", "b", "c"]:
		var name: StringName = StringName("%s_%s" % [group, letter])
		if SPRITES.has(name):
			out.append(name)
	return out


static func slot(name: StringName) -> Vector2i:
	return SPRITES[name][0]


static func size(name: StringName) -> Vector2i:
	return SPRITES[name][1]


static func kind(name: StringName) -> Kind:
	return SPRITES[name][2]


## The part of the sheet holding entrance `name`, in px.
static func cave_region(name: StringName) -> Rect2:
	return Rect2(CAVES[name] * TILE, CAVE_SIZE * TILE)


## The cells a sprite standing on (0, 0) hides behind it (its own cell not
## included).
static func cover(name: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match kind(name):
		Kind.TREE:
			for y: int in range(-3, 0):
				for x: int in range(-1, 2):
					out.append(Vector2i(x, y))
		Kind.SOLID:
			out = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)]
	return out
