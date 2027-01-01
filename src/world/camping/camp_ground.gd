class_name CampGround
extends RefCounted
## Where a camp may stand in a land: on open ground, away from roads, towns, cave mouths,
## people and enemy camps. `problem()` says what is wrong with a spot ("" = nothing).
## `room()` is only about the ground itself, so anything else that is placed by hand
## (furniture, garden beds) can ask that too.

## Ground cover you can stand a tent on; roads, floors and shores have none.
const COVERS: Array[String] = [
	"Grass",
	"Sand",
	"Turf",
	"Jungle",
	"Auburn",
	"Snow",
	"Coralsand",
	"Blacksand",
	"Verdigris",
	"Fellgrass",
	"Turf389",
	"Turf391",
	"Turf407"
]
## Layers with nothing in them where a camp stands.
const SOLID: Array[String] = ["Cliff", "Plateau", "Pier", "Blockers", "Torches", "Cobbles", "Water"]
## How much of a tree's crown may cover a camp.
const LEAN: float = 14.0
## The terrain painter's tile with ground at all four corners.
const FULL_MASK: int = 15
const CLUTTER_SIZE: Vector2i = Vector2i(2, 2)
const TILE: int = 16
## How far a camp keeps from things (px, from its fire).
const FROM_TOWN: float = 64.0
const FROM_CAMPS: float = 80.0
const FROM_PATROLS: float = 56.0
const FROM_FOLK: float = 56.0
const FROM_NODES: float = 32.0
const FROM_ENEMIES: float = 150.0

var _world: Overworld
var _covers: Array[TileMapLayer] = []
var _solid: Array[TileMapLayer] = []
var _props: TileMapLayer


func _init(world: Overworld) -> void:
	_world = world
	for node: Node in world.map.get_children():
		var layer: TileMapLayer = node as TileMapLayer
		if layer == null:
			continue
		var name: String = String(layer.name)
		if COVERS.any(func(start: String) -> bool: return name.begins_with(start)):
			_covers.append(layer)
		elif SOLID.any(func(start: String) -> bool: return name.begins_with(start)):
			_solid.append(layer)
		elif name == "Props":
			_props = layer


## Why no camp with this `ground` (around its fire) fits at `at`.
func problem(ground: Rect2, at: Vector2) -> String:
	for town: ZoneData in _world.zones:
		var walls: Rect2 = Rect2(town.rect.position * TILE, town.rect.size * TILE)
		if town.rect.has_area() and walls.grow(FROM_TOWN).has_point(at):
			return "Too close to town"
	if HomePlot.covers(_world.get_tree(), at):
		return "This land is spoken for"
	var near: String = _neighbors(at)
	if near != "":
		return near
	return room(Rect2(ground.position + at, ground.size))


## Why the `area` (world pixels) isn't free, flat ground.
func room(area: Rect2) -> String:
	var from: Vector2i = Vector2i((area.position / TILE).round())
	var to: Vector2i = Vector2i((area.end / TILE).round())
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			var corner: Vector2i = Vector2i(x, y)
			if not _is_covered(corner):
				return "Needs open ground"
	for layer: TileMapLayer in _solid:
		for cell: Vector2i in cells_in(area, layer.position):
			if layer.get_cell_source_id(cell) >= 0:
				return "Needs flat, open ground"
	return "Something is in the way" if _is_crowded(area) else ""


## Bushes, stones, stumps: whoever makes camp clears them away, and they are back when the
## camp is gone (CampSite).
static func is_clutter(props: TileMapLayer, cell: Vector2i) -> bool:
	if props.get_cell_source_id(cell) != Deadwood.SCENERY:
		return false
	var source: TileSetAtlasSource = props.tile_set.get_source(Deadwood.SCENERY)
	return source.get_tile_size_in_atlas(props.get_cell_atlas_coords(cell)) == CLUTTER_SIZE


## Whether the four cells around the corner (x, y) all have ground cover.
func _is_covered(corner: Vector2i) -> bool:
	return _covers.any(
		func(layer: TileMapLayer) -> bool: return layer.get_cell_atlas_coords(corner).x == FULL_MASK
	)


static func cells_in(area: Rect2, offset: Vector2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from: Vector2i = Vector2i(((area.position - offset) / TILE).floor())
	var to: Vector2i = Vector2i(((area.end - offset - Vector2.ONE) / TILE).floor())
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			out.append(Vector2i(x, y))
	return out


## Whether a tree or prop stands in the area, or would hide part of it.
func _is_crowded(area: Rect2) -> bool:
	if _props == null:
		return false
	var tiles: TileSet = _props.tile_set
	for cell: Vector2i in cells_in(area.grow_individual(TILE, 0, TILE, TILE * 2), Vector2.ZERO):
		var source: TileSetAtlasSource = null
		if _props.get_cell_source_id(cell) >= 0:
			source = tiles.get_source(_props.get_cell_source_id(cell)) as TileSetAtlasSource
		if source == null or is_clutter(_props, cell):
			continue
		var size: Vector2 = source.get_tile_size_in_atlas(_props.get_cell_atlas_coords(cell))
		# Pictures stand on their cell and reach up: a crown may lean over the edge of a
		# camp, but not stand before the middle of it.
		var foot: Vector2 = _props.map_to_local(cell) + Vector2(0, TILE / 2.0)
		var width: float = maxf(size.x * TILE - TILE, 12.0)
		var tall: float = maxf(size.y * TILE - LEAN, TILE - 4.0)
		if Rect2(foot - Vector2(width / 2.0, tall), Vector2(width, tall - 2.0)).intersects(area):
			return true
	return false


## Too close to somebody or something?
func _neighbors(at: Vector2) -> String:
	var tree: SceneTree = _world.get_tree()
	for node: Node in tree.get_nodes_in_group(&"camps"):
		var camp: Camp = node as Camp
		if camp == null:
			continue
		if camp.global_position.distance_to(at) < camp.spread + FROM_CAMPS:
			return "Enemies camp here"
		for i: int in range(1, camp.route.size()):
			var road: Vector2 = Geometry2D.get_closest_point_to_segment(
				at, camp.route[i - 1], camp.route[i]
			)
			if road.distance_to(at) < FROM_PATROLS:
				return "A patrol walks here"
	for node: Node in tree.get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy != null and not enemy.health.is_dead():
			if enemy.global_position.distance_to(at) < FROM_ENEMIES:
				return "Enemies are near"
	for group: StringName in [&"waystones", &"landmarks", Interactable.GROUP]:
		for node: Node in tree.get_nodes_in_group(group):
			var thing: Node2D = node as Node2D
			if thing == null or CampSite.is_part(thing):
				continue
			var keep: float = FROM_NODES if thing.get_parent() is GatherNode else FROM_FOLK
			if thing.get_parent() is Deadwood:
				keep = 0.0
			if thing.global_position.distance_to(at) < keep:
				return "Something is in the way"
	return ""
