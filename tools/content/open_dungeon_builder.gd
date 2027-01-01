extends RefCounted
## Builds an open dungeon (OpenDungeon) for tools/build_dungeons.gd from a layout
## like tools/content/hollow_layout.gd: carves the areas, ways and lairs, paints
## the map (<id>_map.tscn), strews props where nothing overlaps, writes the
## playable scene (<id>.tscn, as text: the game's scripts can't be loaded in -s
## mode) and the map picture (assets/sprites/<id>_map.png, 1 px per cell).

const Terrain = preload("res://tools/content/terrain_painter.gd")
const SceneText = preload("res://tools/content/open_dungeon_scene.gd")
const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const OUT_DIR: String = "res://src/world/dungeons/"
const CAVE_LIGHTING: String = "res://src/world/lighting/cave_lighting.gd"
const TORCH_LIGHT: String = "res://src/world/lighting/flicker_light.gd"
const TILE: int = 16
const FLOOR: Vector2i = Vector2i(0, 4)
const FLOOR_SPECKS: Vector2i = Vector2i(1, 4)
const VOID_TILES: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 2)]
const CLIFF_ROCK: Vector2i = Vector2i(0, 1)
const TORCH: Vector2i = Vector2i(12, 15)
const BLOCK_FULL: Vector2i = Vector2i(15, 26)
const CAMPFIRE: Vector2i = Vector2i(7, 29)
const BONES: Vector2i = Vector2i(5, 4)
const MOSS_ROW: int = 36
const ASH_ROW: int = 38
## What pools can hold (layout.LIQUID) -> its terrain row.
const SAND_ROW: int = 86
## Stone of their own for some dungeons (layout.THEME; art_terrain.gd THEMES):
## [floor, floor with specks, rock, cliff rock, rock row, cobble row, and the column the
## rock and cobbles start at if not 0].
const THEMES: Dictionary[String, Array] = {
	"cave":
	[
		FLOOR,
		FLOOR_SPECKS,
		VOID_TILES,
		CLIFF_ROCK,
		Terrain.ROCK_ROW,
		Terrain.COBBLE_ROW,
	],
	"cistern":
	[
		Vector2i(3, 104),
		Vector2i(4, 104),
		[Vector2i(0, 104), Vector2i(2, 104)],
		Vector2i(1, 104),
		100,
		101,
	],
	"tomb":
	[
		Vector2i(11, 104),
		Vector2i(12, 104),
		[Vector2i(8, 104), Vector2i(10, 104)],
		Vector2i(9, 104),
		102,
		103,
	],
	"belfry":
	[
		Vector2i(3, 156),
		Vector2i(4, 156),
		[Vector2i(0, 156), Vector2i(2, 156)],
		Vector2i(1, 156),
		152,
		153,
	],
	"gullet":
	[
		Vector2i(11, 156),
		Vector2i(12, 156),
		[Vector2i(8, 156), Vector2i(10, 156)],
		Vector2i(9, 156),
		154,
		155,
	],
	"hive":
	[
		Vector2i(3, 220),
		Vector2i(4, 220),
		[Vector2i(0, 220), Vector2i(2, 220)],
		Vector2i(1, 220),
		216,
		217,
	],
	"vault":
	[
		Vector2i(11, 220),
		Vector2i(12, 220),
		[Vector2i(8, 220), Vector2i(10, 220)],
		Vector2i(9, 220),
		218,
		219,
	],
	"kiln":
	[
		Vector2i(3, 244),
		Vector2i(4, 244),
		[Vector2i(0, 244), Vector2i(2, 244)],
		Vector2i(1, 244),
		240,
		241,
	],
	"barrow":
	[
		Vector2i(3, 284),
		Vector2i(4, 284),
		[Vector2i(0, 284), Vector2i(2, 284)],
		Vector2i(1, 284),
		280,
		281,
	],
	"hall":
	[
		Vector2i(11, 284),
		Vector2i(12, 284),
		[Vector2i(8, 284), Vector2i(10, 284)],
		Vector2i(9, 284),
		282,
		283,
	],
	"breath":
	[
		Vector2i(3, 324),
		Vector2i(4, 324),
		[Vector2i(0, 324), Vector2i(2, 324)],
		Vector2i(1, 324),
		320,
		321,
	],
	"winter":
	[
		Vector2i(11, 324),
		Vector2i(12, 324),
		[Vector2i(8, 324), Vector2i(10, 324)],
		Vector2i(9, 324),
		322,
		323,
	],
	"liner":
	[
		Vector2i(3, 372),
		Vector2i(4, 372),
		[Vector2i(0, 372), Vector2i(2, 372)],
		Vector2i(1, 372),
		368,
		369,
	],
	"drain":
	[
		Vector2i(11, 372),
		Vector2i(12, 372),
		[Vector2i(8, 372), Vector2i(10, 372)],
		Vector2i(9, 372),
		370,
		371,
	],
	"chrysalis":
	[
		Vector2i(3, 412),
		Vector2i(4, 412),
		[Vector2i(0, 412), Vector2i(2, 412)],
		Vector2i(1, 412),
		408,
		409,
	],
	"noonfall":
	[
		Vector2i(11, 412),
		Vector2i(12, 412),
		[Vector2i(8, 412), Vector2i(10, 412)],
		Vector2i(9, 412),
		410,
		411,
	],
	"lantern":
	[
		Vector2i(3, 444),
		Vector2i(4, 444),
		[Vector2i(0, 444), Vector2i(2, 444)],
		Vector2i(1, 444),
		440,
		441,
	],
	"assembly":
	[
		Vector2i(11, 444),
		Vector2i(12, 444),
		[Vector2i(8, 444), Vector2i(10, 444)],
		Vector2i(9, 444),
		442,
		443,
	],
	"firebox":
	[
		Vector2i(3, 491),
		Vector2i(4, 491),
		[Vector2i(0, 491), Vector2i(2, 491)],
		Vector2i(1, 491),
		487,
		488,
	],
	"well":
	[
		Vector2i(11, 491),
		Vector2i(12, 491),
		[Vector2i(8, 491), Vector2i(10, 491)],
		Vector2i(9, 491),
		489,
		490,
	],
	"eye":
	[
		Vector2i(3, 275),
		Vector2i(4, 275),
		[Vector2i(0, 275), Vector2i(2, 275)],
		Vector2i(1, 275),
		273,
		274,
	],
	"loft":
	[
		Vector2i(19, 491),
		Vector2i(20, 491),
		[Vector2i(16, 491), Vector2i(18, 491)],
		Vector2i(17, 491),
		487,
		488,
		16,
	],
	"nights":
	[
		Vector2i(27, 491),
		Vector2i(28, 491),
		[Vector2i(24, 491), Vector2i(26, 491)],
		Vector2i(25, 491),
		489,
		490,
		16,
	],
	"gyre":
	[
		Vector2i(19, 220),
		Vector2i(20, 220),
		[Vector2i(16, 220), Vector2i(18, 220)],
		Vector2i(17, 220),
		216,
		217,
		16,
	],
}
## Themes that are houses: a carpet in every lair.
const CARPETED: Array[String] = ["hall", "winter", "liner"]
const LIQUID_ROWS: Dictionary[String, int] = {
	"water": 37,
	"lake": 24,
	"sky": 277,
	"night": 214,
	"lava": 39,
	"bile": 171,
	"honey": 225,
	"sap": 226,
	"wine": 289
}
## Liquids that glow.
const POOL_LIGHTS: Dictionary[String, Color] = {
	"lava": Color(1.0, 0.42, 0.18),
	"bile": Color(0.5, 0.8, 0.3),
	"honey": Color(0.72, 0.45, 0.14),
	"sap": Color(0.4, 0.72, 1.0)
}
## Rock thinner than this (cells) between two floors is opened up, so every wall
## has room for its cliff face.
const THIN: int = 3
## Bare floor around a carpet ("rug" floors and the lairs of CARPETED themes), in cells.
const RUG_EDGE: int = 3
## Torches hang on the walls over town floors this far apart.
const TORCH_GAP: int = 9
## Along the ways (corridors), a torch hangs where none is this near (cells), so
## no stretch of a long corridor is black (plan item 3).
const WAY_TORCH_GAP: int = 11
## Way lamps stand only where the side wall runs straight this many cells up and down.
const WAY_RUN: int = 3
## Floor cells kept free of strewn props around camps, gates and people.
const CLEARING: int = 3
const PIC_ROCK: Color = Color("241f33")
const PIC_WALL: Color = Color("4a4262")
const PIC_ROAD: Color = Color("c9a57a")
const PIC_LIQUIDS: Dictionary[String, Color] = {
	"water": Color("2f7a86"),
	"lake": Color("3f7fc0"),
	"lava": Color("e0702c"),
	"bile": Color("8fbf3f"),
	"honey": Color("f0a838"),
	"sap": Color("5fb0ec"),
	"wine": Color("b8365a"),
	"sky": Color("8fc0ec"),
	"night": Color("2c3a78")
}
const PIC_LAIR: Color = Color("9a5560")
const PIC_FLOORS: Dictionary[String, Color] = {
	"town": Color("94806c"),
	"moss": Color("4c7d55"),
	"mud": Color("7c6154"),
	"ruin": Color("71688a"),
	"ash": Color("5d5262"),
	"bone": Color("9a8f86"),
	"sand": Color("c79a5c"),
	"flood": Color("4d6f70"),
	"rug": Color("8f3a44"),
	"plain": Color("8f8494"),
}
## Where a camp's tents may go, from its fire (best first).
const TENT_SPOTS: Array[Vector2i] = [
	Vector2i(-4, -1),
	Vector2i(4, -1),
	Vector2i(-1, -3),
	Vector2i(-4, 1),
	Vector2i(4, 1),
	Vector2i(3, -3),
	Vector2i(-4, -3),
	Vector2i(-3, 4),
	Vector2i(3, 4),
]

var layout: Object
## Its row of THEMES.
var theme: Array
## Its key in THEMES (layout.THEME, "cave" if it has none).
var theme_id: String = "cave"
var floors: Dictionary[Vector2i, bool] = {}
## Cells no strewn prop may stand on (ways, roads, camps, placed props…).
var taken: Dictionary[Vector2i, bool] = {}
var water: Dictionary[Vector2i, bool] = {}
var road: Dictionary[Vector2i, bool] = {}
## Floor cells carved by the ways.
var way_cells: Dictionary[Vector2i, bool] = {}
var way_lamps: Array[Vector2i] = []
## Region or lair name -> its cells.
var areas: Dictionary[String, Dictionary] = {}
## Every prop: [name, cell of its foot].
var props: Array[Array] = []
var _tile_set: TileSet
## Cell -> the prop whose picture covers it.
var _prop_cells: Dictionary[Vector2i, String] = {}
var _clashes: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(p_layout: Object) -> void:
	layout = p_layout
	theme_id = layout.get_script().get_script_constant_map().get("THEME", "cave")
	theme = THEMES[theme_id]


func build() -> Error:
	_tile_set = load(TILESET_PATH)
	_rng.seed = hash(layout.ID)
	_carve()
	_reserve()
	_strew()
	_lamp_ways()
	var err: Error = _save_map()
	if err == OK:
		err = _save_picture()
	if err == OK:
		err = SceneText.new(self).write()
	return err if _clashes == 0 else FAILED


func map_path() -> String:
	return OUT_DIR + "%s_map.tscn" % layout.ID


func scene_path() -> String:
	return OUT_DIR + "%s.tscn" % layout.ID


func picture_path() -> String:
	return "res://assets/sprites/%s_map.png" % layout.ID


# --- Ground -----------------------------------------------------------------------


func _carve() -> void:
	var walls: Dictionary[Vector2i, bool] = {}
	for lair: Array in layout.LAIRS:
		for cell: Vector2i in _rect_cells((lair[2] as Rect2i).grow(THIN)):
			walls[cell] = true
	for region: Array in layout.REGIONS:
		var cells: Dictionary = _room(region) if region.size() > 4 else _blob(region[1], region[2])
		for cell: Vector2i in cells.keys():
			if walls.has(cell):
				cells.erase(cell)
			else:
				floors[cell] = true
		areas[region[0]] = cells
	for way: Array in layout.WAYS:
		_way(way)
	_open_thin_walls(walls)
	for lair: Array in layout.LAIRS:
		areas[lair[1]] = {}
		for cell: Vector2i in _rect_cells(lair[2]):
			floors[cell] = true
			areas[lair[1]][cell] = true
	for line: Array in layout.ROADS:
		for cell: Vector2i in _line(line, 2, false):
			if floors.has(cell):
				road[cell] = true
	for pool: Array in layout.POOLS:
		for cell: Vector2i in _blob(pool[0], pool[1]):
			if floors.has(cell) and not taken.has(cell) and not road.has(cell):
				water[cell] = true


## A region with "room" after its floor is a built one: straight walls, square corners.
func _room(region: Array) -> Dictionary:
	var cells: Dictionary = {}
	var half: Vector2i = Vector2i(region[2])
	for cell: Vector2i in _rect_cells(Rect2i(region[1] - half, half * 2 + Vector2i.ONE)):
		cells[cell] = true
	return cells


## An ellipse with a soft, uneven edge.
func _blob(center: Vector2i, radii: Vector2) -> Dictionary:
	var cells: Dictionary = {}
	var phase: float = hash(center) % 628 / 100.0
	var reach: Vector2i = Vector2i(radii.ceil()) + Vector2i(2, 2)
	for cell: Vector2i in _rect_cells(Rect2i(center - reach, reach * 2 + Vector2i.ONE)):
		var d: Vector2 = Vector2(cell - center) / radii
		var angle: float = d.angle()
		var edge: float = 1.0 + 0.07 * sin(angle * 3.0 + phase) + 0.05 * sin(angle * 5.0 - phase)
		if d.length() < edge:
			cells[cell] = true
	return cells


## Carves a way and keeps strewn props and water off its middle.
func _way(way: Array) -> void:
	var points: Array = way.slice(1)
	for cell: Vector2i in _line(points, way[0], true):
		floors[cell] = true
		way_cells[cell] = true
	for cell: Vector2i in _line(points, 3, false):
		taken[cell] = true


## The cells within `width` of a line through `points`; `rough` edges it.
func _line(points: Array, width: int, rough: bool) -> Array[Vector2i]:
	var cells: Dictionary[Vector2i, bool] = {}
	for i: int in range(1, points.size()):
		var from: Vector2 = Vector2(points[i - 1])
		var to: Vector2 = Vector2(points[i])
		var steps: int = ceili(from.distance_to(to) * 2.0)
		# Straight up-and-down or sideways legs keep clean edges (lair doors).
		var straight: bool = from.x == to.x or from.y == to.y
		for s: int in steps + 1:
			var at: Vector2 = from.lerp(to, float(s) / steps)
			var size: int = width
			if rough and not straight and hash(Vector2i(at / 3.0)) % 3 == 0:
				size += 1
			var corner: Vector2i = Vector2i((at - Vector2.ONE * (size / 2.0 - 0.5)).round())
			for cell: Vector2i in _rect_cells(Rect2i(corner, Vector2i(size, size))):
				cells[cell] = true
	return cells.keys()


func _open_thin_walls(walls: Dictionary[Vector2i, bool]) -> void:
	for step: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT]:
		var opened: Array[Vector2i] = []
		for cell: Vector2i in floors:
			for gap: int in range(1, THIN):
				if floors.has(cell + step):
					break
				if floors.has(cell + step * (gap + 1)):
					for i: int in gap:
						opened.append(cell + step * (i + 1))
					break
		for cell: Vector2i in opened:
			if not walls.has(cell):
				floors[cell] = true


func _rect_cells(rect: Rect2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			cells.append(Vector2i(x, y))
	return cells


# --- Props ------------------------------------------------------------------------


## Marks what must stay clear, and places the props set by hand (moved off the
## ways only by whoever writes the layout: a clash is an error).
## Whether a prop or vein stands on `cell`.
func is_covered(cell: Vector2i) -> bool:
	return _prop_cells.has(cell)


func _reserve() -> void:
	for cell: Vector2i in road:
		taken[cell] = true
	for cell: Vector2i in water:
		for near: Vector2i in _rect_cells(Rect2i(cell - Vector2i.ONE, Vector2i(3, 3))):
			taken[near] = true
	for camp: Array in layout.CAMPS:
		for cell: Vector2i in _rect_cells(Rect2i(camp[0] - Vector2i(2, 2), Vector2i(5, 5))):
			taken[cell] = true
	var spots: Array[Vector2i] = [layout.REST, layout.STASH]
	for stone: Array in layout.WAYSTONES:
		spots.append(stone[2])
	for gate: Array in layout.GATES:
		spots.append(gate[1])
	for npc: Array in layout.NPCS:
		spots.append(npc[2])
	for spot: Vector2i in spots:
		var size: Vector2i = Vector2i.ONE * CLEARING
		for cell: Vector2i in _rect_cells(Rect2i(spot - size / 2, size)):
			taken[cell] = true
	for vein: Array in layout.VEINS:
		_reserve_vein(vein[0], vein[1])
	for prop: Array in layout.PLACED:
		var clash: String = _clash(prop[0], prop[1], false)
		if clash != "":
			_clashes += 1
			push_error("%s: %s at %s %s" % [layout.ID, prop[0], prop[1], clash])
		_put(prop[0], prop[1])
	for camp: Array in layout.CAMPS:
		if camp[3] is String and camp[3] == "tents":
			_pitch(camp[0])


## A vein stands on open floor, off the ways, with room around it to work.
func _reserve_vein(at: Vector2i, kind: StringName) -> void:
	if not floors.has(at) or water.has(at) or taken.has(at):
		_clashes += 1
		push_error("%s: the %s at %s is not on free floor" % [layout.ID, kind, at])
	_prop_cells[at] = kind
	for cell: Vector2i in _rect_cells(Rect2i(at - Vector2i.ONE, Vector2i(3, 3))):
		taken[cell] = true


## Up to two tents around a camp's fire, on the first free spots (one is a must).
func _pitch(fire: Vector2i) -> void:
	var left: int = 2
	for side: Vector2i in TENT_SPOTS:
		if left > 0 and _clash(layout.TENT, fire + side, true) == "":
			_put(layout.TENT, fire + side)
			left -= 1
	if left == 2:
		_clashes += 1
		push_error("%s: no room for tents at the camp %s" % [layout.ID, fire])


## The cells a prop's picture covers when its foot is on `at`.
func _covered(prop: String, at: Vector2i) -> Rect2i:
	var size: Vector2i = (layout.PROPS[prop][0] as Rect2i).size
	if prop in layout.FLAT_PROPS:
		return Rect2i(at - size / 2, size + Vector2i(1, 1))
	return Rect2i(at - Vector2i(size.x / 2, size.y - 1), Vector2i(size.x / 2 * 2 + 1, size.y))


## Why `prop` can't stand on `at` ("" = it can): its whole picture must lie on
## open floor, clear of every other one and, when `strict`, of the ways.
func _clash(prop: String, at: Vector2i, strict: bool) -> String:
	for cell: Vector2i in _rect_cells(_covered(prop, at)):
		if not floors.has(cell):
			return "covers the wall at %s" % cell
		if water.has(cell):
			return "stands in water at %s" % cell
		if strict and taken.has(cell):
			return "is in the way at %s" % cell
		if _prop_cells.has(cell):
			return "overlaps %s" % _prop_cells[cell]
	return ""


func _put(prop: String, at: Vector2i) -> void:
	props.append([prop, at])
	for cell: Vector2i in _rect_cells(_covered(prop, at)):
		_prop_cells[cell] = prop
		taken[cell] = true


func _strew() -> void:
	for area: String in layout.SCATTER:
		var cells: Array = areas[area].keys()
		cells.sort()
		for kind: Array in layout.SCATTER[area]:
			var left: int = kind[1]
			for attempt: int in 300:
				if left == 0:
					break
				var at: Vector2i = cells[_rng.randi_range(0, cells.size() - 1)]
				if _clash(kind[0], at, true) == "":
					_put(kind[0], at)
					left -= 1


## A standing lamp on up-and-down ways, which have no top wall for a torch: against the side
## rock, where no light stands near. The lamp is the dungeon's own (`_way_lamp`).
func _lamp_ways() -> void:
	var lamp: String = _way_lamp()
	var lit: Array[Vector2i] = []
	for prop: Array in props:
		if (layout.PROPS[prop[0]] as Array).size() > 3:
			lit.append(prop[1])
	var lairs: Dictionary[Vector2i, bool] = {}
	for lair: Array in layout.LAIRS:
		lairs.merge(areas[lair[1]])
	var town: Dictionary = areas[layout.TOWN]
	var cells: Array[Vector2i] = way_cells.keys()
	cells.sort()
	for cell: Vector2i in cells:
		if town.has(cell) or lairs.has(cell) or not _straight_side(cell):
			continue
		if _clash(lamp, cell, false) != "" or _clash(lamp, cell + Vector2i.DOWN, false) != "":
			continue
		if lit.any(func(other: Vector2i) -> bool: return _gap(other, cell) < WAY_TORCH_GAP):
			continue
		_put(lamp, cell)
		lit.append(cell)
		way_lamps.append(cell)


## The glowing prop this dungeon places most that is small enough for a way; a brazier if none.
func _way_lamp() -> String:
	var counts: Dictionary[String, int] = {}
	for prop: Array in layout.PLACED:
		var row: Array = layout.PROPS[prop[0]]
		if row.size() > 3 and (row[0] as Rect2i).size.x == 1 and (row[1] as Vector2).x > 0:
			counts[prop[0]] = counts.get(prop[0], 0) + 1
	var best: String = "brazier"
	for prop: String in counts:
		if counts[prop] > counts.get(best, 0):
			best = prop
	return best


## Whether `cell` lies against a straight up-and-down wall, three cells of it above and below.
func _straight_side(cell: Vector2i) -> bool:
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		var straight: bool = true
		for k: int in range(-WAY_RUN, WAY_RUN + 1):
			var at: Vector2i = cell + Vector2i.DOWN * k
			if not floors.has(at) or floors.has(at + side):
				straight = false
				break
		if straight:
			return true
	return false


func _gap(a: Vector2i, b: Vector2i) -> int:
	var d: Vector2i = (a - b).abs()
	return maxi(d.x, d.y)


# --- Map scene ----------------------------------------------------------------------


func _save_map() -> Error:
	var bounds: Rect2i = Rect2i(Vector2i.ZERO, layout.SIZE)
	var root: Node2D = Node2D.new()
	root.name = "%sMap" % String(layout.ID).capitalize()
	root.y_sort_enabled = true
	var ground: TileMapLayer = _layer(root, "Ground")
	ground.z_index = -2
	var rock: Dictionary = {}
	for cell: Vector2i in _rect_cells(bounds):
		var h: int = posmod((cell.x * 73856093) ^ (cell.y * 19349663), 97)
		var tile: Vector2i = theme[1] if h % 9 == 0 else theme[0]
		if not floors.has(cell):
			tile = theme[2][h % (theme[2] as Array).size()]
			if floors.has(cell + Vector2i.DOWN):
				tile = theme[3]
			rock[cell] = true
		ground.set_cell(cell, 0, tile)
	var tile_props: TileMapLayer = _layer(root, "Props")
	tile_props.y_sort_enabled = true
	tile_props.set_cell(layout.REST, 0, CAMPFIRE)
	for camp: Array in layout.CAMPS:
		if camp[3] is String and camp[3] == "tents":
			tile_props.set_cell(camp[0], 0, CAMPFIRE)
	for lair: Array in layout.LAIRS:
		var rect: Rect2i = lair[2]
		for corner: Vector2i in [Vector2i(3, 2), Vector2i(rect.size.x - 4, rect.size.y - 2)]:
			if (
				not water.has(rect.position + corner)
				and not _prop_cells.has(rect.position + corner)
			):
				tile_props.set_cell(rect.position + corner, 0, BONES)
	var blockers: TileMapLayer = _layer(root, "Blockers")
	for cell: Vector2i in water:
		blockers.set_cell(cell, 0, BLOCK_FULL)
	var column: int = theme[6] if theme.size() > 6 else 0
	var moss: Dictionary = {}
	var ash: Dictionary = {}
	var sand: Dictionary = {}
	var cobbles: Dictionary = {}
	_cover(moss, ash, cobbles)
	_cover_sand(sand)
	for entry: Array in [
		["Moss", moss, MOSS_ROW, 1, 0],
		["Ash", ash, ASH_ROW, 1, 0],
		["Cobbles", cobbles, theme[5], Terrain.VARIANTS, column],
		["Sand", sand, SAND_ROW, Terrain.VARIANTS, 0],
		["Water", water, LIQUID_ROWS[layout.LIQUID], 1, 0],
		["Rock", rock, theme[4], Terrain.VARIANTS, column],
	]:
		if entry[0] == "Sand" and sand.is_empty():
			continue
		var layer: TileMapLayer = Terrain.make_layer(entry[0], _tile_set)
		root.add_child(layer)
		layer.owner = root
		Terrain.paint(layer, entry[1], entry[2], bounds, entry[3], entry[4])
		if entry[0] == "Water" and layout.LIQUID == "lava":
			# Lava gives its own light.
			var glow: CanvasItemMaterial = CanvasItemMaterial.new()
			glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			layer.material = glow
	_light(root)
	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, map_path())
	root.free()
	return err


func _layer(root: Node2D, layer_name: String) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = _tile_set
	root.add_child(layer)
	layer.owner = root
	return layer


## Moss, paving and roads by the kind of floor each area has.
func _cover(moss: Dictionary, ash: Dictionary, cobbles: Dictionary) -> void:
	for region: Array in layout.REGIONS:
		for cell: Vector2i in areas[region[0]]:
			var wave: float = _wave(cell)
			match region[3]:
				"town":
					# Paved in the middle, broken up toward the walls.
					var far: float = (Vector2(cell - region[1]) / region[2]).length()
					if far + 0.25 * wave < 0.72:
						cobbles[cell] = true
				"ruin":
					if wave > 0.05:
						cobbles[cell] = true
				"ash":
					if wave > -0.7:
						ash[cell] = true
				"bone":
					ash[cell] = true
					if wave > 0.35:
						cobbles[cell] = true
				"flood":
					# Broken tiles with moss in the joints.
					if wave > -0.1:
						cobbles[cell] = true
					elif wave < -0.5:
						moss[cell] = true
				"sand":
					if wave < -0.25:
						cobbles[cell] = true
				"rug":
					# A carpet laid out straight, with bare floor around it.
					var off: Vector2i = (cell - region[1]).abs()
					var half: Vector2i = Vector2i(region[2]) - Vector2i.ONE * RUG_EDGE
					if off.x <= half.x and off.y <= half.y:
						cobbles[cell] = true
				"moss":
					if wave > -0.45:
						moss[cell] = true
				"mud":
					if wave < -0.55:
						moss[cell] = true
	for lair: Array in layout.LAIRS:
		var rect: Rect2i = lair[2]
		if theme_id in CARPETED:
			for cell: Vector2i in _rect_cells(rect.grow(-RUG_EDGE)):
				cobbles[cell] = true
			continue
		for cell: Vector2i in _rect_cells(rect.grow(-3)):
			var d: Vector2 = Vector2(cell - rect.get_center()) / (Vector2(rect.size) * 0.36)
			if d.length() < 1.0 + 0.15 * _wave(cell):
				cobbles[cell] = true
	for cell: Vector2i in road:
		cobbles[cell] = true


## Sand that ran in: deep in "sand" areas, thin drifts over the paving elsewhere.
func _cover_sand(sand: Dictionary) -> void:
	for region: Array in layout.REGIONS:
		if region[3] == "sand":
			for cell: Vector2i in areas[region[0]]:
				if _wave(cell) > -0.35 and not road.has(cell):
					sand[cell] = true
	if theme == THEMES["tomb"]:
		for lair: Array in layout.LAIRS:
			for cell: Vector2i in areas[lair[1]]:
				if _wave(cell + Vector2i(7, 3)) > 0.55:
					sand[cell] = true


## Slow noise over the map, -1..1.
func _wave(cell: Vector2i) -> float:
	var p: Vector2 = Vector2(cell)
	return (
		0.5 * sin(p.x * 0.61 + sin(p.y * 0.37) * 1.7)
		+ 0.5 * sin(p.y * 0.53 + sin(p.x * 0.29 + 2.0) * 1.9)
	)


## The dark, torches on the walls of the lairs and the village, and lava light.
func _light(root: Node2D) -> void:
	var darkness: CanvasModulate = CanvasModulate.new()
	darkness.name = "Darkness"
	darkness.set_script(load(CAVE_LIGHTING))
	darkness.set(&"dark", layout.DARKNESS)
	root.add_child(darkness)
	darkness.owner = root
	var torches: TileMapLayer = _layer(root, "Torches")
	torches.position = Vector2(0, 5)
	torches.z_index = -1
	for lair: Array in layout.LAIRS:
		var rect: Rect2i = lair[2]
		for x: int in [rect.position.x + 3, rect.end.x - 4]:
			torches.set_cell(Vector2i(x, rect.position.y - 1), 0, TORCH)
	var last: int = -TORCH_GAP
	var town: Dictionary = areas[layout.TOWN]
	for x: int in layout.SIZE.x:
		for y: int in range(1, layout.SIZE.y):
			var cell: Vector2i = Vector2i(x, y)
			if x - last >= TORCH_GAP and town.has(cell) and not floors.has(cell + Vector2i.UP):
				torches.set_cell(cell + Vector2i.UP, 0, TORCH)
				last = x
	_hang_way_torches(torches, town)
	var lights: Node2D = Node2D.new()
	lights.name = "TorchLights"
	root.add_child(lights)
	lights.owner = root
	var at: Array[Vector2] = []
	for cell: Vector2i in torches.get_used_cells():
		at.append(torches.position + Vector2(cell * TILE) + Vector2(8, 16))
	at.append(center(layout.REST))
	for camp: Array in layout.CAMPS:
		if camp[3] is String and camp[3] == "tents":
			at.append(center(camp[0]))
	for i: int in at.size():
		_add_light(lights, "Torch%d" % (i + 1), at[i])
	if POOL_LIGHTS.has(layout.LIQUID):
		for i: int in layout.POOLS.size():
			var pool: Array = layout.POOLS[i]
			var light: Node = _add_light(
				lights, "%s%d" % [layout.LIQUID.capitalize(), i + 1], center(pool[0])
			)
			light.set(&"tint", POOL_LIGHTS[layout.LIQUID])
			light.set(&"radius", roundi((pool[1] as Vector2).x * TILE + 44.0))
			light.set(&"flicker", 0.05)


## Torches on the walls over the ways, where no torch hangs near.
func _hang_way_torches(torches: TileMapLayer, town: Dictionary) -> void:
	var hung: Array[Vector2i] = torches.get_used_cells()
	hung.append_array(way_lamps)
	var cells: Array[Vector2i] = way_cells.keys()
	cells.sort()
	for cell: Vector2i in cells:
		var wall: Vector2i = cell + Vector2i.UP
		if floors.has(wall) or town.has(cell) or water.has(cell) or not floors.has(cell):
			continue
		if not hung.any(func(other: Vector2i) -> bool: return _gap(other, wall) < WAY_TORCH_GAP):
			torches.set_cell(wall, 0, TORCH)
			hung.append(wall)


func _add_light(lights: Node2D, light_name: String, at: Vector2) -> Node:
	var light: PointLight2D = PointLight2D.new()
	light.name = light_name
	light.set_script(load(TORCH_LIGHT))
	light.position = at
	lights.add_child(light)
	light.owner = lights.owner
	return light


# --- Picture --------------------------------------------------------------------------


func _save_picture() -> Error:
	var image: Image = Image.create_empty(layout.SIZE.x, layout.SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(PIC_ROCK)
	for cell: Vector2i in floors:
		image.set_pixelv(cell, PIC_FLOORS["mud"])
		if not floors.has(cell + Vector2i.UP) and cell.y > 0:
			image.set_pixelv(cell + Vector2i.UP, PIC_WALL)
	for region: Array in layout.REGIONS:
		for cell: Vector2i in areas[region[0]]:
			image.set_pixelv(cell, PIC_FLOORS[region[3]])
	for lair: Array in layout.LAIRS:
		for cell: Vector2i in areas[lair[1]]:
			image.set_pixelv(cell, PIC_LAIR)
	for cell: Vector2i in road:
		image.set_pixelv(cell, PIC_ROAD)
	for cell: Vector2i in water:
		image.set_pixelv(cell, PIC_LIQUIDS[layout.LIQUID])
	for prop: Array in props:
		if (layout.PROPS[prop[0]][0] as Rect2i).size.y == 3:
			for cell: Vector2i in _rect_cells(Rect2i(prop[1] - Vector2i(1, 1), Vector2i(3, 2))):
				image.set_pixelv(cell, PIC_WALL)
	return image.save_png(picture_path())


## Pixel center of a cell.
func center(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE, TILE) / 2.0


## Corridor mouths of a lair: floor cells just outside its edge, in runs.
func openings(rect: Rect2i) -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	for y: int in [rect.position.y - 1, rect.end.y]:
		var start: int = -1
		for x: int in range(rect.position.x, rect.end.x + 1):
			var open: bool = x < rect.end.x and floors.has(Vector2i(x, y))
			if open and start < 0:
				start = x
			elif not open and start >= 0:
				result.append(Rect2i(start, y, x - start, 1))
				start = -1
	for x: int in [rect.position.x - 1, rect.end.x]:
		var start: int = -1
		for y: int in range(rect.position.y, rect.end.y + 1):
			var open: bool = y < rect.end.y and floors.has(Vector2i(x, y))
			if open and start < 0:
				start = y
			elif not open and start >= 0:
				result.append(Rect2i(x, start, 1, y - start))
				start = -1
	return result
