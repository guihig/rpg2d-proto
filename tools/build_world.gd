extends SceneTree
## Builds the open world from tools/content/world_layout.gd:
##   src/world/overworld/world_map.tscn   tiles: ground, blended terrain (rock,
##       cobbles, grass, water), decor, props (trees…), invisible blockers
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
const BLOCK_TRUNK: Vector2i = Vector2i(15, 27)
## Signposts (cells): at the north fork and before the closed north pass.
const SIGNS: Array[Vector2i] = [Vector2i(17, -9), Vector2i(12, -20), Vector2i(17, 27)]

## A region's ground or water shows where its share of a cell, nudged by noise,
## passes this. Water wants a surer place, so lava never sits in a meadow.
const GROUND_SHARE: float = 0.5
const POOL_SHARE: float = 0.72

## Outdoor regions (layout ZONES with a "style"), in RegionField order.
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
## Cells of the open sea (also in `water`).
var sea: Dictionary = {}
## Marsh and lava pools (also in `water`): cell -> atlas row.
var pools: Dictionary = {}
var field_of: RegionField
## Region weights per cell (PackedFloat32Array), filled as they are needed.
var _weights: Dictionary = {}
var _noise: FastNoiseLite = FastNoiseLite.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _haven: HavenPainter = HavenPainter.new()


func _init() -> void:
	var tile_set: TileSet = load(TILESET_PATH)
	if tile_set == null:
		push_error("Missing %s, run tools/build_test_room.gd first" % TILESET_PATH)
		quit(1)
		return
	var data: Array[ZoneData] = []
	for zone: Dictionary in Layout.ZONES:
		if zone.has("style"):
			zones.append(zone)
			data.append(_zone_data(zone))
	field_of = RegionField.new(data)
	world = Layout.WORLD
	_noise.seed = Layout.SEED
	_noise.frequency = 0.08
	_rng.seed = Layout.SEED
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
	_plan_sea()
	_plan_rock(haven_zone)
	water.merge(sea)
	for pond: Array in Layout.PONDS:
		_fill_ellipse(water, pond[0], pond[1], 0.18)
	for creek: Dictionary in Layout.CREEKS:
		_fill_line(water, _curve(creek.points), creek.width, 0.6)
	_plan_pools()
	for line: Dictionary in Layout.PATHS:
		var points: Array = line.points if line.get("straight", false) else _curve(line.points)
		_fill_line(path, points, line.get("width", 2.4), 0.35)
	for cell: Vector2i in water.keys():
		if rock.has(cell) or haven_zone.has_point(cell):
			water.erase(cell)
	for cell: Vector2i in path.keys():
		if sea.has(cell):
			path.erase(cell)
			continue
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


## The outdoor region `cell` belongs to most, or {} at sea.
func _zone_of(cell: Vector2i) -> Dictionary:
	if sea.has(cell) or not world.has_point(cell):
		return {}
	var shares: PackedFloat32Array = weights_at(cell)
	var best: int = 0
	for i: int in shares.size():
		if shares[i] > shares[best]:
			best = i
	return zones[best]


## Each region's share of `cell` (RegionField.weights, kept).
func weights_at(cell: Vector2i) -> PackedFloat32Array:
	if not _weights.has(cell):
		_weights[cell] = field_of.weights(Vector2(cell))
	return _weights[cell]


## The style (trees, clutter, decor) for `cell`. Where regions meet, each cell
## picks one of them by its share, so their trees and plants mingle.
func _style_at(cell: Vector2i) -> Dictionary:
	var roll: float = posmod(hash(cell), 1000) / 1000.0
	var shares: PackedFloat32Array = weights_at(cell)
	for i: int in shares.size():
		roll -= shares[i]
		if roll < 0.0:
			return zones[i].style
	return zones[0].style


## The atlas row a terrain uses at `cell`: the region's own (style `key`) in
## soft-edged patches that thin out toward its neighbors, else `default_row`.
func _row_at(cell: Vector2i, key: String, default_row: int) -> int:
	var shares: PackedFloat32Array = weights_at(cell)
	var ragged: float = 0.5 * _noise.get_noise_2d(cell.x * 1.6 - 700.0, cell.y * 1.6 + 200.0)
	ragged += 0.35 * _noise.get_noise_2d(cell.x * 4.0 + 300.0, cell.y * 4.0)
	for i: int in shares.size():
		if zones[i].style.has(key) and shares[i] + ragged > GROUND_SHARE:
			return zones[i].style[key]
	return default_row


## Everything past the coast (its line roughened by noise), except islands.
func _plan_sea() -> void:
	var line: PackedVector2Array = Layout.COAST
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var at: Vector2 = Vector2(x, y)
			var inland: float = INF
			for i: int in line.size():
				var near: Vector2 = Geometry2D.get_closest_point_to_segment(
					at, line[i], line[(i + 1) % line.size()]
				)
				inland = minf(inland, at.distance_to(near))
			if not Geometry2D.is_point_in_polygon(at, line):
				inland = -inland
			inland += 6.0 * _noise.get_noise_2d(x * 0.7, y * 0.7)
			inland += 2.0 * _noise.get_noise_2d(x * 2.5 + 80.0, y * 2.5)
			if inland < 0.0:
				sea[Vector2i(x, y)] = true
	for island: Array in Layout.ISLANDS:
		var land: Dictionary = {}
		_fill_ellipse(land, island[0], island[1], 0.4)
		for cell: Vector2i in land:
			sea.erase(cell)


## Rock: mountain ranges and outcrops, with noisy outlines.
func _plan_rock(haven_zone: Rect2i) -> void:
	for chain: Dictionary in Layout.RANGES:
		_fill_line(rock, _curve(chain.points), chain.width, 5.0)
	for outcrop: Array in Layout.OUTCROPS:
		_fill_ellipse(rock, outcrop[0], outcrop[1], 0.25)
	for cell: Vector2i in rock.keys():
		if haven_zone.has_point(cell) or _near(sea, cell, 2):
			rock.erase(cell)


## Pools: styles with "pools" (a noise threshold) get water wherever the noise
## is above it, deep enough inside their region and clear of other water.
func _plan_pools() -> void:
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			var style: Dictionary = _zone_of(cell).get("style", {})
			if not style.has("pools") or rock.has(cell) or _share(cell) < POOL_SHARE:
				continue
			var n: float = _noise.get_noise_2d(x * 1.7 + 900.0, y * 1.7 - 300.0)
			if n > style.pools and not _near(water, cell, 3):
				pools[cell] = style.water_row
	# Keep dry ground around everything placed in the world.
	var spots: Array[Vector2i] = []
	for entry: Dictionary in Layout.CAMPS + Layout.WAYSTONES + Layout.LANDMARKS:
		spots.append(entry.cell)
	for entry: Array in Layout.PROPS + Layout.GATHER:
		spots.append(entry[0])
	for npc: Dictionary in Layout.NPCS:
		spots.append(Vector2i((npc.pos as Vector2) / 16.0))
	for spot: Vector2i in spots:
		for y: int in range(-3, 4):
			for x: int in range(-3, 4):
				if Vector2(x, y).length() < 3.5:
					pools.erase(spot + Vector2i(x, y))
	water.merge(pools)


## The strongest region's share of `cell`.
func _share(cell: Vector2i) -> float:
	var best: float = 0.0
	for share: float in weights_at(cell):
		best = maxf(best, share)
	return best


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
				or _near(water, cell, 1)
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
		# Patrols walk straight from point to point: no trees in their way.
		var lane: Dictionary = {}
		_fill_line(lane, camp.get("route", []), 2.0, 0.0)
		for cell: Vector2i in lane:
			reserved[cell] = true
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


## The polyline as a smooth curve through the same points.
func _curve(points: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i: int in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var before: Vector2 = points[maxi(i - 1, 0)]
		var after: Vector2 = points[mini(i + 2, points.size() - 1)]
		var steps: int = maxi(1, ceili(a.distance_to(b) / 3.0))
		for step: int in steps:
			out.append(a.cubic_interpolate(b, before, after, float(step) / steps))
	out.append(points.back())
	return out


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
	# Regions may swap the grass and water terrains (style "grass_row" and
	# "water_row"): each terrain gets its own layer. Moss and ash lie on top of
	# grass that runs on under their edges, so patches blend without a seam.
	var terrains: Array[Array] = [["Cobbles", cobbles, Terrain.COBBLE_ROW, Terrain.VARIANTS]]
	terrains.append_array(_split(grass, "Grass", "grass_row", Terrain.GRASS_ROW, Terrain.VARIANTS))
	terrains.append_array(_split_water())
	# Outdoor rock is a plateau with cliff faces, drawn over the grass. Where two
	# plateau looks meet, both layers overlap a cell so no seam shows.
	terrains.append_array(_split(rock, "Plateau", "plateau_row", Terrain.PLATEAU_ROW, 1))
	for entry: Array in terrains:
		var blend: TileMapLayer = Terrain.make_layer(entry[0], tile_set)
		_add(root, blend)
		Terrain.paint(blend, entry[1], entry[2], world, entry[3])
		if entry[2] == Layout.LAVA_ROW:
			# Lava glows through the night (unshaded: no darkness, no tint).
			var glow: CanvasItemMaterial = CanvasItemMaterial.new()
			glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			blend.material = glow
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
	_paint_scenery(props, decor, blockers)
	for cell: Vector2i in water:
		blockers.set_cell(cell, 0, BLOCK_FULL)
	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, MAP_PATH)
	root.free()
	return err


## [layer name, cells, row, variants] per terrain row used by `cells`: the
## region's `key` row, or `default_row` (with `variants`) when it has none. The
## default comes first and runs on under the others' edges.
func _split(
	cells: Dictionary, layer_name: String, key: String, default_row: int, variants: int
) -> Array[Array]:
	var by_row: Dictionary[int, Dictionary] = {default_row: {}}
	var rows: Dictionary[Vector2i, int] = {}
	for cell: Vector2i in cells:
		var row: int = _row_at(cell, key, default_row)
		rows[cell] = row
		if not by_row.has(row):
			by_row[row] = {}
		by_row[row][cell] = true
	for cell: Vector2i in cells:
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var other: Vector2i = cell + Vector2i(dx, dy)
				if cells.has(other) and rows[other] != rows[cell]:
					by_row[default_row][cell] = true
	var out: Array[Array] = []
	for row: int in by_row:
		var name: String = layer_name if row == default_row else "%s%d" % [layer_name, row]
		out.append([name, by_row[row], row, variants if row == default_row else 1])
	return out


## Sea, rivers and ponds in one layer, then a layer per kind of pool.
func _split_water() -> Array[Array]:
	var open: Dictionary = {}
	var by_row: Dictionary[int, Dictionary] = {}
	for cell: Vector2i in water:
		if not pools.has(cell):
			open[cell] = true
			continue
		if not by_row.has(pools[cell]):
			by_row[pools[cell]] = {}
		by_row[pools[cell]][cell] = true
	var out: Array[Array] = [["Water", open, Terrain.WATER_ROW, 1]]
	for row: int in by_row:
		out.append(["Water%d" % row, by_row[row], row, 1])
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


func _paint_scenery(props: TileMapLayer, decor: TileMapLayer, blockers: TileMapLayer) -> void:
	for sign: Vector2i in SIGNS:
		props.set_cell(sign, 0, SIGNPOST)
	for spot: Array in Layout.PROPS:
		props.set_cell(spot[0], 0, spot[1])
	_plant_highlands(props)
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if water.has(cell) and not _zone_of(cell).is_empty():
				_float_decor(decor, cell)
				continue
			if (
				_zone_of(cell).is_empty()
				or rock.has(cell)
				or HavenPainter.RECT.grow(1).has_point(cell)
			):
				continue
			var style: Dictionary = _style_at(cell)
			if not reserved.has(cell) and _wants_tree(cell, style):
				props.set_cell(cell, 0, _tree_kind(style))
				blockers.set_cell(cell, 0, BLOCK_TRUNK)
				trees[cell] = true
				continue
			if trees.has(cell + Vector2i.UP) or not grass.has(cell):
				continue
			var clutter: Vector2i = _pick(style.clutter, _rng.randf())
			if clutter.x >= 0 and not reserved.has(cell):
				props.set_cell(cell, 0, clutter)
				continue
			var tuft: Vector2i = _pick(style.decor, _rng.randf())
			if tuft.x >= 0:
				decor.set_cell(cell, 0, tuft)


## Lily pads and the like ("water_decor") on open water, away from the banks.
func _float_decor(decor: TileMapLayer, cell: Vector2i) -> void:
	var entries: Array = _style_at(cell).get("water_decor", []) if pools.has(cell) else []
	if entries.is_empty():
		return
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if not water.has(cell + Vector2i(dx, dy)):
				return
	var tile: Vector2i = _pick(entries, _rng.randf())
	if tile.x >= 0:
		decor.set_cell(cell, 0, tile)


## The tile of the entry `roll` (0..1) falls in ([tile, chance] list), or
## (-1, -1) for none.
func _pick(entries: Array, roll: float) -> Vector2i:
	var total: float = 0.0
	for entry: Array in entries:
		total += entry[1]
		if roll < total:
			return entry[0]
	return Vector2i(-1, -1)


## Forest on the plateaus (rock is solid, so these need no blockers). Not on
## the cliff edge, so the faces stay visible.
func _plant_highlands(props: TileMapLayer) -> void:
	for y: int in range(world.position.y + 2, world.end.y + 1):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if not (rock.has(cell) and rock.has(cell + Vector2i.DOWN)):
				continue
			if trees.has(cell + Vector2i.LEFT) or trees.has(cell + Vector2i(-1, -1)):
				continue
			if trees.has(cell + Vector2i.UP) or trees.has(cell + Vector2i(1, -1)):
				continue
			if _rng.randf() < 0.55:
				props.set_cell(cell, 0, _tree_kind(_style_at(cell)))
				trees[cell] = true


## Dense near the cliffs, groves where the noise is high, a few strays (the
## zone's style sets how many).
func _wants_tree(cell: Vector2i, style: Dictionary) -> bool:
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if trees.has(cell + Vector2i(dx, dy)):
				return false
	if _near(rock, cell + Vector2i.UP, 1) or rock.has(cell + Vector2i(0, -2)):
		return false
	var chance: float = style.tree_base
	if _near(rock, cell, 4):
		chance = style.tree_edge
	elif _noise.get_noise_2d(cell.x * 1.3 + 400.0, cell.y * 1.3) > 0.25:
		chance = style.tree_grove
	return _rng.randf() < chance


## A tree from the style's weighted mix.
func _tree_kind(style: Dictionary) -> Vector2i:
	var total: float = 0.0
	for entry: Array in style.trees:
		total += entry[1]
	var tree: Vector2i = _pick(style.trees, _rng.randf() * total)
	return tree if tree.x >= 0 else style.trees[0][0]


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
		var err: Error = ResourceSaver.save(_zone_data(entry), ZONE_DIR + "%s.tres" % entry.id)
		if err != OK:
			return err
	return OK


func _zone_data(entry: Dictionary) -> ZoneData:
	var zone: ZoneData = ZoneData.new()
	zone.id = entry.id
	zone.display_name = entry.name
	zone.rect = entry.get("rect", Rect2i())
	zone.hearts = PackedVector3Array(entry.get("hearts", []))
	zone.label = entry.get("label", Vector2i.ZERO)
	zone.level_min = entry.levels.x
	zone.level_max = entry.levels.y
	zone.tint = entry.get("tint", Color.WHITE)
	zone.fog = entry.get("fog", 0.0)
	return zone
