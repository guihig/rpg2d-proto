extends GutTest
## The scenery rules (tools/content/scenery_planner.gd), checked on the built
## maps of every land: entrances sit in a cliff, and trees and props cover nothing they
## shouldn't.

const Scenery = preload("res://tools/content/scenery_sheet.gd")
## [layout, map] of each land.
const LANDS: Array[Array] = [
	[
		preload("res://tools/content/world_layout.gd"),
		preload("res://src/world/overworld/world_map.tscn")
	],
	[
		preload("res://tools/content/amber_layout.gd"),
		preload("res://src/world/overworld/amberlands_map.tscn")
	],
	[
		preload("res://tools/content/midwater_layout.gd"),
		preload("res://src/world/overworld/midwater_map.tscn")
	],
	[
		preload("res://tools/content/skerry_layout.gd"),
		preload("res://src/world/overworld/skerrows_map.tscn")
	],
	[
		preload("res://tools/content/maw_layout.gd"),
		preload("res://src/world/overworld/greenmaw_map.tscn")
	],
	[
		preload("res://tools/content/marches_layout.gd"),
		preload("res://src/world/overworld/russet_marches_map.tscn")
	],
	[
		preload("res://tools/content/rime_layout.gd"),
		preload("res://src/world/overworld/rimelands_map.tscn")
	],
	[
		preload("res://tools/content/tide_layout.gd"),
		preload("res://src/world/overworld/undertide_map.tscn")
	],
	[
		preload("res://tools/content/dusk_layout.gd"),
		preload("res://src/world/overworld/duskmere_map.tscn")
	],
]
const ROCK: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1)]
const FACE_ROWS: int = 2

var layout: GDScript
var map: Node2D
var ground: TileMapLayer
var props: TileMapLayer


## Looks at land `index` of LANDS from here on.
func _use(index: int) -> void:
	if map != null:
		map.free()
	layout = LANDS[index][0]
	map = (LANDS[index][1] as PackedScene).instantiate()
	add_child(map)
	ground = map.get_node(^"Ground")
	props = map.get_node(^"Props")


func after_all() -> void:
	map.free()


func _is_rock(cell: Vector2i) -> bool:
	return ground.get_cell_atlas_coords(cell) in ROCK


func _is_face(cell: Vector2i) -> bool:
	if not _is_rock(cell):
		return false
	for down: int in range(1, FACE_ROWS + 1):
		var below: Vector2i = cell + Vector2i(0, down)
		if ground.get_cell_source_id(below) >= 0 and not _is_rock(below):
			return true
	return false


## Scenery sprite by its slot in the sheet.
func _names() -> Dictionary[Vector2i, StringName]:
	var out: Dictionary[Vector2i, StringName] = {}
	for name: StringName in Scenery.SPRITES:
		out[Scenery.slot(name)] = name
	return out


## [cell, name] of every tree and prop from the scenery sheet.
func _standing() -> Array[Array]:
	var names: Dictionary[Vector2i, StringName] = _names()
	var out: Array[Array] = []
	for cell: Vector2i in props.get_used_cells_by_id(Scenery.SOURCE):
		out.append([cell, names[props.get_cell_atlas_coords(cell)]])
	return out


func test_sheet_slots_do_not_overlap() -> void:
	var taken: Dictionary[Vector2i, StringName] = {}
	var areas: Dictionary[StringName, Rect2i] = {}
	for name: StringName in Scenery.SPRITES:
		areas[name] = Rect2i(Scenery.slot(name), Scenery.size(name))
	for name: StringName in Scenery.CAVES:
		areas[name] = Rect2i(Scenery.CAVES[name], Scenery.CAVE_SIZE)
	for name: StringName in Scenery.CLIFFS:
		areas[name] = Rect2i(Scenery.CLIFFS[name], Vector2i(16, Scenery.CLIFF_PHASE ** 2))
	for name: StringName in areas:
		var area: Rect2i = areas[name]
		assert_true(Rect2i(Vector2i.ZERO, Scenery.SHEET).encloses(area), "%s fits" % name)
		for y: int in range(area.position.y, area.end.y):
			for x: int in range(area.position.x, area.end.x):
				var cell: Vector2i = Vector2i(x, y)
				assert_false(taken.has(cell), "%s vs %s" % [name, taken.get(cell, "")])
				taken[cell] = name


func test_entrances_sit_in_a_flat_cliff_face(
	land: int = use_parameters(range(LANDS.size()))
) -> void:
	_use(land)
	for gate: Dictionary in layout.ENTRANCES:
		var door: Vector2i = gate.cell
		if gate.has("house"):
			assert_has(layout.HOUSES, [door, gate.house], "%s is that house's door" % gate.name)
			continue
		for x: int in range(-2, 3):
			var foot: Vector2i = door + Vector2i(x, 0)
			assert_true(_is_face(foot), "%s: cliff at %s" % [gate.name, foot])
			assert_true(_is_face(foot + Vector2i.UP), "%s: two rows tall" % gate.name)
			assert_false(_is_face(foot + Vector2i.UP * 2), "%s: a top above" % gate.name)
			assert_false(_is_rock(foot + Vector2i.DOWN), "%s: open in front" % gate.name)
		assert_true(Scenery.CAVES.has(gate.cave), "%s has a picture" % gate.name)


func test_trees_and_props_leave_cliffs_and_entrances_in_view(
	land: int = use_parameters(range(LANDS.size()))
) -> void:
	_use(land)
	var doors: Dictionary[Vector2i, bool] = {}
	for gate: Dictionary in layout.ENTRANCES:
		for y: int in range(1 if gate.has("house") else -1, 3):
			for x: int in range(-1, 2):
				doors[(gate.cell as Vector2i) + Vector2i(x, y)] = true
	var standing: Array[Array] = _standing()
	var area: int = (layout.WORLD as Rect2i).get_area()
	assert_gt(standing.size(), area / 125, "the world has scenery")
	var bad: Array[String] = []
	for entry: Array in standing:
		var cell: Vector2i = entry[0]
		for offset: Vector2i in Scenery.cover(entry[1]) + [Vector2i.ZERO]:
			var over: Vector2i = cell + offset
			if _is_face(over) or doors.has(over):
				bad.append("%s at %s covers %s" % [entry[1], cell, over])
	assert_eq(bad, [] as Array[String])


func test_nothing_stands_behind_a_low_prop_or_in_a_tree(
	land: int = use_parameters(range(LANDS.size()))
) -> void:
	_use(land)
	var cells: Dictionary[Vector2i, StringName] = {}
	for entry: Array in _standing():
		cells[entry[0]] = entry[1]
	var bad: Array[String] = []
	for cell: Vector2i in cells:
		var tree: bool = Scenery.kind(cells[cell]) == Scenery.Kind.TREE
		for offset: Vector2i in Scenery.cover(cells[cell]):
			var other: StringName = cells.get(cell + offset, &"")
			# Trees may stand behind trees (a grove), nothing else overlaps.
			if other != &"" and not (tree and Scenery.kind(other) == Scenery.Kind.TREE):
				bad.append("%s at %s hides %s" % [cells[cell], cell, other])
	assert_eq(bad, [] as Array[String])


func test_things_placed_by_hand_stay_in_view(
	land: int = use_parameters(range(LANDS.size()))
) -> void:
	_use(land)
	var spots: Dictionary[Vector2i, String] = {}
	for entry: Dictionary in layout.WAYSTONES:
		spots[entry.cell] = entry.title
	for entry: Array in layout.GATHER:
		spots[entry[0]] = entry[1]
	for entry: Array in _standing():
		for offset: Vector2i in Scenery.cover(entry[1]) + [Vector2i.ZERO]:
			var over: Vector2i = (entry[0] as Vector2i) + offset
			assert_false(spots.has(over), "%s covers %s" % [entry[1], spots.get(over, "")])
	for spot: Vector2i in spots:
		assert_false(_is_rock(spot), "%s is not inside a cliff" % spots[spot])


func test_trees_have_a_trunk_to_bump_into() -> void:
	_use(0)
	var source: TileSetAtlasSource = props.tile_set.get_source(Scenery.SOURCE)
	for name: StringName in Scenery.SPRITES:
		var solid: bool = Scenery.kind(name) in [Scenery.Kind.TREE, Scenery.Kind.SOLID]
		var data: TileData = source.get_tile_data(Scenery.slot(name), 0)
		assert_eq(data.get_collision_polygons_count(0) > 0, solid, "%s" % name)
