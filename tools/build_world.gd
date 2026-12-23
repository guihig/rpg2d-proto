extends SceneTree
## Builds the open world from tools/content/world_layout.gd:
##   src/world/overworld/world_map.tscn   tiles: ground, blended terrain (rock,
##       cobbles, grass, water), cliffs, shadows, decor, props (trees…), invisible
##       blockers
##   src/world/overworld/overworld.tscn   the playable scene: Haven's folk,
##       camps, waystones, instance entrances, spawns, UI (written as text)
##   data/zones/<id>.tres                 one ZoneData per zone
##   assets/sprites/world_map.png         the world map picture (1 px per cell)
## Painting is seeded, so the same layout always gives the same map.
##   godot --headless -s tools/build_world.gd
## Re-running OVERWRITES all of them. Edit the layout instead.

const Terrain = preload("res://tools/content/terrain_painter.gd")
const Layout = preload("res://tools/content/world_layout.gd")
const HavenPainter = preload("res://tools/content/haven_painter.gd")
const SceneWriter = preload("res://tools/content/world_scene_writer.gd")
const SceneryPlanner = preload("res://tools/content/scenery_planner.gd")
const Minimap = preload("res://tools/content/world_minimap.gd")

const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const MAP_PATH: String = "res://src/world/overworld/world_map.tscn"
const ZONE_DIR: String = "res://data/zones/"

const ROCK: Vector2i = Vector2i(0, 0)
const CLIFF_ROCK: Vector2i = Vector2i(0, 1)
const FLOOR: Vector2i = Vector2i(0, 4)
const FLOOR_SPECKS: Vector2i = Vector2i(1, 4)
const FENCE: Vector2i = Vector2i(10, 26)
const POST: Vector2i = Vector2i(11, 26)
const SIGNPOST: Vector2i = Vector2i(9, 27)
const WHEAT: Vector2i = Vector2i(6, 28)
const CABBAGES: Vector2i = Vector2i(7, 28)
const BLOCK_FULL: Vector2i = Vector2i(15, 26)
## Signposts (cells): at the north fork and before the closed north pass.
const SIGNS: Array[Vector2i] = [Vector2i(17, -9), Vector2i(12, -20), Vector2i(17, 27)]

## Outdoor zones (layout ZONES with a "style"); the world covers them all.
var zones: Array[Dictionary] = []
var world: Rect2i
var rock: Dictionary = {}
var water: Dictionary = {}
var path: Dictionary = {}
var cobbles: Dictionary = {}
var grass: Dictionary = {}
var field: Dictionary = {}
## Cells kept clear of trees and clutter.
var reserved: Dictionary = {}
var trees: Dictionary = {}
## Cliff shapes and everything that stands on the ground.
var scenery: SceneryPlanner
var _noise: FastNoiseLite = FastNoiseLite.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _haven: HavenPainter = HavenPainter.new()


func _init() -> void:
	var tile_set: TileSet = load(TILESET_PATH)
	if tile_set == null:
		push_error("Missing %s, run tools/build_test_room.gd first" % TILESET_PATH)
		quit(1)
		return
	for zone: Dictionary in Layout.ZONES:
		if zone.has("style"):
			zones.append(zone)
			world = zone.rect if world.size == Vector2i.ZERO else world.merge(zone.rect)
	world = world.grow(Layout.BORDER)
	_noise.seed = Layout.SEED
	_noise.frequency = 0.08
	_rng.seed = Layout.SEED
	scenery = SceneryPlanner.new(self, Layout.new())
	trees = scenery.trees
	_plan()
	var err: Error = _save_map(tile_set)
	if err == OK:
		err = _save_zones()
	if err == OK:
		err = Minimap.new().save(self)
	if err == OK:
		err = SceneWriter.new().write(Layout, world.position)
	print("World built: %s (%d trees)" % [error_string(err), trees.size()])
	quit(0 if err == OK else 1)


# --- Planning: which cell is what ----------------------------------------------------


func _plan() -> void:
	var haven_zone: Rect2i = HavenPainter.RECT.grow(1)
	for y: int in range(world.position.y - 1, world.end.y + 1):
		for x: int in range(world.position.x - 1, world.end.x + 1):
			var cell: Vector2i = Vector2i(x, y)
			if not haven_zone.has_point(cell) and _is_rock(cell):
				rock[cell] = true
	for pond: Array in Layout.PONDS:
		_fill_ellipse(water, pond[0], pond[1], 0.18)
	_plan_pools()
	for creek: Dictionary in Layout.CREEKS:
		_fill_line(water, creek.points, creek.width, 0.3)
	for line: Dictionary in Layout.PATHS:
		_fill_line(path, line.points, line.get("width", 2.4), 0.35)
	for cell: Vector2i in water.keys():
		if rock.has(cell) or haven_zone.has_point(cell):
			water.erase(cell)
	for cell: Vector2i in path.keys():
		rock.erase(cell)
		water.erase(cell)
		if HavenPainter.RECT.has_point(cell):
			path.erase(cell)
		elif absi(cell.x - 14) <= 2 and _haven_gap(cell) <= Layout.COBBLE_ROAD:
			cobbles[cell] = true
	for entry: Dictionary in Layout.FIELDS:
		var rect: Rect2i = entry.rect
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				field[Vector2i(x, y)] = true
	scenery.shape_cliffs()
	_haven.add_terrain(cobbles, grass)
	_plan_grass(haven_zone)
	_plan_reserved()
	for spot: Array in Layout.GATHER:
		var at: Vector2i = spot[0]
		if rock.has(at) or water.has(at) or _zone_of(at).is_empty():
			push_warning("Gathering node %s at %s is not on open ground" % [spot[1], at])
	for camp: Dictionary in Layout.CAMPS:
		for cell: Vector2i in [camp.cell] + camp.get("route", []):
			if rock.has(cell) or water.has(cell) or _zone_of(cell).is_empty():
				push_warning("Camp at %s is not on open ground" % cell)


## The outdoor zone holding `cell`, or {} (then it's rock).
func _zone_of(cell: Vector2i) -> Dictionary:
	for zone: Dictionary in zones:
		if (zone.rect as Rect2i).has_point(cell):
			return zone
	return {}


## The style (trees, clutter, decor) for `cell`: its zone's, or for the rock
## between zones the closest zone's.
func _style_at(cell: Vector2i) -> Dictionary:
	for grow: int in [0, Layout.BORDER, Layout.BORDER * 3]:
		for zone: Dictionary in zones:
			if (zone.rect as Rect2i).grow(grow).has_point(cell):
				return zone.style
	return zones[0].style


## Rock: everything past each zone's noisy edge, plus the outcrops.
func _is_rock(cell: Vector2i) -> bool:
	var zone: Dictionary = _zone_of(cell)
	if zone.is_empty():
		return true
	var land: Rect2i = zone.rect
	var edge: int = mini(
		mini(cell.x - land.position.x, land.end.x - 1 - cell.x),
		mini(cell.y - land.position.y, land.end.y - 1 - cell.y)
	)
	if edge < 2.0 + 2.5 * (0.5 + 0.5 * _noise.get_noise_2d(cell.x * 2.0, cell.y * 2.0)):
		return true
	for outcrop: Array in Layout.OUTCROPS:
		var d: Vector2 = (Vector2(cell) - (outcrop[0] as Vector2)) / (outcrop[1] as Vector2)
		if d.length() + 0.25 * _noise.get_noise_2d(cell.x * 3.0, cell.y * 3.0) < 1.0:
			return true
	return false


## Marsh pools: zones whose style has "pools" (a noise threshold) get water
## wherever the noise is above it, away from their edges.
func _plan_pools() -> void:
	for zone: Dictionary in zones:
		if not zone.style.has("pools"):
			continue
		var rect: Rect2i = (zone.rect as Rect2i).grow(-6)
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				var n: float = _noise.get_noise_2d(x * 1.7 + 900.0, y * 1.7 - 300.0)
				if n > zone.style.pools and not rock.has(Vector2i(x, y)):
					water[Vector2i(x, y)] = true
	# Keep dry ground around everything placed in the world.
	var spots: Array[Vector2i] = []
	for entry: Dictionary in Layout.CAMPS + Layout.WAYSTONES + Layout.LANDMARKS:
		spots.append(entry.cell)
	for entry: Array in Layout.PROPS + Layout.GATHER:
		spots.append(entry[0])
	for npc: Dictionary in Layout.NPCS:
		spots.append(Vector2i((npc.pos as Vector2) / 16.0))
	for spot: Vector2i in spots:
		if not _style_at(spot).has("pools"):
			continue
		for y: int in range(-3, 4):
			for x: int in range(-3, 4):
				if Vector2(x, y).length() < 3.5:
					water.erase(spot + Vector2i(x, y))


## Rows between `cell` and Haven's nearest gate (north or south).
func _haven_gap(cell: Vector2i) -> int:
	return mini(absi(cell.y - 0), absi(cell.y - (HavenPainter.SIZE.y - 1)))


func _plan_grass(haven_zone: Rect2i) -> void:
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if (
				_zone_of(cell).is_empty()
				or haven_zone.has_point(cell)
				or rock.has(cell)
				or path.has(cell)
				or field.has(cell)
			):
				continue
			grass[cell] = true


func _plan_reserved() -> void:
	for cell: Vector2i in path:
		_reserve(cell, 1)
	for cell: Vector2i in water:
		_reserve(cell, 1)
	for cell: Vector2i in field:
		_reserve(cell, 1)
	for y: int in range(-3, HavenPainter.SIZE.y + 3):
		for x: int in range(-3, HavenPainter.SIZE.x + 3):
			reserved[Vector2i(x, y)] = true
	for camp: Dictionary in Layout.CAMPS:
		_reserve(camp.cell, 4)
	for stone: Dictionary in Layout.WAYSTONES:
		_reserve(stone.cell, 3)
	for gate: Dictionary in Layout.ENTRANCES:
		_reserve(gate.cell + Vector2i(0, 2), 4)
	for spot: Vector2 in Layout.SPAWNS.values():
		_reserve(Vector2i(spot), 2)
	for sign: Vector2i in SIGNS:
		_reserve(sign, 1)
	for spot: Array in Layout.PROPS:
		_reserve(spot[0], 2)
	for place: Dictionary in Layout.LANDMARKS:
		_reserve(place.cell, 2)
	for spot: Array in Layout.GATHER:
		_reserve(spot[0], 1)
	for npc: Dictionary in Layout.NPCS:
		_reserve(Vector2i((npc.pos as Vector2) / 16.0), 2)


func _reserve(center: Vector2i, radius: int) -> void:
	for y: int in range(-radius, radius + 1):
		for x: int in range(-radius, radius + 1):
			reserved[center + Vector2i(x, y)] = true


func _near(cells: Dictionary, cell: Vector2i, radius: int) -> bool:
	for y: int in range(-radius, radius + 1):
		for x: int in range(-radius, radius + 1):
			if cells.has(cell + Vector2i(x, y)):
				return true
	return false


func _fill_ellipse(cells: Dictionary, center: Vector2, radii: Vector2, wobble: float) -> void:
	for y: int in range(floori(center.y - radii.y - 2), ceili(center.y + radii.y + 2)):
		for x: int in range(floori(center.x - radii.x - 2), ceili(center.x + radii.x + 2)):
			var d: Vector2 = (Vector2(x, y) - center) / radii
			if d.length() + wobble * _noise.get_noise_2d(x * 4.0, y * 4.0) < 1.0:
				cells[Vector2i(x, y)] = true


func _fill_line(cells: Dictionary, points: Array, width: float, wobble: float) -> void:
	for i: int in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var lo: Vector2i = Vector2i(a.min(b).floor()) - Vector2i(3, 3)
		var hi: Vector2i = Vector2i(a.max(b).ceil()) + Vector2i(3, 3)
		for y: int in range(lo.y, hi.y + 1):
			for x: int in range(lo.x, hi.x + 1):
				var p: Vector2 = Vector2(x, y)
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(p, a, b)
				var reach: float = width / 2.0 + wobble * _noise.get_noise_2d(x * 5.0, y * 5.0)
				if p.distance_to(closest) < reach:
					cells[Vector2i(x, y)] = true


# --- Painting --------------------------------------------------------------------------


func _save_map(tile_set: TileSet) -> Error:
	var root: Node2D = Node2D.new()
	root.name = "WorldMap"
	root.y_sort_enabled = true
	var ground: TileMapLayer = _layer(root, "Ground", tile_set)
	ground.z_index = -2
	_paint_ground(ground)
	# Zones may swap the grass and water terrains (style "grass_row" and
	# "water_row"): each terrain gets its own layer.
	var terrains: Array[Array] = [["Cobbles", cobbles, Terrain.COBBLE_ROW, Terrain.VARIANTS]]
	var ground_cover: Dictionary = scenery.under_cliffs(grass)
	terrains.append_array(
		_split(ground_cover, "Grass", "grass_row", Terrain.GRASS_ROW, Terrain.VARIANTS)
	)
	terrains.append_array(_split(water, "Water", "water_row", Terrain.WATER_ROW, 1))
	_paint_terrains(root, tile_set, terrains)
	# Outdoor rock: a stone face two cells tall with a plateau on top, drawn over
	# the ground. Where two looks meet, both layers overlap a cell so no seam shows.
	_paint_cliffs(root, tile_set)
	terrains = _split(scenery.tops, "Plateau", "plateau_row", Terrain.PLATEAU_ROW, 1, true)
	_paint_terrains(root, tile_set, terrains)
	var shadows: TileMapLayer = _layer(root, "Shadows", tile_set)
	shadows.z_index = -1
	var decor: TileMapLayer = _layer(root, "Decor", tile_set)
	decor.z_index = -1
	var torches: TileMapLayer = _layer(root, "Torches", tile_set)
	torches.position = Vector2(0, 2)
	torches.z_index = -1
	_haven.paint_torches(torches)
	var props: TileMapLayer = _layer(root, "Props", tile_set)
	props.y_sort_enabled = true
	var blockers: TileMapLayer = _layer(root, "Blockers", tile_set)
	_haven.paint_props(props)
	_paint_fields(props, decor)
	for sign: Vector2i in SIGNS:
		props.set_cell(sign, 0, SIGNPOST)
	scenery.paint(props, decor, shadows)
	for cell: Vector2i in water:
		blockers.set_cell(cell, 0, BLOCK_FULL)
	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, MAP_PATH)
	root.free()
	return err


func _paint_terrains(root: Node2D, tile_set: TileSet, terrains: Array[Array]) -> void:
	for entry: Array in terrains:
		var blend: TileMapLayer = Terrain.make_layer(entry[0], tile_set)
		_add(root, blend)
		Terrain.paint(blend, entry[1], entry[2], world, entry[3])
		if entry[2] == Layout.LAVA_ROW:
			# Lava glows through the night (unshaded: no darkness, no tint).
			var glow: CanvasItemMaterial = CanvasItemMaterial.new()
			glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			blend.material = glow


## One layer of cliff faces per look (style "cliff", default "cliff").
func _paint_cliffs(root: Node2D, tile_set: TileSet) -> void:
	var by_look: Dictionary[StringName, Dictionary] = {}
	for cell: Vector2i in rock:
		var look: StringName = _style_at(cell).get("cliff", &"cliff")
		if not by_look.has(look):
			by_look[look] = {}
		for d: Vector2i in [
			Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN
		]:
			if rock.has(cell + d):
				by_look[look][cell + d] = true
	for look: StringName in by_look:
		var layer: TileMapLayer = Terrain.make_layer("Cliff_%s" % look, tile_set)
		_add(root, layer)
		Terrain.paint_cliffs(layer, by_look[look], look, world)


## [layer name, cells, row, variants] per terrain row used by `cells`: the
## style's `key` row, or `default_row` (with `variants`) when it has none.
func _split(
	cells: Dictionary,
	layer_name: String,
	key: String,
	default_row: int,
	variants: int,
	overlap: bool = false
) -> Array[Array]:
	var by_row: Dictionary[int, Dictionary] = {}
	for cell: Vector2i in cells:
		var row: int = _style_at(cell).get(key, default_row)
		if not by_row.has(row):
			by_row[row] = {}
		by_row[row][cell] = true
		if overlap:
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if cells.has(cell + d):
					by_row[row][cell + d] = true
	var out: Array[Array] = []
	for row: int in by_row:
		var name: String = layer_name if row == default_row else "%s%d" % [layer_name, row]
		out.append([name, by_row[row], row, variants if row == default_row else 1])
	return out


func _paint_ground(layer: TileMapLayer) -> void:
	_haven.paint_ground(layer)
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if HavenPainter.RECT.has_point(cell):
				continue
			if rock.has(cell):
				var cliff: bool = not rock.has(cell + Vector2i.DOWN)
				layer.set_cell(cell, 0, CLIFF_ROCK if cliff else ROCK)
			else:
				var specks: bool = posmod((x * 7349) ^ (y * 1931), 11) == 0
				layer.set_cell(cell, 0, FLOOR_SPECKS if specks else FLOOR)


func _paint_fields(props: TileMapLayer, decor: TileMapLayer) -> void:
	for entry: Dictionary in Layout.FIELDS:
		var rect: Rect2i = entry.rect
		var gap: Array = entry.get("gap", [])
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				var cell: Vector2i = Vector2i(x, y)
				var top_or_bottom: bool = y == rect.position.y or y == rect.end.y - 1
				var side: bool = x == rect.position.x or x == rect.end.x - 1
				if cell in gap:
					continue
				if top_or_bottom:
					props.set_cell(cell, 0, FENCE)
				elif side:
					props.set_cell(cell, 0, POST)
				else:
					var west: bool = x < rect.position.x + rect.size.x / 2
					decor.set_cell(cell, 0, WHEAT if west else CABBAGES)


func _layer(root: Node2D, layer_name: String, tile_set: TileSet) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tile_set
	_add(root, layer)
	return layer


func _add(parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = parent


# --- Zones -----------------------------------------------------------------------------


func _save_zones() -> Error:
	DirAccess.make_dir_recursive_absolute(ZONE_DIR)
	for entry: Dictionary in Layout.ZONES:
		var zone: ZoneData = ZoneData.new()
		zone.id = entry.id
		zone.display_name = entry.name
		zone.rect = entry.rect
		zone.level_min = entry.levels.x
		zone.level_max = entry.levels.y
		zone.tint = entry.get("tint", Color.WHITE)
		zone.fog = entry.get("fog", 0.0)
		var err: Error = ResourceSaver.save(zone, ZONE_DIR + "%s.tres" % entry.id)
		if err != OK:
			return err
	return OK
